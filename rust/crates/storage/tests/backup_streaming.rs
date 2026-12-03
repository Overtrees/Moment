//! 备份写侧流式化验收（impl_backup_streaming_write）：
//! ① 导出峰值内存与包总量解耦——大附件夹具下 export_backup
//! 期间进程峰值 RSS 增量须远小于包体积（旧整包构建口径：
//! 全量附件 map + 整包 Vec 两份驻留，增量 ≥ 包体积两倍量级）；
//! ② 写→读回全等对账——新写包经现行导入链导入空库后，
//! 全库哈希、篇数、附件逐 id 字节与源库逐值一致。
//!
//! 内存断言只在 Linux 有效（读 /proc/self/status 的 VmHWM
//! 高水位）；其余平台跳过内存项、只跑功能断言。本文件单测
//! 目标独立成进程，高水位不被其他测试污染。

use std::collections::BTreeMap;
use std::io::Cursor;
use std::path::PathBuf;

use moment_core::{read_backup_zip_from, CollectingSink};
use moment_storage::Store;

const MIB: usize = 1024 * 1024;

/// 不可压缩字节（LCG 伪随机，与 core 备份测试同法）：zip
/// 体积 ≈ 原始体积，使「包体积」可单独计量。
fn noise_bytes(n: usize, mut state: u64) -> Vec<u8> {
    let mut out = Vec::with_capacity(n);
    while out.len() < n {
        state = state
            .wrapping_mul(6364136223846793005)
            .wrapping_add(1442695040888963407);
        out.extend_from_slice(&(state >> 11).to_le_bytes());
    }
    out.truncate(n);
    out
}

fn test_dir(tag: &str) -> PathBuf {
    let dir = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
        .join("../../target/test-backup-streaming")
        .join(format!("{tag}-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    dir
}

/// 进程峰值 RSS（kB，Linux /proc 高水位）；不可用返回 None。
fn peak_rss_kb() -> Option<u64> {
    let text = std::fs::read_to_string("/proc/self/status").ok()?;
    for line in text.lines() {
        if let Some(rest) = line.strip_prefix("VmHWM:") {
            let num: String = rest
                .trim()
                .trim_end_matches("kB")
                .trim()
                .to_string();
            return num.parse().ok();
        }
    }
    None
}

#[test]
fn export_peak_memory_decoupled_from_package_size() {
    // 4 × 32MiB 不可压缩附件：包体积 ≈128MiB。旧口径导出
    // 峰值增量 ≈ 附件全量（128MiB）+ 整包字节（≈128MiB）；
    // 流式口径只应剩压缩/写出缓冲量级。
    let dir = test_dir("peak");
    let zip_path = dir.join("big.zip");
    let store = Store::open_in_memory().unwrap();
    for i in 0..4 {
        let data = noise_bytes(32 * MIB, 0x57ea + i as u64);
        store
            .put_attachment(&format!("big{i}"), &data, Some(&format!("big{i}.bin")))
            .unwrap();
        // data 在此丢弃：夹具驻留只剩库本体。
    }
    let before = peak_rss_kb();
    store.export_backup(&zip_path).unwrap();
    let after = peak_rss_kb();

    let zip_len = std::fs::metadata(&zip_path).unwrap().len() as usize;
    assert!(
        zip_len > 120 * MIB,
        "fixture package must be ~128MiB, got {zip_len}"
    );
    if let (Some(b), Some(a)) = (before, after) {
        let delta_mb = (a.saturating_sub(b)) / 1024;
        eprintln!(
            "export peak delta: {delta_mb} MiB (package {} MiB)",
            zip_len / MIB
        );
        assert!(
            delta_mb < 48,
            "export peak memory delta {delta_mb} MiB must stay far below package size {} MiB",
            zip_len / MIB
        );
    } else {
        eprintln!("VmHWM unavailable on this platform; memory assertion skipped");
    }
    std::fs::remove_dir_all(&dir).ok();
}

#[test]
fn export_import_roundtrip_full_equality() {
    // 一致性夹具：一篇引用两附件（图 3MiB 噪声 + 小文件），
    // 导出 → 空库导入 → 全库哈希/篇数/附件逐字节全等；再以
    // core 现行读链直解导出包，附件与 manifest 模型逐值对账。
    let dir = test_dir("roundtrip");
    let zip_path = dir.join("lib.zip");

    let img = noise_bytes(3 * MIB, 0xa77a);
    let doc = b"%PDF-1.4 streaming roundtrip".to_vec();
    let mut store = Store::open_in_memory().unwrap();
    let memo: moment_core::Memo = serde_json::from_str(
        r#"{"id":"rt-1","title":"流式往返篇",
            "createdAt":"2026-02-01T00:00:00.000Z",
            "updatedAt":"2026-02-01T00:00:00.000Z",
            "doc":[
              {"type":"paragraph","id":"rt-p1","children":[{"text":"往返正文"}]},
              {"type":"image","id":"rt-i1","attrs":{"fileId":"att-img"}},
              {"type":"attachment","id":"rt-a1","attrs":{"fileId":"att-doc"},"status":"done"}
            ]}"#,
    )
    .unwrap();
    store.upsert_memo(&memo).unwrap();
    store
        .put_attachment("att-img", &img, Some("图.jpg"))
        .unwrap();
    store
        .put_attachment("att-doc", &doc, Some("文档.pdf"))
        .unwrap();
    let hash_before = store.library_hash().unwrap();
    let count_before = store.memo_count().unwrap();

    store.export_backup(&zip_path).unwrap();

    // core 现行读链直解：附件逐 id 字节等、manifest 模型等。
    let bytes = std::fs::read(&zip_path).unwrap();
    let mut sink = CollectingSink;
    let pkg = read_backup_zip_from(Cursor::new(bytes.as_slice()), &mut sink).unwrap();
    let mut expected_files: BTreeMap<String, Vec<u8>> = BTreeMap::new();
    expected_files.insert("att-img".to_string(), img.clone());
    expected_files.insert("att-doc".to_string(), doc.clone());
    assert_eq!(pkg.attachments, expected_files);
    assert_eq!(pkg.manifest.attachments.len(), 2);
    assert_eq!(pkg.manifest.attachments["att-img"].name, "图.jpg");
    assert_eq!(pkg.manifest.attachments["att-doc"].name, "文档.pdf");
    assert_eq!(pkg.backup.memos.len(), 1);

    // 现行导入链导入空库：全库哈希与篇数逐值一致。
    let mut store2 = Store::open_in_memory().unwrap();
    store2.import_backup(&zip_path).unwrap();
    assert_eq!(store2.library_hash().unwrap(), hash_before);
    assert_eq!(store2.memo_count().unwrap(), count_before);
    assert_eq!(
        store2.attachment_data("att-img").unwrap().as_deref(),
        Some(img.as_slice())
    );
    assert_eq!(
        store2.attachment_data("att-doc").unwrap().as_deref(),
        Some(doc.as_slice())
    );
    std::fs::remove_dir_all(&dir).ok();
}

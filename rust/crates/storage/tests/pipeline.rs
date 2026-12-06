//! 存储管线验收：真实备份 ZIP → SQLite → 检索 → 导出 ZIP，
//! 导出包与原包语义等价（memos.json 除 exportedAt 外、且原包
//! 先经迁移通道归一后深相等——导入走 D2 通道，存量旧形态在
//! 入口转原生形；manifest 同口径——原包先经通道归一再与导
//! 出深相等，第五步建模后导出恒为原生形；附件逐 id 字节
//! 相等）。另锁旧形 manifest（数组形）全链归一。
//!
//! 样本含真实数据，只存放在仓库外的 moment-zip-acceptance/
//! （不入 git）；缺失时本文件测试跳过（打印说明后返回），
//! 存在时全部断言照常执行。样本目录可用环境变量
//! MOMENT_ZIP_ACCEPTANCE_DIR 覆盖。

use std::collections::BTreeMap;
use std::io::Read;
use std::path::PathBuf;

use moment_storage::Store;
use serde_json::Value;

fn acceptance_zip(name: &str) -> Option<PathBuf> {
    // 验收样本在仓库外的 moment-zip-acceptance/（2026-11-19 真机
    // 互通验收的那两份），与 rust/ 同在 workspace 根下。
    let dir = std::env::var_os("MOMENT_ZIP_ACCEPTANCE_DIR")
        .map(PathBuf::from)
        .unwrap_or_else(|| {
            PathBuf::from(format!(
                "{}/../../../../moment-zip-acceptance",
                env!("CARGO_MANIFEST_DIR")
            ))
        });
    let p = dir.join(name);
    if !p.exists() {
        eprintln!("acceptance zip missing, skipped: {}", p.display());
        return None;
    }
    Some(p)
}

fn normalize(v: &Value) -> Value {
    match v {
        Value::Number(n) => serde_json::json!(n.as_f64().unwrap()),
        Value::Array(a) => Value::Array(a.iter().map(normalize).collect()),
        Value::Object(m) => {
            Value::Object(m.iter().map(|(k, x)| (k.clone(), normalize(x))).collect())
        }
        other => other.clone(),
    }
}

fn zip_entries(path: &PathBuf) -> BTreeMap<String, Vec<u8>> {
    let file = std::fs::File::open(path).unwrap();
    let mut archive = zip::ZipArchive::new(file).unwrap();
    let mut out = BTreeMap::new();
    for i in 0..archive.len() {
        let mut entry = archive.by_index(i).unwrap();
        let name = entry.name().to_string();
        let mut buf = Vec::new();
        entry.read_to_end(&mut buf).unwrap();
        out.insert(name, buf);
    }
    out
}

fn run_pipeline(zip_name: &str) {
    let Some(src) = acceptance_zip(zip_name) else { return };
    let src_entries = zip_entries(&src);
    let src_attachment_count = src_entries
        .keys()
        .filter(|k| k.starts_with("attachments/"))
        .count();

    let mut store = Store::open_in_memory().unwrap();
    let (stats, _mig) = store.import_backup(&src).unwrap();
    assert_eq!(stats.memos, 2);
    assert_eq!(stats.attachments, src_attachment_count);
    assert_eq!(store.memo_count().unwrap(), 2);
    assert_eq!(store.attachment_count().unwrap(), src_attachment_count);

    // 列表：两条都在
    let memos = store.list_memos().unwrap();
    let titles: Vec<_> = memos.iter().filter_map(|m| m.title.clone()).collect();
    assert!(titles.contains(&"冬日".to_string()));
    assert!(titles.contains(&"实用技巧".to_string()));

    // 检索：正文里取一段 4 字子串（走 FTS trigram）必须命中其备忘
    let text_memo = memos
        .iter()
        .find(|m| m.title.as_deref() == Some("实用技巧"))
        .unwrap();
    let text: Vec<char> = text_memo.plain_text().chars().collect();
    assert!(text.len() >= 8, "sample memo text too short");
    let probe: String = text[2..6].iter().collect();
    let hits = store.search(&probe).unwrap();
    assert!(
        hits.contains(&"aps80a7u".to_string()),
        "search {probe:?} missed, got {hits:?}"
    );
    // 标题词与 2 字短查询（LIKE 回退）也要命中
    assert!(store
        .search("实用技巧")
        .unwrap()
        .contains(&"aps80a7u".to_string()));
    assert!(store
        .search("实用")
        .unwrap()
        .contains(&"aps80a7u".to_string()));
    // 不存在的词不命中
    assert!(store.search("不存在的词组").unwrap().is_empty());

    // 导出并与原包对齐
    let out_path = std::env::temp_dir().join(format!(
        "moment_export_{}_{}.zip",
        std::process::id(),
        zip_name
    ));
    store.export_backup(&out_path).unwrap();
    let out_entries = zip_entries(&out_path);

    let mut src_memos: Value =
        serde_json::from_slice(&src_entries["memos.json"]).unwrap();
    let mut out_memos: Value =
        serde_json::from_slice(&out_entries["memos.json"]).unwrap();
    // 种子收口戳（fix_demo_backfill_after_import）：
    // 本管线经 import_backup 换入，导出必带戳（导入
    // 即收口、随包同行）；戳是换入结算元数据、不入
    // 深相等口径（与 exportedAt 同列摘除），存在性
    // 在此单独断言，值口径由 storage 单测
    // export_backup_carries_seed_flag 锁。
    assert_eq!(
        out_memos
            .as_object()
            .unwrap()
            .get("seedDemoBackfilled"),
        Some(&Value::Bool(true)),
        "导入后导出必须带种子收口戳"
    );
    // exportedAt 是导出时刻，两边都摘掉再比
    src_memos.as_object_mut().unwrap().remove("exportedAt");
    out_memos.as_object_mut().unwrap().remove("exportedAt");
    src_memos
        .as_object_mut()
        .unwrap()
        .remove("seedDemoBackfilled");
    out_memos
        .as_object_mut()
        .unwrap()
        .remove("seedDemoBackfilled");
    // 原包先过迁移通道（导入同口径）：样本里的顶层 fileId 等
    // 旧形态在导入时已归一，导出与「归一后的原包」深相等。
    moment_core::migrate::normalize_value(&mut src_memos);
    assert_eq!(normalize(&src_memos), normalize(&out_memos));

    let mut src_manifest: Value =
        serde_json::from_slice(&src_entries["manifest.json"]).unwrap();
    // 与 memos 同口径：原包 manifest 先过迁移通道（导入同
    // 口径）再比——第五步后导出恒为原生形，与「归一后的
    // 原包」深相等即与第四步前的等价基线一致。
    let mut mstats = moment_core::MigrationStats::default();
    moment_core::normalize_manifest_value(&mut src_manifest, &mut mstats);
    let out_manifest: Value =
        serde_json::from_slice(&out_entries["manifest.json"]).unwrap();
    assert_eq!(normalize(&src_manifest), normalize(&out_manifest));

    for (name, bytes) in &src_entries {
        if name.starts_with("attachments/") {
            assert_eq!(
                out_entries.get(name),
                Some(bytes),
                "attachment bytes differ: {name}"
            );
        }
    }
    std::fs::remove_file(&out_path).ok();
}

#[test]
fn real_backup_full_pipeline() {
    run_pipeline("real_backup.zip");
}

#[test]
fn flutter_export_full_pipeline() {
    run_pipeline("flutter_export.zip");
}

fn build_zip(memos_json: &str, manifest_json: &str) -> Vec<u8> {
    build_zip_with_entries(memos_json, manifest_json, &[])
}

fn build_zip_with_entries(
    memos_json: &str,
    manifest_json: &str,
    entries: &[(&str, &[u8])],
) -> Vec<u8> {
    use std::io::Write as _;
    let mut writer = zip::ZipWriter::new(std::io::Cursor::new(Vec::new()));
    let opts = zip::write::SimpleFileOptions::default()
        .compression_method(zip::CompressionMethod::Deflated);
    writer.start_file("memos.json", opts).unwrap();
    writer.write_all(memos_json.as_bytes()).unwrap();
    writer.start_file("manifest.json", opts).unwrap();
    writer.write_all(manifest_json.as_bytes()).unwrap();
    for (id, bytes) in entries {
        writer.start_file(format!("attachments/{id}"), opts).unwrap();
        writer.write_all(bytes).unwrap();
    }
    writer.finish().unwrap().into_inner()
}

#[test]
fn legacy_array_manifest_imports_and_exports_native() {
    // 旧形 manifest（数组形 + 条目多余键）经导入通道归一，
    // 导出为原生字典形 {name, type}。夹具带 a1 实体条目
    // （9 字节与 size 声明一致）：声明缺条目的包自 B-2
    // 覆盖门起整包拒绝，不在此测的口径内。
    let bytes = build_zip_with_entries(
        r#"{"version":2,"memos":[{"id":"m1","title":"t","createdAt":"2026-01-01T00:00:00.000Z","updatedAt":"2026-01-01T00:00:00.000Z","doc":[]}]}"#,
        r#"{"version":1,"attachments":[{"id":"a1","name":"x.png","type":"image/png","size":9}]}"#,
        &[("a1", b"123456789")],
    );
    let src_path = std::env::temp_dir().join(format!(
        "moment_legacy_manifest_{}.zip",
        std::process::id()
    ));
    std::fs::write(&src_path, &bytes).unwrap();
    let mut store = Store::open_in_memory().unwrap();
    store.import_backup(&src_path).unwrap();

    let out_path = std::env::temp_dir().join(format!(
        "moment_legacy_manifest_out_{}.zip",
        std::process::id()
    ));
    store.export_backup(&out_path).unwrap();
    let out_entries = zip_entries(&out_path);
    let out_manifest: Value =
        serde_json::from_slice(&out_entries["manifest.json"]).unwrap();
    assert_eq!(
        out_manifest,
        serde_json::json!({
            "version": 1,
            "attachments": { "a1": { "name": "x.png", "type": "image/png" } }
        }),
        "exported manifest must be native dict form"
    );
    std::fs::remove_file(&src_path).ok();
    std::fs::remove_file(&out_path).ok();
}

#[test]
fn reimport_replaces_instead_of_appending() {
    let (Some(real), Some(flutter)) = (
        acceptance_zip("real_backup.zip"),
        acceptance_zip("flutter_export.zip"),
    ) else {
        return;
    };
    let mut store = Store::open_in_memory().unwrap();
    store.import_backup(&real).unwrap();
    store.import_backup(&flutter).unwrap();
    assert_eq!(store.memo_count().unwrap(), 2);
}

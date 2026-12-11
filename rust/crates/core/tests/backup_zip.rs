//! 备份 ZIP 读写验收：两份真实互通样本（原版导出 + Flutter
//! 导出）经 core 的 read → write → read 后语义不变——memos 深
//! 相等（数字按 f64 归一、键序无关、数组序敏感）、manifest
//! 模型相等且序列化字节稳定（第五步建模后无原文透传）、附件
//! 逐 id 字节一致。另锁原生形往返（模型直出 → 主线直读逐值
//! 等价）与旧形 manifest 的通道归一/主线拒绝。
//!
//! 样本含真实数据，只存放在仓库外的 moment-zip-acceptance/
//! （不入 git）；缺失时本文件测试跳过（打印说明后返回），
//! 存在时全部断言照常执行。CI 等干净检出环境不因样本缺席
//! 变红，本机验收口径不变。样本目录可用环境变量
//! MOMENT_ZIP_ACCEPTANCE_DIR 覆盖。

use std::collections::BTreeMap;
use std::io::{Cursor, Read, Write as _};
use std::path::PathBuf;

use moment_core::{
    read_backup_zip_from, read_backup_zip_migrated_from, write_backup_zip_to, AttachmentSink,
    AttachmentMeta, BackupFile, BackupPackage, BackupZipError, CollectingSink, CountingSink,
    Manifest, MigrationStats, BackupZipWriter,
};

/// 测试便利层：内存字节图经流式写面组包成 Vec（生产写
/// 面已无整包 Vec 出口，此形态仅测试对账用）。
fn write_zip_bytes(
    backup: &BackupFile,
    manifest: &Manifest,
    files: &BTreeMap<String, Vec<u8>>,
) -> Vec<u8> {
    let mut source = files.clone();
    write_backup_zip_to(
        Cursor::new(Vec::new()),
        backup,
        manifest,
        None,
        &mut source,
    )
    .unwrap()
    .into_inner()
}

/// 收集 sink 解析（测试便利层）：附件在 sink 侧集成内存
/// 字节，包形态与旧整包读等价，便于逐值对账。
fn try_parse_collect(
    bytes: &[u8],
) -> Result<BackupPackage<Vec<u8>>, BackupZipError> {
    let mut sink = CollectingSink;
    read_backup_zip_from(Cursor::new(bytes), &mut sink)
}

fn parse_collect(bytes: &[u8]) -> BackupPackage<Vec<u8>> {
    try_parse_collect(bytes).unwrap()
}

fn try_parse_collect_migrated(
    bytes: &[u8],
) -> Result<(BackupPackage<Vec<u8>>, MigrationStats), BackupZipError> {
    let mut sink = CollectingSink;
    read_backup_zip_migrated_from(Cursor::new(bytes), &mut sink)
}

fn parse_collect_migrated(
    bytes: &[u8],
) -> (BackupPackage<Vec<u8>>, MigrationStats) {
    try_parse_collect_migrated(bytes).unwrap()
}
use serde_json::Value;

fn acceptance_zip(name: &str) -> Option<Vec<u8>> {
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
    Some(std::fs::read(p).unwrap())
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

fn check_roundtrip(name: &str) {
    let Some(bytes) = acceptance_zip(name) else { return };
    let pkg = parse_collect(&bytes);
    assert_eq!(pkg.backup.memos.len(), 2, "{name}: memo count");
    assert_eq!(pkg.attachments.len(), 17, "{name}: attachment count");
    assert_eq!(pkg.manifest.version, 1, "{name}: manifest version");

    let out = write_zip_bytes(&pkg.backup, &pkg.manifest, &pkg.attachments);
    let pkg2 = parse_collect(&out);

    let a = normalize(&serde_json::to_value(&pkg.backup).unwrap());
    let b = normalize(&serde_json::to_value(&pkg2.backup).unwrap());
    // exportedAt 是导出时刻，两包都会带且必然不同——比较前摘掉
    let mut a = a;
    let mut b = b;
    a.as_object_mut().unwrap().remove("exportedAt");
    b.as_object_mut().unwrap().remove("exportedAt");
    assert_eq!(a, b, "{name}: memos deep-equal after zip roundtrip");
    assert_eq!(pkg.manifest, pkg2.manifest, "{name}: manifest model");
    assert_eq!(
        serde_json::to_string(&pkg.manifest).unwrap(),
        serde_json::to_string(&pkg2.manifest).unwrap(),
        "{name}: manifest serialization stable"
    );
    assert_eq!(pkg.attachments, pkg2.attachments, "{name}: attachment bytes");
}

fn zip_entry(bytes: &[u8], name: &str) -> Vec<u8> {
    let mut archive = zip::ZipArchive::new(std::io::Cursor::new(bytes)).unwrap();
    let mut entry = archive.by_name(name).unwrap();
    let mut buf = Vec::new();
    entry.read_to_end(&mut buf).unwrap();
    buf
}

fn zip_with_manifest(manifest_json: &str) -> Vec<u8> {
    let mut writer = zip::ZipWriter::new(std::io::Cursor::new(Vec::new()));
    let opts = zip::write::SimpleFileOptions::default()
        .compression_method(zip::CompressionMethod::Deflated);
    writer.start_file("memos.json", opts).unwrap();
    writer
        .write_all(br#"{"version":2,"memos":[]}"#)
        .unwrap();
    writer.start_file("manifest.json", opts).unwrap();
    writer.write_all(manifest_json.as_bytes()).unwrap();
    writer.finish().unwrap().into_inner()
}

#[test]
fn native_zip_roundtrip_model_direct() {
    // 原生形往返锁：模型直出 → 主线直读，逐值等价；包内
    // manifest.json 字节即模型序列化本身。
    let backup = BackupFile {
        version: 2,
        exported_at: None,
        memos: Vec::new(),
        avatars: None,
        seed_demo_backfilled: false,
        seed_mix_appended: false,
        seed_studio_appended: false,
    };
    let mut attachments_meta = BTreeMap::new();
    attachments_meta.insert(
        "a1".to_string(),
        AttachmentMeta {
            name: "照片 1.jpg".to_string(),
            mime: "image/jpeg".to_string(), ..Default::default() },
    );
    attachments_meta.insert(
        "b2".to_string(),
        AttachmentMeta {
            name: String::new(),
            mime: "application/pdf".to_string(), ..Default::default() },
    );
    let manifest = Manifest {
        version: 1,
        attachments: attachments_meta,
    };
    let mut files = BTreeMap::new();
    files.insert("a1".to_string(), vec![1u8, 2, 3]);
    files.insert("b2".to_string(), vec![4u8, 5]);

    let out = write_zip_bytes(&backup, &manifest, &files);
    assert_eq!(
        zip_entry(&out, "manifest.json"),
        serde_json::to_string(&manifest).unwrap().into_bytes(),
        "manifest.json in zip must be the model serialization"
    );
    let pkg = parse_collect(&out);
    assert_eq!(pkg.backup, backup);
    assert_eq!(pkg.manifest, manifest);
    assert_eq!(pkg.attachments, files);
}

#[test]
fn old_form_manifest_channel_only() {
    // 旧形 manifest（数组形 + 条目多余键 + 根级多余键 + 无 id
    // 条目）：主线拒绝、迁移通道归一为原生形。
    let bytes = zip_with_manifest(
        r#"{"version":1,"legacy":true,"attachments":[
            {"id":"a1","name":"x.png","type":"image/png","junk":1},
            {"name":"no-id.png","type":"image/png"},
            "garbage",
            {"id":"b2","name":"y.pdf"}
        ]}"#,
    );
    assert!(
        try_parse_collect(&bytes).is_err(),
        "mainline must reject array-form manifest"
    );
    let (pkg, stats) = parse_collect_migrated(&bytes);
    assert_eq!(stats.manifest_form_fixes, 1);
    assert_eq!(stats.manifest_entries_dropped, 2);
    // 根级 legacy 剥离 1 + a1 的 junk 剥离 1 + b2 缺 type 补 1
    assert_eq!(stats.manifest_fields_normalized, 3);
    let mut expected = BTreeMap::new();
    expected.insert(
        "a1".to_string(),
        AttachmentMeta {
            name: "x.png".to_string(),
            mime: "image/png".to_string(), ..Default::default() },
    );
    expected.insert(
        "b2".to_string(),
        AttachmentMeta {
            name: "y.pdf".to_string(),
            mime: String::new(), ..Default::default() },
    );
    assert_eq!(
        pkg.manifest,
        Manifest {
            version: 1,
            attachments: expected
        }
    );
    // 归一后可主线直读（原生形往返）。
    let out = write_zip_bytes(&pkg.backup, &pkg.manifest, &pkg.attachments);
    assert!(try_parse_collect(&out).is_ok());
}

fn zip_with_memos(memos_json: &str) -> Vec<u8> {
    let mut writer = zip::ZipWriter::new(std::io::Cursor::new(Vec::new()));
    let opts = zip::write::SimpleFileOptions::default()
        .compression_method(zip::CompressionMethod::Deflated);
    writer.start_file("memos.json", opts).unwrap();
    writer.write_all(memos_json.as_bytes()).unwrap();
    writer.start_file("manifest.json", opts).unwrap();
    writer
        .write_all(br#"{"version":1,"attachments":{}}"#)
        .unwrap();
    writer.finish().unwrap().into_inner()
}

#[test]
fn callout_rename_is_channel_only_and_export_is_native() {
    // 旧包：callout 变体分别以 kind / variant 旧名承载（§2.7）。
    let bytes = zip_with_memos(
        r#"{"version":2,"memos":[{"id":"m1",
            "createdAt":"2026-05-08T15:43:19.257Z",
            "updatedAt":"2026-05-08T15:43:19.257Z",
            "doc":[
                {"type":"callout","id":"c1","kind":"warning","children":[{"text":"a"}]},
                {"type":"callout","id":"c2","variant":"tip","children":[{"text":"b"}]},
                {"type":"callout","id":"c3","calloutType":"caution","children":[{"text":"c"}]}
            ]}]}"#,
    );
    // 主线直读：不改名（§2.2 类型化后旧名不再被模型承载——
    // 解析即忽略，主线无双读、无改名）——改名是迁移通道的
    // 独占职责；原生 calloutType 直读入类型化字段。
    let plain = parse_collect(&bytes);
    let d = &plain.backup.memos[0].doc;
    assert_eq!(d[0].callout_type, None, "kind must not be read by the mainline model");
    assert_eq!(d[1].callout_type, None, "variant must not be read by the mainline model");
    assert_eq!(d[2].callout_type.as_deref(), Some("caution"));
    // 通道读：改名完成，旧名零残留。
    let (pkg, stats) = parse_collect_migrated(&bytes);
    assert_eq!(stats.callout_moved, 2);
    assert_eq!(stats.callout_cleared, 0);
    let d = &pkg.backup.memos[0].doc;
    assert_eq!(d[0].callout_type.as_deref(), Some("warning"));
    assert_eq!(d[1].callout_type.as_deref(), Some("tip"));
    assert_eq!(d[2].callout_type.as_deref(), Some("caution"));
    for n in d {
        let v = serde_json::to_value(n).unwrap();
        assert!(v.get("kind").is_none(), "kind must not survive the channel");
        assert!(v.get("variant").is_none(), "variant must not survive the channel");
    }
    // 原生导出只出新名，且可主线直读（原生形往返）。
    let out = write_zip_bytes(&pkg.backup, &pkg.manifest, &pkg.attachments);
    let memos_json = String::from_utf8(zip_entry(&out, "memos.json")).unwrap();
    assert!(memos_json.contains(r#""calloutType":"warning""#));
    assert!(memos_json.contains(r#""calloutType":"tip""#));
    assert!(!memos_json.contains(r#""kind""#), "export must not carry old name: {memos_json}");
    assert!(!memos_json.contains(r#""variant""#), "export must not carry old name: {memos_json}");
    assert!(try_parse_collect(&out).is_ok());
}

// ---------- 无体积门 + 流式解析（fix_backup_zip_cap §六） ----------
// 背景：旧整包 50MiB 上限长在读侧，库长过 50MiB 后自产
// zip 回读被拒——桥写前快照全灭、用户备份只出不进。用
// 户裁定组（2026-11-29）：三限全删、无限制；防爆不靠
// 体积门、靠内存模型——解析增量读、附件经 sink 边解边
// 走、计账只记不拦。以下断言锁四件事：越旧整包限与越
// 旧三限的包两面（主线/迁移通道）可往返且计账如实；
// 损坏/残缺包仍被结构校验拒（校验未空心化）；附件流经
// sink 的增量形态（探针 sink 逐块拉流）；附件可边解边
// 落盘、包只带回路径（文件 sink 证据）。

const MIB: usize = 1024 * 1024;

/// 不可压缩字节（LCG 伪随机）：zip 体积 ≈ 原始体积，
/// 用来把「整包字节」单独顶过旧 50MiB 线而不碰解压总量。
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

fn package_zip(files: &BTreeMap<String, Vec<u8>>) -> Vec<u8> {
    let backup = BackupFile {
        version: 2,
        exported_at: None,
        memos: Vec::new(),
        avatars: None,
        seed_demo_backfilled: false,
        seed_mix_appended: false,
        seed_studio_appended: false,
    };
    let manifest = Manifest {
        version: 1,
        attachments: files
            .keys()
            .map(|id| {
                (
                    id.clone(),
                    AttachmentMeta {
                        name: format!("{id}.bin"),
                        mime: "application/octet-stream".to_string(),
                        ..Default::default()
                    },
                )
            })
            .collect(),
    };
    write_zip_bytes(&backup, &manifest, files)
}

#[test]
fn zip_over_old_50mib_cap_roundtrips() {
    // 3 × 18MiB 不可压缩附件：整包 ≈54MiB 越旧整包线——
    // 旧读侧实现在此 TooLarge，现两面均可回读、逐字节等。
    let mut files = BTreeMap::new();
    for i in 0..3 {
        files.insert(format!("big{i}"), noise_bytes(18 * MIB, 0x5eed + i));
    }
    let bytes = package_zip(&files);
    assert!(
        bytes.len() > 50 * MIB,
        "fixture must exceed the old cap: {}",
        bytes.len()
    );
    let pkg = parse_collect(&bytes);
    assert_eq!(pkg.attachments, files);
    assert_eq!(pkg.stats.attachment_bytes, 54 * MIB as u64);
    assert_eq!(pkg.stats.attachments, 3);
    let (pkg2, _) = parse_collect_migrated(&bytes);
    assert_eq!(pkg2.attachments, files);
}

#[test]
fn over_old_limits_roundtrip_all_faces() {
    // 旧三限超限三形（单文件 51MiB / 条目 3001 / 解压总量
    // 205MiB）：裁定后主线与迁移通道均可读回、内容逐值
    // 等、计账如实——无任何体积拒绝分支残存。
    let mut files = BTreeMap::new();
    files.insert("huge".to_string(), vec![3u8; 51 * MIB]);
    let bytes = package_zip(&files);
    assert_eq!(parse_collect(&bytes).attachments, files);
    assert_eq!(parse_collect_migrated(&bytes).0.attachments, files);

    let files: BTreeMap<String, Vec<u8>> = (0..3001)
        .map(|i| (format!("t{i}"), vec![7u8]))
        .collect();
    let bytes = package_zip(&files);
    let pkg = parse_collect(&bytes);
    assert_eq!(pkg.attachments.len(), 3001);
    assert_eq!(pkg.attachments, files);
    // 计账：条目总数 = 附件 3001 + memos/manifest 两条。
    assert_eq!(pkg.stats.entries, 3003);
    assert_eq!(pkg.stats.attachments, 3001);
    assert_eq!(parse_collect_migrated(&bytes).0.attachments.len(), 3001);

    let files: BTreeMap<String, Vec<u8>> = (0..5)
        .map(|i| (format!("z{i}"), vec![0u8; 41 * MIB]))
        .collect();
    let bytes = package_zip(&files);
    let pkg = parse_collect(&bytes);
    assert_eq!(pkg.attachments, files);
    assert_eq!(pkg.stats.attachment_bytes, 205 * MIB as u64);
    assert!(pkg.stats.expanded_bytes > 205 * MIB as u64);
    assert_eq!(parse_collect_migrated(&bytes).0.attachments, files);
}

fn find_subslice(haystack: &[u8], needle: &[u8]) -> Option<usize> {
    haystack
        .windows(needle.len())
        .position(|w| w == needle)
}

#[test]
fn corrupt_and_incomplete_packages_still_rejected() {
    // 无体积门不等于校验空心化：非 zip 字节、缺必备条
    // 目、附件数据中途损坏（CRC 不符）三形仍被结构校验
    // 拒——且与 sink 无关（计数 sink 同拒）。
    assert!(try_parse_collect(b"this is not a zip").is_err());
    assert!(try_parse_collect_migrated(b"this is not a zip").is_err());

    // 缺 manifest.json：错误须点名缺失条目。
    let mut writer = zip::ZipWriter::new(Cursor::new(Vec::new()));
    let opts = zip::write::SimpleFileOptions::default()
        .compression_method(zip::CompressionMethod::Deflated);
    writer.start_file("memos.json", opts).unwrap();
    writer
        .write_all(br#"{"version":2,"memos":[]}"#)
        .unwrap();
    let bytes = writer.finish().unwrap().into_inner();
    let err = try_parse_collect(&bytes).unwrap_err().to_string();
    assert!(err.contains("manifest.json"), "missing entry named: {err}");

    // 附件 Stored 直存后翻转一字节：读尽时 CRC 校验报错。
    let payload = noise_bytes(64 * 1024, 0xbeef);
    let mut writer = zip::ZipWriter::new(Cursor::new(Vec::new()));
    let stored = zip::write::SimpleFileOptions::default()
        .compression_method(zip::CompressionMethod::Stored);
    writer.start_file("memos.json", opts).unwrap();
    writer
        .write_all(br#"{"version":2,"memos":[]}"#)
        .unwrap();
    writer.start_file("manifest.json", opts).unwrap();
    writer
        .write_all(br#"{"version":1,"attachments":{}}"#)
        .unwrap();
    writer.start_file("attachments/a1", stored).unwrap();
    writer.write_all(&payload).unwrap();
    let mut bytes = writer.finish().unwrap().into_inner();
    let pos = find_subslice(&bytes, &payload[..256])
        .expect("stored payload must be locatable in the zip");
    bytes[pos + 128] ^= 0xFF;
    assert!(
        try_parse_collect(&bytes).is_err(),
        "crc-corrupt attachment must be rejected"
    );
    let mut sink = CountingSink::default();
    assert!(
        read_backup_zip_from(Cursor::new(&bytes), &mut sink).is_err(),
        "counting sink face must reject crc corruption too"
    );
}

/// 探针 sink：不留字节，只记被拉流的次数与总量，交回计
/// 数句柄——证解码流是逐块过 sink 的（增量），且包带回
/// 的是句柄而非字节（句柄类型即结构证据）。
#[derive(Default)]
struct ProbeSink {
    reads: usize,
    total: u64,
}

impl AttachmentSink for ProbeSink {
    type Output = u64;
    fn store(
        &mut self,
        _id: &str,
        reader: &mut dyn Read,
    ) -> Result<u64, BackupZipError> {
        let mut n = 0u64;
        let mut buf = [0u8; 8192];
        loop {
            let r = reader.read(&mut buf)?;
            if r == 0 {
                break;
            }
            self.reads += 1;
            n += r as u64;
        }
        self.total += n;
        Ok(n)
    }
}

#[test]
fn parse_pulls_attachments_through_sink_incrementally() {
    let mut files = BTreeMap::new();
    files.insert("big".to_string(), noise_bytes(4 * MIB, 0x5eed));
    let bytes = package_zip(&files);
    let mut probe = ProbeSink::default();
    let pkg = read_backup_zip_from(Cursor::new(&bytes), &mut probe).unwrap();
    assert_eq!(probe.total, 4 * MIB as u64);
    assert!(
        probe.reads > 100,
        "stream must be pulled in chunks, got {} reads",
        probe.reads
    );
    // 包交回的是计数句柄（u64），不含附件字节——类型即证据。
    assert_eq!(pkg.attachments["big"], 4 * MIB as u64);
    assert_eq!(pkg.stats.attachment_bytes, 4 * MIB as u64);
}

/// 文件 sink（与 storage 暂存 sink 同形）：附件边解边落
/// 盘、包只带回路径。
struct FileSink {
    dir: PathBuf,
    n: usize,
}

impl AttachmentSink for FileSink {
    type Output = PathBuf;
    fn store(
        &mut self,
        _id: &str,
        reader: &mut dyn Read,
    ) -> Result<PathBuf, BackupZipError> {
        let path = self.dir.join(format!("att-{}", self.n));
        self.n += 1;
        let mut f = std::fs::File::create(&path)?;
        std::io::copy(reader, &mut f)?;
        Ok(path)
    }
}

#[test]
fn parse_stages_attachments_to_files() {
    // 暂存目录落在盘上（target 下），不走 /tmp tmpfs。
    let dir = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
        .join("../../target/test-core-staging")
        .join(format!("run-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let mut files = BTreeMap::new();
    files.insert("a".to_string(), noise_bytes(2 * MIB, 0xa));
    files.insert("b".to_string(), noise_bytes(3 * MIB, 0xb));
    let bytes = package_zip(&files);
    let mut sink = FileSink {
        dir: dir.clone(),
        n: 0,
    };
    let pkg = read_backup_zip_from(Cursor::new(&bytes), &mut sink).unwrap();
    assert_eq!(pkg.attachments.len(), 2);
    for (id, path) in &pkg.attachments {
        let meta = std::fs::metadata(path).unwrap();
        assert_eq!(
            meta.len(),
            files[id].len() as u64,
            "staged size for {id}"
        );
        assert_eq!(
            std::fs::read(path).unwrap(),
            files[id],
            "staged bytes for {id}"
        );
    }
    std::fs::remove_dir_all(&dir).ok();
}

/// 手工组包（覆盖校验专用）：manifest 声明集与附件条
/// 目集由参数独立控制，便于制造声明/实有不一致的包。
fn build_zip(declared: &[&str], entries: &[&str]) -> Vec<u8> {
    let mut writer = zip::ZipWriter::new(Cursor::new(Vec::new()));
    let opts = zip::write::SimpleFileOptions::default()
        .compression_method(zip::CompressionMethod::Deflated);
    writer.start_file("memos.json", opts).unwrap();
    writer
        .write_all(br#"{"version":2,"memos":[]}"#)
        .unwrap();
    let declared_json: Vec<String> = declared
        .iter()
        .map(|id| format!(r#""{id}":{{"name":"{id}.bin","type":""}}"#))
        .collect();
    let manifest = format!(
        r#"{{"version":1,"attachments":{{{}}}}}"#,
        declared_json.join(",")
    );
    writer.start_file("manifest.json", opts).unwrap();
    writer.write_all(manifest.as_bytes()).unwrap();
    for id in entries {
        writer.start_file(format!("attachments/{id}"), opts).unwrap();
        writer.write_all(format!("bytes-{id}").as_bytes()).unwrap();
    }
    writer.finish().unwrap().into_inner()
}

#[test]
fn missing_declared_attachment_is_counted_and_gated() {
    // manifest 声明 a1+a2、包内只有 a1 条目：解析本身
    // 成功（只读消费方仍可计账），缺口逐 id 落包，
    // require_complete 整包拒绝并点名缺失 id。
    let bytes = build_zip(&["a1", "a2"], &["a1"]);
    let pkg = parse_collect(&bytes);
    assert_eq!(pkg.missing_attachments, vec!["a2".to_string()]);
    assert_eq!(pkg.stats.missing_attachments, 1);
    assert_eq!(pkg.stats.attachments, 1);
    let err = pkg.require_complete().unwrap_err();
    assert!(
        matches!(&err, BackupZipError::IncompleteAttachments(ids) if ids == &vec!["a2".to_string()]),
        "gate error must name missing ids: {err}"
    );
    assert!(err.to_string().contains("a2"), "display names id: {err}");

    // 迁移通道同口径（用户导入的唯一入口）。
    let (mpkg, _) = parse_collect_migrated(&bytes);
    assert_eq!(mpkg.missing_attachments, vec!["a2".to_string()]);
    assert!(mpkg.require_complete().is_err());
}

#[test]
fn undeclared_extra_entry_is_not_a_gap() {
    // 方向单向：ZIP 里多出未声明条目不算缺口（照常收
    // 录）；声明全有条目时覆盖门通过。
    let bytes = build_zip(&["a1"], &["a1", "extra"]);
    let pkg = parse_collect(&bytes);
    assert!(pkg.missing_attachments.is_empty());
    assert_eq!(pkg.attachments.len(), 2);
    pkg.require_complete().unwrap();

    // 空声明空条目：完整。
    let pkg = parse_collect(&build_zip(&[], &[]));
    assert!(pkg.missing_attachments.is_empty());
    pkg.require_complete().unwrap();
}

/// 生成器来源：附件字节不物化——open 交回一个按需产
/// 字节的读流（LCG 噪声按 64KiB 块现产），组装侧逐块
/// 拉流。写出的包经现行读链回读须逐字节等。
struct GenSource {
    specs: Vec<(String, usize, u64)>,
}

struct GenReader {
    left: usize,
    state: u64,
    chunk: Cursor<Vec<u8>>,
}

impl Read for GenReader {
    fn read(&mut self, buf: &mut [u8]) -> std::io::Result<usize> {
        if self.chunk.position() >= self.chunk.get_ref().len() as u64 {
            if self.left == 0 {
                return Ok(0);
            }
            let n = self.left.min(64 * 1024);
            let mut data = Vec::with_capacity(n);
            while data.len() < n {
                self.state = self
                    .state
                    .wrapping_mul(6364136223846793005)
                    .wrapping_add(1442695040888963407);
                data.extend_from_slice(&(self.state >> 11).to_le_bytes());
            }
            data.truncate(n);
            self.left -= n;
            self.chunk = Cursor::new(data);
        }
        self.chunk.read(buf)
    }
}

impl moment_core::AttachmentSource for GenSource {
    fn ids(&self) -> Vec<String> {
        self.specs.iter().map(|(id, _, _)| id.clone()).collect()
    }

    fn open(
        &mut self,
        id: &str,
    ) -> Result<Box<dyn Read + '_>, BackupZipError> {
        let (_, size, seed) = self
            .specs
            .iter()
            .find(|(i, _, _)| i == id)
            .expect("gen source id must exist");
        Ok(Box::new(GenReader {
            left: *size,
            state: *seed,
            chunk: Cursor::new(Vec::new()),
        }))
    }
}

fn zip_entry_names(bytes: &[u8]) -> Vec<String> {
    let mut archive = zip::ZipArchive::new(Cursor::new(bytes)).unwrap();
    (0..archive.len())
        .map(|i| archive.by_index(i).unwrap().name().to_string())
        .collect()
}

#[test]
fn streaming_write_from_generated_source_roundtrips() {
    // 16MiB 虚拟附件从不物化为 Vec：来源只记 (id, 大
    // 小, 种子)，字节由读流现产；回读比对以同法现产的
    // 期望字节逐值核。
    let backup = BackupFile {
        version: 2,
        exported_at: None,
        memos: Vec::new(),
        avatars: None,
        seed_demo_backfilled: false,
        seed_mix_appended: false,
        seed_studio_appended: false,
    };
    let mut meta = BTreeMap::new();
    meta.insert(
        "gen-a".to_string(),
        AttachmentMeta {
            name: "gen-a.bin".to_string(),
            mime: "application/octet-stream".to_string(), ..Default::default() },
    );
    let manifest = Manifest {
        version: 1,
        attachments: meta,
    };
    let mut source = GenSource {
        specs: vec![("gen-a".to_string(), 16 * MIB, 0x6e1a)],
    };
    let out = write_backup_zip_to(
        Cursor::new(Vec::new()),
        &backup,
        &manifest,
        Some("[{\"id\":\"bad-1\"}]"),
        &mut source,
    )
    .unwrap()
    .into_inner();
    // 条目序锁：memos → manifest → quarantine → 附件。
    assert_eq!(
        zip_entry_names(&out),
        vec![
            "memos.json".to_string(),
            "manifest.json".to_string(),
            "quarantine.json".to_string(),
            "attachments/gen-a".to_string(),
        ]
    );
    let pkg = parse_collect(&out);
    assert_eq!(pkg.attachments["gen-a"], noise_bytes(16 * MIB, 0x6e1a));
    assert_eq!(pkg.stats.attachment_bytes, 16 * MIB as u64);
}

#[test]
fn streaming_write_to_file_target_roundtrips() {
    // 文件目标（storage 导出落点同形）：组装器直落盘，
    // 回读逐值等；无隔离区时条目序无 quarantine 段。
    let dir = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
        .join("../../target/test-core-streamwrite")
        .join(format!("run-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let path = dir.join("out.zip");
    let backup = BackupFile {
        version: 2,
        exported_at: None,
        memos: Vec::new(),
        avatars: None,
        seed_demo_backfilled: false,
        seed_mix_appended: false,
        seed_studio_appended: false,
    };
    let manifest = Manifest {
        version: 1,
        attachments: BTreeMap::new(),
    };
    let mut files = BTreeMap::new();
    files.insert("f1".to_string(), noise_bytes(1024 * 1024, 0xf1));
    let file = std::fs::File::create(&path).unwrap();
    write_backup_zip_to(file, &backup, &manifest, None, &mut files).unwrap();
    let bytes = std::fs::read(&path).unwrap();
    assert_eq!(
        zip_entry_names(&bytes),
        vec![
            "memos.json".to_string(),
            "manifest.json".to_string(),
            "attachments/f1".to_string(),
        ]
    );
    let pkg = parse_collect(&bytes);
    assert_eq!(pkg.attachments, files);
    std::fs::remove_dir_all(&dir).ok();
}

#[test]
fn real_backup_zip_roundtrip() {
    check_roundtrip("real_backup.zip");
}

#[test]
fn flutter_export_zip_roundtrip() {
    check_roundtrip("flutter_export.zip");
}

#[test]
fn chunked_attachment_write_roundtrips() {
    // 任务36 分块喂入口（Web Blob stream 逐块推入）：
    // 任意块界（含空块/1B/跨 MiB）组包后回读附件逐
    // 字节等；负对照：少喂一字节回读必不等。
    let big = noise_bytes(2 * MIB + 123, 0xabcd);
    let backup = BackupFile {
        version: 2,
        exported_at: None,
        memos: Vec::new(),
        avatars: None,
        seed_demo_backfilled: false,
        seed_mix_appended: false,
        seed_studio_appended: false,
    };
    let manifest = Manifest {
        version: 1,
        attachments: [(
            "big".to_string(),
            AttachmentMeta {
                name: "big.bin".to_string(),
                mime: "application/octet-stream".to_string(),
                ..Default::default()
            },
        )]
        .into_iter()
        .collect(),
    };
    let build = |data: &[u8]| {
        let mut writer =
            BackupZipWriter::new(Cursor::new(Vec::new()), &backup, &manifest, None)
                .unwrap();
        writer.begin_attachment("big").unwrap();
        let mut off = 0usize;
        for step in [0usize, 1, 65_536, 3, MIB, 7] {
            let end = (off + step).min(data.len());
            writer.write_attachment_chunk(&data[off..end]).unwrap();
            off = end;
        }
        writer.write_attachment_chunk(&data[off..]).unwrap();
        writer.finish().unwrap().into_inner()
    };
    let pkg = parse_collect(&build(&big));
    assert_eq!(pkg.attachments.get("big"), Some(&big));
    let short = parse_collect(&build(&big[..big.len() - 1]));
    assert_ne!(short.attachments.get("big"), Some(&big));
}

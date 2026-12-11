//! 阶段二存储 API 门禁：差量同步（sync_library）、单行
//! 更新/删除（upsert_memo/remove_memo）、整库替换
//! （replace_library）、逐篇哈希对账（memo_hashes /
//! library_hash）、开库整库重归一（renormalize_library）、
//! 字节导入（import_backup_bytes）。全部程序化造数，不
//! 依赖仓库外样本。

use moment_core::{BackupFile, Memo};
use moment_storage::{fnv1a_64, library_hash, Store, NORMALIZE_VERSION};
use serde_json::json;

fn memo(id: &str, text: &str, updated: &str) -> Memo {
    serde_json::from_value(json!({
        "id": id,
        "title": format!("标题{id}"),
        "createdAt": "2026-01-02T03:04:05.000Z",
        "updatedAt": updated,
        "doc": [
            { "type": "paragraph", "id": format!("{id}-p1"),
              "children": [{ "text": text }] }
        ]
    }))
    .unwrap()
}

fn backup(memos: Vec<Memo>) -> BackupFile {
    BackupFile { version: 2, exported_at: None, memos, avatars: None, seed_demo_backfilled: false, seed_mix_appended: false, seed_studio_appended: false }
}

#[test]
fn sync_library_diff_semantics() {
    let mut store = Store::open_in_memory().unwrap();
    let a = memo("s-a", "第一篇正文苇岸", "2026-01-02T03:04:05.000Z");
    let b = memo("s-b", "第二篇正文", "2026-01-03T03:04:05.000Z");
    let stats = store.sync_library(&backup(vec![a.clone(), b.clone()]), &[]).unwrap();
    assert_eq!(stats.upserted, 2);
    assert_eq!(stats.deleted, 0);
    assert_eq!(store.memo_count().unwrap(), 2);

    // 无变化再同步：全部 unchanged、零写入。
    let stats = store.sync_library(&backup(vec![a.clone(), b.clone()]), &[]).unwrap();
    assert_eq!(stats.unchanged, 2);
    assert_eq!(stats.upserted, 0);

    // 改一篇、删一篇、加一篇。
    let a2 = memo("s-a", "第一篇正文改稿", "2026-01-05T03:04:05.000Z");
    let c = memo("s-c", "第三篇正文", "2026-01-06T03:04:05.000Z");
    let stats = store.sync_library(&backup(vec![a2, c]), &[]).unwrap();
    assert_eq!(stats.upserted, 2);
    assert_eq!(stats.deleted, 1);
    assert_eq!(store.memo_count().unwrap(), 2);
    // FTS 跟随差量：新词命中、被删篇词不命中。
    let hits = store.search("改稿").unwrap();
    assert_eq!(hits, vec!["s-a".to_string()]);
    let hits = store.search("第二篇正文").unwrap();
    assert!(hits.is_empty(), "deleted memo must not hit FTS: {hits:?}");
    // 归一版本戳已落。
    assert_eq!(
        store.get_meta("normalize_version").unwrap().as_deref(),
        Some(NORMALIZE_VERSION.to_string().as_str())
    );
}

#[test]
fn upsert_and_remove_single_row() {
    let mut store = Store::open_in_memory().unwrap();
    let a = memo("u-a", "单行甲", "2026-01-02T03:04:05.000Z");
    store.upsert_memo(&a).unwrap();
    assert_eq!(store.memo_count().unwrap(), 1);
    let a2 = memo("u-a", "单行甲改", "2026-01-03T03:04:05.000Z");
    store.upsert_memo(&a2).unwrap();
    assert_eq!(store.memo_count().unwrap(), 1);
    assert_eq!(store.search("单行甲改").unwrap(), vec!["u-a".to_string()]);
    store.remove_memo("u-a").unwrap();
    assert_eq!(store.memo_count().unwrap(), 0);
    assert!(store.search("单行甲改").unwrap().is_empty());
}

#[test]
fn replace_library_and_hash_reconcile() {
    let mut store = Store::open_in_memory().unwrap();
    let memos = vec![
        memo("r-a", "对账甲篇", "2026-01-02T03:04:05.000Z"),
        memo("r-b", "对账乙篇", "2026-01-03T03:04:05.000Z"),
    ];
    store
        .replace_library(
            &backup(memos.clone()),
            Some("{\"version\":1,\"attachments\":{}}"),
            &[("migration_stamp", "{\"memos\":2}")],
        )
        .unwrap();
    // 逐篇哈希与独立复算一致（对账口径）。
    let hashes = store.memo_hashes().unwrap();
    assert_eq!(hashes.len(), 2);
    for m in &memos {
        let expect = fnv1a_64(serde_json::to_string(m).unwrap().as_bytes());
        let got = hashes.iter().find(|(id, _)| id == &m.id.to_string()).unwrap().1;
        assert_eq!(got, expect);
    }
    let agg = library_hash(&hashes);
    assert_ne!(agg, 0);
    assert_eq!(
        store.get_meta("migration_stamp").unwrap().as_deref(),
        Some("{\"memos\":2}")
    );
    // 替换为更小库：旧篇消失。
    store
        .replace_library(&backup(vec![memos[0].clone()]), None, &[])
        .unwrap();
    assert_eq!(store.memo_count().unwrap(), 1);
}

#[test]
fn renormalize_upgrades_stale_version() {
    let mut store = Store::open_in_memory().unwrap();
    // 以旧形态直接落库（毫秒时间戳），戳置 0 模拟未归一存量。
    let old: Memo = serde_json::from_value(json!({
        "id": "n-a",
        "createdAt": "2026-01-02T03:04:05.000Z",
        "updatedAt": "2026-01-02T03:04:05.000Z",
        "doc": [{ "type": "paragraph", "id": "n-p1", "children": [{ "text": "归一前" }] }]
    }))
    .unwrap();
    store.upsert_memo(&old).unwrap();
    store.set_meta("normalize_version", "0").unwrap();
    // 现行版本即为 1 且该篇已是原生形：归一无变更、只升戳。
    let outcome = store.renormalize_library().unwrap();
    assert_eq!(outcome.changes, 0);
    assert_eq!(outcome.quarantined, 0);
    assert_eq!(
        store.get_meta("normalize_version").unwrap().as_deref(),
        Some(NORMALIZE_VERSION.to_string().as_str())
    );
    // 已是现行版本：直接返回 0。
    assert_eq!(store.renormalize_library().unwrap().changes, 0);
}

#[test]
fn import_backup_bytes_no_attachments_mode() {
    let (pkg_backup, manifest, files) = {
        let backup: BackupFile = serde_json::from_value(json!({
            "version": 2,
            "memos": [{
                "id": "z-a",
                "createdAt": "2026-01-02T03:04:05.000Z",
                "updatedAt": "2026-01-02T03:04:05.000Z",
                "doc": [{ "type": "paragraph", "id": "z-p1",
                          "children": [{ "text": "字节导入篇" }] }]
            }]
        }))
        .unwrap();
        let manifest = moment_core::Manifest { version: 1, attachments: Default::default() };
        let mut files = std::collections::BTreeMap::new();
        files.insert("att-1".to_string(), vec![1u8, 2, 3]);
        (backup, manifest, files)
    };
    let mut files = files;
    let bytes = moment_core::write_backup_zip_to(
        std::io::Cursor::new(Vec::new()),
        &pkg_backup,
        &manifest,
        None,
        &mut files,
    )
    .unwrap()
    .into_inner();
    let mut store = Store::open_in_memory().unwrap();
    let (stats, _mig) = store.import_backup_bytes(&bytes, false).unwrap();
    assert_eq!(stats.memos, 1);
    assert_eq!(stats.attachments, 1);
    // 不入 BLOB 口径：附件表为空，备忘在库。
    assert_eq!(store.attachment_count().unwrap(), 0);
    assert_eq!(store.memo_count().unwrap(), 1);
    // 入 BLOB 口径对照。
    let (stats2, _) = store.import_backup_bytes(&bytes, true).unwrap();
    assert_eq!(stats2.attachments, 1);
    assert_eq!(store.attachment_count().unwrap(), 1);
}

#[test]
fn stamped_sync_and_replace_are_atomic() {
    // F8（audit_perf_data_20261130）：库级戳记
    // （has_library/纪元）随 sync/replace 同一事
    // 务落盘——一笔到位，不存在「内容已落、戳记
    // 未盖」的中间态。
    let mut store = Store::open_in_memory().unwrap();
    let a = memo("t-a", "盖戳篇", "2026-01-02T03:04:05.000Z");
    store
        .sync_library(
            &backup(vec![a.clone()]),
            &[("has_library", "1"), ("library_epoch", "1")],
        )
        .unwrap();
    assert_eq!(store.memo_count().unwrap(), 1);
    assert_eq!(store.get_meta("has_library").unwrap().as_deref(), Some("1"));
    assert_eq!(
        store.get_meta("library_epoch").unwrap().as_deref(),
        Some("1")
    );

    // replace 同口径：一笔调用后数据与戳记同时
    // 到位（insert_memo 为 INSERT OR REPLACE、
    // 公开 API 无确定性中途失败注入点，整笔回滚
    // 由单事务构造保证，此处锁一笔到位语义）。
    store
        .replace_library(
            &backup(vec![memo("t-b", "换库篇", "2026-01-03T03:04:05.000Z")]),
            None,
            &[("has_library", "1"), ("library_epoch", "2")],
        )
        .unwrap();
    assert_eq!(store.memo_count().unwrap(), 1);
    assert_eq!(
        store.get_meta("library_epoch").unwrap().as_deref(),
        Some("2")
    );
    let titles: Vec<String> = store
        .list_memos()
        .unwrap()
        .iter()
        .map(|m| m.title.clone().unwrap_or_default())
        .collect();
    assert_eq!(titles, vec!["标题t-b".to_string()]);
}

#[test]
fn export_backup_lands_atomically() {
    // F9（audit_perf_data_20261130）：导出经同目
    // 录 .tmp + rename 落盘——最终路径恒是整包，
    // 写半被杀不再留同名残包占保留名额。
    let mut store = Store::open_in_memory().unwrap();
    store
        .sync_library(
            &backup(vec![memo("x-a", "导出篇", "2026-01-02T03:04:05.000Z")]),
            &[],
        )
        .unwrap();
    let dir = std::env::temp_dir()
        .join(format!("moment-export-test-{}", std::process::id()));
    std::fs::create_dir_all(&dir).unwrap();
    let out = dir.join("此刻备份_2026-01-02-030405.zip");
    // 最终路径先放一份残包（旧形态写半被杀的留痕）。
    std::fs::write(&out, b"half-written garbage").unwrap();
    store.export_backup(&out).unwrap();
    // 最终包整包可读回（残包已被整包替换）。
    let bytes = std::fs::read(&out).unwrap();
    let mut store2 = Store::open_in_memory().unwrap();
    let (stats, _) = store2.import_backup_bytes(&bytes, false).unwrap();
    assert_eq!(stats.memos, 1);
    // tmp 不留盘、且不入「前缀 + .zip」保留名序。
    assert!(!dir.join("此刻备份_2026-01-02-030405.zip.tmp").exists());
    std::fs::remove_dir_all(&dir).ok();
}

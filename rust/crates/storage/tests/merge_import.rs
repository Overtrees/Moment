//! 合并导入端到端断言（P-05）：对账（篇数/附件
//! 数/逐篇内容/清单）、冲突夹具（原篇保留 + 副本
//! 带标记）、回滚（预览后取消零变更）、重复合并
//! 幂等、空库合并的种子收口。四维口径：完整性
//! （不丢不串不外加）由逐项对账锁；准确性由冲突
//! 保留现库 + 附件字节冲突保留现库锁。

use std::collections::BTreeMap;
use std::path::PathBuf;

use moment_core::{AttachmentMeta, BackupFile, Id, Manifest, Memo, Node, Timestamp};
use moment_storage::Store;

const SUFFIX: &str = "（来自备份）";

fn memo(id: &str, title: &str, body: &str) -> Memo {
    Memo {
        id: Id(id.to_string()),
        title: Some(title.to_string()),
        created_at: Timestamp("2026-01-01T00:00:00.000Z".to_string()),
        updated_at: Timestamp("2026-01-01T00:00:00.000Z".to_string()),
        doc: vec![Node {
            text: Some(body.to_string()),
            ..Default::default()
        }],
        ..Default::default()
    }
}

fn package(
    memos: Vec<Memo>,
    atts: Vec<(&str, &str, Vec<u8>)>,
) -> Vec<u8> {
    let backup = BackupFile {
        version: 2,
        exported_at: None,
        memos,
        avatars: None,
        seed_demo_backfilled: false,
        seed_mix_appended: false,
        seed_studio_appended: false,
    };
    let mut meta = BTreeMap::new();
    let mut files = BTreeMap::new();
    for (id, name, bytes) in atts {
        meta.insert(
            id.to_string(),
            AttachmentMeta {
                name: name.to_string(),
                mime: "application/octet-stream".to_string(), ..Default::default() },
        );
        files.insert(id.to_string(), bytes);
    }
    let manifest = Manifest {
        version: 1,
        attachments: meta,
    };
    // 流式写出单点（主干合并批：整包 API 已退役）
    moment_core::write_backup_zip_to(
        std::io::Cursor::new(Vec::new()),
        &backup,
        &manifest,
        None,
        &mut files,
    )
    .unwrap()
    .into_inner()
}

fn tmp_zip(tag: &str, bytes: &[u8]) -> PathBuf {
    // 每次调用独立目录：本文件四条测试在同一二进
    // 制内并行（同 pid），共用固定目录会互覆写
    // pkg.zip——读方撞上半截包即 UnexpectedEof
    // （全量负载下实证、单跑彩票式漏过）。
    static SEQ: std::sync::atomic::AtomicU64 =
        std::sync::atomic::AtomicU64::new(0);
    let seq = SEQ.fetch_add(1, std::sync::atomic::Ordering::SeqCst);
    let dir = std::env::temp_dir().join(format!(
        "moment-merge-import-{tag}-{}-{seq}",
        std::process::id()
    ));
    std::fs::create_dir_all(&dir).unwrap();
    let path = dir.join("pkg.zip");
    std::fs::write(&path, bytes).unwrap();
    path
}

/// 现库夹具：同篇 m-same、冲突篇 m-conf、附件
/// att-dup（同字节）+ att-conf（将冲突字节）。
fn current_store() -> Store {
    let mut store = Store::open_in_memory().unwrap();
    let bytes = package(
        vec![
            memo("m-same", "相同篇", "same body"),
            memo("m-conf", "冲突篇", "current body"),
        ],
        vec![
            ("att-dup", "dup.bin", b"DUP".to_vec()),
            ("att-conf", "cur.bin", b"CURRENT".to_vec()),
        ],
    );
    store.import_backup_bytes(&bytes, true).unwrap();
    store
}

/// 备份夹具：m-same 相同、m-conf 异内容、m-new
/// 新增；att-dup 同字节、att-conf 异字节、
/// att-new 新附件。
fn incoming_zip() -> PathBuf {
    let bytes = package(
        vec![
            memo("m-same", "相同篇", "same body"),
            memo("m-conf", "冲突篇", "backup body"),
            memo("m-new", "新增篇", "new body"),
        ],
        vec![
            ("att-dup", "dup.bin", b"DUP".to_vec()),
            ("att-conf", "bak.bin", b"BACKUP!".to_vec()),
            ("att-new", "new.bin", b"NEW".to_vec()),
        ],
    );
    tmp_zip("incoming", &bytes)
}

fn memo_by_id(store: &Store, id: &str) -> Memo {
    store
        .list_memos()
        .unwrap()
        .into_iter()
        .find(|m| m.id.to_string() == id)
        .unwrap_or_else(|| panic!("memo {id} missing"))
}

#[test]
fn merge_reconciles_counts_contents_and_manifest() {
    let mut store = current_store();
    let zip = incoming_zip();
    let hash_before = store.library_hash().unwrap();

    let (preview, _mig) = store.preview_merge_backup(&zip, SUFFIX).unwrap();
    assert_eq!(preview.new_memos.len(), 1);
    assert_eq!(preview.new_memos[0].id, "m-new");
    assert_eq!(preview.identical_count, 1);
    assert_eq!(preview.conflicts.len(), 1);
    assert_eq!(preview.conflicts[0].id, "m-conf");
    assert_eq!(
        preview.conflicts[0].copy_title.as_deref(),
        Some("冲突篇（来自备份）")
    );
    assert_eq!(preview.new_attachment_ids, vec!["att-new".to_string()]);
    assert_eq!(preview.duplicate_attachment_count, 1);
    assert_eq!(
        preview.conflicting_attachment_ids,
        vec!["att-conf".to_string()]
    );
    // 预览只读：库哈希零变更。
    assert_eq!(store.library_hash().unwrap(), hash_before);
    assert!(store.has_pending_merge());

    let (stats, _mig) = store.apply_merge_backup().unwrap();
    assert_eq!(stats.added, 1);
    assert_eq!(stats.identical, 1);
    assert_eq!(stats.copies, 1);
    assert_eq!(stats.attachments_added, 1);
    assert_eq!(stats.attachments_duplicate, 1);
    assert_eq!(stats.attachments_conflicting, 1);
    assert!(!store.has_pending_merge());

    // 对账：篇数 2 + 新增 1 + 副本 1 = 4；附件 3。
    assert_eq!(store.memo_count().unwrap(), 4);
    assert_eq!(store.attachment_ids().unwrap().len(), 3);
    // 冲突篇保留现库内容逐值不动。
    let conf = memo_by_id(&store, "m-conf");
    assert_eq!(conf.doc[0].text.as_deref(), Some("current body"));
    assert_eq!(conf.title.as_deref(), Some("冲突篇"));
    // 副本带来源标记标题、正文为备份版。
    let copy_id = preview.conflicts[0].copy_id.clone();
    let copy = memo_by_id(&store, &copy_id);
    assert_eq!(copy.title.as_deref(), Some("冲突篇（来自备份）"));
    assert_eq!(copy.doc[0].text.as_deref(), Some("backup body"));
    // 附件字节冲突保留现库；新附件并入；同字节不重复。
    assert_eq!(
        store.attachment_data("att-conf").unwrap().as_deref(),
        Some(b"CURRENT".as_slice())
    );
    assert_eq!(
        store.attachment_data("att-new").unwrap().as_deref(),
        Some(b"NEW".as_slice())
    );
    assert_eq!(
        store.attachment_data("att-dup").unwrap().as_deref(),
        Some(b"DUP".as_slice())
    );
    // 清单：新附件登记、冲突附件保留现库条目名。
    let manifest_raw = store.get_meta("manifest_json").unwrap().unwrap();
    let manifest = moment_core::manifest_parse_lenient(&manifest_raw).unwrap();
    assert_eq!(manifest.attachments.len(), 3);
    assert_eq!(manifest.attachments["att-new"].name, "new.bin");
    assert_eq!(manifest.attachments["att-conf"].name, "cur.bin");
    // 合并确实改变了库（哈希与合并前不同）。
    assert_ne!(store.library_hash().unwrap(), hash_before);
}

#[test]
fn preview_then_cancel_leaves_library_untouched() {
    let mut store = current_store();
    let zip = incoming_zip();
    let hash_before = store.library_hash().unwrap();
    let count_before = store.memo_count().unwrap();
    let atts_before = store.attachment_ids().unwrap();

    let (_preview, _mig) = store.preview_merge_backup(&zip, SUFFIX).unwrap();
    store.cancel_merge_backup();

    assert!(!store.has_pending_merge());
    assert_eq!(store.library_hash().unwrap(), hash_before);
    assert_eq!(store.memo_count().unwrap(), count_before);
    assert_eq!(store.attachment_ids().unwrap(), atts_before);
    // 取消后 apply 如实报错，不静默落库。
    assert!(store.apply_merge_backup().is_err());
    assert_eq!(store.library_hash().unwrap(), hash_before);
}

#[test]
fn remerge_same_package_is_noop() {
    let mut store = current_store();
    let zip = incoming_zip();
    store.preview_merge_backup(&zip, SUFFIX).unwrap();
    store.apply_merge_backup().unwrap();
    let hash_after_first = store.library_hash().unwrap();
    let count_after_first = store.memo_count().unwrap();

    let (preview, _mig) = store.preview_merge_backup(&zip, SUFFIX).unwrap();
    assert!(preview.new_memos.is_empty());
    assert!(preview.conflicts.is_empty());
    assert_eq!(preview.already_merged_count, 1);
    assert_eq!(preview.identical_count, 2);
    assert!(preview.new_attachment_ids.is_empty());

    let (stats, _mig) = store.apply_merge_backup().unwrap();
    assert_eq!(stats.added, 0);
    assert_eq!(stats.copies, 0);
    assert_eq!(store.memo_count().unwrap(), count_after_first);
    assert_eq!(store.library_hash().unwrap(), hash_after_first);
}

#[test]
fn merge_into_empty_library_stamps_seed_backfill() {
    let mut store = Store::open_in_memory().unwrap();
    assert_eq!(
        store
            .get_meta(moment_storage::SEED_DEMO_BACKFILL_KEY)
            .unwrap(),
        None
    );
    let zip = incoming_zip();
    let (preview, _mig) = store.preview_merge_backup(&zip, SUFFIX).unwrap();
    assert_eq!(preview.new_memos.len(), 3);
    store.apply_merge_backup().unwrap();
    assert_eq!(store.memo_count().unwrap(), 3);
    assert_eq!(
        store
            .get_meta(moment_storage::SEED_DEMO_BACKFILL_KEY)
            .unwrap()
            .as_deref(),
        Some("1")
    );
}

/// C3-6 负对照：manifest 声明附件缺条目的包，合并
/// preview 须经覆盖门整包拒绝（与替换导入同判据）——
/// 无待决计划、活库哈希零变更、apply 无从落悬空引用。
/// 对照面：声明齐全的包照常 preview/apply（上列用例）。
#[test]
fn merge_preview_rejects_incomplete_attachment_package() {
    let mut store = current_store();
    let hash_before = store.library_hash().unwrap();
    // 手工组包：manifest 声明 att-missing，files 不给条目。
    let backup = BackupFile {
        version: 2,
        exported_at: None,
        memos: vec![memo("m-new", "新增篇", "new body")],
        avatars: None,
        seed_demo_backfilled: false,
        seed_mix_appended: false,
        seed_studio_appended: false,
    };
    let mut meta = BTreeMap::new();
    meta.insert(
        "att-missing".to_string(),
        AttachmentMeta {
            name: "missing.bin".to_string(),
            mime: "application/octet-stream".to_string(), ..Default::default() },
    );
    let manifest = Manifest {
        version: 1,
        attachments: meta,
    };
    let mut files: BTreeMap<String, Vec<u8>> = BTreeMap::new();
    let bytes = moment_core::write_backup_zip_to(
        std::io::Cursor::new(Vec::new()),
        &backup,
        &manifest,
        None,
        &mut files,
    )
    .unwrap()
    .into_inner();
    let zip = tmp_zip("incomplete", &bytes);

    let err = store.preview_merge_backup(&zip, SUFFIX).unwrap_err();
    assert!(
        err.to_string().contains("att-missing"),
        "覆盖门须点名缺失 id: {err}"
    );
    assert!(!store.has_pending_merge(), "拒绝后无待决计划");
    assert!(store.apply_merge_backup().is_err());
    assert_eq!(store.library_hash().unwrap(), hash_before, "活库零变更");
    assert_eq!(store.memo_count().unwrap(), 2);
}

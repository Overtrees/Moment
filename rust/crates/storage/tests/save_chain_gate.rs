//! B-7/B-1 保存链根治断言（2026-12-03）：
//! ① sync_library 收缩安全闸——异常收缩/空提交整笔拒绝、
//! 库内哈希逐值不变（两份数据零损的存储侧证据）；
//! ② 单篇差量 apply_memo_delta 与全量 sync_library 达同
//! 一终态——library_hash 全等（双路对账全等的存储侧证
//! 据：IDB 侧同语义由 save_memo_delta 镜像，哈希口径同
//! 源 memo_hash）；
//! ③ 1000 档单篇保存成本对照（#[ignore] 打印型，本机/
//! tree 以 --ignored --nocapture 跑数入报告）。

use moment_core::backup::BackupFile;
use moment_core::Memo;
use moment_storage::{Store, StoreError};
use serde_json::json;

fn memo(id: &str, text: &str) -> Memo {
    serde_json::from_value(json!({
        "id": id,
        "createdAt": "2026-01-02T03:04:05.000Z",
        "updatedAt": "2026-01-02T03:04:05.000Z",
        "doc": [
            { "type": "paragraph", "id": format!("{id}-p1"),
              "children": [{ "text": text }] }
        ]
    }))
    .unwrap()
}

fn backup(ids: &[&str]) -> BackupFile {
    BackupFile {
        version: 2,
        exported_at: None,
        seed_demo_backfilled: false,
        seed_mix_appended: false,
        seed_studio_appended: false,
        avatars: None,
        memos: ids.iter().map(|id| memo(id, &format!("body-{id}"))).collect(),
    }
}

fn store_with(ids: &[&str]) -> Store {
    let mut store = Store::open_in_memory().unwrap();
    store.sync_library(&backup(ids), &[]).unwrap();
    store
}

/// 闸拒绝：既有 20 篇、提交只剩 5 篇（删 15 > 下限且过半）
/// → SyncShrinkRefused，库内哈希与提交前逐值全等。
#[test]
fn shrink_gate_refuses_mass_delete_and_preserves_library() {
    let ids: Vec<String> = (0..20).map(|i| format!("m{i}")).collect();
    let refs: Vec<&str> = ids.iter().map(|s| s.as_str()).collect();
    let mut store = store_with(&refs);
    let before = store.library_hash().unwrap();

    let few: Vec<&str> = refs[..5].to_vec();
    let err = store.sync_library(&backup(&few), &[]).unwrap_err();
    match err {
        StoreError::SyncShrinkRefused {
            existing,
            submitted,
            would_delete,
        } => {
            assert_eq!(existing, 20);
            assert_eq!(submitted, 5);
            assert_eq!(would_delete, 15);
        }
        other => panic!("expected SyncShrinkRefused, got {other:?}"),
    }
    assert_eq!(store.library_hash().unwrap(), before, "拒绝后库零改动");
}

/// 闸拒绝：既有非空、提交空备份 → 拒绝（B-4 类坏状态
/// 构造出的空库不得借 sync 洗掉真库）。
#[test]
fn shrink_gate_refuses_empty_submission() {
    let mut store = store_with(&["a", "b", "c"]);
    let before = store.library_hash().unwrap();
    let empty = BackupFile {
        version: 2,
        exported_at: None,
        seed_demo_backfilled: false,
        seed_mix_appended: false,
        seed_studio_appended: false,
        avatars: None,
        memos: vec![],
    };
    let err = store.sync_library(&empty, &[]).unwrap_err();
    assert!(matches!(err, StoreError::SyncShrinkRefused { .. }));
    assert_eq!(store.library_hash().unwrap(), before);
}

/// 闸放行：小幅删除（≤ 下限且不过半）照常收敛——回收
/// 定删后整库重对账、迁移夹具等合法小差集不被误拦。
#[test]
fn shrink_gate_allows_small_diff() {
    let mut store = store_with(&["a", "b", "c", "d"]);
    store.sync_library(&backup(&["a", "b", "c"]), &[]).unwrap();
    let ids: Vec<String> = store
        .memo_hashes()
        .unwrap()
        .into_iter()
        .map(|(id, _)| id)
        .collect();
    assert_eq!(ids, vec!["a", "b", "c"]);
}

/// 单篇差量与全量同步同终态：同一起点分别走「全量
/// sync（改一篇 + 删一篇）」与「apply_memo_delta 两笔」，
/// library_hash 必须全等（双路对账全等）。
#[test]
fn memo_delta_matches_full_sync_terminal_state() {
    let base: Vec<&str> = vec!["a", "b", "c", "d", "e"];

    // 全量路：改 b、删 d。
    let mut full = store_with(&base);
    let mut target = backup(&["a", "b", "c", "e"]);
    target.memos[1] = memo("b", "edited-body");
    full.sync_library(&target, &[]).unwrap();

    // 单篇路：upsert 改后的 b、delete d。
    let mut delta = store_with(&base);
    let edited = memo("b", "edited-body");
    delta
        .apply_memo_delta(Some(&edited), None, None, false, &[])
        .unwrap();
    let stats = delta
        .apply_memo_delta(None, Some("d"), None, false, &[])
        .unwrap();
    assert!(stats.is_some(), "删篇笔应带回收统计");

    assert_eq!(
        full.library_hash().unwrap(),
        delta.library_hash().unwrap(),
        "单篇差量终态与全量同步终态哈希全等"
    );
}

/// 单篇新增 + 信封笔（avatars/种子戳）同事务落位。
#[test]
fn memo_delta_upsert_new_and_envelope_meta() {
    let mut store = store_with(&["a"]);
    let new = memo("z", "fresh");
    store
        .apply_memo_delta(
            Some(&new),
            None,
            Some("{\"a\":\"data:x\"}"),
            true,
            &[("has_library", "1")],
        )
        .unwrap();
    let rows = store.list_memos().unwrap();
    assert_eq!(rows.len(), 2);
    assert_eq!(
        store.get_meta("avatars_json").unwrap().as_deref(),
        Some("{\"a\":\"data:x\"}")
    );
    assert_eq!(
        store
            .get_meta(moment_storage::SEED_DEMO_BACKFILL_KEY)
            .unwrap()
            .as_deref(),
        Some("1")
    );
    assert_eq!(store.get_meta("has_library").unwrap().as_deref(), Some("1"));
}

/// 1000 档单篇保存成本对照（改前形态 = sync_library 全
/// 量收敛一篇变更；改后 = apply_memo_delta 单篇）。打
/// 印型量测：cargo test -- --ignored --nocapture。
#[test]
#[ignore]
fn bench_single_save_1000() {
    use std::time::Instant;
    let ids: Vec<String> = (0..1000).map(|i| format!("m{i}")).collect();
    let refs: Vec<&str> = ids.iter().map(|s| s.as_str()).collect();
    let big = backup(&refs);

    // 改前：全量 sync（整库序列化面在调用方、此处只计
    // 存储侧全表哈希 + 差集收敛）。
    let mut store = Store::open_in_memory().unwrap();
    store.sync_library(&big, &[]).unwrap();
    let mut changed = big.clone();
    changed.memos[500] = memo("m500", "edited");
    let t = Instant::now();
    store.sync_library(&changed, &[]).unwrap();
    let full_ms = t.elapsed().as_secs_f64() * 1000.0;

    // 改后：单篇差量。
    let mut store2 = Store::open_in_memory().unwrap();
    store2.sync_library(&big, &[]).unwrap();
    let edited = memo("m500", "edited");
    let t = Instant::now();
    store2
        .apply_memo_delta(Some(&edited), None, None, false, &[])
        .unwrap();
    let delta_ms = t.elapsed().as_secs_f64() * 1000.0;

    assert_eq!(store.library_hash().unwrap(), store2.library_hash().unwrap());
    println!("BENCH1000 full_sync={full_ms:.2}ms memo_delta={delta_ms:.2}ms");
}

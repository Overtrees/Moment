//! 背景图字段口径锁（feat_bg_image_option 方案 A）：
//! ① `bgImage: {"fileId": …}` 经类型化模型往返不丢
//!    （storage 落库经 Memo 重序列化——字段不建模
//!    即静默丢失，本锁即防此）；
//! ② 普查（attachment_refs_in_memo_json）零改动覆
//!    盖备忘级 bgImage 引用——在用保留的方向由本
//!    文件锁、定删后回收的方向由 storage 回收测试
//!    锁（orphan_gc_tests::bg_image_reference_
//!    lifecycle）；
//! ③ 与 bgColor 并存往返、缺失时不落键（旧数据零
//!    迁移、旧形态逐值不变）。

use moment_core::{attachment_refs_in_memo_json, Memo};
use serde_json::json;

fn memo_json() -> serde_json::Value {
    json!({
        "id": "m-bg",
        "title": "背景篇",
        "createdAt": "2026-01-01T00:00:00.000Z",
        "updatedAt": "2026-01-01T00:00:00.000Z",
        "bgColor": "#d4e8d0",
        "bgImage": {"fileId": "att-bg-1"},
        "doc": [{"type": "paragraph", "id": "p1",
                 "children": [{"text": "正文"}]}]
    })
}

#[test]
fn bg_image_round_trips_through_typed_model() {
    let memo: Memo =
        serde_json::from_value(memo_json()).expect("解析");
    assert_eq!(
        memo.bg_image.as_ref().and_then(|b| b.file_id.as_deref()),
        Some("att-bg-1")
    );
    // 并存字段各就其位。
    assert_eq!(memo.bg_color.as_deref(), Some("#d4e8d0"));
    let out = serde_json::to_value(&memo).unwrap();
    assert_eq!(out["bgImage"], json!({"fileId": "att-bg-1"}));
    assert_eq!(out["bgColor"], json!("#d4e8d0"));
}

#[test]
fn bg_image_absent_stays_absent() {
    let memo: Memo = serde_json::from_value(json!({
        "id": "m-plain",
        "createdAt": "2026-01-01T00:00:00.000Z",
        "updatedAt": "2026-01-01T00:00:00.000Z",
        "doc": []
    }))
    .expect("解析");
    assert!(memo.bg_image.is_none());
    let out = serde_json::to_value(&memo).unwrap();
    assert!(out.get("bgImage").is_none(), "缺失不落键: {out}");
}

#[test]
fn census_covers_memo_level_bg_image() {
    // 备忘级 bgImage 的 fileId 与块内引用同集收敛。
    let refs = attachment_refs_in_memo_json(&memo_json());
    assert!(refs.contains("att-bg-1"), "普查须收背景引用: {refs:?}");
    // 移除引用后（回落颜色态的原文）普查不再收。
    let mut no_bg = memo_json();
    no_bg.as_object_mut().unwrap().remove("bgImage");
    assert!(attachment_refs_in_memo_json(&no_bg).is_empty());
}

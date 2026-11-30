//! 附件引用普查单点口径锁（fix_orphan_attachment_gc）：
//! `attachment_refs_in_memo_json` 是定删回收判据的
//! 引用面唯一定义——每一类引用载体都须被扫到
//! （漏扫 = 误删活数据），非引用形（url/href/空串
//! fileId/正文里的 fileId 字样）不得误收。

use moment_core::attachment_refs_in_memo_json;
use serde_json::json;

fn refs(v: &serde_json::Value) -> Vec<String> {
    attachment_refs_in_memo_json(v)
        .into_iter()
        .collect()
}

#[test]
fn census_covers_all_carrier_shapes() {
    let memo = json!({
        "id": "m1",
        "doc": [
            // image 块：attrs.fileId
            {"id": "b1", "type": "image",
             "attrs": {"fileId": "att-img"}},
            // gallery：items[].fileId（url 条目不收）
            {"id": "b2", "type": "gallery",
             "attrs": {"items": [{"fileId": "att-g1"},
                                  {"url": "https://x/y.png"},
                                  {"fileId": "att-g2"}]}},
            // attachment：attrs.fileId + items[].fileId
            {"id": "b3", "type": "attachment",
             "attrs": {"fileId": "att-file",
                       "items": [{"fileId": "att-file2"}]}},
            // 图文卡：attrs.fileId
            {"id": "b4", "type": "imgTextCard",
             "attrs": {"fileId": "att-card"}},
            // 旧形顶层 fileId（归一前存量）
            {"id": "b5", "type": "video",
             "fileId": "att-legacy-top"},
            // 旧形 children 载体
            {"id": "b6", "type": "gallery",
             "children": [{"fileId": "att-legacy-kid"}]},
            // gallery 旧形裸串条目
            {"id": "b7", "type": "gallery",
             "attrs": {"items": ["att-legacy-str"]}},
        ]
    });
    assert_eq!(
        refs(&memo),
        vec![
            "att-card",
            "att-file",
            "att-file2",
            "att-g1",
            "att-g2",
            "att-img",
            "att-legacy-kid",
            "att-legacy-str",
            "att-legacy-top",
        ]
    );
}

#[test]
fn census_ignores_non_references() {
    let memo = json!({
        "id": "m2",
        "doc": [
            // url 形图片：远程引用、非附件
            {"id": "b1", "type": "image",
             "attrs": {"url": "https://x/a.png"}},
            // 行内链接 href
            {"id": "b2", "type": "paragraph",
             "children": [{"text": "见附件 att-not-a-ref"},
                          {"type": "link",
                           "attrs": {"href": "https://x"}}]},
            // 空串 fileId：归一口径不算引用
            {"id": "b3", "type": "image",
             "attrs": {"fileId": ""}},
            // 音乐卡 meta 里的远程载荷
            {"id": "b4", "type": "musicCard",
             "url": "https://music.example/x",
             "meta": {"cover": "https://x/c.jpg"}},
        ]
    });
    assert!(refs(&memo).is_empty());
}

#[test]
fn census_dedups_and_tolerates_junk() {
    let memo = json!({
        "doc": [
            {"type": "image", "attrs": {"fileId": "att-dup"}},
            {"type": "image", "attrs": {"fileId": "att-dup"}},
            {"type": "image", "attrs": {"fileId": 42}},
            {"type": "image", "attrs": null},
            {"type": "image"},
            "not-a-node",
            42,
            null,
        ]
    });
    assert_eq!(refs(&memo), vec!["att-dup"]);
    assert!(refs(&json!(null)).is_empty());
    assert!(refs(&json!({"doc": []})).is_empty());
}

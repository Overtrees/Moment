//! 搜索命中判定单源（fix_search_dual_unify，
//! 2026-12-08）：Web 列表过滤与存储检索（iOS FFI /
//! storage-worker）此前各持一份口径、三处分叉
//! （docs/reports/refactor_behavior_wc_20261207.md
//! §1 登记 D1–D3）：
//! - D1 跨段短语：存储命中（plain_text 无分隔拼
//!   接）、Web 不命中（字段空格拼接）；
//! - D2 跨字段带空格短语：Web 命中、存储不命中
//!   （FTS 短语不跨 title/content 两列）；
//! - D3 link-card meta.title：Web 命中（meta 白名
//!   单）、存储不命中（plain_text 只收节点 text）。
//!
//! 统一口径 = 两旧口径的**精确并集**，不发明新邻
//! 接：haystack 双形态同源构造——
//! - `spaced`：标题 + doc 文本类字段（节点 text、
//!   attrs.text/url、gallery items url、meta 白名
//!   单键，递归序与旧 Web walk 逐项一致）空格拼
//!   接，即旧 Web 形态；
//! - `plain`：doc 节点 text 无分隔拼接（Memo::
//!   plain_text），即旧存储 content 形态；旧存储
//!   title 列的命中面是 spaced 的子集（标题为首
//!   字段），不另设形态。
//! 命中 = 规范化查询（trim + Unicode 小写）为任
//! 一形态的子串。由此 D1（plain）/D2、D3
//! （spaced）全命中；标题尾+正文首无空格短语
//! （「甲乙」形）两旧口径皆不命中、统一后仍不命
//! 中——字段边界与段边界的区别保留，不以无分隔
//! 全字段拼接扩出新命中面。附件文件名、卡片顶层
//! url、attrs.href 等两旧口径皆不搜的字段不扩入。
//!
//! 消费方：Web 以本模块 haystack 缓存后逐键判定；
//! 存储把双形态落索引列（FTS 双列 + LIKE 双列）
//! 做候选生成，再以 search_matches 对候选原文复
//! 验——SQL 只负责候选超集，命中真值只此一处。

use crate::model::{Memo, Node};

/// 一篇备忘的搜索 haystack 双形态（均已小写）。
/// 字段序与拼接细节见模块头注；两形态缺一即丢一
/// 侧旧命中面（D1 或 D2/D3 复发）。
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SearchHaystack {
    /// 旧 Web 形态：标题 + 文本类字段空格拼接。
    pub spaced: String,
    /// 旧存储形态：doc 节点 text 无分隔拼接。
    pub plain: String,
}

impl SearchHaystack {
    /// 原始查询是否命中（查询在此规范化）。
    pub fn matches(&self, query: &str) -> bool {
        self.matches_normalized(&normalize_search_query(query))
    }

    /// 已规范化查询是否命中。空查询恒命中（列表
    /// 语义：无过滤）；存储 search 的空查询回空集
    /// 是其列表 API 契约、在调用方先行收口，不经
    /// 本判定。
    pub fn matches_normalized(&self, normalized_query: &str) -> bool {
        normalized_query.is_empty()
            || self.spaced.contains(normalized_query)
            || self.plain.contains(normalized_query)
    }
}

/// 查询规范化单点：trim + Unicode 小写（旧 Web
/// main.rs trim 后 matches_search 小写、旧存储
/// trim 后 FTS/LIKE 大小写不敏感，两路归一于此；
/// 存储索引列存小写形态、查询同规范化后入 SQL，
/// LIKE 的 ASCII-only 大小写口径不再漏 Unicode
/// 大小写对）。
pub fn normalize_search_query(query: &str) -> String {
    query.trim().to_lowercase()
}

/// 构造一篇备忘的双形态 haystack（小写，索引面）。
pub fn search_haystack(memo: &Memo) -> SearchHaystack {
    haystack(memo, false)
}

/// 会话解锁面的双形态 haystack（小写）：调用方已
/// 验会话解锁时用——锁定篇亦收正文/标签/meta，
/// 列表搜索命中面与未锁定篇一致。仅供会话内列表
/// 判定，绝不落索引：存储 FTS/LIKE 列与
/// search_matches 复验恒走 search_haystack 遮蔽形，
/// 解锁态不落盘、索引面不随解锁放宽。
pub fn search_haystack_unlocked(memo: &Memo) -> SearchHaystack {
    haystack(memo, true)
}

fn haystack(memo: &Memo, session_unlocked: bool) -> SearchHaystack {
    // 锁定篇（locked=true）且未会话解锁：haystack
    // 只收标题——正文/标签/meta 一律不入索引面，
    // 存储 FTS 列与列表搜索同源遮蔽；标题仍可搜
    // （卡面保标题口径）。会话解锁只放宽会话内列
    // 表判定（search_haystack_unlocked），索引面
    // 恒按锁定态收口。
    if memo.locked == Some(true) && !session_unlocked {
        return SearchHaystack {
            spaced: memo
                .title
                .clone()
                .unwrap_or_default()
                .to_lowercase(),
            plain: String::new(),
        };
    }
    let mut fields: Vec<String> =
        vec![memo.title.clone().unwrap_or_default()];
    for node in &memo.doc {
        walk_node(node, &mut fields);
    }
    SearchHaystack {
        spaced: fields.join(" ").to_lowercase(),
        plain: memo.plain_text().to_lowercase(),
    }
}

/// 搜索命中判定单点（构造 + 判定）。
pub fn search_matches(memo: &Memo, query: &str) -> bool {
    search_haystack(memo).matches(query)
}

/// meta 白名单递归（旧 Web walk_value 逐字迁移）：
/// 只收白名单键下的字符串（url 滤 data:），
/// id/fileId/dataUrl/blob/thumb/imageData 子树整
/// 棵跳过；数组下钻、裸字符串不收。键比较走小
/// 写（旧口径）；meta 对象键序为 serde_json Map
/// 序（无 preserve_order 时字典序），双路同构
/// 造、邻接确定。
fn walk_value(v: &serde_json::Value, out: &mut Vec<String>) {
    match v {
        serde_json::Value::Array(arr) => {
            arr.iter().for_each(|x| walk_value(x, out))
        }
        serde_json::Value::Object(map) => {
            for (k, val) in map {
                let kl = k.to_lowercase();
                if matches!(
                    kl.as_str(),
                    "id" | "fileid" | "dataurl" | "blob"
                        | "thumb" | "imagedata"
                ) {
                    continue;
                }
                if let serde_json::Value::String(s) = val {
                    if matches!(
                        kl.as_str(),
                        "text" | "title" | "subtitle"
                            | "source" | "name" | "label"
                            | "alt" | "description" | "content"
                    ) || (kl == "url"
                        && !s.to_lowercase().starts_with("data:"))
                    {
                        out.push(s.clone());
                    }
                } else {
                    walk_value(val, out);
                }
            }
        }
        _ => {}
    }
}

/// 节点字段收集（旧 Web walk_node 逐字迁移，序 =
/// text → attrs.text → attrs.url → items url →
/// meta → children；spaced 邻接面以此序为准，改
/// 序即改 D2 类跨字段命中面，须同批改判探针）。
fn walk_node(n: &Node, out: &mut Vec<String>) {
    if let Some(t) = &n.text {
        out.push(t.clone());
    }
    if let Some(t) = &n.attrs.text {
        out.push(t.clone());
    }
    if let Some(u) = &n.attrs.url {
        if !u.to_lowercase().starts_with("data:") {
            out.push(u.clone());
        }
    }
    if let Some(items) = &n.attrs.items {
        for it in items {
            if let Some(u) = &it.url {
                if !u.to_lowercase().starts_with("data:") {
                    out.push(u.clone());
                }
            }
        }
    }
    if let Some(meta) = &n.meta {
        walk_value(meta, out);
    }
    if let Some(kids) = &n.children {
        for k in kids {
            walk_node(k, out);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn memo(doc: serde_json::Value, title: &str) -> Memo {
        serde_json::from_value(serde_json::json!({
            "id": "s1", "title": title, "pinned": false,
            "createdAt": "2026-01-01T00:00:00.000Z",
            "updatedAt": "2026-01-01T00:00:00.000Z",
            "doc": doc,
        }))
        .expect("memo json")
    }

    fn para(id: &str, text: &str) -> serde_json::Value {
        serde_json::json!({
            "id": id, "type": "paragraph",
            "children": [{ "text": text }],
        })
    }

    /// D1：跨段短语经 plain 形态命中（旧 Web 不命
    /// 中、旧存储命中，统一取并集）。
    #[test]
    fn d1_cross_paragraph_phrase_hits_via_plain() {
        let m = memo(
            serde_json::json!([
                para("p1", "段尾松针"),
                para("p2", "泉水潺潺"),
            ]),
            "跨段篇",
        );
        assert!(search_matches(&m, "松针泉"));
        // 负对照：逆序拼接不命中（邻接有向）。
        assert!(!search_matches(&m, "泉松针"));
    }

    /// D2：跨字段带空格短语经 spaced 形态命中（旧
    /// 存储不命中、旧 Web 命中）；无空格跨字段短语
    /// 两旧口径皆不命中、统一后仍不命中（不发明邻
    /// 接的负对照）。
    #[test]
    fn d2_cross_field_spaced_phrase_hits_no_invented_adjacency() {
        let m = memo(
            serde_json::json!([para("p1", "乙丙丁戊")]),
            "跨界甲",
        );
        assert!(search_matches(&m, "甲 乙"));
        assert!(!search_matches(&m, "甲乙"));
    }

    /// D3：link-card meta.title 经 spaced 白名单命
    /// 中（旧存储不命中、旧 Web 命中）；meta 嵌套
    /// 白名单同收，非白名单键与 id 子树不收（负对
    /// 照）。
    #[test]
    fn d3_link_card_meta_title_hits() {
        let m = memo(
            serde_json::json!([
                { "id": "c1", "type": "link-card",
                  "url": "https://example.com/x",
                  "meta": {
                      "title": "卡片针词标题",
                      "source": "Example",
                      "nested": { "description": "深层针词" },
                      "provider": "不可搜针词",
                      "id": "标识针词",
                  },
                  "children": [{ "text": "" }] },
                para("p1", "普通正文"),
            ]),
            "链接卡篇",
        );
        assert!(search_matches(&m, "卡片针词"));
        assert!(search_matches(&m, "深层针词"));
        assert!(!search_matches(&m, "不可搜针词"));
        assert!(!search_matches(&m, "标识针词"));
        // 卡片顶层 url 两旧口径皆不搜，不扩入。
        assert!(!search_matches(&m, "example.com"));
    }

    /// plain 邻接不被中间卡片字段打断：正文两段之
    /// 间夹 meta 字段时，旧存储 plain 拼接仍命中
    /// 跨卡短语（并集保真，spaced 单形态会漏此面
    /// ——双形态缺一不可的构造锁）。
    #[test]
    fn plain_adjacency_survives_intervening_meta() {
        let m = memo(
            serde_json::json!([
                para("p1", "甲段尾"),
                { "id": "c1", "type": "link-card",
                  "meta": { "title": "卡题" },
                  "children": [{ "text": "" }] },
                para("p2", "丙段首"),
            ]),
            "夹卡篇",
        );
        assert!(search_matches(&m, "尾丙"));
    }

    /// 规范化：trim + Unicode 小写（É/é 对旧存储
    /// LIKE 面是漏检面，统一后命中）；空查询恒命
    /// 中；词内子串命中、拆词带空格不命中（字面子
    /// 串非分词）。
    #[test]
    fn normalization_case_trim_substring() {
        let m = memo(
            serde_json::json!([para("p1", "AlphaNeedle Émile")]),
            "大小写篇",
        );
        assert!(search_matches(&m, " alphaneedle "));
        assert!(search_matches(&m, "ALPHANEEDLE"));
        assert!(search_matches(&m, "needle"));
        assert!(search_matches(&m, "émile"));
        assert!(search_matches(&m, "ÉMILE"));
        assert!(!search_matches(&m, "alpha needle"));
        assert!(search_matches(&m, ""));
        assert!(search_matches(&m, "   "));
    }

    /// 字段面：attrs.url / gallery items url 可搜，
    /// data: url 不可搜（旧 Web 口径）；#标签与
    /// %/_ 按字面子串（判定层无通配概念）。
    #[test]
    fn field_surface_and_literal_chars() {
        let m = memo(
            serde_json::json!([
                { "id": "g1", "type": "gallery",
                  "attrs": { "items": [
                      { "url": "https://img.example/针图.png" },
                      { "url": "data:image/png;base64,针数据" },
                  ] },
                  "children": [{ "text": "" }] },
                para("p1", "周末 #标签甲 折扣 100% code a_b"),
            ]),
            "字段篇",
        );
        assert!(search_matches(&m, "针图"));
        assert!(!search_matches(&m, "针数据"));
        assert!(search_matches(&m, "#标签甲"));
        assert!(search_matches(&m, "100%"));
        assert!(search_matches(&m, "a_b"));
        assert!(!search_matches(&m, "axb"));
    }
    /// 锁定篇零泄漏：正文词不命中（负对照）、
    /// 标题词仍命中；未锁定同文正文命中（对照
    /// 组证明遮蔽由 locked 驱动、非取材失效）。
    #[test]
    fn locked_memo_body_not_searchable_title_is() {
        let doc = serde_json::json!([
            para("p1", "秘密正文松针 #隐秘标签"),
        ]);
        let mut m = memo(doc.clone(), "公开标题");
        assert!(search_matches(&m, "松针"));
        m.locked = Some(true);
        assert!(!search_matches(&m, "松针"));
        assert!(!search_matches(&m, "隐秘标签"));
        assert!(search_matches(&m, "公开标题"));
        // 会话解锁面：正文/标签命中恢复、标题恒命
        // 中；索引面同刻仍遮蔽（负对照，解锁形不
        // 得串回 search_haystack/search_matches）。
        let open = search_haystack_unlocked(&m);
        assert!(open.matches("松针"), "解锁后正文命中恢复");
        assert!(open.matches("隐秘标签"), "解锁后标签命中恢复");
        assert!(open.matches("公开标题"));
        assert!(!search_haystack(&m).matches("松针"), "索引面恒遮蔽");
        // 往返：locked 键落盘同 pinned 形，
        // 缺失不落键。
        let v = serde_json::to_value(&m).unwrap();
        assert_eq!(v["locked"], serde_json::json!(true));
        m.locked = None;
        let v = serde_json::to_value(&m).unwrap();
        assert!(v.get("locked").is_none());
    }
}

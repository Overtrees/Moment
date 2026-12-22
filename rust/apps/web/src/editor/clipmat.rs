//! 剪贴板原子身份 + 未聚焦存量物化（登记线 I5，
//! 2026-12-14）：含原子选区复制此前只供展开纯文本
//! （spanText/blockText），粘回身份丢失；导入/存量
//! 含原子段字面 MD 只在失焦提交物化，未聚焦只读面
//! 恒字面 **。本模块单点承接：①结构化载荷校验
//! （与 iOS ClipboardInlines 同 schema：v/kind/
//! plain/inlines，私有 MIME application/x-moment-
//! inlines+json + text/html 属性载体双通道，纯文
//! 本恒同供跨 App 回落）；②结构化粘贴落模型；
//! ③打开时有界批量物化。物化本体仍 ops::
//! materialize_mix_inlines 单点，不另写文法。

use super::ops::{inlines_have_atom, materialize_mix_inlines};
use super::*;

pub(super) const CLIP_MIME: &str = "application/x-moment-inlines+json";
const MAX_INLINES: usize = 512;
const MAX_NODES: usize = 2048;
const MAX_PLAIN: usize = 200_000;
/// 块级/卡块型黑名单：载荷只承载行内列，表格恒块
/// 级、卡块冻结——此类 typed 节点入载荷整载拒绝回
/// 落纯文本（iOS blockOnlyTypes 同集）。
const BLOCK_ONLY: [&str; 10] = [
    "paragraph",
    "table",
    "musicCard",
    "link-card",
    "imgTextCard",
    "embedCard",
    "attachment",
    "video",
    "audio",
    "list-item",
];

/// 载荷纯文本面：文本取 text、link 递归、原子取正
/// 文（divider 装饰字/媒体说明同账）——与 iOS
/// ClipboardInlines.plainText、桥 JS 提取面三处同
/// 口径，校验以本面与载荷 plain/剪贴板 plain 对
/// 账，不一致拒结构化回落纯文本。
pub(super) fn clipboard_plain(inlines: &[Node]) -> String {
    inlines
        .iter()
        .map(|n| match n.block_type() {
            Some("link") => clipboard_plain(n.children.as_deref().unwrap_or(&[])),
            Some("divider") => n
                .attrs
                .text
                .clone()
                .or_else(|| n.text.clone())
                .unwrap_or_default(),
            Some("image") | Some("gallery") => {
                let cap = n.caption.clone().unwrap_or_default();
                if cap.is_empty() {
                    n.plain_text()
                } else {
                    cap
                }
            }
            Some(_) => n.plain_text(),
            None => n.text.clone().unwrap_or_default(),
        })
        .collect()
}

/// 载荷校验 + 归一：schema/界限/型别/plain 对账全
/// 过才回行内列。highlight 字段双端同名（I1 合流）
/// 逐字透传落 Node.highlight，不再回裹字面；实
/// 例 id 全续号
/// （同篇粘贴复制原子不得与原原子同 id）。任一不
/// 过回 None，调用方回落剪贴板纯文本。
pub(super) fn sanitize_clipboard_inlines(
    payload: &serde_json::Value,
    clipboard_plain_text: Option<&str>,
    id_seed: &str,
) -> Result<Vec<Node>, &'static str> {
    if payload.get("v").and_then(|v| v.as_u64()) != Some(1)
        || payload.get("kind").and_then(|v| v.as_str()) != Some("moment-inlines")
    {
        return Err("schema");
    }
    let plain = payload
        .get("plain")
        .and_then(|v| v.as_str())
        .ok_or("schema")?;
    let raw = payload
        .get("inlines")
        .and_then(|v| v.as_array())
        .ok_or("schema")?;
    if plain.chars().count() > MAX_PLAIN || raw.is_empty() || raw.len() > MAX_INLINES {
        return Err("bounds");
    }
    fn count_nodes(v: &serde_json::Value, depth: usize, n: &mut usize) -> bool {
        *n += 1;
        if *n > MAX_NODES || depth > 6 {
            return false;
        }
        if let Some(kids) = v.get("children").and_then(|c| c.as_array()) {
            return kids.iter().all(|c| count_nodes(c, depth + 1, n));
        }
        true
    }
    let mut nodes = 0usize;
    if !raw.iter().all(|c| count_nodes(c, 0, &mut nodes)) {
        return Err("nodes");
    }
    // plain 对账：Value 面递归取展开面与载荷
    // plain 比（标记键不入展开面）。
    fn plain_of_value(v: &serde_json::Value) -> String {
        let ty = v.get("type").and_then(|t| t.as_str());
        let kids: String = v
            .get("children")
            .and_then(|c| c.as_array())
            .map(|a| a.iter().map(plain_of_value).collect())
            .unwrap_or_default();
        match ty {
            Some("link") => kids,
            Some("divider") => v
                .get("attrs")
                .and_then(|a| a.get("text"))
                .and_then(|t| t.as_str())
                .or_else(|| v.get("text").and_then(|t| t.as_str()))
                .unwrap_or_default()
                .to_string(),
            Some("image") | Some("gallery") => {
                let cap = v
                    .get("caption")
                    .and_then(|c| c.as_str())
                    .unwrap_or_default();
                if cap.is_empty() {
                    format!(
                        "{}{kids}",
                        v.get("text")
                            .and_then(|t| t.as_str())
                            .unwrap_or_default()
                    )
                } else {
                    cap.to_string()
                }
            }
            Some(_) => format!(
                "{}{kids}",
                v.get("text")
                    .and_then(|t| t.as_str())
                    .unwrap_or_default()
            ),
            None => v
                .get("text")
                .and_then(|t| t.as_str())
                .unwrap_or_default()
                .to_string(),
        }
    }
    if raw.iter().map(plain_of_value).collect::<String>() != plain {
        return Err("plain-mismatch");
    }
    let inlines: Vec<Node> =
        serde_json::from_value(serde_json::Value::Array(raw.clone())).map_err(|_| "schema")?;
    if inlines.iter().any(|n| {
        matches!(n.block_type(), Some(t) if BLOCK_ONLY.contains(&t))
            || (n.block_type().is_none() && n.text.is_none())
    }) {
        return Err("block-type");
    }
    if let Some(cp) = clipboard_plain_text {
        if cp != plain {
            return Err("clipboard-mismatch");
        }
    }
    fn renew(n: &mut Node, seed: &str, seq: &mut usize) {
        if n.id.is_some() {
            *seq += 1;
            n.id = Some(format!("{seed}-r{seq}"));
        }
        if let Some(kids) = &mut n.children {
            for c in kids {
                renew(c, seed, seq);
            }
        }
    }
    let mut inlines = inlines;
    let mut seq = 0usize;
    for n in &mut inlines {
        renew(n, id_seed, &mut seq);
    }
    Ok(inlines)
}

/// 载荷行内列按文本节点内 \n 切列（跨段复制的段间
/// 单 \n 与 replaceRange 多行文本同账：首列并入起
/// 始单元、余列成新块）；原子/link 不透明不切。
pub(super) fn split_inlines_cols(inlines: &[Node]) -> Vec<Vec<Node>> {
    let mut cols: Vec<Vec<Node>> = vec![Vec::new()];
    for n in inlines {
        if n.block_type().is_none() {
            if let Some(t) = &n.text {
                for (k, frag) in t.split('\n').enumerate() {
                    if k > 0 {
                        cols.push(Vec::new());
                    }
                    if !frag.is_empty() {
                        let mut c = n.clone();
                        c.text = Some(frag.to_string());
                        cols.last_mut().unwrap().push(c);
                    }
                }
                continue;
            }
        }
        cols.last_mut().unwrap().push(n.clone());
    }
    cols
}

/// 结构化粘贴落模型（桥 pasteInlines）：before+
/// 载荷+after splice 恢复原子身份，splice 后含原
/// 子即物化字面 MD（宿主/载荷既有字面标记同承
/// 接，只读面不留 **），落点按物化映射换算（tok
/// 参）。代码块宿主回 false 回落纯文本字面粘贴。
#[allow(clippy::too_many_arguments)]
pub(super) fn op_paste_inlines(
    doc: &mut Signal<Vec<Node>>,
    bid: &str,
    before_html: &str,
    after_html: &str,
    payload: Vec<Node>,
    focus_req: &mut Signal<Option<(String, usize)>>,
    dom_set: &mut Signal<Option<(String, String, usize)>>,
) -> bool {
    let mut d = doc.read().clone();
    let Some(loc) = find_loc(&d, bid) else {
        diag::log("EDIT", &format!("pasteInlines: block not found {bid} src=editor-clipmat"));
        return false;
    };
    if node_at(&d, loc).block_type() == Some("codeBlock") {
        diag::log("EDIT", &format!("clip paste literal-host {bid} type=codeBlock src=editor-clipmat"));
        return false;
    }
    let atoms = payload
        .iter()
        .filter(|n| matches!(n.block_type(), Some(t) if t != "link"))
        .count();
    if atoms == 0 {
        return false;
    }
    let before = editor_html_to_inlines(before_html);
    let after = editor_html_to_inlines(after_html);
    let mut kids = before;
    kids.extend(payload);
    let caret0 = inlines_len(&kids);
    kids.extend(after);
    let (kids, caret) = match materialize_mix_inlines(&kids, caret0, &gen_id()) {
        Some((out, mapped)) => (out, mapped),
        None => (kids, caret0),
    };
    let html = inlines_to_editor_html_painted(&kids);
    node_at_mut(&mut d, loc).children = Some(kids);
    doc.set(d);
    dom_set.set(Some((bid.to_string(), html, caret)));
    focus_req.set(Some((bid.to_string(), caret)));
    diag::log(
        "EDIT",
        &format!("clip paste structured {bid} atoms={atoms} caret={caret} src=editor-clipmat"),
    );
    true
}

/// 字面 MD 痕迹预筛（iOS hasLiteralMdTrace 同口
/// 径）：宁宽勿漏，误筛只多一趟物化扫描回 None。
fn has_literal_md_trace(text: &str) -> bool {
    if ["**", "~~", "==", "`", "$", "*", "_"]
        .iter()
        .any(|p| text.contains(p))
    {
        return true;
    }
    text.lines().any(|line| {
        let t = line.trim_start_matches([' ', '\t']);
        if ["#", ">", "- ", "+ ", "---", "```", "~~~"]
            .iter()
            .any(|p| t.starts_with(p))
        {
            return true;
        }
        let digits = t.chars().take_while(|c| c.is_ascii_digit()).count();
        digits > 0 && t[digits..].starts_with(". ")
    })
}

/// 未聚焦存量打开物化（登记②根治，iOS
/// materializeImportedSegmentsOnOpen 同口径）：含
/// 原子段字面 MD 打开即承接（顶层 paragraph/todo
/// + 列表项），未聚焦只读面不留字面 **。有界：
/// 段数/字符双预算，超限段留失焦提交懒物化承接
/// 并记 deferred 账。返回 (scanned, changed,
/// deferred)，调用方记 Diag（打开单点在 editor.rs
/// doc 初始化、normalize 之后赶在初始快照前，语
/// 义等价归一不设撤销步）。
pub(super) fn materialize_atom_segments_on_open(
    doc: &mut Vec<Node>,
    id_seed: &str,
) -> (usize, usize, usize) {
    const MAX_SEGMENTS: usize = 200;
    const MAX_CHARS: usize = 200_000;
    fn visit(
        node: &mut Node,
        budget: &mut (usize, usize, usize, usize),
        id_seed: &str,
    ) {
        // budget = (scanned, changed, deferred, chars)
        let host = matches!(
            node.block_type(),
            Some("paragraph") | Some("todo") | Some("list-item")
        );
        if host {
            if let Some(kids) = node.children.clone() {
                if inlines_have_atom(&kids) {
                    let text: String = kids.iter().map(|n| n.plain_text()).collect();
                    if has_literal_md_trace(&text) {
                        if budget.0 >= MAX_SEGMENTS
                            || budget.3 + text.chars().count() > MAX_CHARS
                        {
                            budget.2 += 1;
                        } else {
                            budget.0 += 1;
                            budget.3 += text.chars().count();
                            let total: usize = kids
                                .iter()
                                .map(|n| n.plain_text().encode_utf16().count())
                                .sum();
                            let seg_seed =
                                format!("{id_seed}-m{}", budget.0);
                            if let Some((out, _)) =
                                materialize_mix_inlines(&kids, total, &seg_seed)
                            {
                                node.children = Some(out);
                                budget.1 += 1;
                            }
                        }
                    }
                }
            }
        }
        if let Some(kids) = &mut node.children {
            for c in kids {
                // 列表项下钻；原子 children 是正文
                // 形不作宿主段（host 判定已挡，递归
                // 只为找嵌套列表项）。
                if matches!(
                    c.block_type(),
                    Some("bulleted-list")
                        | Some("numbered-list")
                        | Some("list-item")
                ) {
                    visit(c, budget, id_seed);
                }
            }
        }
    }
    let mut budget = (0usize, 0usize, 0usize, 0usize);
    for n in doc.iter_mut() {
        visit(n, &mut budget, id_seed);
    }
    (budget.0, budget.1, budget.2)
}


/// 块载荷 v2 校验（跨端 B，与 iOS decodeBlocks
/// 同口径）：schema/界限/plain 对账全过才回块列，
/// 全部 id 续号。卡片 fileId 只带附件 id、字节不
/// 入载荷——跨端目标店无此附件时占位面承接，
/// 不伪造可达（单独说明账）。
pub(super) fn sanitize_clipboard_blocks(
    payload: &serde_json::Value,
    clipboard_plain_text: Option<&str>,
    id_seed: &str,
) -> Result<Vec<Node>, &'static str> {
    if payload.get("v").and_then(|v| v.as_u64()) != Some(2)
        || payload.get("kind").and_then(|v| v.as_str()) != Some("moment-blocks")
    {
        return Err("schema");
    }
    let plain = payload
        .get("plain")
        .and_then(|v| v.as_str())
        .ok_or("schema")?;
    let raw = payload
        .get("blocks")
        .and_then(|v| v.as_array())
        .ok_or("schema")?;
    if plain.chars().count() > MAX_PLAIN || raw.is_empty() || raw.len() > 512 {
        return Err("bounds");
    }
    fn count(v: &serde_json::Value, depth: usize, n: &mut usize) -> bool {
        *n += 1;
        if *n > MAX_NODES * 4 || depth > 10 {
            return false;
        }
        match v {
            serde_json::Value::Object(m) => {
                m.values().all(|c| count(c, depth + 1, n))
            }
            serde_json::Value::Array(a) => {
                a.iter().all(|c| count(c, depth + 1, n))
            }
            _ => true,
        }
    }
    let mut n = 0usize;
    if !raw.iter().all(|c| count(c, 0, &mut n)) {
        return Err("nodes");
    }
    if let Some(cp) = clipboard_plain_text {
        if cp != plain {
            return Err("clipboard-mismatch");
        }
    }
    let mut blocks: Vec<Node> =
        serde_json::from_value(serde_json::Value::Array(raw.clone()))
            .map_err(|_| "schema")?;
    if blocks.iter().any(|b| b.block_type().is_none()) {
        return Err("schema");
    }
    fn renew(node: &mut Node, seed: &str, seq: &mut usize) {
        if node.id.is_some() {
            *seq += 1;
            node.id = Some(format!("{seed}-b{seq}"));
        }
        if let Some(kids) = &mut node.children {
            for c in kids {
                renew(c, seed, seq);
            }
        }
    }
    let mut seq = 0usize;
    for b in &mut blocks {
        renew(b, id_seed, &mut seq);
    }
    Ok(blocks)
}

/// 全篇块载荷构造（Web 复制写回面）：plain 口径
/// 与 iOS docSelectAllText 同账（列表逐项一行、
/// 分隔 ---、空展开非文本块不占行）。
pub(super) fn doc_blocks_payload(doc: &[Node]) -> serde_json::Value {
    let mut parts: Vec<String> = Vec::new();
    for b in doc {
        match b.block_type() {
            Some("bulleted-list") | Some("numbered-list") => {
                if let Some(kids) = &b.children {
                    parts.extend(kids.iter().map(|k| k.plain_text()));
                }
            }
            Some("divider") => parts.push("---".to_string()),
            _ => {
                let t = b.plain_text();
                if is_text_block(b.block_type().unwrap_or("")) || !t.is_empty() {
                    parts.push(t);
                }
            }
        }
    }
    serde_json::json!({
        "v": 2, "kind": "moment-blocks",
        "plain": parts.join("\n"),
        "blocks": serde_json::to_value(doc).unwrap_or_default(),
    })
}

/// 块载荷粘贴落模型：锚块为空段落整替、否则锚
/// 后 splice 块列；焦点落末块末尾。列表项锚升
/// 顶层宿主块后插入。
pub(super) fn op_paste_blocks(
    doc: &mut Signal<Vec<Node>>,
    bid: &str,
    blocks: Vec<Node>,
    focus_req: &mut Signal<Option<(String, usize)>>,
) -> bool {
    let mut d = doc.read().clone();
    let Some(loc) = find_loc(&d, bid) else {
        diag::log(
            "EDIT",
            &format!("pasteBlocks: block not found {bid} src=editor-clipmat"),
        );
        return false;
    };
    let top = match loc {
        Loc::Top(i) => i,
        Loc::Item(li, _) => li,
    };
    let count = blocks.len();
    let focus_id = blocks.last().and_then(|b| b.id.clone());
    let focus_len = blocks
        .last()
        .map(|b| b.plain_text().encode_utf16().count())
        .unwrap_or(0);
    let anchor_empty = d[top].block_type() == Some("paragraph")
        && d[top].plain_text().is_empty();
    if anchor_empty {
        d.splice(top..top + 1, blocks);
    } else {
        let tail = d.split_off(top + 1);
        d.extend(blocks);
        d.extend(tail);
    }
    doc.set(d);
    if let Some(fid) = focus_id {
        focus_req.set(Some((fid, focus_len)));
    }
    diag::log(
        "EDIT",
        &format!("clip paste blocks={count} anchor={bid} src=editor-clipmat"),
    );
    true
}

#[cfg(test)]
mod tests {
    use super::*;

    fn payload(inlines: serde_json::Value, plain: &str) -> serde_json::Value {
        serde_json::json!({
            "v": 1, "kind": "moment-inlines",
            "plain": plain, "inlines": inlines,
        })
    }

    #[test]
    fn clipmat_roundtrip_atom_identity() {
        // 复制含原子段 → 载荷 → 粘贴恢复：型别/
        // 变体/正文/标记全保，实例 id 续号。
        let p = payload(
            serde_json::json!([
                {"text": "前", "bold": true},
                {"id": "a-old", "type": "callout",
                 "calloutType": "warning",
                 "children": [{"text": "警示"}]},
                {"text": "后"},
            ]),
            "前警示后",
        );
        let out = sanitize_clipboard_inlines(&p, Some("前警示后"), "t").unwrap();
        assert_eq!(out.len(), 3);
        assert_eq!(out[0].bold, Some(true));
        assert_eq!(out[1].block_type(), Some("callout"));
        assert_eq!(out[1].callout_type.as_deref(), Some("warning"));
        assert_eq!(out[1].plain_text(), "警示");
        assert_ne!(out[1].id.as_deref(), Some("a-old"));
        assert_eq!(clipboard_plain(&out), "前警示后");
    }

    #[test]
    fn clipmat_rejects_mismatch_and_block_types() {
        // 负对照：plain 对账不一致 / 表格卡块入载
        // 荷 / schema 错 → 整载拒绝（回落纯文本）。
        let bad_plain = payload(
            serde_json::json!([{"type": "quote",
                "children": [{"text": "引"}]}]),
            "别的",
        );
        assert!(sanitize_clipboard_inlines(&bad_plain, None, "t").is_err());
        let table = payload(
            serde_json::json!([{"type": "table",
                "children": [{"text": "格"}]}]),
            "格",
        );
        assert!(sanitize_clipboard_inlines(&table, Some("格"), "t").is_err());
        let card = payload(
            serde_json::json!([{"type": "musicCard",
                "children": [{"text": "歌"}]}]),
            "歌",
        );
        assert!(sanitize_clipboard_inlines(&card, Some("歌"), "t").is_err());
        let stale = payload(
            serde_json::json!([{"text": "甲"}]),
            "甲",
        );
        assert!(sanitize_clipboard_inlines(&stale, Some("乙"), "t").is_err());
    }

    #[test]
    fn clipmat_highlight_field_passthrough() {
        // iOS highlight 键 → Node.highlight 字段
        // 逐字透传（I1 合流），plain 按展开面对账。
        let p = payload(
            serde_json::json!([
                {"text": "亮", "highlight": true},
                {"type": "formula",
                 "children": [{"text": "x^2"}]},
            ]),
            "亮x^2",
        );
        let out = sanitize_clipboard_inlines(&p, Some("亮x^2"), "t").unwrap();
        assert_eq!(out[0].text.as_deref(), Some("亮"));
        assert_eq!(out[0].highlight, Some(true));
        assert_eq!(out[1].block_type(), Some("formula"));
    }

    #[test]
    fn clipmat_split_cols_keeps_atoms() {
        let p = payload(
            serde_json::json!([
                {"text": "一\n"},
                {"type": "quote",
                 "children": [{"text": "引"}]},
                {"text": "\n三"},
            ]),
            "一\n引\n三",
        );
        let out = sanitize_clipboard_inlines(&p, None, "t").unwrap();
        let cols = split_inlines_cols(&out);
        assert_eq!(cols.len(), 3);
        assert_eq!(cols[1][0].block_type(), Some("quote"));
    }

    #[test]
    fn clipmat_open_materialize_unfocused() {
        // 未聚焦导入存量：含原子段字面 ** 打开即
        // 物化为真标记，原子身份保；纯文本段双态
        // 不动；无字面段零改动。
        let mut doc: Vec<Node> = serde_json::from_value(serde_json::json!([
            {"id": "b1", "type": "paragraph", "children": [
                {"type": "quote", "id": "a1",
                 "children": [{"text": "引"}]},
                {"text": " **粗** 尾"},
            ]},
            {"id": "b2", "type": "paragraph", "children": [
                {"text": "**纯**"},
            ]},
            {"id": "b3", "type": "paragraph", "children": [
                {"type": "quote", "id": "a2",
                 "children": [{"text": "净"}]},
                {"text": " 干净"},
            ]},
        ]))
        .unwrap();
        let (scanned, changed, deferred) =
            materialize_atom_segments_on_open(&mut doc, "t");
        assert_eq!((scanned, changed, deferred), (1, 1, 0));
        let kids = doc[0].children.as_ref().unwrap();
        assert_eq!(kids[0].block_type(), Some("quote"));
        assert!(kids.iter().any(|n| n.bold == Some(true)
            && n.text.as_deref() == Some("粗")));
        assert!(!kids.iter().any(|n| n
            .text
            .as_deref()
            .is_some_and(|t| t.contains("**"))));
        assert_eq!(
            doc[1].children.as_ref().unwrap()[0].text.as_deref(),
            Some("**纯**")
        );
        // 幂等：再跑零扫描零改动。
        let again = materialize_atom_segments_on_open(&mut doc, "t");
        assert_eq!(again, (0, 0, 0));
    }

    #[test]
    fn clipmat_open_materialize_bounded() {
        // 有界：超段数预算的段记 deferred 不物化
        // （留提交边界），不静默吞。
        let seg = serde_json::json!({"type": "paragraph", "children": [
            {"type": "quote", "children": [{"text": "引"}]},
            {"text": " **粗**"},
        ]});
        let mut doc: Vec<Node> =
            serde_json::from_value(serde_json::Value::Array(vec![seg; 205])).unwrap();
        let (scanned, changed, deferred) =
            materialize_atom_segments_on_open(&mut doc, "t");
        assert_eq!(scanned, 200);
        assert_eq!(changed, 200);
        assert_eq!(deferred, 5);
    }

    #[test]
    fn clipmat_blocks_roundtrip_and_rejects() {
        // 跨端 B：块列校验续号、plain 对账拒绝、
        // doc 载荷 plain 口径（分隔/列表逐项）。
        let p = serde_json::json!({
            "v": 2, "kind": "moment-blocks", "plain": "甲\n---",
            "blocks": [
                {"id": "b-old", "type": "paragraph",
                 "children": [{"text": "甲"}]},
                {"id": "b-div", "type": "divider"},
            ],
        });
        let out = sanitize_clipboard_blocks(&p, Some("甲\n---"), "t").unwrap();
        assert_eq!(out.len(), 2);
        assert_ne!(out[0].id.as_deref(), Some("b-old"));
        assert!(sanitize_clipboard_blocks(&p, Some("别的"), "t").is_err());
        let payload = doc_blocks_payload(&out);
        assert_eq!(payload["plain"], "甲\n---");
        assert_eq!(payload["kind"], "moment-blocks");
    }
}

//! 撤销统一注册守望（fix_web_undo_blocks_20261214）：
//! 历史快照此前只由桥消息循环按 handle 前后 JSON 判定
//! 压栈，Dioxus 侧直改 doc 的操作（斜杠面板点击执行、
//! 链接表单、卡片菜单删除、音乐设链接、待办勾选、图文
//! 面板逐键写回、附件落地、列表组合并）全部绕过注册——
//! 撤销一步跨过这些操作连带回退其后文本，首个操作即
//! 此类时菜单撤销恒禁用（hist_idx=0），用户报「撤销只
//! 对普通文本生效、块/原子无效」。
//!
//! 根治为 doc 信号守望单源：任何模型变更在此统一判定
//! 注册，不再逐消费方补压栈。判定分四类：
//! - 与 hist[hist_idx] 逐字相等：桥内已注册 / 撤销重做
//!   自身落点，跳过（撤销不截断重做未来）；
//! - 归一相等（仅尾随空段增减、卡片 meta/status 系统
//!   回填）：系统性变更，就地修正当前快照不新增步；
//! - 单块 text 字段连续变更（图文面板逐键写回）：
//!   600ms 窗内合并为一步，与打字合并同口径；
//! - 其余：结构性压栈，断合并链。
//! 桥内操作在消息循环同步压栈先于本 effect 落定，守望
//! 见相等跳过，打字合并粒度不被守望打散。

use super::super::*;

#[derive(Clone, Copy, PartialEq, Debug)]
enum HistChange {
    Same,
    System,
    TextField,
    Structural,
}

/// 归一形态：剥尾随空段（materialize_trails 系统补段）、
/// 清卡片 volatile 字段（meta/status 解析回填），其余
/// 逐字保留。归一相等 = 无用户语义变更。
fn normalize_doc(nodes: &[Node]) -> Vec<Node> {
    let mut out: Vec<Node> = nodes.to_vec();
    while out.last().is_some_and(is_empty_para) {
        out.pop();
    }
    fn strip_volatile(n: &mut Node) {
        if matches!(
            n.node_type.as_deref(),
            Some("musicCard" | "link-card" | "image" | "video" | "attachment" | "gallery")
        ) {
            n.meta = None;
            n.status = None;
        }
        if let Some(kids) = n.children.as_mut() {
            for k in kids {
                strip_volatile(k);
            }
        }
    }
    for n in &mut out {
        strip_volatile(n);
    }
    out
}

fn classify(prev_json: &str, cur_json: &str) -> HistChange {
    if prev_json == cur_json {
        return HistChange::Same;
    }
    let (Ok(prev), Ok(cur)) = (
        serde_json::from_str::<Vec<Node>>(prev_json),
        serde_json::from_str::<Vec<Node>>(cur_json),
    ) else {
        return HistChange::Structural;
    };
    if normalize_doc(&prev) == normalize_doc(&cur) {
        return HistChange::System;
    }
    // 单块 text 字段变更（图文面板逐键写回 save_sheet_text）：
    // 同长、同序，仅一处顶层节点 text 不同且其余字段逐字等。
    if prev.len() == cur.len() {
        let mut diffs = 0usize;
        let mut text_only = true;
        for (a, b) in prev.iter().zip(cur.iter()) {
            if a != b {
                diffs += 1;
                let mut a2 = a.clone();
                a2.text = b.text.clone();
                if a2 != *b {
                    text_only = false;
                }
            }
        }
        if diffs == 1 && text_only {
            return HistChange::TextField;
        }
    }
    HistChange::Structural
}

pub(in crate::editor) fn use_history_watch(
    doc: Signal<Vec<Node>>,
    hist: Signal<Vec<HistSnap>>,
    hist_idx: Signal<usize>,
    hist_clock: Signal<(f64, bool)>,
    layout_sig: Signal<Option<moment_core::MemoLayout>>,
) {
    // 守望自有合并账：(上次守望压栈时刻, 上次是否为
    // TextField 步)。桥内打字合并走 hist_clock，不共账。
    let watch_clock = use_signal(|| (0f64, false));
    use_effect(move || {
        let cur_doc = doc.read().clone();
        let cur_layout = layout_json(&layout_sig.read().clone());
        let cur_json = serde_json::to_string(&cur_doc).unwrap_or_default();
        let h = hist.peek().clone();
        let idx = *hist_idx.peek();
        let Some(top) = h.get(idx) else { return };
        if top.doc == cur_json && top.layout == cur_layout {
            return;
        }
        let layout_changed = top.layout != cur_layout;
        match classify(&top.doc, &cur_json) {
            HistChange::Same if !layout_changed => {}
            HistChange::System if !layout_changed => {
                // 系统性变更就地修正当前快照：撤销落点恒为
                // 用户所见形态，尾随段/卡片回填不占步。
                let mut h2 = h.clone();
                h2[idx] = HistSnap { doc: cur_json, layout: cur_layout };
                let mut hist = hist;
                hist.set(h2);
                diag::trace("EDIT", "hist watch: system change amended in place");
            }
            kind => {
                let now = perf_now_ms();
                let (last_at, last_text) = *watch_clock.peek();
                let coalesce = kind == HistChange::TextField
                    && last_text
                    && idx + 1 == h.len()
                    && now - last_at < 600.0;
                if coalesce {
                    let mut h2 = h.clone();
                    h2[idx] = HistSnap { doc: cur_json, layout: cur_layout };
                    let mut hist = hist;
                    hist.set(h2);
                    diag::trace("EDIT", "hist watch: text-field coalesced (600ms window)");
                } else {
                    hist_push(
                        hist,
                        hist_idx,
                        hist_clock,
                        HistSnap { doc: cur_json, layout: cur_layout },
                        false,
                    );
                    diag::log(
                        "EDIT",
                        &format!(
                            "hist watch: registered {:?} step idx={} src=editor-history-watch",
                            kind,
                            *hist_idx.peek()
                        ),
                    );
                }
                let mut watch_clock = watch_clock;
                watch_clock.set((now, kind == HistChange::TextField));
            }
        }
    });
}

#[cfg(test)]
mod tests {
    use super::*;

    fn para(id: &str, text: &str) -> Node {
        Node {
            id: Some(id.into()),
            node_type: Some("paragraph".into()),
            children: Some(vec![text_node(text)]),
            ..Default::default()
        }
    }
    fn json(nodes: &[Node]) -> String {
        serde_json::to_string(nodes).unwrap()
    }

    #[test]
    fn classify_same_and_structural() {
        let a = json(&[para("b1", "甲")]);
        assert_eq!(classify(&a, &a), HistChange::Same);
        // 原子插入（段内 children 增原子）= 结构步
        let mut with_atom = para("b1", "甲");
        with_atom.children.as_mut().unwrap().push(Node {
            id: Some("a1".into()),
            node_type: Some("quote".into()),
            children: Some(vec![text_node("引")]),
            ..Default::default()
        });
        assert_eq!(classify(&a, &json(&[with_atom])), HistChange::Structural);
        // 卡片块删除 = 结构步
        let card = Node {
            id: Some("c1".into()),
            node_type: Some("divider".into()),
            ..Default::default()
        };
        assert_eq!(
            classify(&json(&[para("b1", "甲"), card]), &a),
            HistChange::Structural
        );
    }

    #[test]
    fn classify_system_trail_and_card_meta() {
        let a = json(&[para("b1", "甲")]);
        let trail = json(&[para("b1", "甲"), para("b2", "")]);
        assert_eq!(classify(&a, &trail), HistChange::System);
        let mut card = Node {
            id: Some("c1".into()),
            node_type: Some("musicCard".into()),
            url: Some("https://x".into()),
            status: Some("loading".into()),
            ..Default::default()
        };
        let before = json(&[card.clone()]);
        card.status = None;
        card.meta = Some(serde_json::json!({"title": "歌"}));
        assert_eq!(classify(&before, &json(&[card])), HistChange::System);
    }

    #[test]
    fn classify_text_field_only() {
        let mut row = Node {
            id: Some("r1".into()),
            node_type: Some("imageTextRow".into()),
            text: Some("旧".into()),
            ..Default::default()
        };
        let before = json(&[row.clone()]);
        row.text = Some("新文".into());
        assert_eq!(classify(&before, &json(&[row.clone()])), HistChange::TextField);
        // text + url 同改 = 结构步（负对照）
        row.url = Some("https://y".into());
        assert_eq!(classify(&before, &json(&[row])), HistChange::Structural);
    }
}

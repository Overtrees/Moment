//! 块操作组（批 14 P-D5 自 editor.rs 拆出）：历史快照与
//! 撤销/重做、块移动/劈分/合并/范围替换、粘贴（卡片/文本）、
//! 智能前缀与类型转换、媒体占位与媒体文件落地、DOM 同步
//! 并入（apply_sync_map）。二轮续入：待恢复输入回收
//! （recover_pending_input）与附件文件落地（attach_file/
//! attach_one）。只做文件组织，行为不变。

use super::model::ensure_gallery_items_form;
use super::*;

/// 历史快照（B-7）：doc JSON + 双栏 layout 快照。原版
/// use-history.js 每条历史含 layout/redoLayout，撤销/重做
/// 时 restoreLayout 把栏分界与滚动模式连同文档一起回
/// 退；Rust 此前只快照 doc，撤销跨栏移动后栏锚不随历史
/// 走、分界按现行锚重算，与撤销前所见栏分布可不一致。
/// layout 取 memo.layout 的序列化（None = 无锚，
/// 含流式不写锚的备忘）；成对快照后撤销/重做天然各取目
/// 标条目的 layout，等价原版 layout/redoLayout 双轨。
#[derive(Clone, PartialEq)]
pub(super) struct HistSnap {
    pub(super) doc: String,
    pub(super) layout: Option<String>,
}

/// 压入一个新快照（原版 use-history.js recordUndoPoint 口
/// 径）：上限 100 步；coalesce 的连续输入在 600ms 内替换栈
/// 顶当前快照（撤销一次回到输入爆发前），结构性压栈断开
/// 合并链。撤销/重做后 idx 不在栈顶，同样不合并。快照相
/// 等判定含 layout（B-7）：仅 layout 变化也成撤销点。
pub(super) fn hist_push(
    mut hist: Signal<Vec<HistSnap>>,
    mut hist_idx: Signal<usize>,
    mut hist_clock: Signal<(f64, bool)>,
    snap: HistSnap,
    coalesce: bool,
) {
    let mut h = hist.read().clone();
    let idx = *hist_idx.read();
    if h.get(idx) == Some(&snap) {
        return;
    }
    let now = perf_now_ms();
    let (last_at, chain) = *hist_clock.read();
    if coalesce && chain && idx + 1 == h.len() && now - last_at < 600.0 {
        h[idx] = snap;
        hist.set(h);
        hist_clock.set((now, true));
        diag::log_once("hist-coalesce", "EDIT", "undo point coalesced (600ms window)");
        return;
    }
    h.truncate(idx + 1);
    h.push(snap);
    if h.len() > 100 {
        h.remove(0);
    }
    hist_idx.set(h.len() - 1);
    hist.set(h);
    hist_clock.set((now, coalesce));
}

/// 撤销一步：先把（可选的）DOM 全量同步并入模型并压栈，保证
/// 当前状态可被重做找回，再回到上一快照整体重挂载。
/// 菜单与键盘（桥）两路共用，行为一致（编辑态审计 D2/D4）。
#[allow(clippy::too_many_arguments)]
pub(super) fn step_undo(
    doc: &mut Signal<Vec<Node>>,
    hist: &mut Signal<Vec<HistSnap>>,
    hist_idx: &mut Signal<usize>,
    hist_clock: &mut Signal<(f64, bool)>,
    epoch: &mut Signal<u32>,
    focus_req: &mut Signal<Option<(String, usize)>>,
    persist: &PersistHandle,
    mut data: Signal<BackupFile>,
    title: &Signal<String>,
    memo_id: &str,
    sync_json: Option<&str>,
    focus: Option<(String, usize)>,
    mut layout_sig: Signal<Option<moment_core::MemoLayout>>,
) {
    let mut d = doc.read().clone();
    if let Some(s) = sync_json {
        apply_sync_map(&mut d, s);
        doc.set(d.clone());
    }
    let cur = HistSnap {
        doc: serde_json::to_string(&d).unwrap_or_default(),
        layout: layout_json(&layout_sig.read().clone()),
    };
    let mut h = hist.read().clone();
    let mut idx = *hist_idx.read();
    if h.get(idx) != Some(&cur) {
        h.truncate(idx + 1);
        h.push(cur.clone());
        if h.len() > 100 {
            h.remove(0);
        }
        idx = h.len() - 1;
    }
    // 撤销打断输入合并链（原版 undo 后 lastPushAt 归零同义）
    hist_clock.set((0.0, false));
    if idx == 0 {
        // 栈底无步可撤（feat_web_diag_decision_coverage）：
        // 此前静默返回，用户连按撤销无任何痕迹可查。
        diag::log_once("undo-noop", "EDIT", "undo noop: at oldest snapshot");
        hist.set(h);
        hist_idx.set(idx);
        return;
    }
    idx -= 1;
    let snap = h[idx].clone();
    if let Ok(nd) = serde_json::from_str::<Vec<Node>>(&snap.doc) {
        doc.set(nd.clone());
        let e = *epoch.read();
        epoch.set(e + 1);
        // B-7：栏布局随快照一并回退（原版 restoreLayout）
        if snap.layout != cur.layout {
            apply_memo_layout(&mut data, memo_id, snap.layout.as_deref(), &mut layout_sig);
            diag::log(
                "EDIT",
                &format!(
                    "undo layout <- {}",
                    if snap.layout.is_some() { "anchored" } else { "none" }
                ),
            );
        }
        restore_focus(&nd, focus_req, focus);
        persist.call(nd, title.read().clone(), data);
        diag::log("EDIT", &format!("undo -> snapshot {idx}"));
    } else {
        diag::log_warn("EDIT", &format!("undo snapshot {idx} parse failed, step dropped"));
    }
    hist.set(h);
    hist_idx.set(idx);
}

/// 重做一步：同样先同步并压栈——撤销后又打了字再重做时，
/// 同步值与栈顶不一致说明历史已分叉，按新分支处理（压栈后
/// 不再前进），避免旧未来快照吞掉新输入。
#[allow(clippy::too_many_arguments)]
pub(super) fn step_redo(
    doc: &mut Signal<Vec<Node>>,
    hist: &mut Signal<Vec<HistSnap>>,
    hist_idx: &mut Signal<usize>,
    hist_clock: &mut Signal<(f64, bool)>,
    epoch: &mut Signal<u32>,
    focus_req: &mut Signal<Option<(String, usize)>>,
    persist: &PersistHandle,
    mut data: Signal<BackupFile>,
    title: &Signal<String>,
    memo_id: &str,
    sync_json: Option<&str>,
    focus: Option<(String, usize)>,
    mut layout_sig: Signal<Option<moment_core::MemoLayout>>,
) {
    let mut d = doc.read().clone();
    if let Some(s) = sync_json {
        apply_sync_map(&mut d, s);
        doc.set(d.clone());
    }
    let cur = HistSnap {
        doc: serde_json::to_string(&d).unwrap_or_default(),
        layout: layout_json(&layout_sig.read().clone()),
    };
    let mut h = hist.read().clone();
    let idx = *hist_idx.read();
    // 重做同样打断输入合并链
    hist_clock.set((0.0, false));
    if h.get(idx) != Some(&cur) {
        h.truncate(idx + 1);
        h.push(cur);
        if h.len() > 100 {
            h.remove(0);
        }
        let top = h.len() - 1;
        hist.set(h);
        hist_idx.set(top);
        // 分叉无步可重做记行（feat_web_diag_decision_coverage）
        diag::log("EDIT", "redo noop: history forked by new input");
        return; // 已分叉：新输入即最新状态，无旧未来可重做
    }
    if idx + 1 >= h.len() {
        diag::log_once("redo-noop", "EDIT", "redo noop: at newest snapshot");
    }
    if idx + 1 < h.len() {
        let snap = h[idx + 1].clone();
        if let Ok(nd) = serde_json::from_str::<Vec<Node>>(&snap.doc) {
            doc.set(nd.clone());
            let e = *epoch.read();
            epoch.set(e + 1);
            // B-7：重做同样恢复目标条目的 layout
            if snap.layout != cur.layout {
                apply_memo_layout(&mut data, memo_id, snap.layout.as_deref(), &mut layout_sig);
                diag::log(
                    "EDIT",
                    &format!(
                        "redo layout <- {}",
                        if snap.layout.is_some() { "anchored" } else { "none" }
                    ),
                );
            }
            restore_focus(&nd, focus_req, focus);
            hist_idx.set(idx + 1);
            persist.call(nd, title.read().clone(), data);
            diag::log("EDIT", &format!("redo -> snapshot {}", idx + 1));
        } else {
            diag::log_warn(
                "EDIT",
                &format!("redo snapshot {} parse failed, step dropped", idx + 1),
            );
        }
    }
    hist.set(h);
}

/// 块拖拽排序（新增能力）：原版 src/app/editor.js 有一套
/// 从未接线的死实现（onDragStart/onDragOver/onDragEnd 无任
/// 何引用、无元素被设 draggable、活体不可用），其数据语义
/// 在此沿用——remove+insert 重排、双栏时保持分界块数。桥
/// 在落点确认后发 moveBlock{ids, to, sync}：ids 是拖动单元
/// 覆盖的顶层块（列表组为多块），to 是原文档序的插入位
/// （插到该位块之前，to == len 为文末）。先按 sync 全量同
/// 步 DOM 文本（与撤销路径同口径），再重排；layout 锚存在
/// 时按重排前分界块数重写锚（新序在同一切分点分栏，与原
/// 版 afterLayout 及关闭保存的写锚口径一致，normalize 自
/// 洽）；落盘一次，历史由消息循环按文档变化自动压栈（结
/// 构性、断合并链），故撤销可回退。
#[allow(clippy::too_many_arguments)]
pub(super) fn op_move_block(
    doc: &mut Signal<Vec<Node>>,
    mut data: Signal<BackupFile>,
    memo_id: &str,
    title: &Signal<String>,
    ids: &[String],
    to: usize,
    sync: Option<&str>,
    persist: &PersistHandle,
    mut layout_sig: Signal<Option<moment_core::MemoLayout>>,
) {
    if ids.is_empty() {
        return;
    }
    let mut d = doc.read().clone();
    if let Some(s) = sync {
        apply_sync_map(&mut d, s);
    }
    let Some(Loc::Top(start)) = find_loc(&d, &ids[0]) else {
        diag::log(
            "EDIT",
            &format!("move block abort: head {} not top-level", ids[0]),
        );
        return;
    };
    let n = ids.len();
    let contiguous = d.get(start..start + n).is_some_and(|seg| {
        seg.iter()
            .zip(ids.iter())
            .all(|(node, id)| node.id.as_deref() == Some(id.as_str()))
    });
    if !contiguous {
        diag::log("EDIT", "move block abort: ids not contiguous");
        return;
    }
    if to >= start && to <= start + n {
        // 落回原范围 = 顺序无变化；sync 可能带了文本变化，
        // 照常落盘（与菜单打开时的全量同步同义）。
        if sync.is_some() {
            doc.set(d.clone());
            persist.call(d, title.read().clone(), data);
        }
        return;
    }
    // 双栏锚：重排前先记分界（锚存在才维护；无锚时分界是
    // 文档内容的确定性纯函数，重排后自动重算）。
    let layout_before = layout_sig.read().clone();
    let boundary = layout_before
        .as_ref()
        .map(|l| column_boundary(&d, Some(l)));
    let seg: Vec<Node> = d.drain(start..start + n).collect();
    let insert_at = if to > start { to - n } else { to }.min(d.len());
    for (k, node) in seg.into_iter().enumerate() {
        d.insert(insert_at + k, node);
    }
    doc.set(d.clone());
    if let (Some(l), Some(b)) = (layout_before, boundary) {
        let mode = l.mode.as_deref().unwrap_or("independent").to_string();
        let ids_v: Vec<String> = d
            .iter()
            .map(|x| x.id.as_ref().map(|i| i.to_string()).unwrap_or_default())
            .collect();
        let (left, right) = ids_v.split_at(b.min(ids_v.len()));
        let new_layout = moment_core::MemoLayout {
            version: Some(1),
            mode: Some(mode),
            left: Some(left.to_vec()),
            right: Some(right.to_vec()),
        };
        let mut backup = data.read().clone();
        if let Some(m) = backup
            .memos
            .iter_mut()
            .find(|m| m.id.to_string() == memo_id)
        {
            m.layout = Some(new_layout.clone());
        }
        data.set(backup);
        layout_sig.set(Some(new_layout));
    }
    persist.call(d.clone(), title.read().clone(), data);
    diag::log(
        "EDIT",
        &format!("move block {} x{n} {start} -> {insert_at}", ids[0]),
    );
}

/// 把 {bid: innerHTML} 同步进文档的文本块（行内重解析）。
pub(super) fn apply_sync_map(doc: &mut Vec<Node>, map_json: &str) {
    let Ok(map) = serde_json::from_str::<Map<String, Value>>(map_json) else {
        return;
    };
    fn apply(nodes: &mut [Node], map: &Map<String, Value>) {
        for n in nodes.iter_mut() {
            let ty = n.block_type().unwrap_or("").to_string();
            if is_text_block(&ty) {
                if let Some(bid) = &n.id {
                    if let Some(html) = map.get(bid).and_then(|v| v.as_str()) {
                        n.children = Some(editor_html_to_inlines(html));
                    }
                }
            }
            if ty == "bulleted-list" || ty == "numbered-list" {
                if let Some(kids) = &mut n.children {
                    apply(kids, map);
                }
            }
        }
    }
    apply(doc, &map);
}

pub(super) fn op_split(
    doc: &mut Signal<Vec<Node>>,
    bid: &str,
    before_html: &str,
    after_html: &str,
    focus_req: &mut Signal<Option<(String, usize)>>,
    dom_set: &mut Signal<Option<(String, String, usize)>>,
) {
    let mut d = doc.read().clone();
    let Some(loc) = find_loc(&d, bid) else {
        diag::log("EDIT", &format!("split: block not found {bid}"));
        return;
    };
    let cur = node_at(&d, loc).clone();
    let ty = cur.block_type().unwrap_or("paragraph").to_string();
    let before_inlines = editor_html_to_inlines(before_html);
    let after_inlines = editor_html_to_inlines(after_html);
    let before_text: String = before_inlines.iter().map(|n| n.plain_text()).collect();
    let after_text: String = after_inlines.iter().map(|n| n.plain_text()).collect();

    // 空列表项回车 = 退出列表（该项变段落，后续项另起一表）。
    // 空块的 before/after 文本只含 <br> 换行（\n），须 trim 判空。
    if let Loc::Item(li, ii) = loc {
        if before_text.trim().is_empty() && after_text.trim().is_empty() {
            let list = d[li].clone();
            let items = list.children.clone().unwrap_or_default();
            let tail: Vec<Node> = items.iter().skip(ii + 1).cloned().collect();
            let para = new_block("paragraph");
            let para_id = para.id.clone().unwrap_or_default();
            let insert_at = if ii > 0 {
                d[li].children = Some(items[..ii].to_vec());
                li + 1
            } else {
                d.remove(li);
                li
            };
            d.insert(insert_at, para);
            if !tail.is_empty() {
                let mut nl = list.clone();
                nl.id = Some(gen_id());
                nl.children = Some(tail);
                // E-17 ①：尾表首项原显示号 = 原 start + ii + 1
                //（被退出项占一号），按首项号语义传递 start。
                set_list_start(&mut nl, list_start(&list) + (ii + 1) as u64);
                d.insert(insert_at + 1, nl);
            }
            doc.set(d);
            focus_req.set(Some((para_id, 0)));
            diag::log("EDIT", &format!("split-exit-list {bid}"));
            return;
        }
    }

    // 标题/标注回车（编辑态审计 B1，原版 editor.js:2080-2114）：
    // 不拆分文本——原块整段保留（空块亦然），只在其后插入一个
    // 空段落并把光标放进去。桥已 preventDefault，DOM 仍是全文，
    // 模型不动即与 DOM 一致，无需回写。标题口径与 Notion 一致，
    // 调优评估（audit_tuning_report.md）结论为保留。
    if matches!(ty.as_str(), "heading" | "callout") {
        if let Loc::Top(i) = loc {
            let para = new_block("paragraph");
            let para_id = para.id.clone().unwrap_or_default();
            d.insert(i + 1, para);
            doc.set(d);
            focus_req.set(Some((para_id, 0)));
            diag::log("EDIT", &format!("split-styled-insert-para {bid}"));
            return;
        }
    }

    // 待办/引用回车（调优评估结论，偏离原版 B1 口径）：主流编辑器
    // （Notion/Apple Notes/Obsidian/飞书/Word）无一例外做延续——
    // 有内容按光标拆为同型新块（新待办未勾选）；空块回车则自身
    // 转段落退出（与空列表项退出列表同构），避免留空待办垃圾块
    // 与每条待办重走一遍斜杠的交互成本。拆分走下方通用路径。
    if matches!(ty.as_str(), "todo" | "quote")
        && before_text.trim().is_empty()
        && after_text.trim().is_empty()
    {
        let n = node_at_mut(&mut d, loc);
        n.node_type = Some("paragraph".to_string());
        n.attrs = moment_core::Attrs::default();
        // 子节点一并清空：清空动作可能还没经 autosync 进模型，
        // 不清的话旧文本会随类型转换被重新渲染出来（实测教训）
        n.children = Some(vec![empty_text_node()]);
        doc.set(d);
        focus_req.set(Some((bid.to_string(), 0)));
        diag::log("EDIT", &format!("split-exit-styled {bid}"));
        return;
    }

    let new_ty = match ty.as_str() {
        "list-item" => "list-item",
        "todo" => "todo",
        "quote" => "quote",
        _ => "paragraph",
    };
    let mut new_block = new_block(new_ty);
    if new_ty == "todo" {
        set_attr(&mut new_block, "checked", json!(false));
    }
    new_block.children = Some(after_inlines);
    let new_id = new_block.id.clone().unwrap_or_default();

    {
        let n = node_at_mut(&mut d, loc);
        n.children = Some(before_inlines);
    }
    match loc {
        Loc::Top(i) => d.insert(i + 1, new_block),
        Loc::Item(li, ii) => {
            d[li].children.as_mut().unwrap().insert(ii + 1, new_block);
        }
    }
    doc.set(d);
    // 源块 DOM 回写（编辑态审计 D1）：源块是非受控 DOM，模型拆分
    // 后它的 innerHTML 仍是拆分前全文，不回写则屏幕重复显示，
    // 且 autosync/开菜单/返回会拿旧 DOM 覆盖模型落库。回写内容
    // 就是桥传来的 before 片段，与模型解析源逐字一致；焦点由
    // focus_req 落到新块（dom_set 的附带聚焦会被其覆盖）。
    dom_set.set(Some((
        bid.to_string(),
        before_html.to_string(),
        before_text.encode_utf16().count(),
    )));
    focus_req.set(Some((new_id, 0)));
}

/// 退格合并的目标分类：文档顺序里**紧邻**的上一个块。
/// 此前 op_merge 沿文档顺序一路跳过原子块找文本块，
/// [段][图][段] 段首退格会把后段文本越过图片并进前段
/// （跨块语义组 B10 实测）；原版单宿主里文本永不跨原子块
/// 移动，紧邻关系才是规格。
pub(super) enum PrevKind {
    /// 可编辑文本块（列表时为其末项）：常规合并目标。
    Text(Loc),
    /// 原子块（图片/卡片/分割线等不可编辑顶层块）。
    Atomic(usize),
    /// 没有上一个块。
    None,
}

pub(super) fn prev_sibling(doc: &[Node], loc: Loc) -> PrevKind {
    fn classify_top(doc: &[Node], i: usize) -> PrevKind {
        let ty = doc[i].block_type().unwrap_or("");
        if is_text_block(ty) {
            PrevKind::Text(Loc::Top(i))
        } else if ty == "bulleted-list" || ty == "numbered-list" {
            match doc[i].children.as_ref().and_then(|c| c.len().checked_sub(1)) {
                Some(last) => PrevKind::Text(Loc::Item(i, last)),
                None => PrevKind::Atomic(i),
            }
        } else {
            PrevKind::Atomic(i)
        }
    }
    match loc {
        Loc::Top(0) => PrevKind::None,
        Loc::Top(i) => classify_top(doc, i - 1),
        Loc::Item(li, ii) if ii > 0 => PrevKind::Text(Loc::Item(li, ii - 1)),
        Loc::Item(0, _) => PrevKind::None,
        Loc::Item(li, _) => classify_top(doc, li - 1),
    }
}

pub(super) fn op_merge(
    doc: &mut Signal<Vec<Node>>,
    bid: &str,
    html: &str,
    focus_req: &mut Signal<Option<(String, usize)>>,
    dom_set: &mut Signal<Option<(String, String, usize)>>,
    sel_block: &mut Signal<Option<String>>,
) {
    let mut d = doc.read().clone();
    let Some(loc) = find_loc(&d, bid) else {
        diag::log("EDIT", &format!("merge: block not found {bid}"));
        return;
    };
    let remove_cur = |d: &mut Vec<Node>| match loc {
        Loc::Top(i) => {
            d.remove(i);
        }
        Loc::Item(li, ii) => {
            d[li].children.as_mut().unwrap().remove(ii);
            if d[li].children.as_ref().map(|c| c.is_empty()).unwrap_or(false) {
                d.remove(li);
            } else if ii == 0 {
                // E-17 ①：首项被合并/删除，存续首项原号不变
                // → start 递增 1；删非首项不走此支（号顺移）。
                shift_list_start(&mut d[li], 1);
            }
        }
    };
    match prev_sibling(&d, loc) {
        PrevKind::None => {}
        PrevKind::Text(prev_loc) => {
            let junction = plain_len(node_at(&d, prev_loc));
            let prev_id = node_at(&d, prev_loc).id.clone().unwrap_or_default();
            let cur_inlines = editor_html_to_inlines(html);
            let merged_html = {
                let prev = node_at_mut(&mut d, prev_loc);
                let mut kids = prev.children.clone().unwrap_or_default();
                kids.extend(cur_inlines);
                let html = inlines_to_editor_html_painted(&kids);
                prev.children = Some(kids);
                html
            };
            remove_cur(&mut d);
            doc.set(d);
            // 存活块 DOM 回写（编辑态审计 D1）：合并后模型是全文拼接，
            // 存活块的非受控 DOM 仍只有前半，不回写则后半从屏幕消失、
            // 且会被 autosync 以旧 DOM 覆盖落库造成永久丢字。
            dom_set.set(Some((prev_id.clone(), merged_html, junction)));
            focus_req.set(Some((prev_id, junction)));
        }
        PrevKind::Atomic(ai) => {
            let atom_id = d[ai].id.clone().unwrap_or_default();
            let cur_empty = editor_html_to_inlines(html)
                .iter()
                .all(|n| n.plain_text().is_empty());
            if cur_empty {
                // B-3（原版 editor.js 退格分支口径）：空段退
                // 格沿文档序向前跳过**全部**连续原子块，落到
                // 更早文本块末尾一步到位；前面只有原子块/无
                // 块时保留空段、什么都不做（原版 preventDefault
                // 保留空段，避免删除后选区失焦）。全程不删任
                // 何非文本块——原子块原样保留，删卡仍走长按/
                // 右键菜单明路（键盘不变量不破：本支只删空段
                // 本身）。此前实现为删空段+选中紧邻原子块
                // （K3 落点），需再按一次退格且仍无文本光标，
                // 本次按原版与 landing_plan 批 4 口径改落点。
                let mut target: Option<Loc> = None;
                for j in (0..ai).rev() {
                    match prev_sibling(&d, Loc::Top(j + 1)) {
                        PrevKind::Text(t) => {
                            target = Some(t);
                            break;
                        }
                        PrevKind::Atomic(_) => {}
                        PrevKind::None => break,
                    }
                }
                match target {
                    Some(t) => {
                        let target_id = node_at(&d, t).id.clone().unwrap_or_default();
                        let end = plain_len(node_at(&d, t));
                        remove_cur(&mut d);
                        doc.set(d);
                        focus_req.set(Some((target_id.clone(), end)));
                        diag::log(
                            "EDIT",
                            &format!(
                                "merge: empty block removed over atomics, caret to end of {target_id}"
                            ),
                        );
                    }
                    None => {
                        diag::log(
                            "EDIT",
                            "merge: empty block kept (only atomics before)",
                        );
                    }
                }
            } else {
                // 键盘删块收口（K2）：非空块块首退格撞上原子
                // 块时不再删卡（旧行为与「文本被吸入原子 div
                // 后被 parser 丢弃」的原版缺陷同为键盘直删非
                // 文本块，一并收口）——至多把该卡带入选中态
                // （与空段支同落点），两块与文本全保留。
                sel_block.set(Some(atom_id.clone()));
                diag::log(
                    "EDIT",
                    &format!("merge: backspace before atomic {atom_id} selected (kept)"),
                );
            }
        }
    }
}

/// 前向删除合并的目标分类：文档顺序里**紧邻**的
/// 下一个块（prev_sibling 的镜像）。列表时目标为
/// 其首项；空列表与不可编辑块同归原子（与
/// prev_sibling 的 classify_top 对空列表同口径）。
pub(super) enum NextKind {
    /// 可编辑文本块（列表时为其首项）：常规合并
    /// 目标。
    Text(Loc),
    /// 原子块（图片/卡片/分割线等不可编辑顶层
    /// 块，含空列表）。
    Atomic(usize),
    /// 没有下一个块。
    None,
}

pub(super) fn next_sibling(doc: &[Node], loc: Loc) -> NextKind {
    fn classify_top(doc: &[Node], i: usize) -> NextKind {
        let ty = doc[i].block_type().unwrap_or("");
        if is_text_block(ty) {
            NextKind::Text(Loc::Top(i))
        } else if ty == "bulleted-list" || ty == "numbered-list" {
            match doc[i].children.as_ref() {
                Some(c) if !c.is_empty() => {
                    NextKind::Text(Loc::Item(i, 0))
                }
                _ => NextKind::Atomic(i),
            }
        } else {
            NextKind::Atomic(i)
        }
    }
    match loc {
        Loc::Top(i) => {
            if i + 1 < doc.len() {
                classify_top(doc, i + 1)
            } else {
                NextKind::None
            }
        }
        Loc::Item(li, ii) => {
            let n = doc[li]
                .children
                .as_ref()
                .map(|c| c.len())
                .unwrap_or(0);
            if ii + 1 < n {
                NextKind::Text(Loc::Item(li, ii + 1))
            } else if li + 1 < doc.len() {
                classify_top(doc, li + 1)
            } else {
                NextKind::None
            }
        }
    }
}

/// 前向合并纯核心的结果（宿主可测）：changed =
/// 文档已就地改动（wrapper 才回写 doc 信号）；其
/// 余字段为 wrapper 的投递面。
pub(super) struct FwdMerge {
    pub changed: bool,
    /// 存活块 DOM 回写（块 id、合并后 HTML、接合
    /// 点偏移，__mnSetHtml 口径）。
    pub dom_set: Option<(String, String, usize)>,
    /// 焦点投递（块 id、UTF-16 偏移）。
    pub focus: Option<(String, usize)>,
    /// 原子块带入选中态（op_merge 的 sel_block 同
    /// 面）。
    pub select: Option<String>,
    /// Diag 行（EDIT 面全文，wrapper 原样落行）。
    pub diag: Option<String>,
}

/// 块末前向删除合并的纯核心（B-05）：op_merge 的
/// 镜像，与原生 mergeBlockForward /
/// mergeListItemForward 同口径——内容恒并入较
/// 早的存活单元、光标落接合处；当前块为空时删
/// 块、向后跳过原子块与列表落最近文本块块首
/// （无目标保留空块；列表只剩空项时整表转空
/// 段）；下一块为原子块时不删、只带入选中态
/// （键盘永不删非文本块）。make_block 为新块工
/// 厂（整表转空段用：wrapper 注入 new_block，
/// 宿主测试注入字面量工厂——gen_id 主机靶不可
/// 用，同真块型测试先例）。
pub(super) fn merge_forward_core(
    d: &mut Vec<Node>,
    loc: Loc,
    cur_inlines: Vec<Node>,
    make_block: &mut dyn FnMut(&str) -> Node,
) -> FwdMerge {
    let mut out = FwdMerge {
        changed: false,
        dom_set: None,
        focus: None,
        select: None,
        diag: None,
    };
    let cur_empty = cur_inlines
        .iter()
        .all(|n| n.plain_text().is_empty());
    if cur_empty {
        // 空支（退格空支镜像）：先定目标再动手。
        // 列表内空项先在表内落点（删项、落下一项
        // 块首）；末项与顶层空块出表/出块向后扫描
        // 顶层文本块（跳过原子块与列表）。
        let top_from = match loc {
            Loc::Item(li, ii) => {
                let n = d[li]
                    .children
                    .as_ref()
                    .map(|c| c.len())
                    .unwrap_or(0);
                if ii + 1 < n {
                    let next_id = d[li].children.as_ref()
                        .unwrap()[ii + 1]
                        .id
                        .clone()
                        .unwrap_or_default();
                    d[li].children.as_mut().unwrap().remove(ii);
                    out.changed = true;
                    out.focus = Some((next_id, 0));
                    return out;
                }
                li + 1
            }
            Loc::Top(i) => i + 1,
        };
        let target = (top_from..d.len()).find(|&j| {
            is_text_block(d[j].block_type().unwrap_or(""))
        });
        match target {
            Some(t) => {
                let target_id =
                    d[t].id.clone().unwrap_or_default();
                let was_item = matches!(loc, Loc::Item(..));
                match loc {
                    Loc::Top(i) => {
                        d.remove(i);
                    }
                    Loc::Item(li, ii) => {
                        d[li]
                            .children
                            .as_mut()
                            .unwrap()
                            .remove(ii);
                        if d[li]
                            .children
                            .as_ref()
                            .map(|c| c.is_empty())
                            .unwrap_or(false)
                        {
                            d.remove(li);
                        }
                    }
                }
                out.changed = true;
                out.focus = Some((target_id.clone(), 0));
                out.diag = Some(format!(
                    "mergeForward: empty {} removed over \
                     atomics, caret to start of {target_id}",
                    if was_item { "item" } else { "block" }
                ));
            }
            None => {
                // 无目标：列表只剩此空项时整表转空
                // 段（退格空首项 whole-list 镜像）；
                // 其余保留空块、无动作。
                if let Loc::Item(li, _) = loc {
                    let n = d[li]
                        .children
                        .as_ref()
                        .map(|c| c.len())
                        .unwrap_or(0);
                    if n == 1 {
                        let para = make_block("paragraph");
                        let pid =
                            para.id.clone().unwrap_or_default();
                        d[li] = para;
                        out.changed = true;
                        out.focus = Some((pid, 0));
                        out.diag = Some(
                            "mergeForward: whole list to \
                             empty paragraph (last empty \
                             item)"
                                .to_string(),
                        );
                        return out;
                    }
                }
                out.diag = Some(
                    "mergeForward: empty block kept \
                     (only atomics after)"
                        .to_string(),
                );
            }
        }
        return out;
    }
    match next_sibling(d, loc) {
        NextKind::None => out,
        NextKind::Text(next_loc) => {
            // 接合点 = 当前块活 DOM 文本的 UTF-16
            // 长（plain_len 同口径）。
            let junction: usize = cur_inlines
                .iter()
                .map(|n| n.plain_text().encode_utf16().count())
                .sum();
            let cur_id =
                node_at(d, loc).id.clone().unwrap_or_default();
            let mut kids = cur_inlines;
            kids.extend(
                node_at(d, next_loc)
                    .children
                    .clone()
                    .unwrap_or_default(),
            );
            let merged_html = inlines_to_editor_html_painted(&kids);
            node_at_mut(d, loc).children = Some(kids);
            // 摘除下一单元（op_merge 的 remove_cur
            // 镜像：删首项时存续首项原号不变 →
            // start +1；表空删表）。
            match next_loc {
                Loc::Top(i) => {
                    d.remove(i);
                }
                Loc::Item(li, ii) => {
                    d[li].children.as_mut().unwrap().remove(ii);
                    if d[li]
                        .children
                        .as_ref()
                        .map(|c| c.is_empty())
                        .unwrap_or(false)
                    {
                        d.remove(li);
                    } else if ii == 0 {
                        shift_list_start(&mut d[li], 1);
                    }
                }
            }
            out.changed = true;
            out.dom_set =
                Some((cur_id.clone(), merged_html, junction));
            out.focus = Some((cur_id, junction));
            out
        }
        NextKind::Atomic(ai) => {
            // 键盘删块收口（K2 镜像）：非空块块末
            // 前向删除撞上原子块时不删卡，只把该
            // 卡带入选中态，两块与文本全保留。
            let atom_id =
                d[ai].id.clone().unwrap_or_default();
            out.select = Some(atom_id.clone());
            out.diag = Some(format!(
                "mergeForward: delete before atomic \
                 {atom_id} selected (kept)"
            ));
            out
        }
    }
}

/// 块末前向删除合并（B-05）：桥在块末 Delete 时
/// 发 mergeForward（当前块活 DOM 的 innerHTML，
/// 与 merge 同面）。语义全在 merge_forward_core，
/// 本函数只做信号投递与 Diag 落行。
pub(super) fn op_merge_forward(
    doc: &mut Signal<Vec<Node>>,
    bid: &str,
    html: &str,
    focus_req: &mut Signal<Option<(String, usize)>>,
    dom_set: &mut Signal<Option<(String, String, usize)>>,
    sel_block: &mut Signal<Option<String>>,
) {
    let mut d = doc.read().clone();
    let Some(loc) = find_loc(&d, bid) else {
        diag::log(
            "EDIT",
            &format!("mergeForward: block not found {bid}"),
        );
        return;
    };
    let cur_inlines = editor_html_to_inlines(html);
    let r = merge_forward_core(
        &mut d,
        loc,
        cur_inlines,
        &mut |ty| new_block(ty),
    );
    if r.changed {
        doc.set(d);
    }
    if let Some(ds) = r.dom_set {
        dom_set.set(Some(ds));
    }
    if let Some(f) = r.focus {
        focus_req.set(Some(f));
    }
    if let Some(s) = r.select {
        sel_block.set(Some(s));
    }
    if let Some(line) = r.diag {
        diag::log("EDIT", &line);
    }
}

/// 跨块选区替换（跨块语义组）：桥的虚拟选区在删除/覆打/
/// 回车/粘贴时发 replaceRange。语义对原版单宿主的原生选
/// 区：起止单元各取选区外侧（头/尾）行内，中间文本块整
/// 块删除，头+插入文本+尾并成结果块列置于起始单元处；
/// 光标落插入末尾（回车时落尾块首）。
/// sync 先行全量同步（与 moveBlock/撤销同口径），保证模
/// 型与活 DOM 一致再手术。from_start/to_end 是 Ctrl+A 的
/// 全文标记。
/// 键盘删块收口（K5）：选区内及 Ctrl+A 首尾外侧的原子块
/// 全程存活、原位保留，替换按原子边界分段——首段承接
/// head+插入文本，尾行内由末段首位的新块承接（回车时尾
/// 归末段、光标随之）；无原子介入时与旧行为逐字不变。
#[allow(clippy::too_many_arguments)]
pub(super) fn op_replace_range(
    doc: &mut Signal<Vec<Node>>,
    a_bid: &str,
    a_off: usize,
    f_bid: &str,
    f_off: usize,
    text: &str,
    enter: bool,
    from_start: bool,
    to_end: bool,
    sync: Option<&str>,
    focus_req: &mut Signal<Option<(String, usize)>>,
    dom_set: &mut Signal<Option<(String, String, usize)>>,
) {
    let mut d = doc.read().clone();
    if let Some(s) = sync {
        apply_sync_map(&mut d, s);
    }
    let (Some(a_loc), Some(f_loc)) = (find_loc(&d, a_bid), find_loc(&d, f_bid)) else {
        diag::log("EDIT", "replaceRange: endpoint not found");
        return;
    };
    let units = editable_units(&d);
    let (Some(ia), Some(ie)) = (
        units.iter().position(|u| *u == a_loc),
        units.iter().position(|u| *u == f_loc),
    ) else {
        diag::log("EDIT", "replaceRange: endpoint not editable unit");
        return;
    };
    let ((s_loc, s_off), (e_loc, e_off)) = if ia <= ie {
        ((a_loc, a_off), (f_loc, f_off))
    } else {
        ((f_loc, f_off), (a_loc, a_off))
    };
    let s_kids = node_at(&d, s_loc).children.clone().unwrap_or_default();
    let (head, _) = split_inlines_at(&s_kids, s_off);
    let e_kids = node_at(&d, e_loc).children.clone().unwrap_or_default();
    let (_, tail) = split_inlines_at(&e_kids, e_off);
    let head_len = inlines_len(&head);

    // K5 分段路径：选区内有原子块存活时按原子边界分段重
    // 组（无原子时走下方原路径，行为逐字不变）。
    let s_top = match s_loc {
        Loc::Top(i) => i,
        Loc::Item(li, _) => li,
    };
    let e_top = match e_loc {
        Loc::Top(i) => i,
        Loc::Item(li, _) => li,
    };
    let atoms_kept = (s_top + 1..e_top)
        .filter(|&t| is_atomic_class(&d[t]))
        .count();
    if atoms_kept > 0 {
        let s_id = node_at(&d, s_loc).id.clone().unwrap_or_default();
        // 首段列：head + 插入文本逐行成列（尾行内不并入首
        // 段，由末段承接）；回车时首段只有 head、尾归末段。
        let mut seg_cols: Vec<Vec<Node>> = Vec::new();
        let (caret_in_tail, caret_col, caret_off);
        if enter {
            seg_cols.push(head);
            caret_in_tail = true;
            caret_col = 0;
            caret_off = 0;
        } else {
            let lines: Vec<&str> = text.split('\n').collect();
            let mut first = head;
            if !lines[0].is_empty() {
                first.push(text_node(lines[0]));
            }
            seg_cols.push(first);
            for mid in &lines[1..] {
                seg_cols.push(if mid.is_empty() {
                    Vec::new()
                } else {
                    vec![text_node(mid)]
                });
            }
            caret_in_tail = false;
            caret_col = seg_cols.len() - 1;
            caret_off = if lines.len() > 1 {
                lines[lines.len() - 1].encode_utf16().count()
            } else {
                head_len + text.encode_utf16().count()
            };
        }
        // 末段承接列：尾行内成新块落末段首位（原尾单元随选
        // 区移除，避免其非受控 DOM 残留旧文与模型脱节）；
        // 非回车且尾为空时不立空块——全选清空后只留首段一
        // 个空段承载光标。
        let tail_col: Option<Vec<Node>> = if enter {
            Some(tail)
        } else if tail.iter().all(|n| n.plain_text().is_empty()) {
            None
        } else {
            Some(tail)
        };
        // 实例化：首段第 0 列写回起始单元、其余列新建块；
        // 末段列新建块（止端为列表项时作列表项进原列表）。
        let mut seg_ids: Vec<String> = vec![s_id.clone()];
        let mut seg_extra: Vec<Node> = Vec::new();
        for kids in seg_cols.iter().skip(1) {
            let mut b = match s_loc {
                Loc::Top(_) => new_block("paragraph"),
                Loc::Item(..) => new_block("list-item"),
            };
            b.children = Some(kids.clone());
            seg_ids.push(b.id.clone().unwrap_or_default());
            seg_extra.push(b);
        }
        let mut tail_block: Option<Node> = None;
        let mut tail_id = String::new();
        if let Some(kids) = &tail_col {
            let mut b = match e_loc {
                Loc::Top(_) => new_block("paragraph"),
                Loc::Item(..) => new_block("list-item"),
            };
            b.children = Some(kids.clone());
            tail_id = b.id.clone().unwrap_or_default();
            tail_block = Some(b);
        }
        // 按文档顺序重组：原子块原位保留，其余按段落位。
        let mut out: Vec<Node> = Vec::new();
        for (t, block) in d.iter().enumerate() {
            if t < s_top {
                if outside_survives(block, from_start) {
                    out.push(block.clone());
                }
                continue;
            }
            if t > e_top {
                if outside_survives(block, to_end) {
                    out.push(block.clone());
                }
                continue;
            }
            if t == s_top {
                match s_loc {
                    Loc::Top(_) => {
                        let mut b = block.clone();
                        b.children = Some(seg_cols[0].clone());
                        out.push(b);
                        out.extend(seg_extra.iter().cloned());
                    }
                    Loc::Item(_, s_ii) => {
                        let mut list = block.clone();
                        let items = list.children.clone().unwrap_or_default();
                        let mut kids: Vec<Node> = Vec::new();
                        if !from_start {
                            kids.extend(items[..s_ii].iter().cloned());
                        }
                        let mut first_item = items[s_ii].clone();
                        first_item.children = Some(seg_cols[0].clone());
                        kids.push(first_item);
                        kids.extend(seg_extra.iter().cloned());
                        // E-17 ①：Ctrl+A 自文档首起删时头部
                        // s_ii 项被丢弃，存续首项（原 s_ii 项
                        // 本身）号不变 → start 递增 s_ii。
                        if from_start {
                            shift_list_start(&mut list, s_ii as u64);
                        }
                        list.children = Some(kids);
                        out.push(list);
                    }
                }
                continue;
            }
            if t == e_top {
                if let Loc::Item(_, e_ii) = e_loc {
                    let items = block.children.clone().unwrap_or_default();
                    let mut kids: Vec<Node> = Vec::new();
                    if let Some(tb) = &tail_block {
                        kids.push(tb.clone());
                    }
                    if !to_end {
                        kids.extend(items[e_ii + 1..].iter().cloned());
                    }
                    if !kids.is_empty() {
                        let mut list = block.clone();
                        // E-17 ①：止表头部项全丢：新首项为尾
                        // 项（原 e_ii 项的尾段）时 start 递增
                        // e_ii；无尾项、由原 e_ii+1 项存续时
                        // 递增 e_ii+1——均保其原显示号。
                        let removed = if tail_block.is_some() {
                            e_ii
                        } else {
                            e_ii + 1
                        };
                        shift_list_start(&mut list, removed as u64);
                        list.children = Some(kids);
                        out.push(list);
                    }
                } else if let Some(tb) = &tail_block {
                    out.push(tb.clone());
                }
                continue;
            }
            // s_top < t < e_top：原子块存活；文本块与含项列
            // 表整块在选区内，丢弃。
            if is_atomic_class(block) {
                out.push(block.clone());
            }
        }
        doc.set(out);
        let (caret_id, caret_final) = if caret_in_tail {
            (tail_id.clone(), caret_off)
        } else {
            (seg_ids[caret_col].clone(), caret_off)
        };
        let unit0_caret = if !caret_in_tail && caret_col == 0 {
            caret_off
        } else {
            inlines_len(&seg_cols[0])
        };
        dom_set.set(Some((
            s_id.clone(),
            inlines_to_editor_html_painted(&seg_cols[0]),
            unit0_caret,
        )));
        focus_req.set(Some((caret_id, caret_final)));
        diag::log(
            "EDIT",
            &format!(
                "replace range {a_bid}@{a_off}..{f_bid}@{f_off} ins={}B enter={enter} atoms kept={atoms_kept}",
                text.len()
            ),
        );
        return;
    }

    // 结果块列（行内列）与光标落点（第几列、列内 UTF-16）
    let mut result: Vec<Vec<Node>> = Vec::new();
    let (caret_unit, caret_off);
    if enter {
        result.push(head);
        result.push(tail);
        caret_unit = 1;
        caret_off = 0;
    } else {
        let lines: Vec<&str> = text.split('\n').collect();
        let mut first = head;
        if !lines[0].is_empty() {
            first.push(text_node(lines[0]));
        }
        result.push(first);
        if lines.len() > 2 {
            for mid in &lines[1..lines.len() - 1] {
                result.push(if mid.is_empty() {
                    Vec::new()
                } else {
                    vec![text_node(mid)]
                });
            }
        }
        if lines.len() > 1 {
            let last = lines[lines.len() - 1];
            let mut last_kids: Vec<Node> = Vec::new();
            if !last.is_empty() {
                last_kids.push(text_node(last));
            }
            last_kids.extend(tail);
            result.push(last_kids);
            caret_unit = result.len() - 1;
            caret_off = last.encode_utf16().count();
        } else {
            let tl = text.encode_utf16().count();
            result[0].extend(tail);
            caret_unit = 0;
            caret_off = head_len + tl;
        }
    }

    let s_top = match s_loc {
        Loc::Top(i) => i,
        Loc::Item(li, _) => li,
    };
    let e_top = match e_loc {
        Loc::Top(i) => i,
        Loc::Item(li, _) => li,
    };
    let s_id = node_at(&d, s_loc).id.clone().unwrap_or_default();

    // 结果列实例化：第 0 列写回起始单元（保 id/类型），其
    // 余列新建块（顶层段落 / 列表内列表项），记 id 供落点。
    let mut result_ids: Vec<String> = vec![s_id.clone()];
    let mut extra_blocks: Vec<Node> = Vec::new();
    for kids in result.iter().skip(1) {
        let mut b = match s_loc {
            Loc::Top(_) => new_block("paragraph"),
            Loc::Item(..) => new_block("list-item"),
        };
        b.children = Some(kids.clone());
        result_ids.push(b.id.clone().unwrap_or_default());
        extra_blocks.push(b);
    }

    // 按文档顺序重组：起始容器写回结果列，中间整块丢弃，
    // 止容器为止项时保留未覆盖的尾项，其余按 from/to 标记。
    // 端点外侧块的存活走 outside_survives 契约单点（与 K5
    // 路径同口径）：顶到首/尾时外侧原子块存活——旧实现此
    // 处只看 from/to 标记，文档首/尾原子在端点间无原子、
    // 走本路径时被连带丢弃（数据丢失，见 fix_web_xsel_edge）。
    let mut out: Vec<Node> = Vec::new();
    for (t, block) in d.iter().enumerate() {
        if t < s_top {
            if outside_survives(block, from_start) {
                out.push(block.clone());
            }
            continue;
        }
        if t > e_top {
            if outside_survives(block, to_end) {
                out.push(block.clone());
            }
            continue;
        }
        if t == s_top {
            match s_loc {
                Loc::Top(_) => {
                    let mut b = block.clone();
                    b.children = Some(result[0].clone());
                    out.push(b);
                    out.extend(extra_blocks.iter().cloned());
                }
                Loc::Item(_, s_ii) => {
                    let mut list = block.clone();
                    let items = list.children.clone().unwrap_or_default();
                    let mut kids: Vec<Node> = Vec::new();
                    if !from_start {
                        kids.extend(items[..s_ii].iter().cloned());
                    }
                    let mut first_item = items[s_ii].clone();
                    first_item.children = Some(result[0].clone());
                    kids.push(first_item);
                    kids.extend(extra_blocks.iter().cloned());
                    // E-17 ①：同 K5 分段路径口径——from_start
                    // 时头部 s_ii 项被丢弃，start 递增 s_ii。
                    if from_start {
                        shift_list_start(&mut list, s_ii as u64);
                    }
                    if s_top == e_top {
                        if let Loc::Item(_, e_ii) = e_loc {
                            if !to_end {
                                kids.extend(items[e_ii + 1..].iter().cloned());
                            }
                        }
                    }
                    list.children = Some(kids);
                    out.push(list);
                }
            }
            continue;
        }
        if t == e_top {
            // 止容器（与起始容器不同）：止单元为列表项时保
            // 留其后未覆盖的项；顶层止块整块已被尾行内抽
            // 走，直接丢弃（to_end 时尾项一并丢弃）。
            if let Loc::Item(_, e_ii) = e_loc {
                if !to_end {
                    let items = block.children.clone().unwrap_or_default();
                    let rest_items: Vec<Node> = items[e_ii + 1..].to_vec();
                    if !rest_items.is_empty() {
                        let mut list = block.clone();
                        // E-17 ①：止表头部 e_ii+1 项全丢，存续
                        // 首项原号不变 → start 递增 e_ii+1（本路
                        // 径尾行内已抽入起始段、无尾项存续）。
                        shift_list_start(&mut list, (e_ii + 1) as u64);
                        list.children = Some(rest_items);
                        out.push(list);
                    }
                }
            }
            continue;
        }
        // s_top < t < e_top：整块在选区内，丢弃
    }
    doc.set(out);

    let caret_id = result_ids[caret_unit].clone();
    let unit0_caret = if caret_unit == 0 {
        caret_off
    } else {
        inlines_len(&result[0])
    };
    dom_set.set(Some((s_id.clone(), inlines_to_editor_html_painted(&result[0]), unit0_caret)));
    focus_req.set(Some((caret_id, caret_off)));
    diag::log(
        "EDIT",
        &format!("replace range {a_bid}@{a_off}..{f_bid}@{f_off} ins={}B enter={enter}", text.len()),
    );
}

/// 粘贴 URL 生成卡片（原版 insertLinkCardAtDOM 口径）：当前
/// 块按光标拆分（前段留原块、后段成新段落），卡片插中间；
/// 音乐域名 → musicCard，其余 → link-card，均先 loading
/// 再由 spawn_resolve_card 回填 meta。remain 非空时在卡后
/// 另起一段（原版「剩余文本保留为卡后段落」）并聚焦它。
pub(super) fn op_paste_card(
    doc: &mut Signal<Vec<Node>>,
    bid: &str,
    url: &str,
    remain: &str,
    before_html: &str,
    after_html: &str,
    focus_req: &mut Signal<Option<(String, usize)>>,
) -> Option<String> {
    const MUSIC_HOSTS: [&str; 6] = [
        "music.163.com",
        "163cn.tv",
        "y.qq.com",
        "i.y.qq.com",
        "open.spotify.com",
        "music.apple.com",
    ];
    let is_music = MUSIC_HOSTS.iter().any(|h| url.contains(h));
    let mut d = doc.read().clone();
    let loc = find_loc(&d, bid)?;
    let before = editor_html_to_inlines(before_html);
    let after = editor_html_to_inlines(after_html);
    node_at_mut(&mut d, loc).children = Some(before);
    let top_idx = match loc {
        Loc::Top(i) => i,
        Loc::Item(li, _) => li,
    };
    let mut card = new_block(if is_music { "musicCard" } else { "link-card" });
    card.url = Some(url.to_string());
    card.status = Some("loading".to_string());
    let card_id = card.id.clone().unwrap_or_default();
    let mut at = top_idx + 1;
    d.insert(at, card);
    at += 1;
    let mut focus: Option<(String, usize)> = None;
    if !remain.trim().is_empty() {
        let mut pnode = new_block("paragraph");
        pnode.children = Some(vec![text_node(remain.trim())]);
        let pid = pnode.id.clone().unwrap_or_default();
        d.insert(at, pnode);
        at += 1;
        focus = Some((pid, usize::MAX));
    }
    let after_text: String = after.iter().map(|n| n.plain_text()).collect();
    if !after_text.is_empty() {
        let mut pnode = new_block("paragraph");
        pnode.children = Some(after);
        let pid = pnode.id.clone().unwrap_or_default();
        d.insert(at, pnode);
        if focus.is_none() {
            focus = Some((pid, 0));
        }
    }
    if focus.is_none() {
        // 原版 insertAtomicBlockToDOM 恒保证卡片后有可编辑块
        // 并聚焦其开头：remain/after 都为空时，卡后现成的文本
        // 块直接用；不是文本块（或没有下一块）就补空段落。
        // 缺这一步时光标会滞留在卡片之前的原段落里。
        let card_at = top_idx + 1;
        let next_is_text = d
            .get(card_at + 1)
            .map(|n| is_text_block(n.block_type().unwrap_or("")))
            .unwrap_or(false);
        if next_is_text {
            let pid = d[card_at + 1].id.clone().unwrap_or_default();
            if !pid.is_empty() {
                focus = Some((pid, 0));
            }
        } else {
            let pnode = new_block("paragraph");
            let pid = pnode.id.clone().unwrap_or_default();
            d.insert(card_at + 1, pnode);
            focus = Some((pid, 0));
        }
    }
    diag::log("CARD", &format!("skeleton {card_id}"));
    doc.set(d);
    if let Some(f) = focus {
        focus_req.set(Some(f));
    }
    Some(card_id)
}

/// 极小 base64 解码（粘贴图片字节通路；无第三方依赖）。
pub(super) fn b64_decode(s: &str) -> Vec<u8> {
    let mut table = [255u8; 256];
    for (i, c) in b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        .iter()
        .enumerate()
    {
        table[*c as usize] = i as u8;
    }
    let mut out = Vec::with_capacity(s.len() * 3 / 4);
    let mut acc: u32 = 0;
    let mut nbits = 0u32;
    for &b in s.as_bytes() {
        if b == b'=' {
            break;
        }
        let v = table[b as usize];
        if v == 255 {
            continue;
        }
        acc = (acc << 6) | v as u32;
        nbits += 6;
        if nbits >= 8 {
            nbits -= 8;
            out.push((acc >> nbits) as u8);
        }
    }
    out
}

/// 单块光标处的多行纯文本粘贴（桥 pasteText）：首行并入
/// 当前块保其类型，中间行各成新段，末行带上光标后的原内
/// 容，当前块 DOM 由 dom_set 回写对齐。与跨块选区替换的
/// op_replace_range 是两条独立路径（批 1 B-8 衔接）：后者
/// 对跨段选区的替换文本同样按行拆块——2026-11-23 双侧
/// 活体量测证实原版 insertText+parse 对跨块选区粘贴亦按
/// 行落块（含 \n\n 生成空块），两侧口径一致，非死代码、
/// 不再合并。
pub(super) fn op_paste_text(
    doc: &mut Signal<Vec<Node>>,
    bid: &str,
    before_html: &str,
    after_html: &str,
    lines: &[String],
    focus_req: &mut Signal<Option<(String, usize)>>,
    dom_set: &mut Signal<Option<(String, String, usize)>>,
) {
    if lines.len() < 2 {
        return;
    }
    let mut d = doc.read().clone();
    let Some(loc) = find_loc(&d, bid) else {
        diag::log("EDIT", &format!("pasteText: block not found {bid}"));
        return;
    };
    let before = editor_html_to_inlines(before_html);
    let after = editor_html_to_inlines(after_html);
    let mut first_kids = before;
    first_kids.push(text_node(&lines[0]));
    let first_html = inlines_to_editor_html_painted(&first_kids);
    let first_len = inlines_len(&first_kids);
    node_at_mut(&mut d, loc).children = Some(first_kids);

    let last_idx = lines.len() - 1;
    let mut new_blocks: Vec<Node> = Vec::new();
    for (k, line) in lines.iter().enumerate().skip(1) {
        let mut kids = vec![text_node(line)];
        if k == last_idx {
            kids.extend(after.clone());
        }
        let mut b = match loc {
            Loc::Top(_) => new_block("paragraph"),
            Loc::Item(..) => new_block("list-item"),
        };
        b.children = Some(kids);
        new_blocks.push(b);
    }
    let last_id = new_blocks
        .last()
        .and_then(|b| b.id.clone())
        .unwrap_or_default();
    let last_len = lines[last_idx].encode_utf16().count();
    match loc {
        Loc::Top(i) => {
            for (k, b) in new_blocks.into_iter().enumerate() {
                d.insert(i + 1 + k, b);
            }
        }
        Loc::Item(li, ii) => {
            for (k, b) in new_blocks.into_iter().enumerate() {
                d[li].children.as_mut().unwrap().insert(ii + 1 + k, b);
            }
        }
    }
    doc.set(d);
    dom_set.set(Some((bid.to_string(), first_html, first_len)));
    focus_req.set(Some((last_id, last_len)));
    diag::log("EDIT", &format!("paste text {} lines into {bid}", lines.len()));
}

/// md 源段落 → 纯文本（去围栏/引用/列表前缀），转换出口径。
pub(super) fn strip_md_prefixes(text: &str) -> String {
    match crate::blocks::md_classify(text) {
        Some(crate::blocks::MdKind::Code(code)) => code,
        Some(crate::blocks::MdKind::Callout { body, .. }) => body.join("\n"),
        Some(crate::blocks::MdKind::List { items, .. }) => items.join("\n"),
        Some(crate::blocks::MdKind::Rich(src)) => src,
        Some(crate::blocks::MdKind::Heading { text, .. }) => text,
        Some(crate::blocks::MdKind::Quote(paras)) => paras.join("\n"),
        Some(crate::blocks::MdKind::Table { .. }) => text.to_string(),
        Some(crate::blocks::MdKind::Divider) => text.to_string(),
        None => text.to_string(),
    }
}

/// 智能前缀命中（原版 editor.js:1919-1956 的 PATTERNS 表，
/// 逐条镜像其 JS 正则语义）：对段落首叶文本（S3 字面口径
/// 下即整段纯文本）判定。(.+) 不跨行——多行文本只看首行，
/// 首行之外的内容在原版转换时一并丢弃，此处同口径。
pub(super) enum PrefixHit {
    Heading(u8, String),
    Quote(String),
    Todo(String),
    Divider,
}

pub(super) fn smart_prefix_match(raw: &str) -> Option<PrefixHit> {
    if raw.is_empty() {
        return None;
    }
    let first_line = raw.split('\n').next().unwrap_or("");
    // ### / ## / # + 字面空格 + 至少一字符（捕获 trim 后为正文）
    for (prefix, level) in [("### ", 3u8), ("## ", 2), ("# ", 1)] {
        if let Some(rest) = first_line.strip_prefix(prefix) {
            if !rest.is_empty() {
                return Some(PrefixHit::Heading(level, rest.trim().to_string()));
            }
        }
    }
    // > + 至少一字符；负向前瞻 (?!\s*\[!\S)：> [!TYPE] 是
    // 标注源段、不转引用（与 md_classify 的 Callout 同界）
    if let Some(rest) = first_line.strip_prefix('>') {
        if !rest.is_empty() {
            let t = rest.trim_start();
            let callout = t.starts_with("[!")
                && t[2..].chars().next().is_some_and(|c| !c.is_whitespace());
            if !callout {
                return Some(PrefixHit::Quote(rest.trim().to_string()));
            }
        }
    }
    // [ ] / [] + 字面空格 + 至少一字符 → 待办（未勾选）
    for prefix in ["[ ] ", "[] "] {
        if let Some(rest) = first_line.strip_prefix(prefix) {
            if !rest.is_empty() {
                return Some(PrefixHit::Todo(rest.trim().to_string()));
            }
        }
    }
    // 分隔线：全文恰为 ---（原版 exact 全串相等，不 trim）
    if raw == "---" {
        return Some(PrefixHit::Divider);
    }
    None
}

/// 智能前缀扫描（原版 editor.js:1915-1996）：扫全 doc 顶层
/// 段落（文档序），首个命中者转块型、每周期只转一处，返回
/// (被转换块 id, 聚焦块 id, 光标偏移)。转换形态与斜杠转换
/// 同构（apply_type 口径：同 id、单文本子节点、类型字段先
/// 清后设）；焦点落新块文末（原版 focusEditableWithCaret
/// (caretAt = 转换后文本长度)）。divider 无正文：原版只
/// 原地替换、不补尾随段，焦点落 divider 本身（caretAt
/// =0，聚焦 id 与被转换 id 同为该块）。第四元是被转换块的
/// 编辑态 HTML（dom_set 回写用：非受控块不会自己重渲染，
/// 转换改了文本必须同步改写活 DOM，与 slashApply 同口径）；
/// divider 的旧元素随类型变更卸载，无需回写，为 None。
pub(super) fn apply_smart_prefix(
    doc: &mut Signal<Vec<Node>>,
) -> Option<(String, String, usize, Option<String>)> {
    let mut d = doc.read().clone();
    for i in 0..d.len() {
        if d[i].block_type() != Some("paragraph") {
            continue;
        }
        let raw = d[i].plain_text();
        let Some(hit) = smart_prefix_match(&raw) else {
            continue;
        };
        let bid = d[i].id.clone().unwrap_or_default();
        match hit {
            PrefixHit::Divider => {
                // 原版 editor.js 智能前缀 `---`：只原地替换为
                // divider、不补尾随段；焦点落 divider 本身
                // （focusEditableWithCaret(命中元素, 0)——
                // divider 无 children 故 caretAt=0）。
                let mut div = new_block("divider");
                div.id = Some(bid.clone());
                div.children = None;
                d[i] = div;
                doc.set(d);
                diag::log("EDIT", &format!("smart prefix -> divider {bid}"));
                return Some((bid.clone(), bid, 0, None));
            }
            PrefixHit::Heading(level, text) => {
                let len = text.chars().count();
                let kids = vec![text_node(&text)];
                let html = inlines_to_editor_html_painted(&kids);
                let n = &mut d[i];
                n.node_type = Some("heading".to_string());
                clear_type_fields(n);
                set_attr(n, "level", json!(level as u64));
                n.children = Some(kids);
                doc.set(d);
                diag::log("EDIT", &format!("smart prefix -> heading{level} {bid}"));
                return Some((bid.clone(), bid, len, Some(html)));
            }
            PrefixHit::Quote(text) => {
                let len = text.chars().count();
                let kids = vec![text_node(&text)];
                let html = inlines_to_editor_html_painted(&kids);
                let n = &mut d[i];
                n.node_type = Some("quote".to_string());
                clear_type_fields(n);
                n.children = Some(kids);
                doc.set(d);
                diag::log("EDIT", &format!("smart prefix -> quote {bid}"));
                return Some((bid.clone(), bid, len, Some(html)));
            }
            PrefixHit::Todo(text) => {
                let len = text.chars().count();
                let kids = vec![text_node(&text)];
                let html = inlines_to_editor_html_painted(&kids);
                let n = &mut d[i];
                n.node_type = Some("todo".to_string());
                clear_type_fields(n);
                set_attr(n, "checked", json!(false));
                n.children = Some(kids);
                doc.set(d);
                diag::log("EDIT", &format!("smart prefix -> todo {bid}"));
                return Some((bid.clone(), bid, len, Some(html)));
            }
        }
    }
    None
}

pub(super) fn apply_type(n: &mut Node, act: &str) {
    match act {
        "heading1" | "heading2" | "heading3" => {
            n.node_type = Some("heading".into());
            let lv: u64 = act[7..].parse().unwrap_or(2);
            clear_type_fields(n);
            set_attr(n, "level", json!(lv));
        }
        "todo" => {
            n.node_type = Some("todo".into());
            clear_type_fields(n);
            set_attr(n, "checked", json!(false));
        }
        "quote" => {
            n.node_type = Some("quote".into());
            clear_type_fields(n);
        }
        "imgTextCard" => {
            // 原版工厂（斜杠审计 S6）：正文被固定占位文替换（不
            // 保留用户原文），attrs 带 fileId:''。占位文走语言
            // 包键（fix_seed_placeholder_i18n，双端同改）：写入
            // 时按当前语言解析、落盘仍为纯文本，存量文档已落
            // 盘字面量是用户内容、不迁移不改写。
            n.node_type = Some("imgTextCard".into());
            clear_type_fields(n);
            n.children = Some(vec![text_node(&crate::i18n::t("media.imgtext_seed"))]);
            set_attr(n, "fileId", json!(""));
        }
        "imageTextRow" => {
            n.node_type = Some("imageTextRow".into());
            clear_type_fields(n);
            n.children = Some(vec![text_node(&crate::i18n::t("media.imgtext_row_seed"))]);
            set_attr(n, "fileId", json!(""));
        }
        "musicCard" => {
            // 原版工厂（斜杠审计 S5）：{url:'', meta:null,
            // status:'input'} 且无 children 键
            n.node_type = Some("musicCard".into());
            clear_type_fields(n);
            n.children = None;
            n.url = Some(String::new());
            n.meta = Some(serde_json::Value::Null);
            n.status = Some("input".to_string());
        }
        _ => {
            n.node_type = Some("paragraph".into());
            clear_type_fields(n);
        }
    }
}

/// 斜杠图片/画廊（斜杠审计 S4，原版 use-slash.js 工厂口径）：
/// 应用即落占位块（image: attrs.fileId=''；gallery:
/// attrs.items=[]）+ 尾随空段落并聚焦之。文件选择留到点占位
/// 块选中后的「选择图片」按钮，不再在应用瞬间弹选择器、
/// 取消即无事发生。
pub(super) fn op_insert_media_placeholder(
    doc: &mut Signal<Vec<Node>>,
    bid: &str,
    gallery: bool,
    focus_req: &mut Signal<Option<(String, usize)>>,
) {
    let mut d = doc.read().clone();
    let Some(loc) = find_loc(&d, bid) else {
        diag::log("EDIT", &format!("media placeholder: block not found {bid}"));
        return;
    };
    let mut ph = new_block(if gallery { "gallery" } else { "image" });
    if gallery {
        set_attr(&mut ph, "items", json!([]));
    } else {
        set_attr(&mut ph, "fileId", json!(""));
    }
    let para = new_block("paragraph");
    let para_id = para.id.clone().unwrap_or_default();
    // 尾随空段（D-14，原版 use-slash needsTrailingParagraph
    // + next-empty 判定）：占位块之后已有现成空段就不多
    // 插，焦点改落该段；否则补一段并聚焦之。
    let mut focus_id = para_id.clone();
    match loc {
        Loc::Top(i) => {
            if next_is_empty_para(&d, i) {
                focus_id = d[i + 1].id.clone().unwrap_or_default();
                d[i] = ph;
            } else {
                d[i] = ph;
                d.insert(i + 1, para);
            }
        }
        Loc::Item(li, ii) => {
            // 列表项里应用：把该项提出列表（与 op_convert 同结构）
            let list = d[li].clone();
            let items = list.children.clone().unwrap_or_default();
            let head: Vec<Node> = items[..ii].to_vec();
            let tail: Vec<Node> = items[ii + 1..].to_vec();
            let mut replacement: Vec<Node> = Vec::new();
            if !head.is_empty() {
                let mut hl = list.clone();
                hl.children = Some(head);
                replacement.push(hl);
            }
            replacement.push(ph);
            // 占位块之后紧跟的是 tail 列表（非空段）或原
            // 列表的下一块：后者已是现成空段时不插新段。
            let next_empty = if tail.is_empty() {
                d.get(li + 1).filter(|n| is_empty_para(n))
            } else {
                None
            };
            if let Some(n) = next_empty {
                focus_id = n.id.clone().unwrap_or_default();
            } else {
                replacement.push(para);
            }
            if !tail.is_empty() {
                let mut tl = list.clone();
                tl.id = Some(gen_id());
                tl.children = Some(tail);
                // E-17 ①：尾表 start 按首项号传递（同 op_split
                // 退出列表口径：原 start + ii + 1）。
                set_list_start(&mut tl, list_start(&list) + (ii + 1) as u64);
                replacement.push(tl);
            }
            d.splice(li..=li, replacement);
        }
    }
    doc.set(d);
    focus_req.set(Some((focus_id, 0)));
    diag::log("EDIT", &format!("slash media placeholder gallery={gallery} {bid}"));
}

/// 行内 runs 按行切分（G1 唯一新算法面，
/// plan_web_native_block_compat §2）：产出与 str::lines()
/// 同口径——尾随换行不产末尾空行、空文本零行、空行产
/// 空 runs。文本节点按 \n 克隆分段（标记随段走）；容器
/// 型行内节点（link 等带 children 者）逐行克隆包裹、子
/// 列递归切分；无文本无子节点者归当前行。文本与子节点
/// 并存的行内节点以文本为准（编辑器回收的 inlines 无
/// 此形态）。
fn split_node_lines(node: &Node, lines: &mut Vec<Vec<Node>>) {
    if let Some(text) = &node.text {
        for (k, part) in text.split('\n').enumerate() {
            if k > 0 {
                lines.push(Vec::new());
            }
            if !part.is_empty() {
                let mut seg = node.clone();
                seg.text = Some(part.to_string());
                lines.last_mut().unwrap().push(seg);
            }
        }
        return;
    }
    if let Some(kids) = &node.children {
        let mut sub: Vec<Vec<Node>> = vec![Vec::new()];
        for k in kids {
            split_node_lines(k, &mut sub);
        }
        for (k, line_kids) in sub.into_iter().enumerate() {
            if k > 0 {
                lines.push(Vec::new());
            }
            if !line_kids.is_empty() {
                let mut wrap = node.clone();
                wrap.children = Some(line_kids);
                lines.last_mut().unwrap().push(wrap);
            }
        }
        return;
    }
    lines.last_mut().unwrap().push(node.clone());
}

pub(super) fn split_inlines_by_line(inlines: &[Node]) -> Vec<Vec<Node>> {
    let total: String = inlines.iter().map(|n| n.plain_text()).collect();
    if total.is_empty() {
        return Vec::new();
    }
    let mut lines: Vec<Vec<Node>> = vec![Vec::new()];
    for n in inlines {
        split_node_lines(n, &mut lines);
    }
    if total.ends_with('\n') {
        lines.pop();
    }
    lines
}

fn list_item_node(id: String, kids: Vec<Node>) -> Node {
    Node {
        node_type: Some("list-item".to_string()),
        id: Some(id),
        children: Some(kids),
        ..Default::default()
    }
}

/// 斜杠转换的真型产出（G1/G2 共用单点，
/// plan_web_native_block_compat §2）：形态换真型、语义
/// 沿现行转换规则——codeBlock 的 runs 保真直入（D-13
/// 不剥前缀口径不变）；callout 与列表先剥 MD 前缀（源
/// 形段落的 runs 是纯文本，剥后以单文本节点承载；未命
/// 中源形时 runs 原样保标记）；列表逐行拆项（不抄原生
/// 的整段塞单项，审计 F-06）；空正文沿现行占位口径
/// （种子文走语言包键 editor.list_seed /
/// editor.callout_seed，见下方两臂注记）；清字段走
/// clear_type_fields。
/// next_id 为列表项 id 工厂（生产传 gen_id、测试注入
/// 序列——主机靶无 wasm 导入）。返回落点覆盖：仅列表
/// 需落到含令牌的项，其余返回 None（调用方落本块
/// tok_pos）。
pub(super) fn apply_true_block_form(
    n: &mut Node,
    act: &str,
    inlines: &[Node],
    tok_pos: usize,
    next_id: &mut dyn FnMut() -> String,
) -> Option<(String, usize)> {
    let cur_text: String = inlines.iter().map(|x| x.plain_text()).collect();
    match act {
        "codeBlock" => {
            n.node_type = Some("codeBlock".to_string());
            clear_type_fields(n);
            n.children = Some(inlines.to_vec());
            None
        }
        "callout" => {
            let plain = strip_md_prefixes(&cur_text);
            let kids = if plain.trim().is_empty() {
                // 空正文种子文走语言包键（fix_factory_
                // seed_i18n_2，同图文卡种子口径）：写入时
                // 按当前语言解析、落盘仍为纯文本，存量
                // 文档已落盘字面量是用户内容、不迁移。
                vec![text_node(&crate::i18n::t("editor.callout_seed"))]
            } else if plain != cur_text {
                vec![text_node(&plain)]
            } else {
                inlines.to_vec()
            };
            n.node_type = Some("callout".to_string());
            clear_type_fields(n);
            n.callout_type = Some("note".to_string());
            n.children = Some(kids);
            None
        }
        _ => {
            // bulletList / numberList
            let plain = strip_md_prefixes(&cur_text);
            let eff: Vec<Node> = if plain != cur_text {
                vec![text_node(&plain)]
            } else {
                inlines.to_vec()
            };
            let mut items: Vec<Node> = Vec::new();
            if plain.trim().is_empty() {
                // 空正文种子文走语言包键（同 callout 臂
                // 注记，fix_factory_seed_i18n_2）。
                items.push(list_item_node(
                    next_id(),
                    vec![text_node(&crate::i18n::t("editor.list_seed"))],
                ));
            } else {
                for line in split_inlines_by_line(&eff) {
                    let kids = if line.is_empty() {
                        vec![empty_text_node()]
                    } else {
                        line
                    };
                    items.push(list_item_node(next_id(), kids));
                }
            }
            n.node_type = Some(
                if act == "bulletList" {
                    "bulleted-list"
                } else {
                    "numbered-list"
                }
                .to_string(),
            );
            clear_type_fields(n);
            if act == "bulletList" {
                remove_start_field(n);
            }
            n.children = Some(items);
            // 落点：令牌所在行 → 对应项（UTF-16 口径，
            // 与 D-11 的 pos 同单位）；项数以切分结果
            // 为准、越界钳末项，光标偏移由落焦钳制。
            let eff_text: String = eff.iter().map(|x| x.plain_text()).collect();
            let items = n.children.as_deref().unwrap();
            let mut start = 0usize;
            let mut focus = None;
            for (idx, line) in eff_text.split('\n').enumerate() {
                let len = line.encode_utf16().count();
                if tok_pos <= start + len {
                    let idx = idx.min(items.len() - 1);
                    focus = Some((
                        items[idx].id.clone().unwrap_or_default(),
                        tok_pos - start,
                    ));
                    break;
                }
                start += len + 1;
            }
            Some(focus.unwrap_or_else(|| {
                (
                    items[items.len() - 1].id.clone().unwrap_or_default(),
                    0,
                )
            }))
        }
    }
}

pub(super) fn op_convert(
    doc: &mut Signal<Vec<Node>>,
    bid: &str,
    act: &str,
    html: &str,
    tok_pos: usize,
    focus_req: &mut Signal<Option<(String, usize)>>,
    _md_edit: &mut Signal<Option<String>>,
) -> Option<(String, usize)> {
    let mut d = doc.read().clone();
    let Some(loc) = find_loc(&d, bid) else {
        diag::log("EDIT", &format!("convert: block not found {bid}"));
        return None;
    };
    let inlines = editor_html_to_inlines(html);

    // 列表项：列表类型互换只改父列表；其余转换把该项提出列表
    if let Loc::Item(li, ii) = loc {
        if act == "bulletList" || act == "numberList" {
            d[li].node_type = Some(
                if act == "bulletList" {
                    "bulleted-list"
                } else {
                    "numbered-list"
                }
                .to_string(),
            );
            // E-17 ①：类型互换生成的新列表 start 默认 1——
            // 清掉旧类型残留的 start 字段（转回 numbered 时
            // 不复活旧起始值）。
            remove_start_field(&mut d[li]);
            doc.set(d);
            // D-11：落点 = 令牌起点（原版 commandCaretOffset）
            focus_req.set(Some((bid.to_string(), tok_pos)));
            diag::log("EDIT", &format!("convert list type -> {act}"));
            return None;
        }
        let list = d[li].clone();
        let items = list.children.clone().unwrap_or_default();
        let mut converted = items[ii].clone();
        let head: Vec<Node> = items[..ii].to_vec();
        let tail: Vec<Node> = items[ii + 1..].to_vec();
        let mut replacement: Vec<Node> = Vec::new();
        if !head.is_empty() {
            let mut hl = list.clone();
            hl.children = Some(head);
            replacement.push(hl);
        }
        let mut focus = (bid.to_string(), 0usize);
        if act == "divider" {
            let mut div = new_block("divider");
            div.id = Some(bid.to_string());
            div.children = None;
            replacement.push(div);
            // 尾随空段（D-14）：divider 之后紧跟的是 tail
            // 列表（非空段）或原列表的下一块；后者已是现
            // 成空段就不多插、焦点落该段，否则补一段。
            let next_empty = if tail.is_empty() {
                d.get(li + 1).filter(|n| is_empty_para(n))
            } else {
                None
            };
            if let Some(n) = next_empty {
                focus = (n.id.clone().unwrap_or_default(), 0);
            } else {
                let para = new_block("paragraph");
                focus = (para.id.clone().unwrap_or_default(), 0);
                replacement.push(para);
            }
        } else {
            if matches!(act, "codeBlock" | "callout") {
                // G2：列表项转代码/提示走真型产出单点
                //（旧路经 apply_type 无此二臂、静默落成
                // 普通段落，转换意图无声丢失）
                apply_true_block_form(&mut converted, act, &inlines, tok_pos, &mut gen_id);
            } else {
                converted.children = Some(inlines);
                apply_type(&mut converted, act);
            }
            // D-11：落点 = 令牌起点，不再恒落项末
            focus = (bid.to_string(), tok_pos);
            replacement.push(converted);
        }
        if !tail.is_empty() {
            let mut tl = list.clone();
            tl.id = Some(gen_id());
            tl.children = Some(tail);
            // E-17 ①：尾表 start 按首项号传递（原 start +
            // ii + 1，被提出项占一号）。
            set_list_start(&mut tl, list_start(&list) + (ii + 1) as u64);
            replacement.push(tl);
        }
        d.remove(li);
        for (k, b) in replacement.into_iter().enumerate() {
            d.insert(li + k, b);
        }
        doc.set(d);
        focus_req.set(Some(focus));
        diag::log("EDIT", &format!("convert lift {bid} -> {act}"));
        return None;
    }

    let Loc::Top(i) = loc else { return None };

    // 代码/列表/Callout：产真块型（裁定 2026-11-27，
    // plan_web_native_block_compat G1）——不再产 MD 源
    // 段落、不压平丢 runs、不进源码编辑态；产出经共用
    // 单点 apply_true_block_form（语义沿现行转换规则：
    // 剥前缀/逐行拆项/占位/清字段），落点 = 令牌起点
    //（列表换算到含令牌的项）。
    if matches!(act, "bulletList" | "numberList" | "codeBlock" | "callout") {
        let focus = {
            let n = node_at_mut(&mut d, loc);
            apply_true_block_form(n, act, &inlines, tok_pos, &mut gen_id)
        };
        // Callout 在原版尾随空段清单内（斜杠审计 S7）
        if act == "callout" && !next_is_empty_para(&d, i) {
            d.insert(i + 1, new_block("paragraph"));
        }
        doc.set(d);
        focus_req.set(Some(focus.unwrap_or((bid.to_string(), tok_pos))));
        diag::log("EDIT", &format!("convert {bid} -> {act}"));
        return None;
    }

    if act == "divider" {
        let mut divider = new_block("divider");
        divider.id = Some(bid.to_string());
        divider.children = None;
        // 尾随空段（D-14）：下一块已是现成空段就不多插、
        // 焦点落该段；否则补一段并聚焦之。
        let focus_id = if next_is_empty_para(&d, i) {
            d[i] = divider;
            d[i + 1].id.clone().unwrap_or_default()
        } else {
            let para = new_block("paragraph");
            let para_id = para.id.clone().unwrap_or_default();
            d[i] = divider;
            d.insert(i + 1, para);
            para_id
        };
        doc.set(d);
        focus_req.set(Some((focus_id, 0)));
        diag::log("EDIT", &format!("convert {bid} -> divider"));
        return None;
    }

    let n = node_at_mut(&mut d, loc);
    n.children = Some(inlines);
    apply_type(n, act);
    // 尾随空段（斜杠审计 S7，原版 needsTrailingParagraph）：
    // todo/musicCard/imgTextCard/imageTextRow 转换后，下一块
    // 不是现成的空段落就补一个（divider/图片/画廊各自已带）
    if matches!(act, "todo" | "musicCard" | "imgTextCard" | "imageTextRow")
        && !next_is_empty_para(&d, i)
    {
        d.insert(i + 1, new_block("paragraph"));
    }
    // 图文卡/混排（D-12）：卡片块本身是原子块、不可落点，
    // 焦点落尾随空段起点（上一步已保证 i+1 为空段——原版
    // shouldFocusAfterBlock 口径）；其余仍落本块。
    let focus = if matches!(act, "imgTextCard" | "imageTextRow") {
        (d[i + 1].id.clone().unwrap_or_default(), 0)
    } else if act == "musicCard" {
        // 音乐卡输入胶囊（原版 use-slash 口径）：聚焦胶囊
        // 且光标落在占位文本末尾（usize::MAX 由 __mnFocus
        // 钳到文本长）
        (bid.to_string(), usize::MAX)
    } else {
        // D-11：落点 = 令牌起点（原版 commandCaretOffset
        // = tokenStart），不再恒落全文末尾
        (bid.to_string(), tok_pos)
    };
    doc.set(d);
    focus_req.set(Some(focus));
    diag::log("EDIT", &format!("convert {bid} -> {act}"));
    None
}

/// 媒体文件处理：上传全部选中文件到 IDB + manifest，再按请求
/// 分发——SetImage 给图文块换图；GalleryPick 给画廊格
/// 换图/追加。
pub(super) async fn handle_media_files(
    mut doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    mut manifest: Signal<String>,
    mut media_req: Signal<Option<MediaReq>>,
    persist: &PersistHandle,
) {
    // 前置弃置链记行（feat_web_diag_decision_coverage）：
    // 此前任一前置缺失都静默返回、选图无反应无从查起；
    // req 缺失是空闲常态（log_once），环境面缺失是真故障。
    let Some(req) = media_req.read().clone() else {
        diag::log_once("media-no-req", "EDIT", "media files dropped: no pending request");
        return;
    };
    media_req.set(None);
    let Some(window) = web_sys::window() else {
        diag::log_warn("EDIT", "media files dropped: no window");
        return;
    };
    let Some(document) = window.document() else {
        diag::log_warn("EDIT", "media files dropped: no document");
        return;
    };
    let Some(input) = document
        .get_element_by_id("file-media")
        .and_then(|e| e.dyn_into::<web_sys::HtmlInputElement>().ok())
    else {
        diag::log_warn("EDIT", "media files dropped: #file-media input missing");
        return;
    };
    let Some(file_list) = input.files() else {
        diag::log_warn("EDIT", "media files dropped: input has no file list");
        return;
    };
    // 先快照后复位：#file-media 为常驻 input，value 不复位则同
    // 文件二次选择不触发 change、选图静默无反应（复现 proven：
    // 换图选同一文件时 INPUT_CLICK 有、CHANGE 无）。原版
    // handleFilesSelected 首行即 e.target.value=''，同此口径；
    // 先快照 File 对象再清值，清值不影响已捕获对象读取。
    let files: Vec<web_sys::File> = (0..file_list.length())
        .filter_map(|i| file_list.get(i))
        .collect();
    input.set_value("");
    let mut man: Value =
        serde_json::from_str(&manifest.read()).unwrap_or_else(|_| json!({"version": 1}));
    if !man.get("attachments").map(|a| a.is_object()).unwrap_or(false) {
        man["attachments"] = json!({});
    }
    let mut fids: Vec<String> = Vec::new();
    let mut rejected_non_image = false;
    for file in &files {
        let name = file.name();
        let mime = file.type_();
        // 失败经错误徽章提示（原版 addWarn 口径，审计 E-3）：
        // 本路径三路（换图/画廊/斜杠媒体）产物均为图片块，
        // 非图片文件整批只提示一次（原版卡片路径以首个文件
        // 判定、画廊逐个过滤后无有效图时提示，合并为此口径）。
        if !mime.starts_with("image/") {
            rejected_non_image = true;
            continue;
        }
        let Ok(buf) = JsFuture::from(file.array_buffer()).await else {
            crate::errbadge::add_warn(&crate::i18n::t("attach.read_failed"), None);
            diag::log("EDIT", &format!("media read err: {name}"));
            continue;
        };
        let bytes = js_sys::Uint8Array::new(&buf).to_vec();
        let fid = gen_id();
        if let Err(e) = persist::put_attachment(&fid, &bytes).await {
            crate::errbadge::add_warn(
                &crate::i18n::t("attach.card_save_failed"),
                Some(&format!("{e:?}")),
            );
            diag::log("EDIT", &format!("media put err: {e:?}"));
            continue;
        }
        man["attachments"][&fid] = json!({"name": name, "type": mime});
        // 选图预登记尺寸（fix_card_edit_image_transi-
        // tions，与原生写入侧预热同义）：字节在手边
        // 先解析自然尺寸回填预留缓存——呈现面呈新
        // fid 时（加图首帧 / 画廊换图后瓦随项重挂）
        // 即有预留几何，不落「加载中」文字占位、
        // 高度不跳。解析失败（异常字节）不登记、
        // 呈现面回退现行行为。
        if let Some((w, h)) = crate::imgsize::parse_image_size(&bytes) {
            crate::imgsize::record_fid_size(&fid, w, h);
            crate::imgsize::note_parsed(&fid, w, h);
        } else {
            crate::imgsize::note_parse_failed(&fid);
        }
        fids.push(fid);
    }
    if rejected_non_image {
        crate::errbadge::add_warn(&crate::i18n::t("attach.image_only"), None);
    }
    if fids.is_empty() {
        diag::log("EDIT", "media files dropped: none usable (rejected or failed)");
        return;
    }
    let man_str = man.to_string();
    manifest.set(man_str.clone());
    let _ = persist::save_manifest(&man_str).await;

    let mut d = doc.read().clone();
    match req {
        MediaReq::SetImage { bid } => {
            if let Some(loc) = find_loc(&d, &bid) {
                // 与旧写口同义：attrs 整替为只含 fileId。
                node_at_mut(&mut d, loc).attrs = moment_core::Attrs {
                    file_id: Some(fids[0].clone()),
                    ..Default::default()
                };
                diag::log("EDIT", &format!("imgtext set image {bid}"));
            } else {
                // 目标块已消失（feat_web_diag_decision_coverage）：
                // 此前字节已存 IDB 却静默弃置、无从对账。
                diag::log_warn(
                    "EDIT",
                    &format!("set image discarded: block {bid} gone ({} files orphaned)", fids.len()),
                );
            }
        }
        MediaReq::GalleryPick { bid, index } => {
            if let Some(loc) = find_loc(&d, &bid) {
                let n = node_at_mut(&mut d, loc);
                // 写路径只产归一形态（去兼容第四步）：先把节点
                // 归一为 attrs.items 对象形（旧 children 形在此
                // 一次性物化），再施加本次 pick——替换与追加都
                // 只写 {fileId} 条目，不再产 children 形。
                ensure_gallery_items_form(n);
                if let Some(items) = n.attrs.items.as_mut() {
                    match index {
                        Some(i) => {
                            if let Some(slot) = items.get_mut(i) {
                                *slot = moment_core::GalleryEntry {
                                    file_id: Some(fids[0].clone()),
                                    url: None,
                                };
                            } else {
                                diag::log_warn(
                                    "EDIT",
                                    &format!(
                                        "gallery pick slot {i} out of range (len {}) for {bid}",
                                        items.len()
                                    ),
                                );
                            }
                        }
                        None => {
                            for f in &fids {
                                items.push(moment_core::GalleryEntry {
                                    file_id: Some(f.clone()),
                                    url: None,
                                });
                            }
                        }
                    }
                } else {
                    diag::log_warn(
                        "EDIT",
                        &format!("gallery pick discarded: block {bid} has no items form"),
                    );
                }
                diag::log("EDIT", &format!("gallery pick {bid} index={index:?}"));
            } else {
                diag::log_warn(
                    "EDIT",
                    &format!("gallery pick discarded: block {bid} gone ({} files orphaned)", fids.len()),
                );
            }
        }
    }
    doc.set(d.clone());
    persist.call(d, title.read().clone(), data);
}

/// 待发输入保险丝的 localStorage 键（与桥侧
/// stashPendingInput 同名同格式：{bid: innerHTML}）。
const PENDING_INPUT_KEY: &str = "moment_pending_input_v1";

/// 待发输入尾巴恢复（批 4 链尾产品红根治）：打字后
/// <80ms 内整页卸载 / 桥拆除 / 切后台时，80ms 防抖
/// inputSync 未及发火、消息通道与异步落盘又赶不上卸
/// 载，桥侧把脏块当前 innerHTML 同步存入 localStorage
/// 保险丝。本函数把属于 doc 的条目经 apply_sync_map
/// 落回模型并摘除已消费条目，未命中的（他篇尾巴）原
/// 样写回等其本篇恢复；返回实际应用的条数。调用点：
/// 启动逐篇（main.rs，赶在列表/深链打开前回写落盘）
/// 与打开备忘的 doc 初始化（应用内卸载场景兜底）。
pub(crate) fn recover_pending_input(doc: &mut Vec<Node>) -> usize {
    let Some(st) = web_sys::window()
        .and_then(|w| w.local_storage().ok().flatten())
    else {
        return 0;
    };
    let Some(raw) = st.get_item(PENDING_INPUT_KEY).ok().flatten() else {
        return 0;
    };
    let Ok(map) = serde_json::from_str::<Map<String, Value>>(&raw) else {
        // 格式损坏：整键作废，避免每次打开重复踩坏数据
        let _ = st.remove_item(PENDING_INPUT_KEY);
        return 0;
    };
    if map.is_empty() {
        return 0;
    }
    // 本篇块 id 全集（与 apply_sync_map 同遍历面：顶层
    // 块 + 列表子项递归）
    fn collect_ids(nodes: &[Node], out: &mut std::collections::HashSet<String>) {
        for n in nodes {
            if let Some(id) = &n.id {
                out.insert(id.clone());
            }
            if let Some(kids) = &n.children {
                collect_ids(kids, out);
            }
        }
    }
    let mut ids = std::collections::HashSet::new();
    collect_ids(doc, &mut ids);
    let (mine, rest): (Map<String, Value>, Map<String, Value>) =
        map.into_iter().partition(|(k, _)| ids.contains(k));
    if mine.is_empty() {
        return 0;
    }
    let n = mine.len();
    apply_sync_map(doc, &Value::Object(mine).to_string());
    if rest.is_empty() {
        let _ = st.remove_item(PENDING_INPUT_KEY);
    } else {
        let _ = st.set_item(PENDING_INPUT_KEY, &Value::Object(rest).to_string());
    }
    n
}

/// 添加附件：读 #file-attach 选中的文件 → 写 IDB 附件库 →
/// 更新 manifest → 文档末尾插入图片/附件块并落库。
pub(super) async fn attach_file(
    mut doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    mut manifest: Signal<String>,
    persist: &PersistHandle,
) {
    let Some(window) = web_sys::window() else {
        return;
    };
    let Some(document) = window.document() else {
        return;
    };
    let Some(input) = document
        .get_element_by_id("file-attach")
        .and_then(|e| e.dyn_into::<web_sys::HtmlInputElement>().ok())
    else {
        return;
    };
    let Some(file_list) = input.files() else {
        return;
    };
    // 同 #file-media 口径：先快照后复位常驻 input 值，否则同
    // 文件二次作附件添加不触发 change、静默无反应。
    let files: Vec<web_sys::File> = (0..file_list.length())
        .filter_map(|i| file_list.get(i))
        .collect();
    input.set_value("");
    for file in &files {
        attach_one(file, doc, title, data, manifest, persist).await;
    }
}

/// 单个附件文件：写 IDB → 更新 manifest → 末尾插块并落库。
async fn attach_one(
    file: &web_sys::File,
    mut doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    mut manifest: Signal<String>,
    persist: &PersistHandle,
) {
    let name = file.name();
    let mime = file.type_();
    // 失败经错误徽章提示（原版 addWarn 口径，审计 E-3）：
    // 读/写任一失败都不插块（原版为插入后回滚移除，用户
    // 可见终态一致——无块 + 一条 warn）。
    let Ok(buf) = JsFuture::from(file.array_buffer()).await else {
        crate::errbadge::add_warn(&crate::i18n::t("attach.save_failed"), None);
        diag::log("EDIT", &format!("attach read err: {name}"));
        return;
    };
    let bytes = js_sys::Uint8Array::new(&buf).to_vec();
    let fid = gen_id();
    if let Err(e) = persist::put_attachment(&fid, &bytes).await {
        crate::errbadge::add_warn(
            &crate::i18n::t("attach.save_failed"),
            Some(&format!("{e:?}")),
        );
        diag::log("EDIT", &format!("attach put err: {e:?}"));
        return;
    }
    // manifest.attachments[fid] = {name, type}
    let mut man: Value =
        serde_json::from_str(&manifest.read()).unwrap_or_else(|_| json!({"version": 1}));
    if !man.get("attachments").map(|a| a.is_object()).unwrap_or(false) {
        man["attachments"] = json!({});
    }
    man["attachments"][&fid] = json!({"name": name, "type": mime});
    let man_str = man.to_string();
    manifest.set(man_str.clone());
    let _ = persist::save_manifest(&man_str).await;

    let is_image = mime.starts_with("image/");
    let node = if is_image {
        Node {
            node_type: Some("image".to_string()),
            id: Some(gen_id()),
            children: Some(vec![]),
            attrs: moment_core::Attrs {
                file_id: Some(fid.clone()),
                ..Default::default()
            },
            ..Default::default()
        }
    } else {
        // fileId 只写 attrs（与图片工厂同位、规范位）。
        // 文件名冗余写节点顶层 name（导出渲染的兜底读法同
        // 字段；编辑器渲染优先查 manifest）。
        Node {
            node_type: Some("attachment".to_string()),
            id: Some(gen_id()),
            children: Some(vec![]),
            attrs: moment_core::Attrs {
                file_id: Some(fid.clone()),
                ..Default::default()
            },
            name: Some(name.clone()),
            status: Some("done".to_string()),
            image: Some(false),
            ..Default::default()
        }
    };
    let mut d = doc.read().clone();
    d.push(node);
    doc.set(d.clone());
    persist.call(d, title.read().clone(), data);
    // 成功无提示（原版口径，E-3 备注）
    diag::log("EDIT", &format!("attach {fid} {name} {mime} {}B", bytes.len()));
}

#[cfg(test)]
mod true_block_form_tests {
    use super::*;

    // 直构字面量（同 model.rs 测试口径：主机靶无 wasm
    // 导入，gen_id 不可用——被测函数经 id 工厂注入）。
    fn t(text: &str) -> Node {
        Node {
            text: Some(text.to_string()),
            ..Default::default()
        }
    }

    fn bold(text: &str) -> Node {
        Node {
            text: Some(text.to_string()),
            bold: Some(true),
            ..Default::default()
        }
    }

    fn block(ty: &str, children: Vec<Node>) -> Node {
        Node {
            node_type: Some(ty.to_string()),
            id: Some("src".to_string()),
            children: Some(children),
            ..Default::default()
        }
    }

    fn id_seq() -> impl FnMut() -> String {
        let mut k = 0;
        move || {
            k += 1;
            format!("gen{k}")
        }
    }

    fn line_texts(lines: &[Vec<Node>]) -> Vec<String> {
        lines
            .iter()
            .map(|l| l.iter().map(|n| n.plain_text()).collect())
            .collect()
    }

    /// 按行切分：纯文本与 str::lines() 同口径（尾随换行
    /// 不产末尾空行、空文本零行、单换行一行空行）。
    #[test]
    fn split_lines_matches_str_lines() {
        assert_eq!(line_texts(&split_inlines_by_line(&[t("甲\n乙")])), ["甲", "乙"]);
        assert_eq!(line_texts(&split_inlines_by_line(&[t("甲\n")])), ["甲"]);
        assert_eq!(line_texts(&split_inlines_by_line(&[t("")])), Vec::<String>::new());
        assert_eq!(line_texts(&split_inlines_by_line(&[t("\n")])), [""]);
        assert_eq!(
            line_texts(&split_inlines_by_line(&[t("甲\n\n乙")])),
            ["甲", "", "乙"]
        );
        assert_eq!(
            line_texts(&split_inlines_by_line(&[t("甲\n\n")])),
            ["甲", ""]
        );
    }

    /// 按行切分：跨行标记 run 按行克隆、标记随段走；
    /// 相邻 run 在行界正确拼接。
    #[test]
    fn split_lines_keeps_marks_per_segment() {
        let lines = split_inlines_by_line(&[t("甲\n乙"), bold("丙\n丁")]);
        assert_eq!(line_texts(&lines), ["甲", "乙丙", "丁"]);
        assert_eq!(lines[1][1].bold, Some(true), "丙段带粗");
        assert_eq!(lines[2][0].bold, Some(true), "丁段带粗");
        assert_eq!(lines[0][0].bold, None);
    }

    /// 按行切分：容器型行内节点（link）跨行时逐行克隆
    /// 包裹，url 随行保留。
    #[test]
    fn split_lines_clones_link_wrapper_per_line() {
        let link = Node {
            node_type: Some("link".to_string()),
            url: Some("https://example.com".to_string()),
            children: Some(vec![t("链\n接")]),
            ..Default::default()
        };
        let lines = split_inlines_by_line(&[link]);
        assert_eq!(line_texts(&lines), ["链", "接"]);
        for line in &lines {
            assert_eq!(line.len(), 1);
            assert_eq!(line[0].block_type(), Some("link"));
            assert_eq!(line[0].url.as_deref(), Some("https://example.com"));
        }
    }

    /// G1 codeBlock：产真型、runs 原样保留（含标记与
    /// 换行）、旧类型字段（level）清掉。
    #[test]
    fn true_form_code_block_preserves_runs() {
        let mut n = block("heading", vec![]);
        set_attr(&mut n, "level", json!(2));
        let inlines = vec![t("let a = 1;\n"), bold("let b = 2;")];
        let focus = apply_true_block_form(&mut n, "codeBlock", &inlines, 0, &mut id_seq());
        assert_eq!(focus, None);
        assert_eq!(n.block_type(), Some("codeBlock"));
        assert_eq!(n.attrs.level, None);
        assert_eq!(n.children.as_deref(), Some(inlines.as_slice()));
    }

    /// G1 callout：产真型 + 顶层 calloutType=note；普通
    /// 文本 runs 保真；MD 源形（引用）先剥前缀。
    #[test]
    fn true_form_callout_sets_note_and_strips_source() {
        let mut n = block("paragraph", vec![]);
        let inlines = vec![t("普通"), bold("粗")];
        apply_true_block_form(&mut n, "callout", &inlines, 0, &mut id_seq());
        assert_eq!(n.block_type(), Some("callout"));
        assert_eq!(n.callout_type.as_deref(), Some("note"));
        assert_eq!(n.children.as_deref(), Some(inlines.as_slice()));

        let mut n2 = block("paragraph", vec![]);
        apply_true_block_form(&mut n2, "callout", &[t("> 引用文字")], 0, &mut id_seq());
        assert_eq!(n2.children.as_deref(), Some([t("引用文字")].as_slice()));

        // 空正文沿现行占位口径
        let mut n3 = block("paragraph", vec![]);
        apply_true_block_form(&mut n3, "callout", &[t("")], 0, &mut id_seq());
        assert_eq!(n3.children.as_deref(), Some([t("提示内容")].as_slice()));
    }

    /// G1 列表：逐行拆项（不抄原生整段塞单项）、标记随
    /// 行、numberList 不写 start、空正文占位项；落点按
    /// 令牌所在行换算到项。
    #[test]
    fn true_form_list_splits_per_line() {
        let mut n = block("paragraph", vec![]);
        let inlines = vec![t("第一行\n第二"), bold("行")];
        let focus = apply_true_block_form(&mut n, "bulletList", &inlines, 4, &mut id_seq());
        assert_eq!(n.block_type(), Some("bulleted-list"));
        let items = n.children.as_deref().unwrap();
        assert_eq!(items.len(), 2);
        assert!(items.iter().all(|i| i.block_type() == Some("list-item")));
        assert_eq!(items[0].plain_text(), "第一行");
        assert_eq!(items[1].plain_text(), "第二行");
        assert_eq!(items[1].children.as_deref().unwrap()[1].bold, Some(true));
        // tok_pos=4（UTF-16 口径，第二行首）→ 落第二项、偏移 0
        assert_eq!(focus, Some((items[1].id.clone().unwrap(), 0)));

        let mut n2 = block("paragraph", vec![]);
        apply_true_block_form(&mut n2, "numberList", &[t("甲")], 0, &mut id_seq());
        assert_eq!(n2.block_type(), Some("numbered-list"));
        assert_eq!(n2.attrs.start, None, "numberList 产出不写 start");

        let mut n3 = block("paragraph", vec![]);
        apply_true_block_form(&mut n3, "bulletList", &[t("")], 0, &mut id_seq());
        let items3 = n3.children.as_deref().unwrap();
        assert_eq!(items3.len(), 1);
        assert_eq!(items3[0].plain_text(), "列表项");
    }
}

#[cfg(test)]
mod merge_forward_tests {
    use super::*;

    // 直构字面量（同真块型测试口径：主机靶无
    // gen_id，新块经注入工厂生成）。
    fn t(text: &str) -> Node {
        Node {
            text: Some(text.to_string()),
            ..Default::default()
        }
    }

    fn blk(id: &str, ty: &str, text: &str) -> Node {
        Node {
            node_type: Some(ty.to_string()),
            id: Some(id.to_string()),
            children: Some(vec![t(text)]),
            ..Default::default()
        }
    }

    fn atom(id: &str, ty: &str) -> Node {
        Node {
            node_type: Some(ty.to_string()),
            id: Some(id.to_string()),
            ..Default::default()
        }
    }

    fn lst(id: &str, ty: &str, items: Vec<Node>) -> Node {
        Node {
            node_type: Some(ty.to_string()),
            id: Some(id.to_string()),
            children: Some(items),
            ..Default::default()
        }
    }

    fn factory(k: &mut i32) -> impl FnMut(&str) -> Node + '_ {
        move |ty: &str| {
            *k += 1;
            Node {
                node_type: Some(ty.to_string()),
                id: Some(format!("gen{}", *k)),
                children: Some(vec![t("")]),
                ..Default::default()
            }
        }
    }

    fn ids(d: &[Node]) -> Vec<String> {
        d.iter()
            .map(|n| n.id.clone().unwrap_or_default())
            .collect()
    }

    fn texts(d: &[Node]) -> Vec<String> {
        d.iter().map(|n| n.plain_text()).collect()
    }

    fn item_texts(list: &Node) -> Vec<String> {
        list.children
            .as_deref()
            .unwrap()
            .iter()
            .map(|n| n.plain_text())
            .collect()
    }

    /// next_sibling 分类矩阵：紧邻关系决定目标，
    /// 列表取首项、空列表归原子、表内项先看同表
    /// 下一项、末项出表看下一顶层块。
    #[test]
    fn next_sibling_matrix() {
        let para = |id: &str| blk(id, "paragraph", "x");
        // 顶层：文本 / 原子 / 列表首项 / 空列表 / 无
        let d = vec![para("a"), para("b")];
        assert!(matches!(
            next_sibling(&d, Loc::Top(0)),
            NextKind::Text(Loc::Top(1))
        ));
        assert!(matches!(
            next_sibling(&d, Loc::Top(1)),
            NextKind::None
        ));
        let d = vec![para("a"), atom("img", "image")];
        assert!(matches!(
            next_sibling(&d, Loc::Top(0)),
            NextKind::Atomic(1)
        ));
        let d = vec![
            para("a"),
            lst("l", "bulleted-list", vec![blk("i1", "list-item", "1")]),
        ];
        assert!(matches!(
            next_sibling(&d, Loc::Top(0)),
            NextKind::Text(Loc::Item(1, 0))
        ));
        let d = vec![para("a"), lst("l", "bulleted-list", vec![])];
        assert!(matches!(
            next_sibling(&d, Loc::Top(0)),
            NextKind::Atomic(1)
        ));
        // 表内：非末项取下一项；末项出表分类。
        let d = vec![
            lst(
                "l",
                "numbered-list",
                vec![blk("i1", "list-item", "1"), blk("i2", "list-item", "2")],
            ),
            para("z"),
        ];
        assert!(matches!(
            next_sibling(&d, Loc::Item(0, 0)),
            NextKind::Text(Loc::Item(0, 1))
        ));
        assert!(matches!(
            next_sibling(&d, Loc::Item(0, 1)),
            NextKind::Text(Loc::Top(1))
        ));
        let d2 = vec![lst(
            "l",
            "numbered-list",
            vec![blk("i1", "list-item", "1")],
        )];
        assert!(matches!(
            next_sibling(&d2, Loc::Item(0, 0)),
            NextKind::None
        ));
    }

    /// 文本并文本：存活块为当前块（型不变）、下
    /// 一块摘除、无关块逐字不动（完整性）。
    #[test]
    fn core_merge_text_into_current() {
        let mut d = vec![
            blk("a", "heading", "ab"),
            blk("b", "paragraph", "cd"),
            blk("c", "paragraph", "keep"),
        ];
        let mut k = 0;
        let r = merge_forward_core(
            &mut d,
            Loc::Top(0),
            vec![t("ab")],
            &mut factory(&mut k),
        );
        assert!(r.changed);
        assert_eq!(ids(&d), ["a", "c"]);
        assert_eq!(d[0].block_type(), Some("heading"));
        assert_eq!(texts(&d), ["abcd", "keep"]);
        assert_eq!(r.focus, Some(("a".to_string(), 2)));
        let ds = r.dom_set.unwrap();
        assert_eq!(ds.0, "a");
        assert_eq!(ds.2, 2);
    }

    /// 接合点按 UTF-16 计（plain_len 同口径，
    /// MERGE1 教训）：星光平面字符算 2。
    #[test]
    fn core_merge_junction_utf16() {
        let mut d = vec![
            blk("a", "paragraph", "😀x"),
            blk("b", "paragraph", "y"),
        ];
        let mut k = 0;
        let r = merge_forward_core(
            &mut d,
            Loc::Top(0),
            vec![t("😀x")],
            &mut factory(&mut k),
        );
        assert_eq!(r.focus, Some(("a".to_string(), 3)));
        assert_eq!(texts(&d), ["😀xy"]);
    }

    /// 下一块为列表：首项并入当前块；编号表存续
    /// 首项原号不变（start +1）；表空删表。
    #[test]
    fn core_merge_next_list_first_item() {
        let mut d = vec![
            blk("a", "paragraph", "a"),
            lst(
                "l",
                "numbered-list",
                vec![
                    blk("i1", "list-item", "1"),
                    blk("i2", "list-item", "2"),
                    blk("i3", "list-item", "3"),
                ],
            ),
        ];
        let mut k = 0;
        let r = merge_forward_core(
            &mut d,
            Loc::Top(0),
            vec![t("a")],
            &mut factory(&mut k),
        );
        assert!(r.changed);
        assert_eq!(texts(&d), ["a1", "23"]);
        assert_eq!(item_texts(&d[1]), ["2", "3"]);
        assert_eq!(d[1].attrs.start, Some(2));
        assert_eq!(r.focus, Some(("a".to_string(), 1)));

        let mut d = vec![
            blk("a", "paragraph", "a"),
            lst("l", "bulleted-list", vec![blk("i1", "list-item", "x")]),
        ];
        let mut k = 0;
        let r = merge_forward_core(
            &mut d,
            Loc::Top(0),
            vec![t("a")],
            &mut factory(&mut k),
        );
        assert!(r.changed);
        assert_eq!(ids(&d), ["a"]);
        assert_eq!(texts(&d), ["ax"]);
    }

    /// 原子后继：只选中不删、文档逐字不动。
    #[test]
    fn core_merge_before_atomic_selects_only() {
        let mut d = vec![
            blk("a", "paragraph", "a"),
            atom("img", "image"),
            blk("z", "paragraph", "z"),
        ];
        let before = d.clone();
        let mut k = 0;
        let r = merge_forward_core(
            &mut d,
            Loc::Top(0),
            vec![t("a")],
            &mut factory(&mut k),
        );
        assert!(!r.changed);
        assert_eq!(d, before);
        assert_eq!(r.select, Some("img".to_string()));
        assert!(r.focus.is_none());
    }

    /// 空块支：删空块落最近文本块块首；途中原子
    /// 块全保留、无关块不动；无目标保留空块。
    #[test]
    fn core_empty_block_cases() {
        let mut d = vec![
            blk("a", "paragraph", ""),
            blk("h", "heading", "H"),
            blk("z", "paragraph", "z"),
        ];
        let mut k = 0;
        let r = merge_forward_core(
            &mut d,
            Loc::Top(0),
            vec![],
            &mut factory(&mut k),
        );
        assert!(r.changed);
        assert_eq!(ids(&d), ["h", "z"]);
        assert_eq!(r.focus, Some(("h".to_string(), 0)));

        let mut d = vec![
            blk("a", "paragraph", ""),
            atom("i1", "image"),
            atom("i2", "gallery"),
            blk("z", "paragraph", "z"),
        ];
        let mut k = 0;
        let r = merge_forward_core(
            &mut d,
            Loc::Top(0),
            vec![t("")],
            &mut factory(&mut k),
        );
        assert!(r.changed);
        assert_eq!(ids(&d), ["i1", "i2", "z"]);
        assert_eq!(r.focus, Some(("z".to_string(), 0)));

        let mut d = vec![blk("a", "paragraph", ""), atom("i1", "image")];
        let before = d.clone();
        let mut k = 0;
        let r = merge_forward_core(
            &mut d,
            Loc::Top(0),
            vec![],
            &mut factory(&mut k),
        );
        assert!(!r.changed);
        assert_eq!(d, before);
        assert!(r.focus.is_none());
        assert!(r.diag.unwrap().contains("kept"));
    }

    /// 列表内：空项删项落下一项块首；非空项并入
    /// 下一项；末项并入下一顶层文本块。
    #[test]
    fn core_list_item_cases() {
        let mut d = vec![lst(
            "l",
            "bulleted-list",
            vec![
                blk("i1", "list-item", "a"),
                blk("i2", "list-item", ""),
                blk("i3", "list-item", "c"),
            ],
        )];
        let mut k = 0;
        let r = merge_forward_core(
            &mut d,
            Loc::Item(0, 1),
            vec![],
            &mut factory(&mut k),
        );
        assert!(r.changed);
        assert_eq!(item_texts(&d[0]), ["a", "c"]);
        assert_eq!(r.focus, Some(("i3".to_string(), 0)));

        let mut d = vec![lst(
            "l",
            "bulleted-list",
            vec![blk("i1", "list-item", "a"), blk("i2", "list-item", "b")],
        )];
        let mut k = 0;
        let r = merge_forward_core(
            &mut d,
            Loc::Item(0, 0),
            vec![t("a")],
            &mut factory(&mut k),
        );
        assert!(r.changed);
        assert_eq!(item_texts(&d[0]), ["ab"]);
        assert_eq!(r.focus, Some(("i1".to_string(), 1)));

        let mut d = vec![
            lst("l", "bulleted-list", vec![blk("i1", "list-item", "a")]),
            blk("z", "paragraph", "b"),
        ];
        let mut k = 0;
        let r = merge_forward_core(
            &mut d,
            Loc::Item(0, 0),
            vec![t("a")],
            &mut factory(&mut k),
        );
        assert!(r.changed);
        assert_eq!(ids(&d), ["l"]);
        assert_eq!(item_texts(&d[0]), ["ab"]);
        assert_eq!(r.focus, Some(("i1".to_string(), 1)));
    }

    /// 空末项：出表越原子块落文本块块首（表随之
    /// 摘除）；无目标且只剩此项时整表转空段。
    #[test]
    fn core_empty_last_item_cases() {
        let mut d = vec![
            lst("l", "bulleted-list", vec![blk("i1", "list-item", "")]),
            atom("img", "image"),
            blk("z", "paragraph", "z"),
        ];
        let mut k = 0;
        let r = merge_forward_core(
            &mut d,
            Loc::Item(0, 0),
            vec![],
            &mut factory(&mut k),
        );
        assert!(r.changed);
        assert_eq!(ids(&d), ["img", "z"]);
        assert_eq!(r.focus, Some(("z".to_string(), 0)));

        let mut d = vec![lst(
            "l",
            "bulleted-list",
            vec![blk("i1", "list-item", "")],
        )];
        let mut k = 0;
        let r = merge_forward_core(
            &mut d,
            Loc::Item(0, 0),
            vec![],
            &mut factory(&mut k),
        );
        assert!(r.changed);
        assert_eq!(d.len(), 1);
        assert_eq!(d[0].block_type(), Some("paragraph"));
        assert_eq!(r.focus, Some(("gen1".to_string(), 0)));
    }

    /// 末块块末：无下一块、无动作、文档不动。
    #[test]
    fn core_last_block_noop() {
        let mut d = vec![blk("a", "paragraph", "a")];
        let before = d.clone();
        let mut k = 0;
        let r = merge_forward_core(
            &mut d,
            Loc::Top(0),
            vec![t("a")],
            &mut factory(&mut k),
        );
        assert!(!r.changed);
        assert_eq!(d, before);
        assert!(r.focus.is_none() && r.select.is_none());
    }
}

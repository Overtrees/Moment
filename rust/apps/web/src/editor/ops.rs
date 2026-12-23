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
        diag::log_once("hist-coalesce", "EDIT", "undo point coalesced (600ms window) src=editor-ops");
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

/// 斜杠令牌整块撤销收口（线 BM，2026-12-20 裁
/// 定：斜杠插入一次撤销整块退）：slashApply 落
/// 模型前调用——自栈顶起弹出「令牌生长态」快
/// 照（与令牌剥离态仅差令牌插入段），再压入
/// 剥离态快照为撤销边界；随后桥侧照常压入插
/// 入后快照。一次撤销回令牌前态，不回「/」令
/// 牌态、令牌逐字键入的中间态永不成为撤销
/// 步。无令牌（工具栏/浏览入口，剥离态与当前
/// 态同文）恒 no-op。判据锁行为：快照剥令牌
/// 后与剥离态全文档等价才弹出，他文差异不误
/// 并。
pub(super) fn hist_collapse_slash_token(
    mut hist: Signal<Vec<HistSnap>>,
    mut hist_idx: Signal<usize>,
    hist_clock: Signal<(f64, bool)>,
    bid: &str,
    tok_pos: usize,
    stripped_doc: &[Node],
    layout: Option<String>,
) {
    let stripped_plain = {
        let Some(loc) = find_loc(stripped_doc, bid) else {
            return;
        };
        node_at(stripped_doc, loc).plain_text()
    };
    let p16: Vec<u16> = stripped_plain.encode_utf16().collect();
    // 当前态守卫：栈顶快照确含令牌才收口（无令
    // 牌入口剥离态与当前态同文，恒跳过）。
    let is_growth = |snap: &HistSnap| -> bool {
        let Ok(d) = serde_json::from_str::<Vec<Node>>(&snap.doc) else {
            return false;
        };
        let Some(loc) = find_loc(&d, bid) else {
            return false;
        };
        let e_plain = node_at(&d, loc).plain_text();
        let e16: Vec<u16> = e_plain.encode_utf16().collect();
        if e16.len() <= p16.len() || tok_pos > p16.len() {
            return false;
        }
        let mid_len = e16.len() - p16.len();
        if tok_pos + mid_len > e16.len() {
            return false;
        }
        if e16[..tok_pos] != p16[..tok_pos]
            || e16[tok_pos + mid_len..] != p16[tok_pos..]
        {
            return false;
        }
        let mid = String::from_utf16_lossy(&e16[tok_pos..tok_pos + mid_len]);
        if !mid.starts_with('/')
            || mid.chars().any(|c| c.is_whitespace())
        {
            return false;
        }
        // 全文档等价：本快照目标块换剥离态子项后
        // 与剥离态文档逐字等价才认生长态。
        let mut d2 = d.clone();
        let stripped_children = {
            let sloc = find_loc(stripped_doc, bid).unwrap();
            node_at(stripped_doc, sloc).children.clone()
        };
        node_at_mut(&mut d2, loc).children = stripped_children;
        serde_json::to_string(&d2).unwrap_or_default()
            == serde_json::to_string(stripped_doc).unwrap_or_default()
    };
    let mut h = hist.read().clone();
    let mut idx = *hist_idx.read();
    if h.get(idx).map(|s| !is_growth(s)).unwrap_or(true) {
        return;
    }
    let mut popped = 0usize;
    while idx > 0 && is_growth(&h[idx]) {
        h.remove(idx);
        idx -= 1;
        popped += 1;
    }
    // 栈底即生长态（令牌自初始态键入）：剥离态
    // 替换栈底，不留空栈。
    if idx == 0 && is_growth(&h[0]) {
        h[0] = HistSnap {
            doc: serde_json::to_string(stripped_doc).unwrap_or_default(),
            layout: layout.clone(),
        };
        popped += 1;
    }
    hist.set(h);
    hist_idx.set(idx);
    diag::log(
        "EDIT",
        &format!("undo slash whole-block collapse popped={popped} src=editor-ops"),
    );
    // 剥离态入栈为撤销边界（与栈顶同态时 hist_
    // push 去重恒 no-op）。
    hist_push(
        hist,
        hist_idx,
        hist_clock,
        HistSnap {
            doc: serde_json::to_string(stripped_doc).unwrap_or_default(),
            layout,
        },
        false,
    );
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
        diag::log_once("undo-noop", "EDIT", "undo noop: at oldest snapshot src=editor-ops");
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
        diag::log("EDIT", &format!("undo -> snapshot {idx} src=editor-ops"));
    } else {
        diag::log_warn("EDIT", &format!("undo snapshot {idx} parse failed, step dropped src=editor-ops"));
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
        diag::log("EDIT", "redo noop: history forked by new input src=editor-ops");
        return; // 已分叉：新输入即最新状态，无旧未来可重做
    }
    if idx + 1 >= h.len() {
        diag::log_once("redo-noop", "EDIT", "redo noop: at newest snapshot src=editor-ops");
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
            diag::log("EDIT", &format!("redo -> snapshot {} src=editor-ops", idx + 1));
        } else {
            diag::log_warn(
                "EDIT",
                &format!("redo snapshot {} parse failed, step dropped src=editor-ops", idx + 1),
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
            &format!("move block abort: head {} not top-level src=editor-ops", ids[0]),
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
        diag::log("EDIT", "move block abort: ids not contiguous src=editor-ops");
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

/// 同步图源码条目前缀（与桥侧 collectInputSyncMap
/// 同名同格式）：MD 源码态打字入打字增量同步/待发
/// 保险丝时，值 = 本前缀 + 源码纯文本（innerText），
/// 与普通块的 innerHTML 值分形——源码经 HTML 重解析
/// 会把字面标记/尖括号腐蚀成行内节点，必须按单文本
/// 节点直落（与 dispatch mdText 臂同形）。前缀含 NUL，
/// innerHTML 序列化不可能产出，不会与普通条目相撞。
pub(super) const MD_SRC_SYNC_PREFIX: &str = "\u{0}mdsrc\u{0}";

/// MD 源码落模型归一单点（dispatch mdText 臂与
/// apply_sync_map 源码条目共用）：骨架尾随空格在 DOM 以
/// nbsp 承载、空骨架光标锚为零宽空格（caretAnchorAfterSkel，
/// 无锚真机光标不绘），两者均为编辑伪影不入源码真值，
/// 尾随换行同剥。
pub(super) fn normalize_md_src_text(text: &str) -> String {
    text.trim_end_matches('\n')
        .replace('\u{a0}', " ")
        .replace('\u{200b}', "")
}

/// 把 {bid: innerHTML} 同步进文档的文本块（行内重解析）；
/// 带 MD_SRC_SYNC_PREFIX 的条目为 MD 源码纯文本，单文本
/// 节点直落（nbsp/尾随换行归一与 mdText 臂同口径）。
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
                        if let Some(src) = html.strip_prefix(MD_SRC_SYNC_PREFIX) {
                            let text = normalize_md_src_text(src);
                            n.children = Some(vec![text_node(&text)]);
                        } else {
                            n.children = Some(editor_html_to_inlines(html));
                        }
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

    // 标题/标注/非空引用回车（编辑态审计 B1，原版
    // editor.js:2080-2114；引用 2026-12-10 用户实报改判：
    // 引用样式内输入后回车应落下一段、不再续新引用块，
    // 与 MD 引用提交落下一段同口径）：不拆分文本——原块
    // 整段保留（空块亦然），只在其后插入一个空段落并把
    // 光标放进去。桥已 preventDefault，DOM 仍是全文，模型
    // 不动即与 DOM 一致，无需回写。标题口径与 Notion 一
    // 致，调优评估（audit_tuning_report.md）结论为保留；
    // 空引用走下方退出臂、不在此留空引用垃圾块。
    if matches!(ty.as_str(), "heading" | "callout")
        || (ty == "quote"
            && !(before_text.trim().is_empty()
                && after_text.trim().is_empty()))
    {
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

    // 待办回车延续（调优评估结论）：有内容按光标拆为同型
    // 新块（新待办未勾选）；空待办/空引用回车则自身转段
    // 落退出（与空列表项退出列表同构），避免留空垃圾块。
    // 非空引用已在上方落下一段、不再延续（2026-12-10
    // 用户实报改判，旧延续口径退役）。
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
    md_edit: &mut Signal<Option<String>>,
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
            // 前块是 MD 源段（引用/标题/列表等预览态）时，
            // 合并后须进源码编辑态落接缝——旧口径只回写
            // DOM+落焦，存活块呈预览态无可编辑面，焦点落
            // body、续打字全丢（混搭链审计 2026-12-08：
            // 普通段退格并入引用实证）。
            let prev_md = {
                let prev = node_at(&d, prev_loc);
                prev.block_type() == Some("paragraph")
                    && crate::blocks::md_classify(&prev.plain_text()).is_some()
            };
            let merged_src = node_at(&d, prev_loc).plain_text();
            remove_cur(&mut d);
            doc.set(d);
            // 存活块 DOM 回写（编辑态审计 D1）：合并后模型是全文拼接，
            // 存活块的非受控 DOM 仍只有前半，不回写则后半从屏幕消失、
            // 且会被 autosync 以旧 DOM 覆盖落库造成永久丢字。
            if prev_md {
                md_edit.set(Some(prev_id.clone()));
                dom_set.set(Some((
                    prev_id.clone(),
                    super::render::md_source_painted_html(&merged_src),
                    junction,
                )));
                diag::log(
                    "EDIT",
                    &format!("merge into md source {prev_id} junction={junction}"),
                );
            } else {
                dom_set.set(Some((prev_id.clone(), merged_html, junction)));
            }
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
    insert_inlines: Option<Vec<Node>>,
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
    let ((s_loc, s_off), (mut e_loc, mut e_off)) = if ia <= ie {
        ((a_loc, a_off), (f_loc, f_off))
    } else {
        ((f_loc, f_off), (a_loc, a_off))
    };
    // 终点段首归一（线 P 异常2）：跨段选区终点落在后段段
    // 首（e_off==0）是拖拽至行尾/Shift+Down 至行首的原生
    // 终点形态，视觉选区只覆盖前段、后段未被选中；块模型
    // 无段间字符，后段不得作 tail 并入插入末列被吞（粘贴
    // 替换占位段吞光标行段实证）。终点归一至前一可编辑单
    // 元段尾：后段整段保存（类型/身份不变）；回车时不立空
    // 尾段、光标落后段段首（end_start_bid 承接）。
    let (si, ei) = if ia <= ie { (ia, ie) } else { (ie, ia) };
    let mut end_start_bid: Option<String> = None;
    if e_off == 0 && ei > si {
        end_start_bid = node_at(&d, e_loc).id.clone();
        e_loc = units[ei - 1];
        let pk = node_at(&d, e_loc).children.clone().unwrap_or_default();
        e_off = inlines_len(&pk);
    }
    let s_kids = node_at(&d, s_loc).children.clone().unwrap_or_default();
    let (head, _) = split_inlines_at(&s_kids, s_off);
    let e_kids = node_at(&d, e_loc).children.clone().unwrap_or_default();
    let (_, tail) = split_inlines_at(&e_kids, e_off);
    let head_len = inlines_len(&head);
    // 插入列单点（I5）：纯文本按行切列与结构化载
    // 荷按 \n 切列同账——跨段选区粘贴含原子载荷
    // 时原子身份随列恢复，不再压平纯文本。无载荷
    // 时与旧逐行行为逐字不变。
    let insert_cols: Vec<Vec<Node>> = match &insert_inlines {
        Some(nodes) => super::clipmat::split_inlines_cols(nodes),
        None => group_md_lines(
            &text.split('\n').map(|l| l.to_string()).collect::<Vec<_>>(),
        )
        .iter()
        .map(|l| {
            if l.is_empty() {
                Vec::new()
            } else {
                vec![text_node(l)]
            }
        })
        .collect(),
    };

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
            let mut first = head;
            first.extend(insert_cols[0].iter().cloned());
            seg_cols.push(first);
            for mid in &insert_cols[1..] {
                seg_cols.push(mid.clone());
            }
            caret_in_tail = false;
            caret_col = seg_cols.len() - 1;
            caret_off = if insert_cols.len() > 1 {
                inlines_len(insert_cols.last().unwrap())
            } else {
                head_len + inlines_len(&insert_cols[0])
            };
        }
        // 末段承接列：尾行内成新块落末段首位（原尾单元随选
        // 区移除，避免其非受控 DOM 残留旧文与模型脱节）；
        // 非回车且尾为空时不立空块——全选清空后只留首段一
        // 个空段承载光标。
        // 终点段首归一时尾恒空且后段原样保存：回车不立空
        // 尾段（光标落后段段首，见下方 caret 覆写）。
        let tail_col: Option<Vec<Node>> = if enter && end_start_bid.is_none() {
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
        let (caret_id, caret_final) = if enter {
            match &end_start_bid {
                Some(bid) => (bid.clone(), 0),
                None => (tail_id.clone(), caret_off),
            }
        } else if caret_in_tail {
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
                "replace range {a_bid}@{a_off}..{f_bid}@{f_off} ins={}B enter={enter} atoms kept={atoms_kept} endnorm={}",
                text.len(),
                if end_start_bid.is_some() { 1 } else { 0 }
            ),
        );
        return;
    }

    // 结果块列（行内列）与光标落点（第几列、列内 UTF-16）
    let mut result: Vec<Vec<Node>> = Vec::new();
    let (caret_unit, caret_off);
    if enter {
        result.push(head);
        // 终点段首归一：后段原样保存承接回车落点，不立空
        // 尾段（光标覆写至后段段首，见下方 focus_req）。
        if end_start_bid.is_none() {
            result.push(tail);
        }
        caret_unit = result.len() - 1;
        caret_off = 0;
    } else {
        let mut first = head;
        first.extend(insert_cols[0].iter().cloned());
        result.push(first);
        if insert_cols.len() > 2 {
            for mid in &insert_cols[1..insert_cols.len() - 1] {
                result.push(mid.clone());
            }
        }
        if insert_cols.len() > 1 {
            let last = insert_cols.last().unwrap();
            let mut last_kids: Vec<Node> = last.clone();
            last_kids.extend(tail);
            result.push(last_kids);
            caret_unit = result.len() - 1;
            caret_off = inlines_len(last);
        } else {
            let tl = inlines_len(&insert_cols[0]);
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

    let (caret_id, caret_final) = if enter {
        match &end_start_bid {
            Some(bid) => (bid.clone(), 0),
            None => (result_ids[caret_unit].clone(), caret_off),
        }
    } else {
        (result_ids[caret_unit].clone(), caret_off)
    };
    let unit0_caret = if caret_unit == 0 {
        caret_off
    } else {
        inlines_len(&result[0])
    };
    dom_set.set(Some((s_id.clone(), inlines_to_editor_html_painted(&result[0]), unit0_caret)));
    focus_req.set(Some((caret_id, caret_final)));
    diag::log(
        "EDIT",
        &format!(
            "replace range {a_bid}@{a_off}..{f_bid}@{f_off} ins={}B enter={enter} endnorm={}",
            text.len(),
            if end_start_bid.is_some() { 1 } else { 0 }
        ),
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
    diag::trace("CARD", &format!("skeleton {card_id}"));
    doc.set(d);
    if let Some(f) = focus {
        focus_req.set(Some(f));
    }
    Some(card_id)
}

/// MD 多行构造分组单点（云端实跑粘贴错乱根治）：逐行
/// 拆块把围栏/表格/公式/引用标注拆碎——分类器认整块
/// 源码，碎行各自成段后字面量残留、结构移位。粘贴
/// 落块前先按构造分组：围栏（```/~~~ 至闭围栏）、
/// 块级公式（$$ 至 $$）、表格（表头+分隔行起连续 |
/// 行）、引用/标注（连续 > 行）各成一组源码块，余行
/// 逐行不变（标题/列表/段落/空行口径不改）。
pub(super) fn group_md_lines(lines: &[String]) -> Vec<String> {
    let mut out: Vec<String> = Vec::new();
    let mut i = 0;
    while i < lines.len() {
        let t = lines[i].trim_start();
        let fence = if t.starts_with("```") {
            Some("```")
        } else if t.starts_with("~~~") {
            Some("~~~")
        } else {
            None
        };
        if let Some(f) = fence {
            let mut j = i + 1;
            while j < lines.len() && !lines[j].trim_start().starts_with(f) {
                j += 1;
            }
            let end = if j < lines.len() { j + 1 } else { lines.len() };
            out.push(lines[i..end].join("\n"));
            i = end;
            continue;
        }
        if t.trim() == "$$" || (t.starts_with("$$") && !t[2..].contains("$$")) {
            let mut j = i + 1;
            while j < lines.len() && !lines[j].contains("$$") {
                j += 1;
            }
            let end = if j < lines.len() { j + 1 } else { lines.len() };
            out.push(lines[i..end].join("\n"));
            i = end;
            continue;
        }
        let is_table_row = |l: &str| l.trim_start().starts_with('|');
        let is_table_sep = |l: &str| {
            let x = l.trim();
            x.starts_with('|') && x.contains('-')
                && x.chars().all(|c| matches!(c, '|' | '-' | ':' | ' '))
        };
        if is_table_row(&lines[i]) && i + 1 < lines.len() && is_table_sep(&lines[i + 1]) {
            let mut j = i + 2;
            while j < lines.len() && is_table_row(&lines[j]) {
                j += 1;
            }
            out.push(lines[i..j].join("\n"));
            i = j;
            continue;
        }
        if t.starts_with('>') {
            let mut j = i + 1;
            while j < lines.len() && lines[j].trim_start().starts_with('>') {
                j += 1;
            }
            out.push(lines[i..j].join("\n"));
            i = j;
            continue;
        }
        out.push(lines[i].clone());
        i += 1;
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
    let groups = group_md_lines(lines);
    let before = editor_html_to_inlines(before_html);
    let after = editor_html_to_inlines(after_html);
    let mut first_kids = before;
    first_kids.push(text_node(&groups[0]));
    let first_html = inlines_to_editor_html_painted(&first_kids);
    let first_len = inlines_len(&first_kids);
    node_at_mut(&mut d, loc).children = Some(first_kids);

    let last_idx = groups.len() - 1;
    let mut new_blocks: Vec<Node> = Vec::new();
    for (k, line) in groups.iter().enumerate().skip(1) {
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
    let last_len = groups[last_idx].encode_utf16().count();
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
    if last_id.is_empty() {
        focus_req.set(Some((bid.to_string(), first_len)));
    } else {
        focus_req.set(Some((last_id, last_len)));
    }
    diag::log("EDIT", &format!("paste text {} lines into {bid}", lines.len()));
}

/// md 源段落 → 纯文本（去围栏/引用/列表前缀），转换出口径。
pub(super) fn strip_md_prefixes(text: &str) -> String {
    match crate::blocks::md_classify(text) {
        Some(crate::blocks::MdKind::Code { code, .. }) => code,
        Some(crate::blocks::MdKind::Callout { body, .. }) => body.join("\n"),
        Some(crate::blocks::MdKind::List { items, .. }) => items.join("\n"),
        Some(crate::blocks::MdKind::Rich(src)) => src,
        Some(crate::blocks::MdKind::Heading { text, .. }) => text,
        // Quote 剥骨架须逐行保行：core paras 为段落语义
        // （行间空格合并），直接 join 会丢行界、重套不幂等
        // （2026-12-06 双态合流批实证）。
        Some(crate::blocks::MdKind::Quote(_)) => text
            .split('\n')
            .map(|l| {
                let t = l.trim_start();
                t.strip_prefix('>')
                    .map(|r| r.strip_prefix(' ').unwrap_or(r))
                    .unwrap_or(l)
            })
            .collect::<Vec<_>>()
            .join("\n"),
        Some(crate::blocks::MdKind::Table { .. }) => text.to_string(),
        Some(crate::blocks::MdKind::Divider) => text.to_string(),
        None => text.to_string(),
    }
}

/// 智能前缀命中（原版 editor.js:1919-1956 的 PATTERNS 表，
/// 逐条镜像其 JS 正则语义）：对段落首叶文本（S3 字面口径
/// 下即整段纯文本）判定。(.+) 不跨行——多行文本只看首行；
/// 首行之外尾行由 apply_smart_prefix 拆段保全，不丢弃。
/// 落点偏移长（恒 UTF-16 口径，JS 选区单位）：
/// 智能前缀转换后光标落正文末尾，标量计数在
/// 星平面/ZWJ 文本下提前落点（线 X 项3）。
fn caret_utf16_len(text: &str) -> usize {
    text.encode_utf16().count()
}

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
/// (caretAt = 转换后文本长度)）。divider 无正文且为原
/// 子块不可落焦：原地替换后焦点落其后空段行首（现成空
/// 段优先、否则补段，fix_md_p0_fence_hr_20261207）。第
/// 四元是被转换块的
/// 编辑态 HTML（dom_set 回写用：非受控块不会自己重渲染，
/// 转换改了文本必须同步改写活 DOM，与 slashApply 同口径）；
/// divider 的旧元素随类型变更卸载，无需回写，为 None。
pub(super) fn apply_smart_prefix(
    doc: &mut Signal<Vec<Node>>,
    skip_bid: Option<&str>,
    only_bids: &[String],
) -> Option<(
    String,
    String,
    usize,
    Option<String>,
    Option<(String, usize, usize)>,
)> {
    let mut d = doc.read().clone();
    for i in 0..d.len() {
        if d[i].block_type() != Some("paragraph") {
            continue;
        }
        // MD 双态围栏（甲线 §2.5/F2）：源码编辑态中的块
        // 不被智能前缀转换——其源码以 # /> /[ ] 起首是
        // 常态，转换会把编辑中的块劫持成真型并令编辑
        // 态失效。skip_bid = 当前 MdEdit 值（调用方传）。
        if skip_bid.is_some() && d[i].id.as_deref() == skip_bid {
            continue;
        }
        // 含行内原子段不走智能前缀：转换以 plain_text
        // 重写 children 会压平原子节点（混排段首打
        // "> "/"# " 只是普通文本）。
        if crate::blocks::has_inline_atom(&d[i]) {
            continue;
        }
        // 扫描面收口到本消息改动的块（fix_md_enter_blur_
        // commit_20261207）：旧全 doc 扫描会在任一文本
        // 同步时把无关的 MD 渲染块（`# 标题` 段）劫持
        // 成真型 heading 并夺焦——单槽移交后提交引用块
        // 即触发。智能前缀只对刚打字/粘贴的块成立。
        if !only_bids.is_empty()
            && !d[i].id.as_deref().is_some_and(|id| only_bids.iter().any(|b| b == id))
        {
            continue;
        }
        let raw = d[i].plain_text();
        let Some(hit) = smart_prefix_match(&raw) else {
            continue;
        };
        let bid = d[i].id.clone().unwrap_or_default();
        // 多行整块入模型（fill/整段输入走 inputSync）时首行
        // 命中前缀、尾行不得随转换丢弃（旧口径只留首行，
        // 正文行静默丢失实证）：尾行逐行拆为段落插入转换块
        // 之后，返回末尾段 (id, 文长, 首行原始长) 供调用方
        // 按 caret 所在行定落点。pasteText 路首块本就单行、
        // 尾行为空，不受影响。
        let tail_lines: Vec<String> = raw
            .split('\n')
            .skip(1)
            .map(|s| s.to_string())
            .collect();
        let first_len = caret_utf16_len(raw.split('\n').next().unwrap_or(""));
        let mut insert_tail = |d: &mut Vec<Node>| -> Option<(String, usize, usize)> {
            if tail_lines.is_empty() {
                return None;
            }
            let mut last = None;
            for (k, line) in tail_lines.iter().enumerate() {
                let mut p = new_block("paragraph");
                if !line.is_empty() {
                    p.children = Some(vec![text_node(line)]);
                }
                let pid = p.id.clone().unwrap_or_default();
                last = Some((pid, caret_utf16_len(line), first_len));
                d.insert(i + 1 + k, p);
            }
            last
        };
        match hit {
            PrefixHit::Divider => {
                // 原版 editor.js 智能前缀 `---`：原地替换为
                // divider、焦点落 divider 本身——原版单宿主
                // contenteditable 内 divider 是宿主子元素、
                // 光标可停其侧；现行架构 divider 是 blk-wrap
                // 原子块（无 data-bid、不可编辑），焦点请求
                // 落空后选区回落前段末尾，续打串入前段、独
                // 段时落 BODY 丢字（fix_md_p0_fence_hr_
                // 20261207 实测）。承接形态与斜杠原子块同规
                // （S7 尾随空段）：下一块是现成空段则聚焦
                // 之，否则补一个空段并聚焦行首。
                let mut div = new_block("divider");
                div.id = Some(bid.clone());
                div.children = None;
                d[i] = div;
                let focus_id = if next_is_empty_para(&d, i) {
                    d[i + 1].id.clone().unwrap_or_default()
                } else {
                    let para = new_block("paragraph");
                    let pid = para.id.clone().unwrap_or_default();
                    d.insert(i + 1, para);
                    pid
                };
                doc.set(d);
                diag::log(
                    "EDIT",
                    &format!("smart prefix -> divider {bid} focus {focus_id}"),
                );
                return Some((bid, focus_id, 0, None, None));
            }
            PrefixHit::Heading(level, text) => {
                let len = caret_utf16_len(&text);
                let kids = vec![text_node(&text)];
                let html = inlines_to_editor_html_painted(&kids);
                let n = &mut d[i];
                n.node_type = Some("heading".to_string());
                clear_type_fields(n);
                set_attr(n, "level", json!(level as u64));
                n.children = Some(kids);
                let tail = insert_tail(&mut d);
                doc.set(d);
                diag::log("EDIT", &format!("smart prefix -> heading{level} {bid}"));
                return Some((bid.clone(), bid, len, Some(html), tail));
            }
            PrefixHit::Quote(text) => {
                let len = caret_utf16_len(&text);
                let kids = vec![text_node(&text)];
                let html = inlines_to_editor_html_painted(&kids);
                let n = &mut d[i];
                n.node_type = Some("quote".to_string());
                clear_type_fields(n);
                n.children = Some(kids);
                let tail = insert_tail(&mut d);
                doc.set(d);
                diag::log("EDIT", &format!("smart prefix -> quote {bid}"));
                return Some((bid.clone(), bid, len, Some(html), tail));
            }
            PrefixHit::Todo(text) => {
                let len = caret_utf16_len(&text);
                let kids = vec![text_node(&text)];
                let html = inlines_to_editor_html_painted(&kids);
                let n = &mut d[i];
                n.node_type = Some("todo".to_string());
                clear_type_fields(n);
                set_attr(n, "checked", json!(false));
                n.children = Some(kids);
                let tail = insert_tail(&mut d);
                doc.set(d);
                diag::log("EDIT", &format!("smart prefix -> todo {bid}"));
                return Some((bid.clone(), bid, len, Some(html), tail));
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
            n.children = Some(vec![text_node(&crate::i18n::t(
                moment_core::slash_source_spec(act).map(|s| s.seed_key).unwrap_or(""),
            ))]);
            set_attr(n, "fileId", json!(""));
        }
        "imageTextRow" => {
            n.node_type = Some("imageTextRow".into());
            clear_type_fields(n);
            n.children = Some(vec![text_node(&crate::i18n::t(
                moment_core::slash_source_spec(act).map(|s| s.seed_key).unwrap_or(""),
            ))]);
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

/// 斜杠 MD 语法项集（MD 双态重构甲线，
/// plan_web_md_bistate_core_20261205 §2.5）：这些 act 不
/// 再产真型块，统一经 op_md_apply 落 MD 源码形态 + 置
/// 源码编辑态。卡片块（imgTextCard/imageTextRow/
/// musicCard）、媒体（image/gallery）、行内命令与 link
/// 不在此列（豁免仅卡片块；行内公式 `formula` 另路随宿
/// 段；块级 `mathBlock` / `divider` 2026-12-06 入集对齐
/// DESIGN 与 iOS）。
pub(super) const MD_BISTATE_ACTS: &[&str] = &[
    "heading1",
    "heading2",
    "heading3",
    "quote",
    "todo",
    "bulletList",
    "numberList",
    "codeBlock",
    "callout",
    // 2026-12-06 对账优化：分割线与块级公式按 DESIGN
    // （除卡片外 MD 语法项走双态）与 iOS mdForgeActs
    // 入集；斜杠选中后先出骨架编辑态，回车后渲染。
    "divider",
    "mathBlock",
    // 2026-12-09 表格项补入（双端原缺）：骨架双态
    // 编辑、回车续行、空行提交转表格渲染。
    "table",
];

/// UTF-16 偏移在多行文本中的（行号, 行内偏移）定位
/// （md_source_for 的落点换算用；越界钳末行末尾）。
fn locate_utf16(text: &str, pos16: usize) -> (usize, usize) {
    let mut acc = 0usize;
    let mut last = (0usize, 0usize);
    for (i, line) in text.split('\n').enumerate() {
        let len = line.encode_utf16().count();
        if pos16 <= acc + len {
            return (i, pos16 - acc);
        }
        last = (i, len);
        acc += len + 1;
    }
    last
}

/// 逐行包骨架前缀并换算落点（md_source_for 的多行形态
/// 共用）：prefixes 与 lines 等长，落点 = 所在行前缀长
/// + 行内偏移（行内偏移已由 locate_utf16 钳过）。
fn wrap_source_lines(lines: &[&str], prefixes: &[String], caret: (usize, usize)) -> (String, usize) {
    let mut src = String::new();
    let mut off = 0usize;
    for (i, line) in lines.iter().enumerate() {
        if i > 0 {
            src.push('\n');
        }
        if i == caret.0 {
            off = src.encode_utf16().count()
                + prefixes[i].encode_utf16().count()
                + caret.1.min(lines[i].encode_utf16().count());
        }
        src.push_str(&prefixes[i]);
        src.push_str(line);
    }
    (src, off)
}

/// 待办勾选标记剥离（双态套用批往返保真）：行首
/// `[x] `/`[X] `（已勾）/`[ ] `/`[] `（未勾）是待办
/// 骨架的一部分，返回（勾选态, 余文本）；无标记返
/// 回（None, 原行）。标记宽恒 4 个 UTF-16 单位。
fn strip_todo_marker(line: &str) -> (Option<bool>, &str) {
    for (p, checked) in [
        ("[x] ", Some(true)),
        ("[X] ", Some(true)),
        ("[ ] ", Some(false)),
        ("[] ", Some(false)),
    ] {
        if let Some(rest) = line.strip_prefix(p) {
            return (checked, rest);
        }
    }
    (None, line)
}

/// 源文本本身是 Callout 时的首行原文（类型标记 + 折
/// 叠符 + 自定义标题所在行）；非 Callout 返回 None。
fn callout_first_line(text: &str) -> Option<&str> {
    if matches!(
        crate::blocks::md_classify(text),
        Some(crate::blocks::MdKind::Callout { .. })
    ) {
        text.lines().next()
    } else {
        None
    }
}

/// UTF-16 偏移 → 字节下标（套用选区端点换算）：越界
/// 钳尾、落在多单位字符内时钳到该字符起点。
fn split_at_utf16(text: &str, off16: usize) -> usize {
    let mut acc = 0usize;
    for (b, ch) in text.char_indices() {
        if acc >= off16 {
            return b;
        }
        acc += ch.len_utf16();
    }
    text.len()
}

/// 块级公式围栏剥离（mathBlock 往返保真）：开行/闭行
/// 均为 `$$`（可带首尾空白）时剥掉围栏返内文；单行
/// `$$…$$` 亦剥；否则原样返回。不碰行内单 `$`。
fn strip_math_block_fence(text: &str) -> String {
    let t = text.trim_matches('\n');
    let lines: Vec<&str> = t.split('\n').collect();
    if lines.len() >= 2
        && lines[0].trim() == "$$"
        && lines[lines.len() - 1].trim() == "$$"
    {
        return lines[1..lines.len() - 1].join("\n");
    }
    let trimmed = t.trim();
    if let Some(rest) = trimmed.strip_prefix("$$").and_then(|r| r.strip_suffix("$$")) {
        if trimmed.len() >= 4 {
            return rest.to_string();
        }
    }
    text.to_string()
}

/// 斜杠 MD 项的源码构造单点（纯函数、主机可测）：先经
/// strip_md_prefixes 剥旧骨架（防骨架叠加，与现行剥离
/// 单点同源），再按 act 包新骨架。text 为令牌剥离后
/// 的块纯文本，tok_pos 为令牌起点（UTF-16、D-11 口
/// 径）；剥骨架会改变文本，落点按剥后文本换算、越界
/// 钳制（与现行转换的落点近似口径同类）。返回（源码,
/// 源码内落点偏移）。形态口径见报告 §2.5：标题折行
/// 为单行（Heading 分类限单行）；列表/待办逐行成项；
/// 空正文占位种子文走规格 seed_key 语言包键
/// （fix_factory_seed_i18n_2 生产口径，
/// 2026-12-06 主干合并批移植）；代码空
/// 围栏落点在围栏内空行、空提交按 C-23 guard 不分类
/// 退 Plain（现行围栏口径的登记边界）。
/// 往返保真（双态套用批 §2.8）：strip 对 List 返回的
/// 项文本保留勾选标记——todo 重套逐行保勾选态重包
/// （同项幂等、已勾不丢），其余 act 先剥标记再包
/// （标记属待办骨架、换项即脱，防漏进新骨架成双叠
/// 或伪文本）；callout 同型重套保首行原文（类型标记
/// 与自定义标题不被 [!NOTE] 占位覆写）。源分类须在
/// strip 前判定（strip 后无从分辨「[ ] 起首的列表
/// 项」与「[ ] 起首的普通文本」）。
pub(super) fn md_source_for(act: &str, text: &str, tok_pos: usize) -> (String, usize) {
    let from_list = matches!(
        crate::blocks::md_classify(text),
        Some(crate::blocks::MdKind::List { .. })
    );
    let raw_body = strip_md_prefixes(text);
    let body = if act != "todo" && from_list {
        raw_body
            .split('\n')
            .map(|l| strip_todo_marker(l).1)
            .collect::<Vec<_>>()
            .join("\n")
    } else {
        raw_body
    };
    let body_len = body.encode_utf16().count();
    let caret = locate_utf16(&body, tok_pos.min(body_len));
    let lines: Vec<&str> = body.split('\n').collect();
    // 骨架模板单源（波次 2 斜杠双轨收口）：前缀/围栏/
    // 恒定形/种子键全读 core 源码规格表，本层只留形态
    // 语义（逐行/折行/保勾选/保 callout 头/剥旧围栏）
    // 与落点换算，不再手写第二份字面量。未知 act 无
    // 规格即脱骨架回正文（旧默认臂同口径）。
    let Some(spec) = moment_core::slash_source_spec(act) else {
        return (body, tok_pos.min(body_len));
    };
    let prefix = spec.source_prefix;
    match spec.source_shape {
        "heading" => {
            // 折行保长：\n 与空格同为 1 个 UTF-16 单位，
            // 落点偏移直接沿用。
            let flat = body.replace('\n', " ");
            let off = prefix.encode_utf16().count() + tok_pos.min(body_len);
            (format!("{prefix}{flat}"), off)
        }
        "per_line" if act == "todo" => {
            // 逐行保勾选态重包：strip 后项文本以标记
            // 起首的行沿原态（已勾形由规格未勾前缀换
            // 标记派生），其余行新置未勾选。落点行内
            // 偏移按被剥标记宽（4）前移、钳 0。
            let checked_prefix = prefix.replace("[ ]", "[x]");
            let mut prefixes = Vec::with_capacity(lines.len());
            let mut bodies = Vec::with_capacity(lines.len());
            for l in &lines {
                let (mark, rest) = strip_todo_marker(l);
                prefixes.push(match mark {
                    Some(true) => checked_prefix.clone(),
                    _ => prefix.to_string(),
                });
                bodies.push(rest);
            }
            let (cl, co) = caret;
            let co = if cl < lines.len() && strip_todo_marker(lines[cl]).0.is_some() {
                co.saturating_sub(4)
            } else {
                co
            };
            wrap_source_lines(&bodies, &prefixes, (cl, co))
        }
        "per_line" => {
            if body.trim().is_empty() && !spec.seed_key.is_empty() {
                (
                    format!("{prefix}{}", crate::i18n::t(spec.seed_key)),
                    prefix.len(),
                )
            } else {
                wrap_source_lines(&lines, &vec![prefix.to_string(); lines.len()], caret)
            }
        }
        "per_line_numbered" => {
            if body.trim().is_empty() && !spec.seed_key.is_empty() {
                let first = prefix.replace("{n}", "1");
                (
                    format!("{first}{}", crate::i18n::t(spec.seed_key)),
                    first.len(),
                )
            } else {
                let prefixes: Vec<String> = (1..=lines.len())
                    .map(|k| prefix.replace("{n}", &k.to_string()))
                    .collect();
                wrap_source_lines(&lines, &prefixes, caret)
            }
        }
        "fence" if act == "mathBlock" => {
            // 内文先剥旧围栏防叠加；空正文落空行围栏，
            // 落点在开围栏后空行（与 codeBlock 同形）。
            let inner = strip_math_block_fence(&body);
            let inner_len = inner.encode_utf16().count();
            let off = prefix.encode_utf16().count() + 1 + tok_pos.min(inner_len);
            (format!("{prefix}\n{inner}\n{}", spec.source_suffix), off)
        }
        "fence" => {
            // 源为代码围栏时语言保真重套（I2，iOS
            // forge 保开行原文同口径）：lang 随开行，
            // 落点按开行长平移。
            let lang = match crate::blocks::md_classify(text) {
                Some(crate::blocks::MdKind::Code { lang, .. }) => {
                    lang.unwrap_or_default()
                }
                _ => String::new(),
            };
            let open = format!("{prefix}{lang}");
            let off = open.encode_utf16().count() + 1 + tok_pos.min(body_len);
            (format!("{open}\n{body}\n{}", spec.source_suffix), off)
        }
        "callout" => {
            // 续行前缀 = quote 规格逐行前缀（同源派生，
            // 不另写字面量）。
            let cont = moment_core::slash_source_spec("quote")
                .map(|s| s.source_prefix)
                .unwrap_or("> ");
            if let Some(first) = callout_first_line(text) {
                // 同型重套：首行逐字保留、只重包正文行。
                if body.trim().is_empty() {
                    (first.to_string(), first.encode_utf16().count())
                } else {
                    let mut all: Vec<&str> = vec![first];
                    all.extend(lines.iter().copied());
                    let mut prefixes = vec![String::new()];
                    prefixes.extend(vec![cont.to_string(); lines.len()]);
                    wrap_source_lines(&all, &prefixes, (caret.0 + 1, caret.1))
                }
            } else if body.trim().is_empty() && !spec.seed_key.is_empty() {
                (
                    format!("{prefix}{}", crate::i18n::t(spec.seed_key)),
                    prefix.len(),
                )
            } else {
                let mut prefixes = vec![cont.to_string(); lines.len()];
                prefixes[0] = prefix.to_string();
                wrap_source_lines(&lines, &prefixes, caret)
            }
        }
        "table" => {
            // 表格骨架构造单点 core：源已是表格时
            // strip 返回原文、重套幂等不叠骨架。
            if matches!(
                crate::blocks::md_classify(text),
                Some(crate::blocks::MdKind::Table { .. })
            ) {
                return (text.to_string(), tok_pos.min(text.encode_utf16().count()));
            }
            let (src, off, _sel) = moment_core::slash_table_source(
                &body,
                &crate::i18n::t(spec.seed_key),
                &crate::i18n::t("editor.table_col2"),
            );
            // core 落点为字符偏移，桥侧 UTF-16：骨架
            // 前缀恒 ASCII，字符偏移即 UTF-16 偏移。
            (src, off)
        }
        // 分割线双态：骨架恒为规格恒定形，正文不保留
        // ——选分割线即整段换成骨架。
        "constant" => (prefix.to_string(), prefix.encode_utf16().count()),
        _ => (body, tok_pos.min(body_len)),
    }
}
/// 源码落形单点（op_md_apply 与选区套用共用）：把
/// loc 处块落 MD 源码形态——Top 原地改 paragraph +
/// 单文本节点承载源码；Item 沿 lift 提出列表（头/尾
/// 列表保留、尾表 start 按现行口径传递）。只动传入
/// 的 doc 副本，不落信号。
fn apply_source_to_loc(d: &mut Vec<Node>, loc: Loc, src: &str) {
    match loc {
        Loc::Top(i) => {
            let n = &mut d[i];
            n.node_type = Some("paragraph".to_string());
            clear_type_fields(n);
            n.children = Some(vec![text_node(src)]);
        }
        Loc::Item(li, ii) => {
            let list = d[li].clone();
            let items = list.children.clone().unwrap_or_default();
            let head: Vec<Node> = items[..ii].to_vec();
            let tail: Vec<Node> = items[ii + 1..].to_vec();
            let mut para = items[ii].clone();
            para.node_type = Some("paragraph".to_string());
            clear_type_fields(&mut para);
            para.children = Some(vec![text_node(src)]);
            let mut replacement: Vec<Node> = Vec::new();
            if !head.is_empty() {
                let mut hl = list.clone();
                hl.children = Some(head);
                replacement.push(hl);
            }
            replacement.push(para);
            if !tail.is_empty() {
                let mut tl = list.clone();
                tl.id = Some(gen_id());
                tl.children = Some(tail);
                // E-17 ①：尾表 start 按首项号传递（同
                // 现行 lift 口径）。
                set_list_start(&mut tl, list_start(&list) + (ii + 1) as u64);
                replacement.push(tl);
            }
            d.remove(li);
            for (k, b) in replacement.into_iter().enumerate() {
                d.insert(li + k, b);
            }
        }
    }
}

/// 斜杠 MD 项应用（双态选入路）：块落 MD 源码形态
/// （paragraph + 单文本节点承载源码）并置源码编辑态
/// （md_edit），返回（源码, 落点）供调用方武装挂载
/// 落焦。Loc::Item 沿现行 lift 结构把该项提出列表
/// （头/尾列表保留、尾表 start 按现行口径传递）。
pub(super) fn op_md_apply(
    doc: &mut Signal<Vec<Node>>,
    loc: Loc,
    bid: &str,
    act: &str,
    inlines: &[Node],
    tok_pos: usize,
    md_edit: &mut Signal<Option<String>>,
) -> Option<(String, usize)> {
    // forge 守卫（F3）：含原子段禁压平——plain_text 拼
    // 接 + 单文本节点回写会销毁原子节点（codeBlock 插
    // 多行原子段曾由此路丢原子）。原子段斜杠应由
    // insert_inline_atom 物化后原子化承接；漏网到此恒
    // 否决记 Diag、零改动，不静默压平（iOS 同口径）。
    if inlines_have_atom(inlines) {
        diag::log(
            "EDIT",
            &format!("md forge veto atom segment {bid} -> {act} src=editor-ops"),
        );
        return None;
    }
    let mut d = doc.read().clone();
    let raw_text: String = inlines.iter().map(|n| n.plain_text()).collect();
    let (src, off) = md_source_for(act, &raw_text, tok_pos);
    apply_source_to_loc(&mut d, loc, &src);
    doc.set(d);
    md_edit.set(Some(bid.to_string()));
    diag::log("EDIT", &format!("md bistate apply {bid} -> {act}"));
    Some((src, off))
}

/// 列表项 × 列表命令 = 整表换型（审计 F-04 建议，
/// 用户 2026-12-09 裁定按建议处理；与 iOS executeSlash
/// 整表换型早路同构）：只改父表 type 并清 start，项
/// 集/序/id/其余项 runs 全保留，触发项以令牌剥离后
/// inlines 回写——不升格、不拆表、不落 MD 源码段。
/// 非列表项宿主或非列表命令返回 None 且零改动（负
/// 对照：顶层段转列表仍走 MD 双态 forge、列表项转
/// 其他型仍走 lift 提出）。返回项数供 Diag 决策行。
fn convert_list_whole(
    d: &mut [Node],
    loc: Loc,
    act: &str,
    inlines: Vec<Node>,
) -> Option<usize> {
    let Loc::Item(li, ii) = loc else { return None };
    let ty = match act {
        "bulletList" => "bulleted-list",
        "numberList" => "numbered-list",
        _ => return None,
    };
    let list = d.get_mut(li)?;
    if !matches!(
        list.block_type(),
        Some("bulleted-list" | "numbered-list")
    ) {
        return None;
    }
    let items = list.children.as_mut()?;
    items.get_mut(ii)?.children = Some(inlines);
    let count = items.len();
    list.node_type = Some(ty.to_string());
    remove_start_field(list);
    Some(count)
}

/// 原子化混排 act 集（用户裁定 2026-12-12：除表格外
/// 全型原子化同行混排；卡块 imgTextCard/musicCard 冻结
/// 不入，imageTextRow 入集）。core 白名单并行扩集
/// （heading/todo/bullet/number/mathBlock/divider/
/// image/imageTextRow/gallery/formula + 既有 quote/
/// callout/codeBlock），Web 面按扩集落码、不改 core。
pub(super) const ATOM_ACTS: &[&str] = &[
    "heading1", "heading2", "heading3", "quote", "todo", "divider",
    "codeBlock", "bulletList", "numberList", "callout", "formula",
    "mathBlock", "image", "gallery", "imageTextRow",
];

/// 原子节点构造单点：形状沿用既有块节点形嵌段落
/// children（零新字段）——heading 带 attrs.level、todo
/// 带 attrs.checked、列表为 bulleted/numbered-list 包单
/// list-item、callout 带 calloutType、image/gallery 带
/// 空 fileId/items 占位、divider 无 children、formula/
/// mathBlock children 为 TeX 文本、imageTextRow 带空
/// fileId + 种子文。seed 为空的无文型（divider/image/
/// gallery）plain_text 为空、面由 CSS/装饰标签承载。
pub(super) fn make_atom_node(act: &str, seed: &str, id: String) -> Node {
    // 逐型构造器走 core 单源（63c8487c 扩集）：形状/
    // attrs 落键口径不在 Web 面手写第二份。
    let id = Some(id);
    let kids = || vec![text_node(seed)];
    match act {
        "heading1" | "heading2" | "heading3" => moment_core::make_heading_atom(
            id,
            act[7..].parse::<i64>().unwrap_or(2),
            kids(),
        ),
        "todo" => moment_core::make_todo_atom(id, false, kids()),
        "bulletList" | "numberList" => {
            let item_id = id.as_ref().map(|i| format!("{i}-item"));
            moment_core::make_list_atom(
                id,
                act == "numberList",
                1,
                vec![moment_core::make_list_item(item_id, kids())],
            )
        }
        "divider" => moment_core::make_divider_atom(id),
        "image" => moment_core::make_image_atom(id, None, None),
        "gallery" => moment_core::make_gallery_atom(id, Vec::new()),
        "imageTextRow" => {
            moment_core::make_image_text_row_atom(id, None, kids())
        }
        "callout" => moment_core::make_callout_atom(id, "note", kids()),
        "quote" => moment_core::make_quote_atom(id, kids()),
        // 斜杠插入种子无语言（子编辑 chip/围栏收）。
        "codeBlock" => moment_core::make_code_atom(id, seed, None),
        "mathBlock" => moment_core::make_math_block_atom(id, seed),
        "formula" => moment_core::make_formula_atom(id, seed),
        _ => Node {
            node_type: Some(act.to_string()),
            id,
            children: Some(kids()),
            ..Default::default()
        },
    }
}

/// 标记 children 节点列（线 I3 文法单源）：core
/// marked_children 落位，highlight 落 Node.highlight
/// 字段（I1 字段已入，合流开 highlight_field=true；
/// I1 旧 literal_mark_spans 扫描退役、文法 core 单源）。
fn marked_child_nodes(text: &str) -> Vec<Node> {
    moment_core::marked_children(text, true)
        .into_iter()
        .filter_map(|v| serde_json::from_value(v).ok())
        .collect()
}

/// 多行正文 children：逐行标记构造、行间 \n 文本
/// 节点连接（callout/quote 升格正文保真）。
fn marked_lines_nodes(lines: &[String]) -> Vec<Node> {
    let mut out = Vec::new();
    for (i, line) in lines.iter().enumerate() {
        if i > 0 {
            out.push(text_node("\n"));
        }
        out.extend(marked_child_nodes(line));
    }
    if out.is_empty() {
        out.push(text_node(""));
    }
    out
}

/// 段内是否含真原子（link 不算：链接是行内标记形，
/// 物化/forge 口径均按文本面处理）。
pub(super) fn inlines_have_atom(inlines: &[Node]) -> bool {
    inlines
        .iter()
        .any(|n| matches!(n.node_type.as_deref(), Some(t) if t != "link"))
}

/// 混排物化（Web 同病双修，iOS materializeMixSegment
/// 同口径；F3 扩大根治 2026-12-14 去 plain_all 升格
/// 门改逐行判）：原子入段后段永不进 MD 预览，段内
/// 字面 MD（块骨架行/行内标记定界符）恒源码面——落
/// 原子前/失焦提交时转真混排。逐行口径：
/// - 纯无标记文本行：骨架行升格原子（heading/quote/
///   callout 组/单行代码围栏/todo/bullet/number/
///   divider/单行 $$），普通行标记定界符剥除落 Node
///   标记、formula 升公式原子；
/// - 含既有原子/标记/link 的行：豁免骨架升格（原子
///   面不拆），文本片段内字面标记仍物化且继承原节点
///   标记全集（bold/italic/code/strike/underline 叠
///   加不丢），link 内字面同物化、链接壳保留；
/// - 否决逐行（与 iOS F2 同口径）：表格行、多行/未
///   闭合代码围栏组逐字保留，余行照常物化，不再整
///   段回 None 拖死全段；
/// - highlight 字面 == 物化落 Node.highlight 字段
///   （I1 双端同批）；存量未物化字面与字段双读
///   （涂装/只读/导出同源取或），不迁移不丢字。
/// tok_pos 按全程偏移映射换算（逐单位累计旧→新，
/// 此前行物化位移全计）：组首落原子前、组内余位落
/// 原子后，普通片段按标记断点平移。无可物化回 None
/// 零改动。返回 (新 inlines, 换算后 tok_pos UTF-16)。
pub(super) fn materialize_mix_inlines(
    inlines: &[Node],
    tok_pos: usize,
    id: &str,
) -> Option<(Vec<Node>, usize)> {
    materialize_mix_inner(inlines, tok_pos, id, true)
}

fn materialize_mix_inner(
    inlines: &[Node],
    tok_pos: usize,
    id: &str,
    allow_skeleton: bool,
) -> Option<(Vec<Node>, usize)> {
    let u16len = |s: &str| s.encode_utf16().count();
    // 行切分：文本节点按 \n 切片段（模板保标记），
    // link/原子为不透明片段（link 内递归物化标记）。
    #[derive(Clone)]
    enum Seg {
        Text(Node, String),
        Opaque(Node),
    }
    impl Seg {
        fn plain(&self) -> String {
            match self {
                Seg::Text(_, t) => t.clone(),
                Seg::Opaque(n) => n.plain_text(),
            }
        }
        fn is_pure_text(&self) -> bool {
            match self {
                Seg::Text(n, _) => {
                    n.bold.is_none()
                        && n.italic.is_none()
                        && n.code.is_none()
                        && n.strikethrough.is_none()
                        && n.underline.is_none()
                        && n.highlight.is_none()
                }
                Seg::Opaque(_) => false,
            }
        }
    }
    let mut lines: Vec<Vec<Seg>> = vec![Vec::new()];
    for n in inlines {
        if n.node_type.is_none() && n.text.is_some() {
            let t = n.text.as_deref().unwrap_or("");
            for (k, frag) in t.split('\n').enumerate() {
                if k > 0 {
                    lines.push(Vec::new());
                }
                if !frag.is_empty() {
                    lines
                        .last_mut()
                        .unwrap()
                        .push(Seg::Text(n.clone(), frag.to_string()));
                }
            }
        } else {
            lines.last_mut().unwrap().push(Seg::Opaque(n.clone()));
        }
    }
    let line_plain = |line: &[Seg]| -> String {
        line.iter().map(|s| s.plain()).collect()
    };
    let line_pure = |line: &[Seg]| line.iter().all(|s| s.is_pure_text());

    // 文本片段标记物化（线 I3 core 文法单源）：
    // 跨度断点切分、嵌套标记叠加、继承模板标记
    // 全集；link 落链接节点、formula 升公式原子、
    // escape 剥反斜杠；highlight 落字段（I1）；
    // 脚注/图片/引用式链接保字面。断点表
    // (旧片段内 UTF-16, 新片段内 UTF-16) 供 tok 换算。
    fn frag_nodes(
        base: &Node,
        frag: &str,
        id: &str,
        seq: &mut usize,
    ) -> (Vec<Node>, Vec<(usize, usize)>, bool) {
        use moment_core::MarkKind;
        let spans = moment_core::inline_mark_spans_line(frag);
        // 仅字面保真跨度（脚注/图片/引用式链接）
        // 不构成物化变更，零改动保原节点。
        let material = spans.iter().any(|sp| {
            !matches!(
                sp.kind,
                MarkKind::Footnote | MarkKind::Image
            ) && !(sp.kind == MarkKind::Link
                && sp.href.is_none())
        });
        if !material {
            let mut n = base.clone();
            n.text = Some(frag.to_string());
            return (vec![n], Vec::new(), false);
        }
        let cs: Vec<char> = frag.chars().collect();
        let u16of = |ci: usize| -> usize {
            cs[..ci]
                .iter()
                .collect::<String>()
                .encode_utf16()
                .count()
        };
        let literal = |sp: &moment_core::MarkSpan| {
            matches!(
                sp.kind,
                MarkKind::Footnote | MarkKind::Image
            ) || (sp.kind == MarkKind::Link
                && sp.href.is_none())
        };
        let mut points: Vec<usize> = vec![0, cs.len()];
        for sp in &spans {
            points.extend([
                sp.start,
                sp.end,
                sp.inner_start,
                sp.inner_end,
            ]);
        }
        points.sort_unstable();
        points.dedup();
        enum SegOut {
            Text(Node, Option<String>),
            Formula(String),
        }
        let mut segs: Vec<SegOut> = Vec::new();
        let mut breaks: Vec<(usize, usize)> = Vec::new();
        let mut new_off = 0usize;
        for w in points.windows(2) {
            let (a, b) = (w[0], w[1]);
            if a >= b {
                continue;
            }
            breaks.push((u16of(a), new_off));
            if let Some(f) = spans.iter().find(|sp| {
                sp.kind == MarkKind::Formula
                    && a >= sp.inner_start
                    && b <= sp.inner_end
            }) {
                if a == f.inner_start {
                    let tex: String = cs
                        [f.inner_start..f.inner_end]
                        .iter()
                        .collect();
                    new_off += tex.encode_utf16().count();
                    segs.push(SegOut::Formula(tex));
                }
                continue;
            }
            let mut n = base.clone();
            n.id = None;
            let mut link: Option<String> = None;
            let mut drop = false;
            for sp in &spans {
                if a < sp.start || b > sp.end || literal(sp) {
                    continue;
                }
                if a < sp.inner_start || b > sp.inner_end {
                    drop = true;
                    continue;
                }
                match sp.kind {
                    MarkKind::Bold => n.bold = Some(true),
                    MarkKind::Italic => {
                        n.italic = Some(true)
                    }
                    MarkKind::BoldItalic => {
                        n.bold = Some(true);
                        n.italic = Some(true);
                    }
                    MarkKind::Strikethrough => {
                        n.strikethrough = Some(true)
                    }
                    MarkKind::Code => n.code = Some(true),
                    MarkKind::Highlight => {
                        n.highlight = Some(true)
                    }
                    MarkKind::Link => {
                        link = sp.href.clone();
                    }
                    _ => {}
                }
            }
            if drop {
                continue;
            }
            let t: String = cs[a..b].iter().collect();
            new_off += t.encode_utf16().count();
            n.text = Some(t);
            match segs.last_mut() {
                Some(SegOut::Text(pn, pl))
                    if *pl == link
                        && pn.bold == n.bold
                        && pn.italic == n.italic
                        && pn.code == n.code
                        && pn.strikethrough
                            == n.strikethrough
                        && pn.underline == n.underline
                        && pn.highlight == n.highlight =>
                {
                    let pt =
                        pn.text.take().unwrap_or_default();
                    pn.text = Some(
                        pt + n.text.as_deref().unwrap_or(""),
                    );
                }
                _ => segs.push(SegOut::Text(n, link)),
            }
        }
        breaks.push((u16of(cs.len()), new_off));
        let mut nodes: Vec<Node> = Vec::new();
        let mut i = 0;
        while i < segs.len() {
            match &segs[i] {
                SegOut::Formula(tex) => {
                    *seq += 1;
                    nodes.push(
                        moment_core::make_formula_atom(
                            Some(format!("{id}-mat{seq}")),
                            tex,
                        ),
                    );
                    i += 1;
                }
                SegOut::Text(_, Some(href)) => {
                    let href = href.clone();
                    let mut kids = Vec::new();
                    while i < segs.len() {
                        match &segs[i] {
                            SegOut::Text(n, Some(h))
                                if *h == href =>
                            {
                                kids.push(n.clone());
                                i += 1;
                            }
                            _ => break,
                        }
                    }
                    nodes.push(Node {
                        node_type: Some("link".into()),
                        url: Some(href.clone()),
                        attrs: moment_core::Attrs {
                            url: Some(href),
                            ..Default::default()
                        },
                        children: Some(kids),
                        ..Default::default()
                    });
                }
                SegOut::Text(n, None) => {
                    nodes.push(n.clone());
                    i += 1;
                }
            }
        }
        (nodes, breaks, true)
    }

    let mut out: Vec<Node> = Vec::new();
    let mut seq = 0usize;
    let mut changed = false;
    let mut old_off = 0usize;
    let mut new_off = 0usize;
    let mut new_tok = tok_pos;
    let mut tok_mapped = false;
    // 组单位 tok 换算（线X项2 正文首感知）：组内
    // 偏移 ≤ 正文首落原子前、> 正文首落原子后
    // ——旧单值右吸附（组首前、余全后）使正文首
    // 光标跳至原子后不连续。无正文组 body_start
    // = 组长：组内落点归前、组尾界归后。
    macro_rules! map_group {
        ($group_old_len:expr, $atom_plain_len:expr, $body_start_rel:expr) => {
            if !tok_mapped
                && tok_pos >= old_off
                && tok_pos <= old_off + $group_old_len
            {
                let rel = tok_pos - old_off;
                let body_start = $body_start_rel;
                new_tok = if rel < body_start
                    || (rel == body_start
                        && body_start < $group_old_len)
                {
                    new_off
                } else {
                    new_off + $atom_plain_len
                };
                tok_mapped = true;
            }
        };
    }
    // 逐字保留单位（否决行/组）：原片段原样落位，tok
    // 按累计位移线性平移。
    macro_rules! emit_verbatim {
        ($segs:expr) => {{
            for seg in $segs {
                let plen = u16len(&seg.plain());
                if !tok_mapped
                    && tok_pos >= old_off
                    && tok_pos <= old_off + plen
                {
                    new_tok = new_off + (tok_pos - old_off);
                    tok_mapped = true;
                }
                match seg {
                    Seg::Text(base, frag) => {
                        let mut n = base.clone();
                        n.text = Some(frag.clone());
                        out.push(n);
                    }
                    Seg::Opaque(n) => out.push(n.clone()),
                }
                old_off += plen;
                new_off += plen;
            }
        }};
    }
    macro_rules! emit_newline {
        () => {{
            if !tok_mapped && tok_pos == old_off {
                new_tok = new_off;
                tok_mapped = true;
            }
            out.push(text_node("\n"));
            old_off += 1;
            new_off += 1;
        }};
    }

    let mut i = 0usize;
    while i < lines.len() {
        let line = &lines[i];
        let plain = line_plain(line);
        let trimmed = plain.trim();
        // 表格行逐行否决：逐字保留、余行照常物化。
        if trimmed.starts_with('|') && trimmed[1..].contains('|') {
            emit_verbatim!(line);
        } else if trimmed.starts_with("```") || trimmed.starts_with("~~~") {
            // 代码围栏组：单行正文且全组纯文本升代码原
            // 子；多行/未闭合/含原子标记组逐字保留。
            let mut j = i + 1;
            while j < lines.len() {
                let t = line_plain(&lines[j]);
                let t = t.trim();
                if t.starts_with("```") || t.starts_with("~~~") {
                    break;
                }
                j += 1;
            }
            let closed = j < lines.len();
            let body_lines = if closed { j - i - 1 } else { 0 };
            if closed
                && body_lines == 1
                && allow_skeleton
                && (i..=j).all(|k| line_pure(&lines[k]))
            {
                let body = line_plain(&lines[i + 1]);
                let group_len: usize = (i..=j)
                    .map(|k| u16len(&line_plain(&lines[k])) + 1)
                    .sum::<usize>()
                    - 1;
                seq += 1;
                // 围栏语言收字段（I2）：开行 info 首词
                // 归一单源入 attrs.lang，不再物化丢失。
                let lang = moment_core::normalize_code_lang(Some(
                    trimmed.trim_start_matches(['`', '~']),
                ));
                if let Some(l) = &lang {
                    #[cfg(target_arch = "wasm32")]
                    diag::log(
                        "EDIT",
                        &format!("mix materialize code lang={l}"),
                    );
                }
                let atom = moment_core::make_code_atom(
                    Some(format!("{id}-mat{seq}")),
                    &body,
                    lang.as_deref(),
                );
                // 正文首 = 开行后首行首（围栏正文
                // 逐字保，行首空白属正文）。
                map_group!(
                    group_len,
                    u16len(&body),
                    u16len(&line_plain(&lines[i])) + 1
                );
                new_off += u16len(&body);
                out.push(atom);
                changed = true;
                old_off += group_len;
                i = j;
            } else {
                let end = if closed { j } else { lines.len() - 1 };
                for k in i..=end {
                    if k > i {
                        emit_newline!();
                    }
                    emit_verbatim!(&lines[k]);
                }
                i = end;
            }
        } else if allow_skeleton
            && line_pure(line)
            && trimmed.starts_with("> [!")
            && trimmed.find(']').is_some()
        {
            // callout 组：头行 variant + 头行尾随正文 +
            // 后续纯文本引用行正文，逐行升格一原子。
            let close = trimmed.find(']').unwrap();
            let variant = trimmed[4..close].to_lowercase();
            let mut body: Vec<String> = Vec::new();
            let head_rest = trimmed[close + 1..].trim();
            if !head_rest.is_empty() {
                body.push(head_rest.to_string());
            }
            let mut j = i + 1;
            while j < lines.len()
                && line_pure(&lines[j])
                && line_plain(&lines[j]).trim().starts_with('>')
            {
                let p = line_plain(&lines[j]);
                let t = p.trim();
                let t = t[1..].strip_prefix(' ').unwrap_or(&t[1..]);
                body.push(t.to_string());
                j += 1;
            }
            let group_len: usize = (i..j)
                .map(|k| u16len(&line_plain(&lines[k])) + 1)
                .sum::<usize>()
                - 1;
            seq += 1;
            let atom = moment_core::make_callout_atom(
                Some(format!("{id}-mat{seq}")),
                &variant,
                marked_lines_nodes(&body),
            );
            let body_text = atom.plain_text();
            // 正文首（u16）：头行 ']' 后首个非空
            // 白位；尾巴空则续行正文首（跳 '>' 与
            // 一空格，与 body 构造同式）；无正文
            // 回组长（组尾界归后）。
            let head_plain = line_plain(line);
            let body_start_rel = {
                let mut idx = head_plain
                    .find(']')
                    .map(|c| c + 1)
                    .unwrap_or(head_plain.len());
                idx += head_plain[idx..].len()
                    - head_plain[idx..]
                        .trim_start()
                        .len();
                if idx < head_plain.len() {
                    u16len(&head_plain[..idx])
                } else if j > i + 1 {
                    let next =
                        line_plain(&lines[i + 1]);
                    let mut k = next.len()
                        - next.trim_start().len();
                    if next[k..].starts_with('>') {
                        k += 1;
                    }
                    if next[k..].starts_with(' ') {
                        k += 1;
                    }
                    u16len(&head_plain) + 1
                        + u16len(&next[..k])
                } else {
                    group_len
                }
            };
            map_group!(
                group_len,
                u16len(&body_text),
                body_start_rel
            );
            new_off += u16len(&body_text);
            out.push(atom);
            changed = true;
            old_off += group_len;
            i = j - 1;
        } else {
            // 单行骨架升格仅纯无标记文本行；含原子/标
            // 记/link 行豁免升格、片段标记照常物化。
            seq += 1;
            let mid = Some(format!("{id}-mat{seq}"));
            let hashes = plain.chars().take_while(|c| *c == '#').count();
            // 正文首随型（u16，线X项2）：行首空白
            // + 型前缀长；divider 无正文回行长。
            let lead16 =
                u16len(&plain[..plain.len() - plain.trim_start().len()]);
            let (atom, body_start_rel): (Option<Node>, usize) =
                if !allow_skeleton || !line_pure(line) {
                    (None, 0)
                } else if (1..=3).contains(&hashes)
                    && plain[hashes..].starts_with(' ')
                {
                    (
                        Some(moment_core::make_heading_atom(
                            mid,
                            hashes as i64,
                            marked_child_nodes(&plain[hashes + 1..]),
                        )),
                        hashes + 1,
                    )
                } else if trimmed.starts_with("> ")
                    && !trimmed.starts_with("> [!")
                {
                    (
                        Some(moment_core::make_quote_atom(
                            mid,
                            marked_child_nodes(&trimmed[2..]),
                        )),
                        lead16 + 2,
                    )
                } else if trimmed.starts_with("- [ ] ")
                    || trimmed.starts_with("- [x] ")
                    || trimmed.starts_with("- [X] ")
                {
                    (
                        Some(moment_core::make_todo_atom(
                            mid,
                            !trimmed.starts_with("- [ ]"),
                            marked_child_nodes(&trimmed[6..]),
                        )),
                        lead16 + 6,
                    )
                } else if trimmed.starts_with("- ")
                    || trimmed.starts_with("+ ")
                {
                    (
                        Some(moment_core::make_list_atom(
                            mid,
                            false,
                            1,
                            vec![moment_core::make_list_item(
                                Some(format!("{id}-mat{seq}-item")),
                                marked_child_nodes(&trimmed[2..]),
                            )],
                        )),
                        lead16 + 2,
                    )
                } else if let Some(dot) = trimmed.find('.') {
                    let (num, rest) = trimmed.split_at(dot);
                    if !num.is_empty()
                        && num.chars().all(|c| c.is_ascii_digit())
                        && rest.starts_with(". ")
                    {
                        (
                            Some(moment_core::make_list_atom(
                                mid,
                                true,
                                num.parse::<u64>().unwrap_or(1).max(1),
                                vec![moment_core::make_list_item(
                                    Some(format!("{id}-mat{seq}-item")),
                                    marked_child_nodes(&rest[2..]),
                                )],
                            )),
                            lead16 + dot + 2,
                        )
                    } else {
                        (None, 0)
                    }
                } else if ["---", "***", "___"].contains(&trimmed) {
                    (
                        Some(moment_core::make_divider_atom(mid)),
                        u16len(&plain),
                    )
                } else if trimmed.starts_with("$$")
                    && trimmed.ends_with("$$")
                    && trimmed.len() > 4
                {
                    (
                        Some(moment_core::make_math_block_atom(
                            mid,
                            &trimmed[2..trimmed.len() - 2],
                        )),
                        lead16 + 2,
                    )
                } else {
                    (None, 0)
                };
            if let Some(atom) = atom {
                let plen = u16len(&atom.plain_text());
                map_group!(u16len(&plain), plen, body_start_rel);
                new_off += plen;
                out.push(atom);
                changed = true;
                old_off += u16len(&plain);
            } else {
                // 普通行：逐片段物化，tok 按全程累计
                // new_off + 片段内断点换算（此前行位移
                // 全计，不再只按所在行平移）。
                for seg in line {
                    match seg {
                        Seg::Text(base, frag) => {
                            let (ns, breaks, ch) =
                                frag_nodes(base, frag, id, &mut seq);
                            if ch {
                                changed = true;
                            }
                            if !tok_mapped
                                && tok_pos >= old_off
                                && tok_pos <= old_off + u16len(frag)
                            {
                                let rel = tok_pos - old_off;
                                let mut shift = 0isize;
                                for (o, nw) in &breaks {
                                    if rel >= *o {
                                        shift =
                                            *nw as isize - *o as isize;
                                    }
                                }
                                new_tok = (new_off as isize
                                    + rel as isize
                                    + shift)
                                    as usize;
                                tok_mapped = true;
                            }
                            new_off += ns
                                .iter()
                                .map(|n| u16len(&n.plain_text()))
                                .sum::<usize>();
                            old_off += u16len(frag);
                            out.extend(ns);
                        }
                        Seg::Opaque(n) => {
                            let plen = u16len(&n.plain_text());
                            // link 内字面物化（壳保留、不升
                            // 骨架）；真原子整保不拆。
                            let mut node = n.clone();
                            if n.node_type.as_deref() == Some("link") {
                                if let Some(kids) = &n.children {
                                    let rel_tok = if tok_pos >= old_off
                                        && tok_pos <= old_off + plen
                                    {
                                        tok_pos - old_off
                                    } else {
                                        usize::MAX / 2
                                    };
                                    if let Some((new_kids, new_rel)) =
                                        materialize_mix_inner(
                                            kids,
                                            rel_tok,
                                            &format!("{id}-link{old_off}"),
                                            false,
                                        )
                                    {
                                        changed = true;
                                        node.children = Some(new_kids);
                                        if !tok_mapped
                                            && rel_tok != usize::MAX / 2
                                        {
                                            new_tok = new_off + new_rel;
                                            tok_mapped = true;
                                        }
                                    }
                                }
                            }
                            if !tok_mapped
                                && tok_pos >= old_off
                                && tok_pos <= old_off + plen
                            {
                                // 原子内落点归原子前、恰在
                                // 原子尾界归后（线X项2：与
                                // split_inlines_at 异型节点
                                // 整归尾侧同侧——劈点在原
                                // 子内时原子整入尾半，tok
                                // 在原子前）；旧形态内落点
                                // 归后与劈分口径分叉。link
                                // 内未物化时线性平移。
                                new_tok = if n.node_type.as_deref()
                                    == Some("link")
                                {
                                    new_off + (tok_pos - old_off)
                                } else if tok_pos == old_off + plen {
                                    new_off + plen
                                } else {
                                    new_off
                                };
                                tok_mapped = true;
                            }
                            let new_plen = u16len(&node.plain_text());
                            new_off += new_plen;
                            old_off += plen;
                            out.push(node);
                        }
                    }
                }
            }
        }
        if i + 1 < lines.len() {
            emit_newline!();
        }
        i += 1;
    }
    if !tok_mapped {
        // tok 在段尾之后：按全程累计位移钳到新段尾。
        new_tok = new_off + tok_pos.saturating_sub(old_off);
    }
    if changed {
        // Diag 记解析决策（I3）：文法单源 core
        // mark_grammar，物化落位计数可读断点。
        // host 单测无 wasm Diag 落盘面，cfg 隔离。
        #[cfg(target_arch = "wasm32")]
        diag::log(
            "EDIT",
            &format!(
                "mix materialize web grammar=core-mark nodes={} tok={tok_pos}->{new_tok}",
                out.len()
            ),
        );
    }
    changed.then_some((out, new_tok))
}
/// MD 骨架段升格原子（首行混排根治 2026-12-12）：
/// 新建笔记空段斜杠落块级骨架（`> 引用文字` 源码段、
/// 无原子节点），此后同段斜杠异型此前被分类门挡回
/// strip-then-wrap 整行换型——以块开头即混不了、文本
/// 开头才有效。骨架本身即同行伙伴：升格为对应原子
/// （内容逐字保真）再与新原子混排。表格恒块级不升
/// 格（op_convert 拆段路承接）；多行代码/4..6 级标题
/// 无对应原子形不升格、回既有换项路。
/// 列表/待办多项骨架逐项升格单项原子（2026-12-14
/// 三型形态裁定）：列表原子面/草稿只承载首项，多项
/// 塞一原子即余项不可见、子编辑提交即丢——逐项成
/// 原子与物化逐行升格同口径，待办逐项保勾选、编号
/// 逐项带 start（首行编号+序号）面认 data-num。
fn promote_skeleton_atoms(plain: &str, id: String) -> Option<Vec<Node>> {
    use crate::blocks::MdKind;
    // 升格正文标记构造（I3）：字面标记落 children
    // 标记键，不再单文本节点丢语义。
    let kids = |t: &str| marked_child_nodes(t);
    // 短引用骨架（> 甲）被分类守卫（正文 <2 字不转预览）
    // 判 None——骨架意图仍在，原始形升格不回字面文本。
    if crate::blocks::md_classify(plain).is_none() {
        let t = plain.trim();
        if let Some(rest) = t.strip_prefix('>') {
            let body = rest.strip_prefix(' ').unwrap_or(rest);
            if !body.trim().is_empty() && !body.trim_start().starts_with("[!") {
                return Some(vec![moment_core::make_quote_atom(
                    Some(id),
                    kids(body),
                )]);
            }
        }
        return None;
    }
    match crate::blocks::md_classify(plain)? {
        MdKind::Quote(paras) => Some(vec![moment_core::make_quote_atom(
            Some(id),
            kids(&paras.join("\n")),
        )]),
        MdKind::Callout { style, body, .. } => Some(vec![
            moment_core::make_callout_atom(Some(id), style, kids(&body.join("\n"))),
        ]),
        MdKind::Heading { level, text } if level <= 3 => Some(vec![
            moment_core::make_heading_atom(Some(id), level as i64, kids(&text)),
        ]),
        MdKind::List { ordered, items } => {
            // 编号起始读首行字面（MdKind 不带 start）：
            // "3. 甲" 升格首项 start=3、余项递增。
            let start0: u64 = if ordered {
                plain
                    .trim_start()
                    .split('.')
                    .next()
                    .and_then(|n| n.trim().parse().ok())
                    .filter(|n| *n >= 1)
                    .unwrap_or(1)
            } else {
                1
            };
            let out = items
                .iter()
                .enumerate()
                .map(|(k, t)| {
                    let aid = Some(if k == 0 {
                        id.clone()
                    } else {
                        format!("{id}-{k}")
                    });
                    if !ordered {
                        // 待办项逐项保勾选升 todo 原子；混排
                        // 普通项升单项 bullet 原子，不串型。
                        let (mark, rest) = strip_todo_marker(t);
                        if let Some(checked) = mark {
                            return moment_core::make_todo_atom(
                                aid,
                                checked,
                                kids(rest),
                            );
                        }
                    }
                    moment_core::make_list_atom(
                        aid.clone(),
                        ordered,
                        start0 + k as u64,
                        vec![moment_core::make_list_item(
                            aid.map(|i| format!("{i}-item")),
                            kids(t),
                        )],
                    )
                })
                .collect();
            Some(out)
        }
        MdKind::Code { lang, code } if !code.contains('\n') => Some(vec![
            moment_core::make_code_atom(Some(id), &code, lang.as_deref()),
        ]),
        MdKind::Divider => Some(vec![moment_core::make_divider_atom(Some(id))]),
        _ => None,
    }
}

/// 骨架正文首旧偏移（u16，iOS skeletonBodyStart
/// 同口径）：按骨架型跳前缀（含行首空白）；无正
/// 文（divider/空正文）回文本长，落点界判据据此
/// 归原子后。供 insert_inline_atom 骨架升格支
/// 正文首感知落点。
fn skeleton_body_start_u16(plain: &str) -> usize {
    let u16len = |s: &str| s.encode_utf16().count();
    let full = u16len(plain);
    let lead = plain.len() - plain.trim_start_matches([' ', '\t']).len();
    let rest = &plain[lead..];
    let lead16 = u16len(&plain[..lead]);
    // callout：'>' 头行 ']' 后首非空白；头行尾巴
    // 空则续行正文首（跳 '>' 与一空格）。
    if rest.starts_with("> [!") {
        let Some(close) = rest.find(']') else {
            return full;
        };
        let mut idx = close + 1;
        if rest[idx..].starts_with(['+', '-']) {
            idx += 1;
        }
        idx += rest[idx..].len() - rest[idx..].trim_start_matches(' ').len();
        if idx < rest.len() && !rest[idx..].starts_with('\n') {
            return lead16 + u16len(&rest[..idx]);
        }
        if idx < rest.len() {
            let next = &rest[idx + 1..];
            let mut k = next.len() - next.trim_start_matches([' ', '\t']).len();
            if next[k..].starts_with('>') {
                k += 1;
                if next[k..].starts_with(' ') {
                    k += 1;
                }
                return lead16 + u16len(&rest[..idx]) + 1 + u16len(&next[..k]);
            }
        }
        return full;
    }
    if let Some(after) = rest.strip_prefix('>') {
        let sp = after.len() - after.trim_start_matches(' ').len();
        return lead16 + 1 + sp;
    }
    let hashes = rest.chars().take_while(|c| *c == '#').count();
    if hashes > 0 {
        return (lead16 + hashes + 1).min(full);
    }
    if rest.starts_with("- [ ] ") || rest.starts_with("- [x] ") || rest.starts_with("- [X] ") {
        return lead16 + 6;
    }
    if rest.starts_with("- ") || rest.starts_with("+ ") {
        return lead16 + 2;
    }
    if let Some(dot) = rest.find('.') {
        let num = &rest[..dot];
        if !num.is_empty()
            && num.chars().all(|c| c.is_ascii_digit())
            && rest[dot..].starts_with(". ")
        {
            return lead16 + dot + 2;
        }
    }
    if rest.starts_with("```") || rest.starts_with("~~~") {
        return match rest.find('\n') {
            Some(nl) => lead16 + u16len(&rest[..=nl]),
            None => full,
        };
    }
    full
}

/// 行内原子插入：段内已有他文时斜杠全型（除表格/卡块）
/// 不再整段转 MD 源码/占位块，而在令牌位插入原子子节
/// 点与文本同行混排（2026-12-12 裁定扩集；一期引用+
/// callout、二期短代码同路）。空段/纯令牌段返回 None，
/// 调用方走既有块级本体（MD 双态/占位块/卡块）——空段
/// 维持块级、段中有他文才原子化。多行宿主段 /codeBlock：
/// 纯代码文本多行不承接原子（既有两行正文是待转块级
/// 代码本体，须整段包围栏双态；2026-12-10 w3 红锁），
/// 含原子/可物化混排形态则物化后原子化（F3，禁 forge
/// 压平）。MD 源码段（整段
/// 骨架、无既有原子）先升格骨架为原子再混排（首行
/// 混排根治，promote_skeleton_atoms）；无原子形的骨架
/// （表格/多行代码/4..6 级标题）仍不承接、换项走
/// strip-then-wrap，表格源码段的 B 插入由 op_convert
/// 拆段路承接。
/// 返回（新 children, 原子后光标 UTF-16 偏移）；令牌位
/// 落在既有原子内部时 split_inlines_at 把该原子整归尾
/// 侧，新原子插其前、不拆原子。
pub(super) fn insert_inline_atom(
    inlines: &[Node],
    act: &str,
    tok_pos: usize,
    seed: &str,
    id: String,
) -> Option<(Vec<Node>, usize)> {
    if !ATOM_ACTS.contains(&act) {
        return None;
    }
    let plain: String = inlines.iter().map(|n| n.plain_text()).collect();
    if plain.trim().is_empty() {
        return None;
    }
    let has_atom = inlines_have_atom(inlines);
    // 多行宿主段 codeBlock 分流（F3）：纯代码文本多行
    // （无原子/骨架/标记可物化）维持块级围栏 forge
    // （w3 锁）；含原子或可物化混排形态则物化后落代
    // 码原子同行混排，禁回 forge 压平销毁原子。
    if act == "codeBlock"
        && plain.contains('\n')
        && !has_atom
        && materialize_mix_inlines(inlines, tok_pos, &id).is_none()
    {
        return None;
    }
    // caret 为可见坐标（dom_set/focus_req 经 rangePoint
    // 落涂装 DOM）：head 折字面源码长含定界符（`A文`），
    // 涂装面可见长不含——以涂装 HTML 去标签量可见长，
    // 原子面同口径（code×formula 输入落邻文根治）。
    let visible_len = |nodes: &[Node]| -> usize {
        let html = inlines_to_editor_html_painted(nodes);
        let mut text = String::new();
        let mut in_tag = false;
        for ch in html.chars() {
            match ch {
                '<' => in_tag = true,
                '>' => in_tag = false,
                _ if !in_tag => text.push(ch),
                _ => {}
            }
        }
        let text = text
            .replace("&amp;", "&")
            .replace("&lt;", "<")
            .replace("&gt;", ">")
            .replace("&quot;", "\"")
            .replace("&#39;", "'")
            .replace('\u{200b}', "");
        text.encode_utf16().count()
    };
    // Rich 为行内富文本段（粗/码/高亮/链接字面混排），
    // 不是块级 MD 源码骨架：原子可同行插入（code×formula
    // 实证 plain 含反引号被误判源码段、落 $$ 骨架吞段）。
    // 其余块级骨架（引用/标题/列表/callout 等）升格为
    // 原子作同行伙伴：令牌 ≤ 正文首新原子居前、其后
    // 居后（线X项2，骨架内容整保不拆，与物化路同口径）。
    // 无原子形骨架返回 None 回换项路。
    let host_atoms = if has_atom
        || matches!(
            crate::blocks::md_classify(&plain),
            Some(crate::blocks::MdKind::Rich(_))
        ) {
        None
    } else {
        promote_skeleton_atoms(&plain, format!("{id}-host"))
    };
    if let Some(host) = host_atoms {
        let atom = make_atom_node(act, seed, id);
        // 落点正文首感知（线X项2，与物化 map_group!
        // 及 iOS promoteSkeletonAtom 同口径）：令牌
        // ≤ 正文首新原子居前、其后居后；旧 tok==0
        // 二分使正文首落点恒居宿主后，与物化路分叉。
        let body_start = skeleton_body_start_u16(&plain);
        let before = tok_pos < body_start
            || (tok_pos == body_start
                && body_start < plain.encode_utf16().count());
        let out = if before {
            let mut v = vec![atom];
            v.extend(host);
            v
        } else {
            let mut v = host;
            v.push(atom);
            v
        };
        // 光标落新原子后：居后即全长；居前只计新原子面。
        let caret = if before {
            visible_len(&out[..1])
        } else {
            visible_len(&out)
        };
        // 决策行由调用方 inline atom insert 记（本函数
        // 原生单测可达，不触 diag wasm 面）。
        return Some((out, caret));
    }
    if !has_atom
        && matches!(
            crate::blocks::md_classify(&plain),
            Some(k) if !matches!(k, crate::blocks::MdKind::Rich(_))
        )
    {
        return None;
    }
    // 混排物化：Rich/多行混合/已含原子段落原子前
    // 字面 MD 转真混排（骨架行升格、标记落 Node
    // 标记），tok_pos 按映射换算；无可物化零改动。
    let (mat_inlines, mat_tok) =
        match materialize_mix_inlines(inlines, tok_pos, &id) {
            Some((v, t)) => (v, t),
            None => (inlines.to_vec(), tok_pos),
        };
    let (head, tail) = split_inlines_at(&mat_inlines, mat_tok);
    let atom = make_atom_node(act, seed, id);
    let caret = visible_len(&head) + visible_len(std::slice::from_ref(&atom));
    let mut out = head;
    out.push(atom);
    out.extend(tail);
    Some((out, caret))
}

/// 手打定界符入原子段的提交边界物化（F3 item6）：
/// 含原子段永不进 MD 预览，手打 **粗**/> 骨架行在编
/// 辑涂装面隐藏定界符、只读面与导出兜底却显字面，
/// 三面不一致——失焦提交（blurBlock 清 active_edit、
/// 模型已由 inputSync 同步）时物化该段字面 MD 为真
/// 混排，只读/导出随模型同账。纯文本段维持 MD 双态
/// 字面（预览渲染承接）不动；表格/围栏行逐行否决保
/// 字面。返回是否改动（调用方据此 persist）。
/// 段内 highlight 字段节点计数（Diag 决策账：物化
/// 落字段数与双读命中面可读，I1）。
fn count_highlight_nodes(nodes: &[Node]) -> usize {
    nodes
        .iter()
        .map(|n| {
            usize::from(n.highlight == Some(true))
                + n.children
                    .as_deref()
                    .map(count_highlight_nodes)
                    .unwrap_or(0)
        })
        .sum()
}

pub(super) fn materialize_atom_segment_on_blur(
    doc: &mut Signal<Vec<Node>>,
    bid: &str,
) -> bool {
    let mut d = doc.read().clone();
    let Some(loc) = find_loc(&d, bid) else {
        return false;
    };
    let children = node_at(&d, loc).children.clone().unwrap_or_default();
    if !inlines_have_atom(&children) {
        return false;
    }
    let total: usize = children
        .iter()
        .map(|n| n.plain_text().encode_utf16().count())
        .sum();
    let Some((new_children, _)) =
        materialize_mix_inlines(&children, total, &gen_id())
    else {
        return false;
    };
    let hi = count_highlight_nodes(&new_children);
    node_at_mut(&mut d, loc).children = Some(new_children);
    doc.set(d);
    diag::log(
        "EDIT",
        &format!("mix materialize on blur {bid} highlight_field={hi}"),
    );
    true
}

/// 空段行首首插直接产原子的 act 集（fix/web-slash-head-mix
/// 2026-12-14）：引用/提示/短代码/公式/块公式在空段斜杠
/// 此前落块级 MD 骨架占整行，后续打字恒进骨架内、无同行
/// 伙伴槽，只有再斜杠靠骨架升格才混排——用户真机报「行
/// 开头插入依旧无法同行混排」。根治为形态不按插入位置
/// 分叉：空段与段内同产原子，插入即开子编辑面板改种子
/// （与原子点按统一面板口径），提交后光标落原子后、同行
/// 继续打字/再斜杠。标题/列表/待办是块续行型（回车续
/// 项/整行语义），空段维持骨架双态，不入本集；表格恒块
/// 级、分隔线即渲染、媒体占位，均不入。
pub(super) const EMPTY_HEAD_ATOM_ACTS: &[&str] = &[
    "quote", "callout", "codeBlock", "formula", "mathBlock",
];

/// op_convert 收尾形态：Md = 源码双态（目标段/源码/落点，
/// 调用方武装挂载落焦）；AtomPanel = 空段首插原子（宿主
/// 段/原子 id，调用方开子编辑面板改种子）。
pub(super) enum ConvertOutcome {
    Md(String, String, usize),
    AtomPanel(String, String),
}

pub(super) fn op_convert(
    doc: &mut Signal<Vec<Node>>,
    bid: &str,
    act: &str,
    html: &str,
    tok_pos: usize,
    // 组字尾在场（桥 stripSlash 识别：令牌后未上屏文本）：
    // 该文本不是段内他文，套用落块级骨架保其为正文，不
    // 走原子混排/表格拆段（fix/web-atomize-2red）。
    comp_tail: bool,
    focus_req: &mut Signal<Option<(String, usize)>>,
    md_edit: &mut Signal<Option<String>>,
    dom_set: &mut Signal<Option<(String, String, usize)>>,
) -> Option<ConvertOutcome> {
    let mut d = doc.read().clone();
    let Some(loc) = find_loc(&d, bid) else {
        diag::log("EDIT", &format!("convert: block not found {bid}"));
        return None;
    };
    let inlines = editor_html_to_inlines(html);
    let plain: String = inlines.iter().map(|n| n.plain_text()).collect();
    let host_para = match loc {
        Loc::Top(i) => d[i].block_type() == Some("paragraph"),
        Loc::Item(..) => true,
    };

    // 原子化混排分流（2026-12-12 裁定：除表格外全型）：
    // 段内已有他文 → 令牌位落原子同行混排，不整段转 MD
    // 源码/占位块/卡块，前后文保真。空段 insert 返回
    // None 落下方块级本体（双态/占位/卡块冻结形态）。
    // 活 DOM 非受控，dom_set 回写涂装 HTML（含原子面）
    // 并落光标于原子后；回收走不透明原子还原往返保真。
    if comp_tail {
        diag::log(
            "EDIT",
            &format!("slash apply comp-tail block route {act} {bid}"),
        );
    }
    if ATOM_ACTS.contains(&act) && host_para && !comp_tail {
        let seed = match act {
            "callout" => crate::i18n::t("editor.callout_seed"),
            "quote" => crate::i18n::t("editor.quote_seed"),
            "codeBlock" => "code".to_string(),
            "bulletList" | "numberList" | "todo" => {
                crate::i18n::t("editor.list_seed")
            }
            "heading1" => crate::i18n::t("slash.heading1"),
            "heading2" => crate::i18n::t("slash.heading2"),
            "heading3" => crate::i18n::t("slash.heading3"),
            "formula" | "mathBlock" => "x".to_string(),
            "imageTextRow" => {
                let key = moment_core::slash_source_spec(act)
                    .map(|sp| sp.seed_key)
                    .unwrap_or("");
                crate::i18n::t(key)
            }
            _ => String::new(),
        };
        // 空段行首首插（fix/web-slash-head-mix）：胶囊型
        // 不落块级骨架占整行，与段内插入同产原子——插入
        // 即开子编辑面板改种子，提交光标落原子后同行续
        // 打/再斜杠混排。comp_tail 已在外层门挡下（组字
        // 尾保正文骨架口径不变）。
        if plain.trim().is_empty() && EMPTY_HEAD_ATOM_ACTS.contains(&act) {
            let atom_id = gen_id();
            let atom = make_atom_node(act, &seed, atom_id.clone());
            let caret = seed.encode_utf16().count();
            let children = vec![atom];
            let html = inlines_to_editor_html_painted(&children);
            node_at_mut(&mut d, loc).children = Some(children);
            if md_edit.read().as_deref() == Some(bid) {
                md_edit.set(None);
            }
            doc.set(d);
            dom_set.set(Some((bid.to_string(), html, caret)));
            diag::log(
                "EDIT",
                &format!("slash head atom insert {act} {bid} form=atom panel=open"),
            );
            return Some(ConvertOutcome::AtomPanel(
                bid.to_string(),
                atom_id,
            ));
        }
        if let Some((children, caret)) =
            insert_inline_atom(&inlines, act, tok_pos, &seed, gen_id())
        {
            let html = inlines_to_editor_html_painted(&children);
            let atoms = children
                .iter()
                .filter(|n| n.node_type.is_some())
                .count();
            node_at_mut(&mut d, loc).children = Some(children);
            if md_edit.read().as_deref() == Some(bid) {
                md_edit.set(None);
            }
            doc.set(d);
            dom_set.set(Some((bid.to_string(), html, caret)));
            diag::log(
                "EDIT",
                &format!("inline atom insert {act} {bid} caret={caret} atoms={atoms}"),
            );
            return None;
        }
        // 表格源码段内插 B：表格维持块级不被 B 吞，B 原子
        // 落表格后一段段首（无后段则新建），表格源码逐字
        // 保真、后文不串。落点光标在 B 原子后。
        if matches!(loc, Loc::Top(_))
            && matches!(
                crate::blocks::md_classify(&plain),
                Some(crate::blocks::MdKind::Table { .. })
            )
        {
            let Loc::Top(i) = loc else { unreachable!() };
            // 表格源码以剥令牌后 html 为准写回（table×B
            // 斜杠残留根治）：模型里是打字同步的含令牌
            // 源码，不写回则 / 留在表头单元格。
            d[i].children = Some(inlines.clone());
            let atom = make_atom_node(act, &seed, gen_id());
            let caret = atom.plain_text().encode_utf16().count();
            let next_is_para = d
                .get(i + 1)
                .is_some_and(|n| n.block_type() == Some("paragraph"));
            let target_id = if next_is_para {
                let t = &mut d[i + 1];
                let mut kids = vec![atom];
                kids.extend(t.children.clone().unwrap_or_default());
                t.children = Some(kids.clone());
                let tid = t.id.clone().unwrap_or_default();
                let html = inlines_to_editor_html_painted(&kids);
                dom_set.set(Some((tid.clone(), html, caret)));
                tid
            } else {
                let mut para = new_block("paragraph");
                para.children = Some(vec![atom]);
                let tid = para.id.clone().unwrap_or_default();
                d.insert(i + 1, para);
                focus_req.set(Some((tid.clone(), caret)));
                tid
            };
            if md_edit.read().as_deref() == Some(bid) {
                md_edit.set(None);
            }
            doc.set(d);
            diag::log(
                "EDIT",
                &format!("atom after table {act} {bid} -> {target_id}"),
            );
            return None;
        }
        // 媒体空段/源码段：既有占位块本体（S4）。
        if act == "image" || act == "gallery" {
            op_insert_media_placeholder(doc, bid, act == "gallery", focus_req);
            return None;
        }
    }

    // 表格段中插入拆段保文本（2026-12-12 裁定：table 块
    // 级）：段内有他文时在令牌位拆 head/table/tail 三段，
    // 前后文各自成段保真、表格落 MD 源码段进编辑态；
    // 空段走下方双态本体。head 空则表格承 bid、tail 空
    // 补空段承接完成点按。
    if act == "table" && host_para && !plain.trim().is_empty() && !comp_tail {
        if let Loc::Top(i) = loc {
            let already_table = matches!(
                crate::blocks::md_classify(&plain),
                Some(crate::blocks::MdKind::Table { .. })
            );
            if !already_table {
                let (head, tail) = split_inlines_at(&inlines, tok_pos);
                let head_empty = head
                    .iter()
                    .all(|n| n.plain_text().trim().is_empty());
                let (src, off) = md_source_for(act, "", 0);
                let mut table_para = new_block("paragraph");
                table_para.children = Some(vec![text_node(&src)]);
                let table_id = if head_empty {
                    table_para.id = Some(bid.to_string());
                    bid.to_string()
                } else {
                    table_para.id.clone().unwrap_or_default()
                };
                let mut tail_para = new_block("paragraph");
                if !tail.is_empty() {
                    tail_para.children = Some(tail);
                }
                let mut replacement: Vec<Node> = Vec::new();
                if !head_empty {
                    let mut head_para = d[i].clone();
                    head_para.children = Some(head);
                    replacement.push(head_para);
                }
                replacement.push(table_para);
                replacement.push(tail_para);
                d.splice(i..=i, replacement);
                doc.set(d);
                md_edit.set(Some(table_id.clone()));
                diag::log(
                    "EDIT",
                    &format!("table split insert {bid} -> {table_id}"),
                );
                return Some(ConvertOutcome::Md(table_id, src, off));
            }
        }
    }

    // 分隔线无内容项（斜杠混合批）：选即渲染——落源码
    // 形态但不进编辑态（渲染态 hr），尾随空段承接光标；
    // 双态数据形态不变（仍 paragraph 承载 ---）。
    if act == "divider" {
        // forge 守卫同 op_md_apply：含原子段禁压平
        // （原子路漏网如 comp_tail 时否决记 Diag）。
        if inlines_have_atom(&inlines) {
            diag::log(
                "EDIT",
                &format!("divider forge veto atom segment {bid} src=editor-ops"),
            );
            return None;
        }
        let (src, _) = md_source_for(act, "", 0);
        apply_source_to_loc(&mut d, loc, &src);
        let idx = d.iter().position(|n| n.id.as_deref() == Some(bid));
        if let Some(i) = idx {
            let focus_id = if next_is_empty_para(&d, i) {
                d[i + 1].id.clone().unwrap_or_default()
            } else {
                let para = new_block("paragraph");
                let pid = para.id.clone().unwrap_or_default();
                d.insert(i + 1, para);
                pid
            };
            if md_edit.read().as_deref() == Some(bid) {
                md_edit.set(None);
            }
            doc.set(d);
            focus_req.set(Some((focus_id, 0)));
            diag::log("EDIT", &format!("divider immediate render {bid}"));
            return None;
        }
        return None;
    }

    // 列表项 × 列表命令整表换型早路（F-04）：须在
    // MD 双态分流之前——双态路会把该项 lift 拆表成
    // 单项 MD 源码段，与 iOS 整表换型分叉。落点回
    // 触发项令牌起点（D-11；iOS 同位），不进源码
    // 编辑态（md_edit 若悬指本项一并清）。
    if let Some(items) = convert_list_whole(&mut d, loc, act, inlines.clone()) {
        if md_edit.read().as_deref() == Some(bid) {
            md_edit.set(None);
        }
        doc.set(d);
        focus_req.set(Some((bid.to_string(), tok_pos)));
        diag::log(
            "EDIT",
            &format!("list convert whole {act} {bid} items={items}"),
        );
        return None;
    }

    // MD 双态分流之前——双态路会把该项 lift 拆表成
    // 单项 MD 源码段，与 iOS 整表换型分叉。落点回
    // 触发项令牌起点（D-11；iOS 同位），不进源码
    // 编辑态（md_edit 若悬指本项一并清）。
    if let Some(items) = convert_list_whole(&mut d, loc, act, inlines.clone()) {
        if md_edit.read().as_deref() == Some(bid) {
            md_edit.set(None);
        }
        doc.set(d);
        focus_req.set(Some((bid.to_string(), tok_pos)));
        diag::log(
            "EDIT",
            &format!("list convert whole {act} {bid} items={items}"),
        );
        return None;
    }

    // 行内原子分流（引用+callout+二期短代码）：宿主为普通段落
    // 或列表项且段内已有他文 → 令牌位插入原子混排，
    // 不进 MD 双态、不改宿主类型。活 DOM 非受控，按
    // dom_set 回写涂装 HTML（含原子占位面）并落光标于
    // 原子后；回收走既有 editor_html_to_inlines 不透明
    // 原子还原，保存往返保真（任务 32 机制）。
    if matches!(act, "quote" | "callout" | "codeBlock") && !comp_tail {
        let host_ok = match loc {
            Loc::Top(i) => d[i].block_type() == Some("paragraph"),
            Loc::Item(..) => true,
        };
        if host_ok {
            // 短代码种子与块级围栏种子同字面 code（单行、
            // 种子无语言，语言经子编辑 chip/围栏收）。
            let seed = match act {
                "callout" => crate::i18n::t("editor.callout_seed"),
                "codeBlock" => "code".to_string(),
                _ => crate::i18n::t("editor.quote_seed"),
            };
            if let Some((children, caret)) =
                insert_inline_atom(&inlines, act, tok_pos, &seed, gen_id())
            {
                let html = inlines_to_editor_html_painted(&children);
                node_at_mut(&mut d, loc).children = Some(children);
                if md_edit.read().as_deref() == Some(bid) {
                    md_edit.set(None);
                }
                doc.set(d);
                dom_set.set(Some((bid.to_string(), html, caret)));
                diag::log(
                    "EDIT",
                    &format!("inline atom insert {act} {bid} caret={caret}"),
                );
                return None;
            }
        }
    }

    // MD 双态分流（甲线 §2.5）：MD 语法项改落源码形态
    // + 编辑态，不再走下方真型转换。返回值 Some 即本
    // 次为 MD 应用（调用方据此武装挂载落焦）。
    if MD_BISTATE_ACTS.contains(&act) {
        return op_md_apply(doc, loc, bid, act, &inlines, tok_pos, md_edit)
            .map(|(src, off)| ConvertOutcome::Md(bid.to_string(), src, off));
    }

    // 行内公式套用（双态套用批 §2.8②）：段落宿主在令
    // 牌位插 $$ 空骨架、块落源码形态 + 编辑态，落点
    // 在两 $ 之间（无选区套用形态）。非段落宿主不承
    // 接、记行无操作（代码块内 $ 是字面文本）。
    if act == "formula" {
        // forge 守卫同 op_md_apply：含原子段禁压平拼
        // $$ 骨架（原子路漏网时否决记 Diag）。
        if inlines_have_atom(&inlines) {
            diag::log(
                "EDIT",
                &format!("formula forge veto atom segment {bid} src=editor-ops"),
            );
            return None;
        }
        if let Loc::Top(i) = loc {
            if d[i].block_type() == Some("paragraph") {
                let text: String = inlines.iter().map(|n| n.plain_text()).collect();
                let pos = tok_pos.min(text.encode_utf16().count());
                let bpos = split_at_utf16(&text, pos);
                let src = format!("{}$${}", &text[..bpos], &text[bpos..]);
                let n = node_at_mut(&mut d, loc);
                n.node_type = Some("paragraph".to_string());
                clear_type_fields(n);
                n.children = Some(vec![text_node(&src)]);
                doc.set(d);
                md_edit.set(Some(bid.to_string()));
                diag::log("EDIT", &format!("md formula insert {bid}"));
                return Some(ConvertOutcome::Md(bid.to_string(), src, pos + 1));
            }
        }
        diag::log("EDIT", &format!("md formula skipped: host not paragraph {bid} src=editor-ops"));
        return None;
    }

    // 脱骨架（双态套用批 §2.8③）：act=paragraph 且宿
    // 主段落带 MD 骨架（strip 后文本变化）或正在源码
    // 编辑态——剥骨架留正文逐字、退出编辑态，是编辑
    // 态内再套用的「普通文本」出口。普通段落（无骨
    // 架、不在编辑态）不接管，走下方既有路（落点
    // (bid, 0) 口径不变）。
    if act == "paragraph" {
        if let Loc::Top(i) = loc {
            if d[i].block_type() == Some("paragraph") {
                let text: String = inlines.iter().map(|n| n.plain_text()).collect();
                let stripped = strip_md_prefixes(&text);
                let editing_this = md_edit.read().as_deref() == Some(bid);
                if (stripped != text || editing_this)
                    && !crate::blocks::has_inline_atom(&d[i])
                {
                    let off = stripped.encode_utf16().count();
                    let n = node_at_mut(&mut d, loc);
                    n.children = Some(vec![text_node(&stripped)]);
                    doc.set(d);
                    if editing_this {
                        md_edit.set(None);
                    }
                    diag::log("EDIT", &format!("md strip to plain {bid}"));
                    return Some(ConvertOutcome::Md(bid.to_string(), stripped, off));
                }
            }
        }
    }

    // 编辑态宿主被非双态项转换（分割线/卡片等，含下
    // 方 Item lift 路）：块离开源码形态，编辑态随之
    // 作废，防 MdEdit 悬指已转换块。双态/公式/脱骨
    // 架三路已在上方返回、不经此点。
    if md_edit.read().as_deref() == Some(bid) {
        md_edit.set(None);
        diag::log("EDIT", &format!("md edit cleared by convert {act} {bid}"));
    }

    // 列表项：非 MD 转换把该项提出列表（MD 项已在上方
    // 分流；列表命令已由整表换型早路接走、不入此臂）
    if let Loc::Item(li, ii) = loc {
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
        // 真型 divider 插入路已退役（2026-12-06）：divider
        // 入 MD_BISTATE_ACTS，上方分流应已返回。漏网兜底
        // 走双态源码形态，避免再产真型 divider 块。
        if act == "divider" {
            return op_md_apply(doc, loc, bid, act, &inlines, tok_pos, md_edit)
                .map(|(src, off)| ConvertOutcome::Md(bid.to_string(), src, off));
        }
        {
            converted.children = Some(inlines);
            apply_type(&mut converted, act);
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

    // 真型 divider 插入路已退役（2026-12-06）：divider 入
    // MD_BISTATE_ACTS，上方分流应已返回。漏网兜底走双态。
    if act == "divider" {
        return op_md_apply(doc, loc, bid, act, &inlines, tok_pos, md_edit)
            .map(|(src, off)| ConvertOutcome::Md(bid.to_string(), src, off));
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
    manifest: Signal<String>,
    mut media_req: Signal<Option<MediaReq>>,
    persist: &PersistHandle,
) {
    // 前置弃置链记行（feat_web_diag_decision_coverage）：
    // 此前任一前置缺失都静默返回、选图无反应无从查起；
    // req 缺失是空闲常态（log_once），环境面缺失是真故障。
    let Some(req) = media_req.read().clone() else {
        diag::log_once("media-no-req", "EDIT", "media files dropped: no pending request src=editor-ops");
        return;
    };
    media_req.set(None);
    let Some(window) = web_sys::window() else {
        diag::log_warn("EDIT", "media files dropped: no window src=editor-ops");
        return;
    };
    let Some(document) = window.document() else {
        diag::log_warn("EDIT", "media files dropped: no document src=editor-ops");
        return;
    };
    let Some(input) = document
        .get_element_by_id("file-media")
        .and_then(|e| e.dyn_into::<web_sys::HtmlInputElement>().ok())
    else {
        diag::log_warn("EDIT", "media files dropped: #file-media input missing src=editor-ops");
        return;
    };
    let Some(file_list) = input.files() else {
        diag::log_warn("EDIT", "media files dropped: input has no file list src=editor-ops");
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
    let mut fids: Vec<String> = Vec::new();
    let mut rejected_non_image = false;
    let mut rejected_storage_full = false;
    for file in &files {
        let name = file.name();
        let mime = file.type_();
        // 失败经失败 toast 提示（failtoast，审计 E-3）：
        // 本路径三路（换图/画廊/斜杠媒体）产物均为图片块，
        // 非图片文件整批只提示一次（原版卡片路径以首个文件
        // 判定、画廊逐个过滤后无有效图时提示，合并为此口径）。
        if !mime.starts_with("image/") {
            rejected_non_image = true;
            continue;
        }
        // 入店漏斗收 File 本体（任务36 真流式）：指纹
        // 流式增量、Blob 直落 IDB，整图不整读；流读
        // 失败沿 read_failed 支。
        let fid = match crate::attach::store_attachment(
            manifest,
            &name,
            &mime,
            file,
            gen_id(),
        )
        .await
        {
            Ok(stored) => stored.fid().to_string(),
            Err(crate::attach::StoreErr::StorageFull) => {
                rejected_storage_full = true;
                continue;
            }
            Err(crate::attach::StoreErr::Read(e)) => {
                crate::failtoast::notice_warn(&crate::i18n::t("attach.read_failed"), None);
                diag::log("EDIT", &format!("media read err: {name} {e:?}"));
                continue;
            }
            Err(crate::attach::StoreErr::Put(e)) => {
                crate::failtoast::notice_warn(
                    &crate::i18n::t("attach.card_save_failed"),
                    Some(&format!("{e:?}")),
                );
                diag::log("EDIT", &format!("media put err: {e:?}"));
                continue;
            }
        };
        // 选图预登记尺寸（fix_card_edit_image_transi-
        // tions，与原生写入侧预热同义）：File 头部切
        // 片解析自然尺寸回填预留缓存（任务36 只读头
        // 部、不整读）——呈现面呈新 fid 时（加图首帧
        // / 画廊换图后瓦随项重挂）即有预留几何，不落
        // 「加载中」文字占位、高度不跳。解析失败（异
        // 常字节）不登记、呈现面回退现行行为。
        if let Some((w, h)) = crate::blobio::image_size_blob(file).await {
            crate::imgsize::record_fid_size(&fid, w, h);
            crate::imgsize::note_parsed(&fid, w, h);
        } else {
            crate::imgsize::note_parse_failed(&fid);
        }
        fids.push(fid);
    }
    if rejected_non_image {
        crate::failtoast::notice_warn(&crate::i18n::t("attach.image_only"), None);
    }
    if rejected_storage_full {
        crate::failtoast::notice_warn(&crate::i18n::t("attach.storage_full"), None);
    }
    if fids.is_empty() {
        diag::log("EDIT", "media files dropped: none usable (rejected or failed) src=editor-ops");
        return;
    }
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
                    &format!("set image discarded: block {bid} gone ({} files orphaned) src=editor-ops", fids.len()),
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
                                        "gallery pick slot {i} out of range (len {}) for {bid} src=editor-ops",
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
                        &format!("gallery pick discarded: block {bid} has no items form src=editor-ops"),
                    );
                }
                diag::log("EDIT", &format!("gallery pick {bid} index={index:?}"));
            } else {
                diag::log_warn(
                    "EDIT",
                    &format!("gallery pick discarded: block {bid} gone ({} files orphaned) src=editor-ops", fids.len()),
                );
            }
        }
    }
    doc.set(d.clone());
    persist.call(d, title.read().clone(), data);
}

/// 待发输入保险丝的 localStorage 键（与桥侧
/// stashPendingInput 同名同格式：{bid: {h, t}}，h 为
/// innerHTML（MD 源码块为 MD_SRC_SYNC_PREFIX + 源码
/// 纯文本），t 为暂存时刻 ISO 串；旧格式 {bid: 字符串}
/// 存量条目按无戳尾巴兼容应用）。
const PENDING_INPUT_KEY: &str = "moment_pending_input_v1";

/// 保险丝条目分区（纯逻辑，单测锁行为）：属于本篇
/// 的条目按暂存戳与本篇落盘 updated_at 对账——戳
/// 不晚于 updated_at 说明该尾巴已被一笔更新的落盘
/// 覆盖（flush 后保留保险丝、落盘在途崩溃靠它恢复，
/// 落盘已成则条目陈旧），只摘除不应用，防删字复活；
/// 戳晚于 updated_at 才是未落盘尾巴，应用之。无戳
/// 旧格式条目恒应用（存量兼容）。他篇条目原样保留
/// 等其本篇对账。ISO 串同为 toISOString 形态，字典
/// 序即时序。返回 (应用 map, 保留 map)。
fn partition_pending_input(
    map: Map<String, Value>,
    ids: &std::collections::HashSet<String>,
    updated_at: &str,
) -> (Map<String, Value>, Map<String, Value>) {
    let mut apply = Map::new();
    let mut rest = Map::new();
    for (bid, entry) in map {
        if !ids.contains(&bid) {
            rest.insert(bid, entry);
            continue;
        }
        match &entry {
            Value::String(_) => {
                apply.insert(bid, entry);
            }
            Value::Object(o) => {
                let fresh = o
                    .get("t")
                    .and_then(|t| t.as_str())
                    .is_some_and(|t| t > updated_at);
                if fresh {
                    if let Some(h) = o.get("h") {
                        apply.insert(bid, h.clone());
                    }
                }
                // 陈旧条目：不应用、不保留（本篇对账已毕）
            }
            _ => {}
        }
    }
    (apply, rest)
}

/// 待发输入尾巴恢复（批 4 链尾产品红根治 + 体检线7
/// 裁定5）：桥侧逐键把脏块同步存入 localStorage
/// 保险丝（连打防抖未发火、flush 后落盘在途、整页
/// 卸载/切后台/渲染进程崩溃三面共用），本函数把
/// 属于 doc 且暂存戳晚于本篇落盘 updated_at 的
/// 条目经 apply_sync_map 落回模型，陈旧条目只摘除
/// 不应用，未命中的（他篇尾巴）原样写回等其本篇
/// 恢复；返回实际应用的条数。调用点：启动逐篇
/// （main.rs，赶在列表/深链打开前回写落盘）与打开
/// 备忘的 doc 初始化（应用内卸载场景兜底）。
pub(crate) fn recover_pending_input(doc: &mut Vec<Node>, updated_at: &str) -> usize {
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
    let (apply, rest) = partition_pending_input(map, &ids, updated_at);
    if rest.is_empty() {
        let _ = st.remove_item(PENDING_INPUT_KEY);
    } else {
        let _ = st.set_item(PENDING_INPUT_KEY, &Value::Object(rest).to_string());
    }
    if apply.is_empty() {
        return 0;
    }
    let n = apply.len();
    apply_sync_map(doc, &Value::Object(apply).to_string());
    diag::log(
        "EDIT",
        &format!("pending input tail applied x{n} (stash newer than persisted)"),
    );
    n
}

#[cfg(test)]
mod caret_len_tests {
    use super::caret_utf16_len;

    /// 落点长 UTF-16 真值（线 X 项3）：星平面/ZWJ
    /// 文本下与标量计数分叉，负对照标量值必红。
    #[test]
    fn caret_len_utf16_truth() {
        assert_eq!(caret_utf16_len("😀题"), 3);
        assert_ne!(caret_utf16_len("😀题"), "😀题".chars().count());
        assert_eq!(caret_utf16_len("👨‍👩‍👧题"), 9);
        assert_eq!(caret_utf16_len("标题"), 2);
        assert_eq!(caret_utf16_len(""), 0);
    }
}

#[cfg(test)]
mod pending_input_tests {
    use super::partition_pending_input;
    use serde_json::{json, Map, Value};
    use std::collections::HashSet;

    fn ids(list: &[&str]) -> HashSet<String> {
        list.iter().map(|s| s.to_string()).collect()
    }
    fn map_of(v: Value) -> Map<String, Value> {
        v.as_object().unwrap().clone()
    }

    #[test]
    fn fresh_tail_applies_stale_dropped_other_memo_kept() {
        // 落盘在途崩溃：暂存戳晚于落盘 updated_at → 应用
        let (apply, rest) = partition_pending_input(
            map_of(json!({
                "a": {"h": "新尾巴", "t": "2026-12-11T05:00:01.000Z"},
                "b": {"h": "已删字", "t": "2026-12-11T04:59:59.000Z"},
                "c": {"h": "他篇尾巴", "t": "2026-12-11T04:59:59.000Z"},
                "d": "旧格式无戳"
            })),
            &ids(&["a", "b", "d"]),
            "2026-12-11T05:00:00.000Z",
        );
        assert_eq!(apply.get("a"), Some(&json!("新尾巴")));
        // 负对照：更新落盘已覆盖的陈旧条目不应用不保留，
        // 删字不得复活
        assert!(!apply.contains_key("b"));
        assert!(!rest.contains_key("b"));
        // 他篇条目原样保留等其本篇对账（戳旧也不在此判）
        assert_eq!(rest.get("c").and_then(|e| e.get("h")), Some(&json!("他篇尾巴")));
        // 旧格式无戳条目兼容应用
        assert_eq!(apply.get("d"), Some(&json!("旧格式无戳")));
    }

    #[test]
    fn equal_stamp_is_stale() {
        // flush 落盘笔的 updated_at 与暂存同毫秒：落盘已成
        // 的证据成立，按陈旧摘除（在途未成时盘上 updated_at
        // 恒为更早值，不受此判影响）
        let (apply, rest) = partition_pending_input(
            map_of(json!({"a": {"h": "x", "t": "2026-12-11T05:00:00.000Z"}})),
            &ids(&["a"]),
            "2026-12-11T05:00:00.000Z",
        );
        assert!(apply.is_empty() && rest.is_empty());
    }
}

/// 添加附件：读 #file-attach 选中的文件 → 写 IDB 附件库 →
/// 更新 manifest → 文档末尾插入图片/附件块并落库。
pub(super) async fn attach_file(
    mut doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    manifest: Signal<String>,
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
    manifest: Signal<String>,
    persist: &PersistHandle,
) {
    let name = file.name();
    let mime = file.type_();
    // 失败经失败 toast 提示（failtoast，审计 E-3）：
    // 读/写任一失败都不插块（原版为插入后回滚移除，用户
    // 可见终态一致——无块 + 一条 warn）。
    // 入店漏斗收 File 本体（任务36 真流式）：内容去
    // 重（同字节同名同型复用既有 fid 跳过入店、块照
    // 插）+ manifest 登记 {name, type, hash, size}
    // 单点；指纹流式、Blob 直落，整文件不整读。
    let fid = match crate::attach::store_attachment(
        manifest,
        &name,
        &mime,
        file,
        gen_id(),
    )
    .await
    {
        Ok(stored) => stored.fid().to_string(),
        Err(crate::attach::StoreErr::StorageFull) => {
            crate::failtoast::notice_warn(&crate::i18n::t("attach.storage_full"), None);
            return;
        }
        Err(crate::attach::StoreErr::Read(e)) => {
            crate::failtoast::notice_warn(&crate::i18n::t("attach.save_failed"), None);
            diag::log("EDIT", &format!("attach read err: {name} {e:?}"));
            return;
        }
        Err(crate::attach::StoreErr::Put(e)) => {
            crate::failtoast::notice_warn(
                &crate::i18n::t("attach.save_failed"),
                Some(&format!("{e:?}")),
            );
            diag::log("EDIT", &format!("attach put err: {e:?}"));
            return;
        }
    };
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
    diag::log("EDIT", &format!("attach {fid} {name} {mime} {}B", file.size() as u64));
}

/// 在文档中翻转 MD 段落块的第 ordinal 个任务勾选；
/// 成功返回 true（已写回 doc）。保持预览态（不置 md_edit）。
/// 纯文本翻转走 core 单源 `md_toggle_task`（A5 下沉，
/// 本地扫描副本已删）；Diag done 取翻转项本身勾选态
/// （旧口径为全文任一 `[x]` 在场，多任务时误报）。
pub(super) fn op_md_toggle_task(
    doc: &mut Signal<Vec<Node>>,
    bid: &str,
    ordinal: usize,
) -> bool {
    let mut d = doc.read().clone();
    let Some(loc) = find_loc(&d, bid) else {
        diag::log("EDIT", &format!("md task toggle miss block {bid} src=editor-ops"));
        return false;
    };
    let plain = node_at(&d, loc).plain_text();
    let Some(out) = moment_core::md_toggle_task(&plain, ordinal) else {
        diag::log(
            "EDIT",
            &format!("md task toggle {bid} ord={ordinal} miss src=editor-ops"),
        );
        return false;
    };
    let done = out.done;
    let n = node_at_mut(&mut d, loc);
    n.children = Some(vec![text_node(&out.text)]);
    doc.set(d);
    diag::log(
        "EDIT",
        &format!(
            "md task toggle {bid} ord={ordinal} done={}",
            if done { 1 } else { 0 }
        ),
    );
    true
}


#[cfg(test)]
mod md_bistate_tests {
    use super::*;

    /// 标题：包 # 前缀、多行折行为单行、落点 = 前缀 +
    /// 令牌位（折行保长）。
    #[test]
    fn md_source_heading_wraps_and_maps_caret() {
        let (src, off) = md_source_for("heading2", "标题文字", 2);
        assert_eq!(src, "## 标题文字");
        assert_eq!(off, 3 + 2);
        let (src2, _) = md_source_for("heading1", "甲\n乙", 0);
        assert_eq!(src2, "# 甲 乙", "多行正文折行为单行（Heading 分类限单行）");
    }

    #[test]
    fn md_source_quote_rich_highlight() {
        let text = "想起上周看的书里那句话：==所谓的边界，只是我们还没习惯的过渡带==";
        let (src, _) = md_source_for("quote", text, text.encode_utf16().count());
        assert!(src.starts_with("> "), "got {src:?}");
        assert!(!src.contains('#'), "{src:?}");
        assert!(src.contains("所谓的边界"), "{src:?}");
    }

    #[test]
    fn md_source_quote_from_heading() {
        let (src, _) = md_source_for("quote", "# 双态标题行", 7);
        assert_eq!(src, "> 双态标题行");
    }

    /// 引用/待办：逐行包前缀，落点按行换算（含令牌在
    /// 第二行时 +该行前缀）。
    #[test]
    fn md_source_quote_todo_per_line() {
        let (src, off) = md_source_for("quote", "甲\n乙", 2);
        assert_eq!(src, "> 甲\n> 乙");
        assert_eq!(off, "> 甲\n".encode_utf16().count() + "> ".len());
        let (src, _) = md_source_for("todo", "买菜", 0);
        assert_eq!(src, "- [ ] 买菜");
    }

    /// 列表：逐行成项、序号自增、空正文占位沿现行
    /// 口径（列表项）。
    #[test]
    fn md_source_lists() {
        let (src, _) = md_source_for("bulletList", "甲\n乙", 0);
        assert_eq!(src, "- 甲\n- 乙");
        let (src, _) = md_source_for("numberList", "甲\n乙", 0);
        assert_eq!(src, "1. 甲\n2. 乙");
        let (src, off) = md_source_for("bulletList", "", 0);
        assert_eq!(src, "- 列表项");
        assert_eq!(off, 2, "空占位落点在骨架后");
        let (src, _) = md_source_for("numberList", "", 0);
        assert_eq!(src, "1. 列表项");
    }

    /// 表格（2026-12-09 补项）：空正文双列种子骨架
    /// 落点在首列种子起点；有正文首行表头；源已是
    /// 表格重套幂等（负对照不叠骨架）。
    #[test]
    fn md_source_table_skeleton() {
        let (src, off) = md_source_for("table", "", 0);
        assert_eq!(src, "| **列一** | **列二** |\n| --- | --- |\n|  |  |");
        assert_eq!(off, 4);
        assert!(matches!(
            crate::blocks::md_classify(&src),
            Some(crate::blocks::MdKind::Table { .. })
        ));
        let (src, _) = md_source_for("table", "项目\n车票", 0);
        assert_eq!(src, "| **项目** | **列二** |\n| --- | --- |\n| 车票 |  |");
        let (again, _) = md_source_for("table", &src, 0);
        assert_eq!(again, src);
    }

    /// 代码：围栏包裹、落点在围栏内（+4）；空正文落
    /// 围栏内空行。
    #[test]
    fn md_source_code_fence() {
        let (src, off) = md_source_for("codeBlock", "let a = 1;", 0);
        assert_eq!(src, "```\nlet a = 1;\n```");
        assert_eq!(off, 4);
        let (src, off) = md_source_for("codeBlock", "", 0);
        assert_eq!(src, "```\n\n```");
        assert_eq!(off, 4);
        // 源围栏语言重套保真（I2 forge）：lang 随开行。
        let (src, off) =
            md_source_for("codeBlock", "```rust\nlet a = 1;\n```", 0);
        assert_eq!(src, "```rust\nlet a = 1;\n```");
        assert_eq!(off, 8);
    }

    /// Callout：首行 [!NOTE] + 余行引用前缀；空正文
    /// 占位沿现行口径。
    #[test]
    fn md_source_callout() {
        let (src, _) = md_source_for("callout", "注意\n第二行", 0);
        assert_eq!(src, "> [!NOTE] 注意\n> 第二行");
        let (src, _) = md_source_for("callout", "", 0);
        assert_eq!(src, "> [!NOTE] 提示内容");
    }

    /// 防骨架叠加：已有 MD 骨架的正文先剥后包（换型
    /// 不叠）；产出源码须能被 md_classify 正确分类
    /// （提交后进渲染态的前提）。
    #[test]
    fn md_source_restrips_and_classifies() {
        let (src, _) = md_source_for("quote", "# 旧标题", 0);
        assert_eq!(src, "> 旧标题", "标题骨架先剥、只包引用骨架");
        for (act, text) in [
            ("heading1", "标题"),
            ("quote", "引言"),
            ("todo", "待办事项"),
            ("bulletList", "甲\n乙"),
            ("numberList", "甲"),
            ("codeBlock", "code"),
            ("callout", "提示"),
            ("divider", ""),
            ("mathBlock", "E=mc^2"),
        ] {
            let (src, _) = md_source_for(act, text, 0);
            assert!(
                crate::blocks::md_classify(&src).is_some(),
                "{act} 源码应可分类: {src:?}"
            );
        }
    }

    /// MD 项集与斜杠表的 MD 语法面一致（卡片/媒体/
    /// 行内不在集内）。formula 是行内套用（包裹选区
    /// 入宿段源码）、不入段级双态集（双态套用批登记）。
    #[test]
    fn md_bistate_acts_membership() {
        for act in [
            "heading1", "quote", "todo", "bulletList", "codeBlock", "callout",
            "divider", "mathBlock",
        ] {
            assert!(MD_BISTATE_ACTS.contains(&act), "{act} 应在双态集");
        }
        for act in ["imgTextCard", "musicCard", "image", "gallery", "bold", "link", "paragraph", "formula"] {
            assert!(!MD_BISTATE_ACTS.contains(&act), "{act} 不应在双态集");
        }
    }

    /// 往返保真（双态套用批 §2.8）：同项重套幂等——
    /// 对每类 act 的规范源码再套同 act，产出逐字不变
    /// （strip-then-wrap 构造恒等）；待办已勾态在重套
    /// 中保留（旧实现双叠标记且勾选被覆写为未勾）。
    #[test]
    fn md_source_reapply_idempotent() {
        for (act, src) in [
            ("heading2", "## 标题"),
            ("quote", "> 甲\n> 乙"),
            ("todo", "- [ ] 买菜"),
            ("todo", "- [x] 买菜"),
            ("todo", "- [x] 甲\n- [ ] 乙"),
            ("bulletList", "- 甲\n- 乙"),
            ("numberList", "1. 甲\n2. 乙"),
            ("codeBlock", "```\ncode\n```"),
            ("callout", "> [!NOTE] 注意\n> 第二行"),
            ("callout", "> [!WARNING] 小心\n> 正文"),
            ("callout", "> [!TIP]-\n> 折叠内容"),
            ("divider", "---"),
            ("mathBlock", "$$\nE=mc^2\n$$"),
        ] {
            let (out, _) = md_source_for(act, src, 0);
            assert_eq!(out, src, "{act} 同项重套应逐字不变");
        }
        // [] 旧形归一为 [ ]（不双叠、不丢项）
        let (out, _) = md_source_for("todo", "- [] 买菜", 0);
        assert_eq!(out, "- [ ] 买菜");
    }

    /// 换项脱标记：待办换其他 act 时勾选标记随骨架
    /// 一并剥离，不漏进新骨架成伪文本。
    #[test]
    fn md_source_cross_act_drops_todo_marker() {
        let (out, _) = md_source_for("bulletList", "- [ ] 买菜", 0);
        assert_eq!(out, "- 买菜");
        let (out, _) = md_source_for("heading1", "- [x] 买菜", 0);
        assert_eq!(out, "# 买菜");
        let (out, _) = md_source_for("quote", "- [x] 甲\n- [ ] 乙", 0);
        assert_eq!(out, "> 甲\n> 乙");
        // 普通文本以 [ ] 起首（非列表源）不被误剥
        let (out, _) = md_source_for("heading1", "[ ] 买菜", 0);
        assert_eq!(out, "# [ ] 买菜");
    }

    /// UTF-16 偏移 → 字节下标（套用选区端点换算）：
    /// ASCII 与 CJK 边界、越界钳尾。
    #[test]
    fn split_at_utf16_boundaries() {
        assert_eq!(split_at_utf16("ab", 0), 0);
        assert_eq!(split_at_utf16("ab", 2), 2);
        assert_eq!(split_at_utf16("ab", 9), 2);
        assert_eq!(split_at_utf16("ab公式", 3), "ab公".len());
        assert_eq!(split_at_utf16("ab公式", 4), "ab公式".len());
    }

    /// AL-5 杀页保险丝源码条目：同步图带前缀条目按
    /// 源码纯文本直落（字面尖括号/标记不经 HTML 重
    /// 解析腐蚀、nbsp 与尾随换行归一同 mdText 臂）；
    /// 负对照：无前缀条目仍走 innerHTML 行内重解析。
    #[test]
    fn apply_sync_map_md_source_entry() {
        let mut doc = vec![Node {
            node_type: Some("paragraph".to_string()),
            id: Some("b1".to_string()),
            children: Some(vec![text_node("# 旧标题")]),
            ..Default::default()
        }];
        let map = serde_json::json!({
            "b1": format!("{MD_SRC_SYNC_PREFIX}#\u{a0}新<b>标题</b>未提交\n")
        });
        apply_sync_map(&mut doc, &map.to_string());
        assert_eq!(doc[0].plain_text(), "# 新<b>标题</b>未提交");
        // 负对照：普通 innerHTML 条目照旧重解析成行内
        // （<b> 成加粗行内、plain_text 呈 ** 标记），与
        // 源码条目的字面直落分形可辨。
        let map = serde_json::json!({ "b1": "甲<b>乙</b>" });
        apply_sync_map(&mut doc, &map.to_string());
        assert_eq!(doc[0].plain_text(), "甲**乙**");
    }

    #[test]
    fn md_source_divider_and_math_block() {
        let (src, off) = md_source_for("divider", "任意", 0);
        assert_eq!(src, "---");
        assert_eq!(off, 3);
        assert!(matches!(
            crate::blocks::md_classify(&src),
            Some(crate::blocks::MdKind::Divider)
        ));
        let (src, off) = md_source_for("mathBlock", "", 0);
        assert_eq!(src, "$$\n\n$$");
        assert_eq!(off, 3);
        let (src, _) = md_source_for("mathBlock", "E=mc^2", 0);
        assert_eq!(src, "$$\nE=mc^2\n$$");
    }
}

#[cfg(test)]
mod list_convert_tests {
    use super::*;

    fn list(ty: &str, start: Option<u64>, items: &[(&str, &str)]) -> Vec<Node> {
        let mut n = Node {
            text: None,
            node_type: Some(ty.to_string()),
            id: Some("list1".to_string()),
            children: Some(
                items
                    .iter()
                    .map(|(id, t)| Node {
                        text: None,
                        node_type: Some("list-item".to_string()),
                        id: Some(id.to_string()),
                        children: Some(vec![text_node(t)]),
                        ..Default::default()
                    })
                    .collect(),
            ),
            ..Default::default()
        };
        if let Some(s) = start {
            set_attr(&mut n, "start", json!(s));
        }
        vec![n]
    }

    fn texts(d: &[Node]) -> Vec<String> {
        d[0].children
            .as_ref()
            .unwrap()
            .iter()
            .map(|i| i.plain_text())
            .collect()
    }

    /// F-04 整表换型：numbered(start=3) 中项转无序——
    /// 仍一顶层块、项集/序/id 全保留、start 清、触发
    /// 项回写令牌剥离后文本。负对照：不拆表（无头/尾
    /// 表）、不落 MD 源码段（无 "- 乙" 段落块）。
    #[test]
    fn numbered_to_bullet_converts_whole_table() {
        let mut d = list(
            "numbered-list",
            Some(3),
            &[("i1", "甲"), ("i2", "乙/"), ("i3", "丙")],
        );
        let n = convert_list_whole(
            &mut d,
            Loc::Item(0, 1),
            "bulletList",
            vec![text_node("乙")],
        );
        assert_eq!(n, Some(3));
        assert_eq!(d.len(), 1, "拆表即多出顶层块: {d:?}");
        assert_eq!(d[0].block_type(), Some("bulleted-list"));
        assert_eq!(d[0].id.as_deref(), Some("list1"));
        assert_eq!(texts(&d), vec!["甲", "乙", "丙"]);
        let ids: Vec<_> = d[0]
            .children
            .as_ref()
            .unwrap()
            .iter()
            .map(|i| i.id.as_deref().unwrap_or(""))
            .collect();
        assert_eq!(ids, vec!["i1", "i2", "i3"]);
        assert!(!serde_json::to_string(&d).unwrap().contains("start"));
        // 续项/回车前提：触发项仍是表内 list-item（op_split
        // 据此续同型项、空项退出），非 MD 源码段。
        assert_eq!(find_loc(&d, "i2"), Some(Loc::Item(0, 1)));
        assert_eq!(node_at(&d, Loc::Item(0, 1)).block_type(), Some("list-item"));
    }

    /// 反向 + 同型重选：bulleted 转有序自 1 起；numbered
    /// (start=5) 重选 numberList 清 start（iOS 同构，
    /// 旧起始号不复活）。缩进保真：项首空白逐字保留。
    #[test]
    fn bullet_to_number_and_same_type_clear_start() {
        let mut d = list("bulleted-list", None, &[("i1", "  甲"), ("i2", "乙")]);
        assert_eq!(
            convert_list_whole(&mut d, Loc::Item(0, 0), "numberList", vec![text_node("  甲")]),
            Some(2)
        );
        assert_eq!(d[0].block_type(), Some("numbered-list"));
        assert_eq!(list_start(&d[0]), 1);
        assert_eq!(texts(&d), vec!["  甲", "乙"], "缩进/首空白不得被换型吞掉");

        let mut d = list("numbered-list", Some(5), &[("i1", "甲"), ("i2", "乙")]);
        assert_eq!(
            convert_list_whole(&mut d, Loc::Item(0, 1), "numberList", vec![text_node("乙")]),
            Some(2)
        );
        assert_eq!(list_start(&d[0]), 1, "同型重选清 start（双端同构）");
    }

    /// 负对照：顶层段转列表不入早路（仍 MD 双态 forge）、
    /// 列表项转非列表型不入早路（仍 lift 提出）、父块
    /// 非列表不入早路——三者零改动逐字不变。
    #[test]
    fn non_list_paths_untouched() {
        let mut d = list("numbered-list", Some(3), &[("i1", "甲")]);
        let before = serde_json::to_string(&d).unwrap();
        assert_eq!(
            convert_list_whole(&mut d, Loc::Top(0), "bulletList", vec![text_node("甲")]),
            None
        );
        assert_eq!(
            convert_list_whole(&mut d, Loc::Item(0, 0), "quote", vec![text_node("甲")]),
            None
        );
        assert_eq!(serde_json::to_string(&d).unwrap(), before);

        let mut para = vec![Node {
            text: None,
            node_type: Some("paragraph".to_string()),
            id: Some("p1".to_string()),
            children: Some(vec![Node {
                text: None,
                node_type: Some("list-item".to_string()),
                id: Some("x1".to_string()),
                children: Some(vec![text_node("甲")]),
                ..Default::default()
            }]),
            ..Default::default()
        }];
        let before = serde_json::to_string(&para).unwrap();
        assert_eq!(
            convert_list_whole(&mut para, Loc::Item(0, 0), "bulletList", vec![text_node("甲")]),
            None
        );
        assert_eq!(serde_json::to_string(&para).unwrap(), before);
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

    /// SP203 种子覆盖（双态合流批承接 true_form 两测）：
    /// 空正文套 callout，种子文 == zh-CN 包值逐字。
    #[test]
    fn md_source_callout_seed() {
        let (src, _) = md_source_for("callout", "", 0);
        assert_eq!(src, "> [!NOTE] 提示内容");
    }

    /// SP203 种子覆盖：空正文套列表，种子文 == zh-CN 包值。
    #[test]
    fn md_source_list_seed() {
        let (src, _) = md_source_for("bulletList", "", 0);
        assert_eq!(src, "- 列表项");
        let (src, _) = md_source_for("numberList", "", 0);
        assert_eq!(src, "1. 列表项");
    }

    /// 行内原子插入（引用+callout+二期短代码）：段内他文在场
    /// 时令牌位落原子混排、形状沿用不透明原子（type/
    /// id/children/calloutType）、光标落原子后；负对照
    /// 空段/MD 源码段/非一期 act 全回 None 走既有路，
    /// 令牌落既有原子内部不拆原子。
    #[test]
    fn inline_atom_insert_mixed_and_guards() {
        let kids = vec![text_node("前文后文")];
        let (out, caret) =
            insert_inline_atom(&kids, "quote", 2, "引用文字", "a1".into()).unwrap();
        assert_eq!(out.len(), 3);
        assert_eq!(out[0].text.as_deref(), Some("前文"));
        assert_eq!(out[1].node_type.as_deref(), Some("quote"));
        assert_eq!(out[1].id.as_deref(), Some("a1"));
        assert_eq!(out[1].plain_text(), "引用文字");
        assert_eq!(out[1].callout_type, None);
        assert_eq!(out[2].text.as_deref(), Some("后文"));
        assert_eq!(caret, 2 + 4);
        let (out, _) =
            insert_inline_atom(&kids, "callout", 4, "提示内容", "a2".into()).unwrap();
        assert_eq!(out[1].node_type.as_deref(), Some("callout"));
        assert_eq!(out[1].callout_type.as_deref(), Some("note"));
        // 二期短代码：同位落 codeBlock 原子、无 calloutType
        // （无语言字段）、单行字面 seed、光标落原子后。
        let (out, caret) =
            insert_inline_atom(&kids, "codeBlock", 2, "code", "k1".into()).unwrap();
        assert_eq!(out[1].node_type.as_deref(), Some("codeBlock"));
        assert_eq!(out[1].id.as_deref(), Some("k1"));
        assert_eq!(out[1].plain_text(), "code");
        assert_eq!(out[1].callout_type, None);
        assert_eq!(caret, 2 + 4);
        // Rich 段混排物化（2026-12-14 改判：字面标记
        // 落原子前物化为 Node 标记，定界符不残留源码
        // 面）：tok_pos 源码坐标（含反引号）换算落标
        // 记后，caret 可见坐标供 rangePoint。
        let rich = vec![text_node("前文甲`A文`后文乙")];
        let (out, caret) =
            insert_inline_atom(&rich, "formula", 7, "x", "f1".into()).unwrap();
        assert_eq!(out[0].text.as_deref(), Some("前文甲"));
        assert_eq!(out[1].text.as_deref(), Some("A文"));
        assert_eq!(out[1].code, Some(true));
        assert_eq!(out[2].node_type.as_deref(), Some("formula"));
        assert_eq!(out[3].text.as_deref(), Some("后文乙"));
        assert_eq!(caret, 5 + 1);
        // 混排物化：加粗字面 + 行首插引用原子，加粗落
        // Node 标记不显原始骨架；多行混合段骨架行逐
        // 行升格（标题行 + 正文行行首插代码原子）。
        let (out, _) = insert_inline_atom(
            &[text_node("**粗字**尾")],
            "quote",
            0,
            "引用文字",
            "b1".into(),
        )
        .unwrap();
        assert_eq!(out[0].node_type.as_deref(), Some("quote"));
        assert_eq!(out[1].text.as_deref(), Some("粗字"));
        assert_eq!(out[1].bold, Some(true));
        assert_eq!(out[2].text.as_deref(), Some("尾"));
        let (out, _) = insert_inline_atom(
            &[text_node("# 旧题\n正文行")],
            "codeBlock",
            5,
            "code",
            "c1".into(),
        )
        .unwrap();
        assert_eq!(out[0].node_type.as_deref(), Some("heading"));
        assert_eq!(out[0].plain_text(), "旧题");
        assert_eq!(out[2].node_type.as_deref(), Some("codeBlock"));
        assert_eq!(out[3].text.as_deref(), Some("正文行"));
        // 负对照：空段（块级双态，含空段代码走围栏）恒
        // None；MD 骨架段升格混排（下）。
        assert!(insert_inline_atom(&[text_node("")], "quote", 0, "x", "a".into()).is_none());
        assert!(insert_inline_atom(&[text_node("")], "codeBlock", 0, "code", "a".into()).is_none());
        // 多行宿主段代码维持块级围栏，不落短原子（w3 锁）；
        // 同形多行引用仍走原子（分期口径只收代码）。
        assert!(insert_inline_atom(
            &[text_node("let a = 1;\nlet b = 2;")],
            "codeBlock",
            0,
            "code",
            "a".into()
        )
        .is_none());
        assert!(insert_inline_atom(
            &[text_node("甲\n乙")],
            "quote",
            0,
            "引用文字",
            "a".into()
        )
        .is_some());
        assert!(insert_inline_atom(&[text_node("  ")], "callout", 0, "x", "a".into()).is_none());
        // 首行混排：骨架段升格原子作伙伴（旧负对照改判，
        // 2026-12-12 用户真机：引用开头混不了）。令牌段首
        // 新原子居前、段尾居后，骨架内容逐字保真。
        let (out, _) =
            insert_inline_atom(&[text_node("> 旧引用")], "callout", 0, "提示内容", "a".into())
                .unwrap();
        assert_eq!(out[0].node_type.as_deref(), Some("callout"));
        assert_eq!(out[1].node_type.as_deref(), Some("quote"));
        assert_eq!(out[1].plain_text(), "旧引用");
        let (out, _) = insert_inline_atom(
            &[text_node("> 甲引用文字")],
            "heading1",
            7,
            "标题 1",
            "h".into(),
        )
        .unwrap();
        assert_eq!(out[0].node_type.as_deref(), Some("quote"));
        assert_eq!(out[0].plain_text(), "甲引用文字");
        assert_eq!(out[1].node_type.as_deref(), Some("heading"));
        // 正文首落点居前（线X项2，与物化路/iOS
        // promoteSkeletonAtom 同口径）：tok=2 恰
        // "> " 后正文首，新原子居宿主前且宿主
        // 正文逐字保；tok=3 正文内居后（负对照）。
        let (out, _) = insert_inline_atom(
            &[text_node("> 引用甲乙丙")],
            "heading1",
            2,
            "标题 1",
            "h".into(),
        )
        .unwrap();
        assert_eq!(out[0].node_type.as_deref(), Some("heading"));
        assert_eq!(out[1].node_type.as_deref(), Some("quote"));
        assert_eq!(out[1].plain_text(), "引用甲乙丙");
        let (out, _) = insert_inline_atom(
            &[text_node("> 引用甲乙丙")],
            "heading1",
            3,
            "标题 1",
            "h".into(),
        )
        .unwrap();
        assert_eq!(out[0].node_type.as_deref(), Some("quote"));
        assert_eq!(out[1].node_type.as_deref(), Some("heading"));
        // 标题/待办骨架同升格；表格骨架恒 None（拆段路）。
        let (out, _) =
            insert_inline_atom(&[text_node("# 旧题")], "quote", 4, "引用文字", "q".into())
                .unwrap();
        assert_eq!(out[0].node_type.as_deref(), Some("heading"));
        assert_eq!(out[0].attrs.level, Some(1));
        let (out, _) =
            insert_inline_atom(&[text_node("- [x] 已办")], "quote", 7, "引用文字", "q".into())
                .unwrap();
        assert_eq!(out[0].node_type.as_deref(), Some("todo"));
        assert_eq!(out[0].attrs.checked, Some(true));
        assert!(insert_inline_atom(
            &[text_node("| 甲 | 乙 |\n| --- | --- |\n| 1 | 2 |")],
            "quote",
            0,
            "引用文字",
            "q".into()
        )
        .is_none());
        // 表格/卡块恒 None（table 拆段、卡块冻结）；
        // 标题已入原子集（2026-12-12 裁定改判旧负对照）。
        assert!(insert_inline_atom(&kids, "table", 2, "x", "a".into()).is_none());
        assert!(insert_inline_atom(&kids, "imgTextCard", 2, "x", "a".into()).is_none());
        assert!(insert_inline_atom(&kids, "musicCard", 2, "x", "a".into()).is_none());
        // 扩集逐型形状：heading level/todo checked/列表单项/
        // divider·image·gallery 无文面/formula·math TeX 文。
        for (act, ty, seed) in [
            ("heading1", "heading", "标题 1"),
            ("heading3", "heading", "标题 3"),
            ("todo", "todo", "列表项"),
            ("bulletList", "bulleted-list", "列表项"),
            ("numberList", "numbered-list", "列表项"),
            ("divider", "divider", ""),
            ("formula", "formula", "x"),
            ("mathBlock", "mathBlock", "x"),
            ("image", "image", ""),
            ("gallery", "gallery", ""),
            ("imageTextRow", "imageTextRow", "图文"),
        ] {
            let (out, caret) =
                insert_inline_atom(&kids, act, 2, seed, "ax".into()).unwrap();
            assert_eq!(out.len(), 3, "{act}");
            assert_eq!(out[1].node_type.as_deref(), Some(ty), "{act}");
            assert_eq!(out[0].plain_text(), "前文", "{act} 前文保真");
            assert_eq!(out[2].plain_text(), "后文", "{act} 后文保真");
            assert_eq!(caret, 2 + seed.encode_utf16().count(), "{act}");
        }
        let (out, _) =
            insert_inline_atom(&kids, "heading2", 2, "标题 2", "h".into()).unwrap();
        assert_eq!(out[1].attrs.level, Some(2));
        let (out, _) =
            insert_inline_atom(&kids, "todo", 2, "列表项", "t".into()).unwrap();
        assert_eq!(out[1].attrs.checked, Some(false));
        let (out, _) =
            insert_inline_atom(&kids, "bulletList", 2, "列表项", "b".into()).unwrap();
        assert_eq!(
            out[1].children.as_deref().unwrap()[0].node_type.as_deref(),
            Some("list-item")
        );
        // 空段 insert_inline_atom 恒 None：空段首插由
        // op_convert 的 EMPTY_HEAD_ATOM_ACTS 分支承接
        // （胶囊型产原子）或块级骨架（续行型），不在本
        // 函数内分叉（2026-12-14 改判旧「空段块级」注）。
        for act in ATOM_ACTS {
            assert!(
                insert_inline_atom(&[text_node("")], act, 0, "x", "a".into()).is_none(),
                "{act} 空段不在 insert_inline_atom 承接"
            );
        }
        // 既有原子在场：令牌位落其内部 → 新原子插其前、
        // 旧原子整保不拆（混排段不再被 MD 分类门拦）。
        let mixed = vec![
            text_node("甲"),
            Node {
                node_type: Some("quote".into()),
                id: Some("q1".into()),
                children: Some(vec![text_node("旧引")]),
                ..Default::default()
            },
            text_node("乙"),
        ];
        let (out, caret) =
            insert_inline_atom(&mixed, "callout", 2, "提示内容", "c1".into()).unwrap();
        let types: Vec<Option<&str>> =
            out.iter().map(|n| n.node_type.as_deref()).collect();
        assert_eq!(types, [None, Some("callout"), Some("quote"), None]);
        assert_eq!(out[2].id.as_deref(), Some("q1"));
        assert_eq!(caret, 1 + 4);
    }
    /// 空段行首首插原子集（fix/web-slash-head-mix）：
    /// 胶囊五型空段产原子（形态与段内插入同源
    /// make_atom_node），续行型/表格/分隔线/媒体负对照
    /// 不入集、维持骨架/占位/即渲染。
    #[test]
    fn empty_head_atom_acts() {
        for (act, ty, seed) in [
            ("quote", "quote", "引用文字"),
            ("callout", "callout", "提示内容"),
            ("codeBlock", "codeBlock", "code"),
            ("formula", "formula", "x"),
            ("mathBlock", "mathBlock", "x"),
        ] {
            assert!(EMPTY_HEAD_ATOM_ACTS.contains(&act), "{act} 入集");
            let atom = make_atom_node(act, seed, "h1".into());
            assert_eq!(atom.node_type.as_deref(), Some(ty), "{act}");
            assert_eq!(atom.plain_text(), seed, "{act} 种子保真");
            assert!(inlines_have_atom(std::slice::from_ref(&atom)), "{act} 真原子");
        }
        for act in [
            "heading1", "heading2", "heading3", "todo", "bulletList",
            "numberList", "table", "divider", "image", "gallery",
            "imageTextRow", "imgTextCard", "musicCard",
        ] {
            assert!(!EMPTY_HEAD_ATOM_ACTS.contains(&act), "{act} 不入集");
        }
    }
    /// 三型形态（2026-12-14 裁定续作）：标题/列表/待办
    /// 空段保留块级骨架（结构/续行/勾选身份），混排出
    /// 口为骨架升格——多项列表/待办逐项单项原子全保
    /// （旧多项塞一原子余项不可见、子编辑即丢），编号
    /// 逐项 start 递增、待办逐项 checked、混排普通项
    /// 不串型；负对照单项与标题升格形态不变。
    #[test]
    fn skeleton_promote_multi_item() {
        // 多项 bullet + 第二斜杠引用：两项原子 + 引用同行
        let (out, _) = insert_inline_atom(
            &[text_node("- 甲\n- 乙")],
            "quote",
            7,
            "引用文字",
            "q".into(),
        )
        .unwrap();
        let types: Vec<Option<&str>> =
            out.iter().map(|n| n.node_type.as_deref()).collect();
        assert_eq!(
            types,
            [Some("bulleted-list"), Some("bulleted-list"), Some("quote")]
        );
        assert_eq!(out[0].plain_text(), "甲");
        assert_eq!(out[1].plain_text(), "乙");
        // 多项待办逐项保勾选，不落 bullet 串型
        let (out, _) = insert_inline_atom(
            &[text_node("- [x] 甲\n- [ ] 乙")],
            "quote",
            15,
            "引用文字",
            "q".into(),
        )
        .unwrap();
        assert_eq!(out[0].node_type.as_deref(), Some("todo"));
        assert_eq!(out[0].attrs.checked, Some(true));
        assert_eq!(out[0].plain_text(), "甲");
        assert_eq!(out[1].node_type.as_deref(), Some("todo"));
        assert_eq!(out[1].attrs.checked, Some(false));
        assert_eq!(out[1].plain_text(), "乙");
        // 编号起始 3 逐项递增 start
        let host = promote_skeleton_atoms("3. 甲\n4. 乙", "h".into()).unwrap();
        assert_eq!(host.len(), 2);
        assert_eq!(host[0].attrs.start, Some(3));
        assert_eq!(host[1].attrs.start, Some(4));
        // 物化逐行编号行 start 认字面编号（旧恒 1）
        let seg = vec![
            Node {
                node_type: Some("quote".into()),
                id: Some("q1".into()),
                children: Some(vec![text_node("引")]),
                ..Default::default()
            },
            text_node("\n2. 乙"),
        ];
        let (out, _) = materialize_mix_inlines(&seg, 0, "m").unwrap();
        let num = out
            .iter()
            .find(|n| n.node_type.as_deref() == Some("numbered-list"))
            .expect("numbered atom");
        assert_eq!(num.attrs.start, Some(2));
        // 负对照：标题骨架升格单原子 level 保真
        let host = promote_skeleton_atoms("## 旧题", "h".into()).unwrap();
        assert_eq!(host.len(), 1);
        assert_eq!(host[0].node_type.as_deref(), Some("heading"));
        assert_eq!(host[0].attrs.level, Some(2));
    }
    /// F3 物化扩大：逐行判去 plain_all 门——含原子段
    /// 骨架行升格、标记保真叠加、tok 全程累计、表格/
    /// 围栏逐行否决、codeBlock 多行原子段原子化、
    /// highlight 字面 == 双读不丢。
    #[test]
    fn mix_materialize_expand_f3() {
        let quote_atom = |id: &str, t: &str| Node {
            node_type: Some("quote".into()),
            id: Some(id.into()),
            children: Some(vec![text_node(t)]),
            ..Default::default()
        };
        // 1. 含原子段：骨架行逐行升格（旧 plain_all 门
        // 只物化标记、标题行不升格），标记行落 Node 标记。
        let seg = vec![
            quote_atom("q1", "旧引"),
            text_node("\n# 标题行\n**粗字**尾"),
        ];
        let (out, _) = materialize_mix_inlines(&seg, 0, "m").unwrap();
        let types: Vec<Option<&str>> =
            out.iter().map(|n| n.node_type.as_deref()).collect();
        assert_eq!(
            types,
            [Some("quote"), None, Some("heading"), None, None, None]
        );
        assert_eq!(out[2].plain_text(), "标题行");
        assert_eq!(out[4].text.as_deref(), Some("粗字"));
        assert_eq!(out[4].bold, Some(true));
        // 含标记节点段骨架行同样升格（标记行本身豁免
        // 升格、保标记）。
        let mut bold_node = text_node("已粗");
        bold_node.bold = Some(true);
        let seg = vec![bold_node, text_node("\n> 引文行")];
        let (out, _) = materialize_mix_inlines(&seg, 0, "m").unwrap();
        assert_eq!(out[0].bold, Some(true));
        assert_eq!(out[2].node_type.as_deref(), Some("quote"));
        assert_eq!(out[2].plain_text(), "引文行");

        // 2. 标记保真：既有 bold/underline 节点内字面
        // 标记物化继承全集叠加（旧 !plain 分支丢既有
        // 标记、plain_all 不查 underline 丢下划线）。
        let mut u_node = text_node("甲**乙**丙");
        u_node.underline = Some(true);
        let seg = vec![quote_atom("q1", "引"), u_node];
        let (out, _) = materialize_mix_inlines(&seg, 0, "m").unwrap();
        assert_eq!(out[1].text.as_deref(), Some("甲"));
        assert_eq!(out[1].underline, Some(true));
        assert_eq!(out[2].text.as_deref(), Some("乙"));
        assert_eq!(out[2].bold, Some(true));
        assert_eq!(out[2].underline, Some(true));
        assert_eq!(out[3].underline, Some(true));
        // 纯 underline 段骨架升格路不丢下划线：升格行
        // 外的 underline 文本原样保留。
        let mut u2 = text_node("下划文");
        u2.underline = Some(true);
        let seg = vec![u2, text_node("\n# 题")];
        let (out, _) = materialize_mix_inlines(&seg, 0, "m").unwrap();
        assert_eq!(out[0].underline, Some(true));
        assert_eq!(out[2].node_type.as_deref(), Some("heading"));
        // link 节点内字面物化、链接壳与 url 保留。
        let link = Node {
            node_type: Some("link".into()),
            url: Some("https://example.com".into()),
            children: Some(vec![text_node("**链字**")]),
            ..Default::default()
        };
        let seg = vec![quote_atom("q1", "引"), link];
        let (out, _) = materialize_mix_inlines(&seg, 0, "m").unwrap();
        assert_eq!(out[1].node_type.as_deref(), Some("link"));
        assert_eq!(out[1].url.as_deref(), Some("https://example.com"));
        let kids = out[1].children.as_deref().unwrap();
        assert_eq!(kids[0].text.as_deref(), Some("链字"));
        assert_eq!(kids[0].bold, Some(true));

        // 3. tok 全程累计：两行各物化一处，tok 落第二
        // 行标记后——旧 !plain 分支只按所在行平移、漏
        // 第一行位移落点偏后 4。
        // 旧文 "**甲**\n**乙**尾"（含原子前缀 1 字）：
        // tok=1+5+1+5=12（乙后定界符末）；新文
        // "引甲\n乙尾"，落点应为 1+1+1+1=4。
        let seg = vec![
            quote_atom("q1", "引"),
            text_node("**甲**\n**乙**尾"),
        ];
        let (out, tok) = materialize_mix_inlines(&seg, 12, "m").unwrap();
        assert_eq!(
            out.iter().map(|n| n.plain_text()).collect::<String>(),
            "引甲\n乙尾"
        );
        assert_eq!(tok, 4);

        // 4. 否决逐行：表格行/多行围栏组逐字保留（含
        // ** 字面），余行照常物化（旧 !plain 分支围栏
        // 内 ** 照常物化残留、plain 分支整段回 None）。
        let seg = vec![
            quote_atom("q1", "引"),
            text_node("\n| 甲 | 乙 |\n**粗**"),
        ];
        let (out, _) = materialize_mix_inlines(&seg, 0, "m").unwrap();
        let plain: String = out.iter().map(|n| n.plain_text()).collect();
        assert_eq!(plain, "引\n| 甲 | 乙 |\n粗");
        assert!(out.iter().any(|n| n.bold == Some(true)));
        let seg = vec![
            quote_atom("q1", "引"),
            text_node("\n```\n**码**\nlet x;\n```\n**粗**"),
        ];
        let (out, _) = materialize_mix_inlines(&seg, 0, "m").unwrap();
        let plain: String = out.iter().map(|n| n.plain_text()).collect();
        assert_eq!(plain, "引\n```\n**码**\nlet x;\n```\n粗");
        // 纯文本段表格+正文行：表格行否决、正文行物化，
        // 不再整段 None。
        let seg = vec![text_node("| 甲 | 乙 |\n**粗**")];
        let (out, _) = materialize_mix_inlines(&seg, 0, "m").unwrap();
        let plain: String = out.iter().map(|n| n.plain_text()).collect();
        assert_eq!(plain, "| 甲 | 乙 |\n粗");

        // 5. codeBlock 插多行含原子段：物化后原子化，
        // 既有原子不被 forge 压平销毁；纯代码多行无
        // 原子仍 None 走围栏（w3 锁，见上测）。
        let seg = vec![
            quote_atom("q1", "旧引"),
            text_node("\n正文行"),
        ];
        let (out, _) =
            insert_inline_atom(&seg, "codeBlock", 6, "code", "k".into())
                .unwrap();
        assert!(out.iter().any(|n| n.id.as_deref() == Some("q1")));
        assert!(out
            .iter()
            .any(|n| n.node_type.as_deref() == Some("codeBlock")));

        // 6. highlight 物化落字段（I1×I3 合流）：标记
        // 行 == 剥定界落 highlight 节点；骨架升格行
        // 内 == 经 marked_children(highlight_field)
        // 同落字段 children，不再字面双读。
        let seg = vec![
            quote_atom("q1", "引"),
            text_node("==高亮==与**粗**\n# ==题高=="),
        ];
        let (out, _) = materialize_mix_inlines(&seg, 0, "m").unwrap();
        let plain: String = out.iter().map(|n| n.plain_text()).collect();
        assert_eq!(plain, "引高亮与粗\n题高");
        assert_eq!(out[1].text.as_deref(), Some("高亮"));
        assert_eq!(out[1].highlight, Some(true));
        assert_eq!(
            out.last().unwrap().node_type.as_deref(),
            Some("heading")
        );
        assert_eq!(
            out.last().unwrap().children.as_ref().unwrap()[0]
                .highlight,
            Some(true)
        );
        // 嵌套双标记递归叠加：==**粗亮**== 一节点
        // 双字段（旧非递归内文 ** 字面泄漏）。
        let seg = vec![
            quote_atom("q1", "引"),
            text_node("==**粗亮**=="),
        ];
        let (out, _) = materialize_mix_inlines(&seg, 0, "m").unwrap();
        assert_eq!(out[1].text.as_deref(), Some("粗亮"));
        assert_eq!(out[1].highlight, Some(true));
        assert_eq!(out[1].bold, Some(true));
        // 既有 highlight 模板继承：字段节点内字面
        // 粗物化叠加不丢高亮。
        let mut hi_node = text_node("甲**乙**");
        hi_node.highlight = Some(true);
        let seg = vec![quote_atom("q1", "引"), hi_node];
        let (out, _) = materialize_mix_inlines(&seg, 0, "m").unwrap();
        assert!(out[1..].iter().all(|n| n.highlight == Some(true)));
        assert_eq!(out[2].bold, Some(true));

        // callout 组头行尾随正文保真（旧实现丢弃）。
        let seg = vec![text_node("> [!NOTE] 头行文\n> 次行文")];
        let (out, _) = materialize_mix_inlines(&seg, 0, "m").unwrap();
        assert_eq!(out[0].node_type.as_deref(), Some("callout"));
        assert_eq!(out[0].plain_text(), "头行文\n次行文");

        // 7. 围栏语言收字段（I2）：单行围栏升格 lang
        // 入 attrs.lang；无语言恒无键（负对照）；骨架
        // 升格同收。
        let seg = vec![text_node("```rust\nlet x = 1;\n```\n尾")];
        let (out, _) = materialize_mix_inlines(&seg, 0, "m").unwrap();
        assert_eq!(out[0].node_type.as_deref(), Some("codeBlock"));
        assert_eq!(out[0].attrs.lang.as_deref(), Some("rust"));
        assert_eq!(out[0].plain_text(), "let x = 1;");
        let seg = vec![text_node("```\nlet x = 1;\n```\n尾")];
        let (out, _) = materialize_mix_inlines(&seg, 0, "m").unwrap();
        assert_eq!(out[0].attrs.lang, None);
        let host = promote_skeleton_atoms(
            "```swift\nlet a = 1\n```",
            "h".into(),
        )
        .unwrap();
        assert_eq!(host[0].attrs.lang.as_deref(), Some("swift"));
    }

    /// 线X项2：组内 tok 三位正文首感知 + 原子内
    /// tok 与 split_inlines_at 落侧一致（旧单值右
    /// 吸附：正文首 tok 落原子后、原子内 tok 归后
    /// 与劈分归尾侧分叉，负对照即旧值）。
    #[test]
    fn mix_tok_body_head_linex() {
        let quote_atom = |id: &str, t: &str| Node {
            node_type: Some("quote".into()),
            id: Some(id.into()),
            children: Some(vec![text_node(t)]),
            ..Default::default()
        };
        // 组内三位：旧文「旧\n> abc」（u16 旧0
        // \n1 >2 空3 a4 b5 c6），物化新文「旧\n
        // abc(原子)」，组新位=2、原子 plain 长 3。
        let seg = vec![
            quote_atom("q1", "旧"),
            text_node("\n> abc"),
        ];
        for (tok, want, tag) in [
            (3usize, 2usize, "骨架内"),
            (4, 2, "正文首"),
            (5, 5, "正文内"),
            (7, 5, "组尾界"),
        ] {
            let (out, new_tok) =
                materialize_mix_inlines(&seg, tok, "m")
                    .unwrap();
            assert_eq!(
                out.iter()
                    .map(|n| n.plain_text())
                    .collect::<String>(),
                "旧\nabc"
            );
            assert_eq!(new_tok, want, "{tag} tok={tok}");
        }
        // 原子内 tok 两路落侧：既有原子「旧引」
        // （plen2）+ 标记行迫物化。tok=1 在原子
        // 内：物化归原子前（0），split 劈分原子
        // 整归尾侧（tok 在原子前）——同侧。
        let seg = vec![
            quote_atom("q1", "旧引"),
            text_node("\n**粗**"),
        ];
        let (_, new_tok) =
            materialize_mix_inlines(&seg, 1, "m").unwrap();
        assert_eq!(new_tok, 0, "原子内 tok 归前");
        let (head, tail) = split_inlines_at(&seg, 1);
        assert!(
            head.iter().all(|n| n.node_type.as_deref()
                != Some("quote")),
            "劈分原子不入头侧"
        );
        assert_eq!(
            tail[0].node_type.as_deref(),
            Some("quote"),
            "劈分原子整归尾侧"
        );
        // tok=2 恰原子尾界：物化归后（2），劈分
        // 原子整归头侧——同侧。
        let (_, new_tok) =
            materialize_mix_inlines(&seg, 2, "m").unwrap();
        assert_eq!(new_tok, 2, "原子尾界 tok 归后");
        let (head, _) = split_inlines_at(&seg, 2);
        assert_eq!(
            head[0].node_type.as_deref(),
            Some("quote"),
            "劈分尾界原子归头侧"
        );
    }

    /// I3 文法单源：__/_/***、嵌套、转义、链接/
    /// 脚注跨度物化与升格正文标记构造（旧文法盲区
    /// 负对照：__粗__ 旧实现字面残留、升格正文
    /// **粗** 旧实现剥定界丢 bold）。
    #[test]
    fn mix_mark_grammar_i3() {
        let quote_atom = |id: &str, t: &str| Node {
            node_type: Some("quote".into()),
            id: Some(id.into()),
            children: Some(vec![text_node(t)]),
            ..Default::default()
        };
        // __/_/*** 逐型落标记。
        let seg = vec![
            quote_atom("q1", "引"),
            text_node("__粗__与_斜_与***粗斜***"),
        ];
        let (out, _) =
            materialize_mix_inlines(&seg, 0, "m").unwrap();
        let plain: String =
            out.iter().map(|n| n.plain_text()).collect();
        assert_eq!(plain, "引粗与斜与粗斜");
        assert_eq!(out[1].bold, Some(true));
        assert_eq!(out[3].italic, Some(true));
        assert_eq!(out[5].bold, Some(true));
        assert_eq!(out[5].italic, Some(true));
        // 嵌套叠加 + 转义字面 + 链接节点 + 脚注保字面。
        let seg = vec![
            quote_atom("q1", "引"),
            text_node(
                "**粗*斜*粗**\\*星[链](https://e.com)文[^n1]",
            ),
        ];
        let (out, _) =
            materialize_mix_inlines(&seg, 0, "m").unwrap();
        let plain: String =
            out.iter().map(|n| n.plain_text()).collect();
        assert_eq!(plain, "引粗斜粗*星链文[^n1]");
        assert_eq!(out[2].bold, Some(true));
        assert_eq!(out[2].italic, Some(true));
        let link = out
            .iter()
            .find(|n| n.node_type.as_deref() == Some("link"))
            .expect("link node");
        assert_eq!(link.url.as_deref(), Some("https://e.com"));
        assert_eq!(link.plain_text(), "链");
        // 升格正文标记构造：标题/引用 children 带标记。
        let seg = vec![text_node("# **题粗**\n> _引斜_")];
        let (out, _) =
            materialize_mix_inlines(&seg, 0, "m").unwrap();
        assert_eq!(
            out[0].node_type.as_deref(),
            Some("heading")
        );
        let hk = out[0].children.as_deref().unwrap();
        assert_eq!(hk[0].text.as_deref(), Some("题粗"));
        assert_eq!(hk[0].bold, Some(true));
        let qk = out[2].children.as_deref().unwrap();
        assert_eq!(qk[0].italic, Some(true));
        // 负对照：散星/词内下划线不物化零改动。
        let seg = vec![
            quote_atom("q1", "引"),
            text_node("a_b_c 与 a * b"),
        ];
        assert!(materialize_mix_inlines(&seg, 0, "m").is_none());
    }
}

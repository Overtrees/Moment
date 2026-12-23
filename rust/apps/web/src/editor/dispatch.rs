//! 桥消息分发与持久化（批 14 二轮自 editor.rs 拆出）：
//! JS 桥消息的统一处理入口（handle_bridge_msg）、持久化
//! 句柄（PersistHandle）与 persist 落盘半边（build_memo_update
//! 只构造变更篇 + 信封、save_memo_delta 单篇落盘）、桥侧 inputSync 的
//! Diag 节流钟。只做文件组织，行为不变。

use super::*;

/// 桥侧单调毫秒钟（历史合并窗/Diag 节流共用；历史
/// 快照压栈本体与上限 100 在 ops.rs hist_push）。
pub(super) fn perf_now_ms() -> f64 {
    js_sys::Date::now()
}

thread_local! {
    /// 批 4 笔 2：inputSync Diag 节流状态——(上次记行时刻
    /// ms, 累计已应用爆发数)。5s 窗口至多记一行，行内带
    /// 累计数，供探针断言与后续性能定级读取。
    static INPUT_SYNC_DIAG: std::cell::Cell<(f64, u64)> =
        std::cell::Cell::new((0.0, 0));
}

/// 把标题+文档合并进变更篇（persist 与离开路径共用）：
/// 只构造该篇 + 信封现值，不再整库克隆（B-1 根治）。
/// 一致性守卫（纵深防御）：doc/title 是 Editor 实例的挂载
/// 期状态、只归属其加载 id（state_owner）；写目标 memo_id
/// 与之不一致即拒写、记 Diag 并返回 None——实例身份本由
/// App 槽位键控重挂绑定备忘 id（main.rs），正常路径两者
/// 恒等、守卫永不触发；它拦的是「prop 换 id 而状态未换」
/// 类回归以新 id 写旧内容覆盖目标篇存量的损坏模式（曾实
/// 证）。调用方收到 None 须整笔跳过落盘（离开路径只跳保
/// 存、不拦退出）。目标篇不在 data 中时同样返回 None：
/// 合并无处落点、整笔无写——信封变更有独立落盘笔（头
/// 像笔），本函数只管篇内容，空写无副作用。
pub(super) fn build_memo_update(
    data: Signal<BackupFile>,
    memo_id: &str,
    state_owner: &str,
    doc_snapshot: Vec<Node>,
    title_snapshot: String,
) -> Option<(moment_core::Memo, persist::Envelope)> {
    if memo_id != state_owner {
        diag::log(
            "EDIT",
            &format!("persist refused: state owner {state_owner} != target {memo_id}"),
        );
        return None;
    }
    let data_read = data.read();
    let mut memo = persist::memo_clone(&data_read, memo_id)?;
    memo.title = if title_snapshot.is_empty() {
        None
    } else {
        Some(title_snapshot)
    };
    memo.doc = doc_snapshot;
    memo.updated_at = moment_core::model::Timestamp(now_iso());
    let envelope = persist::Envelope::of(&data_read);
    Some((memo, envelope))
}

/// 就地把一篇写回总数据信号（只触该篇，不整库克隆、
/// 不整表替换）：订阅者通知与 set 整表等价（信号写入
/// 本身即变更事件），列表/首页派生照常收敛。
pub(super) fn apply_memo_to_data(mut data: Signal<BackupFile>, memo: &moment_core::Memo) {
    let mut d = data.write();
    if let Some(m) = d.memos.iter_mut().find(|m| m.id == memo.id) {
        *m = memo.clone();
    }
}

/// persist 落盘：单篇差量（存储层记结果行）。upsert/
/// delete 为本笔变更的篇目（各至多一篇；纯信封变更如
/// 头像两者皆 None、avatars_changed 置真）。
pub(super) async fn save_memo_delta(delta: &persist::MemoDelta) {
    if let Err(e) = persist::save_memo_delta(delta).await {
        diag::log("EDIT", &format!("save err: {e:?}"));
    }
}

type PersistFn = dyn Fn(Vec<Node>, String, Signal<BackupFile>) + 'static;

/// 持久化句柄：包一层以满足 Dioxus 组件 props 的 PartialEq 要求。
#[derive(Clone)]
pub(super) struct PersistHandle(pub(super) std::rc::Rc<PersistFn>);

impl PartialEq for PersistHandle {
    fn eq(&self, other: &Self) -> bool {
        std::rc::Rc::ptr_eq(&self.0, &other.0)
    }
}

impl PersistHandle {
    pub(super) fn call(&self, doc: Vec<Node>, title: String, data: Signal<BackupFile>) {
        (self.0)(doc, title, data)
    }
}

#[allow(clippy::too_many_arguments)]
/// 行内派生重涂队列（web-editor-text-run S1）：模型落定
/// 后，对指定块按 core 派生涂装版 HTML 与未涂装版比对，
/// 有差（胶囊/高亮成形或消解）才经 __mnPaint 回推活
/// DOM——派生是模型纯函数，无差即 DOM 已与派生一致、
/// 不扰动光标。JS 侧 __mnPaint 另有文本恒等/组字两
/// 守卫（选区保真复位不跳过），跳过原因经 diagNote
/// 回传（决策双侧记行）。
pub(super) fn queue_inline_paints(doc: &[Node], bids: &[String]) {
    let mut paints: Vec<(String, String)> = Vec::new();
    for bid in bids {
        let Some(loc) = find_loc(doc, bid) else {
            continue;
        };
        let kids = node_at(doc, loc).children.clone().unwrap_or_default();
        let painted = inlines_to_editor_html_painted(&kids);
        if painted != inlines_to_editor_html(&kids) {
            paints.push((bid.clone(), painted));
        }
    }
    if paints.is_empty() {
        return;
    }
    diag::trace(
        "EDIT",
        &format!(
            "inline paint queued bids={}",
            paints
                .iter()
                .map(|(b, _)| b.as_str())
                .collect::<Vec<_>>()
                .join(",")
        ),
    );
    spawn(async move {
        for (bid, html) in paints {
            let js = format!(
                "window.__mnPaint && window.__mnPaint({}, {}); dioxus.send(null);",
                serde_json::to_string(&bid).unwrap_or_default(),
                serde_json::to_string(&html).unwrap_or_default()
            );
            let mut eval = document::eval(&js);
            let _ = eval.recv::<Value>().await;
        }
    });
}

/// AL-5 改判（用户 2026-12-07）：焦点转移即提交的
/// Rust 侧兜底单点——焦点落不同 bid（focusBlock /
/// insertPara 新建段 / canvasFocus / selectBlock）时，
/// 原 MdEdit 块先清编辑态并落盘（源码逐键已 mdText
/// 同步模型，清态即转渲染/普通态）。桥 focusout 判定
/// 为主路（relatedTarget 明确时），本兜底覆盖桥判不
/// 出目标段的游程宿主落焦。mdDone 同口径幂等：无
/// MdEdit 或同 bid 恒 no-op。斜杠面板为原块开着时不
/// 提交（面板交互不提交；面板瞬时失焦的 focusBlock
/// 误报由此挡下，关面板时 slashClose 臂对账补提）。
#[allow(clippy::too_many_arguments)]
fn commit_md_on_focus_transfer(
    md_edit: &mut Signal<Option<String>>,
    panel: Signal<Option<(String, String, f64, f64, f64)>>,
    to_bid: &str,
    via: &str,
    doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    persist: &PersistHandle,
) {
    // 判定单源 editor/session.rs（W1 转移表），此处只执行。
    let old = md_edit.read().clone();
    let panel_bid = panel.read().as_ref().map(|(pbid, ..)| pbid.clone());
    let exit = super::session::md_exit_on_focus_transfer(
        old.as_deref(),
        to_bid,
        panel_bid.as_deref(),
    );
    let Some(old) = old else { return };
    match exit {
        super::session::MdExit::KeepSame => return,
        super::session::MdExit::KeepPanel => {
            diag::log(
                "EDIT",
                &format!("md focus-transfer keep panel-open {old} -> {to_bid} via {via}"),
            );
            return;
        }
        super::session::MdExit::Commit => {}
    }
    md_edit.set(None);
    persist.call(doc.read().clone(), title.read().clone(), data);
    diag::log(
        "EDIT",
        &format!("md source done {old} via focus-transfer to {to_bid} ({via})"),
    );
}

pub(super) fn handle_bridge_msg(
    msg: &str,
    memo_id: &str,
    mut doc: Signal<Vec<Node>>,
    title: Signal<String>,
    data: Signal<BackupFile>,
    mut panel: Signal<Option<(String, String, f64, f64, f64)>>,
    mut link_for: Signal<Option<String>>,
    mut link_pos: Signal<(f64, f64, f64)>,
    mut focus_req: Signal<Option<(String, usize)>>,
    mut dom_set: Signal<Option<(String, String, usize)>>,
    mut md_edit: Signal<Option<String>>,
    mut active_edit: Signal<Option<String>>,
    mut sel_block: Signal<Option<String>>,
    manifest: Signal<String>,
    mut hist: Signal<Vec<HistSnap>>,
    mut hist_idx: Signal<usize>,
    mut hist_clock: Signal<(f64, bool)>,
    mut epoch: Signal<u32>,
    mut focus_hint: Signal<Option<(String, usize)>>,
    mut ed_scroll: Signal<f64>,
    mut card_caret: Signal<Option<String>>,
    mut card_menu: Signal<Option<crate::blocks::CardMenuState>>,
    mut card_edit: Signal<Option<String>>,
    mut media_req: Signal<Option<MediaReq>>,
    persist: &PersistHandle,
    layout_sig: Signal<Option<moment_core::MemoLayout>>,
) -> (bool, bool) {
    // 返回 (skip_hist, coalesce)：skip_hist=true = 本条消息已
    // 自行管理历史栈（撤销/重做），消息循环不要再按「文档变
    // 了」自动压栈；coalesce=true = 连续输入类消息，压栈走
    // 600ms 合并（原版 recordUndoPoint 口径）。
    let Ok(v) = serde_json::from_str::<Value>(msg) else {
        diag::log("EDIT", &format!("bad bridge msg: {}", &msg[..msg.len().min(80)]));
        return (false, false);
    };
    let op = v.get("op").and_then(|x| x.as_str()).unwrap_or("");
    let bid = v.get("id").and_then(|x| x.as_str()).unwrap_or("");
    let mut coalesce = false;
    // 最近编辑块（菜单撤销/重做恢复焦点的落点提示）
    if !bid.is_empty() && op != "undo" && op != "redo" {
        focus_hint.set(Some((bid.to_string(), usize::MAX)));
    }
    match op {
        "diagNote" => {
            // 桥内决策回传（feat_web_diag_decision_coverage）：
            // JS 侧仲裁/守卫否决经 __mnNote 发来，收口记行。
            let note = v.get("note").and_then(|x| x.as_str()).unwrap_or("");
            diag::log("EDIT", &format!("js note: {note} src=editor-dispatch"));
        }
        "undo" | "redo" => {
            let sync = v.get("sync").map(|s| s.to_string());
            let off = v.get("off").and_then(|x| x.as_u64()).unwrap_or(0) as usize;
            let focus = if bid.is_empty() {
                focus_hint.read().clone()
            } else {
                Some((bid.to_string(), off))
            };
            if op == "undo" {
                step_undo(
                    &mut doc, &mut hist, &mut hist_idx, &mut hist_clock, &mut epoch, &mut focus_req,
                    persist, data, &title, memo_id, sync.as_deref(), focus, layout_sig,
                );
            } else {
                step_redo(
                    &mut doc, &mut hist, &mut hist_idx, &mut hist_clock, &mut epoch, &mut focus_req,
                    persist, data, &title, memo_id, sync.as_deref(), focus, layout_sig,
                );
            }
            return (true, false);
        }
        "forceTop" => {
            // 失焦回顶（滚动审计 S8）：桥已 scrollTo(0,0)，这里
            // 把滚动量状态压回 0（标题坞回未滚动形态）。桥以
            // 80ms 间隔重发最多 6 次，压住 iOS 异步恢复的滚动。
            if *ed_scroll.read() != 0.0 {
                ed_scroll.set(0.0);
            }
            diag::log_once("force-top", "EDIT", "blur -> force unscrolled (S8)");
        }
        "caretMove" => {
            let dir = v.get("dir").and_then(|x| x.as_str()).unwrap_or("");
            diag::trace("EDIT", &format!("caret cross-block {dir} from {bid}"));
        }
        "drag" => {
            // 桥块排序拾起/落位/取消记行：只记日志，状态机
            // 与几何由桥的长按拾起引擎决定。
            let note = v.get("note").and_then(|x| x.as_str()).unwrap_or("");
            diag::trace("EDIT", &format!("drag {note}"));
        }
        "canvasFocus" => {
            // 画布空白点按落焦（桥 canvasFocusRoute）：焦点
            // 与选区已由桥内 setCaretEdge 落定，focusin 随后
            // 以 focusBlock 同步 active_edit；此处只记 Diag。
            // via=detailbg 为头部以下 .detail 背景区落焦（用
            // 户 2026-11-23 落焦区域扩展），行尾加 (detailbg)
            // 后缀与画布口径区分。
            let via = v.get("via").and_then(|x| x.as_str()).unwrap_or("");
            commit_md_on_focus_transfer(
                &mut md_edit, panel, bid, "canvasFocus", doc, title, data, persist,
            );
            if via == "detailbg" {
                diag::trace("EDIT", &format!("canvas focus -> {bid} (detailbg)"));
            } else {
                diag::trace("EDIT", &format!("canvas focus -> {bid}"));
            }
        }
        "selectBlock" => {
            // 状态变更记行（feat_web_diag_decision_coverage）：
            // 此前六个状态 op 静默改状态，Diag 读不出选区/
            // 焦点/面板的变更来源；变更才记、重复置同值不记。
            commit_md_on_focus_transfer(
                &mut md_edit, panel, bid, "selectBlock", doc, title, data, persist,
            );
            if sel_block.read().as_deref() != Some(bid) {
                sel_block.set(Some(bid.to_string()));
                diag::trace("EDIT", &format!("select block {bid}"));
            }
        }
        "clearSelect" => {
            if sel_block.read().is_some() {
                sel_block.set(None);
                diag::trace("EDIT", "clear select");
            }
        }
        "cardMenu" => {
            // 卡片浮层菜单打开（桥三路：长按拾起=卡锚、右键=
            // 点锚；悬停钮走上下文直设不经桥）。定位在渲染侧
            // 按锚点与视口钳制（CardMenu 渲染段）。
            let wtype = v.get("wtype").and_then(|x| x.as_str()).unwrap_or("").to_string();
            let anchor = v.get("anchor").and_then(|x| x.as_str()).unwrap_or("card");
            let rf = |i: usize| {
                v.get("rect")
                    .and_then(|r| r.get(i))
                    .and_then(|x| x.as_f64())
                    .unwrap_or(0.0)
            };
            let anchor_point = if anchor == "point" {
                Some((
                    v.get("x").and_then(|x| x.as_f64()).unwrap_or(0.0),
                    v.get("y").and_then(|x| x.as_f64()).unwrap_or(0.0),
                ))
            } else {
                None
            };
            // 删除覆盖集：桥报 ids（合并列表组多块），缺席
            // 回落单 bid（旧桥形状兼容面仅此一处）。
            let bids: Vec<String> = v
                .get("ids")
                .and_then(|x| x.as_array())
                .map(|a| {
                    a.iter()
                        .filter_map(|x| x.as_str().map(|s| s.to_string()))
                        .collect()
                })
                .filter(|a: &Vec<String>| !a.is_empty())
                .unwrap_or_else(|| vec![bid.to_string()]);
            diag::trace(
                "EDIT",
                &format!(
                    "card menu open {bid} anchor={anchor} wtype={} n={}",
                    wtype,
                    bids.len()
                ),
            );
            card_menu.set(Some(crate::blocks::CardMenuState {
                bid: bid.to_string(),
                bids,
                wtype,
                anchor_point,
                rect: (rf(0), rf(1), rf(2), rf(3)),
            }));
        }
        "cardMenuHide" => {
            if card_menu.read().is_some() {
                card_menu.set(None);
                diag::trace("EDIT", &format!("card menu hide {bid}"));
            }
        }
        "cardEditExit" => {
            let cur = card_edit.read().clone();
            if let Some(b) = cur {
                card_edit.set(None);
                diag::log("EDIT", &format!("card edit exit {b}"));
            }
        }
        "cardPick" => {
            // 编辑态点图片区：按 kind 登记媒体请求并唤起系统
            // 选图（set=整卡换图、galleryItem=换画廊单格、
            // galleryAdd=画廊追加，空态与有图态同链同 op）。
            let kind = v.get("kind").and_then(|x| x.as_str()).unwrap_or("set");
            match kind {
                "galleryItem" => {
                    let ix = v.get("index").and_then(|x| x.as_u64()).unwrap_or(0) as usize;
                    media_req.set(Some(MediaReq::GalleryPick {
                        bid: bid.to_string(),
                        index: Some(ix),
                    }));
                }
                "galleryAdd" => {
                    media_req.set(Some(MediaReq::GalleryPick {
                        bid: bid.to_string(),
                        index: None,
                    }));
                }
                _ => {
                    media_req.set(Some(MediaReq::SetImage { bid: bid.to_string() }));
                }
            }
            spawn(async move {
                let mut eval = document::eval(
                    "const i = document.getElementById('file-media'); if (i) i.click(); dioxus.send(null);",
                );
                let _ = eval.recv::<Value>().await;
            });
            diag::log("EDIT", &format!("card pick {kind} {bid}"));
        }
        "insertPara" => {
            // 原版原子块边缘点击（use-editor-dom.js）：左 28px 在
            // 块前插空段并聚焦；右 28px 聚焦下一个可编辑兄弟，
            // 没有才在块后插空段。批 1 B-13 起卡片类右 15% 区
            // 带 kind=card 单独标记：原版卡片右区的动作是恒在
            // 卡后新插一段并聚焦（「新增一行」），不走附件的
            // 聚焦既有下一段口径——否则区虽命中、落段行为仍
            // 与原版分叉（宽卡右区点完只跳焦点不新增行）。
            let where_ = v.get("where").and_then(|x| x.as_str()).unwrap_or("before");
            let card_zone = v.get("kind").and_then(|x| x.as_str()) == Some("card");
            let mut d = doc.read().clone();
            if let Some(Loc::Top(i)) = find_loc(&d, bid) {
                // 焦点将落新建/下一段：原 MdEdit 块先提交
                // （AL-5 改判；锚 bid 本身是 MdEdit 时同理，
                // 焦点离开它即提交，故 to 用空串强制异 bid）。
                commit_md_on_focus_transfer(
                    &mut md_edit, panel, "", "insertPara", doc, title, data, persist,
                );
                sel_block.set(None);
                if where_ == "after" && card_zone {
                    let para = new_block("paragraph");
                    let pid = para.id.clone().unwrap_or_default();
                    d.insert(i + 1, para);
                    doc.set(d.clone());
                    persist.call(d, title.read().clone(), data);
                    focus_req.set(Some((pid, 0)));
                    diag::log("EDIT", &format!("insert para after card {bid}"));
                } else if where_ == "after" {
                    let next_ed = ((i + 1)..d.len()).find(|&j| {
                        matches!(
                            d[j].block_type().unwrap_or(""),
                            "paragraph" | "heading" | "quote" | "todo"
                        )
                    });
                    if let Some(j) = next_ed {
                        let nid = d[j].id.clone().unwrap_or_default();
                        focus_req.set(Some((nid, 0)));
                    } else if matches!(
                        d[i].block_type().unwrap_or(""),
                        "paragraph" | "heading" | "quote" | "todo"
                    ) && d[i].plain_text().is_empty()
                    {
                        // 锚块已是空文本块且其后无可编辑块（空备
                        // 忘单空段 / 原子块尾随空段）：只聚焦锚块，
                        // 不再新建空段——连点文末空白不堆积空段
                        // （iOS focusHotZone 防堆积同口径，
                        // fix_md_below_mid_parity；Web 此前缺此守
                        // 卫，probe_canvas_focus 存量红定因之一）。
                        // kind=card 分支在上方单独处理、不受影响。
                        focus_req.set(Some((bid.to_string(), 0)));
                        diag::log(
                            "EDIT",
                            &format!("insert para after {bid} -> focus empty anchor"),
                        );
                    } else {
                        let para = new_block("paragraph");
                        let pid = para.id.clone().unwrap_or_default();
                        d.insert(i + 1, para);
                        doc.set(d.clone());
                        persist.call(d, title.read().clone(), data);
                        focus_req.set(Some((pid, 0)));
                        diag::log("EDIT", &format!("insert para after {bid}"));
                    }
                } else {
                    let para = new_block("paragraph");
                    let pid = para.id.clone().unwrap_or_default();
                    d.insert(i, para);
                    doc.set(d.clone());
                    persist.call(d, title.read().clone(), data);
                    focus_req.set(Some((pid, 0)));
                    diag::log("EDIT", &format!("insert para before {bid}"));
                }
            }
        }
        "split" => {
            let before = v.get("before").and_then(|x| x.as_str()).unwrap_or("");
            let after = v.get("after").and_then(|x| x.as_str()).unwrap_or("");
            op_split(&mut doc, bid, before, after, &mut focus_req, &mut dom_set);
            persist.call(doc.read().clone(), title.read().clone(), data);
        }
        "merge" => {
            let html = v.get("html").and_then(|x| x.as_str()).unwrap_or("");
            op_merge(&mut doc, bid, html, &mut focus_req, &mut dom_set, &mut sel_block, &mut md_edit);
            // 被合并掉的块若正处 md 源码编辑态，编辑态一并清掉
            if md_edit.read().as_deref() == Some(bid) {
                md_edit.set(None);
            }
            persist.call(doc.read().clone(), title.read().clone(), data);
        }
        "mergeForward" => {
            let html = v.get("html").and_then(|x| x.as_str()).unwrap_or("");
            op_merge_forward(&mut doc, bid, html, &mut focus_req, &mut dom_set, &mut sel_block);
            // 被并掉的下一块若正处 md 源码编辑态，其块已消
            // 失，编辑态一并清掉（merge 臂对 bid 的同口径推
            // 广：按存亡核对，不预设被删块 id）
            let stale_md = match md_edit.read().clone() {
                Some(mid) => find_loc(&doc.read(), &mid).is_none(),
                None => false,
            };
            if stale_md {
                md_edit.set(None);
            }
            persist.call(doc.read().clone(), title.read().clone(), data);
        }
        "replaceRange" => {
            let a_bid = v.get("aBid").and_then(|x| x.as_str()).unwrap_or("");
            let a_off = v.get("aOff").and_then(|x| x.as_u64()).unwrap_or(0) as usize;
            let f_bid = v.get("fBid").and_then(|x| x.as_str()).unwrap_or("");
            let f_off = v.get("fOff").and_then(|x| x.as_u64()).unwrap_or(0) as usize;
            let text = v.get("text").and_then(|x| x.as_str()).unwrap_or("");
            let enter = v.get("enter").and_then(|x| x.as_bool()).unwrap_or(false);
            let from_start = v.get("fromStart").and_then(|x| x.as_bool()).unwrap_or(false);
            let to_end = v.get("toEnd").and_then(|x| x.as_bool()).unwrap_or(false);
            let sync = v.get("sync").map(|s| s.to_string());
            // 结构化载荷（I5）：跨段选区粘贴含原子
            // 载荷时校验后随列恢复身份；校验不过回
            // 落纯文本 text（桥同供展开面）。
            let insert_inlines = v.get("payload").and_then(|p| {
                match super::clipmat::sanitize_clipboard_inlines(
                    p,
                    Some(text),
                    &gen_id(),
                ) {
                    Ok(nodes) => Some(nodes),
                    Err(why) => {
                        diag::log(
                            "EDIT",
                            &format!("clip paste reject why={why} src=editor-dispatch"),
                        );
                        None
                    }
                }
            });
            op_replace_range(
                &mut doc,
                a_bid,
                a_off,
                f_bid,
                f_off,
                text,
                insert_inlines,
                enter,
                from_start,
                to_end,
                sync.as_deref(),
                &mut focus_req,
                &mut dom_set,
            );
            persist.call(doc.read().clone(), title.read().clone(), data);
        }
        "moveBlock" => {
            let ids: Vec<String> = v
                .get("ids")
                .and_then(|x| x.as_array())
                .map(|a| {
                    a.iter()
                        .filter_map(|x| x.as_str().map(|s| s.to_string()))
                        .collect()
                })
                .unwrap_or_default();
            let to = v.get("to").and_then(|x| x.as_u64()).unwrap_or(0) as usize;
            let sync = v.get("sync").map(|s| s.to_string());
            op_move_block(
                &mut doc,
                data,
                memo_id,
                &title,
                &ids,
                to,
                sync.as_deref(),
                persist,
                layout_sig,
            );
        }
        "slash" => {
            let filter = v.get("filter").and_then(|x| x.as_str()).unwrap_or("");
            let x = v.get("x").and_then(|x| x.as_f64()).unwrap_or(20.0);
            let top = v.get("y").and_then(|x| x.as_f64()).unwrap_or(160.0);
            let bottom = v.get("b").and_then(|x| x.as_f64()).unwrap_or(200.0);
            panel.set(Some((bid.to_string(), filter.to_string(), x, top, bottom)));
            diag::trace("EDIT", &format!("slash open {bid}"));
        }
        "slashPos" => {
            // 跟随重锚（桥 slashPos，rAF 节流 + 选区守卫后发）：
            // 只更新坐标——面板为该 bid 开着则更新 panel 锚，
            // 链接表单为该 bid 则更新 link_pos；已关/换块
            // no-op。坐标真变化才记 Diag。
            let x = v.get("x").and_then(|x| x.as_f64()).unwrap_or(0.0);
            let top = v.get("y").and_then(|x| x.as_f64()).unwrap_or(0.0);
            let bottom = v.get("b").and_then(|x| x.as_f64()).unwrap_or(0.0);
            let moved = |ox: f64, ot: f64, ob: f64| {
                (x - ox).abs() > 0.5 || (top - ot).abs() > 0.5 || (bottom - ob).abs() > 0.5
            };
            let cur = panel.read().clone();
            if let Some((pbid, pfilter, ox, ot, ob)) = cur {
                if pbid == bid && moved(ox, ot, ob) {
                    panel.set(Some((pbid, pfilter, x, top, bottom)));
                    diag::trace("EDIT", &format!("slash reposition {bid}"));
                }
            } else if link_for.read().as_deref() == Some(bid) {
                let (ox, ot, ob) = *link_pos.read();
                if moved(ox, ot, ob) {
                    link_pos.set((x, top, bottom));
                    diag::trace("EDIT", &format!("slash reposition link {bid}"));
                }
            }
        }
        "slashLink" => {
            // 链接命令：面板切换为链接表单（斜杠字符留在块里，
            // 插入时由 __mnApplyLink 前的 __mnStripSlash 清掉）
            if let Some((_, _, x, top, bottom)) = panel.read().clone() {
                link_pos.set((x, top, bottom));
            }
            panel.set(None);
            link_for.set(Some(bid.to_string()));
            diag::log("EDIT", &format!("slash link form {bid} src=editor-dispatch"));
        }
        "slashClose" => {
            if panel.read().is_some() {
                panel.set(None);
                diag::trace("EDIT", &format!("slash close {bid}"));
                // 面板开着时 focusBlock 兜底被守卫挡下的
                // 焦点转移，关面板时对账：活动段已是他块
                // 则原 MdEdit 块补提交（AL-5 改判）。
                if let Some(active) = active_edit.read().clone() {
                    commit_md_on_focus_transfer(
                        &mut md_edit, panel, &active, "slashClose", doc, title, data, persist,
                    );
                }
            }
        }
        "slashApply" => {
            let act = v.get("act").and_then(|x| x.as_str()).unwrap_or("");
            let html = v.get("html").and_then(|x| x.as_str()).unwrap_or("");
            // D-11：桥随消息带回的令牌起点（转换落点用）
            let pos = v.get("pos").and_then(|x| x.as_u64()).unwrap_or(0) as usize;
            // 组字尾标志（桥 stripSlash 识别，键盘路同透传）
            let comp = v.get("comp").and_then(|x| x.as_u64()).unwrap_or(0) != 0;
            panel.set(None);
            // 斜杠令牌整块撤销（线 BM）：转换落模
            // 型前先以桥回传的剥离后 html 构造剥离
            // 态文档，令牌生长态快照整组弹出、剥离
            // 态入栈为边界；无令牌入口恒 no-op。
            {
                let mut stripped = doc.read().clone();
                if let Some(loc) = find_loc(&stripped, bid) {
                    node_at_mut(&mut stripped, loc).children =
                        Some(editor_html_to_inlines(html));
                    hist_collapse_slash_token(
                        hist,
                        hist_idx,
                        hist_clock,
                        bid,
                        pos,
                        &stripped,
                        layout_json(&layout_sig.read().clone()),
                    );
                }
            }
            // 媒体同走 op_convert：段中有他文落原子混排、
            // 空段落占位块本体（2026-12-12 原子化裁定）。
            match op_convert(&mut doc, bid, act, html, pos, comp, &mut focus_req, &mut md_edit, &mut dom_set) {
                Some(ConvertOutcome::Md(target, src, off)) => {
                    // MD 双态应用（甲线 §2.5）：源码编辑态块是
                    // 非受控 EditableDiv（use_hook 锁初始 HTML），
                    // 同块换骨架必须 dom_set → __mnSetHtml 回写；
                    // 仅 sync_arm_md_focus_at 不够（MB-C 根因）。
                    // target 为源码段 id（表格拆段时非触发 bid）。
                    sync_arm_md_focus_sel(&target, off, md_seed_sel_len(act, &src, off));
                    if md_edit.read().as_deref() == Some(target.as_str()) {
                        push_md_src_dom(&mut dom_set, &target, &src, off);
                    }
                }
                Some(ConvertOutcome::AtomPanel(host, atom_id)) => {
                    // 空段首插原子：开子编辑面板改种子
                    // （fix/web-slash-head-mix）。
                    let js = format!(
                        "if (window.__mnOpenAtomEditorById) window.__mnOpenAtomEditorById({}, {});",
                        serde_json::to_string(&host).unwrap_or_default(),
                        serde_json::to_string(&atom_id).unwrap_or_default()
                    );
                    document::eval(&js);
                }
                None => {}
            }
            persist.call(doc.read().clone(), title.read().clone(), data);
        }
        "mdEnter" => {
            // 预览面普通文本 pointerup 手势内进源码
            // （2026-12-14 面板统一同批：iOS click 合成
            // 事件非可信激活、Dioxus onclick 进入链未达
            // 同族根治，与画布落焦 pointerup 主路同口
            // 径）。与 enter_md_source 同单点语义：置
            // MdEdit + 同步武装落点守卫；落点认桥侧
            // 映射偏移 off（data-src 对账 + 段内偏移，
            // UTF-16，线 X 项5），无 off 回落源码末
            // 尾；同 bid 已在编辑恒幂等（click 兜底
            // 随后到达不重置，桥侧另有 click 抑制）。
            // checkbox 翻勾/面面板/wiki 导航由桥侧分
            // 流不发本 op。列表组（bids≥2）同走
            // merged_list_enter 合并单点：只置首块
            // MdEdit 会单行进源码、组员留预览，且本路先
            // 于 click 卸载 md-hit，onclick 合并永不达
            // （2026-12-14 合流红定因）。
            let bids: Vec<String> = v
                .get("bids")
                .and_then(|x| x.as_array())
                .map(|a| {
                    a.iter()
                        .filter_map(|x| x.as_str().map(str::to_string))
                        .collect()
                })
                .unwrap_or_default();
            let map_off: Option<usize> = v
                .get("off")
                .and_then(|x| x.as_u64())
                .map(|o| o as usize);
            if bids.len() >= 2 && bids[0] == bid {
                if md_edit.read().as_deref() != Some(bid) {
                    super::render::merged_list_enter(
                        Some(crate::blocks::MdEdit(md_edit)),
                        doc,
                        title,
                        data,
                        persist,
                        &bids,
                        "pointerup",
                        map_off,
                    );
                }
            } else if md_edit.read().as_deref() != Some(bid) {
                let text_len = doc
                    .read()
                    .iter()
                    .find(|n| n.id.as_deref() == Some(bid))
                    .map(|n| n.plain_text().encode_utf16().count())
                    .unwrap_or(0);
                let off = map_off
                    .map(|o| o.min(text_len))
                    .unwrap_or(text_len);
                md_edit.set(Some(bid.to_string()));
                diag::log(
                    "EDIT",
                    &format!(
                        "md preview -> source edit {bid} form=single caret={off} offset={off} via=pointerup src={}",
                        if map_off.is_some() { "pointer" } else { "fallback" }
                    ),
                );
                sync_arm_md_focus_at(bid, off);
            }
        }
        "markEdit" => {
            // 行内面面板回写（预览面，2026-12-14 裁
            // 定）：按型+同型序位+旧文定位源码跨度只换
            // 内文（core replace_inline_face 单源，定界
            // 符/头/变体/url 全保，脚注引用与定义同步
            // 换标）；定位不到不落盘记 Diag，绝不猜测
            // 改写。编辑面标记回写走 DOM input 同步，
            // 不经本 op。
            let kind = v.get("kind").and_then(|x| x.as_str()).unwrap_or("");
            let occurrence = v
                .get("occurrence")
                .and_then(|x| x.as_u64())
                .unwrap_or(0) as usize;
            let old = v.get("old").and_then(|x| x.as_str()).unwrap_or("");
            let text = v.get("text").and_then(|x| x.as_str()).unwrap_or("");
            let mut d = doc.read().clone();
            let mut applied = false;
            if let Some(loc) = find_loc(&d, bid) {
                let src = node_at(&d, loc).plain_text();
                if let Some(new_src) = moment_core::replace_inline_face(
                    &src, kind, occurrence, old, text,
                ) {
                    node_at_mut(&mut d, loc).children =
                        Some(vec![text_node(&new_src)]);
                    applied = true;
                }
            }
            if applied {
                doc.set(d);
                persist.call(doc.read().clone(), title.read().clone(), data);
                diag::log(
                    "EDIT",
                    &format!(
                        "inline face edit {bid} kind={kind} occ={occurrence} len={}",
                        text.len()
                    ),
                );
            } else {
                diag::log(
                    "EDIT",
                    &format!(
                        "inline face edit miss {bid} kind={kind} occ={occurrence} src=editor-dispatch"
                    ),
                );
            }
        }
        "atomEdit" => {
            // 行内原子子编辑提交（双击原子面浮层，桥
            // apply.js）：换原子子文本，callout 另可
            // 换变体（与 iOS 子编辑同集五变体、白名单
            // 外忽略保原变体），type/id 身份全保；
            // 空文本 = 删原子
            // （显式删除语义，与占位整删同口径）。
            // 活 DOM 按 dom_set 回写涂装面、光标落
            // 原子后（删时落原位）。
            let atom_id = v.get("atomId").and_then(|x| x.as_str()).unwrap_or("");
            let text = v.get("text").and_then(|x| x.as_str()).unwrap_or("");
            let mut d = doc.read().clone();
            let mut applied = false;
            if let Some(loc) = find_loc(&d, bid) {
                let kids = node_at(&d, loc).children.clone().unwrap_or_default();
                let mut caret = 0usize;
                let mut out: Vec<Node> = Vec::new();
                for k in &kids {
                    let is_target = k.id.as_deref() == Some(atom_id)
                        && matches!(
                            k.node_type.as_deref(),
                            Some(
                                "quote" | "callout" | "codeBlock" | "heading"
                                    | "todo" | "bulleted-list" | "numbered-list"
                                    | "formula" | "mathBlock" | "imageTextRow"
                            )
                        );
                    if is_target {
                        applied = true;
                        // 二期短代码单行不变式（core validate
                        // 同口径）：子编辑粘入换行在此单点
                        // 折空格，不产多行原子（多行维持块级）。
                        let text_owned;
                        let single_line = matches!(
                            k.node_type.as_deref(),
                            Some("codeBlock" | "heading" | "formula")
                        );
                        let text = if single_line
                            && (text.contains('\n') || text.contains('\r'))
                        {
                            text_owned = text
                                .replace("\r\n", " ")
                                .replace(['\n', '\r'], " ");
                            diag::log(
                                "EDIT",
                                "inline code atom edit newline folded to space",
                            );
                            &text_owned
                        } else {
                            text
                        };
                        if !text.is_empty() {
                            let mut a = k.clone();
                            // 代码语言 chip 落字段（I2）：桥
                            // 随 atomEdit 带 lang（空串=清
                            // 除），归一单源；未带恒保原值。
                            if k.node_type.as_deref() == Some("codeBlock") {
                                if let Some(raw) =
                                    v.get("lang").and_then(|x| x.as_str())
                                {
                                    a.attrs.lang =
                                        moment_core::normalize_code_lang(
                                            Some(raw),
                                        );
                                    diag::log(
                                        "EDIT",
                                        &format!(
                                            "inline code atom lang={}",
                                            a.attrs.lang.as_deref().unwrap_or("-")
                                        ),
                                    );
                                }
                            }
                            if k.node_type.as_deref() == Some("callout") {
                                if let Some(v) = v
                                    .get("calloutType")
                                    .and_then(|x| x.as_str())
                                    .filter(|v| {
                                        matches!(
                                            *v,
                                            "note" | "tip" | "warning"
                                                | "important" | "caution"
                                        )
                                    })
                                {
                                    a.callout_type = Some(v.to_string());
                                }
                            }
                            // 草稿标记保真（I4）：草稿为字面
                            // 标记形（data-mn-atom-draft 单
                            // 源），文本型提交物化回标记
                            // children、手打标记同路成形；
                            // 未改草稿不回写 children（原
                            // 节点逐字保，含未知 typed 子
                            // 节点/链接 id）；字面型维持单
                            // 文本节点不解标记。
                            let ty = k.node_type.as_deref().unwrap_or("");
                            let unchanged =
                                text == moment_core::atom_body_draft(k);
                            let new_kids: Vec<Node> = if unchanged {
                                Vec::new()
                            } else if moment_core::is_text_atom_type(ty) {
                                moment_core::draft_to_atom_children(text)
                            } else {
                                vec![text_node(text)]
                            };
                            if matches!(
                                k.node_type.as_deref(),
                                Some("bulleted-list" | "numbered-list")
                            ) {
                                if !unchanged {
                                    // 列表原子只换单项、项 id 保真
                                    let item_id = k
                                        .children
                                        .as_deref()
                                        .and_then(|c| c.first())
                                        .and_then(|it| it.id.clone());
                                    a.children = Some(vec![Node {
                                        node_type: Some("list-item".into()),
                                        id: item_id,
                                        children: Some(new_kids),
                                        ..Default::default()
                                    }]);
                                }
                            } else if !unchanged {
                                a.children = Some(new_kids);
                            }
                            caret += a.plain_text().encode_utf16().count();
                            diag::log(
                                "EDIT",
                                &format!(
                                    "inline atom draft {bid} type={ty} unchanged={}",
                                    unchanged as u8
                                ),
                            );
                            out.push(a);
                        }
                    } else {
                        if !applied {
                            caret += k.plain_text().encode_utf16().count();
                        }
                        out.push(k.clone());
                    }
                }
                if applied {
                    let html = inlines_to_editor_html_painted(&out);
                    node_at_mut(&mut d, loc).children = Some(out);
                    doc.set(d);
                    dom_set.set(Some((bid.to_string(), html, caret)));
                    persist.call(doc.read().clone(), title.read().clone(), data);
                    diag::log(
                        "EDIT",
                        &format!("inline atom edit {bid} atom={atom_id} len={}", text.len()),
                    );
                }
            }
            if !applied {
                diag::log_warn(
                    "EDIT",
                    &format!("inline atom edit discarded: atom {atom_id} gone in {bid} src=editor-dispatch"),
                );
            }
        }
        "mdText" => {
            // md 源编辑：整块文本就是源码，单文本节点落模型。
            // 逐键消息 = 连续输入，压栈走 600ms 合并。
            coalesce = true;
            let text = v.get("text").and_then(|x| x.as_str()).unwrap_or("");
            // 编辑伪影归一（nbsp 骨架空格/零宽光标锚剥
            // 除）走 normalize_md_src_text 单点，保险丝
            // 恢复路 apply_sync_map 同口径。
            let text = normalize_md_src_text(text);
            // 斜杠行内命令（源码态键盘路）随消息带令牌
            // 剥离态文本：先整块收口、剥离态入栈为边
            // 界，本笔改结构性压栈。
            if let Some(strip_text) = v.get("stripText").and_then(|x| x.as_str()) {
                let strip_pos = v.get("stripPos").and_then(|x| x.as_u64()).unwrap_or(0) as usize;
                let mut stripped = doc.read().clone();
                if let Some(loc) = find_loc(&stripped, bid) {
                    node_at_mut(&mut stripped, loc).children =
                        Some(vec![text_node(&normalize_md_src_text(strip_text))]);
                    hist_collapse_slash_token(
                        hist,
                        hist_idx,
                        hist_clock,
                        bid,
                        strip_pos,
                        &stripped,
                        layout_json(&layout_sig.read().clone()),
                    );
                    coalesce = false;
                }
            }
            let mut d = doc.read().clone();
            if let Some(loc) = find_loc(&d, bid) {
                // 落模型即落盘（AL-5 杀页根治）：源码态
                // 打字与普通段 inputSync / pasteSync 同
                // 口径——模型变更当笔 persist，不等提交
                // （mdDone）/焦点转移/离页。旧口径只落
                // 模型，源码态内停留期间无任何自动落盘
                // 点，杀页即丢未提交改字（probe_char_
                // kill_restore AL-5 红）。文本未变（提交
                // 前终同步、组字结束重放）恒等跳过，不
                // 与 mdDone 双写、不空 bump updated_at。
                // 连打多笔由保存世代队列同篇合并
                // （persist.rs C2），只落终态。
                if node_at(&d, loc).plain_text() != text {
                    node_at_mut(&mut d, loc).children = Some(vec![text_node(&text)]);
                    doc.set(d);
                    persist.call(doc.read().clone(), title.read().clone(), data);
                    diag::trace(
                        "EDIT",
                        &format!("md text autosave {bid} (changed -> persist)"),
                    );
                }
            }
        }
        "mdDone" => {
            if md_edit.read().as_deref() == Some(bid) {
                md_edit.set(None);
                // 回车提交（next=true，混搭链审计 2026-12-08）：
                // 提交后焦点落下一可编辑段续写——下一块是普通
                // 文本段则落其段首；下一块是 MD 预览段/原子块/
                // 无下一块则在其间新插空段落焦。旧口径只 blur，
                // 焦点落 body、续打字全丢（标题/引用/空项退出
                // 换行混搭断链实证）。焦点转移提交不带 next、
                // 行为不变。
                let want_next =
                    v.get("next").and_then(|x| x.as_bool()).unwrap_or(false);
                if want_next {
                    let mut d = doc.read().clone();
                    if let Some(Loc::Top(i)) = find_loc(&d, bid) {
                        let next_plain = d.get(i + 1).filter(|n| {
                            matches!(
                                n.block_type().unwrap_or(""),
                                "paragraph" | "heading" | "quote" | "todo"
                            ) && !(n.block_type() == Some("paragraph")
                                && crate::blocks::md_classify(&n.plain_text()).is_some())
                        });
                        if let Some(n) = next_plain {
                            let nid = n.id.clone().unwrap_or_default();
                            focus_req.set(Some((nid.clone(), 0)));
                            diag::log(
                                "EDIT",
                                &format!("md done next focus {bid} -> {nid}"),
                            );
                        } else {
                            let para = new_block("paragraph");
                            let pid = para.id.clone().unwrap_or_default();
                            d.insert(i + 1, para);
                            doc.set(d);
                            focus_req.set(Some((pid.clone(), 0)));
                            diag::log(
                                "EDIT",
                                &format!("md done next insert para {bid} -> {pid}"),
                            );
                        }
                    }
                }
                persist.call(doc.read().clone(), title.read().clone(), data);
                diag::log("EDIT", &format!("md source done {bid}"));
            }
        }
        "mdToggleTask" => {
            // MD 预览态点钮翻勾（core md_toggle_task 单源）：
            // 仍停在预览态，不进源码编辑。ordinal 缺省 0。
            let ord = v.get("ord").and_then(|x| x.as_u64()).unwrap_or(0) as usize;
            if super::ops::op_md_toggle_task(&mut doc, bid, ord) {
                persist.call(doc.read().clone(), title.read().clone(), data);
            }
        }
        "focusBlock" => {
            // 非折叠选区锚点移入他块不是焦点转移编辑：
            // 提交原 MdEdit 会重渲收拢原生选区（复制/拖
            // 放选区须保全）。折叠光标落他块才提交
            // （AL-5 改判）。
            let collapsed = v
                .get("collapsed")
                .and_then(|x| x.as_bool())
                .unwrap_or(true);
            if collapsed {
                commit_md_on_focus_transfer(
                    &mut md_edit, panel, bid, "focusBlock", doc, title, data, persist,
                );
            } else if md_edit.read().as_deref().is_some_and(|old| old != bid) {
                diag::log(
                    "EDIT",
                    &format!("md focus-transfer keep selection-anchor -> {bid}"),
                );
            }
            if active_edit.read().as_deref() != Some(bid) {
                active_edit.set(Some(bid.to_string()));
                // log_once 按块去重：焦点迁移高频，逐次记会
                // 刷满日志环；首达每块一行足够定位来源。
                diag::log_once(
                    &format!("focus-block-{bid}"),
                    "EDIT",
                    &format!("focus block {bid} src=editor-dispatch"),
                );
            }
        }
        "blurBlock" => {
            // 链接表单获焦的 blur 不清 active_edit
            // （strikethrough×link 吞段根治）：Rich 段失活
            // 转 md 预览、无 data-bid 可编辑面，提交时
            // __mnApplyLink 找不到 el 回空、写回清空正文。
            // 表单为该 bid 开着期间保持编辑态，提交/取消
            // 后由后续焦点事件自然收口。
            if link_for.read().as_deref() == Some(bid) {
                diag::log_once(
                    &format!("blur-linkform-{bid}"),
                    "EDIT",
                    &format!("blur kept active for link form {bid}"),
                );
            } else if active_edit.read().as_deref() == Some(bid) {
                active_edit.set(None);
                diag::log_once(
                    &format!("blur-block-{bid}"),
                    "EDIT",
                    &format!("blur block {bid}"),
                );
                // 提交边界物化（F3）：含原子段手打定界
                // 符/骨架行失焦转真混排，三面同账；纯
                // 文本段双态字面不动。
                if super::ops::materialize_atom_segment_on_blur(
                    &mut doc, bid,
                ) {
                    persist.call(
                        doc.read().clone(),
                        title.read().clone(),
                        data,
                    );
                }
            }
        }
        "pasteSync" => {
            // 富文本粘贴已由 JS 插入 DOM，这里只对齐模型。
            // 来源含打字路径（软换行/粘贴落位），按连续输入
            // 走 600ms 合并压栈。斜杠行内命令（键盘路）随
            // 消息带令牌剥离态（stripHtml/stripPos）：先整
            // 块收口令牌生长态、剥离态入栈为边界，本笔改
            // 结构性压栈（不合并吞边界）。
            coalesce = true;
            let html = v.get("html").and_then(|x| x.as_str()).unwrap_or("");
            if let Some(strip_html) = v.get("stripHtml").and_then(|x| x.as_str()) {
                let strip_pos = v.get("stripPos").and_then(|x| x.as_u64()).unwrap_or(0) as usize;
                let mut stripped = doc.read().clone();
                if let Some(loc) = find_loc(&stripped, bid) {
                    node_at_mut(&mut stripped, loc).children =
                        Some(editor_html_to_inlines(strip_html));
                    hist_collapse_slash_token(
                        hist,
                        hist_idx,
                        hist_clock,
                        bid,
                        strip_pos,
                        &stripped,
                        layout_json(&layout_sig.read().clone()),
                    );
                    coalesce = false;
                }
            }
            let mut d = doc.read().clone();
            if let Some(loc) = find_loc(&d, bid) {
                node_at_mut(&mut d, loc).children = Some(editor_html_to_inlines(html));
                doc.set(d);
                diag::log("EDIT", &format!("paste html synced {bid}"));
                if html.contains("<mark") {
                    diag::log("EDIT", &format!("highlight mark synced {bid}"));
                }
            } else {
                diag::log("EDIT", &format!("pasteSync: block not found {bid}"));
            }
            queue_inline_paints(&doc.read(), &[bid.to_string()]);
            persist.call(doc.read().clone(), title.read().clone(), data);
        }
        "pasteText" => {
            let before = v.get("before").and_then(|x| x.as_str()).unwrap_or("");
            let after = v.get("after").and_then(|x| x.as_str()).unwrap_or("");
            let lines: Vec<String> = v
                .get("lines")
                .and_then(|x| x.as_array())
                .map(|arr| {
                    arr.iter()
                        .filter_map(|x| x.as_str().map(|s| s.to_string()))
                        .collect()
                })
                .unwrap_or_default();
            op_paste_text(&mut doc, bid, before, after, &lines, &mut focus_req, &mut dom_set);
            persist.call(doc.read().clone(), title.read().clone(), data);
        }
        "pasteInlines" => {
            // 结构化粘贴（I5）：载荷校验（plain 与
            // 桥同供纯文本对账）过才 splice 恢复原
            // 子身份；不过/字面宿主不落模型，桥已按
            // 纯文本回落分流（本 op 只在校验预判过
            // 时发，Rust 侧复验为真值门）。
            let before = v.get("before").and_then(|x| x.as_str()).unwrap_or("");
            let after = v.get("after").and_then(|x| x.as_str()).unwrap_or("");
            let plain = v.get("plain").and_then(|x| x.as_str());
            let payload = v.get("payload").and_then(|p| {
                match super::clipmat::sanitize_clipboard_inlines(
                    p,
                    plain,
                    &gen_id(),
                ) {
                    Ok(nodes) => Some(nodes),
                    Err(why) => {
                        diag::log(
                            "EDIT",
                            &format!("clip paste reject why={why} src=editor-dispatch"),
                        );
                        None
                    }
                }
            });
            if let Some(payload) = payload {
                if super::clipmat::op_paste_inlines(
                    &mut doc,
                    bid,
                    before,
                    after,
                    payload,
                    &mut focus_req,
                    &mut dom_set,
                ) {
                    persist.call(doc.read().clone(), title.read().clone(), data);
                }
            }
        }
        "pasteBlocks" => {
            // 块载荷粘贴（跨端 B）：校验复验过才
            // splice 块列；不过回落已由桥纯文本面
            // 承接（本 op 只在 schema 预判过时发）。
            let plain = v.get("plain").and_then(|x| x.as_str());
            let payload = v.get("payload").and_then(|p| {
                match super::clipmat::sanitize_clipboard_blocks(p, plain, &gen_id()) {
                    Ok(blocks) => Some(blocks),
                    Err(why) => {
                        diag::log(
                            "EDIT",
                            &format!("clip paste blocks reject why={why} src=editor-dispatch"),
                        );
                        None
                    }
                }
            });
            if let Some(blocks) = payload {
                if super::clipmat::op_paste_blocks(&mut doc, bid, blocks, &mut focus_req) {
                    persist.call(doc.read().clone(), title.read().clone(), data);
                }
            }
        }
        "copyBlocks" => {
            // 全篇复制块载荷写回（跨端 B）：块节点
            // 真值在 doc，构造 v2 载荷回调桥三面写。
            let payload = super::clipmat::doc_blocks_payload(&doc.read());
            let js = format!(
                "window.__mnClipWriteBlocks && window.__mnClipWriteBlocks({}); dioxus.send(null);",
                serde_json::to_string(&payload).unwrap_or_default()
            );
            spawn(async move {
                let mut eval = document::eval(&js);
                let _ = eval.recv::<Value>().await;
            });
        }
        "pasteCard" => {
            let url = v.get("url").and_then(|x| x.as_str()).unwrap_or("");
            let remain = v.get("remain").and_then(|x| x.as_str()).unwrap_or("");
            let before = v.get("before").and_then(|x| x.as_str()).unwrap_or("");
            let after = v.get("after").and_then(|x| x.as_str()).unwrap_or("");
            if let Some(card_id) =
                op_paste_card(&mut doc, bid, url, remain, before, after, &mut focus_req)
            {
                persist.call(doc.read().clone(), title.read().clone(), data);
                spawn_resolve_card(doc, card_id, url.to_string(), title, data, persist.clone(), None, None);
                diag::log("EDIT", &format!("pasteCard {url} remain={}", remain.len()));
            }
        }
        "musicInput" => {
            // 音乐输入胶囊的粘贴/输入/回车复检：提出 URL 才
            // 转 loading 并解析（op_music_input 内含状态守卫
            // 与全套 Diag）；无 URL 时无动作、不落盘。via 标
            // 记来源（批 1 B-9：direct=胶囊本尊粘贴/输入、
            // paste-divert=engaged 时错位粘贴在 paste 阶段
            // 分流、paste-recover=原生落地后 input 阶段 diff
            // 回收），供 Diag 区分三路。
            let via = v.get("via").and_then(|x| x.as_str()).unwrap_or("");
            if !via.is_empty() {
                diag::log("EDIT", &format!("musicInput via {via} bid={bid}"));
            }
            let text = v.get("text").and_then(|x| x.as_str()).unwrap_or("");
            op_music_input(
                &mut doc,
                bid,
                text,
                &mut card_caret,
                &mut focus_req,
                title,
                data,
                persist,
            );
        }
        "musicFocusPrev" => {
            // 音乐胶囊段首退格收口（K4）：不删块，仅把焦点移
            // 回上一个可编辑单元末尾；无上一单元则无操作。胶
            // 囊保留，删除走卡片菜单明路。
            let d = doc.read().clone();
            if let Some(Loc::Top(i)) = find_loc(&d, bid) {
                let units = editable_units(&d);
                let prev = units.iter().rev().find(|u| match u {
                    Loc::Top(t) => *t < i,
                    Loc::Item(li, _) => *li < i,
                });
                if let Some(pu) = prev {
                    let n = node_at(&d, *pu);
                    let pid = n.id.clone().unwrap_or_default();
                    if !pid.is_empty() {
                        focus_req.set(Some((pid.clone(), plain_len(n))));
                        diag::trace(
                            "EDIT",
                            &format!("music input backspace -> focus prev {pid}"),
                        );
                    }
                }
            }
        }
        "musicFocusNext" => {
            // 音乐胶囊块末前向删除收口（K4 镜像）：不删块，
            // 仅把焦点移到下一个可编辑单元块首；无下一单元
            // 则无操作。胶囊保留，删除走卡片菜单明路。
            let d = doc.read().clone();
            if let Some(Loc::Top(i)) = find_loc(&d, bid) {
                let units = editable_units(&d);
                let next = units.iter().find(|u| match u {
                    Loc::Top(t) => *t > i,
                    Loc::Item(li, _) => *li > i,
                });
                if let Some(nu) = next {
                    let n = node_at(&d, *nu);
                    let pid = n.id.clone().unwrap_or_default();
                    if !pid.is_empty() {
                        focus_req.set(Some((pid.clone(), 0)));
                        diag::trace(
                            "EDIT",
                            &format!("music input delete -> focus next {pid}"),
                        );
                    }
                }
            }
        }
        "fileDropReject" => {
            // 外部文件拖入非图片拦截（桥 canvas 文件拖入
            // 路由）：与媒体选择路同提示 attach.image_only，
            // 不静默吞文件。
            let count = v.get("count").and_then(|x| x.as_u64()).unwrap_or(0);
            crate::failtoast::notice_warn(&crate::i18n::t("attach.image_only"), None);
            diag::log("EDIT", &format!("file drop reject count={count} src=editor-dispatch"));
        }
        "pasteImage" => {
            let name = v
                .get("name")
                .and_then(|x| x.as_str())
                .unwrap_or("image.png")
                .to_string();
            let mime = v
                .get("mime")
                .and_then(|x| x.as_str())
                .unwrap_or("image/png")
                .to_string();
            let b64 = v.get("b64").and_then(|x| x.as_str()).unwrap_or("").to_string();
            let bid_owned = bid.to_string();
            let persist2 = persist.clone();
            spawn(async move {
                let bytes = moment_core::base64::decode(&b64);
                if bytes.is_empty() {
                    diag::log("EDIT", "pasteImage: empty bytes");
                    return;
                }
                // 入店漏斗（fix1）：内容去重 + manifest
                // 指纹登记，与媒体/附件路同一单点；put
                // 失败投失败 toast（attachq 补齐：此前只
                // 有 Diag 无用户面）。粘贴字节源自桥 b64
                // 串（驻留形态属桥边界），包 Blob 后即
                // 弃字节、漏斗内全流式（任务36）。
                let size = bytes.len();
                let Some(blob) = crate::blobio::blob_from_bytes(&bytes, &mime)
                else {
                    diag::log("EDIT", "pasteImage: blob construct failed src=editor-dispatch");
                    return;
                };
                drop(bytes);
                let fid = match crate::attach::store_attachment(
                    manifest,
                    &name,
                    &mime,
                    &blob,
                    gen_id(),
                )
                .await
                {
                    Ok(stored) => stored.fid().to_string(),
                    Err(crate::attach::StoreErr::StorageFull) => {
                        crate::failtoast::notice_warn(
                            &crate::i18n::t("attach.storage_full"),
                            None,
                        );
                        diag::log_warn(
                            "EDIT",
                            &format!("pasteImage storage full: {size}B"),
                        );
                        return;
                    }
                    Err(crate::attach::StoreErr::Read(e)) => {
                        crate::failtoast::notice_warn(
                            &crate::i18n::t("attach.save_failed"),
                            Some(&format!("{e:?}")),
                        );
                        diag::log("EDIT", "pasteImage: blob read failed src=editor-dispatch");
                        return;
                    }
                    Err(crate::attach::StoreErr::Put(e)) => {
                        crate::failtoast::notice_warn(
                            &crate::i18n::t("attach.save_failed"),
                            Some(&format!("{e:?}")),
                        );
                        diag::log("EDIT", "pasteImage: idb put failed src=editor-dispatch");
                        return;
                    }
                };
                let mut d = doc.read().clone();
                if let Some(loc) = find_loc(&d, &bid_owned) {
                    let top = match loc {
                        Loc::Top(i) => i,
                        Loc::Item(li, _) => li,
                    };
                    let node = Node {
                        node_type: Some("image".to_string()),
                        id: Some(gen_id()),
                        children: Some(vec![]),
                        attrs: moment_core::Attrs {
                            file_id: Some(fid.clone()),
                            ..Default::default()
                        },
                        ..Default::default()
                    };
                    d.insert(top + 1, node);
                    doc.set(d.clone());
                    persist2.call(d, title.read().clone(), data);
                    diag::log("EDIT", &format!("pasteImage {fid} {size}B"));
                }
            });
        }
        "inputSync" => {
            // 批 4 B-4：打字 80ms 防抖增量同步（桥
            // scheduleInputSync 只带真打过字的块）——落真
            // doc 信号，消息循环按 coalesce=true 压栈
            // （600ms 爆发合并）；无变化则整条 no-op（不
            // set、不落盘），避免无谓重渲染与写盘。20s
            // sync 自此退兜底（其影子比对恒无变化）。编
            // 辑态块为非受控渲染（EditableDiv 初始 HTML
            // use_hook 锁定），doc.set 不回写活 DOM。
            coalesce = true;
            if let Some(map) = v.get("map") {
                let n_blocks = map.as_object().map(|o| o.len()).unwrap_or(0);
                let synced_bids: Vec<String> = map
                    .as_object()
                    .map(|o| o.keys().cloned().collect())
                    .unwrap_or_default();
                let map_str = map.to_string();
                let before_json = serde_json::to_string(&*doc.read()).unwrap_or_default();
                let mut d = doc.read().clone();
                apply_sync_map(&mut d, &map_str);
                if serde_json::to_string(&d).unwrap_or_default() != before_json {
                    // 派生重涂：落模型后同拍比对涂装差
                    // （S1；DOM 侧守卫在 __mnPaint）。
                    queue_inline_paints(&d, &synced_bids);
                    doc.set(d);
                    persist.call(doc.read().clone(), title.read().clone(), data);
                    // Diag 节流行（批 4 笔 2）：真实落模型
                    // 才计数，5s 窗口至多一行。
                    INPUT_SYNC_DIAG.with(|c| {
                        let (last, total) = c.get();
                        let total = total + 1;
                        let now = perf_now_ms();
                        if now - last >= 5000.0 {
                            diag::log(
                                "EDIT",
                                &format!("input sync applied ({n_blocks} blocks, total {total})"),
                            );
                            c.set((now, total));
                        } else {
                            c.set((last, total));
                        }
                    });
                }
            }
        }
        "sync" => {
            // 兜底自动同步（批 4 后口径）：只更新持久副本，
            // 不动正在编辑的 doc 信号；打字主通道是 inputSync
            if let Some(map) = v.get("map") {
                let map_str = map.to_string();
                let mut shadow = doc.read().clone();
                let before_json = serde_json::to_string(&shadow).unwrap_or_default();
                apply_sync_map(&mut shadow, &map_str);
                if serde_json::to_string(&shadow).unwrap_or_default() != before_json {
                    persist.call(shadow, title.read().clone(), data);
                    diag::log_once("autosync", "EDIT", "autosync applied");
                }
            }
        }
        _ => diag::log("EDIT", &format!("unknown op: {op} src=editor-dispatch")),
    }
    // 智能前缀扫描（原版在输入防抖尾部跑：文本落模型后扫
    // 全 doc 转首个命中段落）。挂在文本类消息（打字同步/
    // md 源输入/拆分/合并/粘贴文本）落定之后、同一消息内
    // 完成——与原版同属一个撤销步（消息循环按本消息前后
    // JSON 压栈）。斜杠面板/链接表单打开时跳过（原版
    // showSlash 守卫）。转换改了块文本，非受控 DOM 不会
    // 自己重渲染，按 dom_set 把新内容回写活 DOM 并落光
    // 标（__mnSetHtml）；焦点以转换落点为准（原版转换
    // 后 focusEditableWithCaret 覆盖此前落点）。MD 双态
    // 围栏（甲线 §2.5/F2）：源码编辑态中的块经 md_skip
    // 跳过、不被转换——旧「转换块清编辑态」臂随围栏失
    // 去命中面，已删。
    if matches!(
        op,
        "pasteSync" | "mdText" | "split" | "merge" | "mergeForward" | "pasteText" | "inputSync"
    )
        && panel.read().is_none()
        && link_for.read().is_none()
    {
        let md_skip = md_edit.read().clone();
        let changed_bids: Vec<String> = if op == "inputSync" {
            v.get("map")
                .and_then(|m| m.as_object())
                .map(|o| o.keys().cloned().collect())
                .unwrap_or_default()
        } else {
            vec![bid.to_string()]
        };
        // 智能前缀转换保 caret 相对位置（fix_web_caret_jump_
        // insert_paste + fill/打字路同病根治）：多行粘贴首行
        // 命中前缀时转换只回写首块 DOM，终局光标归粘贴末行
        // （旧口径覆写 focus_req 到首行末、光标跳上行实证）；
        // 单行粘贴/逐字打字/整段填入按前缀剥离量映射转换前
        // caret（旧口径落转换文末、越过光标后原文跳段尾实
        // 证：段首打「# 标题」于后文前、续打串段尾）。多行
        // 整块入模型尾行已拆段保全，caret 在尾行区则落末尾
        // 段对应偏移。无 caret 随行时维持转换文末旧口径。
        let raw_lens: std::collections::HashMap<String, usize> = {
            let d = doc.read().clone();
            changed_bids
                .iter()
                .filter_map(|b| {
                    find_loc(&d, b).map(|loc| {
                        (
                            b.clone(),
                            node_at(&d, loc).plain_text().encode_utf16().count(),
                        )
                    })
                })
                .collect()
        };
        if let Some((cid, fid, coff, dom_html, tail)) =
            apply_smart_prefix(&mut doc, md_skip.as_deref(), &changed_bids)
        {
            if op == "pasteText" {
                if let Some(html) = dom_html {
                    dom_set.set(Some((cid, html, coff)));
                }
                diag::log(
                    "EDIT",
                    &format!("smart prefix paste keep caret fid={fid} src=editor-dispatch"),
                );
            } else if dom_html.is_some()
                && matches!(op, "pasteSync" | "inputSync")
            {
                let caret_old = if op == "pasteSync" {
                    v.get("caret").and_then(|x| x.as_u64()).map(|x| x as usize)
                } else {
                    v.get("carets")
                        .and_then(|c| c.get(&cid))
                        .and_then(|x| x.as_u64())
                        .map(|x| x as usize)
                };
                let raw_len = raw_lens.get(&cid).copied().unwrap_or(0);
                match (caret_old, &tail) {
                    (Some(old), Some((tail_id, tail_len, first_len)))
                        if old > *first_len =>
                    {
                        // caret 在尾行区：落末尾段同相对偏移
                        // （raw 末尾 tail_len 长即末行文）。
                        let off = old
                            .saturating_sub(raw_len.saturating_sub(*tail_len))
                            .min(*tail_len);
                        if let Some(html) = dom_html {
                            dom_set.set(Some((cid, html, coff)));
                        }
                        focus_req.set(Some((tail_id.clone(), off)));
                        diag::log(
                            "EDIT",
                            &format!(
                                "smart prefix tail keep caret op={op} off={off} src=editor-dispatch"
                            ),
                        );
                    }
                    (Some(old), _) => {
                        let delta = raw_len.saturating_sub(coff);
                        let caret_new = old.saturating_sub(delta).min(coff);
                        if let Some(html) = dom_html {
                            dom_set.set(Some((cid, html, caret_new)));
                        }
                        focus_req.set(Some((fid, caret_new)));
                        diag::log(
                            "EDIT",
                            &format!(
                                "smart prefix keep caret op={op} old={old} new={caret_new} src=editor-dispatch"
                            ),
                        );
                    }
                    (None, Some((tail_id, tail_len, _))) => {
                        if let Some(html) = dom_html {
                            dom_set.set(Some((cid, html, coff)));
                        }
                        focus_req.set(Some((tail_id.clone(), *tail_len)));
                    }
                    (None, None) => {
                        if let Some(html) = dom_html {
                            dom_set.set(Some((cid, html, coff)));
                        }
                        focus_req.set(Some((fid, coff)));
                    }
                }
            } else {
                if let Some(html) = dom_html {
                    dom_set.set(Some((cid, html, coff)));
                }
                focus_req.set(Some((fid, coff)));
            }
            persist.call(doc.read().clone(), title.read().clone(), data);
        }
    }
    (false, coalesce)
}

//! W2 块编辑器：DOM contenteditable（每块一个，非受控——初始
//! HTML 只写一次，之后的键入完全归浏览器，Dioxus 重渲染不碰
//! 已挂载块的内容）+ JS 桥（回车分块/退格合并/斜杠面板/自动
//! 同步的事件采集与光标数学）+ Rust 侧模型操作（core 的行内
//! HTML 桥做 DOM⇄模型转换）。
//!
//! 拼音安全要点：组合输入期间 JS 桥不拦截任何按键（回车确认
//! 候选词不会被误判为分块）；结构操作的消息都自带块的当前
//! HTML，模型永远以 DOM 为准对齐。
//!
//! 子模块分工：bridge（JS 桥与卸载清理，桥 JS 本体在
//! editor/js/ 六文件按作用拆分）、cards（链接/音乐卡解析与音乐输入
//! 胶囊）、columns（双栏分界）、dispatch（桥消息分发与持
//! 久化落盘）、export（导出全链）、hooks（按域自定义
//! hooks：信号组/effect/接线，见 hooks/mod.rs）、layers
//! （页头坞/卡片菜单/编辑菜单层/背景底表/图文底表五个
//! rsx 子组件）、model（节点模型基础：构造/定位/谓词/
//! 字段读写，含布局 JSON 辅助与 wiki 反链缓存，三轮续
//! 入时间/id 基础）、ops（块操作：历史/劈分/合并/替换/
//! 粘贴/转换，含待恢复输入与附件落地）、render（斜杠
//! 表、块组件与斜杠面板）、sheets（菜单/背景层/文字层
//! 关闭动画与底表写回，三轮续入暗色推导）、title（标
//! 题显示口径与静态壳）、title_controller（标题编辑会
//! 话的唯一所有者）；本文件留编辑器主体（Editor 组件
//! 的状态编排与主干渲染、生命周期接线）。

use dioxus::prelude::*;
use moment_core::{
    editor_html_to_inlines, inlines_to_editor_html, inlines_to_editor_html_painted,
    inlines_to_html, BackupFile, Node,
};
use serde_json::{json, Map, Value};

use wasm_bindgen::JsCast;
use wasm_bindgen_futures::JsFuture;

use crate::blocks::BlockView;
use crate::diag;
use crate::persist;

mod bridge;
mod cards;
mod clipmat;
mod columns;
mod dispatch;
mod find;
pub(crate) mod export;
mod hooks;
use hooks::{
    pane_presentation, Columns, Contexts, ExportSignals, MenuSignals, PaneForm,
    PanePresentation, PanelFx, PersistFx, SheetSignals, TitleSession,
};
mod layers;
mod model;
mod ops;
mod render;
mod session;
mod sheets;
mod title;
mod title_controller;

use bridge::sync_editor_cleanup;
use dispatch::{
    apply_memo_to_data, build_memo_update, handle_bridge_msg, perf_now_ms, queue_inline_paints,
    save_memo_delta, PersistHandle,
};
use find::{use_find_shortcut, FindBar};
use layers::{BgSheetLayer, CardMenuLayer, MenuLayer, TextSheetLayer, TitleDock};
use sheets::{
    animate_bg_close, animate_menu_close, animate_text_sheet_close, bg_color_name,
    cancel_menu_close, darken_hex, is_dark_mode, save_sheet_text, stage_bg_color, BgAfter,
    MenuAfter, BG_COLORS,
};
use model::{
    apply_memo_layout, backlinks_cached, char_count, clear_type_fields, editable_units,
    empty_text_node,
    ensure_ids, find_loc, inlines_len, is_atomic_class, is_list_group_member,
    is_empty_para, is_text_block, layout_json, list_start, materialize_trails, new_block,
    gen_id, next_is_empty_para, node_at, node_at_mut, normalize_inline_forms,
    outside_survives,
    placeholder_shows, plain_len, remove_start_field, restore_focus, set_attr, set_list_start,
    shift_list_start, split_inlines_at, text_node, BacklinkCache, Loc,
};
use crate::timeutil::now_iso;
pub(crate) use model::warm_open_pure_paths;
use ops::{
    apply_smart_prefix, apply_sync_map, attach_file, handle_media_files, hist_collapse_slash_token, hist_push,
    normalize_md_src_text,
    op_convert, op_insert_media_placeholder, op_merge, op_merge_forward, op_move_block, op_paste_card, ConvertOutcome,
    op_paste_text, op_replace_range, op_split, step_redo, step_undo, HistSnap,
};
pub(crate) use ops::recover_pending_input;
use render::{push_md_src_dom, slash_record_recent, sync_arm_md_focus_at, sync_arm_md_focus_sel, md_seed_sel_len, text_runs, RunSeg, RunSegView, SlashPanel};
use export::{
    animate_export_close, begin_export_open, collect_export_assets, collect_export_files,
    doc_to_html, download_bytes, download_text, export_char_count, manifest_att_names,
    md_bundle_zip, memo_to_markdown, memo_to_markdown_asset_bundle,
    settle_export_on_resume, time_label, EXPORT_ANIM_CLOSING, EXPORT_ANIM_IDLE,
};
use cards::{extract_card_url, op_music_input, spawn_resolve_card};
use columns::{canonical_boundary, column_boundary, normalize_boundary};
use title::{flush_title_dom, TitleCapsule};

/// 媒体文件请求：给图文块换图，或卡片编辑态画廊格
/// 换图/追加。
#[derive(Clone, PartialEq)]
pub(crate) enum MediaReq {
    SetImage { bid: String },
    /// 卡片编辑态点画廊格换单图（index=Some，保图库的表示
    /// 形态）/ 点空态占位格追加所选（index=None）。
    GalleryPick { bid: String, index: Option<usize> },
}

/// 编辑器有效背景（原版 editorBg）：自定义色（深色压暗）优先，
/// 否则浅色 #DAE3F0（--color-editor-bg，与 --primary-bg 同值，verify §21 锁）/ 深色 #000。
/// App 外壳的根背景派生也用它（main.rs 单一写入者），口径必须
/// 只有一个实现。
pub(crate) fn effective_bg(bg: &Option<String>) -> String {
    match bg {
        Some(c) => {
            if is_dark_mode() {
                darken_hex(c)
            } else {
                c.clone()
            }
        }
        None => {
            if is_dark_mode() {
                "#000000".to_string()
            } else {
                "#DAE3F0".to_string()
            }
        }
    }
}

/// 编辑器锁定门（feat_note_lock）：锁定且本会话未解锁
/// 时只挂锁定屏——正文信号/桥/渲染一律不进场（内层
/// EditorInner 不挂载），任何入口（列表/搜索/wiki/
/// 深链）同门。验证通过会话解锁该篇后内层挂载；切
/// 后台重锁（note_lock 守望清会话）内层当场卸载退回
/// 锁定屏；离开编辑页（本组件卸载，含离页动画播满
/// 后）重锁该篇，下次打开重新验证。
#[component]
pub fn Editor(
    memo_id: String,
    data: Signal<BackupFile>,
    manifest: Signal<String>,
    gen: Signal<u32>,
    on_close: EventHandler<()>,
    on_open_wiki: EventHandler<String>,
    new_note_fp: Option<crate::new_note::Fingerprint>,
    closing: bool,
) -> Element {
    let memo_id_drop = memo_id.clone();
    use_drop(move || {
        crate::note_lock::session_relock(&memo_id_drop, "leave-editor");
    });
    {
        let memo_id = memo_id.clone();
        use_effect(move || {
            if crate::note_lock::reveal_pending(&memo_id) {
                let memo_id = memo_id.clone();
                spawn(async move {
                    crate::weather::sleep_ms(180).await;
                    crate::note_lock::clear_reveal(&memo_id);
                });
            }
        });
    }
    // peek 不订阅总数据（逐键 persist 写 data 不惊动门
    // 派生）；门状态变化恒伴随会话集变化（解锁/重锁/
    // 锁定/移除锁定都写 SESSION），订阅面在
    // session_unlocked 的 GlobalSignal 读上。
    let locked_title = {
        let d = data.peek();
        d.memos
            .iter()
            .find(|m| m.id.to_string() == memo_id)
            .filter(|m| crate::note_lock::is_masked(m, crate::note_lock::session_unlocked(&memo_id)))
            .map(|m| m.title.clone().unwrap_or_default())
    };
    if let Some(title) = locked_title {
        return rsx! {
            crate::note_lock_admin::LockScreen {
                memo_id: memo_id.clone(),
                title,
                on_close,
            }
        };
    }
    // 揭示交叉淡入（180ms 零位移）：锁定屏验证
    // 成功置揭示标记，内层淡入 + 锁定面纱淡出
    // 同拍交叉；180ms 后清标记摘纱。普通进编辑
    // 页无标记、认 280ms 滑入不变。
    let revealing = crate::note_lock::reveal_pending(&memo_id);
    rsx! {
        EditorInner {
            memo_id: memo_id.clone(),
            data,
            manifest,
            gen,
            on_close,
            on_open_wiki,
            new_note_fp,
            closing,
            reveal_fade: revealing,
        }
        if revealing {
            div { class: "lock-reveal-veil", aria_hidden: "true",
                span { class: "lock-screen-icon",
                    { crate::icons::Icon(crate::icons::IconProps { name: "lock".to_string(), size: 34, stroke_width: "1.8".to_string(), stroke: "var(--icon-safe)".to_string() }) }
                }
            }
            div { class: "lock-sr-status", role: "status",
                "{crate::i18n::t(\"lock.done_unlocked\")}"
            }
        }
    }
}

#[component]
fn EditorInner(
    memo_id: String,
    data: Signal<BackupFile>,
    manifest: Signal<String>,
    gen: Signal<u32>,
    on_close: EventHandler<()>,
    on_open_wiki: EventHandler<String>,
    /// 本会话新建备忘的创建指纹（None = 存量篇）：退出时
    /// 现值指纹与之等值即未编辑、整条丢弃不保存（用户
    /// 2026-12-15）；存量篇打开退出永不删。判据单源
    /// crate::new_note，落盘漏斗门 persist 同指纹。
    new_note_fp: Option<crate::new_note::Fingerprint>,
    /// 离页态（App 栈式交接）：关闭时本实例不卸载——App 把
    /// 它留在编辑器槽位、翻此 prop 在原地播 slideOut，出场
    /// 时长后由 App 统一卸载。进/出场动画由此 prop 派生
    /// （取代旧内部 page_closing 信号 + go_back 的 320ms
    /// 等待：串行交换下新页挂载长任务冻结进场首帧，见
    /// main.rs Nav 注释）。实例恒以当前态挂载（closing 只在
    /// 关闭后由 App 翻 true），故挂载期读到的恒为 false。
    closing: bool,
    /// 锁定揭示淡入（180ms 零位移，替 280ms 滑入）。
    reveal_fade: bool,
) -> Element {
    // 备忘交接（更严口径，用户 2026-11-25 定）：备忘自打开
    // 起全程由本实例自有——挂载首查一次性把备忘与本篇头
    // 像从总数据交接进实例（use_hook 定格），渲染/编辑路径
    // 不再回查总表：doc/title/bg/layout/updated_at/头像全
    // 部由实例信号持有（layout 与 updated_at 的会话内写点
    // 逐点镜像，见各写点注），外部变更（列表侧删除/导入替
    // 换等）不扰动打开中的实例；写回仍经 build_memo_update 的
    // 归属守卫（state_owner）落总数据。此前口径是「渲染期
    // 现查优先、挂载快照回退」，回退的现实触发（空备忘关
    // 闭即删除后留槽播出场、查无即回空模板会把离页首帧换
    // 成占位）由实例自有天然覆盖：删除后本实例改由离页条
    // 目持有渲染（main.rs LeavingEditor），自有备忘恒在。
    // hook 恒居组件首行；首次渲染备忘恒在（打开入口自列
    // 表/新建），交接为 None 仅余防御语义、与旧行为一致。
    let (memo_held, avatar_held) = use_hook(|| {
        let d = data.read();
        let memo = d
            .memos
            .iter()
            .find(|m| m.id.to_string() == memo_id)
            .cloned();
        let avatar = d
            .avatars
            .as_ref()
            .and_then(|a| a.get(&memo_id))
            .and_then(|v| v.as_str())
            .map(|s| s.to_string());
        (memo, avatar)
    });
    let Some(memo) = memo_held else {
        return rsx! { div { class: "empty", "{crate::i18n::t(\"editor.missing\")}" } };
    };

    // 待发尾巴恢复命中数（doc 初始化闭包写入、挂载后
    // effect 消费落盘）：跨闭包传值用 Rc<Cell>（同
    // BacklinkCache 的 use_hook 持有口径）。
    let tail_recovered = use_hook(|| std::rc::Rc::new(std::cell::Cell::new(0usize)));
    let tail_cell = tail_recovered.clone();
    // flow 分界编辑期冻结账（2026-12-28 双栏跟随审计，
    // 与 iOS 同账）：规范分界认估高，连续输入折行长高
    // 致分界漂移、编辑块跨栏迁移。编辑会话内冻结右栏
    // 首块 id（内层 None=右栏空恒文末），会话结束解冻
    // 重衡；independent 锚分界本不漂移。非响应式持有，
    // 渲染期读写不触发重渲。
    let frozen_flow_boundary = use_hook(|| {
        std::rc::Rc::new(std::cell::RefCell::new(
            Option::<Option<String>>::None,
        ))
    });
    let mut doc = use_signal(|| {
        let mut d = memo.doc.clone();
        ensure_ids(&mut d);
        // 待发尾巴恢复（批 4 链尾产品红根治）：卸载前桥
        // 存入保险丝的未落模型键入（启动恢复未覆盖的应
        // 用内卸载场景在此兜底）——与下方三项归一同位、
        // 赶在初始快照与撤销基线之前，恢复内容是打开态
        // 的一部分、不另记撤销步。
        let n_tail = recover_pending_input(&mut d, &memo.updated_at.0);
        if n_tail > 0 {
            tail_cell.set(n_tail);
            diag::log("EDIT", &format!("pending input recovered x{n_tail} (open)"));
        }
        // 尾随空段在打开时即模型化（原版 init 的 trail_ 推入
        // + ensureTrailing 首次同步入 docRef 的等价终点）；
        // 赶在 initial_doc_json 快照与撤销基线之前，快照口径
        // 与原版一致（尾随段是基础设施，不是用户输入）。
        let n = materialize_trails(&mut d, None);
        if n > 0 {
            diag::log("EDIT", &format!("trail materialized x{n} (open)"));
        }
        // 行内形态归一同位执行（见 normalize_inline_forms）：
        // 存量 bool 块在首次渲染前折成字面形态，会话内不再
        // 出现渲染形态翻转。
        let nb = normalize_inline_forms(&mut d);
        if nb > 0 {
            diag::log("EDIT", &format!("inline normalize x{nb} (open)"));
        }
        // MD-C10 围栏跨块合并同位执行（见 blocks::
        // merge_split_fences）：存量拆段围栏在首次渲染前
        // 并回一段，与原版 collectFenceGroup 的加载口径
        // 等价；赶在初始快照之前（同上两项）。
        let nf = crate::blocks::merge_split_fences(&mut d);
        if nf > 0 {
            diag::log("EDIT", &format!("fence merge x{nf} (open)"));
        }
        // 未聚焦存量物化（I5 登记②）：含原子段字
        // 面 MD 打开即承接，未聚焦只读面不留字面
        // **；有界批量、超限留失焦提交（deferred
        // 账随行）。normalize 之后跑（bool 标记折
        // 字面后同承接）、赶在初始快照前。
        let (ms, mc, md) =
            clipmat::materialize_atom_segments_on_open(&mut d, &gen_id());
        if ms > 0 || md > 0 {
            diag::log(
                "EDIT",
                &format!(
                    "mix open materialize scanned={ms} changed={mc} deferred={md} (open) src=editor-md"
                ),
            );
        }
        d
    });
    let title = use_signal(|| memo.title.clone().unwrap_or_default());
    // 原版 hasTyped 的等价追踪：doc/title 任一偏离初始快照即
    // 置位且不回落（打过字再删光也算 typed）。仅供空占位
    // 提示；新建未编辑丢弃改走创建指纹等值判（new_note，
    // 删空/撤销回初始同判等值，闩锁不再参与）。
    // 初始快照必须用 use_hook 锁定挂载值：组件体随每次重渲
    // 染重执行，若在此处直接 read 当前信号，「初始」会随输
    // 入同步漂移，typed 追踪与标题相等判定双双失效（实测：
    // 仅打标题的新备忘关闭时被误判为空而删除；原版
    // initialTitle 取打开时的 memo.title 快照，标题改过即
    // 不算空，见 src/app/editor.js handleClose）。
    let initial_doc_json =
        use_hook(|| serde_json::to_string(&doc.read().clone()).unwrap_or_default()).clone();
    let initial_title = use_hook(|| title.read().clone()).clone();
    // 状态归属 id（挂载锁定，同上两快照口径）：本实例的
    // doc/title 等全部挂载期状态只归属这一 id，persist 守
    // 卫以此校验写目标（见 build_memo_update）。实例身份由 App
    // 槽位键控重挂绑定备忘 id（main.rs），本值与 memo_id
    // prop 在实例生命内恒等——守卫是纵深防御：任何让 prop
    // 与状态归属分叉的回归都会被拒写，而非以新 id 写旧内
    // 容损坏目标篇存量。
    let state_owner = use_hook(|| memo_id.clone()).clone();
    let typed = hooks::use_typed(doc, title, initial_doc_json.clone(), initial_title.clone());

    let is_new = new_note_fp.is_some();
    let PanelFx { panel, focus_req, card_caret, slash_click, link_for, link_click, link_pos, media_req } = hooks::use_panel_fx(doc, is_new);

    let ExportSignals { mut show_export, export_closing, export_gen, export_anim, mut export_to_menu, ed_scroll } = hooks::use_export_signals();

    // 标题编辑会话开关（原版 editingTitle）：由 TitleController
    // 经 on_session 回报（聚焦 true / 失焦 false），仅供 S7 滚
    // 动翻转抑制消费。标题的文本与几何自全面重构起全归
    // TitleController 所有（title_controller.rs）：文本只在
    // compositionend/blur/Enter/Esc 时机经 on_commit 写回本
    // 信号，编辑器渲染路径不再持有任何标题布局状态（旧的
    // 布局锁存信号、组字信号与桥快照投影一并删除——多写者
    // 并发正是组字期几何翻转与光标双画的使能条件）。
    let title_editing = use_signal(|| false);
    // 深浅模式切换计数（原版监听 matchMedia change 后重算背景）
    let scheme_tick = use_signal(|| 0u32);
    // 页面进/出场（原版 editor.js 的 closing/animDone）：进场
    // slideIn 播完 320ms 摘除（page_anim_done）；出场由
    // closing prop 派生（App 栈式交接在原地翻 prop 播
    // slideOut 并计时卸载），不再有内部 page_closing 信号。
    let page_anim_done = use_signal(|| reveal_fade);
    let SheetSignals { text_sheet, sheet_edit, sheet_draft, text_sheet_closing, text_sheet_gen } = hooks::use_sheet_signals();

    let bg_init = memo.bg_color.clone();
    let layout_init = memo.layout.clone();
    // 实例自有 layout / updated_at（更严口径）：初值取交接
    // 备忘；会话内每个写总数据 layout 的写点（撤销/重做恢
    // 复、双栏开关、跨栏移动、首次落锚、关闭保存）与每个
    // build_memo_update 写回点（persist 句柄、关闭保存）都同笔
    // 镜像本信号，渲染与编辑路径只读本信号、不回查总表。
    let mut layout_sig = use_signal(|| layout_init.clone());
    let mut updated_sig = use_signal(|| memo.updated_at.clone());
    // 实例自有锁定态（feat_note_lock，同 layout 口径）：
    // 初值取交接备忘，菜单锁定/移除写点同笔镜像总数据
    // 与本信号；导出门与菜单行读本信号不回查总表。
    let locked_sig = use_signal(|| memo.is_locked());
    let Columns { avatar_url, dom_set, bg, twopane, wide, phone_landscape } = hooks::use_columns(data, memo_id.clone(), doc, bg_init, layout_init, avatar_held, layout_sig);

    let MenuSignals { mut menu_open, bg_open, mut menu_closing, mut menu_gen, bg_closing, bg_gen, bg_staged } = hooks::use_menu_signals();
    // 页内查找开合（feat_web_find）：菜单行/Cmd+F 唤起，查找栏本体 find::FindBar。
    let find_open = use_signal(|| false);

    // 编辑页失败提示走失败 toast 通道（failtoast，
    // 用户 2026-12-08 裁定去除原错误徽章浮点）：失败
    // 投瞬时 toast、本通道只留成功提示。
    // 成功提示仅保留导出 MD/HTML 两处 toast（用户
    // 2026-11-24 裁定：属比原版增强的调优——iOS 下载
    // 反馈近乎不可见，予以保留；附件成功不弹，块插入
    // 本身即反馈）。形态与备份页共用 settings::Toast
    // 同规格（seq 作 key、同文案必重挂、计时器按 seq
    // 校验卸载、Diag 一行；审计 G1/G2 编辑页半边）。
    let ed_status = crate::settings::Toast {
        msg: use_signal(String::new),
        seq: use_signal(|| 0u64),
        kind: use_signal(|| "info"),
        tag: "EDIT",
    };
    // 撤销/重做：文档 JSON 快照栈（与原版 use-history 的全量快照思路一致）
    // 基线 = 打开时的会话文档（含已模型化的尾随空段），撤销
    // 回到基线时尾随段仍在（与原版快照含 DOM 尾随段同口径）。
    let hist = use_signal(|| {
        vec![HistSnap {
            doc: serde_json::to_string(&doc.read().clone()).unwrap_or_default(),
            layout: layout_json(&layout_sig.read().clone()),
        }]
    });
    let hist_idx = use_signal(|| 0usize);
    // 撤销合并时钟（原版 use-history recordUndoPoint 口径）：
    // (最近一次连续输入压栈时刻 ms, 合并链是否活着)。600ms
    // 内连续输入替换栈顶；结构操作/撤销/重做断链。
    let hist_clock = use_signal(|| (0f64, false));
    let epoch = use_signal(|| 0u32);
    // 最近编辑块（桥消息维护）：菜单撤销/重做时恢复焦点的落点
    let focus_hint = use_signal(|| Option::<(String, usize)>::None);
    let Contexts { md_edit, active_edit, card_retry, wiki_nav, sel_block, card_edit, card_menu } = hooks::use_contexts(text_sheet, manifest);

    // 反向链接 targets 会话缓存（PERF 第八批 T2，见
    // backlinks_cached）：Rc+RefCell 非响应式持有，不订阅
    // 不触发重渲；随 Editor 实例生灭，跨篇导航重建一次。
    let bl_cache = use_hook(|| -> BacklinkCache {
        std::rc::Rc::new(std::cell::RefCell::new(std::collections::HashMap::new()))
    });

    let PersistFx { persist } = hooks::use_persist(memo_id.clone(), state_owner.clone(), tail_recovered.clone(), doc, title, data, updated_sig);

    let TitleSession { title_commit, title_session } = hooks::use_title_session(persist.clone(), doc, title, data, ed_scroll, title_editing);

    hooks::use_bridge_loop(memo_id.clone(), doc, title, data, panel, link_for, link_pos, focus_req, dom_set, md_edit, active_edit, sel_block, manifest, hist, hist_idx, hist_clock, epoch, focus_hint, ed_scroll, card_caret, card_menu, card_edit, media_req, persist.clone(), layout_sig);

    hooks::use_trail_materialize(doc, active_edit, md_edit);

    // 输入态上报（无痕提示条显隐单源）：任一输入面在场
    // 即输入态，全不在场即预览态；卸载复位防离页残留。
    let editor_input = try_use_context::<crate::blocks::EditorInput>();
    use_effect(move || {
        let input = active_edit.read().is_some()
            || md_edit.read().is_some()
            || *title_editing.read()
            || text_sheet.read().is_some()
            || card_edit.read().is_some();
        if let Some(ctx) = editor_input {
            if *ctx.0.peek() != input {
                let mut sig = ctx.0;
                sig.set(input);
                diag::log(
                    "EDIT",
                    &format!(
                        "editor input state={} verdict=ephemeral-banner-{} src=editor",
                        if input { "input" } else { "preview" },
                        if input { "hidden" } else { "shown" }
                    ),
                );
            }
        }
    });
    use_drop(move || {
        if let Some(ctx) = editor_input {
            let mut sig = ctx.0;
            sig.set(false);
        }
    });

    // 撤销统一注册守望：桥外直改 doc 的块/原子操作在此
    // 统一入历史栈（fix_web_undo_blocks_20261214）。
    hooks::use_history_watch(doc, hist, hist_idx, hist_clock, layout_sig);

    hooks::use_focus_requests(focus_req, dom_set);

    hooks::use_slash_click(doc, title, data, slash_click, focus_req, md_edit, dom_set, persist.clone(), active_edit, hist, hist_idx, hist_clock, layout_sig, manifest, memo_id.clone());
    hooks::use_link_submit(doc, title, data, link_click, link_for, persist.clone(), focus_req, active_edit, panel, hist, hist_idx, hist_clock, layout_sig);

    hooks::use_scroll_watch(panel, title_editing, ed_scroll, show_export, export_closing, menu_open, export_gen, export_anim, export_to_menu, menu_closing, menu_gen, bg_open);

    // 每笔记滚动位置恢复（2026-12-26 与 iOS 对齐）：挂载
    // 安装捕获/恢复，卸载经 sync_editor_cleanup 补捕摘除。
    hooks::use_scroll_restore(memo_id.clone(), is_new);

    hooks::use_esc_close(text_sheet, text_sheet_closing, text_sheet_gen, card_menu, card_edit, show_export, export_closing, menu_open, export_gen, export_anim, export_to_menu, menu_closing, menu_gen, bg_open, bg_closing, bg_gen, bg_staged, data, bg, link_for, panel, find_open, memo_id.clone());
    use_find_shortcut(find_open);

    hooks::use_resume_watch(show_export, export_closing, menu_open, export_gen, export_anim, export_to_menu);

    hooks::use_typed_mark(typed);

    // 新建指纹守望（等值↔偏离跃迁补笔，见 hooks/focus.rs
    // use_new_note_watch）：只改头像的首落盘与删空回等值
    // 的定删不依赖各编辑路自带 upsert。
    hooks::use_new_note_watch(new_note_fp.clone(), memo_id.clone(), doc, title, bg, avatar_url, locked_sig, data, persist.clone());

    hooks::use_scheme_watch(scheme_tick, bg);

    // 背景色延伸到安全区（背景同步根治后）：根背景由 App 外
    // 壳按页面状态派生、经唯一写者双路落地（html/body 内联
    // backgroundColor 为带区权威路径、:root 变量同值镜像；
    // 编辑页打开 = 本篇有效背景，其他页 = 根页面色）；换色的发
    // 起任务（set_bg）同步先行写入同值，故此处不再有刷新
    // effect——旧实现选色后 spawn eval + rAF 读 body 计算色
    // （须等 App 写完）刷新顶部渐变，实测恒晚其余层 1 帧起、
    // 顺序无保证时取旧色，已删；渐变改写装置本身亦已整套移
    // 除（见上方 scheme effect 注）。

    // 卸载清理（同步）：撤编辑器具名全局监听（含 scheme mq
    // 的 __mnSchemeCleanup）。
    // 教训（页面色泄漏根因）：旧实现把清理放在 use_drop 里
    // spawn 出去的 eval 中——spawn 依附组件作用域，卸载即被
    // 取消，清理一次都没执行过（探针实证：返回列表后
    // __mnEsc 仍为 function、html/body 内联背景永久残留）。
    // 清理必须在 use_drop 闭包内同步直调（sync_editor_cleanup）。
    // html/body 根背景由 App 派生，不在此处碰。
    let memo_id_drop = memo_id.clone();
    use_drop(move || {
        // 卸载收口（线 N）：暂存意图未消费即补发落
        // 盘（spawn_forever 不随卸载取消）——暂存时
        // 点的落库已由 stage 发起，本处只作同值重申
        // 与断点留痕，防暂存落库在途被整页卸载吞没。
        if let Some(c) = bg_staged.read().clone() {
            diag::log("EDIT", &format!("bg stage flush {c:?} src=drop"));
            stage_bg_color(data, &memo_id_drop, c);
        }
        sync_editor_cleanup();
        // 清理后普查（结果侧证据，诊断覆盖补齐）：stage/编辑
        // 器根/离页层计数与 body 子节点成行；#body-before-bg
        // 恒不存在（bbbg=false）是渐变改写装置已移除的长期
        // 证据。
        diag::log_census("EDIT");
    });

    hooks::use_card_hydrate(doc, title, data, persist.clone());
    hooks::use_card_retry(doc, title, data, card_retry, persist.clone());

    hooks::use_wiki_nav(wiki_nav, doc, title, data, persist.clone(), on_open_wiki.clone(), memo_id.clone());

    hooks::use_page_enter(closing, page_anim_done);

    hooks::use_sheet_mirror(text_sheet, sheet_draft, sheet_edit);

    // 返回：全量同步 → 指纹判定 → 落库/丢弃 → 关页。本次
    // 新建且现值指纹与创建指纹等值（未编辑，或编辑后删
    // 空/撤销回初始态）整条丢弃不保存、不进回收页；偏离
    // 任一字段照常保存；存量篇（new_note_fp=None）永不
    // 因空删除。旧判据（typed 闩锁 + 无文本/无卡/无背景/
    // 无头像/标题未改）整替：闩锁使删空回初始仍保存，
    // 且字段枚举漏项即误判，指纹全字段等值单源收口。
    let go_back = {
        let memo_id = memo_id.clone();
        let state_owner = state_owner.clone();
        let new_note_fp = new_note_fp.clone();
        move |_| {
            // 标题未提交文本先行落定：Controller 只在失焦等
            // 时机写标题信号，点返回不触发标题失焦（iOS 点
            // 按钮不转移焦点），在此同步失焦把会话提交了再
            // 走关闭流程（空备忘判定与落盘标题都读现值）。
            if let Some(v) = flush_title_dom() {
                let mut t = title;
                t.set(v);
            }
            let memo_id = memo_id.clone();
            let state_owner = state_owner.clone();
            let new_note_fp = new_note_fp.clone();
            spawn(async move {
                let mut eval = document::eval(
                    "dioxus.send(window.__mnSyncAll ? JSON.stringify(window.__mnSyncAll()) : '{}');",
                );
                let mut d = doc.read().clone();
                match eval.recv::<String>().await {
                    Ok(s) => apply_sync_map(&mut d, &s),
                    Err(e) => {
                        diag::log("EDIT", &format!("back-sync recv err: {e:?}"))
                    }
                }
                doc.set(d.clone());
                // 退出指纹（同步后 doc + 标题/背景/头像现
                // 值）与创建指纹比对，决策记 Diag。
                let discard = match &new_note_fp {
                    Some(initial) => {
                        // 退出指纹认暂存意图（线 N）：点
                        // 色即编辑，暂存未渲染生效时指
                        // 纹亦须见所选色，防新建空篇被
                        // 误判等值丢弃。
                        let eff_bg = bg_staged
                            .read()
                            .clone()
                            .unwrap_or_else(|| bg.read().clone());
                        let now = crate::new_note::Fingerprint::of(
                            &d,
                            &title.read(),
                            &eff_bg,
                            &avatar_url.read(),
                            *locked_sig.read(),
                        );
                        if now == *initial {
                            diag::log(
                                "EDIT",
                                &format!(
                                    "new note discard via=back id={memo_id} fingerprint equal src=new-note"
                                ),
                            );
                            true
                        } else {
                            diag::log(
                                "EDIT",
                                &format!(
                                    "new note keep via=back id={memo_id} diff={} src=new-note",
                                    now.diff_fields(initial).join(",")
                                ),
                            );
                            false
                        }
                    }
                    None => false,
                };
                if discard {
                    // 出场（栈式交接口径）：即刻 on_close——App
                    // 把本实例留在编辑器槽位翻 closing 播
                    // slideOut 并计时卸载（旧串行口径在此等待
                    // 320ms 播满才关页，已退役）。on_close 先于
                    // data.set 的次序与理由不动，见下注。
                    diag::trace("EDIT", "page exit slideOut");
                    // 先 on_close 再删数据：若先 data.set，App 会因
                    // sel_memo 查无此备忘而提前渲染列表并卸载编辑器，
                    // 本 spawn 随即在 save_backup 的 await 点被取消，
                    // on_close 永不执行、列表滚动恢复（S1）失效
                    //（实测：新建空备忘返回列表时滚动恒为 0）。
                    // 栈式交接下 on_close 只翻离页条目、实例以
                    // 槽位键留存，删除后本实例改由离页条目持有
                    // 渲染（不再依赖 data 查得此备忘）。
                    on_close.call(());
                    // 本体与头像条目同摘（等值时头像恒未改，
                    // 摘除只防残留条目成孤儿）；delete 笔定
                    // 删曾落盘副本（延迟落盘下通常无副本，
                    // delete 幂等），不进回收页。
                    let (envelope, avatar_removed) = {
                        let mut d = data.write();
                        d.memos.retain(|m| m.id.to_string() != memo_id);
                        let removed = d
                            .avatars
                            .as_mut()
                            .and_then(|a| a.as_object_mut())
                            .map(|av| av.remove(&memo_id).is_some())
                            .unwrap_or(false);
                        (persist::Envelope::of(&d), removed)
                    };
                    let delta = persist::MemoDelta {
                        upsert: None,
                        delete: Some(memo_id.clone()),
                        avatars_changed: avatar_removed,
                        envelope,
                    };
                    save_memo_delta(&delta).await;
                    return;
                }
                // 双栏开启时把归一化 layout 一并落库（原版
                // 保存路径 captureCurrentColumnLayout 口径）；
                // 当前 layout 读实例信号（与总数据同值）。
                let boundary = if *twopane.read() {
                    let cur = layout_sig.read().clone();
                    Some(column_boundary(&d, cur.as_ref()))
                } else {
                    None
                };
                // 守卫拒写（状态归属与写目标不一致）时整笔跳
                // 过保存：layout 派生同出自本实例 doc、随合并
                // 一并跳过；退出流程本身不受守卫拦截，下方
                // on_close 照常执行。保存 toast 只认真保存
                // 笔（拒写/丢弃空新建不发，2026-12-31）。
                let mut saved_toast: Option<(String, String)> = None;
                if let Some((mut memo, envelope)) = build_memo_update(
                    data,
                    &memo_id,
                    &state_owner,
                    d.clone(),
                    title.read().clone(),
                ) {
                    // 实例 updated_at 镜像（与 persist 句柄同
                    // 口径）：出场渲染的时间标签读实例态。
                    updated_sig.set(memo.updated_at.clone());
                    if let Some(b) = boundary {
                        let ids: Vec<String> = d
                            .iter()
                            .map(|n| {
                                n.id.as_ref()
                                    .map(|i| i.to_string())
                                    .unwrap_or_default()
                            })
                            .collect();
                        let (left, right) = ids.split_at(b.min(ids.len()));
                        let new_layout = moment_core::MemoLayout {
                            version: Some(1),
                            mode: Some("independent".to_string()),
                            left: Some(left.to_vec()),
                            right: Some(right.to_vec()),
                        };
                        memo.layout = Some(new_layout.clone());
                        layout_sig.set(Some(new_layout));
                    }
                    saved_toast = Some((
                        match memo.title.as_deref() {
                            Some(t) if !t.is_empty() => t.to_string(),
                            _ => crate::i18n::t("list.untitled"),
                        },
                        crate::list::time_ago(&memo.updated_at),
                    ));
                    apply_memo_to_data(data, &memo);
                    let delta = persist::MemoDelta {
                        upsert: Some(memo),
                        delete: None,
                        avatars_changed: false,
                        envelope,
                    };
                    save_memo_delta(&delta).await;
                }
                // 出场（原版 handleClose 尾段的次序保留、形态
                // 改栈式交接）：保存完成即刻 on_close，App 把
                // 本实例留在槽位翻 closing 播 slideOut 并计时
                // 卸载（旧口径在此等待 320ms 播满才卸载，已
                // 退役——等待期正是新页进场被串行门控的来源）。
                diag::trace("EDIT", "page exit slideOut");
                on_close.call(());
                // 返回首页保存反馈：勾+标题+时间 toast
                // （编辑页不常驻「已保存」）。
                if let Some((t, time)) = saved_toast {
                    crate::failtoast::notice_saved_note(&t, &time);
                }
            });
        }
    };


    let doc_snapshot = doc.read().clone();
    let panel_state = panel.read().clone();

    let bg_state = bg.read().clone();
    let words = char_count(&doc_snapshot);
    let sub_line = format!(
        "{} · {}",
        time_label(updated_sig.read().to_millis().unwrap_or(0)),
        crate::i18n::tf("editor.words", &[("n", &words.to_string())])
    );
    let ed_status_text = ed_status.msg.read().clone();
    let ed_status_seq = *ed_status.seq.read();
    let ed_status_kind = *ed_status.kind.read();
    let persist_attach = persist.clone();
    // 媒体文件选择完成：按 media_req 分发（替换块 / 图文换图）
    let on_media_files = {
        let persist = persist.clone();
        move |_| {
            let persist = persist.clone();
            spawn(async move {
                handle_media_files(doc, title, data, manifest, media_req, card_edit, &persist).await;
            });
        }
    };

    let _scheme = *scheme_tick.read();
    let scrolled = *ed_scroll.read() > 30.0;
    let avatar_state = avatar_url.read().clone();
    // 标题坞：胶囊子树已静态壳化（TitleCapsule，见 title.rs）
    // ——渲染路径不再计算标题的类/几何，全部归 TitleController。
    let meta_line = format!(
        "{} · {}",
        crate::list::time_ago(&updated_sig.read().clone()),
        crate::i18n::tf("editor.words", &[("n", &words.to_string())])
    );
    let twopane_state = *twopane.read();
    // 双栏（宽屏）：独立与流式同为两个物理栏容器、同一
    // 渲染，差异只在分栏来源与滚动形态——独立成员由
    // layout 锚决定（锚优先、无锚规范估高——
    // column_boundary）；流式不读不写 layout，分界恒为
    // 规范估高切分（canonical_boundary，文档内容的确定
    // 性纯函数，同文档同结果、重开一致）。宽屏流式不跨
    // 栏（用户 2026-11-24 裁定，覆盖 A-2 跨栏设计）：
    // 任何块都留在栏内，视觉与双栏一致。此前 flow 形态
    // 走 CSS 多列：成员由浏览器按实测高平衡，卡片/图片
    // 加载前后分界漂移、回来再进来块跨栏迁移。
    // 呈现形态单源（2026-12-30 用户裁定，Web only）：
    // 手机横屏隐藏独立滚动开关，未编辑双栏流式预览
    // （flow）、点击进编辑自动切原生单列、退出编辑
    // 回流式预览；Large 双栏双态不变、点按不切单
    // 列；窄屏竖屏恒单列。判定认 pane_presentation
    // （形态谓词 pane_form 单源派生的 wide/phone_
    // landscape 两信号 + 编辑态信号）。
    let pane_form_now = if *phone_landscape.read() {
        PaneForm::PhoneLandscape
    } else if *wide.read() {
        PaneForm::Large
    } else {
        PaneForm::Narrow
    };
    let editing_now = md_edit.read().is_some() || active_edit.read().is_some();
    let presentation =
        pane_presentation(pane_form_now, twopane_state, editing_now);
    let two_col = presentation == PanePresentation::Independent;
    let show_cols = presentation != PanePresentation::Single;
    // 分界来源记行（feat_web_diag_decision_coverage）：
    // columns.rs 三路（锚命中/锚失效回落/无锚规范）此前全
    // 静默，块跨栏迁移类问题无从读起；渲染热路径以
    // log_once 按（来源,分界）去重、稳态零新增行。
    let mut boundary_src = "single";
    let boundary = if two_col {
        // 分栏锚读实例 layout 信号（更严口径），不回查总表。
        let layout = layout_sig.read().clone();
        boundary_src = match &layout {
            Some(l) if normalize_boundary(&doc_snapshot, l).is_some() => "anchor",
            Some(_) => "anchor-dead-canonical",
            None => "canonical-unanchored",
        };
        column_boundary(&doc_snapshot, layout.as_ref())
    } else if show_cols {
        boundary_src = "flow-canonical";
        let canonical = canonical_boundary(&doc_snapshot);
        let editing_now = md_edit.read().is_some()
            || active_edit.read().is_some();
        if !editing_now {
            *frozen_flow_boundary.borrow_mut() = None;
            canonical
        } else {
            let mut frozen = frozen_flow_boundary.borrow_mut();
            match &*frozen {
                None => {
                    *frozen = Some(
                        doc_snapshot
                            .get(canonical)
                            .and_then(|n| n.id.as_ref().map(|i| i.to_string())),
                    );
                    canonical
                }
                Some(None) => doc_snapshot.len(),
                Some(Some(fid)) => match doc_snapshot
                    .iter()
                    .position(|n| n.id.as_deref() == Some(fid.as_str()))
                {
                    Some(idx) => idx,
                    None => {
                        *frozen = None;
                        canonical
                    }
                },
            }
        }
    } else {
        0
    };
    if two_col || show_cols {
        diag::log_once(
            &format!("col-boundary-{boundary_src}-{boundary}"),
            "EDIT",
            &format!(
                "columns boundary={boundary} via={boundary_src} doc={} src=editor-columns",
                doc_snapshot.len()
            ),
        );
    }
    // 尾随空段已在模型层（materialize_trails 于打开时与会
    // 话内 effect 补齐），渲染无需再算视图层尾随位置。
    // 游程划分（S2）：按流区间预计算渲染段；双栏左右栏
    // 各自成流、不跨栏成段（原版同流相邻才成组）。
    let editing_id = md_edit.read().clone();
    let active_id = active_edit.read().clone();
    // 批 11 MD-P2 单点化：段落 md 分类每渲染趟只算一次
    // （para_kinds 与 doc_snapshot 下标对齐），text_runs 的
    // 组员判定与 EditorBlock 的预览门控共同消费——此前两处
    // 各自 plain_text + md_classify 重跑。两个消费方都只需
    // 分类有无，故只存 bool（不克隆 MdKind 本体）。
    let para_kinds: Vec<bool> = doc_snapshot
        .iter()
        .map(|n| {
            n.block_type() == Some("paragraph")
                && !crate::blocks::has_inline_atom(n)
                && crate::blocks::md_classify(&n.plain_text()).is_some()
        })
        .collect();
    // PERF（第八批 T2）：三组 runs 此前每渲无条件全算，但
    // 渲染端只消费其中一组（宽屏用 left/right、窄屏用
    // all），另两组是纯浪费（每组逐块 plain_text +
    // md_classify）。按 show_cols 只算会被消费的组，未用
    // 组留空 Vec——rsx 分支与所用组严格对应，渲染结果
    // 不变。
    let (runs_all, runs_left, runs_right) = if show_cols {
        (
            Vec::new(),
            text_runs(
                &doc_snapshot,
                0..boundary,
                &para_kinds,
                editing_id.as_deref(),
                active_id.as_deref(),
            ),
            text_runs(
                &doc_snapshot,
                boundary..doc_snapshot.len(),
                &para_kinds,
                editing_id.as_deref(),
                active_id.as_deref(),
            ),
        )
    } else {
        (
            text_runs(
                &doc_snapshot,
                0..doc_snapshot.len(),
                &para_kinds,
                editing_id.as_deref(),
                active_id.as_deref(),
            ),
            Vec::new(),
            Vec::new(),
        )
    };
    let link_state = link_for.read().clone();
    let (link_x, link_top, link_bottom) = *link_pos.read();
    // 根节点进/出场三态（§39 F-2 迁全局表）：状态类承载
    // 于 styles/editor.css（#editor-root.page-anim-in/
    // out/none），时长/曲线字面量与原版一致、不走 var()
    // （与 .page-slide-in 跟随 --motion-page-transition
    // 的口径有意分叉）：关闭中 out（slideOut forwards）；
    // 进场 in（slideIn both）、animDone 后切 none 摘除。
    // 摘除不靠声明消失（旧内联 style 路的教训：dioxus-web
    // 的 style 保留路径只覆写不删属性、声明从 style 串
    // 消失不会从 CSSOM 移除、动画却常驻），none 类内显
    // 式 animation:none 覆写落定，与旧内联覆写语义逐值
    // 相同。
    let page_anim = if closing {
        "page-anim-out"
    } else if reveal_fade {
        "page-anim-reveal"
    } else if *page_anim_done.read() {
        "page-anim-none"
    } else {
        "page-anim-in"
    };

    rsx! {
        div {
            id: "editor-root",
            // 背景单源（fix_web_bg_root_single，2026-12-05）：
            // 本节点不再自带整屏背景——整屏背景由根色派生
            // 单点承载（编辑页在场时 html/body 内联
            // backgroundColor 与 --mn-root-bg 恒为本篇有效
            // 背景，与旧自有底逐值相同）。沿革：本节点自有底
            // 本为返回列表顶部白带定案（2026-11-23）的留置形
            // 态，前提是「与根色同值即非第二来源」；2026-12-05
            // 过滚接缝终判推翻该前提在过滚面的成立——真机
            // Diag 实证（SCROLLTRACE 过滚 32 采样 det/doc/ih/
            // vvh 全恒定、五路同色、erb 恰抵文档底）：唯编辑
            // 页把整屏背景托给元素层、其底边恰在文档底边，
            // 底部过滚时该边被拉入视口，与浏览器以根色对文
            // 档外区域的画布填充之间成同值绘制界面线（H-A2）。
            // 色值同源救不了界面边，唯撤层根治：本节点透明
            // 后，文档内由根背景透下、文档外由画布以同源根
            // 色填充，同一 paint 源、无元素底边可入视口。离
            // 页窗口内页面状态未提交（Nav 提交点后移），根
            // 派生同刻仍给出本篇有效背景，出场衬底即根色同
            // 值（与 2026-11-23 closing 改 transparent 旧案的分
            // 界：旧案失败于状态已提交、根已翻列表色；现行
            // 提交点后移使窗口内根恒为编辑色，见 main.rs 根
            // 色派生注）。稳态视觉逐值不变：默认 #DAE3F0 /
            // 自定义色 / 深色压暗皆经 effective_bg 在根上同
            // 一派生（set_bg 发起任务内先行直写同点）。
            class: "{page_anim}",
            button {
                class: "editor-fab left",
                aria_label: "{crate::i18n::t(\"editor.back_aria\")}",
                // 审计 E-9：原版 fab 为 onPointerDown 触发
                // （不等抬手）+ stopPropagation 防穿透。
                onpointerdown: move |e: Event<PointerData>| {
                    e.stop_propagation();
                    go_back(e);
                },
                dangerous_inner_html: "{crate::icons::back_markup()}",
            }
            button {
                class: "editor-fab right",
                aria_label: "{crate::i18n::t(\"editor.menu_aria\")}",
                // 审计 E-9：同返回 fab，pointerdown 触发。
                onpointerdown: move |e: Event<PointerData>| {
                    e.stop_propagation();
                    // 同 go_back：菜单动作（导出/删除等）读标题
                    // 信号前，先同步失焦落定标题会话。
                    if let Some(v) = flush_title_dom() {
                        let mut t = title;
                        t.set(v);
                    }
                    // 读信号现值而非渲染期快照：状态刚变而未重渲染时
                    // 快照会让开关方向反转（冒烟实测踩过）
                    if *menu_open.read() {
                        if *export_anim.read() == EXPORT_ANIM_CLOSING {
                            // 导出面板关闭中点按 = 改道回菜单，不
                            // 重排关闭（原版 toggleEditorMenu 与面
                            // 板状态机解耦、点按永不被面板吞掉；
                            // Rust 合并架构的等价落点是关闭照常落
                            // 定、终点由全关改为菜单）。去向在关
                            // 闭完成时按 export_to_menu 现值结算
                            // （见 animate_export_close），计时与
                            // 动画不重启；已是回菜单去向时无操作。
                            if !*export_to_menu.read() {
                                export_to_menu.set(true);
                                diag::log("EDIT", "export close diverted to menu");
                            }
                        } else if *show_export.read() {
                            animate_export_close(show_export, export_closing, menu_open, export_gen, export_anim, export_to_menu, false);
                        } else if *menu_closing.read() {
                            // 关闭中再按 = 重开（原版 toggle 在
                            // menuClosing 时走 openEditorMenu 清计时）
                            cancel_menu_close(menu_gen, menu_closing);
                        } else {
                            animate_menu_close(menu_open, menu_closing, menu_gen, MenuAfter::None, show_export, export_closing, export_gen, export_anim, bg_open);
                        }
                    } else {
                        // 开菜单（原版 openEditorMenu 口径）：挂载即
                        // closing 态，双 rAF 后撤下让 transition 弹
                        // 簧入场；入场代际守卫——未落定即被关闭/重
                        // 开取代时不得把面板翻回。
                        let gen = *menu_gen.read() + 1;
                        menu_gen.set(gen);
                        spawn(async move {
                            let mut eval = document::eval(
                                "dioxus.send(window.__mnSyncAll ? JSON.stringify(window.__mnSyncAll()) : '{}');",
                            );
                            let mut d = doc.read().clone();
                            if let Ok(s) = eval.recv::<String>().await {
                                apply_sync_map(&mut d, &s);
                                doc.set(d.clone());
                                hist_push(
                                    hist,
                                    hist_idx,
                                    hist_clock,
                                    HistSnap {
                                        doc: serde_json::to_string(&d)
                                            .unwrap_or_default(),
                                        layout: layout_json(&layout_sig.read().clone()),
                                    },
                                    false,
                                );
                            }
                            if *menu_gen.read() != gen {
                                return;
                            }
                            menu_closing.set(true);
                            menu_open.set(true);
                            // 同 begin_export_open 的双触发口径：
                            // rAF 为主、setTimeout 兜底防唤醒丢失
                            let mut eval2 = document::eval(
                                "requestAnimationFrame(() => requestAnimationFrame(() => dioxus.send(null))); setTimeout(() => dioxus.send(null), 150);",
                            );
                            let _ = eval2.recv::<Value>().await;
                            if *menu_gen.read() != gen {
                                return;
                            }
                            menu_closing.set(false);
                        });
                    }
                },
                dangerous_inner_html: "{crate::icons::dots_markup()}",
            }
            // 页头坞必须是 fab 的兄弟节点（拆分前结构）：坞为
            // position:fixed 且以视口定位，一旦嵌进 fab button，
            // button 的 backdrop-filter 会成为 fixed 的包含块，
            // 坞被压进 46px 按钮盒并推出视口（批 14 二轮拆分
            // 时闭合括号错位一格所致，box 全量 7 套同签名红）。
            TitleDock { memo_id: memo_id.clone(), initial_title: initial_title.clone(), meta_line, scrolled, avatar_state, avatar_url, data, title_commit, title_session }
            if !ed_status_text.is_empty() {
                // key = seq（非文案）：同文案重触发也重挂（审计
                // G1）；形态与备份页同规格全宽条（审计 G2）。
                // 现仅导出 MD/HTML 成功 toast 走此通道，
                // 失败一律 failtoast。
                div { key: "{ed_status_seq}", class: "backup-toast",
                    if ed_status_kind == "info" {
                        span { class: "backup-toast-spinner" }
                    } else if ed_status_kind == "success" {
                        span { class: "backup-toast-icon", dangerous_inner_html: "{crate::icons::svg_markup(\"check-circle\", 19, \"2.5\", \"var(--color-success-fg)\")}" }
                    } else {
                        span { class: "backup-toast-icon", dangerous_inner_html: "{crate::icons::svg_markup(\"x-circle\", 19, \"2.5\", \"var(--color-danger-fg)\")}" }
                    }
                    span { class: "backup-toast-text", "{ed_status_text}" }
                }
            }
            CardMenuLayer { card_menu, card_edit, sel_block, doc, title, data, persist: persist.clone() }
            MenuLayer { memo_id: memo_id.clone(), memo_updated: updated_sig.read().clone(), doc, title, data, manifest, persist: persist.clone(), menu_open, menu_closing, menu_gen, show_export, export_closing, export_gen, export_anim, export_to_menu, bg_open, twopane, hist, hist_idx, hist_clock, epoch, avatar_url, bg, focus_req, focus_hint, ed_msg: ed_status.msg, ed_seq: ed_status.seq, ed_kind: ed_status.kind, layout_sig, find_open, locked: locked_sig }
            // toolbar 位插件命令胶囊行
            // （PHASE3 §3，底部悬浮；无
            // 可见命令不呈现）。
            crate::plugin_host::PluginCommandBar {
                data, manifest,
                placement: "toolbar".to_string(),
                memo_id: memo_id.clone(),
                locked: *locked_sig.read()
                    && !crate::note_lock::session_unlocked(&memo_id),
            }
            BgSheetLayer { bg_open, bg_closing, bg_gen, bg_staged, bg, bg_state: bg_state.clone(), data, memo_id: memo_id.clone() }
            FindBar { open: find_open }
            // A-3 登记（批 14，2026-11-25 判定不做）：编辑页根
            // 节点层级与原版差一层——原版两层（.editor-stage
            // 动画+背景 / 内容），Rust 三层（.editor-stage →
            // .detail → .editor-pad）。computed 已接近（.detail
            // 自带 min-height/position:relative，根层无额外
            // 声明），压层须动 .editor-stage 的动画包含块与
            // go_back 出场机制，回归风险高于收益，保留三层
            // 现状关单；若日后过渡机制再改版，可一并重估。
            div {
                class: if twopane_state { "detail spread" } else { "detail" },
                key: "{epoch}",
                div { class: "editor-pad editor-spread",
                    if show_cols {
                        div { class: {
                            let mut c = if two_col { "editor-body is-independent-scroll".to_string() } else { "editor-body is-flow-columns".to_string() };
                            if !*typed.read()
                                && doc_snapshot.len() == 1
                                && doc_snapshot[0].node_type.as_deref() == Some("paragraph")
                                && placeholder_shows(&doc_snapshot[0])
                            {
                                c.push_str(" show-placeholder");
                            }
                            c
                        },
                            div { class: "editor-column", "data-editor-column": "left",
                                for seg in runs_left.iter() {
                                    {
                                        let nodes: Vec<Node> = seg.idxs().iter().map(|&i| doc_snapshot[i].clone()).collect();
                                        let first_bid = nodes.first().and_then(|n| n.id.clone()).unwrap_or_default();
                                        let key_mid = match seg {
                                            RunSeg::Text(_) => format!("run-{first_bid}"),
                                            RunSeg::ListGroup(_) => format!("lg-{first_bid}"),
                                            _ => first_bid.clone(),
                                        };
                                        let seg_pmd = match seg { RunSeg::Single(bi) => para_kinds[*bi], _ => false };
                                        rsx! {
                                            RunSegView { key: "{epoch}-{key_mid}", seg: seg.clone(), nodes, gen, doc, title, data, persist: persist.clone(), media_req, para_md: seg_pmd }
                                        }
                                    }
                                }
                            }
                            div { class: "editor-column", "data-editor-column": "right",
                                for seg in runs_right.iter() {
                                    {
                                        let nodes: Vec<Node> = seg.idxs().iter().map(|&i| doc_snapshot[i].clone()).collect();
                                        let first_bid = nodes.first().and_then(|n| n.id.clone()).unwrap_or_default();
                                        let key_mid = match seg {
                                            RunSeg::Text(_) => format!("run-{first_bid}"),
                                            RunSeg::ListGroup(_) => format!("lg-{first_bid}"),
                                            _ => first_bid.clone(),
                                        };
                                        let seg_pmd = match seg { RunSeg::Single(bi) => para_kinds[*bi], _ => false };
                                        rsx! {
                                            RunSegView { key: "{epoch}-{key_mid}", seg: seg.clone(), nodes, gen, doc, title, data, persist: persist.clone(), media_req, para_md: seg_pmd }
                                        }
                                    }
                                }
                            }
                        }
                    } else {
                        div { class: if !*typed.read()
                            && doc_snapshot.len() == 1
                            && doc_snapshot[0].node_type.as_deref() == Some("paragraph")
                            && placeholder_shows(&doc_snapshot[0])
                        { "editor-body show-placeholder" } else { "editor-body" },
                            for seg in runs_all.iter() {
                                {
                                    let nodes: Vec<Node> = seg.idxs().iter().map(|&i| doc_snapshot[i].clone()).collect();
                                    let first_bid = nodes.first().and_then(|n| n.id.clone()).unwrap_or_default();
                                    let key_mid = match seg {
                                        RunSeg::Text(_) => format!("run-{first_bid}"),
                                        RunSeg::ListGroup(_) => format!("lg-{first_bid}"),
                                        _ => first_bid.clone(),
                                    };
                                    let seg_pmd = match seg { RunSeg::Single(bi) => para_kinds[*bi], _ => false };
                                    rsx! {
                                        RunSegView { key: "{epoch}-{key_mid}", seg: seg.clone(), nodes, gen, doc, title, data, persist: persist.clone(), media_req, para_md: seg_pmd }
                                    }
                                }
                            }
                        }
                    }
                }
                {
                    // 反向链接（原版 editor.js:3271-3284）：引用本篇
                    // 标题的备忘现算列表，非空才渲染；条目点击直接
                    // 导航（来源必存在，不新建）。切篇前先落盘。
                    // 更严口径的保留例外：此处是对「其它备忘」的
                    // 跨篇查询（与列表页读总表同类），本篇字段零
                    // 读取——目标标题取实例 title 信号、memo_id
                    // 仅作命中键；本篇状态不经此回流。
                    let backlinks = backlinks_cached(&bl_cache, &data.read().memos, &memo_id, &title.read());
                    if backlinks.is_empty() {
                        rsx! {}
                    } else {
                        let bl_aria = crate::i18n::t("editor.backlinks_aria");
                        let bl_title = crate::i18n::t("editor.backlinks");
                        rsx! {
                            section { class: "wiki-backlinks", "aria-label": "{bl_aria}",
                                h2 { class: "wiki-backlinks-title", "{bl_title}" }
                                div { class: "wiki-backlinks-list",
                                    for (sid, stitle) in backlinks.iter() {
                                        {
                                            let stitle = stitle.clone();
                                            let persist_b = persist.clone();
                                            let label = if stitle.trim().is_empty() { crate::i18n::t("editor.untitled") } else { stitle.clone() };
                                            rsx! {
                                                button {
                                                    key: "{sid}",
                                                    r#type: "button",
                                                    class: "wiki-backlink",
                                                    onclick: move |_| {
                                                        persist_b.call(doc.read().clone(), title.read().clone(), data);
                                                        diag::log("WIKI", &format!("backlink -> '{stitle}'"));
                                                        on_open_wiki.call(stitle.clone());
                                                    },
                                                    "{label}"
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
            input {
                id: "file-attach",
                r#type: "file",
                accept: "image/*,application/pdf,text/plain,application/msword,application/vnd.openxmlformats-officedocument.wordprocessingml.document",
                multiple: true,
                class: "hidden-input",
                onchange: move |_| {
                    animate_menu_close(menu_open, menu_closing, menu_gen, MenuAfter::None, show_export, export_closing, export_gen, export_anim, bg_open);
                    show_export.set(false);
                    let persist = persist_attach.clone();
                    spawn(async move {
                        attach_file(doc, title, data, manifest, &persist).await;
                    });
                },
            }
            input {
                id: "file-media",
                r#type: "file",
                accept: "image/*",
                multiple: true,
                class: "hidden-input",
                onchange: on_media_files,
            }
            TextSheetLayer { text_sheet, text_sheet_closing, text_sheet_gen, sheet_edit, sheet_draft, doc, title, data, persist: persist.clone() }
            if let Some((bid, filter, ax, atop, abottom)) = panel_state {
                SlashPanel { bid, filter, locked: *locked_sig.read() && !crate::note_lock::session_unlocked(&memo_id), anchor_x: ax, anchor_top: atop, anchor_bottom: abottom, panel, slash_click, link_for, link_pos, link_click }
            } else if let Some(bid) = link_state {
                SlashPanel { bid, filter: String::new(), locked: *locked_sig.read() && !crate::note_lock::session_unlocked(&memo_id), anchor_x: link_x, anchor_top: link_top, anchor_bottom: link_bottom, panel, slash_click, link_for, link_pos, link_click }
            }
        }
    }
}



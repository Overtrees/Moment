//! 双栏组 hooks（批 14 三轮自 editor.rs 拆出）：头像/
//! DOM 回写/背景色信号、双栏与宽屏判定及监听、双栏首
//! 次落锚。段内代码逐字搬移；仅 bg/layout 两处信号初
//! 始值改由调用点以挂载快照求值后传入（求值时点与原
//! 闭包同位），其余不变。

use super::super::*;

/// 双栏组信号（use_columns 返回）。
pub(in crate::editor) struct Columns {
    pub(in crate::editor) avatar_url: Signal<Option<String>>,
    pub(in crate::editor) dom_set: Signal<Option<(String, String, usize)>>,
    pub(in crate::editor) bg: Signal<Option<String>>,
    pub(in crate::editor) twopane: Signal<bool>,
    pub(in crate::editor) wide: Signal<bool>,
    pub(in crate::editor) phone_landscape: Signal<bool>,
}

/// 视口形态（2026-12-27 双栏裁定，Web 按视口同口径）：
/// Large=Duo/iPad/桌面（双栏默认可开、沿用记录）；PhoneLandscape=
/// 手机横屏（开关在更多菜单、默认关手动开）；
/// Narrow=窄屏竖屏（开关隐藏、双栏不生效）。
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(in crate::editor) enum PaneForm {
    Narrow,
    PhoneLandscape,
    Large,
}

pub(in crate::editor) fn pane_form(w: f64, h: f64) -> PaneForm {
    // 模式可达谓词与 iOS twoPaneVisible 同账三式
    // （2026-12-28）：大屏通用式（768×600 或宽
    // ≥1100）、手机横屏长边 ≥844（6.1 档起）且
    // 高 ≤560；667/812 横屏不可达双栏（开关隐藏、
    // 恒单列）。F12 用户裁定（2026-12-28 17:20）：
    // Web 扩宽 ≥600 入双栏不认方向（Duo 展开竖
    // 669×951 与 iOS 同账；iPad 分屏/桌面窄窗同宽
    // 入双栏为接受后果），唯手机横屏形（横向且
    // 高 ≤560、长边 <844）仍认 844 式恒单列不回归。
    if w > h && w >= 844.0 && h <= 560.0 && h > 0.0 {
        PaneForm::PhoneLandscape
    } else if (w >= 768.0 && h >= 600.0)
        || w >= 1100.0
        || (w >= 600.0 && !(w > h && h <= 560.0))
    {
        PaneForm::Large
    } else {
        PaneForm::Narrow
    }
}

/// 双栏呈现形态（2026-12-30 用户裁定，Web only）：
/// PhoneLandscape 隐藏独立滚动开关——未编辑时双栏
/// 流式预览（flow 呈现、整页流式滚动、渲染布局不
/// 变），点击进入编辑自动切原生单列承接既有编辑链
/// （光标/组字/键盘/面板），退出编辑回流式预览；
/// Large 独立滚动开关与 flow/independent 双态不变
/// （点按不切单列）；Narrow 恒单列。editing 认编辑
/// 态信号（md_edit/active_edit 任一在席）。
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(in crate::editor) enum PanePresentation {
    Single,
    Flow,
    Independent,
}

pub(in crate::editor) fn pane_presentation(
    form: PaneForm,
    twopane: bool,
    editing: bool,
) -> PanePresentation {
    match form {
        PaneForm::PhoneLandscape => {
            if editing {
                PanePresentation::Single
            } else {
                PanePresentation::Flow
            }
        }
        PaneForm::Large => {
            if twopane {
                PanePresentation::Independent
            } else {
                PanePresentation::Flow
            }
        }
        PaneForm::Narrow => PanePresentation::Single,
    }
}

fn current_form() -> PaneForm {
    web_sys::window()
        .map(|w| {
            pane_form(
                w.inner_width().ok().and_then(|v| v.as_f64()).unwrap_or(0.0),
                w.inner_height().ok().and_then(|v| v.as_f64()).unwrap_or(0.0),
            )
        })
        .unwrap_or(PaneForm::Narrow)
}

pub(in crate::editor) fn use_columns(
    mut data: Signal<BackupFile>,
    memo_id: String,
    doc: Signal<Vec<Node>>,
    bg_init: Option<String>,
    layout_init: Option<moment_core::MemoLayout>,
    avatar_init: Option<String>,
    mut layout_sig: Signal<Option<moment_core::MemoLayout>>,
) -> Columns {
// 本篇头像（原版 per-note avatar，存 backup.avatars[memoId]）：
// 初值由调用点在打开交接时一次性捕获传入（实例自有口
// 径），会话内变更走 TitleDock 换头像路径写本信号，不回
// 查总数据。
let avatar_url = use_signal(|| avatar_init);
let dom_set = use_signal(|| Option::<(String, String, usize)>::None);
// 背景色 / 双栏：存 memo 类型字段（bgColor、layout）。
let bg = use_signal(|| bg_init);
let form_init = current_form();
let mut twopane = use_signal(|| {
    // 手机横屏默认关（手动开）：不认 layout/全局偏好
    // 的开态，进横屏亦由形态监听关断（见下）。
    if form_init == PaneForm::PhoneLandscape {
        return false;
    }
    let layout = layout_init.as_ref();
    if let Some(mode) = layout.and_then(|l| l.mode.as_deref()) {
        return mode == "independent";
    }
    if layout.is_some() {
        // G-2（A-2 批翻转）：layout 存在但无 mode 时默认
        // independent，与原版 normalize 缺 mode 口径对齐
        // （editor.render.js）。旧 twoPane 形已由迁移通道
        // 归一为 mode（§2.2），主线不再读。此类 layout 只
        // 来自导入的旧/手写备份；首次宽屏打开后落锚/关存
        // 路径会将其归一为带 mode 的完整形状（名单合法者
        // 名单不动）。
        return true;
    }
    web_sys::window()
        .and_then(|w| w.local_storage().ok().flatten())
        .and_then(|st| st.get_item("sj_editor_independent_scroll").ok().flatten())
        .map(|v| v == "1")
        // Duo/iPad/桌面默认可开：开关常驻、开后沿用
        // 偏好/layout；无记录默认关不擅自改阅读形态。
        .unwrap_or(false)
});
// 可双栏判定（形态单源 pane_form）：Large 与手机
// 横屏可双栏（开关可见），窄屏竖屏不可（开关 CSS
// 同谓词隐藏）。matchMedia 三形态监听 + resize 兜底
// 以形态码回送；进手机横屏关断双栏（默认关手动开，
// 不沿用大屏/偏好的开态）。
let mut wide = use_signal(|| form_init != PaneForm::Narrow);
let mut phone_landscape = use_signal(|| form_init == PaneForm::PhoneLandscape);
use_effect(move || {
    spawn(async move {
        let mut eval = document::eval(
            "(() => { if (window.__mnWideCleanup) window.__mnWideCleanup(); const form = () => { const w = innerWidth, h = innerHeight; return (w > h && w >= 844 && h <= 560 && h > 0) ? 'phone-landscape' : ((w >= 768 && h >= 600) || w >= 1100 || (w >= 600 && !(w > h && h <= 560))) ? 'large' : 'narrow'; }; let last = form(); const h = () => { const f = form(); if (f !== last) { last = f; dioxus.send(f); } }; addEventListener('resize', h); window.__mnWideCleanup = () => { removeEventListener('resize', h); window.__mnWideCleanup = null; }; dioxus.send(last); })();",
        );
        while let Ok(v) = eval.recv::<String>().await {
            let can = v != "narrow";
            if *wide.peek() != can {
                wide.set(can);
            }
            let pl = v == "phone-landscape";
            if *phone_landscape.peek() != pl {
                phone_landscape.set(pl);
            }
            if v == "phone-landscape" && *twopane.peek() {
                twopane.set(false);
                crate::diag::trace(
                    "EDIT",
                    "twopane off (phone landscape default)",
                );
            }
        }
    });
});
// 双栏落锚（原版 captureColumnLayout 在独立滚动启用时
// 捕获成员并落库的口径）：独立双栏首次渲染且备忘尚无
// 有效 layout 锚时，按规范估高分界一次性落锚；此后成
// 员由锚决定，不随编辑、卡片加载、会话漂移。只写
// extra.layout，不动 doc/title/updated_at。
let mut col_anchor_done = use_signal(|| false);
{
    let memo_id = memo_id.clone();
    use_effect(move || {
        if *col_anchor_done.read() {
            return;
        }
        if !(*twopane.read() && *wide.read()) {
            return;
        }
        let d = doc.read().clone();
        // 已锚判定读实例 layout（写点全镜像后与总数据同
        // 值），不回查总表。
        let anchored = layout_sig
            .read()
            .clone()
            .and_then(|l| normalize_boundary(&d, &l))
            .is_some();
        col_anchor_done.set(true);
        if anchored || d.len() < 2 {
            return;
        }
        let b = canonical_boundary(&d);
        let ids: Vec<String> = d
            .iter()
            .map(|n| n.id.as_ref().map(|i| i.to_string()).unwrap_or_default())
            .collect();
        let (left, right) = ids.split_at(b.min(ids.len()));
        let new_layout = moment_core::MemoLayout {
            version: Some(1),
            mode: Some("independent".to_string()),
            left: Some(left.to_vec()),
            right: Some(right.to_vec()),
        };
        let mut memo = persist::memo_clone(&data.read(), &memo_id);
        if let Some(m) = memo.as_mut() {
            m.layout = Some(new_layout.clone());
        }
        if let Some(m) = &memo {
            apply_memo_to_data(data, m);
        }
        layout_sig.set(Some(new_layout));
        diag::trace("EDIT", &format!("column anchor captured boundary={b}"));
        let envelope = persist::Envelope::of(&data.read());
        spawn(async move {
            if let Some(m) = memo {
                let delta = persist::MemoDelta {
                    upsert: Some(m),
                    delete: None,
                    avatars_changed: false,
                    envelope,
                };
                save_memo_delta(&delta).await;
            }
        });
    });
}
    Columns { avatar_url, dom_set, bg, twopane, wide, phone_landscape }
}

#[cfg(test)]
mod pane_form_tests {
    use super::{pane_form, pane_presentation, PaneForm, PanePresentation};

    /// 双栏形态负对照（2026-12-27 裁定）：手机横屏
    /// 可开但非大屏、窄屏竖屏不可、Duo/iPad 大屏。
    #[test]
    fn form_classification() {
        assert_eq!(pane_form(852.0, 393.0), PaneForm::PhoneLandscape);
        assert_eq!(pane_form(844.0, 390.0), PaneForm::PhoneLandscape);
        // 负对照：6.1 档以下横屏不可达双栏（iOS 同账）
        assert_eq!(pane_form(812.0, 375.0), PaneForm::Narrow);
        assert_eq!(pane_form(667.0, 375.0), PaneForm::Narrow);
        assert_eq!(pane_form(393.0, 852.0), PaneForm::Narrow);
        assert_eq!(pane_form(540.0, 720.0), PaneForm::Narrow);
        // F12 负对照：宽 ≥600 竖屏入双栏（Duo 展开竖
        // 669×951），599 边界恒单列，横屏小档不回归。
        assert_eq!(pane_form(669.0, 951.0), PaneForm::Large);
        assert_eq!(pane_form(600.0, 900.0), PaneForm::Large);
        assert_eq!(pane_form(599.0, 900.0), PaneForm::Narrow);
        assert_eq!(pane_form(700.0, 500.0), PaneForm::Narrow);
        assert_eq!(pane_form(1114.0, 720.0), PaneForm::Large);
        assert_eq!(pane_form(820.0, 1180.0), PaneForm::Large);
        assert_eq!(pane_form(1180.0, 820.0), PaneForm::Large);
        assert_eq!(pane_form(1280.0, 800.0), PaneForm::Large);
    }

    /// 流式预览呈现锁（2026-12-30 用户裁定）：手机横
    /// 屏未编辑 flow 预览、点按进编辑切单列、退出回
    /// flow（twopane 残留开态也不得入独立滚动）；负
    /// 对照 Large 点按不切单列（flow/independent 按
    /// 开关）、Narrow 恒单列。
    #[test]
    fn presentation_flow_preview() {
        use PaneForm::*;
        use PanePresentation::*;
        assert_eq!(pane_presentation(PhoneLandscape, false, false), Flow);
        assert_eq!(pane_presentation(PhoneLandscape, false, true), Single);
        assert_eq!(pane_presentation(PhoneLandscape, true, false), Flow);
        assert_eq!(pane_presentation(PhoneLandscape, true, true), Single);
        assert_eq!(pane_presentation(Large, false, false), Flow);
        assert_eq!(pane_presentation(Large, false, true), Flow);
        assert_eq!(pane_presentation(Large, true, false), Independent);
        assert_eq!(pane_presentation(Large, true, true), Independent);
        assert_eq!(pane_presentation(Narrow, false, false), Single);
        assert_eq!(pane_presentation(Narrow, true, true), Single);
    }
}

//! 失败 toast 通道（用户 2026-12-08 裁定）：原错误徽章
//! （2026-06-18 error-boundary.js 的橙色浮点 + 计数 +
//! 详情面板，审计 E-1 移植）彻底去除——常驻浮点对用户
//! 是噪音，失败改瞬时底部条呈现：只留最新一条、新失败
//! 覆盖旧条、约 4 秒自动消失、不累积不计数无面板。形态
//! 复用 .backup-toast 全宽条（.fail-toast 仅抬层级，见
//! styles/base.css）。Diag 保留：每次投递以 FAILTOAST
//! 行记 kind/消息/detail（detail 原面板堆栈块的去向，
//! 排查证据不丢），与原生 FailToast 同口径。条目仅存
//! 内存、刷新即清，不落盘。
//!
//! 全局运行时错误由 diag 的错误钩以 RENDER/PROMISE 类型
//! 经 notice_error 一并投递（原 window error /
//! unhandledrejection 监听同口径）；各失败点经
//! notice_warn 投递。消失计时走 web_sys setTimeout +
//! 序号校验（同 main.rs Nav 卸载计时口径，不用 spawn：
//! 投递可来自 window 错误钩等无 Dioxus 作用域的回调，
//! 且发起方卸载不得连带取消计时）：到时仅当当前条序号
//! 仍等于本计时序号才收（同值才收），新失败顶替后旧
//! 计时弃置记行、不误关新条。

use dioxus::prelude::*;
use std::sync::atomic::{AtomicU64, Ordering};
use wasm_bindgen::JsCast;

/// 自动消失时长（约 4 秒，与原生 FailToast 同值）。
const DISMISS_MS: i32 = 4000;

#[derive(Clone, PartialEq)]
struct FailItem {
    /// 投递序号：同文重复失败也重置消失计时与进场动画
    /// （key 绑序号而非文案）；消失计时以序号复核。
    seq: u64,
    /// WARN / RENDER / PROMISE（WARN 为失败点警告，后
    /// 两者为全局运行时错误，图标/色分流判据）。
    kind: &'static str,
    message: String,
    /// 右端尾随文本（保存 toast 的时间）：非空时
    /// 标题单行省略让位、尾随恒完整（与原生
    /// FailToast.Item.trailing 同口径）。
    trailing: Option<String>,
}

static ITEM: GlobalSignal<Option<FailItem>> = Signal::global(|| None);
static SEQ: AtomicU64 = AtomicU64::new(0);

fn trunc_chars(s: &str, n: usize) -> String {
    if s.chars().count() > n {
        format!("{}…", s.chars().take(n).collect::<String>())
    } else {
        s.to_string()
    }
}

/// detail 入 Diag 行的形态：行数上限沿原面板口径（WARN
/// 前 4 行、错误前 8 行），多行以「 / 」并成一行防污染
/// 日志行结构，总长截 300 字防巨行撑爆环。
fn detail_line(detail: &str, cap: usize) -> String {
    let joined = detail.lines().take(cap).collect::<Vec<_>>().join(" / ");
    trunc_chars(&joined, 300)
}

fn show(kind: &'static str, message: &str, detail: &str, cap: usize) {
    show_trailing(kind, message, detail, cap, None, DISMISS_MS);
}

fn show_trailing(
    kind: &'static str,
    message: &str,
    detail: &str,
    cap: usize,
    trailing: Option<String>,
    dismiss_ms: i32,
) {
    let seq = SEQ.fetch_add(1, Ordering::SeqCst) + 1;
    // 呈现文案上限（尾巴1 实测）：全局错误 message 原样
    // 入条，2000 字错误文案把条撑到 1058px 超视口整屏
    // 遮盖。呈现面截 160 字（i18n 失败文案远低于此、
    // 不受影响），全文仍入 Diag 行（截 300 防巨行撑环，
    // ERR 行同口径已有全文截断账）。
    *ITEM.write() = Some(FailItem {
        seq,
        kind,
        message: trunc_chars(message, 160),
        trailing,
    });
    let det = detail_line(detail, cap);
    crate::diag::log(
        "FAILTOAST",
        &format!(
            "show {kind} msg={}{} src=failtoast",
            trunc_chars(message, 300),
            if det.is_empty() {
                String::new()
            } else {
                format!(" detail={det}")
            }
        ),
    );
    if let Some(w) = web_sys::window() {
        let cb = wasm_bindgen::closure::Closure::once_into_js(move || {
            let mut item = ITEM.write();
            if item.as_ref().is_some_and(|it| it.seq == seq) {
                *item = None;
            } else {
                // 计时弃置记行：旧计时到时发现已被新失败
                // 顶替、同值校验不通过，不误关新条。
                crate::diag::trace(
                    "FAILTOAST",
                    &format!("dismiss discarded #{seq} (superseded)"),
                );
            }
        });
        let _ = w.set_timeout_with_callback_and_timeout_and_arguments_0(
            cb.unchecked_ref(),
            dismiss_ms,
        );
    }
}

/// 返回首页保存 toast（2026-12-31 用户裁定）：
/// 圆形打勾（check-circle 成功色）+ 笔记标题
/// （单行省略同首页卡片标题）+ 时间（右端）。
/// 编辑页不常驻「已保存」，退出编辑态自动生
/// 效后经本面反馈；3s 消失与原生同值。
pub(crate) fn notice_saved_note(title: &str, time: &str) {
    show_trailing(
        "SAVED",
        title,
        "",
        4,
        Some(time.to_string()),
        3000,
    );
}

/// 警告投递：各失败点调用。detail 为底层错误文本时只
/// 入 Diag FAILTOAST 行（呈现面只显 message）。
pub(crate) fn notice_warn(message: &str, detail: Option<&str>) {
    show("WARN", message, detail.unwrap_or_default(), 4);
}

/// 全局错误投递：diag 错误钩调用，kind 为 RENDER /
/// PROMISE，loc/stack 只入 Diag 行 detail。
pub(crate) fn notice_error(kind: &'static str, message: &str, loc: &str, stack: &str) {
    let detail = if loc.is_empty() {
        stack.to_string()
    } else if stack.is_empty() {
        loc.to_string()
    } else {
        format!("{loc}\n{stack}")
    };
    show(kind, message, &detail, 8);
}

/// 失败 toast 呈现层：挂 App 根、与页面同级，无条目不
/// 渲染。形态复用 .backup-toast（图标 19、文字 14、玻
/// 璃全宽条）；图标 WARN 三角叹号 warning 色、错误
/// x-circle danger 色，与编辑/备份页 toast 失败图标同
/// 族。纯反馈不带动作钮（基类 pointer-events:none）。
#[component]
pub(crate) fn FailToastOverlay() -> Element {
    let Some(item) = ITEM.read().clone() else {
        return rsx! {};
    };
    let (icon, color) = if item.kind == "WARN" {
        ("warning", "var(--color-warning-fg)")
    } else if item.kind == "SAVED" {
        ("check-circle", "var(--color-success-fg)")
    } else {
        ("x-circle", "var(--color-danger-fg)")
    };
    let saved = item.trailing.is_some();
    rsx! {
        div {
            key: "{item.seq}",
            class: "backup-toast fail-toast",
            // data-seq：投递序号上 DOM，探针以序号增量锁
            // 「整批只投一次/新失败顶替旧条」行为（文案
            // 相同两投无从分辨）。
            "data-seq": "{item.seq}",
            role: "alert",
            span { class: "backup-toast-icon", dangerous_inner_html: "{crate::icons::svg_markup(icon, 19, \"2.5\", color)}" }
            span {
                class: if saved { "backup-toast-text saved-toast-title" } else { "backup-toast-text" },
                "{item.message}"
            }
            if let Some(trailing) = &item.trailing {
                span { class: "saved-toast-time", "{trailing}" }
            }
        }
    }
}

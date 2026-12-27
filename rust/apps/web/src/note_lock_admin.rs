//! 锁定凭据管理面（设置数据组行）：改 PIN / 重新
//! 登记平台凭据 / 移除凭据。每项先过验证门（平台
//! 凭据或 PIN 任一）——忘记 PIN 时平台验证可重置
//! PIN；无平台凭据又忘 PIN 无找回（首次设置已明
//! 示 lock.no_recovery_note）。移除后锁定篇仍锁定，
//! 下次打开走首次设置新凭据。取消认世代令牌 +
//! AbortController（同 AuthGate 口径）。

use dioxus::prelude::*;

use crate::note_lock::{
    abort_inflight, hash_pin, load_store, platform_available, platform_error_key,
    random_hex, remove_store, save_store, session_relock_all, session_unlock,
    set_shield, shielded, webauthn_create, AuthGate, GenToken, PBKDF2_ITERS,
};
use crate::{diag, i18n, icons};

// 阶段：0 菜单 / 1 验证（action 区分）/ 2 新 PIN /
// 3 移除确认。action：1 改 PIN / 2 重登记 / 3 移除 /
// 4 首次设置（无凭据时 AuthGate 走设置态）。
#[component]
pub(crate) fn CredentialManage(on_close: EventHandler<()>) -> Element {
    let mut stage = use_signal(|| 0u8);
    let mut action = use_signal(|| 0u8);
    let mut error = use_signal(|| Option::<String>::None);
    let mut done = use_signal(|| Option::<String>::None);
    let mut busy = use_signal(|| false);
    let mut pin = use_signal(String::new);
    let mut pin2 = use_signal(String::new);
    let mut gen = use_signal(GenToken::default);
    let store = load_store();
    let has_store = store.is_some();
    let has_cred = store.as_ref().map(|s| s.cred_id.is_some()).unwrap_or(false);

    let cancel = move |_| {
        gen.write().bump();
        abort_inflight();
        on_close.call(());
    };

    // 验证通过后按 action 执行：改 PIN 进新 PIN 形；
    // 重登记直接调平台登记同笔写；移除清仓+全重锁。
    let after_verify = move |_| {
        match *action.read() {
            1 => stage.set(2),
            4 => {
                done.set(Some(i18n::t("lock.manage_done_setup")));
                stage.set(0);
            }
            3 => {
                if remove_store() {
                    session_relock_all("credential-removed");
                    diag::log("APP", "note lock credential removed src=note-lock");
                    done.set(Some(i18n::t("lock.manage_done_removed")));
                } else {
                    error.set(Some(i18n::t("lock.save_failed")));
                }
                stage.set(0);
            }
            2 => {
                stage.set(0);
                busy.set(true);
                error.set(None);
                let captured = *gen.read();
                spawn(async move {
                    if !platform_available().await {
                        if gen.read().is_current(captured) {
                            busy.set(false);
                            error.set(Some(i18n::t("lock.platform_unsupported")));
                        }
                        return;
                    }
                    let Some(mut current) = load_store() else {
                        busy.set(false);
                        return;
                    };
                    if current.user_handle.is_empty() {
                        current.user_handle = random_hex(16).await;
                    }
                    let cred = webauthn_create(&current.user_handle).await;
                    if !gen.read().is_current(captured) {
                        return;
                    }
                    busy.set(false);
                    match cred.strip_prefix("ERR:") {
                        Some(name) => {
                            error.set(Some(i18n::t(platform_error_key(name, true))));
                            diag::log(
                                "APP",
                                &format!(
                                    "note lock platform re-register failed {name} src=note-lock"
                                ),
                            );
                        }
                        None => {
                            current.cred_id = Some(cred);
                            if save_store(&current) {
                                diag::log(
                                    "APP",
                                    "note lock platform re-registered src=note-lock",
                                );
                                done.set(Some(i18n::t("lock.manage_done_platform")));
                            } else {
                                error.set(Some(i18n::t("lock.save_failed")));
                            }
                        }
                    }
                });
            }
            _ => stage.set(0),
        }
    };

    let submit_new_pin = move |_| {
        if *busy.read() {
            return;
        }
        let p1 = pin.read().clone();
        let p2 = pin2.read().clone();
        if !crate::note_lock::pin_valid(&p1) {
            error.set(Some(i18n::t("lock.pin_invalid")));
            return;
        }
        if p1 != p2 {
            error.set(Some(i18n::t("lock.pin_mismatch")));
            return;
        }
        busy.set(true);
        error.set(None);
        let captured = *gen.read();
        spawn(async move {
            let salt = random_hex(16).await;
            let hash = if salt.is_empty() {
                String::new()
            } else {
                hash_pin(&salt, &p1, PBKDF2_ITERS).await
            };
            if !gen.read().is_current(captured) {
                return;
            }
            busy.set(false);
            if hash.is_empty() {
                error.set(Some(i18n::t("lock.web_unavailable")));
                return;
            }
            let Some(mut current) = load_store() else {
                error.set(Some(i18n::t("lock.save_failed")));
                return;
            };
            current.pin_salt = salt;
            current.pin_hash = hash;
            current.pin_iters = PBKDF2_ITERS;
            current.fail_count = 0;
            current.cooldown_until_ms = 0;
            if save_store(&current) {
                diag::log("APP", "note lock pin changed src=note-lock");
                pin.set(String::new());
                pin2.set(String::new());
                done.set(Some(i18n::t("lock.manage_done_pin")));
                stage.set(0);
            } else {
                error.set(Some(i18n::t("lock.save_failed")));
            }
        });
    };

    if *stage.read() == 1 {
        return rsx! {
            AuthGate {
                title: i18n::t("lock.manage_verify_title"),
                on_success: after_verify,
                on_cancel: move |_| stage.set(0),
            }
        };
    }

    rsx! {
        div {
            class: "multi-sheet-scrim lock-gate-scrim",
            onclick: cancel,
            div {
                class: "multi-sheet lock-gate",
                role: "dialog",
                aria_modal: "true",
                aria_label: "{i18n::t(\"lock.manage_title\")}",
                onclick: move |e| e.stop_propagation(),
                div { class: "lock-gate-head",
                    span { class: "lock-gate-icon",
                        { icons::Icon(icons::IconProps { name: "lock".to_string(), size: 22, stroke_width: "2".to_string(), stroke: "var(--color-accent)".to_string() }) }
                    }
                    span { class: "multi-sheet-title lock-gate-title",
                        "{i18n::t(\"lock.manage_title\")}"
                    }
                }
                if let Some(msg) = done.read().clone() {
                    p { class: "lock-gate-note", role: "status", "{msg}" }
                }
                if let Some(msg) = error.read().clone() {
                    p { class: "lock-gate-error", role: "alert", "{msg}" }
                }
                if *stage.read() == 2 {
                    label { class: "lock-field",
                        span { "{i18n::t(\"lock.new_pin_label\")}" }
                        input {
                            class: "lock-pin-input",
                            r#type: "password",
                            inputmode: "numeric",
                            autocomplete: "new-password",
                            maxlength: "8",
                            value: "{pin}",
                            oninput: move |e| pin.set(e.value()),
                        }
                    }
                    label { class: "lock-field",
                        span { "{i18n::t(\"lock.pin_confirm\")}" }
                        input {
                            class: "lock-pin-input",
                            r#type: "password",
                            inputmode: "numeric",
                            autocomplete: "new-password",
                            maxlength: "8",
                            value: "{pin2}",
                            oninput: move |e| pin2.set(e.value()),
                        }
                    }
                    button {
                        class: "lock-primary",
                        disabled: *busy.read(),
                        onclick: submit_new_pin,
                        "{i18n::t(\"lock.manage_change_pin\")}"
                    }
                } else if *stage.read() == 3 {
                    p { class: "lock-gate-note lock-no-recovery",
                        "{i18n::t(\"lock.manage_remove_warn\")}"
                    }
                    button {
                        class: "lock-primary",
                        onclick: move |_| {
                            action.set(3);
                            stage.set(1);
                        },
                        "{i18n::t(\"lock.manage_remove_confirm\")}"
                    }
                } else if !has_store {
                    p { class: "lock-gate-note", "{i18n::t(\"lock.manage_sub_none\")}" }
                    p { class: "lock-gate-note lock-no-recovery",
                        "{i18n::t(\"lock.no_recovery_note\")}"
                    }
                    button {
                        class: "lock-primary",
                        onclick: move |_| {
                            action.set(4);
                            stage.set(1);
                        },
                        "{i18n::t(\"lock.setup_title\")}"
                    }
                } else {
                    p { class: "lock-gate-note",
                        if has_cred { "{i18n::t(\"lock.manage_sub_platform\")}" } else { "{i18n::t(\"lock.manage_sub_pin\")}" }
                    }
                    p { class: "lock-gate-note", "{i18n::t(\"lock.manage_reset_note\")}" }
                    button {
                        class: "lock-secondary",
                        disabled: *busy.read(),
                        onclick: move |_| {
                            action.set(1);
                            stage.set(1);
                        },
                        "{i18n::t(\"lock.manage_change_pin\")}"
                    }
                    button {
                        class: "lock-secondary",
                        disabled: *busy.read(),
                        onclick: move |_| {
                            action.set(2);
                            stage.set(1);
                        },
                        "{i18n::t(\"lock.manage_reregister\")}"
                    }
                    button {
                        class: "lock-secondary",
                        disabled: *busy.read(),
                        onclick: move |_| stage.set(3),
                        "{i18n::t(\"lock.manage_remove\")}"
                    }
                }
                button {
                    class: "lock-cancel",
                    onclick: cancel,
                    "{i18n::t(\"action.cancel\")}"
                }
            }
        }
    }
}

/// 遮屏浮层（App 根挂载）：不透明盖全屏、吞点按，
/// 点按即解除（用户在场）；会话解锁集不动——重锁
/// 由守望按 blur60s/idle5min/hidden 另行处置。
#[component]
pub(crate) fn ShieldOverlay() -> Element {
    if !shielded() {
        return rsx! {};
    }
    rsx! {
        div {
            class: "lock-shield",
            role: "button",
            aria_label: "{i18n::t(\"lock.shield_note\")}",
            onclick: move |_| set_shield(false, "tap"),
            span { class: "lock-screen-icon",
                { icons::Icon(icons::IconProps { name: "lock".to_string(), size: 34, stroke_width: "1.8".to_string(), stroke: "var(--color-accent)".to_string() }) }
            }
            p { class: "lock-screen-note", "{i18n::t(\"lock.shield_note\")}" }
        }
    }
}


/// 锁定屏：编辑器门未解锁时整页只出标题 + 解锁入口，
/// 正文/附件/桥一律不挂载（Editor wrapper 派生）。
#[component]
pub(crate) fn LockScreen(
    memo_id: String,
    title: String,
    on_close: EventHandler<()>,
) -> Element {
    let mut gate_open = use_signal(|| false);
    let title_text = if title.trim().is_empty() {
        i18n::t("list.untitled")
    } else {
        title.clone()
    };
    rsx! {
        div { class: "lock-screen",
            button {
                class: "editor-fab left",
                aria_label: "{i18n::t(\"editor.back_aria\")}",
                onclick: move |_| on_close.call(()),
                span { dangerous_inner_html: "{icons::back_markup()}" }
            }
            div { class: "lock-screen-body",
                span { class: "lock-screen-icon",
                    { icons::Icon(icons::IconProps { name: "lock".to_string(), size: 34, stroke_width: "1.8".to_string(), stroke: "var(--color-accent)".to_string() }) }
                }
                div { class: "lock-screen-title", "{title_text}" }
                p { class: "lock-screen-note", "{i18n::t(\"lock.locked_note\")}" }
                button {
                    class: "lock-primary lock-screen-unlock",
                    onclick: move |_| gate_open.set(true),
                    "{i18n::t(\"lock.unlock\")}"
                }
            }
            if *gate_open.read() {
                AuthGate {
                    title: i18n::t("lock.unlock_title"),
                    on_success: {
                        let memo_id = memo_id.clone();
                        move |_| {
                            gate_open.set(false);
                            session_unlock(&memo_id);
                        }
                    },
                    on_cancel: move |_| gate_open.set(false),
                }
            }
        }
    }
}


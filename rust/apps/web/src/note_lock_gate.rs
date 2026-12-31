//! 验证门底表（自 note_lock.rs 拆出，单文件
//! 1000 行限）：设置/验证双态、平台凭据主钮 +
//! PIN 次路、焦点陷阱/Escape/焦点归还、门
//! 160ms 淡入 120ms 淡出、冷却逐秒 tick、
//! 错误槽预留高、PIN 展开 180ms 高度过渡。

use dioxus::prelude::*;

use crate::note_lock::{
    abort_inflight, cooldown_remaining_s, hash_pin, load_store, now_ms,
    pin_digits, pin_valid, platform_available, platform_error_key, random_hex,
    record_pin_failure, record_verify_success, save_store, webauthn_create,
    webauthn_get, GenToken, LockStore, PBKDF2_ITERS,
};
use crate::{diag, i18n, icons};

/// 门淡出收口：先播 120ms 淡出再回调调用方
/// （成功动作/取消保留态都在淡出后落，防底表
/// 瞬卸跳变）；重复收口只认首次。
pub(crate) fn finish_gate(mut closing: Signal<bool>, handler: EventHandler<()>) {
    if *closing.read() {
        return;
    }
    closing.set(true);
    spawn(async move {
        crate::weather::sleep_ms(120).await;
        handler.call(());
    });
}

/// 平台凭据验证执行体（主钮直调与开门自动共用）：
/// 世代守卫回程、成功清失败账；取消中性色
/// status 播报并展开 PIN，失败红字 alert 并展
/// 开 PIN 次路。
#[allow(clippy::too_many_arguments)]
fn verify_platform(
    store: Signal<Option<LockStore>>,
    mut busy: Signal<bool>,
    mut error: Signal<Option<String>>,
    mut notice: Signal<Option<String>>,
    mut pin_open: Signal<bool>,
    gen: Signal<GenToken>,
    closing: Signal<bool>,
    on_success: EventHandler<()>,
) {
    if *busy.read() || *closing.read() {
        return;
    }
    let Some(cred_id) = store.read().as_ref().and_then(|s| s.cred_id.clone()) else {
        return;
    };
    busy.set(true);
    error.set(None);
    notice.set(None);
    let captured = *gen.read();
    spawn(async move {
        let outcome = webauthn_get(&cred_id).await;
        if !gen.read().is_current(captured) {
            return;
        }
        busy.set(false);
        if outcome == "ok" {
            if let Some(current) = store.read().clone() {
                record_verify_success(&current);
            }
            diag::log("APP", "note lock verify ok route=platform src=note-lock");
            finish_gate(closing, on_success);
        } else {
            let name = outcome.strip_prefix("ERR:").unwrap_or("unknown");
            pin_open.set(true);
            let msg = i18n::t(platform_error_key(name, false));
            if name == "NotAllowedError" || name == "AbortError" {
                notice.set(Some(msg));
            } else {
                error.set(Some(msg));
            }
            diag::log(
                "APP",
                &format!("note lock verify failed route=platform {name} src=note-lock"),
            );
        }
    });
}

/// 焦点陷阱 + Escape + 焦点归还（挂载装、卸载
/// 摘）：Tab 在门内循环，Escape 经通道回报取消，
/// 关门焦点归还触发钮（仍在文档才归还）。
pub(crate) fn spawn_gate_trap(mut on_escape: impl FnMut() + 'static) {
    spawn(async move {
        let mut eval = document::eval(
            "if (window.__mnLockTrap) document.removeEventListener('keydown', window.__mnLockTrap, true); \
             const dlg0 = document.getElementById('lock-gate-dialog'); \
             if (document.activeElement && !(dlg0 && dlg0.contains(document.activeElement))) \
               window.__mnLockPrevFocus = document.activeElement; \
             const focusEl = (el) => { if (!el) return; try { el.focus({ preventScroll: true }); } catch (_) { el.focus(); } }; \
             const trap = (e) => { \
               const dialog = document.getElementById('lock-gate-dialog'); \
               if (!dialog) return; \
               if (e.key === 'Escape') { e.preventDefault(); e.stopPropagation(); dioxus.send('esc'); return; } \
               if (e.key !== 'Tab') return; \
               const sel = 'a[href], input:not([type=\"hidden\"]), select, textarea, button, [tabindex]'; \
               const focusable = Array.prototype.slice.call(dialog.querySelectorAll(sel)).filter((el) => { \
                 if (el.disabled || el.tabIndex < 0 || el.closest('[inert]')) return false; \
                 if (el.checkVisibility && !el.checkVisibility()) return false; \
                 return true; \
               }); \
               if (!focusable.length) { e.preventDefault(); focusEl(dialog); return; } \
               const idx = focusable.indexOf(document.activeElement); \
               if (e.shiftKey) { if (idx <= 0) { e.preventDefault(); focusEl(focusable[focusable.length - 1]); } } \
               else if (idx < 0 || idx === focusable.length - 1) { e.preventDefault(); focusEl(focusable[0]); } \
             }; \
             window.__mnLockTrap = trap; \
             document.addEventListener('keydown', trap, true); \
             const auto = dlg0 && dlg0.querySelector('[data-lock-autofocus=true]'); \
             focusEl(auto || dlg0);",
        );
        while let Ok(msg) = eval.recv::<String>().await {
            if msg == "esc" {
                on_escape();
            }
        }
    });
}

pub(crate) fn remove_gate_trap() {
    let _ = document::eval(
        "if (window.__mnLockTrap) { document.removeEventListener('keydown', window.__mnLockTrap, true); window.__mnLockTrap = null; } \
         const prev = window.__mnLockPrevFocus; window.__mnLockPrevFocus = null; \
         if (prev && prev.isConnected) { try { prev.focus({ preventScroll: true }); } catch (_) { prev.focus(); } }",
    );
}

/// 验证门底表：未设置凭据时走设置（PIN 必设、平台
/// 凭据可选同批登记），已设置走验证（平台凭据优先
/// 钮 + PIN 回落）。subtitle 为门头副题（场景理由
/// 带 N 篇，调用方组装）。成功经 on_success 回报，
/// 调用方执行被门控动作；取消零副作用、原阶段保
/// 留（备份确认表/多选勾选不丢）。
#[component]
pub(crate) fn AuthGate(
    // 危险分级：验证通过即执行不可撤销动作（移除
    // 凭据/定删锁定篇）时主验证钮恒实红、次验证
    // 钮描边红；普通解锁/导出验证保持原色。
    danger: bool,
    title: String,
    subtitle: String,
    on_success: EventHandler<()>,
    on_cancel: EventHandler<()>,
) -> Element {
    let mut store = use_signal(load_store);
    let mut pin = use_signal(String::new);
    let mut pin2 = use_signal(String::new);
    // 红字 alert / 中性 status 分账（取消不报红）。
    let mut error = use_signal(|| Option::<String>::None);
    let mut notice = use_signal(|| Option::<String>::None);
    // PIN 次钮：有平台凭据时 PIN 折叠、点次钮展开；
    // 无平台凭据时 PIN 为主路恒展开。
    let mut pin_open = use_signal(|| {
        load_store().map(|s| s.cred_id.is_none()).unwrap_or(true)
    });
    let mut busy = use_signal(|| false);
    let closing = use_signal(|| false);
    // 取消世代：取消钮/点遮罩/Escape 递增 +
    // AbortController 中止系统提示，在飞验证回程
    // 世代不符即丢弃。
    let mut gen = use_signal(GenToken::default);
    let cancel = move || {
        if *closing.read() {
            return;
        }
        gen.write().bump();
        abort_inflight();
        diag::log("APP", "note lock gate cancel src=note-lock");
        finish_gate(closing, on_cancel);
    };
    use_hook(move || spawn_gate_trap(cancel));
    use_drop(remove_gate_trap);
    // 键盘避让（批三）：PIN 聚焦键盘上抬底表。
    use_hook(move || crate::settings::kb_watch(true));
    use_drop(move || crate::settings::kb_watch(false));
    let mut use_platform = use_signal(|| true);
    let mut platform_avail = use_signal(|| Option::<bool>::None);
    use_hook(|| {
        spawn(async move {
            platform_avail.set(Some(platform_available().await));
        });
    });
    // 冷却逐秒 tick：截止时刻信号 + 1s 心跳重渲
    // 剩余秒，钮禁用认同一派生；卸载即停心跳。
    let mut cooldown_until = use_signal(|| {
        load_store().map(|s| s.cooldown_until_ms).unwrap_or(0)
    });
    let mut tick_now = use_signal(now_ms);
    let alive = use_signal(|| true);
    {
        let mut alive = alive;
        use_drop(move || alive.set(false));
    }
    use_hook(move || {
        spawn(async move {
            loop {
                crate::weather::sleep_ms(1000).await;
                if !*alive.read() {
                    break;
                }
                tick_now.set(now_ms());
            }
        });
    });
    let setup = store.read().is_none();
    let has_cred = store
        .read()
        .as_ref()
        .and_then(|s| s.cred_id.clone())
        .is_some();
    let avail = platform_avail.read().unwrap_or(false);
    let cooldown_s = cooldown_remaining_s(*cooldown_until.read(), *tick_now.read());

    let submit_setup = move || {
        if *busy.read() || *closing.read() {
            return;
        }
        let p1 = pin.read().clone();
        let p2 = pin2.read().clone();
        if !pin_valid(&p1) {
            error.set(Some(i18n::t("lock.pin_invalid")));
            return;
        }
        if p1 != p2 {
            error.set(Some(i18n::t("lock.pin_mismatch")));
            return;
        }
        busy.set(true);
        error.set(None);
        notice.set(None);
        let want_platform = *use_platform.read() && avail;
        let captured = *gen.read();
        spawn(async move {
            // PIN 落盘推迟同笔写：盐/摘要/平台登记齐备
            // 后单次 save_store，中途取消零落盘。
            let salt = random_hex(16).await;
            let hash = if salt.is_empty() {
                String::new()
            } else {
                hash_pin(&salt, &p1, PBKDF2_ITERS).await
            };
            if !gen.read().is_current(captured) {
                return;
            }
            if hash.is_empty() {
                busy.set(false);
                error.set(Some(i18n::t("lock.web_unavailable")));
                diag::log("APP", "note lock setup unavailable reason=no-subtle src=note-lock");
                return;
            }
            let mut next = LockStore {
                pin_salt: salt,
                pin_hash: hash,
                cred_id: None,
                user_handle: random_hex(16).await,
                pin_iters: PBKDF2_ITERS,
                ..Default::default()
            };
            let mut register_failed: Option<String> = None;
            if want_platform {
                let cred = webauthn_create(&next.user_handle).await;
                if !gen.read().is_current(captured) {
                    return;
                }
                match cred.strip_prefix("ERR:") {
                    Some(name) => register_failed = Some(name.to_string()),
                    None => next.cred_id = Some(cred),
                }
            }
            if !gen.read().is_current(captured) {
                return;
            }
            // 同笔单写：PIN 与平台凭据一次落盘。
            if !save_store(&next) {
                busy.set(false);
                error.set(Some(i18n::t("lock.save_failed")));
                diag::log("APP", "note lock setup save failed src=note-lock");
                return;
            }
            diag::log("APP", "note lock pin set src=note-lock");
            if let Some(name) = register_failed {
                // PIN 同笔已落盘：切验证态明示平台登记
                // 失败，用户以 PIN 继续，不假装平台启用。
                diag::log(
                    "APP",
                    &format!("note lock platform register failed {name} src=note-lock"),
                );
                store.set(Some(next));
                pin.set(String::new());
                pin2.set(String::new());
                pin_open.set(true);
                busy.set(false);
                let msg = i18n::t(platform_error_key(&name, true));
                if name == "NotAllowedError" || name == "AbortError" {
                    notice.set(Some(msg));
                } else {
                    error.set(Some(msg));
                }
                return;
            }
            if want_platform {
                diag::log("APP", "note lock platform registered src=note-lock");
            }
            store.set(Some(next));
            busy.set(false);
            finish_gate(closing, on_success);
        });
    };

    let submit_pin = move || {
        if *busy.read() || *closing.read() || cooldown_s > 0 {
            return;
        }
        let Some(current) = store.read().clone() else {
            return;
        };
        let p = pin.read().clone();
        busy.set(true);
        error.set(None);
        notice.set(None);
        let captured = *gen.read();
        spawn(async move {
            let hash = hash_pin(&current.pin_salt, &p, current.pin_iters).await;
            if !gen.read().is_current(captured) {
                return;
            }
            if !hash.is_empty() && hash == current.pin_hash {
                // 存量 SHA 摘要成功即升级 PBKDF2 同笔写
                // （含清失败账）；升级失败不挡本次验证。
                if current.pin_iters < PBKDF2_ITERS {
                    let salt = random_hex(16).await;
                    let upgraded = if salt.is_empty() {
                        String::new()
                    } else {
                        hash_pin(&salt, &p, PBKDF2_ITERS).await
                    };
                    if !gen.read().is_current(captured) {
                        return;
                    }
                    if !upgraded.is_empty() {
                        let mut next = current.clone();
                        next.pin_salt = salt;
                        next.pin_hash = upgraded;
                        next.pin_iters = PBKDF2_ITERS;
                        next.fail_count = 0;
                        next.cooldown_until_ms = 0;
                        if save_store(&next) {
                            store.set(Some(next));
                            diag::log("APP", "note lock pin kdf upgraded src=note-lock");
                        }
                    }
                } else {
                    record_verify_success(&current);
                }
                cooldown_until.set(0);
                busy.set(false);
                diag::log("APP", "note lock verify ok route=pin src=note-lock");
                finish_gate(closing, on_success);
            } else if hash.is_empty() {
                busy.set(false);
                error.set(Some(i18n::t("lock.web_unavailable")));
                diag::log("APP", "note lock verify unavailable reason=no-subtle src=note-lock");
            } else {
                busy.set(false);
                pin.set(String::new());
                let (fail, until) = record_pin_failure(&current);
                cooldown_until.set(until);
                tick_now.set(now_ms());
                if cooldown_remaining_s(until, now_ms()) == 0 {
                    error.set(Some(i18n::tf(
                        "lock.pin_wrong_left",
                        &[("n", &(5u32.saturating_sub(fail)).to_string())],
                    )));
                }
                diag::log(
                    "APP",
                    &format!("note lock verify failed route=pin fail={fail} src=note-lock"),
                );
            }
        });
    };

    let submit_platform = move || {
        verify_platform(
            store, busy, error, notice, pin_open, gen, closing, on_success,
        );
    };

    // 主钮直调：有平台凭据时开门淡入（160ms）后
    // 自动调 WebAuthn（触发钮用户激活在效期内），
    // 失败/取消分型并展开 PIN；只自动一次。
    let mut auto_tried = use_signal(|| false);
    use_effect(move || {
        if has_cred && !*auto_tried.read() {
            auto_tried.set(true);
            let captured = *gen.read();
            spawn(async move {
                crate::weather::sleep_ms(160).await;
                if gen.read().is_current(captured) && !*closing.read() {
                    verify_platform(
                        store, busy, error, notice, pin_open, gen, closing,
                        on_success,
                    );
                }
            });
        }
    });

    // 错误槽预留高：恒渲染一行高，红字出现不推
    // 布局（原推约 32px）；冷却文案认 tick 派生，
    // 有无平台凭据分型（无凭据不提平台路）。
    let slot = if cooldown_s > 0 && !setup {
        Some((
            "lock-gate-error",
            "alert",
            i18n::tf(
                if has_cred {
                    "lock.pin_cooldown"
                } else {
                    "lock.pin_cooldown_pinonly"
                },
                &[("s", &cooldown_s.to_string())],
            ),
        ))
    } else if let Some(msg) = error.read().clone() {
        Some(("lock-gate-error", "alert", msg))
    } else {
        notice
            .read()
            .clone()
            .map(|msg| ("lock-gate-note", "status", msg))
    };
    let pin_input = move |e: Event<FormData>| {
        pin.set(pin_digits(&e.value()));
        error.set(None);
        notice.set(None);
    };

    rsx! {
        div {
            class: if *closing.read() { "multi-sheet-scrim lock-gate-scrim closing" } else { "multi-sheet-scrim lock-gate-scrim" },
            onclick: move |_| { let mut f = cancel; f(); },
            div {
                class: "multi-sheet lock-gate",
                id: "lock-gate-dialog",
                role: "dialog",
                aria_modal: "true",
                aria_label: "{title}",
                tabindex: -1,
                onclick: move |e| e.stop_propagation(),
                div { class: "lock-gate-head",
                    span { class: "lock-gate-icon", aria_hidden: "true",
                        { icons::Icon(icons::IconProps { name: "lock".to_string(), size: 22, stroke_width: "2".to_string(), stroke: "var(--icon-safe)".to_string() }) }
                    }
                    div { class: "lock-gate-head-text",
                        span { class: "multi-sheet-title lock-gate-title",
                            if setup { "{i18n::t(\"lock.setup_title\")}" } else { "{title}" }
                        }
                        if !subtitle.is_empty() && !setup {
                            span { class: "lock-gate-subtitle", "{subtitle}" }
                        }
                        if !setup {
                            span { class: "lock-gate-subtitle",
                                if has_cred { "{i18n::t(\"lock.gate_sub_platform\")}" } else { "{i18n::t(\"lock.gate_sub_pin\")}" }
                            }
                        }
                    }
                }
                if setup {
                    // 长说明只首次（设置态）；验证态只出
                    // 主钮/PIN 次钮/红字，不重复教育。
                    p { class: "lock-gate-note", "{i18n::t(\"lock.web_note\")}" }
                    p { class: "lock-gate-note", "{i18n::t(\"lock.setup_note\")}" }
                    p { class: "lock-gate-note lock-no-recovery", "{i18n::t(\"lock.no_recovery_note\")}" }
                    label { class: "lock-field",
                        span { "{i18n::t(\"lock.pin_label\")}" }
                        input {
                            class: "lock-pin-input",
                            id: "lock-pin-input",
                            "data-lock-autofocus": "true",
                            r#type: "password",
                            inputmode: "numeric",
                            autocomplete: "new-password",
                            maxlength: "8",
                            value: "{pin}",
                            oninput: pin_input,
                            onkeydown: move |e: Event<KeyboardData>| {
                                if e.key() == Key::Enter {
                                    e.prevent_default();
                                    let _ = document::eval(
                                        "const el = document.getElementById('lock-pin2-input'); if (el) el.focus();",
                                    );
                                }
                            },
                        }
                    }
                    label { class: "lock-field",
                        span { "{i18n::t(\"lock.pin_confirm\")}" }
                        input {
                            class: "lock-pin-input",
                            id: "lock-pin2-input",
                            r#type: "password",
                            inputmode: "numeric",
                            autocomplete: "new-password",
                            maxlength: "8",
                            value: "{pin2}",
                            oninput: move |e| {
                                pin2.set(pin_digits(&e.value()));
                                error.set(None);
                                notice.set(None);
                            },
                            onkeydown: move |e: Event<KeyboardData>| {
                                if e.key() == Key::Enter {
                                    e.prevent_default();
                                    { let mut f = submit_setup; f(); }
                                }
                            },
                        }
                    }
                    if avail {
                        button {
                            class: "lock-platform-toggle",
                            role: "switch",
                            aria_checked: if *use_platform.read() { "true" } else { "false" },
                            onclick: move |_| {
                                let next = !*use_platform.read();
                                use_platform.set(next);
                            },
                            span { "{i18n::t(\"lock.platform_use\")}" }
                            span { class: if *use_platform.read() { "lock-switch on" } else { "lock-switch" },
                                span { class: "lock-switch-knob" }
                            }
                        }
                    }
                } else {
                    if has_cred {
                        button {
                            class: if danger { "lock-danger" } else { "lock-primary" },
                            "data-lock-autofocus": "true",
                            aria_live: "polite",
                            disabled: *busy.read() || *closing.read(),
                            onclick: move |_| submit_platform(),
                            if *busy.read() { "{i18n::t(\"lock.verifying\")}" } else { "{i18n::t(\"lock.platform_verify\")}" }
                        }
                        button {
                            class: "lock-secondary",
                            aria_expanded: if *pin_open.read() { "true" } else { "false" },
                            disabled: *closing.read(),
                            onclick: move |_| {
                                let next = !*pin_open.read();
                                pin_open.set(next);
                                if next {
                                    let _ = document::eval(
                                        "setTimeout(() => { const el = document.getElementById('lock-pin-input'); if (el) el.focus(); }, 180);",
                                    );
                                }
                            },
                            "{i18n::t(\"lock.pin_verify\")}"
                        }
                    }
                    // PIN 展开 180ms 高度过渡（grid 行
                    // 高插值）；折叠态 inert 键盘不可达。
                    div {
                        class: if *pin_open.read() { "lock-pin-expand open" } else { "lock-pin-expand" },
                        inert: !*pin_open.read(),
                        aria_hidden: if *pin_open.read() { "false" } else { "true" },
                        div { class: "lock-pin-expand-inner",
                            label { class: "lock-field",
                                span { "{i18n::t(\"lock.pin_label\")}" }
                                input {
                                    class: "lock-pin-input",
                                    id: "lock-pin-input",
                                    "data-lock-autofocus": if has_cred { "" } else { "true" },
                                    r#type: "password",
                                    inputmode: "numeric",
                                    autocomplete: "current-password",
                                    maxlength: "8",
                                    disabled: cooldown_s > 0,
                                    value: "{pin}",
                                    oninput: pin_input,
                                    onkeydown: move |e: Event<KeyboardData>| {
                                        if e.key() == Key::Enter {
                                            e.prevent_default();
                                            { let mut f = submit_pin; f(); }
                                        }
                                    },
                                }
                            }
                            button {
                                class: if danger && has_cred {
                                    "lock-danger-outline"
                                } else if danger {
                                    "lock-danger"
                                } else if has_cred {
                                    "lock-secondary"
                                } else {
                                    "lock-primary"
                                },
                                disabled: *busy.read() || *closing.read() || cooldown_s > 0,
                                onclick: move |_| { let mut f = submit_pin; f(); },
                                if cooldown_s > 0 {
                                    "{i18n::tf(\"lock.pin_cooldown_short\", &[(\"s\", &cooldown_s.to_string())])}"
                                } else {
                                    "{i18n::t(\"lock.pin_verify\")}"
                                }
                            }
                        }
                    }
                }
                div { class: "lock-error-slot",
                    if let Some((cls, role, msg)) = slot {
                        p { class: "{cls}", role: "{role}", "{msg}" }
                    }
                }
                if setup {
                    button {
                        class: "lock-primary",
                        disabled: *busy.read() || *closing.read(),
                        onclick: move |_| { let mut f = submit_setup; f(); },
                        "{i18n::t(\"lock.pin_set\")}"
                    }
                }
                button {
                    class: "lock-cancel",
                    disabled: *closing.read(),
                    onclick: move |_| { let mut f = cancel; f(); },
                    "{i18n::t(\"action.cancel\")}"
                }
            }
        }
    }
}

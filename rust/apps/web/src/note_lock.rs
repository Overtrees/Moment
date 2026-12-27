//! 笔记锁定 Web 面（feat_note_lock）：会话解锁集、验证门
//! （WebAuthn 平台凭据或本地 PIN）、锁定屏。
//!
//! 契约：备忘 `locked` 标记随同步/备份走（core::Memo）；
//! 验证凭据只存本机 localStorage、不入备忘、不随同步走
//! ——换设备/换浏览器须在本机重新设置 PIN 才能解锁
//! （与原生端凭据不互通）。Web 没有 Face ID 对应物：
//! 平台凭据经 WebAuthn 调起系统验证（指纹/面容/设备
//! PIN 由系统决定），无平台凭据时用本地 PIN。锁定是
//! 呈现遮蔽 + 打开/导出操作门，内容本身未加密——文案
//! 明示（lock.web_note），不冒充加密保护。
//!
//! 会话解锁：单篇粒度，验证通过后仅该篇在本会话内
//! 解锁；离开编辑页（Editor 卸载）或页面切后台
//! （visibilitychange hidden / pagehide）即重锁，
//! 列表卡随之恢复遮蔽。Diag 只记事件与篇 id，绝不
//! 记 PIN/凭据值。

use std::collections::HashSet;

use dioxus::prelude::*;
use serde::{Deserialize, Serialize};

use crate::{diag, i18n, icons};

/// 本机会话解锁集（单篇粒度）。GlobalSignal 读即订阅：
/// 卡片/编辑器门随解锁/重锁自动重渲染。
static SESSION: GlobalSignal<HashSet<String>> = Signal::global(HashSet::new);

pub(crate) fn session_unlocked(memo_id: &str) -> bool {
    SESSION.read().contains(memo_id)
}

pub(crate) fn session_unlock(memo_id: &str) {
    if SESSION.write().insert(memo_id.to_string()) {
        diag::log("APP", &format!("note lock session unlock {memo_id} src=note-lock"));
    }
}

pub(crate) fn session_relock(memo_id: &str, why: &str) {
    if SESSION.write().remove(memo_id) {
        diag::log(
            "APP",
            &format!("note lock session relock {memo_id} why={why} src=note-lock"),
        );
    }
}

fn session_relock_all(why: &str) {
    let n = SESSION.read().len();
    if n > 0 {
        SESSION.write().clear();
        diag::log(
            "APP",
            &format!("note lock session relock all n={n} why={why} src=note-lock"),
        );
    }
}

/// 切后台重锁守望（App 挂载装一次）：hidden/pagehide
/// 即清会话解锁集——回前台时锁定篇一律重新验证，
/// 编辑器在场则当场退回锁定屏（Editor 门派生）。
pub(crate) fn spawn_relock_watch() {
    spawn(async move {
        let mut eval = document::eval(
            "if (!window.__mnNoteLockWatch) { window.__mnNoteLockWatch = true; \
             const f = () => { if (document.visibilityState === 'hidden') dioxus.send('hidden'); }; \
             document.addEventListener('visibilitychange', f); \
             window.addEventListener('pagehide', () => dioxus.send('pagehide')); }",
        );
        while let Ok(why) = eval.recv::<String>().await {
            session_relock_all(&why);
        }
    });
}

/// 遮蔽判定单点：锁定且本会话未解锁该篇 → 卡面遮蔽、
/// 搜索只认标题、编辑器只出锁定屏。各消费面共用，
/// 不各自拼条件。
pub(crate) fn is_masked(memo: &moment_core::Memo, unlocked: bool) -> bool {
    memo.is_locked() && !unlocked
}

/// 整库备份锁定计数：在库（未待删）锁定篇数——备份
/// 含锁定先验证 + 确认文案计数同认此单源。
pub(crate) fn count_locked_live<'a>(
    memos: impl Iterator<Item = &'a moment_core::Memo>,
) -> usize {
    memos
        .filter(|m| m.deleted_at.is_none() && m.is_locked())
        .count()
}

/// 取消世代令牌：每次发起验证捕获当前世代，取消即
/// 递增作废——在飞的 WebAuthn/PIN 校验回程时世代
/// 不符一律丢弃（不解锁、不落盘、不报错），与
/// AbortController 中止系统提示双保险（Abort 只停
/// 系统面，世代管回程副作用）。
#[derive(Clone, Copy, Default, PartialEq, Eq, Debug)]
struct GenToken(u64);

impl GenToken {
    fn bump(&mut self) {
        self.0 = self.0.wrapping_add(1);
    }
    fn is_current(self, captured: GenToken) -> bool {
        self == captured
    }
}

/// 中止在飞的平台凭据系统提示（webauthn_create/get
/// 挂的 AbortController）；无在飞时零副作用。
pub(crate) fn abort_inflight() {
    let _ = document::eval(
        "try { if (window.__mnLockAbort) { window.__mnLockAbort.abort(); window.__mnLockAbort = null; } } catch (e) {}",
    );
}

/// 多选导出验证判定：勾选集中任一篇锁定（不论会话
/// 解锁与否，导出/分享恒先验证）→ 先过验证门。
pub(crate) fn selection_needs_auth<'a>(
    memos: impl Iterator<Item = &'a moment_core::Memo>,
    selected: &HashSet<String>,
) -> bool {
    memos
        .filter(|m| selected.contains(&m.id.to_string()) && m.deleted_at.is_none())
        .any(|m| m.is_locked())
}

/// PIN 形态：4–8 位数字。
pub(crate) fn pin_valid(pin: &str) -> bool {
    (4..=8).contains(&pin.len()) && pin.bytes().all(|b| b.is_ascii_digit())
}

/// 本机验证凭据（localStorage，不同步）：PIN 只存
/// 加盐 SHA-256 摘要；平台凭据只存 credential id 与
/// user handle（系统侧私钥不出设备，本端无签名校验
/// 服务端，WebAuthn 在此承担系统用户验证门）。
#[derive(Clone, Default, Serialize, Deserialize)]
struct LockStore {
    pin_salt: String,
    pin_hash: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    cred_id: Option<String>,
    #[serde(default)]
    user_handle: String,
}

const LS_KEY: &str = "moment_note_lock_v1";

fn load_store() -> Option<LockStore> {
    let raw = web_sys::window()?
        .local_storage()
        .ok()
        .flatten()?
        .get_item(LS_KEY)
        .ok()
        .flatten()?;
    serde_json::from_str::<LockStore>(&raw)
        .ok()
        .filter(|s| !s.pin_hash.is_empty())
}

fn save_store(store: &LockStore) -> bool {
    let Some(storage) = web_sys::window().and_then(|w| w.local_storage().ok().flatten())
    else {
        return false;
    };
    match serde_json::to_string(store) {
        Ok(raw) => storage.set_item(LS_KEY, &raw).is_ok(),
        Err(_) => false,
    }
}

fn js_str(s: &str) -> String {
    serde_json::to_string(s).unwrap_or_else(|_| "\"\"".to_string())
}

/// PIN 摘要（SubtleCrypto SHA-256，盐:PIN）；无安全
/// 上下文（非 HTTPS/localhost）时回空串，调用方显式
/// 报错、不降级弱哈希冒充。
async fn hash_pin(salt: &str, pin: &str) -> String {
    let js = format!(
        "(async () => {{ try {{ \
           if (!window.crypto || !crypto.subtle) {{ dioxus.send(''); return; }} \
           const data = new TextEncoder().encode({} + ':' + {}); \
           const buf = await crypto.subtle.digest('SHA-256', data); \
           dioxus.send(Array.from(new Uint8Array(buf)).map(b => b.toString(16).padStart(2, '0')).join('')); \
         }} catch (e) {{ dioxus.send(''); }} }})();",
        js_str(salt),
        js_str(pin)
    );
    let mut eval = document::eval(&js);
    eval.recv::<String>().await.unwrap_or_default()
}

async fn random_hex(bytes: usize) -> String {
    let js = format!(
        "try {{ const a = new Uint8Array({bytes}); crypto.getRandomValues(a); \
         dioxus.send(Array.from(a).map(b => b.toString(16).padStart(2, '0')).join('')); }} \
         catch (e) {{ dioxus.send(''); }}"
    );
    let mut eval = document::eval(&js);
    eval.recv::<String>().await.unwrap_or_default()
}

/// 平台验证器可用性（WebAuthn UVPA）；无 API/非安全
/// 上下文回 false，界面只出 PIN 路并明示。
async fn platform_available() -> bool {
    let mut eval = document::eval(
        "(async () => { try { \
           if (!window.PublicKeyCredential || !PublicKeyCredential.isUserVerifyingPlatformAuthenticatorAvailable) { dioxus.send(0); return; } \
           dioxus.send(await PublicKeyCredential.isUserVerifyingPlatformAuthenticatorAvailable() ? 1 : 0); \
         } catch (e) { dioxus.send(0); } })();",
    );
    eval.recv::<i64>().await.unwrap_or(0) == 1
}

const B64URL_JS: &str = "const b64u = (buf) => btoa(String.fromCharCode(...new Uint8Array(buf))).replace(/\\+/g, '-').replace(/\\//g, '_').replace(/=+$/, ''); \
    const unb64u = (s) => { const b = atob(s.replace(/-/g, '+').replace(/_/g, '/')); const a = new Uint8Array(b.length); for (let i = 0; i < b.length; i++) a[i] = b.charCodeAt(i); return a; };";

/// 注册平台凭据（authenticatorAttachment=platform、
/// userVerification=required）：成功回 credential id
/// （base64url），失败回 ERR:<name>。
async fn webauthn_create(user_handle_hex: &str) -> String {
    let js = format!(
        "(async () => {{ try {{ {B64URL_JS} \
           const handle = unb64u({}); \
           const ac = new AbortController(); window.__mnLockAbort = ac; \
           const cred = await navigator.credentials.create({{ signal: ac.signal, publicKey: {{ \
             challenge: crypto.getRandomValues(new Uint8Array(32)), \
             rp: {{ name: 'Moment' }}, \
             user: {{ id: handle, name: 'moment-note-lock', displayName: 'Moment' }}, \
             pubKeyCredParams: [{{ type: 'public-key', alg: -7 }}, {{ type: 'public-key', alg: -257 }}], \
             authenticatorSelection: {{ authenticatorAttachment: 'platform', userVerification: 'required', residentKey: 'preferred' }}, \
             attestation: 'none', timeout: 60000 \
           }} }}); \
           dioxus.send(cred ? b64u(cred.rawId) : 'ERR:empty'); \
         }} catch (e) {{ dioxus.send('ERR:' + (e && e.name ? e.name : 'unknown')); }} }})();",
        // user handle 以 hex 存、此处借 base64url 通道传入
        // 前先在 Rust 侧转 base64url（见 hex_to_b64url）。
        js_str(&hex_to_b64url(user_handle_hex))
    );
    let mut eval = document::eval(&js);
    eval.recv::<String>().await.unwrap_or_else(|_| "ERR:channel".to_string())
}

/// 平台凭据验证（allowCredentials 限本机登记凭据、
/// userVerification=required）：系统验证通过回 ok。
async fn webauthn_get(cred_id: &str) -> String {
    let js = format!(
        "(async () => {{ try {{ {B64URL_JS} \
           const ac = new AbortController(); window.__mnLockAbort = ac; \
           const cred = await navigator.credentials.get({{ signal: ac.signal, publicKey: {{ \
             challenge: crypto.getRandomValues(new Uint8Array(32)), \
             allowCredentials: [{{ type: 'public-key', id: unb64u({}), transports: ['internal'] }}], \
             userVerification: 'required', timeout: 60000 \
           }} }}); \
           dioxus.send(cred ? 'ok' : 'ERR:empty'); \
         }} catch (e) {{ dioxus.send('ERR:' + (e && e.name ? e.name : 'unknown')); }} }})();",
        js_str(cred_id)
    );
    let mut eval = document::eval(&js);
    eval.recv::<String>().await.unwrap_or_else(|_| "ERR:channel".to_string())
}

fn hex_to_b64url(hex: &str) -> String {
    let bytes: Vec<u8> = (0..hex.len().saturating_sub(1))
        .step_by(2)
        .filter_map(|i| u8::from_str_radix(&hex[i..i + 2], 16).ok())
        .collect();
    const TABLE: &[u8] = b"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_";
    let mut out = String::new();
    for chunk in bytes.chunks(3) {
        let b = [chunk[0], *chunk.get(1).unwrap_or(&0), *chunk.get(2).unwrap_or(&0)];
        let n = ((b[0] as u32) << 16) | ((b[1] as u32) << 8) | b[2] as u32;
        out.push(TABLE[(n >> 18) as usize & 63] as char);
        out.push(TABLE[(n >> 12) as usize & 63] as char);
        if chunk.len() > 1 {
            out.push(TABLE[(n >> 6) as usize & 63] as char);
        }
        if chunk.len() > 2 {
            out.push(TABLE[n as usize & 63] as char);
        }
    }
    out
}

/// 验证门底表：未设置凭据时走设置（PIN 必设、平台
/// 凭据可选同批登记），已设置走验证（平台凭据优先
/// 钮 + PIN 回落）。成功经 on_success 回报，调用方
/// 执行被门控动作（锁定/解锁/导出）；取消零副作用。
#[component]
pub(crate) fn AuthGate(
    title: String,
    on_success: EventHandler<()>,
    on_cancel: EventHandler<()>,
) -> Element {
    let mut store = use_signal(load_store);
    let mut pin = use_signal(String::new);
    let mut pin2 = use_signal(String::new);
    let mut error = use_signal(|| Option::<&'static str>::None);
    let mut busy = use_signal(|| false);
    // 取消世代：取消钮/点遮罩递增 + AbortController
    // 中止系统提示，在飞验证回程世代不符即丢弃。
    let mut gen = use_signal(GenToken::default);
    let cancel = move |_| {
        gen.write().bump();
        abort_inflight();
        diag::log("APP", "note lock gate cancel src=note-lock");
        on_cancel.call(());
    };
    let mut use_platform = use_signal(|| true);
    let mut platform_avail = use_signal(|| Option::<bool>::None);
    use_hook(|| {
        spawn(async move {
            platform_avail.set(Some(platform_available().await));
        });
    });
    let setup = store.read().is_none();
    let has_cred = store
        .read()
        .as_ref()
        .and_then(|s| s.cred_id.clone())
        .is_some();
    let avail = platform_avail.read().unwrap_or(false);

    let submit_setup = move |_| {
        if *busy.read() {
            return;
        }
        let p1 = pin.read().clone();
        let p2 = pin2.read().clone();
        if !pin_valid(&p1) {
            error.set(Some("lock.pin_invalid"));
            return;
        }
        if p1 != p2 {
            error.set(Some("lock.pin_mismatch"));
            return;
        }
        busy.set(true);
        error.set(None);
        let want_platform = *use_platform.read() && avail;
        let captured = *gen.read();
        spawn(async move {
            // PIN 落盘推迟同笔写：盐/摘要/平台登记齐备
            // 后单次 save_store，中途取消零落盘。
            let salt = random_hex(16).await;
            let hash = if salt.is_empty() {
                String::new()
            } else {
                hash_pin(&salt, &p1).await
            };
            if !gen.read().is_current(captured) {
                return;
            }
            if hash.is_empty() {
                busy.set(false);
                error.set(Some("lock.web_unavailable"));
                diag::log("APP", "note lock setup unavailable reason=no-subtle src=note-lock");
                return;
            }
            let mut next = LockStore {
                pin_salt: salt,
                pin_hash: hash,
                cred_id: None,
                user_handle: random_hex(16).await,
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
                error.set(Some("lock.web_unavailable"));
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
                busy.set(false);
                error.set(Some("lock.platform_failed"));
                return;
            }
            if want_platform {
                diag::log("APP", "note lock platform registered src=note-lock");
            }
            store.set(Some(next));
            busy.set(false);
            on_success.call(());
        });
    };

    let submit_pin = move |_| {
        if *busy.read() {
            return;
        }
        let Some(current) = store.read().clone() else {
            return;
        };
        let p = pin.read().clone();
        busy.set(true);
        error.set(None);
        let captured = *gen.read();
        spawn(async move {
            let hash = hash_pin(&current.pin_salt, &p).await;
            if !gen.read().is_current(captured) {
                return;
            }
            busy.set(false);
            if !hash.is_empty() && hash == current.pin_hash {
                diag::log("APP", "note lock verify ok route=pin src=note-lock");
                on_success.call(());
            } else if hash.is_empty() {
                error.set(Some("lock.web_unavailable"));
                diag::log("APP", "note lock verify unavailable reason=no-subtle src=note-lock");
            } else {
                error.set(Some("lock.pin_wrong"));
                diag::log("APP", "note lock verify failed route=pin src=note-lock");
            }
        });
    };

    let submit_platform = move |_| {
        if *busy.read() {
            return;
        }
        let Some(cred_id) = store.read().as_ref().and_then(|s| s.cred_id.clone()) else {
            return;
        };
        busy.set(true);
        error.set(None);
        let captured = *gen.read();
        spawn(async move {
            let outcome = webauthn_get(&cred_id).await;
            if !gen.read().is_current(captured) {
                return;
            }
            busy.set(false);
            if outcome == "ok" {
                diag::log("APP", "note lock verify ok route=platform src=note-lock");
                on_success.call(());
            } else {
                let name = outcome.strip_prefix("ERR:").unwrap_or("unknown");
                error.set(Some("lock.platform_failed"));
                diag::log(
                    "APP",
                    &format!("note lock verify failed route=platform {name} src=note-lock"),
                );
            }
        });
    };

    rsx! {
        div {
            class: "multi-sheet-scrim lock-gate-scrim",
            onclick: cancel,
            div {
                class: "multi-sheet lock-gate",
                role: "dialog",
                aria_modal: "true",
                aria_label: "{title}",
                onclick: move |e| e.stop_propagation(),
                div { class: "lock-gate-head",
                    span { class: "lock-gate-icon",
                        { icons::Icon(icons::IconProps { name: "lock".to_string(), size: 22, stroke_width: "2".to_string(), stroke: "var(--color-accent)".to_string() }) }
                    }
                    span { class: "multi-sheet-title lock-gate-title",
                        if setup { "{i18n::t(\"lock.setup_title\")}" } else { "{title}" }
                    }
                }
                p { class: "lock-gate-note", "{i18n::t(\"lock.web_note\")}" }
                if setup {
                    p { class: "lock-gate-note", "{i18n::t(\"lock.setup_note\")}" }
                    label { class: "lock-field",
                        span { "{i18n::t(\"lock.pin_label\")}" }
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
                    if let Some(key) = *error.read() {
                        p { class: "lock-gate-error", role: "alert", "{i18n::t(key)}" }
                    }
                    button {
                        class: "lock-primary",
                        disabled: *busy.read(),
                        onclick: submit_setup,
                        "{i18n::t(\"lock.pin_set\")}"
                    }
                } else {
                    if has_cred {
                        button {
                            class: "lock-primary",
                            disabled: *busy.read(),
                            onclick: submit_platform,
                            "{i18n::t(\"lock.platform_verify\")}"
                        }
                    }
                    label { class: "lock-field",
                        span { "{i18n::t(\"lock.pin_label\")}" }
                        input {
                            class: "lock-pin-input",
                            r#type: "password",
                            inputmode: "numeric",
                            autocomplete: "current-password",
                            maxlength: "8",
                            value: "{pin}",
                            oninput: move |e| pin.set(e.value()),
                        }
                    }
                    if let Some(key) = *error.read() {
                        p { class: "lock-gate-error", role: "alert", "{i18n::t(key)}" }
                    }
                    button {
                        class: if has_cred { "lock-secondary" } else { "lock-primary" },
                        disabled: *busy.read(),
                        onclick: submit_pin,
                        "{i18n::t(\"lock.pin_verify\")}"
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

#[cfg(test)]
mod tests {
    use super::*;

    fn memo(id: &str, locked: Option<bool>, deleted: bool) -> moment_core::Memo {
        serde_json::from_value(serde_json::json!({
            "id": id,
            "title": "题",
            "locked": locked,
            "deletedAt": if deleted { Some(1i64) } else { None },
            "createdAt": "2026-01-01T00:00:00.000Z",
            "updatedAt": "2026-01-01T00:00:00.000Z",
            "doc": [{"id": "b1", "type": "paragraph",
                     "children": [{"text": "正文"}]}]
        }))
        .unwrap()
    }

    /// 遮蔽判定：锁定未解锁才遮；负对照——已解锁、
    /// 未锁定、locked=false 三态皆不遮。
    #[test]
    fn masked_only_when_locked_and_not_unlocked() {
        assert!(is_masked(&memo("a", Some(true), false), false));
        assert!(!is_masked(&memo("a", Some(true), false), true));
        assert!(!is_masked(&memo("a", None, false), false));
        assert!(!is_masked(&memo("a", Some(false), false), false));
    }

    /// 多选导出门：勾选含锁定篇才验证；负对照——
    /// 未勾选的锁定篇、已删锁定篇不触发。
    #[test]
    fn selection_auth_only_for_selected_live_locked() {
        let memos = [
            memo("a", Some(true), false),
            memo("b", None, false),
            memo("c", Some(true), true),
        ];
        let sel: HashSet<String> = ["b".to_string()].into_iter().collect();
        assert!(!selection_needs_auth(memos.iter(), &sel));
        let sel: HashSet<String> = ["a".to_string(), "b".to_string()].into_iter().collect();
        assert!(selection_needs_auth(memos.iter(), &sel));
        let sel: HashSet<String> = ["c".to_string()].into_iter().collect();
        assert!(!selection_needs_auth(memos.iter(), &sel));
    }

    /// 取消世代：取消后旧捕获作废、新捕获有效；
    /// 负对照——未取消时捕获恒当前。
    #[test]
    fn cancel_invalidates_inflight_generation() {
        let mut gen = GenToken::default();
        let captured = gen;
        assert!(gen.is_current(captured));
        gen.bump();
        assert!(!gen.is_current(captured));
        assert!(gen.is_current(gen));
    }

    /// 整库备份锁定计数只认在库锁定篇；负对照——
    /// 待删锁定篇、未锁定篇不计。
    #[test]
    fn locked_live_count_excludes_deleted_and_unlocked() {
        let memos = [
            memo("a", Some(true), false),
            memo("b", Some(true), true),
            memo("c", None, false),
        ];
        assert_eq!(count_locked_live(memos.iter()), 1);
        assert_eq!(count_locked_live(memos[1..].iter()), 0);
    }

    #[test]
    fn pin_shape() {
        assert!(pin_valid("1234"));
        assert!(pin_valid("12345678"));
        assert!(!pin_valid("123"));
        assert!(!pin_valid("123456789"));
        assert!(!pin_valid("12a4"));
        assert!(!pin_valid(""));
    }

    #[test]
    fn hex_to_b64url_known_values() {
        assert_eq!(hex_to_b64url(""), "");
        assert_eq!(hex_to_b64url("66"), "Zg");
        assert_eq!(hex_to_b64url("666f"), "Zm8");
        assert_eq!(hex_to_b64url("666f6f"), "Zm9v");
        assert_eq!(hex_to_b64url("fbff"), "-_8");
    }
}

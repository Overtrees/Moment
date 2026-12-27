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

pub(crate) fn session_relock_all(why: &str) {
    let n = SESSION.read().len();
    if n > 0 {
        SESSION.write().clear();
        diag::log(
            "APP",
            &format!("note lock session relock all n={n} why={why} src=note-lock"),
        );
    }
}

/// 失焦遮屏态：blur/idle/hidden 立即不透明遮全屏
/// （防旁窥/截屏残影），回焦/点按遮屏解除。
static SHIELDED: GlobalSignal<bool> = Signal::global(|| false);

pub(crate) fn shielded() -> bool {
    *SHIELDED.read()
}

pub(crate) const BLUR_RELOCK_MS: i64 = 60_000;
pub(crate) const IDLE_RELOCK_MS: i64 = 300_000;

/// 重锁到期判定（纯函数负对照）：达到阈值即到期。
pub(crate) fn relock_due(elapsed_ms: i64, threshold_ms: i64) -> bool {
    elapsed_ms >= threshold_ms
}

pub(crate) fn set_shield(on: bool, why: &str) {
    if *SHIELDED.read() != on {
        *SHIELDED.write() = on;
        diag::log(
            "APP",
            &format!("note lock shield {} why={why} src=note-lock", if on { "on" } else { "off" }),
        );
    }
}

/// 切后台/失焦/无操作重锁守望（App 挂载装一次）：
/// hidden/pagehide 即重锁+遮屏；window blur 立即遮
/// 屏、失焦满 60s 重锁；无操作 5min 重锁+遮屏。
/// 编辑器在场则当场退回锁定屏（Editor 门派生）。
pub(crate) fn spawn_relock_watch() {
    spawn(async move {
        let js = format!(
            "if (!window.__mnNoteLockWatch) {{ window.__mnNoteLockWatch = true; \
             const f = () => {{ dioxus.send(document.visibilityState === 'hidden' ? 'hidden' : 'visible'); }}; \
             document.addEventListener('visibilitychange', f); \
             window.addEventListener('pagehide', () => dioxus.send('pagehide')); \
             window.addEventListener('moment:lock-refused', (e) => dioxus.send('refused:' + ((e.detail && e.detail.n) || 1))); \
             let blurTimer = null; \
             window.addEventListener('blur', () => {{ dioxus.send('blur'); \
               clearTimeout(blurTimer); blurTimer = setTimeout(() => dioxus.send('blur-timeout'), {BLUR_RELOCK_MS}); }}); \
             window.addEventListener('focus', () => {{ clearTimeout(blurTimer); dioxus.send('focus'); }}); \
             let idleTimer = null; \
             const armIdle = () => {{ clearTimeout(idleTimer); \
               idleTimer = setTimeout(() => dioxus.send('idle'), {IDLE_RELOCK_MS}); }}; \
             ['pointerdown', 'keydown', 'touchstart', 'wheel'].forEach((t) => \
               window.addEventListener(t, armIdle, {{ passive: true }})); \
             armIdle(); }}"
        );
        let mut eval = document::eval(&js);
        let mut blur_at: Option<i64> = None;
        while let Ok(why) = eval.recv::<String>().await {
            // 桥/插件拒读 toast（锁定批三）：host
            // 聚合 N 篇后经事件明示未被读取。
            if let Some(n) = why.strip_prefix("refused:") {
                diag::log(
                    "APP",
                    &format!("note lock bridge refused n={n} src=note-lock"),
                );
                crate::failtoast::notice_warn(
                    &i18n::tf("lock.bridge_refused_n", &[("n", n)]),
                    None,
                );
            } else {
                match why.as_str() {
                    "blur" => {
                        blur_at = Some(now_ms());
                        set_shield(true, "blur");
                    }
                    "focus" => {
                        if let Some(at) = blur_at.take() {
                            if relock_due(now_ms() - at, BLUR_RELOCK_MS) {
                                session_relock_all("blur-60s");
                            }
                        }
                        set_shield(false, "focus");
                    }
                    "blur-timeout" => session_relock_all("blur-60s"),
                    "idle" => {
                        session_relock_all("idle-5min");
                        set_shield(true, "idle");
                    }
                    "visible" => set_shield(false, "visible"),
                    // hidden / pagehide：即重锁 + 遮屏，
                    // 回前台见遮屏/锁定屏，不露正文残影。
                    _ => {
                        session_relock_all(&why);
                        set_shield(true, &why);
                    }
                }
            }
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
pub(crate) struct GenToken(u64);

impl GenToken {
    pub(crate) fn bump(&mut self) {
        self.0 = self.0.wrapping_add(1);
    }
    pub(crate) fn is_current(self, captured: GenToken) -> bool {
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

/// 新 PIN 形态：6–8 位数字（下限 6；存量 4–5 位
/// PIN 验证路不认形态、照常可验，改 PIN 时须达新
/// 下限）。
pub(crate) fn pin_valid(pin: &str) -> bool {
    (6..=8).contains(&pin.len()) && pin.bytes().all(|b| b.is_ascii_digit())
}

/// PBKDF2 迭代下限（OWASP SHA-256 口径 310k）。
pub(crate) const PBKDF2_ITERS: u32 = 310_000;

/// 错 PIN 冷却：错满 5 次起 30s、逐次翻倍、封顶
/// 5min。纯函数供断言负对照。
pub(crate) fn cooldown_ms(fail_count: u32) -> i64 {
    if fail_count < 5 {
        return 0;
    }
    let shift = (fail_count - 5).min(4);
    (30_000i64 << shift).min(300_000)
}

pub(crate) fn now_ms() -> i64 {
    js_sys::Date::now() as i64
}

/// 本机验证凭据（localStorage，不同步）：PIN 只存
/// 加盐 SHA-256 摘要；平台凭据只存 credential id 与
/// user handle（系统侧私钥不出设备，本端无签名校验
/// 服务端，WebAuthn 在此承担系统用户验证门）。
#[derive(Clone, Default, Serialize, Deserialize)]
pub(crate) struct LockStore {
    pub(crate) pin_salt: String,
    pub(crate) pin_hash: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    pub(crate) cred_id: Option<String>,
    #[serde(default)]
    pub(crate) user_handle: String,
    /// PBKDF2 迭代数；0 = 存量 SHA-256 摘要（验证
    /// 成功即升级重哈希，见 AuthGate PIN 路）。
    #[serde(default)]
    pub(crate) pin_iters: u32,
    /// 连续错 PIN 计数与冷却截止（持久化，重启不
    /// 清零）；任一验证成功清零。
    #[serde(default)]
    pub(crate) fail_count: u32,
    #[serde(default)]
    pub(crate) cooldown_until_ms: i64,
}

const LS_KEY: &str = "moment_note_lock_v1";

pub(crate) fn load_store() -> Option<LockStore> {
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

pub(crate) fn save_store(store: &LockStore) -> bool {
    let Some(storage) = web_sys::window().and_then(|w| w.local_storage().ok().flatten())
    else {
        return false;
    };
    match serde_json::to_string(store) {
        Ok(raw) => storage.set_item(LS_KEY, &raw).is_ok(),
        Err(_) => false,
    }
}

pub(crate) fn remove_store() -> bool {
    web_sys::window()
        .and_then(|w| w.local_storage().ok().flatten())
        .map(|s| s.remove_item(LS_KEY).is_ok())
        .unwrap_or(false)
}

/// 设置行凭据状态文案键（未设置/PIN/平台+PIN）。
pub(crate) fn credential_status_key() -> &'static str {
    match load_store() {
        None => "lock.manage_sub_none",
        Some(s) if s.cred_id.is_some() => "lock.manage_sub_platform",
        Some(_) => "lock.manage_sub_pin",
    }
}

/// 错 PIN 记账：计数+1、达阈置冷却，持久化后回
/// (计数, 冷却截止)。写失败不假装已记（Diag 明示）。
fn record_pin_failure(current: &LockStore) -> (u32, i64) {
    let fail = current.fail_count.saturating_add(1);
    let until = now_ms() + cooldown_ms(fail);
    let mut next = current.clone();
    next.fail_count = fail;
    next.cooldown_until_ms = if cooldown_ms(fail) > 0 { until } else { 0 };
    if !save_store(&next) {
        diag::log("APP", "note lock fail-count save failed src=note-lock");
    }
    (fail, next.cooldown_until_ms)
}

/// 验证成功清失败账（有账才写，避免无谓落盘）。
fn record_verify_success(current: &LockStore) {
    if current.fail_count == 0 && current.cooldown_until_ms == 0 {
        return;
    }
    let mut next = current.clone();
    next.fail_count = 0;
    next.cooldown_until_ms = 0;
    let _ = save_store(&next);
}

/// 平台失败分型（场景×错误名→红字文案键）：取消/
/// 不支持/凭据失效/已登记/通用失败分开，不一律
/// 「未完成」。register=true 为登记场景。
pub(crate) fn platform_error_key(name: &str, register: bool) -> &'static str {
    match (name, register) {
        ("NotAllowedError", true) | ("AbortError", true) => "lock.register_cancelled",
        ("NotAllowedError", false) | ("AbortError", false) => "lock.platform_cancelled",
        ("NotSupportedError", _) | ("SecurityError", _) => "lock.platform_unsupported",
        ("InvalidStateError", true) => "lock.register_exists",
        ("InvalidStateError", false) => "lock.platform_missing",
        (_, true) => "lock.register_failed",
        (_, false) => "lock.platform_failed",
    }
}

fn js_str(s: &str) -> String {
    serde_json::to_string(s).unwrap_or_else(|_| "\"\"".to_string())
}

/// PIN 摘要：iters≥PBKDF2_ITERS 走 PBKDF2-HMAC-
/// SHA-256（盐 hex 字节），iters=0 为存量 SHA-256
/// （盐:PIN）仅供旧仓验证、成功即升级。无安全上下
/// 文回空串，调用方显式报错、不降级弱哈希冒充。
pub(crate) async fn hash_pin(salt: &str, pin: &str, iters: u32) -> String {
    let js = if iters == 0 {
        format!(
            "(async () => {{ try {{ \
               if (!window.crypto || !crypto.subtle) {{ dioxus.send(''); return; }} \
               const data = new TextEncoder().encode({} + ':' + {}); \
               const buf = await crypto.subtle.digest('SHA-256', data); \
               dioxus.send(Array.from(new Uint8Array(buf)).map(b => b.toString(16).padStart(2, '0')).join('')); \
             }} catch (e) {{ dioxus.send(''); }} }})();",
            js_str(salt),
            js_str(pin)
        )
    } else {
        format!(
            "(async () => {{ try {{ \
               if (!window.crypto || !crypto.subtle) {{ dioxus.send(''); return; }} \
               const saltHex = {}; \
               const saltBytes = new Uint8Array(saltHex.match(/../g).map(h => parseInt(h, 16))); \
               const key = await crypto.subtle.importKey('raw', new TextEncoder().encode({}), 'PBKDF2', false, ['deriveBits']); \
               const buf = await crypto.subtle.deriveBits({{ name: 'PBKDF2', salt: saltBytes, iterations: {iters}, hash: 'SHA-256' }}, key, 256); \
               dioxus.send(Array.from(new Uint8Array(buf)).map(b => b.toString(16).padStart(2, '0')).join('')); \
             }} catch (e) {{ dioxus.send(''); }} }})();",
            js_str(salt),
            js_str(pin)
        )
    };
    let mut eval = document::eval(&js);
    eval.recv::<String>().await.unwrap_or_default()
}

pub(crate) async fn random_hex(bytes: usize) -> String {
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
pub(crate) async fn platform_available() -> bool {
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
pub(crate) async fn webauthn_create(user_handle_hex: &str) -> String {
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

/// 平台凭据验证执行体（主钮直调与开门自动共用）：
/// 世代守卫回程、成功清失败账、失败分型红字并展
/// 开 PIN 次路。
fn verify_platform(
    store: Signal<Option<LockStore>>,
    mut busy: Signal<bool>,
    mut error: Signal<Option<String>>,
    mut pin_open: Signal<bool>,
    gen: Signal<GenToken>,
    on_success: EventHandler<()>,
) {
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
            if let Some(current) = store.read().clone() {
                record_verify_success(&current);
            }
            diag::log("APP", "note lock verify ok route=platform src=note-lock");
            on_success.call(());
        } else {
            let name = outcome.strip_prefix("ERR:").unwrap_or("unknown");
            pin_open.set(true);
            error.set(Some(i18n::t(platform_error_key(name, false))));
            diag::log(
                "APP",
                &format!("note lock verify failed route=platform {name} src=note-lock"),
            );
        }
    });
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
    // 红字已本地化成文（含冷却秒数/剩余次数参数）。
    let mut error = use_signal(|| Option::<String>::None);
    // PIN 次钮：有平台凭据时 PIN 折叠、点次钮展开；
    // 无平台凭据时 PIN 为主路恒展开。
    let mut pin_open = use_signal(|| {
        load_store().map(|s| s.cred_id.is_none()).unwrap_or(true)
    });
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
            error.set(Some(i18n::t("lock.pin_invalid")));
            return;
        }
        if p1 != p2 {
            error.set(Some(i18n::t("lock.pin_mismatch")));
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
                busy.set(false);
                error.set(Some(i18n::t(platform_error_key(&name, true))));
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
        // 冷却中 PIN 路封死（平台路仍可验），红字报
        // 剩余秒数。
        let remain = current.cooldown_until_ms - now_ms();
        if remain > 0 {
            error.set(Some(i18n::tf(
                "lock.pin_cooldown",
                &[("s", &((remain + 999) / 1000).to_string())],
            )));
            diag::log("APP", "note lock pin blocked cooldown src=note-lock");
            return;
        }
        let p = pin.read().clone();
        busy.set(true);
        error.set(None);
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
                busy.set(false);
                diag::log("APP", "note lock verify ok route=pin src=note-lock");
                on_success.call(());
            } else if hash.is_empty() {
                busy.set(false);
                error.set(Some(i18n::t("lock.web_unavailable")));
                diag::log("APP", "note lock verify unavailable reason=no-subtle src=note-lock");
            } else {
                busy.set(false);
                let (fail, until) = record_pin_failure(&current);
                let remain = until - now_ms();
                if remain > 0 {
                    error.set(Some(i18n::tf(
                        "lock.pin_cooldown",
                        &[("s", &((remain + 999) / 1000).to_string())],
                    )));
                } else {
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

    let submit_platform = move |_| {
        verify_platform(store, busy, error, pin_open, gen, on_success);
    };

    // 主钮直调：有平台凭据时开门即调 WebAuthn（触发
    // 钮的用户激活在效期内），失败/取消红字分型并展
    // 开 PIN 次路；只自动一次，重试认主钮。
    let mut auto_tried = use_signal(|| false);
    use_effect(move || {
        if has_cred && !*auto_tried.read() {
            auto_tried.set(true);
            verify_platform(store, busy, error, pin_open, gen, on_success);
        }
    });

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
                    if let Some(msg) = error.read().clone() {
                        p { class: "lock-gate-error", role: "alert", "{msg}" }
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
                            if *busy.read() { "{i18n::t(\"lock.verifying\")}" } else { "{i18n::t(\"lock.platform_verify\")}" }
                        }
                    }
                    if let Some(msg) = error.read().clone() {
                        p { class: "lock-gate-error", role: "alert", "{msg}" }
                    }
                    if *pin_open.read() {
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
                        button {
                            class: if has_cred { "lock-secondary" } else { "lock-primary" },
                            disabled: *busy.read(),
                            onclick: submit_pin,
                            "{i18n::t(\"lock.pin_verify\")}"
                        }
                    } else {
                        button {
                            class: "lock-secondary",
                            onclick: move |_| pin_open.set(true),
                            "{i18n::t(\"lock.pin_verify\")}"
                        }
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
        // 新 PIN 下限 6：存量 4–5 位形态不再可设。
        assert!(!pin_valid("1234"));
        assert!(!pin_valid("12345"));
        assert!(pin_valid("123456"));
        assert!(pin_valid("12345678"));
        assert!(!pin_valid("123456789"));
        assert!(!pin_valid("12345a"));
        assert!(!pin_valid(""));
    }

    /// 冷却：错满 5 次 30s、翻倍、封顶 5min；
    /// 负对照——4 次零冷却、超封顶不溢。
    #[test]
    fn cooldown_doubles_and_caps() {
        assert_eq!(cooldown_ms(0), 0);
        assert_eq!(cooldown_ms(4), 0);
        assert_eq!(cooldown_ms(5), 30_000);
        assert_eq!(cooldown_ms(6), 60_000);
        assert_eq!(cooldown_ms(7), 120_000);
        assert_eq!(cooldown_ms(8), 240_000);
        assert_eq!(cooldown_ms(9), 300_000);
        assert_eq!(cooldown_ms(100), 300_000);
        assert!(PBKDF2_ITERS >= 310_000);
    }

    /// 失败分型按场景：同错误名登记/验证文案不同；
    /// 负对照——未知错误回落场景通用键。
    #[test]
    fn platform_error_typed_by_scene() {
        assert_eq!(platform_error_key("NotAllowedError", false), "lock.platform_cancelled");
        assert_eq!(platform_error_key("NotAllowedError", true), "lock.register_cancelled");
        assert_eq!(platform_error_key("InvalidStateError", false), "lock.platform_missing");
        assert_eq!(platform_error_key("InvalidStateError", true), "lock.register_exists");
        assert_eq!(platform_error_key("SecurityError", false), "lock.platform_unsupported");
        assert_eq!(platform_error_key("Whatever", false), "lock.platform_failed");
        assert_eq!(platform_error_key("Whatever", true), "lock.register_failed");
    }

    /// 重锁阈值：blur 60s / idle 5min，差 1ms 不到。
    #[test]
    fn relock_thresholds() {
        assert!(!relock_due(BLUR_RELOCK_MS - 1, BLUR_RELOCK_MS));
        assert!(relock_due(BLUR_RELOCK_MS, BLUR_RELOCK_MS));
        assert!(!relock_due(IDLE_RELOCK_MS - 1, IDLE_RELOCK_MS));
        assert!(relock_due(IDLE_RELOCK_MS, IDLE_RELOCK_MS));
        assert_eq!(BLUR_RELOCK_MS, 60_000);
        assert_eq!(IDLE_RELOCK_MS, 300_000);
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

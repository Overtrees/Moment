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

use std::collections::{HashMap, HashSet};

use dioxus::prelude::*;
use serde::{Deserialize, Serialize};

use crate::{diag, i18n};

pub(crate) use crate::note_lock_gate::AuthGate;

/// 本机会话解锁集（单篇粒度）。GlobalSignal 读即订阅：
/// 卡片/编辑器门随解锁/重锁自动重渲染。
static SESSION: GlobalSignal<HashSet<String>> = Signal::global(HashSet::new);
/// 会话解锁时刻账（导出免二次认解锁 ≤30s，与
/// iOS 同档）：重锁同清、不落盘。
static UNLOCKED_AT: GlobalSignal<HashMap<String, i64>> = Signal::global(HashMap::new);
/// 导出验证票据（60s 覆盖当次锁定集，与 iOS
/// 同档）：重锁/切后台失效、不落盘。
static EXPORT_TICKET: GlobalSignal<Option<(HashSet<String>, i64)>> =
    Signal::global(|| None);

pub(crate) fn session_unlocked(memo_id: &str) -> bool {
    SESSION.read().contains(memo_id)
}

pub(crate) fn session_nonempty() -> bool {
    !SESSION.read().is_empty()
}

/// 遮屏值得升起判定（纯函数负对照）：会话解锁
/// 集非空才 blur/idle 遮——集空时正文本就遮蔽，
/// 遮屏只添一 tap。
pub(crate) fn shield_worthy(session_len: usize) -> bool {
    session_len > 0
}

pub(crate) fn session_unlock(memo_id: &str) {
    UNLOCKED_AT
        .write()
        .insert(memo_id.to_string(), now_ms());
    if SESSION.write().insert(memo_id.to_string()) {
        diag::log("APP", &format!("note lock session unlock {memo_id} src=note-lock"));
    }
}

pub(crate) fn session_relock(memo_id: &str, why: &str) {
    UNLOCKED_AT.write().remove(memo_id);
    if let Some((ids, _)) = EXPORT_TICKET.write().as_mut() {
        ids.remove(memo_id);
    }
    clear_reveal(memo_id);
    if SESSION.write().remove(memo_id) {
        diag::log(
            "APP",
            &format!("note lock session relock {memo_id} why={why} src=note-lock"),
        );
    }
}

pub(crate) fn session_relock_all(why: &str) {
    UNLOCKED_AT.write().clear();
    *EXPORT_TICKET.write() = None;
    let n = SESSION.read().len();
    if n > 0 {
        SESSION.write().clear();
        diag::log(
            "APP",
            &format!("note lock session relock all n={n} why={why} src=note-lock"),
        );
    }
}

/// 导出免二次判定（纯函数负对照，与 iOS 同档）：
/// ①锁定篇全在会话且解锁 ≤30s；②60s 票据覆盖
/// 当次锁定集（子集）。空集直通（无锁定）。
pub(crate) fn export_skip_decision(
    unlocked_at: &HashMap<String, i64>,
    ticket: Option<&(HashSet<String>, i64)>,
    ids: &HashSet<String>,
    now: i64,
) -> bool {
    if ids.is_empty() {
        return true;
    }
    if ids.iter().all(|id| {
        unlocked_at
            .get(id)
            .map(|at| now - at <= 30_000)
            .unwrap_or(false)
    }) {
        return true;
    }
    ticket
        .map(|(covered, expiry)| *expiry > now && ids.is_subset(covered))
        .unwrap_or(false)
}

pub(crate) fn export_skip(ids: &HashSet<String>) -> bool {
    let skip = export_skip_decision(
        &UNLOCKED_AT.read(),
        EXPORT_TICKET.read().as_ref(),
        ids,
        now_ms(),
    );
    if skip && !ids.is_empty() {
        diag::log(
            "APP",
            &format!("note lock export skip n={} src=note-lock", ids.len()),
        );
    }
    skip
}

pub(crate) fn issue_export_ticket(ids: HashSet<String>) {
    if ids.is_empty() {
        return;
    }
    diag::log(
        "APP",
        &format!("note lock export ticket issue n={} ttl=60 src=note-lock", ids.len()),
    );
    *EXPORT_TICKET.write() = Some((ids, now_ms() + 60_000));
}

/// 揭示交叉淡入态：锁定屏验证成功先置本标记再
/// 会话解锁，Editor 据此 180ms 交叉淡入（零位
/// 移）而非编辑页 280ms 滑入；180ms 后清。
static REVEAL: GlobalSignal<Option<String>> = Signal::global(|| None);

pub(crate) fn begin_reveal(memo_id: &str) {
    *REVEAL.write() = Some(memo_id.to_string());
}

pub(crate) fn reveal_pending(memo_id: &str) -> bool {
    REVEAL.read().as_deref() == Some(memo_id)
}

pub(crate) fn clear_reveal(memo_id: &str) {
    if reveal_pending(memo_id) {
        *REVEAL.write() = None;
    }
}

/// 失焦遮屏态：会话非空时 blur/idle/hidden 立即
/// 不透明遮全屏（防旁窥/截屏残影），回焦/点按/
/// 键盘解除。解除世代供锁定屏自动开门（揭屏后
/// 省一 tap；锁定屏挂载后世代递增才触发，存量
/// 世代不误开）。
static SHIELDED: GlobalSignal<bool> = Signal::global(|| false);
static SHIELD_GEN: GlobalSignal<u64> = Signal::global(|| 0);

pub(crate) fn shielded() -> bool {
    *SHIELDED.read()
}

pub(crate) fn shield_gen() -> u64 {
    *SHIELD_GEN.read()
}

pub(crate) const BLUR_RELOCK_MS: i64 = 60_000;
pub(crate) const IDLE_RELOCK_MS: i64 = 300_000;
/// idle 预警提前量：到期前 30s 出续期横幅。
pub(crate) const IDLE_WARN_MS: i64 = 30_000;

/// 重锁到期判定（纯函数负对照）：达到阈值即到期。
pub(crate) fn relock_due(elapsed_ms: i64, threshold_ms: i64) -> bool {
    elapsed_ms >= threshold_ms
}

pub(crate) fn set_shield(on: bool, why: &str) {
    if *SHIELDED.read() != on {
        *SHIELDED.write() = on;
        if !on {
            *SHIELD_GEN.write() += 1;
        }
        diag::log(
            "APP",
            &format!("note lock shield {} why={why} src=note-lock", if on { "on" } else { "off" }),
        );
    }
}

/// idle 预警态（到期时刻 ms；None=无预警）。
/// 横幅 fixed 呈现不占布局流，续期/滚动位零扰。
static IDLE_WARN_UNTIL: GlobalSignal<Option<i64>> = Signal::global(|| None);

pub(crate) fn idle_warn_until() -> Option<i64> {
    *IDLE_WARN_UNTIL.read()
}

pub(crate) fn clear_idle_warn() {
    if IDLE_WARN_UNTIL.read().is_some() {
        *IDLE_WARN_UNTIL.write() = None;
    }
}

/// 切后台/失焦/无操作重锁守望（App 挂载装一次）：
/// hidden/pagehide 即重锁（会话非空才遮屏）；
/// window blur 会话非空才遮屏、失焦满 60s 重锁；
/// 无操作到期前 30s 预警、5min 重锁+遮屏，任
/// 一活动续期（预警期活动只报一次续期，不洪泛
/// 通道）。编辑器在场则当场退回锁定屏。
pub(crate) fn spawn_relock_watch() {
    spawn(async move {
        let warn_at = IDLE_RELOCK_MS - IDLE_WARN_MS;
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
             let idleTimer = null; let warnTimer = null; let warned = false; \
             const armIdle = () => {{ clearTimeout(idleTimer); clearTimeout(warnTimer); \
               if (warned) {{ warned = false; dioxus.send('idle-renew'); }} \
               warnTimer = setTimeout(() => {{ warned = true; dioxus.send('idle-warn'); }}, {warn_at}); \
               idleTimer = setTimeout(() => {{ warned = false; dioxus.send('idle'); }}, {IDLE_RELOCK_MS}); }}; \
             window.__mnLockArmIdle = armIdle; \
             ['pointerdown', 'keydown', 'touchstart', 'wheel', 'scroll'].forEach((t) => \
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
                        if shield_worthy(SESSION.read().len()) {
                            set_shield(true, "blur");
                        }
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
                    "idle-warn" => {
                        if shield_worthy(SESSION.read().len()) {
                            *IDLE_WARN_UNTIL.write() =
                                Some(now_ms() + IDLE_WARN_MS);
                            diag::log(
                                "APP",
                                "note lock idle warn src=note-lock",
                            );
                        }
                    }
                    "idle-renew" => {
                        clear_idle_warn();
                        diag::log(
                            "APP",
                            "note lock idle renew src=note-lock",
                        );
                    }
                    "idle" => {
                        clear_idle_warn();
                        let worthy = shield_worthy(SESSION.read().len());
                        session_relock_all("idle-5min");
                        if worthy {
                            set_shield(true, "idle");
                        }
                    }
                    "visible" => set_shield(false, "visible"),
                    // hidden / pagehide：即重锁，会话
                    // 非空才遮屏，回前台见遮屏/锁定
                    // 屏，不露正文残影。
                    _ => {
                        let worthy = shield_worthy(SESSION.read().len());
                        session_relock_all(&why);
                        if worthy {
                            set_shield(true, &why);
                        }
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

/// 多选导出验证判定：勾选集中任一篇锁定→候选
/// 验证（免二次认 export_skip 会话30s/票据60s）。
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

/// PIN 输入过滤（纯函数负对照）：只留 ASCII 数
/// 字、截 8 位——粘贴/中文输入法混入字母零入账。
pub(crate) fn pin_digits(raw: &str) -> String {
    raw.chars()
        .filter(|c| c.is_ascii_digit())
        .take(8)
        .collect()
}

/// 冷却剩余秒（向上取整；到期/无冷却回 0）。
pub(crate) fn cooldown_remaining_s(until_ms: i64, now: i64) -> i64 {
    if until_ms <= now {
        0
    } else {
        (until_ms - now + 999) / 1000
    }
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
pub(crate) fn record_pin_failure(current: &LockStore) -> (u32, i64) {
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
pub(crate) fn record_verify_success(current: &LockStore) {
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
pub(crate) async fn webauthn_get(cred_id: &str) -> String {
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

    /// 遮屏只认会话非空；负对照——集空不遮。
    #[test]
    fn shield_only_when_session_nonempty() {
        assert!(!shield_worthy(0));
        assert!(shield_worthy(1));
        assert_eq!(IDLE_WARN_MS, 30_000);
    }

    /// 导出免二次：会话解锁 ≤30s / 60s 票据子集
    /// 放行；负对照——31s、票据过期、超集不放行。
    #[test]
    fn export_skip_session30_and_ticket60() {
        let ids: HashSet<String> = ["a".to_string()].into_iter().collect();
        let at: HashMap<String, i64> = [("a".to_string(), 0)].into_iter().collect();
        assert!(export_skip_decision(&at, None, &ids, 30_000));
        assert!(!export_skip_decision(&at, None, &ids, 30_001));
        let ticket = (ids.clone(), 60_000);
        assert!(export_skip_decision(
            &HashMap::new(),
            Some(&ticket),
            &ids,
            59_999
        ));
        assert!(!export_skip_decision(
            &HashMap::new(),
            Some(&ticket),
            &ids,
            60_000
        ));
        let superset: HashSet<String> =
            ["a".to_string(), "b".to_string()].into_iter().collect();
        assert!(!export_skip_decision(
            &HashMap::new(),
            Some(&ticket),
            &superset,
            1_000
        ));
        assert!(export_skip_decision(
            &HashMap::new(),
            None,
            &HashSet::new(),
            1_000
        ));
    }

    /// PIN 过滤只留数字截 8；冷却秒向上取整。
    #[test]
    fn pin_filter_and_cooldown_seconds() {
        assert_eq!(pin_digits("12a3 456789"), "12345678");
        assert_eq!(pin_digits("中文"), "");
        assert_eq!(cooldown_remaining_s(0, 1_000), 0);
        assert_eq!(cooldown_remaining_s(1_000, 1_000), 0);
        assert_eq!(cooldown_remaining_s(1_001, 1_000), 1);
        assert_eq!(cooldown_remaining_s(31_000, 1_000), 30);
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

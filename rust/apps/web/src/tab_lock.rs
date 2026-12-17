//! 多标签持有者仲裁与释放唤醒（fix/web-tab-lock-release）。
//!
//! 原机制只有 SAHPool 同步句柄一重独占，占用标签靠轮
//! 询重建 Worker 反复 install 探测释放：等待是 250ms
//! tick 串行睡眠（前 8 轮 ×8、其后 ×20），后台标签的
//! setTimeout 被浏览器强节流（隐藏数分钟后约 1 次/分
//! 钟）时每个 tick 都可能拖满一分钟，下一轮探测被推迟
//! 到分钟级；「立即重试」催促标记也只在 tick 之间被读
//! 到，点击同样卡在节流睡眠之后——释放解除不稳定、重
//! 试无效同源于此（无事件信号 + tick 串行睡眠放大节
//! 流）。
//!
//! 新机制：Web Locks 作持有者仲裁的事件面，SAHPool 句
//! 柄仍是数据面独占真值（两面分工不混）——
//! - 启动先 claim：ifAvailable 请求拿到锁 = 本标签为指
//!   定持有者，锁持有至页消亡（浏览器在关页/崩溃/丢弃
//!   时自动释放，不靠页面代码收尾）；拿不到 = 已有持有
//!   者，排队等 grant，grant 即持有者已释放的事件信号，
//!   占用等待被立即唤醒重试，不再等轮询节拍。
//! - 持有者 pagehide 时经 BroadcastChannel 广播释放，
//!   覆盖 Web Locks 不可用引擎与「持有者是旧版本标签、
//!   未持 Web Lock」的混版场景；广播只是唤醒提示，是否
//!   真能接管仍以 SAH install 结果为准（bfcache 返回的
//!   持有者广播后仍持句柄，占用方重试失败回等待，无害）。
//! - 占用等待是单次睡眠与唤醒通道的竞速（不再 tick 串
//!   行）：催促（立即重试钮）、只读打开请求、页面重新
//!   可见/聚焦、lock grant、释放广播任一到达即刻唤醒；
//!   轮询只作混版/无锁引擎的兜底节拍，单次计时不放大
//!   节流。尝试进行中到达的唤醒以闩锁留存，下一次等待
//!   立即消费——点击永不丢失。
//! - 退出占用等待但不成为持有者时（只读打开排队中/会
//!   话降级）必须撤队/放锁，不挡后续标签的事件唤醒；
//!   只读看守随后重新 claim，grant 即接管可用信号。
//!
//! 本模块只管仲裁与唤醒；占用呈现、SAH 探测与姿态分流
//! 归 persist。决策行记 Diag（claim 三态/grant/唤醒原
//! 因由 persist 等待循环记）。

use std::cell::RefCell;

use wasm_bindgen::prelude::*;

/// 释放广播通道名（与占用快照通道分立：作用不同、协
/// 议不混）。
const CHANNEL_NAME: &str = "moment-tab-lock-v1";
const KIND_RELEASED: &str = "holder-released";

/// claim 结局：Held = 本标签持 Web Lock（指定持有者，
/// SAH 仍可能被旧版本标签占用——混版时靠轮询/广播兜
/// 底）；Queued = 持有者在位、本标签排队等 grant；
/// Unavailable = 引擎无 Web Locks，纯轮询/广播兜底。
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Claim {
    Held,
    Queued,
    Unavailable,
}

/// 轮询兜底节拍（纯函数）：与旧 tick 轮询同 cadence
/// （前 8 轮 2s、其后 5s），但单次睡眠竞速唤醒通道，
/// 节流只影响兜底本身、不再被 tick 数放大。
pub fn poll_interval_ms(retries: u32) -> i32 {
    if retries < 8 {
        2_000
    } else {
        5_000
    }
}

/// Web Lock 名（纯函数）：按池隔离——异池（异分区指
/// 纹）互不仲裁，与 SAH 池独占口径同界。pool 入参已由
/// persist 解析校验（"default" 或合法指纹）。
pub fn lock_name(pool: &str) -> String {
    format!("moment-holder-{pool}")
}

/// 释放广播消息构造（纯函数）。
fn released_json(pool: &str) -> String {
    serde_json::json!({ "kind": KIND_RELEASED, "pool": pool }).to_string()
}

/// 释放广播是否应唤醒本标签（纯函数，负对照面）：kind
/// 与池全等且本标签未持锁才认——异池广播、异物消息、
/// 本标签自己是持有者时的回声一律不唤醒。
fn release_wakes(raw: &str, my_pool: &str, i_hold: bool) -> bool {
    if i_hold {
        return false;
    }
    let Ok(v) = serde_json::from_str::<serde_json::Value>(raw) else {
        return false;
    };
    v.get("kind").and_then(|k| k.as_str()) == Some(KIND_RELEASED)
        && v.get("pool").and_then(|p| p.as_str()) == Some(my_pool)
}

#[derive(Default)]
struct State {
    pool: Option<String>,
    held: bool,
    queued: bool,
    /// 排队请求的 AbortController（撤队用）。
    abort: Option<JsValue>,
    /// 持锁 promise 的 resolve（主动放锁用：会话降级等
    /// 不成为持有者的退出路径）。
    hold_resolve: Option<js_sys::Function>,
    /// 在等唤醒的等待者（id, resolve）。
    waiters: Vec<(u32, js_sys::Function)>,
    next_waiter: u32,
    /// 无等待者时到达的唤醒闩锁：下一次等待立即消费，
    /// 点击/grant 不因尝试在途而丢失。
    latched: Option<&'static str>,
    listeners_installed: bool,
    pagehide_installed: bool,
}

thread_local! {
    static STATE: RefCell<State> = RefCell::new(State::default());
    static CHANNEL: RefCell<Option<JsValue>> = const { RefCell::new(None) };
}

/// 唤醒全部等待者；无等待者时闩锁留存（见 State 注）。
/// reason 为静态词表：nudge / readonly-open / visible /
/// focus / lock-grant / broadcast。
pub fn wake(reason: &'static str) {
    let waiters: Vec<js_sys::Function> = STATE.with(|s| {
        let mut st = s.borrow_mut();
        if st.waiters.is_empty() {
            st.latched = Some(reason);
            Vec::new()
        } else {
            st.waiters.drain(..).map(|(_, f)| f).collect()
        }
    });
    for f in waiters {
        let _ = f.call1(&JsValue::UNDEFINED, &JsValue::from_str(reason));
    }
}

/// 清闩锁（等待循环入口/接管成功时：陈旧唤醒不给新一
/// 集等待假触发）。
pub fn clear_latch() {
    STATE.with(|s| s.borrow_mut().latched = None);
}

/// 等待唤醒或超时，返回原因（"poll" = 兜底节拍到期）。
/// 单次睡眠与唤醒通道竞速：任一唤醒即刻返回，不再
/// tick 串行查标记。
pub async fn wait_wake(timeout_ms: i32) -> &'static str {
    if let Some(reason) = STATE.with(|s| s.borrow_mut().latched.take()) {
        return reason;
    }
    let (id, wake_promise) = {
        let mut slot = None;
        let promise = js_sys::Promise::new(&mut |resolve, _| {
            slot = Some(resolve);
        });
        let resolve = slot.expect("promise executor runs synchronously");
        let id = STATE.with(|s| {
            let mut st = s.borrow_mut();
            st.next_waiter += 1;
            let id = st.next_waiter;
            st.waiters.push((id, resolve));
            id
        });
        (id, promise)
    };
    let sleep_promise = js_sys::Promise::new(&mut |resolve, _| {
        if let Some(w) = web_sys::window() {
            let _ = w.set_timeout_with_callback_and_timeout_and_arguments_0(
                &resolve, timeout_ms,
            );
        }
    });
    // js-sys Promise::then 的闭包签名与返回值口径不合，
    // 经 Reflect 直调（与本模块 Web Locks 同口径）。
    let on_sleep: js_sys::Function =
        Closure::once_into_js(|| JsValue::from_str("poll")).unchecked_into();
    let sleep_tagged = js_sys::Reflect::get(&sleep_promise, &JsValue::from_str("then"))
        .ok()
        .filter(|f| f.is_function())
        .and_then(|f| {
            f.unchecked_into::<js_sys::Function>()
                .call1(&sleep_promise, &on_sleep)
                .ok()
        })
        .unwrap_or_else(|| sleep_promise.clone().into());
    let raced = js_sys::Promise::race(&js_sys::Array::of2(
        &wake_promise,
        &js_sys::Promise::from(sleep_tagged),
    ));
    let reason = wasm_bindgen_futures::JsFuture::from(raced)
        .await
        .ok()
        .and_then(|v| v.as_string())
        .unwrap_or_else(|| "poll".to_string());
    // 竞速落定后摘除自身等待者条目（唤醒先到时已被
    // wake 摘除，此处摘不到即无操作）——等待者表不积压。
    STATE.with(|s| s.borrow_mut().waiters.retain(|(wid, _)| *wid != id));
    match reason.as_str() {
        "nudge" => "nudge",
        "readonly-open" => "readonly-open",
        "visible" => "visible",
        "focus" => "focus",
        "lock-grant" => "lock-grant",
        "broadcast" => "broadcast",
        _ => "poll",
    }
}

fn locks_api() -> Option<JsValue> {
    let window = web_sys::window()?;
    let locks = js_sys::Reflect::get(&window.navigator(), &JsValue::from_str("locks")).ok()?;
    if locks.is_undefined() || locks.is_null() {
        return None;
    }
    let request = js_sys::Reflect::get(&locks, &JsValue::from_str("request")).ok()?;
    if !request.is_function() {
        return None;
    }
    Some(locks)
}

/// 持锁 promise：resolve 被存入 State 供主动放锁；不
/// resolve 即锁持有至页消亡（浏览器自动释放）。
fn hold_promise() -> js_sys::Promise {
    let mut slot = None;
    let promise = js_sys::Promise::new(&mut |resolve, _| {
        slot = Some(resolve);
    });
    if let Some(resolve) = slot {
        STATE.with(|s| s.borrow_mut().hold_resolve = Some(resolve));
    }
    promise
}

fn mark_held(pool: &str, via: &str) {
    STATE.with(|s| {
        let mut st = s.borrow_mut();
        st.held = true;
        st.queued = false;
        st.abort = None;
    });
    crate::diag::log(
        "SQLITE",
        &format!("tab lock held pool={pool} via={via} src=tab-lock"),
    );
}

/// 排队等 grant：grant 回调置持有、唤醒占用等待（事件
/// 面释放信号），锁随即转由本标签持有至页消亡。
fn queue_for_grant(locks: &JsValue, pool: &str) {
    let pool_owned = pool.to_string();
    let cb = Closure::once(move |_lock: JsValue| {
        mark_held(&pool_owned, "grant");
        crate::diag::log(
            "SQLITE",
            &format!("tab lock granted pool={pool_owned} (holder released) src=tab-lock"),
        );
        wake("lock-grant");
        hold_promise()
    });
    // AbortController 撤队（只读打开/降级退出时 abort，
    // 排队请求以 AbortError 拒绝、不再 grant）。
    let abort = web_sys::window()
        .and_then(|w| js_sys::Reflect::get(&w, &JsValue::from_str("AbortController")).ok())
        .filter(|c| c.is_function())
        .and_then(|ctor| {
            js_sys::Reflect::construct(&ctor.unchecked_into::<js_sys::Function>(), &js_sys::Array::new()).ok()
        });
    let opts = js_sys::Object::new();
    if let Some(a) = &abort {
        if let Ok(signal) = js_sys::Reflect::get(a, &JsValue::from_str("signal")) {
            let _ = js_sys::Reflect::set(&opts, &JsValue::from_str("signal"), &signal);
        }
    }
    STATE.with(|s| {
        let mut st = s.borrow_mut();
        st.queued = true;
        st.abort = abort;
    });
    let request_fn: js_sys::Function =
        js_sys::Reflect::get(locks, &JsValue::from_str("request"))
            .expect("locks_api checked request")
            .unchecked_into();
    let args = js_sys::Array::new();
    args.push(&JsValue::from_str(&lock_name(pool)));
    args.push(&opts);
    args.push(cb.as_ref());
    match request_fn.apply(locks, &args) {
        Ok(p) => {
            // 拒绝（撤队 abort）只清排队标记并记 trace；
            // 回调由引擎持有至 grant/拒绝，forget 不提前 drop。
            let on_err: js_sys::Function =
                Closure::once_into_js(move |_e: JsValue| {
                    STATE.with(|s| {
                        let mut st = s.borrow_mut();
                        if !st.held {
                            st.queued = false;
                            st.abort = None;
                        }
                    });
                    crate::diag::trace("SQLITE", "tab lock queue request aborted");
                    JsValue::UNDEFINED
                })
                .unchecked_into();
            if let Ok(f) = js_sys::Reflect::get(&p, &JsValue::from_str("catch")) {
                if f.is_function() {
                    let _ = f.unchecked_into::<js_sys::Function>().call1(&p, &on_err);
                }
            }
            cb.forget();
        }
        Err(_) => {
            STATE.with(|s| {
                let mut st = s.borrow_mut();
                st.queued = false;
                st.abort = None;
            });
            crate::diag::log_warn("SQLITE", "tab lock queue request failed, polling fallback src=tab-lock");
        }
    }
}

/// claim 持有者仲裁（幂等：已持/已排队同池直接回现
/// 态）。占用等待与只读看守共用同一状态机。
pub async fn claim(pool: &str) -> Claim {
    install_listeners(pool);
    let (held, queued, same_pool) = STATE.with(|s| {
        let st = s.borrow();
        (
            st.held,
            st.queued,
            st.pool.as_deref() == Some(pool),
        )
    });
    if same_pool && held {
        return Claim::Held;
    }
    if same_pool && queued {
        return Claim::Queued;
    }
    STATE.with(|s| s.borrow_mut().pool = Some(pool.to_string()));
    let Some(locks) = locks_api() else {
        crate::diag::log(
            "SQLITE",
            "tab lock unavailable (no web locks), polling fallback src=tab-lock",
        );
        return Claim::Unavailable;
    };
    // ifAvailable 探位：回调 lock 非空 = 拿到并持有；
    // 空 = 持有者在位，转排队。回调以字符串落地 claim
    // 结局，持锁时回调返回 hold promise 锁住持有期。
    let pool_owned = pool.to_string();
    let mut slot = None;
    let decided = js_sys::Promise::new(&mut |resolve, _| {
        slot = Some(resolve);
    });
    let resolve = slot.expect("promise executor runs synchronously");
    let cb = Closure::once(move |lock: JsValue| {
        if lock.is_null() || lock.is_undefined() {
            let _ = resolve.call1(&JsValue::UNDEFINED, &JsValue::from_str("queued"));
            js_sys::Promise::resolve(&JsValue::UNDEFINED)
        } else {
            mark_held(&pool_owned, "if-available");
            let _ = resolve.call1(&JsValue::UNDEFINED, &JsValue::from_str("held"));
            hold_promise()
        }
    });
    let opts = js_sys::Object::new();
    let _ = js_sys::Reflect::set(
        &opts,
        &JsValue::from_str("ifAvailable"),
        &JsValue::TRUE,
    );
    let request_fn: js_sys::Function =
        js_sys::Reflect::get(&locks, &JsValue::from_str("request"))
            .expect("locks_api checked request")
            .unchecked_into();
    let args = js_sys::Array::new();
    args.push(&JsValue::from_str(&lock_name(pool)));
    args.push(&opts);
    args.push(cb.as_ref());
    if request_fn.apply(&locks, &args).is_err() {
        crate::diag::log_warn("SQLITE", "tab lock claim request failed, polling fallback src=tab-lock");
        return Claim::Unavailable;
    }
    cb.forget();
    let outcome = wasm_bindgen_futures::JsFuture::from(decided)
        .await
        .ok()
        .and_then(|v| v.as_string());
    match outcome.as_deref() {
        Some("held") => Claim::Held,
        Some("queued") => {
            crate::diag::log(
                "SQLITE",
                &format!("tab lock queued pool={pool} (holder alive) src=tab-lock"),
            );
            queue_for_grant(&locks, pool);
            Claim::Queued
        }
        _ => Claim::Unavailable,
    }
}

/// 撤队：退出占用等待且不成为持有者时调用（只读打开
/// 排队中）——排队请求 abort，后续标签的 grant 不被本
/// 标签挡住。已持锁时无操作（只读看守仍需持有口径）。
pub fn release_queue() {
    let abort = STATE.with(|s| {
        let mut st = s.borrow_mut();
        if st.held {
            return None;
        }
        st.queued = false;
        st.abort.take()
    });
    if let Some(a) = abort {
        if let Ok(f) = js_sys::Reflect::get(&a, &JsValue::from_str("abort")) {
            if f.is_function() {
                let _ = f.unchecked_into::<js_sys::Function>().call0(&a);
            }
        }
        crate::diag::log("SQLITE", "tab lock queue released (leaving occupied wait) src=tab-lock");
    }
}

/// 主动放锁：会话降级等确定不成为持有者的退出路径调
/// 用——持锁 promise resolve 后浏览器把锁转给排队者；
/// 排队中则撤队。接管成功/正常持有期永不调用（锁持有
/// 至页消亡）。
pub fn release_all() {
    release_queue();
    let resolve = STATE.with(|s| {
        let mut st = s.borrow_mut();
        st.held = false;
        st.hold_resolve.take()
    });
    if let Some(resolve) = resolve {
        let _ = resolve.call1(&JsValue::UNDEFINED, &JsValue::UNDEFINED);
        crate::diag::log("SQLITE", "tab lock released (not becoming holder) src=tab-lock");
    }
}

/// 本标签是否持 Web Lock（Diag/分流判读）。
pub fn is_held() -> bool {
    STATE.with(|s| s.borrow().held)
}

fn channel() -> Option<JsValue> {
    if let Some(ch) = CHANNEL.with(|c| c.borrow().clone()) {
        return Some(ch);
    }
    let window = web_sys::window()?;
    let ctor = js_sys::Reflect::get(&window, &JsValue::from_str("BroadcastChannel")).ok()?;
    if !ctor.is_function() {
        return None;
    }
    let ctor: js_sys::Function = ctor.unchecked_into();
    let ch = js_sys::Reflect::construct(
        &ctor,
        &js_sys::Array::of1(&JsValue::from_str(CHANNEL_NAME)),
    )
    .ok()?;
    let onmessage = Closure::<dyn FnMut(web_sys::MessageEvent)>::new(|e: web_sys::MessageEvent| {
        let Some(raw) = e.data().as_string() else {
            return;
        };
        let (pool, held) = STATE.with(|s| {
            let st = s.borrow();
            (st.pool.clone(), st.held)
        });
        if let Some(pool) = pool {
            if release_wakes(&raw, &pool, held) {
                wake("broadcast");
            }
        }
    });
    let _ = js_sys::Reflect::set(
        &ch,
        &JsValue::from_str("onmessage"),
        onmessage.as_ref().unchecked_ref(),
    );
    onmessage.forget();
    CHANNEL.with(|c| *c.borrow_mut() = Some(ch.clone()));
    Some(ch)
}

/// 安装唤醒监听（每页一次）：释放广播 + 页面重新可见/
/// 聚焦——用户切回占用标签即刻重试，不等节流睡眠醒来。
fn install_listeners(pool: &str) {
    let first = STATE.with(|s| {
        let mut st = s.borrow_mut();
        if st.pool.is_none() {
            st.pool = Some(pool.to_string());
        }
        if st.listeners_installed {
            false
        } else {
            st.listeners_installed = true;
            true
        }
    });
    if !first {
        return;
    }
    let _ = channel();
    let Some(window) = web_sys::window() else {
        return;
    };
    let on_visible = Closure::<dyn FnMut()>::new(|| {
        let visible = web_sys::window()
            .and_then(|w| w.document())
            .map(|d| !d.hidden())
            .unwrap_or(false);
        if visible {
            wake("visible");
        }
    });
    if let Some(doc) = window.document() {
        let _ = doc.add_event_listener_with_callback(
            "visibilitychange",
            on_visible.as_ref().unchecked_ref(),
        );
    }
    on_visible.forget();
    let on_focus = Closure::<dyn FnMut()>::new(|| wake("focus"));
    let _ = window
        .add_event_listener_with_callback("focus", on_focus.as_ref().unchecked_ref());
    on_focus.forget();
}

/// 持有者释放广播安装（接管/首持成功时一次）：pagehide
/// 广播 holder-released，占用标签即刻重试（Web Lock
/// grant 之外的第二事件面，覆盖混版/无锁引擎）。进
/// bfcache 亦触发 pagehide——广播只是唤醒提示，占用方
/// 重试以 SAH 结果为准，无害。
pub fn announce_release_on_pagehide(pool: &str) {
    let first = STATE.with(|s| {
        let mut st = s.borrow_mut();
        if st.pagehide_installed {
            false
        } else {
            st.pagehide_installed = true;
            true
        }
    });
    if !first {
        return;
    }
    let Some(window) = web_sys::window() else {
        return;
    };
    let pool_owned = pool.to_string();
    let on_hide = Closure::<dyn FnMut()>::new(move || {
        if let Some(ch) = channel() {
            if let Ok(f) = js_sys::Reflect::get(&ch, &JsValue::from_str("postMessage")) {
                if f.is_function() {
                    let _ = f
                        .unchecked_into::<js_sys::Function>()
                        .call1(&ch, &JsValue::from_str(&released_json(&pool_owned)));
                }
            }
        }
    });
    let _ = window
        .add_event_listener_with_callback("pagehide", on_hide.as_ref().unchecked_ref());
    on_hide.forget();
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn poll_interval_cadence() {
        // 兜底节拍与旧 tick 轮询同 cadence：前 8 轮 2s、
        // 其后 5s；边界两侧都锁（负对照：不得提前退避
        // 也不得永不退避）。
        assert_eq!(poll_interval_ms(0), 2_000);
        assert_eq!(poll_interval_ms(7), 2_000);
        assert_eq!(poll_interval_ms(8), 5_000);
        assert_eq!(poll_interval_ms(100), 5_000);
    }

    #[test]
    fn lock_name_scoped_by_pool() {
        assert_eq!(lock_name("default"), "moment-holder-default");
        assert_ne!(lock_name("fp-a"), lock_name("fp-b"));
    }

    #[test]
    fn release_broadcast_matching() {
        let raw = released_json("default");
        assert!(release_wakes(&raw, "default", false));
        // 负对照：异池不唤醒、持有者自身不唤醒、异物不唤醒。
        assert!(!release_wakes(&raw, "fp-other", false));
        assert!(!release_wakes(&raw, "default", true));
        assert!(!release_wakes("not json", "default", false));
        assert!(!release_wakes(
            r#"{"kind":"snapshot-request","pool":"default"}"#,
            "default",
            false
        ));
    }
}

//! 占用态 SQLite 真值快照通道（用户 2026-12-09 裁定：
//! 占用改读 SQLite）。纯 SQLite 默认后 IDB 镜像停更，
//! 占用标签旧时读旧 IDB 镜像呈现/
//! 导出，数字与内容陈旧——该只读镜像路径已退役删除。
//!
//! 机制：SAHPool 同步句柄被持有标签独占，占用标签拿不
//! 到句柄、也无 OPFS 池文件解析面（哈希名 + 头布局属
//! VFS 内部、且直读活文件有撕裂读风险）；唯一写者即持
//! 有标签本身，故占用标签经 BroadcastChannel 向持有标
//! 签请求快照，持有标签以其 Worker load_all 真值
//! （persist::truth_snapshot）应答。无撕裂、无内部布局
//! 耦合，应答时刻即 SQLite 落盘真值（持有标签未保存的
//! 编辑不在面内，横幅「最近保存的副本」口径不变）。
//!
//! 失败口径：持有标签无应答（旧版本标签未装本通道、
//! 页被冻结/丢弃、真值读取失败）一律超时/拒绝收口，
//! 调用方回占用等待或导出失败态，绝不回退旧 IDB 镜像
//! 冒充真值。池 id 随请求/应答携带并双向核对：异池
//! （异分区指纹）请求不应答、不串库；BroadcastChannel
//! 本身同源同分区投递，池核对是纵深守卫。
//!
//! 本模块只管传输与协议；供数资格（本标签是否持有者）
//! 与 Diag 决策行归 persist 单点判定（install_server 的
//! 回调返回 None = 本标签不供数、静默不应答——占用/只
//! 读/降级标签同在通道内，唯持有者应答）。

use std::cell::RefCell;
use std::collections::HashMap;
use std::future::Future;
use std::rc::Rc;

use wasm_bindgen::prelude::*;

/// 通道名：同源同分区各标签共用一条；消息以 kind 分流。
const CHANNEL_NAME: &str = "moment-occupied-snapshot-v1";
const KIND_REQUEST: &str = "snapshot-request";
const KIND_RESPONSE: &str = "snapshot-response";

/// 快照请求超时（毫秒）：持有标签 load_all 整库序列化
/// 量级随库规模，20s 与 Worker load_all RPC 超时同值；
/// 超时即无应答定案（调用方记 Diag 并回落占用等待）。
pub const REQUEST_TIMEOUT_MS: i32 = 20_000;

/// 协议消息（JSON 串投递，结构化克隆面只走字符串——
/// 与 Worker RPC 的 JSON 口径同形、免 JsValue 字段拼装）。
#[derive(serde::Serialize, serde::Deserialize)]
struct Message {
    kind: String,
    id: String,
    pool: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    memos_json: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    manifest_raw: Option<String>,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    error: Option<String>,
}

/// 请求消息构造（纯函数，单测守协议形）。
fn request_json(id: &str, pool: &str) -> String {
    serde_json::to_string(&Message {
        kind: KIND_REQUEST.to_string(),
        id: id.to_string(),
        pool: pool.to_string(),
        memos_json: None,
        manifest_raw: None,
        error: None,
    })
    .unwrap_or_default()
}

/// 应答消息构造（纯函数）：Some = 真值快照，None = 持
/// 有者真值读取失败（显式拒绝，请求方不必等满超时）。
fn response_json(id: &str, pool: &str, snapshot: Option<&(String, String)>) -> String {
    let msg = match snapshot {
        Some((memos_json, manifest_raw)) => Message {
            kind: KIND_RESPONSE.to_string(),
            id: id.to_string(),
            pool: pool.to_string(),
            memos_json: Some(memos_json.clone()),
            manifest_raw: Some(manifest_raw.clone()),
            error: None,
        },
        None => Message {
            kind: KIND_RESPONSE.to_string(),
            id: id.to_string(),
            pool: pool.to_string(),
            memos_json: None,
            manifest_raw: None,
            error: Some("holder truth unavailable".to_string()),
        },
    };
    serde_json::to_string(&msg).unwrap_or_default()
}

/// 消息解析（纯函数）：非本协议/坏形一律 None——通道
/// 内异物不触发任何决策。
fn parse_message(raw: &str) -> Option<Message> {
    let msg: Message = serde_json::from_str(raw).ok()?;
    if msg.kind != KIND_REQUEST && msg.kind != KIND_RESPONSE {
        return None;
    }
    if msg.id.is_empty() || msg.pool.is_empty() {
        return None;
    }
    Some(msg)
}

/// 应答对请求的匹配判据（纯函数）：kind/id/pool 三者
/// 全等才认——陈旧应答、异池应答、请求回声一律不认
/// （负对照面，单测守）。
fn response_matches(req_id: &str, req_pool: &str, msg: &Message) -> bool {
    msg.kind == KIND_RESPONSE && msg.id == req_id && msg.pool == req_pool
}

/// 供数回调三态出参：None 不应答、Some(None) 应答拒
/// 绝、Some(Some(快照)) 应答真值（见 install_server）。
type ServeFn = Rc<
    dyn Fn(
        String,
    ) -> std::pin::Pin<Box<dyn Future<Output = Option<Option<(String, String)>>>>>,
>;

thread_local! {
    /// 本页通道单例（JS BroadcastChannel 对象）：发送与
    /// 接收共用一对象——BroadcastChannel 不向发送对象自
    /// 身投递，本页请求不会被本页供数回调收到（纵深：
    /// 供数资格另由 persist 持有者标记把门）。
    static CHANNEL: RefCell<Option<JsValue>> = const { RefCell::new(None) };
    /// 供数回调（persist 安装一次）：入参请求池 id，出
    /// 参真值快照；None = 本标签非持有者/异池，不应答。
    static SERVER: RefCell<Option<ServeFn>> = const { RefCell::new(None) };
    /// 在途请求表：id → resolve（应答/超时谁先摘除谁
    /// 落地，与 Worker 桥在途表同守恒口径）。
    static PENDING: RefCell<HashMap<String, js_sys::Function>> =
        RefCell::new(HashMap::new());
}

/// 通道对象取用（惰性创建 + onmessage 单点分发）：
/// BroadcastChannel 不可用（极旧引擎）回 None，调用方
/// 按无应答收口。经 Reflect 直调（与 persist 的 Web
/// Locks 同口径，不为此点亮 web-sys 特性面）。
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
        let Some(msg) = parse_message(&raw) else {
            return;
        };
        match msg.kind.as_str() {
            KIND_REQUEST => serve_request(msg),
            KIND_RESPONSE => {
                let resolve = PENDING.with(|p| p.borrow_mut().remove(&msg.id));
                if let Some(resolve) = resolve {
                    let _ = resolve.call1(&JsValue::UNDEFINED, &JsValue::from_str(&raw));
                }
            }
            _ => {}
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

fn post(raw: &str) -> bool {
    let Some(ch) = channel() else {
        return false;
    };
    let Ok(f) = js_sys::Reflect::get(&ch, &JsValue::from_str("postMessage")) else {
        return false;
    };
    if !f.is_function() {
        return false;
    }
    let f: js_sys::Function = f.unchecked_into();
    f.call1(&ch, &JsValue::from_str(raw)).is_ok()
}

/// 供数侧分发：回调判定资格后异步取真值并应答；回调
/// 未安装或返回 None（非持有者/异池）静默——通道内多
/// 标签只有持有者出声，请求方超时判据不被噪声污染。
/// 持有者真值读取失败由回调以 Some(None) 显式拒绝：
/// 回调签名 Option<Option<..>> 外层 None = 不应答、
/// 内层 None = 应答拒绝，见 install_server。
fn serve_request(msg: Message) {
    let Some(server) = SERVER.with(|s| s.borrow().clone()) else {
        return;
    };
    wasm_bindgen_futures::spawn_local(async move {
        if let Some(snapshot) = server(msg.pool.clone()).await {
            post(&response_json(&msg.id, &msg.pool, snapshot.as_ref()));
        }
    });
}

/// 安装供数回调（persist 启动时一次）：回调入参为请求
/// 池 id，出参三态——None 不应答（非持有者/异池）、
/// Some(None) 应答拒绝（持有者真值不可达）、
/// Some(Some(快照)) 应答真值。重复安装以后者为准
/// （启动单点调用，实际只装一次）。
pub fn install_server<F, Fut>(serve: F)
where
    F: Fn(String) -> Fut + 'static,
    Fut: Future<Output = Option<Option<(String, String)>>> + 'static,
{
    let boxed: ServeFn = Rc::new(move |pool| Box::pin(serve(pool)));
    SERVER.with(|s| *s.borrow_mut() = Some(boxed));
    // 通道先行创建：持有标签须在占用标签发请求前已在
    // 通道内监听（load_state 起手安装，见 persist）。
    let _ = channel();
}

/// 向持有标签请求 SQLite 真值快照：pool = 本标签解析
/// 的池 id（与持有者同池才应答）。超时/通道不可用/
/// 持有者拒绝一律 None，调用方记 Diag 并回落——不回
/// 退旧镜像。请求 id 随机防陈旧应答串话。
pub async fn request(pool: &str) -> Option<(String, String)> {
    request_with_timeout(pool, REQUEST_TIMEOUT_MS).await
}

/// 带超时参数的快照请求：占用矛盾探活（claim 已持锁却
/// SAH 占用）用短超时判持有者是否真在位，不等满 20s。
pub async fn request_with_timeout(
    pool: &str,
    timeout_ms: i32,
) -> Option<(String, String)> {
    let id = format!(
        "{:.0}-{:08x}",
        js_sys::Date::now(),
        (js_sys::Math::random() * 4_294_967_296.0) as u32
    );
    let promise = js_sys::Promise::new(&mut |resolve, _reject| {
        PENDING.with(|p| {
            p.borrow_mut().insert(id.clone(), resolve);
        });
    });
    if !post(&request_json(&id, pool)) {
        PENDING.with(|p| {
            p.borrow_mut().remove(&id);
        });
        return None;
    }
    // 超时与应答竞速：超时先到摘除在途条目并以空串
    // 落地（解析必败 → None）；应答先到摘除条目，超
    // 时回调摘不到条目即无操作。
    let timeout_id = id.clone();
    let on_timeout = Closure::once_into_js(move || {
        let pending = PENDING.with(|p| p.borrow_mut().remove(&timeout_id));
        if let Some(resolve_pending) = pending {
            let _ =
                resolve_pending.call1(&JsValue::UNDEFINED, &JsValue::from_str(""));
        }
    });
    if let Some(w) = web_sys::window() {
        let _ = w.set_timeout_with_callback_and_timeout_and_arguments_0(
            on_timeout.unchecked_ref(),
            timeout_ms,
        );
    }
    let raw = wasm_bindgen_futures::JsFuture::from(promise)
        .await
        .ok()?
        .as_string()?;
    let msg = parse_message(&raw)?;
    if !response_matches(&id, pool, &msg) {
        return None;
    }
    match (msg.memos_json, msg.manifest_raw) {
        (Some(memos_json), Some(manifest_raw)) => Some((memos_json, manifest_raw)),
        _ => None,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn request_response_round_trip() {
        let req = parse_message(&request_json("r1", "default")).expect("request parses");
        assert_eq!(req.kind, KIND_REQUEST);
        assert_eq!(req.id, "r1");
        assert_eq!(req.pool, "default");
        let snap = ("{\"memos\":[]}".to_string(), "{}".to_string());
        let resp =
            parse_message(&response_json("r1", "default", Some(&snap))).expect("response parses");
        assert!(response_matches("r1", "default", &resp));
        assert_eq!(resp.memos_json.as_deref(), Some("{\"memos\":[]}"));
        assert_eq!(resp.manifest_raw.as_deref(), Some("{}"));
        assert!(resp.error.is_none());
    }

    #[test]
    fn refusal_response_carries_no_snapshot() {
        let resp = parse_message(&response_json("r1", "default", None)).expect("refusal parses");
        assert!(response_matches("r1", "default", &resp));
        assert!(resp.memos_json.is_none());
        assert!(resp.error.is_some());
    }

    #[test]
    fn mismatched_response_never_matches() {
        // 负对照：陈旧 id / 异池 / 请求回声三形态一律
        // 不认——占用呈现只认本轮同池持有者应答。
        let snap = ("{}".to_string(), "{}".to_string());
        let stale = parse_message(&response_json("old", "default", Some(&snap))).unwrap();
        assert!(!response_matches("r1", "default", &stale));
        let alien_pool = parse_message(&response_json("r1", "fp-other", Some(&snap))).unwrap();
        assert!(!response_matches("r1", "default", &alien_pool));
        let echo = parse_message(&request_json("r1", "default")).unwrap();
        assert!(!response_matches("r1", "default", &echo));
    }

    #[test]
    fn foreign_messages_rejected() {
        assert!(parse_message("not json").is_none());
        assert!(parse_message(r#"{"kind":"other","id":"r1","pool":"default"}"#).is_none());
        assert!(parse_message(r#"{"kind":"snapshot-request","id":"","pool":"default"}"#).is_none());
        assert!(parse_message(r#"{"kind":"snapshot-request","id":"r1","pool":""}"#).is_none());
    }
}

//! 国际化（仿 Telegram 语言包模型）：zh-CN 内嵌保底；其余
//! 语言包是部署在 ./lang/<code>.json 的独立 JSON，选中时才
//! 从网络下载、缓存进 localStorage、立即应用；选择持久化，
//! 重启恢复（先用缓存即时应用，再后台刷新）。界面文案一律
//! 走 t()/tf()，缺失键回退 zh-CN，再回退键名本身。

use std::collections::HashMap;
use std::sync::OnceLock;

use dioxus::prelude::*;
use wasm_bindgen::JsCast;
use wasm_bindgen_futures::JsFuture;

use crate::diag;

pub struct LangMeta {
    pub code: &'static str,
    pub native: &'static str,
    pub english: &'static str,
    /// 语言页代码徽章（2026-12-27 重设计，双端
    /// 同值 iOS LangCodeBadge）：小写两字母 +
    /// 国旗色类后缀，圆形无正方形框。
    pub badge: &'static str,
}

pub const LANGS: &[LangMeta] = &[
    LangMeta {
        code: "zh-CN",
        badge: "zh",
        native: "简体中文",
        english: "Chinese (Simplified)",
    },
    LangMeta {
        code: "zh-TW",
        badge: "tw",
        native: "繁體中文",
        english: "Chinese (Traditional)",
    },
    LangMeta {
        code: "en-US",
        badge: "us",
        native: "English",
        english: "English",
    },
    LangMeta {
        code: "ja-JP",
        badge: "jp",
        native: "日本語",
        english: "Japanese",
    },
    LangMeta {
        code: "ko-KR",
        badge: "kr",
        native: "한국어",
        english: "Korean",
    },
];

pub const DEFAULT_LANG: &str = "zh-CN";
const LS_LANG: &str = "moment_lang";
const LS_PACK_PREFIX: &str = "moment_pack_";

static CURRENT: GlobalSignal<String> = Signal::global(|| DEFAULT_LANG.to_string());
static PACK: GlobalSignal<HashMap<String, String>> = Signal::global(HashMap::new);

fn zh_map() -> &'static HashMap<String, String> {
    static ZH: OnceLock<HashMap<String, String>> = OnceLock::new();
    ZH.get_or_init(|| {
        // 装载 build.rs 的紧凑副本（剥排版空白、解析逐值等价）。
        serde_json::from_str(include_str!(concat!(env!("OUT_DIR"), "/zh-CN.json")))
            .unwrap_or_default()
    })
}

pub fn current() -> String {
    // 与 t() 同守：GlobalSignal 读须在 Dioxus runtime 内；
    // runtime 外（主机单测、无头导出等纯逻辑面）无已应用
    // 语言，直接回默认语——在场行为逐字不变（守卫缘由见
    // t() 注释；导出 doc_to_html 取 lang 属性时首次把
    // current() 放上单测路径，audit_export_web_sync
    // _20261203 缺口四收口）。
    if dioxus::dioxus_core::Runtime::try_current().is_some() {
        return CURRENT.read().clone();
    }
    DEFAULT_LANG.to_string()
}

pub fn t(key: &str) -> String {
    // PACK 是 GlobalSignal，读它须在 Dioxus runtime 内；
    // 编辑器工厂等纯逻辑面会在 runtime 外调用本函数
    // （主机单测、无头导出等），runtime 不在场即无已
    // 应用语言包，直接走内嵌 zh-CN 保底——与在场时
    // 「PACK → zh-CN → 键名」的回退链同序、在场行为
    // 逐字不变（fix_factory_seed_i18n_2 随第二批种子
    // 走键首次把 t() 放上单测路径而立此守；诊断覆盖批
    // 改写本函数时守卫丢失、导出单测路径再爆，
    // audit_export_web_sync_20261203 恢复）。
    if dioxus::dioxus_core::Runtime::try_current().is_some() {
        if let Some(v) = PACK.read().get(key) {
            return v.clone();
        }
    }
    if let Some(v) = zh_map().get(key) {
        return v.clone();
    }
    // 缺键回落记行（feat_web_diag_decision_coverage）：
    // 回落链末端把键名本身上屏，此前恒静默、缺键无账；
    // log_once 按键去重，稳态零新增行。
    diag::log_once(
        &format!("i18n-missing-{key}"),
        "LANG",
        &format!("missing key {key}, falling back to key name src=i18n"),
    );
    key.to_string()
}

/// 带 {name} 占位符的文案。
pub fn tf(key: &str, pairs: &[(&str, &str)]) -> String {
    let mut s = t(key);
    for (k, v) in pairs {
        s = s.replace(&format!("{{{k}}}"), v);
    }
    s
}

fn storage() -> Option<web_sys::Storage> {
    web_sys::window()
        .and_then(|w| w.local_storage().ok())
        .flatten()
}

pub fn is_downloaded(code: &str) -> bool {
    if code == DEFAULT_LANG {
        return true;
    }
    storage()
        .and_then(|s| s.get_item(&format!("{LS_PACK_PREFIX}{code}")).ok())
        .flatten()
        .is_some()
}

fn set_pack(code: &str, map: HashMap<String, String>) {
    *PACK.write() = map;
    *CURRENT.write() = code.to_string();
}

async fn fetch_pack(code: &str) -> Result<HashMap<String, String>, String> {
    let url = format!("./lang/{code}.json");
    let window = web_sys::window().ok_or("no window")?;
    let resp = JsFuture::from(window.fetch_with_str(&url))
        .await
        .map_err(|e| format!("{e:?}"))?;
    let resp: web_sys::Response = resp.dyn_into().map_err(|_| "bad response".to_string())?;
    if !resp.ok() {
        return Err(format!("http {}", resp.status()));
    }
    let text = JsFuture::from(resp.text().map_err(|e| format!("{e:?}"))?)
        .await
        .map_err(|e| format!("{e:?}"))?;
    let text = text.as_string().ok_or("pack not text")?;
    if let Some(s) = storage() {
        let _ = s.set_item(&format!("{LS_PACK_PREFIX}{code}"), &text);
    }
    serde_json::from_str(&text).map_err(|e| format!("parse: {e}"))
}

/// 启动恢复：读已存选择；非默认语言先用缓存包立即应用，
/// 再后台从网络刷新。
pub async fn init_lang() {
    let saved = storage()
        .and_then(|s| s.get_item(LS_LANG).ok())
        .flatten()
        .unwrap_or_else(|| DEFAULT_LANG.to_string());
    if saved == DEFAULT_LANG {
        set_pack(DEFAULT_LANG, zh_map().clone());
        diag::log("LANG", "init zh-CN (builtin)");
        return;
    }
    if let Some(cached) = storage()
        .and_then(|s| s.get_item(&format!("{LS_PACK_PREFIX}{saved}")).ok())
        .flatten()
    {
        match serde_json::from_str::<HashMap<String, String>>(&cached) {
            Ok(map) => {
                set_pack(&saved, map);
                diag::log("LANG", &format!("init {saved} from cache"));
            }
            Err(e) => {
                // 缓存包解析失败记行（feat_web_diag_decision_coverage）：
                // 此前静默跳过、与「无缓存」不可分。
                diag::log("LANG", &format!("init {saved} cache pack parse failed: {e} src=i18n"));
            }
        }
    }
    match fetch_pack(&saved).await {
        Ok(map) => {
            set_pack(&saved, map);
            diag::log("LANG", &format!("init {saved} refreshed from network"));
        }
        Err(e) => diag::log("LANG", &format!("init {saved} refresh failed: {e} src=i18n")),
    }
}

/// 用户点选语言：下载（或用内嵌）并应用，持久化选择。
pub async fn apply_lang(code: &str) -> Result<(), String> {
    if code == DEFAULT_LANG {
        set_pack(code, zh_map().clone());
        if let Some(s) = storage() {
            let _ = s.set_item(LS_LANG, code);
        }
        diag::log("LANG", "applied zh-CN (builtin)");
        return Ok(());
    }
    let map = match fetch_pack(code).await {
        Ok(m) => m,
        Err(e) => {
            // 点选路下载失败记行（feat_web_diag_decision_coverage）：
            // 此前只有 init 路有失败行、点选路静默上抛。
            diag::log("LANG", &format!("apply {code} failed: {e} src=i18n"));
            return Err(e);
        }
    };
    set_pack(code, map);
    if let Some(s) = storage() {
        let _ = s.set_item(LS_LANG, code);
    }
    diag::log("LANG", &format!("applied {code} (downloaded)"));
    Ok(())
}

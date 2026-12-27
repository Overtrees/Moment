//! 天气子系统（审计 WL-W-3 补回，原版 src/services/weather.js
//! 移植）：新建卡天气行的数据层——缓存（localStorage
//! `weather_cache` v7、30 分钟 TTL，与原版同键）→
//! GPS 定位（5s 超时）→ ipapi.co HTTPS 兜底定位 → 和风天气
//! now + 城市反查。城市标签在渲染侧经英转中专名表
//! 转换，与原版「缓存存原文、渲染转中文」的分工一致。
//!
//! 状况/城市本地化（2026-11-30 G-5，与原生同裁）：彩云
//! skycon 不再译成中文常量，改映射 weather.cond.* 状况键，
//! 呈现侧经语言包按当前语言解析——数据层存键不存文；
//! 和风链经 lang 参数按当前语言取数（状况文案与城市名
//! 同源本地化）；英转中专名表只对中文语言生效，非中文
//! 保留数据源原名。缓存 v7 载荷记 lang，语言不符即弃
//! （v6 的中文文本缓存随版本失效）。
//!
//! 纯逻辑单源（A6 天气下沉）：skycon 键表 / 英转中表 /
//! 和风 lang 映射 / 城市名合成 / 彩云·和风·ipapi 载荷
//! 解析全在 core weather 模块，本文件只留缓存 / 定位 /
//! 网络 / key 注入 / 呈现接线；分叉裁定见 core 模块头。
//!
//! 彩云兜底（2026-11-25 恢复）：旧单体 Moments.html 的
//! fetchWeather 在和风链失败后还有一段彩云天气兜底
//! （06585de 引入），原版拆分模块化时佚失、现行原版与
//! 本移植一度同为和风单源。本次按单体原文行为等价恢复：
//! 和风链失败（请求失败 / code 非 200 / now 缺失）才走
//! 彩云 v2.6 JSONP 端点，字段映射与 skycon 表逐值照
//! 单体原文；彩云亦失败才熄火。Diag 成功行记来源
//! provider=qweather / caiyun-fallback，双失败记
//! provider=fail。
//!
//! 数据源现状（2026-11-24 核）：和风 API key 在原版仓库
//! `src/app-config.js` 中为空串（部署时注入、仓库不落凭据），
//! 本移植同样从 `window.__APP_CONFIG__.QWEATHER_API_KEY`
//! （或 MynoteConstants 同名字段）读注入值——未注入时与原版
//! 仓库构建行为逐字一致：定位照走、天气请求不发、天气行
//! 不渲染。彩云 key 在单体中原为硬编码，本恢复按和风同规
//! 改走 `window.__APP_CONFIG__.CAIYUN_API_KEY` 部署注入、
//! 仓库不落值。Diag 记结果行（命中/失败原因），不只记意图。

use dioxus::prelude::*;

use crate::diag;

#[derive(Clone, Debug, PartialEq)]
pub struct WeatherData {
    pub temp: i32,
    pub city: String,
    /// 提供方原文状况（和风链：经 lang 参数按当前
    /// 语言取数本地化；彩云链命中映射表时为空串、
    /// 未命中时为 skycon 原文透传）。
    pub condition: String,
    /// 彩云 skycon 映射的状况键（weather.cond.* 族，
    /// G-5）：在位时呈现层经语言包按当前语言解析。
    pub cond_key: Option<String>,
}

impl WeatherData {
    /// 呈现用状况文本（呈现层本地化单点）：键在位
    /// 走语言包、否则提供方原文（原生 displayText
    /// 同口径）。
    pub fn display_condition(&self) -> String {
        match &self.cond_key {
            Some(k) => crate::i18n::t(k),
            None => self.condition.clone(),
        }
    }

    /// 呈现用城市名（G-5）：英转中专名表（core
    /// weather::city_to_cn 单源，A6 下沉）只对中
    /// 文语言生效，非中文保留数据源原名（不机翻
    /// 地名；原生同口径）。
    pub fn display_city(&self) -> String {
        if crate::i18n::current().starts_with("zh") {
            moment_core::weather::city_to_cn(&self.city).to_string()
        } else {
            self.city.clone()
        }
    }
}

const CACHE_KEY: &str = "weather_cache";
const CACHE_VERSION: i64 = 7;
const CACHE_TTL_MS: f64 = 1_800_000.0;

fn storage() -> Option<web_sys::Storage> {
    web_sys::window()
        .and_then(|w| w.local_storage().ok())
        .flatten()
}

/// 缓存读（原版 WeatherCache.get：版本不符或超 30 分钟即弃；
/// v7 起加语言守卫——载荷 lang 与当前语言不符即弃，语言
/// 切换不串文，原生 readCache 同口径）。
pub fn cached() -> Option<WeatherData> {
    let raw = storage()?.get_item(CACHE_KEY).ok()??;
    // 缓存弃置记行（feat_web_diag_decision_coverage）：此前
    // 版本/lang/TTL/解析四因同为静默 None、不可区分；
    // 无缓存（raw 缺失）是常态、不记。
    let d: serde_json::Value = match serde_json::from_str(&raw) {
        Ok(v) => v,
        Err(_) => {
            diag::log("WEATHER", "cache discard reason=parse src=weather");
            return None;
        }
    };
    if d.get("v").and_then(|v| v.as_i64()) != Some(CACHE_VERSION) {
        diag::log("WEATHER", "cache discard reason=version src=weather");
        return None;
    }
    if d.get("lang").and_then(|v| v.as_str()) != Some(crate::i18n::current().as_str()) {
        diag::log("WEATHER", "cache discard reason=lang src=weather");
        return None;
    }
    let Some(ts) = d.get("ts").and_then(|v| v.as_f64()) else {
        diag::log("WEATHER", "cache discard reason=field src=weather");
        return None;
    };
    if js_sys::Date::now() - ts > CACHE_TTL_MS {
        diag::log("WEATHER", "cache discard reason=ttl src=weather");
        return None;
    }
    if d.get("temp").and_then(|v| v.as_i64()).is_none() {
        diag::log("WEATHER", "cache discard reason=field src=weather");
        return None;
    }
    Some(WeatherData {
        temp: d.get("temp").and_then(|v| v.as_i64())? as i32,
        city: d
            .get("city")
            .and_then(|v| v.as_str())
            .unwrap_or("")
            .to_string(),
        condition: d
            .get("condition")
            .and_then(|v| v.as_str())
            .unwrap_or("")
            .to_string(),
        cond_key: d
            .get("condKey")
            .and_then(|v| v.as_str())
            .map(|s| s.to_string()),
    })
}

fn cache_set(w: &WeatherData, lat: f64, lng: f64) {
    if let Some(s) = storage() {
        let v = serde_json::json!({
            "temp": w.temp, "city": w.city, "condition": w.condition,
            "condKey": w.cond_key, "lang": crate::i18n::current(),
            "lat": lat, "lng": lng, "ts": js_sys::Date::now(), "v": CACHE_VERSION,
        });
        let _ = s.set_item(CACHE_KEY, &v.to_string());
    }
}

/// 部署注入 key（与原版 app-config.js 同口径）：
/// window.__APP_CONFIG__.<field>，次选
/// window.MynoteConstants.<field>；皆无 → 空串。
fn injected_key(field: &str) -> String {
    let js = format!(
        "(()=>{{try{{var a=window.__APP_CONFIG__||{{}};var b=window.MynoteConstants||{{}};\
         return a.{field}||b.{field}||''}}catch(e){{return ''}}}})()"
    );
    js_sys::eval(&js)
        .ok()
        .and_then(|v| v.as_string())
        .unwrap_or_default()
}

/// 天气来源在位（设置通用组天气行）：任一部署注入
/// key 在位即内置来源，只回布尔、key 值不出本模块。
pub fn source_injected() -> bool {
    !qweather_key().is_empty() || !caiyun_key().is_empty()
}

/// 和风 key（部署注入点）。
fn qweather_key() -> String {
    injected_key("QWEATHER_API_KEY")
}

/// 彩云 key（部署注入点，与和风同规；单体原文为硬编码，
/// 恢复时改走注入、仓库不落值）。
fn caiyun_key() -> String {
    injected_key("CAIYUN_API_KEY")
}

/// eval + dioxus.send 回送一发 JSON（本仓既有桥模式）：
/// JS 侧负责带超时的异步动作，结果以 JSON 值回 Rust。
async fn eval_json(js: &str) -> Option<serde_json::Value> {
    let mut eval = document::eval(js);
    eval.recv::<serde_json::Value>().await.ok()
}

/// GPS 定位（原版口径：getCurrentPosition + 5s 竞速超时，
/// enableHighAccuracy=false）；拒绝/超时/无 API → None。
async fn geolocate() -> Option<(f64, f64)> {
    let v = eval_json(
        "(function(){ \
           if (!navigator.geolocation) { dioxus.send(null); return; } \
           var done = false; \
           var send = function(x){ if (!done) { done = true; dioxus.send(x); } }; \
           var t = setTimeout(function(){ send(null); }, 5000); \
           navigator.geolocation.getCurrentPosition( \
             function(p){ clearTimeout(t); send([p.coords.latitude, p.coords.longitude]); }, \
             function(){ clearTimeout(t); send(null); }, \
             { timeout: 5000, enableHighAccuracy: false }); \
         })()",
    )
    .await?;
    let arr = v.as_array()?;
    let lat = arr.first()?.as_f64()?;
    let lng = arr.get(1)?.as_f64()?;
    Some((lat, lng))
}

/// 带 4s 超时的 JSON GET（原版 AbortSignal.timeout(4000)）。
async fn fetch_json(url: &str) -> Option<serde_json::Value> {
    let js = format!(
        "fetch({url:?}, {{signal: AbortSignal.timeout(4000)}}) \
         .then(function(r){{ return r.ok ? r.json() : null; }}) \
         .then(function(d){{ dioxus.send(d); }}) \
         .catch(function(){{ dioxus.send(null); }})"
    );
    eval_json(&js).await.filter(|v| !v.is_null())
}

/// 带 4s 超时的文本 GET（彩云 JSONP 端点用：原版 fetch
/// 后取 text 再剥回调包裹，AbortSignal.timeout(4000)
/// 同口径）。
async fn fetch_text(url: &str) -> Option<String> {
    let js = format!(
        "fetch({url:?}, {{signal: AbortSignal.timeout(4000)}}) \
         .then(function(r){{ return r.ok ? r.text() : null; }}) \
         .then(function(d){{ dioxus.send(d); }}) \
         .catch(function(){{ dioxus.send(null); }})"
    );
    eval_json(&js)
        .await
        .and_then(|v| v.as_str().map(|s| s.to_string()))
}

/// 并发守卫：列表反复进出不重复发整条链（原版以
/// weatherRefreshRef 计时器去重，此处以在飞标记等价）。
static IN_FLIGHT: std::sync::atomic::AtomicBool = std::sync::atomic::AtomicBool::new(false);

/// 拉取天气（原版 fetchWeather 全链）：缓存新鲜直接回；
/// 定位（GPS → IP 兜底）→ 和风 now → 城市反查（失败回落
/// IP 城市原文）。任一环失败回 None 且 Diag 记原因。
pub async fn fetch_weather() -> Option<WeatherData> {
    if let Some(w) = cached() {
        diag::trace(
            "WEATHER",
            &format!(
                "cache hit {}° {} {}",
                w.temp,
                w.city,
                w.display_condition()
            ),
        );
        return Some(w);
    }
    if IN_FLIGHT.swap(true, std::sync::atomic::Ordering::SeqCst) {
        // 并发弃置记行（feat_web_diag_decision_coverage）：
        // 此前静默回 None，天气不出时分不出「在飞被弃」与「链失败」。
        diag::log("WEATHER", "fetch skipped: already in flight src=weather");
        return None;
    }
    let out = fetch_weather_inner().await;
    IN_FLIGHT.store(false, std::sync::atomic::Ordering::SeqCst);
    out
}

async fn fetch_weather_inner() -> Option<WeatherData> {
    let mut ip_city = String::new();
    let coords = match geolocate().await {
        Some(c) => Some(c),
        None => {
            // HTTPS IP 兜底（原版：ip-api.com 仅 HTTP 已弃，
            // 用 ipapi.co）。
            let ip = fetch_json("https://ipapi.co/json/").await;
            match ip {
                Some(d) => {
                    // 载荷解析单源在 core weather::
                    // parse_ipapi（A6 下沉）；城市原文
                    // 合成、英转中在呈现点 display_city。
                    let parsed = moment_core::weather::parse_ipapi(&d);
                    ip_city = parsed.city;
                    parsed.coords
                }
                None => None,
            }
        }
    };
    let Some((lat, lng)) = coords else {
        diag::log("WEATHER", "locate failed (gps + ip) src=weather");
        return None;
    };
    let key = qweather_key();
    if key.is_empty() {
        // 与原版仓库构建同行为：无注入 key 不发请求
        // （原版此门在彩云兜底之前——无和风 key 时彩云
        // 亦不走，单体原文同序）。
        diag::log_warn("WEATHER", "no api key injected, skip qweather src=weather");
        return None;
    }
    if let Some(w) = fetch_qweather(lat, lng, &key, &ip_city).await {
        return Some(w);
    }
    // 和风链失败 → 彩云兜底（单体原文失败点同位）。
    let out = fetch_caiyun(lat, lng, &ip_city).await;
    if out.is_none() {
        diag::log("WEATHER", "provider=fail (qweather + caiyun)");
    }
    out
}

/// 和风主链：now → 载荷解析（core weather::
/// parse_qweather_now 单源，A6 下沉；失败按因记
/// 行、文案与下沉前逐字同）→ 城市反查（core
/// parse_qweather_geo，失败回落 IP 城市原文）→
/// 写缓存。任一环失败回 None，由调用方接彩云兜底。
async fn fetch_qweather(
    lat: f64,
    lng: f64,
    key: &str,
    ip_city: &str,
) -> Option<WeatherData> {
    use moment_core::weather::QweatherNowParse;
    let lang = moment_core::weather::qweather_lang(&crate::i18n::current());
    let now_url = format!(
        "https://jq3dna235e.re.qweatherapi.com/v7/weather/now?location={lng},{lat}&key={key}&lang={lang}"
    );
    let Some(qw) = fetch_json(&now_url).await else {
        diag::log("WEATHER", "qweather now failed src=weather");
        return None;
    };
    let (temp, condition) = match moment_core::weather::parse_qweather_now(&qw) {
        QweatherNowParse::Ok { temp, condition } => (temp, condition),
        QweatherNowParse::MissingNow => {
            // now 缺失静默转彩云此前无行（feat_web_diag_decision_coverage）。
            diag::log("WEATHER", "qweather now missing, falling back to caiyun src=weather");
            return None;
        }
        QweatherNowParse::BadTemp => {
            diag::log("WEATHER", "qweather temp unparsable, falling back to caiyun src=weather");
            return None;
        }
        // Rejected（401/403）/ BadCode / BadText：
        // Web 无自填 key 拒绝账，统一记 now failed
        // （BadText 为 A6 分叉裁定新失败面：text 缺
        // 失旧以空串继续、现转彩云，见 core 注账）。
        _ => {
            diag::log("WEATHER", "qweather now failed src=weather");
            return None;
        }
    };
    let mut city = String::new();
    let geo_url = format!(
        "https://jq3dna235e.re.qweatherapi.com/geo/v2/city/lookup?location={lng},{lat}&key={key}&lang={lang}"
    );
    if let Some(geo) = fetch_json(&geo_url).await {
        let (parsed, _code) = moment_core::weather::parse_qweather_geo(
            &geo,
            &crate::i18n::current(),
        );
        if let Some(c) = parsed {
            city = c;
        }
    }
    if city.is_empty() {
        // 反查失败回落记行（feat_web_diag_decision_coverage）。
        diag::log("WEATHER", "city lookup failed, falling back to ip city src=weather");
        city = ip_city.to_string();
    }
    let w = WeatherData {
        temp,
        city,
        condition,
        cond_key: None,
    };
    cache_set(&w, lat, lng);
    diag::trace(
        "WEATHER",
        &format!(
            "fetched provider=qweather {}° {} {}",
            w.temp, w.city, w.condition
        ),
    );
    Some(w)
}

/// 彩云兜底（单体 Moments.html fetchWeather 尾段行为
/// 等价恢复）：同坐标调 v2.6 JSONP 端点（lng,lat 序、
/// 4s 超时），城市名只取 IP 定位侧（单体原文无反查），
/// 成功同样写缓存；失败回 None（Diag 记原因）。
async fn fetch_caiyun(lat: f64, lng: f64, ip_city: &str) -> Option<WeatherData> {
    let key = caiyun_key();
    if key.is_empty() {
        diag::log("WEATHER", "caiyun fallback skipped (no key) src=weather");
        return None;
    }
    let url = format!(
        "https://api.caiyunapp.com/v2.6/{key}/{lng},{lat}/weather.jsonp?callback=MYCALLBACK"
    );
    // 载荷解析单源在 core weather::parse_caiyun
    // （A6 下沉）；Web 无自填 key 拒绝账，Rejected
    // 与 Invalid 同路记 fallback failed。
    let parsed = match fetch_text(&url).await {
        Some(raw) => moment_core::weather::parse_caiyun(&raw),
        None => moment_core::weather::CaiyunParse::Invalid,
    };
    let moment_core::weather::CaiyunParse::Ok {
        temp,
        cond_key,
        condition,
    } = parsed
    else {
        diag::log("WEATHER", "caiyun fallback failed src=weather");
        return None;
    };
    let w = WeatherData {
        temp,
        city: ip_city.to_string(),
        condition,
        cond_key,
    };
    cache_set(&w, lat, lng);
    diag::trace(
        "WEATHER",
        &format!(
            "fetched provider=caiyun-fallback {}° {} {}",
            w.temp,
            w.city,
            w.display_condition()
        ),
    );
    Some(w)
}

/// 延时（列表挂载后 1500ms 再拉天气的原版节拍，与 Toast
/// 同一 eval 计时模式）。
pub async fn sleep_ms(ms: u32) {
    let mut eval = document::eval(&format!("setTimeout(() => dioxus.send(null), {ms});"));
    let _ = eval.recv::<serde_json::Value>().await;
}

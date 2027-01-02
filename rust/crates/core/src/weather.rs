//! 天气纯逻辑单源（A6 天气下沉）：skycon→状况键表、
//! 城市英转中表、和风 lang 映射、城市名合成，及彩云
//! JSONP / 和风 now / 和风 geo / ipapi 四路载荷的纯
//! 解析。原 Web weather.rs 与 iOS MomentWeather.swift
//! 双份归一至此；Web 直消费、iOS 经 FFI 消费。网络 /
//! 定位 / key 注入 / 缓存存储 / 呈现本地化留平台
//! （key 绝不入本层）。双端天气行无图标映射（温度 +
//! 城市 + 状况文本），无图标表可下沉。
//!
//! 分叉裁定（注账，core 单测各带裁定例与负对照）：
//! - 彩云剥包裹前先 trim（Web 口径）；iOS 旧实现不
//!   trim，首尾空白载荷旧 iOS 解析失败、现成功。
//! - 和风 now 的 text 缺失 / 非串判 BadText 转兜底
//!   （iOS 口径）；Web 旧实现以空串继续成功。空串
//!   text 本身双端旧皆通过，现同。
//! - 和风 temp 数值须整数形（Web as_i64 口径）；iOS
//!   旧 NSNumber 桥接对浮点 temp 截断取整，现浮点
//!   判 BadTemp。字符串 temp 双端旧皆严格整数解析
//!   （带空格即失败），现同。
//! - ipapi 城市合成只出原文（city + region 空格连），
//!   英转中应用点留平台（Web 呈现点 / iOS 生产点，
//!   缓存 lang 守卫下等价），本层只供 city_to_cn 表。
//! - compose_city 英文空格连接判据以 app_lang 入参
//!   承接（双端旧皆读当前应用语言 == en-US）。

/// 彩云 skycon → 状况键映射（G-5，映射表单点）：
/// 22 码 → 20 键；未命中回 None、调用方回落 skycon
/// 原文（旧 `condMap[x] || x` 透传口径）。
pub fn caiyun_condition_key(skycon: &str) -> Option<&'static str> {
    let key = match skycon {
        "CLEAR_DAY" | "CLEAR_NIGHT" => "weather.cond.clear",
        "PARTLY_CLOUDY_DAY" | "PARTLY_CLOUDY_NIGHT" => "weather.cond.partly_cloudy",
        "CLOUDY" => "weather.cond.cloudy",
        "LIGHT_RAIN" => "weather.cond.light_rain",
        "MODERATE_RAIN" => "weather.cond.moderate_rain",
        "HEAVY_RAIN" => "weather.cond.heavy_rain",
        "STORM_RAIN" => "weather.cond.storm_rain",
        "THUNDER_SHOWER" => "weather.cond.thunder_shower",
        "SLEET" => "weather.cond.sleet",
        "LIGHT_SNOW" => "weather.cond.light_snow",
        "MODERATE_SNOW" => "weather.cond.moderate_snow",
        "HEAVY_SNOW" => "weather.cond.heavy_snow",
        "STORM_SNOW" => "weather.cond.storm_snow",
        "HAIL" => "weather.cond.hail",
        "LIGHT_HAZE" => "weather.cond.light_haze",
        "MODERATE_HAZE" => "weather.cond.moderate_haze",
        "HEAVY_HAZE" => "weather.cond.heavy_haze",
        "FOG" => "weather.cond.fog",
        "DUST" => "weather.cond.dust",
        "WIND" => "weather.cond.wind",
        _ => return None,
    };
    Some(key)
}

/// 城市英转中（原版 CN_CITY 表逐值，60 条）：整串
/// 精确命中回中文、未命中回原文。G-5 后只对中文语
/// 言生效，语言门在调用方。
pub fn city_to_cn(name: &str) -> &str {
    match name {
        "Beijing" => "北京",
        "Shanghai" => "上海",
        "Guangzhou" => "广州",
        "Shenzhen" => "深圳",
        "Hangzhou" => "杭州",
        "Nanjing" => "南京",
        "Chengdu" => "成都",
        "Wuhan" => "武汉",
        "Tianjin" => "天津",
        "Chongqing" => "重庆",
        "Shenyang" => "沈阳",
        "Changchun" => "长春",
        "Harbin" => "哈尔滨",
        "Dalian" => "大连",
        "Qingdao" => "青岛",
        "Jinan" => "济南",
        "Zhengzhou" => "郑州",
        "Changsha" => "长沙",
        "Nanchang" => "南昌",
        "Hefei" => "合肥",
        "Fuzhou" => "福州",
        "Xiamen" => "厦门",
        "Kunming" => "昆明",
        "Guiyang" => "贵阳",
        "Lanzhou" => "兰州",
        "Xi'an" => "西安",
        "Xining" => "西宁",
        "Yinchuan" => "银川",
        "Nanning" => "南宁",
        "Haikou" => "海口",
        "Zhuhai" => "珠海",
        "Foshan" => "佛山",
        "Dongguan" => "东莞",
        "Suzhou" => "苏州",
        "Wuxi" => "无锡",
        "Ningbo" => "宁波",
        "Wenzhou" => "温州",
        "Changzhou" => "常州",
        "Zhongshan" => "中山",
        "Huizhou" => "惠州",
        "Shantou" => "汕头",
        "Zhanjiang" => "湛江",
        "Taizhou" => "台州",
        "Jiaxing" => "嘉兴",
        "Shaoxing" => "绍兴",
        "Yangzhou" => "扬州",
        "Zhenjiang" => "镇江",
        "Nantong" => "南通",
        "Xuzhou" => "徐州",
        "Luoyang" => "洛阳",
        "Guilin" => "桂林",
        "Lhasa" => "拉萨",
        "Urumqi" => "乌鲁木齐",
        "Hohhot" => "呼和浩特",
        "Macau" => "澳门",
        "Hong Kong" => "香港",
        "Taipei" => "台北",
        "Kaohsiung" => "高雄",
        "Taichung" => "台中",
        "Tainan" => "台南",
        _ => name,
    }
}

/// 和风 lang 参数（官方语言代码表）：应用语言 →
/// 提供方取数语言，now 与 geo 两请求同喂。未知 /
/// zh-CN 回 zh。
pub fn qweather_lang(app_lang: &str) -> &'static str {
    match app_lang {
        "zh-TW" => "zh-hant",
        "en-US" => "en",
        "ja-JP" => "ja",
        "ko-KR" => "ko",
        _ => "zh",
    }
}

/// 提供方城市名合成（adm2 + name）：同名去重；英
/// 文以空格连接、CJK 直连。任一为空回另一。
pub fn compose_city(adm2: &str, name: &str, app_lang: &str) -> String {
    if name.is_empty() {
        return adm2.to_string();
    }
    if adm2.is_empty() || adm2 == name {
        return name.to_string();
    }
    if app_lang == "en-US" {
        format!("{adm2} {name}")
    } else {
        format!("{adm2}{name}")
    }
}

/// 逐时预报一条（C 档小组件高低温/逐时）：
/// hour 为提供方原文时刻串（和风 fxTime / 彩云
/// datetime，平台侧定格时标），temp 摄氏整数，
/// cond_key/condition 同 Now 状况口径（键命中存
/// 键、未命中透传原文）。
#[derive(Clone, Debug, PartialEq)]
pub struct ForecastHour {
    pub hour: String,
    pub temp: i32,
    pub cond_key: Option<String>,
    pub condition: String,
}

/// 高低温+逐时预报（任一缺席回 None/空，消费方
/// 不因预报缺席拖垮现行温度链）。
#[derive(Clone, Debug, Default, PartialEq)]
pub struct Forecast {
    pub high: Option<i32>,
    pub low: Option<i32>,
    pub hourly: Vec<ForecastHour>,
}

/// 彩云载荷解析结果：Rejected = 有响应而 status 非
/// ok（服务端拒，含 key 无效；iOS 据此记自填 key
/// 拒绝账 C-4）；Invalid = 不可解析 / 字段不合（网
/// 络与网关噪声，不入拒绝账）。
#[derive(Clone, Debug, PartialEq)]
pub enum CaiyunParse {
    Ok {
        temp: i32,
        cond_key: Option<String>,
        /// 命中映射表时为空串、未命中时为 skycon
        /// 原文透传。
        condition: String,
        /// 同载荷 daily/hourly 预报（C 档）：缺席
        /// 回空 Forecast，不判失败。
        forecast: Forecast,
    },
    Rejected,
    Invalid,
}

/// 彩云 JSONP 载荷解析（单体原文口径）：剥
/// `MYCALLBACK(…)` 包裹 → status=="ok" →
/// result.realtime.temperature 以 JS Math.round 语
/// 义取整、skycon 映射状况键。
pub fn parse_caiyun(raw: &str) -> CaiyunParse {
    let body = raw.trim();
    let body = body.strip_prefix("MYCALLBACK(").unwrap_or(body);
    let body = body.strip_suffix(')').unwrap_or(body);
    let j: serde_json::Value = match serde_json::from_str(body) {
        Ok(v) => v,
        Err(_) => return CaiyunParse::Invalid,
    };
    if j.get("status").and_then(|v| v.as_str()) != Some("ok") {
        // 有响应且可解析而 status 非 ok = 服务端拒；
        // status 缺失同归此路（iOS 旧口径：status 非
        // ok 即记拒绝）。
        return CaiyunParse::Rejected;
    }
    let Some(rt) = j.get("result").and_then(|r| r.get("realtime"))
    else {
        return CaiyunParse::Invalid;
    };
    let Some(t) = rt.get("temperature").and_then(|v| v.as_f64())
    else {
        return CaiyunParse::Invalid;
    };
    // JS Math.round = floor(x + 0.5)（与 f64::round 的
    // 半值远离零不同，负温 .5 时以此为准）。
    let temp = (t + 0.5).floor() as i32;
    let skycon = rt.get("skycon").and_then(|v| v.as_str()).unwrap_or("");
    let key = caiyun_condition_key(skycon);
    let condition = if key.is_some() {
        String::new()
    } else {
        skycon.to_string()
    };
    CaiyunParse::Ok {
        temp,
        cond_key: key.map(|k| k.to_string()),
        condition,
        forecast: parse_caiyun_forecast(&j),
    }
}

/// 彩云同载荷预报：result.daily.temperature[0]
/// max/min 为今日高低温；result.hourly 的
/// temperature/skycon 平行数组逐条 zip（时刻认
/// temperature[].datetime），上限 8 条。任一面
/// 缺席/坏形只空该面，不拖垮 realtime 成功。
fn parse_caiyun_forecast(j: &serde_json::Value) -> Forecast {
    let mut out = Forecast::default();
    let Some(result) = j.get("result") else { return out };
    let round = |v: Option<&serde_json::Value>| {
        v.and_then(|x| x.as_f64()).map(|x| (x + 0.5).floor() as i32)
    };
    if let Some(day) = result
        .get("daily")
        .and_then(|d| d.get("temperature"))
        .and_then(|t| t.as_array())
        .and_then(|a| a.first())
    {
        out.high = round(day.get("max"));
        out.low = round(day.get("min"));
    }
    let hourly = result.get("hourly");
    let temps = hourly
        .and_then(|h| h.get("temperature"))
        .and_then(|t| t.as_array());
    let skycons = hourly
        .and_then(|h| h.get("skycon"))
        .and_then(|t| t.as_array());
    if let Some(temps) = temps {
        for (i, t) in temps.iter().take(8).enumerate() {
            let (Some(hour), Some(temp)) = (
                t.get("datetime").and_then(|v| v.as_str()),
                round(t.get("value")),
            ) else {
                continue;
            };
            let skycon = skycons
                .and_then(|a| a.get(i))
                .and_then(|v| v.get("value"))
                .and_then(|v| v.as_str())
                .unwrap_or("");
            let key = caiyun_condition_key(skycon);
            out.hourly.push(ForecastHour {
                hour: hour.to_string(),
                temp,
                cond_key: key.map(|k| k.to_string()),
                condition: if key.is_some() {
                    String::new()
                } else {
                    skycon.to_string()
                },
            });
        }
    }
    out
}

/// 和风预报解析（C 档）：3d 载荷 daily[0]
/// tempMax/tempMin 为今日高低温，24h 载荷
/// hourly[].fxTime/temp/text 逐条（上限 8）。
/// 两载荷任一失败（code 非 200/坏形）只空该面。
pub fn parse_qweather_forecast(
    daily: &serde_json::Value,
    hourly: &serde_json::Value,
) -> Forecast {
    let mut out = Forecast::default();
    let int_of = |v: Option<&serde_json::Value>| {
        v.and_then(|x| x.as_str())
            .and_then(|s| s.parse::<i32>().ok())
            .or_else(|| v.and_then(|x| x.as_i64()).map(|n| n as i32))
    };
    if daily.get("code").and_then(|v| v.as_str()) == Some("200") {
        if let Some(day) = daily
            .get("daily")
            .and_then(|d| d.as_array())
            .and_then(|a| a.first())
        {
            out.high = int_of(day.get("tempMax"));
            out.low = int_of(day.get("tempMin"));
        }
    }
    if hourly.get("code").and_then(|v| v.as_str()) == Some("200") {
        if let Some(rows) = hourly.get("hourly").and_then(|h| h.as_array()) {
            for row in rows.iter().take(8) {
                let (Some(hour), Some(temp)) = (
                    row.get("fxTime").and_then(|v| v.as_str()),
                    int_of(row.get("temp")),
                ) else {
                    continue;
                };
                out.hourly.push(ForecastHour {
                    hour: hour.to_string(),
                    temp,
                    cond_key: None,
                    condition: row
                        .get("text")
                        .and_then(|v| v.as_str())
                        .unwrap_or("")
                        .to_string(),
                });
            }
        }
    }
    out
}

/// 和风 now 载荷解析结果：Rejected = code 401/403
/// （服务端拒 key，iOS C-4 记账）；余失败按因细分
/// 供双端 Diag 记行区分（Web now 缺失 / temp 不可
/// 解析两行文案由此承接）。
#[derive(Clone, Debug, PartialEq)]
pub enum QweatherNowParse {
    Ok { temp: i32, condition: String },
    Rejected,
    BadCode,
    MissingNow,
    BadText,
    BadTemp,
}

/// 和风 now 载荷解析：code=="200" → now.text（须为
/// 字符串，可空串）+ now.temp（字符串整数或数值整
/// 数形）。分叉裁定见模块头。
pub fn parse_qweather_now(j: &serde_json::Value) -> QweatherNowParse {
    let code = j.get("code").and_then(|v| v.as_str());
    if code == Some("401") || code == Some("403") {
        return QweatherNowParse::Rejected;
    }
    if code != Some("200") {
        return QweatherNowParse::BadCode;
    }
    let Some(now) = j.get("now") else {
        return QweatherNowParse::MissingNow;
    };
    let Some(condition) = now.get("text").and_then(|v| v.as_str())
    else {
        return QweatherNowParse::BadText;
    };
    let temp = now
        .get("temp")
        .and_then(|v| v.as_str())
        .and_then(|s| s.parse::<i32>().ok())
        .or_else(|| {
            now.get("temp")
                .and_then(|v| v.as_i64())
                .map(|n| n as i32)
        });
    let Some(temp) = temp else {
        return QweatherNowParse::BadTemp;
    };
    QweatherNowParse::Ok {
        temp,
        condition: condition.to_string(),
    }
}

/// 和风 geo 反查载荷解析：code=="200" 且
/// location[0] 合成城市非空回 Some；余回 None（调
/// 用方走各自兜底序）。第二回值为响应 code 原文
/// （缺失回 "-"，iOS citysrc 落败记行口径）。
pub fn parse_qweather_geo(
    j: &serde_json::Value,
    app_lang: &str,
) -> (Option<String>, String) {
    let code = j
        .get("code")
        .and_then(|v| v.as_str())
        .unwrap_or("-")
        .to_string();
    if code != "200" {
        return (None, code);
    }
    let Some(loc) = j
        .get("location")
        .and_then(|v| v.as_array())
        .and_then(|a| a.first())
    else {
        return (None, code);
    };
    let name = loc.get("name").and_then(|v| v.as_str()).unwrap_or("");
    let adm2 = loc.get("adm2").and_then(|v| v.as_str()).unwrap_or("");
    let city = compose_city(adm2, name, app_lang);
    if city.is_empty() {
        (None, code)
    } else {
        (Some(city), code)
    }
}

/// ipapi 定位载荷解析结果：city 为原文合成（city
/// + region 空格连，city 缺失回空串；英转中应用点
/// 留平台），coords 双值在位才回。
#[derive(Clone, Debug, PartialEq)]
pub struct IpLocate {
    pub city: String,
    pub coords: Option<(f64, f64)>,
}

pub fn parse_ipapi(j: &serde_json::Value) -> IpLocate {
    let city = match j.get("city").and_then(|v| v.as_str()) {
        Some(c) => {
            let region =
                j.get("region").and_then(|v| v.as_str()).unwrap_or("");
            if region.is_empty() {
                c.to_string()
            } else {
                format!("{c} {region}")
            }
        }
        None => String::new(),
    };
    let coords = match (
        j.get("latitude").and_then(|v| v.as_f64()),
        j.get("longitude").and_then(|v| v.as_f64()),
    ) {
        (Some(lat), Some(lng)) => Some((lat, lng)),
        _ => None,
    };
    IpLocate { city, coords }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn caiyun_payload(temp: f64, skycon: &str) -> String {
        format!(
            "MYCALLBACK({{\"status\":\"ok\",\"api_version\":\"v2.6\",\"result\":{{\"realtime\":{{\"temperature\":{temp},\"skycon\":\"{skycon}\"}}}}}})"
        )
    }

    fn ok(temp: i32, key: Option<&str>, cond: &str) -> CaiyunParse {
        CaiyunParse::Ok {
            temp,
            cond_key: key.map(|k| k.to_string()),
            condition: cond.to_string(),
            forecast: Forecast::default(),
        }
    }

    #[test]
    fn skycon_key_table_full_and_unknown_none() {
        // 全表 22 码 → 20 键（规范表逐值）。
        let table = [
            ("CLEAR_DAY", "weather.cond.clear"),
            ("CLEAR_NIGHT", "weather.cond.clear"),
            ("PARTLY_CLOUDY_DAY", "weather.cond.partly_cloudy"),
            ("PARTLY_CLOUDY_NIGHT", "weather.cond.partly_cloudy"),
            ("CLOUDY", "weather.cond.cloudy"),
            ("LIGHT_RAIN", "weather.cond.light_rain"),
            ("MODERATE_RAIN", "weather.cond.moderate_rain"),
            ("HEAVY_RAIN", "weather.cond.heavy_rain"),
            ("STORM_RAIN", "weather.cond.storm_rain"),
            ("THUNDER_SHOWER", "weather.cond.thunder_shower"),
            ("SLEET", "weather.cond.sleet"),
            ("LIGHT_SNOW", "weather.cond.light_snow"),
            ("MODERATE_SNOW", "weather.cond.moderate_snow"),
            ("HEAVY_SNOW", "weather.cond.heavy_snow"),
            ("STORM_SNOW", "weather.cond.storm_snow"),
            ("HAIL", "weather.cond.hail"),
            ("LIGHT_HAZE", "weather.cond.light_haze"),
            ("MODERATE_HAZE", "weather.cond.moderate_haze"),
            ("HEAVY_HAZE", "weather.cond.heavy_haze"),
            ("FOG", "weather.cond.fog"),
            ("DUST", "weather.cond.dust"),
            ("WIND", "weather.cond.wind"),
        ];
        assert_eq!(table.len(), 22);
        for (code, want) in table {
            assert_eq!(caiyun_condition_key(code), Some(want), "{code}");
        }
        // 负对照：未命中 / 空 / 小写回 None（透传口径）。
        assert_eq!(caiyun_condition_key("SOMETHING_NEW"), None);
        assert_eq!(caiyun_condition_key(""), None);
        assert_eq!(caiyun_condition_key("clear_day"), None);
    }

    #[test]
    fn city_to_cn_table_and_passthrough() {
        // 59 条抽核首尾与港台；整串精确命中。
        assert_eq!(city_to_cn("Beijing"), "北京");
        assert_eq!(city_to_cn("Xi'an"), "西安");
        assert_eq!(city_to_cn("Hong Kong"), "香港");
        assert_eq!(city_to_cn("Tainan"), "台南");
        // 负对照：未命中 / 组合串 / 已中文回原文。
        assert_eq!(city_to_cn("Paris"), "Paris");
        assert_eq!(city_to_cn("Guangzhou Guangdong"), "Guangzhou Guangdong");
        assert_eq!(city_to_cn("北京"), "北京");
        assert_eq!(city_to_cn(""), "");
    }

    #[test]
    fn qweather_lang_table() {
        assert_eq!(qweather_lang("zh-TW"), "zh-hant");
        assert_eq!(qweather_lang("en-US"), "en");
        assert_eq!(qweather_lang("ja-JP"), "ja");
        assert_eq!(qweather_lang("ko-KR"), "ko");
        // 负对照：zh-CN 与未知回 zh。
        assert_eq!(qweather_lang("zh-CN"), "zh");
        assert_eq!(qweather_lang("fr-FR"), "zh");
        assert_eq!(qweather_lang(""), "zh");
    }

    #[test]
    fn compose_city_rules() {
        assert_eq!(compose_city("广州", "天河", "zh-CN"), "广州天河");
        assert_eq!(
            compose_city("Guangzhou", "Tianhe", "en-US"),
            "Guangzhou Tianhe"
        );
        // 同名去重、任一为空回另一（负对照：英文门只认
        // en-US，ja 直连）。
        assert_eq!(compose_city("北京", "北京", "zh-CN"), "北京");
        assert_eq!(compose_city("", "天河", "zh-CN"), "天河");
        assert_eq!(compose_city("广州", "", "zh-CN"), "广州");
        assert_eq!(compose_city("", "", "en-US"), "");
        assert_eq!(compose_city("東京", "新宿", "ja-JP"), "東京新宿");
    }

    #[test]
    fn caiyun_ok_rounds_and_maps() {
        // JS Math.round(12.6) = 13、CLEAR_DAY → 状况键。
        assert_eq!(
            parse_caiyun(&caiyun_payload(12.6, "CLEAR_DAY")),
            ok(13, Some("weather.cond.clear"), "")
        );
        assert_eq!(
            parse_caiyun(&caiyun_payload(0.4, "STORM_RAIN")),
            ok(0, Some("weather.cond.storm_rain"), "")
        );
        // 负温半值走 floor(x+0.5)：Math.round(-12.5) = -12。
        assert_eq!(
            parse_caiyun(&caiyun_payload(-12.5, "LIGHT_SNOW")),
            ok(-12, Some("weather.cond.light_snow"), "")
        );
        // 未命中映射：键空、原文透传。
        assert_eq!(
            parse_caiyun(&caiyun_payload(20.0, "SOMETHING_NEW")),
            ok(20, None, "SOMETHING_NEW")
        );
        // 裸 JSON 无包裹同解析（strip 为 no-op）。
        let raw = "{\"status\":\"ok\",\"result\":{\"realtime\":{\"temperature\":20,\"skycon\":\"FOG\"}}}";
        assert_eq!(parse_caiyun(raw), ok(20, Some("weather.cond.fog"), ""));
        // 分叉裁定例：首尾空白先 trim（iOS 旧不 trim
        // 会失败）。
        let padded = format!("  {} \n", caiyun_payload(20.0, "FOG"));
        assert_eq!(parse_caiyun(&padded), ok(20, Some("weather.cond.fog"), ""));
    }

    #[test]
    fn caiyun_rejected_vs_invalid() {
        // status 非 ok / 缺失 = 服务端拒（C-4 记账路）。
        assert_eq!(
            parse_caiyun("MYCALLBACK({\"status\":\"failed\",\"result\":{}})"),
            CaiyunParse::Rejected
        );
        assert_eq!(
            parse_caiyun("MYCALLBACK({\"result\":{}})"),
            CaiyunParse::Rejected
        );
        // 负对照：不可解析 / 缺 realtime / 缺温度 =
        // Invalid（不入拒绝账）。
        assert_eq!(parse_caiyun("not json"), CaiyunParse::Invalid);
        assert_eq!(parse_caiyun(""), CaiyunParse::Invalid);
        assert_eq!(
            parse_caiyun("MYCALLBACK({\"status\":\"ok\",\"result\":{}})"),
            CaiyunParse::Invalid
        );
        assert_eq!(
            parse_caiyun(
                "MYCALLBACK({\"status\":\"ok\",\"result\":{\"realtime\":{\"skycon\":\"FOG\"}}})"
            ),
            CaiyunParse::Invalid
        );
    }

    #[test]
    fn qweather_now_ok_and_failures() {
        let v = serde_json::json!({"code":"200","now":{"temp":"12","text":"晴"}});
        assert_eq!(
            parse_qweather_now(&v),
            QweatherNowParse::Ok { temp: 12, condition: "晴".into() }
        );
        // 数值整数形 temp 同通；空串 text 通过。
        let v = serde_json::json!({"code":"200","now":{"temp":-3,"text":""}});
        assert_eq!(
            parse_qweather_now(&v),
            QweatherNowParse::Ok { temp: -3, condition: String::new() }
        );
        // 拒绝码单列（C-4）；余 code 归 BadCode（含数值
        // 200 非串、双端旧皆失败）。
        for code in ["401", "403"] {
            let v = serde_json::json!({"code":code});
            assert_eq!(parse_qweather_now(&v), QweatherNowParse::Rejected);
        }
        let v = serde_json::json!({"code":"500"});
        assert_eq!(parse_qweather_now(&v), QweatherNowParse::BadCode);
        let v = serde_json::json!({"code":200,"now":{"temp":"1","text":"晴"}});
        assert_eq!(parse_qweather_now(&v), QweatherNowParse::BadCode);
        let v = serde_json::json!({"code":"200"});
        assert_eq!(parse_qweather_now(&v), QweatherNowParse::MissingNow);
        // 分叉裁定例：text 缺失判 BadText（Web 旧空串
        // 继续成功）。
        let v = serde_json::json!({"code":"200","now":{"temp":"12"}});
        assert_eq!(parse_qweather_now(&v), QweatherNowParse::BadText);
        // 分叉裁定例：浮点 temp 判 BadTemp（iOS 旧截断
        // 取整）；带空格字符串 temp 双端旧皆失败。
        let v = serde_json::json!({"code":"200","now":{"temp":12.7,"text":"晴"}});
        assert_eq!(parse_qweather_now(&v), QweatherNowParse::BadTemp);
        let v = serde_json::json!({"code":"200","now":{"temp":" 12","text":"晴"}});
        assert_eq!(parse_qweather_now(&v), QweatherNowParse::BadTemp);
        let v = serde_json::json!({"code":"200","now":{"text":"晴"}});
        assert_eq!(parse_qweather_now(&v), QweatherNowParse::BadTemp);
    }

    #[test]
    fn qweather_geo_parse() {
        let v = serde_json::json!({"code":"200","location":[{"name":"天河","adm2":"广州"}]});
        assert_eq!(
            parse_qweather_geo(&v, "zh-CN"),
            (Some("广州天河".to_string()), "200".to_string())
        );
        let v = serde_json::json!({"code":"200","location":[{"name":"Tianhe","adm2":"Guangzhou"}]});
        assert_eq!(
            parse_qweather_geo(&v, "en-US"),
            (Some("Guangzhou Tianhe".to_string()), "200".to_string())
        );
        // 负对照：code 非 200 / location 空 / 合成空回
        // None，code 原文随回（缺失回 "-"）。
        let v = serde_json::json!({"code":"404","location":[{"name":"天河"}]});
        assert_eq!(parse_qweather_geo(&v, "zh-CN"), (None, "404".to_string()));
        let v = serde_json::json!({"code":"200","location":[]});
        assert_eq!(parse_qweather_geo(&v, "zh-CN"), (None, "200".to_string()));
        let v = serde_json::json!({"code":"200","location":[{"name":"","adm2":""}]});
        assert_eq!(parse_qweather_geo(&v, "zh-CN"), (None, "200".to_string()));
        let v = serde_json::json!({});
        assert_eq!(parse_qweather_geo(&v, "zh-CN"), (None, "-".to_string()));
    }

    #[test]
    fn caiyun_forecast_daily_hourly() {
        let raw = "MYCALLBACK({\"status\":\"ok\",\"result\":{\"realtime\":{\"temperature\":14,\"skycon\":\"CLOUDY\"},\"daily\":{\"temperature\":[{\"max\":18.4,\"min\":9.6}]},\"hourly\":{\"temperature\":[{\"datetime\":\"2027-01-02T18:00+08:00\",\"value\":13.6},{\"datetime\":\"2027-01-02T19:00+08:00\",\"value\":12.2}],\"skycon\":[{\"value\":\"CLOUDY\"},{\"value\":\"LIGHT_RAIN\"}]}}})";
        let CaiyunParse::Ok { forecast, .. } = parse_caiyun(raw) else {
            panic!("ok expected");
        };
        assert_eq!(forecast.high, Some(18));
        assert_eq!(forecast.low, Some(10));
        assert_eq!(forecast.hourly.len(), 2);
        assert_eq!(forecast.hourly[0].temp, 14);
        assert_eq!(
            forecast.hourly[1].cond_key.as_deref(),
            Some("weather.cond.light_rain")
        );
        // 负对照：无 daily/hourly 面预报空、realtime 仍成功。
        let CaiyunParse::Ok { forecast, .. } =
            parse_caiyun(&caiyun_payload(14.0, "CLOUDY"))
        else {
            panic!("ok expected");
        };
        assert_eq!(forecast, Forecast::default());
    }

    #[test]
    fn qweather_forecast_daily_hourly() {
        let daily = serde_json::json!({"code":"200","daily":[{"tempMax":"18","tempMin":"9"}]});
        let hourly = serde_json::json!({"code":"200","hourly":[
            {"fxTime":"2027-01-02T18:00+08:00","temp":"13","text":"多云"},
            {"fxTime":"2027-01-02T19:00+08:00","temp":"12","text":"小雨"}]});
        let f = parse_qweather_forecast(&daily, &hourly);
        assert_eq!(f.high, Some(18));
        assert_eq!(f.low, Some(9));
        assert_eq!(f.hourly.len(), 2);
        assert_eq!(f.hourly[1].condition, "小雨");
        // 负对照：code 非 200 两面皆空不造数；坏行跳过不整面失败。
        let bad = serde_json::json!({"code":"403"});
        assert_eq!(parse_qweather_forecast(&bad, &bad), Forecast::default());
        let hourly = serde_json::json!({"code":"200","hourly":[
            {"fxTime":"x","temp":"bad"},{"fxTime":"y","temp":"10","text":"晴"}]});
        assert_eq!(parse_qweather_forecast(&bad, &hourly).hourly.len(), 1);
    }

    #[test]
    fn ipapi_parse() {
        let v = serde_json::json!({"city":"Guangzhou","region":"Guangdong","latitude":23.1,"longitude":113.2});
        assert_eq!(
            parse_ipapi(&v),
            IpLocate {
                city: "Guangzhou Guangdong".into(),
                coords: Some((23.1, 113.2))
            }
        );
        // region 缺失只出 city；city 缺失回空（region
        // 单独在位不合成）；坐标缺一回 None。
        let v = serde_json::json!({"city":"Beijing","latitude":39,"longitude":116});
        assert_eq!(
            parse_ipapi(&v),
            IpLocate { city: "Beijing".into(), coords: Some((39.0, 116.0)) }
        );
        let v = serde_json::json!({"region":"Guangdong","latitude":23.1});
        assert_eq!(parse_ipapi(&v), IpLocate { city: String::new(), coords: None });
        let v = serde_json::json!({});
        assert_eq!(parse_ipapi(&v), IpLocate { city: String::new(), coords: None });
    }
}

# feat_weather_i18n — 天气状况文字进语言包（审计 G-5 落地）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


- 日期：2026-11-30。分支 `feat/weather-i18n`（worktree
  `~/workspace/Moment-weather-i18n`），基线 main `9a0e252`（0.9.78）。
- 范围：原生 `MomentWeather.swift` + Web `weather.rs` 双端同裁；
  不推送、不出包、不部署，随组版走。
- 提交：`8f2e232`（五语包新键）→ `e5eff5a`（原生）→ `fc27905`
  （Web + §40 + 豁免登记）→ 末笔（verify_ios [140] + 本报告）。

## 一、普查账（硬编码面逐项）

审计登记 G-5（audit_full_20261129.md:291）：天气状况/城市名硬编码
中文绕语言包，语言包内无天气状况键。逐项实查：

| 面 | 位置（基线） | 性质 |
|---|---|---|
| 彩云 skycon→中文状况表（20 值） | 原生 `caiyunCondition` / Web `caiyun_condition` | 状况文案，须进语言包 |
| 和风状况文本 | 双端直取服务端 `now.text`（请求无 lang 参数） | 提供方文案，可按语言取数 |
| 城市名·地理编码 | 原生 `geocoderCity` 写死 `preferredLocale: zh_CN` | 取数口径可本地化 |
| 城市名·和风 geo | 双端 `adm2 + name` 直拼（服务端无 lang 时恒中文） | 取数口径可本地化 |
| 城市名·ipapi 兜底 | 双端英转中专名表 62 条（原生 `cityToCn` / Web `to_cn`，原版 CN_CITY 表） | 地名专名表，非文案 |
| 城市名·用户自填 | 无（天气无自填城市入口；自填的只有 API key） | — |
| 缓存载荷 | 原生 UserDefaults `weatherCacheV1`（JSON 存中文状况串）/ Web localStorage `weather_cache` v6（同） | 存文，须迁移 |
| 备忘数据层 | 天气只渲染于新建卡（Web list.rs）/ 首页新建行（原生 MomentHome 两处），不入备忘、不落盘 | 无数据迁移面 |

## 二、落法（状况三路、城市三路）

**状况文本：**

1. **彩云链——存键不存文（根治点）**：skycon 不再译成中文常量，
   改映射 `weather.cond.*` 状况键。原生 `caiyunCondition` 退役 →
   `condKey(forSkycon:) -> String?`；Web `caiyun_condition` 退役 →
   `caiyun_condition_key -> Option<&'static str>`。数据层
   （`Now`/`WeatherData`）新增 `condKey`/`cond_key` 字段，呈现层
   单点解析：原生 `Now.displayText`、Web `display_condition()`
   经语言包按当前语言出文；首页两处渲染与新建卡渲染改走呈现
   单点。未命中映射表的 skycon 保留原文透传（旧
   `condMap[x] || x` 口径不变）。
2. **和风链——取数口径本地化**：`now` 与 `geo` 两请求双端加
   `lang` 参数（原生 `qweatherLang()` / Web `qweather_lang()`
   同表：zh-CN→zh、zh-TW→zh-hant、en-US→en、ja-JP→ja、
   ko-KR→ko）。和风官方语言文档（dev.qweather.com 语言配置页）
   证实该参数且五语全覆盖；某地数据不匹配所设语言时提供方回
   英文或当地语言，属提供方口径。
3. **语言包**：新增 20 个 `weather.cond.*` 键 × 五语（478→498
   键/包）。zh-CN 值与旧硬编码表逐值相同；zh-TW 为繁体定案值；
   en/ja/ko 为各语标准天气用词。

**城市名（地名专名，不机翻）：**

1. 地理编码：`preferredLocale` 改当前应用语言
   （`LangStore.shared.code`），系统按语言回本地化地名。
2. 和风 geo：随 `lang` 参数回本地化名；合成规则双端收口
   （`composeCity`/`compose_city`：adm2 与 name 同名去重、
   英文以空格连接、CJK 直连——中文与旧口径逐值一致）。
3. ipapi 兜底：英转中专名表只对中文语言生效（原生 fetch 生产
   点、Web `display_city()` 同门）；非中文语言保留 ipapi 英文
   原名——那是数据源自身给出的地名，非机器翻译。

## 三、双端一致性

映射表单点收口、双端同码同键（22 个 skycon 码 → 20 键；
CLEAR_DAY/NIGHT 与 PARTLY_CLOUDY_DAY/NIGHT 各合一键）：

CLEAR_*→clear、PARTLY_CLOUDY_*→partly_cloudy、CLOUDY→cloudy、
LIGHT/MODERATE/HEAVY/STORM_RAIN→light/moderate/heavy/storm_rain、
THUNDER_SHOWER→thunder_shower、SLEET→sleet、
LIGHT/MODERATE/HEAVY/STORM_SNOW→light/moderate/heavy/storm_snow、
HAIL→hail、LIGHT/MODERATE/HEAVY_HAZE→light/moderate/heavy_haze、
FOG→fog、DUST→dust、WIND→wind。

恒等由三重锁守：Rust 单元全表测试、verify_ios [140]、verify_
rustweb §40（两脚本各自独立解析双端源码对账规范表）。

## 四、缓存迁移口径

呈现层本地化、数据层存码不存文为应然，缓存随之迁移：

- 原生：缓存键名 `weatherCacheV1` 沿用（诊断页清缓存钮同键），
  载荷升 v2——记 `v:2`、`lang`（取数语言）、`condKey`；读端
  `v != 2` 或 `lang != 当前语言` 即弃。旧版中文文本缓存无 v
  字段、自然失效；语言切换不串文。
- Web：`CACHE_VERSION` 6→7，载荷加 `condKey` + `lang`，
  `cached()` 同守语言。v6 缓存随版本失效。

## 五、保留口径（登记，不作缺陷）

- **zh-TW 经专名表路径仍得简体字形**：zh-TW 下 ipapi 兜底走
  `cityToCn`/`to_cn`（简体表）——主路径（地理编码、和风 lang）
  已按 zh-hant 回繁体名，兜底路径为低频面；专名表繁体化属另
  项内容工作，本批不做。
- **和风 lang 回落**：提供方对无对应语言数据的地点回英文或
  当地语言，属提供方口径，呈现层不二次加工。

## 六、断言与验证

- **verify_ios [140] WI140-1..5**（新组；[136]–[139] 为在飞线
  预留）：双端映射表恒等、五语 20 键齐备 + zh-CN/zh-TW 值锚、
  状况中文零残留（旧函数退役 + 旧状况词字面量精确查；全量
  CJK 字面量归类仍由 I5 门守恒——`caiyunCondition` 的
  FUNC_SPANS 豁免随退役销账，`cityToCn` 豁免保留）、取数接线
  （lang×2 / 地理编码 locale / composeCity / 中文门）、缓存
  v2 与呈现单点。
- **verify_rustweb §40**：同锁 Web 侧（组节号承 §39 后）。
- **K22-11 改指**：F11 生产点由无条件转表改中文门后转表，断言
  改锁新形并注沿革；F11 机制（中文语言下生产点单点过表）不变，
  门本身由 WI140-4 锁。
- **i18n_7c 豁免登记**：新键中与 zh-CN 同值含汉字者 14 条
  （ja-JP 汉字同形 4、zh-TW 繁简同形 10）已登记
  `scripts/i18n_7c_exemptions.txt`（另顺正一条原乱序，集合
  不变）；[9]/深度检查的「实算同值集 == 登记集」双向锁过。
- **负对照**（变异后恰红、还原复绿，双脚本各验）：删 ja-JP
  `weather.cond.fog` → WI140-2/§40-2 红；Rust 表 WIND 键改错
  → WI140-1/§40-1 红；Swift 回潮 `"晴"` 字面量 → WI140-3 红。
- **基线对账**：verify_ios 基线 871 ✓ / 6 ✗（产物缺失类环境
  红）→ 落码后 **872 ✓ / 6 ✗**，红集逐项相同、零新红；
  verify_rustweb 静态节对基线 diff 仅预期变化（键数 478→498、
  豁免计数 19→23 / 68→78、§40 新增 ✓），红集仍为 dist 缺失
  环境红。`cargo test -p moment-web weather` 6/6 过（全表测
  试在内，整仓编译兼作 cargo check）；`swiftc -parse`
  MomentWeather/MomentHome 过。

## 七、留账（组版/装机时验）

- 非中文语言下天气行实显（彩云键解析、和风 lang 回文、城市
  名形态）须随组版在真机/真实构建各验一轮——本线为静态锁 +
  单元测试口径，未跑真实取数。
- Web 侧本批净增少量代码（呈现助手/compose/lang 映射）：
  §8 wasm 余量在 0.9.78 仅 907 B，组版构建时先看 §8 读数，
  超限按既有预算处置流程走（本线未构建 dist，不预判）。

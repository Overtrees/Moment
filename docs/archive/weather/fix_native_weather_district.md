# 原生天气地址区级精度调优（fix_native_weather_district）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


用户 2026-12-01 16:44 实报：Web 首页天气显「广州天河 多云」（市 + 区），
原生 App 的天气地址没精确到区（只到市）。本线对齐 Web 区级口径。
分支 `fix/native-weather-district`，基于 main `b6bdf1b6`（0.9.96）；
只落码 + 断言，不出包，随下一组版（预期 0.9.98）合流。

## 门一 · 双端对账定因

双端天气全链通读（Web `rust/apps/web/src/weather.rs`；原生
`rust/apps/ios/app/MomentWeather.swift`），逐环对账：

| 环 | Web | 原生 | 判 |
|---|---|---|---|
| 定位 | GPS（`enableHighAccuracy=false`，5s）→ ipapi 兜底 | CLLocationManager（`kCLLocationAccuracyKilometer`，5s）→ ipapi 兜底 | 坐标精度不是丢区环节（见下排除项） |
| 和风 now | `/v7/weather/now` + `lang` | 同 URL 同参数 | 一致 |
| 城市名解析 | **仅** GeoAPI `/geo/v2/city/lookup` → `location[0]` 的 `name`（区县级）+ `adm2`（地级市）→ `compose_city(adm2, name)` 合成「市+区」；失败回落 IP 城市原文 | **先** `geocoderCity()`（CLGeocoder）取 `locality ?? administrativeArea`；为空才走与 Web 相同的 GeoAPI 反查；再回落 IP 城市 | **分叉点** |
| 呈现 | `display_city()` 对 `city` 串仅做中文专名表转换 | 首页两处 `Text([w.city, w.displayText]…)`（MomentHome.swift:3152/3510）逐字呈现 | 无截断、无丢弃 |

**定因（proven，源码构造级）**：原生在 Web 口径的 GeoAPI 反查之前多插了一级
CLGeocoder 解析，而 `geocoderCity` 只读 `CLPlacemark.locality`——国内行政
区划下 locality 是地级市粒度，区级名在 `subLocality` 字段、从未被读。
CLGeocoder 对有效的国内坐标几乎恒有 locality 回值，于是其后的 GeoAPI
反查（原生本有、与 Web 逐字同构）在实际运行中不可达，显示串恒为市级。

排除项：
- 定位精度（排除，构造级）：`locality` 字段本身无区级粒度，坐标再准也
  产不出区名；丢失发生在名字解析环、非坐标环。
- GeoAPI 参数（排除）：原生 GeoAPI 调用与 Web 逐字一致（端点/参数/lang），
  只是被前置短路成死代码。
- 呈现层（排除）：首页逐字呈现 `w.city`，无截断处理。
- 缓存（排除为因、见门二注记）：缓存只存解析结果串，不参与粒度决策。

旁证：经桥读现行 App WEATHER Diag——调用时 App 不在前台（app_offline），
未取得（unknown）；不影响定因，源码对账已构造级闭合。Web 区级显示为
用户真机截图与本日 box 实证既有事实（「广州天河」）。

## 门二 · 根治

`MomentWeather.swift` 内收敛城市名解析单点 `resolveCity(lat:lng:key:ipCity:)`，
与 Web `fetch_qweather` 同序：

1. **首选 和风 GeoAPI 坐标反查**（原 fetchQWeather 内的反查块整段迁入，
   URL/参数/composeCity 合成逐字不变）→ 区县级「市+区」，与 Web 同源同值；
2. **兜底 CLGeocoder**（保留 `geocoderCity` 原样：系统能力、不耗和风 geo
   额度；粒度只到市，属降级形态）；
3. **末位 IP 城市原文**（与旧序末位一致）。

`fetchQWeather` 改为只经 `resolveCity` 取名，旧短路形态零残留。

取舍说明（为何不用 CLGeocoder + subLocality 作首选）：其一，命名形态不
同源——CLPlacemark 国内回值带「市/区」后缀（广州市/天河区），与 Web 的
和风名（广州/天河）拼出的显示串不一致，用户诉求是与 Web 对齐；其二，
和风 GeoAPI 与天气数据同提供方，城市标签与预报区域天然一致，且合成规
则（composeCity/compose_city）双端已有同构实现与对账锁。CLGeocoder 的
系统能力优势（免费、离线可达）体现在兜底位即可，不必居首选。故判：
对齐 Web 口径为根治，系统能力降位保底——非平台妥协照抄，而是首选/兜底
各取所长。

配套 Diag：`WEATHER fetched provider=qweather …` 记行尾加
`citysrc=geoapi|geocoder|ip` 来源标记，装机判读可对账显示串由哪一级解
析产生（属既有记行加字段，DC181 锚 `WEATHER fetched` 前缀不变、无新判
读面，清单无需新增登记；[181]/[184] 抽段实跑全绿，见门三）。

约束守恒：
- 定位权限与精度申请逐字未动（`kCLLocationAccuracyKilometer`、WhenInUse
  申请、5s 超时）；
- 天气双 key 注入现状未动（设置自填 > bundle 注入的优先序与 KeySource
  派生零改动）；
- 天气文案五语口径未动（区级名是提供方数据、非语言包文案；`qweatherLang`
  双请求喂参不变，WI140-4 的 lang 计数 = 2 守恒）；
- 缓存版本不升（v2 载荷语义未变——`city` 仍为解析后显示串；旧版写入的
  市级串随 30 分钟 TTL 自然过期自愈，装机判读时若首读仍为市级、等缓存
  过期或清缓存后复判）；
- 彩云兜底链未动（其城市名双端同为 IP 城市原文，与 Web 逐值一致、非本
  案范围）。

## 门三 · 断言与自检

verify_ios.sh 新组 **[201] WD201**（附于文件尾 [196] 后；[197]–[200] 为
0.9.97 组版占用，合流时本组置于 [200] 后、末行 ALL PASS 清单补
[197]–[200]）：

- WD201-1 解析序：resolveCity 段内 GeoAPI 反查行号在 geocoder 调用之前、
  composeCity 合成在位、三级来源标记（geoapi/geocoder/ip）齐、末位回 IP；
- WD201-2 消费单点：fetchQWeather 段内只经 `await resolveCity(`、无
  geocoder 直调与 geo URL 直拼残留、geo URL 全文件恰一处；
- WD201-3 Diag 对账：`citysrc=\(citySource)` 插值全文件恰一处、DC181
  清单 `WEATHER fetched` 锚在位；
- WD201-4 双端同源：Web `fetch_qweather` 段含 geo 反查 +
  `compose_city(adm2, name)`（原生首选级与 Web 逐环同源的对账锁）。

负对照（本机实跑）：
- 对修复前文件（`git show b6bdf1b6` 版 MomentWeather.swift）跑 [201] 段：
  WD201-1/2/3 皆红、WD201-4 绿（Web 锚不受原生文件影响，符合设计）；
- 序反转变异（resolveCity 内 geocoder 调用挪至 geo 块之前）：仅 WD201-1
  红（geo 行 7 > geocoder 行 5），余三项绿——序断言精确绑定机制。

既有组抽段实跑（本机，同 harness）：[140] WI140 ✓、[181] DC181-1/2 ✓、
[184] DG184-1..5 ✓、[201] WD201-1..4 ✓。全量 verify_ios.sh 本机直跑在
产物类组（ipa/Assets.car 等）处因本 worktree 无构建产物按预期红——与历
线同口径，全量过门留待组版 tree 冒烟。

真类型检：改动文件 MomentWeather.swift 以 build-app2.sh 中 weather 编
译块原参数（本机 ~/ios-native 工具链、该文件为 -primary-file、全模块文
件作输入）真编译，exit 0、零 error。

## 门四 · 交付与装机判读序

本线只落码 + 报告（分支 `fix/native-weather-district`），不出包；随下
一组版（预期 0.9.98）合流，组版冒烟期望 verify 在 0.9.97 基线
（1102 ✓）之上 +4 = 1106 ✓、组目至 [201]。

装机判读序（合流出包后执行）：
1. 首页新建卡天气行显「市+区」（如广州天河），与同地 Web 版同读对照
   一致；
2. Diag 查 `WEATHER fetched provider=qweather … citysrc=geoapi`——显
   示串来源为首选级；若为 `citysrc=geocoder`，显示只到市属预期降级，
   须结合当时 GeoAPI 失败原因另判，不作本案红；
3. 缓存注记：升级后 30 分钟内可能仍显旧缓存的市级串（TTL 自愈），判
   读时先清缓存或等过期后复判，不据此判红；
4. 语言抽查：切 en-US 后城市名形态与 Web 同地同语言对照（composeCity
   英文空格形态）一致。

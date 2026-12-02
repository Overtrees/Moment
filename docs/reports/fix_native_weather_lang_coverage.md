# 天气位置名按语言覆盖 — 普查、根治与覆盖（fix/native-weather-lang-coverage）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


基点：区级线 `fix/native-weather-district` 尖 `449c73f2`。范围：天气**位置名**（市+区）随应用语言呈现；天气状况文字的五语包口径不在本线。0.9.98 组版第四件（[204]），只落码 + 报告，不出包。

## 门一 · 语言流普查（证据分级）

双端源码通读结论：语言传递主链 **G-5 批（2026-11-30）已经接通**，本线不是从零接线，而是补齐覆盖与一处实害。

| 格 | 结论 | 证据 |
|---|---|---|
| Web `qweather_lang()`（weather.rs） | 已接通 | 应用五语 → 和风 lang 映射表与原生同表；now 与 geo 两请求同喂 `&lang=`；缓存带 lang 守卫（写 `lang`、读端 `cached()` 校验） |
| 原生 `qweatherLang()`（MomentWeather.swift） | 已接通 | 同表同值；fetchQWeather 的 now/geo 两 URL 均拼 `&lang=\(Self.qweatherLang())`（WI140-4 计数 ×2 在位） |
| 映射表值与和风官方取值域 | 吻合（proven，源码级） | zh-CN→zh（默认臂）、zh-TW→zh-hant、en-US→en、ja-JP→ja、ko-KR→ko；与和风 Language 取值域（zh-hans/zh、zh-hant、en、ja、ko）逐值对过 |
| 缓存跨语言复用 | 读端已守（proven） | writeCache 戳 `lang = LangStore.shared.code`，readCache 要求 `obj["lang"] == LangStore.shared.code`，跨语言缓存不命中、走重新取数 |

缺口五项（本线处理对象）：

1. 映射**表值**无锁：WI140-4 只数喂参点位（×2），表值改错（如 ja→jp）无任何断言拦截。
2. 原生 readCache **读端** lang 等式未锁：WI140-5 只锁写端 lang 戳与读端 v/condKey，读端等式删了不红。
3. WEATHER fetched 记行无 lang 字段：装机判读时无法从 Diag 对账「这一趟是什么语言取的」。
4. 无活验：G-5 报告 §7 明文留账，切语言后位置名语种从未实跑验证。
5. **新发现实害（proven，源码级）**：fetch 在飞窗内切换语言时，旧语言结果会在完成时按**完成时**语言写缓存、置值、打点——writeCache 的 lang 戳与数据实际语言分家，且被读端守卫误认为本语言数据，位置名可长时间停留在旧语言。

## 门二 · 根治（MomentWeather.swift）

- **fetched 记行加 lang 字段**：qweather 与 caiyun 两条 WEATHER fetched 记行尾各加 ` lang=\(Self.qweatherLang())`（qweather 行在 citysrc 之后；彩云行同记，语义为本趟语言上下文）。DC181 锚（`WEATHER fetched`）不变、[201]-3 与 [204]-4 双锁计数恰二。
- **语言世代守卫**（与 key 世代 W-T1 同型，治缺口 5）：`WeatherService` 订阅 `LangStore.shared.$code.dropFirst()`，语言一变 `langGeneration` 自增；`fetch()` 入口捕获当趟世代，`fetchQWeather`/`fetchCaiyun` 新增 langGen 参数，两处落盘块（writeCache）与 fetch() 两处置值点均同验世代，未变才落；defer 中发现世代已变即 `refreshIfNeeded()` 按新语言续跑。在飞旧语言结果不再写缓存、不再置值、不再冒充本语言打点。
- 区级线成果不回归：resolveCity 解析序、citysrc、缓存 v2 形态逐值不变（[201] 抽段复绿）。

## 门三 · 覆盖

### verify 新组 [204] WL204（verify_ios.sh 尾，单 python 块五项）

- WL204-1 原生映射表值逐项等值期望表；WL204-2 Web 表值 + 双端恒等。
- WL204-3 缓存与语言绑定：readCache 读端 lang 等式、语言世代机制（$code 订阅/自增/langGen 落点 ≥4）、Web `cached()` lang 守卫与 cache_set 写 lang。
- WL204-4 fetched lang= 字段恰二 + DC181 锚在位。
- WL204-5 活验景注册面：描述符/分发/参数校验/自持期望表/证据断言齐备。

负对照三组（本机实跑，均正确归因、还原后 sha 一致复绿）：

| 变异 | 预期 | 实测 |
|---|---|---|
| 原生表 ja→jp | WL204-1/2 红 | ✓ `WL204-1 swift qweatherLang table mismatch; WL204-2 lang tables diverge` |
| 删 qweather fetched 的 lang= 字段 | WL204-4 红 | ✓ `WL204-4 fetched lang field != 2` |
| readCache lang 等式改为恒真 | WL204-3 红 | ✓ `WL204-3 readCache lang guard missing` |

注：负对照首轮曾因抽段脚本缺 `DCOV` 变量（全量脚本中由 [181] 段定义）出现假红归因，已定性并重做，上表为重做结果。

### 活验景 weather_lang_roundtrip（桥景，MomentBridgeScenarios.swift）

- 描述符：requiredScopes read+write；可选参数 `code`（五码白名单校验，缺省 en-US）。证据分级声明：langParamChain=proven、cityScriptForm=unknown、providerOutcome=unknown。
- 六步：读当前语言 → 写前快照 → 切目标语言并验 resolved → 触发刷新，60s 窗内全窗扫描 WEATHER 记行（fetched 须带期望 lang 值、fail 只作宽限参考且 20s 后不归因于本趟）；qweather 腿回读 now.city 验形态——en 须纯拉丁（city_form_latin）、ko 须含谚文（city_form_hangul）、ja/zh-TW 只验 city_present 不判形态（汉字共用、判形态必误判）；彩云腿只验记行 lang、不判形态。provider 终局单列 outcome，**不判红、不冒充通过**；整窗无 fetched/fail 证据才判步失败（unobserved）。
- 收尾：切回原偏好并验 restored；失败时 conclusion 带 `language_left_changed` 强制标记，另有卫生腿再刷新一趟。

### 真类型检账

改动两文件以 build-app2.sh 原参数逐个 primary 真编译（本机 ~/ios-native 工具链）：MomentWeather.swift 用脚本自有 weather 遍（2260–2327 行）、MomentBridgeScenarios.swift 用 scenarios 遍（1269–1336 行），两遍各产 .o、**零 error**。首趟自制抽块曾因 grep 误删 primary 行导致天气文件未入编译集、满屏「不在作用域」假 error，已定性为量法工件并废弃，改用脚本自有遍次后通过。

本机抽段实跑：WI140 / DC181（-1 计数 69 与源码期望一致）/ DG184 / WD201 / WL204 全绿。全量 smoke_ios.sh 按组版流程在 tree 合流时跑（本线不单独出包）。

## 门四 · 判读序（0.9.98 装机后）

1. 桥跑 `weather_lang_roundtrip`，code 依次 en-US、ja-JP、ko-KR、zh-TW 各一趟，最后缺省切回 zh-CN；每趟看 conclusion：fetched lang 与目标一致、city 形态断言（en 拉丁 / ko 谚文）过、provider outcome 单列。
2. Diag 对账：每趟 WEATHER fetched 行 `lang=` 与当趟目标语言逐行对上；切语言瞬间若有在飞旧趟，不应出现旧语言 city 被新 lang 戳写缓存的行。
3. 目检一遍：设置页天气区与首页胶囊位置名语种随语言切换跟随，30 分钟内切回原语言不串名。

## 合流注记

- 本分支 verify 末行 ALL PASS 清单含 [201][204]；合流时与兄弟分支的 [202]（新建过渡闪）、[203]（种子覆盖）对齐补入。
- 键集未变（五语仍 522 键），tree 冒烟仍按 0.9.97 教训先 `cargo clean -p moment-web`。

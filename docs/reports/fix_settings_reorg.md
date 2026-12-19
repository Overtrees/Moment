# 设置页分区重组（fix_settings_reorg）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 2026-11-28 定案：① 天气卡片移入「数据」栏、去除天气单独栏；② 语言移到「外观」栏；③ 手势评估单独成栏（主线先行定为单独栏）。原生 + Web 两端同构落实；只动归属与次序，各卡/行/页的功能、文案 key、行为、Diag 打点零改动。

## 一、两端改前/改后结构对照

### 原生（MomentApp.swift SettingsView）

| 栏序 | 改前 | 改后 |
|---|---|---|
| 1 外观 | 文字大小（跟随系统） | 文字大小（跟随系统）、**语言**（自数据迁入） |
| 2 数据 | 备份、语言、手势评估、诊断、桥、权限 | 备份、诊断、桥、权限、**天气**（原独立栏整卡迁入、末位） |
| 3 | ~~天气（独立栏：组头 + 单行卡）~~ | **手势评估（独立栏：组头 + 单行卡）** |
| 4 关于 | 版本、联系 | 版本、联系（不变） |

组距账不变：数据组头 topPad 40（外观卡 .list-group 口径 24+12+4）、手势组头 32（数据卡 .backup-card 口径 16+12+4）、关于组头 32（前置卡由天气卡换手势卡、同型同值）。

### Web（rust/apps/web/src/settings.rs SettingsView）

| 栏序 | 改前 | 改后 |
|---|---|---|
| 1 外观 | 文字大小（分段） | 文字大小（分段）、**语言**（自数据迁入，list-item 形态与同组文字行同构） |
| 2 数据 | 备份、语言、手势评估、诊断 | 备份、诊断 |
| 3 | —（无此栏） | **手势评估（独立栏：section-header + backup-card 单行）** |
| 4 关于 | 版本、联系 | 版本、联系（不变） |

### 天气两项的 Web 对账（逐端实际结构）

Web 设置页**本就无天气卡、无天气单独栏**：天气 key 为部署注入（weather.rs `qweather_key()`/`caiyun_key()` 读 `__APP_CONFIG__` 注入值），无用户自填 UI；`settings.weather*` 五语键在 Web lang 包内无消费方（键面与原生内置包同源共存，不属本批处置面）。故第 1/2 项在 Web 无对象、不落码，原生侧完整落实——此为按该端实际结构的等价落实，非漏改。

## 二、逐项落点

1. **天气卡移入数据（原生）**：天气 SetRow（title `settings.weather`、meta `settings.weather_sub`、route `.weather`，逐字原样）迁入数据卡末位（权限行之后）。落点理由：低频令牌配置、视觉权重最末；且其原位置正在数据组之后（独立栏），迁入末位与全部数据行（备份/诊断/桥/权限）的相对序保持等价。
2. **天气单独栏退役（原生）**：SectionHeader(`settings.weather`) + 独立 glassCard + 「分组方案 A」沿革注释整段删除。零残留证据：SettingsView 段内 SectionHeader 恰 4（外观/数据/手势/关于）、`settings.weather` SetRow 恰 1（在数据卡内）；全文件「分组方案 A」grep 0 命中。WeatherView 二级页与路由、键面（W18 组锁）零改动。
3. **语言移入外观（两端）**：原生语言 SetRow（meta = 当前语言本名派生、route `.language`，逐字原样）迁入外观卡第二行（文字大小行 + rowDivider + 语言行同卡，卡 radius 沿用 cardL）；Web 语言行迁入外观 list-group 第二个 list-item（item-left 标题 + 本名 meta + chevron，与原数据卡行同构）。
4. **手势评估单独成栏（两端）**：自数据卡迁出，独立 SectionHeader/section-header + 单行卡，栏内只此一行。栏名沿用现行 key `gestures.title`——组头与行同键是天气组旧例的同构处置（组头是分区标签、行是唯一目的地入口），不新造键，五语键面零增减，无待确认项。原生组头 topPad 32（数据卡口径，见组距账）。

连带改判：自检面 `settings.view` 的 sections 状态串 `appearance,data,weather,about` → `appearance,data,gestures,about`（MomentApp.swift 提供方 + MomentBridgeUITest.swift 断言方同笔）。

## 三、断言改判清单

### verify_ios.sh
- **[10] G 组序改判**：外观<数据<天气<关于 → 外观<数据<天气行（数据内）<手势<关于（键源码次序，推导 = 新栏序 + 天气行落数据段）。
- **[10] S1 组头 topPad 改判**：第二档由天气组头改手势组头（40/32/32 数值不变，推导注更新：前置卡沿革天气卡→手势卡同型）。
- **[10] 新增 SR-1/SR-2/SR-3**（重组归属锁）：SR-1 组头键序恰为四键等式（天气组头零残留在此等式内）；SR-2 行归属序 + 三行各恰一；SR-3 sections 串改判 + 旧串双文件零残留（python 派生普查形态，PD73 弱形态零增量）。
- **[18] W18-5 注释改判**：关于组头 32 的前置卡沿革注（天气卡→手势卡），断言本体不变。
- PD73 棘轮：CNT 406 / PRES 1408 与基线同值、零增量（SR-3 初版曾以 has/grep -q 形态 +4 PRES 触红，已改派生普查形态消解，未抬帽）。

### verify_rustweb.sh
- **新增 §24 设置页分区重组锁**：SettingsView 段内键序（外观组头 < 语言行 < 数据组头 < 手势组头 < 手势行 < 关于组头）+ 计数（settings.language 恰一、gestures.title 恰二、on_language/on_gestures 各恰二）+ 手势组头行 section-header 形态。编号注：本树现行末节为 §23 故取 §24；并行在飞的玻璃线/批五分支各自树内亦占 §24，合并时按先例后到改号。

## 四、负对照（三组，/tmp 变异副本实跑、恰红）

1. 原生天气组头复活（手势组头前插回 SectionHeader `settings.weather`）：SR-1 组头序列变为 …data, settings.weather, gestures… ≠ 期望等式 → 红。
2. 原生语言行回数据卡（剪出外观卡、插数据组头后）：SR-2 序 lang(136) > dat(131)，「外观<语言<数据」不成立 → 红。
3. Web 手势组头摘除（回旧形态关键特征）：§24 中 gestures.title 计数 1 ≠ 2 → 红。

## 五、验证结果

- 原生 verify_ios.sh：758 ✓（基线 755 + SR 三锁）/ 6 ✗，红集与基线逐字一致（ipa/Assets.car/开屏向量/产物语言包/SG49-4，全为产物缺失类、tree 构建自解）。
- Web verify_rustweb.sh：152 ✓（基线 151 + §24）/ 14 ✗，红集与基线逐字一致（全为 dist 未构建缺失类）。
- Web `cargo check -p moment-web` 通过（仅存量 warnings）。
- 原生 Swift 编译归 0.9.69 组版 tree 冒烟（本机无工具链，例行留账）。

## 六、留账

- 装机目检格（随 0.9.69）：设置页四栏序与成员目检；语言行在外观卡内点按进语言页、天气行在数据卡末位点按进天气页、手势行独立栏点按进手势页，三路由与改前一致；桥 settings_surface_roundtrip 景的 sections 断言随新串跑通。
- plan_selftest_coverage.md SET-01 行（「主设置分组结构呈现」）未枚举分区名，文本仍成立，未改。

## 七、改名笔：手势栏标签改「使用技巧」（用户 2026-11-28 追加定，叠 1cf9126）

只改**栏标签（组头）**：原生 SectionHeader 与 Web section-header 的文案由手势标题改「使用技巧」；栏内行本体（行题、meta、图标、路由 `.gestures`/`on_gestures`）零改动；自检 sections 串的 id 仍为 `gestures`，只改呈现标签。

- **拆键**：原组头与行同用 `gestures.title`，本笔拆开——组头用新键 **`settings.tips`**（沿 `settings.*` 分区标签命名规约：appearance/data/about 同族；包内无等价现成键，故新造），行保留 `gestures.title`。语言包单源（rust/apps/web/lang/*.json，构建时拷入原生 .app），五语同笔落值：zh-CN「使用技巧」、zh-TW「使用技巧」、en「Tips」、ja「使い方のヒント」、ko「사용 팁」；五包键集齐平 465 键。
- **连带登记**：zh-TW 值与 zh-CN 同值且含汉字（繁简同形、TW 用法成立），按 7c 棘轮登记 `zh-TW:settings.tips` 入 scripts/i18n_7c_exemptions.txt（同值集 60→61）。
- **断言改判**：verify_ios 的 G 组序 ln_ges、S1 手势组头 topPad 定位、SR-1 组头键序等式（…data, **settings.tips**, about）、SR-2 手势头定位改用新键；SR-3（sections id 串）不动。verify_rustweb §24：手势头定位改 `settings.tips`，计数改判 tips 恰一 / gestures.title 恰一（只剩行题），section-header 形态检查改查 tips 行。PD73 棘轮零增量（CNT 406 / PRES 1408 不变）。
- **对账（同机实测基线，非报告旧数）**：纯 1cf9126 基线本机为原生 757 ✓ / 7 ✗、Web 152 ✓ / 14 ✗；改后原生 757 ✓ / 7 ✗、Web 152 ✓ / 14 ✗，红集逐字一致，✓ 差异仅预期文本（SR-1 标签、§24 文案、键数 464→465、7c 登记 60→61）。Web `cargo check -p moment-web` 通过（仅存量 warnings）。
- **负对照**（/tmp 变异副本，两端组头回用 `gestures.title`）：原生 G/S1/SR-1/SR-2 四锁恰红（SR-1 实算序列回显 gestures.title）；Web §24 恰红（手势头定位为空）；连带僵尸键扫描因新键失引用同红，属预期半径。恢复后全绿。
- 踩坑登记：Web settings.rs 注释内勿写键名字面量——§24 的段内计数按子串计，注释含键名即虚增（本笔初版注释含两键名致计数 2、§24 误红，已改述不含键名；原生侧断言用带引号模式，不受此限）。

- **合并改号落定（0.9.69 组版）**：本线 verify_rustweb 锁自带号 §24，合并时玻璃先到留 §24、本锁改号 **§25**（脚本节头与索引注释已同步）；原生 SR 锁无组号变更。下 §八续笔（ae3f722）文中的 §24 引用同以 §25 读。


## 八、续改名笔：行改「手势速览」+ 页标题改「手势预览」（用户 2026-11-28 再定，叠 b447978）

手势三级命名至此定齐：组头「使用技巧」（§七）/ 栏内行「手势速览」/ 点入页标题「手势预览」——速览与预览按用户字面两词、不可混同。本笔办两处：

1. **行标签再拆键**：本笔开工时行与页标题共用 `gestures.title`（其 zh-CN 值自批 12 P-U1 起即「手势速览」——用户对话中以「手势评估」指代此行，实质诉求 = 行名定为速览且与页标题分工）。行改用新键 **`settings.gesture_quick_view`**（`settings.*` 族全 snake_case——backup_fresh/font_size/weather_sub 同规，故不用驼峰），五语同笔落值：zh-CN「手势速览」、zh-TW「手勢速覽」、en「Gesture Quick View」、ja「ジェスチャー早見」、ko「제스처 빠른 보기」。zh-CN 行呈现文不变（速览→速览），en/ja/ko 行题由裸名词改速览组全称。行图标/meta/路由（`.gestures`/`on_gestures`）零改动。
2. **页标题值改判**：`gestures.title` 五语值改预览组：zh-CN「手势预览」、zh-TW「手勢預覽」、en「Gesture Preview」、ja「ジェスチャープレビュー」、ko「제스처 미리보기」。键不动、消费方同 key 同步生效。

- **gestures.title 消费方清单（全仓普查）**：原生 GesturesView 的 ChromeView 页标题、Web GesturesView 页题——两处均「该页之名」语义，随值改判，无需拆键；无 Diag/自检/无障碍标签等「评估动作」语义消费方（原生自检 SET-10 只抽样手势页行数、不读题面；Web 探针 probe_gestures/probe_a11y 等以 zh-CN 行文「手势速览」定位设置行——行文不变、不受影响，且均不断言页题文本）。两端 GesturesView 紧邻注释「手势速览页」同步改述「手势预览页」；历史报告与 TESTING 散文不回改（记录当时名实）。
- **断言改判**：verify_ios SR-2 行定位/计数改新键，新增 **SR-4 值锁**（两键五语逐值：行=速览组、页题=预览组）；verify_rustweb §24 计数改判（段内行键恰一、段内 gestures.title 零残留、全文件 gestures.title 恰一 = 只剩页题），附同账值锁一节。五包键集 465→466 齐平；zh-TW 两值均与 zh-CN 不同值（速覽≠速览、預覽≠预览），不触发 7c 同值登记（同值集仍 61）；僵尸键扫描 466 键全有引用；PD73 棘轮零增量（CNT 406 / PRES 1408 / FLOOR 34 不变）。
- **对账（同机实测）**：基线（b447978）原生 757 ✓ / 7 ✗、Web 152 ✓ / 14 ✗；改后原生 **758 ✓ / 7 ✗**（+SR-4）、Web **153 ✓ / 14 ✗**（+值锁），红集 diff 逐字一致（原生 = 产物缺失类 + B25-10 存量；Web = dist 未构建类）。`cargo check -p moment-web` 通过（仅存量 warnings）；i18n_deep_check 退出 0。
- **负对照（/tmp 变异副本，实跑后销毁）**：A 组行回旧键（两端行改回 gestures.title）——原生 SR-2 恰红（SR-1/3/4 仍绿）、Web §24 恰红，连带僵尸键扫描因新键失引用同红（预期半径）；B 组页题回旧名（zh-CN gestures.title 改回「手势评估」）——原生 SR-4 恰红、Web 值锁恰红，结构锁（SR-1/2/3、§24）全绿。两组均外科恰红。

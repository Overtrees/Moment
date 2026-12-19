# P-07 落地报告：设置页运维面收纳（高级二级页）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）
> 结论状态：现行

定位：维度审计产品项 P-07 的落地账——结构变更差异登记、断言随迁账、验证账。审计定项见 docs/reports/audit_product_dimensions_20261203.md P-07；本报告记落地形态与证据。

## 一、定案与授权

审计 P-07 定项：诊断/桥两运维面与用户功能同层混排于设置数据组。用户 2026-12-03 令审计剩余产品项并行处理（P-02 单独讨论除外），本项按令执行。设置结构原为用户定案，本次变更逐项登记于第二节，与定案的差异仅此一处收纳，其余结构（外观/数据/使用技巧/关于四组、组头键、行序基线）不动。

## 二、结构变更差异登记（逐项）

### 原生

| # | 变更 | 变更前 | 变更后 |
|---|------|--------|--------|
| N1 | 根数据组行集 | 备份→回收→诊断→桥→权限→天气（六行） | 备份→回收→权限→天气→高级（五行）；用户功能（备份/回收/权限/天气）层级与相对顺序不变，高级行置数据组末位（天气之后） |
| N2 | 根路由枚举 | Sub 八 case（含.diag/.bridge） | Sub 七 case（删.diag/.bridge、增.advanced）；根构造点 SettingsSubPage 以 AdvancedView 替两页 |
| N3 | 高级页（新增） | 无 | MomentSettingsAdvanced.swift：AdvancedView 自带 AdvancedNav（Sub 两 case diag/bridge）、body 直挂 item 单份目的地（红线形态，与根同形）、页内构造 DiagView/BridgeSettingsView；卡片一行诊断（无 meta）、一行桥（meta = 协调器链路状态键、派生式逐字同前） |
| N4 | 根自检锚 | settings.view 含 openDiag/openBridge 两动作 | 改 openAdvanced 一动作；高级页新面 settings.advanced（动作 openDiag/openBridge/dismiss、状态 route）；bridgeLink 状态保留在根锚（桥工具面消费不变） |
| N5 | Diag 产线 | 根 SET route 单级 | 高级页迁移产线新设 SET adv route（独立前缀与根分账，避免两级同名迁移串扰根见证窗的精确匹配）；页进入行 SET advanced enter；根 SET route 产线与 (root) 映射不变 |
| N6 | 诊断覆盖登记 | settings 模块 8 文件/5 面 | 增 MomentSettingsAdvanced.swift、settings.advanced 面、settings.advanced#route 读数、SET advanced enter / SET adv route 锚、SET adv route 决策项、surface:settings.advanced 桥检测路 |
| N7 | 语言键 | 无 settings.advanced | 五语新增：高级 / 進階 / Advanced / 詳細設定 / 고급（双端共享语言包） |
| N8 | 构建接线 | 169 遍 | 170 遍（新文件全遍登记 + 自有 primary 遍 + settings_advanced.o 入主链接行）；体量锁 SZ216 集合对账自动覆盖 |

### Web（同构核对结论：Web 有诊断面，按同法收纳）

| # | 变更 | 变更前 | 变更后 |
|---|------|--------|--------|
| W1 | 设置数据区行集 | 备份→回收→诊断（三行） | 备份→回收→高级（三行）；诊断行收进高级页，用户功能不变（Web 无桥/权限/天气行，桥为原生独有——此差异为既有双端形态、非本批新增） |
| W2 | 高级页（新增） | 无 | settings.rs AdvancedView 组件：页头/进出场与手势页同构，卡内一行诊断；根层与标题胶囊恒显走 panels.css 新全局类.advanced-page（与.diag-page/.recycle-page 同口径），零新增内联样式（§39 F-2 棘轮纪律） |
| W3 | 路由 | page "diag" 由设置直达、返回回 settings | main.rs 增 "advanced" 分支（返回 settings、诊断行 go("diag")）；DiagView on_back 改 go_back("advanced")；Esc 快捷键返回目标同点改判（diag→advanced） |
| W4 | 探针/冒烟随迁 | 六件经设置根直点诊断行 | probe_diag_ui / probe_diag_capsule / probe_a11y / probe_tap_targets / probe_pages_settings / smoke-rustweb-settings 改两跳（高级行→诊断行）；设置冒烟根文本断言以「高级」替「诊断日志」 |

## 三、断言随迁账（判据不变、落点随迁）

| 锁 | 处置 |
|----|------|
| BR126-3 根构造点普查 | 页清单以 AdvancedView(library: 替 DiagView(library:/BridgeSettingsView()；「普查 == 根枚举 case 集」判据不变（根七页） |
| BR126-6 桥步驱动 | 开页两跳（根 openAdvanced + 高级页 openBridge）、回根两级 dismiss（桥面→高级页、高级面→根）；驱动计数 2→4、设置段 dismiss 计数 1→2 且仍全数在桥步内；closeRoute 零残留判据不变 |
| BR152 桥腿裁定锁 | 不动（其要求的 bridgeStep 形态——桥面 guard/dismiss、rootReached、双见证——随迁后逐项仍成立，复跑通过） |
| B16-7 桥行接线 | 落点随迁（根.advanced 接线 + 高级页内桥行/桥页构造）；形态升级为 python 普查（见 PD73 条） |
| SR-2 行归属 | 判据（位置序）不变；ok 文案「天气∈数据末位」改「天气∈数据」（末位事实已迁高级行） |
| SR-5（新增） | 收纳结构锁：根数据组诊断/桥 SetRow 零残留、高级行恰一、数据组行序 备份<回收<权限<天气<高级；高级页目的地直挂恰一、两页构造、行序、 自检面、Diag 产线、分隔线同值；settings.advanced 五语值锁；构建接线 170 遍行计点（普查内计点形态） |
| ST136 目的地直挂 | 不动（高级文件不入 SETALL、根注册单点不变；高级页自身注册形态由 SR-5 锁） |
| DD211 诊断覆盖普查 | 登记随迁（第二节 N6），普查复跑通过 |
| DT46-6 构建集合对账 | 不动（目录文件集派生，新文件自动入集；复跑通过） |
| 遍数基数锁 41 处 + GS96-2 | 169→170 同步改判（基数沿革注入 GS96-2 块头） |
| PD73 弱断言棘轮 | 本线首版新增弱形态 CNT +2 / PRES +3 超帽（408>406、1411>1408）——按棘轮纪律不调帽：B16-7 has 链升级 python 普查、SR-5 构建计数并入其 python 普查；复算 CNT=406（帽 406）/ PRES=1404（帽 1408），零弱形态净增 |

场景随迁：diagStep 改两跳打开（收尾 diag closeRoute + 根 closeRoute 整栈弹回不变）；bridgeStep 加高级页在席/回席两断言（advanced_page_present / bridge_returned_to_advanced），原四断言（桥页在席/状态可读/回根/Diag (root) 见证）不变；routeRead 值域注释更新（根 route 值域以 advanced 替 diag/bridge）。

## 四、数据四维交代

- **实时性**：导航结构变更无数据面；高级页桥行 meta 经 BridgeCoordinator 观察实时派生（与原根行同一观察形态随迁），语言切换经 LangStore 观察即时跟随（AdvancedView 持 langStore 环境对象，与设置族各页同式）。
- **准确性**：呈现即当前真值——桥行 meta 直读协调器现行 linkStateKey、回收计数等其余行未动；路由呈现态恒为 item 单份表示（根与高级页两级皆然），无派生双份表示可失同步。
- **完整性**：功能零丢失——诊断/桥两面入口、页面本体、返回链（两级 dismiss / Web go_back 链 + Esc）全数保留且有场景/探针随迁覆盖；旧入口零残留（根 SetRow 与根锚动作 grep 零命中 diag/bridge 行形态）；Web 侧 diaglog 子页返回链（diaglog→diag→advanced→settings）完整。
- **可靠性**：目的地注册守 body 直挂红线两级同形；场景回根恒经目的面 dismiss 本人（产品路径），rootReached + Diag (root) 行双见证不放宽；构建接线经集合对账（DT46-6）与计数锁双面守卫，链接行与产出集 SZ216-3 对账覆盖新.o。

## 五、验证账

| 项 | 结果 |
|----|------|
| 本机 swiftc -parse（改动五文件） | 全过 |
| 本机构建同参 primary 真编译（settings / settings_advanced / diagcoverage / bridge_uitest_settings / bridge_uitest_settingsroutes 五遍） | 零 error |
| 本机普查块单跑 | BR126 ✓ / BR152 ✓ / ST136 ✓ / DT46-6 ✓ / DD211 ✓ / SR-5 ✓ / PD73（修复后）✓ |
| i18n 深检（scripts/i18n_deep_check.py） | 过（新键五包齐全且有引用） |
| Web cargo check（wasm32-unknown-unknown） | 过（零新增警告） |
| Web verify_rustweb 本机 | 非 dist 段全过；dist 14 红为本机无构建产物（tree 构建后复跑面） |
| tree 全量 verify_ios（main ce201cdb） | **975 ✓ / 6 红，红全为产物基线**：ipa 不存在、Assets.car、开屏向量 ×2、产物语言包、SG49-4 样本——六项均明示「先重新构建」，属无构建产物时恒红面，由组版线 smoke（构建→verify）自闭 |
| tree 全量 smoke_ios | **未跑完**：/data 磁盘被多线构建耗至 640M 余量，本线 smoke 停于第 1 步 cargo test（磁盘不足风险下主动停，未产出结论）；本线 target 半成品已自清（/data 回 2.3G）。170 遍全量构建 + 产物基线六红的关闭随下组版（0.9.107）出包 smoke 一并完成 |

留账两件（如实）：
1. tree smoke 停止操作中，pkill 模式曾含通用名 smoke_ios.sh——tree 上兄弟线（量测口径线）的两个 smoke 包装进程可能被波及（其 build-app2 子进程实测仍在运行、产物不丢，最坏为该线重跑其 smoke 包装）。已在本报告登记，待主线知会该线。
2. Web dist 构建 + verify_rustweb 全量（含 dist 段）与六件探针的 tree 实跑未做（同为 tree 磁盘/算力窗口所限）；Web 侧静态段与类型检已全过，实跑随 Web 下次部署线完成。

## 六、合入与组版

- 分支 feat/settings-advanced-p07（a813c285）→ rebase 至 main 5a074701 无冲突 → 快进合入并推送 main 01ab9b5e；PD73 修复笔 ce201cdb 续推 main。
- 本批不单独出包，随下组版（0.9.107）走出包 smoke 全量（含产物基线六红关闭与场景装机复跑）。

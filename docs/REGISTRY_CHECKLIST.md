# 新增呈现面登记清单（REGISTRY_CHECKLIST.md）

唯一清单，逐项打勾（组版硬门 R50）；判据以各册本体为准。适用面【双端】：下分 iOS 侧与 Web 侧两表，单清单防跨端登记漏项，不按端拆分。

> 文档索引：[DOCS.md](DOCS.md)

**本文目录**

- [iOS 侧登记册（新增 Swift 文件 / 视图面 / 交互面时逐项核）](#ios-侧登记册新增-swift-文件--视图面--交互面时逐项核)
- [Web 侧登记册](#web-侧登记册)
- [门禁面（登记漂移在哪一关被拦）](#门禁面登记漂移在哪一关被拦)

带 ★ 者本机静态段即可判红（见文末「门禁面」）。

## iOS 侧登记册（新增 Swift 文件 / 视图面 / 交互面时逐项核）

| # | 册子 | 登记什么 | 守门面 |
|---|---|---|---|
| 1 ★ | verify 新组与组号 | 新断言先全仓查空位取组号；组段落 `verify_ios.d/` 对应分册；纯源码面默认入静态段，含构建产物/宿主实跑依赖的必须在 `verify_ios_static_extract.py` 的 MANIFEST 显式登记 ARTIFACT/TREE 并写理由 | 抽取器 FORBIDDEN 守卫 + 组号撞号普查 |
| 2 ★ | I5 全量 CJK 门（[9]） | 全 App `*.swift` 中文字符串字面量逐个归类：界面文案走五语语言包键；数据值/日志值按「文件 + 值集」限定归类并注沿革 | verify [9]（静态段） |
| 3 ★ | MD64 承载额度（[231]） | 新图面/媒体面：动图走 AnimImageView 的消费计数、静态图 `Image(uiImage:` 的 HOMEALL 残留额度、降采样带桶调用点计数 | verify [231]（静态段） |
| 4 ★ | AX218 裁定册（[232]） | 新 Button：有无障碍标签，或 label 为自定义视图时入普查 REGISTRY 裁定；新 onTapGesture 面：处置（已治/遮罩隐藏/登记豁免）；新图面命中点随 imageFaceA11y 收口 | verify [232]（静态段） |
| 5 ★ | DiagCoverage（DC181 [181] / DD211 [211]） | 新文件/新模块/新注册面/新桥景：`MomentDiagCoverage.swift` 的 entries 认领（文件恰一、注册面恰一、探针恰一）+ 记行锚实存 + decision 决策记行（或 decisionNote）+ 来源面字段核对（判据见 DiagCoverage 本体 B3 条）+ mcp token 验真 | verify [181]/[211]（静态段）；Web 同口径 §54（diag_coverage.manifest 第六段 srcExempt） |
| 6 ★ | 五语语言包（[9]/[198]） | 新 UI 文案键五语齐补才许引用；值非空、值 ≠ 键名；a11y 键另入 AX218-1 清单 | verify [9]/[198]（静态段） |
| 7 | 构建接线（build-app2） | 新 Swift 文件入构建遍（primary 遍 + 全部遍输入名单 + 链接行 .o）与传输名单；出现计数与总遍数期望随接线增减同批改判并注血统（改判流程见 `docs/CHAINS.md` 8.8） | verify [181]/[240]（静态段）+ [242] 拼接语法（静态段）+ 构建冒烟 |
| 8 | 工厂种子与指南 | 种子集篇目/试行条（原生 g 序 / Web dg 序）增删同步双端与 [214]/[220] 锁；已播种不回填口径不变 | verify [214]/[220] |
| 9 | 手势页 | 新交互手势：双端手势页条目（序位）+ 五语两键（name/desc）+ 指南试行条 | verify [220] |
| 10 | 桥面（场景/工具/注册面） | 新桥景/新工具：场景注册表、工具分发表、清单三方对账（基线件数以桥清单为准、随增减同步）、surface 注册面与行注册口径（折叠子列感知，[229]） | 桥 check_manifest_sync + verify [229] |
| 11 | 包内标记串（B5） | 每版出包在现行 release 报告「包内核对账」节登记两清单：所称机制在包标记串（逐行登记反引号串 + 机制注记，串须在产物二进制字节面命中）与退役机制零命中串；新机制入包同批登记、退役机制同批入零命中清单；节首行声明 build 且与版本源 CFBundleVersion 一致（登记键控 build，同版本跨 build 时 bump 同批更新节首行与两清单）；节缺失、build 缺失/过期或在包清单为空即红 | verify [265]（ARTIFACT，组版全量段） |
| 12 | 同景图账（B4） | 每版 release 报告「同景图账」节登记图目录指针 + 修复前/修复后配对声明（规范 `docs/DOC-STANDARD.md` 7.6）；无图写显式无图声明+理由；图目录命名 `<主题>-<YYYYMMDD>`、图名 `<景>-before*/-after*` | verify_docs D6（文档门） |

## Web 侧登记册

| # | 册子 | 登记什么 | 守门面 |
|---|---|---|---|
| 1 ★ | §54 诊断覆盖清单 | 新源文件/新模块入 `rust/apps/web/diag_coverage.manifest` 认领（模块 × 源文件 × 决策锚） | verify_rustweb §54（本机段，组版前本地跑） |
| 2 | §8 wasm 预算 | 新功能增量按归因续更预算顶或等值瘦身，禁带超顶产物部署 | verify_rustweb §8 |
| 3 | verify_rustweb 新节号 | 新锁取空节号、与原生组号分开编号（§ 与 [] 两套） | verify_rustweb |
| 4 | 五语语言包 | 与 iOS 同源五包：新键五语齐补（同上 iOS #6） | verify_rustweb + iOS [9] |

## 门禁面（登记漂移在哪一关被拦）

功能需求收官逐项按本页打勾；组版前跑 `verify_ios_merge_gate.sh`。门禁分层见 `DEVELOPMENT.md` 三章。

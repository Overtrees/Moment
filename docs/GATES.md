# Moment 质量门与运维面（GATES.md）

四、质量门；五、运维面（节号与原 WORKFLOW 四/五章一致）。日常流见 `docs/WORKFLOW.md`，可复用链路见 `docs/CHAINS.md`。

> 文档索引：[DOCS.md](DOCS.md)

**本文目录**

- [四、质量门【iOS】](#四质量门ios)
- [五、运维面](#五运维面)


## 四、质量门【iOS】

> 定向入口见 3.3；Web 见 [`TESTING.md`](../TESTING.md)。

### 4.1 出包门：smoke_ios.sh

出包冒烟门判定见 `DEVELOPMENT.md` 三章（R24）。
本节只记流程：每次出包前跑 `smoke_ios.sh`，日志
`SMOKE ALL GREEN` 才出包，红了先修不发。四阶骨架
仍在，**默认不是「四阶全仓全绿」**：

四阶对应关系（默认收窄后）：

1. **cargo**：未改 `crates/core` / `storage` / `ffi` 则跳过；有改动只测
   对应 `-p moment-core` / `moment-storage` / `moment-ffi`，
   **不**默认 `cargo test --workspace`（勿让 web / gen-index 挡 iOS 出包）
2. **FFI 重建**：仅核心三包有改动时重建；纯 Swift / 资源出包可跳过
3. **编 ipa**（始终）：`build-app2.sh`
4. **verify**：始终跑产物组 ARTIFACT `[5]` `[8]` `[49]` `[233]`（清单在
   `verify_ios_static_extract.py`）；TREE 组（须宿主 swiftc 实跑）只跑与
   本批切片相关的组。切片口径对齐 `tests/run_ios_scenarios.sh`，映射写在
   `smoke_ios.sh` 的 `TREE_SLICE_MAP`

**回退旧四阶全量**（`cargo test --workspace` + 重建 FFI + ipa +
`verify_ios.sh` 全量）：显式 `--full`，或改到棵切面——壳
（`MomentApp.swift`）、编辑器架构（`MomentEditorView.swift` /
`MomentEditorModel.swift`）、`bindings/`、门禁脚本本身
（`smoke_ios.sh` / `verify_ios.sh` / `verify_ios.d/` /
`verify_ios_static_extract.py` / `verify_ios_select.sh` 等）。

```bash
bash rust/apps/ios/app/smoke_ios.sh                 # 默认 --from-diff
bash rust/apps/ios/app/smoke_ios.sh --full
bash rust/apps/ios/app/smoke_ios.sh --dry-run
bash rust/apps/ios/app/smoke_ios.sh md-bistate      # 点切片
```

按组跑走薄封装 `verify_ios_select.sh`（合读面逐字摘录），
**不**改 `verify_ios.sh` 无参全量口径，也不碰静态抽取 /
组版门。组版硬门仍全量静态段 + 文档门（约半分钟），出包时
默认不重跑那整段静态普查。

### 4.2 verify_ios.sh 分组速览

| 组 | 守什么 |
|---|---|
| [1] | 版本串三处一致（构建脚本 / 设置页 / 产物） |
| [2] | 工具链禁区零回潮（见 4.3） |
| [3] | FFI 契约：Swift 调用面在 bindings 中齐备 |
| [4] | 数据契约守卫（既定数据形态在位） |
| [5] | ipa 产物存在与完整性 |
| [6] | UniFFI checksum 双向核对（见 4.4） |
| [7] | 几何前提断言（数字依赖的结构前提） |
| [8] | 图标 / 开屏资源（Assets.car 路线） |
| [9] | 五语包完整性（与 Web 真源 md5 对账） |
| [10] 起 | 逐批修复的防回归断言（一批一组，只增不减；逐组守什么以脚本内组题为准） |

新一批落码若动了既有机制的前提，同步给对应组补断言；
新机制自带新组（编号顺延）。

### 4.3 工具链禁区（本工具链 + iOS 27.2 实证，verify [2] 守）

- `@State` 宏插件缺失 → 状态一律 ObservableObject
  （+ @StateObject 持有、显式 Binding）
- PhotosPicker / VideoPlayer 不可见 → PHPicker / AVPlayerViewController
- builder 式 `List { Section }` 构建即 trap → 用无 Section 的 List
  （2026-11-26 梯子实证：两崩页唯一共同构造即 List+Section，
  修饰符/数据/FFI 均无关；列表类一律 ScrollView+(Lazy)VStack）
- 导航：`navigationDestination(item:)` 要求 iOS 17+/Hashable，
  部署目标 17.0 仍一律用 `navigationDestination(isPresented:)`
  + 状态枚举 switch（含 nil 兜底 EmptyView）
- 转场：AnyTransition 的 .scale/.combined 在本工具链标 iOS 17+，
  用 .opacity/.move 基础型（move+opacity 组合经实证可编）
- WKWebViewConfiguration 无 allowsContentJavaScript 成员，JS 默认启用
- 部署目标 17.0；SwiftUI Text 拼接注意前景色口径

### 4.4 UniFFI checksum 坑（改 FFI 必读）

**导出函数的文档注释也计入 checksum。** 改 `crates/ffi`
导出面——哪怕只改注释——checksum 就变；只重建库不重生
绑定，真机首次 FFI 调用即在初始化断言闪退（实案见 `CHANGELOG.md`）。规矩：

1. 改导出面 → 重跑 bindgen 生成 Swift 绑定 → 回拷到
   `rust/apps/ios/bindings/`
2. 同步更新 ffi 契约测试里的 checksum 断言表
   （`crates/ffi/src/lib.rs` 的 `checksum_contract_
   matches_bindings`；项数以契约测试表为准、文档不另计）
3. verify [6] 双向核对通过才算完

UniFFI 改面重跑 bindgen（R37）判定：契约测试
checksum 断言 + verify 双向核对过。验证：
verify_ios [6]。

### 4.5 Diag 证据工作法

- Diag 分级接入判定细则见 `DEVELOPMENT.md` 一.2
  （R52）。日志记**结果侧量测**（耗时、计数、状态
  变迁），不记意图。
- 真机问题的第一证据面是用户导出的 Diag 日志与 .ips
  崩溃报告（存 `~/workspace/user/files/`，勿删）。判读
  顺序：先在日志里定位对应打点行，再回代码对机制。
- 结论分级口径见 `docs/LESSONS.md` 六章首（R26）。
- 交互类修复的验收面必须与失败面同级：手势 / 落焦类
  只有用户真机（或至少同引擎）结果算终判，无头 / 模拟
  通过只算参考。
- 单例纪律正文见 `DEVELOPMENT.md` 一.28（R38）。

### 4.6 判定门与 CI 假红登记册

每假红景登记机制类、根治状态、归属线与期限。注册表
`scripts/sim_scenes.tsv` 的 quarantine 列与本册同步：
quarantine 景的量测无结论只登记不判产品红（核心景除外）；
到期未根治须续登记并点名归属线，不得静默重跑凑绿。
分类账：`docs/reports/v1.3.md`。

> [!WARNING]
> 判定门（用户 2026-12-20 裁定）：判定结论只认 L1 全绿。
L1 集 = 模拟器景注册表 level=L1 的景 + core 烟雾景段
（B1′/B2′ 扫描同段）+ Web 探针 manifest level=L1 +
静态行为锁（verify_ios / verify_rustweb 等构建期锁）与
构建本身。L2/L3/NL 景与探针红只登记：失败入登记清单
（`sim-scene-failures.txt` / `sim-matrix-failures.txt` /
`NONL1-RED` 行）与 job summary，不判红、不触发重跑、
不挡提交与出包；登记后按本册纪律定性归类跟踪根治。
L1 景失败、L1/core 景量测无结论、未入注册表景失败
均判红。判定实现单点：iOS 认 `scripts/sim_ci_lib.sh`
的 l1_gate / matrix_gate / inconclusive_gate，Web 认
`tests/run_all_tests.sh` 与 `scripts/verify_live.py`
的等级判定；等级真源：景认 `scripts/sim_scenes.tsv`
level 列，探针认 `tests/l1_manifest.json` level 字段。
静态段按 diff 定向门控（用户 2026-12-22 裁定 CI
瘦身，取代全套复跑）：cargo test/构建/verify_rustweb
仅 rust/web 面命中跑，verify_docs 仅文档与版本源面、
bridge 测仅 bridge 面、verify ios static 仅 iOS 面；
Web 判定以部署后生产域端到端测试为准，CI 不复跑
本地已绿全套。提交判定认定向段绿，静态红在提交头
即暴露、不攒到组版；
提交后判定未跑景期间新需求可直接落码提交（R34），
定向景按新头单向跑。

定向选景（用户 2026-12-20 21:11 纠正口径）：判定只
定向跑改动消费方的景，判定输入为 diff→消费方景映射
（单点 `scripts/sim_consumer_scenes.sh` 认注册表
surfaces）；L1 为前提——改动触及 L1 核心面（映射命中
core/L1 景 surfaces）才跑对应核心景，不跑全清单，
核心景不恒跑；matrix（形态矩阵）仅改动触及形态/
布局面（matrix-* surfaces 命中）才跑，默认不跑，
定向判定按消费方映射选景与 job。全量 L1 轮（全部
L1 景 + 核心段 + matrix）仅在映射缺失（diff 不可判、
改动产品文件无景 surfaces 覆盖、判定基础设施变更）
或核心面全触及时跑；`full_matrix` 入参保留为手动
合流全矩阵。判定结论认本轮所跑 L1 集全绿；未被
映射选中的 L1 景本轮不跑、不记绿亦不记红，其覆盖
以映射账（surfaces 命中记录）为据，映射缺口以
REGISTRY-GAP 登记补映射。

判定加速（用户 2026-12-23 裁定）：判定轮合并单点
派发——并发组认 ref + 全部工作入参
（targets/audit/core/full_matrix/device）、不认
event，同分支同请求（push 与默认 dispatch、同入参
两线派发）只留最新一轮、旧头自动取消，不同拆分
组合不同组并行不互取消（冷 daemon 不变量，
hygiene 锁守键、负对照 selftest）；构建产物缓存复用——键锁
构建输入全集内容哈希与工具链标识（单点
`scripts/sim_build_cache.sh`，改源码/换工具链键必
变负对照锁），只认逐字命中、无部分命中，命中产物
树哈希对账不符硬失败；单景定因通道——
`workflow_dispatch` 的 `scene` 入参只跑注册表单景
供定因复跑，自成并发组不取消判定轮，**不替代 L1
整集判定门**，单景绿不记判定通过。Mac Spotlight
对照改显式 `mac_probe=true` 才跑，不再随判定
dispatch 顺带占机位。单 job 判定（2026-12-23
用户裁定）：托管 macOS 机位短缺、排队约 15 分钟
被系统取消，build 与 scenes 合并单 job 只排
一次队（构建步抽 `.github/actions/sim-build`
单点，audit/core 两段同 job 顺序跑、段间 uninstall
还原新鲜 app 数据等价态），判读口径不变；matrix
形态段显式另派（targets/full_matrix），push
触及形态面由 gate 步 MATRIX-REDISPATCH 警告
点名另派、不自动占三形态机位。静态锁 verify
[281]（含 needs 串联回潮负对照）。未获机位
自动有界重跑守望（2026-12-24 落地）：托管
macOS 机位短缺时判定 job 排队约 15 分钟未获
机位被系统取消（227 头两轮 51384062242 /
51389263168 均精确 15 分 05 秒、scenes-gate
cancelled、steps=0、runner_id=0，注解
"The job was not acquired by Runner of type
hosted"；timeout 只计运行期、并发组与标签
均已排除，取消机制在平台侧、YAML 内无参数
可延长排队）。守望 workflow
（`.github/workflows/ios-simulator-watchdog.yml`，
ubuntu、workflow_run 认 ios-simulator 终态）
把「人工发现取消→重派」抽签循环自动化且
有界：仅当存在未获机位形态 job
（conclusion=cancelled 且 steps=0 且
runner_id=0）且全轮无真红 job
（conclusion=failure 且 steps>0）时
rerun-failed-jobs（只重跑 failed/cancelled
job、成功 job 不重跑）；真红/景红绝不重跑、
不掩盖判定；run_attempt 上限 6 次封顶，
超限登记停派；旧头（head_sha 非分支现行头）
不重跑、只留最新头判定；整轮
conclusion=cancelled（并发取代/人工取消）
不触发守望。每次决策一行 WATCHDOG 决策行
（src=workflow_run + run/attempt/head 真值
+ decision）入守望日志。权限最小化：
actions: write（rerun 与 jobs 查询）+
contents: read（旧头判别），仅此 workflow。
静态锁 verify_gate_hygiene 守望不变量
（含删判别/放大上限/整轮 rerun/权限越界
负对照）。守望重跑不改变判定口径：L1 全绿
仍认判定轮终态，重跑 attempt 的景证据与
首轮同权，超限停派后判定欠账待人工处置。

判定派发前编译预检（2026-12-28 接入）：派判定轮前在
构建机串行令牌内跑 `scripts/sim_typecheck_preflight.sh`
——模拟器构建同款双 -D（sim 截图 + 桥测试）对 app
全集（除 widget appex 专属件）加 bindings 整模块
-typecheck，红即不派判定、先修后重跑，绿不作判定
证据、不替代 L1 门；每次运行决策行（时间/头哈希/
文件数/error 数/墙钟/结论）追加构建机
`~/ios-native/sim-typecheck-preflight.log`（保留最近
500 行）。覆盖边界：device 目标代 sim 目标（构建机无
sim SDK）、只 typecheck 不链接，链接/actool/SSU 收割/
sim 独有 API 不在覆盖内。评估留痕（防重开同题）：
2026-12-28 评 owngoal-dev/xcodebuild-linux-action-arm64
作真 Xcode 编译预检——其 Release 工具链为裁剪 Apple
Xcode 再分发、信任链全非官方且默认零校验，不采纳；
其唯一真价值 sim-only/桥测试编译红由本预检承接，
对照三格实证：绿基线 rc=0 158 秒、sim 面注入红
126 秒定位、桥面注入红 45 秒定位，且对照中当场拦下
当时头 `ede3a6bc` 的真语法红（权限页漏右括号）。
流程位置与派单口径见 `docs/WORKFLOW.md` 3.3。

合流门编译预检（2027-01-01 用户令补，锁 507）：
合流门 `verify_ios_merge_gate.sh` 第四格认
`scripts/compile_preflight.sh`，按 diff（缺省
origin/main...HEAD）定向分段：Rust 触及跑
`cargo check -p moment-<crate>`（验类型/借用，
不验 iOS 链接与运行时）；Swift 触及跑上段双 -D
typecheck（边界同上段）；build-app2/appex 件/
entitlements/ffi 触及跑 build-app2 快照全链构建
（验真编译+链接+appex 链接旗+FFI 指纹奇偶，
不验签名装机/图库注册/真机行为）。断言仍锁
行为、预检只锁能编过，绿不作判定证据。工具链
缺失且 diff 触面即红、转 tree 预检/CI 定向，
不假绿跳过。每段 900 秒超时记 STALL 决策行
（src=compile-gate，落构建机日志），停滞 15 分钟
升级报构成，进度报执行清单逐轮核。立项实证：
314 五轮、315 多轮构建试错（指纹过期/链接旗
写错/类型错误逐个爆），315 出包 2 小时 48 分，
编译链接此前不在门内。

x86Sim ubuntu 并行预判（2026-12-31 用户裁定常设
接入，workflow `.github/workflows/
x86sim-prejudge.yml`，流程口径见 WORKFLOW 3.3
预判段）：判定排队/作废或合入前筛时手动 dispatch，
每景一 ubuntu-24.04 job 并行，只认对应头 sim 构建
缓存逐字命中（缺供应红、不降级异头），tally 判据
与判定门通用门同口径（DONE fails=0、checks>0、
passes=checks）。**绿记预判绿、不替代 L1**；红先
放宽等待复跑、仍红回 CI 定因。评估留痕（防重开
同题）：等价性三格已证——同头同景 tally、组字、
像素与 macOS 判定一致；等待窗须放宽（景 401 秒级，
600 秒超时抖动红先复跑定因、不记产品红）。优化
四条已入 workflow：jc 预翻译缓存（525MB、boot 省
约 110 秒，manifest 版本/runtime 守卫带负对照）、
locale zh-Hans 预置、Darling 前置
`kernel.apparmor_restrict_unprivileged_userns=0`、
AppImage v0.23.0 手动钉版加官方 SHA256SUMS 校验
解包 AppRun（上游 action 已证坏、不用；权限
contents:read、无 secrets、无签名）。tree 本地
试装失败已回滚、扩容付费不走（用户裁定），预判只
走 ubuntu 云机、不占 tree 与 macOS 机位。未覆盖：
Duo 形态、帧账、真机组字等不由预判销账。升格
条件：多景多轮同头与 macOS 判定一致性账齐备后
另行裁定，升格前预判绿不进判定门、不挡合入与
出包。

假覆盖根治（一刀口径）：verdict=done 景判读不认
DONE 在位即绿。无专属判读块的景入 tally 名集
（`scripts/sim_ci_lib.sh` SIM_TALLY_GATE_SCENES，
L1 十三景 + L2/NL 八景），workflow 通用门认 DONE
tally 恒等（fails=0、checks>0、passes=checks，
缺失/不恒等显式红 DONE-TALLY-GATE-FAIL）；其余
L1 非 core 景入 SIM_TALLY_EXEMPT_L1，逐项以
workflow 专属判读块（真触摸序列/像素/Diag 对账）
判读。L1 非 core 全集 = tally 内 L1 十三 ∪ 豁免
集、两集不交，verify [280] 恒等锁；新 L1 非 core
景未登记任一集时通用门默认走 tally 判读。bridge
景旧 DONE code=ok 判读保留，tally 门兜底防零检查
假绿。截图景（verdict=screenshot）为证据图：
workflow 登记 EVIDENCE-ONLY 行、level 恒 NL，
不计覆盖、不记绿；覆盖账只认 verdict=done 且
判读在位的景。注册表行须有景 dispatch，无实现
孤儿行删除，不留名义覆盖。

| 景 | 机制类 | 根治状态 | 归属 | 期限 |
|---|---|---|---|---|
| kb-corner2-weather / -search-dark / -weather-dark | 景量测（量测文件缺失 cat 判红） | INCONCLUSIVE 分流已落地；量测文件生成链待景侧复核。线 B（2026-12-22）：kbTop 硬编 546 处置——景发布 keyboardLayoutGuide 实测 kbTop 入 audit（kb-corner2 kbTop= 行），kb_pixel_scan 认 audit 实测优先于 argv、账面 kbTopSrc 标源，workflow 六处 546 降无实测回落（yaml 归 C 线，字面删除待 C 线协调；home-search-hit/selftest 无景发布仍认 argv 回落）；2026-12-29 到期处置：量测文件生成链仍未复核、无连跑绿证据，三景 quarantine 续至 2027-01-05（注册表同步），NL 不判产品红、保留评估不变（锁键盘角量测面无等价行为锁） | line-ab | 2027-01-05 |
| home-grid-swipe | 景驱动（idb swipe 时序/重排动画期靶漂移） | 靶稳定窗+win 三试已落码（线 V）；横屏景判定 50704205256 GATE PASS（pass=10），待同头连跑确认 | line-ab | 2026-12-26 |
| home-grid-swipe-portrait / home-list-swipe / home-scroll-disc | 景驱动（竖屏 List 懒实例化首行帧与发布门落位、滚动判别 grid 相位 pan 未起） | 线 CS-①：发布稳定改容差式（漂移 ≤1pt 计稳定）+发布后漂移 >2pt 重发靶行、workflow 认末行，portrait 定向轮 50802782491 GATE PASS；list-swipe 景内竖屏自证重发（前景留横屏窗 wide=1 空等定因）、scroll-disc grid 相位落定门（帧+内容高稳定才发布）+驱动横屏映射轮试认 pan 账已落码，定向复证待协调线排期（账见 v1.4 线 CS-①） | line-ab | 2026-12-26 |
| bridge-export-probe 及 bridge-uitest-* | 探针判读（pdf_text/TOTAL 口径） | 判读改 TOTAL 行已落码（线 Y）；pdf_todo_* 三项已根治销账（线 CS-①b，复证 50831820215，账见 v1.4）；主项待同头连跑复证，注册表 quarantine line-y 同步在册，2026-12-22 核账无连跑证据不提前销账；2026-12-25 到期处置：pdf_todo_* 已根治销账（50831820215）不重开，bridge-uitest-md-dual-state 251 头 attempt8 实红（wrapped_in_place 未套用 actual=自检填充 1、selection_covers_source off=4 len=4 期望 len=2）、hashtag-pill 实红（ime_diag_commit_form missing，末行 hashtag derive）、cycles 同轮 106/106 PASS、export-probe 主项无同头连跑证据——四景+enter-split/crossline 同族 quarantine 续至 2026-12-29（注册表同步），卡点为行内套用未定因；hashtag commit-form 已定因根治（263 判定轮 51777925077：didChange 先清 wasComposing 致 flush commitTransition 恒 false，消费单点归 flush，锁[298]，待新头复证），下一步定向单景复跑对 Diag（slash sel reproject）定性，L1 景不入移除评估、保留 | line-y | 2026-12-29 |
| bg-color-hold | 景驱动（点按落空/量测队列） | 已根治（线 R：重试队首插入+稳定帧+120s 窗），观察期；注册表 quarantine 已摘（-），景红按 L1 判；2026-12-22 核账仓内无同头连跑 3 绿证据、亦无复发登记，到期按纪律处置不提前销账 | line-ab | 2026-12-25 |
| selfverify-*（dino/glass/landscape 像素判读） | 景判读（未落定采样） | 落定判读分流已落地；像素判读须认落定标记，待景侧补标记断言 | line-ab | 2026-12-25 |
| Duo hinge/display 通道 | 基础设施（display port） | INCONCLUSIVE 分流已落地（matrix 景无结论登记） | line-ab | 2026-12-25 |
| kb-slash-insert | 景驱动（kbTop=0 时点按） | 落定前置已由令牌窗覆盖，待复证 | line-ab | 2026-12-25 |
| caret-jump-head | 景判读（drift 步同拍读在飞落焦意图，与投递完成退役竞速） | 已根治（改锁落点结果+有界等落定），观察期（账见 v1.3）；注册表 quarantine 已摘（-），景红按 L1 判；2026-12-22 核账仓内无同头连跑 3 绿证据、亦无复发登记，到期按纪律处置不提前销账 | line-ab | 2026-12-25 |
| next-caret | 景驱动（合成 perform 旧 selector 零驱动假覆盖：45a33019 单识别器整替后 handleEditTap: 不存在，景 verdict 只认 DONE、无 sel 断言，L1 绿不证移位） | 已整替 idb HID 真 tap 握手（景发布实测帧坐标、tap1/tap2 selRel 移位断言、workflow 认 diag verdict=tap-place 达目标块数，静态锁 NC279），定向轮 51219936124 L1 PASS（8 块真 tap 移位、tap-place 判据（247 后改判）），同头连跑 3 绿口径未满不记根治销账 | line-ab | 2026-12-26 |
| linex-b | 景判读（1600 tick 循环全长超 wait_done 预算） | 末面完成即 flush 落 DONE、内联 verdict 认 DONE 分流、注册表预算 900s 已落码；注册表 quarantine 已摘（-），景红按 L1 判；余下连跑确认并入出包固定包（账见 v1.3），2026-12-22 核账仓内无连跑证据不提前销账 | line-ab | 2026-12-25 |
| matrix orient（iphone/ipad 横屏段） | 基础设施（hinge orient 瞬态失败被吞，景在错误方向跑误红产品） | orient_retry（3 次重试+截图像素宽高回读）+失败登记 INCONCLUSIVE 跳过该方向门禁已落码，待 matrix 定向轮复证 | line-ab | 2026-12-25 |
| matrix 子页过渡帧（settings/recycle 截图） | 景判读（景 ready 固定 settle 不等导航 push 与页头形态落定，慢 runner 截图读到过渡帧） | relaunch_subpage 等 SUBPAGE 决策行新行 align 认期望形态才截图扫描，未落定登记 INCONCLUSIVE 跳过该页门禁，已落码，待 matrix 定向轮复证 | line-ab | 2026-12-25 |
| scenes 步运行中可观测性 | 基础设施（运行中 job 日志 blob 未生成、sim-shot.log 仅终局上传，步内景进度外部不可见） | 2026-12-22 四轮全量/定向路 30–42 分钟未终态按有限尝试取消（50857819557/50866080098/50879030390/50888848965/50898694806），卡点景名均不可观测。长跑根源两层：①全量回退轮 47 景单步串行（directed 子集约 12 分钟、全量轮 35 分钟以上，步超时 105 分钟内但超处置先例）；②步内逐景进度与单景耗时外部不可见，停滞处置只能按总时长定性。机制方案（line-ab 立项，期限 2026-12-26）：景进度逐景回写 job summary（景名/耗时/结论），步内日志分段上传（每形态段一产物）；全量轮按景预算拆 scenes 步为 L1 审计段与核心段两步并行 job，单步景数上限入注册表预算列校验 | line-ab | 2026-12-26 |
| matrix 步时长超先例 | 基础设施（慢 runner/Duo 通道时延，步内进度不可观测同上） | 2026-12-22 50866080098 matrix 步 42 分钟未终态（先例上限 26.5 分钟），无单景卡死实证；按有限尝试定性收口（同头 scenes 真跑绿两轮、祖先头 matrix 已绿且产物在册），取消该路。根治随可观测性项一并（逐景进度回写后可定位慢景） | line-ab | 2026-12-26 |
| matrix DUO-UNFOLDED-LAND grid-cols | 基础设施（截图全黑 sim 显示未就绪 + audit 文件跨形态复用读到 folded 陈旧裁决） | 量测通道失效非产品列数红；2026-12-22 代码核账：matrix relaunch 未清 audit-md-<scene>.txt、cp_audit 认 DONE 即读，陈旧裁决风险仍在（unfolded 两腿认 w=951/669 特定行部分缓解，iphone 横/iPad/折叠腿无此门）；根治为 relaunch 前删 audit 或 cp_audit 认新行，待 line-ab 落码复证 | line-ab | 2026-12-26 |
| matrix SUBPAGE-CENTER duo-unfolded-land bridge+diag | 景判读（bridge 景第二跳 push 未落定即截图；diag 景环检测误认内容面圆环） | 线 CS-①：落定门在目标页 page= 决策行稳定后加双截图页头带像素稳定门（scripts/shot_stable_scan.py，决策行在 onAppear 记行证不了动画落定、175.3 定因）；matrix 定向轮 50802800023 matrix job success（账见 v1.4 线 CS-①）。2026-12-22 50888848965 部分产物复现 folded 段 rightsTop=175.3 FAIL×12（unfolded-land 段 189.3 PASS），线 CX 定性：期望 188 与产品 railTop 逐值一致、175.3 为过渡/未渲染帧签名。线 B 三候选逐一实证并机制整替（2026-12-22）：①稳定门截图无 display 参数——Duo 默认截图面无 LCD primary 名（workflow shot 恒带 shotarg 1/3、orient_retry 恒 --display=1 为旁证），视觉门在 Duo 上拍异面或失败；②截图失败回落行稳定放行——①的失败被吞成 settled，门恒空转；③冻结过渡帧像素自稳定——稳定性单独不算落定。整替：落定认三条件同过——截图面尺寸与决策行 win= 对账选面（默认→display1→display3 试拍认尺寸，subpage_shot_win）、页头带像素稳定（--win 对账）、内容锚（稳定帧过 rail_center_scan auto --subpage --expect，钮顶/钮心认产品令牌；phone-land/iphone-portrait 无锚面降 MEASURE 明示）；任一不满足等至预算耗尽登记 INCONCLUSIVE，失败绝不放行。合成对照 scripts/subpage_settle_test.py 4/4（冻结过渡锚拒/过渡后落定认 display1/全面失败不放行/异面 win 拒）；判定复证见 v1.4 线 B 节，同头连跑口径未满不记根治销账 | line-ab | 2026-12-26 |
| search-rotate hold2 | 景驱动（旋转后 idb 点按坐标陈旧；竖栏钮令牌推导 y 与实测差 168pt） | 线 CS-①：景逐 tick 重算重发 rottap、workflow 认末行；50802782491 定因钮列容器顶由根 ZStack 对齐决定、令牌式不可靠（景算 (784,118) vs 截图实测 (826,286)），横屏段改 AX 实测帧优先（axfind Search 钮帧）、景 x 认中心线令牌，定向复证待协调线排期（账见 v1.4 线 CS-①） | line-ab | 2026-12-26 |
| subpage-diaglog-backtap nav | 景驱动（SettingsNav init 预置 route=.advanced 在 sheet 呈现期未形成 push，高级面自检锚 90s 未注册；签名 backtap nav advanced=0 settings=1 → hits=0/5，#1359 两轮同签名） | 线 CS-①：景导航改经 settings.view openAdvanced 每 4s 重发，50802782491 实证 nav advanced=1/diag=1 导航通；同轮定因横屏腿 orient 后未重拉景致窗仍竖屏坐标，驱动改两腿 orient 后重拉景+首点补点、等退场窗 20s 已落码，定向复证待协调线排期（账见 v1.4 线 CS-①） | line-ab | 2026-12-26 |
| select-all-doc undo-restores-verbatim | L1 真红已定因根治（轮 51219936124 10 PASS/1 FAIL；诊断账实证删除前后 depth 恒 0、基线被认领推进——程序化 deleteBackward/剪切不经 shouldChange 文本馈入，漏斗捕获单单元差分无条件认领吞步） | 根治 f4a5cc18：基线馈入覆盖标记，无覆盖单单元文本变更由漏斗以基线补记返回点；单景定因通道轮 51249194166 PASS 12/12（post-delete depth=1、undo 逐字恢复、redo 再删），单景绿不替代 L1 整集判定，整集判定待新头轮，216 唯一未验格至整集绿才销 | undo 线 | 2026-12-26 |
| verify_ios_static 存量两红 | 静态门（PD73 弱断言超上限、wait_done 预算 35/36） | 非 CI 加速线 diff 面，交假覆盖线处置，棘轮只减不增 | 假覆盖线 | 2026-12-26 |
| 251 头 L1 红（轮 51610375058 attempt8，景步约 57 分钟、audit 43 景超 40 预算警告） | caret-anchor L1 三红 + select-all-doc L1 三红判红；atom-panel/audit-md-mix/imgtext-sheet-kb NL 红登记不判；bridge-uitest-md-dual-state/hashtag-pill L1 quarantine（line-y:2026-12-25）登记假红、期限今日到期须处置不静默延期 | 定性：compose-commit 景期望算术错（7665 误写 7633）假红已修景；compose-empty/collapse 产品真红（marked 单拍跳增多行、增量 needed 只加一行 tvH=71 caretH=2）已根治 needed 认跳增行数+锁；select-all card-scope/inline-atom-copy/paste 景假红（focusTV 绝对偏移 1 落游程首段、clipLen=6 认卡上段，inline-atom-end 同景 PASS 证产品范围对）已修景落点认段内偏移单点。NL 三红保留评估：均锁产品行为面（面板钳制/原子混排/图字键盘）保留、登记不重跑。existing-block PASS 但 ex-quote/ex-code frame-missing 两行假覆盖登记。attempt1–7 均 15 分钟排队取消零终态、有限尝试不重跑旧轮，新头定向复证 caret-anchor+select-all-doc | ci251 线 | 2026-12-26 |
| 252 头构建步红（轮 51647861235） | 景编译真红（非产品）：composeFoldNeeded 加 lines 第 4 参后 MomentSimCaretAnchor 旧调用 fn(100,80,24) 未更新，函数引用不吃默认参，CI sim 构建 error missing argument #4、景零运行；本地 build-app2 不含景文件故 exit 0 分叉 | 已修景两调用补 lines=1；新头判定复证 caret-anchor+select-all-doc，单景绿不替代 L1 整集 | ci252 线 | 2026-12-26 |
| 266 头冗余 dispatch 轮 51804463211 scenes-gate failure（2026-12-26 查日志定性） | 景判读（同头分叉） | 步7 跑满 37 audit+11 core 景 58 分 58 秒后 failure，非超时非挂死：45 PASS、3 FAIL，唯一 L1 判红 select-all-doc（24/26，menudel-word-delete/para-delete 两判 FAIL，与 263 同族 menudel 时序签名一致、card-scope-paste 已 PASS）；同头 eb9ff666 两轮 scenes-gate success（51804457431/51807484796），步8 自报 DIVERGENT-FALSE-CANDIDATE。按登记纪律不得凭同头分叉直接归假红，记假红候选、待定向轮定性，不重跑不挡包。另两红为 quarantine 既有登记复发：bridge-export-probe pdf_todo_geo/checked_glyph/unchecked_hollow（151/154，销账后同签名复发，12-29 到期处置一并定性）、bridge-uitest-md-dual-state wrapped_in_place/selection_covers_source 同 251 头签名。scrollopt（51735317972）与 d8c1ff3e（51726216175）旧头 failure 仍未定性未登记，存量尾巴不影响 266 | 主线 | 2026-12-29 |
| menudel/wrap-tap 景时序根治（2026-12-26，263/266 冗余/268 两轮同签名四度复发） | 景判据竞速定因 proven | menudel：base 认环境光标（focusTV caret=段内偏移 1 与视图重建/响应者重置竞速，base 0/1 漂移），268 轮 sig=粘换文字 实证 word 腿删错二字、para 腿 base+6 越界 on=false；waitUntil 超时静默放行掩盖未落定。根治 selectMenuDel 锚认段表起点+子串身份+选区落账回读+有界重锚，waitSettled 超时显式 FAIL（负对照锚漂移/真删失败必红）。wrap-tap：景首一次性坐标逐 tap 后漂移（268 plain 落 bold 面 opened bold/bold）、target2 逐 tick 刷行 366 次耗预算；根治逐序 fresh 坐标逐 tick 重算+命中回映身份验证+去重发布，workflow 认 fresh seq tap/补 tap。锁 [303]，CC298 同批改判注血统 | menudeltiming 线 | 2026-12-29 |
| rust-web 轮 51893130497（a03024f9）与 efaff4ac rust-web 轮 51891382483 双红（2026-12-26 定性） | 静态门真红（非产品行为）：verify ios static 步锁 [272] 硬编棘轮 OVER css_num 11>9，两轮同签名 | 定性：指南/MCP 合入新增 css 硬编超基线，269 bump a11877eb 已相对化（187px 字面改变量拼装）回基线；main 头 03f8763c rust-web 51894651379 success 复证，旧轮有限尝试关闭不重跑 | 主线 | 2026-12-26 |
| efaff4ac ios 轮 51891384551 scenes-gate 构建步红（2026-12-26 定性） | 景编译真红（非产品）：waitSettled 参数序尾随闭包绑 Int，sim-build 编译失败、景零运行 | a03024f9 cond 首参修正根治；main 头 03f8763c ios 51894651322 success 复证，旧轮有限尝试关闭不重跑 | 主线 | 2026-12-26 |
| a119c508 ios 轮 51881738650 scenes-gate failure（2026-12-26 定性） | 景判读假红候选：matrix 三段全 success，gate 唯一 L1 红 select-all-doc menudel 24/26 同签名（与 263/266 冗余/268 轮四度复发同族），wrap-tap 同轮 PASS | menudel 时序根治已合入（锁 [303]→[307]，见上行）；main 头 ios 51894651322 success，旧轮有限尝试关闭不重跑，不记假红销账、待新头整集连跑口径 | 主线 | 2026-12-29 |
| 270 定版合入三红（2026-12-26 定性根治） | 构建配套/静态门真红+锁面过期假红 | iOS a4eee9b6 轮 51929921870 scenes-gate 构建步红：主编译过、AppIntents 元数据抽取单编缺三 Intent 引用桩（桩双副本漂移，真机链已补 sim 链漏同步），桩抽单源 scripts/appintents_stubs.swift 双链共读根治；Web 合入静态红：guide 内联样式/清单未认领/§72·GM220 锁认旧行表位置（行表已抽 GESTURE_ROWS 单源）/五语旧名回潮/wasm 超预算，逐项根治或锁随单源改判，预算按合入实测重定；rust-web f1b76bac 轮 success，ios 判定新头轮并行 | 主线 | 2026-12-29 |
| 268 头判定轮 51877251692 scenes-gate failure（2026-12-26 定性，约 79 分钟，matrix/spotlight skipped） | 景时序假红两景判红，quarantine 两景登记复发 | 跑满 37 audit+11 core：L1-GATE RED 仅 wrap-tap-real（expect hashtag/plain/bold/plain，opened bold/bold，595s 重试 tap 落点漂移、plain 腿未落账）与 select-all-doc（24/26，menudel-word/para 两判 FAIL，与 263/266 冗余轮同签名第三次复发，card-scope 等余判 PASS）；268 diff（滚动恢复平铺/focus-tagscan 记行/长帧诊断）未触两景产品面，同族面景（mark-tap-real/atom-tap-real/dual-state-cycles）同轮 PASS。另 bridge-export-probe pdf_todo_checked/unchecked no-rows（151/154）与 bridge-uitest-md-dual-state wrapped_in_place/selection_covers_source（46/49）为 quarantine 既有签名复发，12-29 到期处置。处置：两 L1 红记景时序假红不挡 268（用户已裁定并行出包），select-all menudel 三度复发升定向根治候选（waitUntil 窗/pendingCaret 竞速再查），wrap-tap tap 坐标新鲜度同批；不重跑整轮 | 主线 | 2026-12-29 |
| 272 头 dispatch 轮 51975563043 scenes-gate failure（2026-12-27 查日志+产物图定性收口） | 景判读假红（内容未落定截图）+判定路由缺陷 | 同头 63677c20 push 轮 51975522824 success；两轮同两红：bridge-export-probe pdf_todo 三项 quarantine line-y:2026-12-29 登记、recycle NL core-ready-timeout 登记，L1-GATE 均 PASS。dispatch 独有红为 RECYCLE-ACTIONS FAIL（select/confirm 底带边缘均 0，push 轮 select_edges=1807 PASS）：产物两图 md5 逐字相同、仅返回钮纯页底空页（launch_content_scan nonbg frac=0.0001），ready 只认驻留+窗帧稳定无内容锚、截图先于内容落定，产品面无证据红。根治落码：recycle 两态截图后认 launch 内容扫描、纯底色有界重截（耗尽记 core-content-empty 入账本），扫描失败改 scene_fail_record 入账本认 l1_gate 分流（旧 exit 1 绕判定门致 L1-GATE PASS 后整步仍红），锁 [339]。不重跑旧轮、不挡包；新头判定轮复证 | 主线 | 2026-12-29 |
| 旧头 queued 轮两件（2026-12-27 收口） | GitHub 侧空记录/已取消 | bgqueue 51907608266（feat/bg-queue-shortcuts 331ced24，零 job 约 1060 分钟）经典 PAT 通道 cancel 返回 202、终态 completed/cancelled，销账。subpage-b 51961776333（feat/subpage-dual-b 4de4dd20，attempt 2、零 job 约 560 分钟）cancel 与 force-cancel 均 409「Cannot cancel a workflow re-run that has not yet queued」，updated_at 停 2026-12-26T15:35:00Z，定性 GitHub 侧 re-run 未入队空记录：不占机位、不阻塞新头（同刻 queued 仅此一件、in_progress 0），不再逐轮催办，待平台自行回收或分支删除时随删。经典 PAT 通道实测可用（/user 200、scope 含 repo+workflow），进度报「PAT 401」非此通道、旧账作废 | 主线 | - |
| 存量登记核现状（2026-12-27） | 登记齐备/出处缺失分列 | quarantine 六景（bridge-export-probe/dual-state/cycles/hashtag-pill/enter-split/crossline）注册表 line-y:2026-12-29 与本册同步、到期处置纪律在册，齐备。ui-polish matrix 待另派：matrix 显式另派机制在册（MATRIX-REDISPATCH 警告点名、不自动占机位），272 dispatch matrix 三形态已 success，余形态面随下批触及面另派，不单独催。锁 309 归属：CC309 在 main（verify_ios.d/44-g309.sh，扩展五组重组锁），CC308 同在 main（43-g308.sh）；两锁为源码结构文本锁带负对照声明，假绿指控无日志证据、按文本锁棘轮存量随硬编判据审计处置，不新开线。diaglink+aiorch G9 bridge relay 步红：仓内 grep 零命中、近 30 failure 轮无对应分支/轮号，出处（run id）缺失无法定性，登记待补 run id 后再处置、不逐轮重复报 | 主线 | 2026-12-29 |

| 32fe4aa6 ios 轮 52064717786 scenes-gate sim-build 红 3 错（2026-12-27 定因根治） | 构建配套真红（非产品）：AppIntents 元数据抽取单编桩漏 locked/sourcedTitle（IOS27:344/477/624），主编译全集与缓存键均无恙；270 桩漂移同型第二度 | 桩补两成员签名镜像真身；静态对账锁 check_appintents_stub_parity.py+verify [345] 入 CI 静态段，漏补桩静态门即红；本机同参复现 3 错、修复后桩单编 exit 0，待新头判定轮复证 | 主线 | 2026-12-29 |
| 23b13fa7 rust 轮 verify_ios_static 抽取红（2026-12-27 定因根治） | 静态门真红（非产品）：组号撞号 [342]×2（宿主 API 一期 iOS 先到保号、推送开关后到）+[344]×3（锁定桥保号、锁定遮蔽、扩展融合），抽取器 duplicate group numbers [342, 344] 失败、静态段整体未跑 | 后到组顺延现最大组号 [345] 之后：推送开关 [342]→[346]（76-g346）、锁定遮蔽 [344]→[347]、扩展融合 [344]→[348]（78-g344-g348），文件/echo/标识/文档引用同批改齐注血统、断言内容不变；本地 verify_ios_static 复证见提交账，待新头判定轮复证 | 主线 | 2026-12-29 |
| 275 封包红族与 276 未出包（2026-12-27 登记） | 构建配套/静态门真红连串（非单点产品红）：build 名单转义引号与同行重复、链接名单漏 pluginai/aiui 两 .o、AppIntents 抽取桩漏 TriggerScheduler/RunPluginTriggerIntent、配置锁撞号顺延 372、rustweb 体积预算与 §151 硬编计数；宿主二三期已合入 main 随 276 | 逐项根治已落码（static 整档绿、conformance 1173 绿负对照恰红，见提交账）；**276 未出包**（源码 build 仍 275），L1 判定终态与真机终判未取得前不记出包、不记已验；判定卡死三型与守望口径见本节上文、教训 `docs/LESSONS-THEMES.md` 98–103 | 主线 | 2026-12-29 |

| 276 头判定轮 52121769192（2026-12-27 取消重派定性） | 景步长跑非卡死+景判读假红 | attempt1 景步 58 分钟未终态被误判卡死取消：日志实证 45 景逐个 PASS 稳步推进，慢因选景 fallback-full-l1（bump/docs diff 空选景回落全量 37 audit+11 core，非定向集）；attempt2 跑满 failure：唯一 L1-GATE RED recycle-select core-content-empty（纯底四截 frac 恒 0.0001）+recycle-actions-fail，bridge-export-probe/dual-state quarantine line-y:2026-12-29 登记不判，recycle NL ready-timeout 登记。根治：内容空重试中途重拉 app 一次（CORE-CONTENT-RELAUNCH，锁[339]同批），判据不降；新头定向轮 52143559438 复证红续定性：relaunch 后落定超时 120s（ready 空）+底栏 edges=0——种子非幂等，每拉再软删 6 篇耗尽 memos，落定门恒等放弃导航；根治种子补齐到 6 篇幂等、偏移绝对时刻、落定门认待删非空（锁[339]同批，e8edbbbd）；push 复证轮 52148967583 scenes-gate success（2026-12-28 02:49 CST）选景不含 recycle 两态，不作 recycle 销账；定向 dispatch 轮 52163782323（core=recycle-confirm,recycle-select）2026-12-28 05:10 CST completed/success，recycle 定向复证销账。模拟器层绿不等于真机终判，真机未报不记通过 | 主线 | 2026-12-29 |

| quarantine 六景到期处置+CI/体积/relay 核（2026-12-28 线C） | 六景 L1 不入移除评估；276 轮 bridge-export-probe/dual-state 同签名复发、hashtag 根治待新头复证，无同头连跑 3 绿，不得恢复判红亦不得删除 | 处置结论：六景（export-probe/dual-state/cycles/hashtag-pill/enter-split/crossline）quarantine 续至 2027-01-05（注册表同步），下一步 ios 机位空出后定向单景复跑对 Diag 定性（dual-state 行内套用、export pdf_todo 复发），连跑 3 绿才摘。另核：verify_ios.sh 分段 glob [0-9][0-9] 漏载 101–113 三位数段（锁373–395 全量版不跑、静态版读全集不受影响）已根治任意位前缀+数值序+source/目录集合对账（合成负对照旧 glob 漏 101/113、新认全集、非数字前缀计数不等判红）；relay 线上 59 件缺 plugin_config_get/plugins_list 已部署同步至 61/61/61（worker 测 35/35）；dist/wasm 超预算处置见 verify_rustweb §8 账（lang 压缩一比一+wasm 归因改判）。HEAD rust-web 红为 verify ios static 多锁（线A/B 面）、ios-simulator 排队未终态，compose-real 首跑待 caret-anchor 选景轮实证 | 线C | 2027-01-05 |

| 286 头 c70c8a6f L1 判定 RED+静态 15 红（2026-12-29 登记） | ios-simulator L1 判定 failure：L1 两景判红（景名/run 号仓内无据，待主线补日志定性，不凭分叉归假红）；静态段 15 红待处置（287 各线清账中，W10 全量 static 仅剩 398、随 input-selftest 1.1.1 重签绿） | 286 已交付、真机终判未报，L1 未过不记已过（CONTEXT 同口径）。cdfa6672 头判定 success 不销账：success 轮选景/覆盖与 c70 红两景未对账，同头连跑 3 绿口径未满，两景登记保留待定向复跑定性；静态 15 红以 287 头全量 static 复跑终态销账，不以单锁绿替代。下一步：主线补 c70 轮 run 号与两景名→定向单景复跑对 Diag 定性 | 主线 | 2027-01-05 |

| wave0-proto 单景两轮 INCONCLUSIVE（52658873824/52665817009，2026-12-30 定因修复） | 景配套（runner 起账后首个等待点超量测窗 600s、无逐段落盘，量测文件只剩起账行判 measure-missing；各 wait 本有界总和约 240s，超窗认主线程挂死致 main 队列定时器全停） | runner 每子项 begin/endPhase 带 t= 秒戳 note 逐段 flush+主队列心跳、wait 超时记 wait-timeout 行继续既有链、后台看门狗 480s 收尾 DONE-FAIL（phase 一行定责，finish 幂等不覆写）；workflow 就绪（起账 note/SIM_READY_BUDGET）与量测（DONE/scene_budget 600）分账，就绪超时不烧量测窗；锁 [427] 逐段腿+逐腿抽除负对照。L2 登记不挡包，单景 dispatch 复证八组判读待跑、未绿不销账 | wave0-proto 景配套线 | 2027-01-06 |

登记纪律：

- 新假红景先入册再隔离：机制类以日志证据定性（失败步+
  断言名+日志行），不得凭同头分叉直接归假红（产品竞态
  同头亦分叉，须定向轮定性）。
- 保留评估（用户 2026-12-20 裁定）：L2/L3/NL 非产品面红
  登记时同步评估该探针/景保留必要性，评估结论（保留/
  移除+依据）入登记行或本节评估账。评估口径：锁产品
  行为决策且同面无等价行为锁在位才保留；锁环境量测
  （runner 帧时/时序常数）、锁实现形态、或同面行为锁
  已承接的，移除判定面（探针/景判定或子判定），量测
  本身有诊断价值的降为留痕（只记数不出判定）；移除后
  行为锁在位须可指认（静态锁编号或保留景/探针）。
  L1 景与 B1′/B2′ 扫描面不入移除评估（只登记根治）。
  到期复评：续登记时重做保留评估，不默认保留。
- 根治记账：同头连跑 3 次定向轮全绿才记根治；假红率以
  近 60 轮为基线、根治后新 30 轮对比回报。
- 到期处置：根治则删 quarantine 并销账；未根治则续期限
  并写明卡点与下一步，不静默延期。

保留评估结论（逐项账见 `docs/reports/v1.4.md` 线 CC/CS-①/BU2 与线 B 节）：已移除 search-rotate framesGate 帧时门（锁 runner 帧抖动、非产品行为，帧账降留痕，行为锁在位）；其余在册项保留——L1 景与 B1′/B2′ 扫描面不入移除评估，行为锁唯一覆盖面（home-grid-swipe、bridge-export-probe pdf_todo_*、subpage-diaglog-backtap、selfverify 族等）与判定完整性机制（Duo 通道、matrix orient/过渡帧/audit 隔离/TWOCOL 量测族）根治后销账。到期续登记时重做评估，不默认保留。

旧轮定性收口（2026-12-23 按判定门新规盘点当日 failure/cancelled 共 67 轮，旧轮不重跑、只留最新头判定）：

| 类 | 轮（头） | 定性与处置 |
|---|---|---|
| 基础设施取消·零运行 | 51324090636（ec40425e，scenes-gate cancelled 零步骤）、51280581335 与 51276398948（17566eb3，零 job）、51290338884/51287214593/51283952706/51283931447/51280645889/51276450474/51261374532/51254472004/51250880582/51238498632/51227418379（failure 结论但实跑 job 全 cancelled 零步骤）；cancelled 结论 29 轮：51316196540、51314742357、51297496734、51292151821、51276904085、51276848068、51276455096、51274831916、51272262358、51271888964、51271070650、51261330062、51254426222、51254421351、51252139312、51245040309、51243419215、51243409699、51242548832、51242490746、51242396039、51240191776、51239957836、51231770497、51227411800、51224386329、51224327604、51222229685、51220973953 | 机位排队取消/新头取代，景零运行或未跑完，不记产品红、不重跑；219 头 L1 判定无终态，待 220 新头整集判定取代 |
| 静态段红·已被后续提交处置 | verify ios static：51314742525（66589985）、51314069781（40d85845）、51297496524（453601dc）、51243409704（f4a5cc18）、51242490774（bbcbbc49）、51229435450（7a9abbff）、51227411770（f5828cb5）；verify rustweb：51307556414（3b416d29）、51288462486（0482acfb）、51283127361（3e3e50c3）、51271286769（0f9d7be9）、51269541340（6e7b5df8）、51266157097（5015dd28）、51259969677（4af97e7e）、51251640094（336ea974）；gate hygiene：51239652281（11333682）、51239474732（ebefb5bf）、51238498740（d37cacf1） | 中间头静态锁/门禁真红，均已由同日后续提交逐项根治（bb0f7a65 静态连红四因、d3e74012 hygiene、17566eb3 §128、0f9d7be9 §32/§38/§109、5dda9953 锁同步等），现行头 ec40425e Web 轮 51324090331 success、本地 verify_ios ALL PASS；旧轮不重跑 |
| 景步 L1 红·已处置待新头整集判定 | 51219936124（6871c299，select-all-doc undo 真红，根治 f4a5cc18，见上表登记行）、51229435432（7a9abbff）、51249770206（f4a5cc18）、51258795149（0dc76537）、51299401373（5dda9953，enter-caret/caret-anchor/mark-tap-real 红）、51314069833（40d85845，构建步红：MomentSimCaretAnchor 插值语法） | tally/atom-all/slashseq 类已由 7a9abbff 假覆盖根治与 bbcbbc49 tally 实账处置；caret 三景判据根治 40d85845、插值语法修 66589985；bridge-export-probe 红在 quarantine 登记内（line-y，期限 2026-12-25，保留评估见上）；单景/定向绿不替代整集，L1 整集判定待 220 新头轮，旧轮不重跑 |
---

## 五、运维面

### 5.1 热更新指令通道（原生 App）

用途：极端问题（闪退类）不靠重装新 ipa，靠下次启动拉取
的运维指令热修（跳步 / 降级 / 强制安全模式）。指令文件
`ops.json`，**字段白名单只有两个**：`disableSteps`
（启动步名数组）、`forceSafeMode`（布尔）。核心数据步
（开库 / 读数据）不设 guard 点，不可被指令跳过。
救援与热更新基线（R32）判定：部署基线含救援层；
ops.json 字段 ⊆ {disableSteps, forceSafeMode}。
验证：部署对账；ops 字段核查。

双源（App 端端点常量在 `MomentOps.swift`）：

| 源 | 地址 | 改法 |
|---|---|---|
| 主源 Cloudflare Worker「moment-ops」 | https://moment-ops.overtrees.workers.dev/ops.json | 改 Worker 脚本内的 OPS 常量后重新部署（见下） |
| 备源 GitHub Pages（仓 `Overtrees/moment-ops`） | https://overtrees.github.io/moment-ops/ops.json | 改仓内 ops.json 并推送（Pages 约 10 分钟缓存，App 拉取带时间戳参数绕过） |

主源改法：

1. 编辑 `~/workspace/tree-sync/moment-ops-worker.js`
   顶部的 `OPS` 常量（只动白名单字段）。
2. 用 Cloudflare helper 部署（经典 `addEventListener`
   格式——helper 的 workers put 不收 `export default`
   模块格式，写错会报 10021）：

   ```bash
   python3 ~/workspace/custom-connectors/custom.cloudflare/bin/cf.py \
     workers put --account <Overtrees 账号 id> --name moment-ops \
       --file ~/workspace/tree-sync/moment-ops-worker.js
   ```

   账号 id 用 `cf.py accounts` 查（Worker 在 Overtrees
   账号下，不在个人账号下）。
3. Worker 响应带 `Cache-Control: no-store`，部署即生效。

App 侧消费：启动判定消费缓存指令（forceSafeMode /
disableSteps），联网刷新在主页加载后后台进行；每次成功
拉取在 Diag 记一行
`OPS directives fetched src=<worker|github> steps=<n> forceSafe=<0|1>`——
运维时先查这行确认指令到达。

> 备源走 GitHub Pages，不用 Cloudflare Pages 直传。

### 5.2 救援 / 安全模式

- 原生：启动步进集中定义在 `MomentLaunch.swift`
  （LaunchStep + 哨兵文件 launch-sentinel.json 原子直写）；
  连续启动未完成达阈值 → 下次启动进安全模式，救援页
  （`MomentRescue.swift`）只依赖 Diag 与文件元数据，可
  导出诊断 / 尝试正常启动 / 检查热修复。规格与后续
  R2 / R3（只读开库、看门狗等）在
  `docs/reports/v0.9.md`。
- Web：救援层内联在 `rust/apps/web/index.html`（加载快照、
  12 秒看门狗、`?rescue=1` 直达面板；修复动作只注销 SW
  与清 Cache Storage，**绝不动 IndexedDB / OPFS 站点
  数据**）。每次 Web 部署的基线都含救援层，不得破坏
  其独立性（R32）；站点数据纪律见 `DEVELOPMENT.md`
  二章（R45）。

### 5.3 Web 生产部署

部署判据（R30）：构建 `bash rust/apps/web/build.sh`；
部署走仓内 Cloudflare Pages API 部署器
`scripts/deploy_api.py`（单源；仓外副本已标注退役，
勿再用）。部署两步：归档显式步（dist 原样落
`~/workspace/moment-releases/<戳>`）+ 部署器部署，
再以仓内 `python3 scripts/verify_live.py --stamp <戳>`
核对 **LIVE == ARCHIVE**（index 剥 config 逐字节、
其余文件 md5、sw VERSION、天气 key 仓外核值、部署
必跑档探针、已知红基线对账）为完成判据，不靠业务
接口猜测部署状态；退出码不被管道掩盖、部署后核
线上实读。生产域浏览器探针经 `scripts/launch.mjs`
（`MOMENT_PROXY`/`MOMENT_CDP_URL`）或云浏览器等价
路径；本机 Chromium 出网受限，自服务探针 live
模式 SKIP-LIVE 明示、不假报线上 PASS。天气 key
注入见 2.5（R31），救援层基线见 5.2（R32）。
判定：verify_live.py 全等才算部署完成。验证：
scripts/verify_live.py。生产戳记在 CONTEXT.md
「当前状态」节与 CHANGELOG「Rust 版生产里程碑」节。

**部署后自验（Web 真机面分工）**：以云端浏览器端到端与
app 内置浏览器实跑结果为准，能自验的验完再报；只有实在
特殊的真机独有面（如真软键盘组字候选、PWA/无痕模式）
才提示用户真机复测，不整批把 Web 余项推给用户。

### 5.4 App 内 MCP 桥

中继 moment-bridge.overtrees.workers.dev；能力位（scopes）**read + write +
ops**（配对时在 App 内勾选，read 恒开）。凭据口径见文首与 2.4。
方案与落码见 `docs/archive/bridge.md`；
日常操作与排障以连接器 doc 为准
（`~/workspace/custom-connectors/custom.moment-bridge/CONNECTOR.md`），
中继部署法与坑见 ios-dev-linux 技能
`references/mcp-bridge-relay.md`，此处只记验活口径。

在线条件：**桥只在 App 前台时在线**——后台挂起即
断连属设计行为，后台时段的 app_offline 不作失败
结论；Diag 读取与场景驱动须趁 App 在前台时跑。

验活：

```bash
python3 ~/workspace/custom-connectors/custom.moment-bridge/bin/client.py list-tools
python3 ~/workspace/custom-connectors/custom.moment-bridge/bin/client.py call-tool \
  --name bridge_status --arguments-file <含 {} 的 json 文件>
```

`bridge_status` 每次会话先打，核对清单哈希与端内
一致；`app_state` / `diag_tail` 可回真机数据。

桥景调用法见 `TESTING.md` 三节桥景清单；`export_probe` 项数以桥清单实查为准，每版装机后全项跑（见 8.6）。

---

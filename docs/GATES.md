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
| [2] | 工具链禁区零回潮（见 `DEVELOPMENT.md` 一.34） |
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
方案与落码见 `docs/archive/bridge-gates-deploy-history.md`；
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

桥景调用法：日常入口 `bash tests/run_ios_scenarios.sh
<切片…>`（`--from-diff` 按改动文件选，`--list` 列切片，
`--dry-run` 只打印），只跑改动点与联动消费方，不日常跑
`export_probe` 全项；分层口径真源在 `DEVELOPMENT.md`
三章。真机桥 App 须前台，UITest 景走 `uitest_run`
dryRun 取 actionToken（60 秒有效）→ 带 token 实跑 →
`uitest_get_result`；scenarios 景走 `scenarios_run` /
`scenarios_get_result`，两类结果通道勿混。
`snapshot_restore_drill` 须显式 `armRestore: true`。
`slash_menu_flow` 已由 `md_dual_state` /
`md_dual_state_cycles` 代替，日常不再点该旧名。诊断日志
覆盖（`diag_tail` / 普查锁）是定位取证与静态契约，不是
冒烟入口。装机后收口固定包清单见 `docs/CHAINS.md` 8.6，
交付前先桥上打开编辑页；`export_probe` 项数以桥清单
实查为准，每版装机后全项跑（见 8.6）。

---

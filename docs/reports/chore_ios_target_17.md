# iOS deployment target 抬 17 + 兼容支退役 — chore_ios_target_17（中段报告）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 任务来源：用户 2026-11-30 裁定「把 iOS 最低版本抬到 17，退役回退支」（0.9.78 组版笔 9fb6bd9 留裁项）。
- 基线：main `9a0e252`（0.9.78）。worktree `~/workspace/Moment-target17`，分支 `chore/ios-target-17`。
- **状态：非设置面全部落码收官；设置面（MomentSettings.swift 的 SettingsDestinationModifier 双形 + verify BR126 改判）按主线急令冻结**——用户实报 0.9.78 设置页几乎所有选项点击无反应，急线 `fix/settings-tap-dead` 正在排查、重点嫌疑正是该双形。本报告 §五为冻结清单与衔接预案，等急线定因后由主线知会再落。
- 行为等价口径：现行设备 iOS 27 恒走各当代面/新式分支，本批退役的皆为 target 17 下恒真/恒假的死支，呈现逐值不变。类型面终验随下一组版 tree 冒烟构建段（本机仅 swiftc -parse，同 flushNow 门口径）。

## 一、已落提交（5 笔）

| 提交 | 内容 |
|---|---|
| `68de17c` | 构建面部署目标 16.0 → 17.0 全量改指 + verify 部署目标锁（首版形态） |
| `4d88266` | FontFactory trait 覆盖可用性门退役 + SplashHost 注释改指 |
| `7390fcf` | 权限面可用性双代退役（mic/EventKit/liveStatus）+ PC44-2/3 改判 |
| `03ada04` | LiveOps 可用性门全组退役（16.1/16.2）+ B38-2 改判 |
| `dc43768` | 部署目标锁改派生普查形态（PD73 存量零增量，见 §四） |

## 二、target 钉值普查账与改指（构建/锁面）

全仓无 Xcode 工程、无 `IPHONEOS_DEPLOYMENT_TARGET`；钉值全在 shell 构建脚本。共 **16 处**，已全改 17.0、grep 零残留：

| 文件 | 处数 | 形态 |
|---|---|---|
| `rust/apps/ios/app/build-app2.sh` | 6 | `-target arm64-apple-ios16.0` ×4（COMMON/stub/主链接/小组件链接）、Info.plist heredoc `MinimumOSVersion`、accord `--minimum-deployment-target` |
| `rust/apps/ios/app/smoke_ios.sh` | 1 | CC 导出 `-target` |
| `rust/apps/ios/build-app.sh` | 1 | `-target`（旧构建脚本，同口径改指） |
| `rust/apps/ios/build-ipa.sh` | 4 | `-target` ×2、`MinimumOSVersion`、pack-ipa `--min-os` |
| `rust/apps/ios/spike/build-spike.sh` | 4 | `-target` ×3、`MinimumOSVersion` |

- `MomentLiveOpsWidget-Info.plist` 无 MinimumOSVersion 键，无可改（appex 目标由构建 -target 决定）。
- verify 锁面：SDK 单点锁注释的钉值沿革改指；**新增部署目标锁**（[2] 组内、SDK 锁后）：五脚本 ios16 四形态零残留 + build-app2/smoke 的 `-target ios17.0` 在位，回潮即红。
- 仓外登记（未动）：技能 `ios-dev-linux/scripts/pack-ipa.py` 的 `min_os` 参数默认仍 `"16.0"`——仓内唯一调用点（build-ipa.sh）已显式传 `--min-os 17.0`，默认值不生效；技能侧默认值是否同步抬 17 归技能维护面，本批不动。

## 三、可用性分支普查账（Swift，共 25 处）

判据：target 17 下恒真/恒假、且仅为 ≤16 兼容存在的分支整组退役；编译面判据与无关当前 API 保留列账（§六）。**已退役 24 处，冻结 1 处**（Settings 的 17.0 门，§五）。

| 文件 | 处数 | 处置 |
|---|---|---|
| MomentFontFactory.swift | 1（iOS 17.0） | traitOverrideSink 解包直写；注释沿革改判（原「17 前静默缺席」口径退役）。TS95-1 `traitOverrides` 计数恒 1 不受影响 |
| MomentPermissions.swift | 6（17.0 ×5、16.1 ×1） | 麦克风读面/请求面只留 AVAudioApplication 当代面（AVAudioSession 旧代删）；日历/提醒只留 `requestFullAccess*`（`requestAccess(to:)` 旧式删）；EventKit `writeOnly` 判读去复合可用性条件；liveStatus 去 16.1 门（canImport 保留） |
| MomentLiveOps.swift | 10（16.1 ×7、16.2 ×3） | 七处 16.1 门解包（canImport 保留）；start/send/end 内容双式只留 ActivityContent 单式（`contentState:`/`update(using:)`/`end(using:)` 旧式删） |
| MomentLiveOpsAttributes.swift | 1（16.1 标注） | `@available` 标注删，类型恒可用 |
| MomentLiveOpsWidget.swift | 6（16.1 ×5、16.2 ×1） | 束直纳、四处标注删、背景着色 16.2 守卫退役直调（原 target 16 期「保守保留」口径随抬升失效，注释已改判）；文件头部署目标注释改指 |
| MomentSplashHost.swift | 0（仅注释） | 方向重估入口注释「部署目标 16.0」→ 17.0（API 本为 16+、无代码分支） |
| MomentSettings.swift | 1（17.0 门） | **冻结**（§五） |

## 四、断言改判账（判据不弱化）

- **PC44-2**：`recordPermission` 计数 2 → 1（麦克风读面双代 → 单代），注释注沿革；「逐项恰一读面」判据不变。
- **PC44-3**：`requestRecordPermission` 计数 2 → 1（请求面双代 → 单代），注释注沿革；「请求 API 一一对应」判据不变。
- **B38-2**：`Activity.request` 计数 2 → 1（两式 → 单式），注释注沿革；「request 单点、桥不另起栈」判据不变且更严。
- **新部署目标锁**：见 §二。落码插曲如实记：首版以两行 `grep -q` 在位判定落码，PD73-1 棘轮实测 PRES 1408 → 1410 超帽——按棘轮纪律（上调上限须偿还报告 + 用户裁）不抬帽，改走 python 派生普查（沿革二认可的零弱形态增量形态），同判据重测存量回 CNT=406 / FLOOR=34 / PRES=1408，帽逐字不变（`dc43768`）。
- **BR126 改判：冻结未动**（§五）。

## 五、冻结清单与衔接预案（设置面，待急线定因后落）

冻结对象（本批一字未动，verify BR126 仍以 0.9.78 双形态全绿）：

1. `MomentSettings.swift`：
   - 调用点注释块（「组版构建门改判（0.9.78 组版）…」段，约 560–573 行）与 `.modifier(SettingsDestinationModifier(nav:library:))` 调用（573 行）；
   - `SettingsDestinationModifier` 结构体全段（约 681–712 行，含头注释）：iOS 17+ item 支 + iOS 16 `isPresented` 派生回退支（`get: { nav.route != nil }` + `EmptyView()` nil 兜底）。
2. `verify_ios.sh` [126] BR126 组：组头沿革注释、BR126-1「item 形态须可用性门在前」子检、BR126-2「旧形隔离单例」子检全段、BR126-3「双形共用构造点计数 = 2」、ok 行文案。

衔接预案（急线落形确定后按最终形态对表执行；若急线修法已替换/删除双形，本节按剩余量收口）：
- 代码：删 modifier 包裹，调用点直写 `.navigationDestination(item: Binding(get: { nav.route }, set: { nav.route = $0 })) { sub in SettingsSubPage(sub: sub, library: library) }`（即 fix_settings_bridge_return_step4 的根治原形）；调用点注释改判沿革。
- BR126-1：去可用性门子检，锁「item 形态 + 转发绑定在位、`SettingsDestinationModifier` 全仓零残留」。
- BR126-2：自「隔离单例」**改判回「旧形零残留」**（其 0.9.76 原形）：指纹三件——`SettingsDestinationModifier` 全仓 *.swift 零、`get: { nav.route != nil }` 全仓零、MomentSettings.swift 内 `navigationDestination(isPresented:` 与 `switch nav.route` 零。判据强于隔离单例（回潮任一即红）。注意勿误扫：MomentDiagView.swift:446 与 MomentHome.swift:2119 的 `isPresented` 目的地是各自路由的当前 API 正用、非设置回退形，指纹以设置专属形态（`nav.route` 绑定/modifier 名）界定，不在退役面。
- BR126-3：构造点计数 2 → 1（单形单构造点），七页普查恒等不变。
- 落后 verify 双跑对账：预期 ✓ 净变仅 BR126 ok 行文案与本节相关行，红集与基线恒等。

## 六、保留列账（与 target 无关，未动）

- `#if canImport(ActivityKit/BackgroundTasks/UserNotifications)` 全组：SDK 编译面判据、非系统版本分支，保留。
- MomentDiagView / MomentHome 的 `navigationDestination(isPresented:)`：当前 API 正用（各自路由型），非版本回退，保留（见 §五勿误扫注）。
- verify_ios.sh:4923 注释的「15.0/16.2」：真机字形渲染版本差的历史量测记录，非钉值，保留。
- 代码内 API 引入版本注（如 keylineTint「接口实证 iOS 16.1+」、SplashHost「iOS 16+ 入口」）：事实注记，保留。
- `docs/reports/` 历史报告内的 16.0 字面：历史记录，不回改。

## 七、验证账（非冻结面）

- 基线（9a0e252 本 worktree 实跑双跑）：871 ✓ / 6 ✗；终树双跑：**872 ✓ / 6 ✗**（+1 恰为新部署目标锁），红集与基线逐字相同（6 红全为产物缺失环境红：ipa/Assets.car/开屏 JSON/语言包产物/SG49-4 样本），两跑互等。
- swiftc -parse：改动六文件（FontFactory/SplashHost/Permissions/LiveOps/Attributes/Widget）全过。
- grep 证明：构建脚本集 `ios16` 四形态零残留 ✓；Swift `available(iOS` 仅剩冻结的 MomentSettings.swift:692 一处 ✓；`Activity.request` = 1、`recordPermission` = 1、`requestRecordPermission` = 1（与改判锁逐值对齐）✓。
- PD73 棘轮：CNT=406 / FLOOR=34 / PRES=1408，帽未抬。
- 未推送、未出包（随下一组版走；类型面终验在组版 tree 冒烟构建段）。

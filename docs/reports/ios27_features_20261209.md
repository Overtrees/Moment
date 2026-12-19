# iOS 27 特性接入（任务37，2026-12-09）

状态：证据 · 任务37+元数据尾巴，第六合流合入 main（模拟器 Shortcuts 三动作可发现实证）；真机终判未报。卡块零触碰。
> 结论状态：现行

## SDK 核查（本机交叉编译）

- SDK `~/ios-native/iPhoneOS27.2.sdk`（任务书 `~/sdk-local` 现行落点）含
  AppIntents / CoreSpotlight / FoundationModels / WidgetKit 框架与
  swiftinterface；`glassEffect` 在 SwiftUICore，`@available(iOS 26.0)`。
- 探针单文件（AppEntity/EntityQuery/AppIntent/CSSearchableItem/
  SystemLanguageModel/glassEffect）以 build-app2 同款参数
  （target arm64-apple-ios17.0）primary 真编译通过。
- 部署目标 17.0 不变：AppIntents/CoreSpotlight 强链接（16+），
  FoundationModels 弱链接 + `#available(iOS 26)` 守卫。

## 落地

1. **App Intents**（`MomentIOS27.swift`）：NoteEntity +
   EntityStringQuery（标题/正文子串搜）、CreateNoteIntent /
   OpenNoteIntent / SummarizeNoteIntent、AppShortcutsProvider
   两短语。打开/新建经 SystemNoteBridge pending 队列进
   ListView 既有漏斗（openMemo/createAndOpen，只读守卫同路）。
2. **Spotlight**：touchMemos 漏斗防抖差分索引（标题+正文前
   500 字，回收篇删索引），Diag `SYS27 spotlight …`。
3. **Foundation Models**：NoteAI 摘要/标题/标签三面，机型/
   系统/模型可用性三守卫，不可用返回 nil + Diag 记因；
   SummarizeNoteIntent 为首个消费面。编辑页内 UI 入口未做，
   登记后续。
4. **Liquid Glass 融合**：控件面（胶囊/工具栏）与浮层面板
   26+ 改系统 `glassEffect(.regular)`，继承用户透明度滑杆
   与精修材质；内容卡面保 Web parity 合成栈（透出 16%
   定案不回退）。旧系统保 ultraThin+罩层栈。
5. **Widget**：现行仅 Live Activity 扩展（无主屏小组件），
   动态样式无落点，登记未做；WidgetKit 链接面不变。

## 验证分档

- 本机 primary 真编译：MomentIOS27/MomentTokens/MomentHome/
  MomentHomeListRows/MomentLibrary/MomentLibraryPersist 六件
  逐个同款参数零 error。
- Revyl 云构建 iOS 27 模拟器包成功（多轮，含弱框架链接修正
  `-Xlinker -weak_framework`）；模拟器实操首页→编辑页→
  更多面板截图（`~/workspace/.tmp-probes/ios27/`）：标题胶囊/
  圆钮/提示条/面板玻璃面文字可读、对比度正常，禁用项淡显
  为既有设计。用户滑杆极端档（全透）未实测，归真机终判。
- AppIntents Metadata：**已补（2026-12-09 尾巴线）**。
  根因纠正：协议表非 toolchain 固定文件，Xcode 按
  target 以 `SWIFT_EMIT_CONST_VALUE_PROTOCOLS`（15+2
  裸协议名）生成；自备同表入仓
  `rust/apps/ios/app/appintents-protocols.json`，双链
  共用。抽取只认 primary 文件：桩依赖单编
  MomentIOS27.swift（声明面迁出守卫硬停）。
  Revyl 模拟器链跑 Apple 真 processor
  （`--swift-const-vals-list` 逐行路径+
  `--source-file-list`+`--compile-time-extraction`），
  包内 `Metadata.appintents/extract.actionsdata`
  6634B+version.json；模拟器 Shortcuts 动作搜索
  实证 Create/Open/Summarize Note 三动作带图标
  可发现（截图 your_files/ios27-metadata/）。
  真机 Linux 链无 Apple processor：入仓 clean-room
  重实现 `scripts/appintentsmetadataprocessor.py`
  （rules_applecross，Apache-2.0），build-app2
  10-tail 抽取+生成+三动作/实体/查询/双快捷短语
  断言硬门；其产物与 Revyl 金标准内容对照仅
  resolvableInputTypes 集合序与 generator 版本串差。
  Siri 语音唤起仍归真机终判。
- Foundation Models 真机/模拟器模型可用性未实测（模拟器
  无 Apple Intelligence 模型面），降级路 Diag 可读；
  真机终判归用户。
- Siri 实际唤起/Spotlight 系统搜索命中未实测（模拟器
  无 Siri 面）；Shortcuts 系统发现已实证（见上），
  实体/查询/索引代码层 + 编译实证。

## 未验收尾收口（2026-12-10）

- **WidgetKit**：扩展 target 早已存在（Live Activity 同
  appex，`MomentLiveOpsWidget`，widgetkit-extension
  入口、空 entitlements、交叉编译链照常编译+check-macho）。
  主屏小组件 `MomentHomeWidget` 已落入同一 WidgetBundle
  （small/medium、accented 渲染、containerBackground
  动态面；primary 真编译过）。supportedMountingStyles
  （26+）与部署目标 17 的 WidgetBundleBuilder 无
  availability 分支实证不兼容，待抬目标/个人账号阶段启用。
  无 App Group 前不读笔记数据，只做品牌/新建入口面。
- **真机交付阻因（确切）**：不是 WidgetKit/交叉编译/
  App Group 代码面，是签名 profile 双规则——扩展 id 须
  以主程序 id 为前缀、且被 profile 的
  application-identifier 覆盖；现行卖家 profile 为显式
  自有 app id，两规则在本 app id 体系内无合法排布，
  VEA（命名空间+后缀）/VEB（逐字同名）真机双败
  （diag_appex_install.md）。卖家索 profile 路线用户
  2026-11-28 已关闭。故 appex 维持 BUNDLE_WIDGET_EXT=0
  去捆绑，**只能等个人 Developer 账号**（一扩展一
  profile + App Group entitlement 一次办齐）后置开关 1。
  App Group 本身也需 profile 内 entitlement，同一前置。
- **模拟器严格 27 能验**：Shortcuts 三动作发现（已实证）、
  玻璃控件面、SYS27 Diag（bridge/ai 可用性/spotlight
  索引行，启动行新增 ai= 可用性记账）。
- **真机清单（归用户，个人账号后）**：Siri 语音唤起三
  意图、Shortcuts 真机发现、Foundation Models 可用性与
  摘要质量、Spotlight 系统搜索命中、透明度滑杆全透档
  玻璃可读、主屏小组件添加/挂载样式/App Group 数据面。

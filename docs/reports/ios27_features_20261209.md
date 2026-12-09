# iOS 27 特性接入（任务37，2026-12-09）

分支 `feat/ios27-intents`，基于 main 7ac2fc5f，未合 main。卡块零触碰。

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
- AppIntents Metadata：**未生成（实证）**。revyl 脚本已加
  constvalues 抽取 + appintentsmetadataprocessor 步骤并
  明示失败不冒充；整模块 WMO 与桩依赖单编均不产
  .swiftconstvalues，根因缺 `-const-gather-protocols-list`
  协议表（Revyl 机 Xcode 树内按名未找到）。即 Intents
  已编译入包、进程内可执行，但系统发现（Siri/快捷指令
  列表）待协议表路径定位后补 Metadata.appintents；
  真机 ipa 交叉编译链同样无 metadataprocessor，登记
  合流/出包线一并处置。
- Foundation Models 真机/模拟器模型可用性未实测（模拟器
  无 Apple Intelligence 模型面），降级路 Diag 可读；
  真机终判归用户。
- Siri 实际唤起/Spotlight 系统搜索命中未实测（模拟器
  无 Siri 面），实体/查询/索引代码层 + 编译实证。

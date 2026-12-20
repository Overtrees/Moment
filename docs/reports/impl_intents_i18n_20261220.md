# App Intents 多语化与系统面注册链根治（线 AY，2026-12-20）

> 状态：证据层线报告 · 适用端 iOS · 最近核对 2026-12-20
> 结论状态：现行
证据层：代码通读定因 + 真机日志/照片五证据 + 生成表解析器对账 + primary 真编译 + 全量构建产物面核对 + verify_ios --ipa ALL PASS。Siri 真命中/Spotlight 浮出/冷启实体面列 193 真机判据（§四）。

## 一、真机证据与定因（修复前基线）

用户 iOS 27.3（大陆版）五份证据：

1. 中文 Siri 说 "Create a note in Moment" 未命中
   CreateNoteIntent，被路由到日历建了事件「A note
   in Moment」。
2. 中文 Siri 说 "Open a note in Moment" 未命中，
   被当网页搜索。
3. 主屏系统搜索「使用指南」无 Moment 笔记段；
   精确标题「阳台小花园手记」最佳结果为文件
   App 里的导出 MD，无 Moment 段。
4. 快捷指令 App 搜「此刻」三动作齐全（英文标
   题）——注册层完好，故障收窄为短语语言匹配
   与 Spotlight 浮出。
5. Summarize Note 返回 "Summarization
   unavailable."；日志定因 `SYS27 ai summary
   unavailable deviceNotEligible`——系统资格判
   定（硬件/地区），非 SDK 非代码问题。实体查
   询正常（选中笔记并走到 AI 门）。Spotlight
   日志 `spotlight index n=18 err=nil`——索引
   写入被系统接受，条目不浮出属排序/折叠与
   索引内容面问题。

定因（代码通读 + 日志实证）：

- Siri 短语：`MomentShortcuts` phrases 全英文
  硬编码且 bundle 无 AppShortcuts.strings 表，
  中文 Siri 环境无可匹配短语，回落系统意图
  （日历/网页搜索）。意图标题/描述/参数名/
  dialog 同理全英文（快捷指令面英文标题实证）。
- Spotlight：索引链在位（touchMemos 漏斗 +
  差分），但三处结构缺口：①点开回路缺失——
  全仓无 `onContinueUserActivity(CSSearchable
  ItemActionType)` 消费、Info.plist 未声明活动
  类型，条目即使浮出点开也不直达；②差分删
  除认子集快照——分阶 reload 第一段发布前缀
  子集经 touchMemos 触发 scheduleIndex，
  index() 以子集为全集算 removed，误删集外
  条目（防抖多数轮次被第二段取消，但大库第
  二段 >1.5s 时误删实发）；③属性面缺排序信
  号（创建/修改时间、relatedUniqueIdentifier
  未填）。
- 实体查询：`load()` 只由 ListView.onAppear
  触发，后台启动（快捷指令解析/Siri）时
  memos 恒空的风险面在位（本轮真机未触发，
  进程当时在前台）。
- FoundationModels：国行 27.3 系统 AI 未向
  第三方开放端侧模型（Apple 开发者论坛实
  证：iPhone 15 Pro 国行 MTQA3CH/A + Xcode
  27.3 beta SDK + iOS 27.3，availability 仍
  deviceNotEligible、supportsLocale(zh-Hans)
  =true）。资格由系统按 SKU/地区判定，SDK
  版本与代码适配均无法解锁；availability API
  自 iOS 26 稳定，27.2 SDK 构建对 27.3 系统
  无兼容问题（27 起生成错误面迁
  LanguageModelError，代码双面同认）。

## 二、修复

### 多语化（单源 = 五语语言包）

- 五语包新增 `intent.*` 19 键（标题/描述/参
  数名/实体名与属性名/dialog 六面 + AI 原因
  dialog 四面 + 短语三面），zh-Hans/zh-Hant/
  en/ja/ko 齐全。
- 生成单源 `scripts/gen_appintents_strings.py`
  （双链共读，UTF-16LE+BOM）：普通面落
  `Localizable.strings`、短语与 shortTitle 落
  `AppShortcuts.strings`（键含
  `${applicationName}` 占位，Apple 规范）。
  Swift 侧键 = 英文原文（LocalizedString
  Resource 字面量），dialog 改显式
  LocalizedStringResource。系统按系统语言解
  析（与 App 内语言偏好独立，平台口径）。
- zh-Hans 短语：「在 ${applicationName} 中新
  建笔记」「用 ${applicationName} 新建笔记」
  「在 ${applicationName} 中打开笔记」
  （applicationName 认本地化应用名「此刻」
  与 CFBundleName「Moment」两名变体）。zh-
  Hant/ja/ko 同给自然口语短语。
- 门禁 B34-10：双链共读 + 映射键集与 Swift
  原文对账 + 五包齐全/短语占位/en 恒等断言
  （生成脚本内）+ 五语真本地化负对照；i18n
  深检新增 D9 生成面认领（intent.* 消费方 =
  生成映射，锚点实算）。

### 注册链根治

- Spotlight 点开回路：Info.plist 声明
  `NSUserActivityTypes =
  com.apple.corespotlight.searchableitem`
  （10-tail 单源，模拟器链同抽）+ 根视图
  `onContinueUserActivity` 消费
  `CSSearchableItemActivityIdentifier` 进
  SystemNoteBridge open 漏斗（冷启 pending
  留存）。
- 差分删除只认全量快照：`publishMirror` 增
  `complete` 标记（分阶第一段/解析失败空集
  为 false），`mirrorComplete` 随 touchMemos
  传 indexer；子集快照只增改、账本合并不
  删。全量加载收尾（loadSettled）触发
  `reconcileFull` 清账整集重索引，存量笔记
  不依赖写漏斗补齐。
- 属性面补全：contentCreationDate /
  contentModificationDate /
  relatedUniqueIdentifier；index-run 决策行
  带 live/changed/removed/complete 与
  isIndexingAvailable 分面（src=sys27）。
- 实体查询走加载后快照：`loadSettled` 全量
  收尾旗 + `ensureLoadForSystemSurface`
  （后台启动自触发 load）+ `snapshotLoaded`
  有界等待 5s（超时记行回快照）；三查询与
  Summarize 同走。
- `MomentShortcuts.updateAppShortcut
  Parameters()` 注册点调用（侧载覆盖安装后
  捐赠面与当前包恒等）。
- 门禁 B34-11 锁注册链五面在位。

### FoundationModels 原因面

- `AIOutcome`/`AIUnavailableReason`：avail-
  ability 三因（deviceIneligible/notEnabled/
  modelNotReady）+ supportsLocale 生成前门
  + 生成错误双面（LanguageModelError 27 /
  GenerationError 26）认
  unsupportedLanguageOrLocale，各给本地化
  dialog（未开启→引导设置开启；模型未就绪
  →稍后重试；机型/地区不支持→明说；语言不
  支持→明说），Diag 记原值。
- 入口可见性口径入代码注释：deviceNotEligible
  隐藏 App 内 AI 入口（标题/标签 UI 尚未落
  地，落地时认此口径）；Summarize 意图为元
  数据静态面不可动态隐藏，以原因 dialog 承
  接。Apple 开放后 availability 转 available
  自动生效、无需改码。
- 孤儿清理（2026-12-20 规范自查）：消费方迁
  移后零消费的 `SystemNoteBridge.memo(id:)`、
  `NoteAI.summarize` 包装、`isAvailable` 及
  无 UI 消费的 `suggestTitle/suggestTags` 去
  除（`generate` 保留，标题/标签 UI 落地时
  经其恢复入口）；改动文件体量全 ≤1000 行
  （MomentIOS27 632、MomentLibrary 998）。
  系统面属 L2 集成面：Diag 决策行（reconcile/
  index-run/shortcuts/snapshot/ai 原因，带
  src=sys27）+ B34-10/11 静态锁，不配景
  （桥景不达 Siri/快捷指令面）。

## 三、验证账

- 生成负对照：删 ja-JP 一键 → 生成脚本断言
  失败（exit 1）；恢复后 5 语 × 2 表落盘。
- 解析器对账（模拟系统查表）：Metadata
  键集 Localizable 16 + AppShortcuts 5，
  五语两表零缺失；zh-Hans 解析全中文（新建
  笔记/打开笔记/摘要笔记/短语三面）。
- MomentIOS27.swift primary 真编译零 error
  （含 const 抽取 + clean-room processor 产
  物断言 3 actions/entity/query/2 shortcuts）。
- i18n 深检全绿（668 键占位符齐平、D9 认领
  19 键、僵尸零）。
- 全量构建与 verify_ios 静态账见合入提交说
  明（构建产物面：五语两表 + NSUserActivity
  Types + Metadata 在包）。
- 模拟器快捷指令面视觉景：桥景不达快捷指令
  App 面，以上解析器对账为可达面证据；Siri
  真命中与 Spotlight 浮出列 193 真机项。

## 四、193 真机复测判据

1. 中文 Siri：「在 Moment 中新建笔记」（或
   「在 此刻 中新建笔记」）命中 Moment 新建
   并打开编辑页；「在 Moment 中打开笔记」
   命中选篇打开。误路由到日历/网页搜索即
   不过。
2. 快捷指令 App 搜「此刻」：三动作中文标题
   （新建笔记/打开笔记/摘要笔记），参数名
   中文（文本/笔记）；Create 执行建篇、
   Open 选篇直达。
3. Summarize：国行机预期 dialog「此设备暂
   不支持端侧 AI」（中文，FM 资格按已知结
   论销账、不留待复核项），日志 `SYS27 ai
   summary unavailable deviceNotEligible
   src=sys27`；非国行/已开放地区应返回中文
   摘要。
4. Spotlight：系统搜索独特标题（如「阳台
   小花园手记」）出现 Moment 笔记段，点开
   直达该笔记；日志含 `spotlight reconcile`
   与 `index-run ... complete=1`、
   `spotlight open id=`。
5. 冷启后（杀进程）直接快捷指令 Open 选篇：
   实体列表非空（后台加载面），日志无
   `snapshot timeout`。

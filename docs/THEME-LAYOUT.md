# 主题令牌包（themeLayout v1）

2026-12-31 美观插件扩围线 2/6：照 cardLayout 模式
（docs/CARD-LAYOUT.md）——manifest 纯数据声明 →
签名段 → 作者工具严校验、宿主宽降级 → 索引镜像 →
conformance 向量双端同判 → 选择键宿主存、仅安装
不生效、停用/卸载回落逐像素不变。安全面（配对/
确认/锁定/权限）不触：主题只换宿主预置色板档位，
不改任何安全呈现语义（危险红/警告/成功等语义色
不在声明面）。

## 声明（manifest.themeLayout，纯数据无脚本）

```json
{"version":1,"accent":"warmAmber",
 "rootBackground":"warmPaper","glass":"frosted",
 "iconPalette":"warm"}
```

只认宿主预置色板枚举，不带裸色值/字体/尺寸：
声明里出现 `#rrggbb`、未知字段、未知令牌，
作者工具严格拒；宿主逐字段降级回缺省档，
永不拒包不白屏。缺省四档 = 现行宿主值，
全缺省声明与无声明逐像素不变。

| 字段 | 值域（宿主预置色板） | 缺省（现行值） |
|---|---|---|
| accent | classicBlue / warmAmber / inkGreen / deepViolet | classicBlue（#007AFF） |
| rootBackground | mistBlue / warmPaper / inkMist / deepSpace | mistBlue（浅 #DAE3F0 / 深 #000000） |
| glass | clear / standard / frosted（透出档） | standard（透出 16%） |
| iconPalette | classic / warm / inkGreen / deepSpace（分类色板） | classic（现行 cat 四色） |

宿主预置色板值（双端同值，声明不携带）：

- accent（填充 / 前景深色提亮）：classicBlue
  #007AFF / #409CFF；warmAmber #A85B00 / #FFB340；
  inkGreen #0B6E4F / #30D158 系提亮 #4ADE80；
  deepViolet #5E5CE6 / #8E8BFF。开关开态
  switchOn 随 accent 档同族（classicBlue 保
  #2697F8 现行值）。
- rootBackground（浅 / 深）：mistBlue
  #DAE3F0 / #000000；warmPaper #F3EAD9 / #171310；
  inkMist #DCE8DF / #0B1512；deepSpace
  #DDE1F2 / #070812。
- glass 透出档：standard = 现行（iOS 罩层
  alpha 浅 0.60 / 深 0.543、Web live 底
  alpha 浅 0.52 / 深 0.58、blur 24）；
  clear 更透（iOS 0.42 / 0.36、Web 0.36 / 0.40、
  blur 18）；frosted 更实（iOS 0.76 / 0.70、
  Web 0.72 / 0.78、blur 32）。降低透明度
  实色面不随档（无障碍优先）。
- iconPalette 分类四色（ops/diag/create/
  connector，浅 / 深）：classic = 现行
  （#5856D6/#8582FF、#008080/#64D2FF、
  #D6336C/#FF6482、#C93400/#FF9F0A）；
  warm（#8A5A00/#FFB340、#0F766E/#5EEAD4、
  #C2410C/#FB923C、#A16207/#FACC15）；
  inkGreen（#166534/#4ADE80、#0F766E/#2DD4BF、
  #15803D/#86EFAC、#854D0E/#FDE047）；
  deepSpace（#5E5CE6/#8E8BFF、#0A84FF/#64D2FF、
  #BF5AF2/#DA8FFF、#FF375F/#FF6482）。

## 签名与工具

- `themeLayout` 在位时签名载荷在 cardL 后追加
  `\nthemeL:<sha256(规范 JSON)>`（绑定全量含
  未知字段）；无声明不追加，存量包载荷逐字节
  不变。双端宿主验签同段同序。
- 作者工具严格校验：version 只认 1、字段集
  只认四词+version、四词值域枚举、裸色值拒。
- 宿主宽容降级：坏声明/未知 version 整表回
  缺省四档，未知令牌逐字段回缺省。
- conformance 向量：
  `bridge/contract/theme-layout-vectors.json`，
  `conformance.mjs` 宿主宽容参考解析与工具
  严格面同判，iOS/Web/core 宿主同向量。

## 选择与生效（照卡片样式）

- 选择键双端同字面
  `moment.themeLayout.selectedPluginId.v1`，
  存宿主设置、不写笔记数据；选择入口在主题
  插件详情宿主注入段（设为当前主题/恢复默认），
  扩展面无独立行/子页。
- 仅安装不生效：实际生效只认选择键所指且
  已装、启用、声明有效的件；多件已装未选恒
  缺省四档。停用/卸载/声明失效纯派生回落
  缺省（逐像素不变），重新启用恢复所选，
  不写回选择键。
- Web 生效面认根属性 `data-theme-layout`
  （非缺省组合才挂属性、缺省/回落摘属性，
  tokens.css 认属性覆写令牌）；首帧认宿主
  派生镜像键预置防闪，镜像只由宿主 refresh
  写、选择键仍为真源。iOS 生效面认
  ThemeLayoutStore.effective，T 令牌单源
  （accent/bg/cat*/glass 罩层）认此派生，
  缺省档逐值等于现行字面。

## 官方四套（同批索引发布）

经典蓝（全缺省显式声明，选中与默认逐像素
同）/ 暖纸（warmAmber+warmPaper+frosted+
warm）/ 墨绿（inkGreen+inkMist+standard+
inkGreen）/ 深空（deepViolet+deepSpace+
clear+deepSpace）。只改主题令牌，停用即回落
默认；更新走索引独立发布、换钥须全量确认。

## 岛面样式段（themeLayout.live，2027-01-01）

用户裁定做：灵动岛/锁屏实况/小组件样式开放
样式插件。声明嵌在 themeLayout 内（随 themeL
签名段全量绑定、不新设签名段）：

```json
{"version":1,"accent":"warmAmber",
 "iconPalette":"warm",
 "live":{"tint":"accent","background":"deep",
         "glyph":"outline","weight":"regular"}}
```

| 字段 | 值域 | 缺省 |
|---|---|---|
| tint | category / accent / mono | category（kind 分类色认 iconPalette 档） |
| background | tinted / plain / deep | tinted（锁屏淡染 0.5） |
| glyph | filled / outline | filled |
| weight | bold / regular | bold |
| progress | ring / bar / dots | classic（内部缺省：标记环+线形条现行混合，逐像素不变） |
| textSize | compact / standard / large | standard |
| finish | check / pulse / still | check（pulse 完成徽章弹跳） |

缺 live 段时由主题令牌派生（accent/iconPalette
同档、其余缺省），存量官方四套不重签即三面
生效；无样式插件/恢复默认恒内建 LiveOpStyle
逐像素不变。阶段语义色（完成绿/失败红/等待
灰）不在样式面。选择与生效同主题选择键：
设为当前即三面同生效，停用/卸载回落内建。

通道选型实证（现行签名）：appex 独立进程。
灵动岛/锁屏认 ActivityAttributes 动态状态
`ContentState.style` 编码串（主 App start/
update/end 同认单点、样式切换对在飞活动重
推）；小组件认共享钥匙串项
`moment.live-style/style.v1`（两端现行
entitlements 同声明 keychain-access-groups，
主 App 写、appex 时间线读、写后
reloadAllTimelines）。App Group 定调不加：
UserDefaults suite 无共享组不可达 appex，
现行 entitlements 虽含卖家共享组亦不依赖；
钥匙串只存样式枚举串、非敏感数据。作者工
具严校验 live 七词枚举，宿主未知词逐字段
回派生值。详情宿主段加三面预览（岛胶囊/
锁屏卡/小组件缩略）。Web 无岛面，live 段
解析忽略不报错。锁 [495]。

官方特性覆盖账（2027-01-01 审计）：已适配
灵动岛历史样式三态四区（2027-01-02
用户裁定在现行基础上用回之前样式：展开
leading 无框徽章/center 标题+步名/trailing
计数/bottom 百分比+ETA+进度、compact 环
中心 kind 图标+恒计数、minimal 环独占；
锁屏多层徽章+标题行+步名 ETA+进度；
单活动顶替、登记序、终态驻留完成 30s/
失败 60s 保留现行）、keylineTint、锁屏
activityBackgroundTint、widgetURL 深链
（实况→后台任务、小组件→新建笔记）、
isStale 陈旧降透明、relevanceScore 按 kind
分档、staleDate 10 分钟+心跳续期、小组件
small/medium/large+accessory 三族、
containerBackground、accented 渲染模式
widgetAccentable、深浅色双值色、语义字号
Dynamic Type、装饰图标无障碍隐藏。未适配
边界：supplementalActivityFamilies 小族
（Watch Smart Stack/CarPlay 实况随之）为
iOS 18+ API、部署目标 17 下可用性分支与
WidgetConfiguration 形态未实证（同
supportedMountingStyles 先例不硬凑），待
部署目标抬升或形态实证后补；推送更新
（pushType）现行签名无 APNs、认本地更新；
小组件可配置参数（AppIntent 配置）与样式
插件选择键双轨不做，样式只认选择键单源。

小组件骨架（2027-01-02 用户裁定骨架默认
生效、样式走插件；同日续裁全型进图库）：
骨架声明单源 `WidgetSkeleton`
（MomentLiveOpsAttributes，主 App 与 appex
同认）——内容型四型（最近笔记/置顶笔记/
今日待办/天气）各独立 Widget 进系统图库、
默认生效、图库直选，app 内无内容源选型
（后台任务页「小组件内容」选项已删），
各型 displayName 只留型名（无 Moment
前缀）、description 与实际型对应且五语
认 Locale 表，空态带动作引导、锁定/待删
篇不入；样式
槽位认主题插件 `themeLayout.live` 声明
（随插件 index 独立更新不等 app 包，未选/
停用/卸载恒内建缺省）；尺寸档位小/中/大
三档全声明（small/medium/large，行数随档）
加锁屏 accessory 三档（2027-01-02 优化
声明）。呈现认令牌根色底、型名主层级加
计数、逐行细节与逐行深链、逐型特征
（待办圈/置顶标记/天气时效来源）、渲染
模式分支、字号槽位消费。精细度（同日
效果图敲定）：四型同令牌同节奏——内距
小 14/中大 16（关系统默认边距）、徽章
22/字形 12、型名 13 次级退后、主文
15、细节计数 11、行高小 40/中 34/大
44 且分隔线只在行间、小 2 行/中 3 行/
大 6 行填满、天气温度小 40/中 44/大
56 恒主位、锁屏圆形带主数与矩形双行
主次。天气图标动态认实际状况单源
（Now.symbol，condKey 映射加和风文本
关键词加昼夜），小组件/锁屏/首页同认。
快照按型经
App Group 下发 appex 只读。插件详情三面
预览认小组件快照同源组装。
锁 [497][506][516][518][519]。

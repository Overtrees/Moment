# Duo 折叠态侧边竖栏沉浸适配（2026-12-09）

> 状态：证据层历史记录 · 适用端 iOS · 最近核对 2026-12-09 ·
> 基线 d0aaee63（main）· 分支 fix/duo-folded-immersive
> 结论状态：已被 docs/reports/fix_duo_unfolded_portrait_rail_20261218.md 取代

## 用户问题

折叠态截图右侧黑带（时钟/WiFi 所在区）如何适配成沉浸；
顶栏控件如何摆进/利用该区域，符合 UIUX 调性。

## 定因（实证）

- 黑带是 iOS 27.1 Duo 的侧边竖栏（vertical bar）：
  系统把状态栏移到 trailing 侧，宽约 80pt，内含
  摄像头/时钟/WiFi 系统簇（簇底约 176pt）。主屏壁纸
  与系统 Settings 背景均铺满 466pt 全宽，Settings
  内容避开竖栏（内容宽 382）——竖栏以非对称安全区
  呈现，背景可延展、内容应避让。
- Moment 窗口被钳在 386pt（层级帧实证，Settings 为
  466）：Revyl 云构建链链接 SDK 27.0（产物
  LC_BUILD_VERSION sdk 27.0），27.0 构建在 Duo 上
  只延展到状态栏左侧；27.1+ SDK 构建才全幅
  edge-to-edge + 竖栏安全区。真机出包链用
  iPhoneOS27.2.sdk（build-app2.sh），真机包本就
  满足全幅条件。
- Info.plist 声明实验（UISupportedInterface
  Orientations 三向 + UIRequiresFullScreen +
  UIApplicationSceneManifest）对 27.0 构建无效，
  已撤回（UIRequiresFullScreen 还会伤 iPad 分屏）。
- SDK 面：UIVerticalBarEdge（trait，27.1）、
  UIViewReservedRegion（occlusion/division，
  27.1）、UIHingeInteraction（27.1）、SwiftUI
  toolbarVerticalBehavior（27.1，可 opt-out 竖栏
  改回顶栏）。本线不 opt-out：用户要利用竖栏。

## 方案与落地

判定单点 DuoChrome（MomentDuoRail.swift）：根
GeometryReader 量测 safeAreaInsets.trailing ≥60
即竖栏在位，量测变化记 Diag `DUO chrome win=…
safeR=… rail=`。非竖栏设备恒假、零行为变更。

- 背景延展：根层 T.bg ignoresSafeArea，竖栏底色
  与页底同色，黑带消失（深色 T.bg 本为黑）。
- 编辑页：返回/头像（56）/更多+完成胶囊竖排进
  竖栏系统簇下方（顶距 188、间距 14、玻璃圆钮
  46 同径同档），标题胶囊留内容区顶部居中（窄栏
  不放横排文字），胶囊可用宽改扣内距 32。
- 首页：头像（56）/搜索圆钮（46）竖排进竖栏；
  搜索展开胶囊与紧凑「此刻」胶囊回内容区顶部
  居中（字段宽不进窄栏）。
- 层级：系统簇（摄像头/时钟/WiFi）> 竖栏玻璃钮
  > 内容；钮心与竖栏中心对齐，左右留白对称
  （80 栏宽对 46 钮余 17/侧、56 头像余 12/侧）。

## 验证（分档）

- Revyl 云构建成功（SDK 27.0）；折叠态装机层级
  帧 386×678 实证窗口钳制与定因，Settings 对照
  466×678。
- 竖栏形态截图对照：临时强制 hasRail 在 386 窗口
  内右缘渲染（截图 08/09，~/workspace/your_files/
  duo-immersive/），首页头像/搜索、编辑页返回/
  头像/更多+完成竖排与标题胶囊居中均如设计，
  返回钮点按回首页。强制代码已还原、零残留。
  真形态下竖栏在内容区右侧 80pt、背景延展同色，
  与卡片不重叠（强制截图的重叠为窗口钳制假象）。
- 静态锁 RD253-56 入 verify 组 253，SELECT PASS。
- 未验：真机/27.1+ SDK 模拟器全幅竖栏实景（Revyl
  构建 SDK 27.0 限制）、竖栏内点按命中、展开态
  竖栏（同机制、用户本轮范围外）、深色/自定义
  笔记背景延展（根 T.bg 先行，笔记面背景待真机
  判读后跟进）。真机终判归用户：装 27.2 SDK 出
  的包在 Duo 折叠态看黑带是否同色、竖栏钮是否
  在位可点，Diag 读 `DUO chrome … rail=1`。

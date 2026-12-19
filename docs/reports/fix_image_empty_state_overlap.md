# 图片卡空态重叠渲染根治（fix_image_empty_state_overlap）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


用户 2026-11-30 截图实报：图文卡（imgTextCard）空图片区内，相机占位图标与
「长按编辑添加」引导文案同位重叠——图标压在文案正中（「长按编」+ 图标 +
「辑添加」糊成一团）；同屏 imageTextRow 空态只有图标、无文案，构成不一致。
基线 main 9edf99b（0.9.79），分支 fix/image-empty-state-overlap，worktree
~/workspace/Moment-empty-overlap。未推送、未出包（随组版走）。

## 一、定因（proven，源码直证）

图文卡图区 `ImgTextBlockView.imageArea` 的占位支由**两层各自独立居中**叠成：

1. 图标层：占位 Rectangle 的 `.overlay { … }`（默认对齐 .center）内的
   camera 图标（f15，audit_full_20261129 D-6 为补 Web 同形而加）；
2. 文案层：同一 ZStack 的直子级 Text（ZStack 默认对齐 .center），状态感知
   文案（编辑态「点击添加图片」/ 非编辑态「长按编辑添加」，f13）。

两层中心恒重合 → f15 相机字形恰压在 f13 文案正中，与用户截图逐点吻合。
两层各有独立沿革（文案层随门禁统一批、图标层随 D-6 批先后落位），从未共
享一个布局——这是构成层缺陷，不是定位数值错误，无可调参数。

图文行图半 `rowImageFace` 空支：Rectangle + camera 图标（f30）单层，无文
案——2026-11-29 门禁裁定的统一空态文案在行形态缺位，与 TM85 当时的三面
普查（图块/图文卡/画廊）同盲（行形态无文案可数，未入普查）。

## 二、普查账（全部图片类卡块空态面，改前 → 改后）

| 面 | 改前构成 | 问题 | 改后构成 |
|---|---|---|---|
| imgTextCard 图区（真空态） | 图标 overlay 居中 + 文案 ZStack 直子级居中，双层独立 | **同位重叠（实报）** | MediaEmptyState 单点（camera f15 + 状态文案 f13），挂占位面 overlay 单层 |
| imageTextRow 图半（真空态） | 图标单层（camera f30，0.3 淡度），无文案 | 文案缺位、与卡形态构成不一致 | MediaEmptyState 单点（camera f30 / iconOpacity 0.3 + 状态文案 f13 新增） |
| gallery 空瓦 ×2 | 瓦面 overlay 内本地 VStack(spacing: 4)（photo f18 + 文案 f11，双瓦 opacity 差） | 无重叠；组合写在本地、与单点分叉 | MediaEmptyState 单点（值逐值守恒：图标/字号/opacity 对/三分支文案原样） |
| image 单图块（真空态） | HStack(spacing: 6)（photoBadgePlus + 状态文案 f15）于 padding 24 + contentCard 条面 | 无重叠（单一组合、非同位） | **不动**：Web .atomic-placeholder 条面形态（横向条），已满足「单一组合、非同位」机制；强改纵向组将变更其 Web 对齐几何、无缺陷收益（见 §四） |
| ItemImageView 占位（gallery 有图瓦 / link·music 封面 / 附件单图共用） | 面 + 单图标 overlay（photo / 失败 exclamationmark），无文案 | 无重叠 | 不动：属加载/失败**骨架层**（图已在、只是未到），非「无源可加图」真空态，不入空态组合族 |
| musicCard 封面 | 有封面时同 ItemImageView；无封面时图区不呈现 | 无加图空态面 | 不动：封面来自元数据抓取、无用户加图面；emptyPill 是 URL 输入胶囊、非图片面 |
| attachment 图片项 / 空附件 | 图片项同 ItemImageView；files 为空时纯 Text（media.att_none）单层 | 无重叠 | 不动：文件行族，非图片加图面 |

编辑态空态同查：三面（图文卡/图文行/gallery 首瓦）的状态文案分支（编辑态
「点击添加图片」类 / 非编辑态「长按编辑添加」）改后仍由同一组件承载、仅
文案随态变，组形态不变——图文行编辑态文案随本批一并补齐（此前行形态两
态皆无文案）。

## 三、根治落码（构成单点）

新组件 `MediaEmptyState`（MomentImageViews.swift，图像视图族）：

- 构成恒为 VStack(spacing: MediaGeom.gap)（既有媒体几何令牌 = 4，与
  gallery 旧本地值逐值相同，不新造裸值）：图标在上、文案在下，组级同引
  T.textSecondary；调用面只供 icon / iconSize / iconOpacity / text /
  textSize / textOpacity。
- 「同位重叠」自构成上不可能：组内元素由栈布局纵向排开，组件内无第二条
  居中通道（EO144-1 锁 ZStack 零在位）。

三面迁移（MomentBlockViews.swift）：

- 图文卡图区：删 ZStack 直子级文案 + 图标独立 overlay，改占位面单一
  overlay 承载组件；真空态守卫（fileId == nil && imageURL == nil）、底
  缘接缝发丝线 overlay、命中单点、换面动画逐项未动。
- 图文行图半：空支 Rectangle + 组件；图标 0.3 淡度由旧「色值 alpha」改
  「组内 opacity」承载，呈现等价（同一字形以 30% 强度叠同一面色）。
- gallery 空瓦：本地 VStack 改组件调用，数值逐值守恒。

提交：41529dd（落码）/ f4801f2（断言）。

## 四、范围裁定留账

image 单图块条面未迁组件：其构成已是单一组合（HStack 横向组、无独立居
中层），不在缺陷机制内；该面为 Web .atomic-placeholder 对齐形态（实色
条 + padding 24），纵向化属无缺陷收益的形态变更，按行为等价红线不动。
若后续用户裁定全族纵向统一，本组件即为现成单点、迁移仅一处调用改写。

## 五、断言

verify 新组 **[144] EO144**（[143] 为桥返回裁定线预占，本线顺延）：

- EO144-1 构成单点：MediaEmptyState 全仓恰一；体内 VStack 间距 =
  MediaGeom.gap、图标先于文案、无 ZStack。
- EO144-2 消费面计数：MomentBlockViews 内调用恰 3（gallery 段恰 1，另
  两面由 EO144-3 段检覆盖）。
- EO144-3 非同位机制：图文卡图区段内只由组件承载（旧签名零残留——
  `Image(systemName: Icons.camera)` 全文件归零、图区段无 `Text(editor`
  直子级）；图文行图半段含组件 + 双态文案键。
- EO144-4 文案口径守恒：两文件 `media.edit_add_hint` 恰 4、
  `media.add_image` 恰 3（行形态补齐后的应然计数，摘任一面即红）。

既有锁改判（同槽不放松、注沿革）：**TM85 空态文案统一锁**原生计数 3 → 4
——原锁三面与构成普查同盲（行形态无文案不在其内），本批补齐行形态后改
判四面，精确计数机制不变，仍可锁后续漂移。

负对照（实跑）：向图区回植旧双层形态（standalone camera Image + 文案
ZStack 直子级）→ EO144 恰红：EO144-3 dual-layer residue、EO144-3
standalone camera residue、EO144-4 计数 5/4；还原后复绿、文件 md5 与落
码版逐字一致。

## 六、验证账

- swiftc -parse：MomentBlockViews.swift / MomentImageViews.swift 过。
- verify 双跑（本 worktree）：均 **874 ✓ / 6 ✗**，两跑绿集逐字恒等、红
  集 md5 相同；6 红全为无产物环境红（ipa 不存在 / Assets.car / splash
  json ×2 / 产物语言包 / SG49-4），与基线同集。
- 基线对账（主仓 9edf99b 实跑，含构建产物）：881 ✓；绿集 diff 显示基
  线独有 8 行全为产物依赖项（ipa 大小 / 天气 key 注入 / 可执行在位 /
  Assets.car / splash ×2 / car 内容 / SG49-4），终树独有恰 EO144 一
  行——**零绿丢失、零新红，绿增量恰 +1（EO144）**。棘轮 [73] 双跑在
  位未抬帽。

## 七、装机终判格（随组版 §四）

1. 图文卡空态（常态）：相机图标在上、「长按编辑添加」在下，纵向成组、
   无重叠；长按进卡编辑态后文案变「点击添加图片」、组形态不变。
2. 图文行空态（常态）：左半图标下有「长按编辑添加」；编辑态变「点击添
   加图片」。
3. gallery 空瓦：双瓦图标 + 文案形态与改前一致（回归格）。
4. 单图块空态条面：横向图标 + 文案，与改前一致（未动面回归格）。

---

**组版改判注（0.9.81，2026-11-30）**：本线 verify 新组 [144] EO144 与审计线 [144] PD144 撞号，组版时改判 **[153] EO153**（组头与 MomentImageViews 源码注沿革已同步，锁值/判据一字不动）；本报告内 [144]/EO144 字样为落线时原貌，以组版后编号为准。

# 搜索形态分流 + 手机横屏右侧竖栏（2026-12-11）

状态：证据 · 已修复待合入，分支 fix/search-form-split-landscape-rail；卡块冻结未触；真机终判未报。

用户真机终判裁定：手机竖屏/iPad 首页搜索保留原地向左展开；手机横屏/Duo 才用
贴键盘胶囊（间距约 1）；手机横屏页眉应在右边显示，不是顶部横排缩小+贴顶。

## 根因（文件:行，基线 main 116c886a）

1. 全形态键盘胶囊：`MomentHomeHeader.swift` 页眉只留 `searchTrigger`、
   `HomeSearchKeyboardCapsule` 无形态门挂 `safeAreaInset(.bottom)`——12-10
   重构把横屏/Duo 口径扩到全部形态，竖屏/iPad 原地展开被退役。
2. 手机横屏页眉贴顶：`homeCompact`（横屏且高≤560）只把头像 72→48、
   胶囊 66→48、顶距改 4、网格占位 135→72——仍是顶部横排缩小，顶距 4
   即真机图贴顶；无右侧竖栏布局。
3. 形态判定散布：Duo 靠 `DuoChrome.hasRail`（trailing 安全区≥60）、横屏靠
   `syncHomeSize` 的 `homeCompact` 谓词、网格占位再读 `homeCompact`——无
   单点形态派生，分流无处落。

## 修复机制

- 形态单点 `DuoChrome.homeForm`（MomentDuoRail.swift）：`duoRail`
  （竖栏安全区在位）> `phoneLandscapeRail`（宽>高且高≤560；iPad 横屏
  高恒>560 不入）> `inline`（手机竖屏/iPad）。`searchUsesKeyboardCapsule`
  派生搜索模式；形态迁移 Diag 记 `HOME form= searchMode= reason=`。
  消费方只读派生，`homeCompact` 全退役零残留（锁 F30-19c 负对照）。
- inline 恢复 1.0.4 前原地向左展开：常驻层字段宽焦点派生 0↔140、触发层
  真 Button、回车辞焦保留查询词、清除清词+辞焦、命中/空态同屏。字段行
  抽 `HomeSearchFieldRow` 单点与键盘胶囊共用（TextField 全仓首页恰一处，
  防双字段同绑 FocusState；锁 F30-12）。
- 键盘胶囊只限横屏/Duo：`HomeSearchKeyboardCapsule` 以形态为分支门
  （非焦点），inline 时不入层级；贴键盘间距 1/maxWidth 560/高 52×scale。
  模拟器首轮实证两处机制错并根治：①手机横屏 trailing 安全区≥60 令
  `hasRail` 误认 Duo（钮列落 railTop 188、占位 135），形态判定改手机
  横屏先判（Duo 高恒>560 不冲突）；②safeAreaInset 在横屏紧凑高下键盘
  安全区不收缩、胶囊落键盘后，改 ZStack 底对齐 overlay + UIKit 键盘帧
  单点量测（keyboardWillChangeFrame，Diag 记 bottom 值）。
- 手机横屏右侧竖栏：与 Duo 共用 `railBody`（头像+搜索圆钮 56 竖排右侧），
  Duo 钮列进系统簇下安全区（railTop 188），手机横屏钮列安全区内顶距
  20/右距 20（令牌单点）；网格顶占位 135→20 内容用全高、右内距预留
  `landscapeRailReserve` 90 防卡面钻栏下；iPad/竖屏页眉不动。
- 旋转/折叠切换：查询词在 `nav.query` 不随面迁移丢失；FocusState 真值
  施加于新形态字段（字段行同组件、父面切换）；形态 Diag 可判读断点。

## 形态矩阵

| 形态 | 页眉 | 搜索 |
|---|---|---|
| 手机竖屏 | 顶部横排头像+胶囊 | 原地向左展开 |
| iPad 竖/横 | 顶部横排（大屏令牌） | 原地向左展开 |
| 手机横屏 | 右侧竖栏头像+搜索钮 | 贴键盘胶囊间距 1 |
| Duo 折叠/展开 | 系统竖栏头像+搜索钮 | 贴键盘胶囊间距 1 |

## 断言

F30-26 新增形态分流锁（判定单点/双模式/Diag/消费方零散布谓词，带负
对照）；F30-9/10/12/15/19c 改判（血统见锁注释）；HB91/FW94/SF116/
CA133/CP138 段锚 searchTrigger→searchCapsule，计数口径不变。

## 验证

见分支提交与 Actions run（严格 xcode-27/Xcode 27.2/iOS 27.2）：iPhone
竖命中/空、横 home/命中/空，iPad 竖命中/横空，Duo 折叠命中/展开空。
真机终判归用户（旋转中搜索态迁移手感、横屏竖栏体感）。

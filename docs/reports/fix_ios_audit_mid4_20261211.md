# 编辑页体检修复线3（iOS 中四项，2026-12-11）

状态：证据 · 已修复待合入；基线 main 4a3e1b01，
> 结论状态：历史证据
分支 fix/ios-audit-mid4 独立 worktree，未合 main。
来源 editor_full_audit_20261211 汇总 + 分面1
A1/A2/A3 + 分面2 A6。卡块冻结未动，待办例外
满宽保留。真机终判未报，模拟器不冒充真机。

## ① 键盘帧变化不跟随（分面1 A1）

定因：EditorUI 只听 keyboardWillShow/Hide，可见
期切输入法/表情/听写条/旋转帧高变化而 WillShow
不重发时 kbHeight/kbTopWinY 陈旧，胶囊间距 ≠1；
且 kbHeight 瞬时置终值、胶囊先于键盘动画到位。

修复：三通知（Show/ChangeFrame/Hide）同点喂入
`noteKbFrame` 单点收口——可见判定认 end 帧与窗
口交叠（minY < 窗高，窗高认 key window bounds），
hide 时 ChangeFrame 的 end 帧整帧滑出屏底判不可
见、帧高归零；动画时长认通知自带
keyboardAnimationDuration，MD 胶囊停靠底距按此
动画与键盘同拍落定。Diag 决策行
`EDIT kb frame src=show/change/hide visible= h= top=`
恒记，可见翻转既有行保留。F29-2 锁改判三通知
各一处。

## ② 空段方向键行判定误认（分面1 A2）

定因：runEdgeArrow/crossBlockArrow 以展开光标
（36pt 居中于钳制 10pt 空行）minY 落行区间判
当前行，minY 上移约 13pt 落上一行——空段为游程
末段 ↓ 非边缘放行原生永不跨块，首段 ↑ 无命中
退化末行同样不跨。

修复：行判定收口 `EditorModel.caretLineIndex`
单点认 midY（展开居中、非空原生光标与行盒同
心，midY 恒落所在行），无命中退化按首/末侧取
0/末行不恒末行；两面共用。Diag 决策行
`EDIT caret line dir= li= n= midY= caretH=`。

## ③ 滚动跟随三缺口（分面1 A3）

- 纯选区移动不滚：选区回调仅斜杠在位时经
  refreshSlash 更新 caretWinBottom。修复：光标
  窗矩形喂入收口 `EditorModel.noteCaretRect`
  单点（同值不发布防 body 环），游程/块面选区
  回调无条件刷新行底，跟随签名随之触发。
- 宽屏双栏无跟随：跟随逻辑抽单点
  `followCaret(proxy:surface:scope:)`，单列
  single / flow / independent col0/col1 四面共
  用，各面自有 1pt 底标记与视口窗帧账
  （scrollWinByKey/caretMarkerWinYByKey），
  independent 按栏块序 scope 判光标归属只滚本栏。
- 大屏胶囊压光标：targetBottom 写死 kbTop−41
  （32+1+8）。修复：胶囊高收口 DuoChrome
  `mdBarCapsuleH = 32×chromeScale` 单源，呈现
  面钮高与跟随余量（胶囊高+1+8）同消费，
  1.18/1.3 档余量 46.8/50.6 不再压行 5.8/9.6。
  Diag 跟随行增 surface/capsuleH/target 字段。

遗留：光标上移出视口不回滚（分面1 附注）不在
本线三缺口内，未动，登记待裁。

## ④ 拾起墨迹账满宽（分面2 A6）

定因：MdSegsView 顶层 fitWidth=false 满宽帧 +
MdMathView 居中满宽帧，frameStore 以子块帧 maxX
入账，heading/rich/list/math/divider 拾起框满
宽罩面。

修复：墨迹账收口 MdInk 单点
（MomentMdWidthCappedLayout.swift）——heading/rich/list 顶层 fitWidth 随文本
收宽（List 含任务项 = 待办例外恒满宽），math 认
居中面帧（MdMathView 面本体几何回写
mdMathFaceFrames，面帧未到入账暂缓不拿满宽充
数），divider 认线本体（高 1，框高随线收），
有面型 quote/callout/code/table 面帧即墨迹界
不变。账面增 mdContentMinX/MinY，拾起框认墨迹
矩形（居中公式框随面位）。Diag 决策行
`EDIT md ink <id> kind= x= y= w= h= rowW=`。
headingExtraTop 随体量锁迁入同文件。

## 断言与量测

- 静态锁 MID4-1..9 入 verify_ios.d/11（机制单
  点+零残留），F29-2/RD253-38/39/55 随机制迁
  移改判注血统，
- Actions 严格 Xcode/SDK 27.2 精简景
  `audit-mid4`（iPhone 单列 + iPad 双栏同景，
  workflow 默认景 + 量测文件取回）：墨迹账七型
  （todo 满宽负对照、quote 收宽对照）、空段首/末
  行判定（旧 minY 法负对照）、纯选区移动滚动
  跟随、键盘帧 ChangeFrame 跟随 + hide 甄别
  （合成通知/选区，不冒充真机键盘触摸）。

## 未验

真机切输入法/旋转胶囊间距、硬件键盘空段跨块
手感、Duo 展开双栏跟随、拾起手势框面观感，
归用户装机终判。

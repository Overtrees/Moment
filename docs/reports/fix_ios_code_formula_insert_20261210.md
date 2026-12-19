# iOS 代码/公式首次插入编辑态样式根治（2026-12-10）

状态：证据 · 已修复待合入；模拟器复验待 Actions 严格 27，真机终判未报。
> 结论状态：现行

用户实报：代码块/公式块首次点击插入后正文区编辑态样式异常。

## 定因（代码层 + 模拟器 faces 图交叉）
- 段样式全段同式：`applySegmentStyle` 基样式 `paragraphSpacing=bottomPad(12)` 覆全段、软换行后子段同值，TextKit 每内行（围栏/空行/闭合行）各叠 12pt 段后距，面内行间虚胖，空骨架三行尤显。
- MD 代码段字体走段落基字 16 比例字，与预览/Web `md-edit-code` 13 等宽分叉，插入即跳变。

## 修复
- 子段逐段落样式：spacingBefore 只首子段、paragraphSpacing 只末子段，内行只走面行高 1.6。
- `RunStyle.editFont` 单点：代码面 13 等宽，建串与 typingAttributes 同读，首次键入不跳字。
- 锁 MD41-5/6。

## 续修（真机圈红图）
- 面只裹首行、闭合行落面外：present 同拍旧 bounds 高量测截断段帧，布局签名只认宽+文本、高度落定后缓存命中不重算；sizeThatFits 与布局面共享 laidOutSig 两格式互覆。修复签名含高度、双账分开、行归属按段区间重叠取大，Diag 面高变化记行（segH 对账）。锁 MD41-7。

## 续修二（空代码渲染后再点灰椭圆框）
- 定因：空围栏 kind=none 留游程源码面，faceRadius 型表只认 quote/callout，MD 代码段被当无面段；充能带把拾起框 insets（trailing 钳 -48）直套宽公式 tvW+leading+trailing，短段恒满宽灰椭圆罩住窄白面，点按视觉区与编辑面脱钩、看似卡住进不去。
- 修复：faceRadius 认 RunStyle.editFace 单源；chargeInsets 整替目标矩形派生（有面=编辑面矩形同 layoutFaceLayers 几何，无面=墨迹外扩 previewPad），反解四边。锁 MD41-8。
- 验证：MD41-1..8 过；verify_docs 全绿；verify_ios_static 余 SZ216 一红（RunLayout 1001 行，基支存量）。Actions 严格27 模拟器量测未取得，真机终判归用户。

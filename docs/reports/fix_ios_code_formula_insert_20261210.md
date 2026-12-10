# iOS 代码/公式首次插入编辑态样式根治（2026-12-10）

状态：证据 · 已修复待合入；模拟器复验待 Actions 严格 27，真机终判未报。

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

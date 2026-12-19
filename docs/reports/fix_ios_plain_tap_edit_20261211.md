# iOS 普通文本点按进编辑（线 Q，2026-12-11）

状态：证据 · 已修复待合入；真机终判未报。
> 结论状态：现行

用户实报：正文普通文本行/段落进编辑态需长按，与长按拾起删除冲突。

## 现行仲裁（代码核实）
- 长按分工规则单点 `isEditingTextBlock`：编辑中段长按归选区，其余段长按 480ms 归 DragPressEngine 拾起（菜单含删除），卡块同武装冻结不碰。
- 点按原口径归 UIKit 原生（TF239 机制替换，2026-12-04）：文本视图无落焦代码。真机现行形态原生点按未达编辑会话、长按选区路才接合，故体感须长按。
- Web 对账：pointerdown 引擎点按落焦、480ms 长按拾起，同分工。

## 修复
`EditorTextView` 点按落焦单点 `handleEditTap`：未聚焦才接管，closestPosition 按点位落光标后 becomeFirstResponder；已聚焦不干预（原生移光标/双击选词不变）；Diag `EDIT gesture=tap verdict=focus|failed|already`。长按时长/拾起/删除菜单不变。TF239-1 锁改判注血统，新增 QTP-1..4。

## 混排面
同行原子：原子点按识别器与落焦识别器并行（cancelsTouchesInView=false 双在），原子命中开子编辑不变；替身/同页混排段同走游程文本视图点按落点，拾起段级否决不变。验证矩阵：普通段点按、原子同行点按、MD 段点按、长按拾起删除、滚动不误拾起——模拟器严格 27.2 核心景+真机终判（Diag 对账 gesture=tap 与 DRAG press）。

## 未验
真机点按即编辑、混排落点精度、拾起删除不回归，归合流后终判。

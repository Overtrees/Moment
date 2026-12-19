# 公式闪面与浅深切换不即时根治（2026-12-11）

状态：证据 · 已修复待合入；真机终判未报。
> 结论状态：现行

用户实报两项（1.0.8 核实仍在）：1 公式块完成渲染期间闪过编辑态胶囊长条约 1 秒；2 公式/公式块浅深色切换渲染不即时，须退出重进编辑页才生效；排查其他 Md 块同类一并修复。

## 定因

1. 闪面：`MdMathView` pending 态为极淡面底 + 0.5 描边 + 28pt 空高——提交后图未就绪的约 1 秒内即一根空胶囊长条。行内公式 pending 原码同带面底。
2. 不即时：公式图色烘焙进栅格图，`MathImageStore` 缓存键含 dark，但消费面无人因 trait 变化重建——`MdMathView`/`MdSegsView` 不读 colorScheme，承载 Coordinator 只订 store version；退出重进才以新键请图。同类烘焙面：行内原子面（quote/callout/短代码 attachment 图，键含 dark 同病）、表格格属性串、编辑游程串内原子图；代码 chip/callout 面为 SwiftUI 动态色，随子树重演算收敛。编辑面层（faceLayers）布局签名已含 trait，不在此列。

## 修复（失效单点 + 过渡收敛）

- 预览：`MdBlockView` 单点读 `@Environment(\.colorScheme)`，trait 变化重演算整子树——行内公式/原子/表格格重建串、块公式以新明暗键请图、代码 chip/callout 动态色同拍。`MdMathView` 直挂面同读。
- 编辑：`RunTextView` 重载签名入外观，切换经既有重载门整串重建（组字守卫/落点保全同门），不另设 trait 通道。
- 过渡：块公式 pending 不上面（只留高、面随图同拍出现）；行内公式面底只随就绪附件。
- 预取：`endEditingToPreview` 交接前按预览同键请图，渲染与辞焦/换面并行，常态直达 ready。Diag `EDIT md math prefetch` 记行。

## 验证

- 静态锁 FML-1..5（verify_ios.d/11）定向跑过。
- 改动 Swift 文件 primary 真编译与严格 27.2 模拟器截图量测见提交账；真机浅深切换/提交过渡终判归用户（Diag 对账 prefetch 行）。

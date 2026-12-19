# 公式深色字形仍黑根治（2026-12-11）

状态：证据 · 已修复待合入；模拟器浅深量测见提交账；真机终判未报。
> 结论状态：现行

量测证伪：深色面下块公式与行内公式字形仍黑不可读（measure-109/sim-iphone-measure-formula-dark.png），面底已深、标题已白，唯烘焙图为浅色键黑图。

## 定因

上一轮失效单点只解决了「重演算」：`MdBlockView`/`MdMathView` 读 colorScheme 触发 body 重跑。但 `MathImageStore.entry/peek` 以 `UITraitCollection.current` 自判明暗——SwiftUI body 求值不在视图 trait 上下文内，窗口 override/系统切换后 ambient 值不随呈现面更新，键恒落旧明暗、命中旧图缓存。行内原子面 `InlineAtomFace.render(dark: nil)` 同病 ambient 兜底。

## 修复（明暗真值显式传参，ambient 退役）

- `MathImageStore.entry/peek` 明暗必填入参，store 不再猜外观；Diag queued 行带 `dark=` 供对账。
- 呈现面各认自身真值：块公式/行内段/表格格认 SwiftUI env colorScheme；编辑游程认 env、单块/协调器认 tv.traitCollection；预取/判读认 key window trait；导出认 theme.dark。
- `Marks.attributed`/`MdRender.attributed`/`InlineDerive.build(-Block)`/`typingAttributes` 明暗必填逐层透传；`InlineAtomFace.render` dark 改必填、ambient 兜底删除。

## 验证

- 静态锁 FML-6（显式传参 + store ambient 零残留负对照）。
- 严格 27.2 模拟器浅/深量测与改动 Swift primary 真编译见提交账；真机浅深切换终判归用户。

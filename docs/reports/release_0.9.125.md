# 0.9.125 发布报告（完成钮回原位 + 附件条可见性/白带根治）

> 状态：证据层历史记录（发布账）· 适用端 iOS · 最近核对 2026-12-06

## 一、装机裁定与根因

0.9.124 装机后用户三点裁定（2026-12-06）：

1. **完成 ✓ 改回原位**：0.9.123 将 ✓ 自页眉竖向胶囊（2026-11-27 规格）迁入键盘附件条尾，用户裁定改回。
2. **附件条看不见**：截图实证条身下半被键盘面盖住。代码层定因：AccessoryHostView 把帧高全权交给 UIHostingController 的 intrinsicContentSize——该值含宿主安全区推导，与系统给附件视图的预留高对不齐，键盘窗自条身中段起盖。
3. **附件条白色背景带**：条面用了 `.regularMaterial`——全 App 玻璃面单点（GlassCompositeFace = ultraThinMaterial + 罩层）之外的异族材质，浅色下近不透明白，与页面玻璃语言冲突。

## 二、处置

- **✓ 回原位**：MomentEditorHeader 恢复 122 的 moreCapsule 逐字形态（••• 圆钮键盘态向下延展成竖向胶囊、下段打勾、46↔92 顶锚动画、勾淡入滞后），done 走 finishEditingSession 单点（与 122 本地 finishEditing 同体）；附件条内的 ✓ 整段删除，条只承 MD 内容（样式钮/选区套用项）。doneExpanded 派生与桥面 editor.doneCapsule 语义自 123 起未变、呈现恢复后复任原职。
- **可见性**：宿主高度整替显式单点——`AccessoryHostView.barHeight = 38`（内容 32 + 纵距 3×2）+ `hosting.safeAreaRegions = []`（安全区不入条高）+ flexibleHeight 掩码 + 初始帧高；新增 Diag 记行 `EDIT accessory host h=<实际布局高>`（logOnce/每值）供装机判读。
- **白带**：条面整替 GlassCompositeFace(shape: Rectangle(), control: true)，与页眉玻璃钮同族同合成。
- 断言改判注血统：[29] F29-1（展开形态锁恢复、附件条完成勾转负对照、负对照查呈现段 ACC29BAR 不误伤同文件尾段的完成单点定义）、[256] KB256-2/3（条面玻璃单点 + regularMaterial 负对照、宿主高度三件、胶囊恢复四件）。

## 三、验证账

- 合流门：见本线收口笔。
- 冒烟：tree 四阶，结果回填本节。
- 装机判读（交付后、主线桥上自跑）：① 点开任意备忘不崩（0.9.124 修复保持）；② 键盘升起时页眉胶囊展开、✓ 在 ••• 下方且可点收键盘；③ 附件条完整可见于键盘上方（Diag `EDIT accessory host h=38` 在位）、条面为玻璃色非白带；④ 桥景五件 + Diag 对账（0.9.123 起顺延的装机硬门在本版一并消费）。

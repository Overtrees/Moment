# fix_ios_kb_paint_appearance（2026-12-15）

> 状态：证据层历史记录（修复报告）· 适用端 iOS · 最近核对 2026-12-15
> 结论状态：已被 docs/reports/fix_ios_kb_corner_white_20261216.md 取代

用户真机（1.3.0/180）：编辑页深色切浅色，键盘左右上角背景遮挡残留深色条。

## 定因

- 涂色机制（线 F 5406369b）：采样应用窗键盘顶角上方条带实际渲染色，涂回键盘容器/占位两类；trait 变化已有重涂触发（MomentStatusBarRoot traitCollectionDidChange）。
- 断点在时序：traitCollectionDidChange 拍 SwiftUI 子树尚未按新 colorScheme 重渲，layer.render 采到旧外观像素（深色备忘底 ×0.55）涂回；其后键盘帧不变，keyboardWillChangeFrame 非强刷按帧顶未动早退、didShow 不再触发，残留永不重判。照片浅绿底+深灰绿条与此逐项对应。
- 排除：涂面范围未变（两类+帧高守卫，KBW-7 保住）；采样条带位置无误（同机制图文 sheet 景在册）；动态色祖先链自动跟随、非残留源。

## 根治

落定重涂单点 scheduleKbRepaint：托管树布局落定（StatusBarHostingController.onLayout）+ trait 外观 + 回前台同入，键盘在位时去抖 180ms（连续布局至多顺延 0.6s）强刷重采样；键盘收起取消待涂。外观、编辑页内切背景色/图、呈现面（sheet/面板）变化皆触发布局，同族同治；浅→深反向同路。Diag 记 reason+style+采样 rgb。

## 验证

- 静态锁 KBW-8/9（落定单源/禁 trait 即时采样负对照）入 verify_ios，本地单跑核过。
- 模拟器景 kb-paint-appearance：深色升键盘→切浅→切深，量键盘容器涂色跟随备忘底 #C9D6C0 三拍 PASS 门，workflow verdict KB-PAINT PASS 3/3。主线 dispatch：Actions ios-simulator audit 含 kb-paint-appearance（iphone）。
- 未验：Swift 编译/模拟器实跑（本地内存约束，留 Actions 严格 27.2）；真机终判归用户。Web 无键盘窗涂色机制（软键盘由系统/Safari 承载），不适用。

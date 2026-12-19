# iOS 跨行样式面点按劫持根治（2026-12-15）

> 状态：证据（2026-12-15）
> 结论状态：现行

真机图 `536F2B80-...jpg` + 日志 `2026-12-15_18-19.log`：标签 `#文字` 跨行（行尾 `#文`、次行 `字`），18:13:43–18:14:24 多次 `inline tap hit type=hashtag x=60..150 y=287..304`、`mark edit open at=15+3`，点次行续打文本仍开面板。

## 定因

`MomentEditorTextView.handleAtomTap` 把 `selectionRects(for:)` 多分片 `.reduce(CGRect.null){union}` 成整段包围矩形再 `contains`。跨行面包围矩形覆盖次行整宽，面外续打文本被劫持。全型同账（原子/标记/标签三族同一命中路），非标签专属。

## 根治

命中只认实际字形分片：逐分片 `contains`，最近距认最近分片中心，面板锚认被点分片。面外文本恒落原生光标。卡块未碰。

## 验证

- 静态锁 WRAPTAP-1..3（分片命中/union 负对照/景登记）入 `verify_ios.d/11-g200-g217.sh`。
- 真触摸景 `wrap-tap-real`：hashtag 跨行分片、续打 plain、bold 跨行分片、续打 plain 共 4 目标 idb tap，workflow 断言 opened 与 expect 逐一对应且面 `frags>=2`。
- 模拟器严格 27.2 dispatch 与真机终判待回报，不记达标。

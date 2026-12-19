# Web 引用回车光标落点修复（2026-12-10）

状态：证据 · 已修复待合流，分支 fix/web-quote-enter-cursor；卡块冻结未触；真机终判未报。
> 结论状态：现行

## 症状

用户实报：Web 引用样式内输入文本后回车，光标跑到样式内文本首，应落下一段。

## 定因

两条引用路径逐一实测分诊：

- MD 双态引用（斜杠插入 `> …`、点渲染再编辑）：回车提交后光标正确落下一段段首（Chromium/WebKit、beforeinput-only、组字后回车、下一段空/下一块 MD、光标中段回车均实测正确），无缺陷。
- 真型引用块（手打 `> ` 智能前缀转真型、存量真型引用）：回车走 op_split 旧「待办/引用延续」口径，拆出新空引用块、光标落新引用块段首——即症状「光标在样式内文本首」，续打字继续进引用样式。iOS 同病：两协调器回车分发非空引用走 splitBlock 产同型新块。

旧延续口径与 MD 引用提交落下一段、标题/标注回车落下一段不一致，用户本次实报即改判依据。

## 修复

- Web `op_split`：非空引用并入标题/标注臂——原块整段保留、其后插入空段落并落焦段首；空引用仍走退出臂自身转段落。通用拆分新块类型表删 quote 延续（退役零残留）。
- iOS 两协调器（游程面/块面）：非空引用回车改走 headingEnter（整段保留、插空段落落焦）；空引用仍 exitEmptyBlock。splitBlock 类型映射 quote→paragraph 作直调防线。headingEnter 补 Diag 决策行（EDIT styled-enter 类型/源块→新段）。

## 验证

- 新探针 `tests/probe_quote_enter_cursor.mjs`（入 l1_manifest nightly、verify_rustweb §99）：斜杠 MD 引用回车、点渲染再编辑回车、标题负对照、真型引用回车、手打前缀引用回车五路，断言光标段落段首、引用块恰一处、续打字不回引用。修复前对 1.0.1 dist 实跑真型/手打两路红（光标 btype=quote），其余三路绿。
- verify_ios_static STATIC ALL PASS。

## 未验

iOS 模拟器/真机回车实景（合流 Revyl 补）、真机终判归用户。

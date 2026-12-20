# 归档主题：title-capsule（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 15 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **标题胶囊「双光标 + 输入跳变」根因报告**（2026-12-02，原 audit_title_caret_ghost.md）：根因：桥侧 syncTitleLayout 把原版的「会话快照单向锁存」移植成了「每次按当前文本长度双向重算」。；处置：rust/apps/web/src/editor/bridge.rs：新增会话快照 titleLayoutSnap（focusin 初始化、focusout 销毁）；syncTitleLayout 改为快照单向升级后按快照写样式，写集与原函数逐项不变；升级翻转时发 titleLatch 消息。
- **审计线 B：标题胶囊输入态专项排查（第二代控制器）**（2026-12-02，原 audit_title_input.md）：审计时间：2026-11-26。方法：代码层面逐行排查（用户明示实在测不出从代码层面查）。范围：原版归档实现、Rust Web（title_controller.rs / title.rs / editor.js 桥 / hooks/scroll.rs / styles/editor.css）、原生 iOS（MomentApp.swift TitleDock 段）。定性分三档：proven（代码路径确证）/ inferred（机制存在、…
- **标题胶囊预览态居中根治**（2026-12-02，原 fix_title_capsule_center.md）：预览态标题的呈现链共五层，逐层回源核对（MomentApp.swift EditorHeaderView 段、 TitleTextField.swift、TitleTapCaret.swift、Web title.rs / editor.css 对照）
- **标题胶囊预览态居中二次根治**（2026-12-02，原 fix_title_capsule_center2.md）：MomentApp.swift · titleCapsule 字段修饰链：字段在 .accessibilityHidden(truncated) 后加显式 .frame(maxWidth: .infinity) + 根因注记。要点
- **标题胶囊不能二次编辑——根治报告**（2026-12-02，原 fix_title_capsule_reedit.md）：时间：2026-11-27。对象：原生 iOS MomentApp.swift 的 EditorHeaderView（标题胶囊）。用户真机报障（0.9.53）：标题编辑过一次之后，再点标题胶囊无反应、进不了编辑态。截图实况：胶囊呈截断态（标题超 10 字 + meta 行），即报障发生在长标题呈现态。；处置：字段常驻（titleCapsule 重构）：标题行改为 ZStack { TextField; if truncated { 覆盖…
- **AUD-B-02 落码：标题胶囊口径对齐 Web**（2026-12-02，原 fix_title_capsule_web_align.md）：日期：2026-11-28 批次：0.9.63（未提交，留主线组版） 裁定：全面审计 AUD-B-02 登记的口径源冲突（旧在册口径「恒显全文」与 Rust Web title.rs 现行码非编辑态 10 字截断互斥），用户 2026-11-28 裁定以 Web 现行码 为准绳、原生逐项对齐。本批据此落码。 范围：编辑器标题胶囊（原生 EditorHeaderView 标题段 + TitleTextField.swift +；处置：点按…
- **标题 caret 环根治：空编辑态插入点落占位行缘、偏离中心 23.2**（2026-12-02，原 fix_title_caret_center.md）：非空文本：直通 super.caretRect(for:)，逐字回系统原值。帧环、
- **标题 caret 环改判：空占位光标回开头位（指标纠正，撤销强制居中）**（2026-12-02，原 fix_title_caret_start.md）：
- **标题胶囊短标题不居中（三修）——占位呈现者定案**（2026-12-02，原 fix_title_center_short.md）：日期：2026-11-28 批次：0.9.66 候选 实报：用户 0.9.65 真机——新建无标题篇展示态，胶囊本体在屏幕中央，但标题文字「无标题」贴左、与 meta 行同左缘；用户判读「短字数时标题不居中、只有长文本时才居中」，附截图（本批以该截图为量测对象）。；处置：与一修给覆盖层补 multiline、二修给字段补满宽帧同门：每个呈现者在自己的构造点自带显式居中指令，不在消费方打补丁、不给短标题加特判/补距。
- **标题胶囊真实短标题不居中（四修）——帧链端到端定案**（2026-12-02，原 fix_title_center_short_text.md）：证实：二修对 0.9.63 设备状态的诊断（字段有效帧为内容宽且坐行左缘、偏差 = (行宽 − 标题宽)/2、独「短标题 × 宽 meta」格暴露）——像素量测在案，本批帧链复核与之全合。 证伪：二修的补救机制（弹性帧使「字形块中心恒合行中心」）——0.9.65 真机复报即否证。其断言体系同罪：T24-10 锁的是修饰符字面在位（构造 ≠ 实效）、T24-9 的 centerDeviation 把居中原点写死进算式（originX 按居…
- **标题提交→库回读传播缺口根治（fix_title_commit_propagation）**（2026-12-02，原 fix_title_commit_propagation.md）：标题会话全链（现行源码）；处置：单点收口：commitTitle 是标题提交的唯一漏斗（会话结束/编辑器退出/驱动 resign 三调用点，TC37-2 计数锁），改此一点全漏斗生效。
- **标题胶囊横排点按卡死——根治报告**（2026-12-02，原 fix_title_compact_freeze.md）：时间：2026-11-27。对象：原生 iOS MomentApp.swift 的 EditorHeaderView（标题坞）。用户真机报障（0.9.54）：竖排（列态坞）点标题胶囊可正常进入编辑；下滑进入横排（紧凑坞）后点胶囊，整个页面卡死，只能强退。；处置：实时派生拆名：liveDockCompact（滚动过阈值），段内阈值字面仍仅此一处（T24-3 锁不破）。
- **标题字形环根治（五修）：展示态真实文本在已居中的字段内仍左排**（2026-12-02，原 fix_title_glyph_center.md）：居中段落样式收为一份构造 centerPara（alignment = .center）；
- **编辑页标题胶囊竖排渲染异常根治（0.9.56 真机回归二）**（2026-12-02，原 fix_title_vertical_render.md）：胶囊壳（VStack + padding + .frame(width: capsuleWidth, height: 66) + glassControl）在 B-4 前后逐行同构（git 对照 9d9dd9f ↔ ab3c96e 实证）， 两分支（VStack 竖排 / HStack 横排）调用的是同一个 titleCapsule， B-4 在胶囊内的唯一呈现改动是字段本体。故候选只从字段语义里出；处置：新增 sizeThatFits…
- **截断标题点按落点映射（审计 B-4）——根治实施方案**（2026-12-02，原 plan_title_tap_caret.md）：时间：2026-11-27。性质：只出方案、不落码。对象：原生 iOS 标题胶囊截断态点按落点（审计项 B-4，audit_title_input.md 定性 proven：长标题点按落点映射未实现，光标落位交 UIKit 默认）。

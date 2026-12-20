# 归档主题：slash（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 6 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **审计：斜杠菜单全项 + 纯文本路径 + Markdown 完整适配（2026-11-22）**（2026-12-02，原 audit_markdown_slash.md）：部分适配 / 缺失清单
- **斜杠面板定位根治 + 键盘删块收口 — 取证落盘（停线交接）**（2026-12-02，原 audit_slash_anchor_progress.md）：① 定位公式丢 visualViewport 补偿项 — proven（代码级）。 原版公式（src/app/editor/use-slash.js computeSlashAnchor）的 viewportLeft/Top/Width/Height 全部取 visualViewport（fallback inner*），left/top/翻转判定都带 vv 偏移项。Rust 移植只用 innerWidth/innerHeight。真机…
- **审计报告：斜杠菜单 + Markdown 渲染（Rust Web 版 vs 原版）**（2026-12-02，原 audit_slash_md_report.md）：1. S1 过滤词残渣（主流程数据污染，Enter/点击两路）→ S2 触发面与光标锚点 → S3 行内命令字面标记口径。 2. S4/S5/S6 媒体与卡片存储形状对齐原版工厂 → S7 尾随段 → M1/M2 行内 md 渲染层。 3. M3–M7 覆盖面补齐、S8–S15 与 M8/M9 细节收口。；处置：S1 过滤词残渣（主流程数据污染，Enter/点击两路）→ S2 触发面与光标锚点 → S3 行内命令字面标记口径。
- **审计线 C：斜杠菜单逐项 + 普通文本适配核查**（2026-12-02，原 audit_slash_text.md）：日期：2026-11-26。范围：斜杠菜单 22 条命令 ×（原版 / Web / 原生）三方对照 + 普通文本编辑语义三方对照。只审计、不改代码。
- **确诊：批 2 — 斜杠面板与命令落地（只读确诊，未改产品代码）**（2026-12-02，原 diagnose_batch2_slash.md）：日期：2026-11-23 基准：本地 HEAD 4bf0bfd；源码 rust/apps/web/src/editor.rs、src/editor/bridge.rs、styles/editor.css、lang/zh-CN.json；原版对照 src/app/editor/{slash-model.js,slash-panel.js,use-slash.js}。 口径对齐：landing_plan 批 2 表共 14 行（D-2、D…
- **斜杠菜单新加入项渲染全面排查与根治（fix_slash_menu_new_items）**（2026-12-02，原 fix_slash_menu_new_items.md）：公式链路三层（双端同构）；处置：插入层（原生 MomentEditorModel.swift）：mathInline 在 applyInlineSlash——字面 $ 文本包裹（与高亮 == 同族，不入 runs 标记模型）；mathBlock——$$ 围栏三行夹既有 runs、转 paragraph 块。

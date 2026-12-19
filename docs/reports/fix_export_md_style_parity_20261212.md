# 导出 MD 样式 parity（2026-12-12）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：已被 docs/reports/verify_export_card_crosscheck_20261218.md 取代

分支 `fix/export-md-style-parity`，基线 main `ec91497a`，已合 main。卡块冻结未碰（导出呈现不在冻结面）。

## 定因（高亮黑字）

`mark.moment-highlight` 导出 CSS 只设底色未设字色，吃 UA 默认黑字：iOS `MomentExportStyles.swift`、Web FALLBACK `export.rs:690` 同病。编辑页 iOS 高亮只加底不改字重、字色随正文（Marks 12-08 裁定）；Web 编辑 `.moment-highlight` 为 color text-main + 700。PDF 主路为 HTML 打印面，同 CSS 同病；PDF 自绘 fallback 字色本为 textMain，但含公式段高亮额外加粗，与 12-08 不加粗裁定冲突。

## 修复

- iOS 导出 CSS：mark 加 `color:var(--text-main)`；补 `s/del` 删除线底 `--fill-hover` + pad 0 2px（编辑面 Marks 同值）。
- PDF 自绘：含公式段高亮去 boldVariant，字重随正文。
- Web FALLBACK CSS：mark 加 color + weight700（对齐 Web 编辑）；补 h4/h5/h6、s/del 底、ul/ol/li、hr 渐变、a/wiki、pre 字号行高、math-inline、callout 五变体底、脚注区规则（此前吃 UA 默认）。
- 断言：`fallback_css_md_style_parity` 锁规则在场 + 无 color 旧 mark 负对照，cargo 单测过。

## 全面排查结论

- Web 快照路（编辑页导出，同 CSS 同 DOM）：逐项基本一致，例外 SHELL 覆盖、宽屏 spread 规则失效、任务勾形。
- Web FALLBACK 路（列表多选恒走）：CSS 面已补上列项；结构面仍缺——callout 变体/图标/标题、MD 表格、公式 MathML、标签 chip、脚注在模型渲染层不产出，非 CSS 可补，登记待裁（大改）。
- iOS 导出 HTML：标题/引用/callout/待办/列表/表格/公式/分隔线/链接/标签规则齐（令牌单源、浅深解析），本批补高亮字色与删除线底；callout 图标 SF 符号无 Web 字形、登记近似（既有）。
- 截图对照：`~/workspace/your_files/export-parity/export-{dark,light}.png`（iOS 导出 CSS 渲染夹具），computed mark 深 rgb(255,255,255)、浅 rgb(26,26,26)。

## 未验

真机终判（深色导出高亮白字、PDF 双面）、模拟器导出景、Web 生产域部署后 e2e，归合流/用户。

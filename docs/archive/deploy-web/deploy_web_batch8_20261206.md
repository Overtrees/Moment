# Web 部署批八（2026-12-06）：MD 双态生产化 + 待办翻勾/导出圆勾选 + MIME 嗅探

> 状态：证据层历史记录（部署账）· 适用端 Web · 最近核对 2026-12-06

## 一、范围

承接主干合并与双态合流后的生产部署。两轮上线：

1. 戳 `e121fb3976`（HEAD 约 `ea7639eb`）：MD 双态（含分割线 / 块级公式）、待办预览翻勾、AL-7 落点与 Home/End、导出 HTML 圆勾选、斜杠项数 25、wasm 预算续加。
2. 戳 `8af50a7820`（HEAD `a6ba3d1a`，**现行**）：导出图 MIME 嗅探补 `text/plain`；消费方套马（w3 双态构造、设置语言行、blocks 方向键/callout、诊断页导出）收口后复验。

iOS 同日组版 0.9.126 / build 153，账见 `release_0.9.126.md`。

## 二、验证

- 推前三门：`verify_docs` / `verify_rustweb` / `cargo test` 绿。
- `verify_live`：LIVE == ARCHIVE，现行戳 `8af50a7820`。
- 线上消费方：导出、设置页、块编辑、w3、备份相关套件全绿。
- 未宣称完成：SQLite 翻旗、PDF 阶段二自绘、个人开发者账号相关项。

## 三、沉淀去向

- 口径：`DESIGN.md` 编辑器节（双态 / AL-7 / 圆勾选）。
- 版本：`CHANGELOG.md`、`CONTEXT.md`。
- 可复用：`docs/WORKFLOW.md` §8.13–8.14；`TESTING.md` 套马分诊；`DEVELOPMENT.md` 教训 47–50。

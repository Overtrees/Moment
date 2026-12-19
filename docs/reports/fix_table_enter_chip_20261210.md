# 表格回车丢格 + 代码 chip 压字修复（2026-12-10）

状态：证据 · 已修复，分支 fix/table-enter-chip（bfa1725e）已合 main；卡块冻结未触；真机终判未报。
> 结论状态：现行

## 现象（云端浏览器生产域实测）

1. / 表格→种子打字「项目」→回车落数据行→输入「甲」→回车加行，原行截断为 `| 甲 |`，第二格源码丢失（渲染补空格）。
2. 种子代码块语言 chip「text」压住末行「11:40」末字。

## 定因

1. `.md-src` 无 `white-space: pre-wrap`：`innerText` 折叠连续空格（WebKit 实证 `| 甲 |  |`→`| 甲 | |`），`mdCaretLine` 行长/行首偏移与源码坐标（posFromNode/raw 文本）错位，`table-row` 的 `selectRange(行尾)` 落点提前、插入劈行丢格。iOS 走原始文本坐标（mdEnterTableRow），无同病。
2. spread 宽屏 `.editor-spread pre { padding: 10px 12px }` 特异性高于 `pre[data-lang] { padding-right: 76px }`，chip 尾距预留被吃掉；导出壳同样缺尾距。iOS 已有 trailing 56 预留，无同病。

## 修复

- `editor.css`：`.md-src` 加 `white-space: pre-wrap; overflow-wrap: anywhere`（源码编辑面空格保真，iOS 同口径）；spread 补 `pre[data-lang] { padding-right: 76px }`。
- `export.rs` 导出壳补 `pre[data-lang]{padding-right:76px}`。
- 探针 `tests/probe_table_enter_chip.mjs`（l1_manifest 入册）：宽屏 chip 尾距/末字间隙 + 表格全链原行第二格保留/新行/提交渲染。
- verify_rustweb §98 静态锁。

## 验证

Web 构建成功，自服务 dist WebKit 探针 ALL PASS 9 断言（chip padRight=76、末字间隙 77px、原行 `| 甲 |  |` 保留、新行、提交渲染）。verify_rustweb §98 绿；整档余 6 红与 main 基线同数（editor.js 存量）。iOS 代码层核无同病，未跑模拟器。真机终判归用户；卡块未碰。

# 基础设施批（2026-12-08）：选区 1 红改判 / census 常驻 / harness 共享

> 状态：证据层历史记录 · 适用端 Web+iOS 门禁 · 最近核对 2026-12-08
> 结论状态：现行

三项分段提交：`5c53083` census 常驻、`886f8f7` 选区
改判、`26a45d9` harness 共享；其后 merge main
`c0102e1`（批一）与 `fe6a577`（Phase 3b）。卡块冻结
零触碰，未部署未推送未合 main。

## 1. 原生选区序列化 1 红

- 复现：归档 `2a2c930a62` 起服，
  `probe_char_selection_span` 恰 1 红——跨渲染块选区
  `Selection.toString()` = `"文字\n"`，标题渲染文被剪；
  同场景剪贴板逐字正确（spanText 接管复制路）。
- 定因实证：`.md-preview` 的 `user-select:none` 非成因
  ——注入 `.md-hit, .md-hit * { user-select:text
  !important }` 且 computed 已为 `text` 后仍剪。成因
  为 Chromium 跨 contenteditable 宿主序列化只取锚宿主
  段，属浏览器面，产品无可改点（预览改 CE 破双态）。
- 处置：探针改判锁行为——端点跨预览块 + range 与
  `.md-hit` 相交 + 剪贴板由 `includes` 收紧为逐字全等
  （不弱化）。复跑 ALL PASS。

## 2. ios_static 耗时

- 基线（本机并行负载下）：6m17.9s，user 57.8s +
  sys 28.0s，1046 ✓ STATIC ALL PASS。
- 根源：census 约 919 次调用，每次新起 python3 +
  重读合读面文件 + 临时文件往返。
- 修法：引擎抽单源 `verify_ios_census.py`，常驻
  serve 进程（coproc，长度前缀协议），文件行缓存
  （mtime+size 失效）+ 正则编译缓存跨调用复用，
  `@e/@t` 内容直传免临时文件；起不来回退一次性模式。
  判据与原内嵌 heredoc 逐字等价：多形态样本
  （@f/@a/@+/@q/glob/PI/OF）新旧引擎 rc 与输出一致，
  `@e/@t` 直传与旧临时文件路一致；缓存失效负对照
  （改文件后旧模式恰红、新模式转绿）通过；50 次
  census 调用 0.115s。
- 新版：3m29.1s（同并行负载），user 26.9s +
  sys 16.8s，1046 ✓，✓/✗ 判读行与基线逐字一致。
  merge main `fe6a577` 后复测 **2m59.5s**（user
  25.5s + sys 16.8s，1047 ✓ STATIC ALL PASS），
  3m 目标达成；wall 仍受并行线抢核放大（CPU 合计
  86s→42s）。

## 3. harness 共享

- 新 `tests/lib/harness.mjs`：`makeChecker`
  （ok/L/fails/finish，输出形态与复制版逐字一致）+
  `crc32/zipStore`（与复制版逐字节同形）。
- 迁移：同形三件套（ok/L/fails）65 支 + 多段探针
  2 支逐段迁移；zipStore 逐字同形块 32 支。共 69
  文件，+617/−1046（净删 429 行）。断言语义不变，
  逐支 `node --check` 全过，抽样实跑
  selection_span / md_bistate ALL PASS。
- 未迁移：ok 形态异构的存量探针（约 35 支）保留
  原样，后续按形态分批。

## 4. 门禁账

- verify_rustweb ALL PASS（本树构建 dist，wasm
  4,476,263 B，merge `fe6a577` 前树）。
- verify_docs exit 0（DOCS 索引重生成 552+147）。
- verify_ios_static STATIC ALL PASS 1047 ✓，
  2m59.5s（merge `fe6a577` 后）。
- 探针抽样 selection_span / md_bistate ALL PASS
  （归档 dist 起服）。

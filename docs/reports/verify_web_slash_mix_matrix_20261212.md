# Web 斜杠全项 + 混排矩阵验证（2026-12-12）

状态：证据 · 待合入；真机终判未报。基线 e1f8c450，归档戳 84ba080d52 本机 Chromium 真按键（非生产域点击层，生产域云浏览器另账）。
> 结论状态：已被 docs/reports/audit_editor_inline_20261211.md 取代

## 斜杠全项（除卡片 23 项）

- group0 21 项全链 probe_slash_e2e：217 断言 ALL PASS（插入/渲染样式/点进编辑/单行/多行/回车/空项空行提交）。
- 菜单面+媒体两项 probe_slash_all_extra：ALL PASS（26 行呈现、过滤、ArrowDown、Esc、Enter 插入；image/gallery 占位渲染+尾随段输入+点占位不崩）。
- 相邻混排 probe_mix_adjacent_extra：ALL PASS（标题/todo/列表/引用点进编辑输入点空行完成；同行公式 pill 邻文本编辑）。

## 同行混排矩阵（probe_mix_matrix，198 对已跑）

分类计数：合计 198 对 PASS42/吞段124/样式丢26/点不进2/FAIL4（样式丢含原子单击整选打字替换的量法面 B2，非渲染丢，逐对表注口径）。506 全对未跑，文本类抽样。逐对 JSON 在 your_files/slash-all/mix-matrix-*.json。

定因（代码审计+实测同构）：
- 真行内原子仅 quote/callout/codeBlock 三型（ops.rs 型门、core inline_atom 白名单同集）；段中插入同行成立，单击只整选、子编辑只挂 dblclick，触屏不可达 = 点它进不了编辑。
- heading/todo/bullet/number/table/mathBlock 段中整段转 mdsrc 吞前后文；divider 整段换 --- 文本消失；image/gallery 整段换占位；formula 段中 $$ 落点偏一格成字面。
- 块单独 md-hit 整行宽命中（render.rs 无宽度约束 + .md-preview.block width:100%）= 整行全宽点整行进编辑。
- 样式消失主因 mdsrc 源码↔预览双态切换；原子三面类名（mn-atom/mn-atom-inline）不一，扩集须同步 CSS。

## 本批修复

- 原子已整选再点开子编辑（apply.js openAtomEditor 抽取 + 重开守卫），触屏可达，桌面双击同路。node --check 过；构建/探针复验待串行。

## 待裁定/下批（机制扩集，双端同批）

heading/todo/list/table/mathBlock/divider 原子化扩集：core 白名单+存储形+MD 扩展语法+三面渲染+子编辑+iOS 对等（旧 iOS 落不透明占位保真）。formula 改 $x$ 种子选中。divider 段中保文本拆段。md-hit 收窄命中。止损门过才落地，未落地前不得记混排达标。

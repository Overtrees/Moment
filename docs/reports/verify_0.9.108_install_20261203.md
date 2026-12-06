# 0.9.108 装机桥验证报告（2026-12-03 晚）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

执行面：Moment Bridge（custom.moment-bridge）对装机 0.9.108 / build 135 实跑 release_0.9.108.md 装机待验清单中的桥可达项。结论逐项标 proven / inferred / unknown，不臆造。

## 前置（全 proven）

- `bridge_status`：linkState=connected、paired=true、scopes=[read, write, ops]、指纹 `D5F7 C041 255B 3E3C`（与在册一致）、manifestHash `5dc823228e73f42c74f0c6c07e4a2776341f719a03d769ac6d7a3b3181049f9c`（46 件版，与 0.9.107 装机时同值）。
- `app_state`：appVersion **0.9.108** / build **135**、bootMode normal、dbOpen=true、didLoad=true、memoCount 8、pendingDeletionCount 2、libraryHash `9557009088996729100`、uitestFixtureOrphans 0。篇数与待删计数与 0.9.107 基线一致（8 / 2）；libraryHash 与 107 基线不同值——本轮未做库写操作，该差异归因未查（可能为版本域或用户日常编辑），不作为本轮判读依据，标 unknown。

## 一、export_probe（57 项）：56 过 1 红 —— 乙案主目标达成，视觉面新红一处

- **`pdf_text_body` 转绿（proven）**：PASS，fragments=6。0.9.106/0.9.107 连续两版的红项（一级题/引言/图文说明三段不进文本层）就此闭合，判据未动。
- **Diag 互证（proven）**：本轮探针运行留行两条——`EXPORT pdf supplement added=4`（补录器实际补入 4 段；修复线 §八预期 added=3，探针文档实缺 4 段，量级相符、非异常分支）→ `EXPORT pdf layers textMissing=0 visualMissing=1`。无 `EXPORT pdf supplement failed` 行、无 `EXPORT pdf measure failed` 行：量测面与补录面均未失败、未走回落路（对照 fix_pdf_text_layer_20261203.md §八分流表，三预置分支均不命中）。
- **唯一红 `pdf_visual_body`（proven 红、机制 inferred）**：FAIL，detail `missing=已办`。0.9.107 同探针该项 PASS（visualMissing=0），本版补录后 visualMissing=1——时间序上视觉回退出现在补录引入之后。§八未预置此分支（其期望为 visual 维持 PASS）。推断方向（inferred，归修复线定位）：补录器以 CGPDFContext 重建单页（原页 drawPDFPage 打底 + 不可见文本补绘）回写时，「已办」一处视觉片段（待办状态字）在重建/视觉提取口径下丢失或不可识别；具体机制（重建丢字 vs 视觉提取受 Tr 3 补绘干扰）未定，须修复线以夹具复现分流。
- 其余 PDF 面全过：pdf_pages=1、pdf_text_title chars=184、pdf_bg_color PASS（#d7e7f7 vs 期望 #dae3f0，share 399/768 判过）、pdf_images=4、pdf_made bytes=104727。HTML/MD 面 50 项全过（mdBytes 1006、htmlBytes 20473）。

**本节判读**：乙案（文本层补录）的立项目标——文本层完整——已 proven 达成（textMissing=0、pdf_text_body 绿）；57 项全绿未达，差一项视觉回退，属补录链的次生问题，另立修复项，不否定乙案本体。

## 二、顺手核三项

- **手势页多选条入机：unknown**。桥工具面（46 件）无设置页/手势页内容读面，该条目是否存在于装机手势预览页桥侧不可读；代码面已随 0.9.108 合入（GM220 锁在案）。归用户目检：设置 → 使用技巧 → 手势预览，第二位应为多选条目。
- **长按原生面 Diag 记行：proven 在位**。`diag_search haptic` 命中今日行 `APP multi haptic impact medium`（1 条）——多选进入触感的 Diag 记行已在装机包内实际留痕（该行存在性只读核查，未合成触发；触感本体体感归用户真机终判）。
- **INPUTLAT：仍未落值（proven 空）**。`metrics_input_latency` 返回 totalSamples=0、aggregate 全 null——与 0.9.107 时同状，须用户在编辑页真人实输一段后窗口才落值，桥不合成打字。本轮如实登记，不代填。

## 三、禁区遵守

- 未跑线 G 1000 档 SI（场景 SI 步清理泄漏未修，归场景线）。
- 未对用户库做任何写操作：本轮仅 bridge_status / app_state / export_probe（只读探针面）/ diag_search / metrics_input_latency 只读调用；运行前后计数一致（8 篇 / 待删 2）。

## 四、留账

1. **pdf_visual_body「已办」视觉回退**：归 PDF 补录修复线续修（夹具复现 → 分流重建丢字 / 提取干扰 → 根治后随下一组版复验 57 项全绿）。
2. 手势页多选条、长按真机体感、P-06 VoiceOver 三面、PDF 打印终判：用户面手验项，维持 release_0.9.108.md 清单原样。
3. INPUTLAT：待用户实输后复读回填。

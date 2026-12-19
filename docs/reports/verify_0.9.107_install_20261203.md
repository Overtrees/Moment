# 0.9.107 装机桥验证报告（2026-12-03 晚）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：历史证据

执行面：Moment Bridge（custom.moment-bridge）对装机 0.9.107 / build 134 实跑 release_0.9.107.md 第四节清单。结论逐项标 proven / blocked，不臆造。

## 前置（全 proven）

- `bridge_status`：linkState=connected、paired=true、scopes=[read, write, ops]、指纹 `D5F7 C041 255B 3E3C`（与在册一致）、manifestHash `5dc823228e73f42c74f0c6c07e4a2776341f719a03d769ac6d7a3b3181049f9c`。
- `app_state`：appVersion **0.9.107** / build **134**、bootMode normal、dbOpen=true、memoCount 8、pendingDeletionCount 2、libraryHash `18244822123925814545`、uitestFixtureOrphans 0。

## 一、export_probe（57 项）：56 过 1 红 —— PDF 定叉 = 甲支（proven）

- 唯一红 `pdf_text_body` FAIL：`missing=一级题,引言,图文说明`（与 0.9.106 的 55/56 同签名）。
- 新增 `pdf_visual_body` **PASS**（fragments=6，六片段视觉全识别）；其余 PDF 面全过：pdf_pages=1、pdf_text_title chars=163、pdf_images=4、pdf_made bytes=105820、pdf_bg_color PASS。
- Diag 互证行：`EXPORT pdf layers textMissing=3 visualMissing=0`。
- **定叉结论（甲支）**：三段内容已被绘制进 PDF（视觉通道全过）但不进文本层——故障在 WKWebView.createPDF 的文本层保真，非绘制侧缺陷（乙支排除）。候选修法（另线）：PdfMaker 改走 viewPrintFormatter 打印面（样式表已有 @page/@media print 而 createPDF 不消费）。

## 二、中继 46 件：部署 + 三方对账 OK（proven）

- 装机实读 app 侧 46 件（hash 5dc82322…，与量测线同式复算一致）；部署前线上 list-tools 仅 **44 件**（缺 metrics_open_settle / metrics_input_latency 两描述符）。
- 按现行源 `bridge/relay/deploy.py` 部署（PUT workers/scripts 200、subdomain 200）后 `check_manifest_sync.py --live`：**app 46 / relay 46 / live 46，MANIFEST SYNC OK**。

## 三、P-02 桥场景（全 proven）

- `multiselect_export`（run 773a7e49-da4f）：status done / code ok，五步全 ok——多选视图态回读（multi_active / multi_count_2 / 双行 selected）、ZIP 清单逐项对账 `zip_manifest_exact`（名序=勾选序）、合并 HTML 两分段各自底色+标题在位；跑前后 libraryHash 逐值不变。
- `multiselect_delete`（run 0ebc0cc3-433a，两阶段确认）：status done / code ok，全断言过——批量软删双篇入待删集（both_pending）、撤销组精确（undo_group_exact）、整组撤销恢复 docHash 一致（doc_hash_intact）、再删定删全集消失（both_committed_gone）；跑前后 libraryHash 逐值不变。

## 四、量测首组数值（perf 景 13 档，run 86c1c3d7-3d06）

- **openFirstBlockMs = 89ms**（首个与 Web 同口径的原生开篇首块值）；`metrics_open_settle` 同源行逐字互证：`TRANSITION id=m-1483f0ed-214 kind=open build=3ms anim=609ms firstblock=89ms claim=nams kb=nams`。同景并记：openMs（全落定）616ms、parseMs 3.0ms、searchHitMs 11.0ms / 2 命中、searchMissMs 0.95ms、firstFrameSettleMs 606ms、滚动 frames 386（gt16=3 / gt33=1 / max 33.3ms）。已回填 audit_dev_dimensions_20261203.md §七追记。
- **INPUTLAT 未落值（blocked，如实登记）**：`metrics_input_latency` 两度读窗 totalMatched=0。量测面已入机、工具可读，但窗口须由编辑页真人实输一段触发——桥按设计无正文打字工具、不能合成输入。待用户在任意备忘编辑页实输后同工具复读回填。

## 五、线 G 首搜补跑（13 档，同 run）：三项判读全过（proven）

- `search_incr_single_rebuild` PASS（mode=incr rebuilt=1）；`search_incr_equiv_all_classes` PASS（四类 0 mismatches）；`searchFirstAfterEditMs` = **1.44ms**。
- Diag「SEARCH index sync」见 mode=incr 多行（rebuilt=1、ms 0.0–0.2）；「SEARCH index audit diverge」检索 **0 命中**。已回填 impl_search_index_incremental_20261203.md §五。
- 1000 档未跑：原因见第六节卫生账（同景重跑会再漏一篇），待 SI 步清理修复后补跑。

## 六、卫生账：perf 景 SI 步泄漏自建篇（缺陷登记 + 已恢复基线）

- 现象：perf 景 11 步全 ok、verdict=measured，但总判 **failed / hygiene_failed**——跑后 memoCount 8→9、libraryHash 变（`18244822123925814545`→`10662917997203000036`）。
- 定因（proven）：多出的一篇为 SI 步自建篇 `m-8f65d350-8a2`「增量新篇qx7」（本轮跑内 20:14:50 CST 新建、1 个空段落块），不在 13 篇 perf 夹具 id 集内——**SI 步收尾未清理自建篇**，与 0.9.106 时代同景跑后基线逐值一致的旧账分叉，属本版新面缺陷，归场景线修复（SI 步补清理 + hygiene 负对照）。
- 处置：本线经桥将其软删 + 两阶段定删（快照 snap-1796300243382-2a1739 在案可溯），`app_state` 复读与跑前基线逐值一致（memoCount 8 / pendingDeletionCount 2 / libraryHash `18244822123925814545` / orphans 0）。

## 七、未验面（归属登记）

- P-06 VoiceOver 三面真机走查、PDF 打印效果终判：用户面手验，非桥可达，仍待用户。
- INPUTLAT 首组值：待用户实输后复读（见第四节）。
- 线 G 1000 档首搜量级：待 SI 步清理修复后补跑（见第五、六节）。

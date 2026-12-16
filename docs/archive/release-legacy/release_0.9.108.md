# 0.9.108 发布报告（build 135，现行版）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

## 一、本版内容

基线 `release/0.9.107` 尖 `4698dfdd`。版本笔 0.9.108 / build 135 已落。本版为三分支合流组版（按「验证合并跑」口径：各线只做落码 + 定向断言，全量门禁在合流树上统一跑一次）：

| 件 | 内容 |
|---|---|
| PDF 文本补录乙案（`fix/pdf-text-layer` @ d309e255） | 0.9.107 装机定叉甲支（h1/引言/图文说明三段画进 PDF 却不进文本层，createPDF 保真缺陷）的根治：createPDF 视觉产出不动 + 同 WebView JS 量测三类易缺元素逐行 rect/计算样式 + PDFKit 同式比对、只补缺失段（不可见文本 Tr 3 + 透明色双保险、同尺寸单长页重建、补后自验、失败回落原件 + Diag 记行）；新锁 PL220/PT221。甲案（打印面）因分页等价性缺口经评估不采用 |
| 手势页多选条·原生面（`feat/gesture-preview-multiselect` @ 9b89035f） | 手势预览页补「长按多选」条（原生第二位、Icons.checklist）+ 种子指南试行条 g17 + 五语两键（gestures.multiselect_name/desc）；Web 面同笔在册、部署归 Web 三轮批 |
| 长按触感·原生面（`tune/longpress-feel-native-20261203` @ 3dcc16e0） | 离散长按触发确认反馈：多选进入 UIImpactFeedbackGenerator .medium + Diag 记行、头像长按进入 .light（与拾起/落位同生成器同族，离散触发独立实证、不套用拖拽旧结论）；新锁 LP220 |

合流账：
- 冲突仅 1 处：verify_ios.d/11 段尾 PL220/PT221（PDF 线）与 LP220（长按线）双追加，按并集拼接、判据未动。
- 手势线合流迁移（原笔基于拆分前单体 verify_ios.sh）：GM220 断言组整段迁入 verify_ios.d/11 尾（PL/PT/LP 之后）；GR163 内容基线 16→17 三处改判迁入 verify_ios.d/09；判据一字未动。
- [220] 同号三组（PL/GM/LP）+ [221] PT 分名并存、对账无混。
- 本批无 FFI 变更：契约维持 31 条、bindings 不重生（冒烟步 1 契约测试实算通过即为闭合证据）。
- 构建遍数 178→179（PDF 补录新文件 MomentExportPdfTextLayer.swift 入册，PL220-5 锁）。

## 二、组版与冒烟账

- 本机段：静态段 **862 ✓ / 0 ✗ ALL PASS**（0.9.107 基线 854 + PL220 六项 + GM220 一项 + LP220 一项）；DOCS §三重生成（445 份）；verify_docs 仅 release 一致性一项待本报告落盘即消。
- tree 段：与 Web 三轮批共用 G/H 串行令牌——等其 run_all 收工（约 27 分钟）后取令牌（无同类进程 / 负载 1.30 / /data 余 5.2G / 根卷 2.4G，四项实测）；本批克隆与全部构建产物置 /data 侧（/data/home/work/Moment-108，bundle 同步 md5 双侧一致）。
- 正式全量冒烟（smoke_ios.sh）**第 1 次一次全绿**，`SMOKE ALL GREEN — 可出包`：cargo test --workspace 全过 → FFI 重建 ✓（1m46s）→ 构建 ✓（179 遍）→ verify_ios.sh **1180 ✓ / 0 ✗ ALL PASS**（0.9.107 基线 1171 + PL220 6 + PT221 1 + GM220 1 + LP220 1）。
- 产物：Moment-0.9.108.ipa（0.9.108 / build 135，bundle id com.canopies.moment），**14,579,423 B，md5 `b4dc2ddf01cc5839326580dc8be83aa6`**，分片拉回、本地与 tree md5 逐值一致。

## 三、tree 环境账（如实登记）

- 根卷（16G）一度被压至余 511M：主因是 Web 三轮批工作区（/opt/work/Moment-web-batch3，2.0G）落在根卷——其在用面未动。
- 本批取令牌前按清理规矩处置一项：删已收口的 0.9.107 线 cargo target `/opt/work/b107-target`（1.9G；清前核 `fuser`/cwd 引用为零），根卷回 2.4G。其余目录一概未碰；工具链面（SDK/工具链目录）禁清照旧。
- 本批自身产物（克隆 + rust target + ipa）全在 /data，未给根卷添压。

## 四、装机后待验清单

- 桥 `export_probe` 装机实跑：期望 **57/57 全绿**——`pdf_text_body` 以「文本真在层内」转绿（判据一字未改），Diag `EXPORT pdf layers textMissing=0 visualMissing=0` + `EXPORT pdf supplement added=3`。
- P-06 VoiceOver 三面真机走查（首页卡 / 编辑器图面 / 回收站）。
- 长按真机体感：多选进入 .medium 触感、头像长按 .light 触感、原生多选手势本体存活（SwiftUI 长按面）。
- INPUTLAT 真人实输回填（编辑页实输一段触发输入延迟量测落值）。
- PDF 打印效果终判（用户手看打印预览）。
- 手势预览页目检：多选条在第二位（左滑之后、长按拖拽之前）；新装种子指南 g17 条在位。
- 常规：冷启、首页、编辑保存、设置页版本号显示 0.9.108。
- 留账（非本版面）：线 G 1000 档 SI 补跑须先修场景 SI 步清理泄漏、本版未跑；回收页占用算入正文（fix/recycle-footprint-content）归 0.9.109。

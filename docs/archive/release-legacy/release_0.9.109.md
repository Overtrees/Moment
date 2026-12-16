# 0.9.109 发布报告（build 136，现行版）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）

## 一、本版内容

基线 `release/0.9.108` 尖 `289de701`。版本笔 0.9.109 / build 136 已落。本版为三分支合流组版（按「验证合并跑」口径：各线只做落码 + 定向断言，全量门禁在合流树上统一跑一次）：

| 件 | 内容 |
|---|---|
| 回收页占用算入内容载荷（`fix/recycle-footprint-content` @ 72edbe7b） | 回收页「占用」口径由「仅独占附件可释放字节」扩为「附件可释放字节 + 待删各篇内容载荷字节」：逐块只计实际内容（文本 UTF-8、卡片 meta 序列化、url/name/title/caption、gallery 条目），结构包装与附件引用不计，空篇恰为 0（正对照入三层测试）；core 载荷单点 + storage 逐篇读面 + FFI `memo_content_sizes_json`（契约 31→32、bindgen 重生、既有 checksum 零漂移）；呈现侧双源降级（内容源失败只计附件面不清零）+ Diag `RECYCLE footprint` 记行 |
| PDF 补录增量叠加（`fix/pdf-supplement-visual` @ 528c6b7c） | 0.9.108 装机桥验新红（`pdf_visual_body` 浅色缺「已办」片段）的根治：定因整页重建重编码内容流、光栅微变使最弱灰字间歇跌破识别阈值（深色 6 连跑全过、干扰支机制级排除）；补录主路改增量叠加——原件字节严格前缀保全、基页内容流逐字节不动，只在尾部追加不可见文本层，重建降为回落路，失败整件回落原件；新文件 MomentExportPdfAppend.swift（纯核心 PdfAppendCore）+ 新组 PV222；落码期字体落点真 bug 经严格解析器抓出已根治并加锁 |
| 展开计数格式化·原生面（`fix/expand-count-format-20261203` @ 15e17186） | 时间流分组折叠态「展开 N 条」计数格式化（用户定案：缩写恒 1 位小数、整数部分 ≤3 位、再大跳档；单位按语言自动——中文 万/亿、日韩同系、英文 k/M/B）；原生单点纯核心 `ExpandCountCore` + 门面消费 LangStore；五语边界 35 例 + 负对照扫掠；新锁 CF222。Web 面同规单点已落码、归下一轮 Web 合流批 |

合流账：
- 冲突处置（保并集）：verify 分段 11 尾 PV222 与 CF222 两 [222] 组同位追加冲突，按「已合并前缀 + PV222 全组 + CF222 全组 + 共同页脚」重构，两组各恰一份、判据未动；DOCS.md 冲突取一侧后由生成器重生成（450 份 reports）。
- [222] 双组 PV/CF 同号分名对账无混；FFI 契约 31→32 双向一致（ffi 契约断言恰 32 条、bindings `memoContentSizesJson` 在位、冒烟步 1 契约测试实算通过）。
- 构建遍数 179→180（PDF 增量叠加新文件 MomentExportPdfAppend.swift 入册）。

## 二、组版与冒烟账

- 本机段：静态段 **STATIC ALL PASS（862 ✓ / 0 ✗）**（[222] 两组属 TREE 类、归 tree 全量实跑）；合流分支 `release/0.9.109` @ ecf00fb2 推送。
- tree 首跑冒烟（2026-12-03 晚）：前三步全过（cargo 全测 ✓、FFI 重建 ✓、ipa 构建 ✓），第 4 步 verify **2 红**（986 ✓ 时收尾），同源定因 proven——均为展开计数载荷新引入：① I5 全量 CJK 门：单位后缀表字面量（萬/億/兆/万/亿）未归类；② SD141-4 派生形态学表驱动：门面 `ExpandCount` 引用 LangStore 破了 MomentHomeRows.swift 的自含契约（派生核心纯 Foundation）。
- 根治笔 `72772853`：门面迁 MomentHomeGrid.swift（消费文件、语言状态在域内），HomeRows 只留纯核心 + CF222-1 随迁并加「HomeRows 零 LangStore 引用」负断言；单位后缀按 I5 门既有惯例以「文件+值集」限定归类（数据值、非界面文案）。本地实证全过：SD141-4 夹具 HOME_ROWS_PASS、I5 段 PASS、CF222-1 OK、HomeRows 独立 typecheck OK、静态段 STATIC ALL PASS。
- tree 重跑冒烟（2026-12-04，用户批准后续行）：令牌四查复核全过（无同类进程 / 负载 0.24 / /data 余 2.9G / 根卷余 2.8G）；`smoke_ios.sh` 四步**一次全绿**，`SMOKE ALL GREEN — 可出包`：cargo test --workspace 全过 → FFI 重建 ✓ → 构建 ✓（180 遍）→ verify_ios.sh **1184 ✓ / 0 ✗ ALL PASS**（0.9.108 基线 1180 + 4：PV222/CF222 两组与 RP218 内容面随迁）。
- 产物：Moment-0.9.109.ipa（0.9.109 / build 136，bundle id com.canopies.moment），**14,628,372 B，md5 `83a15e98b0664044971aa5ec511d3ddf`**，分片拉回、本地与 tree md5 逐值一致。

## 三、tree 环境账（如实登记）

- 首跑第 1 步时 /data 一度压至余 0.2G：核无在跑进程引用后，清已收口线工作区四处（逐项列账于组版线报告），/data 回至余 2.9G；工具链面与在跑克隆未碰。
- 本批克隆复用 /data/home/work/Moment-108（守磁盘水位），构建产物置 /data 侧。

## 四、装机后待验清单

- 桥 `export_probe` **浅色模式**连跑 ≥3 次：期望 **57/57 全绿**（visual 与 text 同时绿），Diag 见 `EXPORT pdf supplement path=append`；若为 rebuild，按同趟 failed 原因串回主线。
- 回收页占用三查：① 现有两空篇仍显 0B；② 长文篇入回收站后占用约等于其文本量级；③ Diag `RECYCLE footprint` 记行 `textSrc=ok`。
- 大计数折叠钮目检：分组折叠态「展开 12.3万条」式呈现（恒 1 位小数、整数 ≤3 位）。
- 常规：冷启、首页、编辑保存、设置页版本号显示 0.9.109。
- 存量顺延（非本版新增）：P-06 VoiceOver 三面真机走查、手势预览页多选条目检、PDF 打印效果终判；线 G 1000 档 SI 补跑仍须先修场景 SI 步清理泄漏，未跑。

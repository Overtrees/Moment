# 0.9.117 发布报告（build 144，现行版）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）

## 一、本版内容

基线 `release/0.9.116` 尖 `e0161370`。**三线合流批**：116 装机后用户三报逐项根治——导出待办行左间距（量测定因：文字起点 PDF 14.9% vs 编辑页 22.0%）、跨行选择（用户质询后存在性定性落「从未实现」）、hashtag 卡面映射全链（含四维交代）。版本笔 0.9.117 / build 144 与本报告同笔落（D4 提交顺序不变量）。合流账见 merge_09117_20261204.md；tree 冒烟归主线直执（组版账 §二回填）。

| 件 | 内容 |
|---|---|
| 导出待办行收敛（111e662e） | 定因：两导出面待办值（圆 20 固定/文字 +30/顶对齐/已办仅变灰）为导出整链重写的自带近似、自始未与编辑页规格对表，自绘阶段一按快照抄入。根治：8 量逐项收敛（行内距 8、44 槽、圆径 `--todo-d` 单点 = min(title2 派生 22, 30)、文字 +62、居中对齐、已办删除线双面补齐）；export_probe 101→106 新增 todoRowFrame 双面几何项 + 负对照（期望以实测带锚按比例推导）。附带结案：pdf_geo_narrow_control 为期望口径问题（打印布局视口 ≈765 CSS px、缩放 0.8），判据按 R51 改判双侧带 [0.170, 0.225] 注血统 |
| 跨行选择首次实现（e93ee072） | 定性 (a) 从未实现：git 考古（选区代码全史只有分工/状态三层、无一笔增删拖动相）+ 全树普查（文本面 touchesMoved 零覆写）+ 113 报告自证（「滚动面偷拖」登记为未证推测、明确不落码；C2 真手指项①自首报从未通过）。116 在装 Diag 对账与无让行形态一致（选区单次跳变、滚动 600pt 选区冻结）。根治：EditorTextView 对自有长按/pan 识别器挂状态观测（只观测不改仲裁），began 即按拾起引擎同式锁祖先滚动让行，终态/失焦/离窗三面幂等释放；否决裁决同点记行 `EDIT sel veto`（红线第 9 条缺口同批补齐）；新组 [246] SD246（合流改判，见合流账） |
| hashtag 全链根治（aeedec19） | 两定因 proven：① 派生取材只扫段落首子文本、对 run 分段敏感——斜杠插入产出的分段形漏检、且呈截断错值（宿主 9 例实测：单 run 全过、分段三变体全红）；② IME 组字提交拍是成形触发真空（组字期守卫恒放行、提交拍全量同步无成形动作、提交后刷新面守卫排除活块——IME 回车恒不成形与非 IME 回车同拍成形不对称，代码层坐实）。根治：派生取材换 `paraPlainTexts` 拼接基面（扫描本体/去重/上限 3 不动，宿主 11 例全过）；协调器 wasComposing 旗 + 提交拍单点成形（`EDIT hashtag commit-form` 记行）；检测路补齐（memoSummary tags 字段、home.row tags 键、tagscan 换同基面、新桥景 home_card_tags / home_card_tagonly、hashtag_pill_roundtrip 扩 IME 模拟步 7/8、新锁 [245] HT245 + [245b]）。四维：实时 = persist→touchMemos 事件链已证；准确 = 落盘真值函数 + 缓存键含内容版本、截断错值灭失；完整 = 跨 run 不丢、整段单标签三变体命中、删后零残留；可靠 = 派生纯函数空集回落、Diag 四面记行 + 桥景三面同值可判读。Web 同病（summarize_uncached 首子取材）只登记、归 Web 批六另线 |

## 二、组版与冒烟账

- **合流硬门终局**：`MERGE GATE PASS head=db489c8e`（版本笔；合流树静态段 STATIC ALL PASS——三线新组 [234] PR234-24..26 / [245] HT245 + [245b] / [246] SD246 全绿，组号撞号与 DOCS 索引冲突收口见合流账）。
- tree 同步 / 冒烟 / 出包（主线直执，2026-12-04）：bundle 单段（^570cb6dd，81,537 B）同步后 `smoke_ios.sh` 四阶 **SMOKE ALL GREEN**（cargo test --workspace / FFI 静态库重建 / ipa 构建 / verify_ios.sh 全量，含 export_probe 夹具面与三线新断言组全绿）。
- ipa `Moment-0.9.117.ipa` 14,913,920 B、md5 ded303db7fdb6a0be497b16bb6eb067f（tree 与本机拉回逐值一致）。

## 三、装机后待验清单（WORKFLOW 8.6 增量包）

- 固定包：export_probe（应 106 项；旧账四红——pdf_text_body / pdf_text_controls / pdf_visual_body / pdf_long_tail——归阶段二不判）+ 核心场景 15 一趟（116 未跑全的随本版补齐）+ bg_sheet_remove_refresh（116 遗留待验）。
- 待办几何：新项 pdf_todo_geo / pdf_draw_todo_geo / html_todo_geo + 双负对照全过；用户同篇《装修踩坑清单》重导比对（格式化器面文字 ≈0.181、自绘面 ≈0.202、圆 ≈0.12–0.13），两行待办勾选垂直居中、已办删除线双面各一验。
- 跨行选择：桥景 editor_selection_crossline 全步绿（含新步 selection drag observation armed 与 veto 双断言）；用户真手指四行时序对位（`EDIT sel veto allow=1` → `EDIT sel drag began` + `EDIT sel lock on` → span 中间签名连续且无 SCROLL 行 → `ended` + `lock off`），手柄拖变体看 kind=pan。
- hashtag：uitest_run home_card_tags / home_card_tagonly 三面同值；hashtag_pill_roundtrip 步 7/8（IME 模拟成形 + commit-form 记行）；notes_list 读用户目标篇 tags 非空（存量分段形无需改数据、新取材直接治愈）；用户中文输入回车当场成形人眼复核。若目标篇 tags 仍空且 tagscan 命中 → 其 # 在非段落块、属扩围待用户裁（双端另线）。
- 阶段二启动门：本版增量包全过后，PDF 自绘阶段二线（B1–B5）按计划启动。

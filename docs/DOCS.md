# Moment 文档总索引（DOCS.md）

> **文档元信息**：状态【现行】· 适用端【双端】· 最近核对 2026-12-08
> 定位：全仓 Markdown 总索引：三级分层定位与处置账。
> 事实源：文档分层与索引以本文为准；更新触发：任何文档新增、改名或退役时。


> 全仓 Markdown 的总目录：先按本页三级定位，再进原文。
> 盘点口径：全仓 Markdown 按三级分层——根目录现行、`docs/` 现行（本页 + WORKFLOW + 四期阶段回顾 + 用户向 3 份）、模块内现行说明、`docs/reports/` 证据层、`docs/archive/` 归档层。**份数不在本文头部写死**（判据：头部散文写死份数曾三现漂移——根目录 8/9/10 份、全仓 457→470→472）；证据层与归档层的份数以第三节生成名录的节/组标题为准（脚本生成、随文件增减自动跟随，生成纪律见 `DEVELOPMENT.md` 第七章 7.7），历史时点的数量账与每笔处置见文末处置账。覆盖排查见 `audit_docs_coverage_20261202.md`；结构治理批的逐份账见 `fix_docs_structure_20261202.md`。
> reports 是历史证据层：原则上不删原文、不改原文；结论以根规范与本页分级为准，reports 只作证据回溯。

## 一、现行必读

接管开发按此顺序读，前四份读完即可独立推进：

- [`CONTEXT.md`](../CONTEXT.md) — 项目全景与现状一页纸：是什么、双端状态、地址与现行戳、文档缺口。【双端】
- [`docs/WORKFLOW.md`](./WORKFLOW.md) — 全链路工作流交接手册：双机分工、日常定向与出包门分层、落码→传包→冒烟→取包→推送命令链、质量门、运维面与可复用链路（含 8.15 大批量任务多代理并行 + 动态补位批处理机制）。【双端 · iOS 主线】
- [`DEVELOPMENT.md`](../DEVELOPMENT.md) — 工程红线全文：开发规范六条、数据与存储纪律、测试纪律、部署与推送纪律、多人/同步边界。**含「教训沉淀」章节（原《教训沉淀》独立文件已合并入本文，不再单列）**——已实证的坑（现象→根因→规矩）查该章节。【双端】
- [`ARCHITECTURE.md`](../ARCHITECTURE.md) — Rust 版结构与流向：scheme-B 总体架构、运行单元、数据架构与模块接缝。【Web】
- [`DESIGN.md`](../DESIGN.md) — 已定案 UI/UX 口径及出处：浮层、图标、编辑器、列表与图片、存储呈现。【双端 · 同规异法】
- [`PLATFORM.md`](../PLATFORM.md) — 平台区分总则【双端治理】：议题先问三件事定同治/同规异法/分治，附现行 28 议题盘点表与文档标注规范。
- [`CHANGELOG.md`](../CHANGELOG.md) — 版本账：Rust 版生产里程碑、iOS 原生版里程碑与原版版本史。【双端】
- [`TESTING.md`](../TESTING.md) — Rust Web 回归测试矩阵与现行守门清单（日常按改动点与联动消费方分流，Web 入口 `tests/run_scenarios.sh`，iOS MCP 测试桥入口 `tests/run_ios_scenarios.sh`；全套与静态门）。【Web】
- [`PUSH.md`](../PUSH.md) — 跳转页：推送流程已并入 WORKFLOW 3.7，钥匙串规矩见 WORKFLOW 2.4。【双端 · 同治】
- [`README.md`](../README.md) — 项目门面与文档索引：在线体验入口、特性与上手说明。【双端】
- [`docs/DOCS.md`](./DOCS.md) — 本页：全量文档总索引与处置账。【双端】

## 二、按主题查阅

### 用户向（使用者读，说人话、无内部代号）

- [`docs/user/guide.md`](./user/guide.md) — 使用说明：记笔记与块编辑、卡片与图片、搜索、双栏、单篇导出、设置项与备份迁移入口。
- [`docs/user/data-safety.md`](./user/data-safety.md) — 数据安全：数据只存本机、无云端同步的现状、ZIP 备份保全与整包替换口径、会丢数据的操作红线。
- [`docs/user/troubleshooting.md`](./user/troubleshooting.md) — 故障自救：救援层入口与修复启动边界、iOS 闪退处置、找开发者时要带的诊断与信息。
- [`README.en.md`](../README.en.md) — 英文版 README：与中文版同结构、按现行事实写，中英互链。

### 阶段回顾

- [`docs/retrospect-2026-11-21-27.md`](./retrospect-2026-11-21-27.md) — 2026-11-21→27 高密度迭代周的阶段回顾：事实脊柱、定案口径与该周 reports 索引。
- [`docs/retrospect-2026-11-25-12-02.md`](./retrospect-2026-11-25-12-02.md) — 2026-11-25→12-02 阶段回顾：Web 与 iOS 分章按主题归并（定因/机制/断言锁编号），衔接上期。
- [`docs/retrospect-2026-12-02-03.md`](./retrospect-2026-12-02-03.md) — 2026-12-02→03 阶段回顾（consolidate 汇总入册）。
- [`docs/retrospect-2026-12-03-06.md`](./retrospect-2026-12-03-06.md) — 2026-12-03→06 阶段回顾：Web 批一至批七、原生 0.9.103→0.9.125、MD 双态与游程呈现（回顾截稿时双态尚未部署；其后部署与 0.9.126 以 `CONTEXT.md` / `CHANGELOG.md` 为准，回顾正文不回改）。

### 主题链（reports 内按链查，结论先行）

证据层按主题成链；查一条链先读链尾结论报告与长期文档承接点，过程报告只在追溯时翻。已结链定期打包入 `docs/archive/`（见下「历史链归档」），在途链留在 reports：

- **MD 双态与菜单**：原生 `fix_editor_md_dual_state_20261205.md`（双态整批）→ `audit_md_menu_census_20261205.md`（逐项普查）→ `fix_native_123_verdicts_20261205.md`（hashtag 蓝字形、拾起打磨）；Web `plan_web_md_bistate_core_20261205.md` → `impl_web_md_bistate_view_20261205.md` → `impl_web_md_bistate_apply_20261205.md`（已部署）；待办翻勾 / 分割线 / 块级公式 / AL-7 见 `release_0.9.126.md` 与 `deploy_web_batch8_20261206.md`。现行口径 `DESIGN.md` 编辑器节。
- **游程呈现**：`fix_run_decor_carrier_20261205.md` → `fix_run_present_residuals_20261205.md`；教训入 `DEVELOPMENT.md` 六章 35–37。Web S5 运行面仍未全结，见 `CONTEXT.md`。
- **导出保真**：`audit_export_fidelity_20261203.md` → `impl_export_snapshot_rewrite_20261203.md` → `audit_export_md_fidelity_20261205.md`；圆勾选与 MIME 嗅探见 `release_0.9.126.md`；PDF 阶段二 `plan_pdf_selfdraw_stage2_20261204.md`（未启动）。
- **工具栏与键盘停靠**：`release_0.9.125.md`；教训入 `DEVELOPMENT.md` 六章 41/43。
- **Web 合流 / 部署批**：`deploy_web_merge_batch_20261203.md` 起至 `deploy_web_batch7_20261205.md`，现行生产戳见 `deploy_web_batch8_20261206.md`（`8af50a7820`）；版本账 `CHANGELOG.md`。
- **主干合并**：2026-12-06 起 `main` 为双端真源；处置账见文末「主干合并批」；现行状态 `CONTEXT.md`。
- **探针与门禁**：`probe_drift_rootfix_20261206.md`；日常分流与套马分诊见 `TESTING.md`；线上红分诊 / 锁面收口见 `docs/WORKFLOW.md` §8.13–8.14；教训 47–50 见 `DEVELOPMENT.md` 六章。
- **开屏**（已打包归档）：`docs/archive/splash/`（15 份 + INDEX）；现行口径 `CONTEXT.md` / `DESIGN.md`。
- **状态栏**（已打包归档）：`docs/archive/statusbar/`（链首 INDEX）；现行口径 `DESIGN.md`。
- **标题胶囊**（已打包归档）：`docs/archive/title-capsule/`（链首 INDEX）；现行口径 `DESIGN.md` 编辑器节。

### 工程治理（清单与门禁）

- [`docs/REGISTRY_CHECKLIST.md`](./REGISTRY_CHECKLIST.md) — 新增呈现面登记清单：全仓登记册（I5/MD64/AX218/DiagCoverage/锁号/种子/手势页/桥面 + Web §54/§8）收敛单点，功能线派单与报告逐项引用打勾；组版合流前硬门见 DEVELOPMENT.md R50。【双端】

### 存储 Worker（SQLite 接入专题，rust/apps/storage-worker/）【Web】

- `PHASE2_REPORT.md` — SQLite 接入阶段二报告：Worker 桥切换口径与迁移演练结果。
- `PHASE3_DESIGN.md` — 阶段三设计定案稿：双写对账观察期策略与正式切换判据。
- `PHASE3_REPORT.md` — 阶段三落地报告：双写对账实现、基线对齐与部署结果。
- `DEVICE_GATE_CHECKLIST.md` — SQLite 测试站真机检查清单（独立测试站，与正式版数据互不相通）。

### 技术验证（spike）与模块内说明

- `SPIKE.md`（rust/apps/ios/spike/）— iOS 阶段 1 spike：Web 壳与原生壳双路对比与三判据试法。
- `SPIKE_REPORT.md`（rust/apps/sqlite-spike/）— SQLite 接入阶段一构建 spike：路线 ①′ 能构建、能跑、能落盘的实测。
- `README.md`（rust/apps/ios/app/icon-src/）— 图标与开屏静态帧的唯一真源说明：Assets.car 编译输入与回填流程。
- `README.md`（rust/crates/core/tests/fixtures/）— 迁移通道回归语料（测试夹具）的来源与脱敏口径。

### 历史链归档（docs/archive/，按链打包）

已执行完毕的历史链 2026-12-02 起按链打包入 `docs/archive/<链名>/`，链首 `INDEX.md` 为链索引（链内清单 + 沿革），全量名录见第三节归档组：

- `docs/archive/selftest/` — UI 自检驱动与覆盖矩阵链（方案 / U0 / U1 / 覆盖矩阵 / U2·U3·U5 / U4a / U4b）；现行守门清单见 `TESTING.md`。
- `docs/archive/slash/` — 斜杠菜单审计→确诊→根治链；现行口径见 `DESIGN.md` 编辑器节与 `TESTING.md` 斜杠探针行。
- `docs/archive/audit-batches/` — 全面排查/修复批次链（排查批 C/D/F、审计批 3/4/6、修复批 J2/K）。
- 另三链挂在其主题文档：上帝文件拆分链 `docs/archive/godfile-split/`（`DEVELOPMENT.md` 一.12）、总落码清单 `docs/archive/landing/`（`CONTEXT.md`）、MCP 桥 M1–M3 链 `docs/archive/bridge/`（`docs/WORKFLOW.md` 5.4）。
- 2026-12-06 打包批新增八链：`docs/archive/statusbar/`（状态栏字色 12 份）、`docs/archive/title-capsule/`（标题胶囊 15 份）、`docs/archive/undo/`（撤销 7 份）、`docs/archive/seed/`（种子集 8 份）、`docs/archive/docs-governance/`（2026-12-02 文档治理 13 份）、`docs/archive/ci-gates/`（CI 门禁 4 份）、`docs/archive/gallery/`（画廊添加 5 份）、`docs/archive/weather/`（天气 10 份），链首各留 `INDEX.md`。

### 原版参照（已降级证据层，见文末处置账）

- 原版工程与视觉规范已移入 `docs/reports/` 证据层（`engineering-notes.md`、`moment-visual-language.md`，见「其他单件 / 小组」组），不再平级列为现行参照；现行口径以根规范为准，视觉规范的现行内容已并入 `DESIGN.md`。

## 三、历史归档：docs/reports/（795 份）与 docs/archive/（147 份）

> **本节由脚本生成，勿手改。** 生成命令：`python3 scripts/gen_docs_index.py`（生成纪律见 `DEVELOPMENT.md` 第七章 7.7）。新报告只需把文件落入 `docs/reports/` 再跑一次生成即入册；`scripts/verify_docs.sh` 的 D3 对本节与生成结果逐字对账。

按文件名前缀分组。每组先给用途，组内逐份列文件名与一句话用途（= 各报告标题行原文，不再二次手写）。全量覆盖，不遗漏。

### fix_* — 修复线（371 份）

单点缺陷或机制问题的定因、根治落码与防回归断言记录，是 reports 的主体。

- `fix_adjudicate_0993_cells.md` — fix_adjudicate_0993_cells — 0.9.93 装机判读三格未决项裁定 + 场景前提根治 + 聚焦 G3 补格
- `fix_adjudicate_0994_cells.md` — 0.9.94 装机判读三格未决项裁定（fix/adjudicate-0994-cells）
- `fix_adjudicate_0995_cells.md` — fix_adjudicate_0995_cells — 0.9.95 装机判读两格未决裁定
- `fix_attach_picker_video_async_20261211.md` — 附件选择/视频异步落地（2026-12-11）
- `fix_attachment_radius_wide.md` — 附件行宽屏圆角恢复 22——小批根治报告
- `fix_audit_0962_b127.md` — 审计 0.9.62 批 1+2+7 落码报告（fix_audit_0962_b127）
- `fix_avatar_dino_position.md` — 头像恐龙圆内构图调整（fix_avatar_dino_position）
- `fix_avatar_longpress_dead.md` — 头像长按没反应根治 — fix_avatar_longpress_dead
- `fix_b2_attachment_coverage_20261203.md` — B-2 附件覆盖校验根治（导入覆盖门 + ATTACH_DIRTY + 冷启附件面对账）
- `fix_b4_renormalize_isolation_20261203.md` — B-4 根治：renormalize 逐篇隔离 + cmd_init 降级（fix_b4_renormalize_isolation）
- `fix_b5_b8_20261203.md` — B-5 占用出口 + B-8 导入去克隆 根治报告（2026-12-03）
- `fix_b7_b1_save_chain_20261203.md` — B-7+B-1 保存链根治报告（2026-12-03）
- `fix_backup_dialog_glass_20261214.md` — 备份确认弹窗玻璃适配 + 备份文案精准化（2026-12-14）
- `fix_backup_zip_cap.md` — 备份 ZIP 50MiB 上限顶穿根治（fix_backup_zip_cap）
- `fix_banner_editor_stack_20261207.md` — 无痕横幅编辑页特有透明叠字定因与修复（2026-12-07）
- `fix_banner_hint_slot_20261208.md` — 无痕横幅黑块修复：手势提示条纳入底部槽位协调（2026-12-08）
- `fix_bg_apply_instant.md` — 换图不即时生效第四轮根治：willSet 时序断点与传播链收口（fix_bg_apply_instant）
- `fix_bg_bottom_band_5.md` — 背景底部带区第五轮根治：背景子系统整面重构（fix_bg_bottom_band_5）
- `fix_bg_bottom_edge.md` — 背景图底部白带残存定界 + 承载结构重构（fix_bg_bottom_edge）
- `fix_bg_extreme_blur_band.md` — 背景填充第三态：极端短缺改模糊延展带（fix_bg_extreme_blur_band）
- `fix_bg_first_entry_flash.md` — 图背景备忘冷首入闪空根治（fix_bg_first_entry_flash）
- `fix_bg_image_edges.md` — 编辑页背景图顶部/底部渲染异常 · 排查与根治
- `fix_bg_sheet_remove_stale_20261204.md` — 背景底表移除图片后按钮布局不刷新根治（fix_bg_sheet_remove_stale）
- `fix_bg_sheet_remove_stale_r2_20261204.md` — 背景底表移除刷新彻底根治（fix_bg_sheet_remove_stale_r2）
- `fix_bg_transition_flash.md` — 自定义背景图笔记过渡闪白根治（fix_bg_transition_flash）
- `fix_bridge_calls_safearea.md` — 桥设置页「最近调用」底部实心栏根治（fix_bridge_calls_safearea）
- `fix_bridge_pairing_inapp.md` — MCP 桥配对去 Safari 跳转、改 App 内确认（fix_bridge_pairing_inapp）
- `fix_bridge_pairing_state.md` — 桥配对状态根治：中继已 paired、App 仍显示未配对
- `fix_bridge_presentation_trio.md` — 桥呈现小批三项根治——只读准备与设计（停门待放行）
- `fix_bridge_recent_calls_cards.md` — 桥设置页「最近调用」卡片式 + 高度自适应内滚（fix_bridge_recent_calls_cards）
- `fix_bridge_reconnect_flow.md` — 已配对每次进入 App 仍走可见链接流程：双版本定因与机制级根治清单（2026-11-27）
- `fix_bridge_return_step4_adjudicate.md` — 桥腿步 4 三轮同签名归属裁定（fix_bridge_return_step4_adjudicate）
- `fix_bridge_stability.md` — 桥稳定性全面根治：偶发连不上定因与全链修复（2026-11-27）
- `fix_bridge_verify_followups.md` — 0.9.71 装机桥验收遗留四项：定性与修复（fix_bridge_verify_followups）
- `fix_c3_data_plane_20261207.md` — C3 proven 数据面七项核实与根治（2026-12-07）
- `fix_callout_trailing_para.md` — 原生 callout 尾随空段与 Web 全等微批
- `fix_card_align_native_runtime_20261204.md` — 卡面对齐原生运行时复核与根治（fix_card_align_native_runtime_20261204）
- `fix_card_edit_chrome_lifecycle.md` — 卡编辑态蓝框三轴根治（fix_card_edit_chrome_lifecycle）
- `fix_card_edit_image_transitions.md` — 卡片编辑态选图换面根治（fix_card_edit_image_transitions）
- `fix_card_radius.md` — 卡片圆角全面排查与根治 + 动态圆角适配机制（0.9.52，未提交）
- `fix_card_skeleton_face_color.md` — 卡骨架/占位面颜色统一（fix_card_skeleton_face_color）
- `fix_card_zone_divider.md` — 复合卡图/文接缝分割线（fix_card_zone_divider）
- `fix_caret_blank_line_20261210.md` — 空白行光标变短修复（2026-12-10）
- `fix_carryover_adjudicate.md` — fix_carryover_adjudicate — 0.9.92 结转格两项首跑红裁定
- `fix_ci_red_101_20261210.md` — CI 红修复：1.0.1 修复批（2026-12-10）
- `fix_ci_speed_20261213.md` — Actions ios-simulator 提速审计（2026-12-13）
- `fix_consecutive_delete_crash.md` — 连删闪退全面排查 + 根治（fix_consecutive_delete_crash）
- `fix_cover_bucket.md` — 首页封面 P2 根治——封面同桶 2048 + 独立解码池（fix_cover_bucket）
- `fix_cover_fid_follow.md` — 首页封面不跟随 fid 替换 + 内容变更收敛全类普查根治（fix_cover_fid_follow）
- `fix_cover_register_forensics.md` — 第 6 步三版同红纠正线：封面登记真机路径取证（fix_cover_register_forensics）
- `fix_create_transition_flicker.md` — 新建过渡闪根治（fix_create_transition_flicker）
- `fix_dark_mode_full.md` — 深色模式适配全面排查根治（fix_dark_mode_full）
- `fix_delete_crash_0981.md` — 0.9.81 首页单删闪退根治（fix_delete_crash_0981）
- `fix_demo_backfill_after_import.md` — 导入后演示篇回填根治（fix_demo_backfill_after_import）
- `fix_diag_archive_capsule.md` — 诊断页历史归档胶囊横向留白优化（fix_diag_archive_capsule）
- `fix_diag_cap_2000.md` — Diag 当天环扩容 300 → 2000（双端同步）落地报告（2026-11-28）
- `fix_diag_page_perf.md` — 日志两页打开慢根治（fix_diag_page_perf）
- `fix_diag_pages_narrow.md` — AUD-C-02 落码：诊断页与日志视窗页纳入宽屏 720 收窄
- `fix_diaglog_header_spacing.md` — 日志视窗页页头图标钮 + 黑卡间距同源（用户 2026-11-28 实报）
- `fix_doc_comment_drift_20261206.md` — 注释错位与目录描述漂移根治（fix_doc_comment_drift_20261206）
- `fix_donecapsule_retract.md` — 完成胶囊不回缩根治报告（0.9.56 真机回归三）
- `fix_drag_pickup_quote_face.md` — fix_drag_pickup_quote_face — drag_pickup_statemachine 步 2 face_equals_row 定案与根治
- `fix_drag_pickup_round2.md` — 拖拽拾起第二轮全链定因与根治（0.9.47）
- `fix_drag_pickup_round3.md` — 拖拽拾起第三轮根治落码报告（0.9.49）
- `fix_drag_pickup_visual.md` — 拖拽拾起渲染根治报告（0.9.50）：卡片拾起多出白色背景块
- `fix_duo_folded_immersive_20261209.md` — Duo 折叠态侧边竖栏沉浸适配（2026-12-09）
- `fix_duo_rail_center_ipad_top_20261209.md` — Duo 竖栏钮心对齐系统簇 + iPad 顶距（2026-12-09）
- `fix_duo_search_avatar_size_20261210.md` — Duo 首页搜索钮尺寸对齐头像（2026-12-10）
- `fix_duo_title_avatar_restore_20261209.md` — Duo 标题坞恢复原布局 + 首页竖栏对齐（2026-12-09）
- `fix_duo_unfolded_grid3_20261210.md` — Duo 展开首页 3 列逻辑核实（2026-12-10）
- `fix_dynamic_type_follow.md` — 文字大小「真跟随系统」全面排查根治（fix_dynamic_type_follow）
- `fix_e3_liststart_type.md` — E3 批 listStart 类型错误修复
- `fix_editor_body_tap_focus_20261204.md` — 编辑页正文点击无反应根治（fix_editor_body_tap_focus，2026-12-04）
- `fix_editor_crossline_selection_20261204.md` — 编辑页正文选区不能跨行——定因与根治（fix_editor_crossline_selection，2026-12-04）
- `fix_editor_hashtag_pill_20261204.md` — 正文行内 hashtag 胶囊根治（HT236）
- `fix_editor_image_face_refactor.md` — 编辑页图片面加载架构重构：派生图磁盘层 + 预取有界并发（fix_editor_image_face_refactor）
- `fix_editor_md_dual_state_20261205.md` — 原生 MD 双态模型落码账（fix_editor_md_dual_state_20261205）
- `fix_editor_scroll_perf.md` — Web 编辑页滚动性能归因与修复（体检线4，2026-12-11）
- `fix_editor_selection_drag_arbitration_20261204.md` — 编辑页正文跨行选择依旧不行——实现存在性定性与拖动相首次实现（fix_editor_selection_drag_arbitration，2026-12-04）
- `fix_editor_tap_session_20261204.md` — 正文点按不立编辑会话根治（0.9.115 装机续证 → 机制替换）
- `fix_ephemeral_banner_20261207.md` — Web 无痕横幅近实底 + 编辑页底部避让（fix_ephemeral_banner_20261207）
- `fix_ephemeral_banner_radius_20261203.md` — Web 横幅圆角与卡面同令牌（fix_ephemeral_banner_radius_20261203）
- `fix_expand_count_format_20261203.md` — 时间流分组折叠计数缩写格式化（fix_expand_count_format_20261203）
- `fix_export_fidelity_full_20261205.md` — 导出一比一复刻编辑页全量线（fix_export_fidelity_full_20261205）
- `fix_export_geometry_converge2_20261204.md` — 导出几何收敛扩展（fix_export_geometry_converge2_20261204）
- `fix_export_html_style_20261203.md` — 修复报告：导出 HTML 样式与 meta 落位（三格式对账）
- `fix_export_md_style_parity_20261212.md` — 导出 MD 样式 parity（2026-12-12）
- `fix_export_todo_check_20261205.md` — 导出三面根治：待办已办勾被蓝圆盖住 + 打印面图形量尺分家 + 探针量面缺口
- `fix_export_todo_inset_20261204.md` — 导出待办行左间距根治（fix_export_todo_inset_20261204）
- `fix_first_line_mix_20261212.md` — 首行混排 + 混排链路系统性加固（2026-12-12）
- `fix_focus_request_revoke.md` — 编辑器聚焦竞态根治——失焦/收口点撤销待投递聚焦请求（fix/focus-request-revoke，随下一版车）
- `fix_font_weight_two_bold_spots.md` — 字重两档收尾两笔（fix_font_weight_two_bold_spots）
- `fix_formula_src_range_20261205.md` — 公式源区间精度缺口补齐线报告（fix/formula-src-range-20261205）
- `fix_forward_delete_merge.md` — AUD-B-05 落码：编辑器块末前向删除与下一块合并
- `fix_frame_top_inset_81.md` — 设置族内容框顶距改判 126 → 81（用户 2026-11-28 裁定）
- `fix_gate122_dispositions_20261205.md` — 0.9.122 合流门四红处置账（fix_gate122_dispositions_20261205）
- `fix_gate_static_coverage_20261204.md` — 门禁治理：静态段三笔欠账补齐（fix_gate_static_coverage，2026-12-04）
- `fix_gc_scene_step4.md` — fix_gc_scene_step4 — attachment_gc_roundtrip 步 4 裁定与场景量法修法
- `fix_gc_scene_step5_adjudicate.md` — fix_gc_scene_step5_adjudicate — attachment_gc_roundtrip 步 5 裁定与注册表残留根治
- `fix_glass_blur_census.md` — 玻璃模糊全面排查与根治（fix_glass_blur_census）
- `fix_glass_showthrough_16.md` — 玻璃透出率再改判：三档统一 16%（fix/glass-showthrough-16）
- `fix_hashtag_enter_form_20261205.md` — 编辑面回车成形跟进线（fix_hashtag_enter_form_20261205）
- `fix_hashtag_fullchain_20261204.md` — hashtag 卡面映射全链根治线（fix_hashtag_fullchain_20261204）
- `fix_hashtag_list_surface_20261204.md` — 列表面 hashtag 根治线（fix_hashtag_list_surface_20261204）
- `fix_heading_gap_20261210.md` — 三档标题上下留白过大修复（2026-12-10）
- `fix_home_card_spacing.md` — 首页竖屏卡片间距调优：图/文子列交界间距放大根治 + 同族排查（2026-11-27）
- `fix_home_grid_landscape.md` — 首页网格横屏根治（标题占列 / 卡不满 3 列）+ iPad 同查 + 列表卡间距改判 12
- `fix_home_header_gap_adaptive.md` — fix_home_header_gap_adaptive — AUD-A-08 首组头顶距动态适应
- `fix_home_header_vanish.md` — 首页头像/搜索胶囊「偶尔不见」根治（fix_home_header_vanish）
- `fix_home_regressions_0957.md` — 0.9.57 首页三回归 + 焦点泄漏全面排查根治（fix_home_regressions_0957）
- `fix_home_row_registry.md` — fix_home_row_registry — 首页 home.row 注册面发布/注销可靠性定案 + 根治
- `fix_home_scroll_perf.md` — 首页滚动顿感全面排查 + 规模化调优（fix_home_scroll_perf）
- `fix_home_search_layout.md` — 首页两线根治：搜索胶囊状态同源派生 + 内容布局对齐（2026-11-27）
- `fix_home_spacer_minrow.md` — 首页组内图→文间距实测 58.47（设计 12）定因与根治：List 最小行高归零（2026-11-28）
- `fix_i18n_audit_20261209.md` — 多语言全面排查（2026-12-09）
- `fix_i18n_live_refresh.md` — 语言切换后文字大小展开块不即时生效 — 全面排查与根治（fix/i18n-live-refresh）
- `fix_image_area_tap_matrix.md` — 图区点按矩阵根治（fix_image_area_tap_matrix）
- `fix_image_card_face_delta.md` — 图片卡空态面色差定性与收口（fix/image-card-face-delta，2026-11-29）
- `fix_image_card_load.md` — 根治：选了图片加载不出（图片加载身份键控）
- `fix_image_card_skeleton_flash.md` — 图片卡片骨架闪根治（fix_image_card_skeleton_flash，2026-11-28）
- `fix_image_edit_gate_uniform.md` — fix_image_edit_gate_uniform — 图片添加/更新统一门禁收口（原生 + Web）
- `fix_image_empty_state_overlap.md` — 图片卡空态重叠渲染根治（fix_image_empty_state_overlap）
- `fix_image_item_face_registry.md` — image.item 色调注册采样面整体取空：定因与根治（fix_image_item_face_registry）
- `fix_image_tap_regression.md` — 图片卡点按进不了图片页 — 回归定案、普查、根治与补断言
- `fix_img_skeleton_audit.md` — 图片块进笔记闪骨架——全面排查 + 根治（fix_img_skeleton_audit）
- `fix_imgtextcard_fill_corners.md` — 图文卡满宽 + 图区收口（fix_imgtextcard_fill_corners，2026-11-28）
- `fix_inline_math_enter_vanish.md` — 行内公式回车后渲染消失——定界 + 根治（fix_inline_math_enter_vanish）
- `fix_install_signing_0958.md` — fix_install_signing_0958 — 0.9.58 起签名后装不上根治
- `fix_ios_assets_car_slim_20261215.md` — Assets.car 更优方案穷举（2026-12-15，用户：保障清晰同时视觉无损）
- `fix_ios_atom_input_overflow_20261214.md` — fix_ios_atom_input_overflow（线 R，2026-12-14）
- `fix_ios_atom_panel_button_overflow_20261215.md` — iOS 原子面板按钮溢出根治（线H，2026-12-15）
- `fix_ios_atom_tap_accuracy_20261213.md` — iOS 同行原子点错相邻样式根治（2026-12-13）
- `fix_ios_audit_mid4_20261211.md` — 编辑页体检修复线3（iOS 中四项，2026-12-11）
- `fix_ios_bold_caret_jump_head_20261215.md` — fix_ios_bold_caret_jump_head（线G，2026-12-15）
- `fix_ios_callout_inline_style_parity_20261215.md` — 提示原子样式统一（线 I，2026-12-15）
- `fix_ios_callout_parity2_20261215.md` — 提示原子样式二修（2026-12-15 12:26 真机实报）
- `fix_ios_caret_align_enter_20261214.md` — iOS 光标垂直对齐与回车落点根治（2026-12-14）
- `fix_ios_caret_anchor_audit_20261214.md` — fix_ios_caret_anchor_audit（线 X，2026-12-14）
- `fix_ios_caret_feel_20261212.md` — iOS 光标手感六项根治（2026-12-12）
- `fix_ios_caret_tap_position_20261211.md` — iOS 光标点按落位（2026-12-11 21:24 用户实报）
- `fix_ios_code_formula_insert_20261210.md` — iOS 代码/公式首次插入编辑态样式根治（2026-12-10）
- `fix_ios_dino_dark_line12_20261214.md` — 线 L 恐龙头像深色线宽 12（2026-12-14）
- `fix_ios_dino_light_white4_20261214.md` — 线 M 恐龙浅色原版+白边4（2026-12-14）
- `fix_ios_edit_face_topgap_20261210.md` — 编辑面顶距两态同账（2026-12-10）
- `fix_ios_editor_popup_kb_20261215.md` — iOS 输入态弹窗挤压根治（2026-12-15）
- `fix_ios_first_line_enter_jitter_20261211.md` — 首行回车抖动/移位 + 偶发块式灰面（2026-12-11）
- `fix_ios_first_line_quote_20261213.md` — iOS 首行引用混排根治（2026-12-13）
- `fix_ios_formula_caret_focus_20261215.md` — iOS 公式后光标偶尔没反应/不显示（2026-12-15）
- `fix_ios_formula_dark_glyph_20261211.md` — 公式深色字形仍黑根治（2026-12-11）
- `fix_ios_formula_edit_box_20261210.md` — iOS 公式块类编辑框样式根治（2026-12-10）
- `fix_ios_formula_trait_flash_20261211.md` — 公式闪面与浅深切换不即时根治（2026-12-11）
- `fix_ios_glass_subtitle_contrast_20261214.md` — iOS 玻璃胶囊/浮层副标题深色可读性（线 K，2026-12-14）
- `fix_ios_h3_flash_20261209.md` — iOS H3 完成渲染闪两行白条根治（2026-12-09）
- `fix_ios_home_search_focus_diag_20261215.md` — 首页搜索胶囊弹不出键盘日志定性（2026-12-15）
- `fix_ios_inline_tap_panel_20261214.md` — iOS 同行混排点击统一编辑框面板（线 E，2026-12-14）
- `fix_ios_kb_avoid_tail_20261216.md` — iOS 编辑页键盘避让尾行残余根治（线 E，2026-12-16）
- `fix_ios_kb_corner_mirror_clip_20261215.md` — iOS 键盘圆角白填根治（2026-12-15）
- `fix_ios_kb_corner_transparent_20261215.md` — iOS 键盘直角无圆角悬浮根治（2026-12-15）
- `fix_ios_kb_corner_white_20261216.md` — iOS 键盘白角复发根治（2026-12-16）
- `fix_ios_kb_paint_appearance_20261215.md` — fix_ios_kb_paint_appearance（2026-12-15）
- `fix_ios_keyboard_content_blank_20261212.md` — iOS 键盘升起内容全消失根治（2026-12-12）
- `fix_ios_keyboard_corner_20261214.md` — iOS 键盘圆角外露根页面色统一根治（2026-12-14）
- `fix_ios_keyboard_white_corners2_20261211.md` — iOS 键盘四角白色直角续修（线 P2，2026-12-11）
- `fix_ios_keyboard_white_corners_20261211.md` — iOS 键盘四角白色直角根治（线 P，2026-12-11）
- `fix_ios_keyboard_white_search_20261211.md` — 线 S：浅色首页搜索键盘左右两角白色（2026-12-11）
- `fix_ios_liquid_glass_20261210.md` — iOS Liquid Glass 未显形排查与修复（2026-12-10）
- `fix_ios_md_blocks_audit_20261210.md` — iOS 全 Md 块同类异常统一排查（2026-12-10）
- `fix_ios_mix_expand_f1_20261214.md` — 混排扩大根治 F1：iOS 数据丢失三项（2026-12-14）
- `fix_ios_mix_head_bold_20261214.md` — 混排两问题根治：行首混排与加粗原始骨架（2026-12-14）
- `fix_ios_package_slim_20261215.md` — iOS 包体全套瘦身（2026-12-15，用户裁定全套含资产/mathjax）
- `fix_ios_perm_refresh_20261215.md` — iOS 权限页授权后状态刷新根治（2026-12-15）
- `fix_ios_plain_tap_edit_20261211.md` — iOS 普通文本点按进编辑（线 Q，2026-12-11）
- `fix_ios_quote_edit_exit_20261210.md` — iOS 引用编辑态直打自动退出修复（2026-12-10）
- `fix_ios_remove_edit_bar_20261215.md` — iOS 半透明充能长条去除（线E，2026-12-15）
- `fix_ios_scroll_jank_press_state_20261211.md` — iOS 滚动卡顿/放大漂移/点按态乱触发根治（2026-12-11）
- `fix_ios_search_kb_autodismiss_20261216.md` — iOS 搜索键盘升起后自动收起根治（2026-12-16）
- `fix_ios_sel_pingpong_20261214.md` — iOS 选区乒乓环卡死根治（2026-12-14）
- `fix_ios_sim_bottleneck_20261211.md` — Actions ios-simulator 瓶颈根治（install+cargo，2026-12-11）
- `fix_ios_simulator_speed_20261211.md` — Actions ios-simulator 加速盘点（2026-12-11）
- `fix_ios_slash_head_mix_20261214.md` — iOS 空段斜杠首插同行混排根治（2026-12-14，线 G）
- `fix_ios_splash_dither_20261215.md` — 深色开屏波浪纹根治（2026-12-15 真机）
- `fix_ios_topbar_scale_20261213.md` — iOS 全页顶栏动态尺寸审计（fix_ios_topbar_scale，2026-12-13）
- `fix_ios_undo_blocks_20261214.md` — iOS 撤销/重做补齐块与原子（2026-12-14）
- `fix_ios_wrap_tap_face_20261215.md` — iOS 跨行样式面点按劫持根治（2026-12-15）
- `fix_j20_anchor_reconcile.md` — J20-12 红项对账收口（fix_j20_anchor_reconcile）
- `fix_known_red_20261207.md` — 存量 4 红根治（2026-12-07）
- `fix_l1_final_reds_20261208.md` — deploy 档 6 红修复（2026-12-08）
- `fix_launch_verdict_lch02.md` — LAUNCH 判读误报根治（LCH-02）— 设计（停门待放行，2026-11-27）
- `fix_lift_spacing.md` — 卡片留白根治 + 复合卡内角规矩 + 浮层内容定高（0.9.54 暂记）
- `fix_light_bg_dae3f0.md` — 全应用浅色默认背景色改判 #DAE3F0（fix_light_bg_dae3f0）
- `fix_list_convert_whole_20261209.md` — 列表换型 vs 拆表：按审计建议整表换型双端收口（2026-12-09）
- `fix_live_activity_chain_audit.md` — 实况活动全链排查（fix_live_activity_chain_audit）
- `fix_live_activity_scheduling.md` — 桥实况活动常驻根治（fix_live_activity_scheduling）
- `fix_math_capture_device.md` — fix_math_capture_device — 公式捕获真机定罪 + 机制修复
- `fix_math_display_link.md` — 行内公式呈现末环根治（fix/math-display-link）
- `fix_math_render_chain.md` — fix_math_render_chain —— 行内公式渲染链：全链判读面 + 认领确定性 + 真实路径场景
- `fix_md_below_mid_parity_20261207.md` — 块下方空白落点：跨端判据统一（fix_md_below_mid_parity）
- `fix_md_cache_stale.md` — MD 预览缓存陈旧隐患：定性与根治（fix_md_cache_stale）
- `fix_md_enter_blur_commit_20261207.md` — MD 回车链三断点 + AL-5 焦点转移提交（修复批线 1）
- `fix_md_heading_formula_edge_20261209.md` — 尾巴4：多行 heading 编辑态不放大 + 公式与链接同段不渲染（2026-12-09）
- `fix_md_p0_fence_hr_20261207.md` — MD 交互链 P0 两件修复（/code 围栏落点 + `---` 分割线焦点）
- `fix_md_parity_p1p2_20261207.md` — MD 预览双端对齐 P1/P2 四项根治（2026-12-07）
- `fix_md_parity_p3_20261207.md` — MD 预览 P3 四项边界根治（2026-12-07）
- `fix_media_convergence_surface.md` — [207] 装机判读红项根治：同 fid 换字节后已挂载面原地不收敛（fix_media_convergence_surface）
- `fix_menu_unify_formU_20261204.md` — 拾起菜单统一（形态 U）（fix/menu-unify-formU，2026-12-04）
- `fix_mix_expand_f2_20261214.md` — 混排扩大根治 F2：iOS 物化接入面扩展（2026-12-14）
- `fix_mix_expand_f3_web_20261214.md` — 混排扩大根治 F3：Web 物化对齐（2026-12-14）
- `fix_mix_reg_i1_highlight_20261214.md` — 登记线 I1：highlight core Node 字段双端同批（2026-12-14）
- `fix_mix_reg_i2_fence_lang_20261214.md` — 围栏语言 lang 字段全链（线 I2，2026-12-14）
- `fix_mix_reg_i3_mark_grammar_20261214.md` — 线 I3：标记文法盲区换 core 解析器单源（2026-12-14）
- `fix_mix_reg_i4_atom_identity_20261214.md` — 原子身份与 children 标记保真（登记项 I4，2026-12-14）
- `fix_mix_reg_i5_clipboard_materialize_20261214.md` — 登记线 I5：剪贴板 FFFC 原子身份恢复 + 未聚焦导入存量物化（2026-12-14）
- `fix_mix_registered_parallel_20261214.md` — 登记线 I 五子线合流汇总（2026-12-14）
- `fix_multiselect_text_selection_conflict_20261204.md` — Web 多选与系统文本选择冲突（fix_multiselect_text_selection_conflict_20261204）
- `fix_music_card_hydrate.md` — fix_music_card_hydrate — 音乐卡恒卡骨架全面排查 + 根治
- `fix_native_123_verdicts_20261205.md` — 123 线报告：0.9.122 装机判读四件未结项——代码层定因 + 根治落码
- `fix_new_note_transition.md` — 新建笔记过渡卡顿：排查与根治（0.9.44 真机实报）
- `fix_new_note_transition_round2.md` — 新建笔记过渡卡顿：第二轮根治落码（0.9.48）
- `fix_occupied_sqlite_truth_20261209.md` — 占用改读 SQLite 真值（2026-12-09 用户裁定）
- `fix_ops_effective_scope.md` — OPS 生效口径双轨修订（S13）+ ops_refresh 补 effectiveScope — 设计（停门待放行）
- `fix_orphan_attachment_gc.md` — 孤儿附件定删回收（fix_orphan_attachment_gc）
- `fix_page_frame_align_all.md` — 全页面内容框对齐设置页口径：全量盘点与收敛锁
- `fix_pdf_append_realdevice_20261204.md` — 修复报告：PDF 增量叠加真机未接合——拒因记行 + 补录字体身份根治（fix_pdf_append_realdevice）
- `fix_pdf_bg_fullpage_20261204.md` — PDF 导出自定义背景图未覆盖全页：定因与根治（fix_pdf_bg_fullpage_20261204）
- `fix_pdf_bgcolor_fullpage_20261204.md` — PDF/HTML 背景全页覆盖根治（fix_pdf_bgcolor_fullpage_20261204）
- `fix_pdf_bgimg_probe_caliber_20261204.md` — PDF 背景覆盖探针采样口径定因与根治（fix_pdf_bgimg_probe_caliber_20261204）
- `fix_pdf_content_inset_20261204.md` — 导出内容列几何收敛根治（fix_pdf_content_inset_20261204）
- `fix_pdf_draw_invalid_bytes_20261204.md` — PDF 自绘字节无效定因根治 — 取数早于 EndPDFContext 的成形序缺陷
- `fix_pdf_draw_probe_chain_20261204.md` — PDF 自绘阶段一装机证伪定因 — Maker 产出与探针检查之间的断链
- `fix_pdf_longdoc_settle_20261204.md` — 定因与修复报告：PDF 长文档导出失败（紧急）+ 打印面双断点 (a)(b)（fix_pdf_longdoc_settle）
- `fix_pdf_onepage_fidelity_20261209.md` — PDF 单长页 + 与 HTML 1:1（2026-12-09）
- `fix_pdf_probe_diagnosis_20261204.md` — 定因报告：0.9.113 装机 export_probe 五红（56/61）逐项定因 + 打印管线行为总账（fix_pdf_probe_diagnosis）
- `fix_pdf_side_white_20261204.md` — PDF 导出左右白边定因与根治（fix_pdf_side_white_20261204）
- `fix_pdf_supplement_visual_20261203.md` — 修复报告：PDF 补录视觉回退续修——主路改增量叠加（fix_pdf_supplement_visual）
- `fix_pdf_text_body_20261203.md` — 定因报告：export_probe `pdf_text_body` 三片段缺失（fix_pdf_text_body）
- `fix_pdf_text_layer_20261203.md` — 方案评估报告：PDF 甲支修复——打印面等价性核查与停报裁定（fix_pdf_text_layer）
- `fix_permissions_feedback63.md` — 权限页装机反馈修复（fix_permissions_feedback63）
- `fix_permissions_page.md` — fix_permissions_page — 权限页两项根治（去圆形包裹 + 本地网络重进恒落「未检测」）
- `fix_permissions_uiux.md` — 权限页 UIUX 调优（fix_permissions_uiux）
- `fix_persist_premutation_leak_20261202.md` — persist 前变异残余根治——落盘态账本单点收口
- `fix_pickup_preview_padding_20261209.md` — 拾起预览四边留白归一（2026-12-09）
- `fix_pill_no_hash_20261205.md` — 胶囊去 #（原生面）：渲染态只显标签文字
- `fix_plain_text_enter_sync_20261210.md` — 纯文本回车同步/落点会话/空段钳制/拾起内收修复（2026-12-10）
- `fix_probe_batch3_route.md` — probe_batch3 C-11/C-12 竞速修复（只动探针）
- `fix_probe_expired7_20261211.md` — 探针过期/自坏 7 支改锁行为（体检修复线5，2026-12-11）
- `fix_qq_music_cover_blur.md` — QQ 音乐封面糊根治（fix_qq_music_cover_blur）
- `fix_recycle_card_20261207.md` — 回收页顶部概要卡形态修复（fix_recycle_card_20261207）
- `fix_recycle_empty_grid_20261210.md` — Moment iOS 回收页空态双列（2026-12-10）
- `fix_recycle_footprint_20261203.md` — 回收页占用算入内容载荷（fix_recycle_footprint_content）
- `fix_redo_caret_real_path.md` — 重做落点真实路径根治（fix_redo_caret_real_path）
- `fix_registered_batch1_20261208.md` — 登记遗留批一（2026-12-08）：搜索分叉 / 附件口径 / relay 五项
- `fix_rescue_safearea_census.md` — fix_rescue_safearea_census — 救援安全区全面排查 + 根治（Web 半）
- `fix_roundtrip_adjudicate_0992.md` — roundtrip 场景侧两项裁定+修复（fix/roundtrip-adjudicate-0992，随下一版车）
- `fix_run_decor_carrier_20261205.md` — 0.9.121 呈现层三残件 + 编辑核心操作普查 + 双态模型设计（fix/run-decor-carrier-20261205）
- `fix_run_decor_todo_hashtag_20261205.md` — 游程呈现层合并根治线报告（fix_run_decor_todo_hashtag_20261205）
- `fix_run_present_residuals_20261205.md` — 122 根治线：121 装机四残件 + 桥验三红 代码层故障清单与根治
- `fix_safearea_census.md` — fix_safearea_census — 原生安全区异常全面普查 + 根治
- `fix_savegen_cancel_guard_20261211.md` — Web 保存世代队列取消守卫修复（体检 A3，2026-12-11）
- `fix_scenario_fixture_hygiene.md` — 场景 fixture 卫生根治（fix_scenario_fixture_hygiene）
- `fix_scenario_row_lookup_20261204.md` — fix_scenario_row_lookup — 桥场景行查找折叠口径补齐（多选两景折叠盲区根治）
- `fix_scroll_arch_debt.md` — 滚动架构债三项根治（fix/scroll-arch-debt）
- `fix_search_capsule_align.md` — 搜索胶囊图文对齐 + 搜索文本粗体不明显 根治（fix_search_capsule_align）
- `fix_search_capsule_glyph_size.md` — 搜索胶囊文本与图标视觉大小不一致 根治（fix_search_capsule_glyph_size）
- `fix_search_focus_occasional_20261211.md` — iOS 首页搜索偶发点击弹不出键盘（2026-12-11）
- `fix_search_form_split_landscape_rail_20261211.md` — 搜索形态分流 + 手机横屏右侧竖栏（2026-12-11）
- `fix_search_hits_stale.md` — 搜索命中集陈旧根治（P3）——设计与落码清单（停门稿）
- `fix_search_tap_dead.md` — 首页搜索胶囊点按无反应根治：字段常驻（2026-11-27）
- `fix_search_text_font_factory.md` — 搜索文本字重跟随系统 + 全仓同症普查（fix_search_text_font_factory）
- `fix_seed_music_export_skeleton_20261209.md` — 种子音乐卡未解析导出骨架对齐（2026-12-09 裁定）
- `fix_seed_set_first_memo_removed_20261202.md` — 种子集改判落地（fix_seed_set_first_memo_removed_20261202）
- `fix_seed_todo_edit_20261210.md` — 种子待办点击进不了 Md 编辑态修复（2026-12-10）
- `fix_seed_web_parity_20261209.md` — Web 种子混搭呈现同构修复（2026-12-09）
- `fix_selection_cross_empty_20261205.md` — 跨行选择跨空段根治（fix_selection_cross_empty_20261205）
- `fix_selection_serialization_20261208.md` — 原生选区序列化 1 红根治（fix_selection_serialization_20261208）
- `fix_setblocktype_retire_20261204.md` — setBlockType 整段去除（fix/setblocktype-retire，2026-12-04）
- `fix_settings_bridge_return_step4.md` — 桥腿回根 step 4 再红定因与根治（fix_settings_bridge_return_step4）
- `fix_settings_bridge_root_witness.md` — 桥腿回根读数 route=none 定因与根治（fix_settings_bridge_root_witness）
- `fix_settings_reorg.md` — 设置页分区重组（fix_settings_reorg）
- `fix_settings_step4_witness.md` — 设置步 4 见证红四轮裁定：产线迁模型层（fix_settings_step4_witness）
- `fix_settings_tap_dead.md` — 设置页点按无呈现急修 — fix_settings_tap_dead
- `fix_sim_scene_once_empty_note_20261215.md` — empty-note 模拟器景三跑卡 harness 根治（2026-12-15）
- `fix_single_delete_crash.md` — 单删笔记闪退根治（fix_single_delete_crash）
- `fix_slash_enter_webkit_20261208.md` — 斜杠真机异常：列表回车爆栈根治 + 标题骨架口径核账（2026-12-08）
- `fix_slash_insert_atom_mix_20261212.md` — 斜杠插入同行原子整行接管 + 胶囊首插间距 + 种子同行点按（2026-12-12）
- `fix_slash_table_item_20261209.md` — 斜杠表格项补入 + 表格样式双端同值（2026-12-09）
- `fix_snapshot_restore_domains.md` — 快照线两缺陷根治：恢复读面一致性 + 库哈希规范域
- `fix_snapshot_zip_domain.md` — 快照 zip 域批：规范域第四面（计数）收口与 zip 收录域实证
- `fix_sqlite_caliber_restore.md` — MOMENT_SQLITE 口径恢复（带旗标定案 + 新鲜度门）（2026-11-28）
- `fix_square_highlight_corners_20261204.md` — 直角高亮全面排查根治（fix_square_highlight_corners_20261204）
- `fix_style_menu_pickup_retire_20261204.md` — 样式菜单骑拾起退役（fix/style-menu-pickup-retire，2026-12-04）
- `fix_svg_image_page.md` — SVG 附件图片页解码死路（P2-7）— 定性与根治设计（停门稿）
- `fix_table_enter_chip_20261210.md` — 表格回车丢格 + 代码 chip 压字修复（2026-12-10）
- `fix_tails_cleanup_20261204.md` — 尾巴清零批：桥景 SI 步清理泄漏 + docs/user 三页英文版 + 索引评估截断补全（2026-12-04）
- `fix_transition_refactor.md` — 新建→编辑页过渡卡顿：呈现机制重构（0.9.50 暂记，版本未 bump）
- `fix_verify_lock_drift_20261206.md` — verify 锁漂移四项根治（fix_verify_lock_drift_20261206）
- `fix_verify_reds_20261213.md` — verify_live 红4支定因（fix_verify_reds，2026-12-13）
- `fix_wave2_l1_reds_20261207.md` — 波次 2 部署后 L1 deploy 档 14 红逐红修复（2026-12-07）
- `fix_web_atom_input_overflow_20261214.md` — Web 原子输入态文本溢出同步排查（线 S，2026-12-14）
- `fix_web_atom_panel_e2e_20261213.md` — Web 原子单击面板生产 e2e 未闭核查（2026-12-13）
- `fix_web_atom_tap_panel_20261213.md` — Web 原子点面直开面板（2026-12-13）
- `fix_web_audit_mid3_20261211.md` — 体检修复线2 Web 中三项（2026-12-11）
- `fix_web_avatar_align_ios_20261211.md` — Web 首页/编辑页头像恐龙位置对齐 iOS（2026-12-11）
- `fix_web_batch7_reds_20261205.md` — 批七新红修复线报告（2026-12-05）
- `fix_web_bg_root_single_20261205.md` — Web 编辑页背景根单源根治（fix_web_bg_root_single_20261205）
- `fix_web_bg_single_holder.md` — 开屏相位根页面色单持有 + 渐变端点色码 + 衔接色退役（fix_web_bg_single_holder_splash，2026-12-02）
- `fix_web_bigscreen_chrome_20261209.md` — Web 大屏动态尺寸（fix_web_bigscreen_chrome，2026-12-09）
- `fix_web_boot_latency.md` — Web 启动慢排查根治（fix_web_boot_latency）
- `fix_web_boot_perf_sqlite_default_20261208.md` — Web 开屏慢根治 + 纯 SQLite 默认切换（2026-12-08）
- `fix_web_boot_slow_hang_20261211.md` — Web 加载慢/卡死根治（2026-12-11）
- `fix_web_boot_under_3s_20261212.md` — Web 启动 3 秒内根治（2026-12-12）
- `fix_web_caret_cover_text_20261214.md` — fix_web_caret_cover_text（2026-12-14 线 V）
- `fix_web_data_risk_notice_20261203.md` — P-04 备份页常驻数据风险提示（2026-12-03）
- `fix_web_dino_blur_20261214.md` — 线 U Web 恐龙深色糊团（2026-12-14）
- `fix_web_dino_dark_light_20261214.md` — 线 N Web 恐龙头像同步 iOS 定版（2026-12-14）
- `fix_web_dualwatch_drift_20261212.md` — probe_dualwatch drift=1 定因修复（2026-12-12）
- `fix_web_e2e_banner_slash_click_20261212.md` — Web 端到端双横幅 + 斜杠点按定因修复（2026-12-12）
- `fix_web_e2e_sw_update_layout_20261211.md` — 线 R：生产域端到端异常两项（2026-12-11）
- `fix_web_edge_blur_style_20261211.md` — Web 卡片/按钮边缘发糊核实修复（2026-12-11）
- `fix_web_editor_icon_dark_20261214.md` — 线 O Web 编辑页深色按钮图标黑色根治（2026-12-14）
- `fix_web_editor_scroll_bg_seam_20261204.md` — Web 编辑页滚动背景分割根治（.detail 整页高去 dvh、收敛 100vh）
- `fix_web_editor_toprow_safearea.md` — 编辑器顶行簇安全区收口（fix_web_editor_toprow_safearea）
- `fix_web_export_todo_align_20261204.md` — Web 导出待办行对齐（fix_web_export_todo_align_20261204）
- `fix_web_fir_normal_2notes_20261212.md` — fir 正常模式只显 2 篇定因修复（2026-12-12）
- `fix_web_float_safearea_sides.md` — fix_web_float_safearea_sides — Web 层外同病收口（浮动面两侧安全区公式）
- `fix_web_flush_window_20261211.md` — Web 落盘窗取最优（体检线7 · 裁定5，2026-12-11）
- `fix_web_fold_button_edge_20261214.md` — Web 首页折叠/展开按钮边缘过厚根治（2026-12-14 线 P）
- `fix_web_fold_edge_device_20261214.md` — Web 首页折叠钮真机黑边仍厚根治（2026-12-14 线 W）
- `fix_web_frame_top_inset.md` — Web 内容框顶距按自身几何调整（calc(安全区 + 81px)，间隙与原生新标准同值 28）
- `fix_web_geom_settle_20261216.md` — Web 编辑页图卡异步定高光标补推根治（线 F，2026-12-16）
- `fix_web_glass_tiers_20261214.md` — Web 毛玻璃分档恢复（线 Q，2026-12-14）
- `fix_web_head_atom_caret_cover_20261215.md` — fix_web_head_atom_caret_cover（2026-12-15 线 C）
- `fix_web_ime_composition_caret_20261215.md` — Web 九宫格拼音组词预览光标压文本根治（2026-12-15）
- `fix_web_imgtext_corner_20261214.md` — Web 图文卡拼接边直角+图片铺满（2026-12-14）
- `fix_web_imgtext_fill.md` — Web 图文卡满宽同查 + 统一根治报告
- `fix_web_import_render_20261203.md` — Web 导入后首渲停滞——定因与根治（2026-12-03）
- `fix_web_inline_click_edit_20261214.md` — Web 同行混排点击进编辑根治 + 面板统一（2026-12-14）
- `fix_web_inline_formula_align_20261212.md` — Web 行内公式垂直对齐根治（2026-12-12）
- `fix_web_insert_caret_jump_20261214.md` — Web 插入样式/原子块后光标跳上行行首根治（线 T，2026-12-14）
- `fix_web_landscape_rail_20261211.md` — Web 手机横屏右侧竖栏（2026-12-11）
- `fix_web_language_card_gap_20261211.md` — Web 语言页卡片上下间距（2026-12-11）
- `fix_web_light_bg_dae3f0.md` — Web 浅色默认背景改判 #DAE3F0（与原生同批）
- `fix_web_live_2red_20261212.md` — Web verify_live 两红根治（2026-12-12）
- `fix_web_page_frame_align.md` — Web 全页面内容框对齐设置页口径（2026-11-28）
- `fix_web_pickup_delete_20261209.md` — 任务33：Web 文本/MD 族拾起删除接入 + 拾起单因子等比（2026-12-09）
- `fix_web_placeholder_aa.md` — 占位符色可读性根治（fix_web_placeholder_aa，2026-12-01）
- `fix_web_popup_safearea.md` — Web 撤销提示弹窗底部实心栏 — 安全区全面排查 + 根治
- `fix_web_quote_enter_cursor_20261210.md` — Web 引用回车光标落点修复（2026-12-10）
- `fix_web_root_converge.md` — Web 根页面背景统一收敛（fix_web_root_converge）
- `fix_web_scroll_fling_jitter_20261211.md` — Web 滚动松手抖动根治（线 K，2026-12-11）
- `fix_web_search_blank_dismiss_20261211.md` — Web 首页搜索点空白不收起（2026-12-11，线 N）
- `fix_web_search_cache_lru_20261203.md` — Web 搜索缓存改 LRU 根治（fix_web_search_cache_lru_20261203）
- `fix_web_search_restore_original_20261211.md` — Web 首页搜索恢复原有形态（2026-12-11）
- `fix_web_secondary_text_aa.md` — 应用内次级文字对比度蚀线核查与根治（fix_web_secondary_text_aa，2026-12-01）
- `fix_web_seed_import_toast_20261212.md` — Web 替换导入后种子篇复活根治 + iOS 模拟器 CI 连红定因（2026-12-12）
- `fix_web_slash_head_mix_20261214.md` — Web 行首斜杠插入无法同行混排根治（2026-12-14）
- `fix_web_splash_icon_race_20261211.md` — Web 浅色开屏偶发深图标根治（2026-12-11）
- `fix_web_storage_mode.md` — Web 存储模式判定根治（fix_web_storage_mode，2026-12-01）
- `fix_web_storage_probes_red_20261212.md` — 存储三支探针红定因（2026-12-12）
- `fix_web_swupd_frame.md` — Web 更新条黄色描边框根治 — 底部槽位让位（fix/web-swupd-frame）
- `fix_web_tab_lock_false_occupied_20261211.md` — Web 多标签锁定误报（2026-12-11，线 O）
- `fix_web_tab_lock_occupied2_20261211.md` — Web 多标签占用仍误报 + 占用页页面色（2026-12-11，线 O2）
- `fix_web_tag_derive_concat_20261204.md` — Web 标签派生取材修复线（fix_web_tag_derive_concat_20261204）
- `fix_web_title_capsule_meta_glass_edge_20261215.md` — Web 标题胶囊副标题裁切 + 玻璃面黑边厚统一根治（2026-12-15）
- `fix_web_title_capsule_meta_measure_20261215.md` — Web 标题胶囊副标题仍省略二修（2026-12-15）
- `fix_web_todo_bold_literal_20261209.md` — Web 真型待办粗体显字面 ** 根治（2026-12-09）
- `fix_web_undo_blocks_20261214.md` — Web 撤销/重做补齐块与原子（2026-12-14）
- `fix_web_verify_zwsp_20261214.md` — fix_web_verify_zwsp（2026-12-14）
- `fix_web_weather_inject.md` — Web 生产天气 key 注入恢复 — 重新部署（fix/web-weather-inject）
- `fix_web_xsel_edge.md` — Web 跨块选区边角洞核修（非 K5 路径丢弃首/尾外侧原子）
- `fix_wordcount_all_text_20261205.md` — 字数口径改判双端同改线报告（fix_wordcount_all_text_20261205）
- `fix_workflow_coldstart_check_20261202.md` — 冷启动复测入 WORKFLOW 接管清单（2026-12-02）
- `fix_workflow_concurrency_event_split_20261215.md` — workflow concurrency 按 event 分组根治（2026-12-15）

### audit_* / audit2_* — 审计线（71 份）

只读全面排查与差距盘点：逐线对齐原版/Web 规格、数值级差异与定因取证，不直接改代码。

- `audit2_editor.md` — 全面排查第二轮 · 编辑器线审计（只审计，未改代码）
- `audit2_home.md` — 全面排查第二轮 · 首页线（列表态 + 宽屏网格态）
- `audit2_image_misc.md` — 全面排查第二轮 · 图片页与残余面线（原生 iOS vs Rust Web）
- `audit2_settings.md` — 全面排查第二轮 · 设置线（含分组专项）
- `audit_band_diff_45b5b46.md` — 白带问题对比审计：45b5b46（无白带基线） vs 现行（构建 1af457fdd4 源码）
- `audit_canvas_focus_gesture.md` — 空白落焦真机失效——分支②取证与手势内同步落焦修法设计
- `audit_confirm_bottom_bar.md` — 确认弹窗底部实心栏 — 只读全面排查报告
- `audit_detail_diag_ops.md` — 线 5：诊断与运维/自救机制 原生 vs Rust Web 全面复查（2026-11-26）
- `audit_detail_editor_blocks.md` — 数值级对齐排查 · 线 1：编辑页块级渲染（原生 iOS vs Rust Web）
- `audit_detail_editor_layers.md` — 数值级对齐排查 · 线 2：编辑页页眉与全部浮层（原生 iOS vs Rust Web）
- `audit_detail_home.md` — 数值级对齐排查 · 线 3：首页（列表态 + 宽屏网格态）
- `audit_detail_image_page.md` — 数值级对齐排查 · 图片页（灯箱页，原生 iOS vs Rust Web）
- `audit_detail_settings.md` — 数值级对齐排查 · 线 4：设置族 / 诊断 / 图片页 / 搜索 / 天气
- `audit_dev_dimensions_20261203.md` — 开发者维度审计（2026-12-03）
- `audit_diag_decision_coverage.md` — 诊断决策层覆盖审计（audit_diag_decision_coverage）
- `audit_diag_web_remnants_20261204.md` — 诊断残留普查与治理（audit_diag_web_remnants）
- `audit_drag_pickup_round3.md` — 拖拽拾起第三轮排查报告（0.9.47 真机证据定因）
- `audit_editor_deep.md` — 编辑页全面深挖审计（原生 iOS vs Web 规格）
- `audit_editor_full.md` — 编辑页与菜单全面 1:1 审计报告（原版 vs Rust Web）
- `audit_editor_inline_20261211.md` — 编辑页全面体检分面 4：同行混排 + 衔接流畅 + 代码层对账（双端，2026-12-11）
- `audit_editor_ios_md_20261211.md` — 编辑页全面体检分面 2：iOS MD 块 26 项 + 同页混排（2026-12-11）
- `audit_editor_ios_plain_20261211.md` — 分面 1 体检：iOS 普通文本 + 光标 + 焦点（2026-12-11）
- `audit_editor_menu_uiux.md` — 审计线 A：编辑页与菜单 UIUX 全面差异排查（2026-11-26）
- `audit_editor_state_report.md` — 编辑页「编辑态」全面审计报告（Rust Web 版 vs 原版）
- `audit_editor_web_20261211.md` — Web 编辑页全矩阵体检（分面 3，2026-12-11）
- `audit_exit_bounce_progress.md` — 页面/弹窗退出过渡「弹跳」排查进度落盘（2026-11-23 停线版）
- `audit_export_fidelity_20261203.md` — 排查报告：原生导出三格式（MD / HTML / PDF）与编辑页复刻一致性
- `audit_export_md_fidelity_20261205.md` — 导出 MD 保真度全面排查（audit_export_md_fidelity_20261205）
- `audit_export_web_sync_20261203.md` — Web 导出跟随当前页面排查与同步根治（audit_export_web_sync_20261203）
- `audit_external_review_verify_20261203.md` — 外部复核文档逐项验真（2026-12-03）
- `audit_full_2026-11-27.md` — Moment 原生 App 全面审计总册（2026-11-27，只读审计）
- `audit_full_20261129.md` — 全面排查总报告 — audit_full_20261129
- `audit_full_a_home.md` — 全面审计 A 片：首页与列表（只读审计，2026-11-27）
- `audit_full_b_editor.md` — 全面审计 B 片：编辑页（原生 iOS）
- `audit_full_c_settings.md` — 全面审计 · C 片：设置族与系统页（只读审计）
- `audit_full_d_media.md` — 全面审计分报告 D 片：媒体与图片页（只读审计）
- `audit_full_e_platform.md` — 全面审计 E 片：平台与模块层（只读审计）
- `audit_gaps_report.md` — Mynote Rust Web 版 · 与原版剩余差距全量盘点
- `audit_gesture_preview_multiselect_20261203.md` — 手势预览页「列表长按多选」指引核查与补齐（audit_gesture_preview_multiselect_20261203）
- `audit_home_other_deep.md` — 首页及非编辑页全面深挖审计（2026-11-27）
- `audit_image_first_entry_flash.md` — 图片首入闪骨架 + 首启静默 全面排查与根治（fix/image-first-entry-flash）
- `audit_independent_columns.md` — 宽屏独立滚动模式「真独立双栏容器」取证 + 差距审计
- `audit_ios_home_search_chain_20261215.md` — iOS 首页搜索链路通读审计（2026-12-15）
- `audit_katex_eval.md` — KaTeX 数学公式渲染立项评估（只读评估，未改任何代码）
- `audit_landscape_wide.md` — 横屏 / 宽屏全页面 UIUX 审计（2026-11-27，只审未落码）
- `audit_markdown_full.md` — 审计线 D：Markdown 完整适配核查 + 可优化点
- `audit_md_interaction_chain_20261207.md` — MD 编辑/渲染全链路审计（Web + iOS）
- `audit_md_menu_census_20261205.md` — MD 菜单逐项普查 + 根治报告（audit_md_menu_census_20261205）
- `audit_md_preview.md` — E16 余项调研：Web 版 MD 源段落失焦预览机制（供原生实现）
- `audit_native_diag_rescue.md` — 原生诊断 + 自救机制与 Web 对齐清点（2026-11-26）
- `audit_native_icloud_plan.md` — 原生版 iCloud 备份接入 — 设计与核验计划
- `audit_native_launch_crashsurface.md` — 原生启动路径 + 崩溃面自查（0.9.43 点开即闪退）
- `audit_native_motion.md` — 原生 ↔ Web 动效与微交互专项审计（2026-11-26）
- `audit_native_parity.md` — 原生 ↔ Rust Web 全面自查（2026-11-26）
- `audit_new_note_transition_round2.md` — 新建笔记过渡卡顿：第二轮全面排查（事件机制层）
- `audit_pages_report.md` — Mynote Rust Web 版「每页按钮/功能/模块显示渲染」全面审计报告
- `audit_parity_rust_vs_original.md` — Rust 版 vs Web 原版平价性自查自证审计
- `audit_patch_debt.md` — 补丁债全仓普查总册（audit_patch_debt）
- `audit_perf_data_20261130.md` — 全面排查：性能/响应性 + 数据四性专项审计（2026-11-30）
- `audit_product_dimensions_20261203.md` — 产品维度审计（2026-12-03，双端，只审计未落码）
- `audit_responsive_report.md` — 多端/多场景 UIUX 自适应审计（Rust Web vs 原版）
- `audit_safearea_report.md` — Mynote Rust Web 版 · 安全区动态适配专项审计报告
- `audit_scroll_report.md` — Mynote Rust Web 版「滚动监听」全面审计报告
- `audit_slimming.md` — 仓库源码瘦身审计（2026-11-25，只读盘点）
- `audit_specs_report.md` — 开发规范文档盘点与 Rust 版合规对比报告
- `audit_sqlite_integration.md` — Mynote Web 端接入 SQLite 可行性评估
- `audit_tuning_report.md` — 调优评估报告：在 1:1 基线之上，Rust 重构可做的交互/功能/渲染调优
- `audit_wide_columns.md` — 双栏 / 宽屏形态审计：Web 口径 vs 原生现状与落地建议
- `audit_wide_editor.md` — 大屏（PC/平板）编辑页两栏场景适配审计报告（原版 vs Rust Web）
- `audit_wide_list.md` — 宽屏列表页适配审计（Rust Web vs 原版）— 时间流分组 / 叠卡 / 卡片 / 头部元素
- `audit_widescreen.md` — 大屏（PC / 平板 / 横屏）适配审计（审计线 E）

### impl_* — 实现线（56 份）

已定案方案的落地实现报告：落点、口径对账与验收结果。

- `impl_b5_readonly_open_20261203.md` — B-5 续项：Web 占用态「只读打开」落码报告（2026-12-03）
- `impl_backup_streaming_write_20261203.md` — 备份写侧流式化（线F · 2026-12-03）
- `impl_backup_tail.md` — 备份小批（审计登记余项收口）— 只读准备 · 停门
- `impl_bridge_backup_restore.md` — 桥快照恢复工具 backup_restore_snapshot 落地（impl）
- `impl_bridge_live_keepalive.md` — 桥连接实况保活：桥会话 Live Activity + 驻留成对量测（2026-11-27）
- `impl_bridge_reconnect.md` — 桥续连根治落码：会话恢复令牌 + ping 去存储 + 探活三修正（2026-11-27）
- `impl_card_guard_unify.md` — 卡片防误触机制统一收口（impl_card_guard_unify）
- `impl_card_tag_no_hash_20261204.md` — 卡面胶囊去 # 前缀（impl_card_tag_no_hash，2026-12-04）
- `impl_conversion_e3.md` — E3 转换语义单点化批 · 落码报告
- `impl_cross_block_selection_p1.md` — 跨块选区一期落码报告（F-09 桥接层）
- `impl_cross_block_selection_p2.md` — 跨块选区二期落码报告（F-09 Shift+方向端点扩展 + 段内分段着色）
- `impl_cross_column_drag_20261203.md` — P-08 跨栏拖拽落地报告（impl_cross_column_drag_20261203）
- `impl_diag_gap_s1_pdf_fail_bridge_20261206.md` — 实施报告：诊断残 gap S1 — 原生 PDF 失败支桥路（2026-12-06）
- `impl_diag_gap_s3_web_s54_20261206.md` — 实施报告：诊断残 gap S3 — Web §54 同构收口（2026-12-06）
- `impl_dt_home_resilience.md` — 首页领地 DT 韧性补批报告（impl_dt_home_resilience）
- `impl_dt_layout_resilience.md` — Dynamic Type 布局韧性批报告（impl_dt_layout_resilience）
- `impl_dynamic_type_full.md` — 文字大小真跟随——Dynamic Type 全量实装（impl_dynamic_type_full）
- `impl_editor_done_capsule.md` — 编辑页「完成」胶囊落码报告（••• 圆钮键盘态向下延展成竖向胶囊）
- `impl_editor_loop_e1.md` — E1 编辑回路根治批报告
- `impl_editor_robust_e4.md` — E4 编辑器健壮性批（F-18 / F-19① / F-17 / F-19② 量测）
- `impl_entitlements_b.md` — 权限 B 段落码：声明拉满 + Live Activity 实况 + tree 签名实证（2026-11-27）
- `impl_export_snapshot_rewrite_20261203.md` — 落码报告：原生导出三格式整链重写（对齐 Web 快照复刻）
- `impl_gate_port_i18n.md` — Web 门禁向原生复刻：i18n 深检移植 + MD 文档门禁（2026-11-27）
- `impl_home_avatar_20261204.md` — 首页头像同款编辑与三级来源派生（impl_home_avatar_20261204）
- `impl_i18n_i4i5.md` — i18n I4/I5 落地报告（全面审计批 5）
- `impl_i18n_tail.md` — i18n 收尾批（审计登记余项）——只读准备 · 停门回报
- `impl_image_gesture_hint_20261203.md` — P-09 落地报告：加图门禁发现路径补强（impl_image_gesture_hint_20261203）
- `impl_import_merge_20261203.md` — 合并导入 + 差异预览落地报告（产品审计 P-05，2026-12-03）
- `impl_ios_entitlements_liveops.md` — iOS 权限声明拉满 + Live Activity 操作期保活（2026-11-27）
- `impl_ipad_fit8.md` — iPad 大屏贴合新 8 项根治报告（impl_ipad_fit8）
- `impl_list_multiselect_20261203.md` — P-02 列表页多选 — 落地报告（2026-12-03）
- `impl_liveops_design.md` — 实况按功能样式设计（impl_liveops_design）
- `impl_media_enhance.md` — 媒体增强批：Gallery 删/排序 + 视频插入路径（F-14 / F-15）
- `impl_multiselect_check_left_20261203.md` — P-02 多选勾选框改位 — 落地报告（2026-12-03）
- `impl_pairing_qr.md` — 配对二维码：流向与载荷定案 + 落码清单（2026-11-27，只读设计、停门）
- `impl_pairing_qr_code.md` — 配对二维码：落码篇（2026-11-27）
- `impl_permission_center.md` — 权限中心批：声明矩阵的运行时收口（impl_permission_center）
- `impl_radius_consolidation.md` — 圆角收口 R1+R2 落码报告（令牌单源全覆盖 + 嵌套派生复审）
- `impl_recycle_autopurge_20261203.md` — P-11 回收站自动清理 + 容量感知（[218]）
- `impl_rescue_arm.md` — rescue_arm_safe_mode 布防消费点落码报告（M2 §7.3 接线批 / M3c 开工前置）
- `impl_rescue_integrity.md` — 救援完整性小批 + 只读入口落码（2026-11-27）
- `impl_rescue_r1.md` — 落码报告：原生自救机制 R1 + 热更新指令通道（0.9.45）
- `impl_rescue_r2r3.md` — 自救 R2 + R3 落码记录（未提交、未 bump，版号由主线排）
- `impl_search_index_incremental_20261203.md` — 落码报告：原生搜索补充索引增量化（impl_search_index_incremental_20261203）
- `impl_settings_advanced_20261203.md` — P-07 落地报告：设置页运维面收纳（高级二级页）
- `impl_sqlite_dualwrite_counter_20261203.md` — SQLite 双写观察期计数落码报告（二三批·线D）
- `impl_voiceover_labels_20261203.md` — P-06 原生 VoiceOver 标注补齐（2026-12-03）
- `impl_web_block_compat.md` — Web 兼容原生真块型 — 落码报告（W1→W4）
- `impl_web_editor_text_run_s1_20261205.md` — Web 编辑器文本游程线 S1 落码报告（2026-12-05）
- `impl_web_editor_text_run_s2_20261205.md` — Web 编辑器游程重构 S2 段报告：游程宿主化（2026-12-05）
- `impl_web_editor_text_run_s3_20261205.md` — Web 编辑器文本游程化 S3 段报告：原生选点驱动 replaceRange（2026-12-05）
- `impl_web_editor_text_run_s4_20261205.md` — Web 编辑器文本游程化 S4 段报告：虚拟选区引擎整段退役（2026-12-05）
- `impl_web_editor_text_run_s5_20261206.md` — Web 编辑器文本游程化 S5 段报告：运行面收口（2026-12-06）
- `impl_web_md_bistate_apply_20261205.md` — Web MD 双态合流 + 套用新增面落码报告（2026-12-05）
- `impl_web_md_bistate_view_20261205.md` — Web MD 双态重构·乙线（渲染与点击交互）收口报告
- `impl_wide_landscape.md` — 宽屏批落码报告（横屏/宽屏审计修复 + 宽屏收窄）

### release_* — 发布线（103 份）

逐版发布报告：该版内容、构建与冒烟/装机判读，构成原生版本账的证据层。

- `release_0.9.100.md` — 0.9.100 发布报告（build 127）
- `release_0.9.101.md` — 0.9.101 发布报告（build 128）
- `release_0.9.102.md` — 0.9.102 发布报告（build 129，现行版）
- `release_0.9.103.md` — 0.9.103 发布报告（build 130，现行版）
- `release_0.9.104.md` — 0.9.104 发布报告（build 131，现行版）
- `release_0.9.105.md` — 0.9.105 发布报告（build 132，现行版）
- `release_0.9.106.md` — 0.9.106 发布报告（build 133，现行版）
- `release_0.9.107.md` — 0.9.107 发布报告（build 134，现行版）
- `release_0.9.108.md` — 0.9.108 发布报告（build 135，现行版）
- `release_0.9.109.md` — 0.9.109 发布报告（build 136，现行版）
- `release_0.9.110.md` — 0.9.110 发布报告（build 137，现行版）
- `release_0.9.111.md` — 0.9.111 发布报告（build 138，现行版）
- `release_0.9.112.md` — 0.9.112 发布报告（build 139，现行版）
- `release_0.9.113.md` — 0.9.113 发布报告（build 140，现行版）
- `release_0.9.114.md` — 0.9.114 发布报告（build 141，现行版）
- `release_0.9.115.md` — 0.9.115 发布报告（build 142，现行版）
- `release_0.9.116.md` — 0.9.116 发布报告（build 143，现行版）
- `release_0.9.117.md` — 0.9.117 发布报告（build 144，现行版）
- `release_0.9.118.md` — 0.9.118 发布报告（build 145，现行版）
- `release_0.9.119.md` — 0.9.119 发布报告（2026-12-05，build 146）
- `release_0.9.120.md` — 0.9.120 发布报告（2026-12-05）
- `release_0.9.121.md` — 0.9.121 发布报告
- `release_0.9.122.md` — 0.9.122 发布报告
- `release_0.9.123.md` — 0.9.123 发布报告
- `release_0.9.124.md` — 0.9.124 发布报告（0.9.123 编辑页闪退热修）
- `release_0.9.125.md` — 0.9.125 发布报告（工具栏口径纠正：悬浮胶囊条恢复 + 完成钮回原位）
- `release_0.9.126.md` — 0.9.126 发布报告（iOS build 153 + 导出 MIME 嗅探 + 消费方套马收口）
- `release_0.9.127.md` — 0.9.127 发布报告（iOS build 155 + MD 预览 P1/P2/P3 十项）
- `release_0.9.128.md` — 0.9.128 出包账（2026-12-08）
- `release_0.9.129.md` — 0.9.129 出包账（2026-12-08）
- `release_0.9.130.md` — 0.9.130 出包账（2026-12-08）
- `release_0.9.131.md` — 0.9.131 出包账（2026-12-09）
- `release_0.9.132.md` — 0.9.132 出包账（2026-12-09）
- `release_0.9.133.md` — 0.9.133 出包账（2026-12-09）
- `release_0.9.54.md` — 0.9.54 组版报告（M2 桥批 + 标题胶囊根治 + 留白/内角/浮层综合批）
- `release_0.9.55.md` — 0.9.55 组版报告（横排标题卡死根治 + U0 地基 + 附件宽屏 22）
- `release_0.9.56.md` — 0.9.56 组版报告（U1 自检驱动 + 完成竖向胶囊 + 首页两线）
- `release_0.9.57.md` — 0.9.57 组版报告（救援布防 + 桥稳定性 + 0.9.56 回归三线 + 圆角收口 + 天气副标题 + 首页卡间距）
- `release_0.9.58.md` — 0.9.58 组版报告（release_0.9.58）
- `release_0.9.59.md` — 0.9.59 组版报告
- `release_0.9.60.md` — release_0.9.60 — 签名修复版组版报告
- `release_0.9.61.md` — 0.9.61 组版报告（装机修复过渡版 + 跨块选区两期）
- `release_0.9.62.md` — 组版报告 0.9.62（build 89）
- `release_0.9.63.md` — 组版报告 0.9.63（build 90）
- `release_0.9.64.md` — 组版报告 0.9.64（build 91）
- `release_0.9.65.md` — 组版报告 0.9.65（build 92）
- `release_0.9.66.md` — 组版报告 0.9.66（build 93）
- `release_0.9.67.md` — 组版报告 0.9.67（build 94）
- `release_0.9.68.md` — 组版报告 0.9.68（build 95）
- `release_0.9.69.md` — 组版报告 0.9.69（build 96）
- `release_0.9.70.md` — 组版报告 0.9.70（build 97）
- `release_0.9.71.md` — 组版报告 0.9.71（build 98）
- `release_0.9.72.md` — 组版报告 0.9.72（build 99）
- `release_0.9.73.md` — 组版报告 0.9.73（build 100）
- `release_0.9.74.md` — 组版报告 0.9.74（build 101）
- `release_0.9.75.md` — 组版报告 0.9.75（build 102）
- `release_0.9.76.md` — 组版报告 0.9.76（build 103）
- `release_0.9.77.md` — 组版报告 0.9.77（build 104）
- `release_0.9.78.md` — 组版报告 0.9.78（build 105）
- `release_0.9.79.md` — 组版报告 0.9.79（build 106）
- `release_0.9.80.md` — 组版报告 0.9.80（build 107）
- `release_0.9.81.md` — 组版报告 0.9.81（build 108）
- `release_0.9.82.md` — 组版报告 0.9.82（build 109）
- `release_0.9.83.md` — 组版报告 0.9.83（build 110）
- `release_0.9.84.md` — 组版报告 0.9.84（build 111）
- `release_0.9.85.md` — 组版报告 0.9.85（build 112）
- `release_0.9.86.md` — 组版报告 0.9.86（build 113）
- `release_0.9.87.md` — 组版报告 0.9.87（build 114）
- `release_0.9.88.md` — 组版报告 0.9.88（build 115）
- `release_0.9.89.md` — 组版报告 0.9.89（build 116）
- `release_0.9.90.md` — 组版报告 0.9.90（build 117）
- `release_0.9.91.md` — 0.9.91 发布报告（build 118）
- `release_0.9.92.md` — 0.9.92 发布报告（build 119）
- `release_0.9.93.md` — 0.9.93 发布报告（build 120）
- `release_0.9.94.md` — 0.9.94 发布报告（build 121）
- `release_0.9.95.md` — 0.9.95 发布报告（build 122）
- `release_0.9.96.md` — 0.9.96 发布报告（build 123）
- `release_0.9.97.md` — 0.9.97 发布报告（build 124）
- `release_0.9.98.md` — 0.9.98 组版报告（八件合流 → tree 全量冒烟 → 出包 → 推 main）
- `release_0.9.99.md` — 0.9.99 发布报告（build 126）
- `release_1.0.0.md` — 1.0.0 出包账（2026-12-09）
- `release_1.0.1.md` — 1.0.1 出包账（2026-12-10）
- `release_1.0.2.md` — 1.0.2 出包账（2026-12-10）
- `release_1.0.3.md` — 1.0.3 出包账（2026-12-10）
- `release_1.0.4.md` — 1.0.4 出包账（2026-12-10）
- `release_1.0.6.md` — 1.0.6 出包账（2026-12-10）
- `release_1.0.7.md` — 1.0.7 出包账（2026-12-11）
- `release_1.0.8.md` — 1.0.8 出包账（2026-12-11）
- `release_1.0.9.md` — 1.0.9 出包账（2026-12-11）
- `release_1.1.0.md` — 1.1.0 出包账（2026-12-12）
- `release_1.1.2.md` — 1.1.2 出包账（2026-12-12）
- `release_1.1.3.md` — 1.1.3 出包账（2026-12-12）
- `release_1.1.6.md` — 1.1.6 出包账（2026-12-13）
- `release_1.1.8.md` — 1.1.8 出包账（2026-12-13）
- `release_1.1.9.md` — 1.1.9 出包账（2026-12-13）
- `release_1.2.0.md` — 1.2.0 出包账（2026-12-14）
- `release_1.3.0.md` — 1.3.0 出包账（2026-12-14）
- `release_1.3.1.md` — 1.3.1 合流账（2026-12-15）
- `release_1.3.2.md` — 1.3.2 合流账（2026-12-15）
- `release_1.3.3.md` — 1.3.3 合流账（2026-12-15）
- `release_1.3.6.md` — 1.3.6 合流账（2026-12-15）
- `release_1.3.7.md` — 1.3.7 合流账（2026-12-15）
- `release_1.3.8.md` — 1.3.8 合流账（2026-12-16）

### feat_* — 功能线（29 份）

新功能的方案与落地记录。

- `feat_avatar_longpress_gate.md` — 头像长按门禁 + 手势页引导补齐 — feat_avatar_longpress_gate
- `feat_bg_blur_adaptive_veil.md` — 背景图模糊 + 自适应面纱（feat_bg_blur_adaptive_veil）
- `feat_bg_image_option.md` — 背景图片可选项 · 方案 A 落地报告
- `feat_cloud_ime_verify_20261215.md` — 云端拼音组词验证补齐（2026-12-15）
- `feat_delim_autoclose.md` — 定界符内回车自动闭合（feat/delim-autoclose，随 0.9.91）
- `feat_diag_archive_date_cards.md` — 历史归档日期卡片改版（feat_diag_archive_date_cards）
- `feat_empty_new_note_discard_20261215.md` — 新建空笔记退出不保存（双端，2026-12-15）
- `feat_font_weight_system_two_grade.md` — 字重两档改判（feat_font_weight_system_two_grade）
- `feat_gesture_avatar_merge_20261204.md` — 手势页头像条合并展示（原生面，2026-12-04）
- `feat_gesture_avatar_merge_web_20261204.md` — 手势页头像条合并展示（Web 面，2026-12-04）
- `feat_gesture_avatar_web_row_20261204.md` — 手势页补头像条（Web 面，2026-12-04）
- `feat_guide_refresh.md` — feat_guide_refresh —— 使用指南更新 + 老用户一次性刷新落地报告
- `feat_home_b_tuning_coverimg.md` — 首页线 B 调优三项 + 封面 CoverImg 同形异步根治（feat/home-b-tuning-coverimg，2026-11-29）
- `feat_home_grid_opt_20261210.md` — 首页网格优化（2026-12-10）
- `feat_math_gate_loosen.md` — 公式内容门控放宽（feat_math_gate_loosen）
- `feat_media_scheduling.md` — feat_media_scheduling — 原生媒体读/写调度根治
- `feat_media_scheduling_4dim.md` — 媒体调度四维保障硬化（feat_media_scheduling_4dim）
- `feat_orphan_reclamation.md` — 孤儿数据彻底回收治理（feat_orphan_reclamation，[206]，0.9.98 第六件）
- `feat_recycle_bin.md` — feat_recycle_bin —— 回收页立项落地报告
- `feat_recycle_multiselect.md` — feat_recycle_multiselect —— 回收页多选模式落地报告
- `feat_search_keyboard_capsule_20261210.md` — 搜索框键盘胶囊 UX（2026-12-10 用户裁定）
- `feat_seed_mix_note_20261209.md` — 块混搭种子篇纳入种子集（2026-12-09）
- `feat_seed_studio_note_20261211.md` — 同行混排种子篇纳入种子集（2026-12-11）
- `feat_substitutes_20261210.md` — 三替身双端落地（2026-12-10）
- `feat_text_size_sheet.md` — 文字大小行内展开 + App 自定义档（feat/text-size-sheet）
- `feat_web_diag_decision_coverage.md` — Web 诊断决策覆盖：全量普查 + 补齐 + 普查锁（feat_web_diag_decision_coverage）
- `feat_web_image_page_zoom.md` — Web 图片页缩放查看 + GIF 播放（feat_web_image_page_zoom）
- `feat_web_recycle_bin.md` — feat_web_recycle_bin — 回收页同步到 Web
- `feat_web_scrolltrace_diag_20261205.md` — Web 过滚接缝 Diag 埋点（feat_web_scrolltrace_diag，2026-12-05）

### plan_* — 方案线（13 份）

立项方案、路线设计与排期，未落码或分批落码的依据。

- `plan_cross_block_selection.md` — 跨块选区（F-09）独立评估 — plan_cross_block_selection
- `plan_diag_gap_bridge_web_dd211_20261206.md` — 诊断残 gap 立项：PDF/选区桥检测路与 Web DD211 同构收口（2026-12-06）
- `plan_dispatch_allocation_20261203.md` — 机制：双机动态分配（本地机 ↔ 远程验证机）
- `plan_dynamic_radius.md` — 动态圆角适配：可行性核查 + 全量盘点 + 方案（只出方案，未落码）
- `plan_editor_native_text_run_20261205.md` — 编辑器文本层原生化重构线 — 通读账 + 分型普查 + 设计稿（第一段）
- `plan_md_inline_parity_20261207.md` — MD 行内混排与跨端等价 · 可执行方案
- `plan_native_i18n.md` — 原生 i18n 立项计划（2026-11-26）
- `plan_native_rescue.md` — 原生自救机制补齐规格（对 Web 救援层全量对表）
- `plan_pdf_selfdraw_20261204.md` — 设计报告：PDF 自绘渲染（CoreText 直绘 CGPDFContext）阶段一——设计 + 真机小样（plan_pdf_selfdraw）
- `plan_pdf_selfdraw_stage2_20261204.md` — 实现计划：PDF 自绘阶段二——全块覆盖矩阵 + 换核（plan_pdf_selfdraw_stage2）
- `plan_web_editor_text_run_20261205.md` — Web 编辑器文本层同病根治线 — 通读账 + 普查 + 设计（第一段）
- `plan_web_md_bistate_core_20261205.md` — Web MD 双态重构 · 甲线（状态机与核心操作）— 通读账 + 设计账 + 接口契约
- `plan_web_native_block_compat.md` — Web 兼容原生真块型 — 设计报告（只设计，未落码）

### refactor_* — 重构线（25 份）

结构重构与去兼容清理的方案与落地。

- `refactor_behavior_wa_20261207.md` — 行为锁 W-a：现成行为资产入门（2026-12-07）
- `refactor_behavior_wb_20261207.md` — 行为锁 W-b 数据面探针（2026-12-07）
- `refactor_behavior_wc_20261207.md` — 行为锁 W-c 集成面（2026-12-07）
- `refactor_bold_single_source.md` — 显式粗体形态单源收口（refactor_bold_single_source）
- `refactor_bridge_calls_one_card.md` — 桥设置页「最近调用」一卡式重构（refactor_bridge_calls_one_card）
- `refactor_build_scripts_20261203.md` — 构建/校验脚本拆分报告（二三批·线E，2026-12-03）
- `refactor_c1_rule_single_source_20261207.md` — 重构 C1：规则单源第一批（公式判定 / 斜杠规格表 / 链接白名单契约）
- `refactor_c2_save_generation_20261207.md` — C2 保存世代（2026-12-07）
- `refactor_editor_native_text_run_20261205.md` — 文本层原生化重构线报告（第二段：S1–S5 落码收口）
- `refactor_export_html_arms_20261208.md` — HTML 导出块渲染分臂：等价模板下沉 core 单源（2026-12-08）
- `refactor_export_md_chain_20261208.md` — MD 导出整链下沉 core 单源（2026-12-08）
- `refactor_godfile_round2_20261202.md` — 上帝文件第二轮拆分与体量锁
- `refactor_i1_ios_session_20261207.md` — I1 iOS 编辑会话显式化（2026-12-07）
- `refactor_math_jsc_svg.md` — 公式渲染机制整替：WKWebView 快照链退役 → JavaScriptCore 出 SVG + 原生栅格化
- `refactor_pdf_single_pass_20261204.md` — 重构报告：PDF 导出整链重构——单次生成、文本原生可抽（refactor_pdf_single_pass）
- `refactor_phase2_slim_20261207.md` — Phase 2 瘦身 + 行为锁 W-d 存量转化（2026-12-07）
- `refactor_phase3_text_20261207.md` — 重构 Phase 3 文本下沉（2026-12-07）
- `refactor_phase3b_20261208.md` — 重构 Phase 3b 后续下沉（2026-12-08）
- `refactor_phase4_ablation_20261207.md` — Phase 4 消融批：端侧重复下沉 core 单源（2026-12-07）
- `refactor_remove_compat.md` — 盘点：彻底去除兼容、贴合 Rust 原生（只读盘点）
- `refactor_sz216_split_20261205.md` — SZ216 体量锁拆分报告（fix_sz216_split_20261205）
- `refactor_w1_editor_session_20261207.md` — W1 Web 编辑会话状态机（2026-12-07）
- `refactor_wave2_gate_tiering_20261207.md` — 波次 2 线 B：探针/门禁分级 W3/I3 双端同规（2026-12-07）
- `refactor_wave2_live_verify_diag_20261207.md` — 波次 2 线 C：线上验证工具化 + Diag 分级（2026-12-07）
- `refactor_wave2_retirement_20261207.md` — 波次 2 线 A：退役清零·产品面（2026-12-07）

### diagnose_* — 定因线（9 份）

疑难问题的专项定因过程与证据链。

- `diagnose_addatt_imgpage.md` — 确诊：更多菜单「添加附件」点按误入图片页（2026-11-24）
- `diagnose_attachment_open.md` — 附件打开失效确诊（2026-11-24）
- `diagnose_bgsheet_after_att.md` — 确诊：附件行点按后，菜单「更换背景色」底表（BgSheet）挂载丢失
- `diagnose_click_dead_round2.md` — 确诊报告（第二轮）：普通 Safari 列表在、滚动活、点击全死、无痕正常
- `diagnose_list_cover.md` — 确诊：首页图文卡封面空白（图片卡抓不到图）
- `diagnose_music_twocol_align_20261202.md` — 诊断：音乐卡截图双栏右栏首块侵入标题胶囊带（2026-12-02）
- `diagnose_persist_premutation_leak_20261202.md` — persist 前变异漏入内存派生——自动保存语义下核实账
- `diagnose_settings_topbar.md` — 确诊：设置页返回后列表顶栏实心栏遮挡（页面过渡机制不一致）
- `diagnose_transition_consistency.md` — 页面过渡一致性全面审计（2026-11-24 14:17 用户问询）

### diag_* — 诊断线（7 份）

Diag 日志体系、打点与诊断页相关专项。

- `diag_appex_install.md` — 小组件 appex 装机阻因排查报告
- `diag_coverage_census.md` — 原生诊断覆盖普查与普查锁收口（feat_diag_coverage_census）
- `diag_gaps_fill.md` — 诊断覆盖两缺口补齐（feat_diag_gaps_fill）
- `diag_home_system_follow.md` — 首页不跟随系统全面排查（diag_home_system_follow）
- `diag_image_card_load.md` — 诊断：选了图片加载不出（图片卡片选图后不显示）
- `diag_ios_editor_toolbar_dock_20261206.md` — 排查：iOS 原生编辑页工具栏 / 斜杠菜单位置异常（2026-12-06）
- `diag_reachback_attribution.md` — Diag 回溯窗口异常定案（2026-11-28）

### repay_* — 还债线（5 份）

技术债与历史欠账的偿还记录。

- `repay_patch_debt_1.md` — 补丁债偿还批一·事件面（repay_patch_debt_1）
- `repay_patch_debt_2.md` — 补丁债偿还批二·分类单点（repay_patch_debt_2）
- `repay_patch_debt_3.md` — 补丁债偿还批三（断言棘轮化批）报告
- `repay_patch_debt_4.md` — 补丁债偿还批四（自救/桥/自检机制化批）报告
- `repay_patch_debt_5.md` — 补丁债偿还批五（Web 收口批）偿还报告

### 其他单件 / 小组（106 份）

未入上列命名线的单件与小组（本组前缀实况：deploy 28、inline 11、merge 6、verify 6、chore 3、eval 3、ios 2、md 2、overhaul 2、pickup 2、probe 2、slash 2、subpages 2、align 1、atom 1、atomize 1、attach 1、block 1、bootok 1、deepdive 1、design 1、doc 1、duo 1、editor 1、engineering-notes 1、export 1、govern 1、harness 1、hybrid 1、infra 1、ios27 1、ipad 1、list 1、measure 1、moment-visual-language 1、note 1、pdf 1、proposals 1、rename 1、restore 1、scope 1、slim 1、spec 1、study 1、summary 1、table 1、triage 1、tune 1），各自主题见文件名与标题。

- `align_card_face_text_image_20261204.md` — 卡面截断口径对齐（align_card_face_text_image，2026-12-04）
- `atom_fidelity_20261209.md` — 旧端保真改造（任务 32，2026-12-09）
- `atomize_ios_except_table_20261212.md` — 原子化混排 iOS 面（除表格外全型，2026-12-12）
- `attach_queue_20261208.md` — 附件写删入保存世代队列（2026-12-08）
- `block_formula_mdface_20261209.md` — 块公式 MdFace 面 + 标题字阶核账（裁定落地 4+5/5）
- `bootok_residual_audit_20261208.md` — boot_ok 残留短路审计（2026-12-08）
- `chore_hygiene_wave1_20261207.md` — 卫生清零（波次 1 线 H，2026-12-07）
- `chore_ios_target_17.md` — iOS deployment target 抬 17 + 兼容支退役 — chore_ios_target_17（中段报告）
- `chore_web_wasm_slim.md` — Web wasm 减重审计 + 缩放合入（chore/web-wasm-slim）
- `deepdive_inline_math.md` — 行内公式呈现路径代码级深挖定性（J1/E5）
- `deploy_web_20261201.md` — Web 五线合流发布 — release/web-20261201（2026-12-01）
- `deploy_web_batch7_20261205.md` — Web 批七部署报告（S5 收口：合流 + tree 全量验证 + 部署）
- `deploy_web_batch8_20261206.md` — Web 部署批八（2026-12-06）：MD 双态生产化 + 待办翻勾/导出圆勾选 + MIME 嗅探
- `deploy_web_below_mid_20261207.md` — Web 部署（2026-12-07）：below-mid 落点批补部署
- `deploy_web_bootperf_20261208.md` — 部署账：开屏并行化+纯 SQLite 默认批 2026-12-08
- `deploy_web_fix3_20261207.md` — Web 部署（2026-12-07）：真机三缺陷修复批 + CI 锁面纠错上线
- `deploy_web_fixbatch_20261208.md` — 部署账：真机修复批 2026-12-08
- `deploy_web_legacy_batch_20261208.md` — 登记遗留批部署账（2026-12-08）
- `deploy_web_logicon_20261208.md` — 部署账：日志导出图标批 2026-12-08
- `deploy_web_mdfit_batch_20261209.md` — 部署账：编辑框收宽+去选择菜单+标签蓝字+标题光标+待办对齐批 2026-12-09
- `deploy_web_merge2_batch_20261209.md` — 部署账：第二合流批 2026-12-09
- `deploy_web_merge3_batch_20261209.md` — 部署账：第三合流批 2026-12-09
- `deploy_web_merge4_batch_20261209.md` — 部署账：第四合流批 2026-12-09
- `deploy_web_merge5_batch_20261209.md` — 部署账：第五合流批 2026-12-09
- `deploy_web_merge6_batch_20261209.md` — 部署账：第六合流批 2026-12-09
- `deploy_web_merge_batch2_20261203.md` — Web 合流部署批二轮终局（deploy_web_merge_batch2_20261203）
- `deploy_web_merge_batch3_20261203.md` — Web 合流部署批三轮终局报告（2026-12-03）
- `deploy_web_merge_batch4_20261204.md` — Web 合流部署批四轮终局报告（2026-12-04）
- `deploy_web_merge_batch5_20261204.md` — Web 合流部署批五轮终局报告（2026-12-04）
- `deploy_web_merge_batch6_20261205.md` — Web 合流部署批六轮终局报告（2026-12-05）
- `deploy_web_merge_batch_20261203.md` — Web 合流部署批终局（deploy_web_merge_batch_20261203）
- `deploy_web_p1p3_20261207.md` — Web 部署（2026-12-07）：MD 预览 P1/P2/P3 十项整改
- `deploy_web_phase0_20261207.md` — Web 部署（2026-12-07）：重构 Phase 0 合入 + MD P0 两件上线
- `deploy_web_refactor_final_20261208.md` — Web 部署（2026-12-08）：重构全波次合流上线
- `deploy_web_scrolltrace_20261205.md` — Web SCROLLTRACE 埋点部署报告（2026-12-05，部署完成）
- `deploy_web_slashui_20261208.md` — 部署账：slash 菜单全项样式审计批 2026-12-08
- `deploy_web_wave1_20261207.md` — Web 部署（2026-12-07）：重构波次 1 合入上线
- `deploy_web_wave2_20261207.md` — Web 部署（2026-12-07）：重构波次 2 + 横幅层叠修复上线
- `design_lightbox_rootcolor.md` — 灯箱颜色链彻底重构——取证与方案设计
- `doc_text_audit_20261207.md` — 文档文本审计（2026-12-07）
- `duo_folded_verify_20261209.md` — iPhone Duo 折叠态适配验证（2026-12-09，任务22遗留销项）
- `editor_full_audit_20261211.md` — 编辑页全面体检汇总（2026-12-11）
- `engineering-notes.md` — Mynote 工程沉淀
- `eval_bg_image_option.md` — 评估：自定义背景弹窗加入「图像」可选项（2026-11-30）
- `eval_card_menu_expand_text_family_20261204.md` — 评估：卡菜单机制能否拓展到非卡块（机制统一性复核）
- `eval_text_longpress_pickup_style_menu_20261204.md` — 评估：非编辑文本段长按 → 拾起 + 样式菜单（Web 有无与保留必要）
- `export_chain_20261208.md` — 导出整链合流收口（2026-12-08）
- `govern_wasm_size_20261204.md` — Web wasm 体积根治（govern/wasm-size）报告
- `harness_hetero_20261208.md` — harness 异构迁移（2026-12-08，feat/harness，基线 main 84a9c96）
- `hybrid_render_20261208.md` — 斜杠混合渲染（2026-12-08）
- `infra_batch_20261208.md` — 基础设施批（2026-12-08）：选区 1 红改判 / census 常驻 / harness 共享
- `inline_atom_core_20261209.md` — 行内原子一期 core 路（2026-12-09）
- `inline_atom_expand_core_20261212.md` — 行内原子三期扩集 core 路（2026-12-12）
- `inline_atom_gate_20261209.md` — 行内原子旧版本降级止损门实测（任务 30，2026-12-09）
- `inline_atom_gate_rerun_20261209.md` — 行内原子止损门复跑（尾巴5，2026-12-09）
- `inline_atom_gate_web_rerun_20261209.md` — 行内原子止损门 Web 补跑回填（2026-12-09）
- `inline_atom_ios_20261209.md` — 行内原子一期 iOS 路（引用+callout，2026-12-09）
- `inline_atom_web_20261209.md` — 行内原子一期 Web 路（引用+callout，2026-12-09）
- `inline_code_atom_core_20261210.md` — 行内原子二期短代码 core 路 + 止损门探针（2026-12-10）
- `inline_code_atom_ios_20261210.md` — 行内原子二期短代码 iOS 路（2026-12-10）
- `inline_code_atom_web_20261210.md` — 行内原子二期短代码 Web 路（2026-12-10）
- `inline_mix_eval_20261209.md` — 自适配块同行混排评估方案（任务 29，2026-12-09）
- `ios27_features_20261209.md` — iOS 27 特性接入（任务37，2026-12-09）
- `ios_multidevice_slash_20261209.md` — 任务22 iOS 路：斜杠项多设备动态适配验证与根治（2026-12-09）
- `ios_sync_20261208.md` — iOS 同步面（2026-12-08）：搜索补充扫描退役 / 附件入店同规
- `ipad_codeblock_verify_20261209.md` — 尾巴2：iPad 代码块多行复验 + 返回钮观察项（2026-12-09）
- `list_preview_md_atom_20261210.md` — 列表预览露 Markdown + 行内原子后截断修复（2026-12-10）
- `md_style_fusion_eval_20261209.md` — MD 渲染样式融合优化方案（任务38，已裁定落地）
- `md_style_fusion_ios_20261209.md` — MD 样式融合 iOS 落地（任务39）
- `measure_e17_list_export.md` — E-17 双端同夹具实测（2026-11-24，只实测未落码）
- `merge_09114_20261204.md` — 0.9.114 合流收尾报告（2026-12-04）
- `merge_09115_20261204.md` — 0.9.115 合流账（2026-12-04）
- `merge_09116_20261204.md` — 0.9.116 合流账（2026-12-04）
- `merge_09117_20261204.md` — 0.9.117 合流账（2026-12-04）
- `merge_09118_20261205.md` — 0.9.118 合流账（2026-12-05）
- `merge_09119_20261205.md` — 0.9.119 合流账（2026-12-05）
- `moment-visual-language.md` — Mynote 视觉规范：响应式布局、导出一致性与玻璃材质
- `note_w3_fixture_tree.md` — w3 真实备份夹具迁 tree — 完工记录
- `overhaul_phase0_baseline_20261207.md` — 重构 Phase 0 基线量测（线 A，2026-12-07）
- `overhaul_phase0_characterization_20261207.md` — Phase 0 编辑页特征测试：覆盖矩阵与实跑账（线 B）
- `pdf_chain_completion_20261207.md` — PDF 自绘全链路通（2026-12-07，阶段二落码）
- `pickup_delete_eval_20261209.md` — 任务31：拾起预览压扁修复 + 删除双机制 / Web 接入评估（2026-12-09）
- `pickup_polish_spec_20261209.md` — 拾起手感打磨规格（任务34，iOS 已落地 / Web 供任务33）
- `probe_drift_rootfix_20261206.md` — tree 探针「环境漂移」族逐件根治报告（2026-12-06）
- `probe_reds_audit_20261208.md` — 存量探针红审计修复（2026-12-08）
- `proposals_optimization.md` — Mynote 优化方案提案（UIUX + 开发者）
- `rename_to_moment.md` — 全仓 mynote → moment 重命名盘点与执行单
- `restore_hashtag_20261204.md` — 斜杠标签（hashtag）恢复 — restore_hashtag_20261204
- `scope_a2_flow_span.md` — A-2 流式跨栏批 范围核定（只读核定，不落码）
- `slash_e2e_web_20261209.md` — 斜杠非卡片 20 项全链验证（任务19 Web路，2026-12-09）
- `slash_multidevice_web_20261209.md` — 斜杠 20 项+卡片多设备适配（任务22 Web路，2026-12-09）
- `slim_wasm_equal_cut.md` — Web 等额瘦身（slim/wasm-equal-cut）报告
- `spec_backlinks.md` — Wiki 链接与反向链接 — 功能规格（原版逆向 · 供 Rust 版 1:1 实现）
- `study_e17_start.md` — E-17 ①（有序列表编号起始值）方案研究（2026-11-24，只读研究、未落码）
- `subpages_bigscreen_ios_20261209.md` — Moment iOS 子页大屏适配排查+修复（2026-12-09）
- `subpages_bigscreen_web_20261209.md` — Web 子页大屏全面适配（fix_subpages_bigscreen_web，2026-12-09）
- `summary_wiki_fix_20261208.md` — 摘要回退 + wiki 候选口径收敛（2026-12-08）
- `table_style_parity_20261209.md` — 表格样式双端逐值对照修复（fix/table-style-parity）
- `triage_probe_batch3_c11_c12.md` — probe_batch3 C-11/C-12 两红 triage（只定性，未落码）
- `tune_longpress_feel_20261203.md` — 长按手感全面调优（tune_longpress_feel_20261203）
- `verify_0.9.107_install_20261203.md` — 0.9.107 装机桥验证报告（2026-12-03 晚）
- `verify_0.9.108_install_20261203.md` — 0.9.108 装机桥验证报告（2026-12-03 晚）
- `verify_ios_sim_next_period_20261212.md` — iOS 下期模拟器补验三项（2026-12-12）
- `verify_ios_slash_all_mix_matrix_20261212.md` — iOS 斜杠全项 + 混排矩阵验证（2026-12-12）
- `verify_live_2026-11-26.md` — 活体验证报告 · 2026-11-26（Web 全量回归 + 原生接线深核）
- `verify_web_slash_mix_matrix_20261212.md` — Web 斜杠全项 + 混排矩阵验证（2026-12-12）

### docs/archive/ — 归档打包（147 份）

已执行完毕的历史链按链打包（链首 `INDEX.md` 为链索引，分组与挂接文档见第二节「历史链归档」）；全面审计原始分片（audit-full-parts，2026-12-02 自 `docs/reports/audit_parts/` 整组移入）亦在此层。原文不动，只作证据回溯。

- `INDEX.md`（`docs/archive/audit-batches/`）— 归档链索引：全面排查/修复批次（audit-batches）
- `INDEX.md`（`docs/archive/bridge/`）— 归档链索引：App 内 MCP 桥 M1–M3（bridge）
- `INDEX.md`（`docs/archive/ci-gates/`）— 归档链索引：CI 门禁（ci-gates）
- `INDEX.md`（`docs/archive/docs-governance/`）— 归档链索引：文档治理（2026-12-02 批）（docs-governance）
- `INDEX.md`（`docs/archive/gallery/`）— 归档链索引：画廊添加（gallery）
- `INDEX.md`（`docs/archive/godfile-split/`）— 归档链索引：上帝文件拆分（godfile-split）
- `INDEX.md`（`docs/archive/landing/`）— 归档链索引：总落码清单（landing）
- `INDEX.md`（`docs/archive/seed/`）— 归档链索引：演示种子集（seed）
- `INDEX.md`（`docs/archive/selftest/`）— 归档链索引：UI 自检驱动与覆盖矩阵（selftest）
- `INDEX.md`（`docs/archive/slash/`）— 归档链索引：斜杠菜单（slash）
- `INDEX.md`（`docs/archive/splash/`）— 归档链索引：开屏（splash）
- `INDEX.md`（`docs/archive/statusbar/`）— 归档链索引：状态栏字色（statusbar）
- `INDEX.md`（`docs/archive/title-capsule/`）— 归档链索引：标题胶囊（title-capsule）
- `INDEX.md`（`docs/archive/undo/`）— 归档链索引：撤销/重做（undo）
- `INDEX.md`（`docs/archive/weather/`）— 归档链索引：天气（weather）
- `audit_docs_coverage_20261202.md`（`docs/archive/docs-governance/`）— 文档覆盖排查报告（2026-12-02）
- `audit_docs_optimization_20261202.md`（`docs/archive/docs-governance/`）— 文档双维度优化审计（2026-12-02）
- `audit_markdown_slash.md`（`docs/archive/slash/`）— 审计：斜杠菜单全项 + 纯文本路径 + Markdown 完整适配（2026-11-22）
- `audit_native_gallery_add.md`（`docs/archive/gallery/`）— 原生画廊有图态添加路径同型排查（2026-11-28）
- `audit_search_weather.md`（`docs/archive/weather/`）— 原生补齐调研：搜索匹配域（H18）与天气链（H17）
- `audit_slash_anchor_progress.md`（`docs/archive/slash/`）— 斜杠面板定位根治 + 键盘删块收口 — 取证落盘（停线交接）
- `audit_slash_md_report.md`（`docs/archive/slash/`）— 审计报告：斜杠菜单 + Markdown 渲染（Rust Web 版 vs 原版）
- `audit_slash_text.md`（`docs/archive/slash/`）— 审计线 C：斜杠菜单逐项 + 普通文本适配核查
- `audit_title_caret_ghost.md`（`docs/archive/title-capsule/`）— 标题胶囊「双光标 + 输入跳变」根因报告
- `audit_title_input.md`（`docs/archive/title-capsule/`）— 审计线 B：标题胶囊输入态专项排查（第二代控制器）
- `audit_weather_settings_gap.md`（`docs/archive/weather/`）— 设置页天气栏差距排查（只排查，未落码）
- `audit_web_launch_readability.md`（`docs/archive/splash/`）— Web 启动层可读性审计与根治（audit_web_launch_readability，2026-12-01）
- `ci_diag_8c143c5.md`（`docs/archive/ci-gates/`）— CI 定因：moment-rust-web 在 8c143c5 Run failed（2026-11-29）
- `diag_statusbar_dark.md`（`docs/archive/statusbar/`）— 状态栏字色深浅往返不回位——诊断（diag_statusbar_dark）
- `diagnose_batch2_slash.md`（`docs/archive/slash/`）— 确诊：批 2 — 斜杠面板与命令落地（只读确诊，未改产品代码）
- `diagnose_batch4_undo.md`（`docs/archive/audit-batches/`）— 批 4（B-4）撤销粒度确诊报告
- `eval_docs_index_duplication_20261202.md`（`docs/archive/docs-governance/`）— 评估：文档总索引（DOCS.md）与正文软链接是否重复（2026-12-02）
- `feat_bridge_m3c.md`（`docs/archive/bridge/`）— 桥 M3c 落码报告（运维打通：运维命令 + 三景 + 救援两件）
- `feat_seed_demo_backfill.md`（`docs/archive/seed/`）— 种子 demo 5 条补齐（feat_seed_demo_backfill）
- `feat_seed_placeholder_coverage.md`（`docs/archive/seed/`）— 种子占位文可执行覆盖全（feat_seed_placeholder_coverage）
- `feat_weather_i18n.md`（`docs/archive/weather/`）— feat_weather_i18n — 天气状况文字进语言包（审计 G-5 落地）
- `feat_web_splash_replica.md`（`docs/archive/splash/`）— Web 启动页复刻替换（feat_web_splash_replica）
- `feat_web_splash_rust_page.md`（`docs/archive/splash/`）— Web 开屏 Rust 页化 + index 全量 Rust 源化（feat_web_splash_rust_page）
- `fix_audit_batch3_media.md`（`docs/archive/audit-batches/`）— 全面审计批 3：媒体解码与呈现 — 落地报告
- `fix_audit_batch4_editor.md`（`docs/archive/audit-batches/`）— 全面审计批 4（编辑器遗留）落地报告
- `fix_audit_batch6_home.md`（`docs/archive/audit-batches/`）— 全面审计批 6 落地报告：首页细项 + 账本/断言回写
- `fix_ci_docs_index_order_20261202.md`（`docs/archive/docs-governance/`）— CI 文档索引生成序定因与根治（fix_ci_docs_index_order_20261202）
- `fix_ci_red_0969.md`（`docs/archive/ci-gates/`）— CI 红定因与根治（0.9.69 推送后）
- `fix_ci_rustweb.md`（`docs/archive/ci-gates/`）— CI moment-rust-web 持续红：诊断与根治（2026-11-27）
- `fix_ci_zombie_keys.md`（`docs/archive/ci-gates/`）— CI 门禁盲区根治：僵尸键扫描动态引用误判（2026-11-27）
- `fix_docs_index_generated_20261202.md`（`docs/archive/docs-governance/`）— 索引 B1 改造落地：DOCS §三脚本生成化与 D3 改判生成一致性（fix_docs_index_generated_20261202）
- `fix_docs_naming_unify_20261202.md`（`docs/archive/docs-governance/`）— 根目录文档命名统一（D8 落地，2026-12-02）
- `fix_docs_redlines_handover_20261202.md`（`docs/archive/docs-governance/`）— 红线/口径「AI 交接可读性」审计与补齐（2026-12-02）
- `fix_docs_structure_20261202.md`（`docs/archive/docs-governance/`）— 全仓文档结构梳理：规范立版 + 分批套改（fix_docs_structure_20261202）
- `fix_docs_user_pages_en_20261202.md`（`docs/archive/docs-governance/`）— 文档审计 U3/U5 落地：用户向三小页 + 英文 README（2026-12-02）
- `fix_factory_seed_i18n_2.md`（`docs/archive/seed/`）— 工厂种子文走键第二批（fix/factory-seed-i18n-2）
- `fix_gallery_skeleton_spawn.md`（`docs/archive/gallery/`）— 画廊加图后下方冒出空骨架卡——排查与根治（fix_gallery_skeleton_spawn）
- `fix_native_gallery_batch.md`（`docs/archive/gallery/`）— 原生画廊批（fix_native_gallery_batch）
- `fix_native_weather_district.md`（`docs/archive/weather/`）— 原生天气地址区级精度调优（fix_native_weather_district）
- `fix_native_weather_lang_coverage.md`（`docs/archive/weather/`）— 天气位置名按语言覆盖 — 普查、根治与覆盖（fix/native-weather-lang-coverage）
- `fix_readme_index_slim_20261202.md`（`docs/archive/docs-governance/`）— README 文档索引节瘦身 — 成段罗列改紧凑指针块
- `fix_readme_overhaul_20261202.md`（`docs/archive/docs-governance/`）— README 整体调优（2026-12-02）
- `fix_readme_screenshots_20261202.md`（`docs/archive/docs-governance/`）— README 截图收尾（U1）— 五面逐份完整性判定、三面换新、两面待补拍
- `fix_seed_placeholder_i18n.md`（`docs/archive/seed/`）— 图文卡种子占位文双端同改走键（fix/seed-placeholder-i18n）
- `fix_seed_replant_gate_20261203.md`（`docs/archive/seed/`）— P-01 空库重播种子根治（fix_seed_replant_gate，2026-12-03）
- `fix_seed_scenario_ja_tw_rounds_20261202.md`（`docs/archive/seed/`）— 种子场景补日语/繁中两轮（fix_seed_scenario_ja_tw_rounds_20261202）
- `fix_seed_set_first_memo_removed_20261202.md`（`docs/archive/seed/`）— 种子集改判落地（fix_seed_set_first_memo_removed_20261202）
- `fix_slash_menu_new_items.md`（`docs/archive/slash/`）— 斜杠菜单新加入项渲染全面排查与根治（fix_slash_menu_new_items）
- `fix_splash_flash_sequence.md`（`docs/archive/splash/`）— 开屏闪现根治（fix_splash_flash_sequence）
- `fix_statusbar_appearance_toggle.md`（`docs/archive/statusbar/`）— 状态栏三症状统一根治：落定收敛机制（fix_statusbar_appearance_toggle）
- `fix_statusbar_appearance_trigger.md`（`docs/archive/statusbar/`）— 状态栏原生适应补遗——外观切换补案（fix_statusbar_appearance_trigger）
- `fix_statusbar_band_content.md`（`docs/archive/statusbar/`）— 状态栏「带下内容」根治（fix_statusbar_band_content）
- `fix_statusbar_dynamic.md`（`docs/archive/statusbar/`）— 状态栏字色二轮根治：动态识别带区后方实际内容（fix_statusbar_dynamic）
- `fix_statusbar_render_sample.md`（`docs/archive/statusbar/`）— 状态栏字色三轮根治：全页面统一带区渲染采样（fix_statusbar_render_sample）
- `fix_statusbar_rollback_all.md`（`docs/archive/statusbar/`）— 状态栏全页回退（三轮渲染采样整层拆除，回到兜底版）
- `fix_statusbar_root_fullbleed.md`（`docs/archive/statusbar/`）— 开屏白边根治（fix_statusbar_root_fullbleed，2026-11-28）
- `fix_statusbar_sampling.md`（`docs/archive/statusbar/`）— 状态栏字色根治第二阶段：全局背景色采样落码
- `fix_statusbar_sampling_integrity.md`（`docs/archive/statusbar/`）— 状态栏采样完整性审计与根治（fix_statusbar_sampling_integrity）
- `fix_title_capsule_center.md`（`docs/archive/title-capsule/`）— 标题胶囊预览态居中根治
- `fix_title_capsule_center2.md`（`docs/archive/title-capsule/`）— 标题胶囊预览态居中二次根治
- `fix_title_capsule_reedit.md`（`docs/archive/title-capsule/`）— 标题胶囊不能二次编辑——根治报告
- `fix_title_capsule_web_align.md`（`docs/archive/title-capsule/`）— AUD-B-02 落码：标题胶囊口径对齐 Web
- `fix_title_caret_center.md`（`docs/archive/title-capsule/`）— 标题 caret 环根治：空编辑态插入点落占位行缘、偏离中心 23.2
- `fix_title_caret_start.md`（`docs/archive/title-capsule/`）— 标题 caret 环改判：空占位光标回开头位（指标纠正，撤销强制居中）
- `fix_title_center_short.md`（`docs/archive/title-capsule/`）— 标题胶囊短标题不居中（三修）——占位呈现者定案
- `fix_title_center_short_text.md`（`docs/archive/title-capsule/`）— 标题胶囊真实短标题不居中（四修）——帧链端到端定案
- `fix_title_commit_propagation.md`（`docs/archive/title-capsule/`）— 标题提交→库回读传播缺口根治（fix_title_commit_propagation）
- `fix_title_compact_freeze.md`（`docs/archive/title-capsule/`）— 标题胶囊横排点按卡死——根治报告
- `fix_title_glyph_center.md`（`docs/archive/title-capsule/`）— 标题字形环根治（五修）：展示态真实文本在已居中的字段内仍左排
- `fix_title_vertical_render.md`（`docs/archive/title-capsule/`）— 编辑页标题胶囊竖排渲染异常根治（0.9.56 真机回归二）
- `fix_trailing_atomic_weather_archive.md`（`docs/archive/weather/`）— 文末原子集对账统一 + 历史归档天气 key 回溯清理
- `fix_undo_redo_apply.md`（`docs/archive/undo/`）— 撤销/重做三症根治（fix_undo_redo_apply）
- `fix_undo_step5_selection.md`（`docs/archive/undo/`）— fix_undo_step5_selection — EDT-14 步 5 选区恢复实测缺陷根治
- `fix_undo_step7_adjudicate.md`（`docs/archive/undo/`）— 撤销步 7 / 重做光标落开头 — 裁定与根治（fix_undo_step7_adjudicate）
- `fix_undo_system_ui_feedback.md`（`docs/archive/undo/`）— 三指撤销/重做系统提示面缺失（fix_undo_system_ui_feedback）
- `fix_undo_view_sync_step7.md`（`docs/archive/undo/`）— 撤销面三项收口（fix_undo_view_sync_step7）
- `fix_weather_subtitle_i18n.md`（`docs/archive/weather/`）— 设置页天气项副标题文案更换 + 五语同步（2026-11-27）
- `fix_web_firstframe_sync_seed.md`（`docs/archive/seed/`）— Web 首帧一跳根治（fix/web-firstframe-sync-seed，2026-11-29）
- `fix_web_gallery_add.md`（`docs/archive/gallery/`）— Web 画廊添加失效根治 + 同型普查 + 媒体几何统一
- `fix_web_gallery_add_bar.md`（`docs/archive/gallery/`）— Web 画廊追加入口改操作条（fix_web_gallery_add_bar）
- `fix_web_splash_anim_root.md`（`docs/archive/splash/`）— 开屏动效根治（fix_web_splash_anim_root，2026-12-02）
- `fix_web_splash_bands_r2.md`（`docs/archive/splash/`）— Web 开屏上下带 R2 线：逐帧定因 + 铬面单一机制收敛（fix_web_splash_bands_r2，2026-12-02）
- `fix_web_splash_body_model.md`（`docs/archive/splash/`）— Web 开屏 body 根模型对齐（fix_web_splash_body_model）
- `fix_web_splash_chrome_zones.md`（`docs/archive/splash/`）— 开屏 chrome 区白栏定点 —— 传播普查 + 单页多变体诊断页（fix_web_splash_chrome_zones）
- `fix_web_splash_dark.md`（`docs/archive/splash/`）— Web 开屏深色模式真机呈黑底——排查结论：无缺陷，深色黑灰即原生规格（fix_web_splash_dark）
- `fix_web_splash_fullbleed.md`（`docs/archive/splash/`）— Web 开屏全面铺满根治（fix/web-splash-fullbleed）
- `fix_web_splash_gradient_coverage.md`（`docs/archive/splash/`）— Web 开屏带案 · 渐变覆盖根治报告（fix_web_splash_gradient_coverage）
- `fix_web_splash_safearea.md`（`docs/archive/splash/`）— Web 启动页安全区实心栏排查根治（fix_web_splash_safearea）
- `fix_web_splash_single_color.md`（`docs/archive/splash/`）— 开屏根页面色改判单色（fix_web_splash_single_color，2026-12-02）
- `fix_web_splash_single_file.md`（`docs/archive/splash/`）— fix_web_splash_single_file —— 开屏单源收拢（视觉复刻原生、贴合 Rust Web 惯例）
- `impl_batch_j2.md`（`docs/archive/audit-batches/`）— 修复批 J2 落码对账（浮层 31 + MD 9 = 40 项）
- `impl_batch_k.md`（`docs/archive/audit-batches/`）— 修复批 K · 音乐卡与图片线 F1–F11 落码报告
- `impl_bridge_m1.md`（`docs/archive/bridge/`）— MCP 桥 M1 落码报告（连通 + 只读）
- `impl_bridge_m2.md`（`docs/archive/bridge/`）— MCP 桥 M2 落码报告（语义读写 + 运维动作）
- `impl_bridge_m3a.md`（`docs/archive/bridge/`）— 桥 M3a 落码报告：场景与指标四件工具（清单 31→35）
- `impl_bridge_m3b_scenarios.md`（`docs/archive/bridge/`）— 桥 M3b 写景四景落码注册（impl）
- `impl_editor_undo_e2.md`（`docs/archive/undo/`）— E2 撤销体系落码报告（审计 F-10 / F-11 / F-12）
- `impl_selftest_u2u3u5.md`（`docs/archive/selftest/`）— impl_selftest_u2u3u5 — 自检覆盖矩阵 U2/U3/U5 探针落地
- `impl_statusbar_native_adaptation.md`（`docs/archive/statusbar/`）— 状态栏字体颜色适应——纯原生方案根治（impl_statusbar_native_adaptation）
- `impl_uitest_u0.md`（`docs/archive/selftest/`）— UI 自检驱动 U0 地基落码报告（桥导航通道 + 在席 EditorModel 注册表）
- `impl_uitest_u1.md`（`docs/archive/selftest/`）— U1 落码报告：UI 自检驱动核 + S1 场景 + B-4 落点映射 + 在席四工具入册 + 在席守卫补齐
- `impl_uitest_u4a.md`（`docs/archive/selftest/`）— U4a 落码报告：自检驱动第二波第一批（六景 + 驱动核泛化）
- `impl_uitest_u4b.md`（`docs/archive/selftest/`）— U4b 撤销面场景批实装报告（EDT-14 undo_redo_roundtrip）
- `impl_weather_settings.md`（`docs/archive/weather/`）— 设置页天气分组重构 · 落码报告
- `impl_weather_tail.md`（`docs/archive/weather/`）— 天气小批 · 登记余项收口（只读准备 + 落码设计，停门）
- `landing_plan.md`（`docs/archive/landing/`）— Mynote 总落码清单（六线审计汇总）
- `opt_web_splash_pacing.md`（`docs/archive/splash/`）— 开屏节奏优化 + 动效相位根治（opt_web_splash_pacing，2026-12-02）
- `part_A.md`（`docs/archive/audit-full-parts/`）— 分片 A 审计：编辑页骨架与样式体系
- `part_B.md`（`docs/archive/audit-full-parts/`）— 分片 B 审计：正文编辑行为（输入 / 选区与光标 / 键盘 / 粘贴 / 占位符 / 自动聚焦 / 撤销 / 滚动 / 点按与长按）
- `part_C.md`（`docs/archive/audit-full-parts/`）— 分片 C 审计：块渲染与 Markdown
- `part_D.md`（`docs/archive/audit-full-parts/`）— 分片 D 审计：卡片与斜杠面板与命令
- `part_E.md`（`docs/archive/audit-full-parts/`）— 分片 E 审计：菜单、对话框、toast、导出与编辑页入口
- `plan_app_mcp_bridge.md`（`docs/archive/bridge/`）— Moment iOS「App 内 MCP 桥」完整方案
- `plan_batch_c_home.md`（`docs/archive/audit-batches/`）— 全面排查批 C（首页形态）· 落码执行清单
- `plan_batch_d_layers.md`（`docs/archive/audit-batches/`）— 落码执行清单 · 批 D：浮层数值（线 2 报告 80 条核证）
- `plan_batch_f_diag.md`（`docs/archive/audit-batches/`）— 批 F（诊断覆盖）落码执行清单 —— 对 audit_detail_diag_ops.md 的逐条核证（2026-11-26，现行 0.9.35）
- `plan_batch_j2_specs.md`（`docs/archive/audit-batches/`）— 修复批 J2（0.9.45）只读规格清单
- `plan_bridge_m3.md`（`docs/archive/bridge/`）— 桥 M3（场景库）实施方案
- `plan_docs_platform_split_20261202.md`（`docs/archive/docs-governance/`）— 立项报告：文档体系 Web / iOS 平台区分治理（plan_docs_platform_split_20261202）
- `plan_godfile_split.md`（`docs/archive/godfile-split/`）— 上帝文件拆分总图（plan_godfile_split）
- `plan_selftest_coverage.md`（`docs/archive/selftest/`）— 自检全场景覆盖矩阵（UI 驱动 × 桥层场景 总注册表）
- `plan_title_tap_caret.md`（`docs/archive/title-capsule/`）— 截断标题点按落点映射（审计 B-4）——根治实施方案
- `plan_ui_selftest_driver.md`（`docs/archive/selftest/`）— 桥内 UI 自检驱动方案（App 内脚本化回路 + 几何量测 + Diag 证据）
- `plan_weather_settings.md`（`docs/archive/weather/`）— 设置页「天气」分组重构方案（只读调研产出，未落码）
- `refactor_colorhex_consolidate.md`（`docs/archive/godfile-split/`）— Color(hex:) 收编报告（refactor_colorhex_consolidate，拆分附带收编 B17）
- `refactor_home_split.md`（`docs/archive/godfile-split/`）— 上帝文件拆分 B15 落地记录（refactor_home_split）
- `refactor_icons_single_source.md`（`docs/archive/godfile-split/`）— 图标集单源批落地记录（refactor/icons-single-source）
- `refactor_imageviews_split.md`（`docs/archive/godfile-split/`）— B16 段 8 图像视图族拆分落地报告（refactor_imageviews_split）
- `refactor_split_merge_0977.md`（`docs/archive/godfile-split/`）— 拆分三批合流总账（0.9.77：B15 首页 / B16 图像视图 / B17 Color 收编）
- `refactor_undo_history_core.md`（`docs/archive/undo/`）— 撤销/重做第三轮根治：焦点不记账 + 载荷完整性锁（refactor_undo_history_core）
- `remove_statusbar_sampling.md`（`docs/archive/statusbar/`）— 背景色采样整套去除（状态栏回系统默认口径）
- `scope_batch6_rest.md`（`docs/archive/audit-batches/`）— 批 6 余项范围核定（只读核定，未落码）

## 处置账（2026-12-02 本轮盘点）

- **reports 原文：保留（现 432 份），删除 0**——历史证据层，原文不改写（本轮仅 release_0998 改名一笔，见覆盖排查报告）。
- **现行层瘦身（2026-12-02 数量梳理，追加处置）：** `moment-visual-language.md` 与 `engineering-notes.md` 两份原版文档已自 `docs/` 降级移入 `docs/reports/` 证据层（前者现行内容已并入 `DESIGN.md` §一/§五，后者仍有效语义已由现行规范承接），全仓指针（README / CONTEXT / 本页 / 设计规范出处）同步改指；`docs/reports/audit_parts/` 五份分片整组移入 `docs/archive/audit-full-parts/` 打包收纳。整理后现行层 = 根 8 份 + `docs/` 4 份 + 模块内 8 份。
- **建议归档候选：已执行（2026-12-02，用户裁定）。** 上条候选整批按链打包入 `docs/archive/`（godfile-split / landing / selftest / bridge / slash / audit-batches 六链共 38 份，链首各留 `INDEX.md`），每条链已挂到对应现行文档（DEVELOPMENT 一.12 / CONTEXT / WORKFLOW 5.4 / 本页第二节），README 两版未加。归档账原文 archive_docs_batch_20261202.md 已于 2026-12-06 精简批删除（结论即本账）；候选原始清单见 `audit_docs_coverage_20261202.md` 第九节。
- **《教训沉淀》合并：已落（2026-12-02，用户裁定）。** 原独立文件《教训沉淀》已并入 `DEVELOPMENT.md` 第六章「教训沉淀」（按主题分 6.1–6.5 小节、条号沿原编号、与红线重复者只留规范口径、本章补 1 条签名校验新条），独立文件已删除（git 历史可溯、不留空壳）；全仓引用已同步改指 DEVELOPMENT.md 对应章节（README、CONTEXT、CHANGELOG、架构设计、设计规范、WORKFLOW、上期回顾与本页）；docs/reports 历史报告原文内的旧称谓按证据层原样保留。
- **新增：本页 `docs/DOCS.md`**，与 `docs/WORKFLOW.md` 新增「可复用链路」节同批落。

## 处置账（2026-12-06 精简批）

- **背景**：reports 四天内 432→534 份，提炼断档（结论只活在单篇报告）、现行层多处停在 12-02、三棵树文档分叉。本批以 release/0.9.125 树为文档真源统一处置。
- **沉淀补齐**：阶段回顾第三期（12-03→06）；CHANGELOG 补 iOS 0.9.103–113 与 Web 批一至批七；CONTEXT 现行状态更新并去重两节（红线/索引单点维护）；DEVELOPMENT 红线编号撞车消解（R50 合流硬门 / R51 断言随变更 / R52 读代码定因）+ 教训 30–43；WORKFLOW/DESIGN/ARCHITECTURE/TESTING 现行口径补齐，WORKFLOW §八可复用链路扩至 8.6–8.11（发布 E2E / 合流硬门 / 计数锁改判 / 探针就绪门 / 清盘规矩 / 分片传输）。
- **README 与用户文档**：中英 README 11 处过时修正（命令数、hashtag、导出多选、导入合并、回收站自动清理、头像范围、背景图、天气 IP 定位、双写日期、英文版版本号、开发者节口径）；`docs/user/` 指南与数据安全页同源修正。
- **证据回收**：Web 八次部署报告与导出整链重写报告自 deploy 分支/历史提交回收入 `docs/reports/`（此前引用悬空、索引缺席），共 10 份。
- **合并**：`PUSH.md` 并入 WORKFLOW 3.7，原文件保留跳转页；现行层指针全量改指。
- **删除 8 份**（零引用、结论已承接的过程件）：archive_docs_batch_20261202.md、audit_readme_optimization2_20261202.md、audit_readme_product_coverage_20261202.md、audit_readme_redundancy_20261202.md、fix_docs_meta_placement_20261202.md、fix_docs_simular_retire_20261202.md、fix_scenario_adjudicate.md、merge_09120_20261205.md。其余低价值候选（adjudicate/merge/治理过程件）均有引用承接，不删原文，随主题链打包批移动归档（移动不改名、不断链）。
- **导航**：本页 §二新增「主题链」节（链尾结论报告 + 长期文档承接点）；§三名录脚本重生成。
- **纪律新增**（入 DEVELOPMENT 七章口径）：结案即提炼——一条线收官时结论按去向写入长期文档（操作链路→WORKFLOW、机制教训→DEVELOPMENT 六章、UI 定案→DESIGN、版本账→CHANGELOG），报告只留证据；retrospect 每期逐份过「已提炼/已归档/仍在途」；reports 已结主题链定期打包入 archive，恒定在途规模。
- **下一批**：reports 已结主题链物理打包（statusbar / title-capsule / undo / seed / docs-governance / ci-gates 等，链首 INDEX 沿既有形态）；WORKFLOW 既有运维段机器名逐处核对中性化。
- **主题链打包批（2026-12-06，同日续批）**：已结八链共 74 份自 reports 移入 `docs/archive/`（statusbar 12 / title-capsule 15 / undo 7 / seed 8 / docs-governance 13 / ci-gates 4 / gallery 5 / weather 10），链首 INDEX 沿既有形态（沿革 + 现行口径承接点 + 链内清单）；移动不改名，裸名引用不断链，路径形引用 18 文件同步改指。reports 535→461 份。在途链（hashtag Web 面、拾起打磨、导出/PDF 阶段二）结案后再打包。
- **主干合并批（2026-12-06）**：release/0.9.125 与 deploy 批七整树合入 main，main 自此为双端代码 + 文档真源（iOS 0.9.125、Web 生产批七 c4a4675910）；代码冲突 47 处逐块处置（两边机制并存、矛盾以生产为准并点名），Web 线 37 份报告补状态标注、release_web_20261201 更名 deploy_web_20261201、五条历史引用入文档门豁免表、GM220 行数锁随头像条改判 6→7、7c 登记 zh-TW export.att_name。验证：文档门 5/5、iOS 静态段全绿、cargo check core/storage/web/ffi 全过。后续发布支自 main 分出、合回 main，不再长期三树分叉。
- **文档增量复查批（2026-12-06 午后）**：删除零引用过程件 5 份（prep_web_merge_batch5、doc_consolidation、eval_text_family_menu_edit_gate、govern_assertion_registry_frontload、toolchain_sdk_single_272，结论均已承接）；study_e17_start/chore_web_wasm_slim/fix_probe_batch3_route 各有 1 处证据层引用保留。已结链打包候选登记：splash 链 13 份、hashtag 链 5 份、游程链 5 份、旧 release 报告 27 份（0.9.55–0.9.97），PDF 链阶段二启动前不打包。

- **开屏链打包 + 近两日沉淀批（2026-12-06 晚）**：开屏已结链 15 份自 reports 移入 `docs/archive/splash/`（链首 INDEX；`splash-frames` / `splash-replica-shots` 证据帧仍留 reports，未提交对照图不入库）。现行层同步：README / guide 双态两端已启用；CONTEXT / CHANGELOG 现行戳 `8af50a7820`、iOS 0.9.126；DESIGN 补 AL-7 / 圆勾选 / 卡片非双态；TESTING 套马分诊；DEVELOPMENT 教训 47–50；WORKFLOW §8.13–8.14；新增 `deploy_web_batch8_20261206.md`，扩展 `release_0.9.126.md` 交叉引用。未动：PDF 阶段二、SQLite 翻旗、个人开发者项；回顾 `retrospect-2026-12-03-06.md` 正文不回改。

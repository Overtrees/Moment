# 归档史：桥·门禁·部署史（dated，2026-11-21 – 2026-12-20 主题册合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2027-01-02
> 结论状态：历史证据

2027-01-02 按类型重构：原主题册 6 册（bridge.md、bridge-gates-deploy-history.md、deploy-web.md、selftest.md、godfile-split.md、repay.md）逐字并入本册、原壳已删（git 历史可溯）；每册正文除一级题降为二级节题外逐字保留，文中状态/包号/指针为当时记录，现行口径认根规范与 CONTEXT.md。

## 原册 bridge.md：归档主题：bridge（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 7 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **桥 M3c 落码报告（运维打通：运维命令 + 三景 + 救援两件）**（2026-12-02，原 feat_bridge_m3c.md）：日期：2026-11-29。分支 feat/bridge-m3c（worktree ~/workspace/Moment-m3c，基线本地 main d4447e7 = 0.9.72 合并树）。 只落码 + 本机构建期自检；不出包、不推送，成果随下一批出包 （tree 冒烟 + 中继重部署 + 装机桥验收）。
- **MCP 桥 M1 落码报告（连通 + 只读）**（2026-12-02，原 impl_bridge_m1.md）：日期：2026-11-27。依据：plan_app_mcp_bridge.md（M1 范围钉子优先于 方案全集）。状态：落码完成、未提交、未在 tree 构建（0.9.49 冒烟 占用 tree，构建由主线在本批落版时统一跑）。本机自检：新增 Swift 六 文件 swift-frontend -parse 全过；verify_ios.sh 本机跑 [16] 组七项全 绿、[9] 源侧全绿；全量 verify 仅剩两条「本机无构建产物」…
- **MCP 桥 M2 落码报告（语义读写 + 运维动作）**（2026-12-02，原 impl_bridge_m2.md）：新增 11 件，三方清单（App BridgeProto.toolNames / 中继 worker.js TOOLS / 连接器 ALLOWED_TOOLS）已逐名对账一致（脚本比对 app-only 与 relay-only 均为空集）。新 manifestHash = 05bff500af70116f970f42687eb9454a99dd74ee887edc83fb8708e58c4a7035（sha256("2025-06-1…
- **桥 M3a 落码报告：场景与指标四件工具（清单 31→35）**（2026-12-02，原 impl_bridge_m3a.md）：依据：plan_bridge_m3.md（§3 门归属、§4 场景引擎与 journal、§5 场景目录与红线）+ plan_selftest_coverage.md §5（矩阵裁定 metrics_create_settle 随 M3a 补出）。落码门：组版提交 HEAD 6ce6cd8 落定后开工；多批同树在途，动工前 git diff 全量快照、逐 hunk 避让，完工复验他人 hunk 完好（见 §6）。App 侧未提交、未 b…
- **桥 M3b 写景四景落码注册（impl）**（2026-12-02，原 impl_bridge_m3b_scenarios.md）：
- **Moment iOS「App 内 MCP 桥」完整方案**（2026-12-02，原 plan_app_mcp_bridge.md）：纪律：以上证据能定位启动步与动作序列，但不能替代 .ips 的符号化堆栈；方案不承诺桥能给出崩溃堆栈，定因等级按 §8 标注。；处置：本节只写 2026-11-27 调研时源码已存在的事实；凡「建议新增」均在后续章节明示，不把规划写成现状。
- **桥 M3（场景库）实施方案**（2026-12-02，原 plan_bridge_m3.md）：1. 执行位置裁定：场景库内置于 App（编译期场景注册表 + App 内引擎 + 本地 run 日志），scenarios_run 异步作业模型沿用原方案 §3.3。连接器侧 只保留 runbook 级编排（OPS 源头发布、safe_mode_drill 的安全模式外腿）， 中继侧不放任何场景逻辑。裁定理由见 §3——决定性一条：**写场景的夹具 必须在 App 内建（正文不出设备），连接器/中继编排绕不开被冻结的；处置：只读/控制…

## 原册 bridge-gates-deploy-history.md：归档主题：ci-gates（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 4 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **CI 定因：moment-rust-web 在 8c143c5 Run failed（2026-11-29）**（2026-12-02，原 ci_diag_8c143c5.md）：CI 红的根因不是体积门、不是代码/测试缺陷，而是 scripts/verify_rustweb.sh 第 20 节「Diag 当天环双端容量同值锁」的原生侧取源在上帝文件拆分 B4 后未改指：脚本仍从 MomentApp.swift 提取 DiagLog 当天环上限，而 DiagLog 已整段迁至 MomentDiag.swift，提取为空 → 两行假红 → job 失败。锁定的口径值（2000）两端都在、逐值未漂移。已按仓库改指惯例…
- **CI 红定因与根治（0.9.69 推送后）**（2026-12-02，原 fix_ci_red_0969.md）：proven：红 step 为 scripts/verify_rustweb.sh 第 8 节体积门，失败原文「wasm 体积 4247489 B 超预算 4220151 B」，超 27,338 B；同批其余 168 项全过，dist 总体积门两口径均过。 proven：同源码仅换编译器，主 wasm 由 4,214,431 B 涨至 4,247,489 B（+33,058 B / +0.78%）——纯 rustc 1.99.0 → 1…
- **CI moment-rust-web 持续红：诊断与根治（2026-11-27）**（2026-12-02，原 fix_ci_rustweb.md）：「持续红」不是单一故障，是两段性质完全不同的红，混在 失败邮件里看成了一片；处置：docs/WORKFLOW.md §3.2 新增「提交顺序（CI 不变量）」
- **CI 门禁盲区根治：僵尸键扫描动态引用误判（2026-11-27）**（2026-12-02，原 fix_ci_zombie_keys.md）：根因：第 7b 节只认 Lang.t("字面量") 一种引用形态，节首注释中断言的；处置：14 个误报僵尸键，全部为动态引用

## 原册 deploy-web.md：归档主题：deploy-web（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 10 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **Web 五线合流发布 — release/web-20261201（2026-12-01）**（2026-12-01，原 deploy_web_20261201.md）：probe_launch_readability 主跑红，定因（探针量法问题、非
- **Web 批七部署报告（S5 收口：合流 + tree 全量验证 + 部署）**（2026-12-05，原 deploy_web_batch7_20261205.md）：未部署（停线）：run_all 引入红 ≠ 0（新红 9 件、B-8 为模型级产品路实证），按门禁纪律停在部署前。生产分支 feat/web-splash-rust-page 未快进、线上仍为 e821261e32（SCROLLTRACE 戳）不变；归档戳 bc563501de 未归档、dist 留 tree 克隆在位（同 dist 即判读对象，修复线可直接复用复验）。接缝单独部署线待命未动——本…；处置：修复线 fix/web-bat…
- **Web 部署批八（2026-12-06）：MD 双态生产化 + 待办翻勾/导出圆勾选 + MIME 嗅探**（2026-12-06，原 deploy_web_batch8_20261206.md）：
- **Web 合流部署批二轮终局（deploy_web_merge_batch2_20261203）**（2026-12-03，原 deploy_web_merge_batch2_20261203.md）：首轮 run_all 浏览器段整体作废：新建 wmb2 工作树无 node_modules（playwright-core 缺失，全部浏览器套件同签名失败）；静态段唯一红为 §8 预算（即 §1 的归因续更项）。修复（node_modules 接一轮批工作区同一份、预算续更落码）后重跑完整 run_all，首跑判读不入账。；处置：probe_ms_check_left：导入确认原点 .backup-btn.primary——P-05 后…
- **Web 合流部署批三轮终局报告（2026-12-03）**（2026-12-03，原 deploy_web_merge_batch3_20261203.md）：cargo test：moment-storage 一红——bomb_package_imports_via_staging 报 DiskFull。定因 proven 为环境项：该测在 target/test-storage-bomb 下展开 6×192MiB、峰值需约 2.3G，而本轮 target 所在根卷一度仅余 511M（本批工作树自带 target 1.8G 压卷）；腾盘至根卷余 2.9…
- **Web 合流部署批四轮终局报告（2026-12-04）**（2026-12-04，原 deploy_web_merge_batch4_20261204.md）：定因链（证据分级）：线上全链探针 v1 选区臂红（结果 #段落二、选区文本消失）→ 差分三臂实证「选区被 / 令牌消费」为全行内项同规（bold 同法同形态）、非 hashtag 病，v1 选区断言前提与产品斜杠流设计不符、作废 → 折叠光标点击臂正常（普通段落二#）→ Enter 臂独缺 #（proven）→ 读码坐实双分发面漏一（proven）。；处置：hashtag Enter 分发面漏收编：斜杠面板有双分发面——点击走 Rust…
- **Web 合流部署批五轮终局报告（2026-12-04）**（2026-12-04，原 deploy_web_merge_batch5_20261204.md）：头像探针方法学留账（探针侧、非产品面）：首跑长按未进编辑态，定因为开屏驻留层（1500ms）截获指针——等开屏退场后同路径即过（产品侧 Diag HOME avatar edit enter (web) 实证、命中点 elementFromPoint 在 wrap 内）；选图段 Playwright 的 locator.click 会被 filechooser 拦截挂起，改以 setInputFi…
- **Web 合流部署批六轮终局报告（2026-12-05）**（2026-12-05，原 deploy_web_merge_batch6_20261205.md）：五线 Web 面合流，一次全量、一次部署：手势页头像条（§72）、导出打印面内缩收敛（§73）、编辑页背景接缝（§74）、标签派生全段拼接（§75）、导出待办行对齐（§76，原 §74 组批改判 §76）。生产戳 db306b5cd9（前戳 acd6ab92cb）。
- **Web 合流部署批终局（deploy_web_merge_batch_20261203）**（2026-12-03，原 deploy_web_merge_batch_20261203.md）：前线 phase2b 的浏览器段结果整体作废：run_all 自带 serve_headers.py 绑 8096 失败（端口被他线 msleft 的旧生产 dist 服务占用），全部套件实际打在旧生产 dist（4e93b89eea）上。两套红冒烟（settings / i18n）由此全解释——旧生产无「高级」行、语言行是 .list-item 非 .set-row。处置：杀停 phase2b 进程组，改走空闲端口 8197 对合流…
- **Web SCROLLTRACE 埋点部署报告（2026-12-05，部署完成）**（2026-12-05，原 deploy_web_scrolltrace_20261205.md）：首轮 ②b 真红存档（d3b446f2）：采样行页面签名为裸词 edit、缺 pg= 前缀，探针字段正则不合；双侧源码对读定因 = diag.rs SCROLLTRACE_JS 返回串是唯一偏离点（规格与 Rust 侧注释均要求 pg= 字段），§78 旧锁只锁发射点与字段名出现、未锁拼接形态，为锁面盲区——6440ff86 一并补锁。

## 原册 selftest.md：归档主题：selftest（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 7 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **impl_selftest_u2u3u5 — 自检覆盖矩阵 U2/U3/U5 探针落地**（2026-12-02，原 impl_selftest_u2u3u5.md）：日期：2026-11-28。依据：plan_selftest_coverage.md §6.1（U2）/§6.2（U3）/§6.4（U5）， 矩阵增补记录 §4.13。性质：实现批——全部场景/探针只落码，桥上实跑待 BRG-09 （S1 于 0.9.58+ 复跑两遍 ok）后由主线另派，本报告不作任何实跑表述。
- **UI 自检驱动 U0 地基落码报告（桥导航通道 + 在席 EditorModel 注册表）**（2026-12-02，原 impl_uitest_u0.md）：未碰：桥清单/协议/传输/协调器/运维/设置文件、设置区、卡片渲染段、build 脚本（无新文件，无需改构建名单）。
- **U1 落码报告：UI 自检驱动核 + S1 场景 + B-4 落点映射 + 在席四工具入册 + 在席守卫补齐**（2026-12-02，原 impl_uitest_u1.md）：基线 HEAD 9d9dd9f（0.9.55）。本批只落码，未提交、未 bump。规格源：plan_ui_selftest_driver.md（U1 段 + §7.3）、plan_title_tap_caret.md（B-4）、impl_uitest_u0.md（地基接口）。
- **U4a 落码报告：自检驱动第二波第一批（六景 + 驱动核泛化）**（2026-12-02，原 impl_uitest_u4a.md）：基线 HEAD 6ce6cd8（0.9.57 组版落定）。本批只落码，未提交、未 bump，随下一组版。规格源：plan_selftest_coverage.md §6.3（U4a 取项）+ U4a 停门回报蓝图 + impl_uitest_u0/u1.md（地基与 S1 形态）。同树多批并行：动工前全量 diff 快照（/tmp/u4a_base_diff.txt，1943 行）映射在途批，逐 hunk 避让；完工复验他人 hunk…
- **U4b 撤销面场景批实装报告（EDT-14 undo_redo_roundtrip）**（2026-12-02，原 impl_uitest_u4b.md）：2026-11-27 晚。基线 HEAD e12fc62（0.9.59）+ E2 未提交落码之上施工； E2 hunk 只读未动，本批只加场景、断言与矩阵回写，未改任何功能代码； 未提交、未 bump，随 0.9.60 组版。规格出处：plan_selftest_coverage.md §4 EDT-14 行、§6.3 U4b 取项、§6.8 出包回归子集口径； impl_editor_undo_e2.md §六终判点与 §七交接（场景…
- **自检全场景覆盖矩阵（UI 驱动 × 桥层场景 总注册表）**（2026-12-02，原 plan_selftest_coverage.md）：1. 全集共 157 行（§4 逐行）：首页 23、编辑页 64（壳/标题/转场 12 + 块与编辑语义 19 + 拖拽/双栏/浮层 18 + 媒体/卡片/解析链 15， 含增补行）、图片页 8、设置族 16、启动/救援/OPS 15、桥 13、数据层 与全局 14、横屏/宽屏形态 4。其中已覆盖 37 行（构建期/已落场景/ 桥工具可直判）、计划覆盖 12 行（U2/U3/M3b–c）、 部分覆盖或功能已落而场景未建 14 行（跨块选…
- **桥内 UI 自检驱动方案（App 内脚本化回路 + 几何量测 + Diag 证据）**（2026-12-02，原 plan_ui_selftest_driver.md）：1. 形态：新增一组桥工具 uitest_*（清单见 §2），执行体是 App 内的 「自检驱动」：命名场景（编译期内置脚本，不接受桥上传任意步骤）+ 视图 注册表（可测面以 id 注册 frame 与动作入口）+ 主线程串行步进引擎 （异步作业模型，沿用桥方案 §3.3 的 runId/轮询形态）。 2. 「模拟点击」的口径：不构造 UITouch、不注入 UIKit 事件、不碰私有；处置：只写基线源码已存在的事实；「建议新增」在后续…


## 覆盖矩阵登记行（verify 锁消费面）

自检覆盖矩阵全集（原 plan_selftest_coverage.md）随线 BD 主题合并删除；下行是 verify_ios 静态锁仍在消费的场景登记行，线 BH 恢复登记于此（矩阵维护纪律：场景增删先改本节登记行）。矩阵全集历史见 git 历史。

| 编号 | 覆盖面 | 层 | 状态 | 归属 |
|---|---|---|---|---|
| EDT-14 | 撤销/重做回路（模型链 + 菜单项可用态） | UI | **已覆盖**（U4b undo_redo_roundtrip 景已落：以 E2 漏斗为被测面验爆发合并一撤整段/幻影去重/选区恢复 focus 回读/新编辑清重做尾/105 压栈钳制 100/漏斗单消费 + canUndo/canRedo 菜单可用态源值；Cmd+Z 与三指的物理投递归 §7 人工、单轨接线由构建期 [47] 锁，见 impl_uitest_u4b.md） | U4b ✓ + E2 |
| EDT-60 | 斜杠建空图片块→塞图不重进呈现（replaceImage 后键控重载当场出图） | UI | **已覆盖**（场景 image_block_seated_load 已落，fix_image_card_load 批；构建期 [55] 锁机制面） | 本批 ✓ |
| EDT-61 | gallery 删首项/换图后图随项完整性（逐瓦 fid↔图对应、存量不串件） | UI | **已覆盖**（场景 gallery_items_follow 已落，同批） | 本批 ✓ |
| EDT-63 | gallery 有图态追加（1 项 → 经选图 sheet 消费同路追加 2 项 → 尾附序/新瓦出图/落盘回读/重进仍在 + 摘/加/落盘/重进四点全文档块清单逐值对账） | UI | **已落码待装机首跑**（场景 gallery_add_append，fix_native_gallery_batch 落码、fix_gallery_skeleton_spawn 扩块清单对账；追加入口呈现与点按投递不在场景证据面——入口接线由 verify [77] GA77 源码锁、点按归真机终判 §7）；2026-11-29 装机首跑 step4 全 none 定性注册面地标共键（fix_bridge_verify_followups，§4.14：image.item 按域分键、verify [87] BF87-1 锁），待 0.9.72 复跑 | 本批 ✓ |
| IMG-01 | 打开路径全集（图块/gallery 项/图片附件整幅/附件文件行分流/图文卡图区五置位点对定案清单） | UI | 已落码（U5 本批 image_page_open：gallery 项入口为运行腿主验——瓦面无注册动作、景内以与点按逐字同式的 imageTarget 赋值开页；图块入口同 imageTarget 链，其置位点对定案清单为构建期口径、不作运行级同路断言表述）；五置位点已对定案清单核毕（图文卡图区为用户裁定定案增强，audit_editor M-11）；SVG 死路单列 IMG-07。**2026-11-28 fix_image_tap_regression 改判**：0.9.65 真机实证图块点按不达——批 3（d272e80）换 AnimImageView 被动承载切断图块命中体（余四面或有 contentShape 或有 GeometryReader 满框故独存）；五置位点已收口路由单点 `presentImagePage`（置位点普查归 verify [70] TP70-1），图块命中形同批补齐（TP70-2）、不可开集负空间锁（TP70-3）；运行腿扩为两景——image_page_open（gallery 腿改经单点）+ 新增 image_page_open_cards（图块 fid 形/URL 形 + 图文卡图区三腿、夹具 .mediaOpen、经单点与点按同体）；命中投递恒不在场景证据面，由 [70] 源码锁 + 真机真实 tap 终判（§7 命中类口径） | U5（image_page_open / image_page_open_cards） |

## 原册 godfile-split.md：归档主题：godfile-split（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 6 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **上帝文件拆分总图（plan_godfile_split）**（2026-12-02，原 plan_godfile_split.md）：在位、不证定义，已改指定义所在 $TOKENS）。根因：断言；处置：迁出段：WeatherService（基线 20398–20903，506 行，含节注释头），
- **Color(hex:) 收编报告（refactor_colorhex_consolidate，拆分附带收编 B17）**（2026-12-02，原 refactor_colorhex_consolidate.md）：分支 refactor/godfile-split-b17（worktree ~/workspace/Moment-godfile-b17），基线 main 418daec。 范围：MomentApp.swift 段 45 开屏族内的 private extension Color { init(hex:) } 与 MomentTokens.swift 的 T.rgbOf / T.colorOf 三处 hex 解析同源收编（B7 列账项…
- **上帝文件拆分 B15 落地记录（refactor_home_split）**（2026-12-02，原 refactor_home_split.md）：分支 refactor/godfile-split-b15，基线 main 418daec（0.9.75 收口）。 对象：段 30–36 首页冻结区整段迁出至新文件 MomentHome.swift， 纯搬移、零行为变更。总图与批序见 docs/archive/godfile-split/plan_godfile_split.md 四之十七。
- **图标集单源批落地记录（refactor/icons-single-source）**（2026-12-02，原 refactor_icons_single_source.md）：用户 2026-11-29 裁定：样式变量与图标集各独立成文件、做全局统一 环境，消费面全量引单源、不散落字面量。样式变量单源已由拆分 B7 立（MomentTokens.swift）；图标批经 B7 附带普查裁定排 B14 之后 独立成批（plan_godfile_split 批序补记 ⑤），本批在拆分链收官 基线 90d029e（构建登记 54 文件、verify 至 [112] GS112）上落码。
- **B16 段 8 图像视图族拆分落地报告（refactor_imageviews_split）**（2026-12-02，原 refactor_imageviews_split.md）：分支 refactor/godfile-split-b16，基线 main 418daec（0.9.75 收口）。 对象：rust/apps/ios/app/MomentApp.swift 段 8 图像视图族整段迁出至 新文件 MomentImageViews.swift。纯搬移、零行为变更。本批只落码 + 自验，不合流、不推送、不出包（待合流状态见末节）。
- **拆分三批合流总账（0.9.77：B15 首页 / B16 图像视图 / B17 Color 收编）**（2026-12-02，原 refactor_split_merge_0977.md）：2026-11-29 合流。基线 = 0.9.76 收口尖 96e1b47（main 本地 ref 滞后，基线以提交哈希为准）。三批分支（refactor/godfile-split-b15/b16/b17，原基线 418daec）依次 rebase --onto 新基线、逐批 ff 合入集成分支 release/0.9.77，每批后随一笔合流对账笔。本合流无任何功能行为变更：两批纯搬移（段文本以新基线为准逐值恒等）+ 一批解析单源收编…

## 原册 repay.md：归档主题：repay（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 5 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **补丁债偿还批一·事件面（repay_patch_debt_1）**（2026-12-02，原 repay_patch_debt_1.md）：日期：2026-11-28。基线：HEAD eb78103（0.9.66 已出包）。工单：docs/reports/audit_patch_debt.md §九偿还序第 1 批（事件面批），只执行该批四项：A-5（入树等待三写）、A-1（落焦定时重开）、A-7（菜单预建经验常数）、A-4（桥等在席轮询）。逐项一笔、笔笔可独立回滚。
- **补丁债偿还批二·分类单点（repay_patch_debt_2）**（2026-12-02，原 repay_patch_debt_2.md）：日期：2026-11-28。基线：HEAD e65e396（批一已办结）。工单：docs/reports/audit_patch_debt.md §九偿还序第 2 批（分类单点批），只执行该批两项：A-3（块型名单三处不一致）、A-2（卡片呈现判别整链复制）。逐项一笔、笔笔可独立回滚。
- **补丁债偿还批三（断言棘轮化批）报告**（2026-12-02，原 repay_patch_debt_3.md）：工单：docs/reports/audit_patch_debt.md §九偿还序第 3 批 = C-6 + C-7 + C-8 + C-11 + C-13，外加本批立「弱断言存量上限」棘轮锁（[73] PD73-1）。 范围纪律：只动 verify/测试面与构建脚本接线一行（C-6 顺带修复，理由见 §二.1）；业务代码零改动。执行中实证坐实一处真实接线漂移（非业务缺陷），已随 C-6 修复并登记。
- **补丁债偿还批四（自救/桥/自检机制化批）报告**（2026-12-02，原 repay_patch_debt_4.md）：工单：docs/reports/audit_patch_debt.md §九偿还序第 4 批 = C-1 + C-3 + C-4。 范围纪律：只动 verify_ios.sh 断言面；业务代码零改动（本批未逼出真实接线缺陷，见 §六）。执行环境：主工作区 main（批三已办结 HEAD 4cf621f、工作区干净起步）；与快照/状态栏/Diag 三条 worktree 线零文件面冲突。 提交（七笔，临时索引 + 内容过滤 + 逐笔 bl…
- **补丁债偿还批五（Web 收口批）偿还报告**（2026-12-02，原 repay_patch_debt_5.md）：日期：2026-11-28。worktree Moment-repay5，分支 fix/repay-patch-debt-5，基线 main 9ab0f2b（release 0.9.68）。总账 = docs/reports/audit_patch_debt.md §九第 5 批。本批只落码、未部署生产（部署归主线）。；处置：总账根治式写「收口 core、web 改依赖 storage」。后半与总账同条自注的约束（web 包不依赖 st…

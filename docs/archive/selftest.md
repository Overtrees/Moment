# 归档主题：selftest（精简合并）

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

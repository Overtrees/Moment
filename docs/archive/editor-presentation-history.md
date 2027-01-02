# 归档史：编辑呈现史（dated，2026-11-21 – 2026-12-20 主题册合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2027-01-02
> 结论状态：历史证据

2027-01-02 按类型重构：原主题册 4 册（bg.md、gallery.md、hashtag.md、landing.md）逐字并入本册、原壳已删（git 历史可溯）；每册正文除一级题降为二级节题外逐字保留，文中状态/包号/指针为当时记录，现行口径认根规范与 CONTEXT.md。

## 原册 bg.md：归档主题：bg（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 17 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **评估：自定义背景弹窗加入「图像」可选项（2026-11-30）**（2026-12-02，原 eval_bg_image_option.md）：结论先行：可做，且地基大半现成——选图链、附件存储、解码降采样、定删回收普查都已就位；真正的改动集中在三处：核心存储模型要给背景图引用建类型化字段（不建会被序列化往返静默丢弃）、孤儿普查的引用形态要选对键名、图片背景下的正文可读性要新立一条面纱规矩。推荐走方案 A（单篇图片背景、cover 填充、固定面纱），一批落码 + 一批双端跟进；方案 B 的亮度自适应面纱后置为增强项。；处置：内容：上表「必须同批」全集；面纱强度固定双值（浅/深各…
- **背景图模糊 + 自适应面纱（feat_bg_blur_adaptive_veil）**（2026-12-02，原 feat_bg_blur_adaptive_veil.md）：分支 feat/bg-blur-adaptive-veil，基线 fix/bg-image-edges 尖 ae8bc5f3（BG166 出血修复之上）。不推送、不出包，随 0.9.85 组版。；处置：值输入呈递：MemoBackgroundView 不再自持 @ObservedObject——library/bgColor/bgFid 改为值输入，由挂载点在 EditorView body 遍内直读模型现值呈下。派生回归「宿主遍求值…
- **背景图片可选项 · 方案 A 落地报告**（2026-12-02，原 feat_bg_image_option.md）：日期：2026-11-30 分支：feat/bg-image-option（worktree ~/workspace/Moment-bg-image），基线 main 1944d80（0.9.82） 依据：评估报告 docs/archive/bg/eval_bg_image_option.md（方案 A）；用户 2026-11-30 14:03 拍板两点：① 底表内选图直达、豁免长按加图门禁；② 固定面纱路线、强度终值装机目检定。
- **换图不即时生效第四轮根治：willSet 时序断点与传播链收口（fix_bg_apply_instant）**（2026-12-02，原 fix_bg_apply_instant.md）：分支：fix/bg-apply-instant，worktree ~/workspace/Moment-bg-apply，基线 main 6d87de28（0.9.87）。不推送、不出包，随 0.9.88 车（与实况排查线同车）。 触发：0.9.87 装机后用户实报——背景高度/底部带区已确认解决，唯换图仍「返回首页再进编辑页才看到效果」（2026-11-30 18:56）。用户三度升级口径：按红线彻底根治、不要打补丁。
- **背景底部带区第五轮根治：背景子系统整面重构（fix_bg_bottom_band_5）**（2026-12-02，原 fix_bg_bottom_band_5.md）：分支：fix/bg-bottom-band-5，基线 main 62c444c7（0.9.86）。不推送、不出包，随下一组版。 触发：0.9.86 装机后用户实报两件同面问题——① 底部带区依旧（2026-11-30 17:33 截图，深色模式）；② 换图后又要退出重进才看到效果（BG169 在 0.9.85 修好、被 Form B 重构打回）。 用户口径三步升级（17:35–17:45）：背景图渲染帧要构造级强制铺满、不再依赖托管根内…
- **背景图底部白带残存定界 + 承载结构重构（fix_bg_bottom_edge）**（2026-12-02，原 fix_bg_bottom_edge.md）：基线：main 3a4efad6（0.9.85，build 112）；分支 fix/bg-bottom-edge、worktree Moment-bg-bottom。不推送、不出包，随下一组版。；处置：bgHost = UIHostingController<MemoBackgroundView>：置底先入、帧恒 = 容器 bounds（autoresizing + viewDidLayoutSubviews 确定性同步双保险）、禁命中…
- **背景填充第三态：极端短缺改模糊延展带（fix_bg_extreme_blur_band）**（2026-12-02，原 fix_bg_extreme_blur_band.md）：连带定因一处（判据未动、实现避让）：掩码渐变色原用 UIColor.white.withAlphaComponent，与 BG164-4/BG170-3 的「withAlphaComponent 在 IMGV 恰一（面纱合成点）」计数锁相撞——掩码色改 UIColor(white:alpha:) 形（语义同、字面避让），两判恢复绿、锁本体不迁就。；处置：连带定因一处（判据未动、实现避让）：掩码渐变色原用 UIColor.white.wi…
- **图背景备忘冷首入闪空根治（fix_bg_first_entry_flash）**（2026-12-02，原 fix_bg_first_entry_flash.md）：呈现入口普查：pushEditor 消费点 = 首页打开/新建（MomentHome）、桥导航通道（requestOpen）、关联打开回退路；replaceTopEditor = 关联笔记替换。两宿主入口即全部打开路径（手指/桥/关联），门设在宿主即全覆盖，无第四路。；处置：无图篇（纯色/默认）：直行，呈现时序逐值不变、无新增记行噪音。
- **编辑页背景图顶部/底部渲染异常 · 排查与根治**（2026-12-02，原 fix_bg_image_edges.md）：编辑页由 EditorHostingController: UIHostingController<EditorView> 承载（MomentEditorTransition.swift:79）。该 SwiftUI 树的布局被钳在安全区矩形内——项目内同型先例已在 0.9.67 装机定案并留注于根容器（MomentApp.swift 的 fix_statusbar_root_fullbleed：「不挂 ignoresSafeArea 时…
- **背景底表移除图片后按钮布局不刷新根治（fix_bg_sheet_remove_stale）**（2026-12-04，原 fix_bg_sheet_remove_stale_20261204.md）：结构沿革（何时成为此形）：底表派生原本与 body 遍内的背景合成挂载共读同两值；fix_bg_bottom_band_5（2026-11-30）把合成迁出 body 改宿主命令式同步后，底表分支成为全 SwiftUI 树里这两值的唯一读点、且独居闭包子面。同族前科：[169] fix_bg_image_not_applied（0.9.84）合成面自持订阅在 .background 宿主位失效、呈递改判两度终落命令式单点——「派生落在宿…
- **背景底表移除刷新彻底根治（fix_bg_sheet_remove_stale_r2）**（2026-12-04，原 fix_bg_sheet_remove_stale_r2_20261204.md）：第一次点按后 bgImageFileId 已为 nil；第二次点按调用同一单点 setBgImage(nil) —— 同值再赋值：@Published 在 willSet 照常发射一次发布，模型状态零净变化、不产生任何新内容。若断点在渲染/显示段（body 已按新值重演算、树已翻支、只是画面陈旧），同值重发布产出的视图树与前一拍逐值全等、无新内容可供呈现，第二次点按在原理上不可能治愈。真机事实是第二次点按即愈 ⇒ 第一次发布的失效没有被…
- **自定义背景图笔记过渡闪白根治（fix_bg_transition_flash）**（2026-12-02，原 fix_bg_transition_flash.md）：背景全链形态（现行）：备忘背景图只活在编辑页——EditorHostingController（纯 UIKit 容器）内 MemoBackgroundLayerView 直挂专层（帧 = 承载 bounds、恒居最下），值经宿主 syncBackground 命令式单点同步（初值 viewDidLoad / 变更合并跳），合成三级 = 底色（T.memoBgUI，无色回根背景 #DAE3F0）< 模糊派生图（MediaDecode.bg…
- **全应用浅色默认背景色改判 #DAE3F0（fix_light_bg_dae3f0）**（2026-12-02，原 fix_light_bg_dae3f0.md）：用户 2026-11-28 15:19 裁定：所有页面在浅色外观下的默认背景色统一改为
- **Web 编辑页背景根单源根治（fix_web_bg_root_single_20261205）**（2026-12-05，原 fix_web_bg_root_single_20261205.md）：用户实报：Web 编辑页滚到底后继续上拉（底部过滚 / rubber-band）时，正文背景下缘出现一条随内容上移、与正文同色、松手消失的带；顶部过滚、首页、设置子页均无，唯编辑页有。 SCROLLTRACE 埋点已部署（戳 e821261e32）后用户真机 Diag 实证（2026-12-05 15:54 导出）：编辑页底部过滚 32 个 ov=1 采样中 det/doc/ih/vvh 全恒定（735/735/695/695）、仅 s…
- **开屏相位根页面色单持有 + 渐变端点色码 + 衔接色退役（fix_web_bg_single_holder_splash，2026-12-02）**（2026-12-02，原 fix_web_bg_single_holder.md）：这组渐变色码就是开屏相位的根页面色——与其它页面根页面色（纯色）同一种东西、同由 html/body 一处持有。开屏期根页面色的取值 = 这组色码表达的渐变；apply_root_bg 体系里开屏相位写根页面色时写的就是它，不另设「开屏背景」概念；退出同拍由首页根页面色（#DAE3F0 或备忘自定义色）接替，同一只手同一处。本线范围只限开屏相位：首页/编辑页/卡片/玻璃等其它页面与组件颜色一概未碰（探针回归为证，§5）。
- **Web 编辑页滚动背景分割根治（.detail 整页高去 dvh、收敛 100vh）**（2026-12-04，原 fix_web_editor_scroll_bg_seam_20261204.md）：病灶：.detail { min-height: 100dvh }。 iOS Safari 的 dvh = 动态视口高，随动态工具栏在滚动手势中的伸缩而变；.detail 是编辑页整页包裹，其高度被 dvh 奴役 → #editor-root（背景层）高度与文档高度在手势中途同拍变化 → 合成器必须在手势中重绘整页背景层，重绘边界呈横向接缝，出现在视口下部新暴露带——正是固定横幅所在的视觉锚点区（用户截图所圈）。诸页无任何元素在滚动路径…
- **Web 浅色默认背景改判 #DAE3F0（与原生同批）**（2026-12-02，原 fix_web_light_bg_dae3f0.md）：用户 2026-11-28 裁定：全页面浅色下默认背景色统一改 #DAE3F0 （RGB 218, 227, 240），Web 端与原生同批口径同步；同日 15:22 范围变更：Web 的启动页也改（index.html 内联启动/开机呈现面 一并到 #DAE3F0），救援面板本体维持不动。本批已落码、已部署 生产并对账。；处置：styles/tokens.css：--primary-bg 浅色 #f2f2f7 → #DAE3F0

## 原册 gallery.md：归档主题：gallery（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 5 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **原生画廊有图态添加路径同型排查（2026-11-28）**（2026-12-02，原 audit_native_gallery_add.md）：添加 machinery 本身完好、且是追加语义：EditorModel.applyGalleryAdd（MomentApp.swift:7060）向 attrs.items 逐项 append → scheduleSave 落盘；其唯一调用点是 CardEditSheets 的 MultiPhotoPicker 完成回调（:11329，多选、逐张 putAttachment 后调 add）。；处置：模型层零改动即可闭合：Gallery…
- **画廊加图后下方冒出空骨架卡——排查与根治（fix_gallery_skeleton_spawn）**（2026-12-02，原 fix_gallery_skeleton_spawn.md）：文档层既无产出路，用户所见「新空骨架卡」的唯一在码候选 = 0.9.68 原生画廊批新增的有图态添加瓦（addTile）的呈现形态；处置：退役删除：addTile（格网内 366 瓦）、displayCount（含添加瓦的角位计数派生），grep 零残留（仅沿革注释提及旧名）。
- **原生画廊批（fix_native_gallery_batch）**（2026-12-02，原 fix_native_gallery_batch.md）：2026-11-28。分支 fix/native-gallery-batch，基线 ac79ed7（0.9.67）。 工单四项：审计报告落盘、有图态添加缺口、卡内几何改判（用户裁定）、 图文卡图区接缝角（仅原生）。验证口径：本机落码 + verify_ios.sh 全量 自检；全量冒烟（tree 构建 + 桥景实跑）归 0.9.68 组版，本批未跑。
- **Web 画廊添加失效根治 + 同型普查 + 媒体几何统一**（2026-12-02，原 fix_web_gallery_add.md）：日期：2026-11-28 分支：fix/web-gallery-add（worktree ~/workspace/Moment-webgallery，基点 main ffcf5ee） 范围：Rust Web（Dioxus）编辑器。本批只落码不部署（部署与启动慢线由主线统一排序，避免戳互相覆盖）；生产戳未动（仍为 5ff8c91ac5）。 证据分级：proven = 真实触摸路径 + op 流/change 计数/Diag 实测；inf…
- **Web 画廊追加入口改操作条（fix_web_gallery_add_bar）**（2026-12-02，原 fix_web_gallery_add_bar.md）：proven：瓦退役零残留（grep + §23 锁 + 负对照）、操作条呈现门/形态/路由（源码锁 + tree 真 tap 全程）、块清单恒等与尾附序（IDB 落盘回读实测）、空态入口与消费链未动（同链同 op + §23 复位锁全绿）。 口径注记：回归为 tree Chromium 口径，真机 WebKit 终判归下批部署后主线复测面（与既往 Web 批同规）。 部署待主线合并：本分支与补丁债批五同为 Web 待合并面，合并时注意…

## 原册 hashtag.md：归档主题：hashtag（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 8 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **正文行内 hashtag 胶囊根治（HT236）**（2026-12-04，原 fix_editor_hashtag_pill_20261204.md）：通读原生编辑器行内渲染全链与 Web 对照后，缺口在两层、且双端均无 正文胶囊先例（本项为用户钉死的新增产品口径，行为基准 = 卡面 .glass-tag 令牌族 + Web Enter 臂成形时机）
- **编辑面回车成形跟进线（fix_hashtag_enter_form_20261205）**（2026-12-05，原 fix_hashtag_enter_form_20261205.md）：起因：0.9.117 装机桥验 hashtag_pill_roundtrip 步 3「enter forms pill」红——键入 #标题 后回车，胶囊未成形、EDIT hashtag form 记行缺席。前线（fix_hashtag_fullchain_20261204）「非 IME 回车同拍成形」为代码读结论，本线以 117 在装活证（桥复跑 + Diag 原始时序）重新定因，结论：双断点——…；处置：重载门触发析取并入 versi…
- **hashtag 卡面映射全链根治线（fix_hashtag_fullchain_20261204）**（2026-12-04，原 fix_hashtag_fullchain_20261204.md）：环 1 续 · IME 组字提交路径定因（代码层 proven，取代前线 inferred）；处置：派生取材修复（环 3 根）：MemoItem 新增 paraPlainTexts（MomentHomeDerive.swift）——全部段落块各自的行内文本子节点 text 顺序拼接（link 子节点不下钻，与首子口径的无下钻规则同向）；tags 扫描基面由 paraFirstTexts 换为 paraPlainTexts，扫描本体/去重…
- **列表面 hashtag 根治线（fix_hashtag_list_surface_20261204）**（2026-12-04，原 fix_hashtag_list_surface_20261204.md）：任务书三选一（从未实现 / 派生层丢弃 / 渲染层未接）逐项证伪：派生（§一）在位且与 Web 同口径、渲染两呈现点在位且被全部卡形消费（行卡/方卡/图文卡逐路读毕）、派生输入（落盘账本）重建与加载同路。先行三线（restore / pill / no-hash）均以读码断言链通、端到端装机判读三度登记「未竟面」——该链自 0.6.0 首页重做（553df429 起有 #标签芯片）以来从未在真机被判读过。
- **胶囊去 #（原生面）：渲染态只显标签文字**（2026-12-05，原 fix_pill_no_hash_20261205.md）：线：fix/pill-no-hash-20261205，基点 fix/run-present-residuals-20261205 @ 255757cf（122 = 121 + 双态 + 残件根治 + 本线）。 裁定来源：用户 2026-12-05 18:28——胶囊只显文字、去掉 #，双端同步改。本报告只记原生面；Web 面由并行线落码、其报告互引本报告 §二验收形。；处置：新增 HT236-8（verify_ios.d/11-g20…
- **游程呈现层合并根治线报告（fix_run_decor_todo_hashtag_20261205）**（2026-12-05，原 fix_run_decor_todo_hashtag_20261205.md）：4. 胶囊不画：用户 proven 不画；绘制链（工厂 → 片段 → drawPills → enumerateTextSegments）全程无 Diag 决策记行（proven 覆盖缺口）。首要嫌疑 inferred：TextKit 2 承载下片段工厂未被实际调用（118 单块面与 119 游程同装法、两代胶囊均未装机验过；quote/callout 面饰等同工厂面用户亦未验）。drawPill…
- **卡面胶囊去 # 前缀（impl_card_tag_no_hash，2026-12-04）**（2026-12-04，原 impl_card_tag_no_hash_20261204.md）：证据状态：落码与定向验证已实证（proven，本报告各节标注口径）；全量验证与真机/线上目检归合流批（未竟面如实登记于末节）。
- **斜杠标签（hashtag）恢复 — restore_hashtag_20261204**（2026-12-04，原 restore_hashtag_20261204.md）：标签以纯文本 #值 存在于正文，索引内容即正文纯文本（含 # 原文），无独立标签字段——值映射由文本索引天然成立

## 原册 landing.md：归档主题：landing（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 2 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **Mynote 总落码清单（六线审计汇总）**（2026-12-02，原 landing_plan.md）：日期：2026-11-22 材料：audit_editor_full.md（+audit_parts/part_A–E.md）、audit_title_input.md、audit_markdown_slash.md、audit_wide_editor.md、audit_wide_list.md、proposals_optimization.md。 编号约定：无前缀 = 编辑页审计（A/B/C/D/E 片）；MD- = audit_ma…
- **Mynote 优化方案提案（UIUX + 开发者）**（2026-12-02，原 proposals_optimization.md）：性质：提案文档，只评估不落码。每条提案落到本仓真实证据（文件/行号/实测数），成本量级为粗估（小 ≈ 1 天内，中 ≈ 数天，大 ≈ 周级）。 范围：Rust Web 现行形态（列表/编辑/设置/备份四页、玻璃胶囊语言、动效令牌体系）。原生线不在本提案内。 不再重复的已完成/已立项项（查证后跳过）：Wiki 双链与反链缓存版（editor.rs backlinks_cached、wiki.rs 已删无缓存全量版）、Service Wor…

# 归档史：审计史（dated，2026-11-21 – 2026-12-20 主题册合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2027-01-02
> 结论状态：历史证据

2027-01-02 按类型重构：原主题册 5 册（audit-batches.md、audit-full-parts.md、diagnose.md、audit-history.md、retrospect.md）逐字并入本册、原壳已删（git 历史可溯）；每册正文除一级题降为二级节题外逐字保留，文中状态/包号/指针为当时记录，现行口径认根规范与 CONTEXT.md。

## 原册 audit-batches.md：归档主题：audit-batches（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 11 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **批 4（B-4）撤销粒度确诊报告**（2026-12-02，原 diagnose_batch4_undo.md）：审计口径成立（proven）：普通打字不落模型，doc 信号在纯打字会话内冻结；历史栈的合并机制（600ms/100 步）本身已对齐原版，但没有输入流喂它——合并时钟只被 mdText 与 pasteSync 两类消息驱动，普通段落打字的文本根本不产生消息。 一次 Ctrl+Z 回退数分钟的成因链完整闭合（见 §1.5）：撤销时 step_undo 先把当前全文同步压栈、再后退一格，落点是上一个结构性快照或打开基线，两点之间全部打字即一…
- **全面审计批 3：媒体解码与呈现 — 落地报告**（2026-12-02，原 fix_audit_batch3_media.md）：解码侧无问题：decodeImage（旧）对多帧源经 ImageIO 逐帧 + GIF delay 组 animatedImage。病在呈现面：块内全部呈现面都走 SwiftUI Image(uiImage:)，该承载只呈 UIImage 的首帧、从不驱动逐帧——管线组好的动图到呈现面被弃。逐面盘点（现行码）
- **全面审计批 4（编辑器遗留）落地报告**（2026-12-02，原 fix_audit_batch4_editor.md）：批 4 无一项真依赖未落地的 E5/E6 能力。 E5/E6 只是 audit_editor_deep.md:92-93 的排期簇名（E5=拖拽/双栏、E6=浮层/表单），其修复处方在当年审计里已全量写明、本批逐项按处方落码。逐项映射；处置：462c588 扫入媒体线 [64] 组：F-13 提交时 verify 尾部我的 EB63-4 与媒体线刚追加的 [64] 组（审计批 3）相邻，git 合并 hunk 后被内容过滤整段带入。内容…
- **全面审计批 6 落地报告：首页细项 + 账本/断言回写**（2026-12-02，原 fix_audit_batch6_home.md）：日期：2026-11-28。范围：总册 audit_full_2026-11-27.md 批 6 定版项。 纪律：只碰首页相关段与 verify 对应组、自开新组尾号；状态栏段/媒体 解码段为并行线禁区，未碰。不推送、不出包、未上 tree。
- **修复批 J2 落码对账（浮层 31 + MD 9 = 40 项）**（2026-12-02，原 impl_batch_j2.md）：阶段：落码完成（未提交、未 bump；落版号由主线统一排）。 依据：plan_batch_j2_specs.md（40 项账）；逐项回源现行 Web 源码复核（styles/editor.css、styles/panels.css、styles/base.css、styles/tokens.css、src/editor/render.rs、src/editor/layers.rs、rust/crates/core/src/md.rs），…
- **修复批 K · 音乐卡与图片线 F1–F11 落码报告**（2026-12-02，原 impl_batch_k.md）：2026-11-27。范围 = audit2_image_misc.md 的 F 组 11 项（F1–F11；F12/F13 反链两项不在本批）。方法：每项先回 Web 规格源（blocks.rs / errbadge.rs / weather.rs / editor.css / base.css）核真值，再回原生当前源码（HEAD 1f93642，0.9.52 已出包）核现状——审计基于旧 HEAD（17d3c79），其中两项已被后续…
- **全面排查批 C（首页形态）· 落码执行清单**（2026-12-02，原 plan_batch_c_home.md）：2026-11-26 只读核证产出（对 docs/reports/audit_detail_home.md 86 条逐项复核现行 0.9.35 代码后排批）。本文件只做计划，不含落码。
- **落码执行清单 · 批 D：浮层数值（线 2 报告 80 条核证）**（2026-12-02，原 plan_batch_d_layers.md）：核证时间：2026-11-26（原生 0.9.35 基线）。方法：docs/reports/audit_detail_editor_layers.md 逐条回读 Web 真值出处，并在现行 rust/apps/ios/app/MomentApp.swift 按符号名重新定位核对（报告行号已漂移，下文行号为 0.9.35 现行值）。口径：行为等价为底线、系统控件等价更优标「改判保留」；Web 字重 650 无 SF 字阶、原生 semib…
- **批 F（诊断覆盖）落码执行清单 —— 对 audit_detail_diag_ops.md 的逐条核证（2026-11-26，现行 0.9.35）**（2026-12-02，原 plan_batch_f_diag.md）：方法：逐条回读 rust/apps/ios/app/MomentApp.swift 现行代码与 Web 出处（diag.rs / ops.rs / list.rs / settings.rs / wiki.rs / cards_fx.rs），只记代码证据。行号为核证时点行号，落码时以符号名为准。；处置：Web 出处：救援面板 repairBoot（只注销 SW + 清 Cache Storage、绝不动数据）+ 存储后端开关，?resc…
- **修复批 J2（0.9.45）只读规格清单**（2026-12-02，原 plan_batch_j2_specs.md）：阶段：只读准备；未改 MomentApp.swift、build-app2.sh、verify_ios.sh 或任何实现代码。 依据：docs/reports/audit2_editor.md §3.3、§3.4、§1.3；逐项回源现行 Web 源码，不以报告转述代替源码。 原生行号：本文件读取时的工作树（含 0.9.44 未提交改动）行号；落码前应以符号名复核，行号可能随 J1 收尾再漂移。
- **批 6 余项范围核定（只读核定，未落码）**（2026-12-02，原 scope_batch6_rest.md）：基线：HEAD 7153f56（含 c3a1616 批 6 E-1/E-3、7544832 批 5、cfa8265 CI 修复）。核定对象为 landing_plan.md 批 6 表内余项 E-4、E-5、E-6、E-7、E-9、E-13、E-15、E-16、E-17 及附带 E-8、E-12。审计口径出处：audit_parts/part_E.md 各条 + audit_editor_full.md 对应行；现行实证为本轮读码（文件…

## 原册 audit-full-parts.md：归档主题：audit-full-parts（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 12 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **Moment 原生 App 全面审计总册（2026-11-27，只读审计）**（2026-12-02，原 audit_full_2026-11-27.md）：组版顺序建议：0.9.62 = 批 1 + 批 2（+ 批 7 顺带）；0.9.63 = 批 3（取证已回时）+ 批 6；批 4、批 5 按既有 E5/E6、I4/I5 排期推进，不被本审计改序。；处置：组版顺序建议：0.9.62 = 批 1 + 批 2（+ 批 7 顺带）；0.9.63 = 批 3（取证已回时）+ 批 6；批 4、批 5 按既有 E5/E6、I4/I5 排期推进，不被本审计改序。
- **全面排查总报告 — audit_full_20261129**（2026-11-29，原 audit_full_20261129.md）：D-5（本线自纠撤销）：D 域初判「MdImageView 占位面 fillSubtle 为漏收、应改 contentBg」——落码后 SK89 锁证伪：SK89 普查口径明文将 MdImageView（MD 行内嵌图、非卡类块）的 fillSubtle 登记为「判外面不入锁的全文件唯一保留点」，fix_card_skeleton_face_color 报告的收口面只含卡类块。已回退该改动、AU130 相应项撤销；D-5 定性为登记保留…
- **全面审计 A 片：首页与列表（只读审计，2026-11-27）**（2026-12-02，原 audit_full_a_home.md）：
- **全面审计 B 片：编辑页（原生 iOS）**（2026-12-02，原 audit_full_b_editor.md）：原生无 mergeBlockForward 路径（见 2.1）；硬件键盘 Delete 在块末的行为（原生 UITextView 默认 = 块内删字、块末无动作）与 Web 对应口径未回源比对。取证法：回源 Web ops/keydown 的 deleteForward 支 + 真机硬件键盘实测两端同场景。
- **全面审计 · C 片：设置族与系统页（只读审计）**（2026-12-02，原 audit_full_c_settings.md）：
- **全面审计分报告 D 片：媒体与图片页（只读审计）**（2026-12-02，原 audit_full_d_media.md）：时点：2026-11-27；仓库 HEAD b682d02（与任务基线一致）。 范围：图片页全口径、gallery（删/排序/首项封面联动）、视频（插入/播放器宿主）、SVG 解码（MomentSvgRaster.swift）、附件行分流、可开范围边界、图片名来源链。代码面：rust/apps/ios/app/MomentApp.swift、MomentSvgRaster.swift、MomentEditorTransition.swi…
- **全面审计 E 片：平台与模块层（只读审计）**（2026-12-02，原 audit_full_e_platform.md）：仓库：~/workspace/Moment，HEAD b682d02（b682d02614a8f26dadc61b42566f18f91928a958）。 范围：① 桥 MCP 工具面 ② 救援与自救 ③ Diag 覆盖全图 ④ 存储与数据完整性 ⑤ 冷启与滚动性能面 ⑥ i18n 五语全量 ⑦ Dynamic Type 真跟随全量 ⑧ 深色模式全量。代码面 = rust/apps/ios/app/ 全部文件（状态栏采样面 Moment…
- **分片 A 审计：编辑页骨架与样式体系**（2026-12-02，原 part_A.md）：
- **分片 B 审计：正文编辑行为（输入 / 选区与光标 / 键盘 / 粘贴 / 占位符 / 自动聚焦 / 撤销 / 滚动 / 点按与长按）**（2026-12-02，原 part_B.md）：
- **分片 C 审计：块渲染与 Markdown**（2026-12-02，原 part_C.md）：覆盖声明：本分片完整通读原版 src/editor/editor.render.js（508 行）、src/editor/md-blocks.js（155 行）、src/editor/editor.md.js（412 行）、src/app/markdown-bridge.js（25 行）、src/utils/preview.js（72 行）全文；Rust 侧完整通读 rust/apps/web/src/blocks.rs（3622 行）…
- **分片 D 审计：卡片与斜杠面板与命令**（2026-12-02，原 part_D.md）：结论：有差异
- **分片 E 审计：菜单、对话框、toast、导出与编辑页入口**（2026-12-02，原 part_E.md）：结论：有差异

## 原册 diagnose.md：归档主题：diagnose（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 9 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **确诊：更多菜单「添加附件」点按误入图片页（2026-11-24）**（2026-12-02，原 diagnose_addatt_imgpage.md）：「添加附件」是编辑器菜单里一个 <label for="file-attach">（editor.rs:3510），靠 label 原生唤起链调起隐藏 file input。三段链相遇成病
- **附件打开失效确诊（2026-11-24）**（2026-12-02，原 diagnose_attachment_open.md）：1. 分享机制从未移植（主因）：Rust 版自首版纳入（091478a）起附件打开即 window.open 套路，非某次重构弄丢 handler；批 5/6 卡片线只动过删卡/菜单路径（0b0c1d9、12dfe0c），未碰打开链。 2. 激活过期：window.open 在两次 await 之后发起，transient activation 已失效，iPhone Safari 静默拦截且返回 null 被丢弃——真机「点击无效」的机…
- **确诊：附件行点按后，菜单「更换背景色」底表（BgSheet）挂载丢失**（2026-12-02，原 diagnose_bgsheet_after_att.md）：菜单「滚动即关」逻辑不区分滚动来源，而应用自身有一条会产生真实窗口 滚动的编排路径——桥 S8 失焦回顶；处置：bridge.rs（S8 focusout 回顶处）：window.scrollTo(0, 0) 前打标
- **确诊报告（第二轮）：普通 Safari 列表在、滚动活、点击全死、无痕正常**（2026-12-02，原 diagnose_click_dead_round2.md）：日期：2026-11-24 晚。对象：生产构建 eb09ed0e08（第七轮）。第一轮结论见链尾回报（四路复现皆绿）。；处置：状态快照（每次加载自动）：内联脚本采集并写入 localStorage 新键 mynote_rescue_log_v1（环形 20 条）：SW 注册表（scriptURL/状态）、Cache Storage 键名清单、indexedDB.databases() 清单、localStorage 键名 + 字节数清单…
- **确诊：首页图文卡封面空白（图片卡抓不到图）**（2026-12-02，原 diagnose_list_cover.md）：列表卡有两套互不一致的判定；处置：cover_source(memo, manifest)：按 doc 块序深度优先遍历，
- **诊断：音乐卡截图双栏右栏首块侵入标题胶囊带（2026-12-02）**（2026-12-02，原 diagnose_music_twocol_align_20261202.md）：不是布局 bug，是截图时页面处于已滚动状态。 原图拍摄时编辑器为流式双栏、整页已向下滚动约 120px：右栏首段随整页上移、滑入固定标题坞（胶囊）带下；左栏首块是标题、自带 1.25em 上边距，视觉上落后右栏约 29px，于是形成「右栏跑到胶囊底下、且与左栏不对齐」的观感。静止未滚动时两栏栏箱顶边、首块盒顶逐值同高，右栏首块不侵入胶囊带。；处置：代码：不修（无 bug；根因不在布局层，禁止在消费方打补丁）。
- **persist 前变异漏入内存派生——自动保存语义下核实账**（2026-12-02，原 diagnose_persist_premutation_leak_20261202.md）：1. 原定性修正：在自动保存语义下，「未存成时内存呈现与 DB 不一致」对用户界面主面（首页卡片/标题/搜索）不成立——退出同步冲刷 + updatedAt 键缓存 + 中间态三守卫（组字/只读入口/标题值拷贝）构成三重屏蔽；拖拽与进程中断两场景明确不存在。 2. 真实残余两项（均无数据损坏、均自收敛）： 写失败分歧（S1/S2）：写失败后变异驻留内存派生，至下次成功 persist 或重载才收敛；有 ErrBadge/notice 用…
- **确诊：设置页返回后列表顶栏实心栏遮挡（页面过渡机制不一致）**（2026-12-02，原 diagnose_settings_topbar.md）：编辑页过渡（昨晚根治集，参照机制）vs 组件页过渡（设置/备份/语言/诊断/图片页，现行 Nav::go + 栈式快照）；处置：笔 1（Nav 骨架）：arm_unload 非编辑路改为提交语义——到时任务内清 leaving、翻 page 到目标、打 TRANS {name} -> committed gen={g} + POST + CENSUS + LATE×3（与编辑路同口径，diag 补齐）；新增 begin_page_lea…
- **页面过渡一致性全面审计（2026-11-24 14:17 用户问询）**（2026-12-02，原 diagnose_transition_consistency.md）：问题：从图片页（灯箱页）到编辑页、以及其他各页面之间的过渡动画有没有统一。 方法：全量读码清点（main.rs Nav 状态机 + 各页组件渲染 + styles 动画规则）， 量测口径为 box Chromium（probe_page_transitions ①–⑨）；真机专属现象 （iOS 滚动钳制等）不在本审计结论面内。；处置：现象：Settings/Backup/Image 三页的进/出场动画只挂内容层

## 原册 audit-history.md：归档主题：docs-governance（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 17 份归档报告合并（线 BD，2026-12-20）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **文档覆盖排查报告（2026-12-02）**（2026-12-02，原 audit_docs_coverage_20261202.md）：已试源清单（四项共用）：仓库全分支 git log、全部 worktree 与 .scratch 归档 grep（仓库内对三戳均零命中或仅附注命中）、TESTING.md 链尾登记、verify_live 报告、每日工作日记层（memory/2026-11-26、11-29、12-01、12-02）逐条对读、your_files ipa 留存实算、Cloudflare 连接器（cf.py 仅覆盖 Workers、Pages deploy…
- **文档双维度优化审计（2026-12-02）**（2026-12-02，原 audit_docs_optimization_20261202.md）：WORKFLOW 的可复用链路（部署链、出包链）链尾步骤只到 verify_live / 取包，未包含「回写 CONTEXT 生产戳与状态节、CHANGELOG 补条目、README 状态框」一步；文档更新全靠人肉记得。D1/D3 都是这一缺口的已发生后果。verify_docs 现有四项（链接/引用/孤儿/命名）全是结构层，验不了：戳过期、数字漂移（38 节）、跨文档口径冲突（Simular）、分支独有文档未合流（D2）。语义层缺至少…
- **开发规范文档盘点与 Rust 版合规对比报告**（2026-12-02，原 audit_specs_report.md）：审计性质：只读审计，未改任何代码。方法：通读仓库内全部规范/文档类文件，逐条摘录规范要点，再逐条对照 Rust 版（rust/）现状取证判定。
- **文档体系盘点与精简重构方案（2026-12-16）**（2026-12-16，原 docs-restructure-plan-20261216.md）：盘点基线 main 969024a1：全仓 Markdown 974 份、100,699 行（行数按拆行计数；wc 口径 100,400，差为末行无换行文件）。分层账；处置：现行层 13 份文件修复见第二节逐份处置（CONTEXT.md、CHANGELOG.md、docs/WORKFLOW.md、PLATFORM.md、DEVELOPMENT.md、DESIGN.md、ARCHITECTURE.md、TESTING.md、docs/DO…
- **评估：文档总索引（DOCS.md）与正文软链接是否重复（2026-12-02）**（2026-12-02，原 eval_docs_index_duplication_20261202.md）：「索引与正文是否重复」分两层作答：名录层（§三 447 行手写名录）的重复与漂移已由 B1 生成化根治（生成 + D3 门禁在位、复跑全绿），此层问题关闭；导航层（§一/§二软链接与正文入链同指）的重叠保留且属设计——索引承担冷启动发现、正文承担文内互链，各司其职，原文 94% 同指率不构成应删面。持续兜底项只有一类：正文零入链条目由 §一/§二登记保底（今值 1 条链接型 + 模块内 8 份纯文本提及），其可达形态维持现状、不另立处置…
- **CI 文档索引生成序定因与根治（fix_ci_docs_index_order_20261202）**（2026-12-02，原 fix_ci_docs_index_order_20261202.md）：生成器 scripts/gen_docs_index.py 的 collect() 对 archive 只以 basename 为排序键：sorted(rglob("*.md"), key=lambda p: p.name)。 docs/archive 六个链目录各有一份 INDEX.md，basename 全同。同名项之间无定序键，Python 稳定排序保留 rglob 的输入序 = 文件系统目录遍历序（os.scandir 序，随文…
- **索引 B1 改造落地：DOCS §三脚本生成化与 D3 改判生成一致性（fix_docs_index_generated_20261202）**（2026-12-02，原 fix_docs_index_generated_20261202.md）：日期：2026-12-02。用户裁定按评估报告 eval_docs_index_duplication_20261202.md 的 B1 方案改：DOCS.md §三证据层名录改脚本生成、verify 门禁改判生成一致性。本线落地如下。
- **根目录文档命名统一（D8 落地，2026-12-02）**（2026-12-02，原 fix_docs_naming_unify_20261202.md）：
- **红线/口径「AI 交接可读性」审计与补齐（2026-12-02）**（2026-12-02，原 fix_docs_redlines_handover_20261202.md）：用户提问：此前立的全部红线口径，是否有按「不同 AI、不同交接人 看得懂且能严格遵循」的展示方式纳入对应文档。本报告三步： 盘点列册 → 冷启动实测 → 按实测缺口补齐。结论先行：多数硬 规矩仓内可确切执行，但有四处展示方式不合格（机位自相矛盾、 平台判据文档未入仓、断言红线无总述条文、开发规范六条全文 在仓外），已同批补齐三处半，余半随 PLATFORM.md 入仓消解。
- **全仓文档结构梳理：规范立版 + 分批套改（fix_docs_structure_20261202）**（2026-12-02，原 fix_docs_structure_20261202.md）：对题本次答全。余下半对为⑪：进度/根因汇报在仓内无单独
- **文档审计 U3/U5 落地：用户向三小页 + 英文 README（2026-12-02）**（2026-12-02，原 fix_docs_user_pages_en_20261202.md）：
- **README 文档索引节瘦身 — 成段罗列改紧凑指针块**（2026-12-02，原 fix_readme_index_slim_20261202.md）：日期：2026-12-02。用户指出 README 末尾「文档索引」节成段罗列、占幅不小；本线把中英文两份 README 的索引节改为紧凑指针块：总索引归 DOCS.md 一处，README 只留定位句与开发者高频直达。
- **README 整体调优（2026-12-02）**（2026-12-02，原 fix_readme_overhaul_20261202.md）：
- **README 截图收尾（U1）— 五面逐份完整性判定、三面换新、两面待补拍**（2026-12-02，原 fix_readme_screenshots_20261202.md）：日期：2026-12-02。承接 fix_readme_overhaul_20261202.md 第五节截图账：云端浏览器在生产站重拍的五面以页面 PDF 交付（browser-page-*.pdf，Letter 纸面打印输出、无内嵌位图），本线负责渲染、逐张目检、达标者转制入库、两份 README 预览节收尾。；处置：方式：全页长截图（full-page capture）取代打印 PDF——云端浏览器以整页高度一次成图，或将视口高度调…
- **教训与可复用经验沉淀（2026-12-16）**（2026-12-16，原 lessons-20261216.md）：日期：2026-12-15 → 12-16 事件：公式后光标无反应，真机日志显示 sel 递增但 focus=nil，读日志定因焦点账丢失后落码；键盘机制解释曾被系统应用自然基准反例推翻后撤回。 提交：0b4f98d6、f311427c 后果：凭机制推理先行解释会盖过真机证据，定因走弯路。 根治：真机症状先按真路径复现+读 Diag 决策链定因，proven 才落码；未复现写未闭并记录路径差异；解释与自然基准（系统应用同面行为）对照后再…
- **立项报告：文档体系 Web / iOS 平台区分治理（plan_docs_platform_split_20261202）**（2026-12-02，原 plan_docs_platform_split_20261202.md）：立项：用户 2026-12-02 指示——所有文档必须做好 Web / iOS 两端 区分：哪些议题可以用同一种方式操作治理、哪些必须按各自特征 分别解决，都要成文可查。本线只交付两件：平台区分总则成文 （新文档 PLATFORM.md）+ 既有文档缺标盘点（本报告）；对既有 文档只盘点不改，逐份补标由后续线执行。；处置：ARCHITECTURE：§首补「本文边界【Web】」行（覆盖 Web 实现、
- **Moment 开发红线盘点与更新建议（2026-12-16）**（2026-12-16，原 redlines-audit-20261216.md）：44 条核对完毕：保留 30、口径更新 13、可退役 1。A 类 16 条可随文档分支生效（C 线阶段二合并入 DEVELOPMENT.md 总册/正文与 WORKFLOW.md 对应节），B 类 5 条待用户裁定。仓库侧最大双口径面是诊断分级未入仓（A1），12-16 新机制五项（A2–A5、A11）仓库零落点须入册；事件式表述精炼 12 处（§五）随 A 类一并替换。全部建议新口径均为净化规则句，事件只在实证字段与经验沉淀指针中出现…

## DOCS 处置账（2026-12-23 自 DOCS.md 迁入）

- **2026-12-02**：现行层瘦身（原版两文档降级证据层）；六链打包入 archive；《教训沉淀》并入 `docs/LESSONS.md` 六章；本页新建。
- **2026-12-06**：沉淀补齐与 README 修正；零引用过程件删 8 份；八链打包（74 份）；主干合并批（main 为双端真源）；开屏链打包。
- **2026-12-16**：12 链打包 154 份、删 3 份、合并 1 组；现行层修复 13 份；lessons 46 条并入六章 51–96，红线 R53–R57 入册。
- **2026-12-20**：六条红线入 `CONTEXT.md` 单一真源、其余纪律按作用分发（线 BB/BC）；reports 684 份按版本合并为 7 份、archive 约 318 份合并为 26 份（线 BD）；散文档 11 份并入真源（线 BF）；13 份现行规范去重、`PUSH.md` 删除（线 BE）；spike 代码退役（线 BH）；现行文档头部精简（线 BI）。
- **2026-12-22**：门面分端——`README.md`/`README.en.md` 统一 iOS 主述，Web 专属面分离至 `docs/WEB.md` 入册；其余混合文档逐份评估后保持双端真源（CONTEXT/DEVELOPMENT/DESIGN/PLATFORM/CHANGELOG/REGISTRY_CHECKLIST 与用户向三份）或标单端专属（ARCHITECTURE/TESTING【Web 专属】），只补标注与指针、不拆双轨。
- **2026-12-22**：现行文档全面整理——状态账瘦身归版本账、已裁定规则入册（Web 部署后自验、交付口径、选区定案）、旧口径与失效路径清零，判定口径与 §4.6 对齐。
- **2026-12-23**：文档体系三档优化——场景路由与裁定日志、WORKFLOW/DEVELOPMENT 按域拆分与产品规格册、漂移与一致性门 D9/D10。

## 原册 retrospect.md：归档主题：retrospect（精简合并）

> 状态：归档合并文档 · 适用端 iOS+Web · 最近核对 2026-12-20
> 结论状态：历史证据

由 6 份归档报告合并（线 BD，2026-12-20；12-17→19 期由线 BF 追加）：每条一句话（问题/定因/处置），过期且已被现行规范取代者只留结论；现行口径以根规范（CONTEXT/DEVELOPMENT/DESIGN/WORKFLOW）为准。

- **阶段回顾：2026-11-21 → 2026-11-27**（2026-12-19，原 retrospect-2026-11-21-27.md）：启动 trap / 点击死亡（2026-11-24）：分组构建按标签归并时 产生重复分组键、渲染楔死——改为分组键由构造唯一保证 （e8b5e59），探针转正钉住故障输入条件。 加载失败（2026-11-24）：存量旧形字段未归一即解析——加载 改为先归一后解析，根治「备忘加载失败」（5ea5240）。 无痕模式被挡（2026-11-25，生产 ffdc0845e2）：一切 install；处置：方案 B 定案（2026-11-21）：…
- **阶段回顾：2026-11-25 → 2026-12-02**（2026-12-19，原 retrospect-2026-11-25-12-02.md）：机制重构后仍未闭合，定因两画者——浏览器按根背景平绘带区、渐变
- **阶段回顾：2026-12-02 → 2026-12-03**（2026-12-19，原 retrospect-2026-12-02-03.md）：
- **阶段回顾：2026-12-03 → 2026-12-06**（2026-12-19，原 retrospect-2026-12-03-06.md）：呈现单点：同一呈现事实只许一个派生/绘制单点；多机制 并存（双路呈现、旁路刷新、合并记账）是本期呈现故障的 主要形态，整替单点并退役旧路，不在消费方加谓词补丁。 成员真值：重建/收敛类操作取成员集必须自模型真值解析， 不取协调器或视图侧缓存的陈旧成员表；缓存陈旧的失败形态 是静默落空，须以记行把非事件变成可读断点。 停靠认平台真值：与系统面贴合的几何（键盘停靠、可见性） 只认平台通知给的真值，不从安全区等间接量派生；派生量；处置：三支探…
- **阶段回顾：2026-12-07 → 2026-12-16**（2026-12-19，原 retrospect-2026-12-07-16.md）：无痕横幅三轮定因（编辑页层叠特有面，011c69b5、
- **阶段回顾：2026-12-17 → 2026-12-19**（2026-12-19，原 retrospect-2026-12-17-19.md）：白角采样双条件（contents 承载面 + 采样链无不透明前挡层）定案，188 真机终判通过（coverage=repr-surface）；189 合流出包（IPA 6,047,720 B，ARTIFACT [265] 三项全绿），真机终判除导出外基本通过；14 条线收口合入 1.3.9/190（IPA 6,109,556 B），含编辑键盘链、首页网格与大屏形态、导出三格式根治（线 AE）、CI 假红系统性治理（线 AB 登记册，期限 2026-12-25）、包体积审计六项建议排下版（panic=abort 待裁定）；记忆与文档体系重构启动。截稿未闭环：190 真机终判未报、Web 真机独有两项（真键盘避让手感、SW 更新冷启复测）、待裁定五项（caret 高随字号、斜杠令牌撤销粒度、天气 key 轮换、品牌驻留地板、编辑页冻结窗口）、压缩落项未落码、CI 假红滚动复证、文档重构余批、生产域测试笔记未删。逐线对账与报告索引见 docs/reports/v1.3.md。

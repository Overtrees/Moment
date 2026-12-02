# 画廊加图后下方冒出空骨架卡——排查与根治（fix_gallery_skeleton_spawn）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）


线：`fix/gallery-skeleton-spawn`（基线 main `9ab0f2b`，0.9.68）。用户 2026-11-28 18:24 真机实报（0.9.68 原生）：画廊加图已修通，但一张画廊卡加满两张图后，该卡下方自动出现一张新的空画廊骨架卡。用户口径：一张卡两张图即应完事，不应再生成新卡。

## §1 排查一：文档层产出点全普查（双端）——无产出路（proven）

沿加图全链逐环查 + 全部块产出点普查，结论：现行代码中没有任何一条路径能在加图时（或加图前后）生成新的 gallery 块。

**原生加图链（逐环实读，MomentApp.swift @9ab0f2b）**

- 编辑态添加瓦点按：只写 `galleryPickBlockId = block.id` + `showGalleryAddPicker = true` 两赋值。
- `CardEditSheets` 的 MultiPhotoPicker 回调（唯一消费点）：逐张 `Library.putAttachment` 后调一次 `EditorModel.applyGalleryAdd(blockId:fileIds:)`。
- `applyGalleryAdd` 本体：定位目标块 → `attrs.items` 尾附 `{fileId}` 条目 → `nodeVersion += 1` + Diag `EDIT gallery add <id> +N` + `scheduleSave()`。不建块、不动块序。
- `MultiPhotoPicker` 本体：单次 `onPick` 回调，无二次触发支路。

**原生 gallery 节点产出点全仓唯一**：斜杠转块 `applySlash` 的 `case "image","gallery"`——原地把源段落块的 node 换成 gallery（块 id 不变、块数不变），尾随补的是空段落。全仓 `blocks.append/insert` 逐个审毕：addImageBlock/addVideoBlock（产 image/video 块）、insertPastedImage、addAttachmentBlock、deleteBlock 空守卫（段落）、splitBlock（同型新块，gallery 无文本面不可达）、materializeMdTrails / trailingParagraph / ensureTrailingEmptyPara（只补段落）、EditorModel.init 两守卫（空 doc 补段、末尾原子块后补段）、pasteCard（音乐/链接卡 + 段落）、promoteListItem、applyLink、MediaCapturePanel（只原地改 node）——无一产 gallery。

**落盘/回读 1:1**：`Library.persist` 以 `flushedNode()` 逐块序列化、按 id 更新；core migrate 只归一 gallery items 形态、节点数守恒（有对账断言）。编辑器创建漏斗单点（openMemo/createAndOpen/openLinkedMemo），无双模型席位。

**呈现层**：`GalleryBlockView` 每块只渲一个格网；空态分支（双占位瓦）与图瓦互斥。

**Web 同查**：`handle_media_files`（editor/ops.rs:2131）的 `MediaReq::GalleryPick` 分支只对目标节点 `ensure_gallery_items_form` 后按 index 替换或 `items.push` 追加，不产节点；斜杠媒体占位 `op_insert_media_placeholder` 为原地替换当前块。Web 加图同样只改目标块 items（proven）。

## §2 定因：编辑态添加瓦的格网新行（inferred）

文档层既无产出路，用户所见「新空骨架卡」的唯一在码候选 = 0.9.68 原生画廊批新增的**有图态添加瓦**（addTile）的呈现形态：

- **几何同形**：添加瓦是格网内一枚 366 高占位瓦（fill 图标 + 「添加图片」，与空态骨架瓦同类同高）。画廊 2 张图时格网第一行恰满，添加瓦独占第二行——图卡下方另起一整行骨架形占位，读作「新生成的空画廊卡」。
- **时点吻合**：添加瓦的呈现门是 `editing && !items.isEmpty`——加图完成的瞬间（items 由空/少变有）它才出现，即用户所见「加完自动出现」；且卡编辑态不因完成胶囊辞焦而退出，添加瓦在编辑态存续期间常在，不随加图动作结束消失。
- **单图态不显形**：1 张图时添加瓦落在第一行右格（与图并排），不构成「下方新卡」——与实报恰在「两张加满」时出现吻合。

分级：**inferred**——几何/时点/同形三证与实报逐项吻合，且文档层产出已 proven 排除；但本线未取得用户涉事备忘的落盘块清单与当时的 Diag/截图直证（开工时桥为 app_offline），设备面证伪协议见 §7。若装机桥窗读到该篇块清单中真有第二个 gallery 块，则本定因被推翻、按 §7 协议回溯。

## §3 桥景 EDT-63 为何没拦住

`gallery_add_append` 旧断言面只覆盖目标块：摘至 1 项（trimmed_to_one）、追加后 items 序（items_1_to_3_appended）、新瓦出图（appended_tiles_render）、落盘 items 回读（persisted_items）、重进 items（reenter_items）。**全文档块数/块清单从不在断言面内**，夹具 .media 篇（段落 + gallery + 段落）本身干净、景内无从暴露块数漂移；且本案定因在呈现形态面，景按矩阵登记本就不覆盖呈现/点按（归 verify 源码锁 + 真机终判）。两面缺口分别由 §5 的景扩断言与 GA77-1 改判承接。

## §4 同型普查

- **其余添加路径**（原生）：单图块加图/换图、视频添加、附件添加、图文卡换/加图、图片页路径、MD/文本块尾补空惯例——逐条查毕，补的恒是段落或对应型块，无误伤 gallery 的路径（清单见 §1）。
- **Web 同型呈现风险（登记，本线未动 Web）**：Web 添加瓦同为格网内瓦形（blocks.rs `.gallery-empty-tile.gallery-add-tile`，挂格网末格、编辑态门），2 张图时同样独占格网新行——与原生改前同形态。Web 是否同步改条形入口，归主线裁（涉 Web 部署线）；原生先行改形不违反行为等价口径（能力/链路逐式相同、仅入口形态）。

## §5 根治（呈现单点 + 文档面机制锁）

**呈现单点（GalleryBlockView）**：追加入口退出格网——

- 退役删除：`addTile`（格网内 366 瓦）、`displayCount`（含添加瓦的角位计数派生），grep 零残留（仅沿革注释提及旧名）。
- 单点承接：`addBar`——格网下方整宽操作条（最小高 44，装文字容器生长式、DT36 口径；photo 图标 + 「添加图片」），呈现门改名 `addEntryShown`、语义不变（`editing && !items.isEmpty`），点按仍是同一对赋值、同一直达 CardEditSheets 的 add 消费链；body 改为 VStack（格网 + 条），格网的 clipShape/拾起框修饰原样挂格网本体。
- 图瓦角位计数回恒 `items.count`（添加瓦在位时的外轮廓扩展随瓦退役消解，常态逐值与改前一致）。

行为等价面：任意张数下追加入口恒可达（旧瓦在偶数张落新行、奇数张落行内，条恒在格网下方一处）；选图链、模型层、落盘零改动；非编辑态不露（不变）；空态双占位瓦不变。

**文档面机制锁（桥景 EDT-63 扩断言）**：景内立块清单基线（摘项前），四点逐值对账——`block_list_unchanged_after_trim` / `block_list_unchanged_after_add` / `persisted_block_list_unchanged`（notesGet 落盘面）/ `block_list_unchanged_after_reenter`，清单式为 id:type 序全文档对账、非目标块零变化由恒等式直接蕴含。加图只许改目标块 items 从此有景内实证面；任一新块（含空 gallery）混入即红。

## §6 断言与负对照

verify_ios.sh 改动（组号不变）：

- **GA77-1 改判**：锁 addEntryShown 呈现门、addBar 在位且为最小高 44 操作条、同对赋值全段恰 2 处、图瓦角位恒 items.count、addTile/addTileShown/displayCount 零残留。
- **GA77-2b 针扩**：景段必含 blockList/persistedBlockList 与三条块清单断言名。
- **S23-4**：gallery 图瓦角位字面回 `tileCorners(ix, items.count)`（沿革注记两段并存）。
- **366 计数两锁回 2**：DT36-7 白名单（先行同步 impl_dt_layout_resilience.md 白名单行）与 [1] 前提组（图瓦/空瓦同高）。
- **DT36-3**：addBar 初版定高 44 被该锁实红，改生长式 minHeight 后绿——锁的敏感性由本批实证。
- **PD73-1 棘轮零增量**：CNT 406 / PRES 1408 / FLOOR 34 与 0.9.68 合并账逐值相同（[77] 组在棘轮截断点之后、[23]/[36] 改动为同行改字）。

本机 verify 实跑：755 ✓，红集与基线（同 worktree 未改时）逐项相同——6 红全为无构建产物的环境项（ipa/Assets.car/开屏向量/语言包/SG49-4 样本），零新增源码红。

负对照（实做，提取 GA77-1/GA77-2b 的 python 对 /tmp 变异副本运行）：

- NC-A 复活 `private var addTile` 声明 → GA77-1 红（in-grid add tile remnant）。
- NC-B 摘 addEntryShown 的 `!items.isEmpty` → GA77-1 红（gate drift）。
- NC-C 景内摘 `block_list_unchanged_after_add` 断言名 → GA77-2b 红（scenario missing）。
- 366 两锁：落码次序实证——源码先改、锁未改时两锁实红，改锁后绿。
- 景内块清单断言的设备面负对照未实跑（断言为逐值相等比较，块数/块序变化构造上必红）；实跑归装机桥窗（§7）。

文档同步：plan_selftest_coverage.md EDT-63 行（扩块清单对账 + 入口形态措辞）、impl_dt_layout_resilience.md 366 白名单行（3 → 2 沿革）。

## §7 装机验收格（登记，归组版桥窗）

1. 原生：空画廊进卡编辑态加满 2 张 → 格网恰 2 图、无骨架瓦行、格网下方为操作条；退出卡编辑态操作条消失、只剩 2 图；再进编辑态经操作条加第 3 张同链可达。
2. 桥景 `gallery_add_append` 首跑须含新四断言全绿（块清单四点对账）。
3. **证伪协议**（若装机后仍见空卡）：桥 notes_get 涉事篇块清单 + Diag 中 `EDIT gallery add` 前后行——块清单多出 gallery 块即文档面新证，按该块 id 与 Diag 时序回溯产出点另立根治；块清单恒等则 §2 定因成立、呈现面已按 §5 根治。

## §8 结论分级

- **proven**：双端加图链与全部块产出点无 gallery 新产出；落盘/回读 1:1；Web 加图只 append 目标块 items；EDT-63 旧断言面不含块清单（§3）。
- **inferred**：用户所见空骨架卡 = 编辑态添加瓦在偶数张时独占的格网新行（§2 三证吻合）。
- **unknown**：用户涉事备忘的落盘块清单（桥窗未开未取）——§7 协议装机时关闭此项。

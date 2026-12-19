# 首页封面不跟随 fid 替换 + 内容变更收敛全类普查根治（fix_cover_fid_follow）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行


- 分支 `fix/cover-fid-follow`（自 main 597ba99d），乘 0.9.100 / build 127。
- 起点缺陷：0.9.99 装机判读（2026-12-01 20:57 桥跑）`media_content_convergence` 第 6 步 `cover follows new-fid update` 红、两轮复现逐字一致：第 1–5 步全过（含第 3 步同 fid 换字节 106ms 收敛、第 4 步编辑器内换 fid 转黄过）；编辑器关闭后 8s 窗内 Diag 只有 `UITEST face image.item register instance=cover:att-uitest-ga`（×2），`cover:att-uitest-gd` 从未 register，`cover_newfid_yellow` 期望 ffff00、实读 none。第 7–11 步被挡未判。
- 用户裁定升级（2026-12-01 21:00）：不再逐台阶修——以 [207] 变更×呈现面矩阵为底把「内容变更收敛」全类逐格对代码实证、缺口同族收敛单点机制一次修全；终判 = 真机全 11 步一次判完 + 逐格销账表全绿。
- 并入项（2026-12-01 21:04）：装新版首启弹「笔记已删除」弹窗（OrphanSweep 借用用户呈现通道），定因与根治 (a)(b) 见 §六（单列一节）。

## 一、普查方法与已读源码清单（逐面为凭）

方法：每面通读其「派生 → 登记 → 呈现」完整源码链，变更事件从写点（persist/putAttachment/编辑动作/导入漏斗）追到面。每格状态分级：**在位 proven**（代码链完整 + 既有装机/场景实证或机制直推）、**缺口**（代码链断点可指 + 真机实证或构造必至）、**不适用**（附理由）、**提请**（非本层可决、沿 [207] 既有提请不扩面）。

已读文件与关键行（行号为基点 597ba99d）：

| 面/层 | 文件 | 关键段 |
|---|---|---|
| 封面派生本体 | MomentHome.swift | `MemoItem.coverPair/cover` L23–200（文档序深度优先首图、渲染时动态派生不落库） |
| 派生缓存 | MomentHomePerf.swift | `HomeCardDerivations` L230–313（键 = id\|updatedAt\|manifestVersion\|语言\|本地日） |
| 归组 | MomentHome.swift | `groups`/`assembleGroups`/`GroupSig` L1556–1975（GroupsKey = memosVersion/manifestVersion/hits/lang/day；组签名含成员 updatedAt 序） |
| 首页行阵/注册 | MomentHome.swift | `ListView` L1434–；`shownRows` L2558；`rowSyncSignature` L2769–2783；`makeRowEntry` L2817；`syncRowRegistry` L2900–2962；`listRowsDerived` L2596（[202] 转场冻结）；`memoRow` L3640–3760；`titleRow` L3763；`metaRow` L3854；封面调用点 L3410（网格方卡）、L3665（列表卡） |
| 行身份 | MomentHomeRows.swift | `HomeListRow` L49–93（Equatable；`.card` 只带 memoId/groupId/isImage/hint，**无内容戳**；id = `row:card:<memoId>`） |
| 封面/图面视图 | MomentImageViews.swift | `ItemImageView` L211–470（onAppear 加载+注册、`.onChange(of: fileId/urlString)` 重载+重注册、onDisappear 注销；library 为普通属性、**不观察**) |
| 解码/失效/驻留 | MomentMediaDecode.swift | 调度契约 L14–61；`updateHomeCoverPins` L373–430（集未变自守恒空转）；失效通道 L1040–1210（`invalidate`/`invalidateAllMedia`/世代）；`prime` L1210；`ImageLoader` L2183–2520（广播订阅 = **同键** forceReload 重演、lastLibrary 存档） |
| 加载闸门 | MomentImageLoad.swift | `ImageLoadGate`（身份键控：键变重载、同键 skip、forceReload 武装一次） |
| 模型写点 | MomentLibrary.swift | `persist` L2286–2338（刷 updatedAt + `memos[idx]=` + touchMemos）；`putAttachment` L2557–2592（prime + 清单登记）；`reload/publishMirror` L1485–；`removeMemoWithReclaim` L2037；导入漏斗 `commitStagedImport` L2859、`bridgeRestoreFromSnapshot` L3019（[207] 已接 invalidateAllMedia） |
| 编辑器 | MomentEditorModel.swift | `replaceImage` L301–318（改 attrs.fileId + scheduleSave）；`preparedItem` L1855；`scheduleSave/saveNow` L1881–1897（0.6s 去抖）；pin 会话登记 L931（init 集、deinit 注销） |
| 图块 | MomentImageViews.swift | `ImageBlockView`（@ObservedObject block + `.onChange(of: block.fileId/imageURL)`） |
| 画廊/图文卡/附件/链接卡 | MomentBlockViews.swift | `GalleryBlockView` L99–（瓦身份 = 项身份 `GalleryTileEntry` L131–158；galleryTile L317）；`CardBlockView` L470（cover URL 自 meta、块观察重演）；`AttachmentBlockView` L1050（singleImage 面）；`ImgTextBlockView` L1168（自有 loader + onChange(of: block.fileId/imageURL)） |
| 背景 | MomentImageViews.swift + MomentEditorTransition.swift | `MemoBackgroundLayerView.apply`（boundFid 命令式重建）；宿主 `armBgChangeSync` L176–205（$bgColor/$bgImageFileId sink → 下一主轮转以现值 sync） |
| 头像 | MomentHome.swift + MomentLibrary.swift + MomentMediaDecode.swift | `AvatarView/AvatarHolder` L1000–1075（`.momentAvatarChanged` onReceive → refresh）；`setAvatar/loadAvatar` L3377–3450（变更同点发通知）；`avatarImage` L1572（键 = data URL 的 SHA256、内容寻址自失效） |
| 图片页 | MomentImagePage.swift | L1–180（自有 ImageLoader、开页固定源、广播同键收敛） |
| 场景本体 | MomentBridgeUITest.swift | `UITestScenarioMediaConvergence` L13830–14190（11 步构成、coverStep 判读法） |

## 二、收敛基础设施现状（四层，普查总纲）

1. **模型层在位**：一切备忘内容突变经 `Library.persist` 刷 `updatedAt = Clock.isoNow()` 并回写内存镜像 + `touchMemos()`（memosVersion+1）。「内容变而 updatedAt 不变」在本仓不存在（GroupFactsStore 沿革注同断言）。
2. **派生层在位**：归组（GroupsKey/GroupSig）、卡面派生缓存（HomeCardDerivations）、行回查（liveMemo 的版本键索引）全部以 updatedAt/memosVersion 为失效键——内容变更后**派生值恒新鲜**，普查无一格派生陈旧。
3. **解码层在位**（[207]/[209] 已根治）：单一失效通道（invalidate/invalidateAllMedia）+ 内容世代 + 已挂载 loader 广播**同键**重演；[209] 后派生盘摘除同步生效。边界（构造）：广播只收敛**同键**字节变更——loader 的键本身（fid/url）变更时，广播无从告知，**键变更只能由持有新键的视图经 load 入口传入**。
4. **呈现/登记层分面不一**：编辑器内各面（图块/画廊/图文卡/附件/链接卡）由 @ObservedObject BlockState 观察链驱动、键变经视图 `.onChange` 直达 loader——在位；背景由宿主命令式 apply 驱动——在位；头像由专用通知 + 内容寻址键驱动——在位；**首页行面是全类唯一例外**：行内容是 memo 快照的函数式构造、无任何节点观察模型，键变更通道只剩「List 细胞重配置时父级重演」一条被动路，而行身份（HomeListRow）不含内容戳、细胞重配置与否由内容无关的 diff 决定——见 §四缺口族。

## 三、普查矩阵（面 × 变更，逐格四维）

四维记法：每格给状态 + 证据；四维中仅列有区分度的维度（实时=事件驱动即时收敛、准=呈当前真值、完=不丢不串不外加、靠=竞态/失败有守卫与账）。「—」= 该维不适用。

### S1 编辑图块（ImageBlockView）
| 变更 | 状态 | 证据（事件链） | 四维 |
|---|---|---|---|
| 同 fid 换字节 | 在位 proven | putAttachment→prime→invalidate→广播→loader forceReload 同键重演（MediaDecode L2255–2290）；0.9.99 装机第 3 步 106ms 收敛实证 | 实时◎ 准◎ 靠◎（世代守卫） |
| 换 fid | 在位 proven | replaceImage 改 BlockState.fileId → 视图 onChange → 闸门键变重载；装机第 4 步实证 | 实时◎ 准◎ |
| 删块 | 在位 | 块随编辑器块阵注销、面 onDisappear 注销注册（场景第 8 步判读面） | 完◎（面随块同生死） |
| 拖拽换序 | 在位 | 块本体即数据、视图随块 id 重排、图随块走 | 准◎ |
| 导入/快照（编辑器在席） | 提请 | [207] 注 2 既有边界：桥恢复有 EditorSeatRegistry 在席守卫、设置导入无；在席文档处置归编辑层。媒体层已保「关编辑后各面只呈新库真值」+ 在席 loader 经整库广播同键向新库字节收敛 | —（沿 [207] 提请、本线不扩面） |

### S2 编辑画廊（GalleryBlockView）
| 变更 | 状态 | 证据 | 四维 |
|---|---|---|---|
| 同 fid 换字节 | 在位 proven | 同 S1 广播链（瓦 loader 同订阅） | 实时◎ 准◎ |
| 换 fid/换项 | 在位 proven | 瓦身份 = 项身份（`GalleryTileEntry.key = f:<fid>/u:<url>#序`），块观察重演 → ItemImageView onChange 重载+重登记（fix_image_card_load 沿革） | 实时◎ 准◎ |
| 删项 | 在位 | 瓦随项注销、余瓦按项身份移位跟随（同上身份设计） | 完◎ |
| 瓦拖拽换序 | 在位 | items 序变 → 瓦按项身份重排、图随项走 | 准◎ |
| 导入/快照在席 | 提请 | 同 S1 | — |

### S3 编辑图文卡 / 附件图 / 链接·音乐卡（ImgTextBlockView / AttachmentBlockView / CardBlockView）
| 变更 | 状态 | 证据 | 四维 |
|---|---|---|---|
| 同 fid 换字节 | 在位 proven | ImgText 自有 loader 同广播链；附件图 ItemImageView loader 同 | 实时◎ 准◎ |
| 换 fid | 在位 proven | ImgText `.onChange(of: block.fileId/imageURL)`（L1240–1252）；附件图 files 派生自 block.node、块观察重演传新 fid → ItemImageView onChange | 实时◎ 准◎ |
| 删块 | 在位 | 随块注销同 S1 | 完◎ |
| 换序 | 在位 | 同 S1 | 准◎ |
| 链接卡换封面 URL | 在位 | cover 串自 block.node meta、块观察重演 → urlString onChange 重载 | 实时◎ 准◎ |
| 同 URL 远端内容变更 | 不适用 | 无本地变更事件（[207] 注 3 既定口径：进程内驻留与解码缓存同寿命、不自创网络重验） | — |

### S4 首页封面（ItemImageView cover 面，列表卡 + 网格方卡）
派生恒新鲜（§二.2）；缺口在呈现与登记两面，**同族**（详 §四）：
| 变更 | 状态 | 证据 | 四维 |
|---|---|---|---|
| 同 fid 换字节 | 在位 proven | 已挂载封面 loader 订阅广播、invalidate 同键 forceReload 原地换图（不依赖行重演）；[209] 盘摘同步后读回恒新字节 | 实时◎ 准◎ 靠◎ |
| 换 fid | **缺口（真机 proven）** | 呈现：行内容无 live 通道、行身份无内容戳 → 细胞不重配置 → ItemImageView 永不收新 fid（0.9.99 两轮：gd 从未 register、ga 重登记 ×2 = 弹回时以旧输入重挂）；登记：`rowSyncSignature` 明文排除封面变化（L2769 注「封面变化不入签名」）→ `syncRowRegistry` 不重跑 → `updateHomeCoverPins` 永不收新集、pin 恒旧 fid。网格形态：ForEach 按 MemoItem 值驱动、面输入随值跟随（代码 proven），但登记缺口同吃 | 实时✗ 准✗（呈旧封面） 靠◎（无串图、旧图自洽） |
| 删首图/删块（封面顺位跟随） | **缺口（同族）** | 派生顺位纯函数跟随（coverPair 取次位图）；呈现/登记冻结同上 → 封面停在已删图（场景第 10 步判读面、本轮终判） | 实时✗ 准✗ |
| 拖拽换序（doc 序变 → 首图变） | **缺口（同族）** | [207] 矩阵此格标 ◎ 为派生级判读；本轮以呈现证据改判：变更只动 doc 序、行身份与签名皆不变 → 同冻。注：若编辑同时令该篇在首页排序移位，行集变化会顺带重挂掩盖之——夹具篇恒最新居首故暴露 | 实时✗ 准✗ |
| 整库导入替换 | **缺口（同族，身份稳定子集）** | 解码层整库失效在位（[207] 缺口 D 已根治）；行集大变时（id 集不同）细胞重配置、面跟随；但**同 id 同位、首图已变**的备忘：面输入冻旧 fid、loader 经整库广播以旧 fid 向新库重载 → 呈新库中旧 fid 的图（若存在）或失败面——呈错真值 | 准✗（子集） 完◎（字节层零残留） |
| 快照恢复 | **缺口（同族，身份稳定子集）** | 同导入格（桥恢复同漏斗） | 同上 |

### S5 编辑背景（MemoBackgroundLayerView）
| 变更 | 状态 | 证据 | 四维 |
|---|---|---|---|
| 换 fid / 移除 | 在位 proven | 宿主订阅 $bgImageFileId → 下一主轮转以现值 `apply`、boundFid 异即整组重建（fix_bg_apply_instant 沿革） | 实时◎ 准◎ |
| 同 fid 换字节 | 在位 proven | BgVisualLoader 经 plain ImageLoader 广播同键收敛 + [209] 盘摘同步 | 实时◎ 准◎ |
| 导入/快照 | 在位 | 背景是编辑器在席面、换库时编辑器不在席（桥恢复有在席守卫）；下次开篇 apply 以模型现值同步 | 准◎ |
| 换序 | 不适用 | 背景无序概念 | — |

### S6 头像（AvatarView，编辑器标题坞 + 首页页眉）
| 变更 | 状态 | 证据 | 四维 |
|---|---|---|---|
| 更换/删除头像 | 在位 proven | setAvatar 同点发 `.momentAvatarChanged` → AvatarView onReceive → holder.refresh → `avatarImage` 内容哈希键（换字节 = 换键、自失效）；删则 refresh 回默认面 | 实时◎ 准◎ 靠◎（内容寻址无陈旧可能） |
| 导入替换 | 在位 | avatars 随库替换；头像面重挂载 onAppear refresh 读现行库；在席中导入同 S1 提请边界 | 准◎ |
| 其余变更 | 不适用 | 头像不经 fid 通道（data URL 内容寻址） | — |

### S7 图片页（ImagePageView）
| 变更 | 状态 | 证据 | 四维 |
|---|---|---|---|
| 同 fid 换字节 | 在位 proven | 自有 ImageLoader 广播同键重演（L21、L147） | 实时◎ 准◎ |
| 换 fid | 不适用 | 页源于开页时固定、无在页换 fid 入口（设计形态） | — |
| 页在席时底层定删回收 | 在位 | 无并发编辑路径（页覆盖编辑器）；回收 → invalidate 广播 → loader 重载失败 → 失败面 + retry 单点（D-8）——收敛到「图已不存在」的真值；[207] 注 1 编辑层边界维持 | 准◎ 靠◎ |
| 导入/快照 | 不适用 | 换库不在图片页在席时发生（桥恢复有在席守卫面） | — |

### S8 列表行派生（标题/摘要/标签/时间/图·文分区 + home.row 注册面）
| 变更 | 状态 | 证据 | 四维 |
|---|---|---|---|
| 注册面状态读数 | 在位 proven | makeRowEntry 状态闭包恒 `liveMemo` 现查（注册一次、读恒真值） | 准◎ |
| 图/文分区迁移 | 在位 proven | hasImageShape 变 → 组分区变 → 行 isImage 变 → 行值与签名同变 → 重配置 + 对账重跑（签名含 isImage 的设计正为此） | 实时◎ 准◎ |
| 标题/摘要/标签变更（可见文面） | **缺口（同族）** | 与 S4 封面共用同一行内容通道：memoRow 是快照函数、无观察节点。推论链 proven：若 listRowView 曾以新 memo 重演，封面 ItemImageView 必收 gd 并 register——两轮皆无 ⇒ 行内容整行未重演、文面同冻。常态被「编辑令 updatedAt 变 → 首页排序移位 → 行集变顺带重挂」掩盖；改已居首篇的标题即暴露（与夹具篇恒居首同构） | 实时✗ 准✗（子集：排序未移位时） |
| 置顶切换 | 在位 | 分组迁移 → 行集变 → 重配置 | 实时◎ |

### 编辑器驻留登记（旁及面，非呈现面）
EditorModel pin 会话集在 init 一次登记、会话中 fid 集变化（加图/换图/删块）不重登记——**仅加速层陈旧、无真值缺口**：新 fid 面走常规异步路（呈现真值由 loader 链保证）、删块 fid 的驻留图随会话 deinit 回账、同 fid 重写经 prime→invalidate 摘 pin 后由新解码自动回填。记为观察项、不立修复（在 §五机制下亦不恶化）。

## 四、缺口清单（分族）

**同族唯一族：首页行身份键不含内容戳**——派生层已以 updatedAt 为键全数新鲜，独行呈现与行登记两处身份键停在「行 id + 形态 + 判图」：
- **G1 呈现冻结**（S4 换 fid/删首图/换序/导入身份稳定子集；S8 文面）：行内容（memoRow）为 memo 快照的纯函数构造，子树无节点观察 Library；List 细胞重配置由 HomeListRow 的 Equatable diff 决定、其值不含任何内容戳 → 内容变更在行集/序不变时不达行内容。ItemImageView 的 `.onChange(of: fileId)` 机制本身完好（编辑器面同机制 proven），只是永不被喂新值。
- **G2 登记冻结**（S4 全部变更、含网格形态）：`syncRowRegistry` 的触发签名 `rowSyncSignature` 设计上排除封面变化（其注的立论「状态闭包现查、不靠重注册保鲜」对 home.row 条目成立，但对同点兼任的**封面驻留呈报**不成立——`updateHomeCoverPins` 消费的是对账时刻的快照集、无 live 读法）→ 封面源集变更永不重呈报，pin 集恒停旧集：新封面不入驻留（重挂载落异步路、[202] 契约①「呈现集恒 via=pin 同步直达」在换图后失效）、旧 fid 驻留图滞留至行集变化。

异族缺口：**无**。其余各格或在位、或不适用（附理由）、或沿 [207] 既有提请（编辑器在席导入归编辑层、URL 远端变更无本地事件）——本线不扩面。

## 五、根治设计（单点机制：内容变更事件 → 重派生 + 重登记）

机制名：**首页行内容版本通道**。内容变更事件的单点真值 = Library 发布（persist/putAttachment/导入/恢复全经 Library @Published 扇出）+ updatedAt 内容戳（派生层既有键）。两处落点、皆为既有单点的键补全，非消费面补丁：

- **R1（治 G2，登记单点）**：`rowSyncSignature` 补封面源键分量——每呈现图行附其封面源键（fid ?? url ?? "-"，经 HomeCardDerivations 派生、与 `syncRowRegistry` 本体呈报同一出处）。签名自此 = 呈现集身份（行集 + 形态 + 判图 + **封面源**）；封面源一变即对账重跑 → `updateHomeCoverPins` 收新集（其内部集比对自守、未变空转如旧）。行为等价：签名仍是「呈现集身份」的派生，只是补全其定义；对账本体、owner 账、Diag 行逐字不变。原签名注的排除立论随之改判留痕（条目现查立论保留、呈报快照立论作废）。
- **R2（治 G1，呈现单点）**：列表卡行内容抽为独立视图 `HomeCardRowView`（与 ListView 同文件、置于 ListView 后——构建接线为计数锁全集（build-app2.sh 单文件 70 遍量级普查），新文件接线漂移面远大于本批收益，沿 B15 拆分批再行独立；本批以结构体收敛 ListView 本体、净增仅结构体脚手架行）：以 memoId 为身份、**@ObservedObject 观察 Library**、body 内经 liveMemo 现查 + 既有派生（HomeCardDerivations）构造行内容（memoRow/titleRow/metaRow 本体逐字迁入结构体、度量/手势/左滑/帧通道逐项不变）。自此行内容与 List 细胞重配置**解耦**：Library 任一发布 → 在席行 body 以现行模型重演 → 封面 ItemImageView 收新 fid → 既有 onChange 链（重载 + 重登记）自然跟随；标题/摘要/标签/置顶点同趟新鲜。网格形态维持值驱动 ForEach（已 proven）不动、只吃 R1 的登记补全。
  - 等价性：行内容构造代码逐字迁移；liveMemo 与现行 listRowView 的回查同点（同一 MemoIndexStore 闭包由 ListView 注入）；行身份（HomeListRow.id）与 List diff 面**零变化**（不引入 .id 内容键——避开 2026-11-29/30 两次真机死亡的行移除 diff 类）；@StateObject（loader/faceOwner）在结构体内的结构位置稳定、跨 body 重演存续（与现行 memoRow 内嵌位置同构）。
  - 成本：可见行 body 随 Library 发布重演——派生全命中版本键缓存 O(1)/行，与 ListView.body 本已随发布重演同拍；行数 = 可见行（List 细胞回收、仅在席行托管）。

四维交代（封面族）：实时——变更事件（Library 发布）直达行 body 与对账触发、无重进页面/无 TTL；准确——呈现与 pin 集恒由现行模型 + updatedAt 键派生、禁呈旧；完整——行集增减/分区迁移/导入换库全经同一通道、不丢不串（身份稳定子集同覆盖）；可靠——List diff 面零改动（死亡窗类不引入）、派生缓存键含内容戳、失效广播链 [207]/[209] 不动、Diag 呈报行（IMG homepin set）随 R1 恢复可稽。

## 六、并入项：首启弹「笔记已删除」弹窗（内部清扫借用用户呈现通道）

### 定因（源码逐行 proven，本线复核）
- `OrphanSweep.sweepFixtures`（MomentLaunch.swift L426–464）删夹具孤儿：`library.softRemove(item)` 后同拍 `library.commitPendingDeletion(id:)`。
- `softRemove`（MomentLibrary.swift L1904）无条件 `presentUndoToast(id:)`；该函数（L1845）只登记呈现请求、真呈现（置 `undoToastId`）延到**下一主拍**的 DispatchWorkItem（token 守卫）——此延拍形态为 fix_delete_crash_0981 的死亡窗根治、不可回退同步。
- `commitPendingDeletion(id:armedAtMs:)`（L2133）的收起检查（L2158）只认已呈现态：`if undoToastId == id { dismissUndoToast() }`。同拍背靠背调用时 undoToastId 尚 nil、检查落空；下一拍 work 照常呈现 toast——而登记已摘、`undoDeletion` 无目标，撤销钮已死。`dismissUndoToast()` 本体（L1889）本会取消待呈现 work + token 递增——缺口纯在**调用点判据不含待呈现态**。
- 同型第二点：`restorePendingDeletion`（L1984）同一判据——待呈现窗内恢复同篇，toast 随后照弹（其目标篇已回列表）。用户手速内（点撤销快于一主拍）可达、概率低，同判据一并根治。
- 普通用户路径软删→定删间隔数秒（回收页操作）、无此竞态；同拍调用方仅内部清扫一族（下节清点）。0.9.98 首启扫 11 件历轮场景残余、0.9.99 首启扫上轮判读新残余，故两版各弹一次；删的均为夹具篇、非用户备忘（Diag 四键对账于判读阶段补读闭合，见 §八）。

### 根治 (a) 机制单点：收起判据覆盖待呈现态
`presentUndoToast` 落码记录待呈现目标 `undoToastPendingId`（呈现 work 真执行时清、转由 undoToastId 承载；dismiss 时同清）；新增单点收起入口 `dismissUndoToast(ifTargeting:)`：目标命中**已呈现或待呈现**任一态即 `dismissUndoToast()`。`commitPendingDeletion` 与 `restorePendingDeletion` 两处判据改走此入口——竞态类对全部调用方锁死，不依赖调用方时序自觉。

### 根治 (b) 语义解耦：内部清扫走静默删除入口
新增 `Library.removeSilently(_:)`：与 softRemove 共享「打标落盘 → 摘列表 → 登记待删」核心（抽 `stagePendingDeletion` 单点、softRemove 的 Diag 行序与语义逐字不变），但**不发用户意图行、不 arm toast**，另记内部删除账行。切换的内部调用方（逐点核过语义）：
- `OrphanSweep.sweepFixtures`（MomentLaunch.swift L442）——首启清扫；
- `BridgeScenarioContext.sweep`（MomentBridgeScenarios.swift L1565）——场景夹具收尾；
- UITest `cleanupFixture`（MomentBridgeUITest.swift L1897）——夹具清理；
- 收敛场景 `purgeStep`（MomentBridgeUITest.swift L14144）——其主体即「定删夹具验媒体层全 miss」、属清理语义。
**保留用户通道**（softRemove 不动）：首页行删除三处（MomentHome L2863/L3320/L3723）、桥 `notes_soft_delete`（MomentBridgeTools L1951，用户代理动作、撤销 toast 即产品语义）、burst-delete 景（L3686/L3753）与 recycle-bin 景（L4393）——两景的被测对象正是用户软删/撤销/回收语义本身。

四维交代（本节）：实时——清扫删除即时落定不变；准确——内部删除不再伪装用户意图（Diag 无假 tap 行、toast 不呈已死撤销）；完整——删除漏斗仍为 commitPendingDeletion 单点（回收/回收账不变）、保护集与验净逻辑不动；可靠——(a) 令时序竞态对全部调用方结构性消失（token + 待呈现目标双守）、(b) 令机器路径永不 arm 呈现（即使定删失败保留登记，也无幽灵 toast）。

## 七、断言账（verify 新增组 [210]，落码后回填实跑）

机制锁（锁机制非锁文本、每项带负对照变异）：
- **CV210-1（R2 观察通道）**：`HomeCardRowView` 结构体存在且持 `@ObservedObject var library`、body 经 liveMemo 现查构造行内容；ListView 列表分支以结构体承载卡行。负对照：摘观察声明 → 恰红此项。
- **CV210-2（R1 签名补全）**：`rowSyncSignature` 构造含封面源键分量（与 syncRowRegistry 呈报同出处派生）。负对照：摘该分量 → 恰红此项。
- **CV210-3（行身份零漂移守卫）**：HomeListRow 结构与 id 形态不变（无内容戳入身份——防后人以 .id 内容键回潮本族）。负对照：身份掺入内容戳 → 恰红此项。
- **UT210-1（(a) 待呈现收起）**：源码锁——`undoToastPendingId` 的记录/清理点齐备、`commitPendingDeletion` 与 `restorePendingDeletion` 均经 `dismissUndoToast(ifTargeting:)` 收起、无残留 `undoToastId == id` 裸判据。负对照：任一调用点退回裸判据 → 恰红。
- **UT210-2（(b) 静默通道）**：`removeSilently` 本体零 `presentUndoToast` 调用、且内部四调用点（sweepFixtures / 场景 sweep / cleanupFixture / purgeStep）均走 removeSilently、无 softRemove 残留；用户通道五点 softRemove 在位。负对照：任一内部点退回 softRemove → 恰红。

既有锁零回退基线（0.9.99）：verify 1131 ✓（组 [65]–[209]）、cargo 324 passed；本批实跑：verify **1132 ✓ / 0 ✗**（组 [65]–[210]，CV210 九项子检全 OK）、cargo **324 passed / 22 套件 / 0 failed**——零回退对账成立。

负对照实证（落码期、本机副本变异）：摘行视图 @ObservedObject → rowview_observe 恰红；摘签名封面分量 → signature_cover_key 恰红；sweepFixtures 退回 softRemove → internal_sites_silent 恰红；commit 判据退回裸形态 → retract_single_point 恰红；removeSilently 掺 presentUndoToast → silent_channel_purity 恰红；恢复后全绿。

冒烟期等强改判四锁（均为本批重构/版本引发的普查计数漂移、机制逐点核对守恒，沿革注已入 verify 本体）：设置页版本串 0.9.99→0.9.100（版本三处一致）；DC120-2 耐久落点 5→6（落盘落点随登记核心迁入 stagePendingDeletion 守恒 + 静默通道 staged 落点新增）；SD141-6 段内 flushNow 2→3（段界现跨登记核心与静默入口，用户两落点守恒）；RB151-1 登记锁改指登记核心段（登记形态逐字不变）；OR206-5 夹具扫标记 softRemove(item)→removeSilently(item)（定删漏斗标记不变）。

## 八、冒烟、出包与判读

- 改动 Swift 文件 build-app2.sh 原参数 primary 真编译（本机 ~/ios-native 工具链）：MomentHome / MomentLibrary / MomentLaunch / MomentBridgeScenarios / MomentBridgeUITest / MomentSettings 六文件**零 error**。
- tree 全量冒烟（Moment-release-09100 硬链接克隆 @ abbd4aca，先 `cargo clean -p moment-web`）：首轮 cargo 一测红——定级为**环境非产品**：`avatar_tests::bomb_package_imports_via_staging` panic 明文 `StorageFull (code 28)`，tree /data 仅剩 1.2G（95%）；按既有口径清理可再生内容（删 0.9.98 旧构建 target /data/home/rel0998-target 2.1G，源码/克隆/钥匙串未动）→ 3.1G，该测单跑即过。二轮冒烟 cargo 全过、FFI 重建、ipa 构建成（14,095,452 B），verify 仅剩 OR206-5 标记一红（上节改判）；改判后 verify 单独重跑 **ALL PASS（1132 ✓、组 [65]–[210]）**，cargo 全量对账另跑实数 324/22/0。二轮与终验间产品源码差异 = 零（两提交间 diff 仅 verify_ios.sh）。
- 出包：Moment-0.9.100.ipa（0.9.100 / build 127）= **14,095,452 B、md5 ffb030479a7f2a496ff4026fe282b064**，前台分片拉回、本地 md5 与远端逐字一致，落盘 `~/workspace/your_files/Moment-0.9.100.ipa`。
- 推 main：abbd4aca（e00809d4 落码 + abbd4aca 版本/改判），远端 main 哈希经 ls-remote 核对与本地 HEAD 逐字一致。
- 判读清单（终判，缺一格即未收官）：
  1. 主线桥跑 `media_content_convergence` **全 11 步一次判完**全绿（第 6 步 cover_newfid register gd + tone ffff00；第 10 步删块后封面顺位跟随；第 11 步定删后全 miss）。
  2. 矩阵销账表逐格：S4/S8 缺口格经场景对应步 + [210] 机制锁双证销账；S4 网格形态登记格以 [210]-2 代码锁销账（真机宽屏手验留用户格）；其余在位格沿既有实证。
  3. 真机手验一格：用户换图后首页封面即时跟随（主线向用户约）。
  4. Diag 四键对账（app 前台时以 diag_search 补查，闭合 §六定因的实证尾）：键 = `UITEST fixture sweep` / `APP home toast present` / `软删落盘` / `备忘已删除（定删）`，对齐 0.9.98 与 0.9.99 两首启窗、同 id 对上即闭合；0.9.100 首启应无同型 toast present 行伴随 sweep。

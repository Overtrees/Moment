# 背景底表移除刷新彻底根治（fix_bg_sheet_remove_stale_r2）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-03）

日期：2026-12-04。基点：release/0.9.115（3124df38），分支 fix/bg-sheet-remove-stale-r2-20261204，落码 3923e5ee。

## 一、通读账（改前功课，红线第 1 条）

### 1. 原设计意图与交互逻辑

背景底表是编辑页的临时配置面：菜单「背景」行开启（唯一写点 `ui.showBgSheet = true`，开启前同拍置 `bgClosing = true` 作自检驱动的抑制旗），表内三组派生决定按钮布局——图片分支（有图：预览条 + 「更换图片」「移除图片」两钮；无图：「选择图片」钮）、8 色点选中态（图在位时图优先、色点不显对勾）、移除区可见性（色/图任一在位才出「移除背景/移除图片」行组）。落值动作全部直达模型单点：选色/移除背景走 `applyBgSheetColor`、选图回程与移除图走 `setBgImage`，写后由宿主背景链即时应用到编辑页背景层。底表自身的高度经内容实测回写（`ui.bgSheetH`）钳制在视口内。115 的形态（`BgSheetView` 独立视图自持 `@ObservedObject editor/ui` + LangStore 观察）是为治 114「派生居宿主 GeometryReader 闭包子面、零自有订阅」而立：呈递工位（`EditorView.bgSheet` 计算属性）在宿主 body 的 `if ui.showBgSheet` 分支内、经 GeometryReader 内容闭包调用工厂呈递本体。

### 2. 呈现链（自上而下，代码对读）

宿主 `EditorView.body` → `if ui.showBgSheet` 分支 → GeometryReader → ZStack（遮罩 + `bgSheet` 工厂）→ `BgSheetView(editor: editor, ui: ui)`。本体根为 ScrollView（色点行/图区/移除区分段），`.frame(height:)` 读 `ui.bgSheetH/ui.viewH`（ui 的发布驱动），内容 `onGeometryChange` 回写 `ui.bgSheetH` 与 `ui.menuPanelFrame`（非 @Published 量测通道）。本体内同树对照：预览层 `MemoBgImageLayer` 自持 `@StateObject` loader、恒活（114/115 两轮实证）。

### 3. 派生读点与求值时机（115 形态，全数在 BgSheetView.body 内直读 editor）

| 派生 | 读点 | 求值时机 |
|---|---|---|
| 色点选中 | `editor.bgColor == hex && editor.bgImageFileId == nil`（行渲染 + 无障碍特征各一处） | body 演算 |
| 图片分支 | `if let bgFid = editor.bgImageFileId`（含预览层 `MemoBgImageLayer(fileId:)`） | body 演算 |
| 移除区可见性 | `editor.bgColor != nil \|\| editor.bgImageFileId != nil` | body 演算 |
| derive 记行 | `logDerive()` 读两值，挂 `onAppear` + `onChange(of: editor.bgImageFileId/bgColor)` 双钩 | 视图更新落定点 |

失效来源只有一条：`@ObservedObject editor` 的对象级失效使本体 body 重演算。ui 的发布（高度回写等）也能触发本体更新，但那与背景两值无关。

### 4. 移除动作写点（proven 无病）

移除钮 → `editor.setBgImage(nil)` 单点（MomentEditorModelHistory.swift）：`pushHistory → bgImageFileId = nil`（赋值前 Diag `EDIT bg image remove fid=-`）→ `scheduleSave`（0.6s 防抖落盘）。模型为纯 `ObservableObject`、两值均 `@Published`、无手动 `objectWillChange`、无第二份状态副本。写点全集仅三处：`setBgImage`、`applyBgSheetColor`、载入赋值。

### 5. 第二次点按相对第一次多改了什么（症状定因的支点）

第一次点按后 `bgImageFileId` 已为 nil；第二次点按调用同一单点 `setBgImage(nil)` —— **同值再赋值**：`@Published` 在 willSet 照常发射一次发布，模型状态零净变化、不产生任何新内容。若断点在渲染/显示段（body 已按新值重演算、树已翻支、只是画面陈旧），同值重发布产出的视图树与前一拍逐值全等、无新内容可供呈现，第二次点按在原理上不可能治愈。真机事实是第二次点按即愈 ⇒ **第一次发布的失效没有被底表派生消费**（body 未按新值重演算），第二次发布到达时派生读到的已是落定的 nil、一次补齐。断点由此收窄在「发布 → 底表派生消费」一段，与写点/模型/渲染段无关。

## 二、定因（证据分级）

| 段 | 结论 | 分级与依据 |
|---|---|---|
| 写点/模型发布 | 无病 | proven——115 同期 Diag 落值行在位、宿主链 BGAPPLY +7ms 收敛（r1 报告实证） |
| 宿主背景链消费（Combine 命令式 sink） | 无病 | proven——同两发布者、同一时窗内即时收敛，是「发布本身可被消费」的同树正对照 |
| 底表派生消费（@ObservedObject 经呈递工位转交） | **断点** | proven（收窄）——§一.5 症状形论证 + 两轮形态对照（114 零自有订阅=永不刷新；115 转交订阅=迟一拍） |
| 微观步（失效为何在该宿主位丢失：if 分支 + GeometryReader 闭包 + 宿主 body 高频重演算下视图值反复重建的交互） | 不单独定罪 | inferred——与 [169]「宿主位失效」定界同级；根治不依赖微观步坐实，只依赖「消费形式换到已验形态」 |

115 前线「订阅归属」定因至此判为**部分成立**：订阅的有无决定了 114→115 的推进（永不→迟一拍），但订阅的**转交形式**仍在同一断点上。本线不在其上叠改，换消费形式本身。

## 三、根治（单点、行为等价）

派生输入收口 `BgSheetMirror`（MomentEditorViewPanels.swift，BgSheetView 前独立类）：

- **喂入与宿主背景链同规**（该链对同两发布者的消费已真机 proven）：`Publishers.Merge(editor.$bgColor, editor.$bgImageFileId)` 订阅，sink 只置合并门、**不在发射内读值**（避 0.9.87「willSet 发射内直读得旧值」前科），跳下一主轮转以模型现值回填镜像、带相等守卫（无净变化不发布）。镜像初值 = 建表时模型现值——开表前变更由初值承接、开表后变更由 sink 承接，无窗。
- **本体改读**：`BgSheetView` 以 `@StateObject` 自持镜像；三派生 + derive 记行 + 预览层 fileId 只读镜像；`editor` 退为普通 `let` 引用（仅作落值动作 `setBgImage` 与预览层 library 的目标，其发布不再驱动派生）。ui 的 `@ObservedObject`、LangStore 观察、呈递工位、度量、动作与关闭编排一字未动。
- **为何不是补丁**：被换掉的是派生输入的**消费形式**（经工位转交的 @ObservedObject → 命令式 sink 喂入 + 自持对象发布，两形态均为本仓已验形态之合）；没有 dismiss 重开、没有手动刷新、没有延时重演算——下一主轮转是 willSet 语义下读落定现值的既定纪律，与已被用户验收为「即时生效」的宿主背景应用同拍，用户感知为同拍。
- **呈报通道**（判读面，非修复件）：`EditorUI.bgSheetPresentedBranch` 非 @Published 量测通道（menuPanelFrame 同纪律），BgSheetView 在 onAppear/镜像变更钩子回写最近所呈分支——通道只有底表视图完成含新派生的更新才能推进，驱动据此分判「派生未达/呈现未随」。

## 四、桥侧收口路径（场景）

新景 `bg_sheet_remove_refresh`（MomentBridgeUITestBgSheet.swift，驱动面 `editor.bgSheet` 挂编辑器根）：open 与菜单背景行同两写、removeImage 与底表移除钮同调模型单点、close 走 beginBgClose 不生效路。步序：夹具图落库 → 开篇置图 → 开底表断言呈报分支 = image（连续两轮稳）→ 同会话第一次移除：≤3s 呈报分支翻 add ∧ 模型已清 ∧ 窗口内 derive 记行 branch=add 落于落值行之后 → 反向恢复翻回 image → 第二次移除同判（防一-shot 侥幸）→ 关表关篇。证据边界（诚实标注）：驱动经同一模型单点、呈报通道只有 body 重演算能推进，故本景证「派生同拍到达并完成呈现更新」；物理点按的命中与投递不在证据面（命中类口径，与既有场景同例），归装机格终判（§七）。

## 五、断言与门禁账（R51）

- **BGS239-1/2/3 随机制改判**（注血统）：-1 订阅归属改判镜像自持 + editor 引用形；-2 读点作用域改判「本体段 editor 两值直读清零（负对照在锁内）+ 模型读点全数收口镜像类」；-3 derive 双钩改挂镜像。
- **新增 [240] BGS240-1/2/3**：镜像喂入纪律（Merge + 下轮转现值回读 + 相等守卫）、呈报通道非发布形 + 本体回写、驱动面 + 场景双登记——与根治同批入静态段随门禁同跑。
- **连带改判**（均注血统）：新景文件入册——构建全遍登记 + 独立 primary 遍 + 链接行，逐文件基数 185→186（约 43 处计数锁同步）、总遍数 187→188（MS218-8）；B25-11 目录增景；DC181 新文件认领（bridge 模块）+ 新面认领（editor 模块 surfaces 增 editor.bgSheet）；BG164-5 含图项改判镜像形、setBgImage 文件集增自检景文件；RA190-2 标锚点 2→3（本景移除前标锚作落序判读）；verify_ios.sh UITESTALL 合读面增新分册（25→26 件）。
- **门禁实测**：verify_ios_static 全绿 **1057 ✓**（基线 1054 + BGS240 新增 3）；合流门 MERGE GATE PASS（head=3923e5ee，工作树干净 + 静态全绿 + 文档门）。
- **真类型检**（tree，构建同款参数 primary 遍，校验副本已清）：MomentEditorViewPanels / MomentEditorView / MomentDiagCoverage / MomentBridgeUITestDriver / MomentBridgeUITestBgSheet 五文件 RC=0、零 error。

## 六、数据四维交代

- **实时性**：变更经 sink 合并门下一主轮转收敛（与宿主背景应用同拍），不靠重开底表/重进页面；场景以 ≤3s 上限 + 连续两轮稳判读（实际收敛量级为一主轮转）。
- **准确性**：镜像回填只读模型落定现值（禁 willSet 发射内直读），相等守卫防陈旧/重复发布；派生只读镜像单源，无第二真值。
- **完整性**：镜像初值种子化 + sink 双路承接，开表前后变更无窗；三派生与 derive 记行读点全数迁移、无残留直读（BGS239-2 锁 + 负对照）。
- **可靠性**：sink 弱引用自/模型、合并门防重入风暴；失败面有 Diag 分判（落值行后无 derive 行 = 喂入段断、derive 已翻而目检不符 = 呈现段断）与呈报通道双判读。

## 七、Diag 对账（待主线补入）

115 真机两次点按的 derive 时序（第一次 remove 后 derive 是否落行、branch 是否已翻 add）由主线在 App 前台窗口拉取补入本线——截至落码时点 App 在后台、桥 app_offline，该证据未到手；本线代码先行不停工（任务书口径）。到手后对账分支：若第一次 remove 后 derive **未落行**——与本线定因（消费段断点）一致，根治对位；若 derive **已落行且 branch=add 而呈现未翻**——断点将改判呈现段，本根治不成立，须即刻升级主线重定因（镜像喂入仍保留为派生输入单源化，但呈现段另立线）。此对账不阻塞本线落码与静态收口，阻塞 116 出包判读。

## 八、装机判读法（116 装机后逐项）

1. **主判读（用户手验）**：任开一篇带自定义背景图的笔记 → 开背景底表 → 点「移除图片」**一次**——按钮布局须当场变回「选择图片」钮（预览条与更换/移除两钮消失），不需第二次点按、不需重开底表。
2. **反向**：同会话内点「选择图片」重选一张图——布局须当场翻回有图态（预览 + 两钮）。
3. **选色路**：点任一色点——选中对勾当场迁移；点「移除背景」——移除区当场消失。三路任一迟一拍即本线未收口，按 §六 Diag 分判回主线。
4. **桥判读（主线执行）**：装机后桥跑场景 `bg_sheet_remove_refresh` 全绿（bgs_flip_first / bgs_derive_after_remove / bgs_flip_back / bgs_flip_second 四断言），并拉 Diag 核单次移除时序：`EDIT bg image remove` → `EDIT bgsheet derive … branch=add`（一拍内、无第二次落值行介入）。

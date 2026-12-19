# P-08 跨栏拖拽落地报告（impl_cross_column_drag_20261203）

> 状态：证据层历史记录——本文形成于其正文所述时点，只作证据回溯，不代表现行口径；现行口径以根目录规范与总索引（docs/DOCS.md）分级为准。（结构治理标注，2026-12-02）
> 结论状态：现行

## 定案与范围

产品审计 P-08 登记的偏离项：原生 independent 双栏模式下拖拽落点被钳制在来源栏内（commitDrag 注释自登记「跨栏拖拽单列一步，未做」），与 Web 既有跨栏行为不一致。本批补齐该步：

- independent 双栏下块可跨栏拖拽，落点判定与 Web `computeTarget` 逐项对齐；
- flow（流式）双栏不跨栏定案不变——主路与回退钳制同以 `twoPaneIndependent` 为门，flow 恒走原 dy 累加路；
- 数据序落盘恒保一刀切：重排后 layout 名单按重排前同一分界数以新序切分重写（F-16 锚维护，EB63-8 锁不动），块的栏归属恒由其新下标与分界的相对位置派生。

## Web 对齐表（editor.js computeTarget / ops.rs op_move_block）

| 面 | Web 口径 | 原生落地 |
|---|---|---|
| 落点判定 | 拾起时缓存全部单元 rect（视口坐标）+ 栏归属；落点 = 指针到各单元 rect 的二维最近距离（含被拖单元自身，命中自身 = 不动） | `DragTargetCore.targetIndex`：拾起时快照各行窗口帧（`.global` 坐标），指针 = 拾起原点 + 双轴位移，同式求最近单元 |
| 前后判定 | 指针 y 与最近单元中点比对（严格小于 = before） | 同式（`py < midY`），中点严界由 XC218-2 行为表锁（py == midY 判后、midY−1 判前） |
| 落点语义 | 文档序插入下标（remove + insert 的终位） | 同语义：`targetIndex` 返回摘除被拖块后名单中的插入位，与 commitDrag 既有 `to` 口径一致 |
| 被拖单元呈现 | 双轴 translate 跟指（lift 补偿 + 指针位移 x/y） | 被拖行 `.offset(x: dragDx, y: dragDy)`（仅 independent 且快照在位时 x 入呈现）；independent 两栏 ScrollView 拖拽期 `scrollClipDisabled` |
| 兄弟让位 | 来源栏 + 目标栏两栏 FLIP 让位 | dragShift 按 (from, to) 文档序区间统一算让位（区间天然跨分界，两栏同式） |
| 落盘 | remove+insert 于文档序；锚按重排前同一分界块数重写 | commitDrag 既有 F-16 段不动，主路/回退路共用 |
| 撤销 | layout 快照随历史回退（Web 探针 B-7 锁） | 原生 pushHistory 机制不变（重排前调用点同位） |

未对齐项（如实登记）：

- 边缘自动滚动：Web 独立栏 64px 带、12px/帧的边缘滚动未移植——原生双栏滚动视图的程序化滚动与拖拽引擎的共存需单独设计，本批不做，留后续立项；
- 跨栏呈现层级：被拖行横移时位于目标栏内容之下（两 ScrollView 兄弟层级所限，`scrollClipDisabled` 只解裁剪不解层级）；插入间隙（兄弟让位）为主要落点反馈，落点本身不受影响；
- 落位回弹：settle 沿用纵轴弹簧（settleDy），横向落位即时归位（新栏渲染位置），无横向弹簧。

## 实现（按作用拆分，无上帝文件新增）

- **新增 `MomentDragTarget.swift`**（纯核心，Double 域、无 UI 依赖）：`DragTargetRect` + `DragTargetCore`（`targetIndex` / `dividerX` / `pointerColumn` / `column(of:boundary:)`）。分界线 x 由快照帧派生（左栏右缘与右栏左缘中点），仅供视觉跟随与打点；落点下标不依赖它（与 Web 的 index 单轨一致）。
- **引擎双轴化（`MomentDrag.swift`）**：`DragPressEngine.Row.onPickup` 携窗口拾起点、`onDrag` 携 (dx, dy) 双轴位移（旧 `startY` 单值并入 `startPoint`）；`DragPressAnchor` 同步签名。拾起/仲裁/并行放开等既有机制一字未动。
- **窗口帧通道（`MomentLibraryTypes.swift` / `MomentEditorBlockRow.swift`）**：BlockState 新增 `winMinX` / `winMinY`（非 Published），行盒 GeometryReader 与 `frameMinX` 同点以 `frame(in: .global)` 回报——editorScroll 命名空间只有左栏有祖先、两栏不可比，跨栏判定必须全行同一坐标系。
- **模型落点单点（`MomentEditorModel.swift` / `MomentEditorModelDragExport.swift`）**：`dragDx`（Published）+ 非 Published 几何会话态（快照帧、ids、指针原点、打点已记值）；`captureDragGeom` 拾起瞬间冻结帧（任一行帧未回报即整快照放弃 + `DRAG geom missing` 记行，回退 dy 路）；`dragTargetIndex()` 为落点单点（快照 ids 与当前块集对账，不符即失效回退），commitDrag 与 dragShift 同源消费；commitDrag 两路分流——主路指针规则（不钳），回退路 = 原 dy 累加 + 栏内钳制（EB63-7 锁守回退形态，沿革注已补）。
- **行面（`MomentEditorBlockRowDrag.swift` / `MomentEditorBlockRow.swift`）**：`dragPickup()` / `dragMove(_:)` 保留为驱动面 wrapper（U68-4 锁形态不变），引擎路走 `dragPickup(at:)` / `dragMove(dx:dy:)`；菜单收起改任一轴 >10px（Web 同式）；`rowDragOffsetX` 横移跟指；行面新增 `dragX` 驱动动作（与引擎路同体）。
- **视图（`MomentEditorViewContent.swift`）**：independent 两栏 ScrollView 拖拽期放行裁剪。

## 诊断（红线第 9 条）

跨栏链四段记行可由 Diag 完整读出：拾起 `DRAG geom captured n= b=`（或 `DRAG geom missing … fallback=dy`）→ 拖动中落点变化 `DRAG target to= col=`（变化才记、防刷屏）→ 落位 `DRAG commit from= to= cross=` → `EDIT drag anchor maintained boundary=`（F-16 既有行）。新文件已登记 DiagCoverage 普查（编辑链 + 桥链各一）。

## 断言与验证

- **verify 新组 [218]（XC218-1..10）**：纯核心在位 + 纯度负对照；**XC218-2 行为表编译实跑**（宿主 swiftc 与内嵌断言体同编：跨栏双向、栏内上下、命中自身不动、中点严界、远端不跨栏瞬移、分界派生/单栏 nil、空集回 from，共 17 断言）；引擎双轴面、窗口帧同点回报、模型单点四件、commitDrag 两路并存、dragShift 区间式 + 回退门并存、呈现接线、桥景注册、构建接线计数（171 遍）。
- **桥景 `drag_cross_column`**（新增 `MomentBridgeUITestDragCross.swift`，B25-11 普查名集 28→29 同步）：强置双栏模型态 + 合成窗口帧（与行盒量测同点字段）驱动行面四入口本体，三段断言——左→右跨栏（块序、layout 一刀切 left++right == 文档序、锚同数、落盘序、trace 四段齐）、右→左跨栏、栏内相邻换位不回归（cross=false、左栏成员集不变）。证据上限如实声明于 grades：识别器投递与真实宽屏呈现不在证据面（recognizer = unknown by construction），归真机 iPad 终判。
- **计数锁同步**：构建遍数随合流演进——本批基底 169→171（两新文件各 +1 primary 遍），合入前 main 又经 P-07（+1 遍）与线A（CI 静态段抽取）合流至 170，本批 rebase 至现行 main（2835abaf）后按合流真值重算为 **172**：verify 内全部功能计数锁（两代合计）统一改判 172、SZ216-2/3 集合对账复跑全过；[218] 因含 swiftc 实跑段（XC218-2）已按线A 抽取器口径登记 TREE 分类（verify_ios_static_extract.py），CI 静态面不误纳。
- **tree 验证**（worktree /data/home/xcol-wt）：基底 52c99d29 版（d01ac09e）先行全量实跑——FFI 静态库 cargo 构建 exit 0 → build-app2.sh 全量构建 exit 0（171 遍 primary 全过 + 链接/签名/打包，含 11 个改动文件的真类型检——期间定点捕获并修复一处 Double→CGPoint 隐式转换）→ **verify_ios.sh 全量 ALL PASS：1153 项 ✓ / 0 红，组 [65]–[218] 全覆盖**（XC218 十项全绿、B25-11 二十九景普查绿、EB63-6/7/8 与 U68-4 旧锁不回归）。合流终态（2835abaf + 本批两笔）另在本机以 CI 同口径跑静态段（verify_ios_static.sh）：850 项 ✓、仓内零红——唯一红 B16-24 为仓外连接器 ALLOWED_TOOLS 未同步 perf 线两新工具（metrics_input_latency / metrics_open_settle，线A 报告已登记「连接器腿在飞态」），与本批改动面无关（本批未动桥工具集、其余五腿全等）。合流终态的 tree 全量复跑见下行。cargo test --workspace 未随跑：本批零 Rust 改动，且 tree /tmp tmpfs 一度被占满致其环境性失败（os error 28、非代码面），Rust 面回归归 CI（合入后 workflow 实跑）。

## 四维交代（数据红线第 7 条）

- 实时性：落点/让位由 @Published dragDx/dragDy 事件驱动，dragShift 与被拖行偏移同帧收敛，不依赖重进页面；
- 准确性：落点只认拾起瞬间冻结的快照帧 + ids 对账守卫（拖拽期间块集变化即整快照失效回退），不读拖拽中被偏移污染的活帧；
- 完整性：落盘仍走既有 remove+insert + F-16 锚同数重写，left++right == 文档序由桥景断言锁；几何会话态在 commit/cancel/行卸载三路同点清零，不跨会话残留；
- 可靠性：帧缺失/快照失效有确定性回落（dy 累加 + 栏内钳制 = 旧行为下限）；全链决策点有 Diag 记行（捕获/缺帧/落点变化/落位/锚维护）。

## 留账

- 桥景装机实跑随下组版（本批合入 main、不单独出包）：装机后跑 `drag_cross_column` + 既有 `drag_pickup_statemachine` 不回归；
- 真机 iPad 终判：真实宽屏下跨栏手感、被拖行跨栏层级观感、边缘自动滚动缺位是否可感——目检后决定是否立项补边缘滚动与层级提升；
- tree 磁盘：本批验证期间 tree 多线并行致磁盘紧张（/tmp tmpfs 2G 一度 100%、/data 一度 96.8%）；本线 worktree 自 /tmp 迁 /data/home 后完成验证，收口时已移除 worktree 与本线临时文件（bundle/日志），构建产物随 worktree 一并回收。

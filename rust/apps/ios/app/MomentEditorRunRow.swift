// ── 游程行（文本层原生化重构 S1/S2/S3）──
// RunRow：行单元的 SwiftUI 外壳——
//   · 顶层游程：RunTextView（成员块）+ 成员逐
//     个 UITest 锚（editor.blockRow 面同口径）；
//   · 列表游程：按嵌套切分逐片 RunTextView +
//     嵌套子 RunRow 递归（与 ListBlockView 的
//     递归/缩进/项间隙逐值同构），宿主块的顶
//     层量测（height/帧）由本行 GeometryReader
//     喂（宿主是顶层拖拽账的单位）；
//   · 拾起呈现：被拖成员 = 段快照浮层（跟手、
//     LiftFrame 同心规格、原位以页面底覆盖保
//     段高）；他行拖拽时整行按 dragShift 同账
//     让位（游程整体在区间内才移）。

import Foundation
import SwiftUI
import UIKit

/// 游程行瞬时呈现态（拾起快照三件）：全仓禁
/// @State（宏插件缺失口径），走 Observable-
/// Object + @StateObject 定案形态。
final class RunRowState: ObservableObject {
    @Published var snapImage: UIImage? = nil
    @Published var snapBox: CGRect = .zero
    @Published var snapFor: String? = nil
    /// 快照浮层当前缩放（件 3c）：捕获拍置 1、
    /// 同轮异步置目标值（= DragLift 单因子），
    /// Image 侧弹簧（与 BlockRow M19 同参）驱动
    /// 1 → 目标的拾起过渡；旧形态 scaleEffect 直
    /// 用目标值、无过渡（与 BlockRow 面手感分叉）。
    @Published var snapScale: CGFloat = 1
    /// 拾起框四边外扩量（DragLift.frameInsets
    /// 派生）：无面段按墨迹界归一留白、有面段
    /// 恒等距；捕获拍与快照同置。
    @Published var snapInsets: EdgeInsets? = nil
    /// 行盒钳制上拍分支（229）：分支变化必记
    /// 行，logOnce 同键回访吞异常拍（228 真
    /// 机收键盘后 clamp2 复临零行）整替。
    var lastRowClampBranch: String? = nil
}

struct RunRow: View {
    // 287 W13：editor 不再观察，行壳失效只经
    // RowSnap 等值差分（见 BlockRow 同注）。
    var editor: EditorModel
    var blocks: [BlockState] = []
    var listHost: BlockState? = nil
    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion
    @ScaledMetric(relativeTo: .callout)
    private var indentBullet: CGFloat = 19
    @ScaledMetric(relativeTo: .callout)
    private var indentOrdered: CGFloat = 22
    @StateObject private var rowState = RunRowState()

    private var snapImage: UIImage? { rowState.snapImage }
    private var snapBox: CGRect { rowState.snapBox }
    private var snapFor: String? { rowState.snapFor }

    private var members: [BlockState] {
        listHost?.itemStates ?? blocks
    }

    var body: some View {
        Group {
            if let host = listHost {
                listBody(host)
            } else {
                runSurface(blocks: blocks, host: nil)
            }
        }
        .offset(y: rowShift)
        .animation(reduceMotion
                       ? nil : DragLift.shiftCurve,
                   value: rowShift)
        .zIndex(isDraggingMember ? 1 : 0)
        .onChange(of: editor.draggingId) { id in
            captureSnapshot(for: id)
        }
        // 几何门开门拍（滚动优化 A）：成员窗帧
        // 以活 textView 段盒 convert 现取刷新，
        // 供跨栏快照/拾起原点消费；平时零回报。
        .onChange(of: editor.rowGeometryLive) { live in
            if live { refreshMemberWinFrames() }
        }
        .onDisappear {
            if let did = editor.draggingId,
               members.contains(where: { $0.id == did }) {
                editor.clearDragState(for: did)
            }
        }
        .simultaneousGesture(
            TapGesture().onEnded {
                editor.noteRowTap(
                    listHost?.id ?? blocks.first?.id ?? "")
            })
    }

    // ── 顶层/切片游程面 ────────────────────────

    private func runSurface(blocks slice: [BlockState],
                            host: BlockState?)
        -> some View {
        ZStack(alignment: .topLeading) {
            RunTextView(
                blocks: slice, listHost: host,
                editor: editor,
                onChange: { editor.scheduleSave() },
                reduceMotion: reduceMotion)
            // 溢出裁切（284）：冻结帧瞬时矮于
            // 内容时字形不越帧压盖下方卡面；
            // 折行拍真量测保帧高 ≥ 内容高，
            // 本裁切只作瞬时安全网。
            .clipped()
            // 按压充能长条已去除（用户 2026-12-15
            // 裁定）：pressingId 孤儿时半透明长条
            // 包裹整行、续打溢出后跳动包裹——游程
            // 段不再呈现充能面，拾起反馈归快照浮
            // 层+触感，BlockRow 亮度面不变。
            // 原位覆盖（拾起期）：被拖段原位以页面
            // 底覆盖、段高保留（快照浮层专责呈现）。
            if let did = editor.draggingId,
               slice.contains(where: { $0.id == did }),
               snapFor == did {
                Rectangle()
                    .fill(T.bg)
                    .frame(width: snapBox.width,
                           height: snapBox.height)
                    .offset(y: snapBox.minY)
                    .allowsHitTesting(false)
            }
            // 段快照浮层（跟手）：LiftFrame 同心规
            // 格（面 ⊕ 4、半径 = 面半径 + 4）由
            // LiftFrame 构件按面半径挂框。
            if let did = editor.draggingId,
               slice.contains(where: { $0.id == did }),
               let img = snapImage, snapFor == did {
                // resizable（fix_run_decor_todo_
                // hashtag）：无此修饰时 Image 按图
                // 固有 pt 尺寸居中绘制、与 snapBox
                // 帧脱钩（捕获 scale/尺寸任一漂移
                // 即错位呈现）——显式拉伸到段盒帧、
                // 呈现尺寸单点归 snapBox。
                Image(uiImage: img)
                    .resizable()
                    .frame(width: snapBox.width,
                           height: snapBox.height)
                    // 玻璃板恒在内容之下（fix_run_
                    // present_residuals_20261205
                    // F-5）：Web .mn-lifted::
                    // before 为 z-index:-1、Block-
                    // Row 同构件挂背景层——旧形态
                    // 把 LiftFrame 挂覆盖层、
                    // GlassCompositeFace 的面纱+
                    // 罩层罩在快照字形之上（拾起
                    // 文字被玻璃板盖住，用户实
                    // 报）。
                    .background {
                        LiftFrame(
                            faceRadius:
                                faceRadius(for: did),
                            insets: rowState.snapInsets,
                            radiusOverride:
                                faceRadius(for: did) == 0
                                ? DragLift.previewRadius
                                : nil)
                    }
                    // 等比缩放（件 3b，整替旧双轴
                    // scaleEffect）：快照是位图、双
                    // 轴异因子（宽 ≈0.977 / 高被
                    // 0.9 钳）令字形相对压扁 ≈8%
                    // （装机判读「框里文本变矮」）
                    // ——单因子（= 高向因子、即双轴
                    // 之小者）令纵横比恒等、行高与
                    // 字宽同率缩放、内部度量与源逐
                    // 值同比例。动画弹簧与 BlockRow
                    // M19 同参（件 3c）。
                    .scaleEffect(rowState.snapScale)
                    .animation(reduceMotion
                                   ? nil
                                   : DragLift.liftSpring,
                               value: rowState.snapScale)
                    .offset(x: floatOffsetX
                                + editor.dragLiftComp.x,
                            y: snapBox.minY
                                + editor.dragDy
                                + editor.dragLiftComp.y)
                    .allowsHitTesting(false)
            }
        }
        // 整游程皆空段呈现钳制（225 整替）：
        // 旧行盒定高落焦 24/非焦 2 双真值——组
        // 字期模型文本冻结恒空，marked 增至多行
        // 时系统量测高（224）被 24pt 行盒居中溢
        // 出上下，首行盖上方卡块且随行数上顶
        // （真机四行 marked 首行压卡底实证）。
        // 钳制只归非编辑呈现（与段样式 clampE
        // 同口径单真值）：成员持焦/编辑中恒无定
        // 高、认系统布局向下生长；非编辑空段定
        // 高 2 兑现留白钳制（2026-12-10 量测）。
        // 顶锚（229）：钳制高内内容恒贴顶向下
        // 溢出，居中溢出上顶盖上方块结构性不
        // 可能（收键盘后 marked 残留形态）。
        .frame(height: emptyRowClamp(slice),
               alignment: .top)
        .background {
            // 成员 UITest 锚（editor.blockRow 面）：
            // 一宿主多条目注册（与 BlockRow 同
            // id/kind、状态口径见 anchorEntry）。
            // 旧形逐成员一 0 尺寸锚：生产桩亦各
            // 建一 UIView，长游程成员数即常驻视
            // 图数、随滚动内容层树逐帧遍历（滚
            // 动结构线合并，行为等价：条目集/动
            // 作/状态逐成员不变，frame 只作在位
            // 标记改认整行帧）。
            UITestAnchorMulti {
                slice.map { anchorEntry(for: $0) }
            }
        }
    }

    /// 空游程行盒钳制单点（225/229）：钳制只
    /// 归真空呈现——模型全空且呈现存储亦空
    /// 且无成员持焦/编辑中才定高 2。225 谓词
    /// 只认会话：收键盘/退卡编辑后会话清而
    /// marked 残留存储（模型恒空、重载门组字
    /// 挡回），钳制复临、171pt 内容居中溢出
    /// 上顶盖卡（228 真机照片行盒中心账：
    /// 溢出上 84.5、行盒顶在卡底下约 21、
    /// 首行入卡约 63pt 逐值合）。呈现内容是
    /// 钳制真值，会话只是其一信号。决策行在
    /// 分叉点带输入真值（R53），分支变化必
    /// 记行（logOnce 同键回访吞拍整替）。
    private func emptyRowClamp(
        _ slice: [BlockState]) -> CGFloat? {
        guard slice.allSatisfy({
            $0.type == "paragraph" && $0.text.isEmpty
        }) else { return nil }
        let inSession = slice.contains(where: {
            $0.id == editor.focusBlockId
                || $0.id == editor.editingBlockId
        })
        let tv = slice.first.flatMap {
            editor.tvForBlock($0.id)
        }
        let storageLen = tv?.textStorage.length ?? 0
        let marked = tv?.markedTextRange != nil
        let presented = storageLen > 0 || marked
        let branch = (inSession || presented)
            ? "system" : "clamp2"
        if rowState.lastRowClampBranch != branch {
            rowState.lastRowClampBranch = branch
            DiagLog.shared.log(.info,
                "EDIT run rowclamp "
                + "seg=\(slice.first?.id ?? "-") "
                + "branch=\(branch) "
                + "focus=\(editor.focusBlockId ?? "nil") "
                + "edit=\(editor.editingBlockId ?? "nil") "
                + "storage=\(storageLen) "
                + "marked=\(marked ? 1 : 0) "
                + "src=editor-run")
        }
        return branch == "system" ? nil : 2
    }

    /// 拾起面半径：有编辑面段（真型引用/
    /// callout 与 MD 代码/公式/引用/callout
    /// 源码段，RunStyle.editFace 单源）恒
    /// mdFaceRadius，余 0（纯文本面）。旧型表
    /// 只认 quote/callout，空代码骨架段被当无
    /// 面段：充能带满宽灰框罩住窄面、拾起框
    /// 墨迹归一错位（2026-12-10 真机圈红）。
    private func faceRadius(for id: String)
        -> CGFloat {
        guard let b = members.first(
            where: { $0.id == id }) else { return 0 }
        return RunStyle.editFace(b) != nil
            ? T.mdFaceRadius : 0
    }

    /// 跨栏横移（P-08，BlockRow.rowDragOffsetX
    /// 同条件）：仅 independent + 几何快照在位
    /// 时被拖段跟指横移。
    private var floatOffsetX: CGFloat {
        if editor.draggingId != nil,
           editor.columnsActive,
           editor.twoPaneIndependent,
           editor.dragGeomActive {
            return editor.dragDx
        }
        return 0
    }

    private var isDraggingMember: Bool {
        guard let did = editor.draggingId else {
            return false
        }
        return members.contains(where: { $0.id == did })
    }

    /// 整行让位（兄弟行口径）：被拖块在本行外
    /// 时，按 BlockRow.dragShift 的区间账以行
    /// 为单位求值——快照路：本行成员全数落在
    /// 让位区间内才整行移；回退路：以行首成员
    /// 下标代入 dy 累加路（呈现近似、落位由
    /// commitDrag 的实测账定夺）。
    private var rowShift: CGFloat {
        guard let did = editor.draggingId,
              !isDraggingMember,
              let from = editor.blocks.firstIndex(
                  where: { $0.id == did }),
              let anchorBlock = listHost ?? blocks.first,
              let me = editor.blocks.firstIndex(
                  where: { $0.id == anchorBlock.id })
        else { return 0 }
        let gap: CGFloat = 6
        let dragH = (editor.blocks[from].height > 0
            ? editor.blocks[from].height : 40) + gap
        if editor.columnsActive,
           editor.twoPaneIndependent,
           let to = editor.dragTargetIndex() {
            if to == from { return 0 }
            // 行成员顶层下标集（列表行 = 宿主单
            // 位；游程行 = 成员连续区间）。
            let myIdx: [Int]
            if listHost != nil {
                myIdx = [me]
            } else {
                myIdx = blocks.compactMap { b in
                    editor.blocks.firstIndex(
                        where: { $0.id == b.id })
                }
            }
            guard !myIdx.isEmpty else { return 0 }
            if to > from {
                return myIdx.allSatisfy {
                    $0 > from && $0 <= to
                } ? -dragH : 0
            }
            return myIdx.allSatisfy {
                $0 < from && $0 >= to
            } ? dragH : 0
        }
        if editor.columnsActive,
           editor.twoPaneIndependent,
           editor.blocks.count > 1 {
            let b = editor.columnBoundaryIndex
            if (from < b) != (me < b) { return 0 }
        }
        func h(_ i: Int) -> CGFloat {
            (editor.blocks[i].height > 0
                ? editor.blocks[i].height : 40) + gap
        }
        let dy = editor.dragDy
        if dy > 0, me > from {
            var acc: CGFloat = 0
            var j = from
            while j + 1 <= me {
                let step = h(j + 1)
                if dy > acc + step / 2 {
                    acc += step
                    j += 1
                } else { break }
            }
            return j >= me ? -dragH : 0
        }
        if dy < 0, me < from {
            var acc: CGFloat = 0
            var j = from
            while j - 1 >= me {
                let step = h(j - 1)
                if -dy > acc + step / 2 {
                    acc += step
                    j -= 1
                } else { break }
            }
            return j <= me ? dragH : 0
        }
        return 0
    }

    /// 拾起瞬间捕获被拖段快照（经其游程协调器
    /// 的量测面）；非本行成员则清。
    private func captureSnapshot(for id: String?) {
        guard let id,
              members.contains(where: { $0.id == id }),
              let tv = editor.tvForBlock(id),
              let rc = tv.delegate as? RunCoordinator,
              let snap = rc.snapshot(forBlockId: id)
        else {
            // 成员拾起却无快照（段盒未量到）：记
            // 行留账（fix_run_decor_todo_
            // hashtag）——浮层/原位覆盖双双不出的
            // 非事件须可读出断点。
            if let id,
               members.contains(where: { $0.id == id }) {
                DiagLog.shared.log(.warn,
                    "EDIT drag snap \(id) ok=0")
            }
            if rowState.snapFor != nil
                && editor.draggingId == nil {
                rowState.snapFor = nil
                rowState.snapImage = nil
                rowState.snapScale = 1
            }
            return
        }
        // 内容断言（fix_run_decor_carrier_
        // 20261205，R51 锁形态）：墨量（采样非
        // 透明像素）达阈才算捕获成功——尺寸对
        // 内容空（两代重放原语的假成功形态）记
        // ok=0 why=blank 且不设浮层（原位段保
        // 持可见、不被空浮层覆盖）。
        guard snap.ink >= 20 else {
            DiagLog.shared.log(.warn,
                "EDIT drag snap \(id) ok=0 "
                + "why=blank px=\(snap.ink) "
                + "box=\(Int(snap.box.width))x"
                + "\(Int(snap.box.height))")
            return
        }
        rowState.snapImage = snap.image
        rowState.snapBox = snap.box
        rowState.snapFor = id
        // 留白归一（无面段）：墨迹界 → 框四边外
        // 扩量；有面段（引用/callout）墨迹含面
        // 本体、恒等距外扩不归一。
        rowState.snapInsets = faceRadius(for: id) == 0
            ? DragLift.frameInsets(
                ink: snap.inkRect, box: snap.box.size)
            : nil
        // 缩放过渡起拍（件 3c）：本拍以 1 落图、
        // 同轮异步置目标因子——Image 的 .animation
        // (value: snapScale) 以 M19 同参弹簧补间
        // 1 → 目标（减弱动态效果时修饰器已降级、
        // 赋值即终值、无可见跳变外的时间差）。
        rowState.snapScale = 1
        // 单因子双轴之小者（任务31 与 BlockRow
        // 同单点）：窄面（收宽引用/callout）宽
        // 因子更小时以宽为准，纵横比恒等。
        let target = DragLift.uniformScale(
            width: snap.box.width,
            height: snap.box.height)
        DispatchQueue.main.async {
            rowState.snapScale = target
        }
        // 捕获账（盒/图双尺寸 + 墨量，fix_run_
        // decor_carrier 改判）：装机判读以两值
        // 相等 + px 达量定捕获面收敛。
        DiagLog.shared.log(.trace,
            "EDIT drag snap \(id) ok=1 "
            + "box=\(Int(snap.box.width))x"
            + "\(Int(snap.box.height)) img="
            + "\(Int(snap.image.size.width))x"
            + "\(Int(snap.image.size.height)) "
            + "px=\(snap.ink)")
    }

    // ── 列表游程 ───────────────────────────────

    /// 列表行：宿主量测回报（顶层拖拽账的单位
    /// = 宿主块）+ 按嵌套切分的逐片游程。
    private func listBody(_ host: BlockState)
        -> some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(listPieces(host), id: \.key) { piece in
                switch piece {
                case .items(_, let slice):
                    runSurface(blocks: slice, host: host)
                case .nested(_, let item):
                    if let nl = item.nestedList {
                        RunRow(editor: editor,
                               listHost: nl)
                            .padding(.leading,
                                     nl.type
                                        == "numbered-list"
                                        ? indentOrdered
                                        : indentBullet)
                    }
                }
            }
        }
        .background(GeometryReader { geo in
            // 宿主行盒量测（BlockRow 的 Geometry-
            // Reader 回报同口径、对象换宿主块）。
            Color.clear
                .onAppear {
                    feedHostMetrics(host, geo: geo)
                }
                .onChange(of: geo.size.height) { _ in
                    feedHostMetrics(host, geo: geo)
                }
                .onChange(of: geo.size.width) { _ in
                    feedHostMetrics(host, geo: geo)
                }
                .onGeometryChange(
                    for: CGFloat.self) { g in
                    editor.rowGeometryLive
                        ? g.frame(in: .named(
                            "editorScroll")).minY
                            + g.frame(in: .global).minY
                        : 0
                } action: { _ in
                    if editor.rowGeometryLive {
                        feedHostMetrics(host, geo: geo)
                    }
                }
                .onChange(of: editor.rowGeometryLive) {
                    live in
                    if live {
                        feedHostMetrics(host, geo: geo)
                        editor.noteGeometryRefreshed(
                            id: host.id)
                    }
                }
        })
    }

    /// 成员窗帧现取（几何门开门拍）：段盒经活
    /// textView convert 到窗口系，与 RunLayout
    /// 布局喂入同口径；无活视图成员保持旧值
    /// （合成帧驱动面不被覆盖）。
    private func refreshMemberWinFrames() {
        for m in members {
            guard let tv = editor.tvForBlock(m.id),
                  let rc = tv.delegate
                    as? RunCoordinator,
                  let box = rc.segmentBoxes[m.id]
            else { continue }
            let w = tv.convert(
                CGRect(x: 0, y: box.top,
                       width: tv.bounds.width,
                       height: box.height),
                to: nil)
            m.winMinX = w.minX
            m.winMinY = w.minY
            editor.noteGeometryRefreshed(id: m.id)
        }
    }

    private func feedHostMetrics(
        _ host: BlockState, geo: GeometryProxy) {
        let geoStamp = ScrollPerfBuckets.stamp()
        defer {
            ScrollPerfBuckets.addStamp(
                "geoDispatch", since: geoStamp)
        }
        // 同值不发布：本面由帧位 onChange 每滚动
        // 帧触发，height 是 @Published——同值写
        // 亦发射、连带观察者重演算（fix_ios_
        // scroll_jank_press_state）。其余量测字段
        // 非 Published，照常刷新。
        if host.height != geo.size.height {
            host.height = geo.size.height
        }
        host.rowW = geo.size.width
        host.rowMeasured = true
        // 内容坐标单系（线E F4，同 BlockRow）。
        host.frameMinY = geo.frame(
            in: .named("editorContent")).minY
        host.frameMinX = geo.frame(
            in: .named("editorContent")).minX
        host.winMinX = geo.frame(in: .global).minX
        host.winMinY = geo.frame(in: .global).minY
        host.faceMinX = host.frameMinX
        host.faceMinY = host.frameMinY
        host.faceW = geo.size.width
        host.faceH = geo.size.height
        host.faceRadius = 0
    }

    /// 列表切分（嵌套断游程）：切片规则经
    /// RunFormation.listSlices 单点（fix_run_
    /// present_residuals_20261205 F-1，本面只
    /// 做呈现拼装）——切片序间插嵌套子行（携
    /// 嵌套的项恒为其片末项、嵌套行紧随该
    /// 片），与 ListBlockView 的逐项递归呈现
    /// 同序（项 → 其嵌套 → 次项）。
    private enum ListPiece {
        case items(BlockState, [BlockState])
        case nested(BlockState, BlockState)
        var key: String {
            switch self {
            case .items(let host, let slice):
                return "li-\(host.id)-"
                    + (slice.first?.id ?? "")
            case .nested(let host, let item):
                return "ln-\(host.id)-\(item.id)"
            }
        }
    }

    private func listPieces(
        _ host: BlockState) -> [ListPiece] {
        var out: [ListPiece] = []
        let slices = RunFormation.listSlices(
            host: host)
        var si = 0
        for item in host.itemStates
        where item.nestedList != nil {
            // 携嵌套项的片按项序与嵌套项一一对
            // 应（listSlices 构造：该项恒为片
            // 末）——先出该片、再出嵌套行。
            guard si < slices.count else { break }
            out.append(.items(host, slices[si]))
            si += 1
            out.append(.nested(host, item))
        }
        if si < slices.count {
            out.append(.items(host, slices[si]))
        }
        return out
    }

    // ── UITest 锚 ──────────────────────────────

    /// 成员锚条目（editor.blockRow 面）：动作走
    /// EditorModel 拖拽核心（与 BlockRow 四入口
    /// 同单点）；状态口径与 BlockRow 同名同源
    /// （branch 走同式派生、faceRadius 读量测回
    /// 写值）。
    private func anchorEntry(for block: BlockState)
        -> UITestSurfaceEntry {
        UITestSurfaceEntry(
            id: "editor.blockRow",
            kind: "block",
            instance: block.id,
            actions: [
                "pickup": { _ in
                    editor.dragPickupCore(
                        block: block, at: nil)
                },
                "drag": { d in
                    editor.dragMoveCore(
                        block: block,
                        dx: editor.dragDx,
                        dy: CGFloat(d ?? 0))
                },
                "dragX": { d in
                    editor.dragMoveCore(
                        block: block,
                        dx: CGFloat(d ?? 0),
                        dy: editor.dragDy)
                },
                "drop": { _ in
                    editor.dragDropCore(
                        block: block,
                        reduceMotion: reduceMotion)
                },
                "cancel": { _ in
                    editor.clearDragState(for: block.id)
                },
                "tap": { _ in
                    editor.noteRowTap(block.id)
                },
                "beginMdEdit": { _ in
                    editor.beginMdEdit(block)
                },
                // below 点按驱动同体（桥景增补
                // 件，audit_md_menu_census_
                // 20261205）：与 BlockRow 锚同
                // 名同体——同面两锚动作集须齐
                // （旧形缺此键、经本锚命中时可
                // 选链静默落空，RD255-1 锁齐）。
                "tapBelow": { _ in
                    editor.focusBelowMd(block)
                },
            ],
            state: [
                "type": { block.type },
                "branch": { branchOf(block) },
                "math": {
                    editor.mdMathSurfaceState(for: block)
                },
                "display": {
                    editor.mdDisplaySurfaceState(
                        for: block)
                },
                "video": {
                    editor.videoSurfaceState(for: block)
                },
                "dragging": {
                    editor.draggingId == block.id
                        ? "true" : "false"
                },
                "dragOffset": {
                    "\(editor.draggingId == block.id ? editor.dragDy : 0)"
                },
                "menuShown": {
                    editor.cardMenuBlockId == block.id
                        ? "true" : "false"
                },
                "faceRadius": { "\(block.faceRadius)" },
                "editStroke": {
                    editor.isCardEditing(block.id)
                        ? "on" : "off"
                },
                "editRadius": {
                    editor.isCardEditing(block.id)
                        ? "\(EditStroke.radius(face: faceRadius(for: block.id)))"
                        : ""
                },
            ])
    }

    /// MD 分支派生（BlockRow.mdBranch 同式）：
    /// 游程成员段落恒非 MD（R-1 分型），求值同
    /// 源保读数可比。
    private func branchOf(_ block: BlockState)
        -> String {
        editor.mdBranch(for: block)
    }
}

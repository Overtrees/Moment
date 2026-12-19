// ── 首页网格卡左滑揭示面（线 V SZ216 体量拆分
// 自 MomentHomeMultiSelect.swift 迁出；Multi-
// GridCardTail 修饰器本体仍在原文件转调本面）──
import Foundation
import SwiftUI
import UIKit

/// 网格卡左滑揭示状态（单卡一份，注册表
/// 在 MultiSelectStore，Face 呈现与
/// GridPanBridge 拖拽驱动同读一份）：拖拽
/// 位移/揭示态/定轴标记/吸附起时（动画时
/// 长量测）。吸附与收起逻辑单点在本类，
/// Face 与桥共用，不双写。
final class GridCardSwipeState: ObservableObject {
    @Published var dragX: CGFloat = 0
    @Published var revealed = false
    var axisLogged = false
    var snapStart: Date?

    /// 揭示宽（双钮 74×2，与原生单钮同值）。
    static let revealW: CGFloat = 148
    /// 吸附弹簧（原生量级约 0.3s、不过冲）。
    static var snapAnim: Animation {
        .spring(response: 0.32,
                dampingFraction: 0.88)
    }

    private func logSettled(id: String) {
        guard let t0 = snapStart else { return }
        snapStart = nil
        let ms = Int(Date().timeIntervalSince(t0)
                     * 1000)
        DiagLog.shared.log(.info,
            "HOME grid swipe settled id=\(id)"
            + " ms=\(ms) src=grid")
    }

    /// 收起单点（钮动作/点按他处/滚动/互斥
    /// 同出此点）：同步复位定轴标记，动画收
    /// 起并记 close/settled 决策行。
    func closeReveal(store: MultiSelectStore,
                     id: String) {
        axisLogged = false
        guard revealed || dragX != 0 else { return }
        if store.gridRevealId == id {
            store.gridRevealId = nil
        }
        snapStart = Date()
        withAnimation(Self.snapAnim) {
            revealed = false
            dragX = 0
        } completion: {
            self.logSettled(id: id)
        }
        DiagLog.shared.log(.info,
            "HOME grid swipe close id=\(id)"
            + " src=grid")
    }

    /// 横向拖拽定轴（桥 shouldBegin 横向占
    /// 优时调用）：L1 决策行每拖拽至多一行。
    func beginHorizontalDrag(id: String) {
        guard !axisLogged else { return }
        axisLogged = true
        DiagLog.shared.log(.info,
            "HOME grid swipe axis=1"
            + " id=\(id) src=grid")
    }

    /// 橡皮筋：揭示宽内 1:1 跟指，超出按
    /// 0.35 阻尼衰减、钳在揭示宽外 48 内
    /// （原生 overscroll 曲线同型）。
    private func rubber(_ raw: CGFloat) -> CGFloat {
        if raw >= -Self.revealW {
            return min(0, raw)
        }
        return max(-Self.revealW - 48,
                   -Self.revealW
                   + (raw + Self.revealW) * 0.35)
    }

    func applyDrag(dx: CGFloat) {
        let base: CGFloat = revealed
            ? -Self.revealW : 0
        dragX = rubber(base + dx)
    }

    /// 拖拽落点吸附：预测终点过揭示宽半即
    /// 开（位移过半与 flick 速度同入预测量，
    /// 原生同口径）；未过半走收起单点。
    func endDrag(predictedDx: CGFloat,
                 store: MultiSelectStore,
                 id: String) {
        axisLogged = false
        let base: CGFloat = revealed
            ? -Self.revealW : 0
        let predicted = base + predictedDx
        let open = predicted < -Self.revealW / 2
        snapStart = Date()
        if open {
            store.gridRevealId = id
            withAnimation(Self.snapAnim) {
                revealed = true
                dragX = -Self.revealW
            } completion: {
                self.logSettled(id: id)
            }
            DiagLog.shared.log(.info,
                "HOME grid swipe open"
                + " id=\(id)"
                + " w=\(Int(Self.revealW))"
                + " src=grid")
        } else {
            closeReveal(store: store, id: id)
        }
    }
}

struct MultiGridCardFace<Content: View>: View {
    let memo: MemoItem
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject var store: MultiSelectStore
    let expand: (() -> Void)?
    let onOpen: () -> Void
    let onPin: () -> Void
    let onDelete: () -> Void
    /// 左滑状态由注册表单点持有（桥驱动与
    /// 本面呈现同读一份）。
    @ObservedObject var swipe: GridCardSwipeState
    @ViewBuilder let content: () -> Content

    private var revealW: CGFloat {
        GridCardSwipeState.revealW
    }

    private var shownW: CGFloat {
        min(revealW, max(0, -swipe.dragX))
    }

    private func closeReveal() {
        swipe.closeReveal(store: store,
                          id: memo.id)
    }

    var body: some View {
        ZStack(alignment: .trailing) {
            HStack(spacing: 0) {
                swipeButton(
                    title: memo.pinned
                        ? Lang.t("action.unpin")
                        : Lang.t("action.pin"),
                    icon: memo.pinned
                        ? Icons.pinSlash : Icons.pin,
                    color: .orange) {
                    closeReveal()
                    onPin()
                }
                swipeButton(
                    title: Lang.t("action.delete"),
                    icon: Icons.trash,
                    color: T.danger) {
                    closeReveal()
                    onDelete()
                }
            }
            .frame(width: shownW)
            .clipShape(RoundedRectangle(
                cornerRadius: Radius.grid))
            // 揭示未开时钮不入辅助功能树（卡面覆
            // 盖）；等价动作经卡面
            // accessibilityActions 承担。
            .accessibilityHidden(shownW == 0)
            card
                .offset(x: swipe.dragX)
        }
        // 卡面左移按格界裁剪（原生 List 单元
        // 同口径）：不溢出格外、不压相邻卡；
        // 内容卡无投影，裁剪不损卡面。
        .clipShape(RoundedRectangle(
            cornerRadius: Radius.grid))
        // 拖拽仲裁归 GridPanBridge（UIKit 显式
        // 失败关系：纵滚 pan 认横向 pan 失败
        // 才开始、横向占优横向 pan 捕获揭示）；
        // 本面只呈现状态与点按/长按。
        .onChange(of: store.active) { _, _ in
            closeReveal()
        }
        .onChange(of: store.gridRevealId) { _, new in
            if new != memo.id {
                closeReveal()
            }
        }
    }

    private var card: some View {
        content()
            .contentShape(Rectangle())
            .onTapGesture {
                if store.gridRevealId != nil {
                    // 点按他处收起（原生同行为）：
                    // 任一卡揭示开时点按只收起、
                    // 不打开/不勾选。
                    store.gridRevealId = nil
                    closeReveal()
                } else if store.active {
                    store.toggleFromRow(id: memo.id)
                } else if let expand {
                    expand()
                } else {
                    onOpen()
                }
            }
            .onLongPressGesture(
                minimumDuration: 0.45,
                maximumDistance: 12) {
                if !store.active {
                    store.enterFromRow(id: memo.id)
                }
            } onPressingChanged: { pressing in
                if !store.active {
                    store.pressingId = pressing
                        ? memo.id : nil
                }
            }
            // 选中高亮挂卡面形状层（Selection-
            // Tint 单点、方卡半径 grid 与卡面
            // glassCard 同值；旧裸 Color 矩形底
            // 已退役，见 MultiListRowTail 同注）。
            .selectionTint(
                store.selection.contains(memo.id),
                radius: Radius.grid)
            // 勾选框改位让位（同 MultiListRowTail
            // 口径）：卡本体左内缩 32、右缘不动，
            // 勾选框居让位带内垂直居中；同弹簧。
            .padding(.leading, store.active ? 32 : 0)
            .overlay(alignment: .leading) {
                if store.active {
                    MultiCheckCircle(
                        selected: store.selection
                            .contains(memo.id))
                        .accessibilityHidden(true)
                }
            }
            .scaleEffect(
                store.pressingId == memo.id ? 0.98 : 1)
            .animation(.spring(response: 0.22,
                               dampingFraction: 0.8),
                       value: store.pressingId)
            .animation(.spring(response: 0.22,
                               dampingFraction: 0.8),
                       value: store.selection)
            .animation(.spring(response: 0.22,
                               dampingFraction: 0.8),
                       value: store.active)
            .accessibilityActions {
                Button {
                    onPin()
                } label: {
                    Text(memo.pinned
                         ? Lang.t("action.unpin")
                         : Lang.t("action.pin"))
                }
                Button(role: .destructive) {
                    onDelete()
                } label: {
                    Text(Lang.t("action.delete"))
                }
                if !store.active {
                    Button {
                        store.enterFromRow(
                            id: memo.id)
                    } label: {
                        Text(Lang.t(
                            "list.multi_select"))
                    }
                }
            }
    }

    private func swipeButton(
        title: String, icon: String,
        color: Color,
        action: @escaping () -> Void) -> some View {
        let w = shownW / 2
        let iconP = min(1, max(0, w / 24))
        let labelP = min(1, max(0, (w - 28) / 24))
        return Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(FontFactory.font(
                        size: 17, weight: .bold))
                    .opacity(iconP)
                    .accessibilityHidden(true)
                Text(title)
                    .font(FontFactory.font(
                        size: 13, weight: .regular))
                    .opacity(labelP)
                    .lineLimit(1)
            }
            .foregroundStyle(T.onAccent)
            .frame(width: w)
            .frame(maxHeight: .infinity)
            .background(color)
            .clipped()
        }
        .buttonStyle(.plain)
        // 钮名显式单点：图标+文字组合标签会拼
        // 入符号名，辅助功能与景判读均认纯标题。
        .accessibilityLabel(title)
        .disabled(shownW < revealW - 1)
    }

}

/// 网格滚动仲裁桥（线 V 根治）：SwiftUI 手势
/// 仲裁下卡面 DragGesture 识别即令 ScrollView
/// 纵滚 pan 失败、ScrollView 点按识别器令纵
/// 滚 pan 永不开始（判别景实证 pan=failed/
/// possible、List 原生 pan 正常）。本桥以
/// UIKit 显式失败关系整替仲裁：横向 pan 只
/// 在卡面起手且横向占优时开始，纵滚 pan 认
/// 横向 pan 失败才开始（纵向拖拽横向 pan
/// 失败、纵滚照常）；点按识别器认纵滚 pan
/// 与横向 pan 失败才触发（静止点按才收起，
/// 拖拽不误触）。卡面点按/长按仍走 SwiftUI
/// （移动即失败、与纵滚原生共存同口径）。
struct GridPanBridge: UIViewRepresentable {
    var store: MultiSelectStore
    var frames: () -> [String: CGRect]
    var isGrid: () -> Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(store: store, frames: frames,
                    isGrid: isGrid)
    }

    func makeUIView(context: Context) -> BridgeView {
        let v = BridgeView()
        v.isUserInteractionEnabled = false
        v.coordinator = context.coordinator
        return v
    }

    func updateUIView(_ v: BridgeView,
                      context: Context) {
        context.coordinator.store = store
        context.coordinator.frames = frames
        v.coordinator = context.coordinator
        v.tryInstall()
    }

    final class BridgeView: UIView {
        weak var coordinator: Coordinator?
        private weak var installedSV: UIScrollView?
        /// 入树等待登记（与 HomeScrollProbe 同
        /// 式）：滚动视图未落定或形态切换重建
        /// 时逐帧复查，达成即安装——安装时机不
        /// 依赖 SwiftUI 更新节拍。
        private var treeWait: ViewTreeWait.Token?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            if window == nil {
                installedSV = nil
                if let t = treeWait {
                    ViewTreeWait.shared.cancel(t)
                    treeWait = nil
                }
            } else {
                tryInstall()
            }
        }

        func tryInstall() {
            guard window != nil,
                  let coordinator,
                  let root = owningRootView()
            else { return }
            // 识别器挂宿主视图（入窗即装、恒在
            // 命中链上），滚动视图只作纵滚 pan
            // 失败关系绑定对象、重建时重绑——
            // 收触不依赖滚动视图落定时机。
            coordinator.install(on: root)
            if let sv = Self.findScroll(root),
               sv !== installedSV {
                installedSV = sv
                coordinator.bindScrollPan(sv)
            }
            armWait()
        }

        /// 常驻入树等待：滚动视图未落定或形态
        /// 切换重建（最大滚动视图身份变化）时
        /// 逐帧复查并重装，安装时机不依赖
        /// SwiftUI 更新节拍。
        private func armWait() {
            guard window != nil, treeWait == nil
            else { return }
            treeWait = ViewTreeWait.shared.wait(
                condition: { [weak self] in
                    guard let self,
                          let root =
                            self.owningRootView(),
                          let found =
                            Self.findScroll(root)
                    else { return false }
                    return found !== self.installedSV
                },
                action: { [weak self] in
                    self?.treeWait = nil
                    self?.tryInstall()
                })
        }

        private func owningRootView() -> UIView? {
            var r: UIResponder? = self
            while let cur = r {
                if let vc = cur as? UIViewController {
                    return vc.view
                }
                r = cur.next
            }
            return nil
        }

        private static func findScroll(_ v: UIView)
            -> UIScrollView? {
            var best: UIScrollView?
            var bestArea: CGFloat = -1
            func visit(_ v: UIView) {
                if let sv = v as? UIScrollView {
                    let a = sv.bounds.width
                        * sv.bounds.height
                    if a > bestArea {
                        bestArea = a
                        best = sv
                    }
                }
                for sub in v.subviews { visit(sub) }
            }
            visit(v)
            return best
        }
    }

    final class Coordinator: NSObject,
        UIGestureRecognizerDelegate {
        var store: MultiSelectStore
        var frames: () -> [String: CGRect]
        var isGrid: () -> Bool
        private weak var sv: UIScrollView?
        private var hPan: UIPanGestureRecognizer?
        private var tap: UITapGestureRecognizer?
        private var candidateId: String?
        private var axis2Logged = false

        init(store: MultiSelectStore,
             frames: @escaping () -> [String: CGRect],
             isGrid: @escaping () -> Bool) {
            self.store = store
            self.frames = frames
            self.isGrid = isGrid
        }

        private weak var rootView: UIView?

        func install(on root: UIView) {
            rootView = root
            if hPan != nil { return }
            let pan = UIPanGestureRecognizer(
                target: self,
                action: #selector(handlePan(_:)))
            pan.delegate = self
            pan.maximumNumberOfTouches = 1
            root.addGestureRecognizer(pan)
            hPan = pan
            let tapG = UITapGestureRecognizer(
                target: self,
                action: #selector(handleTap(_:)))
            tapG.delegate = self
            // 点按识别不取消视图触摸：揭示钮等
            // 控件点按须照常触发。
            tapG.cancelsTouchesInView = false
            tapG.require(toFail: pan)
            root.addGestureRecognizer(tapG)
            tap = tapG
            DiagLog.shared.log(.info,
                "HOME grid panbridge install"
                + " src=grid")
        }

        func bindScrollPan(_ sv: UIScrollView) {
            self.sv = sv
            guard let pan = hPan else { return }
            sv.panGestureRecognizer.require(toFail: pan)
            tap?.require(
                toFail: sv.panGestureRecognizer)
            DiagLog.shared.log(.info,
                "HOME grid panbridge bind"
                + " w=\(Int(sv.bounds.width))"
                + " h=\(Int(sv.bounds.height))"
                + " src=grid")
        }

        private func cardId(at loc: CGPoint)
            -> String? {
            // 命中帧重叠（重排动画/帧通道瞬态）
            // 时认中心最近者，不认字典序。
            frames().filter {
                $0.value.contains(loc)
            }.min {
                let a = hypot($0.value.midX - loc.x,
                              $0.value.midY - loc.y)
                let b = hypot($1.value.midX - loc.x,
                              $1.value.midY - loc.y)
                return a < b
            }?.key
        }

        func gestureRecognizer(
            _ g: UIGestureRecognizer,
            shouldReceive touch: UITouch) -> Bool {
            if g === hPan {
                // 列表形态横向拖拽归原生
                // swipeActions：候选恒空，纵滚
                // pan 不受失败关系牵制开始。
                candidateId = isGrid()
                    ? cardId(
                        at: touch.location(in: nil))
                    : nil
                axis2Logged = false
                DiagLog.shared.log(.trace,
                    "HOME grid panbridge recv cand="
                    + "\(candidateId ?? "nil")"
                    + " src=grid")
                return true
            }
            // 点按识别只在网格形态收触：列表
            // 形态点按全归原生行与 swipeActions
            // 钮，桥点按不入命中链。
            return isGrid()
        }

        func gestureRecognizerShouldBegin(
            _ g: UIGestureRecognizer) -> Bool {
            guard g === hPan,
                  let pan = g as? UIPanGestureRecognizer,
                  let id = candidateId else {
                return g !== hPan
            }
            let t = pan.translation(in: rootView)
            let horizontal = abs(t.x) >= abs(t.y)
            DiagLog.shared.log(.trace,
                "HOME grid panbridge begin horiz="
                + "\(horizontal ? 1 : 0)"
                + " tx=\(Int(t.x)) ty=\(Int(t.y))"
                + " src=grid")
            if horizontal {
                store.gridSwipeState(for: id)
                    .beginHorizontalDrag(id: id)
            } else if !axis2Logged {
                axis2Logged = true
                DiagLog.shared.log(.info,
                    "HOME grid swipe axis=2"
                    + " id=\(id) src=grid")
            }
            return horizontal
        }

        @objc private func handlePan(
            _ pan: UIPanGestureRecognizer) {
            guard let id = candidateId
            else { return }
            let state = store.gridSwipeState(for: id)
            let tx = pan.translation(in: rootView).x
            switch pan.state {
            case .changed:
                state.applyDrag(dx: tx)
            case .ended:
                let vx = pan.velocity(in: rootView).x
                state.endDrag(
                    predictedDx: tx + vx * 0.25,
                    store: store, id: id)
                candidateId = nil
            case .cancelled, .failed:
                state.endDrag(predictedDx: tx,
                              store: store, id: id)
                candidateId = nil
            default:
                break
            }
        }

        @objc private func handleTap(
            _ tapG: UITapGestureRecognizer) {
            guard isGrid() else { return }
            // 点按他处收起（原生同行为）：排队
            // 收起令卡面点按先行消化（揭示开时
            // 卡面点按只收起不打开），空区点按
            // 由本收起落点。
            DispatchQueue.main.async { [store] in
                if store.gridRevealId != nil {
                    store.gridRevealId = nil
                }
            }
        }
    }
}

extension ListView {
    /// 网格左滑仲裁桥接线（线 V）：与滚动探针同根
    /// 挂载，安装时机同探针（形态切换重建滚动视图
    /// 时入树等待逐帧复查）；仅网格形态生效，列表
    /// 形态横向拖拽仍归原生 swipeActions。
    var gridPanBridgeBackground: some View {
        GridPanBridge(
            store: multiSelect,
            frames: { rowFrameStore.frames },
            isGrid: { nav.homeWide })
    }
}

extension ListView {
    var gridEmptyReady: Bool {
        visibleMemos.isEmpty && library.didLoad
    }

    var gridColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 14),
              count: nav.homeCols)
    }

    @ViewBuilder
}

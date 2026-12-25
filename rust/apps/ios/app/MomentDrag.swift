import SwiftUI
import UIKit

// ── 块拖拽按压引擎（0.9.47 第二轮根治，独立成文件）──
// 职责：编辑页块排序的长按拾起——每滚动视图一个
// 引擎、一枚 UILongPressGestureRecognizer 全程所有
// 按压序列；行只注册命中锚点与回调，不再各自持识别器。
//
// 仲裁沿革（定案记录）：
// 0.9.14 初版：SwiftUI LongPress.sequenced(Drag) 挂行，
//   pan 须等其裁决、慢划被俘获整页冻住——弃。
// 0.9.14 改版：UIKit 长按挂滚动视图、每行一枚识别器、
//   长按 require(toFail: pan)——静止手指下 pan 永不判
//   失败，拾起永不发生（2026-11-26 真机实报）。
// 0.9.36：删 require + 拾起锁滚动 + attach 打点，代码
//   级判修；2026-11-27 真机裁定依旧拾不起——上行定
//   因至多不完整。复核（fix_drag_pickup_round2）：
//   0.9.36 落码与现行代码逐行一致（require 确删、锁滚
//   确在拾起路），病灶在结构：每行三个长按消费者叠压
//   同一触点——行级 SwiftUI .contextMenu（UIContext-
//   MenuInteraction 自带长按识别）、卡片行 onLongPress-
//   Gesture、文本块 UITextView 内部选区识别——外加每
//   行一枚 UIKit 长按挂在祖先滚动视图上做最弱 claimant，
//   仲裁全在平台内部、无从控制，且 attach 失败静默无痕。
// 本轮按 Web 压引擎形态重构（editor.js 单一 pointer-
//   down 引擎全程所有、菜单骑拾起）：滚动视图级单识别
//   器 + 行注册表命中过滤 + 与 pan 显式并行（拾起靠锁
//   滚动让行，不靠 require）；行级长按消费者清零——
//   .contextMenu 已删（拾起菜单改由拾起呈现，见
//   EditorView 统一拾起菜单层；原文本族菜单的类型
//   转换项集已于 2026-12-04 退役、仅删除块单项留
//   置，同日晚形态 U 并入统一层），卡片行菜单保留其
//   SwiftUI 长按（引擎对其 disarmed、不与之争）。
// 全链打点：engine attached / press target / press
//   disarmed / pickup（行侧）/ menu show（行侧）/
//   drop / cancel——真机一次导出即可定位死点。
//
// 0.9.49 第三轮根治（定案 audit_drag_pickup_round3）：
// 0.9.47 真机定案——认领两次命中、识别器从未 began，
// 且未拾起前的 failed/cancelled 零日志（留痕洞）。
// Web 参数逐项等值（480ms/10px 已证），真差在仲裁豁
// 免权：Web 的按压计时器除明文路径外无可被强制失败，
// 0.9.47 却只豁免宿主 pan，UITextView 内部识别器组
// （选区长按 + 文本拖放 lift）仍互斥强杀，两败俱在
// 文本块。本轮：① 并行姿态全放开（对全部识别器返回
// true），引擎降为纯计时 + 位移判定；② 拾起收敛选
// 区（行侧 convergeSelectionOnPickup，Web pickup 的
// removeAllRanges 对应）+ 文本视图 dragInteraction
// 关闭（BlockTextView 侧）；③ 打点补全——handle 入
// 口无条件记全部状态变迁（state/ms/disp），began 无
// 目标显式 orphan，shouldReceive 拒绝路径补齐；
// ④ 卡片块武装（用户 2026-11-27 纠正：Web pickup 对
// 全部块单元一视同仁、原子块全可拖、卡菜单骑拾起；
// 原生 0.9.19 起卡片行 disarmed 是范围裁剪、已废）
// ——CardMenuGesture 退役，卡菜单改骑拾起（行侧）。

/// 每滚动视图一个的按压引擎（经关联对象挂在宿主
/// UIScrollView 上，随其生命周期）。行命中沿用旧路
/// 已证的换算：锚点视图 bounds 换算到滚动视图坐标
/// 系与触点同系比对（旧实现唯一一次真机 pickup 即
/// 走此换算，见 2026-11-26 Diag 导出）。
/// 自有触点识别器：转发单触点四阶段，状态由引擎计时驱动。
final class DragPressRecognizer: UIGestureRecognizer {
    var onBegan: ((UITouch) -> Void)?
    var onMoved: ((UITouch) -> Void)?
    var onEnded: ((UITouch) -> Void)?
    var onCancelled: ((UITouch) -> Void)?
    private var tracked: UITouch?
    override func touchesBegan(_ t: Set<UITouch>, with e: UIEvent) {
        guard tracked == nil, let f = t.first else { return }
        tracked = f; onBegan?(f)
    }
    override func touchesMoved(_ t: Set<UITouch>, with e: UIEvent) {
        if let tracked, t.contains(tracked) { onMoved?(tracked) }
    }
    override func touchesEnded(_ t: Set<UITouch>, with e: UIEvent) {
        guard let tracked, t.contains(tracked) else { return }
        self.tracked = nil; onEnded?(tracked)
    }
    override func touchesCancelled(_ t: Set<UITouch>, with e: UIEvent) {
        guard let tracked, t.contains(tracked) else { return }
        self.tracked = nil; onCancelled?(tracked)
    }
    func markBegan() { state = .began }
    func markChanged() {
        if state == .began || state == .changed { state = .changed }
    }
    func finish(cancelled: Bool) {
        state = cancelled ? .cancelled : .ended
    }
    func fail() { tracked = nil; state = .failed }
    override func reset() { tracked = nil; super.reset() }
}

final class DragPressEngine: NSObject,
    UIGestureRecognizerDelegate {

    struct Row {
        weak var hostView: UIView?
        var enabled: () -> Bool
        /// 命中帧覆写（文本层原生化重构）：非空时
        /// shouldReceive 的命中判定用本帧（滚动视
        /// 图坐标系）而非宿主视图全帧——游程成员
        /// 块共用一个文本视图宿主，段级命中靠段盒
        /// 帧区分；既有行恒 nil、行为逐字不变。
        var hitFrameInScroll: (() -> CGRect?)? = nil
        /// 拾起回调携窗口坐标拾起点（跨栏落点判定
        /// 的指针原点，P-08）+ 按压认领时刻（拾起
        /// 抑制键盘的会话起点比对面，fix_native_
        /// 123_verdicts_20261205 件 3a）；既有行只
        /// 用纵向位移时忽略此二值即可。
        /// 按压武装/终局（任务34 充能反馈）：
        /// 静止证明后 arm（pressArmDelay + pan
        /// 仲裁，滚动触点零 arm），began/ended/
        /// cancelled/failed 任一终局先 end 再走
        /// 既有路——充能面与拾起面同拍交接、无
        /// 双显。缺省 nil 的行不消费。
        var onPressArm: (() -> Void)? = nil
        var onPressEnd: (() -> Void)? = nil
        var onPickup: (CGPoint, CFAbsoluteTime) -> Void
        /// 拖动回调携窗口坐标双轴位移（dx, dy）
        /// （P-08 跨栏扩展；dy 口径与旧单参一致）。
        var onDrag: (CGFloat, CGFloat) -> Void
        var onDrop: () -> Void
        var onCancel: () -> Void
    }

    private static var engineKey: UInt8 = 0

    private weak var scrollView: UIScrollView?
    private(set) var recognizer: DragPressRecognizer!
    private var pickupWork: DispatchWorkItem?
    private var lastWindowPoint: CGPoint = .zero
    private var rows: [String: Row] = [:]
    private var targetId: String?
    private var picked = false
    /// 拾起点窗口坐标（双轴位移原点，P-08；旧
    /// startY 单值已并入此点）。
    private var startPoint: CGPoint = .zero
    // 打点补全（0.9.49）：认领时刻与起点（滚动视图
    // 坐标），供 handle 的状态行算 ms（距认领）与
    // disp（位移）；.changed 防刷屏两旗。
    private var pressStart: CFAbsoluteTime = 0
    private var pressOrigin: CGPoint = .zero
    private var changedLoggedFirst = false
    private var changedLoggedOver = false
    // 手势仲裁账（fix_ios_scroll_jank_press_
    // state）：充能 arm 延迟任务 + 已 arm 旗 +
    // 触点窗口坐标原点。旧形态 shouldReceive
    // touch-down 即 arm——每次滚动触点先亮灰椭
    // 圆、pressingId 发布连带整页重演算；且长
    // 按识别器挂滚动视图，allowableMovement 以
    // 内容坐标计、手指跟内容同移时位移恒近零，
    // 滚动满 480ms 即误拾起（锁滚动/快照缩放/
    // 跟手漂移），短篇长篇同病。仲裁单点：pan
    // 始 = 滚动意图，取消按压会话；arm 只在静
    // 止证明后（延迟满 + pan 未始 + 窗口位移
    // 未越 10pt）。
    private var armWork: DispatchWorkItem?
    private var armed = false
    private var pressOriginWindow: CGPoint = .zero

    /// 取（或建）某滚动视图的引擎：全程恰一枚识别器。
    static func engine(for sv: UIScrollView)
        -> DragPressEngine {
        if let e = objc_getAssociatedObject(
            sv, &engineKey) as? DragPressEngine {
            return e
        }
        let e = DragPressEngine(scrollView: sv)
        objc_setAssociatedObject(sv, &engineKey, e,
                                 .OBJC_ASSOCIATION_RETAIN)
        return e
    }

    private init(scrollView sv: UIScrollView) {
        super.init()
        scrollView = sv
        // 自有触点计时识别器整替系统长按识别器
        // （2026-12-22 212 真机：began/changed
        // 投递被平台仲裁吞没，拾起视觉/触感全
        // 无、松手才弹菜单；与 Web pointer 按压
        // 引擎同构——计时+位移判定全自持）。
        let lp = DragPressRecognizer()
        lp.cancelsTouchesInView = false
        lp.delegate = self
        lp.onBegan = { [weak self] in self?.touchBegan($0) }
        lp.onMoved = { [weak self] in self?.touchMoved($0) }
        lp.onEnded = { [weak self] in
            self?.touchEnded($0, cancelled: false) }
        lp.onCancelled = { [weak self] in
            self?.touchEnded($0, cancelled: true) }
        recognizer = lp
        sv.addGestureRecognizer(lp)
        // 滚动仲裁监听：宿主 pan 始即滚动意图定
        // 案，按压会话在同点取消（见 scrollPan-
        // Changed）。pan 本体不改配置、不吞触点。
        sv.panGestureRecognizer.addTarget(
            self, action: #selector(scrollPanChanged(_:)))
        DiagLog.shared.log(.trace, "DRAG engine attached")
    }

    func register(id: String, row: Row) {
        rows[id] = row
    }

    func unregister(id: String) {
        guard let row = rows.removeValue(forKey: id)
        else { return }
        if targetId == id, !picked {
            armWork?.cancel()
            armWork = nil
            if armed { row.onPressEnd?() }
            armed = false
            targetId = nil
        }
        if picked, targetId == id {
            // 拾起中行重挂（菜单呈现重演算锚点
            // dismantle）：保留会话等同 id 续接，
            // 不取消吞 changed（真机拖拽无反应
            // 2026-12-22）；真卸载 handle 终局清账。
            DiagLog.shared.log(.info,
                "DRAG row reregister-keep id=\(id) "
                + "src=editor-drag")
        }
    }

    /// 命中过滤：触点落在某已注册行 frame 内且该行
    /// 武装时才接管本次触摸（编辑中文本块 disarmed
    /// → 触摸归文本选择，是仅剩的行级守卫；卡片块
    /// 0.9.49 起与文本块同武装）。按钮类子视图不接
    /// 管（Web 按压引擎同口径：勾选钮等点按控件优
    /// 先）。拒绝路径 0.9.49 起全留痕（按钮命中 /
    /// 无行命中各 logOnce——拒绝属决策行常开，
    /// 以 logOnce 信息级防高频触摸刷屏，不迁 trace）。
    func gestureRecognizer(
        _ gr: UIGestureRecognizer,
        shouldReceive touch: UITouch
    ) -> Bool {
        guard gr === recognizer, let sv = scrollView
        else { return false }
        // 新触点认领前终局旧按压会话（fix_ios_
        // first_line_enter_jitter）：旧形态直接
        // 覆写 targetId/armed——已 arm 的旧会话
        // pressingId 无人 pressEnd，充能灰面孤儿
        // 残留（首行偶发块式面真机实证）；未命中
        // 路 targetId=nil 同病。拾起中不干预（跟
        // 手会话归 handle 终局）。不翻 recognizer
        // isEnabled：本拍正为新触点认领，翻转会
        // 复位新触点识别。
        if !picked, targetId != nil {
            armWork?.cancel()
            armWork = nil
            if armed, let old = targetId {
                DiagLog.shared.log(.trace,
                    "DRAG gesture=press "
                    + "verdict=end-superseded "
                    + "id=\(old)")
                rows[old]?.onPressEnd?()
            }
            armed = false
            targetId = nil
        }
        let pt = touch.location(in: sv)
        if let hit = sv.hitTest(pt, with: nil),
           hit is UIButton {
            DiagLog.shared.logOnce(
                "drag-press-button", .info,
                "DRAG press reject button src=editor-drag")
            return false
        }
        // 识别对象单点：命中认最小帧，未武装不穿透重叠武装行（震动跳行根治）。
        var hits: [(String, Row, CGRect)] = []
        for (id, row) in rows {
            guard let hv = row.hostView else { continue }
            let f: CGRect?
            if let provider = row.hitFrameInScroll {
                f = provider()
            } else {
                f = hv.convert(hv.bounds, to: sv)
            }
            guard let f, f.contains(pt) else { continue }
            hits.append((id, row, f))
        }
        hits.sort {
            ($0.2.height, $0.2.width)
                < ($1.2.height, $1.2.width)
        }
        var disarmedId: String?
        if let (id, row, _) = hits.first {
            if row.enabled() {
                targetId = id
                pressStart = CFAbsoluteTimeGetCurrent()
                pressOrigin = pt
                pressOriginWindow = touch.location(in: nil)
                changedLoggedFirst = false
                changedLoggedOver = false
                armed = false
                DiagLog.shared.log(.trace,
                    "DRAG press target id=\(id) "
                    + "x=\(Int(pt.x)) y=\(Int(pt.y))")
                lastWindowPoint = pressOriginWindow
                scheduleArm(id: id)
                schedulePickup(id: id)
                return true
            }
            disarmedId = id
        }
        if let disarmedId {
            DiagLog.shared.logOnce(
                "drag-disarmed-\(disarmedId)", .info,
                "DRAG press disarmed id=\(disarmedId)")
        } else {
            DiagLog.shared.logOnce(
                "drag-press-norow", .info,
                "DRAG press norow "
                + "x=\(Int(pt.x)) y=\(Int(pt.y))")
        }
        targetId = nil
        return false
    }

    /// 充能 arm：静止满延迟且 pan 未始才呈现。
    private func scheduleArm(id: String) {
        armWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            // 触点仍在才 arm：识别器已终局（failed/
            // ended/cancelled）而终局回调未达本面时，
            // 延迟任务不得在无手指时点亮充能面
            // （pressingId 孤儿第二路）。
            guard let self, self.targetId == id,
                  !self.picked, !self.armed,
                  self.recognizer.state == .possible,
                  let row = self.rows[id] else { return }
            // arm 时刻武装复检（线E）：延迟内进
            // 编辑态的段不得 arm（孤儿 pressingId）。
            if !row.enabled() {
                cancelPressSession(reason: "disarmed-at-arm"); return
            }
            let panState = self.scrollView?
                .panGestureRecognizer.state
            if panState == .began || panState == .changed {
                self.cancelPressSession(
                    reason: "pan-began")
                return
            }
            let p = self.lastWindowPoint
            let disp = hypot(
                p.x - self.pressOriginWindow.x,
                p.y - self.pressOriginWindow.y)
            if disp > 10 {
                self.cancelPressSession(
                    reason: "window-disp")
                return
            }
            self.armed = true
            DiagLog.shared.log(.info,
                "DRAG gesture=press verdict=arm id=\(id) "
                + "reason=stationary disp=\(Int(disp)) src=editor-drag")
            row.onPressArm?()
        }
        armWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + DragLift.pressArmDelay,
            execute: work)
    }

    /// 滚动 pan 仲裁：pan 始/变 = 滚动意图定
    /// 案，未拾起的按压会话同点取消（充能收、
    /// 长按识别器失败复位），滚动全程零点按态
    /// 且不再误拾起。已拾起时滚动已被锁、本面
    /// 不干预跟手拖动。
    @objc private func scrollPanChanged(
        _ pan: UIPanGestureRecognizer) {
        guard pan.state == .began
                || pan.state == .changed,
              !picked, targetId != nil else { return }
        cancelPressSession(reason: "pan-began")
    }

    /// 按压会话取消单点：撤 arm 排程、已 arm
    /// 者同拍 pressEnd、识别器失败复位（isEn-
    /// abled 翻转）、目标清账。handle 的 failed
    /// 回调因 targetId 已清只记状态行、不重复
    /// end。
    private func cancelPressSession(reason: String) {
        guard let id = targetId, !picked else { return }
        armWork?.cancel()
        armWork = nil
        pickupWork?.cancel()
        pickupWork = nil
        let wasArmed = armed
        armed = false
        targetId = nil
        DiagLog.shared.log(.trace,
            "DRAG gesture=scroll verdict=cancel-press "
            + "id=\(id) reason=\(reason) "
            + "armed=\(wasArmed ? 1 : 0)")
        if wasArmed {
            rows[id]?.onPressEnd?()
        }
        recognizer.fail()
    }

    /// 并行姿态全放开（0.9.49 第三轮根治）：对全部
    /// 其他识别器返回 true——引擎降为纯计时 + 位移
    /// 判定，不再参与平台互斥仲裁（与 Web 按压计时
    /// 器同构：除 move 超限 / up / cancel / 新 down
    /// 四条明文路径外，无可被强制失败）。0.9.47 只
    /// 豁免宿主 pan，UITextView 内部识别器组（选区
    /// 长按 + 文本拖放 lift）仍互斥强杀、两败俱在
    /// 文本块（真机定案）。滚动的实际让行仍靠拾起
    /// 即禁 pan 识别器；手指先行移动 >10pt 则
    /// 本识别器以 allowableMovement 自然失败、滚动
    /// 零延迟，此点不变。
    func gestureRecognizer(
        _ gr: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith
            other: UIGestureRecognizer
    ) -> Bool {
        return gr === recognizer
    }

    private func schedulePickup(id: String) {
        pickupWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self, self.targetId == id,
                  !self.picked,
                  let row = self.rows[id] else { return }
            let disp = hypot(
                self.lastWindowPoint.x
                    - self.pressOriginWindow.x,
                self.lastWindowPoint.y
                    - self.pressOriginWindow.y)
            guard disp <= 10 else {
                self.cancelPressSession(
                    reason: "window-disp")
                return
            }
            self.armWork?.cancel()
            self.armWork = nil
            if self.armed { row.onPressEnd?() }
            self.armed = false
            self.picked = true
            self.startPoint = self.lastWindowPoint
            self.scrollView?.panGestureRecognizer
                .isEnabled = false
            self.recognizer.markBegan()
            DiagLog.shared.log(.info,
                "DRAG pickup-fire id=\(id) "
                + "src=editor-drag")
            row.onPickup(self.startPoint,
                         self.pressStart)
        }
        pickupWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now()
                + DragLift.pressDuration,
            execute: work)
    }

    private func touchBegan(_ t: UITouch) {
        lastWindowPoint = t.location(in: nil)
    }

    private func touchMoved(_ t: UITouch) {
        lastWindowPoint = t.location(in: nil)
        guard let id = targetId,
              let row = rows[id] else { return }
        if picked {
            let dx = lastWindowPoint.x - startPoint.x
            let dy = lastWindowPoint.y - startPoint.y
            if !changedLoggedOver, abs(dy) > 10 {
                changedLoggedOver = true
                DiagLog.shared.log(.info,
                    "DRAG drag-move id=\(id) "
                    + "dy=\(Int(dy)) src=editor-drag")
            }
            recognizer.markChanged()
            row.onDrag(dx, dy)
        } else if hypot(
            lastWindowPoint.x - pressOriginWindow.x,
            lastWindowPoint.y - pressOriginWindow.y)
            > 10 {
            cancelPressSession(reason: "window-disp")
        }
    }

    private func touchEnded(_ t: UITouch,
                            cancelled: Bool) {
        lastWindowPoint = t.location(in: nil)
        armWork?.cancel(); armWork = nil
        pickupWork?.cancel(); pickupWork = nil
        if armed, let id = targetId {
            rows[id]?.onPressEnd?()
        }
        armed = false
        if picked, let id = targetId,
           let row = rows[id] {
            if cancelled {
                DiagLog.shared.log(.info,
                    "DRAG cancel id=\(id) "
                    + "src=editor-drag")
                row.onCancel()
            } else {
                DiagLog.shared.log(.info,
                    "DRAG drop id=\(id) "
                    + "src=editor-drag")
                row.onDrop()
            }
        }
        picked = false
        targetId = nil
        scrollView?.panGestureRecognizer
            .isEnabled = true
        recognizer.finish(cancelled: cancelled)
    }
}

/// 行级注册锚点（DragPressInstaller 的后继，旧路整
/// 段已删）：0 尺寸寄生视图撑满行背景，只负责把本
/// 行（命中视图 + 武装判定 + 四回调）注册进其祖先
/// 滚动视图的按压引擎；自身不持任何识别器。
struct DragPressAnchor: UIViewRepresentable {
    var blockId: String
    var enabled: Bool
    var onPickup: (CGPoint, CFAbsoluteTime) -> Void
    var onDrag: (CGFloat, CGFloat) -> Void
    var onDrop: () -> Void
    var onCancel: () -> Void
    var onPressArm: (() -> Void)? = nil
    var onPressEnd: (() -> Void)? = nil
    /// 在席编辑器（UndoSwipeEngine 绑定源）：与
    /// 四回调同出 EditorView 行构建点，attach 时
    /// 随行注册一并刷新。
    var editor: EditorModel? = nil

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.backgroundColor = .clear
        v.isUserInteractionEnabled = false
        return v
    }

    func updateUIView(_ v: UIView, context: Context) {
        context.coordinator.attach(anchor: self, view: v)
    }

    static func dismantleUIView(_ v: UIView,
                                coordinator: Coordinator) {
        coordinator.detach()
    }

    final class Coordinator {
        private weak var engine: DragPressEngine?
        private weak var scrollView: UIScrollView?
        private var blockId: String?
        /// 入树等待登记（补丁债偿还批一 A-5）：锚点
        /// 未入树时经 ViewTreeWait 等待，pending-
        /// Anchor 恒持最新一份注册参数（等待期间
        /// update 只刷新它、不重复登记等待）。
        private var treeWait: ViewTreeWait.Token?
        private var pendingAnchor: DragPressAnchor?

        /// 找祖先 UIScrollView 并把本行注册进其引擎
        /// （引擎不存在则建）。每次 update 刷新注册
        /// （回调闭包随行渲染保鲜）；滚动视图变更时
        /// 先从旧引擎注销。
        func attach(anchor: DragPressAnchor, view: UIView) {
            var cur: UIView? = view.superview
            var sv: UIScrollView?
            while let c = cur {
                if let s = c as? UIScrollView { sv = s; break }
                cur = c.superview
            }
            guard let sv else {
                // 首帧 update 可能早于入树（寄生视图尚
                // 无祖先）：经入树等待共享工具（View-
                // TreeWait）等其入树后以最新 anchor 补
                // 注册，不静默丢（旧路 attach 失败无痕
                // 的教训；旧单次主队列异步重试已收口，
                // 补丁债偿还批一 A-5）。
                pendingAnchor = anchor
                if treeWait == nil {
                    DiagLog.shared.logOnce(
                        "drag-anchor-nosv", .warn,
                        "DRAG anchor attach deferred "
                        + "(no sv ancestor yet) src=editor-drag")
                    treeWait = ViewTreeWait.shared.wait(
                        condition: { [weak view] in
                            guard let view else {
                                return false
                            }
                            var cur: UIView? =
                                view.superview
                            while let c = cur {
                                if c is UIScrollView {
                                    return true
                                }
                                cur = c.superview
                            }
                            return false
                        },
                        action: { [weak self, weak view] in
                            guard let self, let view,
                                  let anchor =
                                    self.pendingAnchor
                            else { return }
                            self.treeWait = nil
                            self.attach(anchor: anchor,
                                        view: view)
                        })
                }
                return
            }
            if let t = treeWait {
                ViewTreeWait.shared.cancel(t)
                treeWait = nil
            }
            pendingAnchor = nil
            if sv !== scrollView {
                detach()
                scrollView = sv
                engine = DragPressEngine.engine(for: sv)
            }
            // 三指撤销引擎同点绑定（fix_undo_view_
            // sync_step7）：与按压引擎共用祖先滚动
            // 视图发现点，在席编辑器随行注册保鲜。
            UndoSwipeEngine.engine(for: sv)
                .bind(editor: anchor.editor)
            // 三指提示条同点绑定（fix_undo_system_
            // ui_feedback）：呈现面与投递面共用同
            // 一发现点/同一在席编辑器，不另起绑定。
            UndoGestureBar.bar(for: sv)
                .bind(editor: anchor.editor)
            blockId = anchor.blockId
            engine?.register(id: anchor.blockId,
                row: DragPressEngine.Row(
                    hostView: view,
                    enabled: { anchor.enabled },
                    onPressArm: anchor.onPressArm,
                    onPressEnd: anchor.onPressEnd,
                    onPickup: anchor.onPickup,
                    onDrag: anchor.onDrag,
                    onDrop: anchor.onDrop,
                    onCancel: anchor.onCancel))
        }

        func detach() {
            if let t = treeWait {
                ViewTreeWait.shared.cancel(t)
                treeWait = nil
            }
            pendingAnchor = nil
            if let id = blockId {
                engine?.unregister(id: id)
            }
            blockId = nil
            engine = nil
            scrollView = nil
        }
    }
}

// ── 三指提示条（fix_undo_system_ui_feedback）──
/// 系统三指编辑手势的「提示面」在本应用的自持
/// 等价实现。定因（报告 §二）：系统快捷条（三
/// 指点按呼出、屏顶悬浮、撤销/剪切/复制/粘贴/
/// 撤销/重做只调 EditorModel 漏斗（与滑动触发
/// 同点同体）；剪切/复制/粘贴只经响应链标准编
/// 辑动作投给第一响应者（与长按菜单同体、含
/// EditorTextView 的粘贴分流面）；可用态只读
/// 引擎旗（canUndo/canRedo）与第一响应者的
/// canPerformAction，不持第二状态源。条本体
/// 恒单实例：在席时再呼出只刷新可用态与计时、
/// 不叠层；条外触点不拦截（cancelsTouchesIn-
/// View = false），滚动与后续手势照常。
///
/// 与滑动识别器的互斥不设失败依赖（本文件仲裁
/// 哨禁此形态，见 [14] 沿革）：点按识别器对触
/// 点位移天然敏感——滑动必先位移、点按识别随
/// 之失败；静止点按则滑动永不识别，两面以位移
/// 自行分流（系统自家识别器同理）。
final class UndoGestureBar: NSObject,
    UIGestureRecognizerDelegate {

    /// 呼出来源（Diag 判读面，与 show 行同字面）。
    enum Source: String {
        case tap = "tap"
        case flashUndo = "flash-undo"
        case flashRedo = "flash-redo"
    }

    private static var barKey: UInt8 = 0

    private weak var scrollView: UIScrollView?
    private weak var editor: EditorModel?
    private var tapGesture: UITapGestureRecognizer!
    /// 提示条本体（恒至多一枚；在席 = 非 nil）。
    private var barView: UIView?
    /// 玻璃面托管控制器（在席期间持有，防面被回收）。
    private var faceHost: UIHostingController<AnyView>?
    private var buttons: [UIButton] = []
    private var outsideTap: UITapGestureRecognizer?
    /// 计时世代：每次呈现/刷新自增，过期回调比
    /// 对世代不符即弃（防旧计时误收刷新后的条）。
    private var generation = 0
    /// 常驻（三指点按呼出）或闪现（滑动步进后）；
    /// 在席期间闪现不降级常驻、点按可把闪现升常驻。
    private var sticky = false

    /// 条几何（系统条同族：高 44 胶囊、五钮 44
    /// 见方、钮间 4、两侧内距 6）。
    private static let barWidth: CGFloat = 248
    private static let barHeight: CGFloat = 44

    /// 取（或建）某滚动视图的提示条：与两引擎同
    /// 关联对象式，每滚动视图恰一。
    static func bar(for sv: UIScrollView)
        -> UndoGestureBar {
        if let b = objc_getAssociatedObject(
            sv, &barKey) as? UndoGestureBar {
            return b
        }
        let b = UndoGestureBar(scrollView: sv)
        objc_setAssociatedObject(sv, &barKey, b,
                                 .OBJC_ASSOCIATION_RETAIN)
        return b
    }

    private init(scrollView sv: UIScrollView) {
        super.init()
        scrollView = sv
        let t = UITapGestureRecognizer(
            target: self, action: #selector(tapFired))
        t.numberOfTouchesRequired = 3
        t.cancelsTouchesInView = false
        t.delegate = self
        sv.addGestureRecognizer(t)
        tapGesture = t
    }

    /// 在席编辑器绑定（与 UndoSwipeEngine 同点
    /// 刷新：DragPressAnchor 锚点 attach）。
    func bind(editor ed: EditorModel?) {
        if editor !== ed { editor = ed }
    }

    @objc private func tapFired() {
        present(source: .tap, sticky: true)
    }

    /// 滑动步进后闪现（UndoSwipeEngine.fired 在
    /// 漏斗步进同点调用；呈步进后可用态）。
    func flash(source: Source,
               editor ed: EditorModel?) {
        if editor !== ed { editor = ed }
        present(source: source, sticky: false)
    }

    private func present(source: Source,
                         sticky wantSticky: Bool) {
        guard let sv = scrollView,
              let window = sv.window else { return }
        sticky = barView == nil
            ? wantSticky : (sticky || wantSticky)
        generation += 1
        if barView != nil {
            // 在席刷新：只更可用态与计时，不叠层、
            // 不重记 show 行。
            refreshButtons()
            scheduleDismiss()
            return
        }
        let bar = buildBar()
        barView = bar
        bar.frame = CGRect(
            x: (window.bounds.width
                - Self.barWidth) / 2,
            y: window.safeAreaInsets.top + 6,
            width: Self.barWidth,
            height: Self.barHeight)
        window.addSubview(bar)
        refreshButtons()
        installOutsideTap(on: window)
        bar.alpha = 0
        bar.transform = CGAffineTransform(
            scaleX: 0.96, y: 0.96)
        UIView.animate(withDuration: 0.18) {
            bar.alpha = 1
            bar.transform = .identity
        }
        scheduleDismiss()
        DiagLog.shared.log(.trace,
            "EDIT gesture bar show src="
            + source.rawValue)
    }

    private func buildBar() -> UIView {
        let host = UIView()
        host.layer.shadowColor = UIColor.black.cgColor
        host.layer.shadowOpacity = 0.18
        host.layer.shadowRadius = 12
        host.layer.shadowOffset = CGSize(
            width: 0, height: 4)
        // 面复用标题胶囊同栈 glassControl 单点
        // （GL80）：26+ 系统 glassEffect 继承透明度
        // 滑杆、旧系统 ultraThin+控件罩层+0.5 边，
        // 不再手写 systemChromeMaterial 异栈。
        let face = UIHostingController(rootView:
            AnyView(Color.clear.glassControl(
                radius: Self.barHeight / 2)))
        face.view.backgroundColor = .clear
        face.view.frame = CGRect(
            x: 0, y: 0, width: Self.barWidth,
            height: Self.barHeight)
        face.view.isUserInteractionEnabled = false
        host.addSubview(face.view)
        faceHost = face
        // 五钮同系统条序：撤销/剪切/复制/粘贴/重做。
        // 标签在此以 Lang.t 字面量解析（i18n 深检
        // 7b 的引用面口径：键须以字面量出现在
        // Lang.t 实参内、不得经变量间接引用）。
        let specs: [(icon: String, label: String)] = [
            (Icons.arrowUturnBackward,
             Lang.t("menu.undo")),
            (Icons.scissors, Lang.t("edit.cut")),
            (Icons.docOnDoc, Lang.t("edit.copy")),
            (Icons.docOnClipboard,
             Lang.t("edit.paste")),
            (Icons.arrowUturnForward,
             Lang.t("menu.redo")),
        ]
        let cfg = UIImage.SymbolConfiguration(
            pointSize: 16, weight: .regular)
        var made: [UIButton] = []
        for (i, spec) in specs.enumerated() {
            let b = UIButton(type: .system)
            b.frame = CGRect(
                x: 6 + CGFloat(i) * 48, y: 0,
                width: 44, height: Self.barHeight)
            b.setImage(UIImage(
                systemName: spec.icon,
                withConfiguration: cfg),
                       for: .normal)
            b.tintColor = T.textMainUI
            b.accessibilityLabel = spec.label
            b.tag = i
            b.addTarget(self,
                        action: #selector(barAction(_:)),
                        for: .touchUpInside)
            host.addSubview(b)
            made.append(b)
        }
        buttons = made
        return host
    }

    /// 可用态单点派生：撤销/重做读引擎旗，剪切/
    /// 复制/粘贴问第一响应者的 canPerformAction
    /// （与系统条/长按菜单同一可用性来源）。
    private func refreshButtons() {
        let fr = firstResponder()
        let states = [
            editor?.canUndo ?? false,
            fr?.canPerformAction(
                Selector("cut:"),
                withSender: nil) ?? false,
            fr?.canPerformAction(
                Selector("copy:"),
                withSender: nil) ?? false,
            fr?.canPerformAction(
                Selector("paste:"),
                withSender: nil) ?? false,
            editor?.canRedo ?? false,
        ]
        for (i, b) in buttons.enumerated() {
            b.isEnabled = states[i]
        }
    }

    private func firstResponder() -> UIResponder? {
        guard let window = scrollView?.window
        else { return nil }
        return Self.findFirstResponder(in: window)
    }

    private static func findFirstResponder(
        in view: UIView) -> UIResponder? {
        if view.isFirstResponder { return view }
        for sub in view.subviews {
            if let fr = findFirstResponder(in: sub) {
                return fr
            }
        }
        return nil
    }

    @objc private func barAction(_ sender: UIButton) {
        let names = ["undo", "cut", "copy",
                     "paste", "redo"]
        DiagLog.shared.log(.info,
            "EDIT gesture bar action "
            + names[sender.tag])
        switch sender.tag {
        case 0:
            editor?.undo()
        case 4:
            editor?.redo()
        case 1, 2, 3:
            // 标准编辑动作经响应链投给第一响应者
            // （与长按菜单同体）；canPerformAction
            // 已在可用态派生时同源判定，此处只投递。
            if let fr = firstResponder() {
                UIApplication.shared.sendAction(
                    Selector(names[sender.tag] + ":"),
                    to: fr, from: nil, for: nil)
            }
        default:
            break
        }
        dismiss(reason: "action")
    }

    private func installOutsideTap(on window: UIWindow) {
        if outsideTap != nil { return }
        let t = UITapGestureRecognizer(
            target: self,
            action: #selector(outsideTapped(_:)))
        t.cancelsTouchesInView = false
        t.delegate = self
        window.addGestureRecognizer(t)
        outsideTap = t
    }

    @objc private func outsideTapped(
        _ r: UITapGestureRecognizer) {
        guard let bar = barView,
              let window = scrollView?.window
        else { return }
        if !bar.frame.contains(
            r.location(in: window)) {
            dismiss(reason: "outside")
        }
    }

    /// 收起计时：常驻 6s 兜底、闪现 1.6s；世代
    /// 不符（已被刷新/收起）即弃；宿主滚动视图
    /// 已离窗（编辑页已关）则按 gone 收净。
    private func scheduleDismiss() {
        let gen = generation
        let delay = sticky ? 6.0 : 1.6
        DispatchQueue.main.asyncAfter(
            deadline: .now() + delay) { [weak self] in
            guard let self else { return }
            if self.scrollView?.window == nil {
                self.dismiss(reason: "gone")
                return
            }
            guard self.generation == gen
            else { return }
            self.dismiss(reason: "timeout")
        }
    }

    private func dismiss(reason: String) {
        guard let bar = barView else { return }
        barView = nil
        buttons = []
        generation += 1
        sticky = false
        if let ot = outsideTap {
            ot.view?.removeGestureRecognizer(ot)
            outsideTap = nil
        }
        UIView.animate(withDuration: 0.15,
            animations: { bar.alpha = 0 },
            completion: { [weak self] _ in
                bar.removeFromSuperview()
                if self?.barView == nil {
                    self?.faceHost = nil
                }
            })
        DiagLog.shared.log(.trace,
            "EDIT gesture bar hide reason=" + reason)
    }

    /// 自家识别器与宿主手势并行放行（与 Undo-
    /// SwipeEngine 同口径：不参与互斥仲裁、不
    /// 吞触点）。
    func gestureRecognizer(
        _ gr: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith
            other: UIGestureRecognizer
    ) -> Bool {
        return gr === tapGesture || gr === outsideTap
    }
}

import SwiftUI
import UIKit

// ── 标题坞头像长按识别（fix_avatar_longpress_dead）──
// 职责：编辑页标题坞头像的长按进入（卡编辑态门禁
// 的进入面）——一枚 UILongPressGestureRecognizer
// 全程所有按压序列，命中以头像帧过滤、仲裁姿态
// 全放开（纯计时 + 位移判定），状态变迁全程打点。
//
// 沿革（定案记录）：
// [139] 初版以 SwiftUI .onLongPressGesture(0.48)
// 挂头像钮承载进入面——0.9.80 真机实报长按无反
// 应：用户尝试时段 Diag 只有 8 行点按 gated、
// enterAvatarEdit 零调用，该手势的动作闭包在真
// 机从未触发；且 SwiftUI 手势路径零打点，死法
// （未 began / began 后被仲裁强杀 / 位移判失败）
// 无从指认——与拖拽拾起三轮（0.9.14/0.9.36/
// 0.9.47）同型：SwiftUI 侧长按仲裁在本应用层级
// 反复静默死亡，存活的是 UIKit 单识别器引擎
// （DragPressEngine：并行姿态全放开 + 全程打点，
// 0.9.49 真机 proven）。本文件按用户指示收编同
// 源形态：识别器挂锚点祖先链顶端视图（标题坞不
// 在滚动视图内、无 DragPressEngine 的宿主面），
// 以锚点帧（= 头像钮帧）做 shouldReceive 命中过
// 滤，触点不落头像帧即不认领；cancelsTouches-
// InView=false——点按仍归钮本体（门禁分流与收尾
// 抬手吞噬在 EditorHeaderView.avatarTapAction
// 单点），本识别器只负责计时到达 .began 的进入
// 投递（EditorHeaderView.avatarLongPressFired
// 单点，与自检驱动面 longPress 动作同体）。

/// 头像长按识别器持有者：恰一枚识别器，参数与
/// DragPressEngine 逐值同源（0.48s / 10pt，
/// AV150 跨文件锁）；delegate 姿态与引擎同口径
/// ——对全部其他识别器并行放行，本识别器降为纯
/// 计时 + 位移判定，不参与平台互斥仲裁（引擎
/// 0.9.49 定案：互斥强杀是 SwiftUI/UIKit 混合层
/// 级长按死亡的主通道）。
final class AvatarPressRecognizer: NSObject,
    UIGestureRecognizerDelegate {

    private(set) var recognizer:
        UILongPressGestureRecognizer!
    /// 记行分面标签（impl_home_avatar_20261204）：
    /// 默认 EDIT = 编辑页坞头像（既有行逐字不变）；
    /// 首页头像传 HOME，两面共用本识别器而 Diag 各
    /// 读各行、不混台账。
    var tag: String = "EDIT"
    /// 进入投递回调（锚点每次 update 以最新闭包
    /// 刷新，与 DragPressAnchor 行注册同纪律）。
    var onPress: () -> Void = {}
    /// 命中帧源（锚点寄生视图，其帧 = 头像钮帧）：
    /// shouldReceive 以其 bounds 换算到宿主坐标
    /// 系与触点同系比对（DragPressEngine 行命中
    /// 换算同式）。
    weak var frameSource: UIView?
    // 打点（与 DRAG press state 行同式）：认领时
    // 刻/起点供状态行算 ms/disp；.changed 只记
    // 首条防刷屏。
    private var pressStart: CFAbsoluteTime = 0
    private var pressOrigin: CGPoint = .zero
    private var changedLogged = false

    override init() {
        super.init()
        let lp = UILongPressGestureRecognizer(
            target: self,
            action: #selector(handle(_:)))
        lp.minimumPressDuration = 0.48
        lp.allowableMovement = 10
        lp.cancelsTouchesInView = false
        lp.delegate = self
        recognizer = lp
    }

    /// 命中过滤：触点落在头像帧内才认领本次触
    /// 摸；帧外（编辑器其余一切触摸）不认领、不
    /// 打点（帧外是常态，逐触打点即刷屏）。认领
    /// 落行留痕——「识别器收到了触摸」与「从未收
    /// 到」在 Diag 上可分（[139] 零打点盲区根治）。
    func gestureRecognizer(
        _ gr: UIGestureRecognizer,
        shouldReceive touch: UITouch
    ) -> Bool {
        guard gr === recognizer,
              let host = recognizer.view,
              let src = frameSource
        else { return false }
        let frame = src.convert(src.bounds, to: host)
        let pt = touch.location(in: host)
        guard frame.contains(pt) else { return false }
        pressStart = CFAbsoluteTimeGetCurrent()
        pressOrigin = pt
        changedLogged = false
        DiagLog.shared.log(.trace,
            "\(tag) avatar press target "
            + "x=\(Int(pt.x)) y=\(Int(pt.y))")
        return true
    }

    /// 并行姿态全放开（DragPressEngine 同口径）：
    /// 钮本体点按、坞内其余识别器与本识别器并行
    /// 识别，谁也不许互斥强杀谁；长按成败只由计
    /// 时与位移两条明文路径裁决。
    func gestureRecognizer(
        _ gr: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith
            other: UIGestureRecognizer
    ) -> Bool {
        return gr === recognizer
    }

    /// 状态行（与 DRAG press state 同式）：state
    /// 全名 + ms（距认领）+ disp（距认领点位
    /// 移）——真机导出按此一行即可指认死法（未
    /// began 即 failed/cancelled、began 后 ms 与
    /// 0.48 的关系、disp 是否越 10）。
    private func logState(
        _ r: UILongPressGestureRecognizer,
        ms: Int, disp: Int
    ) {
        let name: String
        switch r.state {
        case .possible: name = "possible"
        case .began: name = "began"
        case .changed: name = "changed"
        case .ended: name = "ended"
        case .cancelled: name = "cancelled"
        case .failed: name = "failed"
        @unknown default: name = "other"
        }
        DiagLog.shared.log(.trace,
            "\(tag) avatar press state=\(name) "
            + "ms=\(ms) disp=\(disp)")
    }

    @objc func handle(
        _ r: UILongPressGestureRecognizer) {
        let ms = pressStart > 0
            ? Int((CFAbsoluteTimeGetCurrent()
                   - pressStart) * 1000)
            : -1
        var disp = -1
        if let host = r.view {
            let p = r.location(in: host)
            disp = Int(hypot(p.x - pressOrigin.x,
                             p.y - pressOrigin.y))
        }
        if r.state == .changed {
            if !changedLogged {
                changedLogged = true
                logState(r, ms: ms, disp: disp)
            }
        } else {
            logState(r, ms: ms, disp: disp)
        }
        if r.state == .began {
            onPress()
        }
    }
}

/// 头像长按注册锚点（DragPressAnchor 后继形）：
/// 0 尺寸寄生视图挂头像钮 background（帧 = 钮
/// 帧），只负责把识别器装到其祖先链顶端视图
/// （窗口下最高祖先——标题坞与钮的保证共同祖
/// 先）并以本视图为命中帧源；自身不参与命中、
/// 不持手势语义（语义在 AvatarPressRecognizer
/// 与 EditorHeaderView 两单点）。
///
/// 挂载机制（fix_avatar_press_attach_20261216
/// 整替）：旧路首帧 update 未入窗时注册 5s 轮询
/// 等待、到期记 timeout warn——SwiftUI 离屏预
/// 渲染实例永不入窗，每次冷启/回前台必刷一行
/// 假异常（真机 12-15 日志 15 次、12-16 多次复
/// 现），且入窗本有系统生命周期回调、轮询等待
/// 是错机制。整替为事件驱动：锚点视图以
/// didMoveToWindow/didMoveToSuperview/layout-
/// Subviews 三事件驱动挂载裁决单点——入窗即
/// 挂、离窗即摘、离屏实例不启动任何等待不记
/// 行（收不到触摸的实例不挂载是正确终局而非
/// 异常）；在窗却无宿主祖先才记 warn 真异常行。
final class AvatarPressAnchorView: UIView {
    weak var coordinator:
        AvatarPressAnchor.Coordinator?

    override func didMoveToWindow() {
        super.didMoveToWindow()
        coordinator?.syncAttach(view: self)
    }

    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        coordinator?.syncAttach(view: self)
    }

    /// 祖先被 SwiftUI 换父时锚点自身两回调不
    /// 触发、但帧必变：布局事件兜底复核宿主身
    /// 份（裁决单点内恒等检查，宿主未变即零动
    /// 作，不构成轮询）。
    override func layoutSubviews() {
        super.layoutSubviews()
        coordinator?.syncAttach(view: self)
    }
}

struct AvatarPressAnchor: UIViewRepresentable {
    /// 记行分面标签（默认 EDIT 与既有调用点逐字等
    /// 价；首页头像传 "HOME"，见识别器 tag 注）。
    var tag: String = "EDIT"
    var onPress: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context)
        -> AvatarPressAnchorView {
        let v = AvatarPressAnchorView()
        v.backgroundColor = .clear
        v.isUserInteractionEnabled = false
        v.coordinator = context.coordinator
        return v
    }

    func updateUIView(_ v: AvatarPressAnchorView,
                      context: Context) {
        context.coordinator.update(anchor: self,
                                   view: v)
    }

    static func dismantleUIView(
        _ v: AvatarPressAnchorView,
        coordinator: Coordinator) {
        v.coordinator = nil
        coordinator.detach()
    }

    final class Coordinator {
        private var press: AvatarPressRecognizer?
        private weak var hostView: UIView?
        /// 最新注册参数（update 每次刷新；入窗
        /// 回调以此补装，恒最新一份）。
        private var latest: AvatarPressAnchor?
        /// 在窗无宿主祖先的真异常 warn 去重：同
        /// 一入窗回合只记一行，离窗/挂载成功即
        /// 复位（决策点保留一行、不刷屏）。
        private var anomalyWarned = false

        /// 祖先链顶端（窗口下最高视图）：标题坞
        /// 头像钮与锚点的保证共同祖先——中间层
        /// 是否为共同祖先随 SwiftUI 承载结构变
        /// 化、不可假设（DragPressAnchor 的滚动
        /// 视图是语义祖先、此处无对应物），故恒
        /// 取顶端，命中由帧过滤收口。
        private func topHost(
            from view: UIView) -> UIView? {
            guard view.window != nil else {
                return nil
            }
            var top: UIView? = nil
            var cur: UIView? = view.superview
            while let c = cur {
                if c is UIWindow { break }
                top = c
                cur = c.superview
            }
            return top
        }

        func update(anchor: AvatarPressAnchor,
                    view: UIView) {
            latest = anchor
            if press == nil {
                press = AvatarPressRecognizer()
            }
            press?.onPress = anchor.onPress
            press?.tag = anchor.tag
            press?.frameSource = view
            syncAttach(view: view)
        }

        /// 挂载裁决单点（update 与三生命周期事
        /// 件共用）：未入窗（离屏预渲染/离窗）
        /// 即摘识别器且不记行；在窗则认顶端宿
        /// 主挂载（宿主变更先摘旧再挂新）；在
        /// 窗却无宿主祖先（视图直挂窗口）是真
        /// 异常、warn 一行留痕不静默。
        func syncAttach(view: UIView) {
            guard let latest else { return }
            guard view.window != nil else {
                if let host = hostView,
                   let rec = press?.recognizer {
                    host.removeGestureRecognizer(rec)
                }
                hostView = nil
                anomalyWarned = false
                return
            }
            guard let host = topHost(from: view)
            else {
                if !anomalyWarned {
                    anomalyWarned = true
                    DiagLog.shared.log(.warn,
                        "\(latest.tag) avatar press attach failed (in window, no host ancestor) src=avatar-press")
                }
                return
            }
            anomalyWarned = false
            if host !== hostView {
                if let old = hostView,
                   let rec = press?.recognizer {
                    old.removeGestureRecognizer(rec)
                }
                hostView = host
                if let rec = press?.recognizer {
                    host.addGestureRecognizer(rec)
                }
                DiagLog.shared.log(.trace,
                    "\(latest.tag) avatar press attached")
            }
        }

        func detach() {
            latest = nil
            anomalyWarned = false
            if let host = hostView,
               let rec = press?.recognizer {
                host.removeGestureRecognizer(rec)
            }
            hostView = nil
            press = nil
        }
    }
}

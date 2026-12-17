import SwiftUI
import UIKit

// ── 系统原生右滑返回（feat_nav_swipe_back）──────────
// 全应用口径是系统导航栏恒隐 + 各页自带悬浮返回钮
// （首页/设置/诊断 .toolbar(.hidden)，编辑页/图片页
// setNavigationBarHidden）。该形态下系统
// interactivePopGestureRecognizer 恒不开始：基线
// 编辑页/设置页边缘右滑双面不返回；接管其 delegate
// 后 Diag 实证 install 在位（prev=_UINavigation-
// InteractiveTransition、enabled=1）而 shouldBegin
// 从未被问（Revyl 模拟器 2026-12-09，对照组系统
// 设置 App 同法拖拽可返回，合成手势本身无碍）——
// 识别器在 SwiftUI 托管导航下收不到边缘触点，改
// delegate 无效，整替机制：
//   - 自有左缘 pan 识别器（window 层）
//     挂导航控制器视图，驱动系统转场：began 即
//     popViewController + UIPercentDrivenInteractive-
//     Transition 跟手，ended 按进度/速度 finish 或
//     cancel——转场动画本体仍是系统 pop 动画；
//   - 导航 delegate 由本门承接并转发 SwiftUI 原
//     delegate（willShow/didShow/动画控制器全转发），
//     destination 绑定回写等 SwiftUI 导航状态同步
//     不受影响；
//   - 栈深 >1 且无转场在飞才放行——根页右滑恒否决、
//     push/pop 动画窗内恒否决；非边缘横滑不经本
//     识别器（边缘约束），编辑页内横滑/选区/卡块
//     手势判定零触碰，列表左滑删除在根层无关；
//   - pop 落定收口走既有面：编辑页/图片页
//     viewDidDisappear「已无导航控制器」判定、设置
//     页 destination 绑定回写，与返回钮同路；交互
//     取消时导航控制器仍在，不误报收口。
// 安装点（SwiftUI 会在导航更新时重置 delegate，
// 故多点重申、幂等）：转场宿主 attach、编辑/图片
// 承载 viewWillAppear 与 viewDidAppear、设置族
// ChromeView 背景探针。裁决与转场决策记 NAVSWIPE
// 行（install/begin/finish/cancel/deny+栈深）。

/// 右滑返回门（单例保活：手势与导航 delegate 均
/// 弱引用，本门须自持；全应用单一导航栈，一席）。
final class NavSwipeBackGate: NSObject,
    UIGestureRecognizerDelegate,
    UINavigationControllerDelegate {
    static let shared = NavSwipeBackGate()

    private weak var nav: UINavigationController?
    private weak var origDelegate:
        UINavigationControllerDelegate?
    private weak var edgePan: UIPanGestureRecognizer?
    private var percent: UIPercentDrivenInteractiveTransition?

    /// 安装/重申（幂等）：只登记导航与原 delegate、
    /// 停用失效的系统 pop 识别器防双演、左缘识别
    /// 器挂导航视图。delegate 不常驻接管——常驻
    /// 接管实证杀死 SwiftUI destination 的进入过
    /// 渡（fix_nav_push_animation：接管时 push
    /// willShow animated=0、停用接管连拍抓到滑入
    /// 中间帧；转发 animationControllerFor/will-
    /// Show 亦不恢复，协调器认 delegate 身份）。
    /// 本门只在右滑 pop 期间临时接管（began 换
    /// 入、didShow 归还），push 全程归 SwiftUI。
    static func install(on nav: UINavigationController) {
        let gate = shared
        gate.nav = nav
        if nav.delegate !== gate {
            if gate.origDelegate !== nav.delegate {
                DiagLog.shared.log(.info,
                    "NAVSWIPE install prev="
                    + (nav.delegate.map {
                        String(describing: type(of: $0))
                    } ?? "nil")
                    + " stack=\(nav.viewControllers.count)")
            }
            gate.origDelegate = nav.delegate
        }
        nav.interactivePopGestureRecognizer?.isEnabled = false
        // 挂 window 层：导航视图层识别器实证收不到
        // 边缘触点（shouldBegin 从未被问），window
        // 是触点分发根，边缘判定仍由识别器自带。
        let host: UIView = nav.view.window ?? nav.view
        if gate.edgePan == nil
            || gate.edgePan?.view !== host {
            gate.edgePan?.view?.removeGestureRecognizer(
                gate.edgePan!)
            // 普通 pan 而非 ScreenEdgePan：后者在
            // SwiftUI 滚动面内恒不开始（touch 实证
            // 收到、begin 从未触发）；边缘判定改在
            // shouldBegin 按触点 x 把关（见下）。
            let pan = UIPanGestureRecognizer(
                target: gate,
                action: #selector(gate.edgePanChanged))
            pan.maximumNumberOfTouches = 1
            pan.delegate = gate
            host.addGestureRecognizer(pan)
            gate.edgePan = pan
            DiagLog.shared.log(.info,
                "NAVSWIPE attach host="
                + String(describing: type(of: host))
                + " frame=\(Int(host.bounds.width))x"
                + "\(Int(host.bounds.height))")
        }
    }

    @objc private func edgePanChanged(
        _ gr: UIPanGestureRecognizer) {
        guard let nav else { return }
        let width = max(nav.view.bounds.width, 1)
        let tx = gr.translation(in: nav.view).x
        switch gr.state {
        case .began:
            percent = UIPercentDrivenInteractiveTransition()
            // 开始瞬间临时接管导航 delegate（pop 落
            // 定 didShow 归还）：percent 交互控制器
            // 须经本门查询，pop 才可跟手取消（小拖
            // 也整退实证）；常驻接管杀 push 进入过
            // 渡，见 install 注。
            Self.install(on: nav)
            if nav.delegate !== self {
                origDelegate = nav.delegate
                nav.delegate = self
            }
            DiagLog.shared.log(.info,
                "NAVSWIPE begin stack="
                + "\(nav.viewControllers.count)")
            nav.popViewController(animated: true)
        case .changed:
            percent?.update(min(max(tx / width, 0), 1))
        case .ended, .cancelled:
            let progress = tx / width
            let velocity = gr.velocity(in: nav.view).x
            if gr.state == .ended,
               progress > 0.35
                || (progress > 0.25 && velocity > 500) {
                DiagLog.shared.log(.info,
                    "NAVSWIPE finish progress="
                    + String(format: "%.2f", progress))
                percent?.finish()
            } else {
                DiagLog.shared.log(.info,
                    "NAVSWIPE cancel progress="
                    + String(format: "%.2f", progress))
                percent?.cancel()
            }
            percent = nil
        default:
            break
        }
    }

    /// 边缘触点接收实证（只记左缘 32pt 内触点，
    /// 判读识别器到底收不收得到触点）。
    func gestureRecognizer(
        _ gr: UIGestureRecognizer,
        shouldReceive touch: UITouch) -> Bool {
        let x = touch.location(in: gr.view).x
        if x < 32 {
            DiagLog.shared.log(.info,
                "NAVSWIPE touch x=\(Int(x)) stack="
                + "\(nav?.viewControllers.count ?? -1)")
        }
        return true
    }

    func gestureRecognizerShouldBegin(
        _ gr: UIGestureRecognizer) -> Bool {
        guard let nav else { return false }
        // 边缘把关：触点须在左缘 40pt 内且横向
        // 为主（pan 开始时触点已移动数 pt，阈值
        // 宽于系统边缘带；非边缘横滑恒否决）。
        let loc = gr.location(in: gr.view)
        if loc.x > 40 {
            return false
        }
        if let pan = gr as? UIPanGestureRecognizer {
            let v = pan.velocity(in: gr.view)
            if v.x <= 0 || abs(v.y) > v.x {
                return false
            }
        }
        let depth = nav.viewControllers.count
        if depth <= 1 {
            DiagLog.shared.log(.info,
                "NAVSWIPE deny reason=root stack=\(depth) src=app-navswipe")
            return false
        }
        if nav.transitionCoordinator != nil {
            DiagLog.shared.log(.info,
                "NAVSWIPE deny reason=transition "
                + "stack=\(depth) src=app-navswipe")
            return false
        }
        return true
    }

    /// 与页内滚动/拖拽识别器同时识别：边缘触点先被
    /// 编辑页滚动面认领时右滑不得被饿死；转场开始
    /// 后系统接管视图，页内手势随取消收口。
    func gestureRecognizer(
        _ gr: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith
        other: UIGestureRecognizer) -> Bool {
        true
    }

    /// 页内识别器须等右滑失败才开始（实证：仅同时
    /// 识别不够——对方 delegate 不放行时先开始者
    /// 胜，滚动面间歇抢先，右滑时灵时不灵；按触点
    /// 位置设门亦不可靠，查询时触点已移出边缘）。
    /// 非边缘触点本识别器在落点即失败，页内手势
    /// 零延迟；边缘触点若非右滑（点按/纵滑）本
    /// 识别器快速失败，页内手势随后照常开始。
    func gestureRecognizer(
        _ gr: UIGestureRecognizer,
        shouldBeRequiredToFailBy
        other: UIGestureRecognizer) -> Bool {
        true
    }

    // ── 导航 delegate：交互控制器自答，其余全转发
    // SwiftUI 原 delegate（状态同步零影响）──

    func navigationController(
        _ navigationController: UINavigationController,
        interactionControllerFor animationController:
            UIViewControllerAnimatedTransitioning)
        -> UIViewControllerInteractiveTransitioning? {
        percent
    }

    func navigationController(
        _ navigationController: UINavigationController,
        animationControllerFor operation:
            UINavigationController.Operation,
        from fromVC: UIViewController,
        to toVC: UIViewController)
        -> UIViewControllerAnimatedTransitioning? {
        // 右滑交互中须自答动画控制器：原 delegate
        // 返回 nil（系统动画）时 interaction-
        // ControllerFor 不被查询，percent 无从
        // 驱动、pop 不可取消（29pt 小拖整退实证）。
        // 自答系统式 pop 动画（右滑出+左页视差
        // 归位），percent 跟手与 cancel 才成立；
        // 非右滑转场全转发原 delegate 不变。
        if percent != nil, operation == .pop {
            return NavSwipePopAnimator()
        }
        let animator = origDelegate?.navigationController?(
            navigationController,
            animationControllerFor: operation,
            from: fromVC, to: toVC)
        DiagLog.shared.log(.info,
            "NAVTRANS animator op="
            + "\(operation.rawValue)"
            + " orig="
            + (origDelegate.map {
                String(describing: type(of: $0))
            } ?? "nil")
            + " ret="
            + (animator.map {
                String(describing: type(of: $0))
            } ?? "nil")
            + " stack="
            + "\(navigationController.viewControllers.count)")
        return animator
    }

    func navigationController(
        _ navigationController: UINavigationController,
        willShow viewController: UIViewController,
        animated: Bool) {
        DiagLog.shared.log(.info,
            "NAVTRANS willShow animated=\(animated ? 1 : 0)"
            + " to="
            + String(describing: type(of: viewController))
            + " stack="
            + "\(navigationController.viewControllers.count)"
            + " coord="
            + "\(navigationController.transitionCoordinator != nil ? 1 : 0)")
        origDelegate?.navigationController?(
            navigationController,
            willShow: viewController, animated: animated)
    }

    func navigationController(
        _ navigationController: UINavigationController,
        didShow viewController: UIViewController,
        animated: Bool) {
        origDelegate?.navigationController?(
            navigationController,
            didShow: viewController, animated: animated)
        // pop 落定（finish/cancel 同路）归还
        // delegate 给 SwiftUI 协调器，后续 push
        // 进入过渡不受本门影响。
        if percent == nil,
           navigationController.delegate === self {
            navigationController.delegate = origDelegate
            DiagLog.shared.log(.info,
                "NAVSWIPE delegate restored stack="
                + "\(navigationController.viewControllers.count)")
        }
    }

    override func responds(to aSelector: Selector!) -> Bool {
        super.responds(to: aSelector)
            || (origDelegate?.responds(to: aSelector)
                ?? false)
    }

    override func forwardingTarget(
        for aSelector: Selector!) -> Any? {
        if let origDelegate,
           origDelegate.responds(to: aSelector) {
            return origDelegate
        }
        return super.forwardingTarget(for: aSelector)
    }
}

/// 系统式 pop 动画（右滑交互专用）：去页右滑出
/// 屏、来页自 -30% 视差位归位，时长对齐系统
/// 0.35s；取消时 percent 驱动回滚，complete-
/// Transition 按 transitionWasCancelled 收口。
final class NavSwipePopAnimator: NSObject,
    UIViewControllerAnimatedTransitioning {
    func transitionDuration(
        using context: UIViewControllerContextTransitioning?
    ) -> TimeInterval { 0.35 }

    func animateTransition(
        using context: UIViewControllerContextTransitioning
    ) {
        guard let fromVC = context.viewController(
                forKey: .from),
              let toVC = context.viewController(
                forKey: .to) else {
            context.completeTransition(false)
            return
        }
        let container = context.containerView
        let width = container.bounds.width
        toVC.view.frame = container.bounds
        toVC.view.transform = CGAffineTransform(
            translationX: -width * 0.3, y: 0)
        container.insertSubview(toVC.view,
                                belowSubview: fromVC.view)
        fromVC.view.layer.shadowColor =
            UIColor.black.cgColor
        fromVC.view.layer.shadowOpacity = 0.25
        fromVC.view.layer.shadowRadius = 12
        fromVC.view.layer.shadowOffset =
            CGSize(width: -4, height: 0)
        UIView.animate(
            withDuration: transitionDuration(using: context),
            delay: 0, options: .curveLinear,
            animations: {
                fromVC.view.transform =
                    CGAffineTransform(
                        translationX: width, y: 0)
                toVC.view.transform = .identity
            }, completion: { _ in
                let cancelled =
                    context.transitionWasCancelled
                fromVC.view.transform = .identity
                toVC.view.transform = .identity
                fromVC.view.layer.shadowOpacity = 0
                if cancelled {
                    toVC.view.removeFromSuperview()
                }
                context.completeTransition(!cancelled)
            })
    }
}

/// 设置族右滑返回探针：挂 ChromeView 背景，入窗/
/// 更新时沿响应链找导航控制器并重申右滑门（与
/// EditorNavProbe 同式；不参与命中）。
struct NavSwipeBackProbe: UIViewRepresentable {
    func makeUIView(context: Context) -> ProbeView {
        let v = ProbeView()
        v.isUserInteractionEnabled = false
        return v
    }

    func updateUIView(_ v: ProbeView, context: Context) {
        v.tryInstall()
    }

    final class ProbeView: UIView {
        override func didMoveToWindow() {
            super.didMoveToWindow()
            tryInstall()
        }

        func tryInstall() {
            guard window != nil else { return }
            var r: UIResponder? = self
            while let cur = r {
                if let vc = cur as? UIViewController,
                   let nav = vc.navigationController {
                    NavSwipeBackGate.install(on: nav)
                    return
                }
                r = cur.next
            }
        }
    }
}

// ── 编辑器转场宿主本体 ──
// 自 MomentEditorTransition.swift 按作用拆分迁出（只移不改）：
// ImageHostingController + EditorTransitionHost。

import SwiftUI
import UIKit
import Combine

/// 图片页承载控制器（编辑器 imageTarget 的呈现已由
/// 宿主接管，见 EditorTransitionHost.observeImage）。
final class ImageHostingController: UIHostingController<ImagePageView> {
    var onRemoved: (() -> Void)?
    /// 文字大小 App 档的宿主 trait 同步订阅
    /// （feat_text_size）：与编辑承载同式自钉
    /// （标题面随有效类别走）。
    private var fontTraitSink: AnyCancellable?

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fontTraitSink = FontHub.shared
            .traitOverrideSink(for: self)
        navigationController?.setNavigationBarHidden(
            true, animated: false)
        if let nav = navigationController {
            NavSwipeBackGate.install(on: nav)
        }
        // 状态栏面登记（impl_statusbar_native_
        // adaptation）：图片面走引擎内建输入（像
        // 素保底源由图面 ZoomableImageView 注册，
        // 覆盖不达回落页背景），本承载不 override。
        StatusBarEngine.shared.beginSurface(.image)
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if navigationController == nil {
            fontTraitSink = nil
            StatusBarEngine.shared.endSurface(.image)
            onRemoved?()
        }
    }
}

final class EditorTransitionHost {
    private weak var navController: UINavigationController?
    private var sessions: [ObjectIdentifier: Session] = [:]

    private final class Session {
        let editor: EditorModel
        let kind: String
        let t0: CFAbsoluteTime
        var tBuild: CFAbsoluteTime = 0
        var tEnd: CFAbsoluteTime = 0
        var logged = false
        weak var hostVC: EditorHostingController?
        weak var imageVC: ImageHostingController?
        var cancellables: Set<AnyCancellable> = []

        init(editor: EditorModel, kind: String,
             t0: CFAbsoluteTime) {
            self.editor = editor
            self.kind = kind
            self.t0 = t0
        }
    }

    /// 探针登记（同一控制器重复登记无副作用）。
    /// 每次登记重申系统右滑返回裁决门（探针随首页
    /// 更新反复抵达，防 SwiftUI 导航更新重置手势
    /// delegate 后右滑再失效，见 NavSwipeBackGate）。
    func attach(navController nav: UINavigationController) {
        if navController !== nav {
            navController = nav
        }
        NavSwipeBackGate.install(on: nav)
    }

    /// 背景就绪门超时（fix_bg_first_entry_
    /// flash）：冷派生实测量级（附件读 + 解码
    /// + 模糊，BGTIME 账）恒远低于此值；超时
    /// 只作派生异常悬挂的确定性回落（照常呈
    /// 现、图未就绪窗口与旧失败语义同），
    /// BGPREP timeout 行记账、不静默。
    private static let bgPrepTimeoutMs = 1500
    /// 就绪门在飞加载器（落定/超时即释）。
    private var bgPrepLoader: BgVisualLoader?

    /// 背景就绪门（fix_bg_first_entry_flash
    /// 根治点）：图背景篇在呈现发起前先把视觉
    /// 派生备妥。定因：编辑器首帧构建本在转
    /// 场窗外完成（本宿主 loadViewIfNeeded
    /// 前置），唯背景派生不在此纪律内——冷
    /// 首入时背景层 apply 探 bgCache 未命中
    /// 即转异步（图面 alpha=0、只剩底色），
    /// 而 push 不等派生、转场首帧就是空态
    /// （图背景篇底色多为默认根色，用户实报
    /// 闪默认背景色 10–20ms；第二次进缓存直
    /// 达、首帧完整，故无闪）。本门把派生前
    /// 移到呈现之前：与背景层共用 BgVisual-
    /// Loader/MediaDecode 派生单点备妥缓存，
    /// 落定后 apply 必走 via=cache 同步直达、
    /// 首帧即完整背景——与「延展未就位前整
    /// 幅不呈现」「落焦认领挡在转场后」同哲
    /// 学。等待发生在首页仍完整显示期间：同
    /// 一段耗时由「转场中闪空」换成「呈现同
    /// 等延后」，不新增总时长。决策全记
    /// BGPREP（cache 零等待 / async 实等 ms /
    /// failed / timeout 回落）。无图篇（纯色/
    /// 默认背景）apply 恒同步、无门直行、行
    /// 为逐值不变。
    private func prepareBackground(
        _ editor: EditorModel,
        proceed: @escaping () -> Void) {
        guard let fid = editor.bgImageFileId else {
            proceed()
            return
        }
        let key = ImageSourceKey(fileId: fid,
                                 urlString: nil)
        if MediaDecode.cachedBgVisual(for: key)
            != nil {
            DiagLog.shared.log(.trace,
                "BGPREP fid=\(fid) ms=0 via=cache")
            proceed()
            return
        }
        // 锁定图背景篇（过渡批二）：门面先呈、
        // 正文（含背景）揭示前不可见——点开不
        // 等派生（旧路最长等 1500ms 且首页无
        // 反馈），立即呈现锁定门，派生在验证
        // 在飞期并行备妥进缓存，解锁揭示时
        // apply 走 via=cache；未备妥则背景层
        // 既有异步路收口、不新增等待。loader
        // 由 settle 闭包强引至落定自释。
        if editor.locked,
           !NoteLockSession.shared
               .isUnlocked(editor.item.id) {
            let loader = BgVisualLoader()
            let t0 = CFAbsoluteTimeGetCurrent()
            loader.loadAndSettle(
                fileId: fid,
                library: editor.library) { v in
                _ = loader
                DiagLog.shared.log(.trace,
                    "BGPREP fid=\(fid) ms="
                    + "\(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))"
                    + " via=lock-parallel"
                    + (v == nil ? "-failed" : ""))
            }
            DiagLog.shared.log(.trace,
                "BGPREP fid=\(fid) ms=0"
                + " via=lock-nowait")
            proceed()
            return
        }
        let t0 = CFAbsoluteTimeGetCurrent()
        let loader = BgVisualLoader()
        bgPrepLoader = loader
        var done = false
        let finish: (String) -> Void =
            { [weak self] via in
            guard !done else { return }
            done = true
            if let self, self.bgPrepLoader === loader {
                self.bgPrepLoader = nil
            }
            let waitedMs = Int(
                (CFAbsoluteTimeGetCurrent() - t0)
                * 1000)
            DiagLog.shared.log(.trace,
                "BGPREP fid=\(fid) ms=\(waitedMs)"
                + " via=" + via)
            proceed()
        }
        loader.loadAndSettle(
            fileId: fid, library: editor.library) { v in
            finish(v != nil ? "async" : "failed")
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + .milliseconds(
                Self.bgPrepTimeoutMs)) {
            [weak self] in
            guard !done else { return }
            done = true
            if let self, self.bgPrepLoader === loader {
                self.bgPrepLoader = nil
            }
            DiagLog.shared.log(.info,
                "BGPREP timeout fid=\(fid) ms="
                + "\(Self.bgPrepTimeoutMs) src=bg-prep")
            proceed()
        }
    }

    /// 转场在飞发布（fix_create_transition_
    /// flicker）：push 在飞期间为 true、落定
    /// （completion/取消/无协调器直落/会话收
    /// 口兜底）归 false。首页 ListView 经
    /// NavState 观察本面、在飞期间冻结行集派
    /// 生——0.9.50 定案「新行插入不与转场共
    /// 演」此前只由 disablesAnimations 事务禁
    /// 动画，差分的布局应用仍落在转场窗内：
    /// 0.9.97 真机实证新建回合的归组/行派生
    /// 在 dest 后 6ms 落、窗内封面细胞换挂
    /// （一出一入）+ 新挂封面异步呈图 68ms
    /// ——即用户实报的过渡闪。冻结把变更的呈
    /// 现统一推到落定后一趟（编辑器已盖满、
    /// 不可见），与落焦认领的转场后门控同哲
    /// 学。回调由 NavState 接线（宿主不反向
    /// 依赖首页状态类型）；同一时刻至多一席
    /// 在飞（会话串行呈现），令牌防迟到的旧
    /// 落定误清新在飞。
    var onFlightChange: ((Bool) -> Void)?
    private var flightSession: ObjectIdentifier?

    private func setFlight(_ on: Bool,
                           session: Session) {
        let oid = ObjectIdentifier(session)
        if on {
            flightSession = oid
            onFlightChange?(true)
        } else if flightSession == oid {
            flightSession = nil
            onFlightChange?(false)
        }
    }

    // ── 呈现入口 ──────────────────────────────────────

    /// push 打开编辑器（kind: create/open）。编辑器在
    /// push 前完成首帧构建；新建篇的落焦认领等转场
    /// completion 后由门控放行（见 transitionCompleted）。
    func pushEditor(_ editor: EditorModel, kind: String,
                    onOpenMemo: @escaping (MemoItem) -> Void) {
        guard let nav = navController else {
            // 探针尚未登记（理论上只在首帧前一瞬）：经
            // 入树等待共享工具（ViewTreeWait）等 attach
            // 落定后重入本入口——逐帧复查、到期（1s，
            // 与旧 20×0.05 同预算）未登记则留痕放弃。
            // 旧 0.05s×20 定时重试已收口（补丁债偿还
            // 批一 A-5）。
            ViewTreeWait.shared.wait(
                condition: { [weak self] in
                    self?.navController != nil
                },
                action: { [weak self] in
                    self?.pushEditor(editor, kind: kind,
                                     onOpenMemo: onOpenMemo)
                },
                onTimeout: {
                    DiagLog.shared.log(.error,
                        "TRANSITION attach missing "
                        + "kind=\(kind) src=editor-transition")
                })
            return
        }
        let t0 = CFAbsoluteTimeGetCurrent()
        // CREATE dest 戳单点收敛于此（呈现发起点 == 旧
        // nav.dest 置位点，同回合）：仅新建篇带计时痕，
        // 普通打开在 noteCreateDest 内 guard 自行跳过。
        editor.noteCreateDest()
        let session = Session(editor: editor, kind: kind, t0: t0)
        // 背景就绪门（fix_bg_first_entry_flash）：图背景
        // 篇先行备妥派生再建承载——无图/缓存命中同回合
        // 直达（呈现时序逐值不变），冷首入等派生落定后
        // 回到主线程续行；编排本体在 proceedPush、逐字
        // 沿旧。
        prepareBackground(editor) { [weak self] in
            self?.proceedPush(session: session, nav: nav,
                              onOpenMemo: onOpenMemo)
        }
    }

    /// push 编排本体（背景就绪门后行）：建承载 → 在席
    /// 登记 → 首帧前置 → push → 落定收口，与旧
    /// pushEditor 后段逐字等价（fix_bg_first_entry_
    /// flash 只前移发起点、编排零改）。
    private func proceedPush(
        session: Session, nav: UINavigationController,
        onOpenMemo: @escaping (MemoItem) -> Void) {
        let editor = session.editor
        let hc = makeEditorController(editor,
                                      onOpenMemo: onOpenMemo)
        session.hostVC = hc
        hc.onRemoved = { [weak self, weak session] in
            guard let session else { return }
            self?.endSession(session)
        }
        sessions[ObjectIdentifier(session)] = session
        // 在席登记（U0 地基）：桥/驱动据此判在席，
        // 登记点与会话点同回合，见 EditorSeatRegistry。
        EditorSeatRegistry.shared.seat(
            editor: editor, token: ObjectIdentifier(session))
        // 首帧前置：承载视图建好并强制布局一趟，SwiftUI
        // 首轮 body 与块视图安装都在转场窗外完成。
        hc.loadViewIfNeeded()
        hc.view.frame = nav.view.bounds
        hc.view.layoutIfNeeded()
        session.tBuild = CFAbsoluteTimeGetCurrent()
        observeImage(session, nav: nav)
        // 在飞置位先于 push：调用回合内先行的
        // 库变更发布（新建入列）与本置位同回合
        // 抵达首页派生点时，冻结已在位。
        setFlight(true, session: session)
        nav.pushViewController(hc, animated: true)
        if let coord = nav.transitionCoordinator {
            coord.animate(alongsideTransition: nil) {
                [weak self, weak session] ctx in
                guard let session else { return }
                session.tEnd = CFAbsoluteTimeGetCurrent()
                self?.setFlight(false,
                                 session: session)
                if ctx.isCancelled {
                    self?.logTransition(session)
                } else {
                    self?.transitionCompleted(session)
                }
            }
        } else {
            session.tEnd = CFAbsoluteTimeGetCurrent()
            setFlight(false, session: session)
            transitionCompleted(session)
        }
    }

    /// 关联笔记打开（编辑器内反链/wiki）：旧形态是同层
    /// 换 dest 内容（无 push 动画、返回直达列表），等价
    /// 实现为无动画替换栈顶承载控制器。栈顶不是编辑器
    /// 时退化为普通 push。
    func replaceTopEditor(
        _ editor: EditorModel,
        onOpenMemo: @escaping (MemoItem) -> Void) {
        guard let nav = navController,
              let top = nav.topViewController
                as? EditorHostingController,
              let old = sessions.values.first(where: {
                  $0.hostVC === top
              }) else {
            pushEditor(editor, kind: "link",
                       onOpenMemo: onOpenMemo)
            return
        }
        let t0 = CFAbsoluteTimeGetCurrent()
        let session = Session(editor: editor, kind: "link",
                              t0: t0)
        // 背景就绪门（fix_bg_first_entry_flash）：与
        // pushEditor 同门——关联打开无转场动画、冷派
        // 生窗口会整幅直呈，更须先行备妥；无图/缓存
        // 命中同回合直达。
        prepareBackground(editor) { [weak self] in
            self?.proceedReplace(session: session,
                                 old: old, nav: nav,
                                 onOpenMemo: onOpenMemo)
        }
    }

    /// 关联替换编排本体（背景就绪门后行）：与旧
    /// replaceTopEditor 后段逐字等价（fix_bg_first_
    /// entry_flash 只前移发起点、编排零改）。
    private func proceedReplace(
        session: Session, old: Session,
        nav: UINavigationController,
        onOpenMemo: @escaping (MemoItem) -> Void) {
        let editor = session.editor
        let hc = makeEditorController(editor,
                                      onOpenMemo: onOpenMemo)
        session.hostVC = hc
        hc.onRemoved = { [weak self, weak session] in
            guard let session else { return }
            self?.endSession(session)
        }
        sessions[ObjectIdentifier(session)] = session
        EditorSeatRegistry.shared.seat(
            editor: editor, token: ObjectIdentifier(session))
        hc.loadViewIfNeeded()
        hc.view.frame = nav.view.bounds
        hc.view.layoutIfNeeded()
        session.tBuild = CFAbsoluteTimeGetCurrent()
        observeImage(session, nav: nav)
        var stack = nav.viewControllers
        stack[stack.count - 1] = hc
        nav.setViewControllers(stack, animated: false)
        session.tEnd = CFAbsoluteTimeGetCurrent()
        // 旧会话的 onRemoved 会随旧控制器离开层级触发
        // endSession（订阅释放）；此处只需收新会话的尾。
        _ = old
        transitionCompleted(session)
    }

    // ── 内部 ──────────────────────────────────────────

    private func makeEditorController(
        _ editor: EditorModel,
        onOpenMemo: @escaping (MemoItem) -> Void)
        -> EditorHostingController {
        let view = EditorView(
            editor: editor,
            onOpenMemo: onOpenMemo,
            onClose: { [weak self] in
                self?.popTop()
            })
        let hc = EditorHostingController()
        hc.configure(editorView: view)
        return hc
    }

    private func popTop() {
        navController?.popViewController(animated: true)
    }

    /// 桥导航通道的关闭点（U0）：栈内有编辑器会话
    /// 时 pop 回根视图（列表）——图片页压在编辑器
    /// 之上时随栈一并退。编辑器消失收口走视图既
    /// 有 onDisappear（saveNow），与手势返回同路；
    /// 栈内无编辑器会话时回 false（调用方据在席事
    /// 实另行判读，不假成功）。
    @discardableResult
    func dismissSeatedEditor() -> Bool {
        guard let nav = navController else { return false }
        let inStack = sessions.values.contains { s in
            guard let hc = s.hostVC else { return false }
            return nav.viewControllers.contains {
                $0 === hc
            }
        }
        guard inStack else { return false }
        nav.popToRootViewController(animated: true)
        return true
    }

    /// 转场落定单点：开认领门（新建篇）+ 出 TRANSITION
    /// 行。带落焦的会话延迟 0.9s 出行，让 claim/kb 戳
    /// 先落（认领在开门后一轮更新内、键盘随后升起）。
    private func transitionCompleted(_ session: Session) {
        let editor = session.editor
        // 落定发布单点（A-7）：本点是全部呈现路径
        // （push completion / 关联替换）的唯一落定
        // 时刻，菜单预建等「落定后」事项经模型
        // settleTick 挂此事件，不再各自定时近似。
        editor.noteTransitionSettled()
        if editor.wantsInitialFocus {
            editor.openFocusGate()
            // 首拍更新未达块视图的兜底已收口至块视图
            // 入窗回调单点（BlockTextView.attempt-
            // InitialClaim 的 didMoveToWindow 触发面，
            // 补丁债偿还批一 A-1）：旧「0.2s 后无条件
            // 再开一次门」的定时近似删除——入窗是因
            // 果事件，认领在视图真入窗的瞬间发生。
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.9) { [weak self, weak session] in
                guard let session else { return }
                self?.logTransition(session)
            }
        } else {
            logTransition(session)
        }
    }

    /// 图片页呈现（代旧 navigationDestination）：编辑
    /// 器 imageTarget 置位即 push、清空即 pop、页面被
    /// 返回钮/手势关掉时反向清空 imageTarget——与旧绑
    /// 定语义逐项等价。
    private func observeImage(_ session: Session,
                              nav: UINavigationController) {
        let editor = session.editor
        editor.$imageTarget
            .sink { [weak self, weak session, weak nav] target in
                guard let self, let session, let nav
                else { return }
                if let target {
                    guard session.imageVC == nil,
                          nav.topViewController
                            === session.hostVC else { return }
                    let page = ImagePageView(
                        fileId: target.fileId,
                        urlString: target.urlString,
                        name: target.name,
                        library: editor.library,
                        onClose: { [weak self] in
                            self?.popTop()
                        })
                    let ivc = ImageHostingController(
                        rootView: page)
                    ivc.onRemoved = { [weak session] in
                        guard let session else { return }
                        session.imageVC = nil
                        if session.editor.imageTarget != nil {
                            session.editor.imageTarget = nil
                        }
                    }
                    session.imageVC = ivc
                    nav.pushViewController(ivc, animated: true)
                } else if let ivc = session.imageVC,
                          nav.topViewController === ivc {
                    nav.popViewController(animated: true)
                }
            }
            .store(in: &session.cancellables)
    }

    private func endSession(_ session: Session) {
        // 会话真终点收口（手势返回/桥关闭/关联
        // 替换同经此点，图片页压栈不达）：新建空
        // 笔记在此判丢弃，存量篇 saveNow 不变。
        // 离开重锁挂此真正离开点（批一）：图片
        // 页压栈只触发编辑页 onDisappear 不达本
        // 点、看图返回保持会话免重验；pop 到根/
        // 替换才重锁并递增验证代次（在飞成功迟
        // 到作废）。门面/正文两路同此单点。
        // onRemoved 恒主线程（viewDidDisappear），
        // 同步重锁须在 closeSession 前落定。
        MainActor.assumeIsolated {
            NoteLockSession.shared.relock(
                session.editor.item.id,
                src: "editor-leave")
        }
        session.editor.closeSession(via: "session-end")
        // 在飞兜底清（fix_create_transition_
        // flicker）：会话收口时其转场必已落定，
        // completion 万一未达也不许冻结滞留
        // （令牌不符恒空转）。
        setFlight(false, session: session)
        // 在席注销（U0）：带会话令牌，关联替换时旧
        // 会话后收口不会误清新会话的在席登记。
        EditorSeatRegistry.shared.unseat(
            token: ObjectIdentifier(session))
        session.cancellables.removeAll()
        sessions.removeValue(
            forKey: ObjectIdentifier(session))
    }

    /// TRANSITION 一行（时点相对 push 起点 ms）：
    /// build=首帧前置构建、anim=纯转场动画段（tBuild→
    /// tEnd）、firstblock=首块可见（首个块行 onAppear，
    /// 量测口径统一批新增——与 Web「点击→首块出现」
    /// 同口径的原生面，全 kind 通记、无块/未达记
    /// na）、claim/kb 取 CREATE 戳（dest 基准换算到
    /// push 基准差 <1ms，同回合）。单段动画的判据：
    /// anim ≈ 系统 push 时长且 claim > anim（认领必在
    /// 转场结束后）、kb > claim。
    private func logTransition(_ session: Session) {
        guard !session.logged else { return }
        session.logged = true
        let ed = session.editor
        func rel(_ t: CFAbsoluteTime) -> String {
            t > 0 ? "\(Int((t - session.t0) * 1000))" : "na"
        }
        let animSeg = (session.tBuild > 0
            && session.tEnd > session.tBuild)
            ? "\(Int((session.tEnd - session.tBuild) * 1000))"
            : "na"
        DiagLog.shared.log(.trace,
            "TRANSITION id=\(ed.item.id) "
            + "kind=\(session.kind) "
            + "build=\(rel(session.tBuild))ms "
            + "anim=\(animSeg)ms "
            + "firstblock=\(rel(ed.traceFirstBlock))ms "
            + "claim=\(rel(ed.traceClaim))ms "
            + "kb=\(rel(ed.traceKb))ms")
    }
}

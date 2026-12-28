import SwiftUI
import UIKit
import Combine

// ── 编辑器转场宿主（0.9.50 呈现重构）──────────────────
// 新建/打开笔记的呈现自此由 UIKit 单一转场拥有，不再
// 走 SwiftUI NavigationStack 的 navigationDestination
// push。三轮定案背景（fix_new_note_transition_round2
// + 0.9.48 真机 Diag）：业务分段（create/listpass/
// bodypass/kb）已全数干净，剩余卡顿在呈现机制本身——
// 旧形态下目标页在 push 动画窗内才构建、初始落焦认领
// 在安装帧触发，键盘动画于 dest 后 36–67ms 即起、与
// 约 350ms 的 push 动画全程重叠，用户体感为「接力式
// 两段过渡」。本宿主的编排（任一时刻只有一个动画）：
//   1. 转场开始前先把编辑器承载控制器建好并强制完成
//      首帧构建与布局（loadViewIfNeeded + layout），
//      首帧工作全部落在转场窗外；
//   2. UINavigationController push 一次完成（系统转
//      场，与旧 push 同一导航控制器、同一手势语义）；
//   3. 初始落焦认领由门控挡在转场 completion 之后：
//      completion 回调里 openFocusGate，块视图才认领，
//      键盘在页面落定后单独升起。
// 列表侧配合：新建入口在 ListView.createAndOpen 内以
// disablesAnimations 事务收敛（新行插入不与转场共演）。
// 返回路径确定性：页眉返回钮与图片页返回钮经 onClose/
// onBack 闭包直达本宿主的 pop，不依赖环境 dismiss 在
// 手动 push 承载控制器内的未定口径。
// TRANSITION 打点：每次呈现一行（push 起点/构建止/
// 转场止/首块可见/认领/键盘时点），下次 Diag 直接验
// 「单段动画」——claim/kb 时点取 EditorModel 的
// CREATE 计时戳（仅新建篇有戳，其余 kind 记 na，如
// 实）；firstblock 取首块行 onAppear 戳（全 kind 通
// 记，量测口径统一批——与 Web 开篇「首块出现」同
// 口径判读面，解析单源在桥 BridgeTransitionParser）。

/// 导航控制器探针：挂在首页根视图背景，视图入窗后沿
/// 响应链找到承载 NavigationStack 的 UINavigation
/// Controller 并登记给宿主。只登记、不动导航栈状态；
/// 探针视图不参与命中。
struct EditorNavProbe: UIViewRepresentable {
    var onAttach: (UINavigationController) -> Void

    func makeUIView(context: Context) -> ProbeView {
        let v = ProbeView()
        v.isUserInteractionEnabled = false
        v.onAttach = onAttach
        return v
    }

    func updateUIView(_ v: ProbeView, context: Context) {
        v.onAttach = onAttach
        v.tryAttach()
    }

    final class ProbeView: UIView {
        var onAttach: ((UINavigationController) -> Void)?

        override func didMoveToWindow() {
            super.didMoveToWindow()
            tryAttach()
        }

        func tryAttach() {
            guard window != nil, let onAttach else { return }
            var r: UIResponder? = self
            while let cur = r {
                if let vc = cur as? UIViewController,
                   let nav = vc.navigationController {
                    onAttach(nav)
                    return
                }
                r = cur.next
            }
        }
    }
}

/// 编辑器承载控制器（fix_bg_bottom_edge 承载重构立、
/// fix_bg_bottom_band_5 背景整面重构收官）：纯 UIKit
/// 容器——背景专层是 UIKit 视图（MemoBackground-
/// LayerView、恒居最下、禁命中、帧 = 容器 bounds），
/// 编辑器本体是其上的 UIHostingController（Editor-
/// View、背景显式 clear 透出专层）。沿革与定因：背
/// 景合成四代形态（树内 .background → 树内出血 →
/// 值输入呈递 → Form B 托管根专层）下底部带区两度
/// 装机复现——0.9.85 与 0.9.86 证据图量测逐值相同
/// （照片止于 825.7pt、底带 26.3pt、颜色随外观 =
/// 系统背景指纹），而两代的共同面只剩「合成活在
/// UIHostingController 的 SwiftUI 根里」：托管控
/// 制器向托管内容传播安全区、托管内 ignoresSafe-
/// Area 推不翻其底部应用（官方 safeAreaRegions
/// 才是开关），协商级满幅两轮落空。本批终局形态：
/// 背景整层离开 SwiftUI——帧由容器 bounds 赋值钉
/// 死、铺满由 BgFillPolicy 三态钉死（见背景层注）、
/// 值应用由 syncBackground 命令式单点同步、覆盖
/// 由 BGBAND 对渲染层条带自量测判读；本体树透明
/// 叠上、其根仍按自身安全区口径布局，前景几何/键
/// 盘账/viewH 逐值不变。系统导航栏恒隐（全应用口
/// 径，编辑页自带悬浮页眉）；真正离开导航栈（pop/
/// 被替换）时回调宿主收口会话。判定取「disappear
/// 后已无导航控制器」——交互式返回取消时导航控制
/// 器仍在，不误报。
final class EditorHostingController: UIViewController {
    var onRemoved: (() -> Void)?
    /// 在位承载弱引用（自检帧采样器取背景
    /// 层用，fix_bg_transition_flash）：view-
    /// DidLoad 置位、真离开收口与 deinit 清
    /// 除；同时只应有一席编辑器（会话模型
    /// 保证），弱引用不持活。
    static weak var active: EditorHostingController?
    /// 背景专层探针面（采样器只读）。
    var bgLayer: MemoBackgroundLayerView? { bgView }
    /// 编辑器本体托管（帧 = 容器 bounds）。
    private(set) var editorHost:
        UIHostingController<EditorView>!
    /// 背景专层（UIKit 视图、帧 = 容器 bounds、
    /// 恒居最下、禁命中在其自身构造内钉死）。
    private var bgView: MemoBackgroundLayerView!
    /// 背景值传播订阅（与 bgSink 分账：本订只管背
    /// 景值同步——见 armBgChangeSync 的 willSet
    /// 时序纪律，与出现重同步的掩盖路径已退役，
    /// 定界见 fix_bg_apply_instant 报告）。
    private var bgValueSink: AnyCancellable?
    /// 背景值变更的合并同步门（fix_bg_apply_
    /// instant）：@Published 在 willSet 发射，
    /// sink 内同步直读模型必得变更前旧值（本仓
    /// FontHub traitOverrideSink 同语义在案）——
    /// sink 只置此门，同步跳到下一主轮转以模型
    /// 现值执行；同回合多次落值（选色连清图）
    /// 合并为一次。链存活标志与控制器同寿（收
    /// 口时落下、待行跳转让行）。
    private var bgSyncPending = false
    private var bgChainAlive = false
    /// 背景判读面（editor.background）的注册属
    /// 主（场景/驱动读层应用面，注销只认属主）。
    private let bgSurfaceOwner = UUID()
    /// 带区自量测的待行工作项与去重键（BGBAND）。
    private var bandProbeWork: DispatchWorkItem?
    private var bandProbeKey = ""
    /// 交界自量测的待行工作项与去重键（BGSEAM）。
    private var seamProbeWork: DispatchWorkItem?
    private var seamProbeKey = ""
    /// 背景帧打点去重（BGHOST 行：尺寸落定/变化才记）。
    private var bgFrameSize = CGSize.zero
    /// 备忘底色变化订阅（状态栏数据自答的输入触
    /// 发）：编辑中途换底色即重估。
    private var bgSink: AnyCancellable?
    /// 文字大小 App 档的宿主 trait 同步订阅
    /// （feat_text_size，与 bgSink 同挂载点）：
    /// 本承载是独立呈现树，根托管的 trait 钉
    /// 是否穿透至此归真机终判——本处自钉保底，
    /// 与 FontHub 单点同值。
    private var fontTraitSink: AnyCancellable?

    /// 呈现接线单点（转场宿主 makeEditorController 唯
    /// 一调用，恒在 loadViewIfNeeded 之前）：建背景层
    /// 与编辑器托管；背景初值不在此处求值——由
    /// viewDidLoad 的首次 syncBackground 以模型现
    /// 值同步（与后续变更同一单点）。
    func configure(editorView: EditorView) {
        bgView = MemoBackgroundLayerView()
        editorHost = UIHostingController(
            rootView: editorView)
    }

    /// 背景值同步单点（命令式应用）：以模型现值调
    /// 背景层 apply——初值（viewDidLoad）与值变更
    /// （下一主轮转的合并跳）两路同出此点；apply
    /// 每次按入参全量重算、无成对值记忆（fix_bg_
    /// apply_instant）。应用实证与带区判读随
    /// BGAPPLY/BGBAND 落账（BGAPPLY 带 trig 触发
    /// 源，桥读即判变更那一刻链走没走通）。
    private func syncBackground(_ editor: EditorModel,
                                source: String) {
        bgView.apply(color: editor.bgColor,
                     fid: editor.bgImageFileId,
                     library: editor.library,
                     source: source)
    }

    /// 背景值变更链接线（fix_bg_apply_instant
    /// 根治点）：订阅两值发布——sink 内**不**直
    /// 接同步（发布在 willSet 发射、直读模型得旧
    /// 值，0.9.87 即时生效三度返工的断点本体：
    /// 同步以旧值调 apply、被成对值幂等吞掉，只
    /// 剩出现重同步读到真值，装机呈「重进才生
    /// 效」）；sink 只置合并门，跳到下一主轮转
    /// （setter 已落定）以模型现值同步。订阅生
    /// 命与控制器同寿（viewDidLoad 建、收口摘）。
    private func armBgChangeSync(
        _ editor: EditorModel) {
        bgChainAlive = true
        bgValueSink = Publishers.Merge(
            editor.$bgColor.map { _ in () },
            editor.$bgImageFileId.map { _ in () }
        ).sink { [weak self] _ in
            guard let self, self.bgChainAlive,
                  !self.bgSyncPending else { return }
            self.bgSyncPending = true
            DispatchQueue.main.async { [weak self] in
                guard let self, self.bgChainAlive
                else { return }
                self.bgSyncPending = false
                self.syncBackground(editor, source: "change")
                self.scheduleBandProbe()
                self.scheduleSeamProbe()
            }
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        Self.active = self
        guard let bgView, let editorHost else { return }
        // 层序 = 背景专层在下、本体在上（帧 = bounds
        // + autoresizing 跟随；背景层禁命中在其自身
        // 构造内钉死，不经容器逐项设置）。
        view.addSubview(bgView)
        bgView.frame = view.bounds
        bgView.autoresizingMask =
            [.flexibleWidth, .flexibleHeight]
        bgView.onSettled = { [weak self] in
            self?.scheduleBandProbe()
            self?.scheduleSeamProbe()
        }
        addChild(editorHost)
        // 托管视图背景显式 clear（根容器 fix_
        // statusbar_root_fullbleed 同款钉子）：本体
        // 未画到的区域须透出背景专层，不许托管视图
        // 自带不透明底在此冒充（0.9.85 底部白带的白
        // 即此层默认底在合成面未达区的显形）。
        editorHost.view.backgroundColor = .clear
        view.addSubview(editorHost.view)
        editorHost.view.frame = view.bounds
        editorHost.view.autoresizingMask =
            [.flexibleWidth, .flexibleHeight]
        editorHost.didMove(toParent: self)
        // 背景值传播：初值在此首同步（直读现值、
        // 非发布回调，无 willSet 时序问题）；其后
        // 变更经 armBgChangeSync 的合并跳同点同步
        // ——落值当场生效、不经任何视图重建（Form
        // B 的订阅换根与 0.9.87 的 sink 内直读同
        // 步均装机不达、整组退役，定界见 fix_bg_
        // bottom_band_5 / fix_bg_apply_instant）。
        let editor = editorHost.rootView.editor
        syncBackground(editor, source: "initial")
        armBgChangeSync(editor)
        // 背景判读面（自检/场景驱动）：层应用面与
        // 模型目标面同读——场景 bg_apply_instant
        // 据此判「不退出编辑页、层已换新值」；注
        // 销在收口点（viewDidDisappear 真离开支）
        // 与 deinit 双点，只认属主。
        let bg = bgView
        UITestRegistry.shared.register(
            UITestSurfaceEntry(
                id: "editor.background",
                kind: "panel",
                instance: "-",
                frameInWindow: { [weak bg] in
                    guard let bg else { return nil }
                    return bg.convert(bg.bounds, to: nil)
                },
                state: [
                    "appliedFid": { [weak bg] in
                        bg?.appliedFid ?? "-"
                    },
                    "appliedColor": { [weak bg] in
                        bg?.appliedColor ?? "-"
                    },
                    "hasVisual": { [weak bg] in
                        bg?.hasVisual == true
                            ? "true" : "false"
                    },
                    "fillMode": { [weak bg] in
                        bg?.probeFillMode ?? "-"
                    },
                    "extendReady": { [weak bg] in
                        bg?.probeExtendReady == true
                            ? "true" : "false"
                    },
                    "targetFid": { [weak editor] in
                        editor?.bgImageFileId ?? "-"
                    },
                    "targetColor": { [weak editor] in
                        editor?.bgColor ?? "-"
                    },
                ]),
            owner: bgSurfaceOwner)
    }

    /// 承载帧自愈单点（2026-12-27 真机横屏
    /// 整页上移 32.5pt、2026-12-28 真机 281
    /// 单列横屏页眉不可视右上钮只露半截定
    /// 因）：栏恒隐口径下承载帧恒 = 导航视
    /// 图 bounds 全帧（原点+尺寸，尺寸残留
    /// 同令底停靠面整体偏移）；旋转/栏隐动
    /// 画残留把帧顶偏时归位并记决策行
    /// （src=editor-host，L1 编辑面）。触发
    /// 面须覆盖落定拍：布局遍在转场在飞时
    /// 跳过（不与系统转场动画抢帧），但转
    /// 场落定后未必再有布局遍——旧形态只
    /// 挂布局遍+在飞跳过，落定残留可恒存
    /// 至下一次偶然布局。故落定点
    /// （viewDidAppear/旋转完成）直调本单
    /// 点 settled=true 不认在飞守卫，布局遍
    /// settled=false 认守卫。
    private func healHostFrame(
        via: String, settled: Bool) {
        guard let nav = navigationController,
              view.window != nil,
              settled
                || nav.transitionCoordinator == nil
        else { return }
        let target = nav.view.bounds
        let f = view.frame
        guard abs(f.origin.x - target.origin.x) > 0.5
            || abs(f.origin.y - target.origin.y) > 0.5
            || abs(f.width - target.width) > 0.5
            || abs(f.height - target.height) > 0.5
        else { return }
        DiagLog.shared.log(.info,
            "EDIT hostframe heal via=\(via) "
            + "y=\(Int(f.origin.y)) "
            + "h=\(Int(f.height)) "
            + "targetH=\(Int(target.height)) "
            + "barHidden="
            + "\(nav.isNavigationBarHidden ? 1 : 0) "
            + "safeT="
            + "\(Int(view.safeAreaInsets.top)) "
            + "src=editor-host")
        if !nav.isNavigationBarHidden {
            nav.setNavigationBarHidden(
                true, animated: false)
        }
        view.frame = target
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        healHostFrame(via: "layout", settled: false)
        // 背景专层帧恒 = 容器 bounds（autoresizing 之
        // 外的确定性同步：转场宿主 push 前以 view.
        // frame 预置帧、布局遍在此把两托管帧对齐落定
        // bounds）；尺寸落定记一行 BGHOST（装机判读
        // 面：恒 393x852 即专层满幅在位）。
        // 子帧原点归一：bounds 原点非零（栏残
        // 留）时不原样继承，恒钉零原点同尺寸。
        let pinned = CGRect(
            origin: .zero, size: view.bounds.size)
        if let bgView, bgView.frame != pinned {
            bgView.frame = pinned
        }
        if let editorHost,
           editorHost.view.frame != pinned {
            editorHost.view.frame = pinned
        }
        let s = view.bounds.size
        if bgView != nil, s != bgFrameSize,
           s.width > 0, s.height > 0 {
            bgFrameSize = s
            DiagLog.shared.log(.trace,
                "BGHOST frame=\(Int(s.width))x"
                + "\(Int(s.height))")
        }
    }

    override func viewWillTransition(
        to size: CGSize,
        with coordinator:
            UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(
            to: size, with: coordinator)
        // 旋转落定纠帧：落定拍直调自愈单点
        // （settled 不认在飞守卫——完成回调
        // 拍 transitionCoordinator 可能仍在
        // 位，旧形态靠布局遍收口被守卫跳过
        // 后无再布局、残留恒存），再触发布
        // 局对齐子帧。
        coordinator.animate(
            alongsideTransition: nil) {
            [weak self] _ in
            guard let self else { return }
            self.healHostFrame(
                via: "rotate", settled: true)
            self.view.setNeedsLayout()
            self.view.layoutIfNeeded()
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // push 落定拍自愈承载帧（转场期布局遍
        // 跳过、落定后未必再布局，见
        // healHostFrame 注）。
        healHostFrame(via: "appear", settled: true)
        // 转场落定后重申右滑返回门（SwiftUI 可能在
        // push 更新中重置 delegate，见 NavSwipeBackGate）。
        if let nav = navigationController {
            NavSwipeBackGate.install(on: nav)
        }
        scheduleBandProbe()
        scheduleSeamProbe()
    }

    /// 带区自量测调度（fix_bg_bottom_band_5 硬交
    /// 付）：背景落定后 0.45s 合并采样——出场、背
    /// 景层落定钩子、订阅应用三触发同走此点，工
    /// 作项互斥、判读按状态键去重（见 runBand-
    /// Probe）。目的：带区覆盖与否装机后经桥读
    /// Diag 即判，不再以用户截图为唯一终判。
    private func scheduleBandProbe() {
        bandProbeWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.runBandProbe()
        }
        bandProbeWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.45, execute: work)
    }

    /// 带区自量测本体：对背景层渲染面的底部 30pt
    /// 条带采样（StatusBarPixel.bottomStrip——与
    /// 状态栏带区采样同口径、读渲染层实景，非几
    /// 何自报），记一行 BGBAND。判读：covered=no
    /// 的形态 = 条带均匀（spread ≤ 3）且均值恰为
    /// 系统背景色指纹（浅 #FFFFFF / 深 #000000，
    /// ±3/255）——即背景层没画到的透出面；例外：
    /// 视觉未落定时条带应为应有底色，底色解析值
    /// 恰与系统背景同值时均匀系统色即正确合成、
    /// 不误报。读不到（层未成像）记 bottom=
    /// unread、covered=no。同（fid/色/外观/尺寸/
    /// 落定态）键只记一次，状态真变必新记一行。
    private func runBandProbe() {
        guard let bgView, view.window != nil,
              bgView.bounds.width > 0,
              bgView.bounds.height > 30
        else { return }
        let styleRaw = bgView.traitCollection
            .userInterfaceStyle.rawValue
        let key = "\(bgView.appliedFid ?? "-")"
            + "|\(bgView.appliedColor ?? "-")"
            + "|\(styleRaw)"
            + "|\(Int(bgView.bounds.width))x"
            + "\(Int(bgView.bounds.height))"
            + "|\(bgView.hasVisual ? 1 : 0)"
            + "|\(bgView.extendJunctions == nil ? 0 : 1)"
        guard key != bandProbeKey else { return }
        bandProbeKey = key
        guard let read = StatusBarPixel.bottomStrip(
            layer: bgView.layer, stripH: 30)
        else {
            DiagLog.shared.log(.trace,
                "BGBAND bottom=unread spread=-1 "
                + "covered=no")
            return
        }
        var r: CGFloat = 0, g: CGFloat = 0
        var b: CGFloat = 0, a: CGFloat = 0
        read.mean.getRed(&r, green: &g, blue: &b,
                         alpha: &a)
        let sys = UIColor.systemBackground
            .resolvedColor(with: bgView.traitCollection)
        var sr: CGFloat = 0, sg: CGFloat = 0
        var sb: CGFloat = 0, sa: CGFloat = 0
        sys.getRed(&sr, green: &sg, blue: &sb,
                   alpha: &sa)
        let tol: CGFloat = 3.0 / 255
        let nearSys = abs(r - sr) <= tol
            && abs(g - sg) <= tol
            && abs(b - sb) <= tol
        var covered = true
        if read.spread <= 3, nearSys {
            covered = false
            if !bgView.hasVisual {
                let exp = T.memoBgUI(bgView.appliedColor)
                    .resolvedColor(with: bgView.traitCollection)
                var er: CGFloat = 0, eg: CGFloat = 0
                var eb: CGFloat = 0, ea: CGFloat = 0
                exp.getRed(&er, green: &eg, blue: &eb,
                           alpha: &ea)
                if abs(er - sr) <= tol,
                   abs(eg - sg) <= tol,
                   abs(eb - sb) <= tol {
                    covered = true
                }
            }
        }
        DiagLog.shared.log(.trace,
            "BGBAND bottom=" + String(
                format: "#%02X%02X%02X",
                Int((r * 255).rounded()),
                Int((g * 255).rounded()),
                Int((b * 255).rounded()))
            + " spread=\(read.spread)"
            + " covered=\(covered ? "yes" : "no")")
    }

    /// 交界自量测调度（fix_bg_extreme_blur_band
    /// 硬交付）：与带区自量测同触发链、同 0.45s
    /// 收敛窗——延展带落定后采样两交界的纵向亮
    /// 度剖面，把「自然伸展、不突兀」落成可测
    /// 口径（见 runSeamProbe）。
    private func scheduleSeamProbe() {
        seamProbeWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.runSeamProbe()
        }
        seamProbeWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.45, execute: work)
    }

    /// 交界自量测本体：延展态（bgView.extend-
    /// Junctions 在位）时对每条交界采样 ±羽化
    /// 宽的纵向亮度剖面（StatusBarPixel.verti-
    /// calProfile——读背景层渲染层实景、逐 pt
    /// 行平均相对亮度），取相邻行最大阶跃记一
    /// 行 BGSEAM；ok 判据 = 最大阶跃 ≤ BgEx-
    /// tendPolicy.maxRowStep（阈值与羽化宽同
    /// 在策略单点）。非延展态/剖面读不到不记
    /// 行（无交界可判、不冒充已判）。同（fid/
    /// 外观/尺寸/交界坐标）键只记一次，状态真
    /// 变必新记一行。
    private func runSeamProbe() {
        guard let bgView, view.window != nil,
              let junctions = bgView.extendJunctions,
              junctions.count == 2
        else { return }
        let styleRaw = bgView.traitCollection
            .userInterfaceStyle.rawValue
        let key = "\(bgView.appliedFid ?? "-")"
            + "|\(styleRaw)"
            + "|\(Int(bgView.bounds.width))x"
            + "\(Int(bgView.bounds.height))"
            + "|\(Int(junctions[0]))/"
            + "\(Int(junctions[1]))"
        guard key != seamProbeKey else { return }
        seamProbeKey = key
        let feather = CGFloat(BgExtendPolicy.featherPt)
        var maxStep = 0.0
        var readAny = false
        for y in junctions {
            let y0 = max(0, y - feather)
            let y1 = min(bgView.bounds.height,
                         y + feather)
            guard y1 - y0 >= 8,
                  let profile = StatusBarPixel.verticalProfile(
                        layer: bgView.layer,
                        y0: y0, height: y1 - y0)
            else { continue }
            readAny = true
            for i in 1 ..< profile.count {
                maxStep = max(maxStep, abs(
                    profile[i] - profile[i - 1]))
            }
        }
        guard readAny else { return }
        let ok = maxStep <= BgExtendPolicy.maxRowStep
        DiagLog.shared.log(.trace,
            "BGSEAM maxstep="
            + String(format: "%.3f", maxStep)
            + " ok=\(ok ? 1 : 0)")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fontTraitSink = FontHub.shared
            .traitOverrideSink(for: editorHost)
        navigationController?.setNavigationBarHidden(
            true, animated: false)
        if let nav = navigationController {
            NavSwipeBackGate.install(on: nav)
        }
        // 状态栏面登记（impl_statusbar_native_
        // adaptation）：本承载不再 override
        // preferredStatusBarStyle（回答者唯一在
        // 根容器），只把备忘底色作数据输入登记
        // 给引擎单点判定。
        let editor = editorHost.rootView.editor
        // 背景不设出现重同步（fix_bg_apply_instant
        // 退役）：0.9.87 的出现支（自称「模态盖住期
        // 间落值回场对齐」）正是掩盖断点的自愈路
        // ——变更链（发布→合并跳→现值同步）是唯一
        // 传播路、断了即当场可见，不许重进兜底。
        StatusBarEngine.shared.beginSurface(.editor) { ctx in
            (T.memoBgUI(editor.bgColor)
                .resolvedColor(with: ctx.trait),
             false, nil)
        }
        // 背景变更订阅：颜色与背景图（feat_bg_image_
        // option）任一变更即重估——数据自答仍只报颜
        // 色面（图未就绪窗口的兜底），带下实景由采
        // 样面判读、落定收敛自纠。
        bgSink = Publishers.Merge(
            editor.$bgColor.map { _ in () },
            editor.$bgImageFileId.map { _ in () }
        ).sink { _ in
            StatusBarEngine.shared.inputChanged()
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if navigationController == nil {
            if Self.active === self {
                Self.active = nil
            }
            bgSink = nil
            bgValueSink = nil
            // 背景变更链收口（fix_bg_apply_
            // instant）：链与层同寿——落存活标志
            // （待行合并跳让行）+ 注销判读面。
            bgChainAlive = false
            UITestRegistry.shared.unregister(
                owner: bgSurfaceOwner)
            fontTraitSink = nil
            bandProbeWork?.cancel()
            seamProbeWork?.cancel()
            StatusBarEngine.shared.endSurface(.editor)
            onRemoved?()
        }
    }

    deinit {
        if Self.active === self {
            Self.active = nil
        }
        // 判读面注销兜底（收口点未达的异常路径；
        // 注销只认属主、重复注销无操作）。
        UITestRegistry.shared.unregister(
            owner: bgSurfaceOwner)
    }
}



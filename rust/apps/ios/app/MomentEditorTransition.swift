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
// 转场止/认领/键盘四时点），下次 Diag 直接验「单段
// 动画」——claim/kb 时点取 EditorModel 的 CREATE 计
// 时戳（仅新建篇有戳，其余 kind 记 na，如实）。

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

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // 背景专层帧恒 = 容器 bounds（autoresizing 之
        // 外的确定性同步：转场宿主 push 前以 view.
        // frame 预置帧、布局遍在此把两托管帧对齐落定
        // bounds）；尺寸落定记一行 BGHOST（装机判读
        // 面：恒 393x852 即专层满幅在位）。
        if let bgView,
           bgView.frame != view.bounds {
            bgView.frame = view.bounds
        }
        if let editorHost,
           editorHost.view.frame != view.bounds {
            editorHost.view.frame = view.bounds
        }
        let s = view.bounds.size
        if bgView != nil, s != bgFrameSize,
           s.width > 0, s.height > 0 {
            bgFrameSize = s
            DiagLog.shared.log(.info,
                "BGHOST frame=\(Int(s.width))x"
                + "\(Int(s.height))")
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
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
            DiagLog.shared.log(.info,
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
        DiagLog.shared.log(.info,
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
        DiagLog.shared.log(.info,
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
    func attach(navController nav: UINavigationController) {
        if navController !== nav {
            navController = nav
        }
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
            DiagLog.shared.log(.info,
                "BGPREP fid=\(fid) ms=0 via=cache")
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
            DiagLog.shared.log(.info,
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
                + "\(Self.bgPrepTimeoutMs)")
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
                        + "kind=\(kind)")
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

    /// TRANSITION 一行（四时点相对 push 起点 ms）：
    /// build=首帧前置构建、anim=纯转场动画段（tBuild→
    /// tEnd）、claim/kb 取 CREATE 戳（dest 基准换算到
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
        DiagLog.shared.log(.info,
            "TRANSITION id=\(ed.item.id) "
            + "kind=\(session.kind) "
            + "build=\(rel(session.tBuild))ms "
            + "anim=\(animSeg)ms "
            + "claim=\(rel(ed.traceClaim))ms "
            + "kb=\(rel(ed.traceKb))ms")
    }
}

// ── 在席注册表 + 桥导航通道（U0 地基）──────────────
// 桥 M2 §7.1 的接线待办与 UI 自检驱动方案（plan_ui
// _selftest_driver.md）U0 共用的地基：编辑器会话的
// 在席事实只此一处登记——转场宿主在 push/替换时登
// 记、会话收口时注销；桥侧据此判 memo_busy、读在
// 席状态、经导航通道请求开/关编辑器。导航请求走
// 宿主 pushEditor 的正规呈现路径，不另起呈现栈；
// 通道未接线（安全模式下 ListView 不在层级、根视
// 图不构建）时请求一律明确拒绝，不假成功。

/// 在席状态快照（在席类工具的地基读数）：只出结
/// 构与状态键，不出正文（块只出 id/type 序）。
struct EditorSeatSnapshot {
    let memoId: String
    let title: String
    let focusBlockId: String?
    let editingBlockId: String?
    let draggingId: String?
    let blockIds: [String]
    let blockTypes: [String]
    let columnsActive: Bool
}

/// 在席注册表：当前编辑器会话的 (memoId, 模型弱引
/// 用)。登记/注销只由转场宿主在会话点调用；注销
/// 须带会话令牌——关联替换的收口序是新会话先登
/// 记、旧会话后注销，无令牌会误清新在席。
final class EditorSeatRegistry {
    static let shared = EditorSeatRegistry()

    private var token: ObjectIdentifier?
    private weak var editor: EditorModel?
    private var memoId: String?

    /// 在席变更钩子（fix_home_regressions_0957）：
    /// seat/unseat 是全部编辑器会话开始/结束的单
    /// 一收口（宿主 pushEditor/replaceTopEditor 均
    /// 经 seat），钩子在此处发出即覆盖手指/桥/关联
    /// 全部呈现路径。首页据此在会话边界收敛搜索焦
    /// 点：桥路径直调宿主 push、不经首页各辞焦点，
    /// 「搜索焦点不与编辑器会话共存」的不变量只能
    /// 在此边界成立，逐路径补辞焦必漏。由 ListView
    /// 在探针接线点登记（幂等覆盖写、恒指向现行
    /// ListView 实例）。
    var onSeatChange: ((Bool) -> Void)?

    /// 在席等待者（补丁债偿还批一 A-4）：变更发布
    /// 的订阅面——每次 seat/unseat 落定后经发布单
    /// 点逐个询问，返回 true 表示已满足、自动注
    /// 销。桥导航通道的等在席/等注销经此事件驱
    /// 动（旧 100ms 递归轮询已删）。注册时不立即
    /// 询问：调用方恒先自查现状、未定论才注册。
    private var seatWaiters: [UUID: () -> Bool] = [:]

    @discardableResult
    func addSeatWaiter(
        _ waiter: @escaping () -> Bool) -> UUID {
        let id = UUID()
        seatWaiters[id] = waiter
        return id
    }

    func removeSeatWaiter(_ id: UUID) {
        seatWaiters.removeValue(forKey: id)
    }

    /// 变更发布单点：seat/unseat 的对外通知（首
    /// 页辞焦钩子 + 等待者询问）只此一处发出——
    /// 在席事实的变化只经 seat/unseat 两点产生、
    /// 只经本点发布。
    private func publishSeatChange(_ seated: Bool) {
        onSeatChange?(seated)
        // 快照后逐个询问：等待者回调内可注销他人/
        // 自身（完成收口），不与迭代中的原表相撞。
        let pending = seatWaiters
        for (id, waiter) in pending where waiter() {
            seatWaiters.removeValue(forKey: id)
        }
    }

    func seat(editor: EditorModel,
              token: ObjectIdentifier) {
        self.editor = editor
        self.token = token
        memoId = editor.item.id
        DiagLog.shared.log(.info,
            "BRIDGE seat register memo=\(editor.item.id)")
        publishSeatChange(true)
    }

    func unseat(token: ObjectIdentifier) {
        guard self.token == token else { return }
        if let memoId {
            DiagLog.shared.log(.info,
                "BRIDGE seat unregister memo=\(memoId)")
        }
        self.token = nil
        editor = nil
        memoId = nil
        publishSeatChange(false)
    }

    /// 在席模型（弱引用已释放即视为退席）。
    var currentEditor: EditorModel? { editor }

    var currentMemoId: String? {
        editor != nil ? memoId : nil
    }

    func isSeated(_ id: String) -> Bool {
        currentMemoId == id
    }

    /// 在席快照（editor_get_state 的地基读数）。
    func snapshot() -> EditorSeatSnapshot? {
        guard let editor, let memoId else { return nil }
        return EditorSeatSnapshot(
            memoId: memoId,
            title: editor.title,
            focusBlockId: editor.focusBlockId,
            editingBlockId: editor.editingBlockId,
            draggingId: editor.draggingId,
            blockIds: editor.blocks.map { $0.id },
            blockTypes: editor.blocks.map { $0.type },
            columnsActive: editor.columnsActive)
    }

    /// 落焦地基（editor_focus_block 的消费点）：目
    /// 标块须在在席篇内存在才置 focusBlockId（置焦
    /// 语义与编辑器内既有落焦同路，如插图后落焦）。
    @discardableResult
    func focusBlock(_ blockId: String,
                    caretEnd: Bool) -> Bool {
        guard let editor,
              editor.blocks.contains(
                where: { $0.id == blockId })
        else { return false }
        editor.focusCaretEnd = caretEnd
        editor.focusBlockId = blockId
        return true
    }

    /// 立即落盘地基（editor_save_now 的消费点）。
    @discardableResult
    func saveNow() -> Bool {
        guard let editor else { return false }
        editor.saveNow()
        return true
    }
}

/// 桥导航拒绝口径（U0）：memo_not_found /
/// memo_busy / read_only_mode 为桥方案错误表的既
/// 有码；nav_unavailable / nav_timeout 为通道内
/// 部码——在席类工具入册批须先把这两码登记进错
/// 误表才可对外（本批只在 App 内与 Diag 中用）。
enum BridgeNavError: Error {
    /// 通道未接线（安全模式/列表不在位）。
    case navUnavailable
    /// 只读打开态（R2）：编辑器落不了盘，不开。
    case readOnlyMode
    /// 目标不存在或已软删/待删。
    case memoNotFound(String)
    /// 在席被他篇占用（带在席 memoId）：不抢导航、
    /// 不代关用户的编辑器。
    case seatOccupied(String)
    /// 等在席登记/注销超时（呈现事实未落定）。
    case seatTimeout

    var code: String {
        switch self {
        case .navUnavailable: return "nav_unavailable"
        case .readOnlyMode: return "read_only_mode"
        case .memoNotFound: return "memo_not_found"
        case .seatOccupied: return "memo_busy"
        case .seatTimeout: return "nav_timeout"
        }
    }
}

/// 桥导航通道：桥侧请求开/关编辑器的唯一入口。
/// 由根视图（ListView）在探针 attach 同点位接线
/// （宿主 + 库 + 关联打开回调，幂等）；请求-应答
/// 式：打开等在席登记对上号才回成功（方案
/// editor_open 口径「等模型 id 对上或超时」），
/// 关闭等注销落定才回成功。全程主队列（桥分发
/// 本就在主队列，等待经注册表变更事件驱动、
/// 见 awaitSeat）。
final class BridgeNavigationChannel {
    static let shared = BridgeNavigationChannel()

    private weak var host: EditorTransitionHost?
    private weak var library: Library?
    private var openLinked: ((MemoItem) -> Void)?
    private var wired = false

    func wire(host: EditorTransitionHost,
              library: Library,
              openLinked: @escaping (MemoItem) -> Void) {
        self.host = host
        self.library = library
        self.openLinked = openLinked
        if !wired {
            wired = true
            DiagLog.shared.log(.info, "BRIDGE nav wire")
        }
    }

    /// 请求打开指定篇的编辑器。已在席同篇 = 现状
    /// 成功（already）；在席他篇 = memo_busy 拒
    /// 绝；软删/待删篇按不存在处理。
    func requestOpen(
        memoId: String,
        completion: @escaping
            (Result<EditorSeatSnapshot, BridgeNavError>)
            -> Void) {
        DiagLog.shared.log(.info,
            "BRIDGE nav request open memo=\(memoId)")
        func reject(_ e: BridgeNavError) {
            DiagLog.shared.log(.warn,
                "BRIDGE nav open rejected memo=\(memoId) "
                + "code=\(e.code)")
            completion(.failure(e))
        }
        guard let host, let library, let openLinked
        else { reject(.navUnavailable); return }
        if library.isReadOnly {
            reject(.readOnlyMode); return
        }
        let seat = EditorSeatRegistry.shared
        if let cur = seat.currentMemoId {
            if cur == memoId, let snap = seat.snapshot() {
                DiagLog.shared.log(.info,
                    "BRIDGE nav open ok memo=\(memoId) "
                    + "already=1")
                completion(.success(snap))
            } else {
                reject(.seatOccupied(cur))
            }
            return
        }
        guard let memo = library.memos.first(where: {
                  $0.id == memoId && $0.deletedAtMs == nil
              }),
              library.pendingDeletions[memoId] == nil
        else { reject(.memoNotFound(memoId)); return }
        host.pushEditor(
            EditorModel(item: memo, library: library),
            kind: "open", onOpenMemo: openLinked)
        waitForSeat(memoId: memoId, deadline: 2.5) {
            result in
            switch result {
            case .success(let snap):
                DiagLog.shared.log(.info,
                    "BRIDGE nav open ok memo=\(memoId)")
                completion(.success(snap))
            case .failure(let e):
                reject(e)
            }
        }
    }

    /// 请求关闭编辑器回首页。无在席 = 现状成功；
    /// 在席时经宿主 pop 回根，关闭收口走视图既有
    /// onDisappear（saveNow），与手势返回同路——
    /// 标题草稿未经 commitTitle 的部分同手势返回
    /// 同命运（commit 链是页眉返回钮的动作体，通
    /// 道不代按、不代存）。
    func requestClose(
        completion: @escaping
            (Result<EditorSeatSnapshot?, BridgeNavError>)
            -> Void) {
        DiagLog.shared.log(.info,
            "BRIDGE nav request close")
        func reject(_ e: BridgeNavError) {
            DiagLog.shared.log(.warn,
                "BRIDGE nav close rejected code=\(e.code)")
            completion(.failure(e))
        }
        guard let host else {
            reject(.navUnavailable); return
        }
        let seat = EditorSeatRegistry.shared
        guard let cur = seat.currentMemoId else {
            DiagLog.shared.log(.info,
                "BRIDGE nav close ok memo=- already=1")
            completion(.success(nil))
            return
        }
        if !host.dismissSeatedEditor() {
            // 注册表称在席、宿主栈内却无此会话：内
            // 部不一致留痕，结论仍以等注销的结果为
            // 准（超时即 nav_timeout，不假成功）。
            DiagLog.shared.log(.error,
                "BRIDGE nav error seat_inconsistent "
                + "memo=\(cur)")
        }
        waitForUnseat(memoId: cur, deadline: 2.5) {
            result in
            switch result {
            case .success:
                DiagLog.shared.log(.info,
                    "BRIDGE nav close ok memo=\(cur)")
                completion(.success(nil))
            case .failure(let e):
                reject(e)
            }
        }
    }

    /// 在席等待骨架（补丁债偿还批一 A-4）：先自
    /// 查 evaluate（非 nil = 现状已定论、立即完
    /// 成）；未定论则双路等待——注册表等待者经
    /// 变更发布事件驱动重查 + 一枚到期定时（到
    /// 期即 seatTimeout，属设计内超时语义、非轮
    /// 询）。完成恒一次：finish 内等待者与定时
    /// 互清。旧 100ms 递归轮询（两等待各一份）
    /// 已删。
    private func awaitSeat<T>(
        deadline: TimeInterval,
        evaluate: @escaping () -> Result<T, BridgeNavError>?,
        completion: @escaping
            (Result<T, BridgeNavError>) -> Void) {
        if let r = evaluate() {
            completion(r)
            return
        }
        let seat = EditorSeatRegistry.shared
        var waiterId: UUID?
        var timer: DispatchWorkItem?
        var finished = false
        func finish(_ r: Result<T, BridgeNavError>) {
            guard !finished else { return }
            finished = true
            if let waiterId {
                seat.removeSeatWaiter(waiterId)
            }
            timer?.cancel()
            completion(r)
        }
        waiterId = seat.addSeatWaiter {
            guard let r = evaluate() else { return false }
            finish(r)
            return true
        }
        let item = DispatchWorkItem {
            finish(.failure(.seatTimeout))
        }
        timer = item
        DispatchQueue.main.asyncAfter(
            deadline: .now() + deadline, execute: item)
    }

    /// 等在席对上号：呈现是异步的（探针未登记时
    /// 宿主经入树等待重入），请求-应答以登记事
    /// 实为准，不以 push 已调用为准；等期间在席
    /// 被他篇占走即 memo_busy。
    private func waitForSeat(
        memoId: String, deadline: TimeInterval,
        completion: @escaping
            (Result<EditorSeatSnapshot, BridgeNavError>)
            -> Void) {
        awaitSeat(deadline: deadline, evaluate: {
            let seat = EditorSeatRegistry.shared
            if seat.currentMemoId == memoId,
               let snap = seat.snapshot() {
                return .success(snap)
            }
            if let cur = seat.currentMemoId {
                return .failure(.seatOccupied(cur))
            }
            return nil
        }, completion: completion)
    }

    /// 等注销落定（在席不再是目标篇即成：注销或
    /// 被替换都算关闭已生效）。
    private func waitForUnseat(
        memoId: String, deadline: TimeInterval,
        completion: @escaping
            (Result<Void, BridgeNavError>) -> Void) {
        awaitSeat(deadline: deadline, evaluate: {
            if EditorSeatRegistry.shared.currentMemoId
                != memoId {
                return .success(())
            }
            return nil
        }, completion: completion)
    }
}

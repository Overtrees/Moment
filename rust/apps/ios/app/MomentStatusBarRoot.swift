import Combine
import SwiftUI
import UIKit

// ── 状态栏根容器（impl_statusbar_native_adapt-
// ation）──────────────────────────────────────
// 用户 2026-11-28 方案第三条的回答面：回答者唯
// 一——本容器是全应用唯一实现 preferredStatus
// BarStyle 的控制器，且 childForStatusBarStyle
// 恒 nil（系统不会再向下问子控制器，容器之答
// 即全应用之答）；判定本体在 StatusBarEngine
// 单点，容器只负责回答与送达触发（布局/外观/
// 前台 + 托管树布局失效，fix_statusbar_
// appearance_toggle）。UIApplication 旧 setter
// 在 iOS 27 为空操作，全仓不用（既有口径）。
//
// 承载形态（与三轮根容器换根的区别，即本批不
// 重蹈闪现覆辙的构造）：容器不是启动后换上的
// window 根，而是 WindowGroup 根视图本体——
// 经 UIViewControllerRepresentable 在首帧即为
// 框架根承载的子控制器，内嵌一个 UIHosting
// Controller 持有原根 SwiftUI 视图（ListView/
// RescueView 分流 + 开屏层 + 铬面探针，逐项原
// 样）。无 window.rootViewController 替换、无
// 呈现、无根切换；开屏单承载序列（fix_splash_
// flash_sequence）结构零改动。
//
// 转发链前提（真机终判点，报告 §留账 1）：框架
// 根承载把状态栏询问沿 childForStatusBarStyle
// 转发给子控制器——本应用编辑/图片承载的
// override 在 0.9.5x 多轮真机生效即此链的实证
// （询问确达导航栈顶层承载）；本容器是根承载
// 的直接子控制器、同链受问。引擎在首次受问时
// 记 STATUSBAR answerer live 一行，装机后桥回
// 读有此行即链活、无此行即链断（届时改走每页
// 自答的回退评估，不在此预埋第二机制）。

/// 根托管控制器（fix_statusbar_appearance_
/// toggle）：托管树的每一次布局 pass（页面
/// push/内容加载/外观重渲/列表行物化）都是
/// 「带下内容可能已变」的框架级信号——本类
/// 以布局回调单点送引擎失效（武装落定收
/// 敛），使答案跟随内容落定，不再依赖逐面
/// 接线或偶发事件（与 Editor/Image 两承载
/// 同为 UIHostingController 子类先例）。
final class StatusBarHostingController<Content: View>:
    UIHostingController<Content> {
    /// 文字大小 App 档的宿主 trait 同步订阅
    /// （feat_text_size）：根托管树是全应用缩
    /// 放喂点与 SwiftUI 环境类别的取值源——订
    /// 阅由 makeUIViewController 在创建时挂上、
    /// 随宿主存续（FontHub.traitOverrideSink）。
    var fontTraitSink: AnyCancellable?
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        StatusBarEngine.shared.invalidate()
        // 采样链重认（run 49812798987 实锤）：
        // SwiftUI 布局后复位导航 HostingView
        // 白底，容器布局清链时序赶不上；托管
        // 布局在 SwiftUI 布局落定后触发，是
        // 链重认的确定性时点。
        if let w = view.window {
            KbBackdropChain.clear(
                window: w, trait: traitCollection)
        }
    }
}

/// 键盘 backdrop 背景面（fix_ios_launch_
/// underlay_spin 判别 3 定案）：根 ZStack 背
/// 层的 UIKit 绘制面。远程键盘 backdrop 只采
/// 样应用窗层级内的 UIKit 绘制面——SwiftUI
/// 色层不采样（角区回落白）、窗背/过渡背/容
/// 器背不采样、根背外来子视图采样但序位归
/// SwiftUI 管理（每趟重钉平台宿主 index0，
/// 外来子视图被顶到内容之上满幅盖内容，真
/// 机盖层实锤）。本面由 SwiftUI 管放置与序
/// 位（ZStack 背层恒在内容之下），结构上不
/// 可能盖内容；采样判别实证（run
/// 49783164399）：内托管 index0 红面搜索/天
/// 气×浅/深四景角区全红。底色认 T.bgUI 动
/// 态色，identifier 供 kbDecisionLog 判定与
/// 模拟器景断言认面（不认类名）。
/// 采样链清理单点：面→窗祖先链+窗内满幅
/// 前挡层全清底色+非不透明（窗本体除外，
/// 窗底页色兜底）。三调用点收敛：容器布局
/// （applyBackdrop）、面更新
/// （updateUIView）、托管布局落定
/// （StatusBarHostingController）——框架任
/// 一时点复位宿主底色，下个调用点即收敛。
enum KbBackdropChain {
    static func findSurface(
        _ v: UIView
    ) -> UIView? {
        if v.accessibilityIdentifier
            == "kb-backdrop-surface" {
            return v
        }
        for s in v.subviews {
            if let f = findSurface(s) { return f }
        }
        return nil
    }

    static func clear(
        window: UIWindow,
        trait: UITraitCollection) {
        // 键盘链清理判别桶（289）：全窗 DFS
        // 属性写在布局点逐拍触发，入桶判读。
        let kbStamp = ScrollPerfBuckets.stamp()
        defer {
            ScrollPerfBuckets.addStamp(
                "kbClear", since: kbStamp)
        }
        let surface = findSurface(window)
        if let surface {
            var a: UIView? = surface.superview
            while let cur = a, cur !== window {
                cur.backgroundColor = .clear
                cur.isOpaque = false
                a = cur.superview
            }
        }
        func front(_ v: UIView) {
            // 合法满幅绘制面豁免：备忘背景层
            // （memo-background）底色是产品绘制
            // 面而非宿主前挡层，清之即自定义底
            // 色被抹（自验批定因、线 H 同根因）。
            if v !== window, v !== surface,
               v.accessibilityIdentifier
                   != "memo-background",
               v.frame == window.bounds,
               v.layer.contents == nil,
               let bg = v.backgroundColor {
                var r: CGFloat = 0, g: CGFloat = 0
                var b: CGFloat = 0, a: CGFloat = 0
                bg.resolvedColor(with: trait)
                    .getRed(&r, green: &g,
                            blue: &b, alpha: &a)
                if a > 0.95 {
                    v.backgroundColor = .clear
                    v.isOpaque = false
                }
            }
            v.subviews.forEach(front)
        }
        front(window)
    }
}

struct KbBackdropSurface: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.backgroundColor = T.bgUI
        v.isOpaque = true
        v.isUserInteractionEnabled = false
        v.accessibilityIdentifier =
            "kb-backdrop-surface"
        return v
    }

    func updateUIView(
        _ v: UIView, context: Context) {
        v.backgroundColor = T.bgUI
        // 采样链重认（run 49798323780 实锤）：
        // SwiftUI 更新会复位平台宿主不透明，
        // 面自身更新点同步清链，与容器/托管
        // 布局三点收敛（KbBackdropChain）。
        if let w = v.window {
            KbBackdropChain.clear(
                window: w, trait: v.traitCollection)
        }
    }
}

/// 容器视图（fix_ios_launch_underlay_spin）：
/// 入窗事件单点——didMoveToWindow 只记背景
/// 面在位账（noteKbSurfaceWindow），本容器
/// 不再向窗口层级插入任何外来子视图：上一
/// 构建在布局期向 SwiftUI 托管视图插外来子
/// 视图，子视图序归 SwiftUI 管理，更新重排
/// 时外来子视图被顶到内容之上满幅盖内容
/// （真机日志定案 H1 盖层；自旋假说已被真
/// 机日志证伪：七会话每会话安装恰一行、
/// load 全完成）。背景面改认 SwiftUI 自有
/// KbBackdropSurface，容器零层级变更。
private final class StatusBarContainerView:
    UIView {
    var onMoveToWindow: (() -> Void)?

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil { onMoveToWindow?() }
    }
}

/// 根容器呈现体：WindowGroup 根视图包一层本容
/// 器，原根视图整体作 content 嵌入。
struct StatusBarRootContainer<Content: View>:
    UIViewControllerRepresentable {
    /// 启动期初始底层（App 构建根时已知：安全
    /// 模式 → rescue；开屏资源就绪 → splash；
    /// 余 root）——容器首问前引擎即有正确底层，
    /// 其后由根的报告点（setBase）随状态更新。
    let initialSurface: StatusBarSurface
    @ViewBuilder var content: () -> Content

    func makeUIViewController(
        context: Context) -> ContainerViewController {
        let vc = ContainerViewController()
        let host = StatusBarHostingController(
            rootView: content())
        host.fontTraitSink = FontHub.shared
            .traitOverrideSink(for: host)
        vc.embed(host)
        StatusBarEngine.shared.attach(answerer: vc,
                                      base: initialSurface)
        // 带下内容采样源登记（单点，fix_statusbar_
        // band_content）：采样对象 = 本容器视图图
        // 层（应用内容图层全体，含内嵌托管视图与
        // 承载面）；视图未入窗（未挂到窗口）即未
        // 就绪，不臆测。系统状态栏不在应用图层树
        // 内，渲染本层无自反馈（采样器文件头）。
        StatusBarEngine.shared.setBandContentSource {
            [weak vc] ctx in
            guard let vc else { return .notReady }
            vc.loadViewIfNeeded()
            guard let view = vc.view,
                  view.window != nil
            else { return .notReady }
            return vc.bandSampler.sample(
                layer: view.layer, bandH: ctx.bandH,
                style: ctx.trait.userInterfaceStyle,
                dataLuminance: ctx.dataLuminance,
                flipThreshold: ctx.flipThreshold)
        }
        return vc
    }

    func updateUIViewController(
        _ vc: ContainerViewController,
        context: Context) {
        vc.host?.rootView = content()
    }

    /// 回答者本体：内嵌托管控制器持原根视图；
    /// 本类只答状态栏一件（+ 布局/外观触发送达
    /// 引擎），其余控制器行为全走系统默认。
    final class ContainerViewController:
        UIViewController {
        private(set) var host:
            StatusBarHostingController<Content>?
        /// 带区条带采样器（随容器存续：节流缓存
        /// 在此持有，fix_statusbar_band_content）。
        let bandSampler = StatusBarBandSampler()

        /// 回前台订阅令牌（fix_statusbar_
        /// appearance_toggle）：全应用唯一前台
        /// 订阅点，与外观订阅同位——回前台即送
        /// 引擎显式重估，不再靠布局回调的偶发
        /// 评估被动纠正。
        private var foregroundToken: NSObjectProtocol?
        private var keyboardTokens:
            [NSObjectProtocol] = []

        override func loadView() {
            let v = StatusBarContainerView()
            v.onMoveToWindow = { [weak self] in
                self?.noteKbSurfaceWindow()
            }
            view = v
        }

        override func viewDidLoad() {
            super.viewDidLoad()
            // 采样链透明（fix_ios_launch_
            // underlay_spin 终局修正）：键盘
            // backdrop 自后向前取首个不透明面——
            // 祖先链任一不透明层（根托管白底/
            // 平台宿主/容器页底）都会挡住背景面
            // 采样（run 49788351853：面在位但角
            // 区仍白实锤）。容器→窗（不含窗）祖
            // 先链+内托管视图全清底色+非不透明，
            // 采样直达 KbBackdropSurface；窗底
            // 页色与背景面同色，视觉零变化，状
            // 态栏带区采样透出背景面同色。
            view?.backgroundColor = .clear
            view?.isOpaque = false
            DiagLog.shared.log(.trace,
                "APP root backdrop bg=chain-clear")
            // P2 祖先链逐层涂色已整删（2026-12-16
            // 判别实证涂色非绘制面）；满幅延展认
            // 根 KbBackdropSurface 背景面（判别 3
            // 定案，SwiftUI 自有 representable）+
            // 祖先链透明（采样通道），两者缺一
            // 角区即白（判别 2/3 与终局 run 三轮
            // 实证）。
            foregroundToken = NotificationCenter.default
                .addObserver(
                    forName: UIApplication
                        .didBecomeActiveNotification,
                    object: nil, queue: .main) { [weak self] _ in
                    StatusBarEngine.shared.noteForeground()
                }
            // 键盘角区系统基线（fix_ios_kb_corner_
            // white2，2026-12-16 判别实证）：远程
            // 键盘 backdrop 只采样应用窗层级内的
            // UIKit 绘制面；SwiftUI T.bg 色层与容
            // 器内 underlay 皆不在采样面内，角区回
            // 落白。根治认满幅背景延展单层：根
            // KbBackdropSurface（判别 3 定案），键盘玻璃半透明合成
            // 与角区透出全走系统行为。旧涂透明+落
            // 定重涂机器整删（判别景证其开/关角
            // 区同白，非根因层）。本观察只记帧顶
            // +KBDIAG 账。
            keyboardTokens.append(
                NotificationCenter.default.addObserver(
                    forName: UIResponder
                        .keyboardDidShowNotification,
                    object: nil, queue: .main
                ) { [weak self] note in
                    let frame = (note.userInfo?[
                        UIResponder
                            .keyboardFrameEndUserInfoKey]
                        as? NSValue)?.cgRectValue
                    self?.kbLastFrameTop =
                        frame?.minY ?? -1
                    self?.kbDecisionLog()
                    self?.kbDiagDump()
                })
        }

        private var kbLastFrameTop: CGFloat = -1

        /// 键盘窗诊断账（用户 2026-12-15：真机
        /// 日志定位白层归属）：didShow 拍记完整窗账——窗/逐层子视图/
        /// layer 类名帧底色 opaque 圆角裁切，
        /// 首响应者类与外观/降低透明度同账，
        /// 搜索/天气/编辑三路径同格式对照。
        /// 纯诊断不改涂色；签名去重，树不变
        /// 不重复记，限频防刷屏。
        private var kbDiagSig = ""

        /// 键盘分层决策账（fix_ios_kb_corner_
        /// white2 分层诊断覆盖，2026-12-16 代码
        /// 层对账后落）：didShow 单行 info 常开
        /// 记四层决策——绘制覆盖（采样面内满
        /// 幅绘制面归属）、本地宿主层（宿主类
        /// 名层不透明覆盖判定）、外观与第一响
        /// 应者、键盘顶。判读口径：coverage=
        /// repr-surface 即背景面在位（identifier
        /// +帧底延展+不透明事实判定，fix_ios_
        /// launch_underlay_spin 改判：旧口径查
        /// 外来子视图序位，序位战已被 SwiftUI
        /// 每趟重钉证伪，背景面改认 SwiftUI 自
        /// 有 representable）；coverage=none:*
        /// 即背景面缺失/隐藏/帧不足；host=
        /// opaque:<类名> 即本地宿主兜底实锤
        /// （届时单点清该层）；全 clear 且
        /// coverage 缺失即远程回落。只读判定不
        /// 改层，清层须证据先行。
        private func kbDecisionLog() {
            var frName = "none"
            func findFR(_ v: UIView) {
                if v.isFirstResponder {
                    frName = "\(type(of: v))"
                }
                v.subviews.forEach(findFR)
            }
            var hostVerdict = "clear"
            func scanHost(_ v: UIView, _ d: Int) {
                guard d <= 12,
                      hostVerdict == "clear"
                else { return }
                let name =
                    String(describing: type(of: v))
                if (name.contains("InputSet")
                    || name.contains("Keyboard")
                    || name.contains("RemoteKeyboard"))
                    && v.isOpaque,
                   let bg = v.backgroundColor {
                    var r: CGFloat = 0, g: CGFloat = 0
                    var b: CGFloat = 0, a: CGFloat = 0
                    bg.resolvedColor(
                        with: traitCollection)
                        .getRed(&r, green: &g,
                                blue: &b, alpha: &a)
                    if a > 0.95 {
                        hostVerdict =
                            "opaque:" + name
                    }
                }
                v.subviews.forEach {
                    scanHost($0, d + 1)
                }
            }
            for w in UIApplication.shared.windows {
                findFR(w)
                scanHost(w, 0)
            }
            // 覆盖判定认背景面+采样链双事实
            // （fix_ios_launch_underlay_spin）：
            // identifier 认 KbBackdropSurface 面
            // （帧底延展到键盘顶之下、可见、不
            // 透明、底色不透明）且祖先链全透明
            // （任一不透明层挡采样，run
            // 49788351853 面在位角仍白实锤）。不
            // 认类名子串（线 B 假阴性教训：类名
            // 判定漏判 UIKitPlatformViewHost）。
            let coverage: String
            var surfaceBottom = -1
            var chainBlocker = ""
            if let window = view?.window {
                // 链认面→窗全祖先（representable
                // 平台宿主同在链内，run
                // 49792043321 宿主挡采样实锤）。
                var v: UIView? =
                    kbFindBackdropSurface(window)?
                        .superview ?? view
                while let cur = v, cur !== window {
                    var a: CGFloat = 0
                    if let bg = cur.backgroundColor {
                        var r: CGFloat = 0
                        var g: CGFloat = 0
                        var b: CGFloat = 0
                        bg.resolvedColor(
                            with: traitCollection)
                            .getRed(&r, green: &g,
                                    blue: &b,
                                    alpha: &a)
                    }
                    if cur.isOpaque || a > 0.05 {
                        chainBlocker =
                            "\(type(of: cur))"
                        break
                    }
                    v = cur.superview
                }
                if chainBlocker.isEmpty,
                   let inner = view?.subviews.first,
                   inner.isOpaque {
                    chainBlocker = "\(type(of: inner))"
                }
                // 前挡判定：窗内满幅无 contents
                // 底色不透明层（导航 HostingView
                // 白底类）挡采样，run
                // 49802145692 图层账实锤。
                if chainBlocker.isEmpty {
                    let surface =
                        kbFindBackdropSurface(window)
                    func front(_ v: UIView) {
                        guard chainBlocker.isEmpty
                        else { return }
                        if v !== window,
                           v !== surface,
                           v.frame == window.bounds,
                           v.layer.contents == nil,
                           let bg = v.backgroundColor {
                            var r: CGFloat = 0
                            var g: CGFloat = 0
                            var b: CGFloat = 0
                            var a: CGFloat = 0
                            bg.resolvedColor(
                                with: traitCollection)
                                .getRed(
                                    &r, green: &g,
                                    blue: &b,
                                    alpha: &a)
                            if a > 0.95 {
                                chainBlocker =
                                    "front:"
                                    + "\(type(of: v))"
                                return
                            }
                        }
                        v.subviews.forEach(front)
                    }
                    front(window)
                }
            }
            if let window = view?.window,
               let s = kbFindBackdropSurface(window) {
                let f = s.convert(s.bounds, to: window)
                surfaceBottom = Int(f.maxY)
                var a: CGFloat = 0
                if let bg = s.backgroundColor {
                    var r: CGFloat = 0, g: CGFloat = 0
                    var b: CGFloat = 0
                    bg.resolvedColor(
                        with: traitCollection)
                        .getRed(&r, green: &g,
                                blue: &b, alpha: &a)
                }
                if s.isHidden || s.alpha < 0.95 {
                    coverage = "none:hidden"
                } else if f.maxY < kbLastFrameTop
                    || f.width
                        < window.bounds.width - 1 {
                    coverage = "none:frame"
                } else if !s.isOpaque || a < 0.95 {
                    coverage = "none:translucent"
                } else if !chainBlocker.isEmpty {
                    coverage =
                        "none:chain-opaque:"
                        + chainBlocker
                } else {
                    coverage = "repr-surface"
                }
            } else {
                coverage = "none:no-surface"
            }
            // 来源面判定（真机对账分面）：搜索
            // TextField 与天气 SecureField 的
            // firstResponder 同为 UIFieldEditor，
            // 认宿主链事实——安全输入字段祖先=
            // weather，文本视图=editor，余
            // search。不靠 kbTop 猜面。
            var src = "search"
            func findSrc(_ v: UIView) {
                if v.isFirstResponder {
                    var a: UIView? = v
                    while let cur = a {
                        if let tf = cur
                            as? UITextField,
                           tf.isSecureTextEntry {
                            src = "weather"
                            return
                        }
                        if cur is UITextView {
                            src = "editor"
                            return
                        }
                        a = cur.superview
                    }
                }
                v.subviews.forEach(findSrc)
            }
            for w in UIApplication.shared.windows {
                findSrc(w)
            }
            DiagLog.shared.log(.info,
                "APP kb decision coverage="
                + coverage
                + " src=" + src
                + " host=" + hostVerdict
                + " style="
                + (traitCollection
                    .userInterfaceStyle == .dark
                    ? "dark" : "light")
                + " kbTop=\(Int(kbLastFrameTop))"
                + " surfaceBottom=\(surfaceBottom)"
                + " firstResponder=" + frName)
        }

        /// KBDIAG 全树账开关化（2026-12-16）：
        /// 决策行常开（kbDecisionLog），全树
        /// dump 默认关、UserDefaults
        /// moment.kbdiag.tree 开启时才记，生产
        /// 不常驻刷屏；真机定位白层归属时开。
        private func kbDiagDump() {
            guard UserDefaults.standard.bool(
                forKey: "moment.kbdiag.tree")
            else { return }
            func rgb(_ c: UIColor?) -> String {
                guard let c else { return "nil" }
                var r: CGFloat = 0, g: CGFloat = 0
                var b: CGFloat = 0, a: CGFloat = 0
                c.resolvedColor(with: traitCollection)
                    .getRed(&r, green: &g, blue: &b,
                            alpha: &a)
                return "\(Int(r * 255)),"
                    + "\(Int(g * 255)),"
                    + "\(Int(b * 255)),"
                    + String(format: "%.2f", a)
            }
            var lines: [String] = []
            var frName = "none"
            func findFR(_ v: UIView) {
                if v.isFirstResponder {
                    frName = "\(type(of: v))"
                }
                v.subviews.forEach(findFR)
            }
            UIApplication.shared.windows
                .filter { $0.windowLevel.rawValue == 0 }
                .forEach { findFR($0) }
            lines.append(
                "KBDIAG begin style="
                + (traitCollection
                    .userInterfaceStyle == .dark
                    ? "dark" : "light")
                + " reduceTransparency="
                + (UIAccessibility
                    .isReduceTransparencyEnabled
                    ? "1" : "0")
                + " kbTop=\(Int(kbLastFrameTop))"
                + " firstResponder=" + frName)
            func walk(_ v: UIView, _ d: Int) {
                guard d <= 7, lines.count < 70
                else { return }
                let f = v.frame
                lines.append(
                    "KBDIAG "
                    + String(repeating: " ", count: d)
                    + "\(type(of: v)) "
                    + "\(Int(f.minX)),\(Int(f.minY)) "
                    + "\(Int(f.width))x"
                    + "\(Int(f.height)) bg="
                    + rgb(v.backgroundColor)
                    + " op=\(v.isOpaque ? 1 : 0)"
                    + " cr="
                    + "\(Int(v.layer.cornerRadius))"
                    + " mask="
                    + "\(v.layer.masksToBounds ? 1 : 0)"
                    + " lmask="
                    + "\(v.layer.mask == nil ? 0 : 1)"
                    + " contents="
                    + "\(v.layer.contents == nil ? 0 : 1)")
                v.subviews.forEach { walk($0, d + 1) }
            }
            for w in UIApplication.shared.windows {
                lines.append(
                    "KBDIAG WIN \(type(of: w)) level="
                    + "\(w.windowLevel.rawValue) bg="
                    + rgb(w.backgroundColor)
                    + " op=\(w.isOpaque ? 1 : 0)")
                walk(w, 0)
            }
            lines.append("KBDIAG end")
            let sig = lines.joined(separator: "|")
            guard sig != kbDiagSig else { return }
            kbDiagSig = sig
            for line in lines {
                DiagLog.shared.log(.info, line)
            }
        }

        deinit {
            if let foregroundToken {
                NotificationCenter.default
                    .removeObserver(foregroundToken)
            }
            keyboardTokens.forEach {
                NotificationCenter.default
                    .removeObserver($0)
            }
        }

        func embed(
            _ host: StatusBarHostingController<Content>) {
            addChild(host)
            // 同引擎侧：view 在本工具链 SDK 接
            // 口为 Optional，先 loadViewIfNeeded
            // 再解包（原 IUO 语义下访问即加载，
            // 行为等价）。
            loadViewIfNeeded()
            host.loadViewIfNeeded()
            guard let view else { return }
            // 满幅露底钉子（fix_statusbar_root_
            // fullbleed）：内嵌托管视图背景显式
            // clear——内容未画到的带区须透出下层
            // 直至窗口底色（探针所设开屏同源色/
            // 根页底色），不许托管视图自带不透
            // 明底在此冒充（已 clear 时本行无
            // 副作用）。
            host.view.backgroundColor = .clear
            view.addSubview(host.view)
            host.view.frame = view.bounds
            host.view.autoresizingMask =
                [.flexibleWidth, .flexibleHeight]
            host.didMove(toParent: self)
            self.host = host
        }

        /// 背景面入窗账（fix_ios_launch_
        /// underlay_spin）：背景面本体是根
        /// ZStack 的 KbBackdropSurface（SwiftUI
        /// 管放置与序位），容器不安装任何外来
        /// 子视图；入窗单点只记一行在位账
        /// （每窗一次，窗身份守卫），供冷启景
        /// 与真机日志认面。上一构建盖层根因是
        /// 布局期向托管视图插外来子视图、序位
        /// 被 SwiftUI 重排顶到内容之上；根背外
        /// 来子视图虽被采样（矩阵实测），但
        /// SwiftUI 每趟重钉平台宿主 index0
        /// （run 49772131056 复位后仍 z=1），
        /// 序位战打不赢——整替为 SwiftUI 自有
        /// 背景面，结构上盖不了内容。
        private weak var kbSurfaceWindow: UIWindow?
        private func noteKbSurfaceWindow() {
            applyBackdrop()
            guard let window = view?.window,
                  kbSurfaceWindow !== window
            else { return }
            kbSurfaceWindow = window
            DiagLog.shared.log(.info,
                "APP kb backdrop surface=repr"
                + " frame="
                + "\(Int(window.bounds.width))x"
                + "\(Int(window.bounds.height))")
        }

        /// 认背景面：identifier 事实判定，不认
        /// 类名子串（线 B 假阴性教训）。
        private func kbFindBackdropSurface(
            _ v: UIView
        ) -> UIView? {
            if v.accessibilityIdentifier
                == "kb-backdrop-surface" {
                return v
            }
            for s in v.subviews {
                if let f = kbFindBackdropSurface(s) {
                    return f
                }
            }
            return nil
        }

        /// 回答者唯一性钉子：不向下转发询问。
        override var childForStatusBarStyle:
            UIViewController? { nil }

        override var preferredStatusBarStyle:
            UIStatusBarStyle {
            StatusBarEngine.shared.answer()
        }

        /// 布局落定触发（带高/尺寸变 → 引擎重估；
        /// 与 viewDidLayoutSubviews 节流口径等价
        /// ——evaluate 幂等且廉价，翻转另有去抖与
        /// 驻留门把关，不会因布局频次抖动）。
        /// 采样链透明（见 viewDidLoad 账）：布
        /// 局期幂等重认链透明，防框架复位宿主
        /// 底色挡采样。
        private func applyBackdrop() {
            // 采样链透明重认：容器→窗祖先链清
            // 底色+非不透明，面祖先链与前挡层
            // 认 KbBackdropChain 单点。只写属
            // 性、不改层级，布局期幂等。
            guard let window = view?.window else {
                view?.backgroundColor = .clear
                view?.isOpaque = false
                return
            }
            var v: UIView? = view
            while let cur = v, cur !== window {
                cur.backgroundColor = .clear
                cur.isOpaque = false
                v = cur.superview
            }
            if let inner = view?.subviews.first {
                inner.isOpaque = false
            }
            KbBackdropChain.clear(
                window: window,
                trait: traitCollection)
        }

        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()
            // 布局期零层级变更（fix_ios_launch_
            // underlay_spin）：背景面归 SwiftUI
            // 自有 representable，本回调只剩底
            // 色幂等写+引擎布局送达。
            applyBackdrop()
            StatusBarEngine.shared.noteLayout()
        }

        /// 外观/特征变化送达（全应用唯一外观订
        /// 阅点，fix_statusbar_appearance_
        /// trigger）：userInterfaceStyle 变化 =
        /// 外观切换确定性事件 → 引擎确定性入口
        /// （重算 + 直落，不经去抖候选）；其余
        /// trait 变化（内容尺寸等）仍走普通重估
        /// 通道。style 过滤同时合并同帧重复触发
        /// （一次切换 style 只变一次）。
        override func traitCollectionDidChange(
            _ previous: UITraitCollection?) {
            super.traitCollectionDidChange(previous)
            if previous?.userInterfaceStyle
                != traitCollection.userInterfaceStyle {
                StatusBarEngine.shared
                    .noteAppearanceChanged()
                // 外观切换决策账：背景面认动态
                // 色 T.bgUI 自动重解（不重涂），记
                // 一行供真机判读深→浅角区跟随。
                DiagLog.shared.log(.info,
                    "APP kb backdrop trait style="
                    + (traitCollection
                        .userInterfaceStyle == .dark
                        ? "dark" : "light")
                    + " color=dynamic-reresolve")
            } else {
                StatusBarEngine.shared.noteTrait()
            }
        }
    }
}

// ── 带区条带带内剪枝渲染（fix_statusbar_band_prune，
// 256 真机定案；采样器本体在 MomentStatusBarPixel）──
extension StatusBarPixel {
    /// 带内剪枝渲染：只走与带相交的子树，逐层
    /// 按树序绘自身面（底色→contents/渐变/形状/
    /// 文本→子层→边框）。非 CGImage contents
    /// （背板/玻璃）与委托自绘不绘——其下已绘层
    /// 即带下实景；mask 不复刻，登记。
    static func renderBand(
        ctx: CGContext, layer: CALayer,
        toRoot: CGAffineTransform,
        opacity: CGFloat, band: CGRect) {
        let eff = opacity * CGFloat(layer.opacity)
        if layer.isHidden || eff < 0.02 { return }
        let frame = layer.bounds.applying(toRoot)
        var reach = frame
        if layer.shadowOpacity > 0.01 {
            let m = min(layer.shadowRadius
                + abs(layer.shadowOffset.width)
                + abs(layer.shadowOffset.height), 40)
            reach = frame.insetBy(dx: -m, dy: -m)
        }
        guard reach.intersects(band) else { return }
        ctx.saveGState()
        ctx.setAlpha(eff)
        ctx.concatenate(toRoot)
        let b = layer.bounds
        let radius = min(layer.cornerRadius,
                         min(b.width, b.height) / 2)
        if radius > 0 {
            ctx.addPath(CGPath(
                roundedRect: b, cornerWidth: radius,
                cornerHeight: radius, transform: nil))
            ctx.clip()
        }
        if let bg = layer.backgroundColor,
           bg.alpha > 0.003 {
            ctx.setFillColor(bg)
            ctx.fill(b)
        }
        if let grad = layer as? CAGradientLayer,
           let colors = grad.colors as? [CGColor],
           !colors.isEmpty {
            let locs = (grad.locations as? [NSNumber])?
                .map { CGFloat($0.doubleValue) }
            if let g = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: colors as CFArray,
                locations: locs) {
                ctx.drawLinearGradient(
                    g,
                    start: CGPoint(
                        x: b.minX + grad.startPoint.x
                            * b.width,
                        y: b.minY + grad.startPoint.y
                            * b.height),
                    end: CGPoint(
                        x: b.minX + grad.endPoint.x
                            * b.width,
                        y: b.minY + grad.endPoint.y
                            * b.height),
                    options: [.drawsBeforeStartLocation,
                              .drawsAfterEndLocation])
            }
        } else if let shape = layer as? CAShapeLayer,
                  let path = shape.path {
            if let fill = shape.fillColor,
               fill.alpha > 0.003 {
                ctx.setFillColor(fill)
                ctx.addPath(path)
                ctx.fillPath()
            }
            if let stroke = shape.strokeColor,
               stroke.alpha > 0.003,
               shape.lineWidth > 0 {
                ctx.setStrokeColor(stroke)
                ctx.setLineWidth(shape.lineWidth)
                ctx.addPath(path)
                ctx.strokePath()
            }
        } else if let text = layer as? CATextLayer,
                  let s = text.string as? String,
                  !s.isEmpty {
            let font = (text.font as? UIFont)
                ?? FontFactory.uiFont(
                    size: text.fontSize)
            let color = text.foregroundColor
                .map { UIColor(cgColor: $0) }
                ?? UIColor.black
            (s as NSString).draw(
                in: b,
                withAttributes: [.font: font,
                                 .foregroundColor: color])
        } else if let contents = layer.contents,
                  CFGetTypeID(contents as CFTypeRef)
                      == CGImage.typeID {
            let cg = contents as! CGImage
            let rect = contentsRect(
                layer: layer, cg: cg)
            if rect.width > 0, rect.height > 0 {
                ctx.saveGState()
                ctx.clip(to: b)
                ctx.translateBy(x: rect.minX,
                                y: rect.maxY)
                ctx.scaleBy(x: 1, y: -1)
                ctx.draw(cg, in: CGRect(
                    x: 0, y: 0, width: rect.width,
                    height: rect.height))
                ctx.restoreGState()
            }
        }
        ctx.restoreGState()
        if let subs = layer.sublayers {
            ctx.saveGState()
            if layer.masksToBounds {
                ctx.concatenate(toRoot)
                if radius > 0 {
                    ctx.addPath(CGPath(
                        roundedRect: b,
                        cornerWidth: radius,
                        cornerHeight: radius,
                        transform: nil))
                } else {
                    ctx.addRect(b)
                }
                ctx.clip()
                ctx.concatenate(toRoot.inverted())
            }
            for sub in subs {
                let m = affineApprox(of: sub.transform)
                let anchor = CGPoint(
                    x: sub.bounds.origin.x
                        + sub.anchorPoint.x
                            * sub.bounds.width,
                    y: sub.bounds.origin.y
                        + sub.anchorPoint.y
                            * sub.bounds.height)
                let local = CGAffineTransform(
                    translationX: -anchor.x,
                    y: -anchor.y)
                    .concatenating(m)
                    .concatenating(CGAffineTransform(
                        translationX: sub.position.x,
                        y: sub.position.y))
                renderBand(
                    ctx: ctx, layer: sub,
                    toRoot: local.concatenating(toRoot),
                    opacity: eff, band: band)
            }
            ctx.restoreGState()
        }
        if layer.borderWidth > 0,
           let bc = layer.borderColor,
           bc.alpha > 0.003 {
            ctx.saveGState()
            ctx.setAlpha(eff)
            ctx.concatenate(toRoot)
            ctx.setStrokeColor(bc)
            ctx.setLineWidth(layer.borderWidth)
            ctx.stroke(b.insetBy(
                dx: layer.borderWidth / 2,
                dy: layer.borderWidth / 2))
            ctx.restoreGState()
        }
    }

    /// contents 绘制矩形（contentsRect+gravity
    /// 主形态；余认居中原尺寸）。
    static func contentsRect(
        layer: CALayer, cg: CGImage) -> CGRect {
        let b = layer.bounds
        let cr = layer.contentsRect
        let base = CGRect(
            x: b.minX + cr.minX * b.width,
            y: b.minY + cr.minY * b.height,
            width: cr.width * b.width,
            height: cr.height * b.height)
        let iw = CGFloat(cg.width) / max(layer.contentsScale, 1)
        let ih = CGFloat(cg.height) / max(layer.contentsScale, 1)
        guard iw > 0, ih > 0, base.width > 0,
              base.height > 0 else { return base }
        switch layer.contentsGravity {
        case .resize:
            return base
        case .resizeAspect, .resizeAspectFill:
            let s = layer.contentsGravity == .resizeAspect
                ? min(base.width / iw, base.height / ih)
                : max(base.width / iw, base.height / ih)
            return CGRect(x: base.midX - iw * s / 2,
                          y: base.midY - ih * s / 2,
                          width: iw * s, height: ih * s)
        default:
            return CGRect(x: base.midX - iw / 2,
                          y: base.midY - ih / 2,
                          width: iw, height: ih)
        }
    }

    /// CATransform3D 仿射近似（采样面三维层按
    /// 仿射绘；身份门仍按未知权重计）。
    static func affineApprox(
        of t: CATransform3D) -> CGAffineTransform {
        CGAffineTransform(a: t.m11, b: t.m12, c: t.m21,
                          d: t.m22, tx: t.m41, ty: t.m42)
    }
}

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
    }
}

/// 容器视图（fix_ios_launch_underlay_spin）：
/// 入窗事件单点——didMoveToWindow 是本容器唯
/// 一允许变更窗口层级的时点（kb underlay 安
/// 装）。布局回调（viewDidLayoutSubviews）内
/// 零层级变更：上一构建在布局期向 SwiftUI 托管
/// 视图插外来子视图，子视图序归 SwiftUI 管
/// 理，更新重排时外来子视图被顶到内容之上
/// 满幅盖内容（真机日志定案 H1 盖层；自旋
/// 假说已被真机日志证伪：七会话每会话安装
/// 恰一行、load 全完成）。入窗事件每窗至多
/// 触发数次且不随布局频次放大。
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
                self?.installKbUnderlay()
            }
            view = v
        }

        override func viewDidLoad() {
            super.viewDidLoad()
            // 根底色单源（fix_ios_keyboard_white_
            // corners，用户 2026-12-11 真机实报）：
            // 键盘升起时 SwiftUI 内容面随键盘安全区
            // 收缩，键盘玻璃圆角外露出的即本容器
            // 视图底——此前未设底色呈系统白，键盘
            // 四角白色直角、收起动画期白块跟随。
            // 底色认 T.bgUI（与根 T.bg/窗口底色同
            // 源、动态色浅深自适应），宿主 clear
            // 透出本底；编辑/图片承载 clear 同受
            // 本底覆盖，键盘胶囊/工具栏同类面一并
            // 收敛，不逐面补底。
            view?.backgroundColor = T.bgUI
            DiagLog.shared.log(.trace,
                "APP root backdrop bg=page")
            // P2 祖先链逐层涂色已整删（2026-12-16
            // 判别实证 backgroundColor 非绘制面、
            // 键盘 backdrop 不采样）；满幅延展认
            // 根背 underlay 单层（installKb
            // Underlay，入窗单点安装），容器底
            // 单行保留供带区采样与露底。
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
            // 落白。根治认满幅背景延展单层：根背 underlay（见 installKbUnderlay，
            // 入窗单点安装），键盘玻璃半透明合成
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
        /// root-underlay 即角区透页底走系统
        /// 合成；coverage=covered:* 即 underlay
        /// 盖内容异常（fix_ios_launch_underlay_
        /// spin 补 z 序判定：旧口径只查 superview
        /// +frame，盖住时账面仍报正常，属诊断
        /// 缺口）；host=opaque:<类名> 即本地宿
        /// 主兜底实锤（届时单点清该层）；全
        /// clear 且 coverage 缺失即远程回落。只
        /// 读判定不改层，清层须证据先行。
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
            let coverage: String
            if let u = kbUnderlay,
               let window = view?.window,
               let rootView = window
                   .rootViewController?.view {
                if u.superview !== rootView {
                    coverage = "none:removed"
                } else if u.frame != rootView.bounds {
                    coverage = "none:frame"
                } else if let ui = rootView.subviews
                        .firstIndex(of: u),
                    let ci = rootView.subviews
                        .firstIndex(where: {
                            view === $0
                                || (view?.isDescendant(
                                    of: $0) ?? false)
                        }),
                    ui > ci {
                    // 内容面认容器视图在根视图中的
                    // 直子祖先（平台宿主）：underlay
                    // 序在其上即盖内容（上一构建盖
                    // 层形态），序位事实判定不认类
                    // 名子串。
                    coverage = "covered:z-above-content"
                } else {
                    coverage = "root-underlay"
                }
            } else if kbUnderlay == nil {
                coverage = "none:no-underlay"
            } else {
                coverage = "none:misplaced"
            }
            DiagLog.shared.log(.info,
                "APP kb decision coverage="
                + coverage
                + " host=" + hostVerdict
                + " style="
                + (traitCollection
                    .userInterfaceStyle == .dark
                    ? "dark" : "light")
                + " kbTop=\(Int(kbLastFrameTop))"
                + " installCount=\(kbInstallCount)"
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

        /// 回答者唯一性钉子：不向下转发询问。
        /// 满幅背景延展单层（fix_ios_kb_corner_
        /// white2 立层、fix_ios_launch_underlay_
        /// spin 换安装机制）：underlay 挂根 VC
        /// view 背部（index 0）。采样面判别矩阵
        /// 实测（run 49759314974）：根背红面被
        /// 键盘 backdrop 采样（角区纯红），窗
        /// 背/过渡背/容器背皆不采样（角区回落
        /// 白，窗级安装首跑白三角实锤）。帧认
        /// 根 bounds 自适应，键盘下恒有 UIKit
        /// 绘制面，角区透页底、玻璃半透明合成
        /// 走系统。
        ///
        /// 安装机制（启动卡死根治）：只在容器视
        /// 图 didMoveToWindow 单点调用——此时平
        /// 台宿主已插入根视图，sendSubviewToBack
        /// 后 underlay 恒 index 0，SwiftUI 更新
        /// 不重插平台宿主（rootred2 三轮导航更
        /// 新后序位实测恒定）。上一构建盖层根
        /// 因是布局期安装抢在平台宿主插入之前，
        /// 宿主以 index 0 插入把 underlay 顶到
        /// 内容之上。每窗一次（窗身份+在位校
        /// 验），同窗重复安装记 anomaly 行；安
        /// 装后校验 index 0，非 0 记 anomaly 行
        /// （盖层形态 Diag 可见，kbDecisionLog
        /// 另有 z 序判定兜底）。布局期零层级变
        /// 更，安装次数由入窗事件数上界锁定。
        private var kbUnderlay: UIView?
        private weak var kbInstalledWindow:
            UIWindow?
        private var kbInstallCount = 0
        private func installKbUnderlay() {
            guard let window = view?.window,
                  let rootView = window
                      .rootViewController?.view
            else { return }
            if kbInstalledWindow === window,
               let u = kbUnderlay,
               u.superview === rootView {
                return
            }
            if kbInstalledWindow === window {
                DiagLog.shared.log(.info,
                    "APP kb underlay anomaly reinstall"
                    + " installCount="
                    + "\(kbInstallCount + 1)"
                    + " surface=root")
            }
            kbUnderlay?.removeFromSuperview()
            let underlay = UIView(
                frame: rootView.bounds)
            underlay.backgroundColor = T.bgUI
            underlay.isOpaque = true
            underlay.isUserInteractionEnabled = false
            underlay.autoresizingMask =
                [.flexibleWidth, .flexibleHeight]
            // 显式插入内容宿主之下（不认
            // sendSubviewToBack 的背部所有权）：
            // 内容面认容器视图在根视图中的直子
            // 祖先（平台宿主），underlay 恒插其
            // 下；祖先缺席时退 sendToBack。
            if let ancestor = rootView.subviews
                .first(where: {
                    view === $0
                        || (view?.isDescendant(of: $0)
                            ?? false)
                }) {
                rootView.insertSubview(
                    underlay, belowSubview: ancestor)
            } else {
                rootView.addSubview(underlay)
                rootView.sendSubviewToBack(underlay)
            }
            kbUnderlay = underlay
            kbInstalledWindow = window
            kbInstallCount += 1
            let zIndex = rootView.subviews
                .firstIndex(of: underlay) ?? -1
            if !kbUnderlayOrderOK() {
                // fail-safe：序位不达标即移除
                // underlay（角区回落白可接受，盖
                // 内容不可接受）+ anomaly 账。
                DiagLog.shared.log(.info,
                    "APP kb underlay anomaly zorder"
                    + " z=\(zIndex) surface=root"
                    + " action=remove")
                underlay.removeFromSuperview()
                kbUnderlay = nil
                kbInstalledWindow = nil
                return
            }
            DiagLog.shared.log(.info,
                "APP kb underlay install"
                + " surface=root frame="
                + "\(Int(rootView.bounds.width))x"
                + "\(Int(rootView.bounds.height))"
                + " z=\(zIndex)"
                + " installCount=\(kbInstallCount)")
        }

        /// 序位不变量：underlay 在根视图中恒
        /// 位于内容宿主（容器直子祖先）之下。
        private func kbUnderlayOrderOK() -> Bool {
            guard let u = kbUnderlay,
                  let rootView = view?.window?
                      .rootViewController?.view,
                  u.superview === rootView,
                  let ui = rootView.subviews
                      .firstIndex(of: u),
                  let ci = rootView.subviews
                      .firstIndex(where: {
                          view === $0
                              || (view?.isDescendant(
                                  of: $0) ?? false)
                      })
            else { return false }
            return ui < ci
        }

        /// 出现面序位复检（非布局期）：序位被
        /// 外力翻转时复位到内容宿主之下并记
        /// anomaly；复位失败即 fail-safe 移除。
        override func viewDidAppear(
            _ animated: Bool
        ) {
            super.viewDidAppear(animated)
            guard let u = kbUnderlay,
                  let rootView = view?.window?
                      .rootViewController?.view,
                  u.superview === rootView
            else { return }
            if kbUnderlayOrderOK() { return }
            if let ancestor = rootView.subviews
                .first(where: {
                    view === $0
                        || (view?.isDescendant(of: $0)
                            ?? false)
                }) {
                rootView.insertSubview(
                    u, belowSubview: ancestor)
            }
            if kbUnderlayOrderOK() {
                DiagLog.shared.log(.info,
                    "APP kb underlay anomaly zorder"
                    + " action=reinsert-below-host")
            } else {
                DiagLog.shared.log(.info,
                    "APP kb underlay anomaly zorder"
                    + " action=remove")
                u.removeFromSuperview()
                kbUnderlay = nil
                kbInstalledWindow = nil
            }
        }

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
        /// 容器底单行（祖先链逐层涂色已删，见
        /// viewDidLoad 账）：布局期幂等重认
        /// T.bgUI，防框架复位宿主底色。
        private func applyBackdrop() {
            // 根底色单源：容器底认 T.bgUI 动态
            // 色（带区采样与露底面）；祖先链逐层
            // 涂色已删（backgroundColor 非绘制
            // 面、键盘 backdrop 不采样，判别实
            // 证其不治角区，满幅延展认根背
            // underlay 单层）。本函数只写底色属
            // 性、不改层级，布局期幂等。
            view?.backgroundColor = T.bgUI
        }

        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()
            // 布局期零安装（fix_ios_launch_
            // underlay_spin）：underlay 安装只认
            // didMoveToWindow 单点，本回调只剩
            // 底色幂等写+引擎布局送达+序位复位。
            // 序位复位只重排既有 underlay（不新
            // 建不安装）：SwiftUI 早期身份重建
            // （开屏→根过渡）会把平台宿主以
            // index 0 重插、underlay 顶到内容之
            // 上（run 49766797765 冷启景实锤
            // z=1），复位在同趟布局内收敛——复
            // 位后序位达标即不再变更，宿主重插
            // 只发生于身份重建而非每趟更新
            // （rootred2 更新驱动实测），不构成
            // 布局环；翻转计数熔断兜底。
            applyBackdrop()
            kbReassertUnderlayOrder()
            StatusBarEngine.shared.noteLayout()
        }

        /// 序位复位：underlay 被顶到内容宿主
        /// 之上时复位其下；翻转超 3 次熔断移
        /// 除（fail-safe，角区回落白可接受、
        /// 盖内容不可接受）。
        private var kbOrderFlips = 0
        private func kbReassertUnderlayOrder() {
            guard let u = kbUnderlay,
                  let rootView = view?.window?
                      .rootViewController?.view,
                  u.superview === rootView
            else { return }
            if kbUnderlayOrderOK() { return }
            kbOrderFlips += 1
            if kbOrderFlips > 3 {
                DiagLog.shared.log(.info,
                    "APP kb underlay anomaly zorder"
                    + " flips=\(kbOrderFlips)"
                    + " action=remove")
                u.removeFromSuperview()
                kbUnderlay = nil
                kbInstalledWindow = nil
                return
            }
            if let ancestor = rootView.subviews
                .first(where: {
                    view === $0
                        || (view?.isDescendant(of: $0)
                            ?? false)
                }) {
                rootView.insertSubview(
                    u, belowSubview: ancestor)
            }
            DiagLog.shared.log(.info,
                "APP kb underlay anomaly zorder"
                + " flips=\(kbOrderFlips)"
                + " action=reinsert-below-host"
                + " ok=\(kbUnderlayOrderOK() ? 1 : 0)")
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
                // 外观切换决策账：underlay 认动态
                // 色 T.bgUI 自动重解（不重涂），记
                // 一行供真机判读深→浅角区跟随。
                DiagLog.shared.log(.info,
                    "APP kb underlay trait style="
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

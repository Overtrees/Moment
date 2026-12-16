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
    /// 托管树布局落定回调（fix_ios_kb_paint_
    /// appearance）：容器据此在键盘在位时去抖
    /// 重采样键盘圆角涂色——外观/背景/呈现面
    /// 变化后相邻面实际渲染色以布局落定为准。
    var onLayout: (() -> Void)?

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        StatusBarEngine.shared.invalidate()
        onLayout?()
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
            // P2 续修（fix_ios_keyboard_white_
            // corners2，用户 2026-12-11 1.0.8 真机
            // 依旧）：P 只涂容器层未除白——容器是
            // WindowGroup 根视图的子控制器，键盘升
            // 起时 SwiftUI 按键盘安全区收缩容器帧，
            // 容器底根本不延展到键盘之后；键盘玻
            // 璃圆角外露的是祖先层 WindowGroup 宿
            // 主视图的系统白（窗口底色 T.bgUI 被其
            // 不透明面盖住）。祖先链逐层同认 T.bgUI
            // 单源，任一层露底皆页底色。
            foregroundToken = NotificationCenter.default
                .addObserver(
                    forName: UIApplication
                        .didBecomeActiveNotification,
                    object: nil, queue: .main) { [weak self] _ in
                    StatusBarEngine.shared.noteForeground()
                    // 后台期外观可能已切换：回前台
                    // 键盘在位则落定重采样涂色。
                    self?.scheduleKbRepaint(
                        reason: "foreground")
                }
            // 线 S 定因（fix_ios_keyboard_white_
            // search，2026-12-11 模拟器量测 proven）：
            // 应用窗全链已是页底色 (218,227,240)，
            // 白角在键盘容器内——UITextEffectsWindow
            // 的 UIKeyboardItemContainerView/
            // _UIRemoteKeyboardPlaceholderView 底色
            // nil 且 opaque，远程键盘玻璃圆角外由
            // 系统填纯白 (255,255,255)，与标题/搜索
            // 路径无关。只涂键盘区容器/占位两类
            // （帧高小于窗高守卫），圆角外露页底色。
            // 紧急续修（fix_ios_keyboard_content_
            // blank，用户 2026-12-12 真机 1.1.0 实报
            // 任一键盘升起内容全消失）：原实现给所有
            // level>0 窗口及含 Keyboard/TrackingWindow
            // 字样的视图刷不透明页底色——键盘窗与
            // UITrackingWindowView 皆全屏透明层，刷
            // 实色即整屏盖住应用内容，只剩键盘+背景
            // （严格 27.2 两景复现：键盘上方像素唯一
            // 色、窗账全屏 bg 不透明）。窗口与全屏层
            // 永不涂，涂面收敛到键盘帧内两类。
            for name in [UIResponder
                            .keyboardWillShowNotification,
                         UIResponder
                            .keyboardDidShowNotification,
                         UIResponder
                            .keyboardWillChangeFrameNotification] {
                keyboardTokens.append(
                    NotificationCenter.default
                        .addObserver(
                            forName: name, object: nil,
                            queue: .main) { [weak self] note in
                            let frame = (note.userInfo?[
                                UIResponder
                                    .keyboardFrameEndUserInfoKey]
                                as? NSValue)?.cgRectValue
                            self?.paintKeyboardWindow(
                                frame: frame,
                                force: name == UIResponder
                                    .keyboardDidShowNotification,
                                reason: "kb-note")
                            // sheet 与键盘同升时动画期
                            // 条带可能采到压暗面：落定
                            // 后强刷一次（帧顶未变才涂，
                            // 键盘已收/已移位不误涂）。
                            if name == UIResponder
                                .keyboardDidShowNotification,
                               let frame {
                                DispatchQueue.main
                                    .asyncAfter(
                                        deadline: .now()
                                            + 0.45) {
                                        [weak self] in
                                        guard let self,
                                              abs(frame.minY
                                                - kbLastFrameTop)
                                                < 1
                                        else { return }
                                        paintKeyboardWindow(
                                            frame: frame,
                                            force: true,
                                            reason: "kb-settle")
                                    }
                            }
                        })
            }
            keyboardTokens.append(
                NotificationCenter.default.addObserver(
                    forName: UIResponder
                        .keyboardWillHideNotification,
                    object: nil, queue: .main
                ) { [weak self] _ in
                    self?.kbLastFrameTop = -1
                    self?.kbRepaintWork?.cancel()
                    self?.kbRepaintWork = nil
                })
        }

        // 键盘圆角底色跟随当前呈现面单源
        // （fix_ios_keyboard_corner_surface，
        // 用户 2026-12-14 真机图）：旧机制恒涂
        // 页底色 T.bgUI——正文/搜索面正确，但
        // 图文文本 sheet（系统白面）升键盘时
        // 圆角外露灰蓝页色，与 sheet 面断层；
        // 系统 picker/分享 sheet 内搜索、alert
        // 压暗面、备忘自定义底色同病。根治不
        // 逐面登记色值：采样应用窗在键盘顶角
        // 正上方相邻条带的实际渲染色（状态栏
        // 带区采样同族，条带仅 14×7×2 非整屏），
        // 涂回键盘容器/占位两类——圆角外恒与
        // 相邻面同色，未来新呈现面自动跟随。
        // 采样失败回落 T.bgUI 并记账，不静默。
        // 涂面范围不变（线 S/172 血统）：精确
        // 两类 + 帧高小于窗高，窗口与全屏透明
        // 层永不涂，防宽涂盖键盘内容复发。
        private var kbLastPaintAt: TimeInterval = 0
        private var kbLastFrameTop: CGFloat = -1
        private var kbLastLogKey = ""
        private var kbRepaintWork: DispatchWorkItem?
        private var kbRepaintFirstAt: TimeInterval = 0
        /// 落定重涂单点（fix_ios_kb_paint_
        /// appearance，用户 2026-12-15 真机图：
        /// 深→浅后键盘两上角残留深色条）：旧
        /// trait 拍即时采样——traitCollection
        /// DidChange 时 SwiftUI 子树尚未按新
        /// colorScheme 重渲，layer.render 采到
        /// 旧外观像素涂回；其后键盘帧不变，
        /// changeFrame 非强刷按帧顶未动早退，
        /// 永不重判。根治认布局落定：外观/
        /// 背景色图/呈现面变化皆触发托管树
        /// 布局，键盘在位时去抖 180ms 后强刷
        /// 重采样（连续布局至多顺延 0.6s 不
        /// 无限推迟）；trait/回前台同入本单
        /// 点。涂面范围不变（两类+帧高守卫）。
        func scheduleKbRepaint(reason: String) {
            guard kbLastFrameTop > 0 else { return }
            let now = CFAbsoluteTimeGetCurrent()
            if kbRepaintWork == nil {
                kbRepaintFirstAt = now
            }
            kbRepaintWork?.cancel()
            let delay = min(0.18, max(0.02,
                kbRepaintFirstAt + 0.6 - now))
            let top = kbLastFrameTop
            let work = DispatchWorkItem { [weak self] in
                guard let self else { return }
                kbRepaintWork = nil
                guard kbLastFrameTop > 0,
                      abs(kbLastFrameTop - top) < 1
                else { return }
                paintKeyboardWindow(
                    frame: CGRect(x: 0, y: top,
                                  width: 0, height: 0),
                    force: true, reason: reason)
            }
            kbRepaintWork = work
            DispatchQueue.main.asyncAfter(
                deadline: .now() + delay,
                execute: work)
        }
        private func paintKeyboardWindow(
            frame: CGRect?, force: Bool,
            reason: String) {
            #if MOMENT_SIM_SCREENSHOTS
            // kb-corner2 off 对照：全关键盘适配层，
            // 键盘升起前即不涂，量系统基线。
            if SimScene.current.contains("-off") {
                return
            }
            #endif
            let now = CFAbsoluteTimeGetCurrent()
            // changeFrame 动画期高频：120ms 节流
            // （didShow 强刷落定色）；帧顶未动且
            // 非强刷不重采样。
            if !force {
                if now - kbLastPaintAt < 0.12 { return }
                if let frame,
                   abs(frame.minY - kbLastFrameTop) < 1 {
                    return
                }
            }
            kbLastPaintAt = now
            if let frame { kbLastFrameTop = frame.minY }
            // 圆角透明根治（fix_ios_kb_corner_
            // transparent，用户 2026-12-15 真机：
            // 键盘左右上角页面背景色致直角）：
            // 旧机制采样相邻面平色涂满容器矩形，
            // 圆角外被平色填成直角、且与渐变/图
            // 背景断层。整替为透明：容器/占位
            // clear+非 opaque，圆角外透出应用窗
            // 实际页面（背景延展键盘后），键盘
            // 玻璃圆角形态完整。采样机制退役。
            let source = "transparent"
            var painted = 0
            for w in UIApplication.shared.windows
            where w.windowLevel.rawValue > 0 {
                func walk(_ v: UIView) {
                    let n = String(
                        describing: type(of: v))
                    if (n == "UIKeyboardItemContainerView"
                        || n == "_UIRemoteKeyboard"
                            + "PlaceholderView")
                        && v.frame.height
                            < w.bounds.height {
                        v.backgroundColor = .clear
                        v.isOpaque = false
                        // 注：顶角裁切已证伪退役
                        // （远程镜像内容不受本地
                        // mask 裁切）；根治认根
                        // underlay 内容层，见 embed。
                        painted += 1
                    }
                    v.subviews.forEach(walk)
                }
                walk(w)
            }
            if force { kbDiagDump() }
            let key = "\(source)|\(painted)"
            if painted > 0, key != kbLastLogKey {
                kbLastLogKey = key
                DiagLog.shared.log(.trace,
                    "APP keyboard backdrop surface="
                    + "\(source) painted=\(painted)"
                    + " reason=\(reason) style="
                    + (traitCollection
                        .userInterfaceStyle == .dark
                        ? "dark" : "light"))
            }
        }


        /// 键盘窗诊断账（用户 2026-12-15：真机
        /// 日志定位白层归属）：didShow/settle
        /// 强刷拍记完整窗账——窗/逐层子视图/
        /// layer 类名帧底色 opaque 圆角裁切，
        /// 首响应者类与外观/降低透明度同账，
        /// 搜索/天气/编辑三路径同格式对照。
        /// 纯诊断不改涂色；签名去重，树不变
        /// 不重复记，限频防刷屏。
        private var kbDiagSig = ""
        private func kbDiagDump() {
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
            host.onLayout = { [weak self] in
                self?.scheduleKbRepaint(
                    reason: "layout-settle")
            }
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
            // 键盘圆角 underlay（fix_ios_kb_
            // corner_underlay，2026-12-15 对照
            // 实证）：远程键盘 backdrop 采样认
            // 应用内容层绘制、不认 view/窗口
            // backgroundColor——首页搜索/天气
            // SwiftUI 路径内容区随键盘收缩，
            // 圆角外回落外观白；plain/editor
            // 内容满幅绘制则正常。根视图满幅
            // 页底 underlay 子视图（动态色浅深
            // 自适应）使键盘下恒有内容层绘制，
            // 圆角外透页底。变体景实证：
            // underlay 角 (218,227,240)=页底，
            // fieldbg/windowbg 仍纯白。
            let underlay = UIView(frame: view.bounds)
            underlay.backgroundColor = T.bgUI
            underlay.isUserInteractionEnabled = false
            underlay.autoresizingMask =
                [.flexibleWidth, .flexibleHeight]
            view.addSubview(underlay)
            view.addSubview(host.view)
            host.view.frame = view.bounds
            host.view.autoresizingMask =
                [.flexibleWidth, .flexibleHeight]
            host.didMove(toParent: self)
            self.host = host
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
        /// 祖先链底色单源（P2）：容器→WindowGroup
        /// 宿主视图→窗口逐层认 T.bgUI。布局期调用
        /// （入窗/键盘升起收缩/旋转皆触发布局），
        /// 幂等廉价；动态色浅深自适应不需重涂，
        /// 重涂只防框架复位宿主底色。Diag 首记祖
        /// 先类名供真机对账层账。
        private var backdropLogged = false
        private func applyBackdrop() {
            guard let view else { return }
            view.backgroundColor = T.bgUI
            var ancestor = view.superview
            while let layer = ancestor,
                  !(layer is UIWindow) {
                layer.backgroundColor = T.bgUI
                ancestor = layer.superview
            }
            // 窗口底色归 LaunchChromeProbe 单点
            // （开屏同源色→退出后 T.bgUI），此处不
            // 抢写免开屏间隙帧色冲突。
            if !backdropLogged, view.window != nil {
                backdropLogged = true
                DiagLog.shared.log(.trace,
                    "APP backdrop chain page ancestor="
                    + String(describing:
                        type(of: view.superview as Any)))
            }
        }

        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()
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
                // 采样色为已解析静态色：外观切换
                // 须按新外观重采样涂回，但 trait
                // 拍子树未重渲、即时采样采旧像素
                // （真机残留深色条定因）——入落
                // 定重涂单点，布局落定后强刷。
                scheduleKbRepaint(
                    reason: "appearance")
            } else {
                StatusBarEngine.shared.noteTrait()
            }
        }
    }
}

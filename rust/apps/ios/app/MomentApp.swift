// Moment 原生阶段 2 首版：SwiftUI + moment-ffi（Rust Core）。
// 列表（日期分组/搜索/置顶/删除/新建）+ 块编辑器（段落/
// 标题/todo 可编辑、长按拖拽重排、块增删、自动存回）。
// 现状（0.5.0）：列表/搜索/编辑/行内标记（含 link 段 url
// 保真）/图片/gallery/卡片/视频/附件/imgText 块、块类型
// 切换、ZIP 互通、Diag lite 均已入。余：双栏宽屏形态、
// 斜杠菜单。
// 工具链口径：@State 的 $ 投影不可用，状态一律走
// ObservableObject + 显式 Binding（见 spike/SPIKE.md）。
import SwiftUI
import UIKit
import ImageIO
import UniformTypeIdentifiers
import WebKit
import WebKit
import AVKit
import PhotosUI
import CoreLocation

enum Clock {
    static let t0 = ProcessInfo.processInfo.systemUptime
    static func ms() -> Int {
        Int((ProcessInfo.processInfo.systemUptime - t0) * 1000)
    }
    // 共享 formatter（0.9.48，治 S1 单价）：ISO8601
    // DateFormatter 的构造是已知贵操作，此前 isoNow/
    // parseISO 每次调用新建一个——列表归组每趟对全
    // 库逐篇付一遍构造价。两形态（带/不带小数秒）各
    // 预建一个共享实例；formatter 本身非线程安全，
    // 全部访问经锁串行（解析是短临界区）。解析结果
    // 按篇缓存未取：MemoItem 为值类型、getter 不可
    // memoize，构造期缓存需显式 init 手术改造全部加
    // 载路径——共享 formatter 已除去构造价这一主项，
    // 余下纯解析为 µs 级，二阶收益不值当（报告方向
    // 2 的取舍）。
    private static let isoLock = NSLock()
    private static let isoFull: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime,
                           .withFractionalSeconds]
        return f
    }()
    private static let isoPlain: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()
    static func isoNow() -> String {
        isoLock.lock()
        defer { isoLock.unlock() }
        return isoFull.string(from: Date())
    }
    /// 任意时刻的同形 ISO 串（种子相对时间戳生成用，
    /// 与 isoNow 共用共享 formatter 与锁）。
    static func iso(_ date: Date) -> String {
        isoLock.lock()
        defer { isoLock.unlock() }
        return isoFull.string(from: date)
    }
    static func parseISO(_ s: String) -> Date? {
        isoLock.lock()
        defer { isoLock.unlock() }
        return isoFull.date(from: s)
            ?? isoPlain.date(from: s)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let url: URL
    /// 分享结局回调（completed / error）：附件打开
    /// 路径传之记 ATT 结局行（Web open_js_file 同
    /// 口径，批 K F4）；备份导出面传之锚 toast 于
    /// 分享完成（BK-3）；其余调用点不传、行为不变。
    var onComplete: ((Bool, Error?) -> Void)? = nil
    func makeUIViewController(
        context: Context) -> UIActivityViewController {
        let vc = UIActivityViewController(
            activityItems: [url],
            applicationActivities: nil)
        if let onComplete {
            vc.completionWithItemsHandler = {
                _, completed, _, error in
                onComplete(completed, error)
            }
        }
        return vc
    }
    func updateUIViewController(
        _ vc: UIActivityViewController, context: Context) {}
}

/// 块拖拽按压引擎（DragPressEngine / DragPressAnchor）
/// 已独立至 MomentDrag.swift（0.9.47 第二轮根治：滚动
/// 视图级单识别器全程所有，旧 DragPickupInstaller 整段
/// 删除、无兼容残留）。

@main
struct MomentApp: App {
    // BGTask 注册（权限批矩阵 #21/#23）：须在启动
    // 完成前注册，App.init 是本应用最早的注册点；
    // 调度提交同在此（进后台时由桥生命周期观察
    // 再续提）。
    init() {
        MomentLiveOps.registerBackgroundTasks()
        MomentLiveOps.scheduleBackgroundTasks()
    }

    // 语言 store 先于 Library 声明：其 init 的存量
    // 判据须赶在 Library.load 开库建 moment.db 之前
    // （判据本体见 LangStore.hasExistingState）。
    @StateObject private var langStore = LangStore.shared
    @StateObject private var library = Library()
    /// 应用委托（fix_splash_flash_sequence）：仅
    /// 方向掩码一件职责——开屏方向锁 SB-8 的决定
    /// 面（LaunchOrientationGate），挂载在此。
    @UIApplicationDelegateAdaptor(MomentAppDelegate.self)
    private var appDelegate
    /// 开屏时序状态（fix_splash_flash_sequence）：
    /// 根持有、启动层与铬面探针同消费（状态机本
    /// 体在 MomentSplashHost）。
    @StateObject private var splashState = SplashState()
    @Environment(\.scenePhase) private var scenePhase

    /// 状态栏底层面对齐（impl_statusbar_native_
    /// adaptation）：按当前根状态把引擎底层置为
    /// rescue（安全模式）/ splash（开屏在位）/
    /// root（首页与设置族），与根 ZStack 的分流
    /// 与开屏挂载条件同口径。
    private func refreshStatusBarBase() {
        let surface: StatusBarSurface = library.bootIsSafe
            ? .rescue
            : (SplashOverlayView.resourcesReady
                && !splashState.exited ? .splash : .root)
        StatusBarEngine.shared.setBase(surface)
    }

    var body: some Scene {
        WindowGroup {
            // 状态栏根容器（impl_statusbar_native_
            // adaptation）：全应用唯一状态栏回答
            // 者，内嵌原根视图整体（分流/开屏层/
            // 铬面探针逐项原样）；初始底层与
            // refreshStatusBarBase 同口径。
            StatusBarRootContainer(
                initialSurface: library.bootIsSafe
                    ? .rescue
                    : (SplashOverlayView.resourcesReady
                        ? .splash : .root)) {
            ZStack {
                // S2 分流：安全模式先渲染 RescueView、
                // 不构建 ListView（判定已在 Library
                // .init 完成）；开屏宿主只在正常模式
                // 挂载（安全模式 didLoad 不置真、挂了
                // 会永久盖住救援页）。
                if library.bootIsSafe {
                    RescueView(library: library)
                } else {
                    ListView(library: library)
                }
                // 错误徽章挂根（G8）：全应用可见。
                ErrBadgeOverlay()
                // 开屏层（fix_splash_flash_sequence）：
                // 单承载——开屏是根层级内的一层、随
                // 根首帧同帧在位（无呈现接缝）；挂载
                // 条件与旧呈现器同口径（正常模式 &&
                // 资源就绪），安全模式不挂（挂了会盖
                // 住救援页）。
                if !library.bootIsSafe
                    && SplashOverlayView.resourcesReady {
                    SplashLaunchLayer(library: library,
                                      state: splashState)
                }
                // 看门狗浮条（S8）：挂在开屏之上——挂
                // 死时开屏正驻留，浮条必须压得住它。
                // 底 16 为前提式自答（fix_safearea_
                // census）：根 ZStack 底即 safe 底、
                // 实际底距 = safe + 16（与首页撤销
                // 条 C-A1 同前提，SA78-5 锁此前提
                // 形态——本 ZStack 不得整体忽略安
                // 全区，否则浮条沉入小横条区）。
                if library.watchdogFired
                    && !library.bootIsSafe {
                    WatchdogBar(library: library)
                        .frame(maxWidth: .infinity,
                               maxHeight: .infinity,
                               alignment: .bottom)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 16)
                        .transition(.opacity)
                }
            }
            // 启动铬面探针（fix_splash_flash_
            // sequence）：根挂载、零尺寸不参与命中
            // ——窗口底色（开屏同源色 → 退出后根页
            // 底色）与方向门送达的单点（Moment
            // SplashHost 的 LaunchChromeProbe）。
            .background {
                LaunchChromeProbe(library: library,
                                  state: splashState)
            }
            .environmentObject(langStore)
            .onChange(of: library.didLoad) { ready in
                // 应用晚到就绪：浮条自撤（S8）。
                if ready { library.dismissWatchdog() }
            }
            // 状态栏底层报告点（impl_statusbar_
            // native_adaptation）：开屏退出完成 /
            // 安全模式分流变化时把引擎底层对齐当
            // 前根面；承载面（editor/image）在其
            // 上成栈、不经此点。
            .onAppear { refreshStatusBarBase() }
            .onChange(of: splashState.exited) { _ in
                refreshStatusBarBase()
            }
            .onChange(of: library.bootIsSafe) { _ in
                refreshStatusBarBase()
            }
            }
            // 满幅钉子（fix_statusbar_root_
            // fullbleed）：根容器必须忽略安全区
            // 满幅承载——不挂此修饰时框架把
            // representable 收进安全区矩形，内嵌
            // 内容树（开屏满幅层/首页）整体被钳
            // 在安全区内、上下带区露底（0.9.67
            // 装机实报白带定因）。
            .ignoresSafeArea()
            // 前台猝死冲刷补全（audit_perf_data_
            // 20261130 R-1）：切后台冲刷覆盖不到的
            // 两条死亡路径——前台被终止（willTermi-
            // nate）与内存警告后回收（jetsam 前通
            // 常先发内存警告、scenePhase 不变）。两
            // 路都经在席注册表 saveNow 同一保存单
            // 点冲刷防抖窗（<0.6s）的未落盘编辑，
            // 不另起保存路；标题草稿口径与后台冲
            // 刷一致（不连带 commit，待裁项 8）。
            // 承载面改判（0.9.81 组版构建门）：本
            // 两块落线时误接 Scene 级链尾（onChange
            // (of: scenePhase) 之后）——onReceive 是
            // View 专属修饰、Scene 无此成员，tree
            // 冒烟构建段实红；移回根 View 链尾（本
            // 点），行为等价（根视图与场景同生命周期
            // 在席、订阅自挂载起生效）。
            .onReceive(NotificationCenter.default
                .publisher(for: UIApplication
                    .willTerminateNotification)) { _ in
                if let mid = EditorSeatRegistry.shared
                    .currentMemoId,
                   EditorSeatRegistry.shared.saveNow() {
                    DiagLog.shared.log(.info,
                        "EDIT flush src=terminate "
                        + "memo=\(mid)")
                }
            }
            .onReceive(NotificationCenter.default
                .publisher(for: UIApplication
                    .didReceiveMemoryWarningNotification)) { _ in
                if let mid = EditorSeatRegistry.shared
                    .currentMemoId,
                   EditorSeatRegistry.shared.saveNow() {
                    DiagLog.shared.log(.info,
                        "EDIT flush src=memwarn "
                        + "memo=\(mid)")
                }
            }
        }
            .onChange(of: scenePhase) { phase in
                // G2 哨兵收尾：退后台=正常收尾清哨兵，
                // 回前台续上——只有前台进程终止留痕。
                if phase == .background {
                    // E4/F-18 编辑冲刷：清哨兵前先经在
                    // 席注册表把在席编辑器的防抖保存立即
                    // 冲刷（saveNow 走现行保存单点，不另
                    // 起保存路）——后台被系统回收也不丢
                    // 最后 <0.6s 编辑（Web pagehide 保
                    // 险丝的等价物）。标题草稿不在模型
                    // 内、不被连带 commit，维持「手势返
                    // 回才 commit」的现口径（审计待裁项
                    // 8 的建议口径）。
                    if let mid = EditorSeatRegistry.shared
                        .currentMemoId,
                       EditorSeatRegistry.shared.saveNow() {
                        DiagLog.shared.log(.info,
                            "EDIT flush src=background "
                            + "memo=\(mid)")
                    }
                    Library.launchSuspend()
                    // 看门狗前台计时（fix_image_
                    // first_entry_flash）：挂起期
                    // 不计入挂死窗、回前台重布防，
                    // 与哨兵停/续同点。
                    library.watchdogSceneSuspended()
                } else if phase == .active {
                    Library.launchResume()
                    library.watchdogSceneResumed()
                }
            }
    }
}
import SwiftUI
import UIKit
import Foundation

struct NativeMomentSplash: View, Animatable {
    @Environment(\.colorScheme) private var colorScheme
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        Group {
            if colorScheme == .dark {
                NativeSplashCanvas(artwork: .dark, progress: progress)
            } else {
                NativeSplashCanvas(artwork: .light, progress: progress)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(colorScheme == .dark
            ? Color(red: 31.0 / 255, green: 31.0 / 255, blue: 33.0 / 255)
            : Color(red: 35.0 / 255, green: 121.0 / 255, blue: 220.0 / 255))
    }
}

private struct NativeSplashCanvas: View {
    private static let sourceWidth: CGFloat = 1179
    private static let sourceHeight: CGFloat = 2556
    private static let logoCenter = CGPoint(x: 589.5, y: 1113.5)
    private static let taglineCenter = CGPoint(x: 589, y: 1640)

    let artwork: NativeSplashArtwork
    let progress: CGFloat

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let scale = max(size.width / Self.sourceWidth, size.height / Self.sourceHeight)
            let isPad = UIDevice.current.userInterfaceIdiom == .pad
            let foregroundScale = isPad ? min(scale, min(0.72, size.width / 1200)) : scale
            let artboardWidth = Self.sourceWidth * scale
            let artboardHeight = Self.sourceHeight * scale
            let offsetX = (size.width - artboardWidth) / 2
            let offsetY = (size.height - artboardHeight) / 2
            let amount = NativeSplashMotion.value(for: progress)
            let logoCenter = CGPoint(
                x: isPad ? size.width / 2 : offsetX + Self.logoCenter.x * scale,
                y: isPad ? size.height * 0.35 : offsetY + Self.logoCenter.y * scale
            )
            let taglineCenter = CGPoint(
                x: isPad ? size.width / 2 : offsetX + Self.taglineCenter.x * scale,
                y: isPad ? size.height * 0.69 : offsetY + Self.taglineCenter.y * scale
            )

            Canvas { context, canvasSize in
                let canvasScale = max(canvasSize.width / Self.sourceWidth, canvasSize.height / Self.sourceHeight)
                let canvasWidth = Self.sourceWidth * canvasScale
                let canvasHeight = Self.sourceHeight * canvasScale
                var backgroundContext = context
                backgroundContext.translateBy(x: (canvasSize.width - canvasWidth) / 2, y: (canvasSize.height - canvasHeight) / 2)
                backgroundContext.scaleBy(x: canvasScale, y: canvasScale)
                backgroundContext.fill(
                    Path(CGRect(x: 0, y: 0, width: Self.sourceWidth, height: Self.sourceHeight)),
                    with: artwork.background.shading
                )

                let logoScale = foregroundScale * (1 + 0.035 * amount)
                var logoContext = context
                logoContext.translateBy(
                    x: logoCenter.x - Self.logoCenter.x * logoScale,
                    y: logoCenter.y - Self.logoCenter.y * logoScale
                )
                logoContext.scaleBy(x: logoScale, y: logoScale)
                logoContext.fill(artwork.logo.base, with: artwork.logo.gradient.shading)
                var logoInterior = logoContext
                logoInterior.clip(to: artwork.logo.base)
                for detail in artwork.logo.details {
                    logoInterior.fill(detail.path, with: .color(.white.opacity(detail.opacity)))
                }

                let taglineScale = foregroundScale
                let taglineOffsetY = -0.009 * Self.sourceHeight * foregroundScale * amount
                var taglineContext = context
                taglineContext.translateBy(
                    x: taglineCenter.x - Self.taglineCenter.x * taglineScale,
                    y: taglineCenter.y - Self.taglineCenter.y * taglineScale + taglineOffsetY
                )
                taglineContext.scaleBy(x: taglineScale, y: taglineScale)
                taglineContext.fill(artwork.tagline.path, with: .color(artwork.tagline.color))
            }
            .frame(width: size.width, height: size.height)
            .clipped()
        }
    }
}

private struct NativeSplashArtwork {
    // 绘制三件（NativeSplashGradient/Logo/
    // Tagline）与本类型均为文件私有：消费方只有
    // 同文件的 NativeSplashCanvas。（沿革：二轮
    // 曾为状态栏带区采样把背景渐变数值表跨文件
    // 公开、本类型随之去 private；采样去除后数
    // 值表整表退役、可见性复原，remove_
    // statusbar_sampling。）
    let background: NativeSplashGradient
    let logo: NativeSplashLogo
    let tagline: NativeSplashTagline

    static let light = load(theme: "light")
    static let dark = load(theme: "dark")

    private static func load(theme: String) -> NativeSplashArtwork {
        guard
            let url = Bundle.main.url(forResource: "MomentSplash-\(theme)-vector", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let resource = try? JSONDecoder().decode(NativeSplashVectorResource.self, from: data)
        else {
            // 降级呈现（AUD-E-01 根治）：旧口径解码
            // 失败即陷阱退出——开屏资源损坏 = 启动
            // 期必闪退、且发生在救援壳拦不住的呈现
            // 面。现降级为根色底 + 空图元（见
            // degraded），Diag 记行留证，永不 trap。
            DiagLog.shared.log(.error,
                "SPLASH artwork decode failed theme=\(theme)")
            return degraded(theme: theme)
        }

        let logoDetails = resource.logo.decoration.map { detail in
            NativeSplashLogoDetail(
                path: NativeSVGPath.parse(detail.d).applying(detail.transform.affineTransform),
                opacity: detail.opacity
            )
        }
        return NativeSplashArtwork(
            background: NativeSplashGradient(resource.background),
            logo: NativeSplashLogo(
                base: NativeSVGPath.parse(resource.logo.basePath),
                gradient: NativeSplashGradient(resource.logo.gradient),
                details: logoDetails
            ),
            tagline: NativeSplashTagline(
                path: NativeSVGPath.parse(resource.tagline.d).applying(resource.tagline.transform.affineTransform),
                color: Color(hex: resource.tagline.fill)
            )
        )
    }

    /// 解码失败降级件（AUD-E-01）：背景 = 主题根
    /// 色（T.bg 同值：浅 #F2F2F7 / 深 #000000）
    /// 双同色 stop 线性渐变；logo 与 tagline 为
    /// 空 Path（不绘制）——开屏只剩根色面，胜过
    /// 启动闪退。
    private static func degraded(theme: String)
        -> NativeSplashArtwork {
        let gradient = NativeSplashGradient(
            solid: theme == "dark"
                ? Color.black
                : Color(hex: "#F2F2F7"))
        return NativeSplashArtwork(
            background: gradient,
            logo: NativeSplashLogo(
                base: Path(), gradient: gradient,
                details: []),
            tagline: NativeSplashTagline(
                path: Path(), color: Color.clear))
    }
}

/// 开屏带中心色（状态栏数据自答输入，impl_
/// statusbar_native_adaptation）：开屏渐变的停
/// 点是与画布同源的数据——带中心点在渐变轴上
/// 的投影色由停点分量表现算，数据层可答，不走
/// 像素采样（用户方案：像素只保底数据层答不了
/// 的面）。变换与 NativeSplashCanvas 同式（max
/// 填充 + 居中，源画布 1179×2556 与画布同值）。
/// 带高未落定（横屏带高 0 等）/ 尺寸无效 / 降
/// 级件无停点表时回 nil，引擎回落垫层平色。
enum SplashBandData {
    static func centerColor(dark: Bool,
                            viewSize: CGSize,
                            bandH: CGFloat) -> UIColor? {
        guard bandH > 0, viewSize.width > 0,
              viewSize.height > 0 else { return nil }
        let g = (dark ? NativeSplashArtwork.dark
            : NativeSplashArtwork.light).background
        let stops = g.stopComponents
        guard stops.count >= 2 else { return nil }
        let scale = max(viewSize.width / 1179,
                        viewSize.height / 2556)
        guard scale > 0 else { return nil }
        let originX = (viewSize.width - 1179 * scale) / 2
        let originY = (viewSize.height - 2556 * scale) / 2
        // 带中心（视图坐标）→ 画布坐标。
        let p = CGPoint(
            x: (viewSize.width / 2 - originX) / scale,
            y: (bandH / 2 - originY) / scale)
        let axis = CGPoint(x: g.end.x - g.start.x,
                           y: g.end.y - g.start.y)
        let len2 = axis.x * axis.x + axis.y * axis.y
        guard len2 > 0 else { return nil }
        var t = Double(((p.x - g.start.x) * axis.x
            + (p.y - g.start.y) * axis.y) / len2)
        t = min(max(t, 0), 1)
        let sorted = stops.sorted { $0.offset < $1.offset }
        var lo = sorted[0]
        var hi = sorted[sorted.count - 1]
        if t <= lo.offset {
            hi = lo
        } else if t < hi.offset {
            for i in 1..<sorted.count
            where t <= sorted[i].offset {
                lo = sorted[i - 1]
                hi = sorted[i]
                break
            }
        } else {
            lo = hi
        }
        let span = hi.offset - lo.offset
        let f = span > 0
            ? CGFloat((t - lo.offset) / span) : 0
        return UIColor(
            red: lo.r + (hi.r - lo.r) * f,
            green: lo.g + (hi.g - lo.g) * f,
            blue: lo.b + (hi.b - lo.b) * f,
            alpha: lo.a + (hi.a - lo.a) * f)
    }
}

private struct NativeSplashVectorResource: Decodable {
    struct ViewBox: Decodable {
        let x: Double
        let y: Double
        let width: Double
        let height: Double
    }

    let source: String
    let viewBox: ViewBox
    let background: NativeSplashGradientResource
    let logo: NativeSplashLogoResource
    let tagline: NativeSplashPathResource
}

private struct NativeSplashGradientResource: Decodable {
    struct Stop: Decodable {
        let offset: Double
        let color: String
        let opacity: Double
    }

    let start: [Double]
    let end: [Double]
    let stops: [Stop]
}

private struct NativeSplashLogoResource: Decodable {
    struct Detail: Decodable {
        let d: String
        let fill: String
        let opacity: Double
        let transform: [Double]
    }

    let bounds: [String: Double]
    let gradient: NativeSplashGradientResource
    let basePath: String
    let decoration: [Detail]
}

private struct NativeSplashPathResource: Decodable {
    let d: String
    let fill: String
    let opacity: Double
    let transform: [Double]
}

private struct NativeSplashGradient {
    let start: CGPoint
    let end: CGPoint
    let stops: [Gradient.Stop]
    /// 停点分量表（与 stops 同源同解析）：供状态
    /// 栏开屏带数据自答按投影插值取色（Splash
    /// BandData），绘制面仍走 stops 本体，两面
    /// 不漂移。降级单色件无资源停点 → 空表，
    /// SplashBandData 据此回 nil 走平色回落。
    let stopComponents: [(offset: Double, r: CGFloat,
                          g: CGFloat, b: CGFloat,
                          a: CGFloat)]

    init(_ resource: NativeSplashGradientResource) {
        // 下标守卫（AUD-E-01）：start/end 不足两元
        // 素时回退对角 (0,0)/(1,1)，不裸下标
        // trap；stops 为空回退透明双 stop，防空
        // Gradient 绘制异常。
        start = resource.start.count >= 2
            ? CGPoint(x: resource.start[0],
                      y: resource.start[1])
            : CGPoint(x: 0, y: 0)
        end = resource.end.count >= 2
            ? CGPoint(x: resource.end[0],
                      y: resource.end[1])
            : CGPoint(x: 1, y: 1)
        stops = resource.stops.isEmpty
            ? [Gradient.Stop(color: .clear, location: 0),
               Gradient.Stop(color: .clear, location: 1)]
            : resource.stops.map { stop in
                Gradient.Stop(
                    color: Color(hex: stop.color)
                        .opacity(stop.opacity),
                    location: CGFloat(stop.offset))
            }
        stopComponents = resource.stops.isEmpty
            ? []
            : resource.stops.map { stop in
                let rgb = T.rgbOf(stop.color) ?? (0, 0, 0)
                return (offset: stop.offset, r: rgb.0,
                        g: rgb.1, b: rgb.2,
                        a: CGFloat(stop.opacity))
            }
    }

    /// 单色渐变（开屏降级件专用，AUD-E-01）。
    init(solid color: Color) {
        start = CGPoint(x: 0, y: 0)
        end = CGPoint(x: 1, y: 1)
        stops = [Gradient.Stop(color: color, location: 0),
                 Gradient.Stop(color: color, location: 1)]
        stopComponents = []
    }

    var shading: GraphicsContext.Shading {
        .linearGradient(Gradient(stops: stops), startPoint: start, endPoint: end)
    }
}

private struct NativeSplashLogoDetail {
    let path: Path
    let opacity: Double
}

private struct NativeSplashLogo {
    let base: Path
    let gradient: NativeSplashGradient
    let details: [NativeSplashLogoDetail]
}

private struct NativeSplashTagline {
    let path: Path
    let color: Color
}

private enum NativeSVGPath {
    private static let tokenRegex = try! NSRegularExpression(
        pattern: "[-+]?(?:\\d*\\.\\d+|\\d+\\.?\\d*)(?:[eE][-+]?\\d+)?|[A-Za-z]"
    )

    static func parse(_ data: String) -> Path {
        let nsData = data as NSString
        let matches = tokenRegex.matches(in: data, range: NSRange(location: 0, length: nsData.length))
        let tokens = matches.map { nsData.substring(with: $0.range) }
        var path = Path()
        var index = 0
        var command: Character?
        var current = CGPoint.zero
        var subpathStart = CGPoint.zero
        var previousCubicControl: CGPoint?
        var previousQuadraticControl: CGPoint?
        var previousCommand: Character?

        func isCommand(_ token: String) -> Bool {
            token.count == 1 && token.first?.isLetter == true && token.first?.isNumber == false
        }
        func hasNumbers(_ count: Int) -> Bool {
            guard index + count <= tokens.count else { return false }
            return (0..<count).allSatisfy { !isCommand(tokens[index + $0]) }
        }
        func number() -> CGFloat {
            defer { index += 1 }
            return CGFloat(Double(tokens[index]) ?? 0)
        }
        func point(relative: Bool) -> CGPoint {
            let x = number()
            let y = number()
            return relative ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
        }
        func reflected(_ control: CGPoint?) -> CGPoint {
            guard let control else { return current }
            return CGPoint(x: 2 * current.x - control.x, y: 2 * current.y - control.y)
        }

        while index < tokens.count {
            if isCommand(tokens[index]) {
                command = tokens[index].first
                index += 1
                if command == "Z" || command == "z" {
                    path.closeSubpath()
                    current = subpathStart
                    previousCubicControl = nil
                    previousQuadraticControl = nil
                    previousCommand = command
                    command = nil
                    continue
                }
            }
            guard let active = command else { continue }
            let relative = active.isLowercase
            switch active.uppercased() {
            case "M":
                guard hasNumbers(2) else { command = nil; continue }
                let destination = point(relative: relative)
                path.move(to: destination)
                current = destination
                subpathStart = destination
                previousCubicControl = nil
                previousQuadraticControl = nil
                previousCommand = active
                command = relative ? "l" : "L"
            case "L":
                guard hasNumbers(2) else { command = nil; continue }
                let destination = point(relative: relative)
                path.addLine(to: destination)
                current = destination
                previousCubicControl = nil
                previousQuadraticControl = nil
                previousCommand = active
            case "H":
                guard hasNumbers(1) else { command = nil; continue }
                let x = number()
                current = CGPoint(x: relative ? current.x + x : x, y: current.y)
                path.addLine(to: current)
                previousCubicControl = nil
                previousQuadraticControl = nil
                previousCommand = active
            case "V":
                guard hasNumbers(1) else { command = nil; continue }
                let y = number()
                current = CGPoint(x: current.x, y: relative ? current.y + y : y)
                path.addLine(to: current)
                previousCubicControl = nil
                previousQuadraticControl = nil
                previousCommand = active
            case "C":
                guard hasNumbers(6) else { command = nil; continue }
                let c1 = point(relative: relative)
                let c2 = point(relative: relative)
                let destination = point(relative: relative)
                path.addCurve(to: destination, control1: c1, control2: c2)
                current = destination
                previousCubicControl = c2
                previousQuadraticControl = nil
                previousCommand = active
            case "S":
                guard hasNumbers(4) else { command = nil; continue }
                let prior = previousCommand?.uppercased()
                let c1 = (prior == "C" || prior == "S") ? reflected(previousCubicControl) : current
                let c2 = point(relative: relative)
                let destination = point(relative: relative)
                path.addCurve(to: destination, control1: c1, control2: c2)
                current = destination
                previousCubicControl = c2
                previousQuadraticControl = nil
                previousCommand = active
            case "Q":
                guard hasNumbers(4) else { command = nil; continue }
                let control = point(relative: relative)
                let destination = point(relative: relative)
                path.addQuadCurve(to: destination, control: control)
                current = destination
                previousQuadraticControl = control
                previousCubicControl = nil
                previousCommand = active
            case "T":
                guard hasNumbers(2) else { command = nil; continue }
                let prior = previousCommand?.uppercased()
                let control = (prior == "Q" || prior == "T") ? reflected(previousQuadraticControl) : current
                let destination = point(relative: relative)
                path.addQuadCurve(to: destination, control: control)
                current = destination
                previousQuadraticControl = control
                previousCubicControl = nil
                previousCommand = active
            default:
                command = nil
            }
        }
        return path
    }
}

private enum NativeSplashMotion {
    static func value(for progress: CGFloat) -> CGFloat {
        let clamped = min(max(progress, 0), 1)
        let peak: CGFloat = 0.46
        if clamped <= peak {
            return cubicBezierEase(clamped / peak)
        }
        return 1 - cubicBezierEase((clamped - peak) / (1 - peak))
    }

    private static func cubicBezierEase(_ input: CGFloat) -> CGFloat {
        let x = min(max(input, 0), 1)
        var lower: CGFloat = 0
        var upper: CGFloat = 1
        var t = x

        for _ in 0..<16 {
            let inverse = 1 - t
            let sampleX = 3 * inverse * inverse * t * 0.4
                + 3 * inverse * t * t * 0.2
                + t * t * t
            if abs(sampleX - x) < 0.00001 { break }
            if sampleX < x {
                lower = t
            } else {
                upper = t
            }
            t = (lower + upper) / 2
        }

        let inverse = 1 - t
        return 3 * inverse * t * t + t * t * t
    }
}

private extension Array where Element == Double {
    var affineTransform: CGAffineTransform {
        guard count == 6 else { return .identity }
        return CGAffineTransform(a: self[0], b: self[1], c: self[2], d: self[3], tx: self[4], ty: self[5])
    }
}

struct NativeFailureSplashIcon: View {
    let colorScheme: ColorScheme
    // 语言观察（fix_i18n_live_refresh，[197]）：
    // 图标无障碍文案在 body 内经 Lang.t 现读。
    @EnvironmentObject private var langStore: LangStore

    private static let sourceSize: CGFloat = 1024

    var body: some View {
        Canvas { context, size in
            let scale = min(size.width, size.height) / Self.sourceSize
            var canvas = context
            canvas.translateBy(
                x: (size.width - Self.sourceSize * scale) / 2,
                y: (size.height - Self.sourceSize * scale) / 2
            )
            canvas.scaleBy(x: scale, y: scale)

            let isDark = colorScheme == .dark
            let bounds = CGRect(x: 0, y: 0, width: Self.sourceSize, height: Self.sourceSize)
            if isDark {
                canvas.fill(
                    Path(bounds),
                    with: .linearGradient(
                        Gradient(stops: [
                            .init(color: Color(hex: "#2A2A2C"), location: 0),
                            .init(color: Color(hex: "#222225"), location: 0.56),
                            .init(color: Color(hex: "#131316"), location: 1)
                        ]),
                        startPoint: CGPoint(x: 130, y: 0),
                        endPoint: CGPoint(x: 920, y: 1024)
                    )
                )
                canvas.fill(
                    Path(bounds),
                    with: .radialGradient(
                        Gradient(stops: [
                            .init(color: Color.white.opacity(0.075), location: 0),
                            .init(color: Color.white.opacity(0.025), location: 0.48),
                            .init(color: Color.clear, location: 1)
                        ]),
                        center: CGPoint(x: 486, y: 770),
                        startRadius: 0,
                        endRadius: 380
                    )
                )
            } else {
                canvas.fill(
                    Path(bounds),
                    with: .linearGradient(
                        Gradient(stops: [
                            .init(color: Color(hex: "#39B7FC"), location: 0),
                            .init(color: Color(hex: "#248EF2"), location: 0.52),
                            .init(color: Color(hex: "#0870E8"), location: 1)
                        ]),
                        startPoint: CGPoint(x: 0, y: 140),
                        endPoint: CGPoint(x: 1024, y: 884)
                    )
                )
                canvas.fill(
                    Path(bounds),
                    with: .linearGradient(
                        Gradient(stops: [
                            .init(color: Color.clear, location: 0),
                            .init(color: Color.black.opacity(0.055), location: 0.58),
                            .init(color: Color.black.opacity(0.16), location: 1)
                        ]),
                        startPoint: CGPoint(x: 500, y: 0),
                        endPoint: CGPoint(x: 500, y: 1024)
                    )
                )
                canvas.fill(
                    Path(bounds),
                    with: .radialGradient(
                        Gradient(stops: [
                            .init(color: Color.white.opacity(0.18), location: 0),
                            .init(color: Color.white.opacity(0.07), location: 0.38),
                            .init(color: Color.clear, location: 1)
                        ]),
                        center: CGPoint(x: 494, y: 778),
                        startRadius: 0,
                        endRadius: 360
                    )
                )
            }

            let fullTrail = Self.makeTrail()
            canvas.stroke(
                fullTrail,
                with: .color(Color.white.opacity(isDark ? 0.06 : 0.07)),
                style: StrokeStyle(lineWidth: 42, lineCap: .round, lineJoin: .round)
            )

            let upperTail = Self.makeUpperTail()
            canvas.stroke(
                upperTail,
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: Color.white.opacity(0.005), location: 0),
                        .init(color: Color.white.opacity(isDark ? 0.07 : 0.055), location: 0.52),
                        .init(color: Color.white.opacity(isDark ? 0.42 : 0.36), location: 1)
                    ]),
                    startPoint: CGPoint(x: 110, y: 570),
                    endPoint: CGPoint(x: 520, y: 428)
                ),
                style: StrokeStyle(lineWidth: 8, lineCap: .round, lineJoin: .round)
            )

            let mainSweep = Self.makeMainSweep()
            canvas.stroke(
                mainSweep,
                with: .color(Color.white.opacity(isDark ? 0.18 : 0.15)),
                style: StrokeStyle(lineWidth: 27, lineCap: .round, lineJoin: .round)
            )
            canvas.stroke(
                mainSweep,
                with: .color(Color.white.opacity(isDark ? 0.95 : 0.89)),
                style: StrokeStyle(lineWidth: 15, lineCap: .round, lineJoin: .round)
            )

            let lowerBend = Self.makeLowerBend()
            canvas.stroke(
                lowerBend,
                with: .color(Color.white.opacity(isDark ? 0.20 : 0.16)),
                style: StrokeStyle(lineWidth: 38, lineCap: .round, lineJoin: .round)
            )
            canvas.stroke(
                lowerBend,
                with: .color(Color.white.opacity(isDark ? 0.98 : 0.94)),
                style: StrokeStyle(lineWidth: 27, lineCap: .round, lineJoin: .round)
            )

            let lowerTail = Self.makeLowerTail()
            canvas.stroke(
                lowerTail,
                with: .color(Color.white.opacity(isDark ? 0.08 : 0.06)),
                style: StrokeStyle(lineWidth: 29, lineCap: .round, lineJoin: .round)
            )
            canvas.stroke(
                lowerTail,
                with: .linearGradient(
                    Gradient(stops: [
                        .init(color: Color.white.opacity(isDark ? 0.92 : 0.86), location: 0),
                        .init(color: Color.white.opacity(isDark ? 0.82 : 0.77), location: 0.48),
                        .init(color: Color.white.opacity(0.32), location: 1)
                    ]),
                    startPoint: CGPoint(x: 554, y: 864),
                    endPoint: CGPoint(x: 928, y: 780)
                ),
                style: StrokeStyle(lineWidth: 13, lineCap: .round, lineJoin: .round)
            )
        }
        .frame(width: 90, height: 90)
        .clipShape(RoundedRectangle(cornerRadius: Radius.panelS, style: .continuous))
        .accessibilityLabel(Lang.t("app.splash_icon_aria"))
    }

    private static func makeTrail() -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 110, y: 570))
        path.addCurve(to: CGPoint(x: 520, y: 428), control1: CGPoint(x: 252, y: 468), control2: CGPoint(x: 402, y: 414))
        path.addCurve(to: CGPoint(x: 680, y: 452), control1: CGPoint(x: 610, y: 420), control2: CGPoint(x: 665, y: 414))
        path.addCurve(to: CGPoint(x: 600, y: 562), control1: CGPoint(x: 698, y: 485), control2: CGPoint(x: 657, y: 521))
        path.addCurve(to: CGPoint(x: 436, y: 700), control1: CGPoint(x: 548, y: 603), control2: CGPoint(x: 482, y: 651))
        path.addCurve(to: CGPoint(x: 410, y: 796), control1: CGPoint(x: 400, y: 741), control2: CGPoint(x: 392, y: 774))
        path.addCurve(to: CGPoint(x: 560, y: 865), control1: CGPoint(x: 421, y: 844), control2: CGPoint(x: 485, y: 865))
        path.addCurve(to: CGPoint(x: 928, y: 780), control1: CGPoint(x: 692, y: 872), control2: CGPoint(x: 834, y: 824))
        return path
    }

    private static func makeUpperTail() -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 110, y: 570))
        path.addCurve(to: CGPoint(x: 520, y: 428), control1: CGPoint(x: 252, y: 468), control2: CGPoint(x: 402, y: 414))
        return path
    }

    private static func makeMainSweep() -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 520, y: 428))
        path.addCurve(to: CGPoint(x: 680, y: 452), control1: CGPoint(x: 610, y: 420), control2: CGPoint(x: 665, y: 414))
        path.addCurve(to: CGPoint(x: 600, y: 562), control1: CGPoint(x: 698, y: 485), control2: CGPoint(x: 657, y: 521))
        path.addCurve(to: CGPoint(x: 436, y: 700), control1: CGPoint(x: 548, y: 603), control2: CGPoint(x: 482, y: 651))
        path.addCurve(to: CGPoint(x: 410, y: 796), control1: CGPoint(x: 400, y: 741), control2: CGPoint(x: 392, y: 774))
        return path
    }

    private static func makeLowerBend() -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 410, y: 796))
        path.addCurve(to: CGPoint(x: 560, y: 865), control1: CGPoint(x: 421, y: 844), control2: CGPoint(x: 485, y: 865))
        return path
    }

    private static func makeLowerTail() -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 554, y: 864))
        path.addCurve(to: CGPoint(x: 928, y: 780), control1: CGPoint(x: 692, y: 872), control2: CGPoint(x: 834, y: 824))
        return path
    }
}

// Moment 原生入口：SwiftUI + moment-ffi（Rust Core）。
// 本文件只留根分流与共享小件：Clock（ISO8601 共享
// formatter）、ShareSheet、@main MomentApp（安全模式
// RescueView / 正常 ListView 分流、开屏层、FailToast、
// 看门狗浮条、scenePhase 生命周期收口）。列表/编辑器/
// 斜杠/双栏等功能面均已拆至 MomentHome*/MomentEditor*
// 等独立文件（上帝文件拆分 B1–B17 后形态）。
// 工具链口径：@State 的 $ 投影不可用，状态一律走
// ObservableObject + 显式 Binding（见 docs/WORKFLOW.md 4.3 工具链禁区）。
import SwiftUI
import UIKit
import Foundation
import ImageIO
import UniformTypeIdentifiers
import WebKit
import AVKit
import PhotosUI
import LinkPresentation
import CoreLocation
import CoreSpotlight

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

/// 分享项自备预览（任务25，2026-12-09 用户真机
/// 实报）：裸 URL 分享时面板缩略图由系统
/// QuickLook 渲染 HTML——导出文档的 cqw 容器单
/// 位/卡面几何在 QL 缩略图面不成立，卡块空白、
/// 宽高比错（文件本身打开正常）。HTML 导出改经
/// 本件供 LPLinkMetadata：标题 + App 以同一份
/// 导出文档离屏渲染的首屏图（ExportSharePreview
/// Renderer），预览与实际样式 1:1；无预览图时
/// 仍裸 URL（其余格式系统缩略图正常，不动）。
final class SharePreviewItemSource: NSObject,
    UIActivityItemSource {
    let url: URL
    let title: String
    let image: UIImage
    init(url: URL, title: String, image: UIImage) {
        self.url = url
        self.title = title
        self.image = image
    }
    func activityViewControllerPlaceholderItem(
        _ vc: UIActivityViewController) -> Any { url }
    func activityViewController(
        _ vc: UIActivityViewController,
        itemForActivityType type: UIActivity.ActivityType?
    ) -> Any? { url }
    func activityViewControllerLinkMetadata(
        _ vc: UIActivityViewController
    ) -> LPLinkMetadata? {
        let meta = LPLinkMetadata()
        meta.title = title
        meta.originalURL = url
        meta.url = url
        meta.imageProvider = NSItemProvider(object: image)
        return meta
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let url: URL
    /// HTML 导出自备预览（标题+首屏渲染图）；nil
    /// 时裸 URL 系统缩略图（其余格式口径不变）。
    var previewTitle: String? = nil
    var previewImage: UIImage? = nil
    /// 分享结局回调（completed / error）：附件打开
    /// 路径传之记 ATT 结局行（Web open_js_file 同
    /// 口径，批 K F4）；备份导出面传之锚 toast 于
    /// 分享完成（BK-3）；其余调用点不传、行为不变。
    var onComplete: ((Bool, Error?) -> Void)? = nil
    /// 活动 VC 工厂单点：SwiftUI 面与 UIKit 呈现
    /// 链（多选分享 MultiSharePresenter）同出此
    /// 点，预览项构造不双写。
    static func makeActivityVC(
        url: URL, previewTitle: String?,
        previewImage: UIImage?)
        -> UIActivityViewController {
        let item: Any = previewImage.map {
            SharePreviewItemSource(
                url: url,
                title: previewTitle
                    ?? url.deletingPathExtension()
                        .lastPathComponent,
                image: $0)
        } ?? url
        return UIActivityViewController(
            activityItems: [item],
            applicationActivities: nil)
    }
    func makeUIViewController(
        context: Context) -> UIActivityViewController {
        let vc = Self.makeActivityVC(
            url: url, previewTitle: previewTitle,
            previewImage: previewImage)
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
        // 312 entitlements 声明清单决策行
        // （装机定责：与包内嵌集逐项对账，
        // HealthKit/HomeKit/NFC/网络扩展
        // 无面不声明）。
        DiagLog.shared.log(.info,
            "ENTITLEMENTS declared312 "
            + "groups5 icloud push timeSensitive "
            + "communication weatherkit siri "
            + "signInApple assocDomains keychain "
            + "systemExtension increasedMemory "
            + "src=entitlements")
        MomentLiveOps.registerBackgroundTasks()
        MomentLiveOps.scheduleBackgroundTasks()
        // 触发调度器启动（前台 tick + 回前台
        // 补跑，PHASE3 §4）。
        BridgePluginTriggerScheduler.shared
            .start()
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
    /// 锁定会话观察（锁定批一）：根遮屏挂载/
    /// 淡出与 VO 树隐藏认此单点。
    @StateObject private var lockSession =
        NoteLockSession.shared
    @Environment(\.scenePhase) private var scenePhase
    /// 背景色偏好（2026-12-27 界面视觉页）：
    /// 根面单点消费，跟随系统不覆盖。
    @ObservedObject private var backgroundMode =
        BackgroundModeStore.shared
    /// 主题令牌包（themeLayout v1）：根观察
    /// 生效派生，切换/回落即整树重绘认 T 单源；
    /// 缺省档逐值现行、零行为变更。
    @ObservedObject private var themeLayout =
        ThemeLayoutStore.shared

    /// 遮屏武装判据：库内或回收集含锁定篇才
    /// 遮（无锁定篇零行为变更）；会话解锁篇恒
    /// 在库内、被本判据覆盖。
    private var hasLockedNotes: Bool {
        library.memos.contains { $0.locked }
            || library.pendingDeletions.values
                .contains { $0.item.locked }
    }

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
                // Duo 竖栏沉浸（fix_duo_folded_
                // immersive）：根背景延展进侧边竖栏
                // 安全区，竖栏不再露系统黑底；非竖
                // 栏设备与既有页底同色零变化。键盘
                // 安全区显式同延（fix_ios_keyboard_
                // white_corners）：背景须延展到键盘
                // 玻璃圆角之后，不靠默认 regions
                // 口径，升起/收起动画期不露白。
                // 背景面认 UIKit representable 绘制
                // 面（fix_ios_launch_underlay_spin
                // 判别 3 实证）：远程键盘 backdrop
                // 只采样 UIKit 绘制面，SwiftUI 色层
                // 不在采样面内（角区回落白）；本面
                // 由 SwiftUI 管放置与序位（ZStack
                // 背层恒在内容之下），无外来子视图
                // 序位战争，结构上不可能盖内容。
                KbBackdropSurface()
                    .frame(maxWidth: .infinity,
                           maxHeight: .infinity)
                    .ignoresSafeArea(
                        [.container, .keyboard])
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
                // 失败 toast 挂根（原徽章层 G8 位置）：全应用可见。
                FailToastOverlay()
                // 首次锁定说明改锁定前确认（过渡
                // 批二）：根层 alert 在首次锁定动
                // 作验证前弹一次，用户确认才继续
                // 锁定、取消不锁定；锁定成功只出
                // toast，alert 与 toast 不叠。裁
                // 决/标记/续行在 NoteLockSession
                // 单点，绑定关即取消续行。
                Color.clear
                    .frame(width: 0, height: 0)
                    .alert(
                        Lang.t("lock.first_title"),
                        isPresented: Binding(
                            get: {
                                lockSession
                                    .firstConfirmPending
                            },
                            set: { shown in
                                if !shown {
                                    lockSession
                                        .resolveFirstConfirm(
                                            false)
                                }
                            })) {
                        Button(Lang.t(
                            "lock.menu_lock")) {
                            lockSession
                                .resolveFirstConfirm(
                                    true)
                        }
                        Button(Lang.t(
                            "action.cancel"),
                            role: .cancel) {
                            lockSession
                                .resolveFirstConfirm(
                                    false)
                        }
                    } message: {
                        Text(Lang.t(
                            "lock.first_body"))
                    }
                // 界面操控横幅（uiDrive 第四层）：
                // 驱动会话常驻 + 一键停止，根层
                // 全应用可见。
                BridgeUIDriveBanner()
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
            .overlay { DuoChromeProbe() }
            // 隐私遮屏（锁定批一）：不透明专用面
            // 挂根全屏、inactive 当拍零动画上屏
            // （状态机在 NoteLockSession），遮屏期
            // 根内容 VO 树整体隐藏；回前台 160ms
            // 淡出后卸载。含锁定篇才武装。
            .accessibilityHidden(
                lockSession.shieldMounted
                    && hasLockedNotes)
            .overlay {
                if lockSession.shieldMounted
                    && hasLockedNotes {
                    NoteLockPrivacyShieldView()
                        .opacity(
                            lockSession.shieldOpacity)
                        .ignoresSafeArea()
                }
            }
            .environmentObject(langStore)
            .preferredColorScheme(
                backgroundMode.colorScheme)
            .onChange(of: library.didLoad) { ready in
                // 应用晚到就绪：浮条自撤（S8）。
                if ready { library.dismissWatchdog() }
            }
            // Spotlight 点开回路（线 AY）：系统搜索
            // 点中笔记条目以 searchableitem 活动续
            // 接，标识经系统面桥 open 队列进既有漏
            // 斗（冷启时 pending 留存、ListView 出
            // 现消费）。活动类型声明在 Info.plist
            // NSUserActivityTypes（10-tail 单源）。
            .onContinueUserActivity(
                CSSearchableItemActionType
            ) { activity in
                guard let raw = activity.userInfo?[
                    CSSearchableItemActivityIdentifier]
                    as? String else { return }
                // 标识归一（线 CL）：经典条目认
                // memo.id 原形，实体物化面认复合形
                // NoteEntity/<id>，双路点开同归
                // memo.id 进 open 漏斗。
                let id = SpotlightIndexer
                    .memoID(from: raw)
                DiagLog.shared.log(.info,
                    "SYS27 spotlight open id=\(id) "
                    + "src=sys27")
                SystemNoteBridge.shared.enqueue(
                    .open(id: id))
            }
            // 活动回跳（线 CN）：捐赠活动被系统搜索
            // 点中时以自有活动类型续接，标识认
            // userInfo 备选 persistentIdentifier，
            // 同归 open 漏斗直达对应笔记。
            .onContinueUserActivity(
                SpotlightIndexer.viewNoteActivityType
            ) { activity in
                let raw = activity.userInfo?[
                    SpotlightIndexer.activityMemoIDKey]
                    as? String
                    ?? activity.persistentIdentifier
                guard let raw else { return }
                let id = SpotlightIndexer
                    .memoID(from: raw)
                DiagLog.shared.log(.info,
                    "SYS27 spotlight open-activity "
                    + "id=\(id) src=sys27")
                SystemNoteBridge.shared.enqueue(
                    .open(id: id))
            }
            // 实况深链（widgetURL）：锁屏卡/灵动岛
            // 点按以 moment://background-tasks 回
            // App，入系统面请求队列直达后台任务
            // 页（冷启 pending 留存、ListView 出现
            // 消费，与 Spotlight 同漏斗）。未知
            // scheme/host 记行不假装处理。
            .onOpenURL { url in
                guard url.scheme == "moment"
                else {
                    DiagLog.shared.log(.warn,
                        "SYS27 deeplink unknown "
                        + "url=\(url.absoluteString) "
                        + "src=deeplink")
                    return
                }
                switch url.host {
                case "background-tasks":
                    // 失败态深链 failed=1：置待消费
                    // 标记，后台任务页出现切失败
                    // 筛选直达失败详情记录。
                    if url.query?.contains(
                        "failed=1") == true {
                        MomentLiveOps
                            .pendingFailureDetail = true
                    }
                    SystemNoteBridge.shared.enqueue(
                        .backgroundTasks)
                case "new-note":
                    // 小组件点按深链（官方特性审计
                    // 补格）：同漏斗新建打开。
                    SystemNoteBridge.shared.enqueue(
                        .create(text: nil))
                case "note":
                    // 小组件内容型深链：最近/置顶/
                    // 待办直达篇（id 认路径末段），同
                    // Spotlight 打开漏斗。
                    let id = url.lastPathComponent
                    if !id.isEmpty, id != "/" {
                        SystemNoteBridge.shared
                            .enqueue(.open(id: id))
                    }
                case "home":
                    // 天气型/无篇小组件回首页：
                    // 拉前台即达，不入请求队列。
                    DiagLog.shared.log(.info,
                        "SYS27 deeplink home "
                        + "src=widget-content")
                default:
                    DiagLog.shared.log(.warn,
                        "SYS27 deeplink unknown "
                        + "url=\(url.absoluteString) "
                        + "src=deeplink")
                }
            }
            // 状态栏底层报告点（impl_statusbar_
            // native_adaptation）：开屏退出完成 /
            // 安全模式分流变化时把引擎底层对齐当
            // 前根面；承载面（editor/image）在其
            // 上成栈、不经此点。
            .onAppear {
                // 通知点按 delegate 启动即装（冷启
                // 点按路由不丢），备份提醒按账重排。
                MomentNotify.installDelegate()
                MomentNotify.refreshBackupReminder()
                refreshStatusBarBase()
                // 玻璃分支决策行（fix_ios_liquid_
                // glass）：启动一次记系统玻璃/合成
                // 栈与降低透明度守卫，真机可判读。
                GlassFace.logDecision()
            }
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
                // 笔记锁定：inactive 遮屏、background
                // 重锁全部会话解锁（单点收口）。
                NoteLockSession.shared
                    .noteScenePhase(phase)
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
                    // Spotlight 批量提交点（线 CP 裁
                    // 定⑤）：退后台即落盘批量点，防
                    // 抖待提交快照立即提交，后台被回
                    // 收也不丢索引更新。
                    // 小组件退后台收口：四型强制
                    // 重写+立即全重载，回桌面即末态。
                    WidgetContentChannel.publish(
                        library: library, force: true)
                    SpotlightIndexer.shared
                        .flushIndex(src: "background")
                    Library.launchSuspend()
                    // 看门狗前台计时（fix_image_
                    // first_entry_flash）：挂起期
                    // 不计入挂死窗、回前台重布防，
                    // 与哨兵停/续同点。
                    library.watchdogSceneSuspended()
                } else if phase == .active {
                    Library.launchResume()
                    library.watchdogSceneResumed()
                    // 小组件待办勾选指令认领
                    // （appex 入队、回前台落盘）。
                    WidgetContentChannel
                        .drainTodoCommands(
                            library: library)
                }
            }
    }
}


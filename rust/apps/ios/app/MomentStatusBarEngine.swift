import UIKit

// ── 状态栏明暗判定引擎（impl_statusbar_native_
// adaptation）──────────────────────────────────
// 用户 2026-11-28 方案第一/三条的决定面：主判定
// 交给数据——每个面登记自己的已知底色（令牌色 /
// 备忘底色 / 开屏渐变停点投影色），引擎按相对明
// 度单点判定；像素只做保底（图片页经覆盖门读一
// 个点，采样器在 MomentStatusBarPixel）。回答者
// 唯一：全应用只有根容器（MomentStatusBarRoot）
// 实现 preferredStatusBarStyle 并回问本引擎，容
// 器 childForStatusBarStyle 恒 nil——编辑/图片
// 承载不再各自 override，只登记面与输入、触发
// 重估（verify [53] SB-11 锁此唯一性）。
//
// 带下内容口径（fix_statusbar_band_content，
// 用户 2026-11-28 18:22）：带下可为滚动媒体内
// 容的面（root/editor），数据答的是页面「有效
// 背景」、不是带下实景——深色封面滚到带下时数
// 据色即不再是实际亮度。故这两面改带内容优先：
// 内容图层带区条带采样（bandStrip）实测驱动判
// 定，数据面退为未覆盖/失败/未就绪超时时的兜
// 底（同一套三态消费与 px 分账）；带下恒为已知
// 纯色的面（splash/rescue）与图片页口径不变。
// 与数据优先定案的边界对账见该报告 §一。
//
// 落定收敛（fix_statusbar_appearance_toggle，
// 用户 2026-11-28 三症状统一收口：外观切换须
// 滚动 / 日志面误答 / 回前台才被动纠正）：三
// 者同根——评估只在触发点当场采样，触发与内
// 容落定无绑定，旧帧/未就绪的答案一经锁存便
// 无再采机制，只能等下一次偶发事件。本引擎
// 现以落定收敛为统一形态：每次评估武装帧时
// 钟收敛链（逐帧复评至判定稳定），宿主托管
// 树的布局回调与回前台各有单点失效入口（根
// 容器文件），采样缓存以外观为键（采样器文
// 件）——答案收敛为「已落定内容 + 当前
// trait」的单点函数，详见该报告。
//
// 手感参数（用户给定、沿用网页层口径）单源于
// StatusBarParams：阈值 0.45、去抖 48ms、最短
// 驻留 120ms、淡变 160ms，全仓仅此一份（SB-13
// 锁）。翻转必记 Diag 一行（面/来源/判定明度；
// 非实测兜底另带 px 分账——未覆盖/未就绪超时/
// 失败原因码，fix_statusbar_sampling_integrity
// 起、带内容面沿用），供装机后桥回读核翻转。
//
// 沿革：旧背景色采样家族已于 71b6354 整套退
// 役、其符号集持续禁绝（SB-1 改判锁全仓零命
// 中、本文件不复述）；本引擎是其后的新架构，
// 不复活任何旧符号：度量换相对明度、无整屏
// 渲染采样。带区条带采样是内容图层自身的离
// 屏渲染（非整屏抓取、无自反馈论证见采样器
// 文件头），与旧家族的截图面采样不同科。

/// 手感参数单源（用户 2026-11-28 给定值）。
enum StatusBarParams {
    /// 相对明度阈值：> 阈值判深字（.darkContent）。
    static let luminanceThreshold: CGFloat = 0.45
    /// 去抖：候选判定须稳定存续此时长才进入落定。
    static let debounce: TimeInterval = 0.048
    /// 最短驻留：两次翻转之间的最短间隔。
    static let minDwell: TimeInterval = 0.120
    /// 淡变：翻转时状态栏外观更新的动画时长。
    static let fade: TimeInterval = 0.160
    /// 像素未就绪超时：图片面采样报未就绪时暂缓
    /// 判定的最长时长，超时以页背景兜底且读数
    /// 带因（fix_statusbar_sampling_integrity，
    /// 对照案 L3 口径 1 秒）。
    static let pixelReadyTimeout: TimeInterval = 1.0
    /// 落定收敛预算：收敛帧链自武装起的最长存
    /// 续——链内逐帧复评直至判定稳定（连续两
    /// 次同判），预算耗尽即以当轮评估收口（与
    /// pixelReadyTimeout 同族、小于之；fix_
    /// statusbar_appearance_toggle）。
    static let settleBudget: TimeInterval = 0.8
    /// 落定收敛节拍：链内两次评估的最小间隔
    /// （与去抖同值、对齐采样器 40ms 节流）。
    static let settleCadence: TimeInterval = 0.048
}

/// 可达顶层的面（普查表与报告 §普查同名）。
enum StatusBarSurface: String {
    case splash   // 开屏层（根 ZStack 内，渐变数据自答）
    case root     // 首页 + 设置族（带内容优先，数据兜底）
    case rescue   // 救援页（根令牌色数据自答）
    case editor   // 编辑页（带内容优先，备忘底色兜底）
    case image    // 图片页（像素保底、覆盖门后回落数据）
}

/// 一次求值的上下文：回答者（根容器）的当前
/// trait / 视图尺寸 / 状态栏带高（运行时安全区
/// 实值，禁写死单机数值）。
struct StatusBarEvalContext {
    let trait: UITraitCollection
    let viewSize: CGSize
    let bandH: CGFloat
    /// 带内容身份门输入（引擎在带内容支填）：
    /// 该面数据色明度 + 翻转阈值（参数单源仍在
    /// StatusBarParams，此处只传值）。采样器据
    /// 此判带下图层是否可能把判定推过阈值——不
    /// 可能则零采样回数据判定（knownData），可
    /// 能则即时条带采样。nil/0 = 无门输入，保
    /// 守采样（fix_ios_scroll_jank_press_
    /// state 续修：节流打折退役）。
    var dataLuminance: CGFloat? = nil
    var flipThreshold: CGFloat = 0
}

/// 面输入：给定上下文回（底色, 是否像素来源,
/// 像素分账）；nil = 本次无判定（保持现状、不
/// 翻转）。px 分账在非实测兜底时非空（未覆盖
/// / 未就绪超时 / 失败原因码），随判定进 Diag
/// 读数——兜底不再与实测、与纯数据面同貌（fix_
/// statusbar_sampling_integrity，SB-18 锁；
/// 带内容面沿用，fix_statusbar_band_content）。
typealias StatusBarInputProvider
    = (StatusBarEvalContext)
        -> (color: UIColor, pixel: Bool, px: String?)?

/// 像素保底源（图片页图面）：回带中心采样三态
/// 结果（采样层 StatusBarPixelOutcome），引擎
/// 按态消费——实测入判定、未覆盖/失败以页背景
/// 兜底带分账、未就绪暂缓判定。
typealias StatusBarPixelSource
    = (StatusBarEvalContext) -> StatusBarPixelOutcome

/// 数据判定优先开关（E 线，2026-12-30 裁
/// 定）：默认关 = 现行带内容优先逐字不变；
/// 开 = 数据色判定本体、登记媒体面覆盖带
/// 区才修正，全树遍历门与条带平均本支退
/// 役不调用。参数栈（40/48/120/160）两支
/// 同值不动。桥白名单置键、评估现读。
enum StatusBarDataFirstGate {
    static let key = "moment.statusBarDataFirst"
    static var on: Bool {
        UserDefaults.standard.bool(forKey: key)
    }
}

/// 媒体面登记采样（E 线）：媒体面在位期登
/// 记自有采样源，闭包自判带区相交回覆盖
/// 比 + 三态；只读媒体自有数据，不遍历图
/// 层树。未知媒体回 failed，数据判定带
/// px 分账、不暂缓。
struct StatusBarMediaSample {
    let coverage: CGFloat
    let outcome: StatusBarPixelOutcome
    let kind: String
}
typealias StatusBarMediaSource
    = (StatusBarEvalContext) -> StatusBarMediaSample?

final class StatusBarEngine {
    static let shared = StatusBarEngine()
    private init() {
        settleDriver.onTick = { [weak self] in
            self?.settleTick()
        }
    }

    /// 回答者（根容器）：全应用唯一向系统回答
    /// preferredStatusBarStyle 的控制器。
    private weak var answerer: UIViewController?
    /// 转发链活证：容器首次被系统询问时记一行——
    /// 若装机后此行缺失，即「根承载未把询问转发
    /// 到容器」的实证（报告 §留账第一验点）。
    private var answererLiveLogged = false

    private struct Entry {
        let surface: StatusBarSurface
        let provider: StatusBarInputProvider
    }
    /// 底层（根层级面：splash/root/rescue 三选一）。
    private var baseEntry: Entry?
    /// 覆盖层（承载面：editor/image，进出成栈）。
    private var overlayStack: [Entry] = []
    /// 图片页像素保底源（图面注册/注销）。
    private var imagePixelSource: StatusBarPixelSource?
    /// 带下内容采样源（根容器登记：内容图层带
    /// 区条带渲染，服务 root/editor 两面——带下
    /// 可为滚动媒体内容，fix_statusbar_band_
    /// content）。
    private var bandContentSource: StatusBarPixelSource?
    /// 媒体面登记采样源（属主 = 媒体视图）。
    private var mediaSources:
        [ObjectIdentifier: StatusBarMediaSource] = [:]
    /// 数据优先支决策记账（变化才记行）。
    private var lastDataFirstMark: String?

    /// 当前已生效判定（容器回答本体）。
    /// 未就绪窗的分账（开窗因）：notready 或
    /// failed:<码>，开窗时定、窗内沿用（带内
    /// 容面失败改走暂缓后由此入账，见
    /// consumeBandOutcome）。
    private var pixelDeferPx = "notready"

    /// 落定收敛状态（fix_statusbar_appearance_
    /// toggle）：武装标/外观标（置位时收敛评估
    /// 走确定性通道）/预算到期/上次收敛评估时
    /// 刻/前次判定/连续同判计数/链内标；最近一
    /// 次评估的判定（produced=false = 本轮无判
    /// 定：暂缓/无面）。
    private var settleArmed = false
    private var settleAppearance = false
    private var settleDeadline: CFAbsoluteTime = 0
    private var settleLastAt: CFAbsoluteTime = 0
    private var settlePrevRaw: UIStatusBarStyle?
    private var settleStable = 0
    private var inSettleTick = false
    private var lastEvalRaw: UIStatusBarStyle?
    private var lastEvalProduced = false
    private let settleDriver = StatusBarSettleDriver()

    /// 当前已生效判定（容器回答本体）。
    private(set) var currentStyle: UIStatusBarStyle = .default
    private var hasApplied = false
    private var pendingStyle: UIStatusBarStyle?
    private var pendingMeta: (surface: StatusBarSurface,
                              lum: CGFloat, pixel: Bool,
                              px: String?)?
    private var pendingWork: DispatchWorkItem?
    private var lastFlipAt: CFAbsoluteTime = 0

    /// 像素未就绪暂缓集（按面记账）：集起于该面
    /// 采样首次报未就绪（源未注册 / 图或视图未备
    /// 好），集内不下判定、保持现答；源报出任何
    /// 定态（实测/未覆盖/失败）或超时到期即终结
    /// ——超时以该面数据色兜底且读数带 px=
    /// notready。集起/超时各记一行 Diag（集内重
    /// 复触发不重复记）。集只属当前集面：换面消
    /// 费先清集（bandDeferSurface 对账），不许上
    /// 一个面的未就绪窗污染下一个面。
    private var pixelDeferSince: CFAbsoluteTime?
    private var pixelDeferWork: DispatchWorkItem?
    /// 超时兜底已服务闩：同一未就绪长窗内超时只
    /// 起集一次，其后未就绪直回兜底值（分账不变
    /// ），定态到达或面进出才复位。
    private var pixelDeferServed = false
    /// 当前暂缓集所属面（换面清集对账键）。
    private var bandDeferSurface: StatusBarSurface?

    // ── 回答者在位与回答 ──────────────────────

    /// 根容器创建时登记（回答者 + 初始底层）。
    func attach(answerer: UIViewController,
                base: StatusBarSurface) {
        self.answerer = answerer
        setBase(base)
    }

    /// 容器的 preferredStatusBarStyle 本体：只读
    /// 已落定判定，绝不在回答内现算（采样/判定都
    /// 在触发点完成，回答零开销、无递归）。
    func answer() -> UIStatusBarStyle {
        if !answererLiveLogged {
            answererLiveLogged = true
            DiagLog.shared.log(.trace,
                "STATUSBAR answerer live style="
                + "\(Self.name(currentStyle))")
        }
        return currentStyle
    }

    // ── 面登记 ────────────────────────────────

    /// 底层切换（根 SwiftUI 报告点：开屏退出 /
    /// 安全模式分流变化时调用）。
    func setBase(_ surface: StatusBarSurface) {
        baseEntry = Entry(
            surface: surface,
            provider: builtinProvider(for: surface))
        evaluate()
    }

    /// 承载面进入（编辑/图片承载 viewWillAppear）：
    /// 同面重复进入只换输入闭包、不叠层。
    func beginSurface(
        _ surface: StatusBarSurface,
        provider: StatusBarInputProvider? = nil) {
        // 图片面新一轮进入：上一轮的未就绪暂缓集
        // 不跨面存续（源与图都是新一轮的）。
        if surface == .image { clearPixelDefer() }
        let p = provider ?? builtinProvider(for: surface)
        if let idx = overlayStack.lastIndex(
            where: { $0.surface == surface }) {
            overlayStack[idx] = Entry(surface: surface,
                                      provider: p)
        } else {
            overlayStack.append(Entry(surface: surface,
                                      provider: p))
        }
        evaluate()
    }

    /// 承载面真正离开（承载被移出导航栈时）。
    func endSurface(_ surface: StatusBarSurface) {
        if surface == .image { clearPixelDefer() }
        overlayStack.removeAll { $0.surface == surface }
        evaluate()
    }

    /// 图片页图面注册像素保底源（图面在位期间）。
    func setImagePixelSource(
        _ source: StatusBarPixelSource?) {
        imagePixelSource = source
        evaluate()
    }

    /// 带下内容采样源登记（根容器创建时单点）：
    /// root/editor 两面带内容优先消费此源，源
    /// 缺位时两面回纯数据面（登记前的启动窗与
    /// 异常态不臆测）。
    func setBandContentSource(
        _ source: StatusBarPixelSource?) {
        bandContentSource = source
        evaluate()
    }

    /// 媒体面登记/注销（E 线）：不触发评估，
    /// 入带由既有触发点送达、零评估风暴。
    func registerMediaSource(
        owner: ObjectIdentifier,
        source: @escaping StatusBarMediaSource) {
        mediaSources[owner] = source
    }

    func unregisterMediaSource(
        owner: ObjectIdentifier) {
        mediaSources.removeValue(forKey: owner)
    }

    // ── 触发点（全部收敛到 evaluate）──────────
    // 语义与网页层触发逻辑等价：内容切换/滚动跨
    // 区 → inputChanged；布局落定（带高/尺寸变）
    // → noteLayout（容器 viewDidLayoutSubviews
    // 节流入口，evaluate 本身幂等廉价）；非外观
    // trait 变 → noteTrait（同普通通道）；外观
    // 切换（userInterfaceStyle 变）→ note
    // AppearanceChanged（确定性通道，见下）。

    /// 内容/滚动触发即时评估：滚动三触发点与内
    /// 容切换同走本入口、每帧直达——翻转检出时
    /// 延恒为去抖/驻留/淡变原参数，不设滚动节
    /// 流（节流至 4 次/秒曾使检出最坏延迟 +约
    /// 250ms，用户 2026-12-11 追问「效果不是
    /// 打折？」后退役）。滚动期采样成本改由采
    /// 样器带下身份门根治：带下已知纯色/文本零
    /// 采样，媒体/未知入带当帧采样（采样器文
    /// 件 bandGate）。
    func inputChanged() { evaluate() }
    func noteLayout() { evaluate() }
    func noteTrait() { evaluate() }

    /// 内容失效（fix_statusbar_appearance_
    /// toggle）：宿主托管树布局等「带下内容可
    /// 能已变」的框架级信号单点入口——只武装
    /// 落定收敛链、不当场评估：触发点不等内容
    /// 落定，采样由收敛链在已提交帧上完成。
    func invalidate() { armSettle() }

    /// 回前台（fix_statusbar_appearance_
    /// toggle）：前台恢复即以当前已落定内容重
    /// 估（评估自带收敛武装）——回前台是显式
    /// 触发，不再靠布局回调的偶发评估被动纠
    /// 正（用户实报「挂后台再回前台才变白」）。
    func noteForeground() { evaluate() }

    /// 外观切换补遗（fix_statusbar_appearance_
    /// trigger，用户 2026-11-28 15:02 裁定）：
    /// 外观切换是确定性事件、不是抖动源——不进
    /// 普通候选通道（去抖 + 驻留 + 可被中间重估
    /// 取消），变化即按当前 trait 的有效色重算
    /// 并直落。订阅点唯一：根容器 traitCollect-
    /// ionDidChange 在 style 变化时调本入口（同
    /// 帧重复触发由容器侧 style 变化过滤合并）。
    /// 带内容面在本入口的即时评估只能读到切换
    /// 前已提交的帧（trait 传播父先子后、内容
    /// 重渲尚未提交）——故同时置外观收敛标：
    /// 评估武装的收敛链以确定性通道逐帧复评，
    /// 直至已提交帧的判定落定（fix_statusbar_
    /// appearance_toggle）。
    func noteAppearanceChanged() {
        settleAppearance = true
        evaluate(deterministic: true)
    }

    // ── 落定收敛（fix_statusbar_appearance_
    // toggle）──────────────────────────────
    // 每次评估（evaluate 单点）在链外调用时武
    // 装/续期本链；链以 CADisplayLink 帧时钟
    // 驱动、按 settleCadence 节拍复评，直至连
    // 续两次判定一致（内容已落定）或 settle-
    // Budget 耗尽。链内评估读的恒是已提交帧，
    // 且不再重武装——收敛由此与触发时机解耦：
    // 触发只需发生，答案在内容落定后一至数帧
    // 内收敛，不等下一次事件。

    /// 武装/续期收敛链（链内评估不重武装）。
    private func armSettle() {
        if inSettleTick { return }
        // 续期不重置（audit_full_20261129 B-2）：
        // 已武装时只续 deadline——旧形态每次外部
        // evaluate/布局回调都清稳定计数，滚动期
        // 触发间隔 <48ms 时收敛判据（连 2 同判）
        // 永不达成、恒靠 0.8s 预算耗尽停链，且
        // 全程约 25 次/秒全层离屏采样。判定变化
        // 的清零由 settleTick 本身在 raw 变化时
        // 完成，续期不清不改变收敛语义。
        if settleArmed {
            settleDeadline = CFAbsoluteTimeGetCurrent()
                + StatusBarParams.settleBudget
            return
        }
        settleArmed = true
        settlePrevRaw = nil
        settleStable = 0
        settleDeadline = CFAbsoluteTimeGetCurrent()
            + StatusBarParams.settleBudget
        settleDriver.start()
    }

    /// 收敛链帧回调：节拍到点复评一次并记落定
    /// 账（连续两次同判 = 已落定，停链）。
    private func settleTick() {
        guard settleArmed else {
            stopSettle()
            return
        }
        let now = CFAbsoluteTimeGetCurrent()
        if now > settleDeadline {
            stopSettle(reason: "budget")
            return
        }
        if now - settleLastAt
            < StatusBarParams.settleCadence { return }
        settleLastAt = now
        inSettleTick = true
        evaluate(deterministic: settleAppearance)
        inSettleTick = false
        if lastEvalProduced, let raw = lastEvalRaw {
            if raw == settlePrevRaw {
                settleStable += 1
            } else {
                settlePrevRaw = raw
                settleStable = 0
            }
        } else {
            settlePrevRaw = nil
            settleStable = 0
        }
        if settleStable >= 2 { stopSettle(reason: "stable") }
    }

    private func stopSettle(reason: String? = nil) {
        // 收敛停链决策行（audit_diag_decision_
        // coverage）：预算耗尽与真收敛此前同为
        // 静默停链，「带色为何没跟上」无从分
        // 辨——停因落账（未武装的空转不记）。
        if let reason, settleArmed {
            DiagLog.shared.log(.trace,
                "STATUSBAR settle stop"
                + " reason=\(reason)")
        }
        settleArmed = false
        settleAppearance = false
        settlePrevRaw = nil
        settleStable = 0
        settleDriver.stop()
    }

    // ── 判定 ──────────────────────────────────

    private var activeEntry: Entry? {
        overlayStack.last ?? baseEntry
    }

    private func evaluate(deterministic: Bool = false) {
        // 诊断臂S（309）：整关评估冻结末态，
        // 只量 Δ 不改默认；sbSkip 计数入桶
        // 证臂真生效（Δ≈0 且 sbSkip>0 才销项）。
        if ScrollDiagArms.sbOff {
            ScrollPerfBuckets.count("sbSkip")
            return
        }
        // sbEval 桶（fix_home_scroll_perf 量测先
        // 行）：判定全程的主线程占用入桶——只量
        // 不改：翻转判定与时机感知逐字不动（用户
        // 2026-11-30 锁定裁定），占比由帧构成判
        // 读，不预设定罪。
        let evalT0 = CFAbsoluteTimeGetCurrent()
        defer {
            ScrollPerfBuckets.add(
                "sbEval",
                seconds: CFAbsoluteTimeGetCurrent()
                    - evalT0)
        }
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.evaluate(deterministic: deterministic)
            }
            return
        }
        lastEvalProduced = false
        armSettle()
        guard let answerer else { return }
        // 本工具链 SDK 接口里 UIViewController.
        // view 为 Optional（非 IUO）：按仓内成例
        // （MomentEditorTransition）先 loadViewIf
        // Needed 再解包；取不到视图即无带可判、
        // 本轮不答（后续布局触发会再送达）。
        answerer.loadViewIfNeeded()
        guard let view = answerer.view else { return }
        var ctx = StatusBarEvalContext(
            trait: answerer.traitCollection,
            viewSize: view.bounds.size,
            bandH: view.safeAreaInsets.top)
        guard let entry = activeEntry else { return }
        let out: (color: UIColor, pixel: Bool,
                  px: String?)?
        let bandSurface = entry.surface == .root || entry.surface == .editor
        if bandSurface, StatusBarDataFirstGate.on,
           let fb = entry.provider(ctx) {
            // 数据判定优先（E 线）：数据色为本
            // 体、登记媒体覆盖才修正；遍历门与
            // 条带平均本支不调用，参数栈不变。
            out = dataFirstInput(ctx, surface: entry.surface,
                                 data: fb)
        } else if bandSurface,
           let band = bandContentSource,
           let fb = entry.provider(ctx) {
            // 带下可为媒体内容的面（root/editor）
            // 带内容优先：带区条带实测驱动判定，
            // 该面数据色只作未覆盖/失败/未就绪超
            // 时的兜底（consumeBandOutcome 单点；
            // fix_statusbar_band_content）。身份
            // 门输入同点填：数据明度 + 阈值传值，
            // 采样器判带下不可能翻转时零采样回
            // knownData（数据判定即带下判定）。
            ctx.dataLuminance = Self.luminance(
                of: fb.color)
            ctx.flipThreshold = StatusBarParams
                .luminanceThreshold
            out = consumeBandOutcome(
                band(ctx), surface: entry.surface,
                fallback: fb.color)
        } else {
            out = entry.provider(ctx)
        }
        guard let out,
              let lum = Self.luminance(of: out.color)
        else { return }
        let raw: UIStatusBarStyle = lum
            > StatusBarParams.luminanceThreshold
            ? .darkContent : .lightContent
        lastEvalRaw = raw
        lastEvalProduced = true
        // 首判直落（启动期无既存生效值可抖，初始
        // 回答在容器首问前就位）。
        if !hasApplied {
            apply(raw, meta: (entry.surface, lum,
                              out.pixel, out.px),
                  animated: false,
                  trigger: deterministic ? "appearance"
                                         : "eval")
            return
        }
        if raw == currentStyle {
            // 外观重答与现行一致：记一行作链活证
            // 据（切换已达引擎且按新外观重算过），
            // 免得「无翻转」与「没触发」在 Diag 里
            // 不可分辨（补遗验收对账点）。
            if deterministic && !inSettleTick {
                // 子表达式先落 let：整链内嵌三元 +
                // format 时类型检查器超时（tree 首
                // 编译实证），拆分后输出逐字不变。
                let srcName = out.pixel ? "pixel" : "data"
                let lumText = String(format: "%.3f", lum)
                let pxText = out.px.map { " px=\($0)" }
                    ?? ""
                DiagLog.shared.log(.trace,
                    "STATUSBAR appearance surface="
                    + "\(entry.surface.rawValue) "
                    + "src=\(srcName)\(pxText) "
                    + "lum=\(lumText) "
                    + "style=\(Self.name(raw))")
            }
            pendingStyle = nil
            pendingMeta = nil
            pendingWork?.cancel()
            pendingWork = nil
            return
        }
        // 外观确定性直落：候选通道（去抖/驻留）
        // 只治高频抖动源（滚动/布局）；外观切换
        // 一次性且结论确定，进候选会被中间重估
        // 整段取消、事件过后无人重发——故直落
        // （淡变仍走 apply 的 fade 口径）。
        if deterministic {
            apply(raw, meta: (entry.surface, lum,
                              out.pixel, out.px),
                  animated: true, trigger: "appearance")
            return
        }
        if pendingStyle == raw {
            // 同候选：只刷新证据值，不重置去抖计时。
            pendingMeta = (entry.surface, lum,
                           out.pixel, out.px)
            return
        }
        pendingStyle = raw
        pendingMeta = (entry.surface, lum,
                       out.pixel, out.px)
        scheduleSettle(after: StatusBarParams.debounce)
    }

    private func scheduleSettle(after delay: TimeInterval) {
        pendingWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.settle()
        }
        pendingWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + delay, execute: work)
    }

    /// 去抖到期落定：先过最短驻留门（不足顺延），
    /// 再复算一次确认候选未被新输入推翻。
    private func settle() {
        guard pendingStyle != nil else { return }
        let dwellLeft = lastFlipAt
            + StatusBarParams.minDwell
            - CFAbsoluteTimeGetCurrent()
        if hasApplied && dwellLeft > 0 {
            scheduleSettle(after: dwellLeft)
            return
        }
        let before = pendingStyle
        evaluate()
        // evaluate 后候选被取消/替换 → 已由其自理；
        // 候选原样存续 → 落定。
        guard pendingStyle == before,
              let style = pendingStyle,
              let meta = pendingMeta else { return }
        apply(style, meta: meta, animated: true)
    }

    private func apply(
        _ style: UIStatusBarStyle,
        meta: (surface: StatusBarSurface,
               lum: CGFloat, pixel: Bool,
               px: String?),
        animated: Bool,
        trigger: String = "eval") {
        pendingStyle = nil
        pendingMeta = nil
        pendingWork?.cancel()
        pendingWork = nil
        currentStyle = style
        hasApplied = true
        lastFlipAt = CFAbsoluteTimeGetCurrent()
        // 子表达式先落 let（同 appearance 行：
        // 整链内嵌三元 + format 触发类型检查
        // 器超时），输出逐字不变。px 分账紧跟
        // src：图片面兜底（未覆盖/未就绪超时/
        // 失败）与数据面、实测在读数上可分辨。
        let srcName = meta.pixel ? "pixel" : "data"
        let lumText = String(format: "%.3f", meta.lum)
        let pxText = meta.px.map { " px=\($0)" } ?? ""
        DiagLog.shared.log(.trace,
            "STATUSBAR flip surface=\(meta.surface.rawValue) "
            + "src=\(srcName)\(pxText) "
            + "lum=\(lumText) "
            + "style=\(Self.name(style)) "
            + "trigger=\(trigger)")
        guard let answerer else { return }
        // 重问请求单点（[53] SB-11 锁全仓代码
        // 恰一处）：淡变与否只换调用方式。
        let request = {
            answerer.setNeedsStatusBarAppearanceUpdate()
        }
        if animated {
            UIView.animate(
                withDuration: StatusBarParams.fade,
                animations: request)
        } else {
            request()
        }
    }

    // ── 内建输入（数据面单点）────────────────

    private func builtinProvider(
        for surface: StatusBarSurface)
        -> StatusBarInputProvider {
        switch surface {
        case .root, .rescue:
            // 根令牌色（背景层级模型单源 T.bg）。
            return { ctx in
                (T.bgUI.resolvedColor(with: ctx.trait),
                 false, nil)
            }
        case .splash:
            // 开屏渐变：停点即数据——带中心投影色由
            // 与画布同源的停点表现算（SplashBand
            // Data）；不可算时回垫层平色（同源单值）。
            return { ctx in
                if let c = SplashBandData.centerColor(
                    dark: ctx.trait.userInterfaceStyle
                        == .dark,
                    viewSize: ctx.viewSize,
                    bandH: ctx.bandH) {
                    return (c, false, nil)
                }
                return (SplashOverlayView.uiColor
                    .resolvedColor(with: ctx.trait),
                    false, nil)
            }
        case .image:
            // 像素保底三态消费（imageInput 单点）：
            // 实测入判定；未覆盖/失败以页背景兜底
            // 带分账（带区实景即页背景，ChromeView
            // .background(T.bg) 与图面可用区顶让
            // 126 的构造口径）；未就绪暂缓、超时才
            // 兜底。旧「nil 即兜底、读数同貌」退役。
            return { [weak self] ctx in
                self?.imageInput(ctx)
            }
        case .editor:
            // 编辑面须由承载以备忘底色闭包登记
            // （beginSurface 带 provider）；缺登记时
            // 回根令牌色，不臆测。本数据答在带内容
            // 优先下是兜底位：带区条带实测在位时
            // 由实测驱动（evaluate 带内容支），数
            // 据色只在未覆盖/失败/未就绪超时时作答
            // （fix_statusbar_band_content）。
            return { ctx in
                (T.bgUI.resolvedColor(with: ctx.trait),
                 false, nil)
            }
        }
    }

    // ── 带内容输入（像素三态消费单点）────────

    /// 图片面判定输入：像素源在此入共享三态消
    /// 费（consumeBandOutcome）——兜底色为页背
    /// 景（根令牌色，在此单点解析一次供各兜底
    /// 支共用，SB-16 计数口径）；源未注册（图
    /// 面未就绪窗）同走未就绪暂缓。
    private func imageInput(
        _ ctx: StatusBarEvalContext)
        -> (color: UIColor, pixel: Bool, px: String?)? {
        let bg = T.bgUI.resolvedColor(with: ctx.trait)
        guard let source = imagePixelSource else {
            return deferBandFallback(surface: .image,
                                     fallback: bg)
        }
        return consumeBandOutcome(source(ctx),
                                  surface: .image,
                                  fallback: bg)
    }

    /// 数据优先支单点（E 线）：认覆盖最大登
    /// 记源，<2% 忽略；实测按覆盖比与数据
    /// 色合成，其余态回数据色（失败带 px=
    /// media-unknown），不暂缓。决策行记
    /// kind/覆盖档变化（info，锁 L1 来源面）。
    private func dataFirstInput(
        _ ctx: StatusBarEvalContext,
        surface: StatusBarSurface,
        data: (color: UIColor, pixel: Bool, px: String?))
        -> (color: UIColor, pixel: Bool, px: String?)? {
        var best: StatusBarMediaSample?
        for source in mediaSources.values {
            guard let s = source(ctx),
                  s.coverage >= 0.02 else { continue }
            if best == nil
                || s.coverage > best!.coverage {
                best = s
            }
        }
        let mark = best.map {
            "\($0.kind):\(Int($0.coverage * 10))"
        } ?? "data"
        if mark != lastDataFirstMark {
            lastDataFirstMark = mark
            let covText = String(
                format: "%.2f", best?.coverage ?? 0)
            DiagLog.shared.log(.info,
                "STATUSBAR datafirst surface="
                + "\(surface.rawValue) kind="
                + "\(best?.kind ?? "data") cov=\(covText)"
                + " src=statusbar")
        }
        guard let best else { return data }
        switch best.outcome {
        case .measured(let mediaColor):
            let mixed = Self.blend(
                top: mediaColor,
                alpha: min(best.coverage, 1),
                bottom: data.color)
            return (mixed, true, nil)
        case .knownData, .notCovered:
            return data
        case .failed, .notReady:
            return (data.color, false, "media-unknown")
        }
    }

    /// RGB 合成单点（覆盖/面纱共用）。
    static func blend(top: UIColor, alpha: CGFloat,
                      bottom: UIColor) -> UIColor {
        var tr: CGFloat = 0, tg: CGFloat = 0
        var tb: CGFloat = 0, ta: CGFloat = 0
        var br: CGFloat = 0, bg: CGFloat = 0
        var bb: CGFloat = 0, ba: CGFloat = 0
        guard top.getRed(&tr, green: &tg, blue: &tb,
                         alpha: &ta),
              bottom.getRed(&br, green: &bg,
                            blue: &bb, alpha: &ba)
        else { return top }
        let a = min(max(alpha, 0), 1)
        return UIColor(
            red: a * tr + (1 - a) * br,
            green: a * tg + (1 - a) * bg,
            blue: a * tb + (1 - a) * bb, alpha: 1)
    }

    /// 带内容三态消费单点（图片面与 root/editor
    /// 带内容面共用）：.measured 直入判定（px
    /// 分账空）；.notCovered 以该面数据色兜底
    /// 并带分账（notcovered）；.failed 图片面
    /// 同式兜底（failed:<原因码>）、带内容面进
    /// 暂缓集（瞬态不锁存、到期以 failed:<原因
    /// 码> 入账）；.notReady 进暂缓集（见
    /// deferBandFallback）。
    private func consumeBandOutcome(
        _ outcome: StatusBarPixelOutcome,
        surface: StatusBarSurface,
        fallback: UIColor)
        -> (color: UIColor, pixel: Bool, px: String?)? {
        switch outcome {
        case .measured(let color):
            clearPixelDefer()
            return (color, true, nil)
        case .knownData:
            // 身份门证明带下不可能把判定推过阈
            // 值：数据色即判定、无 px 分账（非兜
            // 底、非未覆盖——带下身份已知）。
            clearPixelDefer()
            return (fallback, false, nil)
        case .notCovered:
            clearPixelDefer()
            return (fallback, false, "notcovered")
        case .failed(let reason):
            // 图片面失败即定态（无栅格等结构因不
            // 自愈），当场兜底入账；带内容面的失
            // 败只有几何退化/上下文失败两码、多
            // 为转场瞬态——与未就绪同走暂缓：落
            // 定期内自愈则实测收口，到期才以
            // failed:<码> 分账兜底（fix_statusbar_
            // appearance_toggle：采样落空不许静
            // 默锁存为最终答案）。
            if surface == .image {
                clearPixelDefer()
                return (fallback, false,
                        "failed:\(reason.rawValue)")
            }
            return deferBandFallback(
                surface: surface, fallback: fallback,
                px: "failed:\(reason.rawValue)")
        case .notReady:
            return deferBandFallback(
                surface: surface, fallback: fallback)
        }
    }

    /// 未就绪暂缓（按面记账）：集内回 nil
    /// （evaluate 保持现答、不翻转），集起记
    /// defer 一行并挂超时重估一枚；该面既有候
    /// 选在集起时取消（候选证据属集前形态，不
    /// 跨未就绪窗落定）。超时仍未就绪 → 以该面
    /// 数据色兜底、记 fallback 一行、判定 px
    /// 分账 notready。暂缓集只属当前集面：换面
    /// 消费先清集（bandDeferSurface 对账），不
    /// 许上一个面的未就绪窗污染下一个面。
    private func deferBandFallback(
        surface: StatusBarSurface,
        fallback: UIColor,
        px: String = "notready")
        -> (color: UIColor, pixel: Bool, px: String?)? {
        if bandDeferSurface != surface {
            clearPixelDefer()
            bandDeferSurface = surface
        }
        if pixelDeferServed {
            return (fallback, false, pixelDeferPx)
        }
        let now = CFAbsoluteTimeGetCurrent()
        if let since = pixelDeferSince {
            guard now - since
                    >= StatusBarParams.pixelReadyTimeout
            else { return nil }
            pixelDeferSince = nil
            pixelDeferWork?.cancel()
            pixelDeferWork = nil
            pixelDeferServed = true
            DiagLog.shared.log(.info,
                "STATUSBAR fallback surface="
                + "\(surface.rawValue) px=\(pixelDeferPx) src=statusbar")
            return (fallback, false, pixelDeferPx)
        }
        pixelDeferSince = now
        pixelDeferPx = px
        if pendingMeta?.surface == surface {
            pendingStyle = nil
            pendingMeta = nil
            pendingWork?.cancel()
            pendingWork = nil
        }
        DiagLog.shared.log(.info,
            "STATUSBAR defer surface="
            + "\(surface.rawValue) px=\(px) src=statusbar")
        let work = DispatchWorkItem { [weak self] in
            self?.evaluate()
        }
        pixelDeferWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now()
                + StatusBarParams.pixelReadyTimeout,
            execute: work)
        return nil
    }

    /// 暂缓集终结（定态到达 / 面进出）：清计时、
    /// 挂起的超时重估、已服务闩与集面归属。
    private func clearPixelDefer() {
        pixelDeferSince = nil
        pixelDeferWork?.cancel()
        pixelDeferWork = nil
        pixelDeferServed = false
        pixelDeferPx = "notready"
        bandDeferSurface = nil
    }

    // ── 度量（相对明度，sRGB 线性化加权）─────

    static func luminance(of color: UIColor) -> CGFloat? {
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        guard color.getRed(&r, green: &g, blue: &b,
                           alpha: &a) else { return nil }
        func lin(_ c: CGFloat) -> CGFloat {
            c <= 0.03928 ? c / 12.92
                : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * lin(r) + 0.7152 * lin(g)
            + 0.0722 * lin(b)
    }

    static func name(_ style: UIStatusBarStyle) -> String {
        switch style {
        case .lightContent: return "light"
        case .darkContent: return "dark"
        default: return "default"
        }
    }
}

/// 落定收敛帧驱动（fix_statusbar_appearance_
/// toggle）：CADisplayLink 挂主 runloop
/// .common、闲置即注销（与 ViewTreeWait 同形
/// 态）；只报帧、不持判定（判定恒在引擎）。
private final class StatusBarSettleDriver: NSObject {
    var onTick: (() -> Void)?
    private var link: CADisplayLink?

    func start() {
        guard link == nil else { return }
        let l = CADisplayLink(target: self,
                              selector: #selector(fire))
        l.add(to: .main, forMode: .common)
        link = l
    }

    func stop() {
        link?.invalidate()
        link = nil
    }

    @objc private func fire() { onTick?() }
}

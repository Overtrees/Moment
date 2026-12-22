// 数据层核心（上帝文件拆分 B12 自 MomentApp.swift
// 迁出，第二轮二次拆分续分三件）。Library 库门面
// 核心：启动判定/只读模式/看门狗/救援入口整段在
// 此；类型族（BlockState/MemoItem/BootMode）迁
// MomentLibraryTypes.swift，种子族静态面迁
// MomentLibrarySeed.swift（extension Library）。
// 纯搬移零行为变更，同模块引用恒等。
import Foundation
import SwiftUI
import UIKit
// ── 库门面 ──────────────────────────────────────────
final class Library: ObservableObject {
    @Published var memos: [MemoItem] = []
    /// 落盘态账本（fix_persist_premutation_leak）：
    /// 每篇最后落盘 doc 的单一真值源，直读面与写
    /// 失败回滚共用（本体见 MomentPersistedLedger
    /// .swift）。记账点：publishMirror 全量对齐 /
    /// persist 成功记新账 / 定删成功摘账。
    let persistedLedger = PersistedLedger()
    /// C2 保存世代号（core::save_gen 单源语义的 iOS
    /// 对照面）：persist 同步串行直写、天然单飞 FIFO，
    /// 每笔递增世代并记 Diag 决策行，与 Web 队列同
    /// 口径可对账（旧 gen 永不在新 gen 后落地）。
    var saveGeneration: Int = 0
    @Published var timing = "启动中…"
    /// 命中集以 Set 持有（audit_perf_data_20261130
    /// F1）：消费面只有成员判定（visibleMemos 过
    /// 滤）与计数/相等比较，无序消费——旧 [String]
    /// 令 visibleMemos 每次求值付 O(N×命中数) 线
    /// 性 contains（B-8）。有序结果仍由 compute-
    /// SearchHits 以 [String] 产出（桥口径不变），
    /// 本字段在赋值点转 Set。
    @Published var searchHits: Set<String>? = nil
    /// 搜索命中集失效账（P3）：searchQuery 记最
    /// 近一次 search 的查询串（沉到 Library，收
    /// 口重算的前提）；searchHitsVersion 记命中
    /// 集算出时的 memosVersion。两者与 searchHits
    /// 在 search 内三同步（空查询同清），版本不等
    /// 即陈旧——由 refreshSearchHitsIfStale 在
    /// touchMemos 的版本 bump 后单点重算替换；
    /// 不得置 nil 失效（会塌搜索态呈现且与视图
    /// 侧 query 失同步）。
    var searchQuery: String?
    var searchHitsVersion: Int = -1
    @Published var loadFailed = false
    /// 冷启加载已收尾（成功或失败均置位；开屏消散与
    /// 就绪判定用，retryLoad 成功路径亦经 load 收口）。
    @Published var didLoad = false
    @Published var loadSettled = false // 全量收尾旗（线 AY）
    /// 启动模式（S2）：init 内判定前移的结果，根
    /// ZStack 按此分流（.safe 先渲染 RescueView）。
    @Published var bootMode: BootMode = .normal
    /// 本次启动判定实际消费的 OPS 指令集快照：
    /// 启动判定入口落点（判定与消费同
    /// 一份），桥 ops_get_effective 的 bootApplied
    /// 层回读源——与 fetch 后更新的 current 严格
    /// 区分（三层回读口径，方案 §6.5）。
    private(set) var bootAppliedOps = OpsDirectiveSet()
    /// 判定留痕：上次启动停步与连续未完成次数（判
    /// 定后值），RescueView 状态区消费。
    @Published var prevLaunchStep: String = ""
    @Published var prevLaunchStreak: Int = 0
    /// 判定留痕（LCH-02 根治批）：prevLaunchStreak
    /// 的锚步——判定点与上两字段同点赋值，救援页
    /// streak 行附带呈现（F2 呈现销账面）。
    @Published var prevLaunchStreakStep: String = ""
    /// streak == 1 时本次正常启动成功后提示一次
    /// （notice.launch_once），判定点只置标、load
    /// 成功后兑现（防与隔离 notice 互踩：空才写）。
    var launchOnceNoticePending = false

    var bootIsSafe: Bool {
        if case .safe = bootMode { return true }
        return false
    }

    /// 库是否已打开（RescueView 的 ZIP 置灰判据；
    /// 只读句柄 R2 落地后只读态亦为 true）。
    var isDbOpen: Bool { lib != nil }

    /// 库打开模式（S4，R2）：只读态经门面拒写层
    /// 拦全部写路径（writeBlocked），呈现走只读横
    /// 幅；退出只读唯一路径 = 回安全模式页点「尝试
    /// 正常启动」（prepareNormalStart 复位）。
    enum OpenMode: Equatable {
        case none, readWrite, readOnly, readOnlyCopy
    }
    @Published var openMode: OpenMode = .none
    var isReadOnly: Bool {
        openMode == .readOnly || openMode == .readOnlyCopy
    }
    /// 进只读前的安全模式来源（横幅「进入救援」
    /// 回页时原样恢复 bootMode 的 safe 上下文）。
    private var rescueReturnSource = "streak"
    /// 看门狗（S8，R3）：冷启 12 秒未 didLoad 时置
    /// 真出救援浮条；didLoad 变真自动撤（根视图
    /// onChange 调 dismissWatchdog）。
    @Published var watchdogFired = false
    var watchdogWork: DispatchWorkItem?
    /// 两段式复查项与代际（fix_image_first_
    /// entry_flash）：首响只记 pending、宽限后
    /// 复查仍未 didLoad 才正式响；代际令重布
    /// 防/取消后的旧项自弃（与图片代际闸同式）。
    var watchdogRecheckWork: DispatchWorkItem?
    var watchdogGen = 0
    /// 前台感知账（线 W，2026-12-18 真机日志
    /// 后台唤醒误响）：最近回前台时刻（nil =
    /// 当前不在前台）——复查执行时验宽限按前
    /// 台时间流逝，未满重排，挂起期流逝不算宽
    /// 限；挂起跨度累计供 SMOKE 首帧/数据计
    /// 时剔除挂起（前台累计口径）。
    var watchdogForegroundSince:
        CFAbsoluteTime?
    var suspendStartUptime: TimeInterval?
    var suspendedAccumMs: Int = 0
    /// 看门狗阈值单一定义点（S8，与 Web 救援层
    /// 12 秒口径对齐）。
    static let watchdogSeconds: Double = 12
    /// 两段式宽限（同上批）：挂起回前台的逾期
    /// 响与加载完成同窗（真机实证 250ms 级）—
    /// 2 秒足够真挂死与假阳性分流、浮条至多
    /// 迟响 2 秒。
    static let watchdogGraceSeconds: Double = 2
    /// 待删集 = 回收集（feat_recycle_bin，用户
    /// 2026-11-30 裁定两态模型）：id → (备忘, 删
    /// 除时刻 epoch 毫秒)。软删打标落盘 + 登记进
    /// 集即完成，持久保留、无到期、无自动真删；
    /// 杀进程重开按落盘标记再水化全量登记。集是
    /// 回收页列表、设置行计数、桥 pending 计数三
    /// 面的同源单点。旧窗模型（每篇各自 8 秒到期
    /// 真删 + 单槽前身）整套退役，见
    /// MomentPendingDeletion.swift 头注。
    @Published var pendingDeletions:
        [String: (item: MemoItem, atMs: Int64)] = [:]

    /// 撤销 toast 呈现面（同裁定）：纯反馈 + 快
    /// 捷撤销——在屏期间点撤销走
    /// restorePendingDeletion（与回收页恢复同一
    /// 核心操作）；到时只是 toast 退场、零状态
    /// 迁移。呈现 id 独立于待删集：集是持久状
    /// 态、toast 是瞬时呈现，混同即旧窗模型「在
    /// 册即在屏」的耦合来源。
    @Published var undoToastId: String?
    var undoToastWork: DispatchWorkItem?
    /// toast 待呈现调度（fix_delete_crash_0981
    /// 呈现段重构）：呈现请求先落待呈现 work、
    /// 下一主拍才真置 undoToastId——软删的模型
    /// 变更（摘行/登记）与 toast 插入分属两个更
    /// 新周期，List 行阵 diff 不再与 toast 插入
    /// 同周期叠加（定因见该报告）。token 是呈
    /// 现轮次：新请求/收起都递增，过期闭包自弃。
    var undoToastPresentWork:
        DispatchWorkItem?
    var undoToastPresentToken = 0
    /// 待呈现目标 id（fix_cover_fid_follow）：
    /// 呈现请求落记、真呈现（置 undoToastId）
    /// 时清——收起判据据此覆盖「已 arm 未呈
    /// 现」窗：旧判据只认 undoToastId，同拍
    /// 「软删 → 定删/恢复」（内部清扫路径）下
    /// 定删先行、检查落空，下一拍 toast 照弹
    /// 且撤销已死（0.9.98/0.9.99 首启各一
    /// 次）。收起一律经 dismissUndoToast
    /// (ifTargeting:) 单点判此二态。
    var undoToastPendingId: String?

    /// 批量软删的撤销组（impl_list_multiselect）：
    /// 多选删除一次提交的全部篇 id（提交序）；toast
    /// 撤销据此整组恢复。单篇软删恒空组——撤销走
    /// undoToastId 本身。组随 toast 生命周期：新软
    /// 删请求覆盖、收起清空（dismissUndoToast）。
    var undoToastGroup: [String] = []

    /// 撤销条绑定面：最近一篇待删（toast 撤销
    /// 动作与桥旧口径的目标派生）。派生经待删核
    /// 心（fix_consecutive_delete_crash）：同值
    /// 时刻按 id 定序，不随字典迭代序漂移。
    var pendingDeletion: MemoItem? {
        guard let id = PendingDeletionCore.latestId(
            in: pendingDeletions.mapValues { $0.atMs })
        else { return nil }
        return pendingDeletions[id]?.item
    }

    /// toast 在屏时长（纯呈现量，沿旧窗 8 秒的
    /// 视觉节奏；与任何删除语义无关——到时不触
    /// 发任何状态迁移）。
    static let undoToastMs: Int64 = 8_000

    static func epochMs() -> Int64 {
        Int64(Date().timeIntervalSince1970 * 1000)
    }
    var lib: MomentLibrary?
    var firstFrameMs: Int?

    /// 首帧渲染时刻量测（ListView 探针调用）：与哨
    /// 兵「首帧」步痕（load 收尾面包屑）是两个口径，
    /// 区分见 load() 内步痕处注记（§5.1 b）。
    func markFirstFrame() {
        // 前台累计口径（线 W）：挂起跨度剔除，
        // 后台唤醒的首帧不再记成千秒级耗时。
        if firstFrameMs == nil {
            firstFrameMs = foregroundMs()
        }
    }

    var storeDir: String {
        let d = FileManager.default.urls(
            for: .applicationSupportDirectory, in: .userDomainMask
        )[0].appendingPathComponent("library").path
        try? FileManager.default.createDirectory(
            atPath: d, withIntermediateDirectories: true)
        return d
    }

    // ── 启动守卫（批 B + S1/S2 加密前移）──
    // 哨兵落 diag 域文件直写（LaunchSentinelStore）；
    // 判定在 init 同步执行（S2 前移——旧判定点埋在
    // load() 内、由 ListView.onAppear 触发，ListView
    // 构建不出来时判定根本不执行、提示永远看不到，
    // 是 0.9.43 确定性启动死循环的一环）。load 开始
    // 逐步落面包屑，成功收尾推进「会话中」不清标记
    // （G2 全会话口径）；打开库失败属已留痕的已知
    // 失败，清标记不计入连续次数。
    var mirrorPublishGeneration = 0
    static let stagedFirstCount = 48
    var memosVersion = 0
    var mirrorComplete = true // 镜像完整性（线 AY）
    var manifestVersion = 0
    var createTraceActive = false
    var createTraceListPasses = 0
    var createTraceListMs = 0
    var createTraceAvatarMs = -1
    var createTrace: (id: String, start: CFAbsoluteTime, end: CFAbsoluteTime)?
    @Published var attachmentNames: [String: String] = [:]
    @Published var attachmentTypes: [String: String] = [:]
    @Published var notice = ""
    var lastExportError: String?
    let backupQueue = DispatchQueue(
        label: "moment.backup", qos: .userInitiated)
    var pickedImportName: String?
    @Published var avatarCache: [String: String] = [:]
    var avatarLoadsInFlight: Set<String> = []
    /// 最近一次搜索 FFI 段墙钟（ms，量测面）：
    /// 补充扫描退役后（ios_sync）搜索只剩 FFI
    /// 一段，结果行经 searchPathSuffix 带出。
    var lastSearchMs: Double = 0
    init() {
        // Clock 原点锚定（fix_image_first_entry_
        // flash）：Clock.t0 是惰性静态、首触才起
        // 算——无人触碰时 SMOKE/SPLASH 的「进程
        // 起算」ms 整体漂移（0.9.75 真机实证：
        // 首触迟至回前台排队窗才发生，「数据
        // 98ms」与墙钟 20 秒静默并存、误导判
        // 读）。Library 是 App 最早构造的单例
        // 之一，init 首行触碰即锚、口径回归注
        // 释自述（SplashHost 相位行「进程起算」）。
        _ = Clock.ms()
        judgePreviousLaunch()
        writeBootSnapshot()
        // 看门狗 arm 前移至此（救援完整性批，P2-2）：
        // 原 arm 只在 load() 起点、load() 由 ListView
        // .onAppear 触发——根视图构建期挂死时看门狗
        // 从未 arm、救援浮条永不出。init 末尾恒 arm
        // 使其独立于任何视图出现；load() 起点保留调
        // 用只作续期（armWatchdog 自带取消旧项）。
        armWatchdog()
        // MCP 桥启动接线（M1）：异步派发出 init 同
        // 步链（守 0.9.43 单例 init 纪律）；安全模
        // 式下亦启动——桥分发器转受限形态，
        // rescue_status 仍可回读。
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            BridgeCoordinator.shared.start(library: self)
            // iOS27 系统面注册（任务37）：Intents/
            // Spotlight 取数与打开/新建队列同点接线。
            SystemNoteBridge.shared.register(
                library: self)
        }
    }

    func launchMark(_ step: String) {
        // 读-改-写经哨兵串行 update（救援完整性批，
        // §5.2 c：无锁 RMW 交错可致步名回退/丢失）。
        if !LaunchSentinelStore.update({ s in
            s.busy = true
            s.step = step
        }) {
            // 留痕层自身失效也要留痕（S1）。
            DiagLog.shared.logOnce(
                "sentinel-write", .warn,
                "LAUNCH sentinel write failed src=library-launch")
        }
    }

    /// reload 内步点专用：只在哨兵处于加载态（未置
    /// 或加载步）时记——会话中触发的 reload（导入换
    /// 库）不得把步从「会话中」倒退回加载步，否则前
    /// 台死亡会被误判成启动死亡。
    func loadStepMark(_ step: String) {
        let s = LaunchSentinelStore.load()
        if s.busy && !LaunchStep.isLoadStep(s.step) {
            return
        }
        launchMark(step)
    }

    func launchDone() {
        // G2 全会话哨兵：加载完成不清标记，步骤推进
        // 到「会话中」——前台使用中进程终止（崩溃/
        // 被杀）时下次启动能留痕；正常退后台由
        // launchSuspend 清除，不误报。streak 与锚步
        // 一并清零（LCH-02 根治批：成功收尾 = 证据
        // 链断开，锚不残留）。
        LaunchSentinelStore.update {
            $0.streak = 0
            $0.streakStep = ""
        }
        launchMark(LaunchStep.session)
    }

    /// 场景标记（首页/编辑页/救援页出现时更新哨兵
    /// 步骤，崩溃留痕能定位到场景）。哨兵未置时不动。
    static func markScene(_ scene: String) {
        LaunchSentinelStore.update { s in
            guard s.busy else { return }
            s.step = scene
        }
    }

    /// 正常退后台：清哨兵（不算未收尾）。清标前
    /// 先把当前步名记为墓碑（LCH-02 根治批 F3，
    /// 与 launchResume 成保存/恢复对）：加载未完
    /// 即挂起、其后被后台回收时，下次判定凭墓碑
    /// 留痕（只记 warn、不计数，G2「退后台不误
    /// 报」守恒）；会话中挂起的墓碑为非加载步、
    /// 判定不消费、无痕。
    static func launchSuspend() {
        LaunchSentinelStore.update { s in
            s.suspendedStep = s.step
            s.busy = false
        }
    }

    /// 从后台回前台：续上哨兵（若已清）。步名恢
    /// 复挂起前步（LCH-02 根治批 F4）：加载中挂
    /// 起恢复回原加载步，在途 load 的步痕自然接
    /// 续、不再被伪造为「会话中」错分；无墓碑时
    /// 沿用「会话中」。恢复后清墓碑。
    static func launchResume() {
        LaunchSentinelStore.update { s in
            if !s.busy {
                s.busy = true
                s.step = s.suspendedStep.isEmpty
                    ? LaunchStep.session : s.suspendedStep
                s.suspendedStep = ""
            }
        }
    }

    func launchFailed() {
        LaunchSentinelStore.update { $0.busy = false }
    }

    /// S6：救援动作跨启动留痕（RescueView 各动作调
    /// 用）：写哨兵 lastRescueAction，下次启动 LAUNCH
    /// 行尾附 lastRescue=。R3 起同步给快照环打标
    /// （S5 折行面：下次启动 RESCUE log 行的来源）。
    static func recordRescueAction(_ action: String) {
        LaunchSentinelStore.update { s in
            s.lastRescueAction = action
            s.lastRescueAt = Date().timeIntervalSince1970
        }
        RescueLogStore.markAction(action)
    }

    /// 状态快照环记账（S5，R3；init 内判定后调）：
    /// 先折上次启动快照上的救援动作标（有动作才记
    /// RESCUE log 行，纯快照静默——对位 Web W8），
    /// 再追加本次启动的判定点快照（计数面开库后由
    /// load 成功段 updateLatest 补写）。只读文件元
    /// 数据，不开库。
    private func writeBootSnapshot() {
        let drained = RescueLogStore.drainActionMarks()
        if !drained.actions.isEmpty {
            let last = drained.snap
            let desc = last.map {
                "mode=\($0.bootMode) db=\($0.dbBytes) "
                + "memos="
                + ($0.memoCount.map(String.init) ?? "-")
            } ?? "-"
            DiagLog.shared.log(.info,
                "RESCUE log actions="
                + drained.actions.joined(separator: ",")
                + " lastSnap=\(desc)")
        }
        DiagLog.shared.loadIfNeeded()
        let fm = FileManager.default
        let dbPath = storeDir + "/moment.db"
        let dbBytes = ((try? fm.attributesOfItem(
            atPath: dbPath))?[.size] as? NSNumber)?
            .int64Value ?? -1
        let fsAttrs = try? fm.attributesOfFileSystem(
            forPath: NSHomeDirectory())
        let diskFree = (fsAttrs?[.systemFreeSize]
            as? NSNumber)?.int64Value ?? -1
        let info = Bundle.main.infoDictionary
        let ver = (info?["CFBundleShortVersionString"]
            as? String ?? "?")
            + " (" + (info?["CFBundleVersion"]
                      as? String ?? "?") + ")"
        var mode = "normal"
        if case .safe = bootMode { mode = "safe" }
        RescueLogStore.append(RescueSnapshot(
            ts: Date().timeIntervalSince1970,
            appVersion: ver,
            systemVersion: ProcessInfo.processInfo
                .operatingSystemVersionString,
            prevStep: prevLaunchStep,
            streak: prevLaunchStreak,
            streakStep: prevLaunchStreakStep,
            bootMode: mode,
            dbBytes: dbBytes,
            diagToday: DiagLog.shared.today.count,
            diagArchives: DiagLog.shared.archives.count,
            diskFreeBytes: diskFree))
    }

    // ── 只读门面（S4，R2）──────────────────────
    // 只读态全部写入口首行经此拦截：记 READONLY
    // 行（同 kind 进程内只记一行）+ notice 告知，
    // 返回 true = 已拦截、调用方立即收手。写入口
    // 全集：persist / persistDeletionMark /
    // softRemove / restorePendingDeletion /
    // undoDeletion / commitPendingDeletion
    // （kind=persist|delete）、种子（seed）、
    // putAttachment / setAvatar（attach）、导入
    // （import）。reload 再水化只登记不写，不经
    // 此（feat_recycle_bin：两态模型无启动真
    // 删，只读态同登记进回收集）。
    func writeBlocked(_ kind: String) -> Bool {
        guard isReadOnly else { return false }
        DiagLog.shared.logOnce(
            "readonly-block-\(kind)", .warn,
            "READONLY write-blocked kind=\(kind) src=library-readonly")
        let text = Lang.t("rescue.readonly_write_blocked")
        if Thread.isMainThread {
            notice = text
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.notice = text
            }
        }
        return true
    }

    /// 只读态编辑入口守卫（救援完整性批，P2-5 用
    /// 户裁定落码）：UI 进编辑页的两条漏斗
    /// （ListView 的 openMemo / createAndOpen）在只
    /// 读态首行经此拦截——记行 + notice（文案与只
    /// 读横幅同源 rescue.readonly_banner），返回
    /// true = 已拦截、入口立即收手。消除「能进编
    /// 辑页打字、persist 时才被 writeBlocked 拦下、
    /// 编辑成果当场丢失」；门面拒写仍是最终兜底。
    func readonlyEntryBlocked(_ kind: String) -> Bool {
        guard isReadOnly else { return false }
        DiagLog.shared.logOnce(
            "readonly-entry-\(kind)", .warn,
            "READONLY entry-blocked kind=\(kind) src=library-readonly")
        let text = Lang.t("rescue.readonly_banner")
        if Thread.isMainThread {
            notice = text
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.notice = text
            }
        }
        return true
    }

    /// 只读打开资料库（S4；RescueView 动作 3 调
    /// 用，动作记行在 RescueView 侧）：先直开只读
    /// 句柄，失败回退副本模式——db 三件套拷到 tmp
    /// 救援目录后以可写方式打开副本、门面按只读
    /// 对待（源库零触碰、副本可弃）。成功后进
    /// ListView 只读态（bootMode 切 .normal），退
    /// 出唯一路径 = 横幅回安全模式页点正常启动。
    func enterReadOnly() -> Bool {
        if case .safe(_, _, let source) = bootMode {
            rescueReturnSource = source
        }
        if openMode == .readOnlyCopy {
            removeReadOnlyCopyDir()
        }
        let dbPath = storeDir + "/moment.db"
        do {
            let ro = try MomentLibrary.openReadonly(
                path: dbPath)
            lib = ro
            openMode = .readOnly
            try reload(lib: ro)
            finishEnterReadOnly(mode: "direct")
            return true
        } catch {
            DiagLog.shared.log(.warn,
                "RESCUE readonly direct failed: \(error) src=rescue")
        }
        do {
            let dir = readOnlyCopyDir()
            let fm = FileManager.default
            try? fm.removeItem(atPath: dir)
            try fm.createDirectory(
                atPath: dir, withIntermediateDirectories: true)
            for suffix in ["", "-wal", "-shm"] {
                let src = dbPath + suffix
                if fm.fileExists(atPath: src) {
                    try fm.copyItem(
                        atPath: src,
                        toPath: dir + "/moment.db" + suffix)
                }
            }
            let cp = try MomentLibrary.open(
                path: dir + "/moment.db")
            lib = cp
            openMode = .readOnlyCopy
            try reload(lib: cp)
            finishEnterReadOnly(mode: "copy")
            return true
        } catch {
            DiagLog.shared.log(.error,
                "RESCUE readonly open fail err=\(error)")
            lib = nil
            openMode = .none
            return false
        }
    }

    private func finishEnterReadOnly(mode: String) {
        didLoad = true
        DiagLog.shared.log(.info,
            "RESCUE readonly open ok mode=\(mode)")
        DiagLog.shared.log(.info, "RESCUE exit to=readonly")
        bootMode = .normal
    }

    /// 只读副本目录名单点（救援完整性批）：救援页
    /// 清缓存须按此名跳过该目录（P2-4），名字只许
    /// 在此定义、消费方引用常量不散写字面。
    static let readOnlyCopyDirName = "moment-rescue-ro"

    /// 只读副本目录（tmp 域；退出/重进时可删）。
    private func readOnlyCopyDir() -> String {
        FileManager.default.temporaryDirectory
            .appendingPathComponent(
                Self.readOnlyCopyDirName).path
    }

    private func removeReadOnlyCopyDir() {
        try? FileManager.default.removeItem(
            atPath: readOnlyCopyDir())
    }

    /// 横幅「进入救援」：回安全模式页（只读句柄
    /// 保留打开——救援页 ZIP 动作可继续用它导
    /// 出；正常启动时由 prepareNormalStart 复位）。
    func exitReadOnlyToRescue() {
        bootMode = .safe(streak: prevLaunchStreak,
                         step: prevLaunchStep,
                         source: rescueReturnSource)
    }

    /// 尝试正常启动前复位（RescueView.tryNormal
    /// 调用）：只读句柄关停、副本清掉、列表与待删
    /// 集清空——ListView 重建后 onAppear 以空列表
    /// 触发常规 load()。非只读态无操作。
    func prepareNormalStart() {
        guard isReadOnly else { return }
        if openMode == .readOnlyCopy {
            removeReadOnlyCopyDir()
        }
        lib = nil
        openMode = .none
        didLoad = false
        dismissUndoToast()
        pendingDeletions.removeAll()
        memos = []
        touchMemos()
    }

    // ── 看门狗（S8，R3）────────────────────────
    // 只管「活着但挂住」：Library.init 末尾恒 arm
    // （救援完整性批前移，P2-2——独立于任何视图出
    // 现，根视图构建期挂死亦有覆盖）、load() 起点
    // 调用只作续期（armWatchdog 自带取消旧项）；
    // didLoad（成功/失败两路）即取消；进程已死由
    // S2 哨兵在下次启动管。OPS 可点名禁用本步（热
    // 修面：浮条自身异常时远程关停，步名
    // OpsStep.watchdog 已在 MomentOps 登记）。
    func armWatchdog() {
        watchdogWork?.cancel()
        watchdogWork = nil
        watchdogRecheckWork?.cancel()
        watchdogRecheckWork = nil
        watchdogGen += 1
        let gen = watchdogGen
        // 布防时前台事实落账：后台启动布防时不
        // 在前台（since=nil），回前台钩子置位；
        // 前台布防且 since 未置时以布防时刻起算。
        if UIApplication.shared.applicationState
            == .active,
           watchdogForegroundSince == nil {
            watchdogForegroundSince =
                CFAbsoluteTimeGetCurrent()
        }
        // 后台启动首布防：scenePhase 初值即后台、
        // onChange 不触发，挂起起点在此落账（约
        // 等于进程起算），前台累计自回前台起算。
        if UIApplication.shared.applicationState
            != .active,
           suspendStartUptime == nil,
           watchdogForegroundSince == nil {
            suspendStartUptime = ProcessInfo
                .processInfo.systemUptime
        }
        guard !bootIsSafe else { return }
        if OpsDirectives.cached().isDisabled(
            OpsStep.watchdog) {
            DiagLog.shared.logOnce(
                "ops-skip-watchdog", .info,
                "OPS skip step= src=ops" + OpsStep.watchdog)
            return
        }
        let work = DispatchWorkItem { [weak self] in
            guard let self, !self.didLoad,
                  !self.bootIsSafe,
                  gen == self.watchdogGen else { return }
            let step = LaunchSentinelStore.load().step
            // 两段式（fix_image_first_entry_
            // flash）：首响只记 pending + 宽限复
            // 查——进程被系统挂起（后台启动/启
            // 动即切后台）时墙钟期限在挂起中流
            // 逝、回前台排队首拍即「逾期」，而加
            // 载随即数百 ms 内走完（0.9.75 真机
            // 实证：逾期响与 SEED/BOOT/SMOKE 同
            // 在回前台 250ms 窗内）——直接置位
            // 出浮条是假阳性。真前台挂死在宽限
            // 后仍未 didLoad、复查才正式响
            // （fired 行格式不变）；前台计时另
            // 由 scenePhase 钩子停/续（见
            // watchdogSceneSuspended/Resumed）。
            DiagLog.shared.log(.warn,
                "RESCUE watchdog pending step="
                + (step.isEmpty ? "-" : step))
            // 复查执行体收口 scheduleWatchdog-
            // Recheck 单点（前台感知裁决同点）。
            self.scheduleWatchdogRecheck(gen: gen)
        }
        watchdogWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + Self.watchdogSeconds,
            execute: work)
    }

    /// 宽限复查排程（线 W）：执行时经前台感知
    /// 裁决单点——宽限未满（挂起流逝不算）重
    /// 排剩余宽限并记 deferred 行，前台真挂死
    /// 宽限满才正式响；回前台钩子重布防同代际
    /// 取消本项，两路任一先行结论一致。
    func scheduleWatchdogRecheck(
        gen: Int,
        delay: Double? = nil) {
        let recheck = DispatchWorkItem {
            [weak self] in
            guard let self else { return }
            // 前台自愈：回前台钩子未及置位而进程
            // 已在前台时以此刻起算宽限（不误响、
            // 不漏响）。
            if self.watchdogForegroundSince == nil,
               UIApplication.shared
                   .applicationState == .active {
                self.watchdogForegroundSince =
                    CFAbsoluteTimeGetCurrent()
            }
            let now = CFAbsoluteTimeGetCurrent()
            switch Self.watchdogRecheckDecision(
                didLoad: self.didLoad,
                bootIsSafe: self.bootIsSafe,
                genOK: gen == self.watchdogGen,
                foregroundSince:
                    self.watchdogForegroundSince,
                now: now,
                grace: Self.watchdogGraceSeconds) {
            case .drop:
                return
            case .reschedule(let after):
                DiagLog.shared.logOnce(
                    "watchdog-recheck-deferred-\(gen)",
                    .info,
                    "RESCUE watchdog recheck "
                    + "deferred fg="
                    + (self.watchdogForegroundSince
                        .map {
                            "\(Int(now - $0))"
                        } ?? "-")
                    + " after=\(String(format: "%.1f", after)) src=watchdog")
                self.scheduleWatchdogRecheck(
                    gen: gen, delay: after)
            case .fire:
                let step2 = LaunchSentinelStore
                    .load().step
                DiagLog.shared.log(.error,
                    "RESCUE watchdog fired step="
                    + (step2.isEmpty ? "-" : step2))
                self.watchdogFired = true
            }
        }
        watchdogRecheckWork = recheck
        DispatchQueue.main.asyncAfter(
            deadline: .now()
                + max(0.1, delay
                    ?? Self.watchdogGraceSeconds),
            execute: recheck)
    }

    func cancelWatchdog() {
        watchdogWork?.cancel()
        watchdogWork = nil
        watchdogRecheckWork?.cancel()
        watchdogRecheckWork = nil
    }

    /// 看门狗前台计时（fix_image_first_entry_
    /// flash）：退后台取消待响——挂起期墙钟流
    /// 逝不计入「前台挂死」窗；回前台未 didLoad
    /// 时重布防满窗。与 launchSuspend/launch-
    /// Resume 同点调用（根视图 scenePhase）。
    /// 已 fired 的浮条自撤仍走 dismissWatchdog
    /// 旧路、本钩子不碰。
    func watchdogSceneSuspended() {
        watchdogWork?.cancel()
        watchdogWork = nil
        watchdogRecheckWork?.cancel()
        watchdogRecheckWork = nil
        watchdogGen += 1
        // 前台账（线 W）：挂起起点落账（重复挂
        // 起不重记），前台时刻清零——复查宽限
        // 自下次回前台重计。
        watchdogForegroundSince = nil
        if suspendStartUptime == nil {
            suspendStartUptime = ProcessInfo
                .processInfo.systemUptime
        }
    }

    func watchdogSceneResumed() {
        // 前台账（线 W）：挂起跨度入累计、回前
        // 台时刻置位（复查宽限自此起算）；计时
        // 账与看门狗布防同点但不随 didLoad 门
        // 控（首帧量测在 didLoad 前亦须剔挂起）。
        if let start = suspendStartUptime {
            suspendedAccumMs += Int(
                (ProcessInfo.processInfo
                    .systemUptime - start) * 1000)
            suspendStartUptime = nil
        }
        watchdogForegroundSince =
            CFAbsoluteTimeGetCurrent()
        guard !didLoad, !bootIsSafe else { return }
        armWatchdog()
    }

    /// 应用晚到就绪（didLoad 变真）时浮条自撤
    /// （根视图 onChange 调用，对位 Web 轮询自撤）。
    func dismissWatchdog() {
        if watchdogFired { watchdogFired = false }
    }

    /// 浮条「进入救援」：切安全模式页（来源标
    /// watchdog，RESCUE enter 行在此补记——判定点
    /// 的同名行只覆盖启动判定来源）。
    func enterRescueFromWatchdog() {
        watchdogFired = false
        let step = LaunchSentinelStore.load().step
        bootMode = .safe(streak: prevLaunchStreak,
                         step: step,
                         source: "watchdog")
        DiagLog.shared.log(.error,
            "RESCUE enter streak=\(prevLaunchStreak) "
            + "step=\(step.isEmpty ? "-" : step) "
            + "src=watchdog")
    }

    /// 手动进入救援（救援完整性批，P2-3）：Diag 页
    /// 入口调用——正常模式的手动通道，与 Web
    /// ?rescue=1 等价（App 能跑但劣化时用户可达救
    /// 援页，不必等 streak 攒满）。机制与看门狗入
    /// 口同：直接切 bootMode、根分流即时呈现
    /// RescueView；不写哨兵、不动数据。RESCUE
    /// enter 行在此补记（src=manual）。
    func enterRescueManually() {
        let step = LaunchSentinelStore.load().step
        bootMode = .safe(streak: prevLaunchStreak,
                         step: step,
                         source: "manual")
        DiagLog.shared.log(.error,
            "RESCUE enter streak=\(prevLaunchStreak) "
            + "step=\(step.isEmpty ? "-" : step) "
            + "src=manual")
    }

    /// 上次启动判定（S2，init 内同步执行）：停在加
    /// 载步 = 启动期死亡，streak 按锚步落盘（LCH-02
    /// 根治批：同一步复现才递增、异步换锚重计）；
    /// ≥2 进安全模式、≥3 沿用 notice、==1 本次成功
    /// 后提示一次。停在会话/场景/首帧步 = 前台终
    /// 止，warn 留痕不计数、永不触发安全模式。
    /// busy 已清但墓碑停在加载步 = 加载未完即挂起
    /// 后被回收，只留痕不计数（同批 F3）。判定同时读热更
    /// 新指令缓存（S13）：forceSafeMode 在位直接进
    /// 安全模式（来源标 ops）。第三路读桥布防一次
    /// 性标记（M2 §7.3）：判定点无条件消费恰一次，
    /// 前两路未定 safe 时由它定源（来源标
    /// bridge）。三路互不覆盖、任一成立即 safe。
    /// LAUNCH 行在此记（行文沿旧格式 + 附
    /// lastRescue）。
    private func judgePreviousLaunch() {
        bootAppliedOps = OpsDirectives.cached()
        // 桥运维命令合并（M3c，方案 §6.2b 消费
        // 点前移）：启动判定读合并指令（源头缓
        // 存 ∪ 未到期桥命令，合并单点在
        // BridgeOpsCommandStore.merged，只能收
        // 紧）；在位即记消费账 + LAUNCH 摘要行
        // （与 lastRescue 并列可查）。命令文件
        // 已在本地时断网照样生效，无网络依赖。
        if let bcmd = BridgeOpsCommandStore
            .noteAppliedAtLaunch() {
            bootAppliedOps = BridgeOpsCommandStore
                .merged(bootAppliedOps, bcmd)
            DiagLog.shared.log(.info,
                "LAUNCH bridgeOps=\(bcmd.commandId)")
        }
        var s = LaunchSentinelStore.load()
        if s.busy {
            let prevStep = s.step.isEmpty ? "?" : s.step
            let rescueSuffix = s.lastRescueAction.isEmpty
                ? "" : " lastRescue=\(s.lastRescueAction)"
            if LaunchStep.isLoadStep(prevStep) {
                // streak 同一步锚定（LCH-02 根治批
                // F1）：计数语义是「同一步确定性死
                // 亡循环」，故同一步复现才递增；停
                // 步与锚步不同 = 换锚重计为 1，旧锚
                // 证据作废——跨步散射的外部终止
                // （强杀/jetsam 各一）不再合并凑满
                // 阈值。落盘经串行 update（救援完整
                // 性批，§5.2 c；判定在 init 同步段、
                // 无并发写者，此处与全批同口径）。
                let sameStep = prevStep == s.streakStep
                let newStreak = sameStep
                    ? s.streak + 1 : 1
                LaunchSentinelStore.update {
                    $0.streak = newStreak
                    $0.streakStep = prevStep
                }
                prevLaunchStep = prevStep
                prevLaunchStreak = newStreak
                prevLaunchStreakStep = prevStep
                DiagLog.shared.log(.error,
                    "LAUNCH 上次启动未完成（停在步骤："
                    + "\(prevStep)），"
                    + (sameStep
                        ? "同一步连续第 \(newStreak) 次"
                        : "锚步变更、本步第 1 次")
                    + rescueSuffix
                    + "（注：同一步内强杀/系统回收与"
                    + "崩溃不可分，平台事实）")
                if newStreak >= 3 {
                    notice = Lang.tf(
                        "notice.launch_streak",
                        ["n": "\(newStreak)"])
                }
                if newStreak == 1 {
                    launchOnceNoticePending = true
                }
                if newStreak >= 2 {
                    bootMode = .safe(streak: newStreak,
                                     step: prevStep,
                                     source: "streak")
                }
            } else {
                DiagLog.shared.log(.warn,
                    "LAUNCH 上次会话未正常收尾（停在："
                    + "\(prevStep)），疑似前台崩溃或被系统终止"
                    + rescueSuffix)
            }
        } else if !s.suspendedStep.isEmpty,
                  LaunchStep.isLoadStep(s.suspendedStep) {
            // 墓碑留痕（LCH-02 根治批 F3）：上次加
            // 载未完即退后台、其后未回前台收尾
            // （挂起后被系统回收或直接冷启）——只
            // 记 warn 留痕并清墓碑，不计数、不定
            // bootMode：后台回收不是死亡证据（升
            // 级计数会反向制造误报面）。busy 在位
            // 时不走此支（resume 已清墓碑或已被
            // launchMark 链覆盖，防重复记行）。
            DiagLog.shared.log(.warn,
                "LAUNCH 上次加载未完成即退后台（停在："
                + "\(s.suspendedStep)），其后未回前台收尾"
                + "——后台回收不计数")
            LaunchSentinelStore.update {
                $0.suspendedStep = ""
            }
        }
        if bootMode == .normal,
           bootAppliedOps.forceSafeMode {
            bootMode = .safe(streak: prevLaunchStreak,
                             step: prevLaunchStep,
                             source: "ops")
        }
        // 第三路（桥布防，M2 §7.3 接线批）：diag
        // 域一次性标记——判定点无条件消费恰一次
        // （take 取走即清、随后转审计留痕），防
        // 「布防→进安全→尝试正常→下次启动被旧标
        // 记拽回」的循环布防；仅当前两路未定
        // safe 时由布防定源，已 safe 时只消费不
        // 改源（效果已达、标记不跨启动残留）。
        // 与 OPS forceSafeMode 分工：源头指令持
        // 续型（每启必读、改源头才放松），桥布防
        // 一次型（消费即清），互不覆盖。
        if let arm = BridgeSafeModeArmStore.take() {
            let applied = bootMode == .normal
            if applied {
                bootMode = .safe(
                    streak: prevLaunchStreak,
                    step: prevLaunchStep,
                    source: "bridge")
            }
            let auditOk = BridgeSafeModeArmStore
                .recordAudit(arm, applied: applied)
            DiagLog.shared.log(.info,
                "RESCUE arm consumed id="
                + "\(arm.commandId) applied="
                + (applied ? "1" : "0"))
            DiagLog.shared.log(.info,
                "RESCUE arm cleared id="
                + "\(arm.commandId) audit="
                + (auditOk ? "1" : "0") + " src=library-rescue")
        }
        if case .safe(let n, let step, let source)
            = bootMode {
            DiagLog.shared.log(.error,
                "RESCUE enter streak=\(n) "
                + "step=\(step.isEmpty ? "-" : step) "
                + "src=\(source)")
        }
    }

    static let seedMemos: [String] = [
        """
        {"id":"guide","title":"使用指南","pinned":true,
         "createdAt":"2026-11-30T00:00:00.000Z",
         "updatedAt":"2026-11-30T00:00:00.000Z",
         "doc":[
          {"id":"g1","type":"paragraph",
           "children":[{"text":"欢迎来到此刻","bold":true}]},
          {"id":"g2","type":"paragraph",
           "children":[{"text":"这篇指南可以边看边试，下面的操作都能直接在本篇上练，试完删掉也没关系。所有修改自动保存，数据只存在这台设备上。","bold":true}]},
          {"id":"g3","type":"paragraph",
           "children":[{"text":"写字与排版","bold":true}]},
          {"id":"g4","type":"paragraph",
           "children":[{"text":"- [ ] 试一试：点开任意一篇，用拼音打一行字"}]},
          {"id":"g5","type":"paragraph",
           "children":[{"text":"在空段落输入 / ，可以插入标题、待办、图片、音乐卡片等各种块；长按卡片块约半秒把它拾起，拖到目标位置放下即可排序。文本块长按是选择文字，删除文本块用键盘退格。","bold":true}]},
          {"id":"g6","type":"paragraph",
           "children":[{"text":"撤销与重做","bold":true}]},
          {"id":"g7","type":"paragraph",
           "children":[{"text":"三指左右滑动可以撤销和重做，三指点按会呼出顶部的快捷条（撤销、剪切、复制、粘贴、重做）；重做后光标会回到文字末尾。","bold":true}]},
          {"id":"g8","type":"paragraph",
           "children":[{"text":"图片与卡片","bold":true}]},
          {"id":"g9","type":"paragraph",
           "children":[{"text":"给卡片添加图片，要先长按卡片进入编辑态，再点按添加（防误触）；空卡片上会提示「长按编辑添加」。点开图片进入图片页，双击或双指捏合可以缩放查看，GIF 会自动播放。","bold":true}]},
          {"id":"g16","type":"paragraph",
           "children":[{"text":"- [ ] 试一试：长按任意一张图片卡进入编辑态，再点按它添加一张图片；标题旁的头像也是先长按进入编辑态、再点按更换"}]},
          {"id":"g10","type":"paragraph",
           "children":[{"text":"删除与回收页","bold":true}]},
          {"id":"g11","type":"paragraph",
           "children":[{"text":"删掉的笔记先进回收页（设置 → 回收页），不会马上消失：可以恢复，确认不要了再彻底删除，彻底删除会连同不再被任何笔记引用的附件一起回收。刚删完时点屏幕底部提示里的「撤销」，也能立刻找回。","bold":true}]},
          {"id":"g12","type":"paragraph",
           "children":[{"text":"在回收页点右上角的编辑按钮进入多选，可以勾选多篇一起恢复或彻底删除，也可以用左上角的全选一次全勾上。","bold":true}]},
          {"id":"g13","type":"paragraph",
           "children":[{"text":"首页与设置","bold":true}]},
          {"id":"g14","type":"paragraph",
           "children":[{"text":"- [ ] 试一试：长按首页头像进入编辑态，再点按头像，给自己换一张头像"}]},
          {"id":"g15","type":"paragraph",
           "children":[{"text":"首页按日期分组，点顶部的搜索胶囊可以按标题和正文搜索。设置里可以调文字大小（默认跟随系统，也可以在 App 内选档）和语言；到「备份」里导出 ZIP，换设备时导入即可恢复。宽屏下打开编辑页菜单里的双栏开关，左右两栏可以各自独立编辑和滚动。","bold":true}]},
          {"id":"g17","type":"paragraph",
           "children":[{"text":"- [ ] 试一试：长按列表里任意一篇备忘进入多选，勾选几篇一起导出或删除"}]}]}
        """,
    ]
}

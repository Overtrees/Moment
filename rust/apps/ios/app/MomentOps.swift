// Moment 热更新指令通道（S13，0.9.45）：运维指令
// （白名单两字段）双源拉取/缓存/guard 查询
// （OpsStep / OpsDirectiveSet / OpsDirectives）。
// 规格见 docs/reports/plan_native_rescue.md S13；
// 本文件自 MomentApp.swift 拆出（拒绝上帝文件，
// 独立成文件），消费点（判定/跳步/救援页）在
// Library / DiagLog / RescueView。
import Foundation
import Combine

// ── 热更新指令通道（S13，用户 2026-11-27 新规）──
// 运维指令（白名单两字段）双源托管，救援壳/正常启
// 动后拉取落缓存，guard 点按 disableSteps 跳步、
// forceSafeMode 带回安全模式——极端问题（闪退类）
// 以热路径绕行解决，不靠重装新 ipa。核心步（开
// 库/读数据/解析/再水化）不设 guard、指令点名也
// 无效：热修面只辖非核心步，数据层永不被指令改
// 写。指令文件与 Diag 同隔离域（diag/ops-
// directives.json）。
enum OpsStep {
    /// 附件类型表刷新（LaunchStep.attachTypes 同名，
    /// 判图回落扩展名口径）。
    static let attachTypes = LaunchStep.attachTypes
    /// Diag 冻结合并写盘段（DiagLog.flushStructural
    /// Persist 辖区）。
    static let diagFreezePersist = "Diag冻结写盘"
    /// 天气自动刷新（ListView.onAppear 触发点）。
    static let weatherRefresh = "天气自动刷新"
    /// 公式预热：现无预热调用点（MathImageStore
    /// .entry 懒加载），步名先行登记——新增预热时
    /// 必须先查 isDisabled(本步名) 才许执行。
    static let mathPreheat = "公式预热"
    /// MCP 桥（M1）：指令点名禁用时桥不启动、不
    /// 分发（桥在热修面内；消费点在
    /// BridgeCoordinator.start 与设置页桥行）。
    static let bridge = "MCP桥"
    /// 启动看门狗（S8，R3）：指令点名禁用时 load
    /// 不 arm 看门狗（浮条自身异常时的远程关停
    /// 面；消费点在 Library.armWatchdog）。
    static let watchdog = "看门狗"
}

/// 双源拉取逐源结果（桥 ops_refresh 回读面）：成
/// 功来源（worker/github，全失败为空串）与逐源
/// 失败签名（<源>:net|http<码>|parse|url）。
struct OpsFetchOutcome {
    var successSource: String = ""
    var failures: [String] = []
}

/// 指令集（白名单解析产物）：只认 disableSteps 与
/// forceSafeMode 两字段，version 只记不判。解析走
/// JSONSerialization 逐字段类型核对——字段缺失/
/// 类型越界/未知字段一律忽略，整包坏损返回 nil
/// （消费侧当空指令）。
struct OpsDirectiveSet: Codable, Equatable {
    var version: Int = 1
    var disableSteps: [String] = []
    var forceSafeMode: Bool = false

    func isDisabled(_ step: String) -> Bool {
        disableSteps.contains(step)
    }
}

final class OpsDirectives: ObservableObject {
    static let shared = OpsDirectives()

    /// 端点双源（常量集中）：主 = Cloudflare
    /// Worker（no-store、改指令即时生效）；备 =
    /// GitHub Pages（CDN 缓存约 10 分钟，拉取带时
    /// 间戳参数绕）。第一个成功为准。
    static let endpointWorker =
        "https://moment-ops.overtrees.workers.dev/ops.json"
    static let endpointGithub =
        "https://overtrees.github.io/moment-ops/ops.json"

    @Published private(set) var current: OpsDirectiveSet
    /// 最近一次成功拉取的来源（worker/github），
    /// 未拉过为空串；缓存命中的摘要呈现走 current。
    @Published private(set) var lastSource: String = ""

    init() {
        current = Self.loadCache() ?? OpsDirectiveSet()
    }

    static var cachePath: String {
        DiagLog.diagDirPath() + "/ops-directives.json"
    }

    /// 缓存/网络共用白名单解析（纯函数、无副作用、
    /// 不记日志——DiagLog 的 guard 点反向调用它，
    /// 必须保持无环）。
    static func sanitize(_ data: Data)
        -> OpsDirectiveSet? {
        guard let obj = try? JSONSerialization
                .jsonObject(with: data)
                as? [String: Any] else { return nil }
        // 有效包判据（audit_full_20261129 E-12）：
        // 至少含一个已知键才算指令包——旧形态对
        // 任意合法 JSON 对象（含 {} 空对象/边缘层
        // 占位响应）都判成功停链，备源永不被试、
        // 救援指令可被一份空包静默吞掉。
        guard obj["version"] != nil
                || obj["disableSteps"] != nil
                || obj["forceSafeMode"] != nil
        else { return nil }
        var set = OpsDirectiveSet()
        if let v = obj["version"] as? Int {
            set.version = v
        }
        if let arr = obj["disableSteps"] as? [Any] {
            set.disableSteps = arr.compactMap {
                $0 as? String
            }
        }
        if let f = obj["forceSafeMode"] as? Bool {
            set.forceSafeMode = f
        }
        return set
    }

    static func loadCache() -> OpsDirectiveSet? {
        guard let data = try? Data(
                contentsOf: URL(fileURLWithPath: cachePath))
        else { return nil }
        return sanitize(data)
    }

    /// 同步读缓存（判定/guard 消费面）：无缓存或坏
    /// 损当空指令。
    static func cached() -> OpsDirectiveSet {
        loadCache() ?? OpsDirectiveSet()
    }

    /// 生效口径全述（S13 双轴收敛定案）：纯常量构
    /// 造、无状态无副作用，与 sanitize 同纪律。
    /// 启动判定轴（启动模式判定/看门狗 arm）恒下
    /// 次启动、以判定快照 bootApplied 为准；会话
    /// 消费轴（各步 guard/分发器紧缩/桥写面深查）
    /// 实时读 cached()，会话中刷新即生效——紧缩
    /// 立即、放松对已收紧的会话面同样实时，但启
    /// 动模式本身不在会话内翻转。桥步启动拦截以
    /// 下次桥启动为准、会话内靠深查面实时拦截，
    /// 故标 mixed；公式预热现无消费点，按其登记
    /// 口径（执行前必查 isDisabled、调用时求值）
    /// 标 immediate。桥两回报（ops_refresh /
    /// ops_get_effective）共用本构造、同名同形回
    /// effectiveScope——口径只有此处一处定义。
    static func effectiveScopeDict() -> [String: Any] {
        [
            "launchDecision": "next_launch",
            "stepGuards": "immediate",
            "dispatcherTightening": "immediate",
            "bridgeStartGate": "next_bridge_start",
            "steps": [
                OpsStep.attachTypes: "immediate",
                OpsStep.diagFreezePersist: "immediate",
                OpsStep.weatherRefresh: "immediate",
                OpsStep.mathPreheat: "immediate",
                OpsStep.bridge: "mixed",
                OpsStep.watchdog: "next_launch",
            ],
        ]
    }

    /// 正常模式 didLoad 后后台刷新一次：落缓存即
    /// 按双轴生效（全述见 effectiveScopeDict）——
    /// 会话消费轴实时读缓存、本次会话内即兑现；
    /// 启动判定轴以下次启动的判定快照为准。
    static func refreshInBackground() {
        shared.fetch()
    }

    /// 双源顺序拉取：主源失败（网络错/非 200/解
    /// 析失败）落备源，全失败记 warn（logOnce）。
    /// 成功落缓存 + 更新 current + 记 fetched 行。
    func fetch(completion: (() -> Void)? = nil) {
        fetchFrom(index: 0, outcome: OpsFetchOutcome()) {
            _ in completion?()
        }
    }

    /// 桥 ops_refresh 专用：与 fetch 同一条双源链，
    /// 但把逐源结果带回（成功来源/失败签名），供
    /// 三层回读对账；fetch 本身行为不变。
    func fetchWithOutcome(
        completion: @escaping (OpsFetchOutcome) -> Void) {
        fetchFrom(index: 0, outcome: OpsFetchOutcome(),
                  completion: completion)
    }

    private func fetchFrom(
        index: Int, outcome: OpsFetchOutcome,
        completion: @escaping (OpsFetchOutcome) -> Void) {
        let sources: [(String, String)] = [
            ("worker", Self.endpointWorker),
            ("github", Self.endpointGithub),
        ]
        guard index < sources.count else {
            DiagLog.shared.logOnce(
                "ops-fetch-fail", .warn,
                "OPS directives fetch failed src=ops")
            completion(outcome)
            return
        }
        let (src, base) = sources[index]
        let stamp = Int(Date().timeIntervalSince1970)
        guard let url = URL(
            string: base + "?t=\(stamp)") else {
            var o = outcome
            o.failures.append("\(src):url")
            fetchFrom(index: index + 1, outcome: o,
                      completion: completion)
            return
        }
        var req = URLRequest(url: url)
        req.timeoutInterval = 6
        URLSession.shared.dataTask(
            with: req) { [weak self] data, resp, _ in
            let status = (resp as? HTTPURLResponse)?
                .statusCode ?? 0
            let okStatus = status == 200
            if let data, okStatus,
               let set = Self.sanitize(data) {
                if let encoded = try? JSONEncoder()
                    .encode(set) {
                    try? encoded.write(
                        to: URL(fileURLWithPath:
                                Self.cachePath),
                        options: .atomic)
                }
                DispatchQueue.main.async {
                    self?.current = set
                    self?.lastSource = src
                }
                DiagLog.shared.log(.trace,
                    "OPS directives fetched src=\(src) "
                    + "steps=\(set.disableSteps.count) "
                    + "forceSafe="
                    + (set.forceSafeMode ? "1" : "0"))
                var o = outcome
                o.successSource = src
                completion(o)
            } else {
                var o = outcome
                let reason = data == nil ? "net"
                    : (!okStatus ? "http\(status)" : "parse")
                o.failures.append("\(src):\(reason)")
                self?.fetchFrom(index: index + 1,
                                outcome: o,
                                completion: completion)
            }
        }.resume()
    }
}

#if canImport(BackgroundTasks)
import BackgroundTasks
#endif

// ── BGAppRefresh 兜底补读（2026-12-30 等价
// 调研推荐1）──
// 调用触发+60s 尾驻+离线队列维持，叠加系统
// 机会窗补读——无调用不挂岛面口径不变，后台
// 常连缺口以机会窗部分等价：窗内连桥拉队列
// （中继在 welcome 后自动下发排队调用、顺序
// 与去重认中继既有口径，本面不另造队列）、
// diag 异常拍冲发中继（diag.stream 既有聚合
// 环）、续排下一窗。窗长系统给约 30s，本面
// 自限 25s 有界收口，过期 expirationHandler
// 恰一次收尾。fetch+processing 后台模式与
// BGTaskSchedulerPermittedIdentifiers 双前缀
// 既有声明（Info.plist），本面零新增声明。
// 诚实口径：机会窗由系统按使用习惯调度、不
// 保证周期，补读是兜底非实时常连全量等价。

enum MomentBgRefresh {
    /// 窗内自限时长（秒）：系统窗约 30s，留
    /// 收口余量不贴边。
    static let windowBudget: TimeInterval = 25
    /// 连上后队列排空判稳时长：pending=0 且
    /// 持续此长无新下发即收口。
    static let drainStable: TimeInterval = 2

    #if canImport(BackgroundTasks)
    /// refresh handler 单点（LiveOps 注册面转
    /// 发）：续排下一窗先行（本窗被杀下一窗仍
    /// 在册），再窗内补读。
    static func handle(task: BGAppRefreshTask) {
        MomentLiveOps.scheduleBackgroundTasks()
        let session = Session(task: task)
        task.expirationHandler = {
            session.finish(success: false,
                           reason: "expired")
        }
        session.begin()
    }
    #endif

    /// 补读会话：恰一次 setTaskCompleted
    /// （正常收口/自限超时/系统过期三路同门）。
    private final class Session {
        #if canImport(BackgroundTasks)
        private let task: BGAppRefreshTask
        #endif
        private var finished = false
        private var poll: Timer?
        private var connectedAt: Date?
        private var drainSince: Date?
        private let deadline = Date()
            .addingTimeInterval(windowBudget)

        #if canImport(BackgroundTasks)
        init(task: BGAppRefreshTask) {
            self.task = task
        }
        #endif

        func begin() {
            DispatchQueue.main.async { [self] in
                DiagLog.shared.log(.info,
                    "OPS bg-refresh wake "
                    + "src=bg-refresh")
                OpsDirectives.refreshInBackground()
                let bridge = BridgeCoordinator.shared
                // 桥未启用/未配对/OPS 禁用：无队列
                // 可拉，diag 冲发亦无订阅面，即刻
                // 收口不占窗。
                guard bridge.enabled, bridge.isPaired,
                      !bridge.opsDisabled else {
                    finish(success: true,
                           reason: "bridge-off")
                    return
                }
                if bridge.linkState != "connected" {
                    bridge.connectNow(
                        reason: "bg-refresh")
                }
                poll = Timer.scheduledTimer(
                    withTimeInterval: 0.5,
                    repeats: true) { [weak self] _ in
                    self?.tick()
                }
            }
        }

        private func tick() {
            let bridge = BridgeCoordinator.shared
            let now = Date()
            if bridge.linkState == "connected" {
                if connectedAt == nil {
                    connectedAt = now
                    // diag 异常拍上报中继：聚合环
                    // 待发批次即刻冲发（不等 2s
                    // 去抖），事件队列同冲。
                    BridgeEventHub.shared
                        .flushDiagNow()
                    BridgeEventHub.shared.flush()
                }
                // 队列排空判据：中继 queue_status
                // pending=0 持续 drainStable；
                // 无 queue_status 回报（队列空时
                // 中继可不发）认连上后同长静默。
                let pending =
                    bridge.queueStatus?.pending ?? 0
                if pending == 0 {
                    if drainSince == nil {
                        drainSince = now
                    } else if now.timeIntervalSince(
                        drainSince!) >= drainStable {
                        finish(success: true,
                               reason: "drained")
                        return
                    }
                } else {
                    drainSince = nil
                }
            }
            if now >= deadline {
                finish(success: connectedAt != nil,
                       reason: connectedAt != nil
                           ? "budget" : "no-connect")
            }
        }

        func finish(success: Bool, reason: String) {
            DispatchQueue.main.async { [self] in
                guard !finished else { return }
                finished = true
                poll?.invalidate()
                poll = nil
                let pending = BridgeCoordinator.shared
                    .queueStatus?.pending ?? -1
                DiagLog.shared.log(.info,
                    "OPS bg-refresh done ok="
                    + "\(success ? 1 : 0) "
                    + "reason=\(reason) "
                    + "pending=\(pending) "
                    + "src=bg-refresh")
                #if canImport(BackgroundTasks)
                task.setTaskCompleted(
                    success: success)
                #endif
            }
        }
    }
}

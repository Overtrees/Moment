import Foundation

// ── 桥实况调度纯核心（fix_live_activity_scheduling）──
// 桥实况（kind=bridge）的起落只由「实际桥工作」
// 驱动，与连接/心跳/重连/前后台完全解耦（用户
// 2026-11-30 规格：只在有实际调用时出现、停止
// 调用后 5–10 秒内自动消失、无调用不在线、有
// 实际调用到达时唤醒、调用期间作后台保活增
// 强）。旧口径以连接态族（connected/connecting/
// backoff）长驻起条——桥开启配对即恒连接，活动
// 事实常驻，与本规格正相反，整组退役。
//
// 本核心是纯状态机：时间由调用方注入、命令由
// MomentLiveOps 壳层执行（ActivityKit 起/更/止
// + Diag），壳层不自设第二判据。工作区间三源
// 同入、都只是 workBegan/workEnded 的一对计数：
//   ① 分发器同步调用（dispatch 入口 → done 唯
//      一出口漏斗，含异步工具的在飞期）；
//   ② 场景引擎异步 run（begin/续跑受理 →
//      releaseClaim 收敛）；
//   ③ UITest 作业（run 受理 → finish 收尾）。
// 调用间短间隙的合并由静默窗承担：workEnded 只
// 记账不收口，收口由 tick 在窗到期时下达——突发
// 调用串不闪烁重建。
//
// 按次呈现（2026-12-30 用户定版）：桥任务按次
// 显示本次处理进度细节（已完成/已发起计数）+
// 完成态提示，完成不挂着——在飞归零即完成态、
// 静默窗到期消退；下次桥任务发出同理重新调起
// 显示（窗内到达则同条转回进行中、计数续增）。
// 待命保活会话不作呈现条（呈现只认实际任务）。

/// 调度命令（壳层执行面）：start 恰一次于首个
/// 工作到达；refresh 为活跃期后续工作（步进刷
/// 新、不重建）；end 带原因恰一次于收口。
enum BridgeLiveCommand: Equatable {
    case none
    case start(trigger: String)
    case refresh(label: String)
    case end(reason: BridgeLiveEndReason)
}

/// 结束原因（Diag `BRIDGE live end reason=` 口
/// 径）：idleTimeout = 末次工作结束后静默窗到
/// 期；sessionEnd = 桥会话终局（关桥/未配对/
/// 吊销/OPS 禁用）即刻收口。sweep（启动清扫遗
/// 留）不经调度器、由壳层直执并以同行式记账。
enum BridgeLiveEndReason: String {
    case idleTimeout = "idle-timeout"
    case sessionEnd = "session-end"
}

struct BridgeLiveScheduler {
    /// 静默窗（秒）：末次工作结束后无新工作即
    /// 收口。用户口径 5–10s 取下限 5——取值单
    /// 点，改值只改此处（壳层 tick 周期 1s，实
    /// 际消失时延约 5–6s + 系统呈现拍，恒在
    /// 用户区间内）。
    static let idleTimeout: TimeInterval = 5

    /// 活动应然在位（壳层据此持有一条 kind=
    /// bridge 活动；request 失败时壳层经
    /// activityUnavailable 只摘此账，计数保留）。
    private(set) var active = false
    /// 在飞工作计数（三源合计，只增减于成对钩
    /// 子；workEnded 钳零防未配对出口打穿）。
    private(set) var inFlight = 0
    /// 本次呈现已发起/已完成计数（进度细节单
    /// 源：done=completed、total=begun；新一轮
    /// start 重置，窗内续来计数续增）。
    private(set) var begun = 0
    private(set) var completed = 0
    /// 本次呈现失败计数（失败态判据：归零且有
    /// 失败显失败提示，同短驻消退不挂着）。
    private(set) var failed = 0
    /// 本轮首个失败步标签（终态标题归因单源：
    /// 聚合 failed 标题认失败步，不拿末步/成功
    /// 步顶替；新一轮与收口清零）。
    private(set) var firstFailedLabel = ""
    /// 完成态：在飞归零且有完成计数（静默窗内
    /// 显完成/失败提示，窗到消退不挂着）。不认
    /// active：计数与活动在位解耦——request
    /// 失败（后台 visibility 等）时活动不在位，
    /// 后台任务页快照仍须收口（2026-12-30 真
    /// 机：start 失败整机回滚清计数，ended 钳
    /// 零 completed 恒 0、finished 判据恒假，
    /// 快照 0/1 永挂）。
    var isCompleted: Bool {
        inFlight == 0 && completed > 0
    }
    var isFailed: Bool { isCompleted && failed > 0 }

    /// 呈现失败判据单源（2026-12-30 真机定因）：
    /// 任一桥调用回非 ok 即翻岛「任务失败」不
    /// 如实——我方诊断调用参数不全回
    /// invalid_params（diag_search query 必填
    /// 两件实证）、探针故意失败路径、权限门拦
    /// 截、查无此件，都不是用户任务执行失败。
    /// 只有真实执行失败（导出/内部/超时/传输/
    /// 插件运行类）才计 failed；调用记录账面
    /// 仍记真码，不在此洗白。分发器 done 出口
    /// 与持续处理 finish 同认此判据。
    static func countsAsFailure(
        code: String, isProbe: Bool,
        isDiagnostic: Bool) -> Bool {
        if code == "ok" || isProbe || isDiagnostic {
            return false
        }
        switch code {
        case "invalid_params", "unknown_tool",
             "note_locked", "scope_denied",
             "unauthorized", "forbidden",
             "confirmation_required",
             "read_only_mode", "ops_disabled",
             "safe_mode_limited":
            return false
        default:
            return !code.hasSuffix("_not_found")
        }
    }
    /// 末次工作结束时刻（inFlight 归零且活动在
    /// 位时落定；静默窗自此起算）。
    private(set) var lastWorkEndAt: Date?

    /// 工作开始：首个工作起活动（start 恰一
    /// 次），活跃期后续工作只 refresh。
    mutating func workBegan(label: String)
        -> BridgeLiveCommand {
        if !active && begun == 0 && completed == 0 {
            // 新一轮呈现：计数自在飞起（系统侧结
            // 束保留的在飞一并计入总量，不丢账）。
            // 本轮已有计数（start 失败/系统侧结束
            // 后活动不在位）恒保留续增，不重置——
            // 重置即 ended 钳零、快照永挂（见
            // isCompleted 注）。
            begun = inFlight
            failed = 0
            firstFailedLabel = ""
        }
        inFlight += 1
        begun += 1
        if !active {
            active = true
            lastWorkEndAt = nil
            return .start(trigger: label)
        }
        return .refresh(label: label)
    }

    /// 活动 request 失败（后台 visibility/用户
    /// 关/系统拒）：只摘在位账，计数与在飞全
    /// 保留——本对工作照常 ended 收口、快照照
    /// 常完成清退，下个工作因 active=false 重
    /// 试 start。旧整机回滚清计数致快照 0/1
    /// 永挂（2026-12-30 真机 300）。
    mutating func activityUnavailable() {
        active = false
    }

    /// 工作结束：只记账不收口——收口由 tick 在
    /// 静默窗到期时下达（合并口径见文件头）。
    mutating func workEnded(now: Date,
                            success: Bool = true,
                            label: String = "")
        -> BridgeLiveCommand {
        if inFlight > 0 {
            inFlight -= 1
            completed += 1
            if !success {
                failed += 1
                if firstFailedLabel.isEmpty {
                    firstFailedLabel = label
                }
            }
        }
        if inFlight == 0 && completed > 0 {
            lastWorkEndAt = now
        }
        return .none
    }

    /// 静默窗巡检（壳层 1s tick 驱动）：无在飞
    /// 工作且距末次结束 ≥ idleTimeout 且活动
    /// 在位 → 结束恰一次；其余一切情形 .none
    /// （含从未有工作时——只连接不调用，调度永
    /// 不产出 start，活动永不出现）。
    mutating func tick(now: Date)
        -> BridgeLiveCommand {
        guard inFlight == 0, completed > 0,
              let end = lastWorkEndAt,
              now.timeIntervalSince(end)
                >= Self.idleTimeout
        else { return .none }
        // 活动不在位（start 失败）同样清计数收
        // 口本轮，只是不产出 end 命令（无活动可
        // 止）；壳层据计数归零清快照行。
        let wasActive = active
        active = false
        begun = 0
        completed = 0
        failed = 0
        firstFailedLabel = ""
        lastWorkEndAt = nil
        return wasActive
            ? .end(reason: .idleTimeout) : .none
    }

    /// 会话终局：活动在位即刻收口（不等静默
    /// 窗）；不在位 .none（无活动时关桥是常态，
    /// 不产出假 end）。
    mutating func sessionEnded()
        -> BridgeLiveCommand {
        // 本轮有计数但活动不在位（start 失败）
        // 同样收口：壳层 end 对 nil id 空转、快
        // 照行清退，不留永挂行。
        guard active || begun > 0 else {
            return .none
        }
        active = false
        inFlight = 0
        begun = 0
        completed = 0
        failed = 0
        firstFailedLabel = ""
        lastWorkEndAt = nil
        return .end(reason: .sessionEnd)
    }

    /// 系统侧结束（用户在锁屏/灵动岛划掉、或
    /// 系统回收/到时收走）：活动已不在系统面，
    /// 壳层经状态观察调此清账——在位账清零
    /// （在飞计数不动：在飞工作的收尾照常走
    /// workEnded，其后续新工作因 active=false
    /// 重新 start——唤醒语义不因被划掉而死）。
    /// 返回是否确曾在位（壳层据此记账：自家
    /// end 的状态回声到达时已不在位、恒 false，
    /// 不重复记行）。
    @discardableResult
    mutating func externalEnded() -> Bool {
        guard active else { return false }
        active = false
        lastWorkEndAt = nil
        return true
    }

    /// 启动清扫裁定：现存桥活动 id 全集 × 本会
    /// 话调度在管 id 集 → 应结束集（在管者豁
    /// 免——本会话自有活动不被误扫）。启动时在
    /// 管集恒空：活动不随进程消亡，上个进程的
    /// 活动在新进程里无人能正当地「续管」（旧
    /// 认领口径已退役），故现存皆遗留、全清。
    static func sweepTargets(
        existing: [String],
        owned: Set<String>) -> [String] {
        existing.filter { !owned.contains($0) }
    }
}

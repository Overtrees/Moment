import Foundation
import UIKit

// SZ216 拆分：MomentLiveOps 静态标签/相关性/
// 驻留/ETA/阶段名映射（纯搬移零行为变更）。
extension MomentLiveOps {
    /// BG identifier 前缀按实际 Bundle ID 派生
    /// （与持续处理同源口径：签名改包名后仍以
    /// 实际 bundle 为前缀，Info.plist 双前缀登
    /// 记；写死原包名在改名签名下登记失效）。
    static var processingTaskId: String {
        (Bundle.main.bundleIdentifier
            ?? "com.canopies.moment")
            + ".bg.processing"
    }
    static var refreshTaskId: String {
        (Bundle.main.bundleIdentifier
            ?? "com.canopies.moment")
            + ".bg.refresh"
    }

    /// 呈现相关性（设计 §5.5 定值 50）：多实况
    /// 并存时系统按此排定呈现优先；start /
    /// update / end 三处 ActivityContent 须同
    /// 值写入——内容整体替换口径下任一处漏写
    /// 即回落系统默认 0（本批 fix_live_
    /// activity_chain_audit 补齐：原三处皆漏）。
    static let relevanceScore: Double = 50

    /// 相关性按 kind 分档（2026-12-30 全面排
    /// 查）：多实况并存系统只显一枚紧凑面，
    /// 用户主动长操作（导出/恢复）压过桥待命
    /// 类呈现；桥按次工作居中。单点派生，
    /// start/update/end 同认此函数不散写。
    static func relevanceScore(
        for kind: LiveOpKind) -> Double {
        switch kind {
        case .export, .restore: return 100
        case .plugin: return 95
        case .scenario, .bridgeOp: return 90
        case .bridge: return 85
        }
    }

    /// 终态驻留时长单源：完成 30s、失败 60s
    /// （失败须留足点按直达详情的窗口）。桥与
    /// 操作类同认，开关关/启动清扫仍 immediate。
    static func lingerSeconds(
        for result: LiveOpResult) -> TimeInterval {
        result == .ok ? 30 : 60
    }

    /// 失败深链待消费标记：失败态点按以
    /// moment://background-tasks?failed=1 回
    /// App，主 App 置此标记，后台任务页出现
    /// 时消费并切失败筛选展开记录。
    static var pendingFailureDetail = false
    static func consumeFailureDetail() -> Bool {
        defer { pendingFailureDetail = false }
        return pendingFailureDetail
    }

    /// 预计剩余标签单点：已耗时 ≥30s 且有
    /// 确定进度（0<done<total）才算长任务，
    /// 按平均速率估剩余并格式化「~45s/~2m/
    /// ~1h5m」语言中立紧凑形；短任务回空串，
    /// 呈现面只显步名不一律百分比。
    static func etaLabel(startedAt: Date,
                         done: Int,
                         total: Int?) -> String {
        let elapsed = Date()
            .timeIntervalSince(startedAt)
        guard elapsed >= 30, let total,
              total > done, done > 0
        else { return "" }
        let remain = elapsed / Double(done)
            * Double(total - done)
        let secs = Int(remain.rounded())
        if secs < 60 { return "~\(max(secs, 1))s" }
        if secs < 3600 {
            return "~\(secs / 60)m"
        }
        return "~\(secs / 3600)h"
            + "\((secs % 3600) / 60)m"
    }

    /// stepLabel 阶段名映射（锁定批三）：灵动
    /// 岛/锁屏只显阶段名，不直显内部标签（桥
    /// 工具名/scenario:id/uitest:名/景名 slug
    /// 皆内部标识，锁屏可见面不泄工具与景细
    /// 节）。已是本地化阶段词（完成/失败/进行
    /// 中/取消/插件运行等）原样通过；描述性步
    /// 名（无下划线/点/冒号的自然语）通过；
    /// 其余标识形归「进行中」，scenario/uitest
    /// 前缀归「场景运行」。Diag 仍记原 step
    /// （内部账面不丢）。
    static func stageLabel(_ step: String) -> String {
        // 步名恒非空单点：空步名使岛面 center/
        // compactTrailing 显空文本占位（314
        // 真机右侧空白），归「进行中」阶段词。
        if step.isEmpty {
            return Lang.t("liveops.running")
        }
        let stageWords = [
            "liveops.done", "liveops.failed",
            "liveops.running", "liveops.cancelled",
            "liveops.continued_plugin",
            "liveops.scenario", "liveops.export",
            "liveops.import",
            "liveops.bridge_session",
        ].map { Lang.t($0) }
        if stageWords.contains(step) { return step }
        if step.hasPrefix("scenario:")
            || step.hasPrefix("uitest:") {
            return Lang.t("liveops.scenario")
        }
        if step.contains("_") || step.contains(":")
            || step.contains(".") {
            return Lang.t("liveops.running")
        }
        // 纯 ASCII slug（景名/工具名形）归进行
        // 中；含非 ASCII 的描述性步名通过。
        if step.allSatisfy({ $0.isASCII }) {
            return Lang.t("liveops.running")
        }
        return step
    }
}

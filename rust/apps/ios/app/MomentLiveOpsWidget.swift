import SwiftUI
import WidgetKit
#if canImport(UIKit)
import UIKit
#endif
#if canImport(ActivityKit)
import ActivityKit
#endif

// Live Activity 扩展呈现（定案 impl_ios_
// entitlements_liveops.md §5.2、impl_liveops_
// design.md）：扩展不能联网/读语言包，文案全
// 来自主 App 定格属性与状态，本文件零硬编码
// 语言串。kind 分形态、phase 覆盖图标色态，
// 桥任务按次呈现同认 done/total。部署目标
// 17.0，ActivityKit 恒可用。

// Bundle 顺序主屏四型在前、Live 在后
// （316 探针对齐形态延续）；四型各独立
// Widget 进图库（2027-01-02 全型裁定）。
@main
struct MomentLiveOpsWidgetBundle: WidgetBundle {
    var body: some Widget {
        MomentRecentWidget()
        MomentPinnedWidget()
        MomentTodoWidget()
        MomentWeatherWidget()
        #if canImport(ActivityKit)
        MomentLiveOpsWidget()
        #endif
    }
}

#if canImport(ActivityKit)


/// 背景着色：锁屏卡 kind 色淡染；keylineTint
/// 是 DynamicIsland 自有方法，在闭包结果直调
/// （包成 View 扩展类型不符，0.9.63 实证）。
private extension View {
    func liveOpsBackgroundTint(_ color: Color) -> some View {
        activityBackgroundTint(color)
    }

    /// 岛面深色环境单点：岛底恒黑，区内动态色
    /// 恒认深色档；七区同认，锁屏卡不挂。
    func islandDark() -> some View {
        environment(\.colorScheme, .dark)
    }
}

/// compact/minimal 进度环：环认 done/total
/// 分数、中心认 kind/阶段图标，完成满环、
/// 失败停实测分数，无总数运行认四分之一弧。
private struct LiveOpRing: View {
    let kind: LiveOpKind
    let phase: LiveOpPhase
    var icon: String = ""
    var tintName: String = ""
    let done: Int
    let total: Int?
    var size: CGFloat = 20
    var spec: LiveStyleSpec = .fallback

    private var fraction: Double {
        if phase == .done { return 1 }
        guard let total, total > 0 else { return 0.25 }
        return min(1, max(0,
            Double(done) / Double(total)))
    }

    var body: some View {
        let tint = liveOpsPhaseTint(phase, spec)
        ZStack {
            Circle()
                .stroke(tint.opacity(0.25),
                        lineWidth: 2.5)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(
                    tint,
                    style: StrokeStyle(
                        lineWidth: 2.5,
                        lineCap: .round))
                .rotationEffect(.degrees(-90))
            Image(systemName: LiveOpStyle
                .resolvedSymbol(kind: kind,
                    phase: phase, icon: icon,
                    spec: spec))
                .font(.system(
                    size: size * 0.45,
                    weight: .bold))
                .foregroundStyle(tint)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// kind/阶段徽章（历史效果图既定：展开
/// leading 与锁屏卡认任务 kind 图标，阶段
/// 覆盖；第二版极简删徽章偏离既定，恢复）。
private struct LiveOpBadge: View {
    let kind: LiveOpKind; let phase: LiveOpPhase
    var icon: String = ""; var tintName: String = ""
    var size: CGFloat = 34
    var spec: LiveStyleSpec = .fallback
    var body: some View {
        let tint = LiveOpStyle.tint(
            kind: kind, phase: phase,
            tint: tintName, spec: spec)
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.3)
                .fill(tint.opacity(0.18))
            Image(systemName: LiveOpStyle
                .resolvedSymbol(kind: kind,
                    phase: phase, icon: icon,
                    spec: spec))
                .font(.system(size: size * 0.5,
                    weight: .bold))
                .foregroundStyle(tint)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// 进度形态单点（扩维 progress 档）：ring 环/bar 条/dots 点列，
/// classic 认现行混合（标记环+线形条）。线形面（锁屏/展开
/// bottom）与标记面（compact/minimal）同认。
private struct LiveOpProgressLine: View {
    let phase: LiveOpPhase; let done: Int; let total: Int?
    let tint: Color; var spec: LiveStyleSpec = .fallback
    private var fraction: Double {
        if phase == .done { return 1 }
        guard let total, total > 0 else { return 0 }
        return min(1, max(0, Double(done) / Double(total)))
    }
    var body: some View {
        switch spec.progress == "dots" ? "bar" : spec.progress {
        case "dots":
            HStack(spacing: 5) {
                ForEach(0..<5, id: \.self) { i in
                    Circle().fill(tint.opacity(
                        Double(i) / 5 < fraction
                            || (i == 0 && phase == .running)
                            ? 1 : 0.25))
                        .frame(width: 6, height: 6)
                }
            }.accessibilityHidden(true)
        case "ring":
            HStack(spacing: 8) {
                ZStack {
                    Circle().stroke(tint.opacity(0.25), lineWidth: 2.5)
                    Circle().trim(from: 0, to: total == nil
                            && phase == .running ? 0.25 : fraction)
                        .stroke(tint, style: StrokeStyle(
                            lineWidth: 2.5, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                }.frame(width: 18, height: 18)
                if let total, total > 0 {
                    Text("\(done)/\(total)").font(.caption.monospacedDigit())
                        .foregroundStyle(tint)
                }
            }.accessibilityHidden(true)
        default:
            if let total, total > 0 {
                ProgressView(value: Double(done),
                             total: Double(total)).tint(tint)
            } else if phase == .running {
                ProgressView().tint(tint)
            } else {
                // 终态/等待无总数认确定分数（完成
                // 满格、失败/等待空格轨道可见）：
                // 旧形无 else 渲染空视图，标记面
                // 固定宽框留右侧空白占位（314
                // 真机展开/紧凑右侧空白同族）。
                ProgressView(value: fraction)
                    .tint(tint)
            }
        }
    }
}

/// compact/minimal 进度标记：ring/classic 认环，bar/dots 认图标+线形。
private struct LiveOpProgressMark: View {
    let kind: LiveOpKind; let phase: LiveOpPhase
    var icon: String = ""; var tintName: String = ""
    let done: Int; let total: Int?
    var size: CGFloat = 20; var spec: LiveStyleSpec = .fallback
    var body: some View {
        if spec.progress == "ring" || spec.progress == "classic" {
            LiveOpRing(kind: kind, phase: phase, icon: icon,
                tintName: tintName, done: done, total: total,
                size: size, spec: spec)
        } else {
            let tint = liveOpsPhaseTint(phase, spec)
            HStack(spacing: 3) {
                Image(systemName: LiveOpStyle
                    .resolvedSymbol(kind: kind,
                        phase: phase, icon: icon,
                        spec: spec))
                    .font(.system(size: size * 0.55,
                        weight: .bold))
                    .foregroundStyle(tint)
                LiveOpProgressLine(phase: phase, done: done,
                    total: total, tint: tint, spec: spec)
                    .frame(width: spec.progress == "dots" ? 50 : 26)
            }.accessibilityHidden(true)
        }
    }
}

/// 实况点按深链单源：锁屏卡与灵动岛同认，
/// 直达扩展「后台任务」页（主 App onOpenURL
/// 解析 moment://background-tasks 入系统面
/// 请求队列；scheme 登记在 Info.plist 生成点）。
private let liveOpsDeepLink =
    URL(string: "moment://background-tasks")

/// 失败态深链：点按直达后台任务页失败
/// 筛选（主 App 解析 failed=1 置待消费
/// 标记，页面出现切失败记录展开）。
private let liveOpsFailedDeepLink =
    URL(string:
        "moment://background-tasks?failed=1")

/// 三样式槽位单点（第二版极简 2027-01-02
/// 用户敲定）：岛面只认主题色 accent、环形
/// progress、终态色（完成绿/失败红/等待灰）；
/// 其余 live 字段不入岛面，布局恒定零空态。
private func liveOpsPhaseTint(
    _ phase: LiveOpPhase, _ spec: LiveStyleSpec
) -> Color {
    switch phase {
    case .done: return LiveOpStyle.success
    case .failed: return LiveOpStyle.dangerFg
    case .waiting: return LiveOpStyle.muted
    case .running:
        return LiveOpStyle.accentColor(spec)
    }
}

private func liveOpsTint(
    _ s: OpsActivityAttributes.ContentState,
    _ spec: LiveStyleSpec
) -> Color {
    switch s.phase {
    case .done: return LiveOpStyle.success
    case .failed: return LiveOpStyle.dangerFg
    case .waiting: return LiveOpStyle.muted
    case .running:
        return LiveOpStyle.accentColor(spec)
    }
}

/// 紧凑右侧计数单点：有总数认 done/total，
/// 无总数终态认 100%/已完成数，运行无进度
/// 认省略号，右侧恒非空。
private func liveOpsCount(
    _ s: OpsActivityAttributes.ContentState
) -> String {
    if let total = s.total, total > 0 {
        return "\(s.done)/\(total)"
    }
    if s.phase == .done { return "100%" }
    return s.done > 0 ? "\(s.done)" : "…"
}

struct MomentLiveOpsWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(
            for: OpsActivityAttributes.self
        ) { context in
            // 锁屏卡极简：状态色条 + 大字标题 +
            // 一行状态 + 进度线；终态整卡变色，
            // 删徽章/任务 ID/ETA/次要文案。
            let a = context.attributes
            let s = context.state
            let spec = LiveStyleSpec.decode(s.style)
            let tint = liveOpsTint(s, spec)
            HStack(alignment: .center, spacing: 12) {
                LiveOpBadge(kind: a.opKind,
                    phase: s.phase, icon: a.opIcon,
                    tintName: a.opTint, spec: spec)
                VStack(alignment: .leading, spacing: 4) {
                    Text(a.opTitle.isEmpty
                        ? "Moment" : a.opTitle)
                        .font(.system(size: 19,
                            weight: .bold))
                        .lineLimit(1)
                    Text(s.stepLabel)
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    LiveOpProgressLine(
                        phase: s.phase, done: s.done,
                        total: s.total,
                        tint: tint, spec: spec)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .opacity(context.isStale ? 0.55 : 1)
            .liveOpsBackgroundTint(tint.opacity(
                s.phase == .running
                    || s.phase == .waiting
                    ? 0.12 : 0.35))
            .widgetURL(s.phase == .failed
                ? liveOpsFailedDeepLink
                : liveOpsDeepLink)
        } dynamicIsland: { context in
            // 灵动岛极简：紧凑只环+计数（无字，
            // 环与计数贴摄像头两侧短而满）、展开
            // 大字标题+一行状态+进度线两区、最小
            // 环独占终态勾/叉。详情点按回 app。
            let a = context.attributes
            let s = context.state
            let spec = LiveStyleSpec.decode(s.style)
            let tint = liveOpsTint(s, spec)
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    LiveOpBadge(kind: a.opKind,
                        phase: s.phase,
                        icon: a.opIcon,
                        tintName: a.opTint, size: 30,
                        spec: spec)
                        .islandDark()
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(alignment: .leading,
                           spacing: 2) {
                        Text(a.opTitle.isEmpty
                            ? "Moment" : a.opTitle)
                            .font(.system(size: 19,
                                weight: .bold))
                            .foregroundStyle(
                                LiveOpStyle.islandText)
                            .lineLimit(1)
                        Text(s.stepLabel)
                            .font(.system(size: 13))
                            .foregroundStyle(
                                LiveOpStyle
                                    .islandSecondary)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
                    .islandDark()
                }
                DynamicIslandExpandedRegion(.bottom) {
                    LiveOpProgressLine(
                        phase: s.phase, done: s.done,
                        total: s.total,
                        tint: tint, spec: spec)
                        .frame(maxWidth: .infinity,
                               alignment: .leading)
                        .padding(.top, 4)
                        .opacity(context.isStale
                            ? 0.55 : 1)
                        .islandDark()
                }
            } compactLeading: {
                LiveOpProgressMark(
                    kind: a.opKind, phase: s.phase,
                    icon: a.opIcon,
                    tintName: a.opTint,
                    done: s.done, total: s.total,
                    size: 18, spec: spec)
                    .islandDark()
            } compactTrailing: {
                Text(liveOpsCount(s))
                    .font(.caption.weight(.bold)
                        .monospacedDigit())
                    .foregroundStyle(tint)
                    .islandDark()
            } minimal: {
                LiveOpProgressMark(
                    kind: a.opKind, phase: s.phase,
                    icon: a.opIcon,
                    tintName: a.opTint,
                    done: s.done, total: s.total,
                    size: 22, spec: spec)
                    .islandDark()
            }
            .widgetURL(s.phase == .failed
                ? liveOpsFailedDeepLink
                : liveOpsDeepLink)
            .keylineTint(tint)
        }
    }
}
#endif

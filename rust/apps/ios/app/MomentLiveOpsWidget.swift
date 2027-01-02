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


/// 图标锚点：无框字形分类/阶段色直显（2026-
/// 12-26 用户裁定无框，与商店/已安装同源），
/// 锁屏与灵动岛展开态共用同一锚点形态，槽位
/// 尺寸保对齐。
private struct LiveOpBadge: View {
    let kind: LiveOpKind
    let phase: LiveOpPhase
    var icon: String = ""
    var tintName: String = ""
    var size: CGFloat = 38
    var spec: LiveStyleSpec = .fallback

    var body: some View {
        Image(systemName: LiveOpStyle
            .resolvedSymbol(kind: kind,
                phase: phase, icon: icon,
                spec: spec))
            .font(.system(
                size: size * 0.68,
                weight: LiveOpStyle
                    .fontWeight(spec)))
            .foregroundStyle(LiveOpStyle.tint(
                kind: kind, phase: phase,
                tint: tintName, spec: spec))
            .frame(width: size, height: size)
            .symbolEffect(.bounce, value:
                spec.finish == "pulse" && phase == .done)
            .accessibilityHidden(true)
    }
}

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
        let tint = LiveOpStyle.tint(
            kind: kind, phase: phase,
            tint: tintName, spec: spec)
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
                    weight: LiveOpStyle
                        .fontWeight(spec)))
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
        switch spec.progress {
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
            let tint = LiveOpStyle.tint(kind: kind, phase: phase,
                tint: tintName, spec: spec)
            HStack(spacing: 3) {
                Image(systemName: LiveOpStyle
                    .resolvedSymbol(kind: kind,
                        phase: phase, icon: icon,
                        spec: spec))
                    .font(.system(size: size * 0.55,
                        weight: LiveOpStyle.fontWeight(spec)))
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

/// 信息密度判据单点：长任务（etaLabel 非
/// 空）或终态才显计数/百分比；短任务运行
/// 态只显步名（进度条/环保留形态）。
private func liveOpsShowsProgress(
    _ s: OpsActivityAttributes.ContentState
) -> Bool {
    !s.etaLabel.isEmpty || s.phase != .running
}

struct MomentLiveOpsWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(
            for: OpsActivityAttributes.self
        ) { context in
            // 锁屏 / 横幅呈现：徽章锚 + 标题行
            // （右侧：指纹短记优先、否则计数）+
            // 步名 + 进度（确定进度走条+计数；
            // 无总数时走不确定条）。
            let a = context.attributes
            let s = context.state
            let spec = LiveStyleSpec.decode(s.style)
            let tint = LiveOpStyle.tint(
                kind: a.opKind, phase: s.phase,
                tint: a.opTint, spec: spec)
            HStack(alignment: .center, spacing: 12) {
                LiveOpBadge(kind: a.opKind, phase: s.phase,
                            icon: a.opIcon,
                            tintName: a.opTint,
                            spec: spec)
                VStack(alignment: .leading, spacing: 4) {
                    HStack(
                        alignment: .firstTextBaseline,
                        spacing: 8
                    ) {
                        Text(a.opTitle)
                            .font(.system(size: 17
                                * LiveOpStyle
                                    .textScale(spec),
                                weight: .semibold))
                            .lineLimit(1)
                        Spacer(minLength: 4)
                        if !a.opDetail.isEmpty {
                            Text(a.opDetail)
                                .font(.caption.monospaced())
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        } else if liveOpsShowsProgress(s),
                                  let total = s.total,
                                  total > 0 {
                            Text("\(s.done)/\(total)")
                                .font(
                                    .caption
                                        .monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }
                    HStack(spacing: 8) {
                        Text(s.stepLabel)
                            .font(.system(size: 15
                                * LiveOpStyle
                                    .textScale(spec)))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        if !s.etaLabel.isEmpty {
                            Spacer(minLength: 4)
                            Text(s.etaLabel)
                                .font(.caption
                                    .monospacedDigit())
                                .foregroundStyle(tint)
                        }
                    }
                    if s.total != nil
                        || (s.phase == .running
                            && a.opKind != .bridge) {
                        LiveOpProgressLine(
                            phase: s.phase,
                            done: s.done,
                            total: s.total,
                            tint: tint, spec: spec)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            // 陈旧态（staleDate 过期未更新）：整卡
            // 降透明示数据已旧，不冒充实时进度
            // （2026-12-30 全面排查补格）。
            .opacity(context.isStale ? 0.55 : 1)
            .liveOpsBackgroundTint(
                tint.opacity(LiveOpStyle
                    .backgroundOpacity(spec)))
            .widgetURL(s.phase == .failed
                ? liveOpsFailedDeepLink
                : liveOpsDeepLink)
        } dynamicIsland: { context in
            // 灵动岛：展开态三区成卡（leading 徽
            // 章 + 标题、trailing 计数或阶段图标、
            // bottom 步名行 + 进度），治旧版单行
            // 小字读作空黑条；compact leading 环+
            // 标题、trailing 计数/状态文案；
            // minimal 为 kind/阶段图标。
            let a = context.attributes
            let s = context.state
            let spec = LiveStyleSpec.decode(s.style)
            let tint = LiveOpStyle.tint(
                kind: a.opKind, phase: s.phase,
                tint: a.opTint, spec: spec)
            return DynamicIsland {
                // 展开态逐区适配（2026-12-30 用户
                // 裁定三态逐态做好、不一刀切）：leading
                // 只放徽章锚，标题+步名入 center 区
                // （摄像头两侧展开面），trailing 计数，
                // bottom 进度条+细节。旧版标题挤
                // leading 窄区两行截断。
                DynamicIslandExpandedRegion(.leading) {
                    LiveOpBadge(
                        kind: a.opKind, phase: s.phase,
                        icon: a.opIcon,
                        tintName: a.opTint, size: 30,
                        spec: spec)
                        .islandDark()
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(alignment: .leading,
                           spacing: 2) {
                        Text(a.opTitle)
                            .font(.system(size: 15
                                * LiveOpStyle
                                    .textScale(spec),
                                weight: .bold))
                            .foregroundStyle(
                                LiveOpStyle.islandText)
                            .lineLimit(1)
                        Text(s.stepLabel)
                            .font(.system(size: 12
                                * LiveOpStyle
                                    .textScale(spec)))
                            .foregroundStyle(
                                LiveOpStyle
                                    .islandSecondary)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
                    .islandDark()
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Group {
                        if liveOpsShowsProgress(s),
                           let total = s.total, total > 0 {
                            Text("\(s.done)/\(total)")
                                .font(.headline
                                    .monospacedDigit())
                                .foregroundStyle(tint)
                        } else {
                            Image(systemName:
                                LiveOpStyle
                                .resolvedSymbol(
                                    kind: a.opKind,
                                    phase: s.phase,
                                    icon: a.opIcon,
                                    spec: spec))
                                .font(.headline)
                                .foregroundStyle(tint)
                        }
                    }
                    .islandDark()
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 5) {
                        HStack(spacing: 8) {
                            if liveOpsShowsProgress(s),
                               let total = s.total,
                               total > 0 {
                                Text("\(min(100, s.done * 100 / total))%")
                                    .font(.caption
                                        .monospacedDigit())
                                    .foregroundStyle(tint)
                            }
                            if !s.etaLabel.isEmpty {
                                Text(s.etaLabel)
                                    .font(.caption
                                        .monospacedDigit())
                                    .foregroundStyle(
                                        LiveOpStyle
                                            .islandSecondary)
                            }
                            Spacer(minLength: 4)
                            if !a.opDetail.isEmpty {
                                Text(a.opDetail)
                                    .font(.caption2
                                        .monospaced())
                                    .foregroundStyle(
                                        LiveOpStyle
                                            .islandSecondary)
                                    .lineLimit(1)
                            }
                        }
                        // bottom 区恒有进度内容：旧条件
                        // 终态无总数（或桥类）整区只剩
                        // 空 HStack 占位；进度线每态
                        // 必有内容（见 ProgressLine）。
                        LiveOpProgressLine(
                            phase: s.phase,
                            done: s.done,
                            total: s.total,
                            tint: tint,
                            spec: spec)
                    }
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
                    .padding(.top, 4)
                    .opacity(context.isStale ? 0.55 : 1)
                    .islandDark()
                }
            } compactLeading: {
                // 紧凑态无 center 区（摄像头占位），
                // 标题必须绑 leading、状态绑
                // trailing 两侧夹摄像头呈现；旧版
                // leading 只放环、trailing 终态只
                // 放阶段图标，标题/步名零绑定，
                // 真机读作左图标右勾/无、中间全空
                // 长黑条（2027-01-02 照片三态）。
                HStack(spacing: 6) {
                    LiveOpProgressMark(
                        kind: a.opKind, phase: s.phase,
                        icon: a.opIcon,
                        tintName: a.opTint,
                        done: s.done, total: s.total,
                        size: 18, spec: spec)
                    Text(a.opTitle.isEmpty
                        ? s.stepLabel : a.opTitle)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(
                            LiveOpStyle.islandText)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(maxWidth: 88,
                               alignment: .leading)
                }
                .islandDark()
            } compactTrailing: {
                // 状态恒文案：有总数认计数，其余
                // （含完成/失败/等待终态与无总数
                // 运行）认步名，步名空回落标题，
                // 任一态右侧必有可见文字、不留
                // 图标独占或空占位宽。
                Group {
                if liveOpsShowsProgress(s),
                   let total = s.total, total > 0 {
                    Text("\(s.done)/\(total)")
                        .font(.caption
                            .weight(.bold)
                            .monospacedDigit())
                        .foregroundStyle(tint)
                } else {
                    Text(s.stepLabel.isEmpty
                        ? a.opTitle : s.stepLabel)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(tint)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(maxWidth: 72,
                               alignment: .trailing)
                }
                }
                .islandDark()
            } minimal: {
                // 最小态与紧凑态分形：无文字面，
                // 环放大至 22 独占圆区（紧凑态环
                // 18+右侧计数/步名），完成满环、
                // 失败停实测分数、等待暂停图标居中。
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

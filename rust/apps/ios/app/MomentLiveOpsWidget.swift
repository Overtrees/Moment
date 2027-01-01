import Security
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

// 316 判别变量（对齐探针 LycheeProbeExt
// 已证形态）：Bundle 顺序 Home 在前、
// Live 在后（探针 ProbeBundle 同序）；
// 图库出现后逐项恢复功能面时再议顺序。
@main
struct MomentLiveOpsWidgetBundle: WidgetBundle {
    var body: some Widget {
        MomentHomeWidget()
        #if canImport(ActivityKit)
        MomentLiveOpsWidget()
        #endif
    }
}

#if canImport(ActivityKit)

// ── 样式单点（扩展自包含）─────────────────────
//
// kind → 图标 + 主题色；phase → 图标/色态覆盖。
// 色认主 App 令牌双值（分类色 cat*/面板图标族/
// accentFg/dangerFg/success/textSecondary）：系统
// 裸色深色档（indigo/blue/purple/pink）压深底
// 对比 2.0–2.9 低于图形下限（2026-12-28 深色
// 排查），改明暗双值深色提亮档；扩展跨进程无
// 共享令牌，故在本文件内自包含复刻同值，不回
// 读主 App 的 T 令牌（§164 锁双值对等与对比）。
private enum LiveOpStyle {
    static func dyn(_ light: UInt32,
                    _ dark: UInt32) -> Color {
        #if canImport(UIKit)
        return Color(UIColor { tc in
            let v = tc.userInterfaceStyle == .dark
                ? dark : light
            return UIColor(
                red: CGFloat((v >> 16) & 0xFF) / 255,
                green: CGFloat((v >> 8) & 0xFF) / 255,
                blue: CGFloat(v & 0xFF) / 255,
                alpha: 1)
        })
        #else
        return .primary
        #endif
    }
    static var ops: Color { dyn(0x5856D6, 0x8582FF) }
    static var diag: Color { dyn(0x008080, 0x64D2FF) }
    static var create: Color { dyn(0xD6336C, 0xFF6482) }
    static var connector: Color {
        dyn(0xC93400, 0xFF9F0A)
    }
    static var plugin: Color {
        dyn(0xAF52DE, 0xC77DFF)
    }
    static var accentFg: Color {
        dyn(0x007AFF, 0x409CFF)
    }
    static var dangerFg: Color {
        dyn(0xE0433A, 0xFF453A)
    }
    static var success: Color {
        dyn(0x34C759, 0x34C759)
    }
    static var muted: Color { dyn(0x626267, 0x98989D) }

    /// 岛面文字单源：岛底恒黑，文字恒白/次白
    /// （313 真机浅色黑字压黑底不可见），tint
    /// 认 islandDark 深色档，锁屏卡自适应不变。
    static var islandText: Color { .white }
    static var islandSecondary: Color { .white.opacity(0.62) }

    static func kindSymbol(_ kind: LiveOpKind) -> String {
        switch kind {
        case .bridgeOp: return "wrench.and.screwdriver.fill"
        case .scenario: return "checklist"
        case .export: return "square.and.arrow.up.fill"
        case .restore: return "square.and.arrow.down.fill"
        case .bridge: return "antenna.radiowaves.left.and.right"
        case .plugin: return "puzzlepiece.extension.fill"
        }
    }

    static func kindTint(_ kind: LiveOpKind) -> Color {
        switch kind {
        case .bridgeOp: return ops
        case .scenario: return diag
        case .export: return connector
        case .restore: return plugin
        case .bridge: return accentFg
        case .plugin: return create
        }
    }

    /// 呈现图标：running 用 kind 本体；waiting /
    /// done / failed 以阶段图标覆盖（终态一眼可
    /// 辨，不依赖步名文案）。
    static func symbol(kind: LiveOpKind,
                       phase: LiveOpPhase,
                       icon: String = "") -> String {
        switch phase {
        case .done: return "checkmark.circle.fill"
        case .failed: return "exclamationmark.circle.fill"
        case .waiting: return "pause.circle.fill"
        case .running:
            return icon.isEmpty
                ? kindSymbol(kind) : icon
        }
    }

    /// 插件分类色（manifest icon.tint 同源）。
    static func pluginTint(_ tint: String) -> Color? {
        switch tint {
        case "ops": return ops
        case "diag": return diag
        case "create": return create
        case "connector": return connector
        default: return nil
        }
    }

    /// 呈现色：running 用 kind 主题色；终态/等待
    /// 态以阶段色覆盖。
    static func tint(kind: LiveOpKind,
                     phase: LiveOpPhase,
                     tint: String = "") -> Color {
        switch phase {
        case .done: return success
        case .failed: return dangerFg
        case .waiting: return muted
        case .running:
            return pluginTint(tint) ?? kindTint(kind)
        }
    }

    // ── 岛面样式（2027-01-01）── 色值复刻主
    // App ThemePalette 同值自包含（§164）；阶段
    // 语义色不随样式，缺省逐值等于内建形态。
    static func accentColor(_ spec: LiveStyleSpec) -> Color {
        switch spec.accent {
        case "warmAmber": return dyn(0xA85B00, 0xFFB340)
        case "inkGreen": return dyn(0x0B6E4F, 0x4ADE80)
        case "deepViolet": return dyn(0x5E5CE6, 0x8E8BFF)
        default: return accentFg
        }
    }

    static func categoryColor(
        _ spec: LiveStyleSpec, _ slot: String) -> Color {
        switch (spec.palette, slot) {
        case ("warm", "ops"): return dyn(0x8A5A00, 0xFFB340)
        case ("warm", "diag"): return dyn(0x0F766E, 0x5EEAD4)
        case ("warm", "create"): return dyn(0xC2410C, 0xFB923C)
        case ("warm", "connector"): return dyn(0xA16207, 0xFACC15)
        case ("inkGreen", "ops"): return dyn(0x166534, 0x4ADE80)
        case ("inkGreen", "diag"): return dyn(0x0F766E, 0x2DD4BF)
        case ("inkGreen", "create"): return dyn(0x15803D, 0x86EFAC)
        case ("inkGreen", "connector"): return dyn(0x854D0E, 0xFDE047)
        case ("deepSpace", "ops"): return dyn(0x5E5CE6, 0x8E8BFF)
        case ("deepSpace", "diag"): return dyn(0x0A84FF, 0x64D2FF)
        case ("deepSpace", "create"):
            return dyn(0xBF5AF2, 0xDA8FFF)
        case ("deepSpace", "connector"):
            return dyn(0xFF375F, 0xFF6482)
        case (_, "diag"): return diag
        case (_, "create"): return create
        case (_, "connector"): return connector
        default: return ops
        }
    }

    static func kindSlot(_ kind: LiveOpKind) -> String {
        switch kind {
        case .bridgeOp: return "ops"
        case .scenario: return "diag"
        case .export: return "connector"
        case .restore: return "plugin"
        case .bridge: return "accent"
        case .plugin: return "create"
        }
    }

    /// 样式呈现色：阶段语义优先；running 认
    /// tint 档（插件分类色名在 category 档认
    /// palette 同槽、accent 档统一强调色、
    /// mono 档主文本色）。
    static func tint(kind: LiveOpKind,
                     phase: LiveOpPhase,
                     tint: String = "",
                     spec: LiveStyleSpec) -> Color {
        switch phase {
        case .done: return success
        case .failed: return dangerFg
        case .waiting: return muted
        case .running:
            switch spec.tint {
            case "accent":
                return accentColor(spec)
            case "mono": return .primary
            default:
                if !tint.isEmpty,
                   ["ops", "diag", "create",
                    "connector"].contains(tint) {
                    return categoryColor(spec, tint)
                }
                let slot = kindSlot(kind)
                if slot == "plugin" { return plugin }
                if slot == "accent" {
                    return accentColor(spec)
                }
                return categoryColor(spec, slot)
            }
        }
    }

    /// 字形档：outline 剥 .fill 后缀（无后缀
    /// 原样）；阶段图标同认。
    static func glyph(_ name: String,
                      spec: LiveStyleSpec) -> String {
        guard spec.glyph == "outline",
              name.hasSuffix(".fill")
        else { return name }
        return String(name.dropLast(5))
    }

    /// 呈现字形单点（2027-01-01 314 真机：
    /// 展开/紧凑右侧空白占位）：插件声明图标
    /// 或 outline 剥后缀后可能不是系统字形，
    /// Image(systemName:) 对无效名渲染空占位
    /// 且保留槽宽。认系统字形表实查，无效回
    /// 落 kind/阶段本体字形，任一态右侧必有
    /// 可见图标、不留空槽。
    static func resolvedSymbol(
        kind: LiveOpKind, phase: LiveOpPhase,
        icon: String, spec: LiveStyleSpec
    ) -> String {
        let name = glyph(symbol(
            kind: kind, phase: phase, icon: icon),
            spec: spec)
        #if canImport(UIKit)
        if UIImage(systemName: name) != nil {
            return name
        }
        let base = symbol(kind: kind, phase: phase)
        let styled = glyph(base, spec: spec)
        return UIImage(systemName: styled) != nil
            ? styled : base
        #else
        return name
        #endif
    }

    static func fontWeight(
        _ spec: LiveStyleSpec
    ) -> Font.Weight {
        spec.weight == "regular"
            ? .regular : .bold
    }

    /// 字号档倍率（扩维）：三面同乘，standard 现行逐值。
    static func textScale(_ spec: LiveStyleSpec) -> CGFloat {
        spec.textSize == "compact" ? 0.88
            : spec.textSize == "large" ? 1.14 : 1
    }

    /// 锁屏卡背景淡染不透明度档（tinted =
    /// 现行 0.5、plain 无染、deep 深染）。
    static func backgroundOpacity(
        _ spec: LiveStyleSpec
    ) -> Double {
        switch spec.background {
        case "plain": return 0
        case "deep": return 0.85
        default: return 0.5
        }
    }
}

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
            // 小字读作空黑条；compact 以图标代长
            // 标题；minimal 为 kind/阶段图标。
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
                LiveOpProgressMark(
                    kind: a.opKind, phase: s.phase,
                    icon: a.opIcon,
                    tintName: a.opTint,
                    done: s.done, total: s.total,
                    size: 18, spec: spec)
                    .islandDark()
            } compactTrailing: {
                Group {
                if liveOpsShowsProgress(s),
                   let total = s.total, total > 0 {
                    Text("\(s.done)/\(total)")
                        .font(.caption
                            .weight(.bold)
                            .monospacedDigit())
                        .foregroundStyle(tint)
                } else if s.phase != .running {
                    Image(systemName: LiveOpStyle
                        .resolvedSymbol(
                            kind: a.opKind,
                            phase: s.phase,
                            icon: a.opIcon,
                            spec: spec))
                        .font(.caption.weight(.bold))
                        .foregroundStyle(tint)
                } else if s.stepLabel.isEmpty {
                    // 步名空（存量活动/异常帧）右侧
                    // 认阶段图标，不显空文本占位；
                    // 主 App stageLabel 已单点保非
                    // 空，此为呈现面同口径兜底。
                    Image(systemName: LiveOpStyle
                        .resolvedSymbol(
                            kind: a.opKind,
                            phase: s.phase,
                            icon: a.opIcon,
                            spec: spec))
                        .font(.caption.weight(.bold))
                        .foregroundStyle(tint)
                } else {
                    // 紧凑态无总数运行：右侧显步名
                    // （旧版 EmptyView 留黑缺口读作
                    // 未适配）；有总数认计数、终态认
                    // 阶段图标，三格逐态分工。
                    Text(s.stepLabel)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(tint)
                        .lineLimit(1)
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


// ── 主屏小组件 ──
// 与 Live Activity 同 appex；内容/样式经共享
// 钥匙串快照下发（不新增 App Group），空数据
// 认空态文案永不空白。supportedMountingStyles
// 与部署目标 17 不兼容，待抬升再启用。
struct MomentHomeEntry: TimelineEntry {
    let date: Date
    var spec: LiveStyleSpec = .fallback
    var content: WidgetContentSnapshot = .fallback
}

/// 样式/内容读通道：共享钥匙串（主 App 写、
/// 此处读，不新增 App Group）；读不到回缺省
/// 永不空白，变更由主 App 写后重载时间线。
private func sharedKeychainRaw(
    service: String, account: String) -> String? {
    let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: service,
        kSecAttrAccount as String: account,
        kSecReturnData as String: true,
        kSecMatchLimit as String: kSecMatchLimitOne]
    var out: CFTypeRef?
    guard SecItemCopyMatching(query as CFDictionary, &out)
        == errSecSuccess, let data = out as? Data,
        let raw = String(data: data, encoding: .utf8)
    else { return nil }
    return raw
}

private func liveStyleFromKeychain() -> LiveStyleSpec {
    sharedKeychainRaw(service: LiveStyleSpec.keychainService,
        account: LiveStyleSpec.keychainAccount)
        .map(LiveStyleSpec.decode) ?? .fallback
}

private func widgetContentFromKeychain() -> WidgetContentSnapshot {
    sharedKeychainRaw(
        service: WidgetContentSnapshot.keychainService,
        account: WidgetContentSnapshot.keychainAccount)
        .map(WidgetContentSnapshot.decode) ?? .fallback
}

// 316 判别变量：Provider 零依赖直回
// entry（对齐探针 ProbeProvider），钥匙串
// 样式/快照读（liveStyleFromKeychain /
// widgetContentFromKeychain）后置恢复，
// 图库出现后逐项接回。
struct MomentHomeProvider: TimelineProvider {
    func placeholder(in context: Context) -> MomentHomeEntry {
        MomentHomeEntry(date: Date())
    }
    func getSnapshot(in context: Context,
                     completion: @escaping (MomentHomeEntry) -> Void) {
        completion(MomentHomeEntry(date: Date()))
    }
    func getTimeline(in context: Context,
                     completion: @escaping (Timeline<MomentHomeEntry>) -> Void) {
        completion(Timeline(entries: [MomentHomeEntry(
            date: Date())],
                            policy: .never))
    }
}

struct MomentHomeWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var renderingMode
    var entry: MomentHomeEntry
    private var spec: LiveStyleSpec { entry.spec }
    private var content: WidgetContentSnapshot { entry.content }
    private var accent: Color {
        spec.tint == "mono" ? .primary
            : LiveOpStyle.accentColor(spec)
    }
    /// 型图标单源：最近/待办/天气/新建四型。
    private var kindSymbol: String {
        switch content.kind {
        case "recent": return "note.text"
        case "todo": return "checklist"
        case "weather": return "cloud.sun.fill"
        default: return "square.and.pencil.fill"
        }
    }
    /// accessory 一行文：天气认温度、其余认
    /// 首行标题，空认空态文案。
    private var inlineText: String {
        if content.kind == "weather",
           let temp = content.temp {
            return "\(temp)° \(content.condition)"
        }
        if !content.title.isEmpty {
            return content.title
        }
        return content.emptyText.isEmpty
            ? content.heading : content.emptyText
    }
    var body: some View {
        Group {
            switch family {
            case .accessoryCircular:
                Image(systemName: LiveOpStyle.glyph(
                    kindSymbol, spec: spec))
                    .font(.title3.weight(
                        LiveOpStyle.fontWeight(spec)))
                    .widgetAccentable()
                    .accessibilityLabel(inlineText)
            case .accessoryRectangular:
                Label(inlineText,
                      systemImage: LiveOpStyle.glyph(
                        kindSymbol, spec: spec))
                    .font(.headline.weight(
                        LiveOpStyle.fontWeight(spec)))
                    .lineLimit(2)
                    .widgetAccentable()
            case .accessoryInline:
                Label(inlineText,
                      systemImage: kindSymbol)
            default:
                systemBody
            }
        }
        .containerBackground(for: .widget) {
            if spec.background == "plain" {
                Color.clear
            } else {
                accent.opacity(
                    spec.background == "deep"
                        ? 0.22 : 0.10)
            }
        }
        .widgetURL(URL(string: content.deepLink)
            ?? URL(string: "moment://new-note"))
    }

    /// 系统族（small/medium/large）内容面：
    /// 型标题行+首行+次行（族越大行数越多），
    /// 空数据认空态文案不空白；天气认大温度。
    private var systemBody: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: LiveOpStyle.glyph(
                    kindSymbol, spec: spec))
                    .font(.headline.weight(
                        LiveOpStyle.fontWeight(spec)))
                    .foregroundStyle(accent)
                    .widgetAccentable()
                    .accessibilityHidden(true)
                Text(content.heading.isEmpty
                     ? "Moment" : content.heading)
                    .font(.caption.weight(
                        LiveOpStyle.fontWeight(spec)))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            if content.kind == "weather",
               let temp = content.temp {
                Text("\(temp)°")
                    .font(.system(
                        size: family == .systemSmall
                            ? 34 : 44,
                        weight: LiveOpStyle
                            .fontWeight(spec)))
                Text([content.city,
                      content.condition]
                    .filter { !$0.isEmpty }
                    .joined(separator: " · "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            } else if content.isEmpty {
                Text(content.emptyText.isEmpty
                     ? content.heading
                     : content.emptyText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
            } else {
                Text(content.title)
                    .font(.headline.weight(
                        LiveOpStyle.fontWeight(spec)))
                    .lineLimit(
                        family == .systemSmall ? 2 : 1)
                ForEach(Array(content.lines.prefix(
                    family == .systemLarge ? 3
                        : family == .systemMedium
                            ? 2 : 1).enumerated()),
                        id: \.offset) { _, line in
                    Text(line)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
            if !content.footer.isEmpty {
                Text(content.footer)
                    .font(.caption.weight(
                        LiveOpStyle.fontWeight(spec)))
                    .foregroundStyle(accent)
                    .widgetAccentable()
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .topLeading)
    }
}

struct MomentHomeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: "MomentHomeWidget",
            provider: MomentHomeProvider()) { entry in
            MomentHomeWidgetView(entry: entry)
        }
        .configurationDisplayName("Moment")
        .description("最近笔记 / 今日待办 / 天气 / 新建")
        // 316 判别变量：families 只认探针
        // 已证的 systemSmall/Medium，
        // systemLarge/accessory 三型后置恢复。
        .supportedFamilies([
            .systemSmall, .systemMedium])
    }
}

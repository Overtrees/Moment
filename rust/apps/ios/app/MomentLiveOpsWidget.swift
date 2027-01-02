import AppIntents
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
        MomentWidgetSlot1()
        MomentWidgetSlot2()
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
        // 描边内缩半线宽：stroke 以路径为中心，
        // 不内缩则外半边溢出帧被岛区裁切
        // （2027-01-02 真机紧凑环右缘平切）。
        let ringLine: CGFloat = 2.5
        ZStack {
            Circle()
                .inset(by: ringLine / 2)
                .stroke(tint.opacity(0.25),
                        lineWidth: ringLine)
            Circle()
                .inset(by: ringLine / 2)
                .trim(from: 0, to: fraction)
                .stroke(
                    tint,
                    style: StrokeStyle(
                        lineWidth: ringLine,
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

/// 紧凑右侧计数单点：有总数认 done/total，
/// 无总数完成认 100%，其余认已完成数或
/// 省略号，右侧恒非空（历史环+计数形态）。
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
            // 锁屏 / 横幅呈现：徽章锚 + 标题行
            // （右侧：指纹短记优先、否则计数）+
            // 步名 + 进度（确定进度走条+计数；
            // 无总数时走不确定条）。
            let a = context.attributes
            let s = context.state
            let spec = LiveStyleSpec.decode(s.style)
            // 动态图标单点：更新帧 icon 优先、属性
            // 定格次之、皆空回落 kind（resolvedSymbol）。
            let icon = s.icon.isEmpty ? a.opIcon : s.icon
            let tintName = s.tint.isEmpty
                ? a.opTint : s.tint
            let tint = LiveOpStyle.tint(
                kind: a.opKind, phase: s.phase,
                tint: tintName, spec: spec)
            HStack(alignment: .center, spacing: 12) {
                LiveOpBadge(kind: a.opKind, phase: s.phase,
                            icon: icon,
                            tintName: tintName,
                            spec: spec)
                VStack(alignment: .leading, spacing: 4) {
                    HStack(
                        alignment: .firstTextBaseline,
                        spacing: 8
                    ) {
                        Text(s.title.isEmpty
                            ? a.opTitle : s.title)
                            .font(.system(size: 17
                                * LiveOpStyle
                                    .textScale(spec),
                                weight: .bold))
                            .lineLimit(1)
                        Spacer(minLength: 4)
                        if liveOpsShowsProgress(s),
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
            // 小字读作空黑条；compact leading 环
            // 中心 kind 图标、trailing 恒计数；
            // minimal 为 kind/阶段图标。
            let a = context.attributes
            let s = context.state
            let spec = LiveStyleSpec.decode(s.style)
            // 动态图标单点：更新帧 icon 优先、属性
            // 定格次之、皆空回落 kind（resolvedSymbol）。
            let icon = s.icon.isEmpty ? a.opIcon : s.icon
            let tintName = s.tint.isEmpty
                ? a.opTint : s.tint
            let tint = LiveOpStyle.tint(
                kind: a.opKind, phase: s.phase,
                tint: tintName, spec: spec)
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
                        icon: icon,
                        tintName: tintName, size: 30,
                        spec: spec)
                        .islandDark()
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(alignment: .leading,
                           spacing: 2) {
                        Text(s.title.isEmpty
                            ? a.opTitle : s.title)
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
                                    icon: icon,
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
                // 历史样式（2027-01-02 用户裁定用回）：
                // compactLeading 环 18、中心 kind/
                // 阶段图标；compactTrailing 恒计数，
                // 两侧夹摄像头短而满、不空。
                LiveOpProgressMark(
                    kind: a.opKind, phase: s.phase,
                    icon: icon,
                    tintName: tintName,
                    done: s.done, total: s.total,
                    size: 18, spec: spec)
                    .islandDark()
            } compactTrailing: {
                Text(liveOpsCount(s))
                    .font(.caption
                        .weight(.bold)
                        .monospacedDigit())
                    .foregroundStyle(tint)
                    .islandDark()
            } minimal: {
                // 最小态与紧凑态分形：无文字面，
                // 环放大至 22 独占圆区（紧凑态环
                // 18+右侧计数/步名），完成满环、
                // 失败停实测分数、等待暂停图标居中。
                LiveOpProgressMark(
                    kind: a.opKind, phase: s.phase,
                    icon: icon,
                    tintName: tintName,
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

// ── 通用槽位型（widget v1，2027-01-02
// 开放骨架）：iOS 小组件型须编译期登记，
// 插件型不能动态进图库——宿主预注册两槽
// 「扩展小组件」进图库小/中/大+锁屏，当前
// 生效插件声明（App Group 声明快照，主
// App 发布、此处只读）填充标题/图标/数据
// 源/版式/字段，内容认既有四型内容快照；
// 插件代码不进 appex。槽1 认声明首型、
// 槽2 认次型（仅一型时同认首型不空置）；
// 无生效声明槽位显空态指路扩展页设为当前。
struct WidgetSlotDecl {
    var title = ""
    var icon = ""
    var source = ""
    var layout = ""
    var fields: [String] = []
    var sizes: [String] = []

    static func load(slot: Int) -> WidgetSlotDecl? {
        guard let raw = WidgetSnapshotStore.read(
                "widget-decl.v1"),
              let data = raw.data(using: .utf8),
              let obj = (try? JSONSerialization
                .jsonObject(with: data))
                as? [String: Any],
              let kinds = obj["kinds"]
                as? [[String: Any]],
              !kinds.isEmpty
        else { return nil }
        let k = kinds[min(slot, kinds.count - 1)]
        guard let source = k["source"] as? String,
              ["recent", "pinned", "todo",
               "weather"].contains(source),
              let layout = k["layout"] as? String,
              ["list", "hero", "compact"]
                .contains(layout)
        else { return nil }
        var d = WidgetSlotDecl()
        d.title = k["title"] as? String ?? ""
        d.icon = k["icon"] as? String ?? ""
        d.source = source
        d.layout = layout
        d.fields = (k["fields"] as? [Any])?
            .compactMap { $0 as? String } ?? []
        d.sizes = (k["sizes"] as? [Any])?
            .compactMap { $0 as? String } ?? []
        return d
    }
}

/// 槽位图库名/空态五语（appex 不读语言包，
/// 认系统 Locale 同 typeName 口径）。
enum WidgetSlotText {
    static func name(_ slot: Int) -> String {
        let lang = Locale.current.identifier
        let base: String
        if lang.hasPrefix("zh-Hant")
            || lang.hasPrefix("zh-TW")
            || lang.hasPrefix("zh-HK") {
            base = "擴充小工具"
        } else if lang.hasPrefix("en") {
            base = "Extension widget"
        } else if lang.hasPrefix("ja") {
            base = "拡張ウィジェット"
        } else if lang.hasPrefix("ko") {
            base = "확장 위젯"
        } else {
            base = "扩展小组件"
        }
        return slot == 0 ? base : base + " 2"
    }
    static func description() -> String {
        let lang = Locale.current.identifier
        if lang.hasPrefix("en") {
            return "Shows the current extension widget"
        }
        if lang.hasPrefix("ja") {
            return "現在の拡張ウィジェットを表示"
        }
        if lang.hasPrefix("ko") {
            return "현재 확장 위젯 표시"
        }
        if lang.hasPrefix("zh-Hant")
            || lang.hasPrefix("zh-TW")
            || lang.hasPrefix("zh-HK") {
            return "顯示目前生效的擴充小工具"
        }
        return "显示当前生效的扩展小组件"
    }
    static func empty() -> String {
        let lang = Locale.current.identifier
        if lang.hasPrefix("en") {
            return "Set a plugin with a widget "
                + "declaration as current in "
                + "Extensions to show it here"
        }
        if lang.hasPrefix("ja") {
            return "拡張機能でウィジェット宣言の"
                + "あるプラグインを現在に設定すると"
                + "ここに表示されます"
        }
        if lang.hasPrefix("ko") {
            return "확장에서 위젯 선언이 있는 "
                + "플러그인을 현재로 설정하면 "
                + "여기에 표시됩니다"
        }
        if lang.hasPrefix("zh-Hant")
            || lang.hasPrefix("zh-TW")
            || lang.hasPrefix("zh-HK") {
            return "在擴充頁將帶小工具宣告的外掛"
                + "設為目前後，這裡顯示它的內容"
        }
        return "在扩展页将带小组件声明的插件"
            + "设为当前后，这里显示它的内容"
    }
    static func action() -> String {
        let lang = Locale.current.identifier
        if lang.hasPrefix("en") {
            return "Open Extensions"
        }
        if lang.hasPrefix("ja") {
            return "拡張機能を開く"
        }
        if lang.hasPrefix("ko") {
            return "확장 열기"
        }
        if lang.hasPrefix("zh-Hant")
            || lang.hasPrefix("zh-TW")
            || lang.hasPrefix("zh-HK") {
            return "去擴充頁設定"
        }
        return "去扩展页设置"
    }
}

struct MomentWidgetSlotProvider: TimelineProvider {
    let slot: Int
    private func entry() -> MomentHomeEntry {
        var e = MomentHomeEntry(date: Date(),
            spec: WidgetSnapshotStore.read(
                LiveStyleSpec.snapshotKey)
                .map(LiveStyleSpec.decode)
                ?? .fallback)
        if let decl = WidgetSlotDecl.load(
            slot: slot) {
            e.content = WidgetSnapshotStore.read(
                WidgetContentSnapshot.snapshotKey(
                    decl.source))
                .map {
                    WidgetContentSnapshot.decode(
                        $0, kind: decl.source)
                } ?? .fallback(decl.source)
            e.widgetTitle = decl.title
            e.widgetIcon = decl.icon
            e.widgetLayout = decl.layout
            e.widgetFields = decl.fields
            e.widgetSizes = decl.sizes
        } else {
            var c = WidgetContentSnapshot(
                kind: "recent")
            c.heading = WidgetSlotText.name(slot)
            c.emptyText = WidgetSlotText.empty()
            c.emptyAction = WidgetSlotText.action()
            c.emptyLink = "moment://home"
            e.content = c
            e.widgetTitle = c.heading
            e.widgetIcon = "puzzlepiece.extension"
            e.widgetLayout = "list"
        }
        return e
    }
    func placeholder(
        in context: Context
    ) -> MomentHomeEntry { entry() }
    func getSnapshot(
        in context: Context,
        completion: @escaping (MomentHomeEntry) -> Void
    ) { completion(entry()) }
    func getTimeline(
        in context: Context,
        completion: @escaping (
            Timeline<MomentHomeEntry>) -> Void
    ) {
        let next = Date().addingTimeInterval(1800)
        completion(Timeline(
            entries: [entry()], policy: .after(next)))
    }
}

private func slotWidget(
    _ slot: Int, id: String
) -> some WidgetConfiguration {
    StaticConfiguration(
        kind: id,
        provider: MomentWidgetSlotProvider(
            slot: slot)) { entry in
        MomentHomeWidgetView(entry: entry)
    }
    .configurationDisplayName(
        WidgetSlotText.name(slot))
    .description(WidgetSlotText.description())
    .supportedFamilies([
        .systemSmall, .systemMedium,
        .systemLarge, .accessoryCircular,
        .accessoryRectangular,
        .accessoryInline])
    .contentMarginsDisabled()
}

struct MomentWidgetSlot1: Widget {
    var body: some WidgetConfiguration {
        slotWidget(0, id: "MomentWidgetSlot1")
    }
}

struct MomentWidgetSlot2: Widget {
    var body: some WidgetConfiguration {
        slotWidget(1, id: "MomentWidgetSlot2")
    }
}

// 槽位版式体（compact/hero，widget v1）：
// 与四型同令牌同节奏，字段认声明子集。
extension MomentHomeWidgetView {
    /// 槽位 compact 版式（widget v1）：
    /// 主值一行（天气温度/首行标题）+计数/
    /// 细节次行，字段认声明子集；尺寸未声明
    /// 档同认此降级不空白。
    var compactBody: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(content.kind == "weather"
                    && entry.widgetField("temp")
                    && content.temp != nil
                ? "\(content.temp!)°"
                    + (entry.widgetField("condition")
                        && !content.condition.isEmpty
                        ? " " + content.condition : "")
                : content.title.isEmpty
                    ? content.emptyText : content.title)
                .font(.system(
                    size: (family == .systemSmall
                        ? 17 : 20) * scale,
                    weight: .semibold))
                .lineLimit(2)
            let sub = [entry.widgetField("count")
                    ? content.countLabel : "",
                entry.widgetField("detail")
                    ? content.rows.first?.detail ?? ""
                    : ""]
                .filter { !$0.isEmpty }
                .joined(separator: " · ")
            if !sub.isEmpty {
                Text(sub)
                    .font(.system(size: 12 * scale))
                    .foregroundStyle(LiveOpStyle.muted)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .leading)
    }

    /// 槽位 hero 版式：主值大字（天气温度/
    /// 首行标题）+摘要/细节/计数按声明字段
    /// 序下排，余行不显。
    var heroBody: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(content.kind == "weather"
                    && entry.widgetField("temp")
                    && content.temp != nil
                ? "\(content.temp!)°" : content.title)
                .font(.system(
                    size: (family == .systemSmall
                        ? 28 : 34) * scale,
                    weight: content.kind == "weather"
                        ? .regular : .semibold))
                .lineLimit(2)
            ForEach(entry.widgetFields, id: \.self) {
                field in
                let text: String = {
                    switch field {
                    case "condition":
                        return content.condition
                    case "excerpt":
                        return content.rows.first?
                            .excerpt ?? ""
                    case "detail":
                        return content.rows.first?
                            .detail ?? ""
                    case "count":
                        return content.countLabel
                    case "high":
                        return content.high.map {
                            "↑\($0)°" } ?? ""
                    case "low":
                        return content.low.map {
                            "↓\($0)°" } ?? ""
                    default: return ""
                    }
                }()
                if !text.isEmpty {
                    Text(text)
                        .font(.system(
                            size: 13 * scale))
                        .foregroundStyle(
                            LiveOpStyle.muted)
                        .lineLimit(2)
                }
            }
            if entry.widgetField("hourly"),
               !content.hourly.isEmpty {
                hourlyStrip
            }
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .topLeading)
    }

}

/// 待办交互式勾选（2027-01-02 A+B）：
/// appex 无库写通道，perform 只入 App
/// Group 指令队列+快照乐观置勾选态+
/// 时间线重载；主 App 回前台认领经既有
/// persist 落盘（WidgetContentChannel.
/// drainTodoCommands），数据一致认认领账。
struct ToggleTodoWidgetIntent: AppIntent {
    static var title: LocalizedStringResource =
        "完成待办"
    static var openAppWhenRun = false

    @Parameter(title: "笔记")
    var noteId: String
    @Parameter(title: "待办块")
    var blockId: String

    init() {
        noteId = ""
        blockId = ""
    }
    init(noteId: String, blockId: String) {
        self.noteId = noteId
        self.blockId = blockId
    }

    func perform() async throws
        -> some IntentResult {
        WidgetTodoCommand.enqueue(
            noteId: noteId, blockId: blockId)
        // 乐观置位：快照行置勾选、计数纯
        // 整数档递减（紧缩档认主 App 发布
        // 面校正，不在 appex 另造格式化）。
        let key = WidgetContentSnapshot
            .snapshotKey("todo")
        if let raw = WidgetSnapshotStore.read(key) {
            var snap = WidgetContentSnapshot
                .decode(raw, kind: "todo")
            if let i = snap.rows.firstIndex(
                where: { $0.blockId == blockId
                    && !$0.checked }) {
                snap.rows[i].checked = true
                let parts = snap.countLabel
                    .split(separator: " ",
                           maxSplits: 1)
                if let head = parts.first,
                   let n = Int(head), n > 0 {
                    snap.countLabel = "\(n - 1)"
                        + (parts.count > 1
                            ? " \(parts[1])" : "")
                }
                WidgetSnapshotStore.write(
                    key, snap.encoded)
            }
        }
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

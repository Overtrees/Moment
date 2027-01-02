import AppIntents
import SwiftUI
import WidgetKit

// ── 主屏小组件（2027-01-02 全型进图库）──
// 与 Live Activity 同 appex；最近笔记/置顶
// 笔记/今日待办/天气四型各独立 Widget 进
// 系统图库、小/中/大三档、默认生效，app 内
// 无内容源选型。内容/样式经 App Group 快照
// 按型下发（appex 只读），空数据认空态文案
// 永不空白；样式认主题插件 themeLayout.live
// 声明、随插件 index 更新。型名/描述逐型与
// 实际型对应，不一型冒充全型。

struct MomentHomeEntry: TimelineEntry {
    let date: Date
    var spec: LiveStyleSpec = .fallback
    var content: WidgetContentSnapshot = .fallback
    /// 图库配置定格（C 档可配置）：行数上限
    /// 0=认档位自动、待办隐藏已勾选、天气
    /// 逐时/来源显隐。只做有真实消费方的项。
    var rowCap = 0
    var hideChecked = false
    var showHourly = true
    var showSource = true
}

/// 显示行数配置（最近/置顶/待办共用枚举，
/// 消费方 rowLimit 取档位上限与配置小者）。
enum WidgetRowCap: String, AppEnum {
    case auto, two, three, five
    static var typeDisplayRepresentation:
        TypeDisplayRepresentation = "显示行数"
    static var caseDisplayRepresentations:
        [WidgetRowCap: DisplayRepresentation] = [
            .auto: "自动", .two: "2 行",
            .three: "3 行", .five: "5 行",
        ]
    var value: Int {
        switch self {
        case .auto: return 0
        case .two: return 2
        case .three: return 3
        case .five: return 5
        }
    }
}

struct RecentWidgetConfigIntent:
    WidgetConfigurationIntent {
    static var title: LocalizedStringResource =
        "最近笔记"
    @Parameter(title: "显示行数",
               default: .auto)
    var rows: WidgetRowCap
}
struct PinnedWidgetConfigIntent:
    WidgetConfigurationIntent {
    static var title: LocalizedStringResource =
        "置顶笔记"
    @Parameter(title: "显示行数",
               default: .auto)
    var rows: WidgetRowCap
}
struct TodoWidgetConfigIntent:
    WidgetConfigurationIntent {
    static var title: LocalizedStringResource =
        "今日待办"
    @Parameter(title: "显示行数",
               default: .auto)
    var rows: WidgetRowCap
    @Parameter(title: "隐藏已完成",
               default: false)
    var hideChecked: Bool
}
struct WeatherWidgetConfigIntent:
    WidgetConfigurationIntent {
    static var title: LocalizedStringResource =
        "天气"
    @Parameter(title: "显示逐时预报",
               default: true)
    var showHourly: Bool
    @Parameter(title: "显示数据来源",
               default: true)
    var showSource: Bool
}

/// 样式/内容读通道：App Group 快照（主 App
/// 写、此处只读；扩展禁读 ubiquity KV，
/// 2027-01-01 指南实测）。读不到回缺省
/// 永不空白，变更由主 App 写后重载时间线。
private func liveStyleFromSnapshot() -> LiveStyleSpec {
    WidgetSnapshotStore.read(LiveStyleSpec.snapshotKey)
        .map(LiveStyleSpec.decode) ?? .fallback
}

private func widgetContentFromSnapshot(
    _ kind: String
) -> WidgetContentSnapshot {
    WidgetSnapshotStore
        .read(WidgetContentSnapshot
            .snapshotKey(kind))
        .map {
            WidgetContentSnapshot.decode(
                $0, kind: kind)
        } ?? .fallback(kind)
}

private func homeEntry(
    _ kind: String
) -> MomentHomeEntry {
    MomentHomeEntry(date: Date(),
        spec: liveStyleFromSnapshot(),
        content: widgetContentFromSnapshot(kind))
}

// Provider 认 App Group 快照+图库配置
// （C 档 AppIntentConfiguration，四型各认
// 真实配置项，入口符号根治后恢复功能面）。
struct MomentHomeProvider<Intent:
    WidgetConfigurationIntent>:
    AppIntentTimelineProvider {
    let kind: String
    let configure: (Intent, inout MomentHomeEntry)
        -> Void
    func placeholder(
        in context: Context
    ) -> MomentHomeEntry {
        // 图库占位认示例不露真实标题（A+B）。
        MomentHomeEntry(date: Date(),
            spec: liveStyleFromSnapshot(),
            content: .preview(kind))
    }
    func snapshot(
        for configuration: Intent,
        in context: Context
    ) async -> MomentHomeEntry {
        var e = context.isPreview
            ? placeholder(in: context)
            : homeEntry(kind)
        configure(configuration, &e)
        return e
    }
    func timeline(
        for configuration: Intent,
        in context: Context
    ) async -> Timeline<MomentHomeEntry> {
        // 时间线刷新（A+B）：天气约 30 分钟、
        // 其余认整点，相对时间/日期不冻结；
        // 快照仍主 App 写、此处只读重渲染。
        let now = Date()
        let next: Date
        if kind == "weather" {
            next = now.addingTimeInterval(30 * 60)
        } else {
            next = Calendar.current.nextDate(
                after: now,
                matching: DateComponents(minute: 0),
                matchingPolicy: .nextTime)
                ?? now.addingTimeInterval(3600)
        }
        var e = homeEntry(kind)
        configure(configuration, &e)
        return Timeline(entries: [e],
                        policy: .after(next))
    }
}

struct MomentHomeWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.widgetRenderingMode) private var renderingMode
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    var entry: MomentHomeEntry
    private var spec: LiveStyleSpec { entry.spec }
    private var content: WidgetContentSnapshot { entry.content }
    private var accent: Color {
        spec.tint == "mono" ? .primary
            : LiveOpStyle.accentColor(spec)
    }
    /// 型图标单源：最近/置顶/待办/天气四型。
    private var kindSymbol: String {
        switch content.kind {
        case "pinned": return "pin.fill"
        case "todo": return "checklist"
        case "weather":
            return content.weatherSymbol.isEmpty
                ? "cloud.sun.fill"
                : content.weatherSymbol
        default: return "note.text"
        }
    }
    /// 页眉图标色单源：天气认状况色（晴琥珀/
    /// 雨蓝/雪冰蓝/雷紫/阴灰，认动态图标字形
    /// 派生不另存字段），其余三型认 accent。
    private var headerTint: Color {
        guard content.kind == "weather" else {
            return accent
        }
        let s = kindSymbol
        if s.contains("bolt") {
            return LiveOpStyle.dyn(0x7D4FC9, 0xB18CFF)
        }
        if s.contains("snow") || s.contains("sleet") {
            return LiveOpStyle.dyn(0x3E8FB0, 0x7FD4F2)
        }
        if s.contains("rain")
            || s.contains("drizzle") {
            return LiveOpStyle.dyn(0x2F6FD0, 0x6FB1FF)
        }
        if s.contains("sun") || s.contains("moon") {
            return LiveOpStyle.dyn(0xD98A00, 0xFFB340)
        }
        return LiveOpStyle.dyn(0x6E7B8B, 0xA9B6C4)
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
    /// 锁屏主数：天气认温度、其余认计数
    /// 数字（计数文案主 App 定格，此处只
    /// 取数不另造文案）。
    private var mainNumber: String {
        if content.kind == "weather",
           let temp = content.temp {
            return "\(temp)°"
        }
        // 计数位数限制认发布侧 Clock.count
        // 紧缩单源（123456→123.5k），此处只
        // 取首个计数词不另造截断/滤数字。
        let token = content.countLabel
            .split(separator: " ").first
            .map(String.init) ?? ""
        return token.isEmpty ? "0" : token
    }
    /// 锁屏矩形主/次行：主行认标题或温度
    /// 天气，次行认型名与细节/更新时刻。
    private var rectMain: String {
        if content.kind == "weather",
           let temp = content.temp {
            return "\(temp)° \(content.condition)"
        }
        return inlineText
    }
    private var rectSub: String {
        if content.kind == "weather" {
            return [content.city,
                    content.updatedLabel]
                .filter { !$0.isEmpty }
                .joined(separator: " · ")
        }
        let detail = content.rows.first?
            .detail ?? ""
        return [content.heading, detail]
            .filter { !$0.isEmpty }
            .joined(separator: " · ")
    }
    var body: some View {
        Group {
            switch family {
            case .accessoryCircular:
                VStack(spacing: 2) {
                    Image(systemName:
                        LiveOpStyle.glyph(
                            kindSymbol, spec: spec))
                        .font(.system(
                            size: 16 * min(scale, 1.15),
                            weight: LiveOpStyle
                                .fontWeight(spec)))
                    Text(mainNumber)
                        .font(.system(
                            size: 17 * min(scale, 1.15),
                            weight: .semibold))
                        .lineLimit(1)
                }
                .widgetAccentable()
                .accessibilityLabel(inlineText)
            case .accessoryRectangular:
                HStack(spacing: 8) {
                    Image(systemName:
                        LiveOpStyle.glyph(
                            kindSymbol, spec: spec))
                        .font(.system(
                            size: 18 * min(scale, 1.15),
                            weight: LiveOpStyle
                                .fontWeight(spec)))
                    VStack(alignment: .leading,
                           spacing: 2) {
                        Text(rectMain)
                            .font(.system(size: 15,
                                weight: .semibold))
                            .lineLimit(1)
                        if !rectSub.isEmpty {
                            Text(rectSub)
                                .font(.system(
                                    size: 11))
                                .foregroundStyle(
                                    .secondary)
                                .lineLimit(1)
                        }
                    }
                }
                .padding(.horizontal, 4)
                .widgetAccentable()
            case .accessoryInline:
                Label(inlineText,
                      systemImage: kindSymbol)
            default:
                systemBody
            }
        }
        .containerBackground(for: .widget) {
            // 令牌底色（2027-01-02 优化）：根色
            // 明暗双值，deep 叠强调淡染；plain
            // 透明；vibrant/accented 渲染模式认
            // 系统单色面不铺底防糊。
            if renderingMode != .fullColor
                || spec.background == "plain" {
                Color.clear
            } else if spec.background == "deep" {
                ZStack {
                    LiveOpStyle.widgetRoot(spec)
                    accent.opacity(0.22)
                }
            } else {
                LiveOpStyle.widgetRoot(spec)
            }
        }
        .widgetURL(URL(string: content.deepLink)
            ?? URL(string: "moment://home"))
    }

    /// 系统族内容面（2027-01-02 精细度敲定
    /// 效果图）：四型同令牌同节奏——内距小
    /// 14/中大 16、页眉图标槽 22/字形 15 无包裹、
    /// 型名 13 次级退后、主文 15、细节与
    /// 计数 11 次级；行高小 40/中 34/大
    /// 44、分隔线只在行间；小 2 行/中 3
    /// 行/大 6 行填满；天气温度小 40/中
    /// 44/大 56 三档恒主位；字号认
    /// textSize 槽位倍率同乘各令牌。
    /// 字阶单源（C 档动态字体+census 统一）：
    /// 样式 textSize 槽位倍率（插件偏好）与
    /// 系统 DynamicTypeSize（无障碍偏好）叠乘，
    /// 总倍率钳 1.35 防爆版——两偏好同向放大
    /// 不双算失控，档位行高/槽位同乘此值。
    private var scale: CGFloat {
        let dyn: CGFloat
        switch dynamicTypeSize {
        case .xSmall: dyn = 0.88
        case .small: dyn = 0.94
        case .medium: dyn = 1
        case .large: dyn = 1.06
        case .xLarge: dyn = 1.12
        case .xxLarge: dyn = 1.18
        case .xxxLarge: dyn = 1.24
        default: dyn = 1.3
        }
        // 固定高账（2027-01-02 中卡底部溢出）：
        // 系统族高小/中约 158、大约 354，scale
        // 上限档 1.35 时中档堆叠约 244 远超
        // 158。系统族总倍率钳 1.05（锁屏
        // accessory 另钳 1.15），高度账见
        // weatherBody 与 CC519 数值模型。
        let cap: CGFloat = family == .accessoryCircular
            || family == .accessoryRectangular
            || family == .accessoryInline ? 1.15 : 1.05
        return min(cap, min(1.35,
                   LiveOpStyle.textScale(spec) * dyn))
    }
    private var pad: CGFloat {
        family == .systemSmall ? 14 : 16
    }
    private var headerGap: CGFloat {
        // census+高度账：页眉下距小10/中8/大14，
        // 中档 158 高逐项算账后收 4 让逐时。
        family == .systemSmall ? 10
            : family == .systemMedium ? 8 : 14
    }
    private var rowHeight: CGFloat {
        // 大档标题+摘要两行（A+B）行高 58、
        // 5 行填满；小/中单行现行节奏。
        // 高度账：小44×2/中30×3/大54×5，
        // scale 上限 1.05 时三档均不超
        // 158/158/354（旧中34/大58 在
        // 158/354 口径下本就溢出）。
        (family == .systemSmall ? 44
            : family == .systemMedium ? 30
            : 54) * scale
    }
    private var rowLimit: Int {
        let familyCap = family == .systemLarge ? 5
            : family == .systemMedium ? 3 : 2
        // 配置行数只收窄不扩档（防爆版）。
        return entry.rowCap > 0
            ? min(familyCap, entry.rowCap)
            : familyCap
    }
    private var tempSize: CGFloat {
        // 高度账温度档：小38/中40/大58。
        (family == .systemSmall ? 38
            : family == .systemMedium ? 40
            : 58) * scale
    }
    /// 页眉计数胶囊文：小档只显数字、中大
    /// 档显全计数文案；天气温度已是主位、
    /// 页眉不重复计数。
    private var countPill: String {
        if content.kind == "weather"
            || content.countLabel.isEmpty {
            return ""
        }
        return family == .systemSmall
            ? mainNumber : content.countLabel
    }
    private var systemBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 7) {
                // 图标本体直显不包裹（2027-01-02
                // 用户裁定桌面小组件图标不用圆形
                // 包裹）：accent 本体色、槽位保
                // 22 对齐，字形放大补层级。
                Image(systemName: LiveOpStyle.glyph(
                    kindSymbol, spec: spec))
                    .font(.system(size: 16 * scale,
                        weight: LiveOpStyle
                            .fontWeight(spec)))
                    .foregroundStyle(headerTint)
                    .frame(width: 22 * scale,
                           height: 22 * scale)
                    .widgetAccentable()
                    .accessibilityHidden(true)
                Text(content.heading.isEmpty
                     ? "Moment" : content.heading)
                    .font(.system(size: 13 * scale,
                        weight: LiveOpStyle
                            .fontWeight(spec)))
                    .foregroundStyle(
                        LiveOpStyle.muted)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if content.kind == "weather",
                   family == .systemMedium,
                   !content.updatedLabel.isEmpty {
                    // 中档底行让逐时，更新时刻
                    // 并入页眉右（来源中档不显）。
                    Text(content.updatedLabel)
                        .font(.system(size: 11 * scale))
                        .foregroundStyle(
                            LiveOpStyle.muted)
                        .lineLimit(1)
                }
                if !countPill.isEmpty {
                    Text(countPill)
                        .font(.system(
                            size: 11 * scale,
                            weight: .semibold))
                        .foregroundStyle(accent)
                        .lineLimit(1)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        // 计数胶囊认内容特性保留
                        // （2027-01-02 用户更正）：
                        // accent 淡染底+本体字，
                        // 同族令牌不裸色。
                        .background(
                            accent.opacity(0.16),
                            in: Capsule())
                }
                if content.kind == "recent"
                    || content.kind == "pinned" {
                    // 新建直达（A+B）：页眉＋钮
                    // 认既有 new-note 深链漏斗。
                    Link(destination: URL(
                        string: "moment://new-note")!) {
                        Image(systemName: "plus")
                            .font(.system(
                                size: 16 * scale,
                                weight: LiveOpStyle
                                    .fontWeight(spec)))
                            .foregroundStyle(accent)
                            .frame(width: 22 * scale,
                                   height: 22 * scale)
                            .widgetAccentable()
                    }
                    .accessibilityLabel(
                        content.heading)
                }
            }
            .frame(height: 22 * scale)
            .padding(.bottom, headerGap)
            if content.kind == "weather",
               let temp = content.temp {
                weatherBody(temp)
            } else if content.isEmpty {
                emptyBody
            } else {
                rowsBody
            }
            Spacer(minLength: 0)
            if !content.footer.isEmpty,
               family == .systemLarge {
                Text(content.footer)
                    .font(.system(size: 11 * scale))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(pad)
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .topLeading)
    }

    private var rowsBody: some View {
        let rows = content.rows.isEmpty
            ? [WidgetRow(title: content.title,
                detail: "",
                noteId: content.noteId)]
                + content.lines.map {
                    WidgetRow(title: $0)
                }
            : content.rows
        let visible = entry.hideChecked
            ? rows.filter { !$0.checked } : rows
        let shown = Array(visible.prefix(rowLimit))
        return VStack(alignment: .leading,
                      spacing: 0) {
            ForEach(
                Array(shown.enumerated()),
                id: \.offset) { idx, row in
                if idx > 0 {
                    // 分隔线淡化、四型左缘与标题
                    // 对齐（待办认圆圈+间距槽）。
                    Divider()
                        .opacity(0.5)
                        .padding(.leading,
                            content.kind == "todo"
                                ? 23 * scale : 0)
                }
                HStack(spacing: 8) {
                    if content.kind == "todo" {
                        todoToggle(row)
                    }
                    Link(destination:
                        URL(string: row.noteId.isEmpty
                            ? content.deepLink
                            : "moment://note/\(row.noteId)")
                        ?? URL(string:
                            "moment://home")!) {
                        HStack(spacing: 8) {
                            VStack(alignment: .leading,
                                   spacing: 2) {
                                Text(row.title)
                                    .font(.system(
                                        size: 15 * scale,
                                        weight: LiveOpStyle
                                            .fontWeight(spec)))
                                    .foregroundStyle(
                                        row.checked
                                        ? LiveOpStyle.muted
                                        : .primary)
                                    .strikethrough(
                                        row.checked)
                                    .lineLimit(1)
                                if family == .systemLarge,
                                   !row.excerpt.isEmpty {
                                    Text(row.excerpt)
                                        .font(.system(
                                            size: 11 * scale))
                                        .foregroundStyle(
                                            LiveOpStyle.muted)
                                        .lineLimit(1)
                                }
                            }
                            Spacer(minLength: 8)
                            if !row.detail.isEmpty {
                                Text(row.detail)
                                    .font(.system(
                                        size: 11 * scale))
                                    .foregroundStyle(
                                        LiveOpStyle.muted)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
                .frame(height: rowHeight)
            }
        }
    }

    /// 待办勾选钮（A+B 交互式）：认
    /// ToggleTodoWidgetIntent 入队+乐观置位；
    /// 已勾/无块 id 只呈现不重复触发。
    @ViewBuilder
    private func todoToggle(
        _ row: WidgetRow
    ) -> some View {
        let glyph = row.checked
            ? "checkmark.circle.fill" : "circle"
        if row.checked || row.blockId.isEmpty {
            Image(systemName: glyph)
                .font(.system(size: 15 * scale))
                .foregroundStyle(
                    row.checked ? accent
                        : LiveOpStyle.muted)
                .widgetAccentable()
        } else {
            Button(intent: ToggleTodoWidgetIntent(
                noteId: row.noteId,
                blockId: row.blockId)) {
                Image(systemName: glyph)
                    .font(.system(size: 15 * scale))
                    .foregroundStyle(accent)
                    .widgetAccentable()
            }
            .buttonStyle(.plain)
            .accessibilityLabel(row.title)
        }
    }

    private var emptyBody: some View {
        // 空态去与页眉重复大图标（A+B），
        // 只留文案+动作。
        VStack(alignment: .leading, spacing: 8) {
            Text(content.emptyText.isEmpty
                 ? content.heading
                 : content.emptyText)
                .font(.system(size: 13 * scale))
                .foregroundStyle(.secondary)
                .lineLimit(2)
            if !content.emptyAction.isEmpty {
                Text(content.emptyAction)
                    .font(.system(size: 14 * scale,
                        weight: LiveOpStyle
                            .fontWeight(spec)))
                    .foregroundStyle(accent)
                    .widgetAccentable()
                    .lineLimit(1)
            }
        }
    }

    private func weatherBody(
        _ temp: Int
    ) -> some View {
        // 高度账重排（2027-01-02 中卡溢出，
        // 行高按字号×1.21、scale 上限 1.05）：
        // 中158=内距32+页眉23+下距8+温度行
        // 51+距4+逐时31≈149；小158=内距28
        // +页眉23+下距10+温度行48+距4+城市
        // 19+距4+更新14≈150；大354≈266。
        // 温度与高低温/城市同行，逐时中档去
        // 图标两行，底行中档并页眉、小档只
        // 更新、大档更新+来源。
        VStack(alignment: .leading,
               spacing: family == .systemLarge
                   ? 6 : 4) {
            HStack(alignment: .center, spacing: 8) {
                Text("\(temp)°")
                    .font(.system(size: tempSize,
                        weight: LiveOpStyle
                            .fontWeight(spec)))
                    .lineLimit(1)
                Spacer(minLength: 0)
                VStack(alignment: .trailing,
                       spacing: 2) {
                    if let high = content.high,
                       let low = content.low {
                        if family == .systemSmall {
                            Text("↑\(high)°")
                            Text("↓\(low)°")
                        } else {
                            Text("↑\(high)° ↓\(low)°")
                        }
                    }
                    if family != .systemSmall {
                        Text([content.city,
                              content.condition]
                            .filter { !$0.isEmpty }
                            .joined(separator: " "))
                    }
                }
                .font(.system(size: 13 * scale,
                    weight: .semibold))
                .foregroundStyle(LiveOpStyle.muted)
                .lineLimit(1)
            }
            if family == .systemSmall {
                Text([content.city,
                      content.condition]
                    .filter { !$0.isEmpty }
                    .joined(separator: " "))
                    .font(.system(size: 15 * scale,
                        weight: LiveOpStyle
                            .fontWeight(spec)))
                    .lineLimit(1)
            }
            if entry.showHourly,
               family != .systemSmall,
               !content.hourly.isEmpty {
                if family == .systemLarge {
                    Spacer(minLength: 8)
                }
                hourlyStrip
                    .padding(.top,
                        family == .systemLarge ? 6 : 0)
            }
            if family != .systemMedium {
                Spacer(minLength: 8)
            }
            if family != .systemMedium,
               !content.updatedLabel.isEmpty
                || (family == .systemLarge
                    && entry.showSource
                    && !content.sourceLabel.isEmpty) {
                HStack(spacing: 6) {
                    if !content.updatedLabel
                        .isEmpty {
                        Text(content.updatedLabel)
                    }
                    Spacer(minLength: 0)
                    if entry.showSource,
                       !content.sourceLabel
                        .isEmpty {
                        Text(content.sourceLabel)
                    }
                }
                .font(.system(size: 11 * scale))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }
        }
    }

    /// 逐时横排：时标/图标/温度三行一列，
    /// 中档 5 时段、大档 6 时段等分填满。
    private var hourlyStrip: some View {
        let count = family == .systemLarge ? 6 : 5
        return HStack(spacing: 0) {
            ForEach(
                Array(content.hourly
                    .prefix(count).enumerated()),
                id: \.offset) { _, h in
                VStack(spacing: 3) {
                    Text(h.label)
                        .font(.system(
                            size: (family
                                == .systemLarge
                                ? 13 : 11) * scale))
                        .foregroundStyle(
                            LiveOpStyle.muted)
                    if family == .systemLarge {
                        Image(systemName:
                            LiveOpStyle.glyph(
                                h.symbol, spec: spec))
                            .font(.system(
                                size: 18 * scale))
                            .foregroundStyle(headerTint)
                            .widgetAccentable()
                    }
                    Text("\(h.temp)°")
                        .font(.system(
                            size: (family
                                == .systemLarge
                                ? 15 : 13) * scale,
                            weight: .semibold))
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

/// 型别 Widget 单源：kind 标识/图库名/描述
/// 逐型对应、五语认 Locale 表；最近型保留
/// 存量 kind 标识。尺寸认骨架声明小/中/大
/// +锁屏 accessory 三档（2027-01-02 优化
/// 声明，呈现代码同批在位不留死面）。
private func kindWidget<Intent:
    WidgetConfigurationIntent>(
    _ kind: String, id: String,
    intent: Intent.Type,
    configure: @escaping (Intent,
        inout MomentHomeEntry) -> Void
) -> some WidgetConfiguration {
    AppIntentConfiguration(
        kind: id, intent: intent,
        provider: MomentHomeProvider(
            kind: kind, configure: configure)) {
        entry in
        MomentHomeWidgetView(entry: entry)
    }
    // 图库名只留型名（2027-01-02 用户照片：
    // Moment 前缀与图库 app 名重复冗余）。
    .configurationDisplayName(
        WidgetContentSnapshot.typeName(kind))
    .description(
        WidgetContentSnapshot
            .typeDescription(kind))
    .supportedFamilies([
        .systemSmall, .systemMedium,
        .systemLarge, .accessoryCircular,
        .accessoryRectangular,
        .accessoryInline])
    // 内距认精细度令牌单源（小 14/中大
    // 16），关系统默认边距防双内距。
    .contentMarginsDisabled()
}

struct MomentRecentWidget: Widget {
    var body: some WidgetConfiguration {
        kindWidget("recent",
            id: "MomentHomeWidget",
            intent: RecentWidgetConfigIntent.self) {
            cfg, e in e.rowCap = cfg.rows.value
        }
    }
}

struct MomentPinnedWidget: Widget {
    var body: some WidgetConfiguration {
        kindWidget("pinned",
            id: "MomentPinnedWidget",
            intent: PinnedWidgetConfigIntent.self) {
            cfg, e in e.rowCap = cfg.rows.value
        }
    }
}

struct MomentTodoWidget: Widget {
    var body: some WidgetConfiguration {
        kindWidget("todo",
            id: "MomentTodoWidget",
            intent: TodoWidgetConfigIntent.self) {
            cfg, e in
            e.rowCap = cfg.rows.value
            e.hideChecked = cfg.hideChecked
        }
    }
}

struct MomentWeatherWidget: Widget {
    var body: some WidgetConfiguration {
        kindWidget("weather",
            id: "MomentWeatherWidget",
            intent: WeatherWidgetConfigIntent.self) {
            cfg, e in
            e.showHourly = cfg.showHourly
            e.showSource = cfg.showSource
        }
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

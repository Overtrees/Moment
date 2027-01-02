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

// Provider 认 App Group 快照（入口符号
// 根治后恢复功能面，2027-01-01）。
struct MomentHomeProvider: TimelineProvider {
    let kind: String
    func placeholder(in context: Context) -> MomentHomeEntry {
        homeEntry(kind)
    }
    func getSnapshot(in context: Context,
                     completion: @escaping (MomentHomeEntry) -> Void) {
        completion(homeEntry(kind))
    }
    func getTimeline(in context: Context,
                     completion: @escaping (Timeline<MomentHomeEntry>) -> Void) {
        completion(Timeline(entries: [homeEntry(kind)],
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
        let digits = content.countLabel
            .filter { $0.isNumber }
        return digits.isEmpty ? "0" : digits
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
                        .font(.system(size: 15,
                            weight: LiveOpStyle
                                .fontWeight(spec)))
                    Text(mainNumber)
                        .font(.system(size: 16,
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
                        .font(.system(size: 18,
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
    private var scale: CGFloat {
        LiveOpStyle.textScale(spec)
    }
    private var pad: CGFloat {
        family == .systemSmall ? 14 : 16
    }
    private var headerGap: CGFloat {
        family == .systemSmall ? 12
            : family == .systemMedium ? 14 : 16
    }
    private var rowHeight: CGFloat {
        (family == .systemSmall ? 40
            : family == .systemMedium ? 34
            : 44) * scale
    }
    private var rowLimit: Int {
        family == .systemLarge ? 6
            : family == .systemMedium ? 3 : 2
    }
    private var tempSize: CGFloat {
        (family == .systemSmall ? 40
            : family == .systemMedium ? 44
            : 56) * scale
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
                    .font(.system(size: 15 * scale,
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
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
                if !countPill.isEmpty {
                    Text(countPill)
                        .font(.system(
                            size: 11 * scale,
                            weight: .semibold))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(
                            Color.secondary
                                .opacity(0.12),
                            in: Capsule())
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
        let shown = Array(rows.prefix(rowLimit))
        return VStack(alignment: .leading,
                      spacing: 0) {
            ForEach(
                Array(shown.enumerated()),
                id: \.offset) { idx, row in
                if idx > 0 {
                    Divider()
                        .padding(.leading,
                            content.kind == "todo"
                                ? 23 * scale : 0)
                }
                Link(destination:
                    URL(string: row.noteId.isEmpty
                        ? content.deepLink
                        : "moment://note/\(row.noteId)")
                    ?? URL(string:
                        "moment://home")!) {
                    HStack(spacing: 8) {
                        if content.kind == "todo" {
                            Image(systemName:
                                "circle")
                                .font(.system(
                                    size: 15 * scale))
                                .foregroundStyle(
                                    accent)
                                .widgetAccentable()
                        }
                        Text(row.title)
                            .font(.system(
                                size: 15 * scale,
                                weight: LiveOpStyle
                                    .fontWeight(spec)))
                            .lineLimit(1)
                        Spacer(minLength: 8)
                        if !row.detail.isEmpty {
                            Text(row.detail)
                                .font(.system(
                                    size: 11 * scale))
                                .foregroundStyle(
                                    .secondary)
                                .lineLimit(1)
                        }
                    }
                    .frame(height: rowHeight)
                }
            }
        }
    }

    private var emptyBody: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: LiveOpStyle.glyph(
                kindSymbol, spec: spec))
                .font(.system(size: 22 * scale))
                .foregroundStyle(accent)
                .widgetAccentable()
                .accessibilityHidden(true)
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
        VStack(alignment: .leading, spacing: 6) {
            Text("\(temp)°")
                .font(.system(size: tempSize,
                    weight: LiveOpStyle
                        .fontWeight(spec)))
                .lineLimit(1)
            Text([content.city, content.condition]
                .filter { !$0.isEmpty }
                .joined(separator: " "))
                .font(.system(size: 15 * scale,
                    weight: LiveOpStyle
                        .fontWeight(spec)))
                .lineLimit(1)
            if !content.updatedLabel.isEmpty
                || !content.sourceLabel.isEmpty {
                HStack(spacing: 6) {
                    if !content.updatedLabel
                        .isEmpty {
                        Text(content.updatedLabel)
                    }
                    Spacer(minLength: 0)
                    if family != .systemSmall,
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
}

/// 型别 Widget 单源：kind 标识/图库名/描述
/// 逐型对应、五语认 Locale 表；最近型保留
/// 存量 kind 标识。尺寸认骨架声明小/中/大
/// +锁屏 accessory 三档（2027-01-02 优化
/// 声明，呈现代码同批在位不留死面）。
private func kindWidget(
    _ kind: String, id: String
) -> some WidgetConfiguration {
    StaticConfiguration(
        kind: id,
        provider: MomentHomeProvider(kind: kind)) {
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
            id: "MomentHomeWidget")
    }
}

struct MomentPinnedWidget: Widget {
    var body: some WidgetConfiguration {
        kindWidget("pinned",
            id: "MomentPinnedWidget")
    }
}

struct MomentTodoWidget: Widget {
    var body: some WidgetConfiguration {
        kindWidget("todo",
            id: "MomentTodoWidget")
    }
}

struct MomentWeatherWidget: Widget {
    var body: some WidgetConfiguration {
        kindWidget("weather",
            id: "MomentWeatherWidget")
    }
}

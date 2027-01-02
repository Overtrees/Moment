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
        case "weather": return "cloud.sun.fill"
        default: return "note.text"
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

    /// 系统族内容面（2027-01-02 优化敲定）：
    /// 型名粗体主层级+右侧计数，图标降小圆
    /// 徽章；逐行标题+细节、逐行深链；待办
    /// 勾选圈、置顶标记、天气时效来源为逐型
    /// 特征；空态图标+文案+动作句；字号认
    /// textSize 槽位倍率。
    private var scale: CGFloat {
        LiveOpStyle.textScale(spec)
    }
    private var rowLimit: Int {
        family == .systemLarge ? 4
            : family == .systemMedium ? 2 : 1
    }
    private var systemBody: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: LiveOpStyle.glyph(
                    kindSymbol, spec: spec))
                    .font(.system(size: 11 * scale,
                        weight: LiveOpStyle
                            .fontWeight(spec)))
                    .foregroundStyle(.white)
                    .frame(width: 20 * scale,
                           height: 20 * scale)
                    .background(accent,
                        in: Circle())
                    .widgetAccentable()
                    .accessibilityHidden(true)
                Text(content.heading.isEmpty
                     ? "Moment" : content.heading)
                    .font(.system(size: 15 * scale,
                        weight: LiveOpStyle
                            .fontWeight(spec)))
                    .lineLimit(1)
                Spacer(minLength: 0)
                if !content.countLabel.isEmpty {
                    Text(content.countLabel)
                        .font(.system(
                            size: 12 * scale))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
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
                    .font(.system(size: 12 * scale))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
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
        return ForEach(
            Array(rows.prefix(rowLimit)
                .enumerated()),
            id: \.offset) { _, row in
            Link(destination:
                URL(string: row.noteId.isEmpty
                    ? content.deepLink
                    : "moment://note/\(row.noteId)")
                ?? URL(string: "moment://home")!) {
                HStack(spacing: 6) {
                    if content.kind == "todo" {
                        Image(systemName: "circle")
                            .font(.system(
                                size: 13 * scale))
                            .foregroundStyle(accent)
                            .widgetAccentable()
                    }
                    Text(row.title)
                        .font(.system(
                            size: 14 * scale,
                            weight: LiveOpStyle
                                .fontWeight(spec)))
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    if !row.detail.isEmpty {
                        Text(row.detail)
                            .font(.system(
                                size: 12 * scale))
                            .foregroundStyle(
                                .secondary)
                            .lineLimit(1)
                    }
                }
            }
        }
    }

    private var emptyBody: some View {
        VStack(alignment: .leading, spacing: 4) {
            Image(systemName: LiveOpStyle.glyph(
                kindSymbol, spec: spec))
                .font(.system(size: 20 * scale))
                .foregroundStyle(accent)
                .widgetAccentable()
                .accessibilityHidden(true)
            Text(content.emptyText.isEmpty
                 ? content.heading
                 : content.emptyText)
                .font(.system(size: 14 * scale))
                .foregroundStyle(.secondary)
                .lineLimit(2)
            if !content.emptyAction.isEmpty {
                Text(content.emptyAction)
                    .font(.system(size: 12 * scale,
                        weight: LiveOpStyle
                            .fontWeight(spec)))
                    .foregroundStyle(accent)
                    .widgetAccentable()
                    .lineLimit(1)
            }
        }
    }

    @ViewBuilder
    private func weatherBody(
        _ temp: Int
    ) -> some View {
        Text([content.city, content.condition]
            .filter { !$0.isEmpty }
            .joined(separator: " "))
            .font(.system(size: 14 * scale,
                weight: LiveOpStyle
                    .fontWeight(spec)))
            .lineLimit(1)
        if family != .systemSmall,
           !content.updatedLabel.isEmpty
            || !content.sourceLabel.isEmpty {
            HStack(spacing: 6) {
                if !content.updatedLabel.isEmpty {
                    Text(content.updatedLabel)
                }
                Spacer(minLength: 0)
                if !content.sourceLabel.isEmpty {
                    Text(content.sourceLabel)
                }
            }
            .font(.system(size: 12 * scale))
            .foregroundStyle(.secondary)
            .lineLimit(1)
        }
        if family == .systemLarge {
            Text("\(temp)°")
                .font(.system(size: 44 * scale,
                    weight: LiveOpStyle
                        .fontWeight(spec)))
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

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
            if spec.background == "plain" {
                Color.clear
            } else {
                accent.opacity(
                    spec.background == "deep"
                        ? 0.22 : 0.10)
            }
        }
        .widgetURL(URL(string: content.deepLink)
            ?? URL(string: "moment://home"))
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

/// 型别 Widget 单源：kind 标识/图库名/描述
/// 逐型对应；最近型保留存量 kind 标识，已
/// 添加组件不丢。尺寸认骨架声明小/中/大。
private func kindWidget(
    _ kind: String, id: String,
    description: String
) -> some WidgetConfiguration {
    StaticConfiguration(
        kind: id,
        provider: MomentHomeProvider(kind: kind)) {
        entry in
        MomentHomeWidgetView(entry: entry)
    }
    .configurationDisplayName(
        "Moment "
        + WidgetContentSnapshot.typeName(kind))
    .description(description)
    .supportedFamilies([
        .systemSmall, .systemMedium,
        .systemLarge])
}

struct MomentRecentWidget: Widget {
    var body: some WidgetConfiguration {
        kindWidget("recent",
            id: "MomentHomeWidget",
            description: "显示最近编辑的笔记")
    }
}

struct MomentPinnedWidget: Widget {
    var body: some WidgetConfiguration {
        kindWidget("pinned",
            id: "MomentPinnedWidget",
            description: "显示置顶的笔记")
    }
}

struct MomentTodoWidget: Widget {
    var body: some WidgetConfiguration {
        kindWidget("todo",
            id: "MomentTodoWidget",
            description: "显示未完成的待办")
    }
}

struct MomentWeatherWidget: Widget {
    var body: some WidgetConfiguration {
        kindWidget("weather",
            id: "MomentWeatherWidget",
            description: "显示当前天气")
    }
}

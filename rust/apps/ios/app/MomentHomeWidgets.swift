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
    /// 通用槽位声明填充（widget v1）：当前
    /// 生效插件声明经 App Group 声明快照下发
    /// （appex 只读、不执行插件代码）；字段
    /// 空 = 非槽位型恒全字段现行形态。
    var widgetTitle = ""
    var widgetIcon = ""
    var widgetLayout = ""
    var widgetFields: [String] = []
    var widgetSizes: [String] = []
    var isWidgetSlot: Bool { !widgetLayout.isEmpty }
    func widgetField(_ f: String) -> Bool {
        widgetFields.isEmpty
            || widgetFields.contains(f)
    }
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
            .three: "3 行", .five: "5 行"]
    var value: Int {
        switch self {
        case .auto: return 0
        case .two: return 2
        case .three: return 3
        case .five: return 5
        }
    }
}

// 四型配置意图（2027-01-02 恢复）：processor
// 已建立 WidgetConfigurationIntent 形态（参数
// 枚举/默认值入 appex Metadata actions 面、
// 严格模式生成，10-tail 硬断言），不再 relax
// 留出致桌面脱敏占位。isDiscoverable=false
// 认 Xcode 模板口径（配置面非 Shortcuts 动作）。
struct RecentWidgetConfigIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "最近笔记"
    static var isDiscoverable = false
    @Parameter(title: "显示行数", default: .auto)
    var rows: WidgetRowCap
}
struct PinnedWidgetConfigIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "置顶笔记"
    static var isDiscoverable = false
    @Parameter(title: "显示行数", default: .auto)
    var rows: WidgetRowCap
}
struct TodoWidgetConfigIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "今日待办"
    static var isDiscoverable = false
    @Parameter(title: "显示行数", default: .auto)
    var rows: WidgetRowCap
    @Parameter(title: "隐藏已完成", default: false)
    var hideChecked: Bool
}
struct WeatherWidgetConfigIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "天气"
    static var isDiscoverable = false
    @Parameter(title: "显示逐时预报", default: true)
    var showHourly: Bool
    @Parameter(title: "显示数据来源", default: true)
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
// 真实配置项；配置意图元数据由 processor
// 严格模式生成入 appex，见上方四型注）。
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

/// 新建圆钮字形 A 斜铅笔+纸（2027-01-02
/// 用户选定）：自绘 Path 不套 SF——纸轮廓
/// 左下、斜铅笔右上压纸，笔尖落纸面；
/// 坐标认单位盒比例，三档同形缩放。
private struct PencilPaperGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        func p(_ x: CGFloat, _ y: CGFloat)
            -> CGPoint {
            CGPoint(x: rect.minX + x * w,
                    y: rect.minY + y * h)
        }
        var path = Path()
        // 纸：顶边止于铅笔前、右边止于笔下，
        // 不与笔身交叉成乱线。
        path.move(to: p(0.52, 0.28))
        path.addLine(to: p(0.16, 0.28))
        path.addQuadCurve(to: p(0.08, 0.36),
                          control: p(0.08, 0.28))
        path.addLine(to: p(0.08, 0.84))
        path.addQuadCurve(to: p(0.16, 0.92),
                          control: p(0.08, 0.92))
        path.addLine(to: p(0.60, 0.92))
        path.addQuadCurve(to: p(0.68, 0.84),
                          control: p(0.68, 0.92))
        path.addLine(to: p(0.68, 0.60))
        // 斜铅笔：笔尖落纸面、笔尾右上，
        // 尾端一横认橡皮分界。
        path.move(to: p(0.42, 0.62))
        path.addLine(to: p(0.63, 0.57))
        path.addLine(to: p(0.92, 0.28))
        path.addLine(to: p(0.76, 0.12))
        path.addLine(to: p(0.47, 0.42))
        path.closeSubpath()
        path.move(to: p(0.69, 0.20))
        path.addLine(to: p(0.84, 0.35))
        return path
    }
}

struct MomentHomeWidgetView: View {
    @Environment(\.widgetFamily) var family
    @Environment(\.widgetRenderingMode) private var renderingMode
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    var entry: MomentHomeEntry
    private var spec: LiveStyleSpec { entry.spec }
    var content: WidgetContentSnapshot { entry.content }
    private var accent: Color {
        spec.tint == "mono" ? .primary
            : LiveOpStyle.accentColor(spec)
    }
    /// 型图标单源：最近/置顶/待办/天气四型。
    private var kindSymbol: String {
        if entry.isWidgetSlot,
           !entry.widgetIcon.isEmpty {
            return entry.widgetIcon
        }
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
    /// 派生不另存字段），其余三型认 accent；
    /// mono 档全型回落 primary 黑白（天气
    /// 状况色同账，不留彩色例外）。
    private var headerTint: Color {
        if spec.tint == "mono" { return .primary }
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
    var scale: CGFloat {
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
        family == .systemSmall ? 12 : 16
    }
    private var headerGap: CGFloat {
        // 页眉下距小6/中8/大14：新建圆钮
        // 直径收至标题同高 20、页眉高认
        // 图标槽小20/中大22 后下距等量
        // 补偿，页眉总高账不变，行型
        // 小155.1/中157.7/大352.8 入158/354。
        family == .systemSmall ? 6
            : family == .systemMedium ? 8 : 14
    }
    private var headerHeight: CGFloat {
        (family == .systemSmall ? 20 : 22)
            * scale
    }
    /// 新建圆钮（2027-01-02 用户选 A 斜
    /// 铅笔+纸）：直径三档同 20 对齐页眉
    /// 标题（型名 13pt 行高约15.7、计数
    /// 胶囊高约19，圆钮与胶囊同高不突兀，
    /// 标题三档同字号故直径不分档）；字形
    /// 自绘 PencilPaperGlyph 占圆径约62%
    /// 同心居中、线宽1.5；accent 淡染底
    /// 与计数胶囊同族、mono 认黑白，
    /// 整圆为热区。
    private var pencilDiameter: CGFloat {
        20 * scale
    }
    private var pencilGlyphSize: CGFloat {
        pencilDiameter * 0.62
    }
    private var pencilLine: CGFloat {
        1.5 * scale
    }
    private func rowHeight(_ shown: Int) -> CGFloat {
        // 高度账：小33×3/中30×3/大54×5，
        // scale 上限 1.05 均入 158/158/354。
        // 中档行数不足不留大空（2027-01-02
        // 真机置顶中档单行下半空）：1 行72
        // 认摘要两行、2 行42 认摘要一行，
        // 内容区高96 内填底不溢。
        if family == .systemMedium {
            return (shown <= 1 ? 72
                : shown == 2 ? 42 : 30) * scale
        }
        return (family == .systemSmall ? 33
            : 54) * scale
    }
    private var rowLimit: Int {
        let familyCap = family == .systemLarge ? 5
            : family == .systemMedium ? 3 : 3
        // 配置行数只收窄不扩档（防爆版）。
        return entry.rowCap > 0
            ? min(familyCap, entry.rowCap)
            : familyCap
    }
    private var tempSize: CGFloat {
        // 高度账温度档：小38/中40/大58。
        (family == .systemSmall ? 36
            : family == .systemMedium ? 40
            : 58) * scale
    }
    /// 页眉计数胶囊文：小档只显数字、中大
    /// 档显全计数文案；天气温度已是主位、
    /// 页眉不重复计数。
    private var countPill: String {
        if !entry.widgetField("count") { return "" }
        if content.kind == "weather"
            || content.countLabel.isEmpty {
            return ""
        }
        // 小档页眉减法（2027-01-02 真机照片
        // 型名/胶囊双截断）：最近/置顶小档
        // 只留型名+新建钮，计数让位；
        // 待办无新建钮，计数纯数字保留。
        if family == .systemSmall,
           content.kind == "recent"
            || content.kind == "pinned" {
            return ""
        }
        return family == .systemSmall
            ? mainNumber : content.countLabel
    }
    /// 页眉文：天气型图标旁认当前位置+状况
    /// （2027-01-02 用户裁定去「天气」型名，
    /// 位置状况上页眉、下方去重）；无数据
    /// 回落型名，其余型认型名。
    private var headerText: String {
        if entry.isWidgetSlot,
           !entry.widgetTitle.isEmpty {
            return entry.widgetTitle
        }
        if content.kind == "weather" {
            let place = [content.city,
                         content.condition]
                .filter { !$0.isEmpty }
                .joined(separator: " ")
            if !place.isEmpty { return place }
        }
        return content.heading.isEmpty
            ? "Moment" : content.heading
    }
    /// 页眉型图标显隐（2027-01-02 评估落码）：
    /// 小档最近/置顶/待办撤图标（槽+距 27pt
    /// 约内区宽 20%，型名已表意，宽给型名/
    /// 计数不截断）；天气图标带状况色扫视
    /// 价值高三档保留；中/大档宽裕全保留。
    /// 待办圈/新建钮功能件不在此列恒保留。
    private var showHeaderIcon: Bool {
        family != .systemSmall
            || content.kind == "weather"
    }
    private var systemBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 7) {
                // 图标本体直显不包裹（2027-01-02
                // 用户裁定桌面小组件图标不用圆形
                // 包裹）：accent 本体色、槽位保
                // 22 对齐，字形放大补层级。小档
                // 三型撤图标认 showHeaderIcon。
                if showHeaderIcon {
                    Image(systemName: LiveOpStyle.glyph(
                        kindSymbol, spec: spec))
                        .font(.system(size: 16 * scale,
                            weight: LiveOpStyle
                                .fontWeight(spec)))
                        .foregroundStyle(headerTint)
                        .frame(width: (family == .systemSmall ? 20 : 22) * scale,
                               height: (family == .systemSmall ? 20 : 22) * scale)
                        .widgetAccentable()
                        .accessibilityHidden(true)
                }
                Text(headerText)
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
                        .fixedSize(horizontal: true,
                                   vertical: false)
                        .background(
                            accent.opacity(0.16),
                            in: Capsule())
                }
                if content.kind == "recent"
                    || content.kind == "pinned" {
                    // 新建直达：页眉铅笔圆钮认
                    // 既有 new-note 深链，整圆热区。
                    Link(destination: URL(
                        string: "moment://new-note")!) {
                        PencilPaperGlyph()
                            .stroke(style: StrokeStyle(
                                lineWidth: pencilLine,
                                lineCap: .round,
                                lineJoin: .round))
                            .frame(
                                width: pencilGlyphSize,
                                height: pencilGlyphSize)
                            .foregroundStyle(accent)
                            .frame(width: pencilDiameter,
                                   height: pencilDiameter)
                            .background(
                                accent.opacity(0.16),
                                in: Circle())
                            .contentShape(Circle())
                            .widgetAccentable()
                    }
                    .accessibilityLabel(
                        content.heading)
                }
            }
            .frame(height: headerHeight)
            .padding(.bottom, headerGap)
            if entry.isWidgetSlot
                && (entry.widgetLayout == "compact"
                    || !entry.widgetSizes.isEmpty
                        && !entry.widgetSizes.contains(
                            family == .systemSmall
                                ? "small"
                                : family == .systemMedium
                                    ? "medium" : "large")) {
                compactBody
            } else if entry.isWidgetSlot
                && entry.widgetLayout == "hero"
                && !content.isEmpty {
                heroBody
            } else if content.kind == "weather",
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
                                        size: (family == .systemSmall ? 13 : 15) * scale,
                                        weight: LiveOpStyle
                                            .fontWeight(spec)))
                                    .foregroundStyle(
                                        row.checked
                                        ? LiveOpStyle.muted
                                        : .primary)
                                    .strikethrough(
                                        row.checked)
                                    .lineLimit(1)
                                if entry.widgetField(
                                        "excerpt"),
                                   (family == .systemLarge
                                    || (family
                                        == .systemMedium
                                        && shown.count <= 2)),
                                   !row.excerpt.isEmpty {
                                    Text(row.excerpt)
                                        .font(.system(
                                            size: 11 * scale))
                                        .foregroundStyle(
                                            LiveOpStyle.muted)
                                        .lineLimit(
                                        family
                                            == .systemMedium
                                            && shown.count <= 1
                                            ? 2 : 1)
                                }
                            }
                            Spacer(minLength: 8)
                            if entry.widgetField(
                                    "detail"),
                               family != .systemSmall,
                               content.kind != "pinned",
                               !row.detail.isEmpty {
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
                .frame(height: rowHeight(shown.count))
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
        // 空态居中填满（真机待办空态下半空）：
        // 文案+动作整组居中，不贴顶左。
        VStack(alignment: .center, spacing: 8) {
            Text(content.emptyText.isEmpty
                 ? content.heading
                 : content.emptyText)
                .font(.system(size: 13 * scale))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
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
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .center)
    }

    private func weatherBody(
        _ temp: Int
    ) -> some View {
        // 高度账重排（2027-01-02 中卡溢出，
        // 行高按字号×1.21、scale 上限 1.05）：
        // 页眉认位置+状况（去型名），温度行
        // 只留高低温右列不重复城市状况。
        // 中158=内距32+页眉23+下距8+温度行
        // 51+距4+逐时31≈149，余量逐时锚底
        // 分摊；小158=内距24+页眉21+下距6
        // +温度行44+距4+逐时31≈130，余量
        // 逐时锚底分摊不留空洞；大354≈266。
        // 逐时中档去图标两行，更新时刻中档
        // 并页眉、大档更新+来源锚底。
        VStack(alignment: .leading,
               spacing: family == .systemLarge
                   ? 6 : 4) {
            HStack(alignment: .center, spacing: 8) {
                Text("\(temp)°")
                    // 大温度恒常规字重（2027-01-02
                    // 327 真机仍指太粗）：无描边/
                    // 合成加粗/legibility 叠加，粗源
                    // 即 semibold 本身乘 36/40/58
                    // 大字；不认样式 weight。
                    .font(.system(size: tempSize,
                        weight: .regular))
                    .lineLimit(1)
                Spacer(minLength: 0)
                VStack(alignment: .trailing,
                       spacing: 2) {
                    if entry.widgetField("high")
                        || entry.widgetField("low"),
                       let high = content.high,
                       let low = content.low {
                        if family == .systemSmall {
                            Text("↑\(high)°")
                            Text("↓\(low)°")
                        } else {
                            Text("↑\(high)° ↓\(low)°")
                        }
                    }
                }
                .font(.system(size: 13 * scale,
                    weight: .semibold))
                .foregroundStyle(LiveOpStyle.muted)
                .lineLimit(1)
            }
            if entry.showHourly,
               entry.widgetField("hourly"),
               !content.hourly.isEmpty {
                // 位置状况上页眉后下方去重，
                // 小/中档逐时锚底填空洞不贴顶
                // 留下半空；大档同锚底。
                Spacer(minLength: 8)
                hourlyStrip
                    .padding(.top,
                        family == .systemLarge ? 6 : 0)
            }
            if family == .systemLarge {
                Spacer(minLength: 8)
            }
            if family == .systemLarge,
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
    var hourlyStrip: some View {
        let count = family == .systemLarge ? 6 : family == .systemSmall ? 4 : 5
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

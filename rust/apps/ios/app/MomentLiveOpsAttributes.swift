import Foundation
import SwiftUI
#if canImport(UIKit)
import UIKit
#endif
#if canImport(ActivityKit)
import ActivityKit
#endif

// Live Activity 共享属性（权限/实况批，定案
// impl_ios_entitlements_liveops.md §5.2）：此文件同时
// 编译进主 App 与实况扩展（两目标各一份同名同构类型，
// ActivityKit 以类型全名 + Codable 形态匹配）。扩展不读
// 语言包、不联网——呈现文案全部由主 App 在 start/update
// 时以当前语言定格写入属性/状态，扩展只渲染。

/// 操作类别（属性静态字段，启动后不变）。
/// bridge = 桥会话实况（impl_bridge_live_keepalive）：
/// 与操作类同栈同形态，会话级长驻、随连接态更新，
/// 不是一次性操作。
enum LiveOpKind: String, Codable, Hashable {
    case bridgeOp = "bridge-op"
    case scenario = "scenario"
    case export = "export"
    case restore = "restore"
    case bridge = "bridge"
    case plugin = "plugin"
}

/// 操作阶段（ContentState.phase 的字符串口径）。
enum LiveOpPhase: String, Codable, Hashable {
    case running = "running"
    case waiting = "waiting"
    case done = "done"
    case failed = "failed"
}

/// 岛面样式规格（样式扩展，2027-01-01）：
/// 样式插件 themeLayout.live 段声明 + 主题令
/// 牌派生，主 App 编码为单串经 ContentState
/// 下发灵动岛/锁屏、经共享钥匙串下发小组件
/// （appex 独立进程两通道，见 docs/THEME-
/// LAYOUT.md 岛面样式节）。只认宿主预置枚举，
/// 不带裸色值；未知词逐字段回缺省，缺省 =
/// 内建 LiveOpStyle 现行形态逐像素不变。阶段
/// 语义色（完成/失败/等待）不在样式面。
/// App Group 快照套件单源（主 App 写、
/// appex 只读；组 .1 两端 entitlements
/// 同声明，2027-01-01 指南实测通）。
enum WidgetSnapshotStore {
    static let suiteName =
        "group.3d0bda2f1ae77f4b.1"
    /// 跨进程同步（2027-01-02 真机勾选双向
    /// 不同步定因）：App Group UserDefaults
    /// 各进程有缓存，appex 写队列/乐观快照、
    /// 主 App 写发布快照后不 synchronize，
    /// 对端读到旧缓存——勾选回写与笔记发布
    /// 两向同断。写后落盘、读前刷缓存。
    static func syncFromDisk() {
        CFPreferencesAppSynchronize(
            suiteName as CFString)
    }
    static func read(_ key: String) -> String? {
        syncFromDisk()
        return UserDefaults(suiteName: suiteName)?
            .string(forKey: key)
    }
    static func write(_ key: String,
                      _ value: String) {
        let d = UserDefaults(suiteName: suiteName)
        d?.set(value, forKey: key)
        d?.synchronize()
    }
}

/// 小组件待办勾选指令队列（2027-01-02
/// A+B）：appex 无库写通道（数据在主 App
/// 沙盒、appex 四源），交互式勾选只经 App
/// Group 入队「篇 id|块 id」，主 App 回前台
/// 认领经既有 persist 落盘；同指令去重，
/// 认领前快照乐观置勾选态。队列认世代
/// 顺序、认领即摘除，未认领不丢。
enum WidgetTodoCommand {
    static let queueKey = "widget-todo-cmd.v1"
    static func enqueue(noteId: String,
                        blockId: String) {
        guard !noteId.isEmpty,
              !blockId.isEmpty else { return }
        let d = UserDefaults(
            suiteName: WidgetSnapshotStore.suiteName)
        var q = d?.stringArray(
            forKey: queueKey) ?? []
        let cmd = "\(noteId)|\(blockId)"
        guard !q.contains(cmd) else { return }
        q.append(cmd)
        d?.set(q, forKey: queueKey)
        d?.synchronize()
    }
    static func peek() -> [(String, String)] {
        WidgetSnapshotStore.syncFromDisk()
        let q = UserDefaults(
            suiteName: WidgetSnapshotStore.suiteName)?
            .stringArray(forKey: queueKey) ?? []
        return q.compactMap {
            let p = $0.split(separator: "|",
                             maxSplits: 1)
            return p.count == 2
                ? (String(p[0]), String(p[1]))
                : nil
        }
    }
    static func remove(noteId: String,
                       blockId: String) {
        let d = UserDefaults(
            suiteName: WidgetSnapshotStore.suiteName)
        let q = (d?.stringArray(
            forKey: queueKey) ?? [])
            .filter { $0 != "\(noteId)|\(blockId)" }
        d?.set(q, forKey: queueKey)
        d?.synchronize()
    }
}

struct LiveStyleSpec: Equatable {
    var accent = "classicBlue"
    var palette = "classic"
    var tint = "category"
    var background = "tinted"
    var glyph = "filled"
    var weight = "bold"
    /// 进度形态（扩维 2027-01-01）：ring 环/
    /// bar 条/dots 点列，三面同认。
    var progress = "classic"
    /// 字号档：compact/standard/large。
    var textSize = "standard"
    /// 完成动画：check 阶段图标/pulse 徽章
    /// 脉冲/still 静止（不覆盖阶段图标动画）。
    var finish = "check"
    static let fallback = LiveStyleSpec()
    var isDefault: Bool { self == .fallback }
    /// 小组件通道：App Group 快照（主 App 写、
    /// appex 只读；2027-01-01 指南实测整替
    /// 共享钥匙串，扩展禁读 ubiquity KV）。
    /// 只存样式枚举串，非敏感数据。
    static let snapshotKey = "live-style.v1"

    static let accents = ["classicBlue",
        "warmAmber", "inkGreen", "deepViolet"]
    static let palettes = ["classic", "warm",
        "inkGreen", "deepSpace"]
    static let tints = ["category", "accent",
        "mono"]
    static let backgrounds = ["tinted", "plain",
        "deep"]
    static let glyphs = ["filled", "outline"]
    static let weights = ["bold", "regular"]
    // classic 为内部缺省（标记环+线形条现行
    // 混合形态），作者枚举只认 ring/bar/dots。
    static let progresses = ["classic", "ring",
        "bar", "dots"]
    static let textSizes = ["compact",
        "standard", "large"]
    static let finishes = ["check", "pulse",
        "still"]

    var encoded: String {
        "accent=\(accent);palette=\(palette);"
            + "tint=\(tint);bg=\(background);"
            + "glyph=\(glyph);weight=\(weight);"
            + "progress=\(progress);"
            + "text=\(textSize);finish=\(finish)"
    }

    static func decode(_ raw: String) -> LiveStyleSpec {
        var s = LiveStyleSpec()
        for pair in raw.split(separator: ";") {
            let kv = pair.split(
                separator: "=", maxSplits: 1)
            guard kv.count == 2 else { continue }
            let v = String(kv[1])
            switch kv[0] {
            case "accent" where accents.contains(v):
                s.accent = v
            case "palette" where palettes.contains(v):
                s.palette = v
            case "tint" where tints.contains(v):
                s.tint = v
            case "bg" where backgrounds.contains(v):
                s.background = v
            case "glyph" where glyphs.contains(v):
                s.glyph = v
            case "weight" where weights.contains(v):
                s.weight = v
            case "progress"
                where progresses.contains(v):
                s.progress = v
            case "text" where textSizes.contains(v):
                s.textSize = v
            case "finish" where finishes.contains(v):
                s.finish = v
            default: break
            }
        }
        return s
    }
}

/// 小组件内容快照（内容型，2027-01-01）：
/// 主 App 按型组装（最近笔记/置顶笔记/今日
/// 待办/天气四型各独立 Widget 进系统图库，
/// 2027-01-02 用户裁定全型进图库、删 app 内
/// 内容源选型），经 App Group 快照下发
/// appex；文案主 App 以当前语言定格，扩展
/// 只渲染。锁定篇不入快照（标题亦不外泄至
/// 主屏），待办只收未勾选。空数据认 emptyText
/// 空态行，永不空白。
/// 小组件骨架声明单源（2027-01-02 用户
/// 裁定骨架默认生效、样式走插件）：内容型
/// 全集（四型默认生效、图库直选）、样式槽位
/// （插件 themeLayout.live 声明、index 独立
/// 更新不等包、未装恒内建缺省）、尺寸档位
/// （小/中/大三档全声明）。appex 声明、内容
/// 通道同认此表，不另设平行清单。
enum WidgetSkeleton {
    static let contentSources = ["recent",
        "pinned", "todo", "weather"]
    static let defaultContentSource = "recent"
    static let styleDeclaration =
        "themeLayout.live"
    static let styleSlots = ["accent",
        "palette", "tint", "background",
        "glyph", "weight", "progress",
        "textSize", "finish"]
    static let families = ["systemSmall",
        "systemMedium", "systemLarge",
        "accessoryCircular",
        "accessoryRectangular", "accessoryInline"]
}

/// 小组件逐行内容（2027-01-02 优化敲定）：
/// 标题+右侧细节（相对时间/置顶标记）+逐行
/// 深链篇 id，中/大档逐行直达不认整卡单链。
struct WidgetRow: Codable, Equatable {
    var title = ""
    var detail = ""
    var noteId = ""
    /// 大档摘要行（2027-01-02 A+B）：主 App
    /// 认 snippet 单源定格，与标题同文时主
    /// App 置空不重复；存量快照缺席回空。
    var excerpt = ""
    /// 待办块 id（交互式勾选指令认领键）；
    /// 非待办恒空。
    var blockId = ""
    /// 乐观勾选态：appex 勾选后快照置位，
    /// 主 App 认领落盘后发布面只收未勾选
    /// 自然退场。
    var checked = false

    init(title: String = "", detail: String = "",
         noteId: String = "", excerpt: String = "",
         blockId: String = "",
         checked: Bool = false) {
        self.title = title
        self.detail = detail
        self.noteId = noteId
        self.excerpt = excerpt
        self.blockId = blockId
        self.checked = checked
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(
            keyedBy: CodingKeys.self)
        title = try c.decodeIfPresent(
            String.self, forKey: .title) ?? ""
        detail = try c.decodeIfPresent(
            String.self, forKey: .detail) ?? ""
        noteId = try c.decodeIfPresent(
            String.self, forKey: .noteId) ?? ""
        excerpt = try c.decodeIfPresent(
            String.self, forKey: .excerpt) ?? ""
        blockId = try c.decodeIfPresent(
            String.self, forKey: .blockId) ?? ""
        checked = try c.decodeIfPresent(
            Bool.self, forKey: .checked) ?? false
    }
}

/// 天气逐时一条（C 档）：时标/温度/图标主
/// App 定格，扩展只渲染。
struct WidgetHour: Codable, Equatable {
    var label = ""
    var temp = 0
    var symbol = "cloud.sun.fill"
    init(label: String = "", temp: Int = 0,
         symbol: String = "cloud.sun.fill") {
        self.label = label
        self.temp = temp
        self.symbol = symbol
    }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(
            keyedBy: CodingKeys.self)
        label = try c.decodeIfPresent(
            String.self, forKey: .label) ?? ""
        temp = try c.decodeIfPresent(
            Int.self, forKey: .temp) ?? 0
        symbol = try c.decodeIfPresent(
            String.self, forKey: .symbol)
            ?? "cloud.sun.fill"
    }
}

struct WidgetContentSnapshot: Codable, Equatable {
    var kind = WidgetSkeleton
        .defaultContentSource
    var heading = ""
    var title = ""
    var lines: [String] = []
    var emptyText = ""
    var footer = ""
    var noteId = ""
    var temp: Int? = nil
    var city = ""
    var condition = ""
    /// 优化面（2027-01-02）：逐行行集、标题行
    /// 右侧计数文案（篇数/未完成数/温度）、
    /// 空态动作句与动作深链、天气更新时刻与
    /// 来源文案。文案主 App 定格，扩展只渲染。
    var rows: [WidgetRow] = []
    var countLabel = ""
    var emptyAction = ""
    var emptyLink = ""
    var updatedLabel = ""
    var sourceLabel = ""
    /// 动态天气图标（2027-01-02）：主 App
    /// 认实际状况派生定格，扩展只渲染；
    /// 空回落多云不冒充晴。
    var weatherSymbol = ""
    /// 高低温+逐时（C 档）：主 App 认三源预报
    /// 定格，存量快照缺席回 nil/空。
    var high: Int? = nil
    var low: Int? = nil
    var hourly: [WidgetHour] = []

    /// 存量快照兼容：新字段缺席回缺省，不因
    /// 升级首启快照旧形态整面回落空态。
    init(kind: String = WidgetSkeleton
            .defaultContentSource,
         heading: String = "", title: String = "",
         lines: [String] = [],
         emptyText: String = "",
         footer: String = "", noteId: String = "",
         temp: Int? = nil, city: String = "",
         condition: String = "",
         rows: [WidgetRow] = [],
         countLabel: String = "",
         emptyAction: String = "",
         emptyLink: String = "",
         updatedLabel: String = "",
         sourceLabel: String = "",
         weatherSymbol: String = "",
         high: Int? = nil, low: Int? = nil,
         hourly: [WidgetHour] = []) {
        self.kind = kind
        self.heading = heading
        self.title = title
        self.lines = lines
        self.emptyText = emptyText
        self.footer = footer
        self.noteId = noteId
        self.temp = temp
        self.city = city
        self.condition = condition
        self.rows = rows
        self.countLabel = countLabel
        self.emptyAction = emptyAction
        self.emptyLink = emptyLink
        self.updatedLabel = updatedLabel
        self.sourceLabel = sourceLabel
        self.weatherSymbol = weatherSymbol
        self.high = high
        self.low = low
        self.hourly = hourly
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(
            keyedBy: CodingKeys.self)
        kind = try c.decodeIfPresent(
            String.self, forKey: .kind)
            ?? WidgetSkeleton.defaultContentSource
        heading = try c.decodeIfPresent(
            String.self, forKey: .heading) ?? ""
        title = try c.decodeIfPresent(
            String.self, forKey: .title) ?? ""
        lines = try c.decodeIfPresent(
            [String].self, forKey: .lines) ?? []
        emptyText = try c.decodeIfPresent(
            String.self, forKey: .emptyText) ?? ""
        footer = try c.decodeIfPresent(
            String.self, forKey: .footer) ?? ""
        noteId = try c.decodeIfPresent(
            String.self, forKey: .noteId) ?? ""
        temp = try c.decodeIfPresent(
            Int.self, forKey: .temp)
        city = try c.decodeIfPresent(
            String.self, forKey: .city) ?? ""
        condition = try c.decodeIfPresent(
            String.self, forKey: .condition) ?? ""
        rows = try c.decodeIfPresent(
            [WidgetRow].self, forKey: .rows) ?? []
        countLabel = try c.decodeIfPresent(
            String.self, forKey: .countLabel) ?? ""
        emptyAction = try c.decodeIfPresent(
            String.self, forKey: .emptyAction) ?? ""
        emptyLink = try c.decodeIfPresent(
            String.self, forKey: .emptyLink) ?? ""
        updatedLabel = try c.decodeIfPresent(
            String.self, forKey: .updatedLabel) ?? ""
        sourceLabel = try c.decodeIfPresent(
            String.self, forKey: .sourceLabel) ?? ""
        weatherSymbol = try c.decodeIfPresent(
            String.self,
            forKey: .weatherSymbol) ?? ""
        high = try c.decodeIfPresent(
            Int.self, forKey: .high)
        low = try c.decodeIfPresent(
            Int.self, forKey: .low)
        hourly = try c.decodeIfPresent(
            [WidgetHour].self, forKey: .hourly) ?? []
    }
    static let kinds = WidgetSkeleton
        .contentSources
    /// 型别快照键单源：四型各一份快照，
    /// 主 App 全型发布、appex 按型只读。
    static func snapshotKey(
        _ kind: String
    ) -> String { "widget-content.v1.\(kind)" }
    /// 型名定格（appex 不读语言包，图库
    /// displayName 与空态标题同认此表，各型
    /// 与实际型对应、不一型冒充全型）。
    static func typeName(
        _ kind: String
    ) -> String {
        // 图库名五语（2027-01-02 优化）：appex
        // 不读语言包，认系统 Locale 语言前缀选
        // 表；zh-Hant 认繁体、未知回简体。
        let lang = Locale.current.identifier
        let table: [String: String]
        if lang.hasPrefix("zh-Hant")
            || lang.hasPrefix("zh-TW")
            || lang.hasPrefix("zh-HK") {
            table = ["pinned": "置頂筆記",
                "todo": "今日待辦",
                "weather": "天氣",
                "recent": "最近筆記"]
        } else if lang.hasPrefix("en") {
            table = ["pinned": "Pinned notes",
                "todo": "Today's to-dos",
                "weather": "Weather",
                "recent": "Recent notes"]
        } else if lang.hasPrefix("ja") {
            table = ["pinned": "ピン留めノート",
                "todo": "今日のタスク",
                "weather": "天気",
                "recent": "最近のノート"]
        } else if lang.hasPrefix("ko") {
            table = ["pinned": "고정 노트",
                "todo": "오늘 할 일",
                "weather": "날씨",
                "recent": "최근 노트"]
        } else {
            table = ["pinned": "置顶笔记",
                "todo": "今日待办",
                "weather": "天气",
                "recent": "最近笔记"]
        }
        return table[kind] ?? table["recent"]!
    }
    /// 图库描述五语同表（逐型对应实际型）。
    static func typeDescription(
        _ kind: String
    ) -> String {
        let lang = Locale.current.identifier
        let table: [String: String]
        if lang.hasPrefix("zh-Hant")
            || lang.hasPrefix("zh-TW")
            || lang.hasPrefix("zh-HK") {
            table = ["pinned": "顯示置頂的筆記",
                "todo": "顯示未完成的待辦",
                "weather": "顯示目前天氣",
                "recent": "顯示最近編輯的筆記"]
        } else if lang.hasPrefix("en") {
            table = ["pinned": "Shows pinned notes",
                "todo": "Shows open to-dos",
                "weather": "Shows current weather",
                "recent": "Shows recently edited notes"]
        } else if lang.hasPrefix("ja") {
            table = ["pinned": "ピン留めノートを表示",
                "todo": "未完了のタスクを表示",
                "weather": "現在の天気を表示",
                "recent": "最近編集したノートを表示"]
        } else if lang.hasPrefix("ko") {
            table = ["pinned": "고정 노트 표시",
                "todo": "미완료 할 일 표시",
                "weather": "현재 날씨 표시",
                "recent": "최근 편집한 노트 표시"]
        } else {
            table = ["pinned": "显示置顶的笔记",
                "todo": "显示未完成的待办",
                "weather": "显示当前天气",
                "recent": "显示最近编辑的笔记"]
        }
        return table[kind] ?? table["recent"]!
    }
    static func fallback(
        _ kind: String
    ) -> WidgetContentSnapshot {
        WidgetContentSnapshot(
            kind: kind,
            heading: typeName(kind),
            title: "", lines: [], emptyText: "",
            footer: "", noteId: "", temp: nil,
            city: "", condition: "")
    }
    static let fallback = fallback(
        WidgetSkeleton.defaultContentSource)
    /// 图库预览示例（2027-01-02 A+B）：
    /// placeholder/isPreview 只认示例内容，
    /// 不露真实笔记标题、新用户预览非空态。
    static func preview(
        _ kind: String
    ) -> WidgetContentSnapshot {
        let zh = Locale.current.identifier
            .hasPrefix("zh")
        var s = WidgetContentSnapshot(kind: kind)
        s.heading = typeName(kind)
        switch kind {
        case "weather":
            s.temp = 21
            s.city = zh ? "示例城市" : "Sample city"
            s.condition = zh ? "晴" : "Sunny"
            s.title = s.city
            s.countLabel = "21°"
            s.weatherSymbol = "sun.max.fill"
            s.updatedLabel = zh
                ? "更新 09:41" : "Updated 09:41"
            s.high = 24
            s.low = 16
            s.hourly = (0..<6).map {
                WidgetHour(
                    label: "\(10 + $0)",
                    temp: 21 + $0,
                    symbol: "sun.max.fill")
            }
        case "todo":
            s.countLabel = zh
                ? "3 项未完成" : "3 open"
            s.rows = [
                WidgetRow(
                    title: zh ? "给阳台的花浇水"
                        : "Water the plants"),
                WidgetRow(
                    title: zh ? "整理本周照片"
                        : "Sort this week's photos"),
                WidgetRow(
                    title: zh ? "回复一封邮件"
                        : "Reply to an email"),
            ]
            s.title = s.rows[0].title
        default:
            s.countLabel = zh ? "12 篇" : "12 notes"
            s.rows = [
                WidgetRow(
                    title: zh ? "阳台小花园手记"
                        : "Balcony garden notes",
                    detail: zh ? "2小时前" : "2h ago",
                    excerpt: zh
                        ? "薄荷又长高了一截，周末换盆"
                        : "The mint grew again"),
                WidgetRow(
                    title: zh ? "周末采购清单"
                        : "Weekend shopping list",
                    detail: zh ? "昨天" : "Yesterday",
                    excerpt: zh
                        ? "鸡蛋、牛奶、咖啡豆"
                        : "Eggs, milk, coffee beans"),
                WidgetRow(
                    title: zh ? "旅行灵感"
                        : "Travel ideas",
                    detail: zh ? "周一" : "Mon",
                    excerpt: zh
                        ? "想去海边住一周"
                        : "A week by the sea"),
            ]
            s.title = s.rows[0].title
            s.lines = s.rows.dropFirst()
                .map(\.title)
        }
        return s
    }
    var isEmpty: Bool {
        title.isEmpty && lines.isEmpty
            && temp == nil
    }
    /// 点按深链单源：最近/置顶/待办直达篇、
    /// 天气回首页；无篇 id 回首页。
    var deepLink: String {
        // 空态整卡认动作深链（新建/回首页），
        // 不落无动作首页冒充引导。
        if isEmpty, !emptyLink.isEmpty {
            return emptyLink
        }
        switch kind {
        case "recent", "pinned", "todo":
            return noteId.isEmpty
                ? "moment://home"
                : "moment://note/\(noteId)"
        default:
            return "moment://home"
        }
    }
    var encoded: String {
        let data = (try? JSONEncoder()
            .encode(self)) ?? Data()
        return String(data: data, encoding: .utf8)
            ?? ""
    }
    static func decode(
        _ raw: String, kind: String
    ) -> WidgetContentSnapshot {
        guard let data = raw.data(using: .utf8),
              let s = try? JSONDecoder().decode(
                WidgetContentSnapshot.self,
                from: data),
              s.kind == kind
        else { return fallback(kind) }
        return s
    }
}

#if canImport(ActivityKit)
// 16.1 可用性标注随部署目标 17.0（2026-
// 11-30 裁定）退役：类型恒可用。
struct OpsActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var phase: LiveOpPhase
        var stepLabel: String
        var done: Int
        var total: Int?
        var updatedAt: Date
        /// 岛面样式编码串（LiveStyleSpec.encoded，
        /// 空 = 内建默认）；动态字段使样式切换
        /// 可对在飞活动即时重推生效。
        var style: String = ""
        /// 预计剩余标签（主 App 按已耗时与
        /// done/total 速率定格，如「~2m」；空 =
        /// 短任务，岛面/锁屏只显步名不显百分比
        /// 与计数，长任务才显预计剩余+进度）。
        var etaLabel: String = ""
        /// 运行插件动态图标（2027-01-02 用户裁定
        /// 动态适配）：随更新帧下发，切换运行插件
        /// 即换图标不重建活动；空 = 认属性 opIcon
        /// 定格，再空回落 kind 图标。tint 同式。
        var icon: String = ""
        var tint: String = ""
        /// 动态标题（2027-01-02 真机：聚合终态
        /// failed 却显成功步标题）：属性 opTitle
        /// 启动定格不可改，呈现标题认帧 title
        /// （运行认当前工作、失败认首个失败步），
        /// 空回落 opTitle。锁屏/展开同认。
        var title: String = ""
    }

    /// 操作类别（bridge-op / scenario / export /
    /// restore / bridge）。
    var opKind: LiveOpKind
    /// 标题：start 时由 App 以当前语言包文案定格。
    var opTitle: String
    /// 静态细节短记：恒空保留字段兼容存量活动
    /// Codable 形态。旧桥会话设备指纹短记已退
    /// 役（2027-01-02 真机锁屏露内部哈希），
    /// 呈现面永不渲染此字段。
    var opDetail: String = ""
    /// 插件特性图标（manifest icon 同源定格）：
    /// symbol 名 + 分类色名，空 = kind 本体。
    var opIcon: String = ""
    var opTint: String = ""
}
#endif

// LiveOpStyle 定义迁入共享文件（2027-01-02）：
// 主 App 单文件编译面含 HomeWidgets 而排除
// appex-only Widget 文件，定义须在共享面。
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
enum LiveOpStyle {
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
    /// 小组件底色（2027-01-02 优化）：认 app
    /// 根色令牌明暗双值（ThemePalette.
    /// rootBackground 同值复刻，档位认样式
    /// palette 同名档），不再强调色淡染叠系统
    /// 底；deep 档根色上叠强调淡染加深。
    static func widgetRoot(
        _ spec: LiveStyleSpec
    ) -> Color {
        switch spec.palette {
        case "warm": return dyn(0xF3EAD9, 0x171310)
        case "inkGreen":
            return dyn(0xDCE8DF, 0x0B1512)
        case "deepSpace":
            return dyn(0xDDE1F2, 0x070812)
        default: return dyn(0xDAE3F0, 0x000000)
        }
    }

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

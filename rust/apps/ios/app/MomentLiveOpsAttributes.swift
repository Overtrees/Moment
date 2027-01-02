import Foundation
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
    static func read(_ key: String) -> String? {
        UserDefaults(suiteName: suiteName)?
            .string(forKey: key)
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
        "systemMedium", "systemLarge"]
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
        switch kind {
        case "pinned": return "置顶笔记"
        case "todo": return "今日待办"
        case "weather": return "天气"
        default: return "最近笔记"
        }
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
    var isEmpty: Bool {
        title.isEmpty && lines.isEmpty
            && temp == nil
    }
    /// 点按深链单源：最近/置顶/待办直达篇、
    /// 天气回首页；无篇 id 回首页。
    var deepLink: String {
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
    }

    /// 操作类别（bridge-op / scenario / export /
    /// restore / bridge）。
    var opKind: LiveOpKind
    /// 标题：start 时由 App 以当前语言包文案定格。
    var opTitle: String
    /// 静态细节短记（可空）：桥会话放设备指纹短记
    /// （首尾组），供锁屏面区分配对轮次；只放公开
    /// 寻址信息，绝不放密钥/令牌类凭据。操作类恒空。
    var opDetail: String = ""
    /// 插件特性图标（manifest icon 同源定格）：
    /// symbol 名 + 分类色名，空 = kind 本体。
    var opIcon: String = ""
    var opTint: String = ""
}
#endif

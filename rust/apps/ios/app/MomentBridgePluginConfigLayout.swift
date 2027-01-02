// ── 插件配置骨架 iOS 解释器（configLayout，
// 三端同式契约）：manifest 可选声明分组/行型/
// 控件/条件可见，宿主只认骨架原语渲染，插件不
// 带样式。解析宽容降级永不白屏/不拒包：
// version≠1 或结构坏回 nil，表单回退字段序单组
// （现行渲染）；未知行跳过、未知/不兼容控件回
// 默认、引用不存在字段跳过、重复排字段首胜、
// 未排字段自动追加末组、≤8 组 ≤40 行超限截断。
// 签名绑定认原始 layout 全量（含未知行，防篡
// 改）：cfgL 段 = sha256(规范 JSON)，与降级结
// 果无关，结构坏仍按原始规范 JSON 验签。
import Foundation

/// 骨架控件（按字段 type 约束，见 resolveControl）：
/// text→input/textarea、number→input/stepper/
/// slider、select→segmented（≤3 项）/menu、
/// boolean→switch、secret→secretBox 恒定不可
/// 降级明文。
enum BridgePluginConfigControl: String {
    case input, textarea, stepper, slider
    case segmented, menu
    case toggle = "switch"
    case secretBox
}

/// visibleWhen 谓词值（纯数据，无表达式语言）。
enum BridgePluginConfigPredicateValue: Equatable {
    case string(String)
    case number(Double)
    case boolean(Bool)
    case null

    var isTruthy: Bool {
        switch self {
        case .string(let v): return !v.isEmpty
        case .number(let v): return v != 0
        case .boolean(let v): return v
        case .null: return false
        }
    }
}

/// 条件可见 {field, equals|notEquals|truthy:true}。
/// secret 字段不得作谓词（防侧信道探值）：解析
/// 时谓词认 secret/不存在字段/形态坏一律忽略
/// 条件、该行恒显（不藏配置入口）。
struct BridgePluginConfigVisibleWhen {
    enum Kind {
        case equals(BridgePluginConfigPredicateValue)
        case notEquals(BridgePluginConfigPredicateValue)
        case truthy
    }
    let field: String
    let kind: Kind

    func isVisible(
        value: BridgePluginConfigPredicateValue?
    ) -> Bool {
        switch kind {
        case .equals(let target):
            return (value ?? .null) == target
        case .notEquals(let target):
            return (value ?? .null) != target
        case .truthy:
            return value?.isTruthy ?? false
        }
    }
}

/// 骨架行（field/pair/action/note/divider 五型）。
struct BridgePluginConfigLayoutRow: Identifiable {
    enum Kind {
        case field(key: String,
                   control: BridgePluginConfigControl)
        case pair(first: String, second: String)
        case action(name: String)
        case note(text: String?,
                  textI18n: [String: String])
        case divider
    }
    let id: String
    let kind: Kind
    let visibleWhen: BridgePluginConfigVisibleWhen?
}

/// 骨架分组（title/titleI18n 可选、collapsed
/// 可选；无标题的 collapsed 无展开入口，解析
/// 时降为常展开）。
struct BridgePluginConfigLayoutSection: Identifiable {
    let id: String
    let title: String?
    let titleI18n: [String: String]
    let collapsed: Bool
    var rows: [BridgePluginConfigLayoutRow]

    func resolvedTitle(langCode: String) -> String? {
        titleI18n[langCode] ?? title
            ?? titleI18n["zh-CN"]
    }
}

/// 已解析骨架（表单渲染真值；nil = 无 layout
/// 或降级回退字段序单组）。
struct BridgePluginConfigLayout {
    var sections: [BridgePluginConfigLayoutSection]
    /// layout 含 useCurrentLocation action 行
    /// （进页自动定位预填与定位钮显隐认此）。
    var hasUseCurrentLocation: Bool {
        sections.contains { section in
            section.rows.contains { row in
                if case .action(let name) = row.kind {
                    return name == "useCurrentLocation"
                }
                return false
            }
        }
    }
}

enum BridgePluginConfigLayoutSchema {
    static let maxSections = 8
    static let maxRows = 40
    /// action 白名单：useCurrentLocation 已实现
    /// （定位回填 lat/lon）；pickNote/pickDate
    /// 未实现，声明即降级跳过该行。
    static let knownActions: Set<String> = [
        "useCurrentLocation",
    ]
    private static let langCodes: Set<String> = [
        "zh-CN", "zh-TW", "en-US", "ja-JP", "ko-KR",
    ]

    // ── 签名绑定：规范 JSON + cfgL 哈希 ──
    /// configLayout 在位（非 null）回 sha256(规
    /// 范 JSON) 小写 hex，进签名载荷 cfg 段后
    /// cfgL 段；缺省/null 回 nil 不追加段（存量
    /// 签名不失效）。绑定原始全量含未知行/未知
    /// 键，降级渲染不影响验签；唯一剥除：
    /// sections[] 内 collapsed 非 true 与缺省同
    /// 形（三端同口径，工具写出 collapsed:false
    /// 不使签名分叉），其余位置 collapsed 原始
    /// 绑定不剥。
    static func layoutHash(raw: Any?) -> String? {
        guard let raw, !(raw is NSNull),
              let canonical = canonicalJSON(
                  strippedForHash(raw))
        else { return nil }
        return BridgeHash.sha256Hex(
            Data(canonical.utf8))
    }

    /// cfgL 规范化前剥除：仅 sections 数组元素
    /// 的 collapsed 键且值非布尔 true 时删键
    /// （false/null/非布尔同缺省）；结构不合此
    /// 形时原样返回，仍按原始规范 JSON 绑定。
    static func strippedForHash(_ raw: Any) -> Any {
        guard var obj = raw as? [String: Any],
              let sections = obj["sections"] as? [Any]
        else { return raw }
        obj["sections"] = sections.map { section -> Any in
            guard var sectionObj = section
                as? [String: Any],
                  let collapsed = sectionObj["collapsed"],
                  BridgePluginConfigSchema
                      .jsonBool(collapsed) != true
            else { return section }
            sectionObj.removeValue(forKey: "collapsed")
            return sectionObj
        }
        return obj
    }

    /// 规范 JSON（跨端单点）：对象递归键排序
    /// （UTF-16 码元序，同 JS sort）、数组保序、
    /// 字符串 JSON 转义（同 JSON.stringify 最小
    /// 转义集）、数字 JS Number::toString 式
    /// （复用 config 规范形 canonicalNumber）、
    /// 布尔/null 字面。非 JSON 值回 nil。
    static func canonicalJSON(_ raw: Any) -> String? {
        switch raw {
        case is NSNull:
            return "null"
        case let text as String:
            return escapeJSONString(text)
        case let items as [Any]:
            var parts: [String] = []
            for item in items {
                guard let part = canonicalJSON(item)
                else { return nil }
                parts.append(part)
            }
            return "[" + parts.joined(separator: ",")
                + "]"
        case let obj as [String: Any]:
            let keys = obj.keys.sorted {
                Array($0.utf16).lexicographicallyPrecedes(
                    Array($1.utf16))
            }
            var parts: [String] = []
            for key in keys {
                guard let value = obj[key],
                      let part = canonicalJSON(value)
                else { return nil }
                parts.append(escapeJSONString(key)
                    + ":" + part)
            }
            return "{" + parts.joined(separator: ",")
                + "}"
        case let number as NSNumber:
            if let bool = BridgePluginConfigSchema
                .jsonBool(number) {
                return bool ? "true" : "false"
            }
            guard number.doubleValue.isFinite
            else { return nil }
            return BridgePluginConfigSchema
                .canonicalNumber(number.doubleValue)
        default:
            return nil
        }
    }

    private static func escapeJSONString(
        _ text: String
    ) -> String {
        var out = "\""
        for scalar in text.unicodeScalars {
            switch scalar.value {
            case 0x22: out += "\\\""
            case 0x5c: out += "\\\\"
            case 0x08: out += "\\b"
            case 0x0c: out += "\\f"
            case 0x0a: out += "\\n"
            case 0x0d: out += "\\r"
            case 0x09: out += "\\t"
            case 0x00...0x1f:
                out += String(format: "\\u%04x",
                              scalar.value)
            default:
                out.unicodeScalars.append(scalar)
            }
        }
        return out + "\""
    }

    // ── 宽容解析（降级不拒包）──
    /// 原始 layout → 渲染骨架；缺省/version≠1/
    /// 结构坏（非对象、sections 非数组或为空）
    /// 回 nil 走字段序单组。行级坏项逐行跳过或
    /// 降级，不整表放弃。
    static func resolve(
        raw: Any?,
        config: [BridgePluginConfigField]
    ) -> BridgePluginConfigLayout? {
        guard let raw, !(raw is NSNull),
              let obj = raw as? [String: Any],
              let version = obj["version"],
              let versionNumber = BridgePluginConfigSchema
                  .jsonNumber(version),
              versionNumber == 1,
              let rawSections = obj["sections"] as? [Any],
              !rawSections.isEmpty
        else { return nil }
        let fieldsByKey = Dictionary(
            uniqueKeysWithValues: config.map {
                ($0.key, $0)
            })
        var placed: Set<String> = []
        var sections: [BridgePluginConfigLayoutSection]
            = []
        var rowBudget = maxRows
        var usedIds: Set<String> = []
        for (index, rawSection) in rawSections
            .prefix(maxSections).enumerated() {
            guard let section = rawSection
                as? [String: Any] else { continue }
            var id = (section["id"] as? String)
                .flatMap { $0.isEmpty ? nil : $0 }
                ?? "section-\(index)"
            while usedIds.contains(id) { id += "-" }
            usedIds.insert(id)
            let title = saneText(section["title"],
                                 maxScalars: 120)
            let titleI18n = i18nTable(
                section["titleI18n"], maxScalars: 120)
            let collapsedRaw = section["collapsed"]
                .flatMap(BridgePluginConfigSchema.jsonBool)
                ?? false
            // 无标题折叠组无展开入口，降常展开。
            let collapsed = collapsedRaw
                && (title != nil || !titleI18n.isEmpty)
            var rows: [BridgePluginConfigLayoutRow] = []
            let rawRows = section["rows"] as? [Any]
                ?? []
            for (rowIndex, rawRow) in rawRows
                .enumerated() {
                guard rowBudget > 0 else { break }
                guard let row = resolveRow(
                    rawRow, fieldsByKey: fieldsByKey,
                    placed: &placed,
                    id: "\(id)-row-\(rowIndex)")
                else { continue }
                rows.append(row)
                rowBudget -= 1
            }
            sections.append(BridgePluginConfigLayoutSection(
                id: id, title: title,
                titleI18n: titleI18n,
                collapsed: collapsed, rows: rows))
        }
        guard !sections.isEmpty else { return nil }
        // 未排字段自动追加末组（防漏排丢配置入
        // 口；追加不受行上限截断，字段总数 ≤32
        // 已由 config schema 封顶）。
        let unplaced = config.filter {
            !placed.contains($0.key)
        }
        if !unplaced.isEmpty {
            sections[sections.count - 1].rows +=
                unplaced.map { field in
                    BridgePluginConfigLayoutRow(
                        id: "auto-\(field.key)",
                        kind: .field(
                            key: field.key,
                            control: defaultControl(field)),
                        visibleWhen: nil)
                }
        }
        return BridgePluginConfigLayout(
            sections: sections)
    }

    private static func resolveRow(
        _ raw: Any,
        fieldsByKey: [String: BridgePluginConfigField],
        placed: inout Set<String>,
        id: String
    ) -> BridgePluginConfigLayoutRow? {
        guard let obj = raw as? [String: Any],
              let type = obj["row"] as? String
        else { return nil }
        let visibleWhen = resolveVisibleWhen(
            obj["visibleWhen"], fieldsByKey: fieldsByKey)
        switch type {
        case "field":
            guard let key = obj["field"] as? String,
                  let field = fieldsByKey[key],
                  !placed.contains(key)
            else { return nil }
            placed.insert(key)
            return BridgePluginConfigLayoutRow(
                id: id,
                kind: .field(
                    key: key,
                    control: resolveControl(
                        obj["control"], field: field)),
                visibleWhen: visibleWhen)
        case "pair":
            guard let keys = obj["fields"] as? [Any]
            else { return nil }
            // 并排两字段：坏/已排者剔除，剩一降
            // 单字段行、剩零跳过，不丢配置入口。
            var valid: [String] = []
            for rawKey in keys.prefix(2) {
                guard let key = rawKey as? String,
                      fieldsByKey[key] != nil,
                      !placed.contains(key),
                      !valid.contains(key)
                else { continue }
                valid.append(key)
            }
            guard !valid.isEmpty else { return nil }
            valid.forEach { placed.insert($0) }
            if valid.count == 2 {
                return BridgePluginConfigLayoutRow(
                    id: id,
                    kind: .pair(first: valid[0],
                                second: valid[1]),
                    visibleWhen: visibleWhen)
            }
            let field = fieldsByKey[valid[0]]!
            return BridgePluginConfigLayoutRow(
                id: id,
                kind: .field(
                    key: valid[0],
                    control: defaultControl(field)),
                visibleWhen: visibleWhen)
        case "action":
            // 白名单外/未实现动作降级跳过；
            // style 只认 capsule，未知回胶囊钮。
            guard let name = obj["action"] as? String,
                  knownActions.contains(name)
            else { return nil }
            return BridgePluginConfigLayoutRow(
                id: id, kind: .action(name: name),
                visibleWhen: visibleWhen)
        case "note":
            let text = saneText(obj["text"],
                                maxScalars: 500)
            let textI18n = i18nTable(obj["textI18n"],
                                     maxScalars: 500)
            guard text != nil || !textI18n.isEmpty
            else { return nil }
            return BridgePluginConfigLayoutRow(
                id: id,
                kind: .note(text: text,
                            textI18n: textI18n),
                visibleWhen: visibleWhen)
        case "divider":
            return BridgePluginConfigLayoutRow(
                id: id, kind: .divider,
                visibleWhen: visibleWhen)
        default:
            return nil
        }
    }

    /// 控件解析：未知/与 type 不兼容回默认；
    /// segmented 仅 select ≤3 项、slider 须双界
    /// 有限值域，否则回默认/menu/input；
    /// secret 恒 secretBox。
    private static func resolveControl(
        _ raw: Any?,
        field: BridgePluginConfigField
    ) -> BridgePluginConfigControl {
        guard let name = raw as? String,
              let control = BridgePluginConfigControl(
                  rawValue: name)
        else { return defaultControl(field) }
        switch (field.type, control) {
        case (.text, .input), (.text, .textarea),
             (.number, .input), (.number, .stepper),
             (.boolean, .toggle),
             (.secret, .secretBox),
             (.select, .menu):
            return control
        case (.number, .slider):
            if let lo = field.minValue,
               let hi = field.maxValue, hi > lo {
                return .slider
            }
            return .input
        case (.select, .segmented):
            return field.options.count <= 3
                ? .segmented : .menu
        default:
            return defaultControl(field)
        }
    }

    static func defaultControl(
        _ field: BridgePluginConfigField
    ) -> BridgePluginConfigControl {
        switch field.type {
        case .text, .number: return .input
        case .select: return .menu
        case .boolean: return .toggle
        case .secret: return .secretBox
        }
    }

    /// 谓词解析：形态坏/谓词字段不存在/为 secret
    /// 一律回 nil（忽略条件恒显）；equals 与
    /// notEquals 与 truthy 三选一，多带取
    /// equals > notEquals > truthy 序。
    private static func resolveVisibleWhen(
        _ raw: Any?,
        fieldsByKey: [String: BridgePluginConfigField]
    ) -> BridgePluginConfigVisibleWhen? {
        guard let obj = raw as? [String: Any],
              let key = obj["field"] as? String,
              let field = fieldsByKey[key],
              field.type != .secret
        else { return nil }
        if let equals = obj["equals"],
           let value = predicateValue(equals) {
            return BridgePluginConfigVisibleWhen(
                field: key, kind: .equals(value))
        }
        if let notEquals = obj["notEquals"],
           let value = predicateValue(notEquals) {
            return BridgePluginConfigVisibleWhen(
                field: key, kind: .notEquals(value))
        }
        if let truthy = obj["truthy"],
           BridgePluginConfigSchema.jsonBool(truthy)
               == true {
            return BridgePluginConfigVisibleWhen(
                field: key, kind: .truthy)
        }
        return nil
    }

    private static func predicateValue(
        _ raw: Any
    ) -> BridgePluginConfigPredicateValue? {
        if raw is NSNull { return .null }
        if let text = raw as? String {
            return .string(text)
        }
        if let bool = BridgePluginConfigSchema
            .jsonBool(raw) {
            return .boolean(bool)
        }
        if let number = BridgePluginConfigSchema
            .jsonNumber(raw) {
            return .number(number)
        }
        return nil
    }

    /// 标题/脚注文本卫生：非空字符串且码点不超
    /// 上限才认（纯文本渲染防注入，超限忽略该
    /// 文本不拒包）。
    private static func saneText(
        _ raw: Any?, maxScalars: Int
    ) -> String? {
        guard let text = raw as? String,
              !text.isEmpty,
              text.unicodeScalars.count <= maxScalars
        else { return nil }
        return text
    }

    private static func i18nTable(
        _ raw: Any?, maxScalars: Int
    ) -> [String: String] {
        guard let obj = raw as? [String: Any]
        else { return [:] }
        var out: [String: String] = [:]
        for (code, value) in obj
        where langCodes.contains(code) {
            if let text = saneText(
                value, maxScalars: maxScalars) {
                out[code] = text
            }
        }
        return out
    }
}

// ── 插件预览声明（preview v1，2027-01-02
// 用户裁定改插件声明）：manifest 声明数据
// 源句柄/字段序/版式令牌/状态文案键，宿主
// 通用解释器渲染，删天气 id 特判。无声明
// 不显预览；声明坏宽容降级不显、永不拒包；
// prev 段绑定原始规范 JSON 全量。数据认宿
// 主快照句柄只读，插件不带样式裸值。数据
// 源扩 recent/pinned/todo（认小组件内容快
// 照只读、锁定篇不入源、权限不新增），字
// 段 title/excerpt/detail/count、checked
// 只认 todo；版式 list/hero/compact 与
// widget 声明同名同义。字段跨源/未知令牌
// 整声明降级不显（作者工具严拒错配）。
import SwiftUI

struct BridgePluginPreviewDecl {
    let source: String
    let layout: String
    let fields: [String]
    let statusKeys: [String: String]
    let emptyKey: String
    var emptyExplicit = false
    let retry: Bool
}

enum BridgePluginPreviewSchema {
    static let knownSources: Set<String> = [
        "weather", "recent", "pinned", "todo"]
    static let fieldsBySource:
        [String: Set<String>] = [
        "weather": ["city", "temp", "condition",
            "high", "low", "hourly"],
        "recent": ["title", "excerpt",
            "detail", "count"],
        "pinned": ["title", "excerpt",
            "detail", "count"],
        "todo": ["title", "detail",
            "count", "checked"]]
    static let knownLayouts: Set<String> = [
        "inline", "stacked", "widgetMedium",
        "list", "hero", "compact"]
    static let knownStatus: Set<String> = [
        "system", "qweather", "caiyun", "updated",
        "stale", "last", "customKey", "retry"]
    static func previewHash(raw: Any?) -> String? {
        guard let raw, !(raw is NSNull),
              let canonical =
                BridgePluginConfigLayoutSchema
                    .canonicalJSON(raw)
        else { return nil }
        return BridgeHash.sha256Hex(
            Data(canonical.utf8))
    }
    private static func langKey(_ raw: Any?)
        -> String? {
        guard let s = raw as? String,
              s.hasPrefix("bridge."),
              s.count <= 80,
              s.allSatisfy({ $0.isLetter
                  || $0.isNumber || $0 == "."
                  || $0 == "_" })
        else { return nil }
        return s
    }
    static func parse(_ raw: Any?)
        -> BridgePluginPreviewDecl? {
        guard let obj = raw as? [String: Any],
              Set(obj.keys).isSubset(of: [
                "version", "source", "layout",
                "fields", "status", "empty",
                "retry"]),
              (obj["version"] as? NSNumber)?
                .intValue == 1,
              let source = obj["source"] as? String,
              knownSources.contains(source)
        else { return nil }
        let layout = obj["layout"] as? String
            ?? (source == "weather"
                ? "inline" : "list")
        guard knownLayouts.contains(layout),
              let allowed = fieldsBySource[source]
        else { return nil }
        var fields = source == "weather"
            ? ["city", "temp", "condition",
               "high", "low", "hourly"]
            : source == "todo"
                ? ["checked", "title",
                   "detail", "count"]
                : ["title", "excerpt",
                   "detail", "count"]
        if let rawFields = obj["fields"] {
            guard let list = rawFields as? [Any]
            else { return nil }
            fields = []
            for item in list {
                guard let f = item as? String,
                      allowed.contains(f),
                      !fields.contains(f)
                else { return nil }
                fields.append(f)
            }
            guard !fields.isEmpty else { return nil }
        }
        var statusKeys: [String: String] = [:]
        if let rawStatus = obj["status"] {
            guard let table =
                    rawStatus as? [String: Any]
            else { return nil }
            for (kind, value) in table {
                guard knownStatus.contains(kind),
                      let key = langKey(value)
                else { return nil }
                statusKeys[kind] = key
            }
        }
        var emptyKey = source == "weather"
            ? "bridge.weather_preview_empty"
            : "bridge.widget_\(source)_empty"
        var emptyExplicit = false
        if let rawEmpty = obj["empty"] {
            guard let key = langKey(rawEmpty)
            else { return nil }
            emptyKey = key
            emptyExplicit = true
        }
        var retry = true
        if let rawRetry = obj["retry"] {
            guard let value =
                    BridgePluginConfigSchema
                        .jsonBool(rawRetry)
            else { return nil }
            retry = value
        }
        return BridgePluginPreviewDecl(
            source: source, layout: layout,
            fields: fields, statusKeys: statusKeys,
            emptyKey: emptyKey,
            emptyExplicit: emptyExplicit,
            retry: retry)
    }
}

/// 通用预览解释器：认声明字段序/版式/状态
/// 文案键渲染宿主快照（weather 源认
/// WeatherService.now/lastKnown 只读），
/// 状态三态派生纯函数断言认真值表。
struct PluginPreviewCard: View {
    let decl: BridgePluginPreviewDecl
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var weather =
        WeatherService.shared
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1) }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout) }
    private var f28: CGFloat {
        FontFactory.scaledSize(28, style: .title1) }
    static func statusKind(provider: String,
                           hasNow: Bool,
                           failed: Bool) -> String {
        guard hasNow, !failed else { return "stale" }
        switch provider {
        case "weatherkit": return "system"
        case "qweather", "caiyun": return provider
        default: return "updated"
        }
    }
    static func timeText(_ ts: Double) -> String {
        let fmt = DateFormatter()
        fmt.locale = Locale(identifier: "en_US_POSIX")
        fmt.dateFormat = "HH:mm"
        return fmt.string(
            from: Date(timeIntervalSince1970: ts))
    }
    private func key(_ kind: String,
                     _ fallback: String) -> String {
        decl.statusKeys[kind] ?? fallback
    }
    @ViewBuilder
    private func fieldView(_ field: String,
                           now: WeatherService.Now)
        -> some View {
        switch field {
        case "city":
            if !now.city.isEmpty {
                Text(now.city)
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
            }
        case "temp":
            // 大温度恒常规（2027-01-02 真机
            // 太粗）：bold 乘大字即粗源，
            // 与小组件同口径。
            Text(verbatim: "\(now.temp)°")
                .font(FontFactory.font(
                    size: f28, weight: .regular))
                .foregroundStyle(T.textMain)
        case "high":
            if let high = now.high {
                Text("↑\(high)°")
                    .font(FontFactory.font(
                        size: f16, weight: .semibold))
                    .foregroundStyle(T.textSecondary)
            }
        case "low":
            if let low = now.low {
                Text("↓\(low)°")
                    .font(FontFactory.font(
                        size: f16, weight: .semibold))
                    .foregroundStyle(T.textSecondary)
            }
        case "hourly":
            hourlyStrip(now)
        default:
            if !now.displayText.isEmpty {
                Text(now.displayText)
                    .font(FontFactory.font(
                        size: f16, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
        }
    }

    private func hourlyStrip(
        _ now: WeatherService.Now
    ) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(now.hourly.prefix(5)
                .enumerated()), id: \.offset) { _, h in
                VStack(spacing: 3) {
                    Text(String(format: "%02d:00",
                                h.hour))
                        .font(FontFactory.font(
                            size: f12,
                            weight: .regular))
                        .foregroundStyle(
                            T.textSecondary)
                    Text("\(h.temp)°")
                        .font(FontFactory.font(
                            size: f16,
                            weight: .semibold))
                        .foregroundStyle(T.textMain)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
    /// widgetMedium：小组件中卡同布局（页眉
    /// 图标+位置状况+更新时刻、温度左置、
    /// 高低温右列、逐时 5 时段横排），
    /// 字段子集认声明、缺席不占位。
    @ViewBuilder
    private func widgetMediumBody(
        _ now: WeatherService.Now, ts: Double?
    ) -> some View {
        let place = [
            decl.fields.contains("city")
                ? now.city : "",
            decl.fields.contains("condition")
                ? now.displayText : ""]
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        return VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 7) {
                Image(systemName: now.symbol)
                    .font(FontFactory.font(
                        size: f16, weight: .semibold))
                    .foregroundStyle(T.accentFg)
                    .frame(width: 22, height: 22)
                // 页眉去「天气」型名认位置+状况
                // （与小组件同口径），无数据回落。
                Text(place.isEmpty
                     ? Lang.t("bridge.widget_weather")
                     : place)
                    .font(FontFactory.font(
                        size: f12, weight: .semibold))
                    .foregroundStyle(T.textSecondary)
                Spacer(minLength: 0)
                if let ts {
                    Text(Self.timeText(ts))
                        .font(FontFactory.font(
                            size: f12,
                            weight: .regular))
                        .foregroundStyle(
                            T.textSecondary)
                }
            }
            .frame(height: 22)
            HStack(alignment: .center, spacing: 8) {
                if decl.fields.contains("temp") {
                    Text(verbatim: "\(now.temp)°")
                        .font(FontFactory.font(
                            size: FontFactory.scaledSize(
                                40, style: .largeTitle),
                            weight: .regular))
                        .foregroundStyle(T.textMain)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                VStack(alignment: .trailing,
                       spacing: 2) {
                    if decl.fields.contains("high"),
                       decl.fields.contains("low"),
                       let high = now.high,
                       let low = now.low {
                        Text("↑\(high)° ↓\(low)°")
                    }
                }
                .font(FontFactory.font(
                    size: f12, weight: .semibold))
                .foregroundStyle(T.textSecondary)
                .lineLimit(1)
            }
            if decl.fields.contains("hourly"),
               !now.hourly.isEmpty {
                hourlyStrip(now)
            }
        }
    }
    var body: some View {
        Group {
            if decl.source != "weather" {
                notePreviewBody
            } else {
                weatherBody
            }
        }
    }
    @ViewBuilder
    private var weatherBody: some View {
        let shown = weather.now
            ?? weather.lastKnown?.now
        let ts = weather.now != nil
            ? weather.nowTs : weather.lastKnown?.ts
        let provider = weather.now != nil
            ? weather.activeProvider
            : (weather.lastKnown?.provider ?? "")
        let kind = Self.statusKind(
            provider: provider,
            hasNow: weather.now != nil,
            failed: weather.lastFailReason != nil)
        VStack(alignment: .leading, spacing: 8) {
            if let now = shown {
                if decl.layout == "widgetMedium" {
                    widgetMediumBody(now, ts: ts)
                } else if decl.layout == "stacked" {
                    VStack(alignment: .leading,
                           spacing: 4) {
                        ForEach(decl.fields,
                                id: \.self) {
                            fieldView($0, now: now)
                        }
                    }
                } else {
                    HStack(
                        alignment: .firstTextBaseline,
                        spacing: 10) {
                        ForEach(decl.fields,
                                id: \.self) {
                            fieldView($0, now: now)
                        }
                    }
                }
            } else {
                Text(Lang.t(decl.emptyKey))
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textSecondary)
            }
            HStack(spacing: 8) {
                Text(statusText(kind: kind, ts: ts,
                                provider: provider))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                if kind == "stale", decl.retry {
                    Button(Lang.t(key("retry",
                        "bridge.weather_preview_retry"))) {
                        weather.retryNow()
                    }
                    .font(FontFactory.font(
                        size: f12, weight: .bold))
                    .foregroundStyle(T.accentFg)
                    .frame(minHeight: 44)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity,
               alignment: .leading)
        .background(T.cardBg, in: RoundedRectangle(
            cornerRadius: Radius.panel,
            style: .continuous))
        .overlay(RoundedRectangle(
            cornerRadius: Radius.panel,
            style: .continuous)
            .strokeBorder(T.glassBorder,
                          lineWidth: 0.5))
        .accessibilityElement(children: .combine)
    }
    private func statusText(kind: String, ts: Double?,
                            provider: String) -> String {
        let time = ts.map(Self.timeText) ?? ""
        func updated(_ head: String) -> String {
            var s = head
            if !time.isEmpty {
                s += " · " + Lang.t(key("updated",
                    "bridge.weather_preview_updated"))
                    .replacingOccurrences(
                        of: "{time}", with: time)
            }
            if (provider == "qweather"
                    || provider == "caiyun"),
               weather.usesCustomKey(provider) {
                s += " · " + Lang.t(key("customKey",
                    "bridge.weather_preview_custom_key"))
            }
            return s
        }
        switch kind {
        case "system":
            return updated(Lang.t(key("system",
                "bridge.weather_preview_system")))
        case "qweather":
            return updated(Lang.t(key("qweather",
                "bridge.weather_preview_qweather")))
        case "caiyun":
            return updated(Lang.t(key("caiyun",
                "bridge.weather_preview_caiyun")))
        case "updated":
            return updated("").trimmingCharacters(
                in: CharacterSet(charactersIn: " ·"))
        default:
            var s = Lang.t(key("stale",
                "bridge.weather_preview_stale"))
            if !time.isEmpty {
                s += " · " + Lang.t(key("last",
                    "bridge.weather_preview_last"))
                    .replacingOccurrences(
                        of: "{time}", with: time)
            }
            return s
        }
    }
}

// ── 插件配置与密钥（宿主 API 二期配置与 密钥，docs/HOST-API-UPGRADE.md §4.1）：
// manifest config 声明解析校验、schema 规范形/哈希（cfg 段签名绑定，见
// MomentBridgePlugin.swift 文件头）、宿主 原生渲染表单与值存储。非密值按插件 id 隔离存
// 本机 UserDefaults；secret 存 Keychain（ThisDeviceOnly、不同步），永不同步、不进备份/
// 导出/诊断日志， Diag 只记 key 名与结果不记值与长度。脚本面只读非密值（secret 恒 null），
// secret 明文只经宿主内部 resolveSecret/resolveCredential 供 net 凭据槽与 ai 注入消费。
// Web 同式 plugin-host/config.js （WebCrypto AES-GCM + IDB 密钥），契约 真源
// bridge/contract/WEB-HOST.md 二期配置节，capabilities features.config 渲染/存储/脚本面
// 齐备翻 true。

import Foundation
import Security
import SwiftUI

/// 配置字段类型（secret 禁带 default，解析单点校验）。
enum BridgePluginConfigType: String {
    case text, secret, number, boolean, select
}

/// 配置字段默认值（与 type 同型）。
enum BridgePluginConfigDefault {
    case string(String)
    case number(Double)
    case boolean(Bool)
}

/// 配置声明一项（manifest config 数组元素的结构化真值，非裸字典）：key 全表唯一且
/// ^[a-z][a-z0-9_]{0,63}$，label 非空≤80 字符、禁竖线与控制字符，options 仅 select 带（2..32
/// 唯一项），其余值域见 BridgePluginConfigSchema.parse。
struct BridgePluginConfigField: Identifiable {
    let key: String
    let type: BridgePluginConfigType
    let label: String
    let required: Bool
    let options: [String]
    let defaultValue: BridgePluginConfigDefault?
    /// number 值域（可选，manifest min/max）：
    /// 保存校验认此，缺省时 lat/lon key 走
    /// 坐标兜底范围（effectiveRange）。
    var minValue: Double? = nil
    var maxValue: Double? = nil
    /// 占位示例（可选，manifest placeholder）：
    /// 表单占位只显示例值、不复述 label。
    var placeholder: String? = nil
    var id: String { key }
    /// 生效数值范围：schema min/max 优先，
    /// lat/lon key 兜底 -90..90/-180..180
    /// （存量 text 型坐标声明同认），余 nil。
    var effectiveRange: (min: Double, max: Double)? {
        if minValue != nil || maxValue != nil {
            return (minValue ?? -.infinity,
                    maxValue ?? .infinity)
        }
        switch key {
        case "lat": return (-90, 90)
        case "lon": return (-180, 180)
        default: return nil
        }
    }
    var isCoordinate: Bool {
        key == "lat" || key == "lon"
    }
}

enum BridgePluginConfigSchema {
    /// config 声明解析校验单点（与 Web/契约同口径）：缺省回 []，任一不合规回 nil 整包拒
    /// （invalid_params，消息"plugin config declaration invalid"，与 network/icon 同式）。
    /// 数组 ≤32 项；每项只许 key/type/label/required/options/default/min/max/
    /// placeholder 九键，未知键拒；min/max 仅 number（有限数、min≤max、default
    /// 须在域内），placeholder 仅 text/number/secret（同 label 文本值域）；
    /// key^[a-z][a-z0-9_]{0,63}$ 全表唯一（天气 secret 键 qweatherKey/caiyunKey
    /// 例外）；label 非空 ≤80、禁竖线与控制字符；required
    /// 可选布尔默认 false；options 仅 select 必填 2..32 唯一非空 ≤80、禁竖线与控制字符
    /// 项、非 select 禁带；default secret 禁带、其余与 type 同型（select 须在 options
    /// 内、number 有限数；text/select 字符串值同禁竖线与控制字符——规范形以 |、\u{1f}、
    /// \n 分隔，禁入分隔符防不同 schema 撞同一规范形，三端同式同回码）。
    static func parse(_ raw: Any?) -> [BridgePluginConfigField]? {
        guard let raw else { return [] }
        guard let items = raw as? [Any], items.count <= 32 else { return nil }
        let allowed: Set<String> = ["key", "type", "label",
            "required", "options", "default", "min", "max",
            "placeholder"]
        var seen: Set<String> = []
        var out: [BridgePluginConfigField] = []
        for item in items {
            guard let obj = item as? [String: Any], Set(obj.keys).isSubset(of: allowed),
                  let key = obj["key"] as? String,
                  isConfigKey(key, typeRaw: obj["type"] as? String),
                  seen.insert(key).inserted, let typeRaw = obj["type"] as? String,
                  let type = BridgePluginConfigType(rawValue: typeRaw),
                  let label = obj["label"] as? String, isConfigText(label)
            else { return nil }
            var required = false
            if let rawRequired = obj["required"] {
                guard let value = jsonBool(rawRequired) else { return nil }
                required = value
            }
            var options: [String] = []
            if type == .select {
                guard let rawOptions = obj["options"] as? [Any],
                      (2...32).contains(rawOptions.count) else { return nil }
                for rawOption in rawOptions {
                    guard let option = rawOption as? String, isConfigText(option),
                          !options.contains(option) else { return nil }
                    options.append(option)
                } } else if obj["options"] != nil {
                return nil
            }
            var minValue: Double?
            var maxValue: Double?
            if obj["min"] != nil || obj["max"] != nil {
                guard type == .number else { return nil }
                if let rawMin = obj["min"] {
                    guard let value = jsonNumber(rawMin)
                    else { return nil }
                    minValue = value
                }
                if let rawMax = obj["max"] {
                    guard let value = jsonNumber(rawMax)
                    else { return nil }
                    maxValue = value
                }
                if let lo = minValue, let hi = maxValue,
                   lo > hi { return nil }
            }
            var placeholder: String?
            if let rawPlaceholder = obj["placeholder"] {
                guard type == .text || type == .number
                        || type == .secret,
                      let value = rawPlaceholder as? String,
                      isConfigText(value) else { return nil }
                placeholder = value
            }
            var defaultValue: BridgePluginConfigDefault?
            if let rawDefault = obj["default"] {
                switch type {
                case .secret:
                    return nil
                case .text:
                    guard let value = rawDefault as? String, isConfigStringValue(value)
                    else { return nil }
                    defaultValue = .string(value)
                case .select:
                    guard let value = rawDefault as? String, isConfigStringValue(value),
                          options.contains(value) else { return nil }
                    defaultValue = .string(value)
                case .number:
                    guard let value = jsonNumber(rawDefault),
                          value >= (minValue ?? -.infinity),
                          value <= (maxValue ?? .infinity)
                    else { return nil }
                    defaultValue = .number(value)
                case .boolean:
                    guard let value = jsonBool(rawDefault) else { return nil }
                    defaultValue = .boolean(value)
                }
            }
            out.append(BridgePluginConfigField(key: key, type: type, label: label,
                required: required, options: options, defaultValue: defaultValue,
                minValue: minValue, maxValue: maxValue,
                placeholder: placeholder))
        }
        return out
    }

    /// key 形态：^[a-z][a-z0-9_]{0,63}$，天气宿主托管 secret 键
    /// qweatherKey/caiyunKey 为唯一例外（仅 secret 型，与 Web/作者工具同口径）。
    private static func isConfigKey(_ key: String, typeRaw: String?) -> Bool {
        if (key == "qweatherKey" || key == "caiyunKey") && typeRaw == "secret" {
            return true
        }
        let scalars = Array(key.unicodeScalars)
        guard (1...64).contains(scalars.count), (0x61...0x7a).contains(scalars[0].value)
        else { return false }
        return scalars.dropFirst().allSatisfy {
            (0x61...0x7a).contains($0.value) || (0x30...0x39).contains($0.value)
                || $0.value == 0x5f
        }
    }

    /// label/option 文本值域：非空 ≤80 码点（unicodeScalars 计数，与 Web[...s].length
    /// 同口径；Swift Character 字素计数会放行组合字符超限标签）、禁竖线（0x7c）与控制字
    /// 符（<0x20、0x7f，含规范形分隔符 \u{1f} 与 \n）。
    private static func isConfigText(_ text: String) -> Bool {
        !text.isEmpty && text.unicodeScalars.count <= 80 && isConfigStringValue(text)
    }

    /// default 字符串值域（text/select）：同禁竖线与控制字符，防规范形歧义；长度不另限
    /// （与 Web/作者工具同式）。
    private static func isConfigStringValue(_ text: String) -> Bool {
        text.unicodeScalars.allSatisfy {
            $0.value >= 0x20 && $0.value != 0x7f && $0.value != 0x7c
        }
    }

    /// JSON 布尔判别：NSNumber 桥接会把数字 1 也读成 Bool，认 objCType "c"（JSON 布尔的
    /// CFBoolean 编码，数字恒 q/d）才算布尔（同型校验单点）。
    static func jsonBool(_ value: Any) -> Bool? {
        guard let number = value as? NSNumber, String(cString: number.objCType) == "c"
        else { return nil }
        return number.boolValue
    }

    static func jsonNumber(_ value: Any) -> Double? {
        guard let number = value as? NSNumber, String(cString: number.objCType) != "c",
              number.doubleValue.isFinite else { return nil }
        return number.doubleValue
    }

    /// config schema 规范形（跨端契约单点）：字段按 key 排序，每行
    /// key|type|label|required(1/0)|options 以 \u{1f} 连接或 -|default 在位回 =规范值、
    /// 缺省回 -，行以 \n 连接。
    static func canonicalForm(_ config: [BridgePluginConfigField]) -> String {
        config.sorted { $0.key < $1.key }.map { field in
                let options = field.options.isEmpty ? "-" : field.options.joined(
                        separator: "\u{1f}")
                // default 在位回 "=" + 规范值、缺省回 "-"：text default 恰为"-" 时不与
                // 缺省撞同一规范形。
                let fallback: String
                switch field.defaultValue {
                case .string(let value):
                    fallback = "=" + value
                case .number(let value):
                    fallback = "=" + canonicalNumber(value)
                case .boolean(let value):
                    fallback = value ? "=true" : "=false"
                case nil:
                    fallback = "-"
                }
                var row = [field.key, field.type.rawValue, field.label,
                        field.required ? "1" : "0", options, fallback]
                    .joined(separator: "|")
                // min/max/placeholder 任一在位才追加段：
                // 全缺省行与旧规范形逐字节一致（存量签名
                // 不失效），在位时签名绑定三值不撞形。
                if field.minValue != nil || field.maxValue != nil
                    || field.placeholder != nil {
                    row += "|min=" + (field.minValue.map(
                            canonicalNumber) ?? "-")
                        + "|max=" + (field.maxValue.map(
                            canonicalNumber) ?? "-")
                        + "|ph=" + (field.placeholder ?? "-")
                }
                return row
            }.joined(separator: "\n")
    }

    /// config schema 哈希：sha256(规范形 UTF-8) 小写 hex，进签名载荷 cfg 段。
    static func schemaHash(_ config: [BridgePluginConfigField]) -> String {
        BridgeHash.sha256Hex(Data(canonicalForm(config).utf8))
    }

    /// number default 规范值：最短十进制、整数无小数点，与 JS Number::toString 同式（跨
    /// 端规范形逐字节一致单点）。数字串取与 JS 相同的最近往返选择：精度 1..17 逐档 %.e
    /// 正确舍入（最近、平局取偶），首个解析回原值的档即最短档——Swift Double 描述的最短
    /// 串偶非最近值（如 123456789012345680000 给 …567 而 JS 给 …568），不可直用。再按
    /// ECMAScript 位值规则重排（定点区 [1e-6, 1e21)，外走指数形）。
    static func canonicalNumber(_ value: Double) -> String {
        if value == 0 { return "0" }
        let sign = value < 0 ? "-" : ""
        let magnitude = abs(value)
        var digits = ""
        var point = 0
        for precision in 1...17 {
            let text = String(format: "%.*e", locale: Locale(identifier: "en_US_POSIX"),
                precision - 1, magnitude)
            guard Double(text) == magnitude, let e = text.firstIndex(
                      where: { $0 == "e" || $0 == "E" }) else { continue }
            let mantissa = text[..<e]
            digits = mantissa.filter { $0 != "." }
            point = (Int(text[text.index(after: e)...]) ?? 0) + 1
            break
        }
        while digits.hasSuffix("0") {
            digits.removeLast()
        }
        let k = digits.count
        let n = point
        if k <= n && n <= 21 {
            return sign + digits + String(repeating: "0", count: n - k)
        }
        if 0 < n && n <= 21 {
            let cut = digits.index(digits.startIndex, offsetBy: n)
            return sign + digits[..<cut] + "." + digits[cut...]
        }
        if -6 < n && n <= 0 {
            return sign + "0." + String(repeating: "0", count: -n) + digits
        }
        let exp = n - 1
        let expText = "e" + (exp >= 0 ? "+" : "-") + String(abs(exp))
        if k == 1 { return sign + digits + expText }
        let cut = digits.index(after: digits.startIndex)
        return sign + digits[..<cut] + "." + digits[cut...] + expText
    }
}

// ── 配置值存储（实现段）──
// 值形态复用 BridgePluginConfigDefault 三型（string/number/boolean），secret 值同走
// .string 但只进 Keychain。
extension BridgePluginConfigDefault {
    var jsonValue: Any {
        switch self {
        case .string(let v): return v
        case .number(let v): return v
        case .boolean(let v): return v
        }
    }
}

enum BridgePluginConfigStore {
    static let maxValueBytes = 8192
    /// 官方天气插件 id 单源：首页卡认其配置
    /// （坐标/单位/key），保存/清除/对账后
    /// 通知首页刷新同认此。
    static let weatherPluginId =
        "app.moment.official.weather"
    private static let keychainService = "app.moment.plugin-config"

    private static func plainKey(_ pluginId: String) -> String {
        "bridgePluginConfig." + pluginId
    }
    private static func account(_ pluginId: String, _ key: String)
        -> String {
        pluginId + "/" + key
    }
    /// 非密存值表：key → {type, value}，type 标签消 NSNumber 布尔/数字歧义，与声明 type
    /// 不符视为无存值（更新对账另行清理）。
    private static func loadPlain(_ pluginId: String)
        -> [String: [String: Any]] {
        UserDefaults.standard.dictionary(forKey: plainKey(pluginId))
            as? [String: [String: Any]] ?? [:]
    }
    private static func savePlain(_ pluginId: String,
        _ table: [String: [String: Any]]) {
        if table.isEmpty {
            UserDefaults.standard.removeObject(forKey: plainKey(pluginId)) } else {
            UserDefaults.standard.set(table, forKey: plainKey(pluginId))
        }
    }
    private static func storedPlain(_ manifest: BridgePluginManifest,
        _ field: BridgePluginConfigField)
        -> BridgePluginConfigDefault? {
        guard let entry = loadPlain(manifest.id)[field.key], entry["type"] as? String
                == field.type.rawValue, let raw = entry["value"] else { return nil }
        switch field.type {
        case .text, .select:
            return (raw as? String).map {.string($0) }
        case .number:
            guard let n = raw as? NSNumber, String(cString: n.objCType) != "c"
            else { return nil }
            return .number(n.doubleValue)
        case .boolean:
            guard let n = raw as? NSNumber, String(cString: n.objCType) == "c"
            else { return nil }
            return .boolean(n.boolValue)
        case .secret:
            return nil
        }
    }
    // Keychain 泛型密码项：ThisDeviceOnly+ synchronizable 显式关，永不同步、不进 iCloud
    // 与备份导出。
    private static func secretSet(_ pluginId: String, _ key: String,
        _ value: String) -> Bool {
        let base: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String:
                keychainService, kSecAttrAccount as String:
                account(pluginId, key),]
        SecItemDelete(base as CFDictionary)
        var add = base
        add[kSecValueData as String] = Data(value.utf8)
        add[kSecAttrAccessible as String] =
            kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        add[kSecAttrSynchronizable as String] = false
        return SecItemAdd(add as CFDictionary, nil) == errSecSuccess
    }
    private static func secretGet(_ pluginId: String, _ key: String)
        -> String? {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String:
                keychainService, kSecAttrAccount as String:
                account(pluginId, key), kSecReturnData as String: true,
            kSecMatchLimit as String:
                kSecMatchLimitOne,]
        var item: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
              let data = item as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
    private static func secretDelete(_ pluginId: String, _ key: String) {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String:
                keychainService, kSecAttrAccount as String:
                account(pluginId, key),]
        SecItemDelete(query as CFDictionary)
    }
    /// 该插件全部 secret 的 key 名（卸载/换钥清理认此，不依赖现行 manifest 声明集，防声
    /// 明已删的残留）。
    private static func secretKeys(_ pluginId: String) -> [String] {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String:
                keychainService, kSecReturnAttributes as String: true,
            kSecMatchLimit as String:
                kSecMatchLimitAll,]
        var items: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &items) == errSecSuccess,
              let rows = items
                as? [[String: Any]] else { return [] }
        let prefix = pluginId + "/"
        return rows.compactMap {
            $0[kSecAttrAccount as String]
                as? String
        }.filter { $0.hasPrefix(prefix) }.map { String($0.dropFirst(prefix.count)) }
    }

    private static var legacyWeatherMigrated = false
    /// 旧独立天气页 key 存量一次性迁移
    /// （2026-12-28 裁定）：UserDefaults
    /// weatherKey_qweather/caiyun 迁入天气
    /// 插件 secret 配置 qweatherKey/
    /// caiyunKey（Keychain 加密存本机），
    /// 插件未装亦先迁（首装对账保留已声明
    /// secret，见 reconcile），迁移成功即
    /// 删旧键零残留；插件 secret 已有值时
    /// 以其为准、旧键直接退役；Keychain 写
    /// 失败保留旧键下次重试、不丢已填 key。
    /// Diag 只记 provider 名不记值。
    static func migrateLegacyWeatherKeys() {
        guard !legacyWeatherMigrated else { return }
        legacyWeatherMigrated = true
        for (legacy, field) in [
            ("qweather", "qweatherKey"),
            ("caiyun", "caiyunKey")] {
            let oldKey = "weatherKey_" + legacy
            let old = UserDefaults.standard
                .string(forKey: oldKey) ?? ""
            guard !old.isEmpty else { continue }
            if secretGet(weatherPluginId, field) == nil,
               !secretSet(weatherPluginId, field, old) {
                legacyWeatherMigrated = false
                continue
            }
            UserDefaults.standard.removeObject(
                forKey: oldKey)
            DiagLog.shared.log(.info,
                "PLUGIN weather_key_migrated "
                + "provider=\(legacy) src=plugin-config")
        }
    }
    /// 宿主内部 secret 读（首页天气认插件
    /// key）：不经脚本面、不记日志；天气
    /// 插件读前先跑旧 key 迁移。
    static func hostSecret(pluginId: String,
        key: String) -> String? {
        if pluginId == weatherPluginId {
            migrateLegacyWeatherKeys()
        }
        return secretGet(pluginId, key)
    }
    /// 宿主内部 secret 清（桥 clearWeatherKey
    /// 单点）：连旧键残留一并清，零残留。
    static func clearHostSecret(pluginId: String,
        key: String, legacyKey: String? = nil) {
        secretDelete(pluginId, key)
        if let legacyKey {
            UserDefaults.standard.removeObject(
                forKey: legacyKey)
        }
    }

    struct FieldState: Identifiable {
        let field: BridgePluginConfigField
        let hasValue: Bool
        /// 非密有效值（存值 ?? default）；secret 恒 nil，永不回显明文。
        let value: BridgePluginConfigDefault?
        var id: String { field.key }
    }
    /// 字段呈现态（渲染单源）：声明序，secret 只回 hasValue。
    static func fieldStates(_ manifest: BridgePluginManifest)
        -> [FieldState] {
        if manifest.id == weatherPluginId {
            migrateLegacyWeatherKeys()
        }
        return manifest.config.map { field in
            if field.type == .secret {
                return FieldState(field: field, hasValue: secretGet(
                        manifest.id, field.key) != nil, value: nil)
            }
            let stored = storedPlain(manifest, field)
            return FieldState(field: field, hasValue: stored != nil
                    || field.defaultValue != nil, value: stored ?? field.defaultValue)
        }
    }
    /// required 未填清单（无存值且无 default）：运行/外发前宿主认此拒
    /// plugin_config_missing。
    static func missingRequired(_ manifest: BridgePluginManifest)
        -> [String] {
        fieldStates(manifest).filter { $0.field.required && !$0.hasValue }
            .map { $0.field.key }
    }
    /// 脚本面读：非密回有效值，未声明/未填回 nil（宿主面转 undefined），secret 回
    /// NSNull（明文永不进脚本）。
    static func scriptValue(_ manifest: BridgePluginManifest, key: String) -> Any? {
        guard let field = manifest.config.first(where: { $0.key == key })
        else { return nil }
        if field.type == .secret {
            return NSNull()
        }
        return (storedPlain(manifest, field) ?? field.defaultValue)?.jsonValue
    }
    static func scriptHas(_ manifest: BridgePluginManifest, key: String) -> Bool {
        fieldStates(manifest).first(where: { $0.field.key == key })?.hasValue ?? false
    }
    /// 值校验单点（与声明同型）：select 在 options 内、number 有限、text/secret UTF-8 ≤
    /// 8192 字节。
    static func validate(_ field: BridgePluginConfigField,
        _ value: BridgePluginConfigDefault)
        -> Bool {
        switch (field.type, value) {
        case (.text, .string(let v)):
            guard v.utf8.count <= maxValueBytes
            else { return false }
            // 存量 text 型 lat/lon 同认数值+坐标
            // 范围，非法坐标不落盘。
            if field.isCoordinate {
                guard let n = Double(v.trimmingCharacters(
                        in: .whitespaces)),
                      let range = field.effectiveRange
                else { return false }
                return n.isFinite
                    && n >= range.min && n <= range.max
            }
            return true
        case (.secret, .string(let v)):
            return v.utf8.count <= maxValueBytes
        case (.select, .string(let v)):
            return field.options.contains(v)
        case (.number, .number(let v)):
            guard v.isFinite else { return false }
            if let range = field.effectiveRange {
                return v >= range.min && v <= range.max
            }
            return true
        case (.boolean, .boolean):
            return true
        default:
            return false
        }
    }
    /// 保存单点：values 认 key → 值，.some(nil) 清除、缺键保持现值。未声明 key 或值不合
    /// 规整批拒零写入。Diag 只记 key 名与结果。
    static func save(_ manifest: BridgePluginManifest, values: [String:
            BridgePluginConfigDefault?]) -> Result<(saved: [String], cleared: [String]),
                BridgeToolError> {
        for (key, value) in values {
            guard let field = manifest.config.first(where: { $0.key == key }) else {
                return .failure(.invalidParams("plugin config key "
                    + "undeclared: " + key))
            }
            if let value, !validate(field, value) {
                return .failure(.invalidParams("plugin config value "
                    + "invalid: " + key))
            }
        }
        var plain = loadPlain(manifest.id)
        var saved: [String] = []
        var cleared: [String] = []
        for field in manifest.config {
            guard let entry = values[field.key] else { continue }
            guard let value = entry else {
                if field.type == .secret {
                    secretDelete(manifest.id, field.key) } else {
                    plain.removeValue(forKey: field.key)
                }
                cleared.append(field.key)
                continue
            }
            if field.type == .secret {
                guard case .string(let v) = value, secretSet(manifest.id, field.key, v)
                else {
                    return .failure(BridgeToolError(code: "plugin_config_"
                                + "store_failed", message: "keychain "
                                + "write failed: " + field.key))
                } } else {
                plain[field.key] = ["type": field.type.rawValue,
                    "value": value.jsonValue,]
            }
            saved.append(field.key)
        }
        savePlain(manifest.id, plain)
        notifyWeatherIfNeeded(manifest.id)
        DiagLog.shared.log(.info, "PLUGIN config_save id=\(manifest.id) "
            + "saved=\(saved.joined(separator: ",")) "
            + "cleared=\(cleared.joined(separator: ",")) "
            + "src=plugin:\(manifest.id)")
        return .success((saved, cleared))
    }
    /// 宿主内部密钥解析（句柄注入点）：只认本插件已声明 secret，未填回
    /// plugin_config_missing。返回值只供宿主外发拼装，不得回脚本/记日志。
    static func resolveSecret(_ manifest: BridgePluginManifest, key: String)
        -> Result<String, BridgeToolError> {
        guard let field = manifest.config.first(where: { $0.key == key }),
              field.type == .secret else {
            return .failure(.invalidParams("plugin config secret "
                + "undeclared: " + key))
        }
        guard let value = secretGet(manifest.id, key) else {
            return .failure(BridgeToolError(code: "plugin_config_missing",
                message: "plugin config " + "missing: " + key))
        }
        return .success(value)
    }
    /// 凭据槽绑定解析（net credentialSlot/ weather provider 接口预留）：槽名与字段 key
    /// 两命名空间，bindings 认槽名 → secret 字段 key；单 secret 字段默认绑定全部槽，多
    /// 字段无绑定回 net_credential_missing 不猜。
    static func resolveCredential(_ manifest: BridgePluginManifest, slot: String,
        bindings: [String: String] = [:])
        -> Result<String, BridgeToolError> {
        let secrets = manifest.config.filter {
            $0.type == .secret }
        let key = bindings[slot] ?? (secrets.count == 1 ? secrets[0].key : nil)
        guard let key, let field = manifest.config.first(where: { $0.key == key }),
              field.type == .secret else {
            return .failure(BridgeToolError(code: "net_credential_missing",
                message: "credential slot " + "unbound: " + slot))
        }
        switch resolveSecret(manifest, key: key) {
        case .success(let v):
            return .success(v)
        case .failure(let e)
            where e.code == "plugin_config_missing":
            return .failure(BridgeToolError(code: "net_credential_missing",
                message: "credential slot " + "unfilled: " + slot))
        case .failure(let e):
            return .failure(e)
        }
    }
    /// 更新对账：同 key 同 type 保留值，type 变更或 key 消失删该项；同 id 换签名钥清全
    /// 部 secret（防冒名继承凭据），非密按新 schema 保留。
    static func reconcile(old: BridgePluginManifest?, new: BridgePluginManifest,
        keyChanged: Bool) {
        var plain = loadPlain(new.id)
        let keepPlain = Set(new.config.filter {
            field in
            field.type != .secret && old?.config.first(where: { $0.key == field.key })?
                    .type == field.type
        }.map { $0.key })
        plain = plain.filter {
            keepPlain.contains($0.key) }
        savePlain(new.id, plain)
        // 首装（old nil）保留新声明 secret：
        // 旧天气 key 迁移先于安装落 Keychain，
        // 首装对账不得把已迁 key 清掉；换钥
        // 仍全清防冒名继承。
        let keepSecrets = keyChanged ? Set<String>() : Set(new.config.filter { field in
                field.type == .secret && (old == nil
                    || old?.config.first(where: {
                            $0.key == field.key })?.type == .secret)
              }.map { $0.key })
        for key in secretKeys(new.id)
        where !keepSecrets.contains(key) {
            secretDelete(new.id, key)
        }
        notifyWeatherIfNeeded(new.id)
        DiagLog.shared.log(.info, "PLUGIN config_reconcile " + "id=\(new.id) "
            + "keyChanged=\(keyChanged) " + "src=plugin:\(new.id)")
    }
    /// 天气插件配置变更通知首页卡刷新
    /// （保存/清除/对账单点）：失效旧缓存
    /// 按新坐标/单位/key 重拉。
    private static func notifyWeatherIfNeeded(
        _ pluginId: String) {
        guard pluginId == weatherPluginId else { return }
        WeatherService.shared
            .invalidateAfterPluginConfigChange()
    }
    /// 卸载清理：删该插件全部配置与密钥（secret 认 Keychain 扫描，不依赖现行声明集）。
    static func clear(pluginId: String) {
        savePlain(pluginId, [:])
        for key in secretKeys(pluginId) {
            secretDelete(pluginId, key)
        }
        notifyWeatherIfNeeded(pluginId)
        DiagLog.shared.log(.info, "PLUGIN config_clear id=\(pluginId) "
            + "src=plugin:\(pluginId)")
    }
}

// ── WeatherKit 系统源（312 用户裁定：系统
// 默认生效、和风/彩云兜底，插件注入形态
// 不变）。entitlement weatherkit 在列才
// 可用；失败（未授权/无网/地区）记决策行
// 分责后回 nil 落兜底链，不冒充生效。
// 状况认既有 weather.cond.* 键族呈现层
// 本地化，不新造文案面。文件落点：天气
// 主文件近 1000 行帽，扩展随插件配置面。
import CoreLocation
import WeatherKit

extension WeatherService {
    /// WeatherKit 状况→状况键单点（当前/逐时
    /// 同认，不另造文案面）。
    static func conditionKey(
        _ condition: WeatherCondition
    ) -> String {
        switch condition {
        case .clear, .mostlyClear, .hot, .frigid:
            return "weather.cond.clear"
        case .partlyCloudy:
            return "weather.cond.partly_cloudy"
        case .cloudy, .mostlyCloudy:
            return "weather.cond.cloudy"
        case .drizzle, .freezingDrizzle:
            return "weather.cond.light_rain"
        case .rain, .sunShowers:
            return "weather.cond.moderate_rain"
        case .heavyRain:
            return "weather.cond.heavy_rain"
        case .thunderstorms, .scatteredThunderstorms,
             .isolatedThunderstorms, .strongStorms,
             .hurricane, .tropicalStorm:
            return "weather.cond.thunder_shower"
        case .sleet, .freezingRain, .wintryMix, .hail:
            return "weather.cond.sleet"
        case .flurries, .sunFlurries, .snow:
            return "weather.cond.light_snow"
        case .heavySnow, .blizzard, .blowingSnow:
            return "weather.cond.heavy_snow"
        case .foggy:
            return "weather.cond.fog"
        case .haze, .smoky:
            return "weather.cond.light_haze"
        case .blowingDust:
            return "weather.cond.dust"
        case .breezy, .windy:
            return "weather.cond.wind"
        @unknown default:
            return "weather.cond.cloudy"
        }
    }
    func fetchWeatherKit(lat: Double, lng: Double,
                         ipCity: String,
                         fahrenheit: Bool)
        async -> Now? {
        do {
            let loc = CLLocation(latitude: lat,
                                 longitude: lng)
            let weather = try await WeatherKit
                .WeatherService.shared.weather(for: loc)
            let cur = weather.currentWeather
            let celsius = cur.temperature
                .converted(to: .celsius).value
            let key = Self.conditionKey(cur.condition)
            let resolved = await resolveCity(
                lat: lat, lng: lng,
                key: Self.key("qweather"),
                ipCity: ipCity)
            noteWeatherKitFail("")
            DiagLog.shared.log(.info,
                "WEATHER fetched provider=weatherkit "
                + "citysrc=\(resolved.source) src=weather")
            var w = Now(
                temp: Self.displayTemp(
                    Int(celsius.rounded()),
                    fahrenheit: fahrenheit),
                city: resolved.city, text: "",
                condKey: key)
            // 预报面（C 档）：daily 首日高低温+
            // hourly 未来逐时，缺席只空预报。
            if let day = weather.dailyForecast
                .forecast.first {
                w.high = Self.displayTemp(
                    Int(day.highTemperature
                        .converted(to: .celsius)
                        .value.rounded()),
                    fahrenheit: fahrenheit)
                w.low = Self.displayTemp(
                    Int(day.lowTemperature
                        .converted(to: .celsius)
                        .value.rounded()),
                    fahrenheit: fahrenheit)
            }
            let nowDate = Date()
            w.hourly = weather.hourlyForecast
                .forecast
                .filter { $0.date >= nowDate
                    .addingTimeInterval(-3600) }
                .prefix(8).map { h in
                    Now.Hour(
                        hour: Calendar.current
                            .component(.hour,
                                       from: h.date),
                        temp: Self.displayTemp(
                            Int(h.temperature
                                .converted(to: .celsius)
                                .value.rounded()),
                            fahrenheit: fahrenheit),
                        condKey: Self.conditionKey(
                            h.condition))
                }
            return w
        } catch {
            // 分责决策行：域/码/类三值一行定责
            // （auth=签名 App ID 未含 WeatherKit
            // 能力/App Services，系统侧不可用，
            // 非代码误判；状态行同账带原因）。
            let ns = error as NSError
            let kind = Self.weatherKitFailKind(
                domain: ns.domain, code: ns.code)
            noteWeatherKitFail(kind)
            DiagLog.shared.log(.info,
                "WEATHER weatherkit failed "
                + "kind=\(kind) domain=\(ns.domain) "
                + "code=\(ns.code) src=weather")
            return nil
        }
    }
}
/// ── 天气 B 版预览面（自 ConfigForm 迁入
/// 守单文件上限，表单消费）──
/// 定位钮按下态：变色（压暗）+微缩。
struct LocatePressStyle: ButtonStyle {
    func makeBody(configuration: Configuration)
        -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed
                ? 0.97 : 1)
            .brightness(configuration.isPressed
                ? -0.06 : 0)
            .animation(.easeOut(duration: 0.12),
                       value: configuration.isPressed)
    }
}

/// 天气预览卡（B 版，宿主注入点=配置
/// 表单顶部；协调线如需上提详情卡外，
/// 直搬本组件）：纯色卡一行城市/温度/
/// 状况（首页卡同源 WeatherService.now，
/// 失效期认 lastKnown 快照不闪空）+卡底
/// 状态小字三态用户话，不露鉴权细节、
/// 兜底不冒充系统源，自填生效带
/// 「你的密钥」，暂未获取带上次时刻+重试。
struct WeatherPreviewCard: View {
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var weather =
        WeatherService.shared
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1) }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout) }
    private var f28: CGFloat {
        FontFactory.scaledSize(28, style: .title1) }
    /// 状态三态派生单点（纯函数，断言
    /// 认真值表）：system/和风/彩云兜底/
    /// updated（源不明只报更新）/stale。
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
    var body: some View {
        let shown = weather.now ?? weather.lastKnown?.now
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
                HStack(alignment: .firstTextBaseline,
                       spacing: 10) {
                    if !now.city.isEmpty {
                        Text(now.city)
                            .font(FontFactory.font(
                                size: f16,
                                weight: .bold))
                            .foregroundStyle(T.textMain)
                    }
                    Text(verbatim: "\(now.temp)°")
                        .font(FontFactory.font(
                            size: f28, weight: .bold))
                        .foregroundStyle(T.textMain)
                    if !now.displayText.isEmpty {
                        Text(now.displayText)
                            .font(FontFactory.font(
                                size: f16,
                                weight: .regular))
                            .foregroundStyle(
                                T.textSecondary)
                    }
                }
            } else {
                Text(Lang.t("bridge.weather_preview_empty"))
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
                if kind == "stale" {
                    Button(Lang.t("bridge.weather_preview_retry")) {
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
                s += " · " + Lang.t("bridge.weather_preview_updated")
                    .replacingOccurrences(
                        of: "{time}", with: time)
            }
            if (provider == "qweather"
                    || provider == "caiyun"),
               weather.usesCustomKey(provider) {
                s += " · " + Lang.t("bridge.weather_preview_custom_key")
            }
            return s
        }
        switch kind {
        case "system":
            return updated(Lang.t("bridge.weather_preview_system"))
        case "qweather":
            return updated(Lang.t("bridge.weather_preview_qweather"))
        case "caiyun":
            return updated(Lang.t("bridge.weather_preview_caiyun"))
        case "updated":
            return updated("").trimmingCharacters(
                in: CharacterSet(charactersIn: " ·"))
        default:
            var s = Lang.t("bridge.weather_preview_stale")
            if !time.isEmpty {
                s += " · " + Lang.t("bridge.weather_preview_last")
                    .replacingOccurrences(
                        of: "{time}", with: time)
            }
            return s
        }
    }
}

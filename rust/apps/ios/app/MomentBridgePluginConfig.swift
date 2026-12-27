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
    var id: String { key }
}

enum BridgePluginConfigSchema {
    /// config 声明解析校验单点（与 Web/契约同口径）：缺省回 []，任一不合规回 nil 整包拒
    /// （invalid_params，消息"plugin config declaration invalid"，与 network/icon 同式）。
    /// 数组 ≤32 项；每项只许 key/type/label/required/options/default 六键，未知键拒；
    /// key^[a-z][a-z0-9_]{0,63}$ 全表唯一；label 非空 ≤80、禁竖线与控制字符；required
    /// 可选布尔默认 false；options 仅 select 必填 2..32 唯一非空 ≤80、禁竖线与控制字符
    /// 项、非 select 禁带；default secret 禁带、其余与 type 同型（select 须在 options
    /// 内、number 有限数；text/select 字符串值同禁竖线与控制字符——规范形以 |、\u{1f}、
    /// \n 分隔，禁入分隔符防不同 schema 撞同一规范形，三端同式同回码）。
    static func parse(_ raw: Any?) -> [BridgePluginConfigField]? {
        guard let raw else { return [] }
        guard let items = raw as? [Any], items.count <= 32 else { return nil }
        let allowed: Set<String> = ["key", "type", "label",
            "required", "options", "default"]
        var seen: Set<String> = []
        var out: [BridgePluginConfigField] = []
        for item in items {
            guard let obj = item as? [String: Any], Set(obj.keys).isSubset(of: allowed),
                  let key = obj["key"] as? String, isConfigKey(key),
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
                    guard let value = jsonNumber(rawDefault) else { return nil }
                    defaultValue = .number(value)
                case .boolean:
                    guard let value = jsonBool(rawDefault) else { return nil }
                    defaultValue = .boolean(value)
                }
            }
            out.append(BridgePluginConfigField(key: key, type: type, label: label,
                required: required, options: options, defaultValue: defaultValue))
        }
        return out
    }

    private static func isConfigKey(_ key: String) -> Bool {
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
    private static func jsonBool(_ value: Any) -> Bool? {
        guard let number = value as? NSNumber, String(cString: number.objCType) == "c"
        else { return nil }
        return number.boolValue
    }

    private static func jsonNumber(_ value: Any) -> Double? {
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
                return [field.key, field.type.rawValue, field.label,
                        field.required ? "1" : "0", options, fallback]
                    .joined(separator: "|")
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
    private static func canonicalNumber(_ value: Double) -> String {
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
        manifest.config.map { field in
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
        case (.text, .string(let v)), (.secret, .string(let v)):
            return v.utf8.count <= maxValueBytes
        case (.select, .string(let v)):
            return field.options.contains(v)
        case (.number, .number(let v)):
            return v.isFinite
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
        let keepSecrets = keyChanged ? Set<String>() : Set(new.config.filter { field in
                field.type == .secret && old?.config.first(where: {
                            $0.key == field.key })?.type == .secret
              }.map { $0.key })
        for key in secretKeys(new.id)
        where !keepSecrets.contains(key) {
            secretDelete(new.id, key)
        }
        DiagLog.shared.log(.info, "PLUGIN config_reconcile " + "id=\(new.id) "
            + "keyChanged=\(keyChanged) " + "src=plugin:\(new.id)")
    }
    /// 卸载清理：删该插件全部配置与密钥（secret 认 Keychain 扫描，不依赖现行声明集）。
    static func clear(pluginId: String) {
        savePlain(pluginId, [:])
        for key in secretKeys(pluginId) {
            secretDelete(pluginId, key)
        }
        DiagLog.shared.log(.info, "PLUGIN config_clear id=\(pluginId) "
            + "src=plugin:\(pluginId)")
    }
}

// ── 配置表单（宿主原生渲染）──
// 字段按声明序；表单挂安全标记 moment.safety.config，界面操控不可驱动。secret 掩码输入，
// 已存只显「已设置」与清除入口，永不回显明文；非密 default 预填。保存认
// BridgePluginConfigStore.save 单点，值校验失败明示不静默。
struct BridgePluginConfigForm: View {
    @EnvironmentObject private var langStore: LangStore
    let manifest: BridgePluginManifest
    // 工具链无 @State 宏插件，表单态走 ObservableObject 盒（全仓纪律）。
    final class FormUI: ObservableObject {
        @Published var states:
            [BridgePluginConfigStore.FieldState] = []
        @Published var textDrafts: [String: String] = [:]
        @Published var secretDrafts: [String: String] = [:]
        @Published var secretClears: Set<String> = []
        @Published var boolDrafts: [String: Bool] = [:]
        @Published var notice: String?
        @Published var noticeOk = true
    }
    @StateObject private var ui = FormUI()
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1) }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote) }
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body) }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout) }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(Lang.t("bridge.plugin_config")).font(FontFactory.font(
                    size: f16, weight: .bold)).foregroundStyle(T.textMain)
            ForEach(ui.states) { fieldRow($0) }
            Text(Lang.t("bridge.plugin_config_secret_note")).font(FontFactory.font(
                    size: f12, weight: .regular)).foregroundStyle(T.textSecondary)
            if let notice = ui.notice {
                Text(notice).font(FontFactory.font(size: f13, weight: .regular))
                    .foregroundStyle(ui.noticeOk ? T.success : T.warning)
            }
            Button(Lang.t("bridge.plugin_config_save")) { save() }
                .font(FontFactory.font(size: f14, weight: .bold))
                .foregroundStyle(T.accent)
        }.padding(16).glassCard(radius: Radius.panel)
        .accessibilityIdentifier("moment.safety.config").onAppear { reload() }
    }
    private func reload() {
        ui.states = BridgePluginConfigStore.fieldStates(manifest)
        ui.textDrafts = [:]; ui.secretDrafts = [:]
        ui.secretClears = []; ui.boolDrafts = [:]
        for state in ui.states {
            switch state.field.type {
            case .text, .select:
                if case .string(let v)? = state.value {
                    ui.textDrafts[state.field.key] = v
                }
            case .number:
                if case .number(let v)? = state.value {
                    ui.textDrafts[state.field.key] = v == v.rounded()
                        ? String(Int(v)) : String(v)
                }
            case .boolean:
                if case .boolean(let v)? = state.value {
                    ui.boolDrafts[state.field.key] = v
                }
            case .secret:
                break
            }
        }
    }
    @ViewBuilder private func fieldRow(_ state: BridgePluginConfigStore.FieldState
    ) -> some View {
        let field = state.field
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Text(field.label).font(FontFactory.font(size: f14, weight: .bold))
                    .foregroundStyle(T.textMain)
                if field.required {
                    Text(Lang.t("bridge.plugin_config_required")).font(FontFactory.font(
                            size: f12, weight: .regular)).foregroundStyle(state.hasValue
                            ? T.textSecondary : T.warning)
                }
                Spacer()
                if field.type == .secret {
                    Text(Lang.t(state.hasValue && !ui.secretClears.contains(field.key)
                        ? "bridge.plugin_config_set" : "bridge.plugin_config_unset"))
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
            }
            switch field.type {
            case .text:
                TextField(field.label, text: draftBinding(field.key))
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
            case .secret:
                HStack(spacing: 12) {
                    SecureField(field.label, text: secretBinding(field.key))
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                    if state.hasValue {
                        Button(Lang.t("bridge.plugin_config_clear")) {
                            ui.secretClears.insert(field.key)
                            ui.secretDrafts[field.key] = ""
                        }.font(FontFactory.font(size: f13, weight: .regular))
                        .foregroundStyle(T.danger)
                    }
                }
            case .number:
                TextField(field.label, text: draftBinding(field.key))
                    .keyboardType(.decimalPad)
            case .boolean:
                Toggle(field.label, isOn: boolBinding(field.key)).labelsHidden()
                    .tint(T.accent).accessibilityLabel(field.label)
            case .select:
                Picker(field.label, selection: draftBinding(field.key)) {
                    ForEach(field.options, id: \.self) {
                        Text($0).tag($0)
                    }
                }.pickerStyle(.menu).labelsHidden().accessibilityLabel(field.label)
            }
        }
    }

    private func draftBinding(_ key: String) -> Binding<String> {
        Binding(get: { ui.textDrafts[key] ?? "" }, set: { ui.textDrafts[key] = $0 })
    }
    private func secretBinding(_ key: String) -> Binding<String> {
        Binding(get: { ui.secretDrafts[key] ?? "" }, set: {
                    ui.secretDrafts[key] = $0
                    if !$0.isEmpty {
                        ui.secretClears.remove(key)
                    }
                })
    }
    private func boolBinding(_ key: String) -> Binding<Bool> {
        Binding(get: { ui.boolDrafts[key] ?? false }, set: { ui.boolDrafts[key] = $0 })
    }

    private func save() {
        var values: [String: BridgePluginConfigDefault?] = [:]
        for state in ui.states {
            let field = state.field
            switch field.type {
            case .secret:
                if ui.secretClears.contains(field.key) {
                    values[field.key] = .some(nil) } else if let draft =
                    ui.secretDrafts[field.key], !draft.isEmpty {
                    values[field.key] = .string(draft)
                }
            case .text:
                let draft = ui.textDrafts[field.key] ?? ""
                values[field.key] = draft.isEmpty ? .some(nil) : .string(draft)
            case .select:
                if let draft = ui.textDrafts[field.key], !draft.isEmpty {
                    values[field.key] = .string(draft)
                }
            case .number:
                let draft = (ui.textDrafts[field.key] ?? "")
                    .trimmingCharacters(in: .whitespaces)
                if draft.isEmpty {
                    values[field.key] = .some(nil) } else if let v = Double(draft) {
                    values[field.key] = .number(v) } else {
                    ui.notice = Lang.t("bridge.plugin_config_invalid")
                    ui.noticeOk = false
                    return
                }
            case .boolean:
                values[field.key] = .boolean(ui.boolDrafts[field.key] ?? false)
            }
        }
        switch BridgePluginConfigStore.save(manifest, values: values) {
        case .success:
            ui.notice = Lang.t("bridge.plugin_config_saved")
            ui.noticeOk = true
            reload()
        case .failure:
            ui.notice = Lang.t("bridge.plugin_config_invalid")
            ui.noticeOk = false
        }
    }
}

// ── 三期声明契约（命令位/触发/AI，宿主 API
// 三期契约段，规格真源 bridge/contract/PHASE3.md）：manifest contributes.commands
// /triggers / ai 的解析校验与规范形/哈希单点。宿主渲染、调度与 moment.ai 注入未落地；本
// 段只声明、签名绑定（p3 段，见 MomentBridgePlugin.swift 文件头）与索引对账，
// capabilities features.commands/triggers/ai 不翻 true，存量包零行为变更。

/// 命令位声明一项：宿主渲染（斜杠/工具栏/笔记菜单/首页），禁插件自绘 HTML。
struct BridgePluginCommand: Identifiable {
    let id: String
    let title: String
    let placements: [String]
    let icon: String
    let keywords: [String]
}

/// 触发声明一项：定时/事件/快捷指令，宿主调度；confirmPolicy 三选（skip/defer/preauthorized），
/// 预授权只许非破坏动作类（运行时门见 PHASE3.md，本段只声明）。
struct BridgePluginTrigger: Identifiable {
    let id: String
    let kind: String
    let commandId: String
    let confirmPolicy: String
    let everyMinutes: Int
    let dailyAt: String
    let topic: String
}

/// AI 声明：端侧优先、用户自带密钥 OpenAI-compatible、外部 MCP 三档；byok 凭据槽指向
/// config secret 字段、域名在 network 声明内（双绑定）。
struct BridgePluginAI {
    let modes: [String]
    let credentialSlot: String
    let host: String
    let model: String
}

/// 三期声明规范化真值（manifest 与索引条目共用；规范形相等即对账通过，声明序与集合序差
/// 异不误报）。
struct BridgePluginPhase3 {
    let commands: [BridgePluginCommand]
    let triggers: [BridgePluginTrigger]
    let ai: BridgePluginAI?

    var isEmpty: Bool {
        commands.isEmpty && triggers.isEmpty && ai == nil
    }

    /// 规范形（跨端契约单点，与 Web/作者工具同式）：cmd/trg/ai 行，字段 | 分隔、集合
    /// \u{1f} 连接、缺省 -，命令/触发按 id 排序，行 \n 连接。
    var canonicalForm: String {
        var rows: [String] = []
        for c in commands.sorted(by: { $0.id < $1.id }) {
            rows.append(["cmd", c.id, c.title, c.placements.joined(separator: "\u{1f}"),
                c.icon.isEmpty ? "-" : c.icon, c.keywords.isEmpty ? "-"
                    : c.keywords.joined(separator: "\u{1f}"),].joined(separator: "|"))
        }
        for t in triggers.sorted(by: { $0.id < $1.id }) {
            rows.append(["trg", t.id, t.kind, t.commandId.isEmpty ? "-" : t.commandId,
                t.confirmPolicy, t.everyMinutes > 0 ? String(t.everyMinutes) : "-",
                t.dailyAt.isEmpty ? "-" : t.dailyAt, t.topic.isEmpty ? "-" : t.topic,
            ].joined(separator: "|"))
        }
        if let ai {
            rows.append(["ai", ai.modes.joined(separator: "\u{1f}"),
                ai.credentialSlot.isEmpty ? "-" : ai.credentialSlot,
                ai.host.isEmpty ? "-" : ai.host, ai.model.isEmpty ? "-" : ai.model,
            ].joined(separator: "|"))
        }
        return rows.joined(separator: "\n")
    }

    /// 规范形哈希：sha256(规范形 UTF-8) 小写 hex，进签名载荷 p3 段。
    var schemaHash: String {
        BridgeHash.sha256Hex(Data(canonicalForm.utf8))
    }
}

enum BridgePluginPhase3Schema {
    static let placements: Set<String> = ["slash", "toolbar", "noteMenu", "home"]
    static let triggerKinds: Set<String> = ["schedule", "event", "shortcut"]
    static let confirmPolicies: Set<String> = ["skip", "defer", "preauthorized"]
    static let aiModes: Set<String> = ["on-device", "byok", "mcp"]

    /// 三期声明解析校验单点（与 Web/作者工具同口径）：全缺省回空声明，任一不合规回 nil
    /// 整包拒（invalid_params，消息"plugin phase3 declaration invalid"）。indexEntry 时
    /// 条目不承载 config，只查凭据槽名形态，槽指向 secret 字段由 manifest 侧全核。
    static func parse(contributes: Any?, triggers: Any?, ai: Any?, network: [String],
        config: [BridgePluginConfigField], indexEntry: Bool = false
    ) -> BridgePluginPhase3? {
        // JSON null 与缺省同义（规范化回填后再校验幂等，与 Web != null 同口径）。
        let contributes = contributes is NSNull ? nil : contributes
        let triggers = triggers is NSNull ? nil : triggers
        let ai = ai is NSNull ? nil : ai
        // 命令位：contributes 只许 commands 一键，≤16 件，id 唯一。
        var commands: [BridgePluginCommand] = []
        if let contributes {
            guard let obj = contributes
                    as? [String: Any], Set(obj.keys).isSubset(of: ["commands"]),
                  let items = obj["commands"]
                    as? [Any], items.count <= 16 else { return nil }
            var seen: Set<String> = []
            for item in items {
                guard let o = item as? [String: Any], Set(o.keys).isSubset(of: [
                        "id", "title", "placements", "icon", "keywords"]),
                      let id = o["id"] as? String, isPhase3Id(id),
                      seen.insert(id).inserted, let title = o["title"] as? String,
                      isPhase3Text(title, max: 60), let places = stringSet(
                        o["placements"], allowed: placements, max: 4)
                else { return nil }
                var icon = ""
                if let rawIcon = o["icon"] {
                    guard let value = rawIcon
                            as? String, isIconSymbol(value) else { return nil }
                    icon = value
                }
                var keywords: [String] = []
                if let rawKeywords = o["keywords"] {
                    guard let list = rawKeywords
                            as? [Any], list.count <= 8 else { return nil }
                    for raw in list {
                        guard let value = raw
                                as? String, isPhase3Text(value, max: 30),
                              !keywords.contains(value) else { return nil }
                        keywords.append(value)
                    }
                    keywords.sort()
                }
                commands.append(BridgePluginCommand(id: id, title: title,
                    placements: places, icon: icon, keywords: keywords))
            }
        }
        // 触发：≤8 件，id 唯一；commandId 在位须指向已声明命令；schedule 恰一时形态，
        // event 只认 notes.changed，shortcut 为用户手势不带确认策略。
        var triggerList: [BridgePluginTrigger] = []
        if let triggers {
            guard let items = triggers as? [Any], items.count <= 8 else { return nil }
            let commandIds = Set(commands.map { $0.id })
            var seen: Set<String> = []
            for item in items {
                guard let o = item as? [String: Any], Set(o.keys).isSubset(of: [
                        "id", "kind", "commandId", "confirmPolicy",
                        "everyMinutes", "dailyAt", "topic"]),
                      let id = o["id"] as? String, isPhase3Id(id),
                      seen.insert(id).inserted, let kind = o["kind"] as? String,
                      triggerKinds.contains(kind) else { return nil }
                var commandId = ""
                if let raw = o["commandId"] {
                    guard let value = raw as? String, commandIds.contains(value)
                    else { return nil }
                    commandId = value
                }
                var policy = "defer"
                if let raw = o["confirmPolicy"] {
                    guard let value = raw as? String, confirmPolicies.contains(value)
                    else { return nil }
                    policy = value
                }
                var every = 0
                var dailyAt = ""
                var topic = ""
                switch kind {
                case "schedule":
                    guard o["topic"] == nil, (o["everyMinutes"] == nil)
                            != (o["dailyAt"] == nil) else { return nil }
                    if let raw = o["everyMinutes"] {
                        guard let value = jsonInt(raw), (15...10080).contains(value)
                        else { return nil }
                        every = value } else if let raw = o["dailyAt"] {
                        guard let value = raw
                                as? String, isDailyAt(value) else { return nil }
                        dailyAt = value
                    }
                case "event":
                    guard (o["topic"] as? String) == "notes.changed",
                          o["everyMinutes"] == nil, o["dailyAt"] == nil
                    else { return nil }
                    topic = "notes.changed"
                default:
                    guard o["topic"] == nil, o["everyMinutes"] == nil,
                          o["dailyAt"] == nil, o["confirmPolicy"] == nil
                    else { return nil }
                }
                triggerList.append(BridgePluginTrigger(id: id, kind: kind,
                        commandId: commandId, confirmPolicy: policy,
                        everyMinutes: every, dailyAt: dailyAt, topic: topic))
            }
        }
        // AI：modes 非空子集；byok 必带凭据槽与精确域名（槽指向 config secret、域名在
        // network 内）；无 byok 禁带槽/域名，model 只许 byok/mcp。
        var aiDecl: BridgePluginAI?
        if let ai {
            guard let o = ai as? [String: Any], Set(o.keys).isSubset(of: [
                    "modes", "credentialSlot", "host", "model"]), let modes = stringSet(
                    o["modes"], allowed: aiModes, max: 3) else { return nil }
            let byok = modes.contains("byok")
            var slot = ""
            var host = ""
            if byok {
                guard let slotValue = o["credentialSlot"] as? String,
                      isConfigKeyShape(slotValue), indexEntry || config.contains(
                        where: {
                            $0.key == slotValue && $0.type == .secret
                        }), let hostValue = o["host"] as? String,
                      network.contains(hostValue) else { return nil }
                slot = slotValue
                host = hostValue } else {
                guard o["credentialSlot"] == nil, o["host"] == nil else { return nil }
            }
            var model = ""
            if let raw = o["model"] {
                guard let value = raw as? String, isPhase3Text(value, max: 64),
                      byok || modes.contains("mcp") else { return nil }
                model = value
            }
            aiDecl = BridgePluginAI(modes: modes, credentialSlot: slot,
                host: host, model: model)
        }
        return BridgePluginPhase3(commands: commands, triggers: triggerList, ai: aiDecl)
    }

    private static func stringSet(_ raw: Any?, allowed: Set<String>, max: Int
    ) -> [String]? {
        guard let items = raw as? [Any], (1...max).contains(items.count)
        else { return nil }
        var out: [String] = []
        for item in items {
            guard let value = item as? String, allowed.contains(value),
                  !out.contains(value) else { return nil }
            out.append(value)
        }
        return out.sorted()
    }

    private static func isPhase3Id(_ value: String) -> Bool {
        let scalars = Array(value.unicodeScalars)
        guard (1...64).contains(scalars.count), (0x61...0x7a).contains(scalars[0].value)
        else { return false }
        return scalars.dropFirst().allSatisfy {
            (0x61...0x7a).contains($0.value) || (0x30...0x39).contains($0.value)
                || $0.value == 0x5f || $0.value == 0x2d
        }
    }

    private static func isConfigKeyShape(_ value: String) -> Bool {
        let scalars = Array(value.unicodeScalars)
        guard (1...64).contains(scalars.count), (0x61...0x7a).contains(scalars[0].value)
        else { return false }
        return scalars.dropFirst().allSatisfy {
            (0x61...0x7a).contains($0.value) || (0x30...0x39).contains($0.value)
                || $0.value == 0x5f
        }
    }

    /// 文本值域：非空、码点计数（与 Web[...s].length 同口径）、禁竖线 0x7c 与控制字符（规
    /// 范形分隔符防撞形）。
    private static func isPhase3Text(_ value: String, max: Int) -> Bool {
        !value.isEmpty && value.unicodeScalars.count <= max
            && value.unicodeScalars.allSatisfy {
                $0.value >= 0x20 && $0.value != 0x7f && $0.value != 0x7c
            }
    }

    private static func isIconSymbol(_ value: String) -> Bool {
        let scalars = Array(value.unicodeScalars)
        return (1...64).contains(scalars.count) && scalars.allSatisfy {
                (0x61...0x7a).contains($0.value) || (0x30...0x39).contains($0.value)
                    || $0.value == 0x2e
            }
    }

    private static func isDailyAt(_ value: String) -> Bool {
        let chars = Array(value)
        guard chars.count == 5, chars[2] == ":", let hour = Int(String(chars[0...1])),
              let minute = Int(String(chars[3...4])),
              chars[0].isNumber, chars[1].isNumber, chars[3].isNumber, chars[4].isNumber
        else { return false }
        return (0...23).contains(hour) && (0...59).contains(minute)
    }

    /// JSON 整数判别：布尔认 objCType "c" 排除，非整数数值（如 15.5）拒。
    private static func jsonInt(_ value: Any) -> Int? {
        guard let number = value as? NSNumber, String(cString: number.objCType) != "c",
              number.doubleValue == number.doubleValue.rounded(),
              abs(number.doubleValue) < 1e15 else { return nil }
        return number.intValue
    }
}

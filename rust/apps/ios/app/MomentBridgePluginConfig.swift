// ── 插件配置与密钥（宿主 API 二期配置与 密钥，docs/HOST-API-UPGRADE.md §4.1）：
// manifest config 声明解析校验、schema 规范形/哈希（cfg 段签名绑定，见
// MomentBridgePlugin.swift 文件头）、宿主 原生渲染表单与值存储。非密值按插件 id
// 隔离存本机 UserDefaults；secret 存 Keychain（ThisDeviceOnly、不同步），
// 永不同步、不进备份/导出/诊断日志， Diag 只记 key 名与结果不记值与长度。
// 脚本面只读非密值（secret 恒 null）， secret 明文只经宿主内部 resolveSecret/
// resolveCredential 供 net 凭据槽与 ai 注入消费。Web 同式 plugin-host/config.js
// （WebCrypto AES-GCM + IDB 密钥），契约 真源 bridge/contract/WEB-HOST.md 二期
// 配置节，capabilities features.config 渲染/存储/脚本面齐备翻 true。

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

/// 配置声明一项（manifest config 数组元素
/// 的结构化真值，非裸字典）：key 全表唯一
/// 且 ^[a-z][a-z0-9_]{0,63}$，label 非空
/// ≤80 字符、禁竖线与控制字符，options 仅
/// select 带（2..32 唯一项），其余值域见
/// BridgePluginConfigSchema.parse。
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
    /// config 声明解析校验单点（与 Web/契约
    /// 同口径）：缺省回 []，任一不合规回 nil
    /// 整包拒（invalid_params，消息
    /// "plugin config declaration invalid"，
    /// 与 network/icon 同式）。数组 ≤32 项；
    /// 每项只许 key/type/label/required/
    /// options/default 六键，未知键拒；key
    /// ^[a-z][a-z0-9_]{0,63}$ 全表唯一；
    /// label 非空 ≤80、禁竖线与控制字符；
    /// required 可选布尔默认 false；options
    /// 仅 select 必填 2..32 唯一非空 ≤80、
    /// 禁竖线与控制字符项、非 select 禁带；
    /// default secret 禁带、其余与 type 同型
    /// （select 须在 options 内、number 有限
    /// 数；text/select 字符串值同禁竖线与
    /// 控制字符——规范形以 |、\u{1f}、\n
    /// 分隔，禁入分隔符防不同 schema 撞
    /// 同一规范形，三端同式同回码）。
    static func parse(
        _ raw: Any?
    ) -> [BridgePluginConfigField]? {
        guard let raw else { return [] }
        guard let items = raw as? [Any],
              items.count <= 32 else { return nil }
        let allowed: Set<String> = [
            "key", "type", "label",
            "required", "options", "default"]
        var seen: Set<String> = []
        var out: [BridgePluginConfigField] = []
        for item in items {
            guard let obj = item as? [String: Any],
                  Set(obj.keys).isSubset(of: allowed),
                  let key = obj["key"] as? String,
                  isConfigKey(key),
                  seen.insert(key).inserted,
                  let typeRaw = obj["type"] as? String,
                  let type = BridgePluginConfigType(
                      rawValue: typeRaw),
                  let label = obj["label"] as? String,
                  isConfigText(label)
            else { return nil }
            var required = false
            if let rawRequired = obj["required"] {
                guard let value = jsonBool(rawRequired)
                else { return nil }
                required = value
            }
            var options: [String] = []
            if type == .select {
                guard let rawOptions =
                        obj["options"] as? [Any],
                      (2...32).contains(rawOptions.count)
                else { return nil }
                for rawOption in rawOptions {
                    guard let option =
                            rawOption as? String,
                          isConfigText(option),
                          !options.contains(option)
                    else { return nil }
                    options.append(option)
                }
            } else if obj["options"] != nil {
                return nil
            }
            var defaultValue: BridgePluginConfigDefault?
            if let rawDefault = obj["default"] {
                switch type {
                case .secret:
                    return nil
                case .text:
                    guard let value =
                            rawDefault as? String,
                          isConfigStringValue(value)
                    else { return nil }
                    defaultValue = .string(value)
                case .select:
                    guard let value =
                            rawDefault as? String,
                          isConfigStringValue(value),
                          options.contains(value)
                    else { return nil }
                    defaultValue = .string(value)
                case .number:
                    guard let value =
                            jsonNumber(rawDefault)
                    else { return nil }
                    defaultValue = .number(value)
                case .boolean:
                    guard let value =
                            jsonBool(rawDefault)
                    else { return nil }
                    defaultValue = .boolean(value)
                }
            }
            out.append(BridgePluginConfigField(
                key: key, type: type, label: label,
                required: required, options: options,
                defaultValue: defaultValue))
        }
        return out
    }

    private static func isConfigKey(
        _ key: String
    ) -> Bool {
        let scalars = Array(key.unicodeScalars)
        guard (1...64).contains(scalars.count),
              (0x61...0x7a).contains(scalars[0].value)
        else { return false }
        return scalars.dropFirst().allSatisfy {
            (0x61...0x7a).contains($0.value)
                || (0x30...0x39).contains($0.value)
                || $0.value == 0x5f
        }
    }

    /// label/option 文本值域：非空 ≤80 码点
    /// （unicodeScalars 计数，与 Web
    /// [...s].length 同口径；Swift Character
    /// 字素计数会放行组合字符超限标签）、
    /// 禁竖线（0x7c）与控制字符（<0x20、
    /// 0x7f，含规范形分隔符 \u{1f} 与 \n）。
    private static func isConfigText(
        _ text: String
    ) -> Bool {
        !text.isEmpty
            && text.unicodeScalars.count <= 80
            && isConfigStringValue(text)
    }

    /// default 字符串值域（text/select）：
    /// 同禁竖线与控制字符，防规范形歧义；
    /// 长度不另限（与 Web/作者工具同式）。
    private static func isConfigStringValue(
        _ text: String
    ) -> Bool {
        text.unicodeScalars.allSatisfy {
            $0.value >= 0x20 && $0.value != 0x7f
                && $0.value != 0x7c
        }
    }

    /// JSON 布尔判别：NSNumber 桥接会把数字
    /// 1 也读成 Bool，认 objCType "c"（JSON
    /// 布尔的 CFBoolean 编码，数字恒 q/d）
    /// 才算布尔（同型校验单点）。
    private static func jsonBool(
        _ value: Any
    ) -> Bool? {
        guard let number = value as? NSNumber,
              String(cString: number.objCType) == "c"
        else { return nil }
        return number.boolValue
    }

    private static func jsonNumber(
        _ value: Any
    ) -> Double? {
        guard let number = value as? NSNumber,
              String(cString: number.objCType) != "c",
              number.doubleValue.isFinite
        else { return nil }
        return number.doubleValue
    }

    /// config schema 规范形（跨端契约单点）：
    /// 字段按 key 排序，每行 key|type|label|
    /// required(1/0)|options 以 \u{1f} 连接
    /// 或 -|default 在位回 =规范值、缺省回 -，
    /// 行以 \n 连接。
    static func canonicalForm(
        _ config: [BridgePluginConfigField]
    ) -> String {
        config.sorted { $0.key < $1.key }
            .map { field in
                let options = field.options.isEmpty
                    ? "-"
                    : field.options.joined(
                        separator: "\u{1f}")
                // default 在位回 "=" + 规范值、
                // 缺省回 "-"：text default 恰为
                // "-" 时不与缺省撞同一规范形。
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
                return [field.key, field.type.rawValue,
                        field.label,
                        field.required ? "1" : "0",
                        options, fallback]
                    .joined(separator: "|")
            }.joined(separator: "\n")
    }

    /// config schema 哈希：sha256(规范形
    /// UTF-8) 小写 hex，进签名载荷 cfg 段。
    static func schemaHash(
        _ config: [BridgePluginConfigField]
    ) -> String {
        BridgeHash.sha256Hex(
            Data(canonicalForm(config).utf8))
    }

    /// number default 规范值：最短十进制、
    /// 整数无小数点，与 JS Number::toString
    /// 同式（跨端规范形逐字节一致单点）。
    /// 数字串取与 JS 相同的最近往返选择：
    /// 精度 1..17 逐档 %.e 正确舍入（最近、
    /// 平局取偶），首个解析回原值的档即最
    /// 短档——Swift Double 描述的最短串偶
    /// 非最近值（如 123456789012345680000
    /// 给 …567 而 JS 给 …568），不可直用。
    /// 再按 ECMAScript 位值规则重排（定点
    /// 区 [1e-6, 1e21)，外走指数形）。
    private static func canonicalNumber(
        _ value: Double
    ) -> String {
        if value == 0 { return "0" }
        let sign = value < 0 ? "-" : ""
        let magnitude = abs(value)
        var digits = ""
        var point = 0
        for precision in 1...17 {
            let text = String(
                format: "%.*e",
                locale: Locale(
                    identifier: "en_US_POSIX"),
                precision - 1, magnitude)
            guard Double(text) == magnitude,
                  let e = text.firstIndex(
                      where: { $0 == "e" || $0 == "E" })
            else { continue }
            let mantissa = text[..<e]
            digits = mantissa.filter { $0 != "." }
            point = (Int(text[
                text.index(after: e)...]) ?? 0) + 1
            break
        }
        while digits.hasSuffix("0") {
            digits.removeLast()
        }
        let k = digits.count
        let n = point
        if k <= n && n <= 21 {
            return sign + digits
                + String(repeating: "0", count: n - k)
        }
        if 0 < n && n <= 21 {
            let cut = digits.index(
                digits.startIndex, offsetBy: n)
            return sign + digits[..<cut] + "."
                + digits[cut...]
        }
        if -6 < n && n <= 0 {
            return sign + "0."
                + String(repeating: "0", count: -n)
                + digits
        }
        let exp = n - 1
        let expText = "e" + (exp >= 0 ? "+" : "-")
            + String(abs(exp))
        if k == 1 { return sign + digits + expText }
        let cut = digits.index(after: digits.startIndex)
        return sign + digits[..<cut] + "."
            + digits[cut...] + expText
    }
}

// ── 配置值存储（实现段）──
// 值形态复用 BridgePluginConfigDefault
// 三型（string/number/boolean），secret
// 值同走 .string 但只进 Keychain。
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
    private static let keychainService =
        "app.moment.plugin-config"

    private static func plainKey(
        _ pluginId: String) -> String {
        "bridgePluginConfig." + pluginId
    }
    private static func account(
        _ pluginId: String, _ key: String)
        -> String {
        pluginId + "/" + key
    }
    /// 非密存值表：key → {type, value}，
    /// type 标签消 NSNumber 布尔/数字歧义，
    /// 与声明 type 不符视为无存值（更新
    /// 对账另行清理）。
    private static func loadPlain(
        _ pluginId: String)
        -> [String: [String: Any]] {
        UserDefaults.standard.dictionary(
            forKey: plainKey(pluginId))
            as? [String: [String: Any]] ?? [:]
    }
    private static func savePlain(
        _ pluginId: String,
        _ table: [String: [String: Any]]) {
        if table.isEmpty {
            UserDefaults.standard.removeObject(
                forKey: plainKey(pluginId))
        } else {
            UserDefaults.standard.set(
                table, forKey: plainKey(pluginId))
        }
    }
    private static func storedPlain(
        _ manifest: BridgePluginManifest,
        _ field: BridgePluginConfigField)
        -> BridgePluginConfigDefault? {
        guard let entry = loadPlain(manifest.id)[
                field.key],
              entry["type"] as? String
                == field.type.rawValue,
              let raw = entry["value"]
        else { return nil }
        switch field.type {
        case .text, .select:
            return (raw as? String).map {
                .string($0) }
        case .number:
            guard let n = raw as? NSNumber,
                  String(cString: n.objCType)
                    != "c"
            else { return nil }
            return .number(n.doubleValue)
        case .boolean:
            guard let n = raw as? NSNumber,
                  String(cString: n.objCType)
                    == "c"
            else { return nil }
            return .boolean(n.boolValue)
        case .secret:
            return nil
        }
    }
    // Keychain 泛型密码项：ThisDeviceOnly
    // + synchronizable 显式关，永不同步、
    // 不进 iCloud 与备份导出。
    private static func secretSet(
        _ pluginId: String, _ key: String,
        _ value: String) -> Bool {
        let base: [String: Any] = [
            kSecClass as String:
                kSecClassGenericPassword,
            kSecAttrService as String:
                keychainService,
            kSecAttrAccount as String:
                account(pluginId, key),
        ]
        SecItemDelete(base as CFDictionary)
        var add = base
        add[kSecValueData as String] =
            Data(value.utf8)
        add[kSecAttrAccessible as String] =
            kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        add[kSecAttrSynchronizable as String] =
            false
        return SecItemAdd(
            add as CFDictionary, nil)
            == errSecSuccess
    }
    private static func secretGet(
        _ pluginId: String, _ key: String)
        -> String? {
        let query: [String: Any] = [
            kSecClass as String:
                kSecClassGenericPassword,
            kSecAttrService as String:
                keychainService,
            kSecAttrAccount as String:
                account(pluginId, key),
            kSecReturnData as String: true,
            kSecMatchLimit as String:
                kSecMatchLimitOne,
        ]
        var item: CFTypeRef?
        guard SecItemCopyMatching(
                query as CFDictionary, &item)
                == errSecSuccess,
              let data = item as? Data
        else { return nil }
        return String(data: data, encoding: .utf8)
    }
    private static func secretDelete(
        _ pluginId: String, _ key: String) {
        let query: [String: Any] = [
            kSecClass as String:
                kSecClassGenericPassword,
            kSecAttrService as String:
                keychainService,
            kSecAttrAccount as String:
                account(pluginId, key),
        ]
        SecItemDelete(query as CFDictionary)
    }
    /// 该插件全部 secret 的 key 名（卸载/
    /// 换钥清理认此，不依赖现行 manifest
    /// 声明集，防声明已删的残留）。
    private static func secretKeys(
        _ pluginId: String) -> [String] {
        let query: [String: Any] = [
            kSecClass as String:
                kSecClassGenericPassword,
            kSecAttrService as String:
                keychainService,
            kSecReturnAttributes as String: true,
            kSecMatchLimit as String:
                kSecMatchLimitAll,
        ]
        var items: CFTypeRef?
        guard SecItemCopyMatching(
                query as CFDictionary, &items)
                == errSecSuccess,
              let rows = items
                as? [[String: Any]]
        else { return [] }
        let prefix = pluginId + "/"
        return rows.compactMap {
            $0[kSecAttrAccount as String]
                as? String
        }.filter { $0.hasPrefix(prefix) }
            .map { String($0.dropFirst(
                prefix.count)) }
    }

    struct FieldState: Identifiable {
        let field: BridgePluginConfigField
        let hasValue: Bool
        /// 非密有效值（存值 ?? default）；
        /// secret 恒 nil，永不回显明文。
        let value: BridgePluginConfigDefault?
        var id: String { field.key }
    }
    /// 字段呈现态（渲染单源）：声明序，
    /// secret 只回 hasValue。
    static func fieldStates(
        _ manifest: BridgePluginManifest)
        -> [FieldState] {
        manifest.config.map { field in
            if field.type == .secret {
                return FieldState(
                    field: field,
                    hasValue: secretGet(
                        manifest.id, field.key)
                        != nil,
                    value: nil)
            }
            let stored = storedPlain(
                manifest, field)
            return FieldState(
                field: field,
                hasValue: stored != nil
                    || field.defaultValue != nil,
                value: stored
                    ?? field.defaultValue)
        }
    }
    /// required 未填清单（无存值且无
    /// default）：运行/外发前宿主认此拒
    /// plugin_config_missing。
    static func missingRequired(
        _ manifest: BridgePluginManifest)
        -> [String] {
        fieldStates(manifest)
            .filter { $0.field.required
                && !$0.hasValue }
            .map { $0.field.key }
    }
    /// 脚本面读：非密回有效值，未声明/未填
    /// 回 nil（宿主面转 undefined），secret
    /// 回 NSNull（明文永不进脚本）。
    static func scriptValue(
        _ manifest: BridgePluginManifest,
        key: String) -> Any? {
        guard let field = manifest.config
            .first(where: { $0.key == key })
        else { return nil }
        if field.type == .secret {
            return NSNull()
        }
        return (storedPlain(manifest, field)
            ?? field.defaultValue)?.jsonValue
    }
    static func scriptHas(
        _ manifest: BridgePluginManifest,
        key: String) -> Bool {
        fieldStates(manifest).first(
            where: { $0.field.key == key })?
            .hasValue ?? false
    }
    /// 值校验单点（与声明同型）：select 在
    /// options 内、number 有限、text/secret
    /// UTF-8 ≤8192 字节。
    static func validate(
        _ field: BridgePluginConfigField,
        _ value: BridgePluginConfigDefault)
        -> Bool {
        switch (field.type, value) {
        case (.text, .string(let v)),
             (.secret, .string(let v)):
            return v.utf8.count
                <= maxValueBytes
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
    /// 保存单点：values 认 key → 值，
    /// .some(nil) 清除、缺键保持现值。
    /// 未声明 key 或值不合规整批拒零写入。
    /// Diag 只记 key 名与结果。
    static func save(
        _ manifest: BridgePluginManifest,
        values: [String:
            BridgePluginConfigDefault?]
    ) -> Result<(saved: [String],
                 cleared: [String]),
                BridgeToolError> {
        for (key, value) in values {
            guard let field = manifest.config
                .first(where: { $0.key == key })
            else {
                return .failure(.invalidParams(
                    "plugin config key "
                    + "undeclared: " + key))
            }
            if let value, !validate(field, value) {
                return .failure(.invalidParams(
                    "plugin config value "
                    + "invalid: " + key))
            }
        }
        var plain = loadPlain(manifest.id)
        var saved: [String] = []
        var cleared: [String] = []
        for field in manifest.config {
            guard let entry = values[field.key]
            else { continue }
            guard let value = entry else {
                if field.type == .secret {
                    secretDelete(
                        manifest.id, field.key)
                } else {
                    plain.removeValue(
                        forKey: field.key)
                }
                cleared.append(field.key)
                continue
            }
            if field.type == .secret {
                guard case .string(let v) = value,
                      secretSet(manifest.id,
                                field.key, v)
                else {
                    return .failure(
                        BridgeToolError(
                            code:
                                "plugin_config_"
                                + "store_failed",
                            message: "keychain "
                                + "write failed: "
                                + field.key))
                }
            } else {
                plain[field.key] = [
                    "type": field.type.rawValue,
                    "value": value.jsonValue,
                ]
            }
            saved.append(field.key)
        }
        savePlain(manifest.id, plain)
        DiagLog.shared.log(.info,
            "PLUGIN config_save id=\(manifest.id) "
            + "saved=\(saved.joined(separator: ",")) "
            + "cleared=\(cleared.joined(separator: ",")) "
            + "src=plugin:\(manifest.id)")
        return .success((saved, cleared))
    }
    /// 宿主内部密钥解析（句柄注入点）：
    /// 只认本插件已声明 secret，未填回
    /// plugin_config_missing。返回值只供
    /// 宿主外发拼装，不得回脚本/记日志。
    static func resolveSecret(
        _ manifest: BridgePluginManifest,
        key: String)
        -> Result<String, BridgeToolError> {
        guard let field = manifest.config
            .first(where: { $0.key == key }),
              field.type == .secret
        else {
            return .failure(.invalidParams(
                "plugin config secret "
                + "undeclared: " + key))
        }
        guard let value = secretGet(
            manifest.id, key)
        else {
            return .failure(BridgeToolError(
                code: "plugin_config_missing",
                message: "plugin config "
                    + "missing: " + key))
        }
        return .success(value)
    }
    /// 凭据槽绑定解析（net credentialSlot
    /// / weather provider 接口预留）：槽名
    /// 与字段 key 两命名空间，bindings 认
    /// 槽名 → secret 字段 key；单 secret
    /// 字段默认绑定全部槽，多字段无绑定
    /// 回 net_credential_missing 不猜。
    static func resolveCredential(
        _ manifest: BridgePluginManifest,
        slot: String,
        bindings: [String: String] = [:])
        -> Result<String, BridgeToolError> {
        let secrets = manifest.config.filter {
            $0.type == .secret }
        let key = bindings[slot]
            ?? (secrets.count == 1
                ? secrets[0].key : nil)
        guard let key,
              let field = manifest.config
                .first(where: { $0.key == key }),
              field.type == .secret
        else {
            return .failure(BridgeToolError(
                code: "net_credential_missing",
                message: "credential slot "
                    + "unbound: " + slot))
        }
        switch resolveSecret(manifest, key: key) {
        case .success(let v):
            return .success(v)
        case .failure(let e)
            where e.code
                == "plugin_config_missing":
            return .failure(BridgeToolError(
                code: "net_credential_missing",
                message: "credential slot "
                    + "unfilled: " + slot))
        case .failure(let e):
            return .failure(e)
        }
    }
    /// 更新对账：同 key 同 type 保留值，
    /// type 变更或 key 消失删该项；同 id
    /// 换签名钥清全部 secret（防冒名继承
    /// 凭据），非密按新 schema 保留。
    static func reconcile(
        old: BridgePluginManifest?,
        new: BridgePluginManifest,
        keyChanged: Bool) {
        var plain = loadPlain(new.id)
        let keepPlain = Set(new.config.filter {
            field in
            field.type != .secret
                && old?.config.first(
                    where: { $0.key == field.key })?
                    .type == field.type
        }.map { $0.key })
        plain = plain.filter {
            keepPlain.contains($0.key) }
        savePlain(new.id, plain)
        let keepSecrets = keyChanged
            ? Set<String>()
            : Set(new.config.filter { field in
                field.type == .secret
                    && old?.config.first(
                        where: {
                            $0.key == field.key })?
                        .type == .secret
              }.map { $0.key })
        for key in secretKeys(new.id)
        where !keepSecrets.contains(key) {
            secretDelete(new.id, key)
        }
        DiagLog.shared.log(.info,
            "PLUGIN config_reconcile "
            + "id=\(new.id) "
            + "keyChanged=\(keyChanged) "
            + "src=plugin:\(new.id)")
    }
    /// 卸载清理：删该插件全部配置与密钥
    /// （secret 认 Keychain 扫描，不依赖
    /// 现行声明集）。
    static func clear(pluginId: String) {
        savePlain(pluginId, [:])
        for key in secretKeys(pluginId) {
            secretDelete(pluginId, key)
        }
        DiagLog.shared.log(.info,
            "PLUGIN config_clear id=\(pluginId) "
            + "src=plugin:\(pluginId)")
    }
}

// ── 配置表单（宿主原生渲染）──
// 字段按声明序；表单挂安全标记
// moment.safety.config，界面操控不可驱动。
// secret 掩码输入，已存只显「已设置」与
// 清除入口，永不回显明文；非密 default
// 预填。保存认 BridgePluginConfigStore.save
// 单点，值校验失败明示不静默。
struct BridgePluginConfigForm: View {
    let manifest: BridgePluginManifest
    @State private var states:
        [BridgePluginConfigStore.FieldState] = []
    @State private var textDrafts: [String: String] = [:]
    @State private var secretDrafts: [String: String] = [:]
    @State private var secretClears: Set<String> = []
    @State private var boolDrafts: [String: Bool] = [:]
    @State private var notice: String?
    @State private var noticeOk = true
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
            Text(Lang.t("bridge.plugin_config"))
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
            ForEach(states) { fieldRow($0) }
            Text(Lang.t(
                "bridge.plugin_config_secret_note"))
                .font(FontFactory.font(
                    size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
            if let notice {
                Text(notice)
                    .font(FontFactory.font(
                        size: f13, weight: .regular))
                    .foregroundStyle(noticeOk
                        ? T.success : T.warning)
            }
            Button(Lang.t(
                "bridge.plugin_config_save")) { save() }
                .font(FontFactory.font(
                    size: f14, weight: .bold))
                .foregroundStyle(T.accent)
        }
        .padding(16)
        .glassCard(radius: Radius.panel)
        .accessibilityIdentifier("moment.safety.config")
        .onAppear { reload() }
    }
    private func reload() {
        states = BridgePluginConfigStore
            .fieldStates(manifest)
        textDrafts = [:]; secretDrafts = [:]
        secretClears = []; boolDrafts = [:]
        for state in states {
            switch state.field.type {
            case .text, .select:
                if case .string(let v)? = state.value {
                    textDrafts[state.field.key] = v
                }
            case .number:
                if case .number(let v)? = state.value {
                    textDrafts[state.field.key] =
                        v == v.rounded()
                        ? String(Int(v)) : String(v)
                }
            case .boolean:
                if case .boolean(let v)? = state.value {
                    boolDrafts[state.field.key] = v
                }
            case .secret:
                break
            }
        }
    }
    @ViewBuilder
    private func fieldRow(
        _ state: BridgePluginConfigStore.FieldState
    ) -> some View {
        let field = state.field
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Text(field.label)
                    .font(FontFactory.font(
                        size: f14, weight: .bold))
                    .foregroundStyle(T.textMain)
                if field.required {
                    Text(Lang.t(
                        "bridge.plugin_config_required"))
                        .font(FontFactory.font(
                            size: f12, weight: .regular))
                        .foregroundStyle(state.hasValue
                            ? T.textSecondary : T.warning)
                }
                Spacer()
                if field.type == .secret {
                    Text(Lang.t(state.hasValue
                        && !secretClears.contains(field.key)
                        ? "bridge.plugin_config_set"
                        : "bridge.plugin_config_unset"))
                        .font(FontFactory.font(
                            size: f12, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
            }
            switch field.type {
            case .text:
                TextField(field.label,
                    text: draftBinding(field.key))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            case .secret:
                HStack(spacing: 12) {
                    SecureField(field.label,
                        text: secretBinding(field.key))
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    if state.hasValue {
                        Button(Lang.t(
                            "bridge.plugin_config_clear")) {
                            secretClears.insert(field.key)
                            secretDrafts[field.key] = ""
                        }
                        .font(FontFactory.font(
                            size: f13, weight: .regular))
                        .foregroundStyle(T.danger)
                    }
                }
            case .number:
                TextField(field.label,
                    text: draftBinding(field.key))
                    .keyboardType(.decimalPad)
            case .boolean:
                Toggle(field.label,
                    isOn: boolBinding(field.key))
                    .labelsHidden()
                    .tint(T.accent)
                    .accessibilityLabel(field.label)
            case .select:
                Picker(field.label,
                    selection: draftBinding(field.key)) {
                    ForEach(field.options, id: \.self) {
                        Text($0).tag($0)
                    }
                }
                .pickerStyle(.menu)
                .labelsHidden()
                .accessibilityLabel(field.label)
            }
        }
    }

    private func draftBinding(
        _ key: String) -> Binding<String> {
        Binding(get: { textDrafts[key] ?? "" },
                set: { textDrafts[key] = $0 })
    }
    private func secretBinding(
        _ key: String) -> Binding<String> {
        Binding(get: { secretDrafts[key] ?? "" },
                set: {
                    secretDrafts[key] = $0
                    if !$0.isEmpty {
                        secretClears.remove(key)
                    }
                })
    }
    private func boolBinding(
        _ key: String) -> Binding<Bool> {
        Binding(get: { boolDrafts[key] ?? false },
                set: { boolDrafts[key] = $0 })
    }

    private func save() {
        var values: [String:
            BridgePluginConfigDefault?] = [:]
        for state in states {
            let field = state.field
            switch field.type {
            case .secret:
                if secretClears.contains(field.key) {
                    values[field.key] = .some(nil)
                } else if let draft =
                    secretDrafts[field.key],
                    !draft.isEmpty {
                    values[field.key] = .string(draft)
                }
            case .text:
                let draft = textDrafts[field.key] ?? ""
                values[field.key] = draft.isEmpty
                    ? .some(nil) : .string(draft)
            case .select:
                if let draft = textDrafts[field.key],
                   !draft.isEmpty {
                    values[field.key] = .string(draft)
                }
            case .number:
                let draft = (textDrafts[field.key] ?? "")
                    .trimmingCharacters(in: .whitespaces)
                if draft.isEmpty {
                    values[field.key] = .some(nil)
                } else if let v = Double(draft) {
                    values[field.key] = .number(v)
                } else {
                    notice = Lang.t(
                        "bridge.plugin_config_invalid")
                    noticeOk = false
                    return
                }
            case .boolean:
                values[field.key] = .boolean(
                    boolDrafts[field.key] ?? false)
            }
        }
        switch BridgePluginConfigStore.save(
            manifest, values: values) {
        case .success:
            notice = Lang.t(
                "bridge.plugin_config_saved")
            noticeOk = true
            reload()
        case .failure:
            notice = Lang.t(
                "bridge.plugin_config_invalid")
            noticeOk = false
        }
    }
}

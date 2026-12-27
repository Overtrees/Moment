// ── 插件配置声明契约（宿主 API 二期配置与
// 密钥·契约段，docs/HOST-API-UPGRADE.md
// §4.1）：manifest config 声明的解析校验与
// schema 规范形/哈希单点。宿主原生渲染与
// Keychain 存储下一段落地；本段只声明与
// 签名绑定（cfg 段，见
// MomentBridgePlugin.swift 文件头），
// capabilities features.config 不翻 true。
// secret 只回句柄、永不同步（下一段口径）。

import Foundation

/// 配置字段类型（secret 禁带 default，
/// 解析单点校验）。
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

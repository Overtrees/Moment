// ── 插件数据隔离区（SZ216 自 MomentBridgePlugin 拆册）──
import Foundation

// ── 插件数据隔离区（moment.data，宿主 API
// 一期①）：与 Web host.js 同语义同配额——按 manifest.id 命名空间隔离、单
// 插件 256KiB/256 键、单值 64KiB、键长 1..128，get 缺键回 null、set 回
// {key,bytes,totalBytes}、delete 回 {key,deleted}、keys 排序回；超限回
// plugin_data_quota_exceeded 不静默截断。落盘 Application
// Support/MomentPlugins/data/<id>.json（规范 JSON 原子写），卸载随删（uninstall
// 单点调 clear）；升级同 id
// 保留。调用计入单次运行配额（宿主门）。──
enum BridgePluginDataStore {
    static let quotaBytes = 262144
    static let maxKeys = 256
    static let valueBytes = 65536
    static let maxKeyChars = 128
    private static let lock = NSLock()

    private static func fileURL(
        pluginId: String) -> URL? {
        // id 字符集已在 manifest 解析单点校验；此处再守一层防路径穿越（落
        // 盘面纵深）。
        guard !pluginId.isEmpty,
              pluginId.allSatisfy({
                  $0.isLetter || $0.isNumber
                      || $0 == "." || $0 == "-"
                      || $0 == "_"
              }),
              let base = FileManager.default.urls(
                for: .applicationSupportDirectory,
                in: .userDomainMask).first
        else { return nil }
        let dir = base
            .appendingPathComponent(
                "MomentPlugins", isDirectory: true)
            .appendingPathComponent(
                "data", isDirectory: true)
        try? FileManager.default.createDirectory(
            at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent(
            pluginId + ".json")
    }

    private static func load(
        pluginId: String) -> [String: Any] {
        guard let url = fileURL(pluginId: pluginId),
              let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization
                .jsonObject(with: data)
                as? [String: Any]
        else { return [:] }
        return obj
    }

    private static func save(
        pluginId: String,
        store: [String: Any]) -> Bool {
        guard let url = fileURL(pluginId: pluginId),
              let data = BridgeCanonical.data(store)
        else { return false }
        do {
            try data.write(to: url, options: .atomic)
            return true
        } catch { return false }
    }

    static func clear(pluginId: String) {
        lock.lock()
        defer { lock.unlock() }
        if let url = fileURL(pluginId: pluginId) {
            try? FileManager.default
                .removeItem(at: url)
        }
    }

    /// 单点执行（宿主注入面唯一入口）：op 为 get/set/delete/keys；set
    /// 的 valueJSON 为 JS JSON.stringify 原文（字节口径与 Web 一致），
    /// 解析失败回 invalid_params。
    static func perform(
        pluginId: String, op: String, key: String,
        valueJSON: String
    ) -> Result<Any, BridgeToolError> {
        lock.lock()
        defer { lock.unlock() }
        var store = load(pluginId: pluginId)
        if op == "keys" {
            return .success(store.keys.sorted())
        }
        guard !key.isEmpty,
              key.count <= maxKeyChars else {
            return .failure(.invalidParams(
                "key must be a string of "
                + "1...\(maxKeyChars) chars"))
        }
        switch op {
        case "get":
            return .success(store[key] ?? NSNull())
        case "delete":
            let existed = store[key] != nil
            store.removeValue(forKey: key)
            guard save(pluginId: pluginId,
                       store: store) else {
                return .failure(BridgeToolError(
                    code: "plugin_data_unavailable",
                    message: "plugin data "
                        + "write failed"))
            }
            return .success([
                "key": key, "deleted": existed,
            ] as [String: Any])
        case "set":
            let bytes = valueJSON.utf8.count
            guard bytes <= valueBytes else {
                return .failure(BridgeToolError(
                    code: "plugin_data_quota_exceeded",
                    message: "value exceeds "
                        + "\(valueBytes) bytes"))
            }
            guard let value = try? JSONSerialization
                    .jsonObject(
                        with: Data(valueJSON.utf8),
                        options: [.allowFragments])
            else {
                return .failure(.invalidParams(
                    "value must be "
                    + "JSON-serializable"))
            }
            if store[key] == nil,
               store.count >= maxKeys {
                return .failure(BridgeToolError(
                    code: "plugin_data_quota_exceeded",
                    message: "too many keys (max "
                        + "\(maxKeys))"))
            }
            store[key] = value
            let total = BridgeCanonical
                .data(store)?.count ?? Int.max
            guard total <= quotaBytes else {
                return .failure(BridgeToolError(
                    code: "plugin_data_quota_exceeded",
                    message: "plugin data quota "
                        + "exceeded (\(quotaBytes) "
                        + "bytes)"))
            }
            guard save(pluginId: pluginId,
                       store: store) else {
                return .failure(BridgeToolError(
                    code: "plugin_data_unavailable",
                    message: "plugin data "
                        + "write failed"))
            }
            return .success([
                "key": key, "bytes": bytes,
                "totalBytes": total,
            ] as [String: Any])
        default:
            return .failure(.invalidParams(
                "unknown data op: " + op))
        }
    }
}

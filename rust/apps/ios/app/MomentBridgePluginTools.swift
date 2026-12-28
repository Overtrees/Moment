// ── 桥只读工具 plugins_list /
// plugin_config_get（2026-12-28 补齐批）：
// AI 桥盘点面，read 层配对即授；宿主专属
// （BridgeToolDeclaration.hostOnlyTools，
// 插件不可声明，防插件枚举他插件配置）。
// 数据认 BridgePluginStore /
// BridgePluginConfigStore 单源，与扩展页
// 同源计数；secret 只回 hasValue 布尔，
// 明文无出口。索引认缓存+新鲜度字段，
// 首调触发后台拉取不假装已新。

import Foundation

enum BridgePluginTools {
    static func pluginsList() -> [String: Any] {
        let store = BridgePluginStore.shared
        store.reload()
        store.refreshIndex()
        let installed: [[String: Any]] =
            store.installed.map { item in
                let m = item.package.manifest
                let entry = store.indexEntries
                    .first(where: { $0.id == item.id })
                let update = entry.map {
                    BridgePluginIndex.compareVersion(
                        $0.version, m.version) > 0
                } ?? false
                var row: [String: Any] = [
                    "id": m.id, "name": m.name,
                    "version": m.version,
                    "author": m.author,
                    "apiVersion": m.apiVersion,
                    "enabled": item.enabled,
                    "unsigned": item.unsigned,
                    "signed": m.isSigned,
                    "tools": m.tools,
                    "hasConfig": !m.config.isEmpty,
                    "configFieldCount": m.config.count,
                    "updateAvailable": update,
                ]
                if update, let entry {
                    row["storeVersion"] = entry.version
                }
                return row
            }
        let storeRows: [[String: Any]] =
            store.indexEntries.map { entry in
                let item = store.installed
                    .first(where: { $0.id == entry.id })
                let update = item.map {
                    BridgePluginIndex.compareVersion(
                        entry.version,
                        $0.package.manifest.version) > 0
                } ?? false
                var row: [String: Any] = [
                    "id": entry.id,
                    "name": entry.displayName,
                    "version": entry.version,
                    "author": entry.author,
                    "description":
                        entry.displayDescription,
                    "apiVersion": entry.apiVersion,
                    "installed": item != nil,
                    "updateAvailable": update,
                ]
                if let item {
                    row["installedVersion"] =
                        item.package.manifest.version
                }
                return row
            }
        let state = store.indexLoading
            ? "loading"
            : store.indexFailed
                && store.indexEntries.isEmpty
                ? "failed"
                : store.indexUpdatedAt == nil
                    ? "not_loaded" : "loaded"
        var index: [String: Any] = [
            "state": state,
            "count": store.indexEntries.count,
        ]
        if let at = store.indexUpdatedAt {
            index["updatedAtMs"] = Int(
                at.timeIntervalSince1970 * 1000)
        }
        return [
            "installed": installed,
            "store": storeRows,
            "counts": [
                "installed": installed.count,
                "enabled": store.installed
                    .filter(\.enabled).count,
                "store": storeRows.count,
                "updates": store.updateCount,
            ],
            "updateCount": store.updateCount,
            "index": index,
        ]
    }

    static func pluginConfigGet(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let pluginId = args["pluginId"]
                as? String,
              !pluginId.isEmpty
        else {
            return .failure(.invalidParams(
                "pluginId required"))
        }
        let store = BridgePluginStore.shared
        store.reload()
        guard let item = store.installed
            .first(where: { $0.id == pluginId })
        else {
            return .failure(BridgeToolError(
                code: "plugin_not_found",
                message: "plugin not installed: "
                    + pluginId,
                retryable: false))
        }
        let m = item.package.manifest
        let fields: [[String: Any]] =
            BridgePluginConfigStore
                .fieldStates(m).map { state in
                    var row: [String: Any] = [
                        "key": state.field.key,
                        "type": state.field.type
                            .rawValue,
                        "label": state.field.label,
                        "required":
                            state.field.required,
                        "hasValue": state.hasValue,
                        // secret 恒 null（fieldStates
                        // 已保证），非密回有效值。
                        "value": state.value?
                            .jsonValue ?? NSNull(),
                    ]
                    if state.field.type == .select {
                        row["options"] =
                            state.field.options
                    }
                    return row
                }
        return .success([
            "pluginId": m.id, "name": m.name,
            "version": m.version,
            "enabled": item.enabled,
            "fields": fields,
            "missingRequired":
                BridgePluginConfigStore
                    .missingRequired(m),
        ])
    }
}

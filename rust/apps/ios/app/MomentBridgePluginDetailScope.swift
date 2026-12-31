// ── 插件详情权限分组（SZ216 自 MomentBridgePluginDetail 拆册）──
import SwiftUI

extension BridgePluginSectionView {
    func scopeName(_ scope: String) -> String {
        Lang.t("bridge.cap_" + [
            "read": "view", "write": "edit",
            "ops": "maintain", "ui": "uidrive",
        ][scope, default: scope])
    }
    func scopeGranted(_ scope: String) -> Bool {
        scope == "read" || bridge.scopes.contains(scope)
    }
    /// 工具按权限层分组（与分发器同单源）。
    func groupedTools(
        _ data: DetailData
    ) -> [(scope: String, labels: [String])] {
        var groups: [(String, [String])] = []
        for scope in ["read", "write", "ops"] {
            let labels = data.tools.filter { name in
                if BridgeDispatcher.writeScopeTools
                    .contains(name) {
                    return scope == "write"
                }
                if BridgeDispatcher.opsScopeTools
                    .contains(name) {
                    return scope == "ops"
                }
                return scope == "read"
            }.sorted().map { Lang.t("tool." + $0) }
            if !labels.isEmpty {
                groups.append((scope, labels))
            }
        }
        if !data.uiDrive.isEmpty {
            groups.append(("ui", data.uiDrive.sorted()
                .map { cap in
                    switch cap {
                    case "tap":
                        return Lang.t(
                            "bridge.plugin_uidrive_tap")
                    case "scroll":
                        return Lang.t(
                            "bridge.plugin_uidrive_scroll")
                    case "compose":
                        return Lang.t(
                            "bridge.plugin_uidrive_compose")
                    default:
                        return Lang.t(
                            "bridge.plugin_uidrive_input")
                    }
                }))
        }
        return groups
    }
}

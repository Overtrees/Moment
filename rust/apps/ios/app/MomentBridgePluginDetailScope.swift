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

    /// 未授给出路：关详情跳权限页授权
    /// （宿主路由单源回调，2027-01-02）。
    @ViewBuilder
    func detailScopeGrantButton(
        _ scope: String) -> some View {
        if !scopeGranted(scope),
           onOpenPermissions != nil {
            Button {
                ui.detail = nil
                onOpenPermissions?()
            } label: {
                Text(Lang.t(
                    "bridge.plugin_scope_go_grant")
                    + " ›")
                    .font(FontFactory.font(
                        size: f13, weight: .bold))
                    .foregroundStyle(T.accentFg)
                    .bridgeHitTarget()
            }
            .buttonStyle(PluginPressStyle(
                radius: Radius.pill))
        }
    }
    /// 天气 B 版（2027-01-02 用户敲定）：
    /// 联网授权上提配置后独立卡默认展开，
    /// 不埋高级折叠；高级内去 net 行防双呈。
    /// 授权面仍宿主硬编码不可代勾。单层卡：
    /// 内段 embedded 去自带卡面、只认外卡
    /// （318 真机双层嵌套，用户令去除）。
    @ViewBuilder
    func detailAdvancedWithWeatherNet(
        _ item: BridgePluginInstalled) -> some View {
        if item.id == BridgePluginConfigStore
            .weatherPluginId,
           !item.package.manifest.net.isEmpty {
            BridgePluginNetSection(
                item: item, embedded: true)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
                .glassCard(radius: Radius.panel)
            detailAdvanced(item, excludeNet: true)
        } else {
            detailAdvanced(item)
        }
    }
}

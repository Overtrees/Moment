// 插件详情权限卡（自 MomentBridgePluginSettings
// 拆分守单文件 1000 行上限）：权限按层分组、
// 已授态、诊断/界面操控/网络声明明示。

import SwiftUI

extension BridgePluginSectionView {
    @ViewBuilder
    func detailPermissions(
        _ data: DetailData) -> some View {
        let needed = BridgeToolDeclaration
            .requiredScopes(declared: data.tools)
            + (data.uiDrive.isEmpty ? [] : ["ui"])
        VStack(alignment: .leading, spacing: 12) {
            Text(Lang.t("bridge.plugin_permissions"))
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
            ForEach(groupedTools(data),
                    id: \.scope) { group in
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(scopeName(group.scope))
                            .font(FontFactory.font(
                                size: f14, weight: .bold))
                            .foregroundStyle(T.textMain)
                        detailChip(
                            Lang.t(scopeGranted(group.scope)
                                ? "bridge.plugin_scope_granted"
                                : "bridge.plugin_scope_not_granted"),
                            scopeGranted(group.scope)
                                ? T.success : T.warning)
                        Spacer()
                    }
                    ForEach(group.labels, id: \.self) {
                        label in
                        HStack(spacing: 8) {
                            Image(systemName: Icons.checkmark)
                                .font(FontFactory.font(
                                    size: f12,
                                    weight: .bold))
                                .foregroundStyle(
                                    T.panelGlyphMuted)
                            Text(label)
                                .font(FontFactory.font(
                                    size: f13,
                                    weight: .regular))
                                .foregroundStyle(
                                    T.textSecondary)
                        }
                        .padding(.leading, 4)
                    }
                }
            }
            Text(Lang.tf(
                "bridge.plugin_scope_relation",
                ["needed": needed.map(scopeName)
                    .joined(separator: " · "),
                 "granted": bridge.scopes.isEmpty
                     ? Lang.t("bridge.scopes_none")
                     : bridge.scopes.map(scopeName)
                         .joined(separator: " · ")]))
                .font(FontFactory.font(
                    size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
            if data.tools.contains("diag_stream_snapshot") {
                Text(Lang.t("bridge.plugin_diag_privacy"))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.warning)
            }
            if !data.uiDrive.isEmpty {
                Text(Lang.tf(
                    "bridge.plugin_uidrive_declared",
                    ["caps": data.uiDrive.sorted()
                        .joined(separator: " · ")]))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.warning)
            }
            if !data.network.isEmpty {
                Text(Lang.tf(
                    "bridge.plugin_network_declared",
                    ["domains": data.network.sorted()
                        .joined(separator: " · ")]))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.warning)
            }
        }
        .padding(16)
        .glassCard(radius: Radius.panel)
    }

}

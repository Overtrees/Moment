// ── Moment 扩展插件管理面（阶段四）──
// 已装列表/启停/权限查看/本地导入/手动运行；
// Git 索引分发归阶段五。导入两段：选文件 →
// 预览校验（签名+声明，越权点名拒绝）→ 确认
// 页呈现声明工具集 → 机主点按安装。未签名包
// 仅开发者模式可装且常驻标记。呈现体例与桥页
// 同族（glassCard + 行式），文案键 bridge.plugin_*
// 五语同步。

import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct BridgePluginSectionView: View {
    @ObservedObject private var bridge =
        BridgeCoordinator.shared
    @ObservedObject private var store =
        BridgePluginStore.shared
    @EnvironmentObject private var langStore: LangStore
    @StateObject private var ui = PluginUI()

    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }

    final class PluginUI: ObservableObject {
        @Published var importing = false
        /// 待确认安装包（预览校验通过才入位）。
        @Published var pending: BridgePluginPackage?
        /// 导入/安装/运行结果行（错误码或结果
        /// 摘要，呈现层只映射不造数）。
        @Published var notice: String?
        @Published var runningId: String?
        @Published var expandedId: String?
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(Lang.t("bridge.plugins_title"))
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
            Text(Lang.t("bridge.plugins_note"))
                .font(FontFactory.font(
                    size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
            if store.installed.isEmpty {
                Text(Lang.t("bridge.plugin_empty"))
                    .font(FontFactory.font(
                        size: f13, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            } else {
                ForEach(store.installed) { item in
                    pluginRow(item)
                }
            }
            HStack(spacing: 16) {
                Button(Lang.t("bridge.plugin_import")) {
                    ui.importing = true
                }
                .font(FontFactory.font(
                    size: f14, weight: .bold))
                .foregroundStyle(T.accent)
                Spacer()
                Text(Lang.t("bridge.plugin_devmode"))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                Toggle("", isOn: $store.developerMode)
                    .labelsHidden()
                    .accessibilityLabel(Lang.t(
                        "bridge.plugin_devmode"))
            }
            if store.developerMode {
                Text(Lang.t(
                    "bridge.plugin_devmode_note"))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.warning)
            }
            if let notice = ui.notice {
                Text(notice)
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                    .textSelection(.enabled)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .glassCard(radius: Radius.panel)
        // 文档选择认 DocumentPicker 桥单点
        // （ATT 锁：fileImporter 整替零残留，
        // asCopy 回调 URL 自有无安全域时序）。
        .sheet(isPresented: $ui.importing) {
            DocumentPicker(
                types: [
                    UTType(filenameExtension: "js")
                        ?? .plainText,
                    .plainText,
                ],
                multi: false,
                onPick: { urls in
                    ui.importing = false
                    handleImport(urls)
                },
                onCancel: { ui.importing = false })
        }
        .confirmationDialog(
            Lang.t("bridge.plugin_install_title"),
            isPresented: Binding(
                get: { ui.pending != nil },
                set: { if !$0 { ui.pending = nil } }),
            titleVisibility: .visible
        ) {
            Button(Lang.t("bridge.plugin_install")) {
                if let pkg = ui.pending {
                    install(pkg)
                }
                ui.pending = nil
            }
            Button(Lang.t("bridge.plugin_cancel"),
                   role: .cancel) {
                ui.pending = nil
            }
        } message: {
            if let pkg = ui.pending {
                Text(pendingMessage(pkg))
            }
        }
        .onAppear { store.reload() }
    }

    /// 确认页正文：名/版/作者/签名态 + 声明工
    /// 具全集（权限查看同源，不另造清单）。
    private func pendingMessage(
        _ pkg: BridgePluginPackage) -> String {
        let m = pkg.manifest
        let signState = m.isSigned
            ? Lang.t("bridge.plugin_signed")
            : Lang.t("bridge.plugin_unsigned")
        return "\(m.name) \(m.version) · \(m.author)"
            + " · \(signState)\n"
            + Lang.t("bridge.plugin_tools") + ": "
            + m.tools.sorted()
                .joined(separator: ", ")
    }

    @ViewBuilder
    private func pluginRow(
        _ item: BridgePluginInstalled) -> some View {
        let m = item.package.manifest
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(m.name)
                        .font(FontFactory.font(
                            size: f14, weight: .bold))
                        .foregroundStyle(T.textMain)
                    Text("\(m.version) · \(m.author)"
                        + (item.unsigned
                            ? " · " + Lang.t(
                                "bridge.plugin_unsigned")
                            : ""))
                        .font(FontFactory.font(
                            size: f12, weight: .regular))
                        .foregroundStyle(
                            item.unsigned
                                ? T.warning
                                : T.textSecondary)
                }
                Spacer()
                Toggle("", isOn: Binding(
                    get: { item.enabled },
                    set: {
                        store.setEnabled(item.id, $0)
                    }))
                    .labelsHidden()
                    .accessibilityLabel(m.name)
            }
            HStack(spacing: 16) {
                Button(Lang.t("bridge.plugin_run")) {
                    run(item)
                }
                .font(FontFactory.font(
                    size: f13, weight: .bold))
                .foregroundStyle(T.accent)
                .disabled(!item.enabled
                    || ui.runningId != nil)
                Button(Lang.t(
                    "bridge.plugin_permissions")) {
                    ui.expandedId =
                        ui.expandedId == item.id
                            ? nil : item.id
                }
                .font(FontFactory.font(
                    size: f13, weight: .regular))
                .foregroundStyle(T.textMain)
                Button(Lang.t(
                    "bridge.plugin_uninstall")) {
                    store.uninstall(item.id)
                }
                .font(FontFactory.font(
                    size: f13, weight: .regular))
                .foregroundStyle(T.warning)
                if ui.runningId == item.id {
                    Text(Lang.t(
                        "bridge.plugin_running"))
                        .font(FontFactory.font(
                            size: f12,
                            weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
            }
            if ui.expandedId == item.id {
                Text(Lang.t("bridge.plugin_tools")
                    + ": " + m.tools.sorted()
                        .joined(separator: ", "))
                    .font(.system(size: f12,
                                  design: .monospaced))
                    .foregroundStyle(T.textSecondary)
                    .textSelection(.enabled)
            }
        }
        .padding(.vertical, 6)
    }

    private func handleImport(_ urls: [URL]) {
        guard let url = urls.first else { return }
        guard let source = try? String(
            contentsOf: url, encoding: .utf8)
        else {
            ui.notice = Lang.t(
                "bridge.plugin_import_failed")
            return
        }
        switch store.preview(
            source: source, scopes: bridge.scopes) {
        case .success(let pkg):
            ui.pending = pkg
        case .failure(let e):
            ui.notice = Lang.tf(
                "bridge.plugin_rejected",
                ["code": e.code])
        }
    }

    private func install(_ pkg: BridgePluginPackage) {
        switch store.install(pkg) {
        case .success:
            ui.notice = Lang.tf(
                "bridge.plugin_installed",
                ["name": pkg.manifest.name])
        case .failure(let e):
            ui.notice = Lang.tf(
                "bridge.plugin_rejected",
                ["code": e.code])
        }
    }

    private func run(_ item: BridgePluginInstalled) {
        ui.runningId = item.id
        BridgePluginHost.shared.run(
            item, coordinator: bridge) { result in
            ui.runningId = nil
            if result.ok {
                ui.notice = Lang.tf(
                    "bridge.plugin_run_ok",
                    ["name": item.package.manifest.name,
                     "calls": "\(result.calls)",
                     "ms": "\(result.ms)"])
                    + (result.detail.isEmpty
                        ? "" : "\n" + result.detail)
            } else {
                ui.notice = Lang.tf(
                    "bridge.plugin_run_failed",
                    ["code": result.detail])
            }
        }
    }
}

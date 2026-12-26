// ── Moment 扩展插件管理面（阶段四）──
// 已装列表/启停/权限查看/本地导入/手动运行；
// Git 索引分发归阶段五。导入两段：选文件 →
// 预览校验（签名+声明，未知/测试专用点名拒绝）→ 确认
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
    @ObservedObject private var host =
        BridgePluginHost.shared
    @EnvironmentObject private var langStore: LangStore
    @StateObject private var ui = PluginUI()
    /// 子页分段（2026-12-26 子页拆分）：
    /// 已安装/索引两段，默认已安装。

    enum Tab: Hashable {
        case installed
        case index
    }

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
        /// Git 索引条目（阶段五，点按刷新才拉）。
        @Published var indexEntries:
            [BridgePluginIndexEntry] = []
        @Published var indexLoading = false
        @Published var downloadingId: String?
        @Published var tab: Tab = .installed
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // 组头「插件」在桥页五组重组面作标
            // 题（bridge.plugins_title），卡内
            // 不再重复标题、只留说明行。
            Text(Lang.t("bridge.plugins_note"))
                .font(FontFactory.font(
                    size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
            if let notice = host.timeoutNotice {
                timeoutBanner(notice)
            }
            Picker("", selection: $ui.tab) {
                Text(Lang.t(
                    "bridge.plugin_tab_installed"))
                    .tag(Tab.installed)
                Text(Lang.t(
                    "bridge.plugin_index_title"))
                    .tag(Tab.index)
            }
            .pickerStyle(.segmented)
            .accessibilityLabel(Lang.t(
                "bridge.plugin_tab_installed"))
            if ui.tab == .installed {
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
            } else {
            indexSection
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

    /// 工具名用户话映射单源（2026-12-26）：
    /// 权限面只显用户话，工具名仅开发者模式
    /// 副行保留。映射键 tool.<name> 五语，
    /// 锁 [308] 核 56 件全覆盖。
    private func toolLabel(_ name: String) -> String {
        let label = Lang.t("tool." + name)
        return store.developerMode
            ? label + " (" + name + ")" : label
    }

    private func toolLabels(
        _ tools: [String]) -> String {
        tools.sorted().map(toolLabel)
            .joined(separator: " · ")
    }

    /// 确认页正文：名/版/作者/签名态 + 声明工
    /// 具全集（权限查看同源，不另造清单）。
    private func pendingMessage(
        _ pkg: BridgePluginPackage) -> String {
        let m = pkg.manifest
        let signState = m.isSigned
            ? Lang.t("bridge.plugin_signed")
            : Lang.t("bridge.plugin_unsigned")
        // 权限关系明示（2026-12-26 裁定）：插件
        // 有效权限 = 声明 ∩ 配对授权，配对页候
        // 选权限即上限；未授层点名，授后生效。
        let needed = BridgeToolDeclaration
            .requiredScopes(declared: m.tools)
        func names(_ scopes: [String]) -> String {
            scopes.map {
                Lang.t("bridge.cap_" + [
                    "read": "view",
                    "write": "edit",
                    "ops": "maintain",
                    "ui": "uidrive",
                ][$0, default: $0])
            }
                .joined(separator: " · ")
        }
        var msg = "\(m.name) \(m.version) · \(m.author)"
            + " · \(signState)\n"
            + Lang.t("bridge.plugin_tools") + ": "
            + toolLabels(m.tools)
            + "\n" + Lang.tf(
                "bridge.plugin_scope_relation",
                ["needed": names(needed),
                 "granted": bridge.scopes.isEmpty
                     ? Lang.t("bridge.scopes_none")
                     : names(bridge.scopes)])
        let missing = needed.filter {
            $0 != "read" && !bridge.scopes.contains($0)
        }
        if !missing.isEmpty {
            msg += "\n" + Lang.tf(
                "bridge.plugin_scope_missing",
                ["names": names(missing)])
        }
        // 诊断隐私面明示（2026-12-26）：声明
        // 诊断快照的插件安装时点名日志含笔记
        // 标题/ID、归维护层授权才可读。
        if m.tools.contains("diag_stream_snapshot") {
            msg += "\n" + Lang.t(
                "bridge.plugin_diag_privacy")
        }
        // uiDrive 声明安装明示（第四层）：声
        // 明了界面操控必须在确认面点名，未勾
        // 选配对 ui 层时运行时拒绝。
        if !m.uiDrive.isEmpty {
            msg += "\n" + Lang.tf(
                "bridge.plugin_uidrive_declared",
                ["caps": m.uiDrive.sorted()
                    .joined(separator: " · ")])
        }
        // network 声明安装明示（连接器形态）：
        // 点名网络去向域；代理/凭据未落地前
        // 不冒充可直连，文案如实标注。
        if !m.network.isEmpty {
            msg += "\n" + Lang.tf(
                "bridge.plugin_network_declared",
                ["domains": m.network.sorted()
                    .joined(separator: " · ")])
        }
        return msg
    }

    /// 特性图标（商店/已安装同源；未声明回落
    /// 统一拼图，分类分色；2026-12-26 用户裁定
    /// 无框：字形分类色直显、无圆角框底，38pt
    /// 槽位保列表对齐）。
    @ViewBuilder
    private func pluginBadge(
        symbol: String, tint: String
    ) -> some View {
        let color: Color = switch tint {
        case "ops": .indigo
        case "diag": .teal
        case "create": .pink
        case "connector": .orange
        default: T.accent
        }
        Image(systemName: symbol.isEmpty
            ? Icons.pluginDefault : symbol)
            .font(FontFactory.font(size: 24, weight: .bold))
            .foregroundStyle(color)
            .frame(width: 38, height: 38)
    }

    @ViewBuilder
    private func pluginRow(
        _ item: BridgePluginInstalled) -> some View {
        let m = item.package.manifest
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .top, spacing: 12) {
                pluginBadge(symbol: m.iconSymbol,
                            tint: m.iconTint)
                VStack(alignment: .leading, spacing: 2) {
                    Text(m.name)
                        .font(FontFactory.font(
                            size: f16, weight: .bold))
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
                    .controlSize(.small)
                    .accessibilityLabel(m.name)
            }
            HStack(spacing: 16) {
                Button(Lang.t("bridge.plugin_run")) {
                    run(item)
                }
                .font(FontFactory.font(
                    size: f14, weight: .bold))
                .foregroundStyle(T.accent)
                .disabled(!item.enabled
                    || ui.runningId != nil)
                Spacer()
                if ui.runningId == item.id {
                    Text(Lang.t(
                        "bridge.plugin_running"))
                        .font(FontFactory.font(
                            size: f12,
                            weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
                Menu {
                    Button(Lang.t(
                        "bridge.plugin_permissions")) {
                        ui.expandedId =
                            ui.expandedId == item.id
                                ? nil : item.id
                    }
                    Button(Lang.t(
                        "bridge.plugin_uninstall"),
                        role: .destructive) {
                        store.uninstall(item.id)
                    }
                } label: {
                    Image(systemName: Icons.ellipsisCircle)
                        .foregroundStyle(T.textSecondary)
                }
                .accessibilityLabel(m.name)
            }
            if ui.expandedId == item.id {
                Text(Lang.t("bridge.plugin_tools")
                    + ": " + toolLabels(m.tools))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                    .textSelection(.enabled)
            }
        }
        .padding(.vertical, 6)
    }

    /// 超时横幅：点名插件、明示调用已拒，给解
    /// 围指引与直达停用按钮（另一路重启 App 清
    /// 运行位写在指引文案内）。
    @ViewBuilder
    private func timeoutBanner(
        _ notice: (id: String, name: String)
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(Lang.tf(
                "bridge.plugin_timeout_title",
                ["name": notice.name]))
                .font(FontFactory.font(
                    size: f14, weight: .bold))
                .foregroundStyle(T.warning)
            Text(Lang.t("bridge.plugin_timeout_guide"))
                .font(FontFactory.font(
                    size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
            HStack(spacing: 16) {
                Button(Lang.t(
                    "bridge.plugin_timeout_disable")) {
                    store.setEnabled(notice.id, false)
                    host.clearTimeoutNotice()
                }
                .font(FontFactory.font(
                    size: f13, weight: .bold))
                .foregroundStyle(T.warning)
                Button(Lang.t(
                    "bridge.plugin_timeout_dismiss")) {
                    host.clearTimeoutNotice()
                }
                .font(FontFactory.font(
                    size: f13, weight: .regular))
                .foregroundStyle(T.textMain)
            }
        }
        .padding(12)
        .glassCard(radius: Radius.panel)
    }

    /// Git 索引区（阶段五裁定 B）：刷新拉索引、
    /// 条目呈现版本与更新标记，安装/更新走下载
    /// 对账（sha256+验签+声明）后入既有确认页，
    /// 不自动安装。
    @ViewBuilder
    private var indexSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 16) {
                Text(Lang.t("bridge.plugin_index_title"))
                    .font(FontFactory.font(
                        size: f14, weight: .bold))
                    .foregroundStyle(T.textMain)
                Spacer()
                Button(Lang.t(
                    "bridge.plugin_index_refresh")) {
                    refreshIndex()
                }
                .font(FontFactory.font(
                    size: f13, weight: .bold))
                .foregroundStyle(T.accent)
                .disabled(ui.indexLoading)
            }
            if ui.indexEntries.isEmpty {
                Text(Lang.t(
                    "bridge.plugin_index_empty"))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            } else {
                ForEach(ui.indexEntries) { entry in
                    indexRow(entry)
                }
            }
        }
        .padding(.top, 4)
    }

    @ViewBuilder
    private func indexRow(
        _ entry: BridgePluginIndexEntry
    ) -> some View {
        let installed = store.installed
            .first(where: { $0.id == entry.id })
        let updatable = installed.map {
            BridgePluginIndex.compareVersion(
                entry.version,
                $0.package.manifest.version) > 0
        } ?? false
        HStack(alignment: .top, spacing: 12) {
            pluginBadge(symbol: entry.iconSymbol,
                        tint: entry.iconTint)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.name)
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                Text("\(entry.version) · \(entry.author)"
                    + (updatable
                        ? " · " + Lang.tf(
                            "bridge.plugin_index_update_available",
                            ["version": entry.version])
                        : ""))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(
                        updatable
                            ? T.accent
                            : T.textSecondary)
                if !entry.description.isEmpty {
                    Text(entry.description)
                        .font(FontFactory.font(
                            size: f12, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
            }
            Spacer()
            if installed == nil || updatable {
                Button(Lang.t(updatable
                    ? "bridge.plugin_index_update"
                    : "bridge.plugin_index_install")) {
                    downloadFromIndex(entry)
                }
                .font(FontFactory.font(
                    size: f13, weight: .bold))
                .foregroundStyle(T.accent)
                .disabled(ui.downloadingId != nil)
            }
        }
        .padding(.vertical, 4)
    }

    private func refreshIndex() {
        ui.indexLoading = true
        BridgePluginIndex.fetch { result in
            ui.indexLoading = false
            switch result {
            case .success(let entries):
                ui.indexEntries = entries
            case .failure(let e):
                ui.notice = Lang.tf(
                    "bridge.plugin_index_failed",
                    ["code": e.code])
            }
        }
    }

    private func downloadFromIndex(
        _ entry: BridgePluginIndexEntry
    ) {
        ui.downloadingId = entry.id
        BridgePluginIndex.download(
            entry: entry, scopes: bridge.scopes
        ) { result in
            ui.downloadingId = nil
            switch result {
            case .success(let pkg):
                ui.pending = pkg
            case .failure(let e):
                ui.notice = Lang.tf(
                    "bridge.plugin_rejected",
                    ["code": e.code])
            }
        }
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

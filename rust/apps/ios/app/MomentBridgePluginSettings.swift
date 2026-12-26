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
        /// 链接直装输入与下载态（2026-12-26）。
        @Published var linkText = ""
        @Published var linkLoading = false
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
            // 链接直装（2026-12-26）：粘贴链接
            // 下载校验后入既有确认页，失败逐项
            // 呈现（failureNotice 映射）。
            HStack(spacing: 12) {
                TextField(
                    Lang.t(
                        "bridge.plugin_link_placeholder"),
                    text: $ui.linkText)
                    .font(FontFactory.font(
                        size: f13, weight: .regular))
                    .foregroundStyle(T.textMain)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .disabled(ui.linkLoading)
                Button(Lang.t(ui.linkLoading
                    ? "bridge.plugin_link_downloading"
                    : "bridge.plugin_link_install")) {
                    installFromLink()
                }
                .font(FontFactory.font(
                    size: f14, weight: .bold))
                .foregroundStyle(T.accent)
                .disabled(ui.linkLoading
                    || ui.linkText.trimmingCharacters(
                        in: .whitespacesAndNewlines)
                        .isEmpty)
            }
            Text(Lang.t("bridge.plugin_link_note"))
                .font(FontFactory.font(
                    size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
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
        return msg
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

    /// 链接直装失败逐项呈现：错误码映射用户
    /// 话，未知码回落带码拒绝行（不静默）。
    private func failureNotice(
        _ e: BridgeToolError) -> String {
        let key: String
        switch e.code {
        case "plugin_link_invalid":
            key = "bridge.plugin_link_err_invalid"
        case "plugin_link_https_required":
            key = "bridge.plugin_link_err_https"
        case "plugin_download_failed":
            key = "bridge.plugin_link_err_download"
        case "plugin_download_too_large":
            key = "bridge.plugin_link_err_too_large"
        case "plugin_sha_mismatch":
            key = "bridge.plugin_link_err_sha"
        case "plugin_signature_invalid":
            key = "bridge.plugin_link_err_signature"
        case "plugin_signature_required":
            key = "bridge.plugin_link_err_unsigned"
        case "plugin_source_invalid",
             "invalid_params":
            key = "bridge.plugin_link_err_source"
        case "scope_denied",
             "plugin_api_incompatible":
            key = "bridge.plugin_link_err_declaration"
        default:
            return Lang.tf(
                "bridge.plugin_rejected",
                ["code": e.code])
        }
        return Lang.t(key)
    }

    private func installFromLink() {
        ui.linkLoading = true
        BridgePluginLink.download(
            raw: ui.linkText, scopes: bridge.scopes
        ) { result in
            ui.linkLoading = false
            switch result {
            case .success(let pkg):
                ui.linkText = ""
                ui.pending = pkg
            case .failure(let e):
                ui.notice = failureNotice(e)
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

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
    @ObservedObject var bridge =
        BridgeCoordinator.shared
    @ObservedObject var store =
        BridgePluginStore.shared
    @ObservedObject var host =
        BridgePluginHost.shared
    @EnvironmentObject private var langStore: LangStore
    @StateObject var ui = PluginUI()
    /// 子页分段（2026-12-26 子页拆分）：
    /// 已安装/索引两段，默认已安装。
    enum Tab: Hashable {
        case installed
        case index
    }
    var f12: CGFloat { FontFactory.scaledSize(12, style: .caption1) }
    var f13: CGFloat { FontFactory.scaledSize(13, style: .footnote) }
    var f14: CGFloat { FontFactory.scaledSize(14, style: .body) }
    var f16: CGFloat { FontFactory.scaledSize(16, style: .callout) }
    var f20: CGFloat { FontFactory.scaledSize(20, style: .title3) }
    /// 详情面目标（2026-12-26 详情 UI 优化）：
    /// 已装/商店/待安装三态同 sheet 单源，
    /// 权限按层分组呈现，退役行内展开与安装
    /// 确认弹窗文本串。
    enum DetailTarget: Identifiable {
        case installed(String)
        case index(String)
        case pending
        var id: String {
            switch self {
            case .installed(let id): return "i:" + id
            case .index(let id): return "x:" + id
            case .pending: return "pending"
            }
        }
    }
    final class PluginUI: ObservableObject {
        @Published var importing = false
        /// 待确认安装包（预览校验通过才入位）。
        @Published var pending: BridgePluginPackage?
        /// 导入/安装/运行结果行（错误码或结果
        /// 摘要，呈现层只映射不造数）。
        @Published var notice: String?
        @Published var runningId: String?
        @Published var detail: DetailTarget?
        @Published var confirmUninstallId: String?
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
                    // .mplugin 为现行后缀单源；
                    // js 仅兼容期旧后缀
                    // .moment-plugin.js 可选，
                    // plainText 兜未知扩展名
                    // 类型的可选性，文件名后缀
                    // 门在 handleImport 单点拒。
                    UTType(filenameExtension:
                        BridgePluginPackageParser
                            .fileExtension)
                        ?? .plainText,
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
        .sheet(item: $ui.detail, onDismiss: {
            // 待安装详情被下滑关闭即放弃安装，
            // 不留悬空 pending。
            ui.pending = nil
        }) { target in
            detailSheet(target)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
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
    /// 详情面数据（三态同源）：已装认 manifest
    /// + 商店描述回填，商店认索引条目，待安
    /// 装认预览包。权限关系口径不变：有效集
    /// = 声明 ∩ 配对授权，未授层点名。
    struct DetailData {
        let name: String
        let version: String
        let author: String
        let description: String
        let tools: [String]
        let uiDrive: [String]
        let network: [String]
        let signed: Bool
    }
    private func detailData(
        _ target: DetailTarget) -> DetailData? {
        switch target {
        case .installed(let id):
            guard let item = store.installed
                .first(where: { $0.id == id })
            else { return nil }
            let m = item.package.manifest
            return DetailData(
                name: m.name, version: m.version,
                author: m.author,
                description: ui.indexEntries
                    .first(where: { $0.id == id })?
                    .description ?? "",
                tools: m.tools, uiDrive: m.uiDrive,
                network: m.network,
                signed: m.isSigned)
        case .index(let id):
            guard let e = ui.indexEntries
                .first(where: { $0.id == id })
            else { return nil }
            return DetailData(
                name: e.name, version: e.version,
                author: e.author,
                description: e.description,
                tools: e.tools, uiDrive: [],
                network: [],
                signed: !e.publicKey.isEmpty)
        case .pending:
            guard let m = ui.pending?.manifest
            else { return nil }
            return DetailData(
                name: m.name, version: m.version,
                author: m.author, description: "",
                tools: m.tools, uiDrive: m.uiDrive,
                network: m.network,
                signed: m.isSigned)
        }
    }
    func scopeName(_ scope: String) -> String {
        Lang.t("bridge.cap_" + [
            "read": "view", "write": "edit",
            "ops": "maintain", "ui": "uidrive",
        ][scope, default: scope])
    }
    func scopeGranted(_ scope: String) -> Bool {
        scope == "read" || bridge.scopes.contains(scope)
    }
    /// 工具按权限层分组（与分发器 scope 集同
    /// 单源）：查看/修改/维护，界面操控单列。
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
            }.sorted().map(toolLabel)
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
                    default:
                        return Lang.t(
                            "bridge.plugin_uidrive_input")
                    }
                }))
        }
        return groups
    }
    @ViewBuilder
    private func detailChip(
        _ text: String, _ color: Color
    ) -> some View {
        Text(text)
            .font(FontFactory.font(
                size: f12, weight: .bold))
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color.opacity(0.14))
            .clipShape(Capsule())
    }
    @ViewBuilder
    private func detailPrimary(
        _ title: String, enabled: Bool = true,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.onAccent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(T.accent)
                .clipShape(RoundedRectangle(
                    cornerRadius: Radius.panelS))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.45)
    }
    @ViewBuilder
    private func detailSheet(
        _ target: DetailTarget) -> some View {
        if let data = detailData(target) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    detailHeader(data)
                    if !data.description.isEmpty {
                        Text(data.description)
                            .font(FontFactory.font(
                                size: f14, weight: .regular))
                            .foregroundStyle(T.textMain)
                    }
                    detailPermissions(data)
                    detailActions(target, data)
                }
                .padding(20)
            }
            .background(T.bg)
        }
    }
    @ViewBuilder
    private func detailHeader(
        _ data: DetailData) -> some View {
        HStack(alignment: .center, spacing: 14) {
            Image(systemName: Icons.puzzlePiece)
                .font(FontFactory.font(
                    size: f20, weight: .bold))
                .foregroundStyle(T.accent)
                .frame(width: 56, height: 56)
                .background(T.accent.opacity(0.14))
                .clipShape(RoundedRectangle(
                    cornerRadius: Radius.panelS))
            VStack(alignment: .leading, spacing: 4) {
                Text(data.name)
                    .font(FontFactory.font(
                        size: f20, weight: .bold))
                    .foregroundStyle(T.textMain)
                Text("\(data.version) · \(data.author)")
                    .font(FontFactory.font(
                        size: f13, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                detailChip(
                    Lang.t(data.signed
                        ? "bridge.plugin_signed"
                        : "bridge.plugin_unsigned"),
                    data.signed ? T.success : T.warning)
            }
            Spacer()
        }
    }
    @ViewBuilder
    private func detailPermissions(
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
    @ViewBuilder
    private func detailActions(
        _ target: DetailTarget,
        _ data: DetailData) -> some View {
        switch target {
        case .installed(let id):
            if let item = store.installed
                .first(where: { $0.id == id }) {
                VStack(alignment: .leading, spacing: 14) {
                    detailPrimary(
                        Lang.t(ui.runningId == id
                            ? "bridge.plugin_running"
                            : "bridge.plugin_run"),
                        enabled: item.enabled
                            && ui.runningId == nil
                    ) { run(item) }
                    HStack {
                        Text(Lang.t(
                            "bridge.plugin_enabled"))
                            .font(FontFactory.font(
                                size: f14, weight: .bold))
                            .foregroundStyle(T.textMain)
                        Spacer()
                        Toggle("", isOn: Binding(
                            get: { item.enabled },
                            set: {
                                store.setEnabled(id, $0)
                            }))
                            .labelsHidden()
                            .accessibilityLabel(data.name)
                    }
                    .padding(16)
                    .glassCard(radius: Radius.panel)
                    Button(role: .destructive) {
                        ui.confirmUninstallId = id
                    } label: {
                        Text(Lang.t(
                            "bridge.plugin_uninstall"))
                            .font(FontFactory.font(
                                size: f14, weight: .bold))
                            .foregroundStyle(T.danger)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)
                    .confirmationDialog(
                        Lang.tf(
                            "bridge.plugin_uninstall_confirm",
                            ["name": data.name]),
                        isPresented: Binding(
                            get: {
                                ui.confirmUninstallId == id
                            },
                            set: {
                                if !$0 {
                                    ui.confirmUninstallId = nil
                                }
                            }),
                        titleVisibility: .visible
                    ) {
                        Button(Lang.t(
                            "bridge.plugin_uninstall"),
                            role: .destructive) {
                            store.uninstall(id)
                            ui.confirmUninstallId = nil
                            ui.detail = nil
                        }
                        Button(Lang.t(
                            "bridge.plugin_cancel"),
                            role: .cancel) {
                            ui.confirmUninstallId = nil
                        }
                    }
                }
            }
        case .index(let id):
            if let entry = ui.indexEntries
                .first(where: { $0.id == id }) {
                let installed = store.installed
                    .first(where: { $0.id == id })
                let updatable = installed.map {
                    BridgePluginIndex.compareVersion(
                        entry.version,
                        $0.package.manifest.version) > 0
                } ?? false
                detailPrimary(
                    Lang.t(installed == nil
                        ? "bridge.plugin_index_install"
                        : updatable
                            ? "bridge.plugin_index_update"
                            : "bridge.plugin_tab_installed"),
                    enabled: (installed == nil || updatable)
                        && ui.downloadingId == nil
                ) {
                    ui.detail = nil
                    downloadFromIndex(entry)
                }
            }
        case .pending:
            VStack(spacing: 10) {
                detailPrimary(
                    Lang.t("bridge.plugin_install_title")
                ) {
                    if let pkg = ui.pending {
                        install(pkg)
                    }
                    ui.pending = nil
                    ui.detail = nil
                }
                Button(Lang.t("bridge.plugin_cancel")) {
                    ui.pending = nil
                    ui.detail = nil
                }
                .font(FontFactory.font(
                    size: f14, weight: .bold))
                .foregroundStyle(T.textSecondary)
            }
        }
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
                Button {
                    ui.detail = .installed(item.id)
                } label: {
                    HStack(alignment: .top, spacing: 8) {
                        pluginBadge(symbol: m.iconSymbol,
                                    tint: m.iconTint)
                        VStack(alignment: .leading,
                               spacing: 2) {
                            Text(m.name)
                                .font(FontFactory.font(
                                    size: f16,
                                    weight: .bold))
                                .foregroundStyle(T.textMain)
                                .multilineTextAlignment(
                                    .leading)
                            Text("\(m.version) · \(m.author)"
                                + (item.unsigned
                                    ? " · " + Lang.t(
                                        "bridge.plugin_unsigned")
                                    : ""))
                                .font(FontFactory.font(
                                    size: f12,
                                    weight: .regular))
                                .foregroundStyle(
                                    item.unsigned
                                        ? T.warning
                                        : T.textSecondary)
                                .multilineTextAlignment(
                                    .leading)
                        }
                        Image(systemName: Icons.chevronRight)
                            .font(FontFactory.font(
                                size: f12, weight: .bold))
                            .foregroundStyle(
                                T.panelGlyphMuted)
                            .padding(.top, 4)
                    }
                }
                .buttonStyle(.plain)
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
            Button {
                ui.detail = .index(entry.id)
            } label: {
                HStack(alignment: .top, spacing: 8) {
                    pluginBadge(symbol: entry.iconSymbol,
                                tint: entry.iconTint)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.displayName)
                            .font(FontFactory.font(
                                size: f16, weight: .bold))
                            .foregroundStyle(T.textMain)
                            .multilineTextAlignment(.leading)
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
                            .multilineTextAlignment(.leading)
                        if !entry.displayDescription.isEmpty {
                            Text(entry.displayDescription)
                                .font(FontFactory.font(
                                    size: f12, weight: .regular))
                                .foregroundStyle(
                                    T.textSecondary)
                                .multilineTextAlignment(
                                    .leading)
                                .lineLimit(2)
                        }
                    }
                    Image(systemName: Icons.chevronRight)
                        .font(FontFactory.font(
                            size: f12, weight: .bold))
                        .foregroundStyle(T.panelGlyphMuted)
                        .padding(.top, 4)
                }
            }
            .buttonStyle(.plain)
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
                ui.detail = .pending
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
        // 后缀门单点：.mplugin（兼容期含旧
        // .moment-plugin.js）才进预览校验，
        // 裸 .js/.txt 等拒绝点名。
        guard BridgePluginPackageParser
            .isPluginFileName(url.lastPathComponent)
        else {
            ui.notice = Lang.tf(
                "bridge.plugin_rejected",
                ["code": "plugin_bad_suffix"])
            return
        }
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
            ui.detail = .pending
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

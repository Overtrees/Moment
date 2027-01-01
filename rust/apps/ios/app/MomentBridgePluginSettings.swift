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
/// 插件页专属页（2026-12-28 用户裁定）：
/// 页眉锤子菜单三选一，当前页只呈对应
/// 专属面，不再三卡组同页挤排。默认商店。
enum PluginPage: String, CaseIterable {
    case store, installed, developer
    var titleKey: String {
        switch self {
        case .store:
            return "bridge.plugin_tab_store"
        case .installed:
            return "bridge.plugin_tab_installed"
        case .developer:
            return "bridge.adv_developer"
        }
    }
}
struct BridgePluginSectionView: View {
    /// 所在面实际容器 W/H（分档单源）：push
    /// 整页宽 / D 右栏栏宽，内双列认栏宽判。
    var containerW: CGFloat
    var containerH: CGFloat
    /// D 右栏去页眉后锤子入内容顶行（父级
    /// 传入同一菜单）；push 时 nil、锤子在
    /// 子页自有页眉，不寄居扩展主眉。
    var embeddedMenu: AnyView? = nil
    @Binding var page: PluginPage
    private var extTier: ExtensionTier {
        ExtensionTier(containerW: containerW,
                      containerH: containerH)
    }
    private var dualColumn: Bool {
        extTier.featureTwoColumn
    }
    @ObservedObject var duo = DuoChrome.shared
    @ObservedObject var bridge =
        BridgeCoordinator.shared
    @ObservedObject var store =
        BridgePluginStore.shared
    @ObservedObject var host =
        BridgePluginHost.shared
    @EnvironmentObject private var langStore: LangStore
    @StateObject var ui = PluginUI()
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
        /// 详情切换清预览暂态防状态分叉。
        @Published var detail: DetailTarget? {
            didSet { resetCardStylePreview(
                ifChangedFrom: oldValue) }
        }
        /// 退场后待呈详情（导入选文件 sheet
        /// 退场动画中重呈同宿主 sheet 致空白
        /// 半屏，2027-01-01 真机红；认导入
        /// sheet onDismiss 顺序呈，不抢退场）。
        var deferredDetail: DetailTarget?
        /// 详情高级卡各段展开态（命令位/AI/
        /// 触发/联网行式入口，2026-12-28）。
        @Published var detailAdvanced: Set<String> = []
        /// 卡片样式横屏对比预览目标（主人 id
        /// + 目标键：""=默认骨架、其余=插件
        /// id；主人不符回本插件，点列表只换
        /// 预览不写选择键）。
        @Published var cardStylePreviewOwner: String?
        @Published var cardStylePreviewKey: String?
        @Published var confirmUninstallId: String?
        /// 结果横幅（状态优先批）：成功/失败
        /// 分色 + 失败重试动作标识。
        @Published var toastText: String?
        @Published var toastOk = true
        @Published var toastRetry: String?
        /// 商店分类筛选（认既有 tint 分类）。
        @Published var category = "all"
        /// 筛选卡展开态（日志分类同款）。
        @Published var categoryOpen = false
        @Published var confirmDevMode = false
        @Published var downloadingId: String?
        /// 链接直装输入与下载态（2026-12-26）。
        @Published var linkText = ""
        @Published var linkLoading = false
    }
    var body: some View {
        // 专属页单选（2026-12-28）：锤子菜单
        // 切商店/已安装/开发者，当前页只呈
        // 对应面；切页淡入轻移不跳闪。双列
        // 认容器宽：宽屏右栏/全宽 push 时组
        // 内行双列网格，空态不随形态跳变。
        VStack(alignment: .leading, spacing: 0) {
            if let embeddedMenu {
                HStack {
                    Spacer()
                    embeddedMenu
                }
                .padding(.top, 12)
                .padding(.bottom, 4)
            }
            if let notice = host.timeoutNotice {
                timeoutBanner(notice)
                    .padding(.bottom, 12)
            }
            if let toast = ui.toastText {
                BridgeResultBanner(
                    text: toast, ok: ui.toastOk,
                    retry: ui.toastRetry == nil
                        ? nil : { retryToast() })
                    .padding(.bottom, 12)
            }
            Group {
                switch page {
                case .store:
                    storeGroup
                case .installed:
                    installedGroup
                case .developer:
                    developerGroup
                }
            }
            .id(page)
            .transition(.opacity.combined(
                with: .offset(y: 8)))
            .animation(.easeInOut(duration: 0.25),
                       value: page)
            .animation(.easeInOut(duration: 0.3),
                       value: store.developerMode)
            if page == .developer,
               store.developerMode,
               let notice = ui.notice {
                Text(notice)
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                    .textSelection(.enabled)
                    .padding(.top, 12)
            }
        }
        .sheet(isPresented: $ui.importing,
               onDismiss: {
            if let deferred = ui.deferredDetail {
                ui.deferredDetail = nil
                ui.detail = deferred
            }
        }) {
            DocumentPicker(
                types: [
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
            ui.pending = nil
        }) { target in
            detailSheet(target)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                // sheet 底恢复此前 T.bg 实底
                // （2026-12-28 用户裁定：详情此前
                // 无全透异常、所有弹窗材质恢复
                // 之前；呈现层满幅延展含键盘圆角
                // 后角区，内容层不另落底）。
                .presentationBackground(T.bg)
        }
        .confirmationDialog(
            Lang.t("bridge.adv_dev_confirm_title"),
            isPresented: $ui.confirmDevMode,
            titleVisibility: .visible) {
            Button(Lang.t(
                "bridge.adv_dev_confirm_title")) {
                store.developerMode = true
            }
            Button(Lang.t("bridge.plugin_cancel"),
                   role: .cancel) {}
        } message: {
            Text(Lang.t(
                "bridge.adv_dev_confirm_note"))
        }
        .onAppear {
            // 已装集后台校准不挡首帧；索引拉
            // meta+当前分类首屏（真分页）。
            store.reloadInBackground()
            store.selectIndexCategory(ui.category)
            store.refreshIndex()
        }
    }

    /// 商店页（2026-12-28 融合裁定）：筛选
    /// 卡独立第一位+刷新圆钮同行，商品卡
    /// 在下；分组标签退役。
    private var storeGroup: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 筛选置顶全宽，条目在其下双列网格
            // （双列裸网格各卡独立、去外层嵌套
            // 卡内距；单列条目入卡行式不变）。
            HStack(alignment: .center, spacing: 12) {
                storeFilterCard
                storeRefreshButton
            }
            if dualColumn {
                indexSection
            } else {
                indexSection
                    .padding(.horizontal, 16)
                    .padding(.vertical, 4)
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
                    .glassCard(radius: Radius.panel)
            }
        }
    }
    /// 已安装卡组：组头计数/可更新 + 独立
    /// 卡；空态空卡常驻不塌组。
    private var installedGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            if store.installed.isEmpty {
                SettingsEmptyCard(
                    icon: Icons.puzzlePiece,
                    text: Lang.t(
                        "bridge.plugin_empty"))
            } else if dualColumn {
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(),
                            spacing: SubpageTier
                                .cardGutter),
                        GridItem(.flexible(),
                            spacing: SubpageTier
                                .cardGutter),
                    ],
                    alignment: .leading,
                    spacing: SubpageTier
                        .cardGutter) {
                    ForEach(store.installed) { item in
                        pluginRow(item)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 2)
                            .frame(
                                maxWidth: .infinity,
                                alignment: .leading)
                            .glassCard(
                                radius: Radius.panel)
                    }
                }
            } else {
                LazyVStack(spacing: 0) {
                    ForEach(Array(store.installed
                        .enumerated()),
                        id: \.element.id) { pair in
                        if pair.offset > 0 {
                            pluginRowDivider()
                        }
                        pluginRow(pair.element)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 4)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
                .glassCard(radius: Radius.panel)
            }
        }
    }

    /// 开发者归栏：左模式（开关/未签名计数/
    /// 警示注）、右工具（分享 + 其他安装，
    /// 仅开发者模式显）；单列上下同序。
    @ViewBuilder
    private var developerGroup: some View {
        if dualColumn {
            SubpageTwoColumn(
                gutter: SubpageTier.groupGutter) {
                developerModeCard
            } right: {
                developerToolsCard
            }
        } else {
            VStack(alignment: .leading,
                   spacing: 12) {
                developerModeCard
                developerToolsCard
            }
        }
    }
    private var developerModeCard: some View {
            VStack(spacing: 0) {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading,
                           spacing: 4) {
                        HStack(spacing: 8) {
                            Text(Lang.t(
                                "bridge.plugin_devmode"))
                                .font(FontFactory.font(
                                    size: f16,
                                    weight: .bold))
                                .foregroundStyle(
                                    T.textMain)
                            if store.developerMode {
                                BridgeCapsule(
                                    text: Lang.t(
                                        "bridge.adv_dev_on"),
                                    color: T.warning)
                            }
                        }
                        Text(Lang.tf(
                            "bridge.adv_unsigned_count",
                            ["count": "\(store.installed.filter { $0.unsigned }.count)"]))
                            .font(FontFactory.font(
                                size: f12,
                                weight: .regular))
                            .foregroundStyle(
                                T.textSecondary)
                    }
                    Spacer()
                    Toggle("", isOn: Binding(
                        get: { store.developerMode },
                        set: { on in
                            if on {
                                ui.confirmDevMode = true
                            } else {
                                store.developerMode = false
                            }
                        }))
                        .labelsHidden()
                        .tint(T.switchOn)
                        .accessibilityLabel(Lang.t(
                            "bridge.plugin_devmode"))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                if store.developerMode {
                    Text(Lang.t(
                        "bridge.plugin_devmode_note"))
                        .font(FontFactory.font(
                            size: f12, weight: .regular))
                        .foregroundStyle(T.warning)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 14)
                        .frame(maxWidth: .infinity,
                               alignment: .leading)
                }
            }
            .glassCard(radius: Radius.panel)
    }
    private var developerToolsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(spacing: 0) {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading,
                           spacing: 4) {
                        Text(Lang.t(
                            "bridge.plugin_share"))
                            .font(FontFactory.font(
                                size: f16,
                                weight: .bold))
                            .foregroundStyle(
                                T.textMain)
                        Text(Lang.t(
                            "bridge.plugin_share_note"))
                            .font(FontFactory.font(
                                size: f12,
                                weight: .regular))
                            .foregroundStyle(
                                T.textSecondary)
                    }
                    Spacer()
                    Toggle("", isOn: Binding(
                        get: {
                            BridgePluginShare.enabled
                        },
                        set: {
                            BridgePluginShare.enabled
                                = $0
                        }))
                        .labelsHidden()
                        .tint(T.switchOn)
                        .accessibilityLabel(Lang.t(
                            "bridge.plugin_share"))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .glassCard(radius: Radius.panel)
            if store.developerMode {
                otherInstallGroup
                    .transition(
                        .opacity.combined(
                            with: .move(edge: .top)))
            }
        }
    }
    // 工具用户话认 tool.<name> 五语键
    // （锁 [308] 核全覆盖）；详情去技术名，
    // 开发者模式亦不副显工具名（2026-12-28
    // 详情 UX 定版，toolLabel 退役）。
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
        /// net 精确条目声明（三态同源：已装/
        /// 待装认 manifest，商店认索引条目）。
        var net: [BridgePluginNetEntry] = []
        let signed: Bool
        let iconSymbol: String
        let iconTint: String
        /// 作者公钥指纹（待安装确认显，换钥
        /// 时 previousFingerprint 为已装旧钥
        /// 指纹、非空即换钥警示，一期⑤）。
        var fingerprint: String = ""
        var previousFingerprint: String = ""
        /// 配置声明标签（安装确认/详情明示，
        /// secret 项同列标签不显值）。
        var configLabels: [String] = []
    }
    /// 可更新行判定（已安装组）：认 slim
    /// 恒显（未滚动到该页不漏更新入口）；
    /// 点按更新认 resolveIndexEntry 按页
    /// 定位全字段再下载。
    func updateVersion(
        _ item: BridgePluginInstalled
    ) -> String? {
        guard let slim = store.indexMeta?
            .slimEntry(item.id),
            BridgePluginIndex.compareVersion(
                slim.version,
                item.package.manifest.version) > 0
        else { return nil }
        return slim.version
    }
    /// 列表行间分割线（2026-12-28 用户裁定
    /// 呼吸感）：0.5 borderSoft（Web
    /// --border-color 同值），左内缩对齐文本
    /// 起（图标槽 38+间距 8=46），右抵卡内缘；
    /// 行上下 11 呼吸、首尾行不加线。开发者
    /// 页无图标行内缩认行横垫 16。
    private func pluginRowDivider(
        inset: CGFloat = 46
    ) -> some View {
        Rectangle()
            .fill(T.borderSoft)
            .frame(height: 0.5)
            .padding(.leading, inset)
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
                            // 运行中状态（运行入口
                            // 只在详情内，列表只留
                            // 状态不留按钮）。
                            if ui.runningId == item.id {
                                Text(Lang.t(
                                    "bridge.plugin_running"))
                                    .font(FontFactory.font(
                                        size: f12,
                                        weight: .regular))
                                    .foregroundStyle(
                                        T.textSecondary)
                            }
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Spacer()
                Toggle("", isOn: Binding(
                    get: { item.enabled },
                    set: {
                        store.setEnabled(item.id, $0)
                        if $0, !item.package
                            .needsManualRun {
                            run(item)
                        }
                    }))
                    .labelsHidden()
                    .tint(T.switchOn)
                    .controlSize(.small)
                    .accessibilityLabel(m.name)
            }
            // 可更新行（272 批）：更新执行面
            // 只在已安装组——下载对账后入既有
            // 待安装确认，机制不变。
            if let version = updateVersion(item),
               let badge = BridgePluginSkeleton
                .rowBadge(surface: .installed,
                          installed: true,
                          updatable: true) {
                HStack(spacing: 12) {
                    BridgeCapsule(
                        text: Lang.tf(
                            badge.labelKey,
                            ["version": version]),
                        color: badge.tone == .accent
                            ? T.accentFg : T.success)
                    Spacer()
                    Button(Lang.t(
                        ui.downloadingId == item.id
                        ? "bridge.plugin_link_downloading"
                        : "bridge.plugin_index_update")) {
                        ui.downloadingId = item.id
                        store.resolveIndexEntry(
                            id: item.id) { result in
                            ui.downloadingId = nil
                            switch result {
                            case .success(let entry):
                                downloadFromIndex(entry)
                            case .failure:
                                showToast(Lang.t(
                                    "bridge.plugin_rejected"),
                                    ok: false)
                            }
                        }
                    }
                    .font(FontFactory.font(
                        size: f14, weight: .bold))
                    .foregroundStyle(T.accentFg)
                    .bridgeHitTarget()
                    .disabled(ui.downloadingId != nil)
                }
            }
            // 运行入口只在详情内（2026-12-28
            // 用户裁定）：列表行去运行钮与圆
            // 箭头，行点击进详情、开关留行内。
        }
        .padding(.vertical, 11)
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
            // 超时已持久停用（一期③）：横幅只
            // 留知悉关闭，再启用走本页开关手动
            // 打开（停用态在列表/详情同步呈现）。
            HStack(spacing: 16) {
                Button(Lang.t(
                    "bridge.plugin_timeout_dismiss")) {
                    host.clearTimeoutNotice()
                }
                .font(FontFactory.font(
                    size: f13, weight: .bold))
                .foregroundStyle(T.warning)
            }
        }
        .padding(12)
        .glassCard(radius: Radius.panel)
    }
    /// Git 索引区（真分页）：只呈当前分类已加载条目，单列
    /// LazyVStack/双列 LazyVGrid 懒建行，末哨兵+近底预取
    /// 逐页懒加载；安装/更新下载对账后入确认页。
    @ViewBuilder
    private var indexSection: some View {
        let entries = store.loadedEntries(category: ui.category)
        VStack(alignment: .leading, spacing: 0) {
            if entries.isEmpty && (store.indexLoading
                || store.isIndexCategoryLoading(category: ui.category)) {
                HStack(spacing: 10) {
                    ProgressView()
                    Text(Lang.t("bridge.plugin_store_loading"))
                        .font(FontFactory.font(size: f13, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
                .padding(.vertical, 12)
            } else if entries.isEmpty && (store.indexFailed
                || store.isIndexCategoryFailed(category: ui.category)) {
                BridgeResultBanner(
                    text: Lang.t("bridge.plugin_index_failed"),
                    ok: false,
                    retry: { store.retryIndex(category: ui.category) })
            } else if entries.isEmpty {
                SettingsEmptyCard(
                    icon: Icons.magnifyingglass,
                    text: Lang.t("bridge.plugin_index_empty"))
            } else if dualColumn {
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: SubpageTier.cardGutter),
                    GridItem(.flexible(), spacing: SubpageTier.cardGutter),
                ], alignment: .leading, spacing: SubpageTier.cardGutter) {
                    ForEach(entries) { entry in
                        indexRow(entry)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 2)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .glassCard(radius: Radius.panel)
                            .onAppear {
                                prefetchStoreIfNeeded(entry, entries) }
                    }
                }
                storeLoadMoreSentinel
            } else {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(entries.enumerated()),
                        id: \.element.id) { pair in
                        if pair.offset > 0 { pluginRowDivider() }
                        indexRow(pair.element)
                            .onAppear {
                                prefetchStoreIfNeeded(pair.element, entries) }
                    }
                }
                storeLoadMoreSentinel
            }
        }
    }
    /// 其他安装独立卡组（2026-12-28 自商店
    /// 卡内分出，置商店卡下方）：仅开发者
    /// 模式显（body 门控+过渡），导入/链接
    /// 直装机制不变。
    @ViewBuilder
    private var otherInstallGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                text: Lang.t(
                    "bridge.plugin_other_install"))
            VStack(alignment: .leading,
                   spacing: 10) {
            Button(Lang.t("bridge.plugin_import")) {
                ui.importing = true
            }
            .font(FontFactory.font(
                size: f14, weight: .bold))
            .foregroundStyle(T.accentFg)
            .bridgeHitTarget()
            HStack(spacing: 12) {
                TextField(
                    Lang.t(
                        "bridge.plugin_link_placeholder"),
                    text: $ui.linkText)
                    .font(FontFactory.font(
                        size: f13, weight: .regular))
                    .foregroundStyle(T.textMain)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(
                        .never)
                    .autocorrectionDisabled()
                    .disabled(ui.linkLoading)
                Button(Lang.t(ui.linkLoading
                    ? "bridge.plugin_link_downloading"
                    : "bridge.plugin_link_install")) {
                    installFromLink()
                }
                .font(FontFactory.font(
                    size: f14, weight: .bold))
                .foregroundStyle(T.accentFg)
                .bridgeHitTarget()
                .disabled(ui.linkLoading
                    || ui.linkText
                        .trimmingCharacters(
                            in: .whitespacesAndNewlines)
                        .isEmpty)
            }
            Text(Lang.t("bridge.plugin_link_note"))
                .font(FontFactory.font(
                    size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .glassCard(radius: Radius.panel)
        }
    }
    /// 结果横幅单点：用户结果走横幅，原始
    /// 详情只留开发者 notice。
    private func showToast(_ text: String, ok: Bool,
                           retry: String? = nil) {
        ui.toastText = text
        ui.toastOk = ok
        ui.toastRetry = retry
    }
    private func retryToast() {
        switch ui.toastRetry {
        case "store":
            store.refreshIndex(force: true)
        case "link":
            installFromLink()
        default:
            break
        }
        ui.toastRetry = nil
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
                        Text("\(entry.version) · \(entry.author)")
                            .font(FontFactory.font(
                                size: f12, weight: .regular))
                            .foregroundStyle(
                                T.textSecondary)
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
                }
            }
            .buttonStyle(.plain)
            Spacer()
            // 行尾认 rowBadges 声明表首命中
            // （骨架尾项）：未装=安装动作，
            // 已装只显状态胶囊（更新在下方
            // 已安装组执行，商店不留第二执
            // 行入口）；条件真值宿主判定。
            if let badge = BridgePluginSkeleton
                .rowBadge(surface: .store,
                          installed: installed != nil,
                          updatable: updatable) {
                if badge.kind == .action {
                    Button(Lang.t(badge.labelKey)) {
                        downloadFromIndex(entry)
                    }
                    .font(FontFactory.font(
                        size: f13, weight: .bold))
                    .foregroundStyle(T.accentFg)
                    .bridgeHitTarget()
                    .disabled(ui.downloadingId != nil)
                } else {
                    BridgeCapsule(
                        text: Lang.t(badge.labelKey),
                        color: badge.tone == .accent
                            ? T.accentFg : T.success)
                }
            }
        }
        .padding(.vertical, 11)
    }
    /// inDetail：详情 sheet 内发起安装不先
    /// 退场，下载完成原地换待装确认（退场
    /// 动画中重呈致空白半屏，2027-01-01
    /// 真机红）；失败先退详情再呈横幅，
    /// 横幅不被 sheet 遮。
    func downloadFromIndex(
        _ entry: BridgePluginIndexEntry,
        inDetail: Bool = false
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
                ui.notice = e.code
                if inDetail { ui.detail = nil }
                showToast(Lang.t(
                    "bridge.plugin_rejected"),
                    ok: false)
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
            return Lang.t(
                "bridge.plugin_rejected")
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
                ui.detail = .pending
            case .failure(let e):
                ui.notice = e.code
                showToast(failureNotice(e),
                          ok: false, retry: "link")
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
            ui.notice = "plugin_bad_suffix"
            showToast(Lang.t(
                "bridge.plugin_bad_suffix"),
                ok: false)
            return
        }
        guard let source = try? String(
            contentsOf: url, encoding: .utf8)
        else {
            showToast(Lang.t(
                "bridge.plugin_import_failed"),
                ok: false)
            return
        }
        switch store.preview(
            source: source, scopes: bridge.scopes) {
        case .success(let pkg):
            ui.pending = pkg
            // 选文件 sheet 退场后呈确认，
            // 不与退场动画抢同一宿主。
            ui.deferredDetail = .pending
        case .failure(let e):
            ui.notice = e.code
            showToast(Lang.t(
                "bridge.plugin_rejected"),
                ok: false)
        }
    }
    func install(_ pkg: BridgePluginPackage) {
        // 唯一安装入口为待安装详情确认（指纹
        // 已全值呈现，一期⑤），故传换钥确认。
        switch store.install(
            pkg, confirmKeyChange: true) {
        case .success:
            showToast(Lang.tf(
                "bridge.plugin_installed",
                ["name": pkg.manifest.name]),
                ok: true)
            // 只读盘点类安装即生效：自动运行
            // 出结果（required 配置未填时宿主
            // 拒跑明示，补填保存后自动重跑）。
            if !pkg.needsManualRun,
               let item = store.installed.first(
                   where: { $0.id == pkg.id }) {
                run(item)
            }
        case .failure(let e):
            ui.notice = e.code
            showToast(Lang.t(
                "bridge.plugin_rejected"),
                ok: false)
        }
    }
    func run(_ item: BridgePluginInstalled) {
        ui.runningId = item.id
        BridgePluginHost.shared.run(
            item, coordinator: bridge) { result in
            ui.runningId = nil
            if result.ok {
                ui.notice = result.detail
                showToast(Lang.tf(
                    "bridge.plugin_run_ok",
                    ["name": item.package.manifest.name,
                     "calls": "\(result.calls)",
                     "ms": "\(result.ms)"]),
                    ok: true)
            } else {
                ui.notice = result.detail
                // required 配置未填给可行动文案
                // （补填路），余失败认通用句。
                showToast(Lang.t(
                    result.detail
                        == "plugin_config_missing"
                        ? "bridge.plugin_config_missing"
                        : "bridge.plugin_run_failed"),
                    ok: false)
            }
        }
    }
}

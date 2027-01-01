// ── 插件详情面（2026-12-28 UX 定版：胶囊
// 页眉/头部整合卡/权限行式/启用配置合并/
// 主钮浅蓝/高级收一卡）。
import SwiftUI

/// 详情族开关令牌单源：与插件列表启用开关
/// 同认系统 small 档+固有宽不拉伸；启用/
/// 配置/高级卡命令/AI/触发同认，用户真机
/// 判正常不缩放（2027-01-01 20:29 裁定：
/// 就联网卡两开关有问题）。
extension View {
    func momentSwitch() -> some View {
        labelsHidden()
            .controlSize(.small)
            .fixedSize(horizontal: true,
                       vertical: false)
            .tint(T.switchOn)
    }
    /// 联网卡两开关专用缩放：高级卡折叠组内
    /// 两开关上下叠排显放大（314/315 真机照
    /// 片 60.7×28pt），iOS controlSize 对
    /// Toggle 不生效，故系统本体不变、缩放定
    /// 宽 52pt、高保 28 不塌行。只认联网卡，
    /// 非点名面不得借用（锁 504）。
    func momentNetSwitch() -> some View {
        labelsHidden()
            .tint(T.switchOn)
            .scaleEffect(T.switchScale)
            .frame(width: T.switchWidth,
                   height: T.switchHeight)
    }
}

// 插件详情 sheet：与列表同源图标/分类色。
extension BridgePluginSectionView {
    func detailData(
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
                // 描述回填认已加载条目，缺失空
                // （不为描述拉全量）。
                description: store.loadedEntry(id: id)?
                    .description ?? "",
                tools: m.tools, uiDrive: m.uiDrive,
                network: m.network, net: m.net,
                signed: m.isSigned,
                iconSymbol: m.iconSymbol,
                iconTint: m.iconTint)
            // 已装不显配置摘要（表单即呈现，
            // configLabels 只供安装确认）。
        case .index(let id):
            guard let e = store.loadedEntry(id: id)
            else { return nil }
            return DetailData(
                name: e.name, version: e.version,
                author: e.author,
                description: e.description,
                tools: e.tools, uiDrive: e.uiDrive,
                network: e.network, net: e.net,
                signed: !e.publicKey.isEmpty,
                iconSymbol: e.iconSymbol,
                iconTint: e.iconTint)
        case .pending:
            guard let m = ui.pending?.manifest
            else { return nil }
            let existing = store.installed.first(
                where: { $0.id == m.id })
            let keyChanged = existing != nil
                && existing!.package.manifest
                    .publicKey != m.publicKey
            return DetailData(
                name: m.name, version: m.version,
                author: m.author, description: "",
                tools: m.tools, uiDrive: m.uiDrive,
                network: m.network, net: m.net,
                signed: m.isSigned,
                iconSymbol: m.iconSymbol,
                iconTint: m.iconTint,
                fingerprint: BridgePluginPackageParser
                    .keyFingerprint(
                        publicKeyB64: m.publicKey),
                previousFingerprint: keyChanged
                    ? BridgePluginPackageParser
                        .keyFingerprint(
                            publicKeyB64: existing!
                                .package.manifest
                                .publicKey)
                    : "",
                configLabels: m.config.map {
                    $0.label
                        + ($0.required ? " *" : "")
                })
        }
    }
    @ViewBuilder
    func detailChip(
        _ text: String, _ color: Color
    ) -> some View {
        BridgeCapsule(text: text, color: color)
    }
    @ViewBuilder
    func detailPrimary(
        _ title: String, enabled: Bool = true,
        action: @escaping () -> Void
    ) -> some View {
        // 主钮浅蓝认开关令牌（2026-12-28 定版）。
        Button(action: action) {
            Text(title)
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.onAccent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(T.switchOn, in: Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.45)
    }
    /// 详情页眉：玻璃圆返回+胶囊标题居中，
    /// 无 X 关闭钮（返回即关闭）。
    @ViewBuilder
    func detailChrome() -> some View {
        if SubpageLayout.headerAlign == .rail {
            // 横屏页眉对齐底页（2026-12-28
            // 用户追加）：返回入右竖栏（列宽/
            // 顶距/右距/offset 全认 DuoChrome
            // 竖栏令牌，手机横屏钮右缘距屏
            // 12、顶距 20），标题胶囊居中顶
            // 认 chromeTopPad+4（呼吸 14 档），
            // 与底页子页页眉同高同缘距。
            ZStack(alignment: .top) {
                CompactTitle(text: Lang.t(
                    "bridge.plugin_detail_title"))
                    .padding(.top,
                        duo.chromeTopPad + 4)
                Button { ui.detail = nil } label: {
                    Image(systemName:
                        Icons.chevronLeft)
                        .iconToken(.chrome,
                                   color: T.textMain)
                        .glassControl(
                            radius: Radius.pill)
                }
                .accessibilityLabel(
                    Lang.t("common.back_aria"))
                .frame(width: duo.railColumnWidth)
                .padding(.top, duo.railTopPad)
                .padding(.trailing,
                         duo.railTrailingPad)
                .offset(x: duo.railOffsetX)
                .frame(maxWidth: .infinity,
                       alignment: .topTrailing)
            }
        } else {
            HStack {
                Button { ui.detail = nil } label: {
                    Image(systemName:
                        Icons.chevronLeft)
                        .iconToken(.chrome,
                                   color: T.textMain)
                        .glassControl(
                            radius: Radius.pill)
                }
                .accessibilityLabel(
                    Lang.t("common.back_aria"))
                Spacer()
            }
            .overlay {
                CompactTitle(text: Lang.t(
                    "bridge.plugin_detail_title"))
            }
            .padding(.horizontal, SubpageTier.sheetPadH)
            .padding(.top, 14).padding(.bottom, 10)
        }
    }
    /// 详情模式单点（骨架归栏/子段表同认）。
    func detailMode(_ target: DetailTarget)
        -> BridgePluginDetailMode {
        switch target {
        case .installed: return .installed
        case .index: return .store
        case .pending: return .pending }
    }
    @ViewBuilder
    func detailSheet(
        _ target: DetailTarget) -> some View {
        if let data = detailData(target) {
            // 页眉浮层叠滚动面：内容满高滚动
            // 透到玻璃返回/标题胶囊下，首卡顶
            // 距让位页眉高（14+46+14）。
            ZStack(alignment: .top) {
                // 分档归栏认模式滚动面内容（骨架
                // column(for:) 单源）：已装左头部·
                // 权限、右配置·高级·运行卸载（随
                // 页面滚动不悬浮，2026-12-31 用户
                // 裁定）；商店/待装动作入底栏、权
                // 限入右栏。底栏认系统 safeAreaInset
                // 悬浮（294 实心栏根治）：内容滚入
                // 栏下、末卡认 inset 账可滚至栏上
                // 完整显形。
                // 窄档单列序不变，未知段留 Diag。
                // 横屏主从对比（左列表190/300+头部·权限，右预览认目标；窄档单列）。
                SheetDualColumn(
                    containerTier: true,
                    leftWidthForContainer: { w in
                        cardStyleLeftWidth(
                            target, containerW: w)
                    }) { dual in
                    cardStyleCompareListView(
                        target, dual: dual)
                    ForEach(BridgePluginSkeleton
                        .detailColumnSections(
                            .left, mode: detailMode(target))) {
                        detailSection($0.key, target, data)
                    }
                } right: { dual in
                    ForEach(BridgePluginSkeleton
                        .detailColumnSections(
                            .right, mode: detailMode(target))) {
                        detailSection($0.key, target, data)
                    }
                    cardStyleDetailSectionView(
                        target, dual: dual)
                    themeDetailSectionView(target)
                    exportThemeDetailSectionView(target)
                    iconPackDetailSectionView(target)
                    blockStyleDetailSectionView(target)
                    detailActions(target, data, part: .scroll)
                }
                .safeAreaInset(edge: .bottom) {
                    // 已装无悬浮底栏（运行/卸载随
                    // 滚动），空 inset 不占位。
                    if detailMode(target) != .installed {
                    detailActions(target, data, part: .bar)
                        .barFadeBackdrop()
                        .padding(.leading, LandscapeContentEdge
                            .leadingPad(fallback: SubpageTier.sheetPadH))
                        .padding(.trailing, LandscapeContentEdge
                            .trailingPad(fallback: SubpageTier.sheetPadH))
                        .padding(.top, 10)
                        .padding(.bottom, 8)
                    }
                }
                // 页眉渐隐遮罩（骨架单源）：滚动
                // 内容入页眉区渐隐，返回钮/标题
                // 胶囊不再与内容文字重叠裁切
                // （2027-01-01 天气详情真机红，
                // 全插件详情同骨架同治）。
                LinearGradient(
                    colors: [T.bg.opacity(0.94),
                             T.bg.opacity(0)],
                    startPoint: .top,
                    endPoint: .bottom)
                    .frame(height: 88)
                    .frame(maxWidth: .infinity,
                           maxHeight: .infinity,
                           alignment: .top)
                    .allowsHitTesting(false)
                detailChrome()
            }
            // 底认呈现层单源，内容层不另落实底。
        } else {
            // 目标数据已消失（条目淘汰/他处
            // 卸载）：空白 sheet 不驻留，记
            // 决策行并退场（分叉点，L2）。
            Color.clear.onAppear {
                DiagLog.shared.log(.error,
                    "PLUGIN detail_data_missing "
                    + "target=\(target.id) "
                    + "src=plugin-detail")
                ui.detail = nil
            }
        }
    }
    /// 骨架段渲染分发（显隐仍宿主各段自判；
    /// 未知键宽容跳过不白屏）。
    @ViewBuilder
    func detailSection(
        _ key: String,
        _ target: DetailTarget,
        _ data: DetailData) -> some View {
        switch key {
        case "header":
            detailHeader(target, data)
        case "permissions":
            detailPermissions(data)
        case "actions":
            detailActions(target, data)
        default:
            let _ = BridgePluginSkeleton
                .noteUnknownSection(
                    key, surface: "detail")
            EmptyView()
        }
    }
    /// 头部整合卡：图标入浅染圆角槽、名称/
    /// 版本作者/状态胶囊行、描述入卡。
    @ViewBuilder
    func detailHeader(
        _ target: DetailTarget,
        _ data: DetailData) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 14) {
                // 裸图标语义配色、无正方形包裹。
                pluginBadge(symbol: data.iconSymbol,
                            tint: data.iconTint,
                            detail: true)
                    .frame(width: 44, height: 44)
                VStack(alignment: .leading, spacing: 4) {
                    Text(data.name)
                        .font(FontFactory.font(
                            size: f20, weight: .bold))
                        .foregroundStyle(T.textMain)
                    HStack(spacing: 8) {
                        detailChip(
                            Lang.t(data.signed
                                ? "bridge.plugin_signed"
                                : "bridge.plugin_unsigned"),
                            data.signed ? T.success
                                        : T.warning)
                        detailModeChip(target)
                    }
                }
                Spacer()
            }
            // 详细卡行式键值（借 Loon）：标签
            // 左、值右、分隔呼吸；描述作脚注。
            // 行序/labelKey/valueSource 认骨架
            // 头部行声明表迭代（三期）。
            ForEach(BridgePluginSkeleton
                .headerRows) { row in
                detailDivider
                detailKV(row.labelKey,
                         detailHeaderValue(
                            row.valueSource, data))
            }
            if !data.description.isEmpty,
               data.description != data.name,
               data.description != data.version {
                Text(data.description)
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(radius: Radius.panel)
    }
    @ViewBuilder
    func detailKV(
        _ labelKey: String, _ value: String
    ) -> some View {
        HStack {
            Text(Lang.t(labelKey))
                .font(FontFactory.font(
                    size: f13, weight: .regular))
                .foregroundStyle(T.textSecondary)
            Spacer()
            Text(value)
                .font(FontFactory.font(
                    size: f13, weight: .regular))
                .foregroundStyle(T.textMain)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 2)
    }
    /// 头部行值来源解析（枚举穷举，宿主供给）。
    func detailHeaderValue(
        _ source: BridgePluginSkeletonHeaderRow
            .ValueSource,
        _ data: DetailData) -> String {
        switch source {
        case .version: return data.version
        case .author: return data.author
        }
    }
    /// 运行模式胶囊：已装认审计分档，商店/
    /// 待装认安装态。
    @ViewBuilder
    func detailModeChip(
        _ target: DetailTarget) -> some View {
        switch target {
        case .installed(let id):
            if let item = store.installed
                .first(where: { $0.id == id }) {
                detailChip(
                    Lang.t(item.package.needsManualRun
                        ? "bridge.plugin_manual_run"
                        : "bridge.plugin_auto_chip"),
                    item.package.needsManualRun
                        ? T.warning : T.success)
            }
        case .index(let id):
            let installed = store.installed
                .contains { $0.id == id }
            detailChip(
                Lang.t(installed
                    ? "bridge.plugin_tab_installed"
                    : "bridge.plugin_not_installed"),
                installed ? T.success : T.textSecondary)
        case .pending:
            detailChip(
                Lang.t("bridge.plugin_not_installed"),
                T.textSecondary)
        }
    }
    func detailGlyph(_ scope: String) -> PermGlyph {
        switch scope {
        case "write": return .pencil
        case "ops": return .wrench
        case "ui": return .cursor
        default: return .eye
        }
    }
    func detailExclusion(
        _ scope: String) -> PermExclusionKind {
        switch scope {
        case "ui": return .shield
        case "ops": return .none
        default: return .lock
        }
    }
    /// 权限行式：层名左、授予状态右、工具
    /// 用户话一行合并，删关系长文与技术名；
    /// 警告只在真有诊断/点触/联网声明时
    /// 一行呈现（声明披露不删）。
    @ViewBuilder
    func detailPermissions(
        _ data: DetailData) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(Lang.t("bridge.plugin_permissions"))
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
                .padding(.bottom, 6)
            ForEach(Array(groupedTools(data)
                .enumerated()),
                id: \.element.scope) { pair in
                if pair.offset > 0 { detailDivider }
                HStack(spacing: 12) {
                    // 功能权限图标认 AI 权限四图标
                    // 单源（PermGlyph+除外小标），
                    // 无正方形/椭圆包裹（定版）。
                    ZStack(alignment: .bottomTrailing) {
                        PermGlyphIcon(
                            glyph: detailGlyph(
                                pair.element.scope),
                            colorOverride: scopeGranted(
                                pair.element.scope)
                                ? nil : T.textSecondary,
                            size: 34)
                            .frame(width: 38, height: 38)
                        if detailExclusion(
                            pair.element.scope) != .none {
                            PermExclusionBadge(
                                kind: detailExclusion(
                                    pair.element.scope),
                                granted: scopeGranted(
                                    pair.element.scope))
                                .offset(x: 4, y: 4)
                        }
                    }
                    Text(scopeName(pair.element.scope))
                        .font(FontFactory.font(
                            size: f14, weight: .bold))
                        .foregroundStyle(T.textMain)
                    Spacer()
                    Text(Lang.t(scopeGranted(
                            pair.element.scope)
                        ? "bridge.plugin_scope_granted"
                        : "bridge.plugin_scope_not_granted"))
                        .font(FontFactory.font(
                            size: f13, weight: .regular))
                        .foregroundStyle(scopeGranted(
                            pair.element.scope)
                            ? T.success : T.warning)
                }
                .padding(.top, 8)
                Text(pair.element.labels
                    .joined(separator: " · "))
                    .font(FontFactory.font(
                        size: f13, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                    .padding(.leading, 50)
                    .padding(.top, 4).padding(.bottom, 8)
            }
            ForEach(detailWarnings(data), id: \.self) {
                line in
                detailDivider
                Text(line)
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.warning)
                    .padding(.vertical, 8)
            }
            if !data.configLabels.isEmpty {
                detailDivider
                Text(Lang.t("bridge.plugin_config")
                    + "："
                    + data.configLabels.joined(
                        separator: " · "))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                    .padding(.vertical, 8)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(radius: Radius.panel)
    }
    var detailDivider: some View {
        Rectangle().fill(T.borderSoft)
            .frame(height: 0.5)
    }
    /// 声明警告行（诊断隐私/点触/net/legacy
    /// 联网逐条披露，口径不变只收一行式）。
    func detailWarnings(
        _ data: DetailData) -> [String] {
        var lines: [String] = []
        if data.tools.contains("diag_stream_snapshot") {
            lines.append(Lang.t(
                "bridge.plugin_diag_privacy"))
        }
        if !data.uiDrive.isEmpty {
            lines.append(Lang.tf(
                "bridge.plugin_uidrive_declared",
                ["caps": data.uiDrive.sorted()
                    .joined(separator: " · ")]))
        }
        for entry in data.net {
            lines.append(entry.host + " "
                + entry.methods.joined(separator: "/")
                + " " + entry.paths.joined(separator: " ")
                + "。" + Lang.t("bridge.plugin_net_purpose")
                + entry.purpose)
        }
        if data.net.isEmpty && !data.network.isEmpty {
            lines.append(Lang.tf(
                "bridge.plugin_network_declared",
                ["domains": data.network.sorted()
                    .joined(separator: " · ")]))
        }
        return lines
    }
    /// 高级卡行式入口：命令位/AI/触发/联网
    /// 收同一卡，点开展开（五卡堆叠退役）；
    /// 无声明段不呈行、全无不呈卡。
    @ViewBuilder
    func detailAdvanced(
        _ item: BridgePluginInstalled) -> some View {
        let m = item.package.manifest
        // 子段序/labelKey/collapsible 认骨架
        // advanced 声明表；无声明段不呈行仍
        // 宿主谓词判定（三期，行为不变）。
        let rows = BridgePluginSkeleton
            .advancedSubsections.filter { decl in
                detailAdvancedVisible(decl.key, m)
            }
        if !rows.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Text(Lang.t("bridge.plugin_advanced"))
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                    .padding(.bottom, 4)
                ForEach(Array(rows.enumerated()),
                        id: \.element.key) { pair in
                    if pair.offset > 0 { detailDivider }
                    if pair.element.collapsible {
                        DisclosureGroup(
                            isExpanded: Binding(
                                get: { ui.detailAdvanced
                                    .contains(
                                        pair.element.key) },
                                set: { open in
                                    if open {
                                        ui.detailAdvanced
                                            .insert(
                                                pair.element
                                                    .key)
                                    } else {
                                        ui.detailAdvanced
                                            .remove(
                                                pair.element
                                                    .key)
                                    }
                                })) {
                            detailAdvancedSection(
                                pair.element.key, item)
                                .padding(.top, 8)
                        } label: {
                            detailAdvancedLabel(
                                pair.element)
                        }
                        .tint(T.textSecondary)
                    } else {
                        detailAdvancedLabel(pair.element)
                        detailAdvancedSection(
                            pair.element.key, item)
                            .padding(.top, 8)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .glassCard(radius: Radius.panel)
        }
    }
    /// 高级子段显隐宿主谓词：无声明段不呈行
    /// （未知键同不呈行，渲染分发另留 Diag）。
    func detailAdvancedVisible(
        _ key: String,
        _ m: BridgePluginManifest) -> Bool {
        switch key {
        case "commands":
            return !m.phase3.commands.isEmpty
        case "ai": return m.phase3.ai != nil
        case "triggers":
            return !m.phase3.triggers.isEmpty
        case "net": return !m.net.isEmpty
        default: return false
        }
    }
    @ViewBuilder
    func detailAdvancedLabel(
        _ decl: BridgePluginSkeletonSubsection
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName:
                detailAdvancedIcon(decl.key))
                .iconToken(.row, color: T.accentFg)
                .frame(width: 28, height: 28)
            Text(Lang.t(decl.labelKey ?? ""))
                .font(FontFactory.font(
                    size: f14, weight: .regular))
                .foregroundStyle(T.textMain)
        }
        .padding(.vertical, 10)
    }
    func detailAdvancedIcon(
        _ key: String) -> String {
        switch key {
        case "commands":
            return Icons
                .chevronLeftForwardslashChevronRight
        case "ai": return Icons.lightbulb
        case "triggers": return Icons.timer
        default: return Icons.network
        }
    }
    @ViewBuilder
    func detailAdvancedSection(
        _ key: String,
        _ item: BridgePluginInstalled) -> some View {
        switch key {
        case "commands":
            BridgePluginCommandGrantView(
                manifest: item.package.manifest,
                embedded: true)
        case "ai":
            BridgePluginAISection(
                item: item, embedded: true)
        case "triggers":
            BridgePluginTriggerSection(
                item: item, embedded: true)
        case "net":
            BridgePluginNetSection(
                item: item, embedded: true)
        default:
            let _ = BridgePluginSkeleton
                .noteUnknownSection(
                    key, surface: "advanced")
            EmptyView()
        }
    }
    /// 动作段：子段序认骨架 actions 声明表
    /// 按模式迭代（三期）；容器/安全标记与
    /// 各子段显隐判定仍宿主，行为不变。
    /// 动作段分面：scroll=配置·高级·运行
    /// 卸载入右栏/单列随页面滚动（不悬浮，
    /// 2026-12-31 用户裁定），bar=商店安装/
    /// 待装确认入粘性底栏。骨架子段序不变、
    /// 只分面过滤。
    enum DetailActionPart { case scroll, bar }
    func detailActionKeys(
        _ mode: BridgePluginDetailMode,
        _ part: DetailActionPart
    ) -> [BridgePluginSkeletonSubsection] {
        BridgePluginSkeleton
            .actionSubsections(for: mode)
            .filter { decl in
                let bar = ["primary", "confirm"]
                    .contains(decl.key)
                return part == .bar ? bar : !bar
            }
    }
    @ViewBuilder
    func detailActions(
        _ target: DetailTarget,
        _ data: DetailData,
        part: DetailActionPart = .scroll
    ) -> some View {
        switch target {
        case .installed(let id):
            if let item = store.installed
                .first(where: { $0.id == id }) {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(detailActionKeys(
                        .installed, part)) { decl in
                        detailInstalledAction(
                            decl.key, id, item, data)
                    }
                }
                // 配置/卸载面不可驱动（一期⑦）。
                .accessibilityIdentifier(
                    "moment.safety.plugin-detail-actions")
            }
        case .index(let id):
            if let entry = store.loadedEntry(id: id) {
                ForEach(detailActionKeys(
                    .store, part)) { decl in
                    detailStoreAction(decl.key, entry)
                }
            }
        case .pending:
            ForEach(detailActionKeys(
                .pending, part)) { decl in
                detailPendingAction(decl.key, data)
            }
            // 安装确认不可驱动（一期⑦安全面）。
            .accessibilityIdentifier(
                "moment.safety.plugin-install-confirm")
        }
    }
    @ViewBuilder
    func detailInstalledAction(
        _ key: String, _ id: String,
        _ item: BridgePluginInstalled,
        _ data: DetailData) -> some View {
        switch key {
        case "enableConfig":
            // 启用+配置合并一卡行分隔（定版）。
            VStack(alignment: .leading,
                   spacing: 0) {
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
                            if $0, !item.package
                                .needsManualRun {
                                run(item)
                            }
                        }))
                        .momentSwitch()
                        .accessibilityLabel(data.name)
                }
                .padding(.vertical, 6)
                // 配置页认 configLayout 声明（同 Web）。
                if !item.package.manifest
                    .config.isEmpty
                    || item.package.manifest
                        .configLayout != nil {
                    detailDivider
                    BridgePluginConfigForm(
                        manifest: item.package
                            .manifest,
                        onSaved: {
                            if item.enabled,
                               !item.package
                                   .needsManualRun {
                                run(item)
                            }
                        },
                        embedded: true)
                        .padding(.top, 12)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .glassCard(radius: Radius.panel)
        case "advanced":
            detailAdvanced(item)
        case "actionBar":
            // 页尾动作行随页面滚动不悬浮：
            // 运行占 7、卸载描边胶囊占 3 同行
            // 间距 16；安装即生效无运行钮时不
            // 留多余文本，卸载同宽居中
            // （2026-12-31 真机判读）。
            GeometryReader { geo in
                HStack(spacing: 16) {
                    if item.package.needsManualRun {
                        detailPrimary(
                            Lang.t(ui.runningId == id
                                ? "bridge.plugin_running"
                                : "bridge.plugin_run"),
                            enabled: item.enabled
                                && ui.runningId == nil
                        ) { run(item) }
                        .frame(width:
                            (geo.size.width - 16) * 0.7)
                    }
                    Button(role: .destructive) {
                        ui.confirmUninstallId = id
                    } label: {
                        Text(Lang.t(
                            "bridge.plugin_uninstall"))
                            .font(FontFactory.font(
                                size: f14, weight: .bold))
                            .foregroundStyle(T.dangerFg)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(T.cardBg,
                                        in: Capsule())
                            .overlay(Capsule().stroke(
                                T.dangerFg, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .frame(width:
                        (geo.size.width - 16) * 0.3)
                }
                .frame(maxWidth: .infinity,
                       alignment: item.package
                           .needsManualRun
                           ? .leading : .center)
            }
            .frame(height: 48)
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
                    // 先退详情再卸载，防数据先
                    // 消失内容变空。
                    ui.detail = nil
                    store.uninstall(id)
                    ui.confirmUninstallId = nil
                }
                Button(Lang.t(
                    "bridge.plugin_cancel"),
                    role: .cancel) {
                    ui.confirmUninstallId = nil
                }
            }
        default:
            let _ = BridgePluginSkeleton
                .noteUnknownSection(
                    key, surface: "actions-installed")
            EmptyView()
        }
    }
    @ViewBuilder
    func detailStoreAction(
        _ key: String,
        _ entry: BridgePluginIndexEntry
    ) -> some View {
        switch key {
        case "primary":
            let installed = store.installed
                .first(where: { $0.id == entry.id })
            // 商店详情：未装安装不先退场，下
            // 载完成原地换待装确认（退场动画
            // 中重呈致空白半屏，2027-01-01
            // 真机红）；已装关弹层切已安装专
            // 属页（2026-12-28 真机点名，只
            // 关弹层等于无跳转）。
            detailPrimary(
                Lang.t(installed != nil
                    ? "bridge.plugin_view_installed"
                    : ui.downloadingId == entry.id
                        ? "bridge.plugin_link_downloading"
                        : "bridge.plugin_index_install"),
                enabled: installed != nil
                    || ui.downloadingId == nil
            ) {
                if installed == nil {
                    downloadFromIndex(
                        entry, inDetail: true)
                } else {
                    ui.detail = nil
                    page = .installed
                }
            }
        default:
            let _ = BridgePluginSkeleton
                .noteUnknownSection(
                    key, surface: "actions-store")
            EmptyView()
        }
    }
    @ViewBuilder
    func detailPendingAction(
        _ key: String,
        _ data: DetailData) -> some View {
        switch key {
        case "confirm":
            VStack(spacing: 10) {
                // 换钥全量确认（一期⑤）：指纹全值
                // 呈现后点安装才放行。
                if !data.previousFingerprint.isEmpty
                    || !data.fingerprint.isEmpty {
                    VStack(alignment: .leading,
                           spacing: 4) {
                        if !data.previousFingerprint
                            .isEmpty {
                            Text(Lang.t(
                                "bridge.plugin_key_changed"))
                                .font(FontFactory.font(
                                    size: f13, weight: .bold))
                                .foregroundStyle(T.warning)
                            HStack(spacing: 6) {
                                Image(systemName: Icons
                                    .exclamationmarkTriangleFill)
                                    .foregroundStyle(T.warning)
                                Text(data.previousFingerprint
                                    + " → "
                                    + (data.fingerprint.isEmpty
                                        ? "-"
                                        : data.fingerprint))
                                    .font(.system(
                                        size: f13,
                                        design: .monospaced))
                                    .foregroundStyle(T.warning)
                            }
                        } else {
                            Text(Lang.t(
                                "bridge.plugin_fingerprint")
                                + " " + data.fingerprint)
                                .font(.system(
                                    size: f13,
                                    design: .monospaced))
                                .foregroundStyle(
                                    T.textSecondary)
                        }
                    }
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
                    .padding(16)
                    .glassCard(radius: Radius.panel)
                }
                // 只关 sheet，pending 认 onDismiss
                // 清：先清 pending 内容先变空、
                // 退场全程空白半屏。
                detailPrimary(
                    Lang.t("bridge.plugin_install_title")
                ) {
                    if let pkg = ui.pending {
                        install(pkg)
                    }
                    ui.detail = nil
                }
                Button(Lang.t("bridge.plugin_cancel")) {
                    ui.detail = nil
                }
                .font(FontFactory.font(
                    size: f14, weight: .bold))
                .foregroundStyle(T.textSecondary)
            }
        default:
            let _ = BridgePluginSkeleton
                .noteUnknownSection(
                    key, surface: "actions-pending")
            EmptyView()
        }
    }
    /// 特性图标（商店/已安装同源；未声明回落
    /// 无框：字形分类色直显、无圆角框底，38pt
    /// 槽位保列表对齐）。
    @ViewBuilder
    func pluginBadge(
        symbol: String, tint: String,
        detail: Bool = false
    ) -> some View {
        Image(systemName: symbol.isEmpty
            ? Icons.pluginDefault : symbol)
            .iconToken(detail ? .pluginDetail : .plugin,
                       color: IconCategory
                           .color(tint))
    }
}

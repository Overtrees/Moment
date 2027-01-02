// ── 编辑器块样式（blockLayout v1，
// docs/BLOCK-LAYOUT.md）：manifest 纯数据声明、
// 宿主认令牌渲染；未知令牌逐字段降级默认、
// 未知 version 整表默认，永不拒包不白屏。
// 选择键与卡片样式独立；仅安装不生效，只认
// 选择键所指且已装、启用、声明有效的件，
// 停用/卸载回落默认、重新启用恢复所选。
// 热路径零解析：声明只在选择/已装集变化时
// 归一为五型令牌集缓存（BlockStyleStore），
// 编辑行/游程/栅格面只读缓存令牌。
// 选择键双端同字面单源：Web block-layout.js
// SELECTION_KEY 逐字同值，改键须双端同改。
import Combine
import CoreFoundation
import Foundation
import SwiftUI

/// 已归一的块样式令牌（缺省 = 现行默认）。
struct BlockLayoutTokens: Equatable {
    var calloutTone: String = "soft"
    var todoMarker: String = "circle"
    var quoteEdge: String = "mark"
    var codeSurface: String = "subtle"
    var tableDensity: String = "regular"
    /// apply 限定：空 = 全块型。未知块型保留
    /// 原文恒不命中、不得过滤成空=全型。
    var blockTypes: [String] = []

    static let fallback = BlockLayoutTokens()

    func matches(blockType: String) -> Bool {
        blockTypes.isEmpty
            || blockTypes.contains(blockType)
    }
}

/// 五型生效令牌集（逐型独立首命中）。
struct BlockStyleSet: Equatable {
    var callout: BlockLayoutTokens = .fallback
    var todo: BlockLayoutTokens = .fallback
    var quote: BlockLayoutTokens = .fallback
    var codeBlock: BlockLayoutTokens = .fallback
    var table: BlockLayoutTokens = .fallback

    static let fallback = BlockStyleSet()

    /// 栅格缓存键成分：五词全集入键，样式
    /// 切换即重渲、不吃旧面图。
    var cacheKey: String {
        [callout.calloutTone, todo.todoMarker,
         quote.quoteEdge, codeBlock.codeSurface,
         table.tableDensity].joined(separator: "/")
    }
}

enum BlockLayoutSchema {
    static let maxVariants = 16
    static let blockTypes = ["callout", "todo",
        "quote", "codeBlock", "table"]

    /// 原始声明规范 JSON 哈希（blockL 签名段，
    /// 认 configLayout 同式规范化；缺席回 nil）。
    /// 签名绑定全量原文含未知字段。
    static func layoutHash(raw: Any?) -> String? {
        guard let raw, !(raw is NSNull) else {
            return nil
        }
        guard let canonical =
            BridgePluginConfigLayoutSchema
                .canonicalJSON(raw)
        else { return nil }
        return BridgeHash.sha256Hex(
            Data(canonical.utf8))
    }

    /// 解析单插件声明为变体表（坏形/未知
    /// version 回空表=默认；表级渲染宽容：
    /// 超限截断、非对象条目丢弃）。
    static func variants(
        raw: Any?
    ) -> [BlockLayoutTokens] {
        guard let dict = raw as? [String: Any],
              let version = dict["version"]
                  as? NSNumber,
              CFGetTypeID(version as CFTypeRef)
                  != CFBooleanGetTypeID(),
              version.intValue == 1,
              version.doubleValue == 1,
              let list = dict["variants"] as? [Any]
        else { return [] }
        return list.prefix(maxVariants)
            .compactMap { $0 as? [String: Any] }
            .map(normalize)
    }

    /// 入列严格面（与 core
    /// block_declaration_valid 同判）：version=1、
    /// variants 1..=16 且逐条为对象。
    static func declarationValid(raw: Any?) -> Bool {
        guard let dict = raw as? [String: Any],
              let list = dict["variants"] as? [Any],
              !list.isEmpty,
              list.count <= maxVariants,
              list.allSatisfy({
                  $0 is [String: Any]
              })
        else { return false }
        return !variants(raw: raw).isEmpty
    }

    private static func pick(
        _ v: [String: Any], _ key: String,
        _ allowed: [String], _ fallback: String
    ) -> String {
        guard let s = v[key] as? String,
              allowed.contains(s)
        else { return fallback }
        return s
    }

    /// 变体归一单点：未知令牌逐字段回缺省。
    static func normalize(
        _ v: [String: Any]
    ) -> BlockLayoutTokens {
        var out = BlockLayoutTokens()
        out.calloutTone = pick(v, "calloutTone",
            ["soft", "vivid", "neutral"],
            out.calloutTone)
        out.todoMarker = pick(v, "todoMarker",
            ["circle", "square", "diamond"],
            out.todoMarker)
        out.quoteEdge = pick(v, "quoteEdge",
            ["mark", "bar", "none"], out.quoteEdge)
        out.codeSurface = pick(v, "codeSurface",
            ["subtle", "contrast", "tinted"],
            out.codeSurface)
        out.tableDensity = pick(v, "tableDensity",
            ["compact", "regular", "roomy"],
            out.tableDensity)
        if let apply = v["apply"] as? [String: Any] {
            out.blockTypes =
                (apply["blockTypes"] as? [Any])?
                    .compactMap { $0 as? String }
                    .filter { !$0.isEmpty } ?? []
        }
        return out
    }

    /// 逐块型解析：首个 apply 命中的变体；
    /// 无命中回默认令牌。
    static func resolve(
        variants: [BlockLayoutTokens],
        blockType: String
    ) -> BlockLayoutTokens {
        variants.first {
            $0.matches(blockType: blockType)
        } ?? .fallback
    }

    static func resolveSet(
        raw: Any?
    ) -> BlockStyleSet {
        let vs = variants(raw: raw)
        return BlockStyleSet(
            callout: resolve(variants: vs,
                             blockType: "callout"),
            todo: resolve(variants: vs,
                          blockType: "todo"),
            quote: resolve(variants: vs,
                           blockType: "quote"),
            codeBlock: resolve(variants: vs,
                               blockType: "codeBlock"),
            table: resolve(variants: vs,
                           blockType: "table"))
    }
}

enum BlockStyleSelection {
    /// 持久化键单源（双端同字面，见文件头）。
    static let key =
        "moment.blockStyle.selectedPluginId.v1"

    /// 生效件单点：只认选择键所指且已装、
    /// 启用、声明有效的件；仅安装不生效。
    /// 纯派生不写回：停用回落、重新启用恢复。
    static func effectiveInstalled(
        selected: String?,
        installed: [BridgePluginInstalled]
    ) -> BridgePluginInstalled? {
        guard let selected, !selected.isEmpty,
              let hit = installed.first(
                  where: { $0.id == selected }),
              hit.enabled,
              BlockLayoutSchema.declarationValid(
                  raw: hit.package.manifest
                      .blockLayoutRaw)
        else { return nil }
        return hit
    }
}

/// 块样式选择与令牌缓存单源：选择/已装集
/// 变化时重派生五型令牌集，编辑热路径只读
/// `tokens`（零解析、零 manifest 访问）。
final class BlockStyleStore: ObservableObject {
    static let shared = BlockStyleStore()
    @Published private(set) var selectedId: String?
    @Published private(set) var tokens:
        BlockStyleSet = .fallback
    private var cancellable: AnyCancellable?

    private init() {
        let raw = UserDefaults.standard
            .string(forKey: BlockStyleSelection.key)
        selectedId = (raw?.isEmpty == false)
            ? raw : nil
        refresh(installed:
            BridgePluginStore.shared.installed)
        cancellable = BridgePluginStore.shared
            .$installed
            .receive(on: DispatchQueue.main)
            .sink { [weak self] installed in
                self?.refresh(installed: installed)
            }
    }

    func select(_ id: String?,
                src: String = "block-style-detail") {
        selectedId = id
        if let id {
            UserDefaults.standard.set(
                id, forKey: BlockStyleSelection.key)
        } else {
            UserDefaults.standard.removeObject(
                forKey: BlockStyleSelection.key)
        }
        DiagLog.shared.log(.trace,
            "SET block-style select="
            + (id ?? "default")
            + " src=\(src)")
        refresh(installed:
            BridgePluginStore.shared.installed)
    }

    private func refresh(
        installed: [BridgePluginInstalled]
    ) {
        let hit = BlockStyleSelection
            .effectiveInstalled(
                selected: selectedId,
                installed: installed)
        let next = hit.map {
            BlockLayoutSchema.resolveSet(
                raw: $0.package.manifest
                    .blockLayoutRaw)
        } ?? .fallback
        if next != tokens { tokens = next }
    }

    /// 已装块样式插件选项（声明有效才入列；
    /// 停用件仍列出看得见回落原因）。
    static func options(
        installed: [BridgePluginInstalled]
    ) -> [BridgePluginInstalled] {
        installed.filter {
            BlockLayoutSchema.declarationValid(
                raw: $0.package.manifest
                    .blockLayoutRaw)
        }
    }
}

/// 块样式插件详情宿主注入段：仅已装且
/// manifest.blockLayout 声明有效时呈现；
/// 五型样本行认本件声明令牌预览，「设为
/// 当前样式」写选择键、恢复默认清键，
/// 生效派生认 BlockStyleSelection（停用
/// 不可选、已选停用回落默认并提示）。
struct BlockStyleDetailSection: View {
    let pluginId: String
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var pluginStore =
        BridgePluginStore.shared
    @ObservedObject private var styleStore =
        BlockStyleStore.shared
    @ObservedObject private var fontHub = FontHub.shared

    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }

    private var item: BridgePluginInstalled? {
        pluginStore.installed.first {
            $0.id == pluginId
        }
    }
    private var options: [BridgePluginInstalled] {
        BlockStyleStore.options(
            installed: pluginStore.installed)
    }
    private var effectiveId: String? {
        BlockStyleSelection.effectiveInstalled(
            selected: styleStore.selectedId,
            installed: pluginStore.installed)?.id
    }
    private var isCurrent: Bool {
        effectiveId == pluginId
    }
    private var isSelected: Bool {
        styleStore.selectedId == pluginId
    }
    private var enabled: Bool {
        item?.enabled ?? false
    }
    private var fallenBack: Bool {
        isSelected && effectiveId == nil
    }
    private var statusText: String {
        if isCurrent {
            return Lang.t("bridge.card_style_current")
        }
        return Lang.t(enabled
            ? "bridge.card_style_not_current"
            : "bridge.card_style_disabled")
    }
    private var statusColor: Color {
        if isCurrent { return T.success }
        return enabled ? T.textSecondary : T.warning
    }
    private var currentName: String {
        options.first { $0.id == effectiveId }?
            .package.manifest.name
            ?? Lang.t("bridge.card_style_default")
    }
    private var preview: BlockStyleSet {
        BlockLayoutSchema.resolveSet(
            raw: item?.package.manifest
                .blockLayoutRaw)
    }

    var body: some View {
        if let item,
           BlockLayoutSchema.declarationValid(
               raw: item.package.manifest
                   .blockLayoutRaw) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName:
                        Icons.paintpalette)
                        .iconToken(.row,
                                   color: T.iconCreate)
                    Text(Lang.t(
                        "bridge.block_style_title"))
                        .font(FontFactory.font(
                            size: f16, weight: .bold))
                        .foregroundStyle(T.textMain)
                    Spacer()
                    BridgeCapsule(text: statusText,
                                  color: statusColor)
                }
                previewRows
                if fallenBack {
                    hint("bridge.card_style_fallback")
                } else if !enabled {
                    hint(
                        "bridge.card_style_enable_to_select")
                }
                if !isCurrent {
                    Text(Lang.tf(
                        "bridge.card_style_current_is",
                        ["name": currentName]))
                        .font(FontFactory.font(
                            size: f12,
                            weight: .regular))
                        .foregroundStyle(
                            T.textSecondary)
                }
                HStack(spacing: 12) {
                    Button {
                        styleStore.select(pluginId)
                    } label: {
                        HStack(spacing: 6) {
                            if isCurrent {
                                Image(systemName:
                                    Icons.checkmark)
                            }
                            Text(Lang.t(
                                "bridge.card_style_set_current"))
                        }
                        .font(FontFactory.font(
                            size: f14, weight: .bold))
                        .foregroundStyle(isCurrent || !enabled
                            ? T.glassLabelAccent
                            : T.onAccent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(isCurrent || !enabled
                            ? T.fillAccent18
                            : T.switchOn,
                                    in: Capsule())
                    }
                    .buttonStyle(PluginPressStyle(
                        radius: Radius.pill))
                    .disabled(isCurrent || !enabled)
                    .accessibilityIdentifier(
                        "moment.block-style.set-current")
                    if isSelected {
                        Button {
                            styleStore.select(nil)
                        } label: {
                            Text(Lang.t(
                                "bridge.card_style_restore_default"))
                                .font(FontFactory.font(
                                    size: f14,
                                    weight: .bold))
                                .foregroundStyle(
                                    T.textMain)
                                .frame(
                                    maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    T.cardBg,
                                    in: Capsule())
                                .overlay(Capsule()
                                    .stroke(T.borderSoft,
                                            lineWidth: 1))
                        }
                        .buttonStyle(PluginPressStyle(
                            radius: Radius.pill))
                        .accessibilityIdentifier(
                            "moment.block-style.restore-default")
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .glassCard(radius: Radius.panel)
        }
    }

    /// 五型样本行：认本件声明令牌（非生效
    /// 令牌），点选前可见效果。
    private var previewRows: some View {
        let p = preview
        return VStack(alignment: .leading,
                      spacing: 8) {
            Text(Lang.t("callout.note"))
                .font(FontFactory.font(
                    size: f14, weight: .bold))
                .foregroundStyle(T.textMain)
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
                .background(
                    T.mdFaceCalloutBg(
                        "note",
                        tone: p.callout.calloutTone),
                    in: RoundedRectangle(
                        cornerRadius: T.mdFaceRadius))
            HStack(spacing: 8) {
                Image(systemName: TodoGeom.symbol(
                    checked: true,
                    marker: p.todo.todoMarker))
                    .foregroundStyle(T.checkChecked)
                Image(systemName: TodoGeom.symbol(
                    checked: false,
                    marker: p.todo.todoMarker))
                    .foregroundStyle(T.checkBorder)
                Text("Todo")
                    .font(FontFactory.font(
                        size: f14, weight: .regular))
                    .foregroundStyle(T.textMain)
            }
            HStack(spacing: 8) {
                if p.quote.quoteEdge == "bar" {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(T.mdFaceQuoteMark)
                        .frame(width: 3, height: 20)
                } else if p.quote.quoteEdge
                            == "mark" {
                    MdQuoteMark()
                }
                Text("Quote")
                    .font(FontFactory.font(
                        size: f14, weight: .regular))
                    .foregroundStyle(T.textMain)
            }
            Text("let style = true")
                .font(.system(size: f14,
                              design: .monospaced))
                .foregroundStyle(T.textMain)
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
                .background(
                    T.mdFaceCodeBg(
                        surface: p.codeBlock
                            .codeSurface),
                    in: RoundedRectangle(
                        cornerRadius: T.mdFaceRadius))
            HStack(spacing: 0) {
                ForEach(0..<3, id: \.self) { _ in
                    Text("Cell")
                        .font(FontFactory.font(
                            size: f12,
                            weight: .regular))
                        .foregroundStyle(T.textMain)
                        .padding(.horizontal,
                            T.mdTableCellPadH(
                                density: p.table
                                    .tableDensity))
                        .padding(.vertical,
                            T.mdTableCellPadV(
                                density: p.table
                                    .tableDensity))
                }
            }
        }
    }

    private func hint(_ key: String) -> some View {
        Text(Lang.t(key))
            .font(FontFactory.font(
                size: f12, weight: .regular))
            .foregroundStyle(T.warning)
    }
}

extension BridgePluginSectionView {
    /// 块样式详情段（窄/宽档同注入右栏，
    /// 不入横屏对比左列）。
    @ViewBuilder
    func blockStyleDetailSectionView(
        _ target: DetailTarget
    ) -> some View {
        if case .installed(let pid) = target {
            BlockStyleDetailSection(pluginId: pid)
        }
    }
}

// ── 图标包选择核心与详情段（iconPack v1）──
// 契约真源 docs/ICON-PACK.md：manifest.iconPack
// 纯数据声明按语义槽位替换 SF Symbol+tint 档，
// 宿主渲染、不收 SVG；锁/权限/危险面不设槽位
// 且危险字形禁冒充普通槽位。选择存宿主设置、
// 不写笔记数据，无选择/停用/卸载/坏声明回默认
// 符号。符号替换认 Icons 单源（30 槽常量改认
// 本文件生效派生），tint 档认 SlotIcon 与详情
// 预览渲染；其余面颜色恒宿主语义色。
// 选择键双端同字面单源：Web plugin-host/
// icon-pack.js SELECTION_KEY 逐字同值，改键须
// 双端同改并过 [456] 锁。
import CoreFoundation
import Foundation
import SwiftUI
import UIKit

/// 一槽声明（symbol 必填、tint 可选；tint
/// 缺席 = 不改宿主语义色）。
struct IconPackSlot: Equatable {
    let symbol: String
    var tint: String? = nil
}

/// manifest.iconPack 声明（宽容降级：版本不符/
/// 结构坏回 nil = 默认图标，未知/禁替换槽逐槽
/// 丢弃、危险字形丢弃、坏 tint 回不改色，永不
/// 拒包不白屏；工具严格面认 sign-plugin）。
struct IconPackDeclaration: Equatable {
    let slots: [String: IconPackSlot]

    /// 30 语义槽位与宿主默认符号单源（Web
    /// icon-pack.js / icon_pack.rs 同表，[456]
    /// 锁对账）。锁/权限/危险不在此表。
    static let defaults: [(String, String)] = [
        ("search", "magnifyingglass"),
        ("pin", "pin"),
        ("unpin", "pin.slash"),
        ("edit", "pencil"),
        ("share", "square.and.arrow.up"),
        ("import", "square.and.arrow.down"),
        ("photo", "photo"),
        ("gallery", "photo.on.rectangle.angled"),
        ("camera", "camera"),
        ("music", "music.note"),
        ("video", "play.rectangle"),
        ("link", "link"),
        ("attach", "paperclip"),
        ("note", "note.text"),
        ("tag", "number"),
        ("calendar", "calendar"),
        ("bell", "bell"),
        ("globe", "globe"),
        ("palette", "paintpalette"),
        ("plugin", "puzzlepiece.extension.fill"),
        ("guide", "lightbulb"),
        ("backup", "archivebox"),
        ("weather", "cloud.sun"),
        ("columns", "rectangle.split.2x1"),
        ("checklist", "checklist"),
        ("quote", "quote.opening"),
        ("table", "tablecells"),
        ("formula", "function"),
        ("undo", "arrow.uturn.backward"),
        ("redo", "arrow.uturn.forward"),
    ]
    static let slotNames: Set<String> =
        Set(defaults.map { $0.0 })
    static let tints: Set<String> = [
        "ops", "diag", "create", "connector",
        "neutral",
    ]
    /// 锁/权限/危险字形前缀（整名或点分段
    /// 前缀命中即丢弃，工具同表严拒）。
    static let forbiddenSymbolPrefixes = [
        "lock", "trash", "exclamationmark",
        "xmark.octagon", "shield", "faceid",
        "touchid",
    ]

    static func defaultSymbol(_ slot: String)
        -> String {
        defaults.first { $0.0 == slot }?.1 ?? ""
    }

    /// SF Symbol 名形态：小写字母起、段以点
    /// 分隔、段内小写字母/数字、全长 ≤64，
    /// 且非禁替换字形（SVG/路径/大写恒拒）。
    static func symbolOk(_ s: String) -> Bool {
        guard s.count <= 64, let first = s.first,
              first.isLowercase, first.isLetter
        else { return false }
        let parts = s.split(
            separator: ".", omittingEmptySubsequences: false)
        guard parts.allSatisfy({ part in
            !part.isEmpty && part.allSatisfy({
                ($0.isLowercase && $0.isLetter)
                    || $0.isNumber
            })
        }) else { return false }
        return !forbiddenSymbolPrefixes.contains {
            s == $0 || s.hasPrefix($0 + ".")
        }
    }

    static func parse(raw: Any?)
        -> IconPackDeclaration? {
        guard let dict = raw as? [String: Any],
              let version = dict["version"]
                  as? NSNumber,
              CFGetTypeID(version as CFTypeRef)
                  != CFBooleanGetTypeID(),
              version.doubleValue == 1,
              let rawSlots = dict["slots"]
                  as? [String: Any]
        else { return nil }
        var out: [String: IconPackSlot] = [:]
        for (key, value) in rawSlots {
            guard slotNames.contains(key),
                  let slot = value as? [String: Any],
                  let symbol = slot["symbol"]
                      as? String,
                  symbolOk(symbol)
            else { continue }
            let tint = slot["tint"] as? String
            out[key] = IconPackSlot(
                symbol: symbol,
                tint: tint.flatMap {
                    tints.contains($0) ? $0 : nil
                })
        }
        return out.isEmpty
            ? nil : IconPackDeclaration(slots: out)
    }

    /// 原始声明规范 JSON 哈希（iconP 签名段，
    /// 认 cardLayout 同式规范化；缺席回 nil）。
    /// 签名绑定全量原文含未知字段。
    static func packHash(raw: Any?) -> String? {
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
}

/// 一个可选图标包（默认图标不入此表）。
/// enabled=false 仍入表（详情段看得见回落
/// 原因），但不可选、生效派生恒跳过。
struct IconPackOption: Equatable, Identifiable {
    let id: String
    let name: String
    let enabled: Bool
    let declaration: IconPackDeclaration
}

enum IconPackSelection {
    /// 持久化键单源（双端同字面，见文件头）。
    static let key =
        "moment.iconPack.selectedPluginId.v1"

    /// 生效图标包单点：只认选择键所指且已装、
    /// 启用、声明有效的件；仅安装不生效。选择
    /// 为空/已卸载/已停用/声明失效恒回 nil
    /// （默认图标）。纯派生不写回存储：停用
    /// 回落、重新启用自动恢复所选。
    static func effectiveOption(
        selected: String?,
        options: [IconPackOption]
    ) -> IconPackOption? {
        guard let selected, !selected.isEmpty,
              let hit = options.first(
                  where: { $0.id == selected }),
              hit.enabled
        else { return nil }
        return hit
    }

    static func effectiveId(
        selected: String?,
        options: [IconPackOption]
    ) -> String? {
        effectiveOption(selected: selected,
                        options: options)?.id
    }

    /// 选择在位但未生效（停用/卸载）= 回落
    /// 提示态；未选择不提示。
    static func isFallenBack(
        selected: String?,
        options: [IconPackOption]
    ) -> Bool {
        guard let selected, !selected.isEmpty
        else { return false }
        return effectiveId(selected: selected,
                           options: options) == nil
    }
}

/// 图标包选择存储与生效快照单源：键认
/// IconPackSelection.key，值 = 插件 id，缺席
/// = 默认图标。生效声明快照在选择变更与已装
/// 集 reload（装/卸/启停同经 reload 单点）时
/// 重派生，Icons 槽位常量只读快照（锁保护，
/// 任意线程可读、不逐拍扫已装集）。
final class IconPackStore: ObservableObject {
    static let shared = IconPackStore()
    @Published private(set) var selectedId: String?

    private let lock = NSLock()
    private var effective: IconPackDeclaration?

    private init() {
        let raw = UserDefaults.standard
            .string(forKey: IconPackSelection.key)
        selectedId = (raw?.isEmpty == false)
            ? raw : nil
    }

    func select(_ id: String?,
                src: String = "icon-pack-detail") {
        selectedId = id
        if let id {
            UserDefaults.standard.set(
                id, forKey: IconPackSelection.key)
        } else {
            UserDefaults.standard.removeObject(
                forKey: IconPackSelection.key)
        }
        refresh(
            installed: BridgePluginStore
                .shared.installed)
        DiagLog.shared.log(.trace,
            "SET icon-pack select="
            + (id ?? "default")
            + " src=\(src)")
    }

    /// 已装图标包选项：只收声明 iconPack 且
    /// 结构有效的件（坏声明不入列、回默认）。
    static func options(
        installed: [BridgePluginInstalled]
    ) -> [IconPackOption] {
        installed.compactMap { item in
            guard let decl = IconPackDeclaration
                .parse(raw: item.package.manifest
                    .iconPackRaw)
            else { return nil }
            return IconPackOption(
                id: item.id,
                name: item.package.manifest.name,
                enabled: item.enabled,
                declaration: decl)
        }
    }

    /// 生效快照重派生（reload/选择变更单点）。
    func refresh(
        installed: [BridgePluginInstalled]
    ) {
        let hit = IconPackSelection
            .effectiveOption(
                selected: selectedId,
                options: Self.options(
                    installed: installed))
        lock.lock()
        effective = hit?.declaration
        lock.unlock()
    }

    /// 槽位生效声明（无生效包/未声明该槽回
    /// nil，消费面回默认符号与语义色）。
    func slot(_ name: String) -> IconPackSlot? {
        lock.lock()
        defer { lock.unlock() }
        return effective?.slots[name]
    }

    /// 槽位符号单点（Icons 30 槽常量同认）：
    /// 生效声明符号在系统不存在逐槽回落默认，
    /// 不显空白（未知 SF 名宽容降级）。
    func symbol(_ name: String) -> String {
        let fallback =
            IconPackDeclaration.defaultSymbol(name)
        guard let declared = slot(name)?.symbol,
              UIImage(systemName: declared) != nil
        else { return fallback }
        return declared
    }

    /// 槽位 tint 档色（未声明 tint 回 nil，
    /// 消费面认自身语义色；neutral 认次级色，
    /// 其余认 IconCategory 分类色单源）。
    func tintColor(_ name: String) -> Color? {
        guard let tint = slot(name)?.tint
        else { return nil }
        return tint == "neutral"
            ? T.textSecondary
            : IconCategory.color(tint)
    }
}

/// 槽位图标组件（tint 档宿主渲染面）：符号认
/// 生效声明、色认声明 tint 档（未声明认调用
/// 方语义色），字号/槽宽认 IconToken 档。
struct SlotIcon: View {
    let slot: String
    var token: IconToken = .row
    var color: Color = T.textSecondary
    @ObservedObject private var packStore =
        IconPackStore.shared

    var body: some View {
        Image(systemName: packStore.symbol(slot))
            .iconToken(
                token,
                color: packStore.tintColor(slot)
                    ?? color)
            .accessibilityHidden(true)
    }
}

/// 图标包插件详情宿主注入段：仅已装且
/// manifest.iconPack 声明有效时呈现（商店/
/// 待装无包原文不注入，未装不可选）。预览
/// 30 槽认本插件声明（未声明槽回默认符号、
/// tint 档宿主渲染）；「设为当前图标包」单选
/// 写选择键、恢复默认清键，停用不可选、已选
/// 停用回落默认并提示，重新启用恢复所选。
struct IconPackDetailSection: View {
    let pluginId: String
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var pluginStore =
        BridgePluginStore.shared
    @ObservedObject private var packStore =
        IconPackStore.shared
    @ObservedObject private var fontHub =
        FontHub.shared

    private var item: BridgePluginInstalled? {
        pluginStore.installed.first {
            $0.id == pluginId
        }
    }
    private var declaration:
        IconPackDeclaration? {
        guard let item else { return nil }
        return IconPackDeclaration.parse(
            raw: item.package.manifest.iconPackRaw)
    }
    private var options: [IconPackOption] {
        IconPackStore.options(
            installed: pluginStore.installed)
    }
    private var effectiveId: String? {
        IconPackSelection.effectiveId(
            selected: packStore.selectedId,
            options: options)
    }
    private var isCurrent: Bool {
        effectiveId == pluginId
    }
    private var isSelected: Bool {
        packStore.selectedId == pluginId
    }
    private var enabled: Bool {
        item?.enabled ?? false
    }
    private var fallenBack: Bool {
        isSelected && IconPackSelection
            .isFallenBack(
                selected: packStore.selectedId,
                options: options)
    }
    private var statusText: String {
        if isCurrent {
            return Lang.t("bridge.icon_pack_current")
        }
        return Lang.t(enabled
            ? "bridge.icon_pack_not_current"
            : "bridge.icon_pack_disabled")
    }
    private var statusColor: Color {
        if isCurrent { return T.success }
        return enabled ? T.textSecondary : T.warning
    }
    private var currentName: String {
        options.first { $0.id == effectiveId }?.name
            ?? Lang.t("bridge.icon_pack_default")
    }

    var body: some View {
        if let declaration {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: Icons.paintpalette)
                        .iconToken(
                            .row, color: T.iconCreate)
                    Text(Lang.t(
                        "bridge.icon_pack_title"))
                        .font(FontFactory.font(
                            size: FontFactory
                                .scaledSize(
                                    16, style: .callout),
                            weight: .bold))
                        .foregroundStyle(T.textMain)
                    Spacer()
                    BridgeCapsule(text: statusText,
                                  color: statusColor)
                }
                // 30 槽预览：声明符号+tint 档宿主
                // 渲染，未声明槽默认符号次级色；
                // 槽名小字明示语义（不露内部键
                // 以外信息，槽名即声明键）。
                LazyVGrid(columns: [
                    GridItem(.adaptive(minimum: 64),
                             spacing: 8),
                ], spacing: 8) {
                    ForEach(Array(
                        IconPackDeclaration.defaults
                            .enumerated()),
                        id: \.offset) { pair in
                        previewCell(
                            slot: pair.element.0,
                            fallback: pair.element.1,
                            declaration: declaration)
                    }
                }
                if fallenBack {
                    hint("bridge.icon_pack_fallback")
                } else if !enabled {
                    hint(
                        "bridge.icon_pack_enable_to_select")
                }
                if !isCurrent {
                    Text(Lang.tf(
                        "bridge.icon_pack_current_is",
                        ["name": currentName]))
                        .font(FontFactory.font(
                            size: FontFactory
                                .scaledSize(
                                    12, style: .caption1),
                            weight: .regular))
                        .foregroundStyle(
                            T.textSecondary)
                }
                HStack(spacing: 12) {
                    Button {
                        packStore.select(pluginId)
                    } label: {
                        HStack(spacing: 6) {
                            if isCurrent {
                                Image(systemName:
                                    Icons.checkmark)
                            }
                            Text(Lang.t(
                                "bridge.icon_pack_set_current"))
                        }
                        .font(FontFactory.font(
                            size: FontFactory
                                .scaledSize(
                                    14, style: .body),
                            weight: .bold))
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
                        "moment.icon-pack.set-current")
                    if isSelected {
                        Button {
                            packStore.select(nil)
                        } label: {
                            Text(Lang.t(
                                "bridge.icon_pack_restore_default"))
                                .font(FontFactory.font(
                                    size: FontFactory
                                        .scaledSize(
                                            14,
                                            style: .body),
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
                                    .stroke(
                                        T.borderSoft,
                                        lineWidth: 1))
                        }
                        .buttonStyle(PluginPressStyle(
                            radius: Radius.pill))
                        .accessibilityIdentifier(
                            "moment.icon-pack.restore-default")
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .glassCard(radius: Radius.panel)
        }
    }

    @ViewBuilder
    private func previewCell(
        slot: String, fallback: String,
        declaration: IconPackDeclaration
    ) -> some View {
        let declared = declaration.slots[slot]
        let symbol = declared.flatMap {
            UIImage(systemName: $0.symbol) != nil
                ? $0.symbol : nil
        } ?? fallback
        let color: Color = declared?.tint.map {
            $0 == "neutral"
                ? T.textSecondary
                : IconCategory.color($0)
        } ?? T.textSecondary
        VStack(spacing: 4) {
            Image(systemName: symbol)
                .iconToken(.row, color: color)
            Text(slot)
                .font(FontFactory.font(
                    size: FontFactory.scaledSize(
                        10, style: .caption2),
                    weight: .regular))
                .foregroundStyle(T.textSecondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .background(
            T.cardBg.opacity(0.5),
            in: RoundedRectangle(
                cornerRadius: Radius.cardS))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(slot)
    }

    private func hint(_ key: String) -> some View {
        Text(Lang.t(key))
            .font(FontFactory.font(
                size: FontFactory.scaledSize(
                    12, style: .caption1),
                weight: .regular))
            .foregroundStyle(T.warning)
    }
}

/// 详情面图标包段派生（同卡片样式段口径：
/// 仅已装呈现，声明无效段内自隐）。
extension BridgePluginSectionView {
    @ViewBuilder
    func iconPackDetailSectionView(
        _ target: DetailTarget
    ) -> some View {
        if case .installed(let pid) = target {
            IconPackDetailSection(pluginId: pid)
        }
    }
}

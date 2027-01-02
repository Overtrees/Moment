// ── 插件详情/模型增强参数面骨架声明表
// （骨架三期，skeletonVersion=1，双端同键
// 同序）：app 内置表驱动渲染顺序，宿主仍判
// 段显隐（无声明段不呈行等现行行为不变），
// 安全面（uninstall/confirm/ai-grant 标记）
// 不随表迁移。未知段键跳过并留 Diag 决策
// 行 src=skeleton（logOnce 同键首行，防
// SwiftUI body 重演刷屏；异常必记不吞）。

import SwiftUI

/// 详情动作面模式：已装/商店/待装确认。
enum BridgePluginDetailMode: String {
    case installed, store, pending
}

/// 骨架子段声明（advanced 子段带
/// collapsible 与标题 labelKey）。
struct BridgePluginSkeletonSubsection:
    Identifiable {
    let key: String
    let collapsible: Bool
    let labelKey: String?
    let children: [BridgePluginSkeletonSubsection]
    var id: String { key }

    init(
        key: String,
        collapsible: Bool = false,
        labelKey: String? = nil,
        children: [BridgePluginSkeletonSubsection]
            = []
    ) {
        self.key = key
        self.collapsible = collapsible
        self.labelKey = labelKey
        self.children = children
    }
}

/// 骨架段声明（actions 子段按模式分表，
/// 序即渲染序）。
struct BridgePluginSkeletonSection: Identifiable {
    /// 弹窗双列归栏（方案 A，2026-12-28
    /// 用户定版）：宽档左头部·权限、右
    /// 配置·高级·动作栏；窄档单列序不变。
    enum Column: String {
        case left, right
    }
    let key: String
    let column: Column
    /// 模式别归栏（2026-12-29 横屏详情根
    /// 治）：归栏认该模式滚动面实际内容——
    /// 商店/待装动作全入粘性底栏、右栏滚动
    /// 面为空，权限段改入右栏与头部双列分
    /// 布；已装右栏有配置·高级，权限留左。
    /// 无别归的模式认 column 本值。
    let columnByMode:
        [BridgePluginDetailMode: Column]
    let subsectionsByMode:
        [BridgePluginDetailMode:
            [BridgePluginSkeletonSubsection]]
    var id: String { key }

    init(
        key: String,
        column: Column = .left,
        columnByMode:
            [BridgePluginDetailMode: Column] = [:],
        subsectionsByMode:
            [BridgePluginDetailMode:
                [BridgePluginSkeletonSubsection]] = [:]
    ) {
        self.key = key
        self.column = column
        self.columnByMode = columnByMode
        self.subsectionsByMode = subsectionsByMode
    }

    func column(
        for mode: BridgePluginDetailMode
    ) -> Column {
        columnByMode[mode] ?? column
    }
}

/// 头部键值行声明（labelKey + 值来源枚举，
/// 值仍宿主 DetailData 供给）。
struct BridgePluginSkeletonHeaderRow: Identifiable {
    enum ValueSource: String {
        case version, author
    }
    let key: String
    let labelKey: String
    let valueSource: ValueSource
    var id: String { key }
}

/// 模型增强参数行声明（行型复用骨架原语
/// 名；modeSwitch 逐 mode 展开）。
struct BridgePluginSkeletonCapabilityRow:
    Identifiable {
    enum RowKind: String {
        case note, keyValue
        case toggle = "switch"
        case stepper, statusRow
    }
    let key: String
    let kind: RowKind
    let expandsPerMode: Bool
    var id: String { key }

    init(
        key: String, kind: RowKind,
        expandsPerMode: Bool = false
    ) {
        self.key = key
        self.kind = kind
        self.expandsPerMode = expandsPerMode
    }
}

/// 商店/已安装列表行徽章声明（骨架尾项
/// rowBadges）：条件枚举宿主判定（已装/
/// 可更新真值不外放），声明只管键序/
/// 标签键/色调/行型；首个条件命中即呈，
/// 新状态徽章只加一行声明不改行代码。
struct BridgePluginSkeletonRowBadge:
    Identifiable {
    enum Surface: String {
        case store, installed
    }
    enum Condition: String {
        case notInstalled, updatable, installed
    }
    enum Tone: String {
        case accent, success
    }
    enum Kind: String {
        case action, capsule
    }
    let key: String
    let surface: Surface
    let condition: Condition
    let labelKey: String
    let tone: Tone
    let kind: Kind
    var id: String { key }
}

enum BridgePluginSkeleton {
    static let skeletonVersion = 1

    /// 详情段序：header/permissions/actions；
    /// actions 已装子段 enableConfig/
    /// advanced/actionBar（运行/卸载同行
    /// 页尾动作行随滚动），商店 primary，
    /// 待装 confirm；advanced 子段 commands/
    /// ai/triggers/net 皆 collapsible。
    static let detailSections:
        [BridgePluginSkeletonSection] = [
        .init(key: "header"),
        .init(key: "permissions",
              columnByMode: [
                .store: .right,
                .pending: .right,
              ]),
        .init(key: "actions", column: .right,
              subsectionsByMode: [
            .installed: [
                .init(key: "enableConfig"),
                .init(key: "advanced", children: [
                    .init(key: "commands",
                          collapsible: true,
                          labelKey:
                            "bridge.plugin_commands"),
                    .init(key: "ai",
                          collapsible: true,
                          labelKey:
                            "bridge.plugin_ai_title"),
                    .init(key: "triggers",
                          collapsible: true,
                          labelKey:
                            "bridge.plugin_trigger_title"),
                    .init(key: "net",
                          collapsible: true,
                          labelKey:
                            "bridge.plugin_net_title"),
                ]),
                .init(key: "actionBar"),
            ],
            .store: [
                .init(key: "primary"),
            ],
            .pending: [
                .init(key: "confirm"),
            ],
        ]),
    ]

    /// 头部键值行序：version/author。
    static let headerRows:
        [BridgePluginSkeletonHeaderRow] = [
        .init(key: "version",
              labelKey: "bridge.plugin_version",
              valueSource: .version),
        .init(key: "author",
              labelKey: "bridge.plugin_author",
              valueSource: .author),
    ]

    /// 模型增强参数行序：note/target/
    /// modeSwitch（逐 mode 展开）/dailyLimit/
    /// usage。
    static let capabilityRows:
        [BridgePluginSkeletonCapabilityRow] = [
        .init(key: "note", kind: .note),
        .init(key: "target", kind: .keyValue),
        .init(key: "modeSwitch", kind: .toggle,
              expandsPerMode: true),
        .init(key: "dailyLimit", kind: .stepper),
        .init(key: "usage", kind: .statusRow),
    ]

    /// 行徽章表：商店行未装=安装动作、
    /// 已装可更新=可更新胶囊、已装=详情
    /// 胶囊（更新执行只在已安装组，商店
    /// 不留第二执行入口）；已安装行可更新
    /// 胶囊带版本号标签。序即命中优先序。
    static let rowBadges:
        [BridgePluginSkeletonRowBadge] = [
        .init(key: "storeInstall", surface: .store,
              condition: .notInstalled,
              labelKey: "bridge.plugin_index_install",
              tone: .accent, kind: .action),
        .init(key: "storeUpdatable",
              surface: .store,
              condition: .updatable,
              labelKey: "bridge.plugin_badge_updatable",
              tone: .accent, kind: .capsule),
        .init(key: "storeDetail", surface: .store,
              condition: .installed,
              labelKey: "bridge.plugin_detail",
              tone: .success, kind: .capsule),
        .init(key: "installedUpdatable",
              surface: .installed,
              condition: .updatable,
              labelKey:
                "bridge.plugin_index_update_available",
              tone: .accent, kind: .capsule),
    ]

    /// 行徽章解析单点：宿主给已装/可更新
    /// 真值，认表首个同面条件命中；无命中
    /// 返回 nil（行尾不呈徽章，降级不崩）。
    static func rowBadge(
        surface: BridgePluginSkeletonRowBadge.Surface,
        installed: Bool, updatable: Bool
    ) -> BridgePluginSkeletonRowBadge? {
        rowBadges.first {
            $0.surface == surface
                && (($0.condition == .notInstalled
                        && !installed)
                    || ($0.condition == .updatable
                        && installed && updatable)
                    || ($0.condition == .installed
                        && installed))
        }
    }

    /// actions 段某模式子段表（单源派生，
    /// 不另存第二份序）。
    static func actionSubsections(
        for mode: BridgePluginDetailMode
    ) -> [BridgePluginSkeletonSubsection] {
        detailSections
            .first { $0.key == "actions" }?
            .subsectionsByMode[mode] ?? []
    }

    /// 某栏滚动段单点（2026-12-29 横屏双
    /// 列根治）：认模式归栏过滤，actions
    /// 段分面渲染（底栏/右栏动作）不入滚
    /// 动栏。归栏逻辑归骨架单源，详情面
    /// 只认左右栏调用渲染。
    static func detailColumnSections(
        _ column: BridgePluginSkeletonSection.Column,
        mode: BridgePluginDetailMode
    ) -> [BridgePluginSkeletonSection] {
        detailSections.filter {
            $0.key != "actions"
                && $0.column(for: mode) == column
        }
    }

    /// advanced 子段表（已装子段单源派生）。
    static var advancedSubsections:
        [BridgePluginSkeletonSubsection] {
        actionSubsections(for: .installed)
            .first { $0.key == "advanced" }?
            .children ?? []
    }

    /// 未知段/行键降级：跳过渲染并留决策行
    /// （分叉点记行，带键/面/版本真值）。
    static func noteUnknownSection(
        _ key: String, surface: String
    ) {
        DiagLog.shared.logOnce(
            "skeleton-unknown-\(surface)-\(key)",
            .warn,
            "SKELETON unknown_section key=\(key) "
                + "surface=\(surface) "
                + "version=\(skeletonVersion) "
                + "src=skeleton")
    }
}

// ── preview 非天气源解释器（2027-01-02
// 线3）：recent/pinned/todo 认小组件内容
// 快照（App Group，主 App 发布、此处只
// 读）渲染，锁定篇发布面已排除不露标题、
// 权限不新增、勾选态只呈现不触发。版式
// list/hero/compact 与 widget 声明同名
// 同义，widgetMedium 非天气降级 list；
// 无数据认空态（声明 empty 优先、缺省认
// 快照空态文案），快照缺失回空态不崩。
extension PluginPreviewCard {
    private var noteSnapshot: WidgetContentSnapshot {
        WidgetSnapshotStore.read(
            WidgetContentSnapshot
                .snapshotKey(decl.source))
            .map { WidgetContentSnapshot.decode(
                $0, kind: decl.source) }
            ?? .fallback(decl.source)
    }
    private func noteHas(_ field: String) -> Bool {
        decl.fields.contains(field)
    }
    @ViewBuilder
    private func noteRow(
        _ row: WidgetRow
    ) -> some View {
        HStack(alignment: .firstTextBaseline,
               spacing: 8) {
            if noteHas("checked") {
                Image(systemName: row.checked
                    ? "checkmark.circle.fill"
                    : "circle")
                    .font(FontFactory.font(
                        size: FontFactory.scaledSize(
                            15, style: .callout),
                        weight: .regular))
                    .foregroundStyle(row.checked
                        ? T.accentFg
                        : T.textSecondary)
            }
            VStack(alignment: .leading,
                   spacing: 2) {
                if noteHas("title") {
                    Text(row.title)
                        .font(FontFactory.font(
                            size: FontFactory
                                .scaledSize(
                                    15,
                                    style: .callout),
                            weight: .semibold))
                        .foregroundStyle(
                            row.checked
                                ? T.textSecondary
                                : T.textMain)
                        .strikethrough(row.checked)
                        .lineLimit(1)
                }
                if noteHas("excerpt"),
                   !row.excerpt.isEmpty {
                    Text(row.excerpt)
                        .font(FontFactory.font(
                            size: FontFactory
                                .scaledSize(
                                    12,
                                    style: .caption1),
                            weight: .regular))
                        .foregroundStyle(
                            T.textSecondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 8)
            if noteHas("detail"),
               !row.detail.isEmpty {
                Text(row.detail)
                    .font(FontFactory.font(
                        size: FontFactory.scaledSize(
                            12, style: .caption1),
                        weight: .regular))
                    .foregroundStyle(T.textSecondary)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 5)
    }
    @ViewBuilder
    private func noteHead(
        _ snap: WidgetContentSnapshot
    ) -> some View {
        HStack(spacing: 8) {
            Text(snap.heading.isEmpty
                ? Lang.t("bridge.widget_"
                    + decl.source)
                : snap.heading)
                .font(FontFactory.font(
                    size: FontFactory.scaledSize(
                        12, style: .caption1),
                    weight: .semibold))
                .foregroundStyle(T.textSecondary)
            Spacer(minLength: 0)
            if noteHas("count"),
               !snap.countLabel.isEmpty {
                Text(snap.countLabel)
                    .font(FontFactory.font(
                        size: FontFactory.scaledSize(
                            12, style: .caption1),
                        weight: .semibold))
                    .foregroundStyle(T.textSecondary)
                    .lineLimit(1)
            }
        }
    }
    var notePreviewBody: some View {
        let snap = noteSnapshot
        return VStack(alignment: .leading,
                      spacing: 8) {
            if snap.rows.isEmpty {
                noteHead(snap)
                Text(decl.emptyExplicit
                    || snap.emptyText.isEmpty
                    ? Lang.t(decl.emptyKey)
                    : snap.emptyText)
                    .font(FontFactory.font(
                        size: FontFactory.scaledSize(
                            16, style: .callout),
                        weight: .bold))
                    .foregroundStyle(T.textSecondary)
            } else if decl.layout == "hero" {
                noteHead(snap)
                if noteHas("title") {
                    Text(snap.rows[0].title)
                        .font(FontFactory.font(
                            size: FontFactory
                                .scaledSize(
                                    22, style: .title2),
                            weight: .bold))
                        .foregroundStyle(T.textMain)
                        .lineLimit(2)
                }
                if noteHas("excerpt"),
                   !snap.rows[0].excerpt.isEmpty {
                    Text(snap.rows[0].excerpt)
                        .font(FontFactory.font(
                            size: FontFactory
                                .scaledSize(
                                    12,
                                    style: .caption1),
                            weight: .regular))
                        .foregroundStyle(
                            T.textSecondary)
                        .lineLimit(2)
                }
                ForEach(Array(snap.rows
                    .dropFirst().prefix(3)
                    .enumerated()),
                        id: \.offset) { _, row in
                    noteRow(row)
                }
            } else if decl.layout == "compact"
                || decl.layout == "inline" {
                noteRow(snap.rows[0])
                if noteHas("count"),
                   !snap.countLabel.isEmpty {
                    Text(snap.countLabel)
                        .font(FontFactory.font(
                            size: FontFactory
                                .scaledSize(
                                    12,
                                    style: .caption1),
                            weight: .semibold))
                        .foregroundStyle(
                            T.textSecondary)
                }
            } else if decl.layout == "stacked" {
                noteHead(snap)
                noteRow(snap.rows[0])
            } else {
                // list（widgetMedium 降级同此）。
                noteHead(snap)
                ForEach(Array(snap.rows.prefix(5)
                    .enumerated()),
                        id: \.offset) { _, row in
                    noteRow(row)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity,
               alignment: .leading)
        .background(T.cardBg, in: RoundedRectangle(
            cornerRadius: Radius.panel,
            style: .continuous))
        .overlay(RoundedRectangle(
            cornerRadius: Radius.panel,
            style: .continuous)
            .strokeBorder(T.glassBorder,
                          lineWidth: 0.5))
        .accessibilityElement(children: .combine)
    }
}

// ── 插件详情/模型增强参数面骨架声明表
// （骨架三期，skeletonVersion=1，双端同键
// 同序）：app 内置表驱动渲染顺序，宿主仍判
// 段显隐（无声明段不呈行等现行行为不变），
// 安全面（uninstall/confirm/ai-grant 标记）
// 不随表迁移。未知段键跳过并留 Diag 决策
// 行 src=skeleton（logOnce 同键首行，防
// SwiftUI body 重演刷屏；异常必记不吞）。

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
    let key: String
    let subsectionsByMode:
        [BridgePluginDetailMode:
            [BridgePluginSkeletonSubsection]]
    var id: String { key }

    init(
        key: String,
        subsectionsByMode:
            [BridgePluginDetailMode:
                [BridgePluginSkeletonSubsection]] = [:]
    ) {
        self.key = key
        self.subsectionsByMode = subsectionsByMode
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

enum BridgePluginSkeleton {
    static let skeletonVersion = 1

    /// 详情段序：header/permissions/actions；
    /// actions 已装子段 enableConfig/run/
    /// advanced/uninstall，商店 primary，
    /// 待装 confirm；advanced 子段 commands/
    /// ai/triggers/net 皆 collapsible。
    static let detailSections:
        [BridgePluginSkeletonSection] = [
        .init(key: "header"),
        .init(key: "permissions"),
        .init(key: "actions", subsectionsByMode: [
            .installed: [
                .init(key: "enableConfig"),
                .init(key: "run"),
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
                .init(key: "uninstall"),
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

    /// actions 段某模式子段表（单源派生，
    /// 不另存第二份序）。
    static func actionSubsections(
        for mode: BridgePluginDetailMode
    ) -> [BridgePluginSkeletonSubsection] {
        detailSections
            .first { $0.key == "actions" }?
            .subsectionsByMode[mode] ?? []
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

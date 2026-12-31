// ── Moment 扩展脚本插件包：manifest/验签/存储 ──
// 阶段四（docs/MCP-BRIDGE-UPGRADE.md §2.2/§2.3）：单文件 .mplugin，头部 manifest 注释块逐工具声明（裁定 C），
// Ed25519 作者签名，宿主验签后才安装；未签名仅开发者模式可装且常驻标记。权限只收紧：声明校验认
// BridgeToolDeclaration（未知/测试专用/超配对 scope 三拒），运行时有效集 = 声明 ∩ 配对可调集 ∩ 桥总开关
// （宿主面 MomentBridgePluginHost）。
// 包格式（作者工具 bridge/plugins/sign-plugin.mjs 同口径，跨端契约）：
//   /* moment-plugin
//   {"id":"...","name":"...","version":"1.0.0","apiVersion":"1.0",
//    "tools":["notes_list"],"author":"...","publicKey":"<b64 32B>",
//    "signature":"<b64 64B>",
//    "config":[{"key":"api_key","type":"secret","label":"API Key","required":true}]}
//   */ <脚本正文>
// 签名载荷（UTF-8，字段以 \n 分隔、禁控制字符防拼接歧义）：
//   moment-plugin-v1\n<id>\n<name>\n<version>\n<apiVersion>\n<author>\n
//   <publicKey b64>\n<tools 排序后逗号连接>\n<正文原文>
// 可选声明段按序插入 tools 与正文之间，段序 ui/net/share/cfg/cfgL/cardL/noteL/att/p3/icon/net2：ui/net/share 非空追加
// 可选声明段按序插入 tools 与正文之间，段序 ui/net/share/cfg/cfgL/cardL/iconP/att/p3/icon/net2：ui/net/share 非空追加
// 可选声明段按序插入 tools 与正文之间，段序 ui/net/share/cfg/cfgL/cardL/blockL/att/p3/icon/net2：ui/net/share 非空追加
// \n<段>:<排序逗号连接>，config 非空追加 \ncfg:<schema 规范形 sha256 小写 hex>（BridgePluginConfigSchema），
// configLayout 在位在 cfg 后追加 \ncfgL:<原始 layout 规范 JSON sha256>（绑定全量含未知行），cardLayout/blockLayout
// 在位依次追加 \ncardL:/\nblockL:<规范 JSON sha256>（CARD-LAYOUT.md/BLOCK-LAYOUT.md），attachments 为
// true 追加 \natt:1，三期声明非空追加 \np3:<规范形哈希>（BridgePluginPhase3，PHASE3.md），icon 非空追加
// \nicon=<symbol>:<tint>，net 非空追加 \nnet2:<逐条目规范 JSON>（NET.md §2）；全缺省时载荷与上式逐字节一致。
// 正文 = manifest 注释块 */ 后全部原文。单签名全载荷（2026-12-28 退役双签名兼容）：signature 认含 cfgL 全
// 载荷，骨架前旧宿主不再兼容；残留第二签名段拒（防旧双签包混入）。
import Foundation
import CryptoKit

/// 插件 manifest（安装确认页与宿主共用真值）。
struct BridgePluginManifest: Identifiable {
    let id: String
    let name: String
    let version: String
    let apiVersion: String
    let tools: [String]
    /// 界面操控逐项声明（uiDrive 第四层）：tap/scroll/input/compose
    /// 子集（compose=组字模拟半拟真），空 = 不驱动。
    let uiDrive: [String]
    /// 网络去向声明（连接器形态）：目标域白名单，空 = 不出网，签名载荷
    /// net 段绑定；精确条目认下方 net 声明。
    let network: [String]
    /// 系统分享声明（二期 moment.share）：text/url 子集，空 = 不分享，
    /// 签名载荷绑定；features.share 默认开（276 翻开，本机开关可关），
    /// 关时调用回 share_disabled 不拉起分享面。
    let share: [String]
    /// 网络声明（二期 moment.net）：精确域名/方法/路径/凭据槽逐条目，空
    /// = 不出网，签名载荷 net2 段绑定；第五维授权默认关 + 逐次确认。
    let net: [BridgePluginNetEntry]
    /// 附件句柄声明（二期 moment.attachments）：true 才可调，签名载荷
    /// att 段绑定；iOS 注入未落地恒 false 分端（Web 276 已注入）。
    let attachments: Bool
    /// 特性图标声明（商店/已安装/实况三面同源）：SF Symbol 名 + 分类色
    /// 名（ops/diag/create/connector），空 = 回落拼图徽章，载荷绑定。
    let iconSymbol: String
    let iconTint: String
    /// 配置声明（≤32 项，空 = 未声明）：schema 哈希进签名载荷 cfg 段，
    /// 变更即签名失效；原生渲染 + 密钥存储认 BridgePluginConfigStore。
    let config: [BridgePluginConfigField]
    var configLayout: BridgePluginConfigLayout? = nil // 骨架降级结果，nil 回退字段序单组、永不拒包
    var configLayoutHash: String? = nil // 原始 layout 规范 JSON 哈希（cfgL 段，缺省不追加）
    var iconPackRaw: Any? = nil // 图标包声明原文（iconPack v1，宽容降级）
    var iconPackHash: String? = nil // 原始 iconPack 规范 JSON 哈希（iconP 段）
    var cardLayoutRaw: Any? = nil // 卡片样式声明原文（cardLayout v1，宽容降级）
    var cardLayoutHash: String? = nil // 原始 cardLayout 规范 JSON 哈希（cardL 段）
    var themeLayoutRaw: Any? = nil // 主题令牌声明原文（themeLayout v1，宽容降级）
    var themeLayoutHash: String? = nil // 原始 themeLayout 规范 JSON 哈希（themeL 段）
    var noteCardLayoutRaw: Any? = nil // 首页笔记卡样式声明原文（noteCardLayout v1，宽容降级）
    var noteCardLayoutHash: String? = nil // 原始 noteCardLayout 规范 JSON 哈希（noteL 段）
    var exportThemeRaw: Any? = nil; var exportThemeHash: String? = nil // 导出主题声明原文/规范哈希（expT 段）
    var blockLayoutRaw: Any? = nil // 块样式声明原文（blockLayout v1，宽容降级）
    var blockLayoutHash: String? = nil // 原始 blockLayout 规范 JSON 哈希（blockL 段）
    /// 三期声明（命令位/触发/AI）：规范形哈希进 p3 段；三面启用段
    /// 已落，features 各认声明∩授权/模块（PHASE3.md）。
    let phase3: BridgePluginPhase3
    let author: String
    /// Ed25519 公钥 base64（32 字节 raw）；未签名包为空串。
    let publicKey: String
    /// Ed25519 签名 base64（64B，未签名为空）：认含 cfgL 全载荷（见文件头）。
    let signature: String
    /// 残留第二签名段在位标记（旧双签包拒，退役后不解析其值）。
    var hasLegacySecondSignature: Bool = false

    var isSigned: Bool {
        !publicKey.isEmpty && !signature.isEmpty
    }
}

/// 已解析的插件包（预览/安装/运行同体）。
struct BridgePluginPackage: Identifiable {
    let manifest: BridgePluginManifest
    /// 脚本正文（manifest 块之后原文）。
    let body: String
    /// 全文原文（落盘与复验认此）。
    let source: String
    var id: String { manifest.id }
}

/// 已安装插件的呈现态（管理面消费）。
struct BridgePluginInstalled: Identifiable {
    let package: BridgePluginPackage
    let enabled: Bool
    /// 未签名开发者模式安装标记（常驻呈现）。
    let unsigned: Bool
    var id: String { package.id }
}

enum BridgePluginPackageParser {
    /// 宿主 API 版本（主版本兼容矩阵：仅认主版本 1，apiVersion 主版本不
    /// 符拒载明示）。
    /// 1.1（2026-12-28，282 宿主）：moment.ui.compose
    /// 组字模拟半拟真 + plugins_run 远程运行。
    /// 插件 apiVersion/minHost 门认此版；旧宿主
    /// 1.0 装新插件靠插件 capability 探针降级
    /// （声明只用旧值域、签名载荷旧式不变）。
    static let hostApiVersion = "1.1"
    /// 脚本体积上限（内存面硬上限之一）。
    static let maxSourceBytes = 256 * 1024
    /// 插件文件后缀单源（2026-12-26 用户裁定 .mplugin）：导入/链接直装/
    /// 商店索引/落盘存储全认此。旧后缀.moment-plugin.js 兼容一版：导入
    /// 与已装存储可读、落盘自动迁新名，下一版退役。文件头标识 /*
    /// moment-plugin 与签名载荷 moment-plugin-v1 是格式标识非后缀，不随
    /// 后缀改（改则存量签名全失效）。
    static let fileExtension = "mplugin"
    static let legacyFileSuffix =
        ".moment-plugin.js"

    /// 文件名后缀判定单点（大小写不敏感）：新后缀或兼容期旧后缀才算插件
    /// 文件，其余（含裸 .js）拒绝。
    static func isPluginFileName(
        _ name: String
    ) -> Bool {
        let lower = name.lowercased()
        return lower.hasSuffix("." + fileExtension)
            || lower.hasSuffix(legacyFileSuffix)
    }

    /// 落盘文件名（恒新后缀）。
    static func storedFileName(id: String) -> String {
        id + "." + fileExtension
    }

    private static let headerMark = "/* moment-plugin"

    /// 解析 + 结构校验（不含签名/声明校验，两者在安装面按序执行、逐项点
    /// 名拒绝）。
    static func parse(
        _ source: String
    ) -> Result<BridgePluginPackage, BridgeToolError> {
        guard source.utf8.count <= maxSourceBytes
        else {
            return .failure(.invalidParams(
                "plugin source exceeds "
                + "\(maxSourceBytes) bytes"))
        }
        guard source.hasPrefix(headerMark),
              let close = source.range(of: "*/")
        else {
            return .failure(.invalidParams(
                "plugin manifest header missing"))
        }
        let header = String(
            source[source.index(
                source.startIndex,
                offsetBy: headerMark.count)
                ..< close.lowerBound])
        guard let jsonStart = header.firstIndex(of: "{"),
              let jsonEnd = header.lastIndex(of: "}"),
              let dict = BridgeJSON.parseObject(
                String(header[jsonStart...jsonEnd]))
        else {
            return .failure(.invalidParams(
                "plugin manifest json invalid"))
        }
        func str(_ key: String) -> String {
            (dict[key] as? String) ?? ""
        }
        let tools = (dict["tools"] as? [Any])?
            .compactMap { $0 as? String } ?? []
        let uiDrive = (dict["uiDrive"] as? [Any])?
            .compactMap { $0 as? String } ?? []
        let network = (dict["network"] as? [Any])?
            .compactMap { $0 as? String } ?? []
        let share = (dict["share"] as? [Any])?
            .compactMap { $0 as? String } ?? []
        let attachmentsRaw = dict["attachments"]
        let icon = dict["icon"] as? [String: Any]
        let iconSymbol = (icon?["symbol"] as? String) ?? ""
        let iconTint = (icon?["tint"] as? String) ?? ""
        // config 声明解析（nil = 不合规，整包拒判定在 icon 值域之后按序执行）。
        let configFields = BridgePluginConfigSchema.parse(dict["config"])
        // 骨架宽容降级永不拒包；cfgL 哈希认原始全量、与降级无关。
        let configLayout = BridgePluginConfigLayoutSchema.resolve(raw: dict["configLayout"], config: configFields ?? [])
        let configLayoutHash = BridgePluginConfigLayoutSchema.layoutHash(raw: dict["configLayout"])
        let cardLayoutHash = CardLayoutSchema.layoutHash(raw: dict["cardLayout"])
        let themeLayoutHash = ThemeLayoutSchema.layoutHash(raw: dict["themeLayout"])
        let noteCardLayoutHash = CardLayoutSchema.layoutHash(raw: dict["noteCardLayout"])
        let cardLayoutHash = CardLayoutSchema.layoutHash(raw: dict["cardLayout"]); let exportThemeHash = CardLayoutSchema.layoutHash(raw: dict["exportTheme"])
        let iconPackHash = IconPackDeclaration.packHash(raw: dict["iconPack"])
        let blockLayoutHash = BlockLayoutSchema.layoutHash(raw: dict["blockLayout"])
        // net 声明解析（nil = 不合规，整包拒判定在 config 值域之后按序执行）。
        let netEntries = BridgePluginNet.parse(dict["net"], network: network)
        // 三期声明解析（nil = 不合规，整包拒判定在 config/net 值域之后按序执行）。
        let phase3Decl = BridgePluginPhase3Schema.parse(
            contributes: dict["contributes"], triggers: dict["triggers"],
            ai: dict["ai"], network: network, config: configFields ?? [])
        let manifest = BridgePluginManifest(
            id: str("id"), name: str("name"),
            version: str("version"),
            apiVersion: str("apiVersion"),
            tools: tools, uiDrive: uiDrive,
            network: network, share: share,
            net: netEntries ?? [],
            attachments: (attachmentsRaw as? Bool) ?? false,
            iconSymbol: iconSymbol,
            iconTint: iconTint,
            config: configFields ?? [], configLayout: configLayout, configLayoutHash: configLayoutHash,
            iconPackRaw: dict["iconPack"], iconPackHash: iconPackHash,
            cardLayoutRaw: dict["cardLayout"], cardLayoutHash: cardLayoutHash,
            themeLayoutRaw: dict["themeLayout"], themeLayoutHash: themeLayoutHash,
            noteCardLayoutRaw: dict["noteCardLayout"], noteCardLayoutHash: noteCardLayoutHash,
            exportThemeRaw: dict["exportTheme"], exportThemeHash: exportThemeHash,
            blockLayoutRaw: dict["blockLayout"], blockLayoutHash: blockLayoutHash,
            phase3: phase3Decl ?? BridgePluginPhase3(commands: [], triggers: [], ai: nil),
            author: str("author"),
            publicKey: str("publicKey"),
            signature: str("signature"),
            hasLegacySecondSignature:
                dict["signatureV2"] != nil)
        // 字段完整性 + 控制字符禁入（签名载荷拼接歧义防线）+ id 字符集
        // （落盘文件名与 Diag src 面共用，禁路径分隔）。
        let fields = [manifest.id, manifest.name,
                      manifest.version,
                      manifest.apiVersion,
                      manifest.author]
        guard fields.allSatisfy({ !$0.isEmpty }),
              !manifest.tools.isEmpty,
              fields.allSatisfy({ f in
                  f.unicodeScalars.allSatisfy {
                      $0.value >= 0x20 && $0.value != 0x7f
                  }
              }),
              manifest.id.allSatisfy({
                  $0.isLetter || $0.isNumber
                      || $0 == "." || $0 == "-"
                      || $0 == "_"
              })
        else {
            return .failure(.invalidParams(
                "plugin manifest fields invalid"))
        }
        // version semver 三段（更新判定单源，与 Web parsePackage 同口径
        // 同回码）。
        let versionParts = manifest.version
            .split(separator: ".")
        guard versionParts.count == 3,
              versionParts.allSatisfy({
                  !$0.isEmpty
                      && $0.allSatisfy(\.isNumber)
              })
        else {
            return .failure(.invalidParams(
                "plugin version not semver"))
        }
        // apiVersion 主版本兼容矩阵。
        let major = manifest.apiVersion
            .split(separator: ".").first.map(String.init)
        guard major == "1" else {
            return .failure(BridgeToolError(
                code: "plugin_api_incompatible",
                message: "plugin apiVersion "
                    + "\(manifest.apiVersion) not "
                    + "supported by host "
                    + hostApiVersion))
        }
        // uiDrive 能力值域（未知能力拒载，与 conformance 同口径）。
        guard manifest.uiDrive.allSatisfy({
            BridgeUIDriveCapability.all
                .contains($0)
        }) else {
            return .failure(.invalidParams(
                "plugin uiDrive capability "
                + "unknown"))
        }
        // network 域值域：小写域名形态（字母/数字/连字符/点，含点、无首
        // 尾点），未知形态拒载，与 conformance 同口径。
        guard manifest.network.allSatisfy({ d in
            d.contains(".")
                && !d.hasPrefix(".") && !d.hasSuffix(".")
                && d.allSatisfy({
                    $0.isLowercase || $0.isNumber
                        || $0 == "." || $0 == "-"
                })
        }) else {
            return .failure(.invalidParams(
                "plugin network domain invalid"))
        }
        // share 值域：text/url 子集且无重复（重复使签名段与解析集分叉，
        // 拒载；与 Web share.js validateManifest 同式）。
        guard Set(manifest.share).count
                == manifest.share.count,
              manifest.share.allSatisfy({
                  BridgePluginShare.kinds.contains($0)
              })
        else {
            return .failure(.invalidParams(
                "plugin share declaration invalid"))
        }
        // attachments 值域：只认 JSON 布尔（与 Web parsePackage 同回码；
        // NSNumber 数字不冒充布尔），非布尔整包拒。
        guard attachmentsRaw == nil
                || CFGetTypeID(
                    attachmentsRaw as CFTypeRef)
                    == CFBooleanGetTypeID()
        else {
            return .failure(.invalidParams(
                "plugin attachments declaration "
                + "invalid"))
        }
        // icon 值域：symbol 字符集（小写字母/数字/点）+ tint 分类集；半
        // 声明（只给一字段）拒载，不静默回落。
        guard manifest.iconSymbol.isEmpty
                == manifest.iconTint.isEmpty,
              manifest.iconSymbol.allSatisfy({
                  $0.isLowercase || $0.isNumber
                      || $0 == "."
              }),
              manifest.iconTint.isEmpty
                || BridgePluginIconTint.all
                    .contains(manifest.iconTint)
        else {
            return .failure(.invalidParams(
                "plugin icon declaration invalid"))
        }
        // config 值域（与 network/icon 同式：任一不合规整包拒）。
        guard configFields != nil else {
            return .failure(.invalidParams(
                "plugin config declaration invalid"))
        }
        // net 值域（与 config 同式：任一不合规整包拒，含 legacy network
        // 同集对账）。
        guard netEntries != nil else {
            return .failure(.invalidParams(
                "plugin net declaration invalid"))
        }
        // 三期声明值域（命令位/触发/AI，同式）。
        guard phase3Decl != nil else {
            return .failure(.invalidParams(
                "plugin phase3 declaration invalid"))
        }
        let body = String(source[close.upperBound...])
        guard !body.trimmingCharacters(
            in: .whitespacesAndNewlines).isEmpty
        else {
            return .failure(.invalidParams(
                "plugin body empty"))
        }
        return .success(BridgePluginPackage(
            manifest: manifest, body: body,
            source: source))
    }

    /// 签名载荷单点（作者工具同式，见文件头）：全载荷含 cfgL，唯一签名路。
    static func signingPayload(
        _ package: BridgePluginPackage) -> Data {
        let m = package.manifest
        let head = [
            "moment-plugin-v1", m.id, m.name,
            m.version, m.apiVersion, m.author,
            m.publicKey,
            m.tools.sorted().joined(separator: ","),
        ].joined(separator: "\n")
            + (m.uiDrive.isEmpty ? ""
               : "\nui:" + m.uiDrive.sorted()
                   .joined(separator: ","))
            + (m.network.isEmpty ? ""
               : "\nnet:" + m.network.sorted()
                   .joined(separator: ","))
            + (m.share.isEmpty ? ""
               : "\nshare:" + m.share.sorted()
                   .joined(separator: ","))
            + (m.config.isEmpty ? ""
               : "\ncfg:"
                   + BridgePluginConfigSchema
                       .schemaHash(m.config))
            + (m.configLayoutHash.map { "\ncfgL:" + $0 } ?? "")
            + (m.cardLayoutHash.map { "\ncardL:" + $0 } ?? "")
            + (m.themeLayoutHash.map { "\nthemeL:" + $0 } ?? "")
            + (m.noteCardLayoutHash.map { "\nnoteL:" + $0 } ?? "")
            + (m.exportThemeHash.map { "\nexpT:" + $0 } ?? "")
            + (m.iconPackHash.map { "\niconP:" + $0 } ?? "")
            + (m.blockLayoutHash.map { "\nblockL:" + $0 } ?? "")
            + (m.attachments ? "\natt:1" : "")
            + (m.phase3.isEmpty ? "" : "\np3:" + m.phase3.schemaHash)
            + (m.iconSymbol.isEmpty ? ""
               : "\nicon=" + m.iconSymbol + ":"
                   + m.iconTint)
            + BridgePluginNet.canonicalSegment(m.net)
            + "\n"
        return Data(head.utf8) + Data(package.body.utf8)
    }

    /// 作者公钥指纹（换钥确认呈现单点，一期⑤）：sha256(公钥 raw) 前 16
    /// hex 大写四位分组，与设备指纹同式；未签名/形态坏回空串。
    static func keyFingerprint(publicKeyB64: String) -> String {
        guard let raw = Data(base64Encoded: publicKeyB64),
              raw.count == 32 else { return "" }
        let head = String(BridgeHash.sha256Hex(raw)
            .uppercased().prefix(16))
        return stride(from: 0, to: head.count, by: 4).map {
            String(head.dropFirst($0).prefix(4))
        }.joined(separator: " ")
    }

    /// Ed25519 单验签：signature 认全载荷；残留第二签名段拒，
    /// 一律不降级放行。
    static func verifySignature(
        _ package: BridgePluginPackage
    ) -> Result<Void, BridgeToolError> {
        let m = package.manifest
        guard m.isSigned else {
            return .failure(BridgeToolError(
                code: "plugin_signature_required",
                message: "unsigned plugin requires "
                    + "developer mode"))
        }
        guard let pubData = Data(
                base64Encoded: m.publicKey),
              pubData.count == 32,
              let sigData = Data(
                base64Encoded: m.signature),
              sigData.count == 64,
              let pub = try? Curve25519.Signing
                .PublicKey(rawRepresentation: pubData)
        else {
            return .failure(BridgeToolError(
                code: "plugin_signature_invalid",
                message: "plugin public key or "
                    + "signature malformed"))
        }
        guard !m.hasLegacySecondSignature,
              pub.isValidSignature(sigData,
                  for: signingPayload(package))
        else {
            return .failure(BridgeToolError(
                code: "plugin_signature_invalid",
                message: "plugin signature verification failed"))
        }
        return .success(())
    }
}

/// 插件存储单点：Application Support/MomentPlugins 下每插件一文件（原文
/// 落盘、运行前复验签名与声明，落盘后篡改必拒）；启停/未签名标记走
/// UserDefaults。卸载删文件 + 标记（数据隔离区随删——本阶段插件无自有持
/// 久区，阶段五事件面再议）。
final class BridgePluginStore: ObservableObject {
    static let shared = BridgePluginStore()

    @Published private(set) var installed:
        [BridgePluginInstalled] = []
    /// 商店索引共享态（状态优先批）：主页面摘要与插件子页同源，进页自动
    /// 拉取一次，失败留标记供重试行呈现。
    @Published var indexEntries:
        [BridgePluginIndexEntry] = []
    @Published var indexLoading = false
    @Published var indexFailed = false
    /// 索引更新时刻（新鲜度呈现）：失败不更新，旧索引保留时以此标陈旧，
    /// 不冒充新数据。
    @Published var indexUpdatedAt: Date?
    var updateCount: Int {
        indexEntries.filter { entry in
            guard let item = installed.first(
                where: { $0.id == entry.id })
            else { return false }
            return BridgePluginIndex.compareVersion(
                entry.version,
                item.package.manifest.version) > 0
        }.count
    }
    func refreshIndex(force: Bool = false) {
        // 进页自动拉+过期静默重拉（2026-12-28
        // 商店融合：刷新圆钮强制重拉，TTL 超
        // 6 小时进页后台刷新、旧数据先呈现）。
        let stale = indexUpdatedAt.map {
            Date().timeIntervalSince($0) > 6 * 3600
        } ?? true
        guard !indexLoading,
              force || indexEntries.isEmpty || stale
        else { return }
        indexLoading = true
        indexFailed = false
        BridgePluginIndex.fetch { [weak self] result in
            guard let self else { return }
            indexLoading = false
            switch result {
            case .success(let entries):
                indexEntries = entries
                indexUpdatedAt = Date()
            case .failure:
                indexFailed = true
            }
        }
    }
    /// 开发者模式（未签名可装）：默认关。
    @Published var developerMode: Bool {
        didSet {
            UserDefaults.standard.set(
                developerMode,
                forKey: "bridgePluginDevMode")
        }
    }

    private init() {
        developerMode = UserDefaults.standard
            .bool(forKey: "bridgePluginDevMode")
        reload()
    }

    private var directory: URL? {
        guard let base = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask).first
        else { return nil }
        let dir = base.appendingPathComponent(
            "MomentPlugins", isDirectory: true)
        try? FileManager.default.createDirectory(
            at: dir, withIntermediateDirectories: true)
        return dir
    }

    private func fileURL(id: String) -> URL? {
        directory?.appendingPathComponent(
            BridgePluginPackageParser
                .storedFileName(id: id))
    }

    /// 兼容期旧后缀落盘位（迁移/卸载清理用，下一版随旧后缀退役整删）。
    private func legacyFileURL(id: String) -> URL? {
        directory?.appendingPathComponent(
            id + BridgePluginPackageParser
                .legacyFileSuffix)
    }

    private var enabledIds: Set<String> {
        get {
            Set(UserDefaults.standard.stringArray(
                forKey: "bridgePluginsEnabled") ?? [])
        }
        set {
            UserDefaults.standard.set(
                Array(newValue),
                forKey: "bridgePluginsEnabled")
        }
    }

    private var unsignedIds: Set<String> {
        get {
            Set(UserDefaults.standard.stringArray(
                forKey: "bridgePluginsUnsigned") ?? [])
        }
        set {
            UserDefaults.standard.set(
                Array(newValue),
                forKey: "bridgePluginsUnsigned")
        }
    }

    /// 重读已装集：解析失败的文件不呈现、不静默删除（Diag 记行，处置归
    /// 用户卸载面外的文件清理——呈现面只认完好包）。
    func reload() {
        guard let dir = directory,
              let names = try? FileManager.default
                .contentsOfDirectory(atPath: dir.path)
        else {
            installed = []
            ThemeLayoutStore.shared
                .refresh(installed: [])
            IconPackStore.shared.refresh(
                installed: installed)
            return
        }
        // 兼容期迁移：旧后缀落盘文件改名新后缀（内容不变、签名不受影响）；
        // 新名已存在时旧文件不覆盖、不删除，下方按 id 去重只呈现新名一
        // 份。
        for name in names where name.hasSuffix(
            BridgePluginPackageParser
                .legacyFileSuffix) {
            let stem = String(name.dropLast(
                BridgePluginPackageParser
                    .legacyFileSuffix.count))
            let target = dir.appendingPathComponent(
                BridgePluginPackageParser
                    .storedFileName(id: stem))
            if !FileManager.default.fileExists(
                atPath: target.path) {
                try? FileManager.default.moveItem(
                    at: dir.appendingPathComponent(
                        name),
                    to: target)
            }
        }
        let current = (try? FileManager.default
            .contentsOfDirectory(atPath: dir.path))
            ?? names
        let enabled = enabledIds
        let unsigned = unsignedIds
        var out: [BridgePluginInstalled] = []
        var seenIds: Set<String> = []
        // 新后缀优先于同 id 旧后缀残留。
        let ordered = current.sorted {
            let aLegacy = $0.hasSuffix(
                BridgePluginPackageParser
                    .legacyFileSuffix)
            let bLegacy = $1.hasSuffix(
                BridgePluginPackageParser
                    .legacyFileSuffix)
            if aLegacy != bLegacy { return !aLegacy }
            return $0 < $1
        }
        for name in ordered
        where BridgePluginPackageParser
            .isPluginFileName(name) {
            let url = dir.appendingPathComponent(name)
            guard let source = try? String(
                    contentsOf: url, encoding: .utf8),
                  case .success(let pkg) =
                    BridgePluginPackageParser
                        .parse(source)
            else {
                DiagLog.shared.log(.warn,
                    "PLUGIN load_rejected file=\(name) "
                    + "src=plugin-store")
                continue
            }
            guard seenIds.insert(pkg.id).inserted
            else { continue }
            out.append(BridgePluginInstalled(
                package: pkg,
                enabled: enabled.contains(pkg.id),
                unsigned: unsigned.contains(pkg.id)))
        }
        installed = out
        // 主题生效重派生（启停/卸载/安装同路，
        // 仅安装不生效、停用回落缺省）。
        ThemeLayoutStore.shared
            .refresh(installed: out)
        // 图标包生效快照随已装集重派生（装/卸/
        // 启停同经 reload 单点，停用/卸载回落
        // 默认、重新启用恢复所选）。
        IconPackStore.shared.refresh(
            installed: installed)
    }

    /// 导入预览：解析 + 签名 + 声明三校验全过才回包供确认页呈现（声明认
    /// 当前配对 scope，越权声明在此拒绝、点名工具）。
    func preview(
        source: String, scopes: [String]
    ) -> Result<BridgePluginPackage, BridgeToolError> {
        let pkg: BridgePluginPackage
        switch BridgePluginPackageParser.parse(source) {
        case .success(let p): pkg = p
        case .failure(let e): return .failure(e)
        }
        if pkg.manifest.isSigned {
            if case .failure(let e) =
                BridgePluginPackageParser
                    .verifySignature(pkg) {
                return .failure(e)
            }
        } else if !developerMode {
            return .failure(BridgeToolError(
                code: "plugin_signature_required",
                message: "unsigned plugin requires "
                    + "developer mode"))
        }
        switch BridgeToolDeclaration.validate(
            declared: pkg.manifest.tools,
            scopes: scopes) {
        case .success:
            break
        case .failure(let e):
            return .failure(e)
        }
        // 同 id 降级拒绝（一期⑤）：已装版本更高时旧包不入确认页、不自动
        // 覆盖。
        if let existing = installed.first(
            where: { $0.id == pkg.id }),
           BridgePluginIndex.compareVersion(
               pkg.manifest.version,
               existing.package.manifest
                   .version) < 0 {
            DiagLog.shared.log(.warn,
                "PLUGIN downgrade_rejected "
                + "id=\(pkg.id) "
                + "from="
                + "\(existing.package.manifest.version)"
                + " to=\(pkg.manifest.version) "
                + "src=plugin:\(pkg.id)")
            return .failure(BridgeToolError(
                code: "plugin_downgrade_rejected",
                message: "plugin downgrade "
                    + "rejected: "
                    + "\(existing.package.manifest.version)"
                    + " -> "
                    + pkg.manifest.version))
        }
        return .success(pkg)
    }

    /// 安装（确认页点按后）：原文落盘、默认启用；同 id 覆盖即升级（签名
    /// 与声明已在 preview 校验，落盘前复验签名防预览后篡改）。
    func install(
        _ package: BridgePluginPackage,
        confirmKeyChange: Bool = false
    ) -> Result<Void, BridgeToolError> {
        // 降级/换钥门（一期⑤，落盘前复核防预览后状态变化）：降级恒拒；
        // 同 id 公钥变化（含签↔未签）须确认页显指纹全量确认后才放行，默
        // 认拒。
        if let existing = installed.first(
            where: { $0.id == package.id }) {
            let old = existing.package.manifest
            if BridgePluginIndex.compareVersion(
                package.manifest.version,
                old.version) < 0 {
                DiagLog.shared.log(.warn,
                    "PLUGIN downgrade_rejected "
                    + "id=\(package.id) "
                    + "src=plugin:\(package.id)")
                return .failure(BridgeToolError(
                    code: "plugin_downgrade_rejected",
                    message: "plugin downgrade "
                        + "rejected: \(old.version)"
                        + " -> "
                        + package.manifest.version))
            }
            if old.publicKey
                != package.manifest.publicKey,
               !confirmKeyChange {
                DiagLog.shared.log(.warn,
                    "PLUGIN key_change_unconfirmed "
                    + "id=\(package.id) "
                    + "src=plugin:\(package.id)")
                return .failure(BridgeToolError(
                    code: "plugin_key_change_confirmation_required",
                    message: "plugin signing key "
                        + "changed; fingerprint "
                        + "confirmation required"))
            }
        }
        if package.manifest.isSigned,
           case .failure(let e) =
            BridgePluginPackageParser
                .verifySignature(package) {
            return .failure(e)
        }
        guard let url = fileURL(id: package.id) else {
            return .failure(.libraryUnavailable)
        }
        do {
            try package.source.write(
                to: url, atomically: true,
                encoding: .utf8)
            // 升级落盘清兼容期旧后缀残留，防同 id 双份。
            if let legacy = legacyFileURL(
                id: package.id) {
                try? FileManager.default
                    .removeItem(at: legacy)
            }
        } catch {
            return .failure(BridgeToolError(
                code: "plugin_install_failed",
                message: "plugin file write failed"))
        }
        // 配置对账：同 key 同 type 保留值，type 变更/key 消失删项，同
        // id 换签名钥清全部 secret（防冒名继承）。
        let previous = installed.first(
            where: { $0.id == package.id })?
            .package.manifest
        // 触发声明变更即权限 diff：清旧授权
        // 与待跑须重勾（PHASE3 §2）。
        if let previous,
           previous.phase3.triggers.map({
               "\($0.id)|\($0.kind)|"
                   + "\($0.commandId)|"
                   + "\($0.confirmPolicy)|"
                   + "\($0.everyMinutes)|"
                   + "\($0.dailyAt)|\($0.topic)"
           }) != package.manifest.phase3.triggers
            .map({
                "\($0.id)|\($0.kind)|"
                    + "\($0.commandId)|"
                    + "\($0.confirmPolicy)|"
                    + "\($0.everyMinutes)|"
                    + "\($0.dailyAt)|\($0.topic)"
            }) {
            BridgePluginTriggerStore.clearPlugin(
                package.id)
        }
        // 命令声明变更即权限 diff：清旧授权
        // 须重新勾选（PHASE3 §2，不沿用）。
        if let previous,
           previous.phase3.canonicalForm
               != package.manifest.phase3
                   .canonicalForm {
            BridgePluginCommands.clearGrant(
                pluginId: package.id)
        }
        BridgePluginConfigStore.reconcile(
            old: previous,
            new: package.manifest,
            keyChanged: previous != nil
                && previous!.publicKey
                    != package.manifest.publicKey)
        var enabled = enabledIds
        enabled.insert(package.id)
        enabledIds = enabled
        var unsigned = unsignedIds
        if package.manifest.isSigned {
            unsigned.remove(package.id)
        } else {
            unsigned.insert(package.id)
        }
        unsignedIds = unsigned
        DiagLog.shared.log(.info,
            "PLUGIN install id=\(package.id) "
            + "version=\(package.manifest.version) "
            + "signed=\(package.manifest.isSigned) "
            + "tools=\(package.manifest.tools.count) "
            + "src=plugin:\(package.id)")
        reload()
        return .success(())
    }

    func setEnabled(_ id: String, _ on: Bool) {
        var enabled = enabledIds
        if on { enabled.insert(id) }
        else {
            enabled.remove(id)
            // 停用即清触发授权与待跑（§4）。
            BridgePluginTriggerStore.clearPlugin(id)
        }
        enabledIds = enabled
        DiagLog.shared.log(.info,
            "PLUGIN \(on ? "enable" : "disable") "
            + "id=\(id) src=plugin:\(id)")
        reload()
    }

    func uninstall(_ id: String) {
        // 数据隔离区随卸载删除（与 Web clearPluginData 同口径）；配置与
        // 密钥同随卸载清（永不同步、卸载零残留）。
        // 隔离区/各面授权/触发账/AI 用量账/
        // 配置密钥随卸载清（重装不继承）。
        BridgePluginDataStore.clear(pluginId: id)
        BridgePluginNet.clearGrant(pluginId: id)
        BridgePluginCommands.clearGrant(pluginId: id)
        BridgePluginTriggerStore.clearPlugin(
            id, ledger: true)
        BridgePluginAIHost.clearGrant(pluginId: id)
        BridgePluginAIHost.clearUsage(pluginId: id)
        BridgePluginConfigStore.clear(pluginId: id)
        if let url = fileURL(id: id) {
            try? FileManager.default.removeItem(at: url)
        }
        if let legacy = legacyFileURL(id: id) {
            try? FileManager.default.removeItem(at: legacy)
        }
        var enabled = enabledIds
        enabled.remove(id)
        enabledIds = enabled
        var unsigned = unsignedIds
        unsigned.remove(id)
        unsignedIds = unsigned
        DiagLog.shared.log(.info,
            "PLUGIN uninstall id=\(id) src=plugin:\(id)")
        reload()
    }
}

// ── 插件数据隔离区（moment.data，宿主 API
// 一期①）：与 Web host.js 同语义同配额——按 manifest.id 命名空间隔离、单
// 插件 256KiB/256 键、单值 64KiB、键长 1..128，get 缺键回 null、set 回
// {key,bytes,totalBytes}、delete 回 {key,deleted}、keys 排序回；超限回
// plugin_data_quota_exceeded 不静默截断。落盘 Application
// Support/MomentPlugins/data/<id>.json（规范 JSON 原子写），卸载随删（uninstall
// 单点调 clear）；升级同 id
// 保留。调用计入单次运行配额（宿主门）。──
enum BridgePluginDataStore {
    static let quotaBytes = 262144
    static let maxKeys = 256
    static let valueBytes = 65536
    static let maxKeyChars = 128
    private static let lock = NSLock()

    private static func fileURL(
        pluginId: String) -> URL? {
        // id 字符集已在 manifest 解析单点校验；此处再守一层防路径穿越（落
        // 盘面纵深）。
        guard !pluginId.isEmpty,
              pluginId.allSatisfy({
                  $0.isLetter || $0.isNumber
                      || $0 == "." || $0 == "-"
                      || $0 == "_"
              }),
              let base = FileManager.default.urls(
                for: .applicationSupportDirectory,
                in: .userDomainMask).first
        else { return nil }
        let dir = base
            .appendingPathComponent(
                "MomentPlugins", isDirectory: true)
            .appendingPathComponent(
                "data", isDirectory: true)
        try? FileManager.default.createDirectory(
            at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent(
            pluginId + ".json")
    }

    private static func load(
        pluginId: String) -> [String: Any] {
        guard let url = fileURL(pluginId: pluginId),
              let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization
                .jsonObject(with: data)
                as? [String: Any]
        else { return [:] }
        return obj
    }

    private static func save(
        pluginId: String,
        store: [String: Any]) -> Bool {
        guard let url = fileURL(pluginId: pluginId),
              let data = BridgeCanonical.data(store)
        else { return false }
        do {
            try data.write(to: url, options: .atomic)
            return true
        } catch { return false }
    }

    static func clear(pluginId: String) {
        lock.lock()
        defer { lock.unlock() }
        if let url = fileURL(pluginId: pluginId) {
            try? FileManager.default
                .removeItem(at: url)
        }
    }

    /// 单点执行（宿主注入面唯一入口）：op 为 get/set/delete/keys；set
    /// 的 valueJSON 为 JS JSON.stringify 原文（字节口径与 Web 一致），
    /// 解析失败回 invalid_params。
    static func perform(
        pluginId: String, op: String, key: String,
        valueJSON: String
    ) -> Result<Any, BridgeToolError> {
        lock.lock()
        defer { lock.unlock() }
        var store = load(pluginId: pluginId)
        if op == "keys" {
            return .success(store.keys.sorted())
        }
        guard !key.isEmpty,
              key.count <= maxKeyChars else {
            return .failure(.invalidParams(
                "key must be a string of "
                + "1...\(maxKeyChars) chars"))
        }
        switch op {
        case "get":
            return .success(store[key] ?? NSNull())
        case "delete":
            let existed = store[key] != nil
            store.removeValue(forKey: key)
            guard save(pluginId: pluginId,
                       store: store) else {
                return .failure(BridgeToolError(
                    code: "plugin_data_unavailable",
                    message: "plugin data "
                        + "write failed"))
            }
            return .success([
                "key": key, "deleted": existed,
            ] as [String: Any])
        case "set":
            let bytes = valueJSON.utf8.count
            guard bytes <= valueBytes else {
                return .failure(BridgeToolError(
                    code: "plugin_data_quota_exceeded",
                    message: "value exceeds "
                        + "\(valueBytes) bytes"))
            }
            guard let value = try? JSONSerialization
                    .jsonObject(
                        with: Data(valueJSON.utf8),
                        options: [.allowFragments])
            else {
                return .failure(.invalidParams(
                    "value must be "
                    + "JSON-serializable"))
            }
            if store[key] == nil,
               store.count >= maxKeys {
                return .failure(BridgeToolError(
                    code: "plugin_data_quota_exceeded",
                    message: "too many keys (max "
                        + "\(maxKeys))"))
            }
            store[key] = value
            let total = BridgeCanonical
                .data(store)?.count ?? Int.max
            guard total <= quotaBytes else {
                return .failure(BridgeToolError(
                    code: "plugin_data_quota_exceeded",
                    message: "plugin data quota "
                        + "exceeded (\(quotaBytes) "
                        + "bytes)"))
            }
            guard save(pluginId: pluginId,
                       store: store) else {
                return .failure(BridgeToolError(
                    code: "plugin_data_unavailable",
                    message: "plugin data "
                        + "write failed"))
            }
            return .success([
                "key": key, "bytes": bytes,
                "totalBytes": total,
            ] as [String: Any])
        default:
            return .failure(.invalidParams(
                "unknown data op: " + op))
        }
    }
}

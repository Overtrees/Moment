// ── Moment 扩展脚本插件包：manifest/验签/存储 ──
// 阶段四（docs/MCP-BRIDGE-UPGRADE.md §2.2/§2.3）：
// 单文件 .moment-plugin.js，头部 manifest 注释块
// 逐工具声明（裁定 C），Ed25519 作者签名，宿主
// 验签后才安装；未签名仅开发者模式可装且常驻
// 标记。权限只收紧：声明校验认
// BridgeToolDeclaration（未知/测试专用/超配对
// scope 三拒），运行时有效集 = 声明 ∩ 配对可调
// 集 ∩ 桥总开关（宿主面 MomentBridgePluginHost）。
//
// 包格式（作者工具 bridge/plugins/sign-plugin.mjs
// 同口径，跨端契约）：
//   /* moment-plugin
//   {"id":"...","name":"...","version":"1.0.0",
//    "apiVersion":"1.0","tools":["notes_list"],
//    "author":"...","publicKey":"<b64 32B>",
//    "signature":"<b64 64B>"}
//   */
//   <脚本正文>
// 签名载荷（UTF-8，字段以 \n 分隔、禁控制字符
// 防拼接歧义）：
//   moment-plugin-v1\n<id>\n<name>\n<version>\n
//   <apiVersion>\n<author>\n<publicKey b64>\n
//   <tools 排序后逗号连接>\n<正文原文>
// 正文 = manifest 注释块 */ 之后的全部字节原文。

import Foundation
import CryptoKit

/// 插件 manifest（安装确认页与宿主共用真值）。
struct BridgePluginManifest: Identifiable {
    let id: String
    let name: String
    let version: String
    let apiVersion: String
    let tools: [String]
    /// 界面操控逐项声明（uiDrive 第四层）：
    /// tap/scroll/input 子集，空 = 不驱动。
    let uiDrive: [String]
    /// 网络去向声明（连接器形态）：目标域
    /// 白名单，空 = 不出网。签名载荷绑定；
    /// 宿主 moment.net 代理与凭据面落地前
    /// 仅声明与安装明示，不冒充可直连。
    let network: [String]
    /// 特性图标声明（商店/已安装/实况三面同
    /// 源）：SF Symbol 名 + 分类色名
    /// （ops/diag/create/connector），空 =
    /// 未声明回落统一拼图徽章。签名载荷绑定。
    let iconSymbol: String
    let iconTint: String
    let author: String
    /// Ed25519 公钥 base64（32 字节 raw）；未签名
    /// 包为空串。
    let publicKey: String
    /// Ed25519 签名 base64（64 字节）；未签名包
    /// 为空串。
    let signature: String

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

/// 插件图标分类色（运维/诊断/创作/连接器
/// 分色，商店/已安装/实况三面同源单点）。
enum BridgePluginIconTint {
    static let all: Set<String> = [
        "ops", "diag", "create", "connector"]
}

enum BridgePluginPackageParser {
    /// 宿主 API 版本（主版本兼容矩阵：仅认主
    /// 版本 1，apiVersion 主版本不符拒载明示）。
    static let hostApiVersion = "1.0"
    /// 脚本体积上限（内存面硬上限之一）。
    static let maxSourceBytes = 256 * 1024

    private static let headerMark = "/* moment-plugin"

    /// 解析 + 结构校验（不含签名/声明校验，
    /// 两者在安装面按序执行、逐项点名拒绝）。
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
        let icon = dict["icon"] as? [String: Any]
        let iconSymbol =
            (icon?["symbol"] as? String) ?? ""
        let iconTint =
            (icon?["tint"] as? String) ?? ""
        let manifest = BridgePluginManifest(
            id: str("id"), name: str("name"),
            version: str("version"),
            apiVersion: str("apiVersion"),
            tools: tools, uiDrive: uiDrive,
            network: network,
            iconSymbol: iconSymbol,
            iconTint: iconTint,
            author: str("author"),
            publicKey: str("publicKey"),
            signature: str("signature"))
        // 字段完整性 + 控制字符禁入（签名载荷
        // 拼接歧义防线）+ id 字符集（落盘文件名
        // 与 Diag src 面共用，禁路径分隔）。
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
        // uiDrive 能力值域（未知能力拒载，
        // 与 conformance 同口径）。
        guard manifest.uiDrive.allSatisfy({
            BridgeUIDriveCapability.all
                .contains($0)
        }) else {
            return .failure(.invalidParams(
                "plugin uiDrive capability "
                + "unknown"))
        }
        // network 域值域：小写域名形态（字母/
        // 数字/连字符/点，含点、无首尾点），
        // 未知形态拒载，与 conformance 同口径。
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
        // icon 值域：symbol 字符集（小写字母/
        // 数字/点）+ tint 分类集；半声明（只
        // 给一字段）拒载，不静默回落。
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

    /// 签名载荷单点（作者工具同式，见文件头）。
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
            + (m.iconSymbol.isEmpty ? "\n"
               : "\nicon=" + m.iconSymbol + ":"
                   + m.iconTint + "\n")
        return Data(head.utf8) + Data(package.body.utf8)
    }

    /// Ed25519 验签：公钥/签名形态坏或验签不
    /// 过一律 plugin_signature_invalid，绝不
    /// 降级为未签名安装。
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
        guard pub.isValidSignature(
            sigData, for: signingPayload(package))
        else {
            return .failure(BridgeToolError(
                code: "plugin_signature_invalid",
                message: "plugin signature "
                    + "verification failed"))
        }
        return .success(())
    }
}

/// 插件存储单点：Application Support/MomentPlugins
/// 下每插件一文件（原文落盘、运行前复验签名与
/// 声明，落盘后篡改必拒）；启停/未签名标记走
/// UserDefaults。卸载删文件 + 标记（数据隔离区
/// 随删——本阶段插件无自有持久区，阶段五事件
/// 面再议）。
final class BridgePluginStore: ObservableObject {
    static let shared = BridgePluginStore()

    @Published private(set) var installed:
        [BridgePluginInstalled] = []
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
            id + ".moment-plugin.js")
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

    /// 重读已装集：解析失败的文件不呈现、不静
    /// 默删除（Diag 记行，处置归用户卸载面外
    /// 的文件清理——呈现面只认完好包）。
    func reload() {
        guard let dir = directory,
              let names = try? FileManager.default
                .contentsOfDirectory(atPath: dir.path)
        else {
            installed = []
            return
        }
        let enabled = enabledIds
        let unsigned = unsignedIds
        var out: [BridgePluginInstalled] = []
        for name in names.sorted()
        where name.hasSuffix(".moment-plugin.js") {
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
            out.append(BridgePluginInstalled(
                package: pkg,
                enabled: enabled.contains(pkg.id),
                unsigned: unsigned.contains(pkg.id)))
        }
        installed = out
    }

    /// 导入预览：解析 + 签名 + 声明三校验全过
    /// 才回包供确认页呈现（声明认当前配对
    /// scope，越权声明在此拒绝、点名工具）。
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
            return .success(pkg)
        case .failure(let e):
            return .failure(e)
        }
    }

    /// 安装（确认页点按后）：原文落盘、默认启
    /// 用；同 id 覆盖即升级（签名与声明已在
    /// preview 校验，落盘前复验签名防预览后
    /// 篡改）。
    func install(
        _ package: BridgePluginPackage
    ) -> Result<Void, BridgeToolError> {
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
        } catch {
            return .failure(BridgeToolError(
                code: "plugin_install_failed",
                message: "plugin file write failed"))
        }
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
        else { enabled.remove(id) }
        enabledIds = enabled
        DiagLog.shared.log(.info,
            "PLUGIN \(on ? "enable" : "disable") "
            + "id=\(id) src=plugin:\(id)")
        reload()
    }

    func uninstall(_ id: String) {
        if let url = fileURL(id: id) {
            try? FileManager.default.removeItem(at: url)
        }
        var enabled = enabledIds
        enabled.remove(id)
        enabledIds = enabled
        var unsigned = unsignedIds
        unsigned.remove(id)
        unsignedIds = unsigned
        DiagLog.shared.log(.info,
            "PLUGIN uninstall id=\(id) "
            + "src=plugin:\(id)")
        reload()
    }
}

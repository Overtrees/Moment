// ── Moment 扩展插件 Git 索引分发（阶段五，
// 裁定 B）──
// 自有 Git 仓库索引，不自建服务器：客户端拉 index.json（格式见
// bridge/plugins/INDEX.md）→ 下载单文件插件 → sha256 与索引对账 →既有
// preview（Ed25519 验签 + 逐工具声明校验）→ 用户确认安装。任一步失败拒
// 绝并点名错误码，不降级、不静默。索引只承载元数据与下载地址，代码真值
// 以签名 + 哈希双锁。更新提示：索引版本 semver 大于已装版本即在管理面标
// 「可更新」，不自动安装。

import Foundation
import CryptoKit
import UIKit

struct BridgePluginIndexEntry: Identifiable {
    let id: String
    let name: String
    let version: String
    let apiVersion: String
    let author: String
    let description: String
    let tools: [String]
    let publicKey: String
    let url: String
    let sha256: String
    /// 商店呈现图标（与 manifest icon 对账，下载后不一致拒绝，见
    /// download）。
    let iconSymbol: String
    let iconTint: String
    /// 图标包声明镜像哈希（与 manifest iconPack
    /// 规范 JSON 哈希对账，下载后不一致拒绝）。
    var iconPackHash: String? = nil
    /// 五语展示名/说明（索引侧可选字段，键为语言码
    /// zh-CN/zh-TW/en-US/ja-JP/ko-KR；缺失回落 name/description，
    /// manifest 本体不承载本地化）。
    let uiDrive: [String]
    let network: [String]
    /// 系统分享声明（与 manifest share 对账）。
    let share: [String]
    /// 网络声明（与 manifest net 对账，认 net2 规范段同式）。
    let net: [BridgePluginNetEntry]
    /// 附件声明（与 manifest attachments 对账）。
    let attachments: Bool
    /// 三期声明（与 manifest phase3 规范形对账；nil = 条目声明不合规，下载对账必拒，不整索引拒绝同 share 口径）。
    let phase3: BridgePluginPhase3?
    let nameI18n: [String: String]
    let descriptionI18n: [String: String]
    /// 宿主能力门（2026-12-28 独立发布口径）：
    /// 插件所需最低宿主 API 版（与 manifest
    /// apiVersion 同账），空 = 无门。旧宿主不
    /// 识此字段靠插件探针降级；新宿主呈现与
    /// plugins_list 回读门满足态，不假跑。
    let minHost: String

    var hostGateSatisfied: Bool {
        minHost.isEmpty
            || BridgePluginIndex.compareVersion(
                BridgePluginPackageParser
                    .hostApiVersion, minHost) >= 0
    }

    var displayName: String {
        nameI18n[LangStore.shared.code]
            ?? nameI18n["zh-CN"] ?? name
    }
    var displayDescription: String {
        descriptionI18n[LangStore.shared.code]
            ?? descriptionI18n["zh-CN"] ?? description
    }
}

enum BridgePluginIndex {
    /// 默认索引（自有仓库 main 分支 raw）。
    static let defaultIndexURL =
        "https://raw.githubusercontent.com/"
        + "Overtrees/Moment/main/bridge/plugins/"
        + "index.json"
    static let maxIndexBytes = 512 * 1024

    /// semver 比较：a<b 回 -1，a==b 回 0，a>b 回 1；非数字段按 0 计（更
    /// 新判定只认数字段，不因后缀误报更新）。
    static func compareVersion(
        _ a: String, _ b: String
    ) -> Int {
        func parts(_ s: String) -> [Int] {
            s.split(separator: ".").map {
                Int($0.prefix(while: \.isNumber))
                    ?? 0
            }
        }
        let pa = parts(a), pb = parts(b)
        for i in 0..<max(pa.count, pb.count) {
            let x = i < pa.count ? pa[i] : 0
            let y = i < pb.count ? pb[i] : 0
            if x != y { return x < y ? -1 : 1 }
        }
        return 0
    }

    /// 索引解析 + 结构校验（纯函数）：version 须 1、条目字段齐全、url
    /// 须 https、sha256 须 64 位小写 hex、tools 非空。坏条目整索引拒绝
    /// （不部分呈现，避免半真清单）。
    static func parse(
        _ data: Data
    ) -> Result<[BridgePluginIndexEntry],
                BridgeToolError> {
        guard data.count <= maxIndexBytes,
              let obj = try? JSONSerialization
                .jsonObject(with: data)
                as? [String: Any],
              (obj["version"] as? NSNumber)?
                .intValue == 1,
              let raw = obj["plugins"]
                as? [[String: Any]]
        else {
            return .failure(BridgeToolError(
                code: "plugin_index_invalid",
                message: "plugin index malformed "
                    + "or unsupported version"))
        }
        var out: [BridgePluginIndexEntry] = []
        for d in raw {
            func str(_ k: String) -> String {
                (d[k] as? String) ?? ""
            }
            let entryNetwork = (d["network"] as? [Any])?
                .compactMap { $0 as? String } ?? []
            let entry = BridgePluginIndexEntry(
                id: str("id"), name: str("name"),
                version: str("version"),
                apiVersion: str("apiVersion"),
                author: str("author"),
                description: str("description"),
                tools: (d["tools"] as? [Any])?
                    .compactMap { $0 as? String }
                    ?? [],
                publicKey: str("publicKey"),
                url: str("url"),
                sha256: str("sha256"),
                iconSymbol: ((d["icon"]
                    as? [String: Any])?["symbol"]
                    as? String) ?? "",
                iconTint: ((d["icon"]
                    as? [String: Any])?["tint"]
                    as? String) ?? "",
                iconPackHash: IconPackDeclaration
                    .packHash(raw: d["iconPack"]),
                uiDrive: (d["uiDrive"] as? [Any])?
                    .compactMap { $0 as? String }
                    ?? [],
                network: entryNetwork,
                share: (d["share"] as? [Any])?
                    .compactMap { $0 as? String }
                    ?? [],
                net: BridgePluginNet.parse(
                    d["net"], network: entryNetwork) ?? [],
                attachments:
                    (d["attachments"] as? Bool)
                    ?? false,
                phase3: BridgePluginPhase3Schema.parse(
                    contributes: d["contributes"],
                    triggers: d["triggers"], ai: d["ai"],
                    network: entryNetwork,
                    config: [], indexEntry: true),
                nameI18n: (d["nameI18n"]
                    as? [String: String]) ?? [:],
                descriptionI18n: (d["descriptionI18n"]
                    as? [String: String]) ?? [:],
                minHost: str("minHost"))
            // net 声明坏形态整索引拒绝（不部分呈现半真清单）。
            let netOK = BridgePluginNet.parse(
                d["net"], network: entry.network)
                != nil
            let shaOK = entry.sha256.count == 64
                && entry.sha256.allSatisfy {
                    $0.isNumber
                        || ("a"..."f").contains($0)
                }
            // url 后缀门：.mplugin 现行、旧.moment-plugin.js 兼容一版，
            // 其余整索引拒绝（与导入同单点）。
            let urlPath = URL(string: entry.url)?
                .path ?? ""
            guard !entry.id.isEmpty,
                  !entry.name.isEmpty,
                  !entry.version.isEmpty,
                  !entry.tools.isEmpty,
                  entry.url.hasPrefix("https://"),
                  BridgePluginPackageParser
                    .isPluginFileName(
                        (urlPath as NSString)
                            .lastPathComponent),
                  shaOK, netOK
            else {
                return .failure(BridgeToolError(
                    code: "plugin_index_invalid",
                    message: "plugin index entry "
                        + "invalid: \(entry.id)"))
            }
            out.append(entry)
        }
        return .success(out)
    }

    /// 拉取索引（用户点按刷新时才联网，不后台轮询）。完成回主线。
    static func fetch(
        urlString: String = defaultIndexURL,
        completion: @escaping (
            Result<[BridgePluginIndexEntry],
                   BridgeToolError>) -> Void
    ) {
        guard let url = URL(string: urlString),
              url.scheme == "https"
        else {
            completion(.failure(.invalidParams(
                "index url must be https")))
            return
        }
        var req = URLRequest(url: url)
        req.timeoutInterval = 20
        req.cachePolicy = .reloadIgnoringLocalCacheData
        URLSession.shared.dataTask(with: req) {
            data, _, error in
            DispatchQueue.main.async {
                guard let data, error == nil else {
                    completion(.failure(
                        BridgeToolError(
                            code: "plugin_index_fetch_failed",
                            message: "plugin index "
                                + "fetch failed",
                            retryable: true)))
                    return
                }
                completion(parse(data))
            }
        }.resume()
    }

    /// 下载条目插件并对账：sha256 须与索引逐字一致、manifest
    /// id/version/publicKey 须与索引一致，再走既有 preview（验签 +声明）。
    /// 回待确认包，安装仍须用户点按。
    static func download(
        entry: BridgePluginIndexEntry,
        scopes: [String],
        completion: @escaping (
            Result<BridgePluginPackage,
                   BridgeToolError>) -> Void
    ) {
        guard let url = URL(string: entry.url),
              url.scheme == "https"
        else {
            completion(.failure(.invalidParams(
                "plugin url must be https")))
            return
        }
        var req = URLRequest(url: url)
        req.timeoutInterval = 30
        URLSession.shared.dataTask(with: req) {
            data, _, error in
            DispatchQueue.main.async {
                guard let data, error == nil,
                      data.count <= BridgePluginPackageParser
                        .maxSourceBytes
                else {
                    completion(.failure(
                        BridgeToolError(
                            code: "plugin_download_failed",
                            message: "plugin download "
                                + "failed",
                            retryable: true)))
                    return
                }
                let digest = SHA256.hash(data: data)
                    .map { String(
                        format: "%02x", $0) }
                    .joined()
                guard digest == entry.sha256 else {
                    DiagLog.shared.log(.warn,
                        "PLUGIN index sha_mismatch "
                        + "id=\(entry.id) "
                        + "src=plugin-index")
                    completion(.failure(
                        BridgeToolError(
                            code: "plugin_sha_mismatch",
                            message: "plugin sha256 "
                                + "does not match "
                                + "index")))
                    return
                }
                guard let source = String(
                    data: data, encoding: .utf8)
                else {
                    completion(.failure(
                        .invalidParams(
                            "plugin source not utf8")))
                    return
                }
                switch BridgePluginStore.shared.preview(
                    source: source, scopes: scopes) {
                case .failure(let e):
                    completion(.failure(e))
                case .success(let pkg):
                    // 全字段对账（一期⑤）：索引与 manifest 共有字段逐项
                    // 一致才放行（description/i18n 为索引侧字段、
                    // manifest 无此项，不入对账）；任一不符整包拒。
                    let m = pkg.manifest
                    guard m.id == entry.id,
                          m.name == entry.name,
                          m.version == entry.version,
                          m.apiVersion
                              == entry.apiVersion,
                          m.author == entry.author,
                          m.tools.sorted()
                              == entry.tools.sorted(),
                          m.uiDrive.sorted()
                              == entry.uiDrive.sorted(),
                          m.network.sorted()
                              == entry.network.sorted(),
                          m.share.sorted()
                              == entry.share.sorted(),
                          BridgePluginNet
                              .canonicalSegment(m.net)
                              == BridgePluginNet
                                  .canonicalSegment(
                                      entry.net),
                          m.attachments
                              == entry.attachments,
                          entry.phase3?.canonicalForm
                              == m.phase3.canonicalForm,
                          m.publicKey == entry.publicKey,
                          m.iconSymbol
                              == entry.iconSymbol,
                          m.iconTint == entry.iconTint,
                          m.iconPackHash
                              == entry.iconPackHash
                    else {
                        completion(.failure(
                            BridgeToolError(
                                code: "plugin_index_mismatch",
                                message: "plugin "
                                    + "manifest does "
                                    + "not match index "
                                    + "entry")))
                        return
                    }
                    DiagLog.shared.log(.info,
                        "PLUGIN index verified "
                        + "id=\(entry.id) "
                        + "version=\(entry.version) "
                        + "src=plugin-index")
                    completion(.success(pkg))
                }
            }
        }.resume()
    }
}

// ── 链接直装第三方插件（2026-12-26 裁定补）──
// 插件子页粘贴链接 → HTTPS 下载（重定向降级拒、体积上限流式截断）→
// sha256 对账（链接可附 #sha256=<64hex> 片段，附则必对账；未附只记摘要
// 账不冒充对账）→ 既有 preview （Ed25519 验签 + 声明三拒）→ 既有安装确
// 认页。任一步失败逐项点名错误码，不降级为未签名、不静默。Diag 只记
// host 不记完整链接（查询串可能带凭据）。

enum BridgePluginLink {
    struct Target {
        let url: URL
        let expectedSHA256: String?
    }

    /// 链接解析（纯函数）：空/无 host 回 plugin_link_invalid；非 https
    /// （含 http）回 plugin_link_https_required；#sha256=片段形态坏回
    /// plugin_link_invalid。片段不进请求（剥离后下载）。
    static func parse(
        _ raw: String
    ) -> Result<Target, BridgeToolError> {
        let trimmed = raw.trimmingCharacters(
            in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              var comps = URLComponents(
                  string: trimmed),
              let host = comps.host, !host.isEmpty
        else {
            return .failure(BridgeToolError(
                code: "plugin_link_invalid",
                message: "plugin link invalid"))
        }
        guard comps.scheme?.lowercased() == "https"
        else {
            return .failure(BridgeToolError(
                code: "plugin_link_https_required",
                message: "plugin link must be https"))
        }
        var expected: String?
        if let fragment = comps.fragment,
           !fragment.isEmpty {
            for pair in fragment.split(separator: "&") {
                let kv = pair.split(
                    separator: "=", maxSplits: 1)
                guard kv.count == 2,
                      kv[0] == "sha256"
                else { continue }
                let value = String(kv[1]).lowercased()
                guard value.count == 64,
                      value.allSatisfy({
                          $0.isNumber
                              || ("a"..."f").contains($0)
                      })
                else {
                    return .failure(BridgeToolError(
                        code: "plugin_link_invalid",
                        message: "plugin link sha256 "
                            + "fragment invalid"))
                }
                expected = value
            }
        }
        comps.fragment = nil
        guard let url = comps.url else {
            return .failure(BridgeToolError(
                code: "plugin_link_invalid",
                message: "plugin link invalid"))
        }
        return .success(Target(
            url: url, expectedSHA256: expected))
    }

    /// 下载 + 全链校验，回待确认包（安装仍须用户在确认页点按）。完成回
    /// 主线。
    static func download(
        raw: String, scopes: [String],
        completion: @escaping (
            Result<BridgePluginPackage,
                   BridgeToolError>) -> Void
    ) {
        let target: Target
        switch parse(raw) {
        case .success(let t): target = t
        case .failure(let e):
            completion(.failure(e))
            return
        }
        var req = URLRequest(url: target.url)
        req.timeoutInterval = 30
        req.cachePolicy = .reloadIgnoringLocalCacheData
        let host = target.url.host ?? ""
        let loader = LinkLoader { result in
            DispatchQueue.main.async {
                switch result {
                case .failure(let e):
                    DiagLog.shared.log(.warn,
                        "PLUGIN link rejected "
                        + "code=\(e.code) host=\(host) "
                        + "src=plugin-link")
                    completion(.failure(e))
                case .success(let data):
                    finish(data: data, target: target,
                           host: host, scopes: scopes,
                           completion: completion)
                }
            }
        }
        loader.start(req)
    }

    private static func finish(
        data: Data, target: Target, host: String,
        scopes: [String],
        completion: @escaping (
            Result<BridgePluginPackage,
                   BridgeToolError>) -> Void
    ) {
        let digest = SHA256.hash(data: data)
            .map { String(format: "%02x", $0) }
            .joined()
        if let expected = target.expectedSHA256,
           digest != expected {
            DiagLog.shared.log(.warn,
                "PLUGIN link sha_mismatch "
                + "host=\(host) src=plugin-link")
            completion(.failure(BridgeToolError(
                code: "plugin_sha_mismatch",
                message: "plugin sha256 does not "
                    + "match link fragment")))
            return
        }
        guard let source = String(
            data: data, encoding: .utf8)
        else {
            completion(.failure(BridgeToolError(
                code: "plugin_source_invalid",
                message: "plugin source not utf8")))
            return
        }
        switch BridgePluginStore.shared.preview(
            source: source, scopes: scopes) {
        case .failure(let e):
            DiagLog.shared.log(.warn,
                "PLUGIN link rejected code=\(e.code) "
                + "host=\(host) src=plugin-link")
            completion(.failure(e))
        case .success(let pkg):
            DiagLog.shared.log(.info,
                "PLUGIN link verified "
                + "id=\(pkg.id) "
                + "version=\(pkg.manifest.version) "
                + "sha256=\(String(digest.prefix(12))) "
                + "host=\(host) src=plugin-link")
            completion(.success(pkg))
        }
    }

    /// 流式下载器：体积超限即取消并回 plugin_download_too_large（不等整
    /// 包下完）；重定向到非 https 即拒并回 plugin_link_https_required；
    /// 非 200 回 plugin_download_failed。完成恰一次。
    private final class LinkLoader: NSObject,
        URLSessionDataDelegate {
        private let done: (
            Result<Data, BridgeToolError>) -> Void
        private var buffer = Data()
        private var failure: BridgeToolError?
        private var finished = false
        private var session: URLSession?

        init(done: @escaping (
            Result<Data, BridgeToolError>) -> Void) {
            self.done = done
        }

        func start(_ req: URLRequest) {
            let session = URLSession(
                configuration: .ephemeral,
                delegate: self, delegateQueue: nil)
            self.session = session
            session.dataTask(with: req).resume()
        }

        private func finish(
            _ result: Result<Data, BridgeToolError>
        ) {
            guard !finished else { return }
            finished = true
            session?.invalidateAndCancel()
            done(result)
        }

        func urlSession(
            _ session: URLSession,
            task: URLSessionTask,
            willPerformHTTPRedirection response:
                HTTPURLResponse,
            newRequest request: URLRequest,
            completionHandler: @escaping (
                URLRequest?) -> Void
        ) {
            if request.url?.scheme?.lowercased()
                != "https" {
                failure = BridgeToolError(
                    code: "plugin_link_https_required",
                    message: "plugin link redirect "
                        + "must stay https")
                completionHandler(nil)
            } else {
                completionHandler(request)
            }
        }

        func urlSession(
            _ session: URLSession,
            dataTask: URLSessionDataTask,
            didReceive response: URLResponse,
            completionHandler: @escaping (
                URLSession.ResponseDisposition) -> Void
        ) {
            // 重定向降级已记 failure：保留原码，不被 3xx 状态覆盖。
            if failure != nil {
                completionHandler(.cancel)
                return
            }
            let status = (response as? HTTPURLResponse)?
                .statusCode ?? 0
            guard status == 200 else {
                failure = BridgeToolError(
                    code: "plugin_download_failed",
                    message: "plugin download http "
                        + "\(status)", retryable: true)
                completionHandler(.cancel)
                return
            }
            if response.expectedContentLength
                > Int64(BridgePluginPackageParser
                    .maxSourceBytes) {
                failure = BridgeToolError(
                    code: "plugin_download_too_large",
                    message: "plugin download exceeds "
                        + "size limit")
                completionHandler(.cancel)
                return
            }
            completionHandler(.allow)
        }

        func urlSession(
            _ session: URLSession,
            dataTask: URLSessionDataTask,
            didReceive data: Data
        ) {
            buffer.append(data)
            if buffer.count
                > BridgePluginPackageParser
                    .maxSourceBytes {
                failure = BridgeToolError(
                    code: "plugin_download_too_large",
                    message: "plugin download exceeds "
                        + "size limit")
                dataTask.cancel()
            }
        }

        func urlSession(
            _ session: URLSession,
            task: URLSessionTask,
            didCompleteWithError error: Error?
        ) {
            if let failure {
                finish(.failure(failure))
            } else if error != nil {
                finish(.failure(BridgeToolError(
                    code: "plugin_download_failed",
                    message: "plugin download failed",
                    retryable: true)))
            } else {
                finish(.success(buffer))
            }
        }
    }
}

// ── capabilities 双端同键集同值（宿主 API
// 一期合并裁决；自 PluginHost 拆出守单文件 1000 行上限）：缺面回 false
// 不缺键，数值回实际生效上限，tools 只回真可调集。
enum BridgePluginCapabilities {
    static func payload(
        package: BridgePluginPackage,
        effectiveTools: Set<String>,
        scopes: [String]
    ) -> [String: Any] {
        let relayOnly: Set<String> = [
            "ops_get_sources", "events_poll",
            "queue_list", "queue_result",
        ]
        let uiGranted = scopes.contains("ui")
        let netGrants = BridgePluginNet.loadGrants(
            pluginId: package.id)
        let netCap = BridgePluginNet.capability(
            manifest: package.manifest,
            grants: netGrants)
        let aiCap = BridgePluginAIHost.capability(
            manifest: package.manifest)
        let tools = effectiveTools.sorted()
        let layers: [String: Any] = [
            "read": tools.filter {
                !BridgeDispatcher.writeScopeTools
                    .contains($0)
                && !BridgeDispatcher.opsScopeTools
                    .contains($0)
            },
            "write": tools.filter {
                BridgeDispatcher.writeScopeTools
                    .contains($0)
            },
            "ops": tools.filter {
                BridgeDispatcher.opsScopeTools
                    .contains($0)
            },
        ]
        return [
            "apiVersion":
                BridgePluginPackageParser
                    .hostApiVersion,
            "hostVersion":
                BridgePluginPackageParser
                    .hostApiVersion,
            "platform": "ios",
            "transport": "relay",
            "tools": tools,
            "declaredTools":
                package.manifest.tools
                    .sorted(),
            "layers": layers,
            "grants": [
                "read": scopes.contains("read"),
                "write": scopes.contains("write"),
                "ops": scopes.contains("ops"),
                "ui": uiGranted,
                "net": netCap.grantsNet,
                "ai": aiCap.grantsAi,
                "commands": BridgePluginCommands
                    .granted(
                        pluginId: package.id),
            ] as [String: Any],
            "timeoutSeconds":
                BridgePluginHost.timeoutSeconds,
            "maxCalls":
                BridgePluginHost.maxCallsPerRun,
            "uiDrive": uiGranted
                ? package.manifest.uiDrive
                : [],
            "commands": BridgePluginCommands
                .capability(
                    manifest: package.manifest),
            "implementedTools": BridgeProto.toolNames
                .filter {
                    !relayOnly.contains($0)
                    && !BridgeToolDeclaration
                        .hostOnlyTools.contains($0)
                    && !BridgeDispatcher
                        .bridgeTestTools.contains($0)
                }.sorted(),
            "limits": [
                "timeoutMs": Int(
                    BridgePluginHost
                        .timeoutSeconds * 1000),
                "maxCalls":
                    BridgePluginHost
                        .maxCallsPerRun,
                "scriptBytes":
                    BridgePluginPackageParser
                        .maxSourceBytes,
                "resultBytes":
                    BridgePluginHost.maxResultBytes,
                "exportBytes":
                    BridgeProto.maxExportBytes,
                "payloadBytes":
                    BridgeProto.maxPayloadBytes,
                "dataQuotaBytes":
                    BridgePluginDataStore
                        .quotaBytes,
                "dataMaxKeys":
                    BridgePluginDataStore.maxKeys,
                "dataValueBytes":
                    BridgePluginDataStore
                        .valueBytes,
                "queuePendingMax": 50,
                "eventQueueCap":
                    BridgeEventHub.queueCap,
                "confirmMaxMs": Int(
                    BridgePluginHost
                        .confirmWaitSeconds * 1000),
                "confirmMaxPerRun":
                    BridgePluginHost
                        .maxConfirmsPerRun,
                "logMaxPerRun":
                    BridgePluginHost
                        .maxLogsPerRun,
                "logMaxChars": 512,
                "attachmentChunkBytes":
                    BridgeAttachmentHandles
                        .chunkBytes,
                "attachmentMaxBytes":
                    BridgeAttachmentHandles
                        .maxBytes,
                "attachmentHandleTtlMs":
                    BridgeAttachmentHandles
                        .handleTtlMs,
                "attachmentMaxHandles":
                    BridgeAttachmentHandles
                        .maxHandles,
                "attachmentMaxUploads":
                    BridgeAttachmentHandles
                        .maxUploads,
            ] as [String: Any],
            "features": [
                "call": true, "confirm": true,
                "log": true,
                "uiDrive": uiGranted
                    && !package.manifest
                        .uiDrive.isEmpty,
                "data": true, "events": true,
                "queue": false,
                "queueDrain": false,
                "net": netCap.featuresNet,
                "share": BridgePluginShare.enabled
                    && !package.manifest.share.isEmpty,
                // config 渲染/密钥存储/脚本面齐备（二期实现段）翻 true；
                // secret 明文永不回脚本。ai 启用段
                // 认声明∩独立授权（形态明细 ai 键）。
                "config": true, "ai": aiCap.featuresAi,
                // 命令位启用段翻开 slash 一面：
                // 认声明∩逐插件授权（默认关），
                // 形态明细 commands 键。
                "commands": BridgePluginCommands
                    .featuresCommands(
                        manifest: package.manifest),
                // 触发启用段翻开（调度/运行账/
                // 策略/预授权门在位，形态明细
                // triggers 键）。
                "triggers": BridgePluginTriggers
                    .scheduleEnabled
                    && BridgePluginTriggers
                        .eventEnabled,
                // attachments 注入批翻开（线 K）：
                // 认注入开关∩manifest 声明，未
                // 声明回 false 不缺键；read/write
                // 授权逐 op 在注册表判（Web 认
                // 声明∩面板钩子同式）。
                "attachments":
                    BridgePluginAttachments.enabled
                    && package.manifest.attachments,
            ] as [String: Any],
            "events": [
                "transport": "relay-sealed",
                "sealed": true,
                "topics": BridgeEventTopic.all
                    .sorted(),
                "queueCap":
                    BridgeEventHub.queueCap,
                "poll": false,
            ] as [String: Any],
            "queue": [
                "transport": "relay",
                "enqueue": false,
                "drain": false,
                "pendingMax": 50,
                "ttlMinMs": 5 * 60 * 1000,
                "ttlMaxMs": 7 * 24 * 3600 * 1000,
                "ttlDefaultMs": 24 * 3600 * 1000,
            ] as [String: Any],
            "net": netCap.net,
            "ai": aiCap.ai,
            "triggers": BridgePluginTriggers
                .capability(
                    manifest: package.manifest),
            "data": [
                "namespace": "plugin",
                "quotaBytes":
                    BridgePluginDataStore
                        .quotaBytes,
                "maxKeys":
                    BridgePluginDataStore.maxKeys,
                "valueBytes":
                    BridgePluginDataStore
                        .valueBytes,
            ] as [String: Any],
        ]
    }
}

// ── moment.share 契约（二期，features.share
// 默认开）：manifest share 声明 text/url 子集，宿主拉起系统分享面、目标
// 由用户选，后台/无呈现面拒绝，不冒充直发。双端同形真源
// docs/HOST-API-UPGRADE.md §4.3，Web 同式实现 plugin-host/share.js，
// conformance 向量锁常量/回码/门序。276 翻开默认开：未设值即开，插件页
// 开关行显式关后 capabilities.features.share=false、调用回
// share_disabled。开关只认本机 UserDefaults，无远程开启面。
enum BridgePluginShare {
    static let kinds = ["text", "url"]
    static let maxPerRun = 3
    static let titleMaxChars = 200
    static let textMaxBytes = 32768
    static let urlMaxChars = 2048
    static let waitMaxSeconds: TimeInterval = 180
    static var enabled: Bool {
        get {
            UserDefaults.standard.object(
                forKey: "bridgePluginShareEnabled")
                as? Bool ?? true
        }
        set {
            UserDefaults.standard.set(newValue,
                forKey: "bridgePluginShareEnabled")
        }
    }
    /// 已校验分享载荷（title 伴随 text/url，单独 title 不成立）。
    struct Payload {
        let title: String
        let text: String
        let url: URL?
    }
    /// 载荷校验单点：未知键/类型错/空载荷/超限/坏 URL 回 invalid_params；
    /// 字段超出 manifest 声明回 scope_denied。URL 只认 http/https 且禁
    /// 内嵌凭据。
    static func validate(
        declared: [String],
        args: [String: Any]
    ) -> Result<Payload, BridgeToolError> {
        func bad(_ m: String)
            -> Result<Payload, BridgeToolError> {
            .failure(.invalidParams(m))
        }
        guard Set(args.keys).isSubset(
            of: ["title", "text", "url"])
        else { return bad("share keys invalid") }
        func field(_ k: String) -> String? {
            guard let v = args[k] else { return "" }
            return v as? String
        }
        guard let title = field("title"),
              let text = field("text"),
              let urlText = field("url")
        else { return bad("share fields must be strings") }
        let hasText = !text.trimmingCharacters(
            in: .whitespacesAndNewlines).isEmpty
        let hasURL = !urlText.isEmpty
        guard hasText || hasURL else {
            return bad("share text or url required")
        }
        if hasText, !declared.contains("text") {
            return .failure(BridgeToolError(
                code: "scope_denied",
                message: "share text not declared"))
        }
        if hasURL, !declared.contains("url") {
            return .failure(BridgeToolError(
                code: "scope_denied",
                message: "share url not declared"))
        }
        guard title.count <= titleMaxChars,
              text.utf8.count <= textMaxBytes,
              urlText.count <= urlMaxChars
        else { return bad("share payload too large") }
        var url: URL?
        if hasURL {
            guard let u = URL(string: urlText),
                  u.scheme == "http"
                    || u.scheme == "https",
                  u.host != nil, u.user == nil,
                  u.password == nil
            else { return bad("share url invalid") }
            url = u
        }
        return .success(Payload(
            title: title, text: hasText ? text : "",
            url: url))
    }

    /// 系统分享面衔接单点（宿主面唯一入口）：UIActivityViewController
    /// 拉起、目标由用户选；安全面标记 moment.safety.share 使界面操控不
    /// 可驱动；iPad popover 锚点防崩。完成回
    /// {presented,completed,target}（target 为 activity rawValue，无则
    /// null，与 Web 同形）。
    static func present(
        _ payload: Payload, from top: UIViewController,
        completion: @escaping ([String: Any]) -> Void
    ) {
        var items: [Any] = []
        if !payload.title.isEmpty {
            items.append(payload.title) }
        if !payload.text.isEmpty {
            items.append(payload.text) }
        if let url = payload.url { items.append(url) }
        let vc = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil)
        vc.view.accessibilityIdentifier =
            "moment.safety.share"
        vc.completionWithItemsHandler = {
            activity, completed, _, _ in
            completion(["presented": true,
                "completed": completed,
                "target": activity?.rawValue ?? NSNull()])
        }
        vc.popoverPresentationController?.sourceView =
            top.view
        vc.popoverPresentationController?.sourceRect =
            CGRect(x: top.view.bounds.midX,
                   y: top.view.bounds.midY,
                   width: 1, height: 1)
        top.present(vc, animated: true)
    }
}

/// 插件图标分类色（运维/诊断/创作/连接器分色，商店/已安装/实况三面同源
/// 单点）。
enum BridgePluginIconTint {
    static let all: Set<String> = [
        "ops", "diag", "create", "connector"]
}


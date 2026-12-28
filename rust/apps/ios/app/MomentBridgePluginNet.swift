// ── moment.net 网络面（宿主 API 二期线 B，
// 276 合批）：判定逐函数镜像契约单源
// bridge/contract/net-contract.mjs（规格
// bridge/contract/NET.md），传输认
// URLSession。分段开关 declare/confirm/
// transport 本批翻开；第五维授权默认关 +
// 按条目勾选 + 外发逐次确认仍为真门，开关
// 翻开只认能力在位不冒充已授权。凭据槽认
// 配置密钥面 resolveCredential：未填/未绑
// 回 net_credential_missing（确认前核，
// 不让用户白确认），不冒充可直发。
// Web 同形实现 plugin-host/net.js，
// conformance 同向量双端同判。

import Foundation
import SwiftUI
import UIKit
import Darwin

/// manifest net 声明一条（规范化真值：
/// methods/paths 排序去重、条目按条目键
/// 排序，与 Web validateDeclaration 同形）。
struct BridgePluginNetEntry {
    let host: String
    let methods: [String]
    let paths: [String]
    let credentialSlot: String
    let credentialIn: String
    let credentialHeader: String
    let purpose: String
    let redirects: String

    /// 条目键：第五维授权按条目勾选绑此键，
    /// 键内字段变更键即变、旧授权不沿用
    /// （purpose 为呈现文案不入键，NET.md）。
    var entryKey: String {
        [host, methods.sorted().joined(separator: "+"),
         paths.sorted().joined(separator: "+"),
         credentialSlot.isEmpty ? "-" : credentialSlot,
         credentialIn.isEmpty ? "-" : credentialIn,
         credentialHeader.isEmpty
            ? "-" : credentialHeader,
         redirects].joined(separator: "|")
    }
}

enum BridgePluginNet {
    // 分段开关（宿主侧，本批翻开）：declare
    // 解析/呈现声明、confirm 确认面在位、
    // transport URLSession 传输在位。任一关
    // 判定恒 net_feature_disabled。
    static let segmentDeclare = true
    static let segmentConfirm = true
    static let segmentTransport = true
    static var featuresEnabled: Bool {
        segmentDeclare && segmentConfirm
            && segmentTransport
    }
    static let maxEntries = 8
    static let maxPathsPerEntry = 8
    static let maxMethodsPerEntry = 5
    static let requestBodyBytes = 262144
    static let responseBodyBytes = 262144
    static let timeoutMs = 15000
    static let maxRequestsPerRun = 20
    static let confirmWaitMs = 180000
    static let confirmMaxPerRun = 20
    static let maxRedirects = 3
    static let purposeMaxChars = 120
    static let previewBodyChars = 500
    static let methods = ["GET", "POST", "PUT",
                          "PATCH", "DELETE"]
    static let errors = [
        "net_feature_disabled", "net_not_declared",
        "net_not_granted",
        "net_confirmation_declined",
        "net_confirmation_unavailable",
        "net_invalid_request", "net_host_blocked",
        "net_redirect_blocked",
        "net_credential_missing",
        "net_quota_exceeded",
        "net_request_too_large",
        "net_response_too_large", "net_timeout",
        "net_transport_failed",
        "net_cors_unreachable"]
    static let confirmSurface =
        "moment.safety.net-confirm"
    /// 授权勾选安全面（详情段总开关+条目
    /// Toggle）：界面操控不可代勾，与
    /// ai-grant 同级独立登记。
    static let grantSurface =
        "moment.safety.net-grant"

    private static func hasControl(_ s: String) -> Bool {
        s.unicodeScalars.contains {
            $0.value < 0x20 || $0.value == 0x7f
        }
    }
    private static func isLowerAlnum(
        _ c: Character) -> Bool {
        ("a"..."z").contains(c)
            || ("0"..."9").contains(c)
    }

    /// 精确域名判定（镜像契约 isBlockedHost）：
    /// 小写、含点、标签首尾字母数字，禁
    /// localhost/内网后缀/IP 字面量/坏 TLD。
    static func isBlockedHost(_ host: String) -> Bool {
        let labels = host.split(separator: ".",
                                omittingEmptySubsequences: false)
        guard labels.count >= 2,
              labels.allSatisfy({ label in
                  !label.isEmpty
                      && label.first.map(isLowerAlnum)
                          == true
                      && label.last.map(isLowerAlnum)
                          == true
                      && label.allSatisfy({
                          isLowerAlnum($0) || $0 == "-"
                      })
              })
        else { return true }
        if host == "localhost" { return true }
        let suffixes = [".local", ".internal", ".home",
                        ".lan", ".intranet", ".corp"]
        if suffixes.contains(where: {
            host.hasSuffix($0) }) { return true }
        if labels.allSatisfy({ label in
            label.allSatisfy({ ("0"..."9").contains($0) })
        }) { return true }
        let tld = String(labels.last ?? "")
        let tldOK = tld.count >= 2
            && tld.allSatisfy({ ("a"..."z").contains($0) })
        if !tldOK && !tld.hasPrefix("xn--") {
            return true
        }
        return false
    }

    private static func validPathTemplate(
        _ p: String, credentialIn: String) -> Bool {
        guard p.hasPrefix("/"), p.count <= 512,
              !hasControl(p),
              !p.contains(where: {
                  $0 == " " || $0 == "\\"
                      || $0 == "?" || $0 == "#"
                      || $0.isWhitespace
              })
        else { return false }
        let segs = p.split(separator: "/",
                           omittingEmptySubsequences: false)
            .dropFirst().map(String.init)
        if segs.contains(where: {
            $0.isEmpty || $0 == "." || $0 == ".."
        }) { return false }
        let credCount = p.components(
            separatedBy: "{credential}").count - 1
        if credentialIn == "path" {
            guard credCount == 1,
                  let seg = segs.first(where: {
                      $0.contains("{credential}")
                  })
            else { return false }
            let rest = seg.replacingOccurrences(
                of: "{credential}", with: "")
            guard rest.allSatisfy({
                isLowerAlnum($0)
                    || ("A"..."Z").contains($0)
                    || $0 == "." || $0 == "_"
                    || $0 == "~" || $0 == "-"
            }) else { return false }
        } else if credCount != 0 { return false }
        let rest = p.replacingOccurrences(
            of: "{credential}", with: "")
        if rest.contains("{") || rest.contains("}") {
            return false
        }
        if let star = segs.firstIndex(of: "*"),
           star != segs.count - 1 { return false }
        return true
    }

    /// manifest net 声明解析校验单点（镜像
    /// 契约 validateDeclaration）：缺省回 []，
    /// 任一不合规回 nil 整包拒（invalid_params
    /// "plugin net declaration invalid"）。
    /// legacy network 同在须同集、单独在位不
    /// 构成授权（空声明回 [] 不冒充）。
    static func parse(
        _ raw: Any?, network: [String]
    ) -> [BridgePluginNetEntry]? {
        guard let raw else { return [] }
        guard let items = raw as? [Any],
              !items.isEmpty,
              items.count <= maxEntries
        else { return nil }
        var entries: [BridgePluginNetEntry] = []
        var seen: Set<String> = []
        for item in items {
            guard let e = item as? [String: Any]
            else { return nil }
            func str(_ k: String) -> String {
                (e[k] as? String) ?? ""
            }
            func strList(_ k: String) -> [String]? {
                guard let list = e[k] as? [Any]
                else { return nil }
                var out: [String] = []
                for v in list {
                    guard let s = v as? String
                    else { return nil }
                    if !out.contains(s) { out.append(s) }
                }
                return out
            }
            let host = str("host")
            guard !isBlockedHost(host),
                  let methodList = strList("methods"),
                  !methodList.isEmpty,
                  methodList.count <= maxMethodsPerEntry,
                  methodList.allSatisfy({
                      methods.contains($0) })
            else { return nil }
            let slot = str("credentialSlot")
            let credIn = str("credentialIn")
            guard slot.isEmpty == credIn.isEmpty
            else { return nil }
            if !slot.isEmpty {
                let scalars = Array(slot.unicodeScalars)
                guard scalars.count <= 64,
                      let first = scalars.first,
                      (0x41...0x5a).contains(first.value)
                          || (0x61...0x7a)
                              .contains(first.value),
                      scalars.allSatisfy({
                          (0x41...0x5a).contains($0.value)
                              || (0x61...0x7a)
                                  .contains($0.value)
                              || (0x30...0x39)
                                  .contains($0.value)
                              || $0.value == 0x5f
                              || $0.value == 0x2e
                              || $0.value == 0x2d
                      })
                else { return nil }
            }
            guard credIn.isEmpty
                    || ["bearer", "header", "path"]
                        .contains(credIn)
            else { return nil }
            var credHeader = ""
            if credIn == "header" {
                credHeader = str("credentialHeader")
                let scalars =
                    Array(credHeader.unicodeScalars)
                guard !scalars.isEmpty,
                      scalars.count <= 64,
                      let first = scalars.first,
                      (0x41...0x5a).contains(first.value)
                          || (0x61...0x7a)
                              .contains(first.value),
                      scalars.allSatisfy({
                          (0x41...0x5a).contains($0.value)
                              || (0x61...0x7a)
                                  .contains($0.value)
                              || (0x30...0x39)
                                  .contains($0.value)
                              || $0.value == 0x2d
                      }),
                      !["authorization", "cookie", "host"]
                          .contains(
                              credHeader.lowercased())
                else { return nil }
            }
            guard let pathList = strList("paths"),
                  !pathList.isEmpty,
                  pathList.count <= maxPathsPerEntry,
                  pathList.allSatisfy({
                      validPathTemplate($0,
                                        credentialIn: credIn)
                  })
            else { return nil }
            let purpose = str("purpose")
            guard !purpose.isEmpty,
                  !hasControl(purpose),
                  purpose.unicodeScalars.count
                      <= purposeMaxChars
            else { return nil }
            let redirects = (e["redirects"] as? String)
                ?? (e["redirects"] == nil ? "none" : "")
            guard ["none", "same-host"]
                    .contains(redirects)
            else { return nil }
            let entry = BridgePluginNetEntry(
                host: host,
                methods: methodList.sorted(),
                paths: pathList.sorted(),
                credentialSlot: slot,
                credentialIn: credIn,
                credentialHeader: credHeader,
                purpose: purpose, redirects: redirects)
            guard seen.insert(entry.entryKey).inserted
            else { return nil }
            entries.append(entry)
        }
        if !network.isEmpty {
            let declared = Array(Set(
                entries.map(\.host))).sorted()
            guard declared
                    == Array(Set(network)).sorted()
            else { return nil }
        }
        return entries.sorted {
            $0.entryKey < $1.entryKey
        }
    }

    /// JSON 字符串转义（与 JS JSON.stringify
    /// 同式：引号/反斜杠/控制字符转义，其余
    /// Unicode 原文），签名规范段单点用。
    private static func jsonString(
        _ s: String) -> String {
        var out = "\""
        for scalar in s.unicodeScalars {
            switch scalar.value {
            case 0x22: out += "\\\""
            case 0x5c: out += "\\\\"
            case 0x08: out += "\\b"
            case 0x0c: out += "\\f"
            case 0x0a: out += "\\n"
            case 0x0d: out += "\\r"
            case 0x09: out += "\\t"
            case 0x00...0x1f:
                out += String(format: "\\u%04x",
                              scalar.value)
            default:
                out.unicodeScalars.append(scalar)
            }
        }
        return out + "\""
    }
    private static func jsonStringList(
        _ list: [String]) -> String {
        "[" + list.sorted().map(jsonString)
            .joined(separator: ",") + "]"
    }

    /// 签名载荷 net2 规范段（镜像契约
    /// canonicalNetSegment）：声明在位才追加，
    /// 段序 ui/net/share/cfg/icon 之后、尾
    /// 换行之前；无声明不占位旧包不变。
    static func canonicalSegment(
        _ entries: [BridgePluginNetEntry]) -> String {
        guard !entries.isEmpty else { return "" }
        let lines = entries.map { e in
            "{\"host\":" + jsonString(e.host)
                + ",\"methods\":"
                + jsonStringList(e.methods)
                + ",\"paths\":"
                + jsonStringList(e.paths)
                + ",\"credentialSlot\":"
                + jsonString(e.credentialSlot)
                + ",\"credentialIn\":"
                + jsonString(e.credentialIn)
                + ",\"credentialHeader\":"
                + jsonString(e.credentialHeader)
                + ",\"purpose\":"
                + jsonString(e.purpose)
                + ",\"redirects\":"
                + jsonString(e.redirects) + "}"
        }.sorted()
        return "\nnet2:" + lines.joined(separator: ";")
    }

    // ── 第五维授权存储（本机账，默认全关）──
    // 形 {<pluginId>:{net,entries,policy}} 与
    // Web 同形；插件详情段（总开关+逐条目
    // 勾选）经 saveGrant 写，安装确认只明示
    // 不代勾（同 AI/命令位/触发先例），本面
    // 只认现读真值，无远程开启面。
    // 卸载 clearGrant 随删。
    struct Grants {
        var net = false
        var entries: [String] = []
        var policy: [String: String] = [:]
    }
    private static let grantsKey =
        "bridgePluginNetGrantsV1"
    private static func grantBook()
        -> [String: Any] {
        guard let raw = UserDefaults.standard
                .string(forKey: grantsKey),
              let book = BridgeJSON.parseObject(raw)
        else { return [:] }
        return book
    }
    static func loadGrants(pluginId: String) -> Grants {
        guard let rec = grantBook()[pluginId]
                as? [String: Any]
        else { return Grants() }
        var grants = Grants()
        if let netNum = rec["net"] as? NSNumber {
            grants.net = netNum.boolValue
                && String(cString: netNum.objCType)
                    == "c"
        }
        grants.entries = (rec["entries"] as? [Any])?
            .compactMap { $0 as? String } ?? []
        grants.policy = (rec["policy"]
            as? [String: String]) ?? [:]
        return grants
    }
    static func saveGrant(
        pluginId: String, grants: Grants) {
        var book = grantBook()
        book[pluginId] = [
            "net": grants.net,
            "entries": grants.entries,
            "policy": grants.policy,
        ] as [String: Any]
        if let raw = BridgeJSON.stringify(book) {
            UserDefaults.standard.set(
                raw, forKey: grantsKey)
        }
        DiagLog.shared.log(.info,
            "PLUGIN net grant "
            + (grants.net ? "on" : "off")
            + " entries=\(grants.entries.count)"
            + " id=\(pluginId) src=plugin:\(pluginId)")
    }
    static func clearGrant(pluginId: String) {
        var book = grantBook()
        guard book.removeValue(forKey: pluginId)
                != nil
        else { return }
        if let raw = BridgeJSON.stringify(book) {
            UserDefaults.standard.set(
                raw, forKey: grantsKey)
        }
    }

    /// 凭据槽解析单点：认配置密钥面
    /// resolveCredential（单 secret 字段
    /// 默认绑定全部槽；未填/未绑回 nil，
    /// 调用方回 net_credential_missing
    /// 明示）。明文只供宿主拼装，不回脚本、
    /// 不记日志。
    static func credential(
        manifest: BridgePluginManifest,
        slot: String) -> String? {
        switch BridgePluginConfigStore
            .resolveCredential(manifest, slot: slot) {
        case .success(let value): return value
        case .failure: return nil
        }
    }

    /// 一次外发请求（插件面入参规范形）。
    struct Request {
        var host = ""
        var method = ""
        var path = ""
        var query: [String: String] = [:]
        var queryValid = true
        var headers: [String: String] = [:]
        var headersValid = true
        var bodyText = ""
        var bodyValid = true
        var bodyIsJSON = false
        var credentialSlot = ""
    }
    static func parseRequest(
        _ args: [String: Any]) -> Request {
        var req = Request()
        req.host = (args["host"] as? String) ?? ""
        req.method = (args["method"] as? String) ?? ""
        req.path = (args["path"] as? String) ?? ""
        req.credentialSlot =
            (args["credentialSlot"] as? String) ?? ""
        if let rawQuery = args["query"] {
            guard let query = rawQuery
                    as? [String: Any]
            else { req.queryValid = false; return req }
            for (k, v) in query {
                guard let s = v as? String
                else { req.queryValid = false; break }
                req.query[k] = s
            }
        }
        if let rawHeaders = args["headers"] {
            guard let headers = rawHeaders
                    as? [String: Any]
            else { req.headersValid = false; return req }
            for (k, v) in headers {
                guard let s = v as? String
                else { req.headersValid = false; break }
                req.headers[k] = s
            }
        }
        if let body = args["body"] {
            if body is NSNull {
                req.bodyText = ""
            } else if let s = body as? String {
                req.bodyText = s
            } else if let data = try? JSONSerialization
                .data(withJSONObject: body,
                      options: [.sortedKeys,
                                .fragmentsAllowed]),
                let s = String(data: data,
                               encoding: .utf8) {
                req.bodyText = s
                req.bodyIsJSON = true
            } else {
                req.bodyValid = false
            }
        }
        return req
    }

    /// 确认面预览（宿主原生渲染唯一入参）：
    /// 凭据只显槽名、路径打码、query 只显
    /// 键名、正文截断明示。
    struct Preview {
        let pluginId: String
        let pluginName: String
        let host: String
        let method: String
        let pathDisplay: String
        let queryKeys: [String]
        let purpose: String
        let credentialSlot: String
        let bodyBytes: Int
        let bodyPreview: String
        let bodyTruncated: Bool
    }
    static func buildPreview(
        manifest: BridgePluginManifest,
        entry: BridgePluginNetEntry,
        request: Request) -> Preview {
        let scalars = Array(
            request.bodyText.unicodeScalars)
        return Preview(
            pluginId: manifest.id,
            pluginName: manifest.name,
            host: entry.host, method: request.method,
            pathDisplay: request.path
                .replacingOccurrences(
                    of: "{credential}", with: "•••"),
            queryKeys: request.query.keys.sorted(),
            purpose: entry.purpose,
            credentialSlot: entry.credentialSlot,
            bodyBytes: request.bodyText.utf8.count,
            bodyPreview: String(String.UnicodeScalarView(
                scalars.prefix(previewBodyChars))),
            bodyTruncated:
                scalars.count > previewBodyChars)
    }

    enum Outcome {
        case allow(BridgePluginNetEntry, Preview)
        case confirm(BridgePluginNetEntry, Preview)
        case deny(String)
    }
    private static func pathMatches(
        template: String, path: String,
        exactOnly: Bool) -> Bool {
        if template.hasSuffix("/*") {
            let prefix = String(template.dropLast())
            guard path.hasPrefix(prefix),
                  path.count > prefix.count
            else { return false }
            return !path.dropFirst(prefix.count)
                .split(separator: "/",
                       omittingEmptySubsequences: false)
                .contains {
                    $0.isEmpty || $0 == "." || $0 == ".."
                }
        }
        if template == path { return true }
        guard !exactOnly,
              template.contains("{credential}")
        else { return false }
        let tSegs = template.split(
            separator: "/",
            omittingEmptySubsequences: false)
        let pSegs = path.split(
            separator: "/",
            omittingEmptySubsequences: false)
        guard tSegs.count == pSegs.count
        else { return false }
        for (t, p) in zip(tSegs, pSegs) {
            if t.contains("{credential}") {
                let parts = t.components(
                    separatedBy: "{credential}")
                guard parts.count == 2,
                      p.hasPrefix(parts[0]),
                      p.hasSuffix(parts[1]),
                      p.count > parts[0].count
                          + parts[1].count
                else { return false }
            } else if t != p { return false }
        }
        return true
    }

    /// 授权判定单点（镜像契约
    /// authorizeNetRequest）：分段开关 →
    /// 声明 → 请求形态 → 第五维授权 → 确认
    /// 策略；传输层只消费 allow/confirm 后
    /// 确认，不得另立放行路。
    static func authorize(
        manifest: BridgePluginManifest,
        request: Request, grants: Grants,
        foreground: Bool) -> Outcome {
        guard featuresEnabled else {
            return .deny("net_feature_disabled")
        }
        guard !manifest.net.isEmpty else {
            return .deny("net_not_declared")
        }
        if isBlockedHost(request.host) {
            return .deny("net_host_blocked")
        }
        guard methods.contains(request.method),
              request.path.hasPrefix("/"),
              !hasControl(request.path),
              !request.path.contains(where: {
                  $0 == " " || $0 == "\\"
                      || $0 == "?" || $0 == "#"
                      || $0.isWhitespace
              })
        else { return .deny("net_invalid_request") }
        guard let entry = manifest.net.first(where: {
            $0.host == request.host
                && $0.methods.contains(request.method)
                && $0.paths.contains {
                    pathMatches(template: $0,
                                path: request.path,
                                exactOnly: true)
                }
        }) else { return .deny("net_not_declared") }
        guard request.credentialSlot
                == entry.credentialSlot
        else { return .deny("net_not_declared") }
        let credQuery: Set<String> = [
            "access_token", "accesstoken", "api_key",
            "apikey", "token", "secret", "password",
            "auth", "authorization", "key"]
        guard request.queryValid,
              request.query.allSatisfy({ k, v in
                  !credQuery.contains(k.lowercased())
                      && !hasControl(k)
                      && !hasControl(v)
              })
        else { return .deny("net_invalid_request") }
        let pluginHeaders: Set<String> = [
            "accept", "content-type",
            "accept-language"]
        guard request.headersValid,
              request.headers.allSatisfy({ k, v in
                  pluginHeaders.contains(k.lowercased())
                      && !hasControl(v)
              })
        else { return .deny("net_invalid_request") }
        guard request.bodyValid else {
            return .deny("net_invalid_request")
        }
        if request.method == "GET",
           !request.bodyText.isEmpty {
            return .deny("net_invalid_request")
        }
        guard request.bodyText.utf8.count
                <= requestBodyBytes
        else { return .deny("net_request_too_large") }
        guard grants.net,
              grants.entries.contains(entry.entryKey)
        else { return .deny("net_not_granted") }
        let preview = buildPreview(
            manifest: manifest, entry: entry,
            request: request)
        guard foreground else {
            return .deny(
                "net_confirmation_unavailable")
        }
        if grants.policy[entry.entryKey]
            == "granted" {
            return .allow(entry, preview)
        }
        return .confirm(entry, preview)
    }

    /// 重定向校验（镜像契约 validateRedirect）：
    /// 换域/降 http/userinfo/非 443 恒拒；
    /// same-host 声明内同法 ≤3 跳才跟随，
    /// 其余回 3xx 本体。
    static func validateRedirect(
        entry: BridgePluginNetEntry, method: String,
        location: String, hops: Int
    ) -> (follow: Bool, code: String?,
          path: String?, query: String?) {
        guard let url = URL(string: location),
              let comps = URLComponents(
                  url: url, resolvingAgainstBaseURL: false)
        else { return (false, "net_redirect_blocked",
                       nil, nil) }
        guard comps.scheme == "https",
              comps.user == nil, comps.password == nil,
              comps.port == nil || comps.port == 443,
              comps.host == entry.host,
              !isBlockedHost(comps.host ?? "")
        else { return (false, "net_redirect_blocked",
                       nil, nil) }
        let path = comps.percentEncodedPath
        guard entry.redirects == "same-host",
              hops < maxRedirects,
              entry.methods.contains(method),
              entry.paths.contains(where: {
                  pathMatches(template: $0, path: path,
                              exactOnly: false)
              })
        else { return (false, nil, nil, nil) }
        return (true, nil, path,
                comps.percentEncodedQuery)
    }

    /// capabilities 加性面（镜像契约
    /// netCapability）：features 只认分段，
    /// 授权/声明如实另回。
    static func capability(
        manifest: BridgePluginManifest,
        grants: Grants
    ) -> (featuresNet: Bool, grantsNet: Bool,
          net: [String: Any]) {
        let effective = manifest.net.filter {
            grants.net
                && grants.entries.contains($0.entryKey)
        }
        let net: [String: Any] = [
            "declared": manifest.net.map { e in
                ["host": e.host, "methods": e.methods,
                 "paths": e.paths,
                 "credentialSlot":
                    e.credentialSlot.isEmpty
                        ? NSNull() : e.credentialSlot,
                 "purpose": e.purpose]
                    as [String: Any]
            },
            "grantedHosts": Array(Set(
                effective.map(\.host))).sorted(),
            "confirmPolicy": "always",
            "transport": "urlsession",
            "cors": NSNull(),
            "limits": [
                "requestBodyBytes": requestBodyBytes,
                "responseBodyBytes": responseBodyBytes,
                "timeoutMs": timeoutMs,
                "maxRequestsPerRun":
                    maxRequestsPerRun,
            ] as [String: Any],
        ]
        return (featuresEnabled, grants.net, net)
    }

    // ── 确认面原生渲染 ──
    enum ConfirmResult {
        case accepted, declined, unavailable
    }
    /// 确认面单点：系统 alert 呈现 preview
    /// 全字段（凭据只显槽名、路径打码、正文
    /// 截断明示），安全面标记
    /// moment.safety.net-confirm 使界面操控
    /// 不可驱动；无呈现面回 unavailable。
    static func presentConfirm(
        _ preview: Preview, from top: UIViewController,
        completion: @escaping (ConfirmResult) -> Void
    ) {
        var lines = [
            Lang.t("bridge.plugin_net_purpose")
                + preview.purpose,
            Lang.t("bridge.plugin_net_target")
                + preview.method + " " + preview.host
                + preview.pathDisplay,
        ]
        if !preview.queryKeys.isEmpty {
            lines.append(
                Lang.t("bridge.plugin_net_query_keys")
                    + preview.queryKeys
                        .joined(separator: ", "))
        }
        if !preview.credentialSlot.isEmpty {
            lines.append(
                Lang.t("bridge.plugin_net_credential")
                    + preview.credentialSlot)
        }
        lines.append(String(
            format: Lang.t("bridge.plugin_net_body"),
            preview.bodyBytes))
        if !preview.bodyPreview.isEmpty {
            lines.append(preview.bodyPreview)
        }
        if preview.bodyTruncated {
            lines.append(Lang.t(
                "bridge.plugin_net_body_truncated"))
        }
        let alert = UIAlertController(
            title: String(
                format: Lang.t(
                    "bridge.plugin_net_confirm"),
                preview.pluginName.isEmpty
                    ? preview.pluginId
                    : preview.pluginName),
            message: lines.joined(separator: "\n"),
            preferredStyle: .alert)
        alert.view.accessibilityIdentifier =
            confirmSurface
        alert.addAction(UIAlertAction(
            title: Lang.t("action.cancel"),
            style: .cancel) { _ in
            completion(.declined)
        })
        alert.addAction(UIAlertAction(
            title: Lang.t("bridge.plugin_net_send"),
            style: .default) { _ in
            completion(.accepted)
        })
        top.present(alert, animated: true)
    }
}

// ── 详情页 net 段（第五维授权总开关+逐条
// 目勾选，默认关）：状态真源授权账现读，
// 控件安全面标记 moment.safety.net-grant，
// 界面操控不可代勾。无 net 声明整段不呈
// 现（legacy network 单独在位不构成授权，
// 声明行在权限卡明示）。关总开关保留条目
// 勾选（再开恢复，判定仍双门）；写前裁剪
// 到当前声明 entryKey 集，旧键不复活。
struct BridgePluginNetSection: View {
    @EnvironmentObject private var langStore: LangStore
    let item: BridgePluginInstalled
    var embedded = false
    final class NetSectionUI: ObservableObject {
        @Published var revision = 0
    }
    @StateObject private var ui = NetSectionUI()

    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .headline)
    }

    var body: some View {
        let entries = item.package.manifest.net
        if !entries.isEmpty {
            let grants = BridgePluginNet
                .loadGrants(pluginId: item.id)
            VStack(alignment: .leading,
                   spacing: 10) {
                Text(Lang.t("bridge.plugin_net_title"))
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                Text(Lang.t("bridge.plugin_net_note"))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                HStack {
                    Text(Lang.t(
                        "bridge.plugin_net_grant"))
                        .font(FontFactory.font(
                            size: f14, weight: .regular))
                        .foregroundStyle(T.textMain)
                    Spacer()
                    Toggle("", isOn: Binding(
                        get: { grants.net },
                        set: { on in
                            write(entries: entries,
                                  net: on,
                                  checked: Set(
                                      grants.entries),
                                  policy: grants.policy)
                        }))
                        .labelsHidden()
                        .tint(T.switchOn)
                        .accessibilityIdentifier(
                            BridgePluginNet.grantSurface)
                        .accessibilityLabel(Lang.t(
                            "bridge.plugin_net_grant"))
                }
                ForEach(entries, id: \.entryKey) {
                    entry in
                    HStack(alignment: .top) {
                        VStack(alignment: .leading,
                               spacing: 2) {
                            Text(entry.host)
                                .font(FontFactory.font(
                                    size: f14,
                                    weight: .bold))
                                .foregroundStyle(
                                    T.textMain)
                            Text(entry.methods
                                    .joined(separator: "/")
                                + " "
                                + entry.paths
                                    .joined(separator: " "))
                                .font(FontFactory.font(
                                    size: f12,
                                    weight: .regular))
                                .foregroundStyle(
                                    T.textSecondary)
                            Text(Lang.t(
                                    "bridge.plugin_net_purpose")
                                + entry.purpose)
                                .font(FontFactory.font(
                                    size: f12,
                                    weight: .regular))
                                .foregroundStyle(
                                    T.textSecondary)
                            if !entry.credentialSlot
                                .isEmpty {
                                Text(Lang.t(
                                        "bridge.plugin_net_credential")
                                    + entry.credentialSlot)
                                    .font(FontFactory.font(
                                        size: f12,
                                        weight: .regular))
                                    .foregroundStyle(
                                        T.textSecondary)
                            }
                        }
                        Spacer()
                        Toggle("", isOn: Binding(
                            get: {
                                grants.entries.contains(
                                    entry.entryKey)
                            },
                            set: { on in
                                var checked = Set(
                                    grants.entries)
                                if on {
                                    checked.insert(
                                        entry.entryKey)
                                } else {
                                    checked.remove(
                                        entry.entryKey)
                                }
                                write(
                                    entries: entries,
                                    net: grants.net,
                                    checked: checked,
                                    policy: grants.policy)
                            }))
                            .labelsHidden()
                            .tint(T.switchOn)
                            .disabled(!grants.net)
                            .accessibilityIdentifier(
                                BridgePluginNet
                                    .grantSurface)
                            .accessibilityLabel(entry.host)
                    }
                    .opacity(grants.net ? 1 : 0.55)
                }
            }
            .modifier(PluginDetailEmbedded(
                embedded: embedded))
            .accessibilityIdentifier(
                BridgePluginNet.grantSurface)
        }
    }

    private func write(
        entries: [BridgePluginNetEntry],
        net: Bool, checked: Set<String>,
        policy: [String: String]) {
        let declared = Set(entries.map(\.entryKey))
        var grants = BridgePluginNet.Grants()
        grants.net = net
        grants.entries = checked
            .intersection(declared).sorted()
        grants.policy = policy.filter {
            declared.contains($0.key)
        }
        BridgePluginNet.saveGrant(
            pluginId: item.id, grants: grants)
        ui.revision += 1
    }
}

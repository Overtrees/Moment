// ── moment.net iOS 传输层（URLSession）：
// 只消费 BridgePluginNet.authorize 的
// allow/confirm 后确认结果，不另立放行路。
// HTTPS-only 443、系统 TLS 不降级、无
// cookie 存储、禁用缓存、响应体流式上限
// 256KiB、单请求超时 15s（含重定向跳）、
// 重定向手动校验（validateRedirect 单源，
// 跟随跳凭据按声明重注入不透传响应头）。
// 解析地址须公网：连接前 getaddrinfo 全
// 地址私网校验（任一私网即拒）；解析时点
// 与连接时点之间 DNS 重绑定残余风险如实
// 登记（NET.md §7），URLSession 无固定
// 解析结果的公开 API，不冒充已根治。

import Foundation
import Darwin

extension BridgePluginNet {
    /// 凭据路径段编码：段分隔/查询/片段
    /// 字符必编码，冒号保留（Telegram bot
    /// token 形 <id>:<secret> 段内合法）。
    private static func encodeCredential(
        _ value: String) -> String {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~:")
        return value.addingPercentEncoding(
            withAllowedCharacters: allowed) ?? ""
    }

    private static func buildURL(
        entry: BridgePluginNetEntry,
        request: Request, credential: String?,
        redirectPath: String?,
        redirectQuery: String?) -> URL? {
        var path = redirectPath ?? request.path
        if entry.credentialIn == "path",
           let credential {
            if redirectPath != nil {
                // 跟随跳凭据按声明重注入：定位
                // 模板占位段整段重建，不透传
                // Location 里的凭据原文。
                if let template = entry.paths.first(
                    where: {
                        $0.contains("{credential}")
                    }) {
                    let tSegs = template.split(
                        separator: "/",
                        omittingEmptySubsequences: false)
                        .map(String.init)
                    var pSegs = path.split(
                        separator: "/",
                        omittingEmptySubsequences: false)
                        .map(String.init)
                    if let at = tSegs.firstIndex(where: {
                        $0.contains("{credential}")
                    }), at < pSegs.count {
                        pSegs[at] = tSegs[at]
                            .replacingOccurrences(
                                of: "{credential}",
                                with: encodeCredential(
                                    credential))
                        path = pSegs.joined(
                            separator: "/")
                    }
                }
            } else {
                path = path.replacingOccurrences(
                    of: "{credential}",
                    with: encodeCredential(credential))
            }
        }
        var comps = URLComponents()
        comps.scheme = "https"
        comps.host = entry.host
        comps.port = 443
        comps.percentEncodedPath = path
            .addingPercentEncoding(
                withAllowedCharacters:
                    .urlPathAllowed) ?? path
        if redirectPath != nil {
            comps.percentEncodedQuery = redirectQuery
        } else if !request.query.isEmpty {
            comps.queryItems = request.query.keys
                .sorted().map {
                    URLQueryItem(
                        name: $0,
                        value: request.query[$0])
                }
        }
        return comps.url
    }

    /// 解析地址公网校验：getaddrinfo 全地址
    /// 逐一判私网/环回/链路本地/组播/保留，
    /// 任一命中或解析失败回 false（调用方
    /// net_host_blocked，不降级直连）。
    static func resolvesToPublicAddress(
        host: String) -> Bool {
        var hints = addrinfo()
        hints.ai_family = AF_UNSPEC
        hints.ai_socktype = SOCK_STREAM
        var result: UnsafeMutablePointer<addrinfo>?
        guard getaddrinfo(host, "443", &hints,
                          &result) == 0,
              let first = result
        else { return false }
        defer { freeaddrinfo(first) }
        var node: UnsafeMutablePointer<addrinfo>? =
            first
        var sawAddress = false
        while let current = node {
            sawAddress = true
            if let addr = current.pointee.ai_addr {
                if current.pointee.ai_family == AF_INET {
                    let sin = addr.withMemoryRebound(
                        to: sockaddr_in.self,
                        capacity: 1) { $0.pointee }
                    let raw = UInt32(
                        bigEndian: sin.sin_addr.s_addr)
                    if isPrivateIPv4(raw) {
                        return false
                    }
                } else if current.pointee.ai_family
                    == AF_INET6 {
                    let sin6 = addr.withMemoryRebound(
                        to: sockaddr_in6.self,
                        capacity: 1) { $0.pointee }
                    var bytes = sin6.sin6_addr
                    let octets = withUnsafeBytes(
                        of: &bytes) { Array($0) }
                    if isPrivateIPv6(octets) {
                        return false
                    }
                } else {
                    return false
                }
            }
            node = current.pointee.ai_next
        }
        return sawAddress
    }
    private static func isPrivateIPv4(
        _ raw: UInt32) -> Bool {
        let a = UInt8(raw >> 24)
        let b = UInt8((raw >> 16) & 0xff)
        switch a {
        case 0, 10, 127: return true
        case 169: return b == 254
        case 172: return (16...31).contains(b)
        case 192:
            return b == 168 || b == 0
        case 198:
            return b == 18 || b == 19 || b == 51
        case 203: return b == 0
        default: return a >= 224
        }
    }
    private static func isPrivateIPv6(
        _ o: [UInt8]) -> Bool {
        guard o.count == 16 else { return true }
        if o.allSatisfy({ $0 == 0 }) { return true }
        // ::1 环回
        if o.dropLast().allSatisfy({ $0 == 0 }),
           o[15] == 1 { return true }
        // fe80::/10 链路本地、fc00::/7 唯一本地
        if o[0] == 0xfe, (o[1] & 0xc0) == 0x80 {
            return true
        }
        if (o[0] & 0xfe) == 0xfc { return true }
        // ff00::/8 组播、2001:db8::/32 文档段
        if o[0] == 0xff { return true }
        if o[0] == 0x20, o[1] == 0x01,
           o[2] == 0x0d, o[3] == 0xb8 { return true }
        // ::ffff:a.b.c.d 映射形认内嵌 v4
        if o[0..<10].allSatisfy({ $0 == 0 }),
           o[10] == 0xff, o[11] == 0xff {
            let raw = (UInt32(o[12]) << 24)
                | (UInt32(o[13]) << 16)
                | (UInt32(o[14]) << 8)
                | UInt32(o[15])
            return isPrivateIPv4(raw)
        }
        return false
    }

    /// 同步传输单点（插件线程阻塞等回执，
    /// 同 share/confirm 口径）：回
    /// {status,headers:{"content-type"},
    /// bodyText}；4xx/5xx 原样回不抛错，
    /// 契约/传输错误回 BridgeToolError 带
    /// NET.md §6 码。重定向默认回 3xx 本体，
    /// same-host 声明才跟随 ≤3 跳。
    static func perform(
        entry: BridgePluginNetEntry,
        request: Request, credential: String?
    ) -> Result<[String: Any], BridgeToolError> {
        func fail(_ code: String, _ msg: String)
            -> Result<[String: Any], BridgeToolError> {
            .failure(BridgeToolError(
                code: code, message: msg))
        }
        guard resolvesToPublicAddress(
            host: entry.host)
        else {
            return fail("net_host_blocked",
                        "host resolves to a "
                        + "non-public address")
        }
        let deadline = Date().addingTimeInterval(
            Double(timeoutMs) / 1000)
        var redirectPath: String?
        var redirectQuery: String?
        var hops = 0
        while true {
            let remain = deadline.timeIntervalSinceNow
            guard remain > 0 else {
                return fail("net_timeout",
                            "net request timed out")
            }
            guard let url = buildURL(
                entry: entry, request: request,
                credential: credential,
                redirectPath: redirectPath,
                redirectQuery: redirectQuery)
            else {
                return fail("net_invalid_request",
                            "net url build failed")
            }
            var req = URLRequest(url: url)
            req.httpMethod = request.method
            req.timeoutInterval = remain
            req.cachePolicy =
                .reloadIgnoringLocalCacheData
            for (k, v) in request.headers {
                req.setValue(v, forHTTPHeaderField: k)
            }
            if !request.bodyText.isEmpty {
                req.httpBody = Data(
                    request.bodyText.utf8)
                // 对象正文默认 JSON（同 Web）；
                // 字符串正文不擅自标型。
                if request.bodyIsJSON,
                   req.value(forHTTPHeaderField:
                        "Content-Type") == nil {
                    req.setValue(
                        "application/json",
                        forHTTPHeaderField:
                            "Content-Type")
                }
            }
            if entry.credentialIn == "bearer",
               let credential {
                req.setValue("Bearer " + credential,
                             forHTTPHeaderField:
                                "Authorization")
            } else if entry.credentialIn == "header",
                      let credential {
                req.setValue(credential,
                             forHTTPHeaderField:
                                entry.credentialHeader)
            }
            let runner = NetTransportRunner()
            let outcome = runner.run(
                request: req, timeout: remain)
            switch outcome {
            case .failure(let error):
                return .failure(error)
            case .success(let resp):
                if (300..<400).contains(resp.status),
                   let location = resp.location {
                    let absolute = URL(
                        string: location,
                        relativeTo: url)?.absoluteString
                        ?? location
                    let verdict = validateRedirect(
                        entry: entry,
                        method: request.method,
                        location: absolute, hops: hops)
                    if let code = verdict.code {
                        return fail(code, code)
                    }
                    if verdict.follow {
                        hops += 1
                        redirectPath = verdict.path
                        redirectQuery = verdict.query
                        continue
                    }
                }
                return .success([
                    "status": resp.status,
                    "headers": [
                        "content-type":
                            resp.contentType
                                ?? NSNull(),
                    ] as [String: Any],
                    "bodyText": resp.bodyText,
                ])
            }
        }
    }
}

/// URLSession 单跳执行器：手动重定向
/// （delegate 截停回本体）、响应体流式
/// 上限、完成信号量。一次运行一实例，
/// session 用后失效不复用连接池凭据面。
private final class NetTransportRunner: NSObject,
    URLSessionDataDelegate {
    struct Response {
        let status: Int
        let contentType: String?
        let location: String?
        let bodyText: String
    }
    private let sem = DispatchSemaphore(value: 0)
    private var data = Data()
    private var httpResponse: HTTPURLResponse?
    private var failure: BridgeToolError?
    private var finished = false
    private let lock = NSLock()

    func run(request: URLRequest, timeout: TimeInterval)
        -> Result<Response, BridgeToolError> {
        let config = URLSessionConfiguration.ephemeral
        config.httpCookieStorage = nil
        config.httpShouldSetCookies = false
        config.urlCache = nil
        config.requestCachePolicy =
            .reloadIgnoringLocalCacheData
        config.timeoutIntervalForRequest = timeout
        config.timeoutIntervalForResource = timeout
        let session = URLSession(
            configuration: config, delegate: self,
            delegateQueue: nil)
        let task = session.dataTask(with: request)
        task.resume()
        let waited = sem.wait(
            timeout: .now() + timeout + 1)
        session.invalidateAndCancel()
        if waited == .timedOut {
            return .failure(BridgeToolError(
                code: "net_timeout",
                message: "net request timed out"))
        }
        if let failure { return .failure(failure) }
        guard let httpResponse else {
            return .failure(BridgeToolError(
                code: "net_transport_failed",
                message: "net transport failed"))
        }
        func header(_ name: String) -> String? {
            for (k, v) in httpResponse.allHeaderFields {
                if let key = k as? String,
                   key.lowercased() == name,
                   let value = v as? String {
                    return value
                }
            }
            return nil
        }
        return .success(Response(
            status: httpResponse.statusCode,
            contentType: header("content-type"),
            location: header("location"),
            bodyText: String(
                data: data, encoding: .utf8) ?? ""))
    }

    func urlSession(
        _ session: URLSession, dataTask: URLSessionDataTask,
        didReceive response: URLResponse,
        completionHandler: @escaping (
            URLSession.ResponseDisposition) -> Void
    ) {
        httpResponse = response as? HTTPURLResponse
        completionHandler(.allow)
    }
    func urlSession(
        _ session: URLSession, dataTask: URLSessionDataTask,
        didReceive data: Data
    ) {
        lock.lock()
        self.data.append(data)
        let over = self.data.count
            > BridgePluginNet.responseBodyBytes
        lock.unlock()
        if over {
            failure = BridgeToolError(
                code: "net_response_too_large",
                message: "response body exceeds "
                    + "\(BridgePluginNet.responseBodyBytes)"
                    + " bytes")
            dataTask.cancel()
        }
    }
    func urlSession(
        _ session: URLSession, task: URLSessionTask,
        willPerformHTTPRedirection response: HTTPURLResponse,
        newRequest request: URLRequest,
        completionHandler: @escaping (
            URLRequest?) -> Void
    ) {
        // 手动重定向：截停回 3xx 本体，跟随
        // 与否认 validateRedirect 单源判定。
        httpResponse = response
        completionHandler(nil)
    }
    func urlSession(
        _ session: URLSession, task: URLSessionTask,
        didCompleteWithError error: Error?
    ) {
        lock.lock()
        if finished {
            lock.unlock()
            return
        }
        finished = true
        lock.unlock()
        if let error, failure == nil {
            let nsError = error as NSError
            if nsError.domain == NSURLErrorDomain,
               nsError.code == NSURLErrorTimedOut {
                failure = BridgeToolError(
                    code: "net_timeout",
                    message: "net request timed out")
            } else if nsError.domain
                == NSURLErrorDomain,
                nsError.code == NSURLErrorCancelled,
                httpResponse != nil {
                // 重定向截停/超限取消：超限已
                // 置 failure，截停认本体回。
            } else {
                failure = BridgeToolError(
                    code: "net_transport_failed",
                    message: "net transport failed")
            }
        }
        sem.signal()
    }
}

extension BridgePluginNet {
    /// 单次外发会话单点（宿主 PluginRunSession
    /// 薄接线调用）：判定 → 凭据确认前核 →
    /// 逐次确认 → 传输，门序与 Web net.js
    /// createNet 同式。回信封 JSON 与耗时
    /// （确认+网络等待不计执行超时，宿主
    /// 顺延 deadline）。Diag 决策/结果行带
    /// src=plugin:<id>，不记正文/query 值/
    /// 凭据。
    static func run(
        manifest: BridgePluginManifest,
        argsJSON: String, foreground: Bool,
        presentConfirm: (Preview) -> ConfirmResult
    ) -> (envelope: String, elapsed: TimeInterval) {
        let started = Date()
        func elapsedMs(_ from: Date) -> Int {
            Int(Date().timeIntervalSince(from) * 1000)
        }
        func fail(_ code: String, _ msg: String)
            -> (String, TimeInterval) {
            (BridgeJSON.stringify([
                "ok": false, "code": code,
                "message": msg,
            ]) ?? "{\"ok\":false,"
                + "\"code\":\"internal\"}",
             Date().timeIntervalSince(started))
        }
        guard let args = BridgeJSON
                .parseObject(argsJSON)
        else {
            return fail("net_invalid_request",
                        "net request must be "
                        + "a JSON object")
        }
        let request = parseRequest(args)
        let grants = loadGrants(pluginId: manifest.id)
        let decision = authorize(
            manifest: manifest, request: request,
            grants: grants, foreground: foreground)
        let outcomeName: String
        let entry: BridgePluginNetEntry
        let preview: Preview
        switch decision {
        case .deny(let code):
            DiagLog.shared.log(.warn,
                "PLUGIN net_decision host="
                + (request.host.isEmpty
                    ? "-" : request.host)
                + " method="
                + (request.method.isEmpty
                    ? "-" : request.method)
                + " outcome=deny code=" + code
                + " src=plugin:" + manifest.id)
            return fail(code, code)
        case .allow(let e, let p):
            outcomeName = "allow"; entry = e; preview = p
        case .confirm(let e, let p):
            outcomeName = "confirm"
            entry = e; preview = p
        }
        DiagLog.shared.log(.info,
            "PLUGIN net_decision host=" + entry.host
            + " method=" + request.method
            + " outcome=" + outcomeName
            + " src=plugin:" + manifest.id)
        var credentialValue: String?
        if !entry.credentialSlot.isEmpty {
            credentialValue = credential(
                manifest: manifest,
                slot: entry.credentialSlot)
            guard credentialValue != nil else {
                return fail(
                    "net_credential_missing",
                    "credential slot not configured: "
                    + entry.credentialSlot)
            }
        }
        if outcomeName == "confirm" {
            switch presentConfirm(preview) {
            case .accepted: break
            case .declined:
                return fail(
                    "net_confirmation_declined",
                    "user declined outbound request")
            case .unavailable:
                return fail(
                    "net_confirmation_unavailable",
                    "net confirmation surface "
                    + "unavailable")
            }
        }
        switch perform(entry: entry, request: request,
                       credential: credentialValue) {
        case .failure(let error):
            DiagLog.shared.log(.warn,
                "PLUGIN net_result host=" + entry.host
                + " method=" + request.method
                + " code=" + error.code
                + " ms=\(elapsedMs(started))"
                + " src=plugin:" + manifest.id)
            return fail(error.code, error.message)
        case .success(let result):
            DiagLog.shared.log(.info,
                "PLUGIN net_result host=" + entry.host
                + " method=" + request.method
                + " status="
                + "\((result["status"] as? Int) ?? 0)"
                + " ms=\(elapsedMs(started))"
                + " src=plugin:" + manifest.id)
            let envelope = BridgeJSON.stringify([
                "ok": true, "result": result,
            ]) ?? "{\"ok\":false,"
                + "\"code\":\"internal\"}"
            return (envelope,
                    Date().timeIntervalSince(started))
        }
    }
}

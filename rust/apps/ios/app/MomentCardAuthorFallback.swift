// MomentCardAuthorFallback.swift：卡片作者昵称
// 设备出口补抓（2026-12-30 根治）。Worker 出口
// 撞小红书登录墙 300011 拿不到作者，设备出口
// 同链通（本机实测 INITIAL_STATE 在位）：Worker
// 回标题封面而副题空时，app 以移动 UA 直抓笔记
// 页解析 noteData.user.nickName 补副题。只补
// 作者一格、不替代 Worker 主链；失败恒空不回
// 落平台名（[436] 口径）。隐私：请求只发用户
// 自己粘贴的链接、无凭据无 cookie；流量一页
// 约 200KB、超时 8s 有界。
import Foundation

enum CardAuthorFallback {
    /// 小红书族 host 后缀（与注册表同集）。
    static let xhsHosts = [
        "xiaohongshu.com", "xhslink.com",
        "xhslink.cn", "rednote.com",
    ]

    static func isXHS(_ url: String) -> Bool {
        guard let host = URL(string: url)?.host?
            .lowercased() else { return false }
        return xhsHosts.contains {
            host == $0 || host.hasSuffix("." + $0)
        }
    }

    /// Worker meta 副题空且小红书链才补抓。
    static func needsAuthor(
        url: String, meta: [String: Any]?) -> Bool {
        guard isXHS(url), let meta else { return false }
        let title = meta["title"] as? String ?? ""
        let sub = meta["subtitle"] as? String ?? ""
        return !title.isEmpty && sub.isEmpty
    }

    /// 设备出口直抓笔记页解析作者昵称；任一环
    /// 失败回 nil（副题留空、卡照 ready）。
    static func fetchXHSAuthor(_ url: String) async
        -> String? {
        guard let u = URL(string: url) else { return nil }
        var req = URLRequest(url: u)
        req.timeoutInterval = 8
        req.setValue(
            "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 "
            + "like Mac OS X) AppleWebKit/605.1.15 "
            + "(KHTML, like Gecko) Version/17.0 "
            + "Mobile/15E148 Safari/604.1",
            forHTTPHeaderField: "User-Agent")
        req.setValue("zh-CN,zh;q=0.9",
                     forHTTPHeaderField: "Accept-Language")
        guard let (data, resp) = try? await
            URLSession.shared.data(for: req),
            let http = resp as? HTTPURLResponse,
            (200..<300).contains(http.statusCode),
            let html = String(data: data,
                              encoding: .utf8)
        else { return nil }
        return parseAuthor(html: html)
    }

    /// INITIAL_STATE JSON 认 noteData.data.
    /// noteData.user.nickName（实测路径，评论者
    /// nickname 不认、防串人）；无状态回 nil。
    static func parseAuthor(html: String) -> String? {
        guard let start = html.range(
            of: "window.__INITIAL_STATE__"),
            let brace = html.range(
                of: "{", range: start.upperBound
                    ..< html.endIndex),
            let end = html.range(
                of: "</script>",
                range: brace.lowerBound
                    ..< html.endIndex)
        else { return nil }
        var json = String(
            html[brace.lowerBound..<end.lowerBound])
        json = json.replacingOccurrences(
            of: "undefined", with: "null")
        guard let data = json.data(using: .utf8),
              let root = (try? JSONSerialization
                .jsonObject(with: data))
                as? [String: Any],
              let noteData = root["noteData"]
                as? [String: Any],
              let inner = noteData["data"]
                as? [String: Any],
              let note = inner["noteData"]
                as? [String: Any],
              let user = note["user"]
                as? [String: Any],
              let name = (user["nickName"] as? String)
                ?? (user["nickname"] as? String),
              !name.isEmpty
        else { return nil }
        return name
    }

    // ── B站设备出口直连（2026-12-30 审计未闭格，
    // 与小红书同机制）：CF 出口被 B站 WAF 整段
    // 412，Worker 四路全灭回 unresolved 占位；
    // 设备出口调官方 view API 补标题/UP主/封面，
    // 只补缺格、不覆盖 Worker 已回真值，失败
    // 留空走 error 重试面。短链先跟随重定向取
    // BV 号。无凭据无 cookie、超时 8s 有界。
    static func needsBili(
        url: String, meta: [String: Any]?) -> Bool {
        guard CardPlatform.platform(forURL: url)?
            .id == "bilibili" else { return false }
        let title = meta?["title"] as? String ?? ""
        let sub = meta?["subtitle"] as? String ?? ""
        let cover = meta?["cover"] as? String ?? ""
        return title.isEmpty
            || CardPlatform.isPlaceholderTitle(title)
            || sub.isEmpty || cover.isEmpty
    }

    /// URL 串内 BV/av 号（长链直取；短链无号
    /// 回 nil 交重定向解析）。
    static func biliID(in s: String) -> String? {
        if let r = s.range(
            of: "BV[0-9a-zA-Z]{10}",
            options: .regularExpression) {
            return "bvid=" + String(s[r])
        }
        if let r = s.range(
            of: "/video/av[0-9]+",
            options: .regularExpression) {
            return "aid=" + String(s[r].dropFirst(9))
        }
        return nil
    }

    static func fetchBiliMeta(_ url: String) async
        -> [String: String]? {
        var idQuery = biliID(in: url)
        if idQuery == nil, let u = URL(string: url) {
            // b23.tv 短链：跟随重定向，终 URL 带 BV。
            var req = URLRequest(url: u)
            req.timeoutInterval = 8
            req.setValue("Mozilla/5.0 (iPhone; CPU "
                + "iPhone OS 17_0 like Mac OS X) "
                + "AppleWebKit/605.1.15",
                forHTTPHeaderField: "User-Agent")
            if let (_, resp) = try? await
                URLSession.shared.data(for: req),
               let final = resp.url?.absoluteString {
                idQuery = biliID(in: final)
            }
        }
        guard let idQuery,
              let api = URL(string:
                "https://api.bilibili.com"
                + "/x/web-interface/view?" + idQuery)
        else { return nil }
        var req = URLRequest(url: api)
        req.timeoutInterval = 8
        req.setValue("Mozilla/5.0 (iPhone; CPU "
            + "iPhone OS 17_0 like Mac OS X) "
            + "AppleWebKit/605.1.15",
            forHTTPHeaderField: "User-Agent")
        req.setValue("https://www.bilibili.com/",
                     forHTTPHeaderField: "Referer")
        guard let (data, resp) = try? await
            URLSession.shared.data(for: req),
            let http = resp as? HTTPURLResponse,
            (200..<300).contains(http.statusCode)
        else { return nil }
        return parseBiliView(data: data)
    }

    /// view API：code=0 才认，标题/UP主/封面
    /// 三格，任一缺失留空串不造占位。
    static func parseBiliView(data: Data)
        -> [String: String]? {
        guard let root = (try? JSONSerialization
                .jsonObject(with: data))
                as? [String: Any],
              (root["code"] as? Int) == 0,
              let d = root["data"] as? [String: Any],
              let title = d["title"] as? String,
              !title.isEmpty
        else { return nil }
        let owner = d["owner"] as? [String: Any]
        return [
            "title": title,
            "subtitle":
                owner?["name"] as? String ?? "",
            "cover": d["pic"] as? String ?? "",
        ]
    }
}

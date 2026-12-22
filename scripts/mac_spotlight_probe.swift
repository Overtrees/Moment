// Mac 侧 Spotlight 对照探针（线 CQ，用户
// 2026-12-21 19:05 补充；19:48 假绿修正）：
// 在 macOS 真实 mds/corespotlightd 上以产品
// 同形属性条目分别索引入命名索引与默认
// 索引，再以 CSSearchQuery（属性谓词面）与
// CSUserQuery（用户查询面）回查，验证摄入
// 与查询面（落点/属性过滤）。
//
// 假绿修正（2026-12-21 19:48 实查定因）：
// 首版误用 CSSearchQueryContext.index（该
// 属性不存在，macOS 26 SDK 编译报错），错误
// 走 stderr 未入日志、管道掩盖退出码，job
// 假绿、产物日志 0 字节。本版：查询不设
// 索引（CSSearchQuery 本就跨 app 索引返回，
// 与产品 sysenum 同路），两面靠不同
// uniqueIdentifier 与标题令牌区分回查归属；
// 摄入错误原文入日志；任一面失败退出码 1。
//
// 证据边界：Mac 绿只证摄入/查询层，不证
// iOS 下拉 UI 聚合；iOS 浮出仍认真机。
// CLI 无 app bundle：摄入面认 completion
// error 与回查命中，系统若因无 bundle 拒绝
// 摄入，日志如实报 err，不记绿。
//
// 硬编根治：domain/过期天数启动时解析产品
// MomentSpotlight.swift 单源（static let domain、
// addingTimeInterval(N*24*3600)），解析失败显式
// FAIL 不回落硬编副本；摄入后 poll-until 四面
// CSSearchQuery 全命中或 30s 超时（旧固定
// sleep 3 随索引负载漂移）。
import Foundation
import CoreSpotlight
import UniformTypeIdentifiers

func productTokens() -> (domain: String, expiryDays: Double)? {
    let arg0 = CommandLine.arguments.first ?? ""
    let scriptDir = (arg0 as NSString)
        .deletingLastPathComponent
    let candidates = [
        "rust/apps/ios/app/MomentSpotlight.swift",
        (scriptDir as NSString).appendingPathComponent(
            "../rust/apps/ios/app/MomentSpotlight.swift"),
    ]
    var text: String?
    for c in candidates {
        if let t = try? String(contentsOfFile: c,
                               encoding: .utf8) {
            text = t
            break
        }
    }
    guard let src = text else { return nil }
    func capture(_ pattern: String) -> String? {
        guard let re = try? NSRegularExpression(
            pattern: pattern),
            let m = re.firstMatch(
                in: src,
                range: NSRange(src.startIndex...,
                               in: src)),
            m.numberOfRanges > 1,
            let r = Range(m.range(at: 1), in: src)
        else { return nil }
        return String(src[r])
    }
    guard let domain = capture(
        "static let domain = \"([^\"]+)\""),
        let days = capture(
            "addingTimeInterval\\(([0-9.]+) \\* 24 \\* 3600\\)"),
        let expiry = Double(days)
    else { return nil }
    return (domain, expiry)
}

guard let tokens = productTokens() else {
    print("MACSPOT token-parse FAIL "
        + "(MomentSpotlight.swift domain/expiry)")
    print("MACSPOT verdict=FAIL")
    exit(1)
}
print("MACSPOT tokens domain=\(tokens.domain) "
    + "expiryDays=\(tokens.expiryDays)")

func makeItem(id: String, title: String,
              body: String) -> CSSearchableItem {
    let set = CSSearchableItemAttributeSet(
        contentType: .text)
    set.identifier = id
    set.title = title
    set.displayName = title
    set.textContent = body
    set.contentDescription = body
    set.keywords = [title, "cqprobe"]
    set.contentCreationDate = Date()
    set.contentModificationDate = Date()
    set.lastUsedDate = Date()
    set.thumbnailData = Data([0x89, 0x50, 0x4E, 0x47])
    let item = CSSearchableItem(
        uniqueIdentifier: id,
        domainIdentifier: tokens.domain,
        attributeSet: set)
    item.expirationDate = Date()
        .addingTimeInterval(tokens.expiryDays * 24 * 3600)
    return item
}

func cssQueryIDs(token: String) -> [String] {
    let ctx = CSSearchQueryContext()
    ctx.fetchAttributes = ["title"]
    let q = CSSearchQuery(
        queryString: "title == \"*\(token)*\"",
        queryContext: ctx)
    var ids: [String] = []
    let sem = DispatchSemaphore(value: 0)
    q.foundItemsHandler = {
        ids.append(contentsOf: $0.map(\.uniqueIdentifier))
    }
    q.completionHandler = { err in
        if let err {
            print("MACSPOT cssquery err=\(err)")
        }
        sem.signal()
    }
    q.start()
    _ = sem.wait(timeout: .now() + 15)
    return ids
}

func userQueryIDs(text: String) -> [String] {
    let ctx = CSUserQueryContext()
    ctx.fetchAttributes = ["title"]
    let q = CSUserQuery(
        userQueryString: text,
        userQueryContext: ctx)
    var ids: [String] = []
    let sem = DispatchSemaphore(value: 0)
    q.foundItemsHandler = {
        ids.append(contentsOf: $0.map(\.uniqueIdentifier))
    }
    q.completionHandler = { err in
        if let err {
            print("MACSPOT userquery err=\(err)")
        }
        sem.signal()
    }
    q.start()
    _ = sem.wait(timeout: .now() + 15)
    return ids
}

let named = CSSearchableIndex(
    name: tokens.domain,
    protectionClass:
        .completeUntilFirstUserAuthentication)
let def = CSSearchableIndex.default()
let namedItems = [
    makeItem(id: "cq-named-zh", title: "雾淞桥命名组",
             body: "中文标题命名索引摄入对照"),
    makeItem(id: "cq-named-ascii",
             title: "CQNamedAlpha",
             body: "ascii title named ingestion probe"),
]
let defaultItems = [
    makeItem(id: "cq-def-zh", title: "雾淞桥默认组",
             body: "中文标题默认索引摄入对照"),
    makeItem(id: "cq-def-ascii",
             title: "CQDefaultAlpha",
             body: "ascii title default ingestion probe"),
]
let sem = DispatchSemaphore(value: 0)
var namedErr = "timeout"
var defaultErr = "timeout"
named.indexSearchableItems(namedItems) { e in
    namedErr = e.map { "\($0)" } ?? "nil"
    def.indexSearchableItems(defaultItems) { e2 in
        defaultErr = e2.map { "\($0)" } ?? "nil"
        sem.signal()
    }
}
_ = sem.wait(timeout: .now() + 30)
print("MACSPOT ingest namedErr=\(namedErr) "
    + "defaultErr=\(defaultErr)")
// poll-until：索引摄入异步可见，四面 CSSearchQuery
// 全命中即停，30s 有界超时（轮询间隔 1s）。
var nZh = false, nAscii = false
var dZh = false, dAscii = false
var uNamed = false, uDef = false
let deadline = Date().addingTimeInterval(30)
var rounds = 0
while true {
    rounds += 1
    nZh = cssQueryIDs(token: "雾淞桥命名组")
        .contains("cq-named-zh")
    nAscii = cssQueryIDs(token: "CQNamedAlpha")
        .contains("cq-named-ascii")
    dZh = cssQueryIDs(token: "雾淞桥默认组")
        .contains("cq-def-zh")
    dAscii = cssQueryIDs(token: "CQDefaultAlpha")
        .contains("cq-def-ascii")
    uNamed = userQueryIDs(text: "雾淞桥命名组")
        .contains("cq-named-zh")
    uDef = userQueryIDs(text: "CQDefaultAlpha")
        .contains("cq-def-ascii")
    if nZh && nAscii && dZh && dAscii { break }
    if Date() >= deadline { break }
    Thread.sleep(forTimeInterval: 1)
}
print("MACSPOT poll rounds=\(rounds)")
print("MACSPOT cssquery named zh=\(nZh ? 1 : 0) "
    + "ascii=\(nAscii ? 1 : 0) default zh=\(dZh ? 1 : 0) "
    + "ascii=\(dAscii ? 1 : 0)")
print("MACSPOT userquery named=\(uNamed ? 1 : 0) "
    + "default=\(uDef ? 1 : 0)")
let pass = namedErr == "nil" && defaultErr == "nil"
    && nZh && nAscii && dZh && dAscii
print("MACSPOT verdict=\(pass ? "PASS" : "FAIL")")
exit(pass ? 0 : 1)

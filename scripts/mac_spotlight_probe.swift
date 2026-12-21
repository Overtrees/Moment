// Mac 侧 Spotlight 对照探针（线 CQ，用户
// 2026-12-21 19:05 补充）：在 macOS 真实
// mds/corespotlightd 上以产品同形属性条目
// 分别索引入命名索引与默认索引，再以
// CSSearchQuery/CSUserQuery 回查，验证摄入
// 与查询面（落点/属性过滤）。证据边界：
// Mac 绿只证摄入/查询层，不证 iOS 下拉 UI
// 聚合；iOS 浮出仍认真机。退出码 0=两面均
// 摄入可查，1=任一面摄入或查询失败。
import Foundation
import CoreSpotlight
import UniformTypeIdentifiers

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
    set.thumbnailData = Data([0x89, 0x50, 0x4E, 0x47])
    let item = CSSearchableItem(
        uniqueIdentifier: id,
        domainIdentifier: "com.canopies.moment.notes",
        attributeSet: set)
    item.expirationDate = Date()
        .addingTimeInterval(365 * 24 * 3600)
    return item
}

func queryCount(index: CSSearchableIndex?,
                token: String) -> Int {
    let ctx = CSSearchQueryContext()
    ctx.fetchAttributes = ["title"]
    if let index { ctx.index = index }
    let q = CSSearchQuery(
        queryString: "title == \"*\(token)*\"",
        queryContext: ctx)
    var count = 0
    let sem = DispatchSemaphore(value: 0)
    q.foundItemsHandler = { count += $0.count }
    q.completionHandler = { _ in sem.signal() }
    q.start()
    _ = sem.wait(timeout: .now() + 15)
    return count
}

let named = CSSearchableIndex(
    name: "com.canopies.moment.notes",
    protectionClass:
        .completeUntilFirstUserAuthentication)
let def = CSSearchableIndex.default()
let items = [
    makeItem(id: "cq-zh", title: "雾淞桥对照组",
             body: "中文标题摄入对照"),
    makeItem(id: "cq-ascii", title: "CQProbeAlpha",
             body: "ascii title ingestion probe"),
]
let sem = DispatchSemaphore(value: 0)
var namedOK = false
var defaultOK = false
named.indexSearchableItems(items) { e in
    namedOK = e == nil
    def.indexSearchableItems(items) { e2 in
        defaultOK = e2 == nil
        sem.signal()
    }
}
_ = sem.wait(timeout: .now() + 30)
print("MACSPOT ingest named=\(namedOK ? 1 : 0) "
    + "default=\(defaultOK ? 1 : 0)")
Thread.sleep(forTimeInterval: 3)
let nZh = queryCount(index: named, token: "雾淞桥")
let nAscii = queryCount(index: named, token: "CQProbeAlpha")
let dZh = queryCount(index: def, token: "雾淞桥")
let dAscii = queryCount(index: def, token: "CQProbeAlpha")
print("MACSPOT query named zh=\(nZh) ascii=\(nAscii) "
    + "default zh=\(dZh) ascii=\(dAscii)")
let pass = namedOK && defaultOK
    && nZh > 0 && nAscii > 0 && dZh > 0 && dAscii > 0
print("MACSPOT verdict=\(pass ? "PASS" : "FAIL")")
exit(pass ? 0 : 1)

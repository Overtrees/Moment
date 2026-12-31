// ── 插件商店索引真分页 + 懒加载 ──
// 2026-12-31 插件页进入卡根治：进页不再全量
// 拉 index.json（166KB/61 条）+ 全量建行，改
// 拉 index-meta.json（总数/分类计数/页数 +
// slim 账）与当前分类第 1 页（页长 16，后端
// gen-index-pages.mjs 派生），滚动近底逐页懒
// 加载。条目校验复用 BridgePluginIndex.parse
// 单点，坏页整页拒、不部分呈现。更新判定与
// plugins_list 计数认 slim/meta，不认已加载
// 条目；按 id 定位认 slim.page 拉单页，永不
// 全量。URL 认 defaultIndexURL 同目录派生。
import Foundation

/// slim 账条目（meta 承载）：更新判定、商店
/// 计数、按 id 定位页只认此，不承载全字段。
struct BridgePluginIndexSlim {
    let id: String
    let name: String
    let version: String
    let tint: String
    /// 全部分类分页中的页号（1 起）。
    let page: Int
}

/// 索引元数据（index-meta.json）。
struct BridgePluginIndexMeta {
    let total: Int
    let pageSize: Int
    /// 分类计数（含 all）。
    let counts: [String: Int]
    /// 分类总页数（含 all）。
    let pages: [String: Int]
    let slim: [BridgePluginIndexSlim]

    func slimEntry(
        _ id: String) -> BridgePluginIndexSlim? {
        slim.first(where: { $0.id == id })
    }
}

/// 单分类已加载页账：条目按页存、呈现按页序
/// 展平（按 id 拉页可先于中间页落账，顺序不
/// 乱）；loadingMore 防重入，failed 供重试行。
struct BridgePluginIndexPageState {
    var pagesEntries: [Int: [BridgePluginIndexEntry]] = [:]
    var loadingMore = false
    var failed = false

    var loadedPages: Set<Int> {
        Set(pagesEntries.keys)
    }
    var entries: [BridgePluginIndexEntry] {
        var seen: Set<String> = []
        return pagesEntries.keys.sorted().flatMap {
            pagesEntries[$0] ?? []
        }.filter { seen.insert($0.id).inserted }
    }
    func hasMore(totalPages: Int) -> Bool {
        loadedPages.count < totalPages
    }
    /// 下一未加载页（常态为最大页+1；按 id
    /// 拉页留下的空洞先补）。
    func nextPage(totalPages: Int) -> Int? {
        (1...max(totalPages, 1)).first {
            !loadedPages.contains($0)
        }.flatMap { $0 <= totalPages ? $0 : nil }
    }
}

extension BridgePluginIndex {
    /// 商店分类值域（all + tint 四类）。
    static let categories = [
        "all", "ops", "diag", "create", "connector"]

    /// 分页文件 URL：认 defaultIndexURL 同目录
    /// 派生（换索引源时分页面随迁，不另写死）。
    static func derivedURL(
        _ fileName: String,
        base: String = defaultIndexURL) -> String? {
        guard let url = URL(string: base),
              url.scheme == "https"
        else { return nil }
        return url.deletingLastPathComponent()
            .appendingPathComponent(fileName)
            .absoluteString
    }

    static func pageFileName(
        category: String, page: Int) -> String {
        category == "all"
            ? "index-p\(page).json"
            : "index-cat-\(category)-p\(page).json"
    }

    /// meta 解析 + 结构校验（纯函数）：version
    /// 须 1、slim 条数须与 total 对账、id 不重
    /// 复、page 在总页数内；任一不符整份拒。
    static func parseMeta(
        _ data: Data
    ) -> Result<BridgePluginIndexMeta,
                BridgeToolError> {
        func invalid(
            _ m: String
        ) -> Result<BridgePluginIndexMeta,
                    BridgeToolError> {
            .failure(BridgeToolError(
                code: "plugin_index_invalid",
                message: m))
        }
        guard data.count <= maxIndexBytes,
              let obj = try? JSONSerialization
                .jsonObject(with: data)
                as? [String: Any],
              (obj["version"] as? NSNumber)?
                .intValue == 1,
              let total = (obj["total"] as? NSNumber)?
                .intValue, total >= 0,
              let pageSize =
                (obj["pageSize"] as? NSNumber)?
                .intValue, pageSize > 0,
              let rawCounts = obj["counts"]
                as? [String: Any],
              let rawPages = obj["pages"]
                as? [String: Any],
              let rawSlim = obj["slim"]
                as? [[String: Any]],
              rawSlim.count == total
        else {
            return invalid(
                "plugin index meta malformed "
                + "or unsupported version")
        }
        var counts: [String: Int] = [:]
        for (k, v) in rawCounts {
            guard let n = (v as? NSNumber)?.intValue,
                  n >= 0 else {
                return invalid(
                    "plugin index meta counts "
                    + "invalid")
            }
            counts[k] = n
        }
        var pages: [String: Int] = [:]
        for (k, v) in rawPages {
            guard let n = (v as? NSNumber)?.intValue,
                  n >= 1 else {
                return invalid(
                    "plugin index meta pages "
                    + "invalid")
            }
            pages[k] = n
        }
        if let all = counts["all"], all != total {
            return invalid(
                "plugin index meta total mismatch")
        }
        var slim: [BridgePluginIndexSlim] = []
        var seen: Set<String> = []
        for d in rawSlim {
            let entry = BridgePluginIndexSlim(
                id: (d["id"] as? String) ?? "",
                name: (d["name"] as? String) ?? "",
                version:
                    (d["version"] as? String) ?? "",
                tint: (d["tint"] as? String) ?? "",
                page: (d["page"] as? NSNumber)?
                    .intValue ?? 0)
            guard !entry.id.isEmpty,
                  !entry.name.isEmpty,
                  !entry.version.isEmpty,
                  entry.page >= 1,
                  entry.tint.isEmpty
                    || BridgePluginIconTint.all
                        .contains(entry.tint),
                  seen.insert(entry.id).inserted,
                  pages["all"].map({
                      entry.page <= $0 }) ?? true
            else {
                return invalid(
                    "plugin index meta slim "
                    + "invalid: \(entry.id)")
            }
            slim.append(entry)
        }
        return .success(BridgePluginIndexMeta(
            total: total, pageSize: pageSize,
            counts: counts, pages: pages,
            slim: slim))
    }

    /// 分页解析（纯函数）：页头（version/page/
    /// pageSize/total/category）须与请求对账，
    /// 条目校验复用 parse 单点；坏页整页拒。
    static func parsePage(
        _ data: Data, category: String, page: Int
    ) -> Result<[BridgePluginIndexEntry],
                BridgeToolError> {
        func invalid(
            _ m: String
        ) -> Result<[BridgePluginIndexEntry],
                    BridgeToolError> {
            .failure(BridgeToolError(
                code: "plugin_index_invalid",
                message: m))
        }
        guard categories.contains(category),
              page >= 1,
              data.count <= maxIndexBytes,
              let obj = try? JSONSerialization
                .jsonObject(with: data)
                as? [String: Any],
              (obj["version"] as? NSNumber)?
                .intValue == 1,
              (obj["page"] as? NSNumber)?
                .intValue == page,
              let pageSize =
                (obj["pageSize"] as? NSNumber)?
                .intValue, pageSize > 0,
              let total = (obj["total"] as? NSNumber)?
                .intValue, total >= 0,
              (obj["category"] as? String)
                == (category == "all"
                    ? nil : category)
        else {
            return invalid(
                "plugin index page malformed: "
                + "\(category) p\(page)")
        }
        switch parse(data) {
        case .failure(let e):
            return .failure(e)
        case .success(let entries):
            guard entries.count <= pageSize,
                  category == "all" || entries
                    .allSatisfy({
                        $0.iconTint == category })
            else {
                return invalid(
                    "plugin index page entries "
                    + "invalid: \(category) "
                    + "p\(page)")
            }
            return .success(entries)
        }
    }

    /// 分页文件拉取单点（meta/页同路）：https
    /// 门、20s 超时、不吃本地缓存；完成回主线。
    private static func fetchData(
        fileName: String,
        completion: @escaping (
            Result<Data, BridgeToolError>) -> Void
    ) {
        guard let urlString = derivedURL(fileName),
              let url = URL(string: urlString)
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
                                + "fetch failed: "
                                + fileName,
                            retryable: true)))
                    return
                }
                completion(.success(data))
            }
        }.resume()
    }

    static func fetchMeta(
        completion: @escaping (
            Result<BridgePluginIndexMeta,
                   BridgeToolError>) -> Void
    ) {
        fetchData(fileName: "index-meta.json") {
            completion($0.flatMap(parseMeta))
        }
    }

    static func fetchPage(
        category: String, page: Int,
        completion: @escaping (
            Result<[BridgePluginIndexEntry],
                   BridgeToolError>) -> Void
    ) {
        guard categories.contains(category),
              page >= 1
        else {
            completion(.failure(.invalidParams(
                "index category/page invalid")))
            return
        }
        fetchData(fileName: pageFileName(
            category: category, page: page)) {
            completion($0.flatMap {
                parsePage($0, category: category,
                          page: page)
            })
        }
    }
}

// ── Store 分页状态机 ──
// 状态本体在 BridgePluginStore（@Published
// indexMeta/indexPages/indexLoading/
// indexFailed/indexUpdatedAt + indexCategory/
// indexGeneration）；本段为转移逻辑单点。
// indexGeneration 为竞态守卫：refresh 整替
// 世代，旧世代迟到页不回写新账。
extension BridgePluginStore {
    /// 当前分类已加载条目（商店列表只呈此）。
    func loadedEntries(
        category: String
    ) -> [BridgePluginIndexEntry] {
        indexPages[category]?.entries ?? []
    }

    /// 已加载条目按 id 查（任一分类账命中即
    /// 在位；详情/更新行/描述回填认此，缺失
    /// 不为呈现拉全量）。
    func loadedEntry(
        id: String) -> BridgePluginIndexEntry? {
        for state in indexPages.values {
            if let hit = state.entries.first(
                where: { $0.id == id }) {
                return hit
            }
        }
        return nil
    }

    /// 全部已加载条目按 id 账（plugins_list
    /// slim 行回填全字段用）。
    var loadedEntriesById:
        [String: BridgePluginIndexEntry] {
        var out: [String: BridgePluginIndexEntry] = [:]
        for state in indexPages.values {
            for entry in state.entries
            where out[entry.id] == nil {
                out[entry.id] = entry
            }
        }
        return out
    }

    func hasMoreIndexPages(
        category: String) -> Bool {
        guard let totalPages =
            indexMeta?.pages[category]
        else { return false }
        return (indexPages[category]
            ?? BridgePluginIndexPageState())
            .hasMore(totalPages: totalPages)
    }

    func isIndexCategoryLoading(
        category: String) -> Bool {
        indexPages[category]?.loadingMore ?? false
    }

    func isIndexCategoryFailed(
        category: String) -> Bool {
        indexPages[category]?.failed ?? false
    }

    /// 切分类：记当前分类；meta 在位且该分类
    /// 未加载则拉第 1 页，meta 缺位走 refresh
    /// （拉 meta + 当前分类第 1 页）。
    func selectIndexCategory(_ category: String) {
        guard BridgePluginIndex.categories
            .contains(category)
        else { return }
        indexCategory = category
        if indexMeta != nil {
            ensureFirstIndexPage(category)
        } else {
            refreshIndex()
        }
    }

    private func ensureFirstIndexPage(
        _ category: String) {
        if (indexPages[category]?.loadedPages
            .isEmpty ?? true) {
            loadNextPage(category: category)
        }
    }

    /// 刷新索引：拉 meta + 当前分类第 1 页。
    /// TTL 6 小时口径不变（进页自动拉、过期静
    /// 默重拉、圆钮强制）；meta 在位且未过期时
    /// 只补当前分类首屏，不重复联网。
    func refreshIndex(force: Bool = false) {
        let stale = indexUpdatedAt.map {
            Date().timeIntervalSince($0) > 6 * 3600
        } ?? true
        guard !indexLoading,
              force || indexMeta == nil || stale
        else {
            if indexMeta != nil {
                ensureFirstIndexPage(indexCategory)
            }
            return
        }
        indexLoading = true
        indexFailed = false
        indexGeneration += 1
        let generation = indexGeneration
        BridgePluginIndex.fetchMeta {
            [weak self] result in
            guard let self,
                  generation == indexGeneration
            else { return }
            switch result {
            case .failure(let e):
                indexLoading = false
                indexFailed = true
                DiagLog.shared.log(.warn,
                    "PLUGIN index_meta failed "
                    + "code=\(e.code) "
                    + "src=plugin-index")
            case .success(let meta):
                // 首屏认 meta 到达当刻的当前分类
                // （拉取途中切分类不落错页）。
                let category = indexCategory
                indexMeta = meta
                indexUpdatedAt = Date()
                indexPages = [:]
                DiagLog.shared.log(.info,
                    "PLUGIN index_meta "
                    + "total=\(meta.total) "
                    + "cat=\(category) "
                    + "src=plugin-index")
                loadIndexPage(
                    category: category, page: 1,
                    generation: generation) {
                    [weak self] in
                    guard let self else { return }
                    indexLoading = false
                    // 首屏拉取途中切的分类补首屏。
                    ensureFirstIndexPage(indexCategory)
                }
            }
        }
    }

    /// 懒加载下一页：近底哨兵/预取行触发；无
    /// meta、无更多、加载中均不重入（不记行，
    /// 真拉取才记决策行防刷屏）。
    func loadNextPage(category: String) {
        guard !indexLoading,
              let totalPages =
                indexMeta?.pages[category],
              !(indexPages[category]?.loadingMore
                ?? false),
              let page = (indexPages[category]
                ?? BridgePluginIndexPageState())
                .nextPage(totalPages: totalPages)
        else { return }
        DiagLog.shared.log(.info,
            "PLUGIN index_lazy cat=\(category) "
            + "page=\(page) src=plugin-index")
        loadIndexPage(
            category: category, page: page,
            generation: indexGeneration)
    }

    /// 失败重试单点：meta 缺位整刷新，页失败
    /// 只补拉该分类下一未加载页。
    func retryIndex(category: String) {
        if indexMeta == nil {
            refreshIndex(force: true)
        } else {
            loadNextPage(category: category)
        }
    }

    private func loadIndexPage(
        category: String, page: Int,
        generation: Int,
        done: (() -> Void)? = nil
    ) {
        var state = indexPages[category]
            ?? BridgePluginIndexPageState()
        guard !state.loadingMore else {
            done?()
            return
        }
        state.loadingMore = true
        state.failed = false
        indexPages[category] = state
        BridgePluginIndex.fetchPage(
            category: category, page: page
        ) { [weak self] result in
            guard let self else {
                done?()
                return
            }
            // 旧世代迟到页不回写（refresh 已整
            // 替账面，新世代首屏自有拉取在途）。
            guard generation == indexGeneration
            else {
                done?()
                return
            }
            var next = indexPages[category]
                ?? BridgePluginIndexPageState()
            next.loadingMore = false
            switch result {
            case .success(let entries):
                next.pagesEntries[page] = entries
                indexPages[category] = next
                DiagLog.shared.log(.info,
                    "PLUGIN index_page "
                    + "cat=\(category) "
                    + "page=\(page) "
                    + "count=\(entries.count) "
                    + "loaded=\(next.entries.count) "
                    + "hasMore="
                    + "\(hasMoreIndexPages(category: category) ? 1 : 0) "
                    + "src=plugin-index")
            case .failure(let e):
                next.failed = true
                indexPages[category] = next
                DiagLog.shared.log(.warn,
                    "PLUGIN index_page failed "
                    + "cat=\(category) "
                    + "page=\(page) "
                    + "code=\(e.code) "
                    + "src=plugin-index")
            }
            done?()
        }
    }

    /// 按 id 定位全字段条目（plugins_manage
    /// 单点）：已加载命中直回；未加载认
    /// slim.page 拉该页落账后定位；meta 缺位
    /// 先拉 meta；slim 无此 id 回
    /// plugin_not_in_index。永不全量。
    func resolveIndexEntry(
        id: String,
        completion: @escaping (
            Result<BridgePluginIndexEntry,
                   BridgeToolError>) -> Void
    ) {
        if let hit = loadedEntry(id: id) {
            completion(.success(hit))
            return
        }
        func locate(
            _ meta: BridgePluginIndexMeta) {
            guard let slim = meta.slimEntry(id)
            else {
                completion(.failure(BridgeToolError(
                    code: "plugin_not_in_index",
                    message: "plugin not in "
                        + "store index: " + id
                        + " (index-only "
                        + "install)")))
                return
            }
            let generation = indexGeneration
            BridgePluginIndex.fetchPage(
                category: "all", page: slim.page
            ) { [weak self] result in
                switch result {
                case .failure(let e):
                    completion(.failure(e))
                case .success(let entries):
                    // 落账供商店/详情复用；世代已
                    // 整替则只回条目不回写旧账。
                    if let self,
                       generation
                           == indexGeneration {
                        var state =
                            indexPages["all"]
                            ?? BridgePluginIndexPageState()
                        if state.pagesEntries[
                            slim.page] == nil {
                            state.pagesEntries[
                                slim.page] = entries
                            indexPages["all"] = state
                        }
                    }
                    DiagLog.shared.log(.info,
                        "PLUGIN index_resolve "
                        + "id=\(id) "
                        + "page=\(slim.page) "
                        + "src=plugin-index")
                    if let hit = entries.first(
                        where: { $0.id == id }) {
                        completion(.success(hit))
                    } else {
                        completion(.failure(
                            BridgeToolError(
                                code: "plugin_not_in_index",
                                message: "plugin not "
                                    + "in store index: "
                                    + id)))
                    }
                }
            }
        }
        if let meta = indexMeta {
            locate(meta)
        } else {
            BridgePluginIndex.fetchMeta {
                [weak self] result in
                switch result {
                case .failure(let e):
                    completion(.failure(e))
                case .success(let meta):
                    // meta 落账同 refresh 口径（不
                    // 清已加载页：本路只补定位）。
                    if let self, indexMeta == nil {
                        indexMeta = meta
                        indexUpdatedAt = Date()
                    }
                    locate(meta)
                }
            }
        }
    }
}

// Spotlight 景判读（线 CM 自 MomentSpotlight
// 拆分守 1000 行红线）：sys27-spotlight 景双
// 通道判读，机制面在 MomentSpotlight。
import Foundation
import CoreSpotlight

extension SpotlightIndexer {
    #if MOMENT_SIM_SCREENSHOTS
    /// 景判读（线 CJ/CL，sys27-spotlight 景）：
    /// 双通道查景篇——CSSearchQuery 认索引物化
    /// 面、CSUserQuery 认系统面同路；读回须认经
    /// 典标识原形与 title/textContent 逐字对账，
    /// 水合回供同账。每通道单试 8s 超时（模拟
    /// 器系统查询服务可能不回调，超时不堵重
    /// 试），detail 带可用性与各通道结果供定
    /// 性。回调主线程恰一次。
    func sceneProbe(
        id: String, title: String,
        done: @escaping (Bool, String) -> Void) {
        let avail = CSSearchableIndex
            .isIndexingAvailable()
        // 对照组（线 CJ 定性）：普通条目同路索
        // 引+回查——对照命中而景篇不命中=景篇物
        // 化面问题；对照亦不命中=模拟器索引管线
        // 不可查，景改认提交证据。
        let ctrlAttr = CSSearchableItemAttributeSet(
            contentType: .text)
        ctrlAttr.title = "雾淞桥对照组"
        let ctrlItem = CSSearchableItem(
            uniqueIdentifier: "sim-spotlight-control",
            domainIdentifier: Self.domain,
            attributeSet: ctrlAttr)
        enqueueOp { [weak self] in
            _ = try? await self?.searchIndex
                .indexSearchableItems([ctrlItem])
        }
        var cssHit: Bool?
        var uiHit: Bool?
        var ctrlHit: Bool?
        var hydrateOK: Bool?
        var readbackOK = false
        var found0 = "none"
        var finished = false
        func finish() {
            if finished { return }
            finished = true
            // 判读（线 CL）：读回面认经典标识原形
            // +title/textContent 逐字对账+水合回供
            // 同账——命名索引实物与系统回供面可
            // 证，不认提交回执单证。模拟器查询管
            // 线不可查时（对照组普通条目同路亦不
            // 命中，线 CJ 实证）读回面不存在，改
            // 认提交证据链：账本在位+投影与关联自
            // 检 attr=ok+条目提交回执 item-index=ok
            // +水合回供逐字对账四证齐备才 PASS，
            // detail 标 ev=submit 与读回面
            // ev=readback 分账。
            let queryOK = ((cssHit ?? false)
                || (uiHit ?? false)) && readbackOK
                && (hydrateOK ?? false)
            let submitOK = ctrlHit == false
                && indexed[id] != nil
                && sceneDiag.contains("attr=ok")
                && sceneDiag.contains(
                    "item-index=ok")
                && (hydrateOK ?? false)
            let ok = queryOK || submitOK
            done(ok,
                "avail=\(avail ? 1 : 0) "
                + "ledger=\(indexed[id] != nil ? 1 : 0) "
                + "diag=[\(sceneDiag)] "
                + "css=\(cssHit.map { $0 ? 1 : 0 } ?? -1) "
                + "ui=\(uiHit.map { $0 ? 1 : 0 } ?? -1) "
                + "ctrl=\(ctrlHit.map { $0 ? 1 : 0 } ?? -1) "
                + "hyd=\(hydrateOK.map { $0 ? 1 : 0 } ?? -1) "
                + "rb=\(readbackOK ? 1 : 0) "
                + "ev=\(queryOK ? "readback" : "submit") "
                + "f0=\(found0)")
        }
        func maybeFinish() {
            if cssHit != nil && uiHit != nil
                && ctrlHit != nil
                && hydrateOK != nil {
                finish()
            }
        }
        // 水合回供对账（线 CL）：系统索取面同路
        // 构造，标识原形+标题+正文逐字认景篇。
        Task { [weak self] in
            let items = await self?
                .hydrationItems(ids: [id]) ?? []
            let ok = items.contains {
                $0.uniqueIdentifier == id
                    && $0.attributeSet.title == title
                    && ($0.attributeSet.textContent?
                        .contains("系统搜索面判读")
                        ?? false)
            }
            DispatchQueue.main.async {
                hydrateOK = ok
                maybeFinish()
            }
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 8) {
            if hydrateOK == nil {
                hydrateOK = false
                maybeFinish()
            }
        }
        // 对照组回查
        let cctx = CSSearchQueryContext()
        cctx.fetchAttributes = ["title"]
        let cq = CSSearchQuery(
            queryString: "title == \"*雾淞桥对照组*\"",
            queryContext: cctx)
        var cFound: [String] = []
        cq.foundItemsHandler = { hits in
            cFound.append(contentsOf:
                hits.map(\.uniqueIdentifier))
        }
        cq.completionHandler = { _ in
            DispatchQueue.main.async {
                ctrlHit = cFound.contains(
                    "sim-spotlight-control")
                maybeFinish()
            }
        }
        cq.start()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 8) {
            if ctrlHit == nil {
                ctrlHit = cFound.contains(
                    "sim-spotlight-control")
                maybeFinish()
            }
        }
        // CSSearchQuery 通道（线 CL 读回对账：
        // fetch title+textContent，命中条目认经
        // 典标识原形且两字段逐字认景篇真值）
        let sctx = CSSearchQueryContext()
        sctx.fetchAttributes = ["title", "textContent"]
        let token = title
            .replacingOccurrences(of: "\"", with: "")
            .replacingOccurrences(of: "\\", with: "")
        let sq = CSSearchQuery(
            queryString: "title == \"*\(token)*\"",
            queryContext: sctx)
        var sFound: [(id: String, title: String?)] = []
        var sText: String?
        sq.foundItemsHandler = { hits in
            sFound.append(contentsOf: hits.map {
                ($0.uniqueIdentifier,
                 $0.attributeSet.title)
            })
            if sText == nil {
                sText = hits.first {
                    $0.uniqueIdentifier == id
                }?.attributeSet.textContent
            }
        }
        func settleCSS() {
            cssHit = sFound.contains {
                $0.id == id || $0.title == title
            }
            if let first = sFound.first {
                found0 = "\(first.id)|"
                    + "\(first.title ?? "-")"
            }
            readbackOK = sFound.contains {
                $0.id == id && $0.title == title
            } && (sText?.contains(
                "系统搜索面判读") ?? false)
            maybeFinish()
        }
        sq.completionHandler = { _ in
            DispatchQueue.main.async { settleCSS() }
        }
        sq.start()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 8) {
            if cssHit == nil { settleCSS() }
        }
        // CSUserQuery 通道
        let ctx = CSUserQueryContext()
        ctx.fetchAttributes = ["title"]
        let query = CSUserQuery(
            userQueryString: title,
            userQueryContext: ctx)
        var found: [(id: String, title: String?)] = []
        query.foundItemsHandler = { hits in
            found.append(contentsOf: hits.map {
                ($0.uniqueIdentifier,
                 $0.attributeSet.title)
            })
        }
        func settleUI() {
            uiHit = found.contains {
                $0.id == id || $0.title == title
            }
            maybeFinish()
        }
        query.completionHandler = { [weak self] _ in
            DispatchQueue.main.async {
                self?.liveQueries.removeAll {
                    $0 === query
                }
                settleUI()
            }
        }
        liveQueries.append(query)
        query.start()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 8) {
            if uiHit == nil { settleUI() }
        }
    }
    #endif
}

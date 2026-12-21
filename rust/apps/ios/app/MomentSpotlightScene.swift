// Spotlight 景判读与系统侧诊断（线 CM 自
// MomentSpotlight 拆分守 1000 行红线，线 CO
// 系统侧判别诊断同归本文件）：sys27-spotlight
// 景双通道判读+系统侧回执（签名身份/委托节
// 流回调/系统枚举/活动保存回执），索引机制
// 面在 MomentSpotlight。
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

extension SpotlightIndexer {
    // ── 系统侧判别诊断（线 CO）────────────────
    // 判据写死：委托被系统调起或 activity-save
    // 出现且 sysenum 含条目=系统已登记，问题在
    // 呈现面；三件系统回执全无=系统未登记，问
    // 题在注册触发面。自查探针不作系统面判据。

    /// 签名身份留痕（线 CO）：真机日志逐项读重
    /// 签后身份面——bundle 标识与安装态描述文
    /// 件（embedded.mobileprovision）内的
    /// TeamIdentifier / application-identifier
    /// 对账，索引归属与系统登记认此身份；买证
    /// 重签改动 bundle 或丢 application-id 时本
    /// 行直接显形，不再靠推断判签名格。描述文
    /// 件为 CMS 签名包裹的 plist，截取 plist
    /// 段解析；无描述文件（ad-hoc/巨魔类安装）
    /// 记 profile=none。
    static func identityDiag() -> String {
        let bundle = Bundle.main.bundleIdentifier
            ?? "?"
        guard let path = Bundle.main.path(
            forResource: "embedded",
            ofType: "mobileprovision"),
            let data = try? Data(
                contentsOf: URL(
                    fileURLWithPath: path))
        else {
            return "bundle=\(bundle) "
                + "profile=none appid=none"
        }
        let text = String(decoding: data,
                          as: UTF8.self)
        guard let start = text.range(of: "<?xml"),
              let end = text.range(of: "</plist>"),
              let plistData = String(
                  text[start.lowerBound
                      ..< end.upperBound])
                  .data(using: .utf8),
              let obj = try? PropertyListSerialization
                  .propertyList(
                      from: plistData,
                      options: [], format: nil),
              let dict = obj as? [String: Any]
        else {
            return "bundle=\(bundle) "
                + "profile=unparsed appid=none"
        }
        let team = (dict["TeamIdentifier"]
            as? [String])?.first ?? "?"
        let ent = dict["Entitlements"]
            as? [String: Any]
        let appID = ent?["application-identifier"]
            as? String ?? "none"
        return "bundle=\(bundle) "
            + "profile=present team=\(team) "
            + "appid=\(appID)"
    }


    /// 系统节流回调（线 CO 系统侧回执）：系统
    /// 因资源约束节流索引时调起 delegate——本
    /// 回调由系统发起，出现即证明系统已登记本
    /// app 并在调度其索引（判据见文件头系统侧
    /// 判别诊断段）。
    func searchableIndexDidThrottle(
        _ searchableIndex: CSSearchableIndex) {
        DiagLog.shared.log(.info,
            "SYS27 spotlight delegate-callback "
            + "kind=throttle state=on src=sys27")
    }

    func searchableIndexDidFinishThrottle(
        _ searchableIndex: CSSearchableIndex) {
        DiagLog.shared.log(.info,
            "SYS27 spotlight delegate-callback "
            + "kind=throttle state=off src=sys27")
    }

    /// 系统枚举回执（线 CO）：通配查询枚举系统
    /// 实际持有的条目标识全集，与 app 账本对
    /// 账——sys 为系统持有数、missing 为账本认
    /// 已索引而系统无、extra 为系统有而账本无
    /// （活动自带条目等），donated 认最近捐赠
    /// 篇在系统集内。iOS 27.2 SDK 的
    /// CSSearchableIndex 无
    /// fetchAllSearchableItemIdentifiers，以通
    /// 配 CSSearchQuery 枚举替代（查询走系统索
    /// 引存储、返回系统持有集，与按标题探针的
    /// 命中判读分账）。提交记账后系统处理有秒
    /// 级窗口，故枚举两轮（即时+3s 复核）分处
    /// 理窗与真缺席；查询保活至完成、8s 超时
    /// 以已收集结算不悬空。
    func systemEnumeration(round: Int) {
        let ctx = CSSearchQueryContext()
        ctx.fetchAttributes = ["title"]
        let query = CSSearchQuery(
            queryString: "*", queryContext: ctx)
        var ids: [String] = []
        var settled = false
        func settle(error: Error?) {
            if settled { return }
            settled = true
            queue.async { [weak self] in
                guard let self else { return }
                self.liveEnumQueries.removeAll {
                    $0 === query
                }
                self.loadLedgerLocked()
                let sysSet = Set(
                    ids.map(Self.memoID(from:)))
                let ledgerSet = Set(self.indexed.keys)
                let missing = ledgerSet
                    .subtracting(sysSet).count
                let extra = sysSet
                    .subtracting(ledgerSet).count
                let donated = self.lastDonatedID.map {
                    sysSet.contains($0) ? 1 : 0
                } ?? -1
                DiagLog.shared.log(.info,
                    "SYS27 spotlight sysenum "
                    + "round=\(round) sys=\(ids.count) "
                    + "ledger=\(ledgerSet.count) "
                    + "missing=\(missing) "
                    + "extra=\(extra) "
                    + "donated=\(donated) "
                    + "err=\(error.map { String(describing: $0) } ?? "nil") "
                    + "src=sys27")
                if round == 1 {
                    self.queue.asyncAfter(
                        deadline: .now() + 3) {
                        [weak self] in
                        self?.systemEnumeration(round: 2)
                    }
                }
            }
        }
        query.foundItemsHandler = { hits in
            ids.append(contentsOf:
                hits.map(\.uniqueIdentifier))
        }
        query.completionHandler = { error in
            settle(error: error)
        }
        liveEnumQueries.append(query)
        query.start()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 8) {
            settle(error: nil)
        }
    }


    /// 活动保存回执（线 CO 系统侧回执）：系统
    /// 保存当前活动时调起——本回调由系统发起，
    /// activity-save 行出现即证明系统已消费捐
    /// 赠活动（与 app 侧 activity-donate 行分
    /// 账）；捐赠后无此行=系统未消费活动，问题
    /// 在注册触发面（判据见文件头系统侧判别诊
    /// 断段）。
    func userActivityWillSave(
        _ userActivity: NSUserActivity) {
        DiagLog.shared.log(.info,
            "SYS27 spotlight activity-save "
            + "id=\(userActivity.persistentIdentifier ?? "?") "
            + "src=sys27")
    }

    /// 活动续接回执（线 CO）：活动在其他设备
    /// 被续接时系统调起，出现即证明活动已进系
    /// 统活动面并被回读。
    func userActivityWasContinued(
        _ userActivity: NSUserActivity) {
        DiagLog.shared.log(.info,
            "SYS27 spotlight activity-continued "
            + "id=\(userActivity.persistentIdentifier ?? "?") "
            + "src=sys27")
    }
}

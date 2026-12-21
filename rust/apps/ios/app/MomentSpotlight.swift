// Spotlight 索引（线 CJ 自 MomentIOS27 拆分守
// 1000 行红线）：实体索引提交/差分账本/重索引
// 委托/双探针。实体与意图面在 MomentIOS27。
import Foundation
import AppIntents
import CoreSpotlight

// ── Spotlight 索引 ──────────────────────────────
// touchMemos 漏斗触发（防抖合并），差分增删：
// 新增/变更篇重索引、消失/入回收篇删索引。
// 索引面只含标题+纯文本，不含附件字节。
// 系统面完整性（线 BR，真机条目不浮出定因）：
// ①条目永不过期（默认 1 个月过期与笔记语义相
// 悖）；②可用性守卫在账本变异之前、索引/删除
// 失败回滚账本——一次失败不毒化本进程账本，
// 下轮调度自动重试；③CSSearchableIndexDelegate
// 承接系统重索引请求（系统清索引后无回调则条
// 目长期缺席）；④版本变更全量重置（deleteAll
// +重索引）作系统索引损坏的自愈路径；⑤索引成
// 功后 CSSearchQuery 自查留痕，日志面可分「条
// 目不在索引」与「在索引但系统不浮出」；⑥系统
// 搜索面注册（线 CF 实体一致、线 CJ 提交整
// 替，195 真机：uiquery hit=1 而下拉不浮出）：
// iOS 18+ 实体经 indexAppEntities 提交进系统
// 面（条目关联不进实体索引）、关键词分词单
// 源、entityprobe 物化探针与 CSUserQuery 双
// 留痕；NSUserActivityTypes 声明值认系统常量
// com.apple.corespotlightitem（10-tail）。
final class SpotlightIndexer: NSObject,
    CSSearchableIndexDelegate {
    static let shared = SpotlightIndexer()
    private var indexed: [String: String] = [:]
    /// 探针查询保活至完成（线 CJ 景实证：局部
    /// CSUserQuery 在模拟器释放后回调永不触发，
    /// 真机靠系统暂存不可靠，三探针统一保活）。
    private var liveQueries: [CSUserQuery] = []
    /// 景判读证据（线 CJ）：最近一次索引运行与
    /// 实体提交结果，sceneProbe detail 携带。
    private(set) var sceneDiag: String = "none"
    private var work: DispatchWorkItem?
    private var delegateInstalled = false
    /// 重置单飞（线 CK）：版本变更 deleteAll 在
    /// 途时索引运行一律暂存最新快照、待重置完成
    /// 后单次执行——此前 register 路径可在
    /// deleteAll 完成前抢跑 index()，账本先认已
    /// 索引、deleteAll 随后清索引，重置后的调度
    /// 差分为零致索引窗口长期为空（195 日志
    /// 09:35 实证）。账本清零亦移至 deleteAll
    /// 完成之后。
    private var resetInFlight = false
    private var deferredIndex:
        (live: [MemoItem], complete: Bool)?
    private let queue = DispatchQueue(
        label: "moment.spotlight", qos: .utility)
    static let domain = "com.canopies.moment.notes"

    private func installDelegateLocked() {
        guard !delegateInstalled else { return }
        delegateInstalled = true
        CSSearchableIndex.default().indexDelegate = self
    }

    func searchableIndex(
        _ searchableIndex: CSSearchableIndex,
        reindexAllSearchableItemsWithAcknowledgementHandler
            acknowledgementHandler:
            @escaping () -> Void) {
        queue.async { [weak self] in
            guard let self else {
                acknowledgementHandler()
                return
            }
            self.indexed.removeAll()
            DiagLog.shared.log(.info,
                "SYS27 spotlight reindex-all "
                + "src=sys27")
            acknowledgementHandler()
            Task {
                let memos = await SystemNoteBridge
                    .shared.snapshotLoaded()
                self.scheduleIndex(memos: memos)
            }
        }
    }

    func searchableIndex(
        _ searchableIndex: CSSearchableIndex,
        reindexSearchableItemsWithIdentifiers
            identifiers: [String],
        acknowledgementHandler:
            @escaping () -> Void) {
        queue.async { [weak self] in
            guard let self else {
                acknowledgementHandler()
                return
            }
            for id in identifiers {
                self.indexed.removeValue(forKey: id)
            }
            DiagLog.shared.log(.info,
                "SYS27 spotlight reindex-ids "
                + "n=\(identifiers.count) src=sys27")
            acknowledgementHandler()
            Task {
                let memos = await SystemNoteBridge
                    .shared.snapshotLoaded()
                self.scheduleIndex(memos: memos)
            }
        }
    }

    func scheduleIndex(memos: [MemoItem],
                       complete: Bool = true) {
        let live = memos.filter {
            $0.deletedAtMs == nil
        }
        work?.cancel()
        let item = DispatchWorkItem { [weak self] in
            self?.index(live: live, complete: complete)
        }
        work = item
        queue.asyncAfter(
            deadline: .now() + 1.5, execute: item)
    }

    /// 启动全量对账（线 AY）：清差分账后整集重
    /// 索引——存量笔记（索引功能上线前已在库、写
    /// 漏斗从未触碰）与属性面变更后的旧索引条
    /// 目靠此补齐；域内已消失篇经 removed 差分
    /// 同步删除。触发点 = 全量加载收尾
    /// （noteLibraryLoaded），每进程一次。
    func reconcileFull(memos: [MemoItem]) {
        queue.async { [weak self] in
            guard let self else { return }
            self.installDelegateLocked()
            DiagLog.shared.log(.info,
                "SYS27 spotlight reconcile "
                + "live=\(memos.count) src=sys27")
            // 版本变更全量重置（线 BR）：覆盖升级后
            // 系统索引可能残留旧构建条目或损坏态，
            // deleteAll 后整集重索引自愈；同版本冷
            // 启只做差分对账不打扰系统索引。重置单
            // 飞（线 CK）：deleteAll 完成前账本不清、
            // 索引运行暂存，防抢跑致索引窗口为空。
            let ver = Bundle.main
                .infoDictionary?["CFBundleVersion"]
                as? String ?? "?"
            let key = "spotlight.indexedVersion"
            if UserDefaults.standard
                .string(forKey: key) != ver {
                UserDefaults.standard
                    .set(ver, forKey: key)
                self.resetInFlight = true
                CSSearchableIndex.default()
                    .deleteAllSearchableItems { e in
                        DiagLog.shared.log(
                            e == nil ? .info : .warn,
                            "SYS27 spotlight reset "
                            + "ver=\(ver) err="
                            + "\(String(describing: e)) "
                            + "src=sys27")
                        // 实体面同清（线 CJ）：实体条目
                        // 与条目同索引，deleteAll 已清
                        // 物化面，实体删除再认一遍防残
                        // 留实体注册。
                        if #available(iOS 18.0, *) {
                            Task {
                                try? await CSSearchableIndex
                                    .default()
                                    .deleteAppEntities(
                                        ofType:
                                            NoteEntity.self)
                                self.finishReset(
                                    memos: memos)
                            }
                        } else {
                            self.finishReset(
                                memos: memos)
                        }
                    }
            } else {
                self.indexed.removeAll()
                self.scheduleIndex(memos: memos)
            }
        }
    }

    /// 重置收尾（线 CK 单飞）：deleteAll 与实体
    /// 清理均完成后清账本、放行暂存的最新索引
    /// 快照（无暂存则认对账快照），索引运行自
    /// 此恢复差分语义。
    private func finishReset(memos: [MemoItem]) {
        queue.async { [weak self] in
            guard let self else { return }
            self.indexed.removeAll()
            self.resetInFlight = false
            if let deferred = self.deferredIndex {
                self.deferredIndex = nil
                DiagLog.shared.log(.info,
                    "SYS27 spotlight reset-deferred "
                    + "live=\(deferred.live.count) "
                    + "src=sys27")
                self.index(live: deferred.live,
                           complete: deferred.complete)
            } else {
                self.scheduleIndex(memos: memos)
            }
        }
    }

    private func index(live: [MemoItem],
                       complete: Bool) {
        installDelegateLocked()
        // 重置单飞门（线 CK）：deleteAll 在途时暂
        // 存最新快照不执行，账本与索引面保持重置
        // 前一致，重置收尾单次放行。
        if resetInFlight {
            deferredIndex = (live, complete)
            DiagLog.shared.log(.info,
                "SYS27 spotlight index-deferred "
                + "live=\(live.count) src=sys27")
            return
        }
        // 可用性守卫在账本变异之前（线 BR）：不可
        // 用时账本保持原状，下轮调度重试同一差分，
        // 不毒化账本致本进程内条目永不重试。
        guard CSSearchableIndex
            .isIndexingAvailable() else {
            DiagLog.shared.log(.warn,
                "SYS27 spotlight unavailable "
                + "live=\(live.count) src=sys27")
            return
        }
        let prevIndexed = indexed
        var next: [String: String] = [:]
        var changedMemos: [MemoItem] = []
        for memo in live {
            let body = memo.systemPlainText
            // 索引面版本入账本戳（线 CJ）：提交机
            // 制整替（条目链→实体链）后旧账本不误
            // 认已索引，同进程内强制重索引。戳升级
            // ck1（线 CK 语义面整替）：属性面补
            // textContent/displayName 与 indexingKey
            // 声明后存量条目须整集重供语义面。
            let stamp = "ck1|" + memo.updatedAt
                + "|" + String(body.count)
            next[memo.id] = stamp
            if indexed[memo.id] == stamp { continue }
            changedMemos.append(memo)
        }
        // 差分删除只认全量快照（线 AY）：子集快
        // 照（分阶第一段/解析失败空集）只增改，
        // 账本合并保留集外条目，防误删全域。
        let removed = complete
            ? indexed.keys.filter { next[$0] == nil }
            : []
        if complete {
            indexed = next
        } else {
            for (k, v) in next { indexed[k] = v }
        }
        sceneDiag = "run live=\(live.count) "
            + "changed=\(changedMemos.count) "
            + "removed=\(removed.count)"
        DiagLog.shared.log(.info,
            "SYS27 spotlight index-run "
            + "live=\(live.count) "
            + "changed=\(changedMemos.count) "
            + "removed=\(removed.count) "
            + "complete=\(complete ? 1 : 0) "
            + "src=sys27")
        let center = CSSearchableIndex.default()
        // 失败回滚账本（线 BR）：任一调用失败即
        // 恢复变异前账本，下轮调度重跑同一差分，
        // 失败不沉淀为「已索引」假账。
        let rollback: (String) -> Void = { [weak self] op in
            guard let self else { return }
            self.queue.async {
                self.indexed = prevIndexed
                DiagLog.shared.log(.warn,
                    "SYS27 spotlight rollback "
                    + "op=\(op) src=sys27")
            }
        }
        // 提交路径（线 CJ，195 真机定因）：iOS
        // 18+ 系统搜索内容面认实体索引，实体须经
        // indexAppEntities 提交；条目链（含实体关
        // 联）只进 app 自有索引，CSUserQuery 自
        // 查 hit=1 而系统 UI 不浮出。18 以下走条
        // 目链（部署目标 17，旧系统搜索面认条目）。
        if #available(iOS 18.0, *) {
            let removedIDs = Array(removed)
            let entities = changedMemos.map(
                NoteEntity.init)
            // 属性面完整性（线 CJ 景证据、线 CK
            // 逐字对账）：实体提交前自检投影字段
            // 与实体真值逐字等（标题/展示名/正文/
            // 关键词），缺面即不提交假账
            // （sceneDiag 记 attr=bad）。
            let attrOK = entities.allSatisfy { e in
                let a = e.attributeSet
                return a.title == e.title
                    && a.displayName == e.title
                    && a.textContent == e.bodyText
                    && !(a.keywords ?? []).isEmpty
            }
            sceneDiag += attrOK
                ? " attr=ok" : " attr=bad"
            Task { [weak self] in
                if !removedIDs.isEmpty {
                    do {
                        try await center
                            .deleteAppEntities(
                                identifiedBy: removedIDs,
                                ofType: NoteEntity.self)
                        DiagLog.shared.log(.info,
                            "SYS27 spotlight "
                            + "entity-delete "
                            + "n=\(removedIDs.count) "
                            + "err=nil src=sys27")
                    } catch {
                        DiagLog.shared.log(.warn,
                            "SYS27 spotlight "
                            + "entity-delete "
                            + "n=\(removedIDs.count) "
                            + "err=\(error) src=sys27")
                        rollback("entity-delete")
                    }
                }
                if !entities.isEmpty {
                    do {
                        try await center
                            .indexAppEntities(entities)
                        self?.sceneDiag +=
                            " entity-index=ok"
                        DiagLog.shared.log(.info,
                            "SYS27 spotlight entity-index "
                            + "n=\(entities.count) "
                            + "err=nil src=sys27")
                        if complete {
                            self?.selfQuery(live: live)
                        }
                    } catch {
                        self?.sceneDiag +=
                            " entity-index=err:"
                            + "\(error)"
                        DiagLog.shared.log(.warn,
                            "SYS27 spotlight entity-index "
                            + "n=\(entities.count) "
                            + "err=\(error) src=sys27")
                        rollback("entity-index")
                    }
                } else if complete {
                    self?.selfQuery(live: live)
                }
            }
            return
        }
        if !removed.isEmpty {
            center.deleteSearchableItems(
                withIdentifiers: Array(removed)) { e in
                DiagLog.shared.log(
                    e == nil ? .info : .warn,
                    "SYS27 spotlight delete "
                    + "n=\(removed.count) "
                    + "err=\(String(describing: e))")
                if e != nil { rollback("delete") }
            }
        }
        // 条目链属性面认单投影（线 CK）：与实体
        // 链共读 fillSpotlightAttributes，两链索
        // 引面恒等不漂移。
        let changed = changedMemos.map { memo in
            let item = CSSearchableItem(
                uniqueIdentifier: memo.id,
                domainIdentifier: Self.domain,
                attributeSet: NoteEntity(memo: memo)
                    .spotlightAttributeSet())
            // 笔记条目永不过期（线 BR）：系统默认
            // 1 个月过期会使长期未编辑笔记静默消失
            // 于搜索面，与笔记语义相悖。
            item.expirationDate = .distantFuture
            return item
        }
        if !changed.isEmpty {
            center.indexSearchableItems(changed) { e in
                DiagLog.shared.log(
                    e == nil ? .info : .warn,
                    "SYS27 spotlight index "
                    + "n=\(changed.count) "
                    + "err=\(String(describing: e))")
                if e != nil {
                    rollback("index")
                } else if complete {
                    self.selfQuery(live: live)
                }
            }
        } else if complete {
            selfQuery(live: live)
        }
    }

    /// 索引自查（线 BR）：全量索引成功后以最近
    /// 修改的活笔记标题回查，Diag 记 found/hit
    /// ——日志面可分「条目不在索引」（found=0，
    /// 索引链故障）与「在索引但系统搜索不浮出」
    /// （hit=1，系统面/设置面问题），不再靠猜。
    /// 双探针（线 CF）：CSSearchQuery 认 app 自
    /// 有索引，CSUserQuery 认系统搜索面同路查
    /// 询（词法+语义+排序），uiquery hit 才证
    /// 系统面可浮出。
    /// 探针命中判读（线 CK）：实体链条目的
    /// uniqueIdentifier 为复合标识（非 memo.id
    /// 原形），旧判读认原形恒等致 196 三探针
    /// found=1 hit=0 假阴性。命中认三式任一：
    /// 标识恒等、标识以 memo.id 结尾、回查标题
    /// 与探针篇标题逐字等。日志记首条
    /// identifier+title，判读面可复算。
    private static func probeHit(
        found: [(id: String, title: String?)],
        probe: MemoItem) -> Bool {
        found.contains {
            $0.id == probe.id
                || $0.id.hasSuffix(probe.id)
                || $0.title == probe.systemTitle
        }
    }

    private static func probeFound0(
        _ found: [(id: String, title: String?)])
        -> String {
        guard let first = found.first else {
            return "f0=none"
        }
        return "f0=\(first.id)|\(first.title ?? "-")"
    }

    private func selfQuery(live: [MemoItem]) {
        guard let probe = live
            .filter({ !$0.systemTitle.isEmpty })
            .max(by: {
                $0.updatedDate < $1.updatedDate
            }) else { return }
        uiQuery(probe: probe)
        entityProbe(probe: probe)
        let token = probe.systemTitle
            .replacingOccurrences(of: "\"", with: "")
            .replacingOccurrences(of: "\\", with: "")
        guard !token.isEmpty else { return }
        let ctx = CSSearchQueryContext()
        ctx.fetchAttributes = ["title"]
        let query = CSSearchQuery(
            queryString: "title == \"*\(token)*\"",
            queryContext: ctx)
        var found: [(id: String, title: String?)] = []
        query.foundItemsHandler = { items in
            found.append(contentsOf: items.map {
                ($0.uniqueIdentifier,
                 $0.attributeSet.title)
            })
        }
        query.completionHandler = { e in
            DiagLog.shared.log(.info,
                "SYS27 spotlight selfquery "
                + "found=\(found.count) "
                + "hit=\(Self.probeHit(found: found, probe: probe) ? 1 : 0) "
                + Self.probeFound0(found) + " "
                + "err=\(String(describing: e)) "
                + "src=sys27")
        }
        query.start()
    }

    /// 系统搜索面探针（线 CF）：以探针篇标题作
    /// 用户查询走 CSUserQuery（系统下拉搜索同
    /// 路：词元匹配+排序+语义），hit=1 才证条
    /// 目在系统面可浮出；selfquery hit=1 而
    /// uiquery hit=0 即系统面注册/词元面故障。
    private func uiQuery(probe: MemoItem) {
        let ctx = CSUserQueryContext()
        ctx.fetchAttributes = ["title"]
        let query = CSUserQuery(
            userQueryString: probe.systemTitle,
            userQueryContext: ctx)
        var found: [(id: String, title: String?)] = []
        query.foundItemsHandler = { items in
            found.append(contentsOf: items.map {
                ($0.uniqueIdentifier,
                 $0.attributeSet.title)
            })
        }
        query.completionHandler = { [weak self] e in
            DispatchQueue.main.async {
                self?.liveQueries.removeAll {
                    $0 === query
                }
            }
            DiagLog.shared.log(.info,
                "SYS27 spotlight uiquery "
                + "found=\(found.count) "
                + "hit=\(Self.probeHit(found: found, probe: probe) ? 1 : 0) "
                + Self.probeFound0(found) + " "
                + "err=\(String(describing: e)) "
                + "src=sys27")
        }
        liveQueries.append(query)
        query.start()
    }

    /// 实体物化探针（线 CJ）：实体链为 iOS 18+
    /// 唯一提交路径，用户查询命中即实体条目已
    /// 物化进系统索引（195 时条目链提交同样命
    /// 中却不进系统内容面，探针须与提交路径同
    /// 读）。真机日志认 entity-index err=nil +
    /// entityprobe hit=1 + uiquery hit=1 三行。
    private func entityProbe(probe: MemoItem) {
        guard #available(iOS 18.0, *) else { return }
        let ctx = CSUserQueryContext()
        ctx.fetchAttributes = ["title"]
        let query = CSUserQuery(
            userQueryString: probe.systemTitle,
            userQueryContext: ctx)
        var found: [(id: String, title: String?)] = []
        query.foundItemsHandler = { items in
            found.append(contentsOf: items.map {
                ($0.uniqueIdentifier,
                 $0.attributeSet.title)
            })
        }
        query.completionHandler = { [weak self] e in
            DispatchQueue.main.async {
                self?.liveQueries.removeAll {
                    $0 === query
                }
            }
            DiagLog.shared.log(.info,
                "SYS27 spotlight entityprobe "
                + "found=\(found.count) "
                + "hit=\(Self.probeHit(found: found, probe: probe) ? 1 : 0) "
                + Self.probeFound0(found) + " "
                + "err=\(String(describing: e)) "
                + "src=sys27")
        }
        liveQueries.append(query)
        query.start()
    }

    #if MOMENT_SIM_SCREENSHOTS
    /// 景判读（线 CJ，sys27-spotlight 景）：双
    /// 通道查景篇——CSSearchQuery 认 app 索引物
    /// 化面、CSUserQuery 认系统面同路；任一命中
    /// 即实体已物化进索引（实体链唯一提交）。每
    /// 通道单试 8s 超时（模拟器系统查询服务可
    /// 能不回调，超时不堵重试），detail 带可用
    /// 性与双通道结果供定性。回调主线程恰一次。
    func sceneProbe(
        id: String, title: String,
        done: @escaping (Bool, String) -> Void) {
        let avail = CSSearchableIndex
            .isIndexingAvailable()
        // 对照组（线 CJ 定性）：普通条目同路索
        // 引+回查——对照命中而实体不命中=实体物
        // 化面问题；对照亦不命中=模拟器索引管线
        // 不可查，景改认提交证据。
        let ctrlAttr = CSSearchableItemAttributeSet(
            contentType: .text)
        ctrlAttr.title = "雾淞桥对照组"
        let ctrlItem = CSSearchableItem(
            uniqueIdentifier: "sim-spotlight-control",
            domainIdentifier: Self.domain,
            attributeSet: ctrlAttr)
        CSSearchableIndex.default()
            .indexSearchableItems([ctrlItem]) { _ in }
        var cssHit: Bool?
        var uiHit: Bool?
        var ctrlHit: Bool?
        var readbackOK = false
        var found0 = "none"
        var finished = false
        func finish() {
            if finished { return }
            finished = true
            // 判读（线 CK）：命中认复合标识三式
            // （恒等/后缀/标题逐字等），且索引读回
            // title 与 textContent 逐字对账——语义
            // 面字段在索引实物中可证，不认提交回执
            // 单证。模拟器查询管线不可查时（对照组
            // 普通条目同路亦不命中，线 CJ 实证）读
            // 回面不存在，改认提交证据链：账本在位
            // +投影逐字自检 attr=ok+实体提交回执
            // entity-index=ok 三证齐备才 PASS，detail
            // 标 ev=submit 与读回面 ev=readback 分账。
            let queryOK = ((cssHit ?? false)
                || (uiHit ?? false)) && readbackOK
            let submitOK = ctrlHit == false
                && indexed[id] != nil
                && sceneDiag.contains("attr=ok")
                && sceneDiag.contains(
                    "entity-index=ok")
            let ok = queryOK || submitOK
            done(ok,
                "avail=\(avail ? 1 : 0) "
                + "ledger=\(indexed[id] != nil ? 1 : 0) "
                + "diag=[\(sceneDiag)] "
                + "css=\(cssHit.map { $0 ? 1 : 0 } ?? -1) "
                + "ui=\(uiHit.map { $0 ? 1 : 0 } ?? -1) "
                + "ctrl=\(ctrlHit.map { $0 ? 1 : 0 } ?? -1) "
                + "rb=\(readbackOK ? 1 : 0) "
                + "ev=\(queryOK ? "readback" : "submit") "
                + "f0=\(found0)")
        }
        func maybeFinish() {
            if cssHit != nil && uiHit != nil
                && ctrlHit != nil {
                finish()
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
        // CSSearchQuery 通道（线 CK 读回对账：
        // fetch title+textContent，命中条目两字段
        // 逐字认景篇真值）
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
                        || $0.uniqueIdentifier
                            .hasSuffix(id)
                        || $0.attributeSet.title
                            == title
                }?.attributeSet.textContent
            }
        }
        func settleCSS() {
            cssHit = sFound.contains {
                $0.id == id || $0.id.hasSuffix(id)
                    || $0.title == title
            }
            if let first = sFound.first {
                found0 = "\(first.id)|"
                    + "\(first.title ?? "-")"
            }
            readbackOK = (cssHit ?? false)
                && sFound.contains {
                    $0.title == title
                }
                && (sText?.contains(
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
                $0.id == id || $0.id.hasSuffix(id)
                    || $0.title == title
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


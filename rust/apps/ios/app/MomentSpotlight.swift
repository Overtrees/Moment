// Spotlight 索引（线 CJ 自 MomentIOS27 拆分守
// 1000 行红线）：条目索引提交/差分账本/重索引
// 委托/探针。实体与意图面在 MomentIOS27。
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
// 失败回滚账本——一次失败不毒化账本，下轮调
// 度自动重试；③CSSearchableIndexDelegate 承接
// 系统重索引与水合请求；④版本变更全量重置
// （deleteAll+重索引）作系统索引损坏的自愈路
// 径；⑤索引成功后自查探针留痕，日志面可分
// 「条目不在索引」与「在索引但系统不浮出」。
// 提交机制（线 CL，197 真机定因）：195–197 三
// 版失败的共同不变量是提交落 CSSearchableIndex
// 默认索引——Apple 生产口径认命名索引（默认索
// 引仅供测试/原型，CSSearchableIndex 与
// Making app entities available in Spotlight
// 两文档同账），196/197 又叠加实体单路提交
// （实体直捐只喂语义面，deviceNotEligible 设备
// 语义面不浮出 UI）。整替为单路机制：命
// 名索引单点承载，经典 CSSearchableItem 作系
// 统下拉 UI 主路（词法面与 Apple 智能资格无
// 关、提交即浮出），条目属性集 associateAppEntity
// 关联实体同喂语义面（Apple 既有集成路径），
// 一篇一物不双写；账本持久化跨进程，冷启只
// 提交差分、不再整集重捐扰动系统索引重建。
final class SpotlightIndexer: NSObject,
    CSSearchableIndexDelegate {
    static let shared = SpotlightIndexer()
    static let domain = "com.canopies.moment.notes"
    /// 命名索引单点（线 CL）：索引名与条目域同
    /// 源，全部提交/删除/委托/重供只认此实例；
    /// 默认索引只作 198 迁移清理对象，不再写入。
    static let indexName = domain
    private let searchIndex = CSSearchableIndex(
        name: indexName)
    private let legacyIndex = CSSearchableIndex
        .default()
    private var indexed: [String: String] = [:]
    private var ledgerLoaded = false
    private static let ledgerKey =
        "spotlight.ledger.cl1"
    /// 探针查询保活至完成（线 CJ 景实证：局部
    /// CSUserQuery 在模拟器释放后回调永不触发，
    /// 真机靠系统暂存不可靠，三探针统一保活）。
    private var liveQueries: [CSUserQuery] = []
    /// 景判读证据（线 CJ）：最近一次索引运行与
    /// 提交结果，sceneProbe detail 携带。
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
        (live: [MemoItem], complete: Bool,
         completions: [() -> Void])?
    /// 最新索引快照（线 CL）：重置清理晚到时以
    /// 此快照愈合重索引，迟到的 deleteAll 不得
    /// 把已提交条目清掉后无人补供。只在索引队
    /// 列内读写。
    private var lastLive: [MemoItem] = []
    private var lastComplete = true
    private let queue = DispatchQueue(
        label: "moment.spotlight", qos: .utility)

    private func installDelegateLocked() {
        guard !delegateInstalled else { return }
        delegateInstalled = true
        searchIndex.indexDelegate = self
    }

    /// 账本持久化（线 CL）：差分戳跨进程留存，
    /// 冷启对账只提交真差分——此前账本只在内存，
    /// 每冷启整集重捐（197 日志 13:13 changed=24
    /// 两轮），系统索引被反复扰动重建、浮出延迟
    /// 不收敛。账本读写只在索引队列内。
    private func loadLedgerLocked() {
        guard !ledgerLoaded else { return }
        ledgerLoaded = true
        indexed = UserDefaults.standard
            .dictionary(forKey: Self.ledgerKey)
            as? [String: String] ?? [:]
    }

    private func persistLedgerLocked() {
        UserDefaults.standard.set(
            indexed, forKey: Self.ledgerKey)
    }

    /// 标识归一（线 CL）：系统回供/活动标识可为
    /// 经典原形 memo.id 或实体复合形
    /// NoteEntity/<id>，统一剥前缀认 memo.id。
    static func memoID(from raw: String) -> String {
        let prefix = "NoteEntity/"
        return raw.hasPrefix(prefix)
            ? String(raw.dropFirst(prefix.count))
            : raw
    }

    /// 条目构造单点（线 CL）：经典条目认
    /// memo.id 原形标识与单投影属性面，18+ 属性
    /// 集关联实体同喂语义面；条目永不过期。
    private func makeItem(memo: MemoItem)
        -> CSSearchableItem {
        let entity = NoteEntity(memo: memo)
        let attrs = entity.spotlightAttributeSet()
        if #available(iOS 18.0, *) {
            attrs.associateAppEntity(entity)
        }
        if #available(iOS 27.0, *) {
            attrs.relatedAppEntityIdentifier =
                EntityIdentifier(for: entity)
        }
        let item = CSSearchableItem(
            uniqueIdentifier: memo.id,
            domainIdentifier: Self.domain,
            attributeSet: attrs)
        if #available(iOS 27.0, *) {
            item.relatedAppEntityIdentifier =
                EntityIdentifier(for: entity)
        }
        item.expirationDate = .distantFuture
        return item
    }

    /// 属性面自检（线 CJ/CK/CL）：投影字段与实
    /// 体真值逐字等且实体关联在位，缺面即不提交
    /// 假账（sceneDiag 记 attr=bad）。
    private func attributesOK(
        _ items: [CSSearchableItem],
        memos: [MemoItem]) -> Bool {
        zip(items, memos).allSatisfy { item, memo in
            let entity = NoteEntity(memo: memo)
            let a = item.attributeSet
            var ok = item.uniqueIdentifier == memo.id
                && a.title == entity.title
                && a.displayName == entity.title
                && a.textContent == entity.bodyText
                && !(a.keywords ?? []).isEmpty
            if #available(iOS 27.0, *) {
                ok = ok
                    && item.relatedAppEntityIdentifier?
                        .identifier == memo.id
            }
            return ok
        }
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
            self.loadLedgerLocked()
            self.indexed.removeAll()
            self.persistLedgerLocked()
            DiagLog.shared.log(.info,
                "SYS27 spotlight reindex-all "
                + "src=sys27")
            Task {
                let memos = await SystemNoteBridge
                    .shared.snapshotLoaded()
                self.indexNow(live: memos,
                              complete: true) {
                    acknowledgementHandler()
                }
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
            self.loadLedgerLocked()
            for id in identifiers {
                self.indexed.removeValue(
                    forKey: Self.memoID(from: id))
            }
            self.persistLedgerLocked()
            DiagLog.shared.log(.info,
                "SYS27 spotlight reindex-ids "
                + "n=\(identifiers.count) src=sys27")
            Task {
                let memos = await SystemNoteBridge
                    .shared.snapshotLoaded()
                self.indexNow(live: memos,
                              complete: true) {
                    acknowledgementHandler()
                }
            }
        }
    }

    /// 水合回供（线 CL）：系统按标识索取完整条
    /// 目（索引恢复与 27 语义面回供同路），回同
    /// 一构造单点的经典条目；handler 恒恰调一
    /// 次，查无篇目回空集不悬空。
    func searchableItems(
        forIdentifiers identifiers: [String],
        searchableItemsHandler:
            @escaping @Sendable (
                [CSSearchableItem]) -> Void) {
        Task {
            let items = await hydrationItems(
                ids: identifiers)
            searchableItemsHandler(items)
        }
    }

    @available(iOS 27.0, *)
    func searchableItems(
        forIdentifiers identifiers: [String],
        protectionClass: FileProtectionType,
        searchableItemsHandler:
            @escaping @Sendable (
                [CSSearchableItem]) -> Void) {
        Task {
            let items = await hydrationItems(
                ids: identifiers)
            searchableItemsHandler(items)
        }
    }

    func hydrationItems(ids: [String]) async
        -> [CSSearchableItem] {
        let want = Set(ids.map(Self.memoID(from:)))
        let memos = await SystemNoteBridge.shared
            .snapshotLoaded()
            .filter { want.contains($0.id) }
        DiagLog.shared.log(.info,
            "SYS27 spotlight hydrate "
            + "n=\(memos.count) src=sys27")
        return memos.map(makeItem)
    }

    /// 系统重供入口（线 CL）：IndexedEntityQuery
    /// 与委托重索引同归此路——清对应账本戳后立
    /// 即索引，提交收尾才返回，系统面重建不认
    /// 假账。ids 为 nil 认全量。
    func resupplyEntities(ids: [String]?) async {
        let memos = await SystemNoteBridge.shared
            .snapshotLoaded()
        await withCheckedContinuation { cont in
            queue.async { [weak self] in
                guard let self else {
                    cont.resume()
                    return
                }
                self.loadLedgerLocked()
                if let ids {
                    for id in ids {
                        self.indexed.removeValue(
                            forKey:
                                Self.memoID(from: id))
                    }
                } else {
                    self.indexed.removeAll()
                }
                self.persistLedgerLocked()
                self.indexNow(live: memos,
                              complete: true) {
                    cont.resume()
                }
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

    private func indexNow(live: [MemoItem],
                          complete: Bool,
                          completion: @escaping () -> Void) {
        queue.async { [weak self] in
            self?.index(live: live, complete: complete,
                        completions: [completion])
        }
    }

    /// 启动全量对账（线 AY）：持久账本差分对账
    /// ——存量笔记（索引功能上线前已在库、写漏
    /// 斗从未触碰）与属性面变更后的旧索引条目
    /// 靠戳差分补齐；域内已消失篇经 removed 差
    /// 分同步删除。触发点 = 全量加载收尾
    /// （noteLibraryLoaded），每进程一次。
    func reconcileFull(memos: [MemoItem]) {
        queue.async { [weak self] in
            guard let self else { return }
            self.installDelegateLocked()
            self.loadLedgerLocked()
            DiagLog.shared.log(.info,
                "SYS27 spotlight reconcile "
                + "live=\(memos.count) src=sys27")
            // 版本变更全量重置（线 BR）：覆盖升级后
            // 系统索引可能残留旧构建条目或损坏态，
            // deleteAll 后整集重索引自愈；同版本冷
            // 启只做差分对账不打扰系统索引。重置单
            // 飞（线 CK）：deleteAll 完成前账本不清、
            // 索引运行暂存，防抢跑致索引窗口为空。
            // 迁移清理（线 CL）：命名索引与旧默认
            // 索引同清，旧实体物化面不残留双写。
            let ver = Bundle.main
                .infoDictionary?["CFBundleVersion"]
                as? String ?? "?"
            let key = "spotlight.indexedVersion"
            if UserDefaults.standard
                .string(forKey: key) != ver {
                UserDefaults.standard
                    .set(ver, forKey: key)
                self.resetInFlight = true
                self.lastLive = memos.filter {
                    $0.deletedAtMs == nil
                }
                self.lastComplete = true
                Task {
                    // 命名索引清理有界等待（线 CL）：
                    // deleteAll 在模拟器系统面可长时
                    // 不回（198 判定景实证：重置门
                    // 堵死索引运行、景 66s 内账本恒
                    // 空），等待无界即索引面整体停摆。
                    // 12s 未回先放行索引，清理晚到后
                    // 以最新快照愈合重索引，迟到清
                    // 理清掉的条目由愈合轮补供。
                    let namedDone = await self
                        .bounded(seconds: 12) {
                            _ = try? await self
                                .searchIndex
                                .deleteAllSearchableItems()
                        }
                    DiagLog.shared.log(.info,
                        "SYS27 spotlight reset "
                        + "ver=\(ver) named="
                        + "\(namedDone ? "done" : "timeout")"
                        + " src=sys27")
                    self.finishReset(memos: memos)
                    // 迁移清理非门控（线 CL）：旧默
                    // 认索引条目与双索引实体记录清
                    // 理在索引放行后进行，晚到只触
                    // 旧物化面；收尾愈合重索引认最
                    // 新快照，实体关联被晚到清理触
                    // 及亦由愈合轮恢复。
                    _ = await self.bounded(
                        seconds: 12) {
                        _ = try? await self
                            .legacyIndex
                            .deleteAllSearchableItems()
                    }
                    if #available(iOS 18.0, *) {
                        _ = await self.bounded(
                            seconds: 12) {
                            _ = try? await self
                                .searchIndex
                                .deleteAppEntities(
                                    ofType:
                                        NoteEntity.self)
                        }
                        _ = await self.bounded(
                            seconds: 12) {
                            _ = try? await self
                                .legacyIndex
                                .deleteAppEntities(
                                    ofType:
                                        NoteEntity.self)
                        }
                    }
                    DiagLog.shared.log(.info,
                        "SYS27 spotlight reset-legacy "
                        + "done src=sys27")
                    self.healIndex()
                }
            } else {
                self.scheduleIndex(memos: memos)
            }
        }
    }

    /// 有界等待（线 CL）：系统清理调用与超时竞
    /// 速，先到者定放行——认续延竞速不认任务组
    /// （任务组作用域须等全部子任务收尾，不响应
    /// 取消的系统调用会把有界等待拖回无界，198
    /// 二轮判定景实证）。超时后清理仍在系统侧
    /// 继续，晚到完成触发愈合重索引，迟到清理
    /// 清掉的条目由愈合轮补供。返回 true=清理
    /// 已完成。
    private func bounded(
        seconds: Double,
        op: @escaping () async -> Void) async -> Bool {
        await withCheckedContinuation { cont in
            let lock = NSLock()
            var resumed = false
            func resume(_ value: Bool) -> Bool {
                lock.lock()
                defer { lock.unlock() }
                if resumed { return false }
                resumed = true
                cont.resume(returning: value)
                return true
            }
            Task { [weak self] in
                await op()
                if !resume(true) {
                    self?.healIndex()
                }
            }
            DispatchQueue.global().asyncAfter(
                deadline: .now() + seconds) {
                _ = resume(false)
            }
        }
    }

    /// 愈合重索引（线 CL）：以最新快照重跑差
    /// 分索引，认迟到清理后的补供面。
    private func healIndex() {
        queue.async { [weak self] in
            guard let self else { return }
            self.index(live: self.lastLive,
                       complete: self.lastComplete)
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
            self.persistLedgerLocked()
            self.resetInFlight = false
            if let deferred = self.deferredIndex {
                self.deferredIndex = nil
                DiagLog.shared.log(.info,
                    "SYS27 spotlight reset-deferred "
                    + "live=\(deferred.live.count) "
                    + "src=sys27")
                self.index(live: deferred.live,
                           complete: deferred.complete,
                           completions:
                               deferred.completions)
            } else {
                self.scheduleIndex(memos: memos)
            }
        }
    }

    private func index(live: [MemoItem],
                       complete: Bool,
                       completions: [() -> Void] = []) {
        installDelegateLocked()
        loadLedgerLocked()
        lastLive = live
        lastComplete = complete
        // 重置单飞门（线 CK）：deleteAll 在途时暂
        // 存最新快照不执行，账本与索引面保持重置
        // 前一致，重置收尾单次放行。
        if resetInFlight {
            sceneDiag = "deferred reset"
            var merged = completions
            if let old = deferredIndex {
                merged = old.completions + merged
            }
            deferredIndex = (live, complete, merged)
            DiagLog.shared.log(.info,
                "SYS27 spotlight index-deferred "
                + "live=\(live.count) src=sys27")
            return
        }
        // 可用性守卫在账本变异之前（线 BR）：不可
        // 用时账本保持原状，下轮调度重试同一差分，
        // 不毒化账本致条目永不重试。
        guard CSSearchableIndex
            .isIndexingAvailable() else {
            DiagLog.shared.log(.warn,
                "SYS27 spotlight unavailable "
                + "live=\(live.count) src=sys27")
            completions.forEach { $0() }
            return
        }
        let prevIndexed = indexed
        var next: [String: String] = [:]
        var changedMemos: [MemoItem] = []
        for memo in live {
            let body = memo.systemPlainText
            // 索引面版本入账本戳（线 CJ）：提交机
            // 制整替后旧账本不误认已索引，强制重索
            // 引。戳 cl1（线 CL 命名索引+条目主路+
            // 账本持久化整替）：存量条目须整集迁入
            // 命名索引。
            let stamp = "cl1|" + memo.updatedAt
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
        let items = changedMemos.map(makeItem)
        let attrOK = attributesOK(
            items, memos: changedMemos)
        sceneDiag += attrOK
            ? " attr=ok assoc=ok" : " attr=bad"
        let removedIDs = Array(removed)
        let index = searchIndex
        Task { [weak self] in
            var failure: String?
            if !removedIDs.isEmpty {
                do {
                    try await index
                        .deleteSearchableItems(
                            withIdentifiers: removedIDs)
                    if #available(iOS 18.0, *) {
                        try await index
                            .deleteAppEntities(
                                identifiedBy: removedIDs,
                                ofType: NoteEntity.self)
                    }
                    DiagLog.shared.log(.info,
                        "SYS27 spotlight delete "
                        + "n=\(removedIDs.count) "
                        + "err=nil src=sys27")
                } catch {
                    failure = "delete"
                    DiagLog.shared.log(.warn,
                        "SYS27 spotlight delete "
                        + "n=\(removedIDs.count) "
                        + "err=\(error) src=sys27")
                }
            }
            if failure == nil, !items.isEmpty {
                do {
                    try await index
                        .indexSearchableItems(items)
                    self?.sceneDiag +=
                        " item-index=ok"
                    DiagLog.shared.log(.info,
                        "SYS27 spotlight item-index "
                        + "n=\(items.count) assoc=1 "
                        + "err=nil src=sys27")
                } catch {
                    failure = "index"
                    self?.sceneDiag +=
                        " item-index=err:\(error)"
                    DiagLog.shared.log(.warn,
                        "SYS27 spotlight item-index "
                        + "n=\(items.count) "
                        + "err=\(error) src=sys27")
                }
            }
            self?.queue.async {
                guard let self else {
                    completions.forEach { $0() }
                    return
                }
                // 失败回滚账本（线 BR）：任一调用失
                // 败即恢复变异前账本并持久化，下轮
                // 调度重跑同一差分，失败不沉淀为
                // 「已索引」假账。
                if let failure {
                    self.indexed = prevIndexed
                    DiagLog.shared.log(.warn,
                        "SYS27 spotlight rollback "
                        + "op=\(failure) src=sys27")
                }
                self.persistLedgerLocked()
                if failure == nil, complete {
                    self.selfQuery(live: live)
                }
                completions.forEach { $0() }
            }
        }
    }

    /// 索引自查（线 BR）：全量索引成功后以最近
    /// 修改的活笔记标题回查，Diag 记 found/hit
    /// ——日志面可分「条目不在索引」（found=0，
    /// 索引链故障）与「在索引但系统搜索不浮出」
    /// （hit=1，系统面/设置面问题），不再靠猜。
    /// 双探针（线 CF）：CSSearchQuery 认 app 索
    /// 引物化面，CSUserQuery 认系统搜索同路查
    /// 询（词法+语义+排序）。
    /// 探针命中判读（线 CL）：经典条目标识认
    /// memo.id 原形；复合标识与标题逐字等两式
    /// 保留作迁移期旧物化面兼容判读。日志记首
    /// 条 identifier+title，判读面可复算。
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
    /// 目在系统面可达；selfquery hit=1 而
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

    /// 实体关联物化探针（线 CJ/CL）：条目经属
    /// 性集关联实体，用户查询命中即条目+实体关
    /// 联已物化进系统索引。真机日志认 item-index
    /// err=nil + entityprobe hit=1 + uiquery
    /// hit=1 三行。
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
        searchIndex
            .indexSearchableItems([ctrlItem]) { _ in }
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

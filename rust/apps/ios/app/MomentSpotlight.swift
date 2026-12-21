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
// 关、提交即浮出）；账本持久化跨进程，冷启只
// 提交差分、不再整集重捐扰动系统索引重建。
// 注册机制（线 CN，199 真机定因）：条目在 app
// 索引分区（探针全绿）而系统未登记内容提供方
// 致下拉不浮出——条目去实体关联以纯经典面呈
// 现（关联改道实体管线），并补 NSUserActivity
// 捐赠面作注册触发（官方配方组成部分），详见
// CN 定因报告。
// 捐赠漏斗（线 CO，200 真机定因）：200 日志全
// 程无 activity-donate 行——CN 捐赠只挂打开既
// 有篇漏斗，用户真机路径（装包开 app 即下拉
// 搜、新建篇编辑）从未触发，注册触发面等于
// 未行使。捐赠单点移编辑页出现漏斗（打开/
// 新建/关联/系统回跳全覆盖）+保存后补捐（新
// 建空篇出现时无内容可搜、保存落定后补齐）；
// relatedUniqueIdentifier 只在条目已记账索引
// 时设置（未索引先行关联会使活动不进索引）；
// 对账留痕签名身份（bundle+application-id），
// 重签安装身份面可由真机日志逐项读断点，详
// 见 CO 定因报告。
// 系统侧判别诊断（线 CO，用户 2026-12-21
// 17:40 裁定）：自查探针只证 app 分区可查、
// 不证系统登记，判别改认系统侧回执三件——
// ①委托回调（reindex-all/reindex-ids/hydrate/
// throttle 均为系统调起 delegate 的回执，
// 出现即证明系统已登记并与 app 交互）；②系
// 统枚举回执 sysenum（通配 CSSearchQuery 枚
// 举系统实际持有的条目集——iOS 27.2 SDK 的
// CSSearchableIndex 无 fetchAllSearchableItem
// Identifiers，以通配查询枚举替代，语义同为
// 系统持有集回执——与 app 账本对账
// missing/extra）；③活动捐赠
// 回执 activity-save（系统保存活动时调起
// userActivityWillSave，出现即证明系统已消
// 费捐赠活动）。判据写死：委托被系统调起或
// activity-save 出现且 sysenum 含条目=系统
// 已登记，问题在呈现面；三件系统回执全无=
// 系统未登记，问题在注册触发面。自查探针
// （selfquery/uiquery/entityprobe）只作辅助，
// 不再作系统面判据。
// 时序机制（线 CM，198 真机定因）：索引修改
// 全串行（官方明文同一索引只许单任务修改、
// completion 只认记账），重置先失效账本、清
// 理同链先行、索引后不再触碰索引面；探针查
// 无即账本分叉，失效整集补供有界自愈——迟到
// 清理抹除条目后不再靠账本假账长期缺席。
final class SpotlightIndexer: NSObject,
    CSSearchableIndexDelegate,
    NSUserActivityDelegate {
    static let shared = SpotlightIndexer()
    static let domain = "com.canopies.moment.notes"
    /// 命名索引单点（线 CL）：索引名与条目域同
    /// 源，全部提交/删除/委托/重供只认此实例；
    /// 默认索引只作 198 迁移清理对象，不再写入。
    static let indexName = domain
    let searchIndex = CSSearchableIndex(
        name: indexName)
    private let legacyIndex = CSSearchableIndex
        .default()
    var indexed: [String: String] = [:]
    private var ledgerLoaded = false
    private static let ledgerKey =
        "spotlight.ledger.cl1"
    /// 探针查询保活至完成（线 CJ 景实证：局部
    /// CSUserQuery 在模拟器释放后回调永不触发，
    /// 真机靠系统暂存不可靠，三探针统一保活）。
    var liveQueries: [CSUserQuery] = []
    /// 系统枚举查询保活至完成（线 CO）：枚举
    /// 实现在 MomentSpotlightScene 诊断扩展。
    var liveEnumQueries: [CSSearchQuery] = []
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
    let queue = DispatchQueue(
        label: "moment.spotlight", qos: .utility)
    /// 索引修改串行链（线 CM）：官方类文档明文
    /// 同一索引同一时间只许一个 thread/task 修改，
    /// completion 只保证请求已记账（journaled）、
    /// 不保证已执行。198 真机实证：重置清理与
    /// 索引提交并发发出，清理晚到抹掉已提交条
    /// 目（15:11:56 探针 hit 后同秒 found=0），
    /// 账本认已索引致愈合空转。全部索引修改
    /// （提交/删除/重置清理/景对照）只经此链串
    /// 行发出，记账顺序即执行顺序。
    private var opChain: Task<Void, Never>?
    /// 自愈轮次（线 CM）：探针证伪账本（账本认
    /// 已索引而索引查无）时失效账本全量补供，
    /// 有界三轮防循环；探针命中即清零。
    private var healRounds = 0

    func enqueueOp(
        _ op: @escaping () async -> Void) {
        let prev = opChain
        opChain = Task {
            await prev?.value
            await op()
        }
    }

    /// 记账确认（线 CM）：认 completion-handler
    /// 形（官方明文其回调=已记账），async 形在
    /// 系统面长时不回时无从分辨记账与执行完成。
    private func journalDeleteAll(
        _ idx: CSSearchableIndex) async -> Bool {
        await withCheckedContinuation { cont in
            idx.deleteAllSearchableItems { e in
                cont.resume(returning: e == nil)
            }
        }
    }

    private func installDelegateLocked() {
        guard !delegateInstalled else { return }
        delegateInstalled = true
        searchIndex.indexDelegate = self
        DiagLog.shared.log(.info,
            "SYS27 spotlight delegate installed "
            + "index=\(Self.indexName) src=sys27")
    }

    /// 账本持久化（线 CL）：差分戳跨进程留存，
    /// 冷启对账只提交真差分——此前账本只在内存，
    /// 每冷启整集重捐（197 日志 13:13 changed=24
    /// 两轮），系统索引被反复扰动重建、浮出延迟
    /// 不收敛。账本读写只在索引队列内。
    func loadLedgerLocked() {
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

    /// 条目构造单点（线 CN）：经典条目认
    /// memo.id 原形标识与单投影属性面，以纯经典
    /// 面提交作系统下拉主路——实体关联会把条目
    /// 改道实体管线，浮出依赖实体注册与语义面
    /// 资格（deviceNotEligible 设备语义面不运行，
    /// 199 真机探针全绿而下拉不浮出定因，见 CN
    /// 定因报告）；实体一致与元数据保留供语义
    /// 面将来消费，下拉浮出不再押实体管线。条
    /// 目永不过期。
    private func makeItem(memo: MemoItem)
        -> CSSearchableItem {
        let entity = NoteEntity(memo: memo)
        let attrs = entity.spotlightAttributeSet()
        let item = CSSearchableItem(
            uniqueIdentifier: memo.id,
            domainIdentifier: Self.domain,
            attributeSet: attrs)
        item.expirationDate = .distantFuture
        return item
    }

    /// 属性面自检（线 CJ/CK/CL/CN）：投影字段
    /// 与实体真值逐字等且条目为纯经典面（无实
    /// 体关联，线 CN 改判：关联改道实体管线致
    /// 下拉不浮出，自检改锁无关联），缺面即不
    /// 提交假账（sceneDiag 记 attr=bad）。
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
                    && item.relatedAppEntityIdentifier
                        == nil
                    && a.relatedAppEntityIdentifier
                        == nil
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
                "SYS27 spotlight identity "
                + Self.identityDiag() + " src=sys27")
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
                // 账本先行失效（线 CM）：重置开始即清
                // 账本并持久化，任何后续索引运行都整
                // 集补供——清理晚到抹掉条目时账本不
                // 误认已索引，愈合轮认差分全量。
                self.indexed.removeAll()
                self.persistLedgerLocked()
                self.enqueueOp { [weak self] in
                    guard let self else { return }
                    // 清理记账有界等待（线 CL/CM）：记
                    // 账确认 12s 未回先放行索引，清理
                    // 晚到触发愈合（账本失效全量补
                    // 供）；串行链保证记账顺序，超时
                    // 路径的乱序由探针自愈收敛。
                    let namedDone = await self
                        .bounded(seconds: 12) {
                            _ = await self
                                .journalDeleteAll(
                                    self.searchIndex)
                        }
                    DiagLog.shared.log(.info,
                        "SYS27 spotlight reset "
                        + "ver=\(ver) named="
                        + "\(namedDone ? "done" : "timeout")"
                        + " src=sys27")
                    // 迁移清理同链先行（线 CM）：旧默
                    // 认索引清理在索引放行前完成，不
                    // 再于索引后触碰任何索引面；命名
                    // 索引实体记录不单独删——关联条
                    // 目的实体物化随条目提交管理，索
                    // 引后删实体记录会连带抹掉关联
                    // 条目（198 真机 found 归零实证）。
                    _ = await self.bounded(
                        seconds: 12) {
                        _ = await self
                            .journalDeleteAll(
                                self.legacyIndex)
                    }
                    if #available(iOS 18.0, *) {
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
                    self.finishReset(memos: memos)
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

    /// 愈合重索引（线 CM）：账本失效后以最新快
    /// 照整集补供——迟到清理抹掉条目时账本若仍
    /// 认已索引，差分恒零、愈合空转（198 真机
    /// 实证）。失效即全量 changed，补供不依赖
    /// 清理是否晚到。
    private func healIndex() {
        queue.async { [weak self] in
            guard let self else { return }
            self.loadLedgerLocked()
            self.indexed.removeAll()
            self.persistLedgerLocked()
            DiagLog.shared.log(.info,
                "SYS27 spotlight heal "
                + "round=\(self.healRounds) "
                + "src=sys27")
            self.index(live: self.lastLive,
                       complete: self.lastComplete)
        }
    }

    /// 重置收尾（线 CK 单飞/CM 先行失效）：账本
    /// 已于重置开始失效，放行暂存的最新索引快
    /// 照（无暂存则认对账快照）整集补供，索引
    /// 运行自此恢复差分语义。
    private func finishReset(memos: [MemoItem]) {
        queue.async { [weak self] in
            guard let self else { return }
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
            // 引。戳 cn1（线 CN 纯经典面整替）：存
            // 量实体关联条目须整集以纯经典面重供，
            // 同标识覆盖更新去关联。
            let stamp = "cn1|" + memo.updatedAt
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
            ? " attr=ok classic=ok" : " attr=bad"
        let removedIDs = Array(removed)
        let index = searchIndex
        // 提交串行（线 CM）：删除与提交同链串行发
        // 出并逐项等记账确认，不与重置清理并发修
        // 改同一索引。
        enqueueOp { [weak self] in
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
                        + "n=\(items.count) classic=1 "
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
                    // 系统枚举回执（线 CO）：索引成
                    // 功后向系统索取持有集对账，与自
                    // 查探针分账——探针认查询命中、枚
                    // 举认系统持有集。
                    self.systemEnumeration(round: 1)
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
        query.completionHandler = { [weak self] e in
            let hit = Self.probeHit(
                found: found, probe: probe)
            DiagLog.shared.log(.info,
                "SYS27 spotlight selfquery "
                + "found=\(found.count) "
                + "hit=\(hit ? 1 : 0) "
                + Self.probeFound0(found) + " "
                + "err=\(String(describing: e)) "
                + "src=sys27")
            // 账本真值自愈（线 CM）：账本认已索引
            // 而索引查无探针篇即账本与索引分叉
            // （迟到清理抹除/系统丢索引），失效账
            // 本整集补供，有界三轮；命中清零轮次。
            // 探针是真值、账本只是差分缓存，分叉
            // 不靠下一轮编辑自然收敛。
            self?.queue.async { [weak self] in
                guard let self else { return }
                if hit {
                    self.healRounds = 0
                } else if self.healRounds < 3 {
                    self.healRounds += 1
                    self.healIndex()
                } else {
                    DiagLog.shared.log(.warn,
                        "SYS27 spotlight heal "
                        + "exhausted src=sys27")
                }
            }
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

    /// 经典面物化探针（线 CJ/CL/CN）：用户查询
    /// 命中即条目已物化进系统索引（线 CN 起条
    /// 目为纯经典面，探针名保留 entityprobe 供
    /// 日志口径连续）。真机日志认 item-index
    /// err=nil + entityprobe hit=1 + uiquery
    /// hit=1 三行，系统面浮出另认设置注册与下
    /// 拉实证（CN 定因报告新判据）。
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

    // ── NSUserActivity 捐赠面（线 CN）──────────
    // 官方配方（Adding your app's content to
    // Spotlight indexes）：相关 NSUserActivity
    // 启用 isEligibleForSearch，活动加入设备端
    // 索引并参与后续搜索——活动捐赠是系统登记
    // 内容提供方的触发面，本 app 八轮从未捐赠
    // （CN 定因报告定因一）。活动在用户打开笔
    // 记时构造捐赠，属性集与索引条目同源投影、
    // relatedUniqueIdentifier 对齐条目标识去
    // 重（一篇一物）；活动类型声明在 Info.plist
    // NSUserActivityTypes（10-tail 单源）。

    /// 笔记查看活动类型（Info.plist 同源声明）。
    static let viewNoteActivityType =
        "com.canopies.moment.viewNote"
    /// 活动 userInfo 笔记标识键（回跳消费）。
    static let activityMemoIDKey = "memoID"
    /// 当前捐赠活动强引用（官方明文：供搜索的
    /// 活动须强引用保活，弱引用活动不进索引）。
    private var currentActivity: NSUserActivity?
    /// 最近捐赠篇标识（线 CO）：系统枚举回执
    /// 以此认捐赠篇是否已进系统持有集。只在索
    /// 引队列内读写。
    var lastDonatedID: String?

    /// 捐赠笔记查看活动（线 CO 整替触发面）：
    /// 调用点单点收敛编辑页出现漏斗与保存漏斗
    /// （MomentEditorView.onAppear /
    /// EditorModel.saveNow），覆盖打开既有篇、
    /// 新建、关联打开、系统回跳全部入口——200
    /// 真机实证旧挂点（openMemo）从未被用户路
    /// 径触发。机制：①可搜守卫——标题与正文皆
    /// 空的新建空篇不捐赠，保存落定后补捐；②
    /// relatedUniqueIdentifier 只在条目已记账
    /// 索引（账本在位）时设置，未索引先行关联
    /// 会使活动不进索引，未记账时活动自带属性
    /// 集独立入索引、记账后补捐再同物去重；③
    /// 活动 keywords 认属性集分词；④系统回执
    /// 面——activity.delegate=self 且
    /// needsSave=true，系统保存活动时调起
    /// userActivityWillSave（activity-save 行），
    /// 该行由系统发起、出现即证明系统已消费捐
    /// 赠活动，与 app 侧 activity-donate 行分
    /// 账；⑤becomeCurrent 在主线程执行、活动
    /// 强引用保活。决策行带 related/kw 面供真
    /// 机日志逐面读断点。
    func donateViewNoteActivity(memo: MemoItem) {
        queue.async { [weak self] in
            guard let self else { return }
            self.loadLedgerLocked()
            let entity = NoteEntity(memo: memo)
            guard !entity.title.isEmpty
                || !entity.bodyText.isEmpty
            else { return }
            let attrs = entity.spotlightAttributeSet()
            let related = self.indexed[memo.id] != nil
            if related {
                attrs.relatedUniqueIdentifier = memo.id
            }
            let activity = NSUserActivity(
                activityType: Self.viewNoteActivityType)
            activity.title = entity.title
            activity.isEligibleForSearch = true
            activity.isEligibleForPrediction = true
            activity.persistentIdentifier = memo.id
            activity.keywords = Set(attrs.keywords ?? [])
            activity.contentAttributeSet = attrs
            activity.userInfo = [
                Self.activityMemoIDKey: memo.id
            ]
            activity.delegate = self
            activity.needsSave = true
            self.lastDonatedID = memo.id
            let kwCount = attrs.keywords?.count ?? 0
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.currentActivity = activity
                activity.becomeCurrent()
                DiagLog.shared.log(.info,
                    "SYS27 spotlight activity-donate "
                    + "id=\(memo.id) "
                    + "related=\(related ? 1 : 0) "
                    + "kw=\(kwCount) src=sys27")
            }
        }
    }


}

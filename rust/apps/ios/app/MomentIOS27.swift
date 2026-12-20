// iOS 27 特性接入（任务37，2026-12-09 用户批准
// 推荐序）：App Intents 笔记实体 + Spotlight
// 索引、Foundation Models 端侧摘要/标题/标签、
// Liquid Glass 融合（玻璃面本体在 MomentTokens
// GlassCompositeFace/OverlayCard，本文件只供
// 系统面）。部署目标 17.0 不变：AppIntents/
// CoreSpotlight 16+ 恒可用，FoundationModels
// 与 glassEffect 26+ 以 #available 守卫、链接
// 弱框架（build-app2 10-tail / revyl 脚本同加
// -weak_framework），无模型/旧系统优雅降级并
// Diag 记决策。卡块机制零触碰。
import Foundation
import SwiftUI
import AppIntents
import CoreSpotlight
import UniformTypeIdentifiers
#if canImport(FoundationModels)
import FoundationModels
#endif

// ── 系统面桥：Intents/Spotlight 与 Library/ListView
// 的单点接线。Intents 在 App 进程内执行但不持有
// 视图树；打开/新建经 pending 队列 + 通知送达
// ListView 既有漏斗（openMemo/createAndOpen 同路，
// 只读守卫不绕）。Library 未注册（冷启意图先行）
// 时 pending 留存，ListView 出现时消费。
final class SystemNoteBridge {
    static let shared = SystemNoteBridge()
    static let requestNotification =
        Notification.Name("moment.systemNoteRequest")

    enum Request {
        case open(id: String)
        case create(text: String?)
    }

    weak var library: Library?
    private var pending: [Request] = []
    private let lock = NSLock()

    func register(library: Library) {
        self.library = library
        DiagLog.shared.log(.info,
            "SYS27 bridge registered memos="
            + "\(library.memos.count)"
            + " ai=" + NoteAI.availabilityNote())
        // 快捷指令参数刷新（线 AY）：侧载覆盖安装后
        // 系统按新 Metadata 重读短语面，显式刷新使
        // 捐赠面与当前包恒等（无动态参数时亦无害）。
        MomentShortcuts.updateAppShortcutParameters()
        DiagLog.shared.log(.info,
            "SYS27 shortcuts updated src=sys27")
        SpotlightIndexer.shared.scheduleIndex(
            memos: library.memos)
    }

    /// 全量加载收尾通知（线 AY）：Spotlight 全量
    /// 对账触发点——存量笔记（功能上线前已在库、
    /// 从未被写漏斗触碰的篇）靠此入索引，不依赖
    /// 后续编辑。
    func noteLibraryLoaded(memos: [MemoItem]) {
        SpotlightIndexer.shared.reconcileFull(
            memos: memos)
    }

    /// 加载后快照（线 AY）：实体查询/Summarize
    /// 取数单点。后台启动时注册与加载可能未完，
    /// 有界等待（5s）注册+全量收尾，期间触发
    /// ensureLoad；超时回当前快照并记决策行，
    /// 不无限等（系统解析面有时限）。
    func snapshotLoaded() async -> [MemoItem] {
        let deadline = Date()
            .addingTimeInterval(5)
        while Date() < deadline {
            if let library {
                if library.loadSettled { break }
                library.ensureLoadForSystemSurface()
            }
            try? await Task.sleep(
                nanoseconds: 50_000_000)
        }
        if library?.loadSettled != true {
            DiagLog.shared.log(.warn,
                "SYS27 snapshot timeout settled=0 "
                + "memos=\(liveMemos().count) "
                + "src=sys27")
        }
        return liveMemos()
    }

    func enqueue(_ request: Request) {
        lock.lock()
        pending.append(request)
        lock.unlock()
        DiagLog.shared.log(.info,
            "SYS27 request queued \(request)")
        DispatchQueue.main.async {
            NotificationCenter.default.post(
                name: Self.requestNotification,
                object: nil)
        }
    }

    func drain() -> [Request] {
        lock.lock()
        defer { lock.unlock() }
        let out = pending
        pending = []
        return out
    }

    /// 实体/查询取数面：只读快照，回收页内篇
    /// （deletedAt 在）不进系统面。
    func liveMemos() -> [MemoItem] {
        (library?.memos ?? []).filter {
            $0.deletedAtMs == nil
        }
    }

}

extension MemoItem {
    /// 系统面纯文本：文本块逐行拼接（卡块只取
    /// 标题类字段，不展开卡面机制）。
    var systemPlainText: String {
        blocks.compactMap { b -> String? in
            if b.isText || b.isList {
                // 展开面：原子占位字不入系统文本。
                let t = b.expandedText
                    .trimmingCharacters(
                        in: .whitespacesAndNewlines)
                return t.isEmpty ? nil : t
            }
            return nil
        }.joined(separator: "\n")
    }

    var systemTitle: String {
        let t = title.trimmingCharacters(
            in: .whitespacesAndNewlines)
        if !t.isEmpty { return t }
        let first = systemPlainText
            .split(separator: "\n").first
            .map(String.init) ?? ""
        return first.isEmpty ? "Moment" : first
    }
}

// ── App Intents 实体与查询 ──────────────────────
// 本地化契约（线 AY）：本节全部系统面文案（意图
// title/description/参数名/实体名与属性名/dialog、
// AppShortcuts 短语与 shortTitle）的
// LocalizedStringResource 键 = 下方英文原文，系统
// 按系统语言查 bundle 表（普通面 Localizable.
// strings、短语面 AppShortcuts.strings，短语键含
// ${applicationName} 占位）；五语表由
// scripts/gen_appintents_strings.py 自语言包
// intent.* 键生成（双链共读，verify B34-10 锁
// 键集与五语齐全）。改英文原文即改键，须同批改
// 生成映射与五语包。摘要正文由 NoteAI 按笔记语
// 言生成，不经表。
struct NoteEntity: AppEntity {
    static var typeDisplayRepresentation:
        TypeDisplayRepresentation = "Note"
    static var defaultQuery = NoteEntityQuery()

    var id: String
    @Property(title: "Title") var title: String
    @Property(title: "Snippet") var snippet: String
    // 索引面数据（线 CF）：实体属性面供系统搜索
    // 词法+语义索引，正文与日期随实体走，不经
    // @Property 暴露给对话面。
    var bodyText: String
    var createdDate: Date?
    var modifiedDate: Date?

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "\(title)",
            subtitle: "\(snippet)")
    }

    init(memo: MemoItem) {
        id = memo.id
        bodyText = String(
            memo.systemPlainText.prefix(2000))
        createdDate = Clock.parseISO(memo.createdAt)
        modifiedDate = memo.updatedDate
        title = memo.systemTitle
        snippet = String(
            memo.systemPlainText.prefix(120))
    }

    /// 搜索关键词单源（线 CF）：标题整词+分词+
    /// 正文头部分词。系统词法匹配认词元，CJK 长
    /// 串整词作唯一关键词时子串查询不命中，CJK
    /// 串补二元组使任意子串可达。
    static func spotlightKeywords(
        title: String, body: String) -> [String] {
        var out: [String] = []
        var seen = Set<String>()
        func add(_ raw: String) {
            let t = raw.trimmingCharacters(
                in: .whitespacesAndNewlines)
            guard t.count >= 2,
                  seen.insert(t).inserted
            else { return }
            out.append(t)
        }
        add(title)
        for tok in searchTokens(title) { add(tok) }
        for tok in searchTokens(
            String(body.prefix(400))) {
            add(tok)
            if out.count >= 48 { break }
        }
        return out
    }

    private static func searchTokens(
        _ text: String) -> [String] {
        var tokens: [String] = []
        var run: [Character] = []
        func flush() {
            guard !run.isEmpty else { return }
            tokens.append(String(run))
            if run.count > 2,
               run.allSatisfy(isCJK) {
                for i in 0..<(run.count - 1) {
                    tokens.append(
                        String(run[i...i + 1]))
                }
            }
            run = []
        }
        for ch in text {
            if ch.isLetter || ch.isNumber {
                run.append(ch)
            } else {
                flush()
            }
        }
        flush()
        return tokens
    }

    private static func isCJK(
        _ ch: Character) -> Bool {
        guard let v = ch.unicodeScalars
            .first?.value else { return false }
        return (0x3400...0x4DBF).contains(v)
            || (0x4E00...0x9FFF).contains(v)
            || (0xF900...0xFAFF).contains(v)
            || (0x3040...0x30FF).contains(v)
            || (0xAC00...0xD7A3).contains(v)
    }
}

// 系统搜索面实体索引（线 CF，194 真机定因）：
// iOS 18+ 系统下拉搜索认 IndexedEntity 实体索引
// （词法+语义），纯 CSSearchableItem 只进 app 自
// 有索引——CSSearchQuery 自查 hit=1 而系统面不
// 浮出、设置>搜索列表无本 app 即此因。属性面
// 自 defaultAttributeSet 起补标题/正文/分词关键
// 词/日期；索引提交仍走 SpotlightIndexer 的
// CSSearchableItem 链并 associateAppEntity 关联
// 实体（Apple 既有集成路径），重索引委托不变。
@available(iOS 18.0, *)
extension NoteEntity: IndexedEntity {
    var attributeSet: CSSearchableItemAttributeSet {
        let set = defaultAttributeSet
        set.title = title
        set.contentDescription =
            bodyText.isEmpty ? snippet : bodyText
        set.keywords = Self.spotlightKeywords(
            title: title, body: bodyText)
        set.contentCreationDate = createdDate
        set.contentModificationDate = modifiedDate
        return set
    }
}

struct NoteEntityQuery: EntityQuery,
    EntityStringQuery {
    func entities(for identifiers: [String])
        async throws -> [NoteEntity] {
        let memos = await SystemNoteBridge.shared
            .snapshotLoaded()
        return identifiers.compactMap { id in
            memos.first { $0.id == id }
                .map(NoteEntity.init)
        }
    }

    func suggestedEntities() async throws
        -> [NoteEntity] {
        await SystemNoteBridge.shared
            .snapshotLoaded()
            .prefix(20).map(NoteEntity.init)
    }

    func entities(matching string: String)
        async throws -> [NoteEntity] {
        let q = string.lowercased()
        let hits = await SystemNoteBridge.shared
            .snapshotLoaded().filter {
                $0.systemTitle.lowercased()
                    .contains(q)
                    || $0.systemPlainText
                        .lowercased().contains(q)
            }
        DiagLog.shared.log(.info,
            "SYS27 intent search q=\(string) "
            + "hits=\(hits.count)")
        return hits.prefix(20).map(NoteEntity.init)
    }
}

struct CreateNoteIntent: AppIntent {
    static var title: LocalizedStringResource =
        "Create Note"
    static var description = IntentDescription(
        "Create a new note in Moment.")
    static var openAppWhenRun: Bool = true

    @Parameter(title: "Text")
    var text: String?

    func perform() async throws
        -> some IntentResult {
        SystemNoteBridge.shared.enqueue(
            .create(text: text))
        return .result()
    }
}

struct OpenNoteIntent: AppIntent {
    static var title: LocalizedStringResource =
        "Open Note"
    static var description = IntentDescription(
        "Open a note in Moment.")
    static var openAppWhenRun: Bool = true

    @Parameter(title: "Note")
    var note: NoteEntity

    func perform() async throws
        -> some IntentResult {
        SystemNoteBridge.shared.enqueue(
            .open(id: note.id))
        return .result()
    }
}

// Spotlight 结果点开直达（线 CF）：实体索引的
// 搜索结果点按经 OpenIntent 打开对应笔记，与
// CSSearchableItem 活动回路（MomentApp
// onContinueUserActivity）双路同归 open 漏斗。
struct OpenNoteSpotlightIntent: OpenIntent {
    static var title: LocalizedStringResource =
        "Open Note"
    static var description = IntentDescription(
        "Open a note in Moment.")

    @Parameter(title: "Note")
    var target: NoteEntity

    func perform() async throws
        -> some IntentResult {
        SystemNoteBridge.shared.enqueue(
            .open(id: target.id))
        return .result()
    }
}

struct SummarizeNoteIntent: AppIntent {
    static var title: LocalizedStringResource =
        "Summarize Note"
    static var description = IntentDescription(
        "Summarize a note on device.")

    @Parameter(title: "Note")
    var note: NoteEntity

    func perform() async throws
        -> some IntentResult & ProvidesDialog {
        let memos = await SystemNoteBridge.shared
            .snapshotLoaded()
        guard let memo = memos.first(
            where: { $0.id == note.id }) else {
            return .result(dialog: IntentDialog(
                LocalizedStringResource(
                    "That note is unavailable.")))
        }
        // 不可用原因分面 dialog（线 AY）：系统资格
        // 判定（机型/地区/未开启/模型未就绪）与语言
        // 不支持各给具体文案，不笼统 unavailable；
        // 原因真值来自 availability 与生成错误，
        // Diag 同步记因（SYS27 ai ... src=sys27）。
        switch await NoteAI.summarizeOutcome(
            memo.systemPlainText) {
        case .ok(let summary):
            return .result(dialog: "\(summary)")
        case .unavailable(let reason):
            return .result(dialog: reason.dialog)
        }
    }
}

struct MomentShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        // 短语集覆盖自然话术（线 BR）：Linux 链无
        // SSU 灵活匹配资产时 Siri 只做精确匹配，
        // 短语须穷举自然说法（介词/动词变体），
        // SSU 资产入包后灵活匹配在此集上再泛化。
        // 应用名位恒走 .applicationName 令牌，系统
        // 按显示名+INAlternativeAppNames 双名展开。
        AppShortcut(
            intent: CreateNoteIntent(),
            phrases: [
                "Create a note in \(.applicationName)",
                "New note in \(.applicationName)",
                "Make a note in \(.applicationName)",
                "Take a note in \(.applicationName)",
                "Add a note in \(.applicationName)",
            ],
            shortTitle: "Create Note",
            systemImageName: "square.and.pencil")
        AppShortcut(
            intent: OpenNoteIntent(),
            phrases: [
                "Open a note in \(.applicationName)",
                "Show notes in \(.applicationName)",
            ],
            shortTitle: "Open Note",
            systemImageName: "note.text")
    }
}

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
// 搜索面注册（线 CF，194 真机：自查 hit=1 而
// 下拉不浮出、设置>搜索无本 app）：条目关联
// IndexedEntity 实体（iOS 18+ 系统面认实体索
// 引）、关键词分词单源、CSUserQuery 系统面探
// 针留痕；NSUserActivityTypes 声明值认系统常
// 量 com.apple.corespotlightitem（10-tail）。
final class SpotlightIndexer: NSObject,
    CSSearchableIndexDelegate {
    static let shared = SpotlightIndexer()
    private var indexed: [String: String] = [:]
    private var work: DispatchWorkItem?
    private var delegateInstalled = false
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
            self.indexed.removeAll()
            DiagLog.shared.log(.info,
                "SYS27 spotlight reconcile "
                + "live=\(memos.count) src=sys27")
            // 版本变更全量重置（线 BR）：覆盖升级后
            // 系统索引可能残留旧构建条目或损坏态，
            // deleteAll 后整集重索引自愈；同版本冷
            // 启只做差分对账不打扰系统索引。
            let ver = Bundle.main
                .infoDictionary?["CFBundleVersion"]
                as? String ?? "?"
            let key = "spotlight.indexedVersion"
            if UserDefaults.standard
                .string(forKey: key) != ver {
                UserDefaults.standard
                    .set(ver, forKey: key)
                CSSearchableIndex.default()
                    .deleteAllSearchableItems { e in
                        DiagLog.shared.log(
                            e == nil ? .info : .warn,
                            "SYS27 spotlight reset "
                            + "ver=\(ver) err="
                            + "\(String(describing: e)) "
                            + "src=sys27")
                        self.scheduleIndex(
                            memos: memos)
                    }
            } else {
                self.scheduleIndex(memos: memos)
            }
        }
    }

    private func index(live: [MemoItem],
                       complete: Bool) {
        installDelegateLocked()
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
        var changed: [CSSearchableItem] = []
        for memo in live {
            let body = memo.systemPlainText
            // 索引面版本入账本戳（线 CF）：属性面
            // 机制变更（实体关联/分词）后旧账本不
            // 误认已索引，同进程内强制重索引。
            let stamp = "cf1|" + memo.updatedAt
                + "|" + String(body.count)
            next[memo.id] = stamp
            if indexed[memo.id] == stamp { continue }
            let attr = CSSearchableItemAttributeSet(
                contentType: .text)
            attr.title = memo.systemTitle
            attr.contentDescription =
                String(body.prefix(2000))
            attr.keywords =
                NoteEntity.spotlightKeywords(
                    title: memo.systemTitle,
                    body: body)
            // 排序信号补全（线 AY）：创建/修改时
            // 间齐备，系统排序认修改时间。
            attr.contentCreationDate =
                Clock.parseISO(memo.createdAt)
            attr.contentModificationDate =
                memo.updatedDate
            // 实体关联（线 CF）：iOS 18+ 系统搜索
            // 面认 IndexedEntity 实体索引，未关联
            // 的条目只进 app 自有索引、系统下拉不
            // 浮出；关联后同一条目同时喂系统词法
            // 与语义索引。
            if #available(iOS 18.0, *) {
                attr.associateAppEntity(
                    NoteEntity(memo: memo),
                    priority: 0)
            }
            let item = CSSearchableItem(
                uniqueIdentifier: memo.id,
                domainIdentifier: Self.domain,
                attributeSet: attr)
            // 笔记条目永不过期（线 BR）：系统默认
            // 1 个月过期会使长期未编辑笔记静默消失
            // 于搜索面，与笔记语义相悖。
            item.expirationDate = .distantFuture
            changed.append(item)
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
        DiagLog.shared.log(.info,
            "SYS27 spotlight index-run "
            + "live=\(live.count) "
            + "changed=\(changed.count) "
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
    private func selfQuery(live: [MemoItem]) {
        guard let probe = live
            .filter({ !$0.systemTitle.isEmpty })
            .max(by: {
                $0.updatedDate < $1.updatedDate
            }) else { return }
        uiQuery(probe: probe)
        let token = probe.systemTitle
            .replacingOccurrences(of: "\"", with: "")
            .replacingOccurrences(of: "\\", with: "")
        guard !token.isEmpty else { return }
        let ctx = CSSearchQueryContext()
        ctx.fetchAttributes = ["title"]
        let query = CSSearchQuery(
            queryString: "title == \"*\(token)*\"",
            queryContext: ctx)
        var found: [String] = []
        query.foundItemsHandler = { items in
            found.append(contentsOf:
                items.map(\.uniqueIdentifier))
        }
        let probeID = probe.id
        query.completionHandler = { e in
            DiagLog.shared.log(.info,
                "SYS27 spotlight selfquery "
                + "found=\(found.count) "
                + "hit=\(found.contains(probeID) ? 1 : 0) "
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
        var found: [String] = []
        query.foundItemsHandler = { items in
            found.append(contentsOf:
                items.map(\.uniqueIdentifier))
        }
        let probeID = probe.id
        query.completionHandler = { e in
            DiagLog.shared.log(.info,
                "SYS27 spotlight uiquery "
                + "found=\(found.count) "
                + "hit=\(found.contains(probeID) ? 1 : 0) "
                + "err=\(String(describing: e)) "
                + "src=sys27")
        }
        query.start()
    }
}

// ── Foundation Models 端侧 AI ───────────────────
// 机型/系统/模型三守卫：不可用返回原因并 Diag
// 记因，调用方按因降级文案，不抛错不阻塞编辑链。
// 原因面（线 AY）：availability 三因（机型/地区不
// 合格、Apple 智能未开启、模型未就绪）+ 生成期语
// 言不支持 + 通用兜底；dialog 文案经本地化表按
// 系统语言解析（键 = 下方英文原文）。
enum AIUnavailableReason {
    case deviceIneligible
    case notEnabled
    case modelNotReady
    case languageUnsupported
    case generic

    // 键为单行字面量（LocalizationValue 只认字面
    // 量，拼接串不作键）——长行勿折。
    var dialog: IntentDialog {
        switch self {
        case .deviceIneligible:
            return IntentDialog(LocalizedStringResource("On-device AI isn't available on this device."))
        case .notEnabled:
            return IntentDialog(LocalizedStringResource("Turn on Apple Intelligence in Settings."))
        case .modelNotReady:
            return IntentDialog(LocalizedStringResource("The model is still downloading. Try again later."))
        case .languageUnsupported:
            return IntentDialog(LocalizedStringResource("On-device AI isn't available for this language yet."))
        case .generic:
            return IntentDialog(LocalizedStringResource("Summarization unavailable."))
        }
    }
}

enum AIOutcome {
    case ok(String)
    case unavailable(AIUnavailableReason)
}

enum NoteAI {
    // 入口可见性口径（线 AY，国行 27.3 实证）：
    // deviceNotEligible 由系统按 SKU/地区判定、
    // SDK 与代码均无法解锁；App 内 AI 入口（标
    // 题/标签 UI 尚未落地）落地时须认本口径——
    // deviceNotEligible 隐藏入口、notEnabled/
    // modelNotReady 显示并引导、available 直通。
    // availability 转 available 后自动生效、无
    // 需改码。现行唯一 AI 入口为 Summarize 意
    // 图（元数据静态不可动态隐藏），以原因
    // dialog 承接。
    static func availabilityNote() -> String {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            return "\(SystemLanguageModel.default.availability)"
        }
        return "os<26"
        #else
        return "framework-absent"
        #endif
    }

    static func summarizeOutcome(_ text: String)
        async -> AIOutcome {
        await generate(
            instructions: "Summarize the note in "
                + "two sentences, in the note's "
                + "language. Output only the summary.",
            prompt: String(text.prefix(4000)),
            kind: "summary")
    }

    private static func generate(
        instructions: String, prompt: String,
        kind: String) async -> AIOutcome {
        guard !prompt.trimmingCharacters(
            in: .whitespacesAndNewlines).isEmpty
        else { return .unavailable(.generic) }
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            let model = SystemLanguageModel.default
            // 资格判定分面（线 AY）：availability 三
            // 因逐一映射 dialog 原因，Diag 记原值
            // （真机 deviceNotEligible 实证：系统资
            // 格判定，非 SDK/代码面）。
            switch model.availability {
            case .available:
                break
            case .unavailable(let why):
                DiagLog.shared.log(.info,
                    "SYS27 ai \(kind) unavailable "
                    + "\(why) src=sys27")
                switch why {
                case .deviceNotEligible:
                    return .unavailable(
                        .deviceIneligible)
                case .appleIntelligenceNotEnabled:
                    return .unavailable(.notEnabled)
                case .modelNotReady:
                    return .unavailable(.modelNotReady)
                @unknown default:
                    return .unavailable(.generic)
                }
            }
            // 语言门（线 AY）：生成前查当前 locale
            // 支持面，不支持直接分面返回，不等生成
            // 抛错（supportsLocale 自 iOS 26 在位）。
            guard model.supportsLocale() else {
                DiagLog.shared.log(.info,
                    "SYS27 ai \(kind) unavailable "
                    + "localeUnsupported "
                    + "locale=\(Locale.current.identifier) "
                    + "src=sys27")
                return .unavailable(
                    .languageUnsupported)
            }
            do {
                let session = LanguageModelSession(
                    model: model,
                    instructions: instructions)
                let response = try await session
                    .respond(to: prompt)
                let out = response.content
                    .trimmingCharacters(
                        in: .whitespacesAndNewlines)
                DiagLog.shared.log(.info,
                    "SYS27 ai \(kind) ok "
                    + "chars=\(out.count) src=sys27")
                return out.isEmpty
                    ? .unavailable(.generic)
                    : .ok(out)
            } catch {
                // 语言不支持分面：27 起错误面为
                // LanguageModelError、26 为
                // GenerationError（27 弃用），两面
                // 同认 unsupportedLanguageOrLocale，
                // 不吞成通用 unavailable。
                var reason: AIUnavailableReason =
                    .generic
                if #available(iOS 27.0, *),
                   let e = error
                       as? LanguageModelError,
                   case .unsupportedLanguageOrLocale
                       = e {
                    reason = .languageUnsupported
                } else if let e = error as?
                    LanguageModelSession
                        .GenerationError,
                    case .unsupportedLanguageOrLocale
                        = e {
                    reason = .languageUnsupported
                }
                DiagLog.shared.log(.warn,
                    "SYS27 ai \(kind) failed "
                    + "reason=\(reason) "
                    + "\(error) src=sys27")
                return .unavailable(reason)
            }
        }
        #endif
        DiagLog.shared.log(.info,
            "SYS27 ai \(kind) unavailable  src=sys27"
            + availabilityNote())
        return .unavailable(.generic)
    }
}

/// 系统面请求消费（任务37，第六合流自
/// MomentHomeListRows 迁入守体量锁）：Intents/
/// Spotlight 打开与新建经此进既有漏斗。
extension ListView {
    /// iOS27 系统面请求消费（任务37）：Intents/
    /// Spotlight 打开与新建经此进既有漏斗
    /// （openMemo/createAndOpen，只读守卫同路）。
    func consumeSystemNoteRequests() {
        for request in SystemNoteBridge.shared
            .drain() {
            switch request {
            case .open(let id):
                if let memo = library.memos.first(
                    where: { $0.id == id }) {
                    DiagLog.shared.log(.info,
                        "SYS27 open memo=\(id)")
                    openMemo(memo)
                } else {
                    DiagLog.shared.log(.warn,
                        "SYS27 open missing id=\(id) src=sys27")
                }
            case .create(let text):
                DiagLog.shared.log(.info,
                    "SYS27 create chars="
                    + "\(text?.count ?? 0)")
                createAndOpen()
                if let text, !text.isEmpty,
                   let item = library.memos.first {
                    item.blocks.first?.text = text
                    library.persist(item)
                }
            }
        }
    }
}

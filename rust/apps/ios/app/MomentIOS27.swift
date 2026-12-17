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
        SpotlightIndexer.shared.scheduleIndex(
            memos: library.memos)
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

    func memo(id: String) -> MemoItem? {
        liveMemos().first { $0.id == id }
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
struct NoteEntity: AppEntity {
    static var typeDisplayRepresentation:
        TypeDisplayRepresentation = "Note"
    static var defaultQuery = NoteEntityQuery()

    var id: String
    @Property(title: "Title") var title: String
    @Property(title: "Snippet") var snippet: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "\(title)",
            subtitle: "\(snippet)")
    }

    init(memo: MemoItem) {
        id = memo.id
        title = memo.systemTitle
        snippet = String(
            memo.systemPlainText.prefix(120))
    }
}

struct NoteEntityQuery: EntityQuery,
    EntityStringQuery {
    func entities(for identifiers: [String])
        async throws -> [NoteEntity] {
        identifiers.compactMap {
            SystemNoteBridge.shared.memo(id: $0)
                .map(NoteEntity.init)
        }
    }

    func suggestedEntities() async throws
        -> [NoteEntity] {
        SystemNoteBridge.shared.liveMemos()
            .prefix(20).map(NoteEntity.init)
    }

    func entities(matching string: String)
        async throws -> [NoteEntity] {
        let q = string.lowercased()
        let hits = SystemNoteBridge.shared
            .liveMemos().filter {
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

struct SummarizeNoteIntent: AppIntent {
    static var title: LocalizedStringResource =
        "Summarize Note"
    static var description = IntentDescription(
        "Summarize a note on device.")

    @Parameter(title: "Note")
    var note: NoteEntity

    func perform() async throws
        -> some IntentResult & ProvidesDialog {
        guard let memo = SystemNoteBridge.shared
            .memo(id: note.id) else {
            return .result(
                dialog: "That note is unavailable.")
        }
        if let summary = await NoteAI.summarize(
            memo.systemPlainText) {
            return .result(dialog: "\(summary)")
        }
        return .result(
            dialog: "Summarization unavailable.")
    }
}

struct MomentShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: CreateNoteIntent(),
            phrases: [
                "Create a note in \(.applicationName)",
                "New note in \(.applicationName)",
            ],
            shortTitle: "Create Note",
            systemImageName: "square.and.pencil")
        AppShortcut(
            intent: OpenNoteIntent(),
            phrases: [
                "Open a note in \(.applicationName)",
            ],
            shortTitle: "Open Note",
            systemImageName: "note.text")
    }
}

// ── Spotlight 索引 ──────────────────────────────
// touchMemos 漏斗触发（防抖合并），差分增删：
// 新增/变更篇重索引、消失/入回收篇删索引。
// 索引面只含标题+纯文本，不含附件字节。
final class SpotlightIndexer {
    static let shared = SpotlightIndexer()
    private var indexed: [String: String] = [:]
    private var work: DispatchWorkItem?
    private let queue = DispatchQueue(
        label: "moment.spotlight", qos: .utility)
    static let domain = "com.canopies.moment.notes"

    func scheduleIndex(memos: [MemoItem]) {
        let live = memos.filter {
            $0.deletedAtMs == nil
        }
        work?.cancel()
        let item = DispatchWorkItem { [weak self] in
            self?.index(live: live)
        }
        work = item
        queue.asyncAfter(
            deadline: .now() + 1.5, execute: item)
    }

    private func index(live: [MemoItem]) {
        var next: [String: String] = [:]
        var changed: [CSSearchableItem] = []
        for memo in live {
            let body = memo.systemPlainText
            let stamp = memo.updatedAt + "|"
                + String(body.count)
            next[memo.id] = stamp
            if indexed[memo.id] == stamp { continue }
            let attr = CSSearchableItemAttributeSet(
                contentType: .text)
            attr.title = memo.systemTitle
            attr.contentDescription =
                String(body.prefix(500))
            attr.keywords = [memo.systemTitle]
            changed.append(CSSearchableItem(
                uniqueIdentifier: memo.id,
                domainIdentifier: Self.domain,
                attributeSet: attr))
        }
        let removed = indexed.keys.filter {
            next[$0] == nil
        }
        indexed = next
        let center = CSSearchableIndex.default()
        if !removed.isEmpty {
            center.deleteSearchableItems(
                withIdentifiers: Array(removed)) { e in
                DiagLog.shared.log(
                    e == nil ? .info : .warn,
                    "SYS27 spotlight delete "
                    + "n=\(removed.count) "
                    + "err=\(String(describing: e))")
            }
        }
        if !changed.isEmpty {
            center.indexSearchableItems(changed) { e in
                DiagLog.shared.log(
                    e == nil ? .info : .warn,
                    "SYS27 spotlight index "
                    + "n=\(changed.count) "
                    + "err=\(String(describing: e))")
            }
        }
    }
}

// ── Foundation Models 端侧 AI ───────────────────
// 机型/系统/模型三守卫：不可用返回 nil 并 Diag
// 记因，调用方降级文案，不抛错不阻塞编辑链。
enum NoteAI {
    static var isAvailable: Bool {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            return SystemLanguageModel.default
                .availability == .available
        }
        #endif
        return false
    }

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

    static func summarize(_ text: String) async
        -> String? {
        await generate(
            instructions: "Summarize the note in "
                + "two sentences, in the note's "
                + "language. Output only the summary.",
            prompt: String(text.prefix(4000)),
            kind: "summary")
    }

    static func suggestTitle(_ text: String) async
        -> String? {
        await generate(
            instructions: "Give a short title (at "
                + "most 12 words) for the note, in "
                + "the note's language. Output only "
                + "the title.",
            prompt: String(text.prefix(2000)),
            kind: "title")
    }

    static func suggestTags(_ text: String) async
        -> [String]? {
        guard let raw = await generate(
            instructions: "Suggest up to 5 short "
                + "tags for the note, comma "
                + "separated, in the note's "
                + "language. Output only the tags.",
            prompt: String(text.prefix(2000)),
            kind: "tags") else { return nil }
        let tags = raw.split(separator: ",")
            .map {
                $0.trimmingCharacters(
                    in: .whitespacesAndNewlines)
            }
            .filter { !$0.isEmpty }
        return tags.isEmpty ? nil : Array(tags.prefix(5))
    }

    private static func generate(
        instructions: String, prompt: String,
        kind: String) async -> String? {
        guard !prompt.trimmingCharacters(
            in: .whitespacesAndNewlines).isEmpty
        else { return nil }
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            let model = SystemLanguageModel.default
            guard model.availability == .available
            else {
                DiagLog.shared.log(.info,
                    "SYS27 ai \(kind) unavailable "
                    + "\(model.availability) src=sys27")
                return nil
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
                return out.isEmpty ? nil : out
            } catch {
                DiagLog.shared.log(.warn,
                    "SYS27 ai \(kind) failed "
                    + "\(error) src=sys27")
                return nil
            }
        }
        #endif
        DiagLog.shared.log(.info,
            "SYS27 ai \(kind) unavailable  src=sys27"
            + availabilityNote())
        return nil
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

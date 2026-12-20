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
            self.indexed.removeAll()
            DiagLog.shared.log(.info,
                "SYS27 spotlight reconcile "
                + "live=\(memos.count) src=sys27")
        }
        scheduleIndex(memos: memos)
    }

    private func index(live: [MemoItem],
                       complete: Bool) {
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
            // 排序信号补全（线 AY）：创建/修改时
            // 间与关联标识齐备，系统排序与点开续
            // 接认同一标识。
            attr.contentCreationDate =
                Clock.parseISO(memo.createdAt)
            attr.contentModificationDate =
                memo.updatedDate
            attr.relatedUniqueIdentifier = memo.id
            changed.append(CSSearchableItem(
                uniqueIdentifier: memo.id,
                domainIdentifier: Self.domain,
                attributeSet: attr))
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
        // 可用性决策行（线 AY）：索引不可用（设备/
        // 地区限制）与调用失败在日志面可分，不静默。
        guard CSSearchableIndex
            .isIndexingAvailable() else {
            DiagLog.shared.log(.warn,
                "SYS27 spotlight unavailable "
                + "live=\(live.count) src=sys27")
            return
        }
        DiagLog.shared.log(.info,
            "SYS27 spotlight index-run "
            + "live=\(live.count) "
            + "changed=\(changed.count) "
            + "removed=\(removed.count) "
            + "complete=\(complete ? 1 : 0) "
            + "src=sys27")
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

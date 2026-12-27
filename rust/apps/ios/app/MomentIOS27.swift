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
#if canImport(UserNotifications)
import UserNotifications
#endif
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

    // 语义索引映射（线 CK）：iOS 27 下拉 UI 读
    // 语义索引，实体属性须经 indexingKey 声明喂
    // 语义面——零声明时 CSUserQuery 词法面命中
    // 而 UI 不浮出（196 真机定因）。声明形为
    // @ComputedProperty(indexingKey:) 的手动展开
    // （_ 前缀 peer + 访问器）：宏插件不在 Linux
    // 出包链，手动展开与宏产物同形（peer 认
    // EntityProperty identifier/indexingKey/getter
    // 三参，const 抽取同账，CI Mac 链零差异锁
    // B34-14）。存储 @Property 的 indexingKey 构
    // 造器 18.4+ 与部署目标 17 冲突，计算形以
    // 26 门控声明、旧系统走 attributeSet 词法面。
    @available(iOS 26.0, *)
    var _indexedTitle: EntityProperty<String> {
        EntityProperty(identifier: "indexedTitle",
                       indexingKey: \.title,
                       getter: \NoteEntity.title)
    }
    @available(iOS 26.0, *)
    var indexedTitle: String {
        get { title }
        set { title = newValue }
    }
    @available(iOS 26.0, *)
    var _indexedText: EntityProperty<String> {
        EntityProperty(identifier: "indexedText",
                       indexingKey: \.textContent,
                       getter: \NoteEntity.bodyText)
    }
    @available(iOS 26.0, *)
    var indexedText: String {
        get { bodyText }
        set { bodyText = newValue }
    }
    @available(iOS 26.0, *)
    var _indexedSnippet: EntityProperty<String> {
        EntityProperty(identifier: "indexedSnippet",
                       indexingKey: \.contentDescription,
                       getter: \NoteEntity.snippet)
    }
    @available(iOS 26.0, *)
    var indexedSnippet: String {
        get { snippet }
        set { snippet = newValue }
    }
    @available(iOS 26.0, *)
    var _indexedCreated: EntityProperty<Date?> {
        EntityProperty(identifier: "indexedCreated",
                       indexingKey: \.contentCreationDate,
                       getter: \NoteEntity.createdDate)
    }
    @available(iOS 26.0, *)
    var indexedCreated: Date? {
        get { createdDate }
        set { createdDate = newValue }
    }
    @available(iOS 26.0, *)
    var _indexedModified: EntityProperty<Date?> {
        EntityProperty(identifier: "indexedModified",
                       indexingKey: \.contentModificationDate,
                       getter: \NoteEntity.modifiedDate)
    }
    @available(iOS 26.0, *)
    var indexedModified: Date? {
        get { modifiedDate }
        set { modifiedDate = newValue }
    }

    /// 索引属性单投影（线 CK/CL）：实体
    /// attributeSet 与经典条目属性集共读同一填
    /// 充面——标题/展示名/正文/摘要/分词关键词/
    /// 日期一处定义，两面不漂移。textContent 与
    /// displayName 为语义面与 UI 呈现面必需字段，
    /// 缺一则条目在索引而下拉不浮出。
    func fillSpotlightAttributes(
        _ set: CSSearchableItemAttributeSet) {
        set.identifier = id
        set.title = title
        set.displayName = title
        set.textContent = bodyText
        set.contentDescription =
            bodyText.isEmpty ? snippet : bodyText
        let kws = Self.spotlightKeywords(
            title: title, body: bodyText)
        // 短标题（锁定篇正文为空时尤甚）分词可
        // 为空：标题本体兜底，属性面恒非空。
        set.keywords = kws.isEmpty ? [title] : kws
        set.contentCreationDate = createdDate
        set.contentModificationDate = modifiedDate
        // 新鲜度信号（线 CQ 外部分析④规避并
        // 入）：WWDC 官方口径认浏览时更新
        // lastUsedDate 作排名信号；以修改时间作
        // 最近使用近似，零额外索引 churn。
        set.lastUsedDate = modifiedDate
        // 缩略图必填（线 CQ 呈现层）：官方样本恒
        // 带 thumbnailData，稀疏条目在下拉呈现
        // 面排名与卡面完整性弱；以标题首字色块
        // 作笔记缩略图，属性自检锁非空。
        set.thumbnailData = Self.spotlightThumbnail(
            title: title)
    }

    /// 笔记缩略图（线 CQ）：标题首字色块 PNG，
    /// 按首字缓存——同一首字恒同图，索引面呈
    /// 现稳定不漂移。缓存置实体外（元数据处理
    /// 器不认实体静态存储属性）。
    static func spotlightThumbnail(title: String)
        -> Data {
        let key = String(title.prefix(1))
        if let cached = SpotlightThumbnailCache
            .shared[key] {
            return cached
        }
        let size = CGSize(width: 120, height: 120)
        let renderer = UIGraphicsImageRenderer(
            size: size)
        let image = renderer.image { ctx in
            UIColor.systemBlue.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            // 无字体绘制（线 CQ）：缩略图只作呈现
            // 面完整性信号，不引入字体构造面；首
            // 字差异以色相区分（首字标量定色）。
            let hue = CGFloat(
                (key.unicodeScalars.first?.value
                    ?? 0) % 360) / 360
            UIColor(hue: hue, saturation: 0.55,
                    brightness: 0.85, alpha: 1)
                .setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            UIColor.white.withAlphaComponent(0.9)
                .setFill()
            ctx.cgContext.fillEllipse(
                in: CGRect(x: 35, y: 35,
                           width: 50, height: 50))
        }
        let data = image.pngData() ?? Data()
        SpotlightThumbnailCache.shared[key] = data
        return data
    }

    /// 缩略图缓存单点（线 CQ）：实体外存储，
    /// 元数据抽取面零触碰。
    enum SpotlightThumbnailCache {
        static var shared: [String: Data] = [:]
    }

    func spotlightAttributeSet()
        -> CSSearchableItemAttributeSet {
        let set = CSSearchableItemAttributeSet(
            contentType: .text)
        fillSpotlightAttributes(set)
        return set
    }

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "\(title)",
            subtitle: "\(snippet)")
    }

    init(memo: MemoItem) {
        id = memo.id
        createdDate = Clock.parseISO(memo.createdAt)
        modifiedDate = memo.updatedDate
        if memo.locked {
            // 锁定篇系统面零正文：body/snippet 空、标题只认真标题
            // （空标题不回退正文首行）、keywords 只剩标题词。
            // 索引/捐赠/实体查询同经本构造，单点遮蔽。
            bodyText = ""
            snippet = ""
            let t = memo.title.trimmingCharacters(
                in: .whitespacesAndNewlines)
            title = t.isEmpty ? "Moment" : t
        } else {
            bodyText = String(
                memo.systemPlainText.prefix(2000))
            title = memo.systemTitle
            snippet = String(
                memo.systemPlainText.prefix(120))
        }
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
        // 标题去空格整串（线 CQ）：带空格标题的
        // 连写查询可达，与整词/分词面无冲突。
        add(title.replacingOccurrences(
            of: " ", with: ""))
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

// 系统搜索面实体索引（线 CF 实体一致、线 CL
// 提交机制整替）：实体一致 IndexedEntity 供语
// 义面与 Siri 实体解析；提交走 SpotlightIndexer
// 单路机制——命名索引上的经典条目作系统下拉
// UI 主路，属性集关联实体同喂语义面（195–197
// 三版默认索引+实体单路均不浮出的判别结论见
// docs/reports/v1.4.md 线 CL）。属性面自
// defaultAttributeSet 起补标题/正文/分词关键
// 词/日期，重索引委托与 IndexedEntityQuery 同
// 归 SpotlightIndexer 重供。
@available(iOS 18.0, *)
extension NoteEntity: IndexedEntity {
    var attributeSet: CSSearchableItemAttributeSet {
        let set = defaultAttributeSet
        fillSpotlightAttributes(set)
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
                // 锁定篇只认标题命中（正文不入系统
                // 搜索面，与索引遮蔽同口径）。
                $0.title.lowercased().contains(q)
                    || (!$0.locked
                        && ($0.systemTitle.lowercased()
                            .contains(q)
                            || $0.systemPlainText
                                .lowercased()
                                .contains(q)))
            }
        DiagLog.shared.log(.info,
            "SYS27 intent search q=\(string) "
            + "hits=\(hits.count)")
        return hits.prefix(20).map(NoteEntity.init)
    }
}

// 系统语义重建应答（线 CK/CL）：iOS 27 系统清
// 索引/迁移后经 IndexedEntityQuery 要求重供实
// 体，无应答则语义索引重建缺席、条目长期不浮
// 出。重供同归 SpotlightIndexer 单路机制（命
// 名索引+经典条目+实体关联，线 CL），提交收尾
// 才返回；实体 id=memo.id 恒等、索引面单源
// fillSpotlightAttributes。
@available(iOS 27.0, *)
extension NoteEntityQuery: IndexedEntityQuery {
    func reindexEntities(
        for identifiers: [NoteEntity.ID],
        indexDescription: CSSearchableIndexDescription)
        async throws {
        await SpotlightIndexer.shared
            .resupplyEntities(ids: identifiers)
        DiagLog.shared.log(.info,
            "SYS27 spotlight reindex-entities "
            + "n=\(identifiers.count) src=sys27")
    }

    func reindexAllEntities(
        indexDescription: CSSearchableIndexDescription)
        async throws {
        await SpotlightIndexer.shared
            .resupplyEntities(ids: nil)
        DiagLog.shared.log(.info,
            "SYS27 spotlight reindex-all-entities "
            + "src=sys27")
    }
}

struct CreateNoteIntent: AppIntent {
    static var title: LocalizedStringResource = "Create Note"
    static var description = IntentDescription("Create a new note in Moment.")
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
    static var title: LocalizedStringResource = "Open Note"
    static var description = IntentDescription("Open a note in Moment.")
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
    // 标题与 OpenNoteIntent 区分（2026-12-27 真机
    // 图）：两 Intent 同名「打开笔记」在快捷指令
    // 列表无法区分；本件是系统搜索点开直达面，
    // 标题明示来源。不设 isDiscoverable=false——
    // 官方口径该值令系统面不可达，会断 Spotlight
    // 点开回路。
    static var title: LocalizedStringResource = "Open Note from Search"
    static var description = IntentDescription("Open a note from system search.")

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
    static var title: LocalizedStringResource = "Summarize Note"
    static var description = IntentDescription("Summarize a note on device.")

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
        // 锁定篇 Siri 摘要明确拒绝（锁定批一）：
        // 系统面不认会话解锁——App 内已验证解锁
        // 亦不放行，正文不进摘要管线，dialog 明
        // 示先在 App 内解锁查看。
        if memo.locked {
            DiagLog.shared.log(.info,
                "LOCK siri summarize refused"
                + " id=\(memo.id) src=siri-summarize")
            return .result(dialog: IntentDialog(
                LocalizedStringResource(
                    "That note is locked. Open Moment and unlock it there first.")))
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

// ── 档3 快捷指令自动化面（2026-12-26 裁定）──
// 三 Intent 供快捷指令自动化触发（定时/充电/
// 位置）：跑运维套件、拉离线指令队列、跑指定
// 插件。openAppWhenRun=false 后台执行；权限口
// 径不变（桥开关/插件启用/scope 交集/签名复验
// 全走既有宿主门，Intent 不开第二通道）。结果
// dialog + 本地通知（尊重桥通知偏好开关）。
enum BridgeIntentRunner {
    /// 通知 body 只报成败（锁定批三）：锁屏可
    /// 见面不带 detail（计数/插件回执可含笔记
    /// 信息），detail 只进 dialog 与 Diag。
    static func notify(title: String, ok: Bool) {
        #if canImport(UserNotifications)
        guard MomentLiveOps.notifyEnabled else { return }
        let content = UNMutableNotificationContent()
        content.title =
            MomentLiveOps.sourcedTitle(.ext, title)
        content.body = Lang.t(ok
            ? "liveops.done" : "liveops.failed")
        let req = UNNotificationRequest(
            identifier: "moment.intent."
                + UUID().uuidString,
            content: content, trigger: nil)
        UNUserNotificationCenter.current().add(req)
        #endif
    }

    /// 顺序跑已装已启用官方插件（运维套件）：
    /// 单并发宿主逐件 completion 串行，汇总
    /// ok/fail 计数；无官方插件诚实回 0 件。
    static func runOpsSuite() async -> (detail: String, ok: Bool) {
        let items = BridgePluginStore.shared.installed
            .filter {
                $0.enabled
                    && $0.package.id.hasPrefix(
                        "app.moment.official.")
            }
        var ok = 0
        var failed = 0
        for item in items {
            let r = await withCheckedContinuation {
                (c: CheckedContinuation<
                    BridgePluginRunResult, Never>) in
                BridgePluginHost.shared.run(
                    item,
                    coordinator: BridgeCoordinator.shared
                ) { c.resume(returning: $0) }
            }
            if r.ok { ok += 1 } else { failed += 1 }
        }
        DiagLog.shared.log(.info,
            "BRIDGE intent ops_suite n=\(items.count) "
            + "ok=\(ok) failed=\(failed) "
            + "src=bridge-intent")
        return ("\(ok)/\(items.count)", failed == 0)
    }

    static func runPlugin(id: String) async -> String {
        guard let item = BridgePluginStore.shared
            .installed.first(where: {
                $0.package.id == id
            }) else {
            return "plugin_not_installed"
        }
        let r = await withCheckedContinuation {
            (c: CheckedContinuation<
                BridgePluginRunResult, Never>) in
            BridgePluginHost.shared.run(
                item,
                coordinator: BridgeCoordinator.shared
            ) { c.resume(returning: $0) }
        }
        DiagLog.shared.log(.info,
            "BRIDGE intent plugin id=\(id) "
            + "ok=\(r.ok ? 1 : 0) src=bridge-intent")
        return r.ok ? "ok" : r.detail
    }
}

struct RunOpsSuiteIntent: AppIntent {
    static var title: LocalizedStringResource = "Run Ops Suite"
    static var description = IntentDescription("Run installed official ops plugins.")
    static var openAppWhenRun: Bool = false

    func perform() async throws
        -> some IntentResult & ProvidesDialog {
        let result = await BridgeIntentRunner
            .runOpsSuite()
        let text = Lang.tf("bridge.intent_done",
                           ["detail": result.detail])
        BridgeIntentRunner.notify(
            title: Lang.t("bridge.intent_ops_title"),
            ok: result.ok)
        return .result(dialog: "\(text)")
    }
}

struct FetchQueueIntent: AppIntent {
    static var title: LocalizedStringResource = "Fetch Queued Commands"
    static var description = IntentDescription("Connect and run queued offline commands.")
    static var openAppWhenRun: Bool = false

    func perform() async throws
        -> some IntentResult & ProvidesDialog {
        // 拉队列 = 触发连接，中继 completeAuth
        // 后顺序下发 pending 并推 queue_status。
        BridgeCoordinator.shared
            .connectNow(reason: "intent_queue")
        DiagLog.shared.log(.info,
            "BRIDGE intent fetch_queue "
            + "src=bridge-intent")
        let text = Lang.t(
            "bridge.intent_queue_title") + ": "
            + Lang.tf("bridge.intent_done",
                      ["detail": "connecting"])
        return .result(dialog: "\(text)")
    }
}

struct RunPluginIntent: AppIntent {
    static var title: LocalizedStringResource = "Run Plugin"
    static var description = IntentDescription("Run an installed plugin by id.")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Plugin ID")
    var pluginId: String

    func perform() async throws
        -> some IntentResult & ProvidesDialog {
        let detail = await BridgeIntentRunner
            .runPlugin(id: pluginId)
        let ok = detail == "ok"
        let text = Lang.tf(
            ok ? "bridge.intent_done"
               : "bridge.intent_failed",
            ["detail": detail])
        BridgeIntentRunner.notify(
            title: Lang.t("bridge.intent_plugin_title"),
            ok: ok)
        return .result(dialog: "\(text)")
    }
}

struct MomentShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        // 短语集覆盖自然话术（线 BR）：Linux 链无
        // SSU 灵活匹配资产时 Siri 只做精确匹配，
        // 短语须穷举自然说法（介词/动词变体），
        // SSU 资产入包后灵活匹配在此集上再泛化。
        // 打开/应用名首变体（2026-12-27 真机）：
        // 「打开 Moment 新建笔记」未登记不命中、
        // 原句正常；新短语同步五语表+SSU 重收割。
        // 应用名位恒走 .applicationName 令牌，系统
        // 按显示名+INAlternativeAppNames 双名展开。
        AppShortcut(
            intent: CreateNoteIntent(),
            phrases: [
                "Create a note in \(.applicationName)", "New note in \(.applicationName)",
                "Make a note in \(.applicationName)", "Take a note in \(.applicationName)",
                "Add a note in \(.applicationName)", "Open \(.applicationName) and create a note",
                "\(.applicationName) new note", "Open \(.applicationName) and take a note",
                "Write a note in \(.applicationName)", "Start a note in \(.applicationName)",
                "Open \(.applicationName) and write a note", "\(.applicationName) create note",
                "Take notes with \(.applicationName)", "Jot a note in \(.applicationName)",
            ], shortTitle: "Create Note",
            systemImageName: "square.and.pencil")
        AppShortcut(
            intent: RunOpsSuiteIntent(),
            phrases: [
                "Run ops suite in \(.applicationName)", "Run Moment ops in \(.applicationName)",
                "Run operations in \(.applicationName)", "Start ops suite in \(.applicationName)",
                "\(.applicationName) ops suite", "Run maintenance in \(.applicationName)",
            ], shortTitle: "Run Ops Suite",
            systemImageName: "wrench.and.screwdriver")
        AppShortcut(
            intent: FetchQueueIntent(),
            phrases: [
                "Fetch queued commands in \(.applicationName)", "Fetch commands in \(.applicationName)",
                "Get queued commands in \(.applicationName)", "Run queued commands in \(.applicationName)",
                "\(.applicationName) fetch queue", "Open \(.applicationName) and fetch commands",
            ], shortTitle: "Fetch Queued Commands",
            systemImageName: "tray.and.arrow.down")
        AppShortcut(
            intent: OpenNoteIntent(),
            phrases: [
                "Open a note in \(.applicationName)", "Show notes in \(.applicationName)",
                "Open \(.applicationName) and show notes", "\(.applicationName) open note",
                "View notes in \(.applicationName)", "Look at notes in \(.applicationName)",
                "\(.applicationName) show notes", "Browse notes in \(.applicationName)",
                "Open notes with \(.applicationName)", "Read notes in \(.applicationName)",
            ], shortTitle: "Open Note",
            systemImageName: "note.text")
        // 摘要/运行插件登记短语（2026-12-27 扩围）：
        // 参数（笔记实体/插件标识）不入短语——短语
        // 参数只认已知值集，开放标识不可嵌；Siri 命
        // 中后追问参数。AppShortcuts 共六件，上限十。
        AppShortcut(
            intent: SummarizeNoteIntent(),
            phrases: [
                "Summarize a note in \(.applicationName)", "Summarize notes with \(.applicationName)",
                "\(.applicationName) summarize note", "Open \(.applicationName) and summarize a note",
                "Give me a note summary in \(.applicationName)", "Summarize in \(.applicationName)",
            ], shortTitle: "Summarize Note",
            systemImageName: "doc.text.magnifyingglass")
        AppShortcut(
            intent: RunPluginIntent(),
            phrases: [
                "Run a plugin in \(.applicationName)", "Run plugin with \(.applicationName)",
                "\(.applicationName) run plugin", "Open \(.applicationName) and run a plugin",
            ], shortTitle: "Run Plugin",
            systemImageName: "puzzlepiece.extension.fill")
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

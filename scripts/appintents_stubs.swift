// AppIntents 元数据抽取单编桩（单源）：真机链
// build-app2.d/10-tail.sh 与模拟器链
// scripts/revyl-sim-build.sh 共读本文件，禁止另抄
// 副本——双链桩分叉曾致 sim 构建红（270 定版：
// 三 Intent 新增引用只补了真机链桩）。桩只补签名，
// 真身在各产品文件；MomentIOS27.swift 新增外部
// 引用时同步补本文件。
import Foundation
enum DiagLevel { case info, warn, error, trace }
final class DiagLog {
    static let shared = DiagLog()
    func log(_ level: DiagLevel, _ text: String) {}
}
final class BlockState {
    var text: String = ""
    var expandedText: String { text }
    var isText: Bool { true }
    var isList: Bool { false }
}
struct MemoItem {
    var id: String = ""
    var title: String = ""
    var createdAt: String = ""
    var updatedAt: String = ""
    var updatedDate: Date { Date() }
    var blocks: [BlockState] = []
    var locked: Bool = false
    var deletedAtMs: Int64? { nil }
}
enum Clock {
    static func parseISO(_ s: String) -> Date? { nil }
}
final class Library {
    var memos: [MemoItem] = []
    var loadSettled: Bool = false
    func persist(_ item: MemoItem) {}
    func ensureLoadForSystemSurface() {}
}
// extension ListView（系统面请求消费）单编桩：
// 真身在 MomentHome.swift，抽取面只补签名。
struct ListView {
    var library: Library
    final class NavState {
        func openBackup() {}
    }
    var nav = NavState()
    func openMemo(_ memo: MemoItem) {}
    func createAndOpen() {}
    func openBackgroundTasksFromDeeplink() {}
}
// MomentNotify 单编桩（真身 MomentLiveOpsNotify.swift，
// 抽取面只补签名）。
enum MomentNotify {
    enum Kind { case task, plugin, backup, weather }
    static func post(
        kind: Kind,
        source: MomentLiveOps.NotifySource,
        title: String, body: String,
        deepLink: String = "moment://background-tasks"
    ) {}
}
// SpotlightIndexer 单编桩（线 CJ 拆分后真身在
// MomentSpotlight.swift，抽取面只补签名）。
final class SpotlightIndexer {
    static let shared = SpotlightIndexer()
    func scheduleIndex(memos: [MemoItem]) {}
    func reconcileFull(memos: [MemoItem]) {}
    func resupplyEntities(ids: [String]?) async {}
    static func signedEntitlements() -> [String: Any] { [:] }
}
// 桥 Intent 单编桩（2.0.0 三 Intent 入册，
// 抽取面只补签名，真身在桥文件族）。
enum Lang {
    static func t(_ k: String) -> String { k }
    static func tf(_ k: String,
                   _ v: [String: String]) -> String { k }
}
enum MomentLiveOps {
    static var notifyEnabled: Bool { false }
    static func sourcedTitle(
        _ source: NotifySource,
        _ title: String) -> String { title }
    enum NotifySource { case ext, app }
}
final class BridgeCoordinator {
    static let shared = BridgeCoordinator()
    func connectNow(reason: String) {}
}
struct BridgePluginPackageStub {
    var id: String = ""
}
struct BridgePluginInstalled {
    var enabled: Bool = false
    var package: BridgePluginPackageStub =
        BridgePluginPackageStub()
}
final class BridgePluginStore {
    static let shared = BridgePluginStore()
    var installed: [BridgePluginInstalled] = []
}
struct BridgePluginRunResult {
    var ok: Bool = false
    var detail: String = ""
}
final class BridgePluginHost {
    static let shared = BridgePluginHost()
    func run(_ item: BridgePluginInstalled,
             coordinator: BridgeCoordinator,
             completion: @escaping
                 (BridgePluginRunResult) -> Void) {}
}
// NoteAI 单编桩（SZ216 拆分后真身在
// MomentNoteAI.swift，抽取面只补签名）。
import AppIntents
enum AIUnavailableReason {
    case generic
    var dialog: IntentDialog { "" }
}
enum AIOutcome {
    case ok(String)
    case unavailable(AIUnavailableReason)
}
enum NoteAI {
    static func availabilityNote() -> String { "" }
    static func summarizeOutcome(_ text: String)
        async -> AIOutcome { .unavailable(.generic) }
}
// Trigger 调度单编桩（真身 MomentBridgePluginTriggers.swift，抽取面只补签名）。
final class BridgePluginTriggerScheduler {
    static let shared = BridgePluginTriggerScheduler()
    func runShortcut(pluginId: String,
                     triggerId: String) async -> String { "" }
}

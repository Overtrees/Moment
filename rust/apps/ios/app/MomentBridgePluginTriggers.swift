// ── 触发启用段（宿主 API 三期，规格真源
// bridge/contract/PHASE3.md §4/§6）：宿主调度
// schedule（dailyAt/everyMinutes）+ event
// （notes.changed）+ shortcut（快捷指令
// Intent 用户手势）。形态如实：App 前台
// 60s tick + 回前台补跑到期槽位（多槽合并
// 一次、账面 catchUp），后台不冒充系统定
// 时唤醒——preauthorized 到期若 App 在后台
// 未被唤起，待回前台/下次唤起补跑，动作类
// 限制不变。运行账本地落盘（UserDefaults，
// 上限 200 条）用户可见、不上传。
//
// 授权：声明不构成授权，逐插件勾选默认关；
// 确认策略认用户覆盖值优先于声明值。停用/
// 卸载/触发声明变更清授权与待跑（store 钩
// 子单点调用本文件 clearPlugin）。
//
// 预授权动作类判定单源 classify：后台
// preauthorized 运行只许查看层、非破坏写、
// moment.data/config 只读、端侧 AI（AI 面
// 未启用先行登记）；删除族、维护层、界面
// 操控、net/share/confirm、云端 AI 恒拒
// trigger_not_preauthorized。Web 同式实现
// plugin-host/triggers.js，conformance 双
// 端同向量对账（名单/槽位/runId/策略）。

import Foundation
import UIKit

/// 调用上下文（PHASE3 §3）：冻结注入
/// moment.invocation；后台触发永不带选区
/// 与正文，事件只带 topic/memoId/changeKind。
struct BridgeTriggerInvocation {
    var kind: String
    var runId: String
    var commandId: String = ""
    // 命令位上下文（PHASE3 §3，commands 段
    // 填）：placement/noteId/blockId/选区。
    var placement: String = ""
    var noteId: String = ""
    var blockId: String = ""
    var selectionText: String = ""
    var selectionTruncated: Bool = false
    var triggerId: String = ""
    var eventTopic: String = ""
    var eventMemoId: String = ""
    var eventChangeKind: String = ""

    static func manual() -> BridgeTriggerInvocation {
        BridgeTriggerInvocation(
            kind: "manual",
            runId: "manual-"
                + String(Int(Date()
                    .timeIntervalSince1970), radix: 36))
    }

    var jsonObject: [String: Any] {
        var out: [String: Any] = [
            "kind": kind, "runId": runId]
        if !commandId.isEmpty {
            out["commandId"] = commandId
        }
        if !placement.isEmpty {
            out["placement"] = placement
        }
        if !noteId.isEmpty {
            out["noteId"] = noteId
        }
        if !blockId.isEmpty {
            out["blockId"] = blockId
        }
        if !selectionText.isEmpty {
            out["selectionText"] = selectionText
        }
        if selectionTruncated {
            out["selectionTruncated"] = true
        }
        if !triggerId.isEmpty {
            out["triggerId"] = triggerId
        }
        if !eventTopic.isEmpty {
            out["event"] = [
                "topic": eventTopic,
                "memoId": eventMemoId,
                "changeKind": eventChangeKind]
        }
        return out
    }
}

enum BridgePluginTriggers {
    static let scheduleEnabled = true
    static let eventEnabled = true
    static let shortcutEnabled = true
    static let ledgerMax = 200
    static let pendingMax = 64
    static let deferExpireMs: Double =
        24 * 3600 * 1000
    static let eventCoalesceMs: Double = 5000
    static let eventMinIntervalMs: Double = 60000
    static let policies = [
        "skip", "defer", "preauthorized"]

    // ── 预授权动作类判定单源（与 Web
    // triggers.js PREAUTH_TOOLS 同名单）──
    static let preauthTools: Set<String> = [
        "bridge_status", "app_state",
        "notes_list", "notes_search", "notes_get",
        "settings_get", "editor_get_state",
        "notes_create", "editor_insert_block",
        "editor_update_block",
        "editor_set_block_type",
        "notes_restore_deleted", "editor_save_now"]
    static let preauthBatchOps: Set<String> = [
        "notes_create", "editor_insert_block",
        "editor_update_block",
        "editor_set_block_type",
        "notes_restore_deleted"]

    /// action 形：kind=call/tool/batchOps，或
    /// ui/net/share/confirm/data/config/
    /// attachments/ai(mode)。
    static func preauthorizedAllowed(
        kind: String, tool: String = "",
        batchOps: [String] = [],
        mode: String = ""
    ) -> Bool {
        switch kind {
        case "call":
            if tool == "notes_batch" {
                return !batchOps.isEmpty
                    && batchOps.allSatisfy {
                        preauthBatchOps.contains($0)
                    }
            }
            return preauthTools.contains(tool)
        case "data", "config", "log":
            return true
        case "ai":
            return mode == "on-device"
        default:
            return false
        }
    }

    // ── 槽位与 runId（幂等单源，同 Web）──
    static func slotMs(
        _ trigger: BridgePluginTrigger,
        nowMs: Double
    ) -> Double? {
        guard trigger.kind == "schedule" else {
            return nil
        }
        if !trigger.dailyAt.isEmpty {
            let parts = trigger.dailyAt
                .split(separator: ":")
            guard parts.count == 2,
                  let h = Int(parts[0]),
                  let m = Int(parts[1])
            else { return nil }
            var cal = Calendar.current
            cal.timeZone = TimeZone.current
            let now = Date(
                timeIntervalSince1970: nowMs / 1000)
            var comps = cal.dateComponents(
                [.year, .month, .day], from: now)
            comps.hour = h
            comps.minute = m
            comps.second = 0
            guard var slot = cal.date(from: comps)
            else { return nil }
            if slot > now {
                slot = cal.date(
                    byAdding: .day, value: -1,
                    to: slot) ?? slot
            }
            return slot.timeIntervalSince1970 * 1000
        }
        let step = Double(trigger.everyMinutes)
            * 60000
        guard step > 0 else { return nil }
        return (nowMs / step).rounded(.down) * step
    }

    static func runId(
        pluginId: String, triggerId: String,
        slotMs: Double
    ) -> String {
        "trg:\(pluginId):\(triggerId):\(Int(slotMs))"
    }

    static func eventRunId(
        pluginId: String, triggerId: String,
        seq: Int
    ) -> String {
        "trg:\(pluginId):\(triggerId):e\(seq)"
    }

    /// capabilities 形态明细（PHASE3 §6）。
    static func capability(
        manifest: BridgePluginManifest
    ) -> [String: Any] {
        [
            "form": "foreground-tick-catch-up",
            "schedule": scheduleEnabled,
            "event": eventEnabled,
            "shortcut": shortcutEnabled,
            "declared": manifest.phase3.triggers
                .map { $0.id },
            "granted": BridgePluginTriggerStore
                .grantOf(manifest.id).granted,
            "ledgerPersistent": true,
            "policies": policies,
            "deferExpireMs": Int(deferExpireMs),
        ]
    }
}

// ── 本地账（授权/运行账/待跑/槽位基线）──
struct BridgeTriggerEntry: Codable, Identifiable {
    var runId: String
    var pluginId: String
    var triggerId: String
    var kind: String
    var slot: Double?
    var policy: String
    var status: String
    var reason: String = ""
    var at: Double
    var finishedAt: Double?
    var catchUp: Bool = false
    var expiresAt: Double?
    var eventMemoId: String = ""
    var eventChangeKind: String = ""
    var id: String { runId }
}

enum BridgePluginTriggerStore {
    private static let key =
        "bridgePluginTriggersV1"
    private static let lock = NSLock()

    struct Grant: Codable {
        var granted: Bool = false
        var policies: [String: String] = [:]
    }
    struct Book: Codable {
        var grants: [String: Grant] = [:]
        var ledger: [BridgeTriggerEntry] = []
        var pending: [BridgeTriggerEntry] = []
        var seen: [String: Double] = [:]
        var lastRun: [String: Double] = [:]
        var eventSeq: Int = 0
    }

    private static var cached: Book?

    static func book() -> Book {
        lock.lock()
        defer { lock.unlock() }
        if let cached { return cached }
        var loaded = Book()
        if let data = UserDefaults.standard
            .data(forKey: key),
           let decoded = try? JSONDecoder()
            .decode(Book.self, from: data) {
            loaded = decoded
        }
        // 崩溃收口：running 残留结果未知，
        // 不自动重跑（outcome_unknown）。
        var dirty = false
        for i in loaded.ledger.indices
        where loaded.ledger[i].status == "running" {
            loaded.ledger[i].status = "failed"
            loaded.ledger[i].reason =
                "outcome_unknown"
            dirty = true
        }
        cached = loaded
        if dirty { saveLocked(loaded) }
        return loaded
    }

    private static func saveLocked(_ book: Book) {
        var book = book
        while book.ledger.count
            > BridgePluginTriggers.ledgerMax {
            book.ledger.removeFirst()
        }
        cached = book
        if let data = try? JSONEncoder()
            .encode(book) {
            UserDefaults.standard.set(
                data, forKey: key)
        }
    }

    static func mutate(
        _ body: (inout Book) -> Void
    ) {
        lock.lock()
        defer { lock.unlock() }
        var book = cached ?? {
            // book() 自带锁，锁内直读缓存/落盘。
            var loaded = Book()
            if let data = UserDefaults.standard
                .data(forKey: key),
               let decoded = try? JSONDecoder()
                .decode(Book.self, from: data) {
                loaded = decoded
            }
            return loaded
        }()
        body(&book)
        saveLocked(book)
    }

    static func grantOf(
        _ pluginId: String
    ) -> Grant {
        book().grants[pluginId] ?? Grant()
    }

    /// 勾选授权：开启以当前槽位为基线，不
    /// retroactive 补跑授权前到期槽位；关闭
    /// 清待跑。
    static func setGrant(
        _ pluginId: String, granted: Bool,
        triggers: [BridgePluginTrigger],
        nowMs: Double
    ) {
        mutate { book in
            var grant = book.grants[pluginId]
                ?? Grant()
            grant.granted = granted
            book.grants[pluginId] = grant
            if granted {
                for trigger in triggers {
                    if let slot = BridgePluginTriggers
                        .slotMs(trigger, nowMs: nowMs) {
                        book.seen[pluginId + ":"
                            + trigger.id] = slot
                    }
                }
            } else {
                book.pending.removeAll {
                    $0.pluginId == pluginId
                }
            }
        }
    }

    static func setPolicy(
        _ pluginId: String, triggerId: String,
        policy: String
    ) {
        guard BridgePluginTriggers.policies
            .contains(policy) else { return }
        mutate { book in
            var grant = book.grants[pluginId]
                ?? Grant()
            grant.policies[triggerId] = policy
            book.grants[pluginId] = grant
        }
    }

    static func policyOf(
        _ pluginId: String,
        trigger: BridgePluginTrigger
    ) -> String {
        let user = grantOf(pluginId)
            .policies[trigger.id]
        if let user,
           BridgePluginTriggers.policies
            .contains(user) {
            return user
        }
        return trigger.confirmPolicy
    }

    /// 停用/卸载/声明变更：清授权、待跑与
    /// 基线；卸载连运行账清。
    static func clearPlugin(
        _ pluginId: String, ledger: Bool = false
    ) {
        mutate { book in
            book.grants[pluginId] = nil
            book.pending.removeAll {
                $0.pluginId == pluginId
            }
            book.seen = book.seen.filter {
                !$0.key.hasPrefix(pluginId + ":")
            }
            book.lastRun = book.lastRun.filter {
                !$0.key.hasPrefix(pluginId + ":")
            }
            if ledger {
                book.ledger.removeAll {
                    $0.pluginId == pluginId
                }
            }
        }
    }

    static func record(_ entry: BridgeTriggerEntry) {
        mutate { book in
            if let at = book.ledger.firstIndex(
                where: { $0.runId == entry.runId }) {
                book.ledger[at] = entry
            } else {
                book.ledger.append(entry)
            }
        }
        DiagLog.shared.log(.info,
            "PLUGIN trigger \(entry.status) "
            + "plugin=\(entry.pluginId) "
            + "trigger=\(entry.triggerId) "
            + "run=\(entry.runId)"
            + (entry.reason.isEmpty
                ? "" : " reason=\(entry.reason)")
            + " src=plugin:\(entry.pluginId)")
        DispatchQueue.main.async {
            BridgePluginTriggerScheduler.shared
                .objectWillChange.send()
        }
    }

    static func ledger(
        _ pluginId: String? = nil
    ) -> [BridgeTriggerEntry] {
        book().ledger.filter {
            pluginId == nil
                || $0.pluginId == pluginId
        }
    }

    static func pending(
        _ pluginId: String? = nil
    ) -> [BridgeTriggerEntry] {
        book().pending.filter {
            pluginId == nil
                || $0.pluginId == pluginId
        }
    }
}

// ── 调度器 ──
final class BridgePluginTriggerScheduler:
    ObservableObject {
    static let shared =
        BridgePluginTriggerScheduler()

    private let queue = DispatchQueue(
        label: "moment.plugin-triggers",
        qos: .utility)
    private var timer: Timer?
    private var started = false
    private var foreground = true
    // 事件合并窗：key=plugin:trigger
    private struct QueuedEvent {
        var firstAt: Double
        var memoId: String
        var changeKind: String
        var count: Int
    }
    private var eventQueue: [String: QueuedEvent]
        = [:]
    /// 本插件写入标记（自激环抑制）：宿主运行
    /// 期间分发写面登记 memoId，事件差分命中
    /// 近窗同篇即认自身来源不触发本插件。
    private var selfWrites:
        [(pluginId: String, memoId: String,
          at: Double)] = []

    private init() {}

    private func nowMs() -> Double {
        Date().timeIntervalSince1970 * 1000
    }

    func start() {
        guard !started else { return }
        started = true
        foreground = UIApplication.shared
            .applicationState == .active
        NotificationCenter.default.addObserver(
            forName: UIApplication
                .didBecomeActiveNotification,
            object: nil, queue: .main
        ) { [weak self] _ in
            self?.foreground = true
            self?.tickAsync()
        }
        NotificationCenter.default.addObserver(
            forName: UIApplication
                .didEnterBackgroundNotification,
            object: nil, queue: .main
        ) { [weak self] _ in
            self?.foreground = false
        }
        let timer = Timer(
            timeInterval: 60, repeats: true
        ) { [weak self] _ in
            self?.tickAsync()
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
        tickAsync()
    }

    func tickAsync() {
        queue.async { [weak self] in
            self?.tick()
        }
    }

    private func plugins()
        -> [BridgePluginInstalled] {
        BridgePluginStore.shared.installed.filter {
            !$0.package.manifest.phase3
                .triggers.isEmpty
        }
    }

    private func baseEntry(
        _ item: BridgePluginInstalled,
        _ trigger: BridgePluginTrigger,
        runId: String, slot: Double?,
        policy: String, catchUp: Bool = false,
        eventMemoId: String = "",
        eventChangeKind: String = ""
    ) -> BridgeTriggerEntry {
        BridgeTriggerEntry(
            runId: runId, pluginId: item.id,
            triggerId: trigger.id,
            kind: trigger.kind, slot: slot,
            policy: policy, status: "pending",
            at: nowMs(), catchUp: catchUp,
            eventMemoId: eventMemoId,
            eventChangeKind: eventChangeKind)
    }

    /// 执行一次（串行等回执，单并发闸在宿
    /// 主；busy 记账不重试同槽）。
    @discardableResult
    private func execute(
        _ item: BridgePluginInstalled,
        _ trigger: BridgePluginTrigger,
        _ entry: BridgeTriggerEntry,
        preauthorized: Bool
    ) -> Bool {
        BridgePluginTriggerStore.mutate { book in
            book.lastRun[item.id + ":"
                + trigger.id] = nowMs()
        }
        var running = entry
        running.status = "running"
        BridgePluginTriggerStore.record(running)
        let invocation = BridgeTriggerInvocation(
            kind: trigger.kind == "shortcut"
                ? "shortcut" : "trigger",
            runId: entry.runId,
            commandId: trigger.commandId,
            triggerId: trigger.id,
            eventTopic: entry.eventMemoId.isEmpty
                && entry.eventChangeKind.isEmpty
                ? "" : "notes.changed",
            eventMemoId: entry.eventMemoId,
            eventChangeKind: entry.eventChangeKind)
        let sem = DispatchSemaphore(value: 0)
        var result: BridgePluginRunResult?
        BridgePluginHost.shared.run(
            item,
            coordinator: BridgeCoordinator.shared,
            invocation: invocation,
            preauthorized: preauthorized
        ) { r in
            result = r
            sem.signal()
        }
        // confirm 等待上限 180s + 执行 5s，
        // 等待窗留足不误判；超时记账不重跑。
        _ = sem.wait(timeout: .now() + 200)
        var done = entry
        done.finishedAt = nowMs()
        if let result, result.ok {
            done.status = "ran"
        } else {
            done.status = "failed"
            done.reason = result?.detail
                ?? "outcome_unknown"
        }
        BridgePluginTriggerStore.record(done)
        return done.status == "ran"
    }

    /// 策略执行单点（同 Web dispatch）。
    private func dispatch(
        _ item: BridgePluginInstalled,
        _ trigger: BridgePluginTrigger,
        _ entry: BridgeTriggerEntry
    ) {
        switch entry.policy {
        case "skip" where !foreground:
            var skipped = entry
            skipped.status = "skipped"
            skipped.reason = "background_skip"
            skipped.finishedAt = nowMs()
            BridgePluginTriggerStore.record(skipped)
        case "defer":
            var deferred = entry
            deferred.status = "deferred"
            deferred.expiresAt = nowMs()
                + BridgePluginTriggers
                    .deferExpireMs
            var added = false
            BridgePluginTriggerStore.mutate { book in
                guard !book.pending.contains(
                    where: {
                        $0.runId == entry.runId
                    }),
                    book.pending.count
                        < BridgePluginTriggers
                            .pendingMax
                else { return }
                book.pending.append(deferred)
                added = true
            }
            if added {
                BridgePluginTriggerStore
                    .record(deferred)
            } else {
                var skipped = entry
                skipped.status = "skipped"
                skipped.reason = "pending_full"
                skipped.finishedAt = nowMs()
                BridgePluginTriggerStore
                    .record(skipped)
            }
        default:
            // 预授权运行无用户手势：前后台同受
            // 动作类限制。
            execute(item, trigger, entry,
                preauthorized:
                    entry.policy == "preauthorized")
        }
    }

    private func expirePending() {
        let t = nowMs()
        let expired = BridgePluginTriggerStore
            .pending().filter {
                ($0.expiresAt ?? .infinity) <= t
            }
        guard !expired.isEmpty else { return }
        BridgePluginTriggerStore.mutate { book in
            book.pending.removeAll {
                ($0.expiresAt ?? .infinity) <= t
            }
        }
        for var entry in expired {
            entry.status = "expired"
            entry.reason = "defer_expired"
            entry.finishedAt = t
            BridgePluginTriggerStore.record(entry)
        }
    }

    /// 到期槽位扫描：只认最新槽位合并补跑，
    /// 首见只建基线。
    func tick() {
        expirePending()
        let t = nowMs()
        for item in plugins() {
            for trigger in item.package.manifest
                .phase3.triggers
            where trigger.kind == "schedule"
                && BridgePluginTriggers
                    .scheduleEnabled {
                guard let slot = BridgePluginTriggers
                    .slotMs(trigger, nowMs: t)
                else { continue }
                let key = item.id + ":" + trigger.id
                let seen = BridgePluginTriggerStore
                    .book().seen[key]
                if seen == nil {
                    BridgePluginTriggerStore
                        .mutate { book in
                            book.seen[key] = slot
                        }
                    continue
                }
                guard seen! < slot else { continue }
                BridgePluginTriggerStore.mutate {
                    $0.seen[key] = slot
                }
                let policy = BridgePluginTriggerStore
                    .policyOf(item.id,
                              trigger: trigger)
                let entry = baseEntry(
                    item, trigger,
                    runId: BridgePluginTriggers.runId(
                        pluginId: item.id,
                        triggerId: trigger.id,
                        slotMs: slot),
                    slot: slot, policy: policy,
                    catchUp: t - slot > 60000)
                if BridgePluginTriggerStore.ledger()
                    .contains(where: {
                        $0.runId == entry.runId
                            && $0.status != "pending"
                    }) {
                    continue
                }
                if !item.enabled {
                    var skipped = entry
                    skipped.status = "skipped"
                    skipped.reason = "plugin_disabled"
                    skipped.finishedAt = t
                    BridgePluginTriggerStore
                        .record(skipped)
                    continue
                }
                guard BridgePluginTriggerStore
                    .grantOf(item.id).granted
                else {
                    var skipped = entry
                    skipped.status = "skipped"
                    skipped.reason =
                        "trigger_not_granted"
                    skipped.finishedAt = t
                    BridgePluginTriggerStore
                        .record(skipped)
                    continue
                }
                dispatch(item, trigger, entry)
            }
        }
        flushEvents(force: false)
    }

    /// 宿主写面登记自身写入（自激环抑制源）。
    func noteSelfWrite(
        pluginId: String, memoId: String
    ) {
        queue.async { [weak self] in
            guard let self else { return }
            self.selfWrites.append(
                (pluginId, memoId, self.nowMs()))
            let cutoff = self.nowMs() - 30000
            self.selfWrites.removeAll {
                $0.at < cutoff
            }
        }
    }

    /// notes.changed 入队：5s 窗合并、至多
    /// 1 件待跑；来源插件自身写入不触发自身。
    func onNotesChanged(
        memoId: String, changeKind: String,
        sourcePluginId: String? = nil
    ) {
        queue.async { [weak self] in
            guard let self else { return }
            let t = self.nowMs()
            for item in self.plugins() {
                if sourcePluginId == item.id {
                    continue
                }
                // 差分事件无来源：近 30s 本插件
                // 写过同篇认自身来源抑制。
                if sourcePluginId == nil,
                   self.selfWrites.contains(where: {
                       $0.pluginId == item.id
                           && $0.memoId == memoId
                           && t - $0.at < 30000
                   }) {
                    continue
                }
                for trigger in item.package
                    .manifest.phase3.triggers
                where trigger.kind == "event"
                    && trigger.topic
                        == "notes.changed"
                    && BridgePluginTriggers
                        .eventEnabled {
                    let key = item.id + ":"
                        + trigger.id
                    if var cur = self
                        .eventQueue[key] {
                        cur.count += 1
                        cur.memoId = memoId
                        cur.changeKind = changeKind
                        self.eventQueue[key] = cur
                    } else {
                        self.eventQueue[key] =
                            QueuedEvent(
                                firstAt: t,
                                memoId: memoId,
                                changeKind: changeKind,
                                count: 1)
                    }
                }
            }
            // 合并窗到期 flush（不依赖下个
            // 60s tick，事件延迟上界 5s+）。
            self.queue.asyncAfter(
                deadline: .now() + 5.1
            ) { [weak self] in
                self?.flushEvents(force: false)
            }
        }
    }

    private func flushEvents(force: Bool) {
        let t = nowMs()
        for (key, queued) in eventQueue
        where force || t - queued.firstAt
            >= BridgePluginTriggers
                .eventCoalesceMs {
            eventQueue[key] = nil
            let parts = key.split(
                separator: ":", maxSplits: 1)
            guard parts.count == 2,
                  let item = plugins().first(
                    where: {
                        $0.id == String(parts[0])
                    }),
                  let trigger = item.package
                    .manifest.phase3.triggers
                    .first(where: {
                        $0.id == String(parts[1])
                    })
            else { continue }
            var seq = 0
            BridgePluginTriggerStore.mutate { book in
                book.eventSeq += 1
                seq = book.eventSeq
            }
            let policy = BridgePluginTriggerStore
                .policyOf(item.id, trigger: trigger)
            let entry = baseEntry(
                item, trigger,
                runId: BridgePluginTriggers
                    .eventRunId(
                        pluginId: item.id,
                        triggerId: trigger.id,
                        seq: seq),
                slot: nil, policy: policy,
                eventMemoId: queued.memoId,
                eventChangeKind: queued.changeKind)
            let last = BridgePluginTriggerStore
                .book().lastRun[key] ?? 0
            if t - last < BridgePluginTriggers
                .eventMinIntervalMs {
                var coalesced = entry
                coalesced.status = "coalesced"
                coalesced.reason =
                    "event_min_interval"
                coalesced.finishedAt = t
                BridgePluginTriggerStore
                    .record(coalesced)
                continue
            }
            if !item.enabled {
                var skipped = entry
                skipped.status = "skipped"
                skipped.reason = "plugin_disabled"
                skipped.finishedAt = t
                BridgePluginTriggerStore
                    .record(skipped)
                continue
            }
            guard BridgePluginTriggerStore
                .grantOf(item.id).granted
            else {
                var skipped = entry
                skipped.status = "skipped"
                skipped.reason = "trigger_not_granted"
                skipped.finishedAt = t
                BridgePluginTriggerStore
                    .record(skipped)
                continue
            }
            dispatch(item, trigger, entry)
        }
    }

    /// defer 待跑点按：用户手势全动作类，
    /// 破坏性两段确认照常。
    func runPending(_ runId: String) {
        queue.async { [weak self] in
            guard let self else { return }
            self.expirePending()
            guard let pending =
                BridgePluginTriggerStore.pending()
                    .first(where: {
                        $0.runId == runId
                    })
            else { return }
            BridgePluginTriggerStore.mutate { book in
                book.pending.removeAll {
                    $0.runId == runId
                }
            }
            guard let item = self.plugins().first(
                    where: {
                        $0.id == pending.pluginId
                    }),
                  let trigger = item.package
                    .manifest.phase3.triggers
                    .first(where: {
                        $0.id == pending.triggerId
                    }),
                  item.enabled,
                  BridgePluginTriggerStore
                    .grantOf(item.id).granted
            else {
                var skipped = pending
                skipped.status = "skipped"
                skipped.reason =
                    "trigger_not_granted"
                skipped.finishedAt = self.nowMs()
                BridgePluginTriggerStore
                    .record(skipped)
                return
            }
            self.execute(item, trigger, pending,
                         preauthorized: false)
        }
    }

    func dismissPending(_ runId: String) {
        queue.async {
            guard let pending =
                BridgePluginTriggerStore.pending()
                    .first(where: {
                        $0.runId == runId
                    })
            else { return }
            BridgePluginTriggerStore.mutate { book in
                book.pending.removeAll {
                    $0.runId == runId
                }
            }
            var skipped = pending
            skipped.status = "skipped"
            skipped.reason = "dismissed_by_user"
            skipped.finishedAt =
                Date().timeIntervalSince1970 * 1000
            BridgePluginTriggerStore.record(skipped)
        }
    }

    /// shortcut 触发（快捷指令 Intent 用户
    /// 手势）：须声明 kind=shortcut + 已授权
    /// + 已启用，全动作类。
    func runShortcut(
        pluginId: String, triggerId: String
    ) async -> String {
        await withCheckedContinuation { cont in
            queue.async { [weak self] in
                guard let self,
                      let item = self.plugins()
                        .first(where: {
                            $0.id == pluginId
                        }),
                      let trigger = item.package
                        .manifest.phase3.triggers
                        .first(where: {
                            $0.id == triggerId
                                && $0.kind
                                    == "shortcut"
                        })
                else {
                    cont.resume(returning:
                        "trigger_not_declared")
                    return
                }
                guard item.enabled,
                      BridgePluginTriggerStore
                        .grantOf(pluginId).granted
                else {
                    cont.resume(returning:
                        "trigger_not_granted")
                    return
                }
                let entry = self.baseEntry(
                    item, trigger,
                    runId: "trg:\(pluginId):"
                        + "\(triggerId):s"
                        + "\(Int(self.nowMs()))",
                    slot: nil, policy: "shortcut")
                let ok = self.execute(
                    item, trigger, entry,
                    preauthorized: false)
                cont.resume(returning:
                    ok ? "ok" : "failed")
            }
        }
    }
}

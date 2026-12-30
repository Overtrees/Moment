// ── Moment 扩展事件订阅（阶段五）──
// 笔记变更/编辑器状态事件：App 经 relay 推送、
// 客户端以 events_poll 长轮询拉取（MCP 面为
// HTTP 请求/响应、无客户端长连，推送止于中继
// 环形缓冲——口径如实，不冒充端到端推送）。
//
// 契约：events_subscribe/events_unsubscribe 为
// read 层 + 强制加密帧（BridgeE2E.requiredTools）；
// 订阅真参数 {topics, clientPubKeyB64}，事件载
// 荷以客户端公钥逐件封帧（临时 P-256 ECDH →
// HKDF，info=moment-bridge-event-v1，AAD 绑
// subscriptionId 与配对），relay 只见
// subscriptionId/seq 与密文。events_poll 中继
// 执行（明文游标参数，事件本体仍密文）。
//
// 背压：设备侧离线队列每订阅上限 200 件、
// 中继环同上限，超限丢最旧并计数（dropped），
// 客户端见 dropped>0 或 seq 跳变即以
// notes_list 全量重同步。断线重连：订阅与 seq
// 落盘，welcome 后 flush 队列；epoch=进程
// bootSessionId，跨进程 seq 续增不回退。
// scope 门：read 恒授层，安全模式受限集不收
// （分发器 safe_mode_limited）；桥关/未配对/
// 吊销时不产事件、吊销清全部订阅。
//
// 诊断联动（2026-12-26 裁定）：主题 diag.stream
// 决策行（info/warn/error，trace 流水不入）+
// 异常计数，去抖 2s 聚合一件、环形缓冲上限
// 500 条背压丢最旧计数；归维护（ops）层——
// 订阅含本主题须 ops 已授（诊断含笔记标题/ID
// 隐私面），未授回 scope_denied；上报走既有
// 逐件封帧。插件本地面经 diag_stream_snapshot
// （ops 层工具）取同一聚合环出报告。

import Foundation
import CryptoKit
import Combine

enum BridgeEventTopic {
    static let notesChanged = "notes.changed"
    static let editorState = "editor.state"
    static let diagStream = "diag.stream"
    static let all: Set<String> = [
        notesChanged, editorState, diagStream,
    ]
    /// 须维护（ops）层授权的主题（隐私面）。
    static let opsTopics: Set<String> = [diagStream]
}

struct BridgeEventSubscription {
    let id: String
    let topics: Set<String>
    let clientPubKeyB64: String
    var seq: Int
    let createdAtMs: Int64
    /// 订阅 owner（宿主 API 一期⑥）：分发
    /// 来源面（ai / plugin:<名>），unsubscribe
    /// 强制核 owner，跨插件不可退他人订阅；
    /// events_poll 中继执行、插件本地面不可
    /// 调（capabilities poll=false），载荷
    /// 逐件封帧无 owner 私钥不可读。存量无
    /// owner 订阅迁 ai（旧订阅多为 AI 面）。
    var owner: String = "ai"
}

final class BridgeEventHub {
    static let shared = BridgeEventHub()

    static let maxSubscriptions = 8
    static let queueCap = 200
    static let ttlMs: Int64 =
        7 * 24 * 3600 * 1000

    private var subscriptions:
        [String: BridgeEventSubscription] = [:]
    /// 离线待发帧（已封帧文本），每订阅一队。
    private var queue: [String: [String]] = [:]
    private var droppedLocal: [String: Int] = [:]
    private weak var coordinator: BridgeCoordinator?
    private weak var library: Library?
    private var memosCancellable: AnyCancellable?
    private var snapshot: [String: String] = [:]
    private var diffWork: DispatchWorkItem?
    private var lastEditorMemoId: String?
    private var attached = false
    // 诊断聚合环：待发批次与快照共用同一环
    // （上限 500 条，超限丢最旧并计数）；异常
    // 计数为 attach 后累计 warn/error。
    static let diagRingCap = 500
    private var diagRing: [[String: Any]] = []
    private var diagPending = 0
    private var diagDropped = 0
    private var diagWarnTotal = 0
    private var diagErrorTotal = 0
    private var diagWork: DispatchWorkItem?

    private init() { load() }

    // ── 订阅落盘 ──

    private func load() {
        guard let data = UserDefaults.standard
                .data(forKey: "bridgeEventSubs"),
              let arr = try? JSONSerialization
                .jsonObject(with: data)
                as? [[String: Any]]
        else { return }
        let now = Self.nowMs()
        for d in arr {
            guard let id = d["id"] as? String,
                  let topics = d["topics"] as? [String],
                  let pub = d["clientPubKeyB64"]
                      as? String,
                  let created = (d["createdAtMs"]
                      as? NSNumber)?.int64Value,
                  now - created < Self.ttlMs
            else { continue }
            subscriptions[id] =
                BridgeEventSubscription(
                    id: id,
                    topics: Set(topics).intersection(
                        BridgeEventTopic.all),
                    clientPubKeyB64: pub,
                    seq: (d["seq"] as? NSNumber)?
                        .intValue ?? 0,
                    createdAtMs: created,
                    owner: (d["owner"] as? String)
                        ?? "ai")
        }
    }

    private func save() {
        let arr: [[String: Any]] =
            subscriptions.values.map {
                [
                    "id": $0.id,
                    "topics": Array($0.topics),
                    "clientPubKeyB64":
                        $0.clientPubKeyB64,
                    "seq": $0.seq,
                    "createdAtMs": $0.createdAtMs,
                    "owner": $0.owner,
                ]
            }
        if let data = try? JSONSerialization
            .data(withJSONObject: arr) {
            UserDefaults.standard.set(
                data, forKey: "bridgeEventSubs")
        }
    }

    static func nowMs() -> Int64 {
        Int64(Date().timeIntervalSince1970 * 1000)
    }

    // ── 工具面 ──

    func subscribe(
        args: [String: Any], owner: String = "ai"
    ) -> Result<[String: Any], BridgeToolError> {
        let topics = Set(
            (args["topics"] as? [Any])?
                .compactMap { $0 as? String } ?? [])
        guard !topics.isEmpty,
              topics.isSubset(of: BridgeEventTopic.all)
        else {
            return .failure(.invalidParams(
                "topics must be a non-empty subset "
                + "of notes.changed/editor.state"
                + "/diag.stream"))
        }
        // 维护层主题门：diag.stream 含隐私面，
        // 未授 ops 一律拒（不静默降级剔主题）。
        if !topics.intersection(
                BridgeEventTopic.opsTopics).isEmpty,
           !(coordinator?.scopes.contains("ops")
                ?? false) {
            return .failure(BridgeToolError(
                code: "scope_denied",
                message: "diag.stream requires "
                    + "ops scope"))
        }
        guard let pubB64 = args["clientPubKeyB64"]
                as? String,
              let pubData = Data(
                base64Encoded: pubB64),
              (try? P256.KeyAgreement.PublicKey(
                x963Representation: pubData)) != nil
        else {
            return .failure(.invalidParams(
                "clientPubKeyB64 must be a P-256 "
                + "X9.63 public key"))
        }
        // 同 owner 同公钥同主题集重订阅 = 幂等
        // 回既有订阅（客户端重连恢复不堆积）；
        // 跨 owner 同公钥另建订阅不串 owner。
        if let existing = subscriptions.values
            .first(where: {
                $0.owner == owner
                    && $0.clientPubKeyB64 == pubB64
                    && $0.topics == topics
            }) {
            return .success(payload(existing))
        }
        guard subscriptions.count
                < Self.maxSubscriptions
        else {
            return .failure(BridgeToolError(
                code: "subscription_limit",
                message: "too many event "
                    + "subscriptions (max "
                    + "\(Self.maxSubscriptions))"))
        }
        let sub = BridgeEventSubscription(
            id: UUID().uuidString,
            topics: topics,
            clientPubKeyB64: pubB64,
            seq: 0, createdAtMs: Self.nowMs(),
            owner: owner)
        subscriptions[sub.id] = sub
        save()
        DiagLog.shared.log(.info,
            "BRIDGE event subscribe id=\(sub.id) "
            + "topics=\(topics.sorted().joined(separator: ",")) "
            + "src=bridge-events")
        return .success(payload(sub))
    }

    func unsubscribe(
        args: [String: Any], owner: String = "ai"
    ) -> Result<[String: Any], BridgeToolError> {
        guard let id = args["subscriptionId"]
                as? String, !id.isEmpty
        else {
            return .failure(.invalidParams(
                "subscriptionId required"))
        }
        // owner 强制核（一期⑥）：他人订阅
        // 不可退（含 diag 主题订阅），记行。
        if let existing = subscriptions[id],
           existing.owner != owner {
            DiagLog.shared.log(.warn,
                "BRIDGE event unsubscribe_refused "
                + "id=\(id) owner=\(existing.owner) "
                + "caller=\(owner) "
                + "src=bridge-events")
            return .failure(BridgeToolError(
                code: "scope_denied",
                message: "subscription not owned "
                    + "by caller"))
        }
        let existed =
            subscriptions.removeValue(forKey: id)
                != nil
        queue.removeValue(forKey: id)
        droppedLocal.removeValue(forKey: id)
        save()
        if existed {
            sendControl([
                "moment.control": "event_purge",
                "subscriptionId": id,
            ])
            DiagLog.shared.log(.info,
                "BRIDGE event unsubscribe id=\(id) "
                + "src=bridge-events")
        }
        return .success([
            "subscriptionId": id,
            "removed": existed,
        ])
    }

    private func payload(
        _ sub: BridgeEventSubscription
    ) -> [String: Any] {
        [
            "subscriptionId": sub.id,
            "topics": Array(sub.topics).sorted(),
            "nextSeq": sub.seq,
            "epoch": coordinator?.bootSessionId
                ?? "",
            "pollTool": "events_poll",
            "queueCap": Self.queueCap,
        ]
    }

    /// 吊销收口：清全部订阅与队列（中继缓冲随
    /// 配对吊销不可达，本地不留客户端公钥）。
    func clearAll() {
        subscriptions = [:]
        queue = [:]
        droppedLocal = [:]
        save()
    }

    // ── 事件源接线 ──

    func attach(library: Library,
                coordinator: BridgeCoordinator) {
        self.library = library
        self.coordinator = coordinator
        guard !attached else { return }
        attached = true
        snapshot = Self.signatures(library.memos)
        // 笔记变更：memos 发布者去抖 500ms 后差
        // 分（同篇连改合并为一件，背压第一道）。
        memosCancellable = library.$memos
            .dropFirst()
            .sink { [weak self] _ in
                self?.scheduleDiff()
            }
        // 编辑器状态：在席注册表变更发布单点经
        // 等待者面订阅（恒回 false 不注销）。
        _ = EditorSeatRegistry.shared
            .addSeatWaiter { [weak self] in
                self?.editorSeatChanged()
                return false
            }
        lastEditorMemoId =
            EditorSeatRegistry.shared.currentMemoId
        // 诊断联动：DiagLog 入环钩子（叶子闭包，
        // 见 MomentDiag onEntry 注）。
        DiagLog.shared.onEntry = { [weak self] e in
            self?.ingestDiag(e)
        }
    }

    /// 诊断入环：trace 流水不入；中枢自身行
    /// （src=bridge-events）过滤防反馈环；文本
    /// 截 300 字防巨行。去抖 2s 聚合发一件。
    private func ingestDiag(_ e: DiagEntry) {
        guard e.level != DiagLevel.trace.rawValue,
              !e.text.contains("src=bridge-events")
        else { return }
        if e.level == DiagLevel.warn.rawValue {
            diagWarnTotal += 1
        } else if e.level
                == DiagLevel.error.rawValue {
            diagErrorTotal += 1
        }
        diagRing.append([
            "ts": e.ts, "level": e.level,
            "text": String(e.text.prefix(300)),
        ])
        if diagRing.count > Self.diagRingCap {
            let drop = diagRing.count
                - Self.diagRingCap
            diagRing.removeFirst(drop)
            diagDropped += drop
            diagPending = max(0, diagPending - drop)
        }
        diagPending += 1
        guard subscriptions.values.contains(
            where: {
                $0.topics.contains(
                    BridgeEventTopic.diagStream)
            }) else { return }
        diagWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.flushDiag()
        }
        diagWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2, execute: work)
    }

    /// BGAppRefresh 唤醒窗即刻冲发（兜底补读
    /// 面）：取消去抖待发、聚合环待发批次与事
    /// 件队列同拍冲中继，窗内不留尾。
    func flushDiagNow() {
        diagWork?.cancel()
        diagWork = nil
        flushDiag()
        flush()
    }

    private func flushDiag() {
        guard diagPending > 0 else { return }
        let batch = Array(
            diagRing.suffix(diagPending))
        diagPending = 0
        emit([
            "topic": BridgeEventTopic.diagStream,
            "kind": "batch",
            "entries": batch,
            "anomalyCounts": [
                "warn": diagWarnTotal,
                "error": diagErrorTotal,
            ],
            "droppedDiag": diagDropped,
            "ringCap": Self.diagRingCap,
        ])
    }

    /// 插件本地面快照（diag_stream_snapshot，
    /// ops 层分发器门控）：同一聚合环最近条目
    /// + 异常计数 + 丢弃账，报告上下文由插件
    /// 另取 bridge_status/app_state 拼装。
    func diagSnapshot(
        args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        // diag 核 ops 纵深（一期⑥）：分发器
        // ops 门外 hub 层再核当前配对 scope。
        guard coordinator?.scopes
                .contains("ops") ?? false else {
            return .failure(BridgeToolError(
                code: "scope_denied",
                message: "diag_stream_snapshot "
                    + "requires ops scope"))
        }
        let limit = min(200, max(1,
            (args["limit"] as? NSNumber)?
                .intValue ?? 100))
        return .success([
            "entries": Array(diagRing.suffix(limit)),
            "ringCount": diagRing.count,
            "ringCap": Self.diagRingCap,
            "anomalyCounts": [
                "warn": diagWarnTotal,
                "error": diagErrorTotal,
            ],
            "droppedDiag": diagDropped,
        ])
    }

    private static func signatures(
        _ memos: [MemoItem]
    ) -> [String: String] {
        var out: [String: String] = [:]
        for m in memos {
            out[m.id] = "\(m.updatedAt)|"
                + "\(m.deletedAtMs ?? 0)|"
                + "\(m.blocks.count)|\(m.title)"
        }
        return out
    }

    private func scheduleDiff() {
        diffWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.diffNotes()
        }
        diffWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.5, execute: work)
    }

    private func diffNotes() {
        guard let library else { return }
        let now = Self.signatures(library.memos)
        let byId = Dictionary(
            uniqueKeysWithValues: library.memos
                .map { ($0.id, $0) })
        var events: [[String: Any]] = []
        for (id, sig) in now where snapshot[id] != sig {
            let kind = snapshot[id] == nil
                ? "created" : "updated"
            var e: [String: Any] = [
                "topic": BridgeEventTopic.notesChanged,
                "kind": kind, "memoId": id,
            ]
            if let m = byId[id] {
                e["updatedAt"] = m.updatedAt
                if let d = m.deletedAtMs {
                    e["deletedAt"] = d
                    e["kind"] = "trashed"
                }
            }
            events.append(e)
        }
        for id in snapshot.keys where now[id] == nil {
            events.append([
                "topic": BridgeEventTopic.notesChanged,
                "kind": "removed", "memoId": id,
            ])
        }
        snapshot = now
        for e in events {
            emit(e)
            // 触发事件源：notes.changed 差分
            // 同步喂调度器（自激环抑制在调度
            // 器认自身写入登记）。
            if let memoId = e["memoId"]
                as? String {
                BridgePluginTriggerScheduler.shared
                    .onNotesChanged(
                        memoId: memoId,
                        changeKind: e["kind"]
                            as? String ?? "updated")
            }
        }
    }

    private func editorSeatChanged() {
        let current =
            EditorSeatRegistry.shared.currentMemoId
        guard current != lastEditorMemoId else {
            return
        }
        lastEditorMemoId = current
        var e: [String: Any] = [
            "topic": BridgeEventTopic.editorState,
            "kind": current == nil
                ? "closed" : "opened",
        ]
        if let current { e["memoId"] = current }
        emit(e)
    }

    // ── 封帧与发送 ──

    private func emit(_ event: [String: Any]) {
        guard let coordinator,
              coordinator.enabled,
              coordinator.isPaired,
              let topic = event["topic"] as? String
        else { return }
        for sub in subscriptions.values
        where sub.topics.contains(topic) {
            var s = sub
            s.seq += 1
            subscriptions[s.id] = s
            var payload = event
            payload["seq"] = s.seq
            payload["ts"] = Self.nowMs()
            payload["epoch"] =
                coordinator.bootSessionId
            if (droppedLocal[s.id] ?? 0) > 0 {
                payload["droppedBefore"] =
                    droppedLocal[s.id]
                droppedLocal[s.id] = 0
            }
            guard let sealed = seal(
                payload: payload, sub: s,
                pairingId: coordinator.pairingId
                    ?? ""),
                  let text = BridgeJSON.stringify([
                    "moment.control": "event",
                    "subscriptionId": s.id,
                    "seq": s.seq,
                    "sealed": sealed,
                  ])
            else { continue }
            enqueue(text, subId: s.id)
        }
        save()
        flush()
    }

    private func enqueue(_ text: String,
                         subId: String) {
        var q = queue[subId] ?? []
        q.append(text)
        if q.count > Self.queueCap {
            let drop = q.count - Self.queueCap
            q.removeFirst(drop)
            droppedLocal[subId, default: 0] += drop
            DiagLog.shared.log(.warn,
                "BRIDGE event queue drop n=\(drop) "
                + "sub=\(subId) src=bridge-events")
        }
        queue[subId] = q
    }

    /// welcome 后与每次产事件时冲队列；未连接
    /// 留队（断线重连口径），发送失败留队重试。
    func flush() {
        guard let coordinator,
              coordinator.linkState == "connected"
        else { return }
        for (subId, frames) in queue {
            var sent = 0
            for text in frames {
                if coordinator.transport.send(text) {
                    sent += 1
                } else { break }
            }
            queue[subId] =
                Array(frames.dropFirst(sent))
        }
    }

    private func sendControl(
        _ obj: [String: Any]) {
        guard let coordinator,
              let text = BridgeJSON.stringify(obj)
        else { return }
        _ = coordinator.transport.send(text)
    }

    /// 事件封帧：临时密钥 ECDH 客户端公钥，
    /// relay 只见密文（口径见文件头）。
    private func seal(
        payload: [String: Any],
        sub: BridgeEventSubscription,
        pairingId: String
    ) -> [String: Any]? {
        guard let pubData = Data(
                base64Encoded: sub.clientPubKeyB64),
              let pub = try? P256.KeyAgreement
                .PublicKey(x963Representation: pubData)
        else { return nil }
        let ephemeral = P256.KeyAgreement.PrivateKey()
        guard let shared = try? ephemeral
                .sharedSecretFromKeyAgreement(with: pub)
        else { return nil }
        let salt = SHA256.hash(
            data: Data(pairingId.utf8))
        let key = shared.hkdfDerivedSymmetricKey(
            using: SHA256.self,
            salt: Data(salt),
            sharedInfo: Data(
                "moment-bridge-event-v1".utf8),
            outputByteCount: 32)
        let aad = Data(
            ("moment-event-v1|\(sub.id)|"
             + pairingId).utf8)
        guard let plain = BridgeCanonical.data(payload),
              let box = try? AES.GCM.seal(
                plain, using: key,
                authenticating: aad)
        else { return nil }
        var ct = Data(box.ciphertext)
        ct.append(box.tag)
        return [
            "v": 1,
            "epk": ephemeral.publicKey
                .x963Representation
                .base64EncodedString(),
            "nonce": Data(box.nonce)
                .base64EncodedString(),
            "ct": ct.base64EncodedString(),
        ]
    }
}

// ── 帧超限回码（宿主 API 一期契约；自
// MomentBridge.swift 拆出守单文件 1000 行
// 上限）：入帧超限能取 id 时同 id 小错误帧
// 回代、出帧超限不静默丢。
extension BridgeCoordinator {
    func rejectOversizeFrame(_ text: String) -> Bool {
        guard text.utf8.count
            > BridgeProto.maxFrameBytes
        else { return false }
        DiagLog.shared.log(.warn,
            "BRIDGE frame_too_large inbound bytes="
            + "\(text.utf8.count) src=bridge-frame")
        let head = String(text.prefix(4096))
        if let r = head.range(
            of: "\"id\"\\s*:\\s*\"([^\"]+)\"",
            options: .regularExpression) {
            let frag = String(head[r])
            if let q1 = frag.lastIndex(of: "\""),
               let q0 = frag[..<q1]
                .lastIndex(of: "\"") {
                let fid = String(
                    frag[frag.index(after: q0)..<q1])
                sendFrameError(id: fid)
            }
        }
        return true
    }

    func sendFrameError(id: String) {
        let resp: [String: Any] = [
            "jsonrpc": "2.0", "id": id,
            "error": [
                "code": -32000,
                "message": "frame exceeds "
                    + "\(BridgeProto.maxFrameBytes) bytes",
                "data": ["code": "frame_too_large"],
            ],
        ]
        if let text = BridgeJSON.stringify(resp) {
            _ = transport.send(text)
        }
    }

    func sendResponseFrame(_ text: String, id: Any) {
        if text.utf8.count
            > BridgeProto.maxFrameBytes {
            DiagLog.shared.log(.warn,
                "BRIDGE frame_too_large "
                + "outbound bytes="
                + "\(text.utf8.count) "
                + "src=bridge-frame")
            if let fid = id as? String {
                sendFrameError(id: fid)
            }
        } else {
            _ = transport.send(text)
        }
    }
}

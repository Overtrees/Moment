// MomentBridgeWriteSupport.swift：MCP 桥写安全底座（自 MomentBridgeTools.swift 拆分）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentBridgeTools.swift 迁出，分发器留在原文件。
import Foundation


// ── 写安全底座：快照 + 幂等 + 操作流水（M2）──
// 方案 §9.3 的落点（原规划独立文件 MomentBridge
// Snapshots.swift；本轮并行边界只许动桥六文件，
// 先并入本文件，拆分随主线组版批处理，见
// impl_bridge_m2.md）。

final class BridgeWriteSupport {
    static let shared = BridgeWriteSupport()

    /// 幂等回放表（宿主 API 一期④）：键绑
    /// 来源+工具名+idempotencyKey（sha256
    /// 命名空间，跨工具/跨来源同 key 不串
    /// 回放不误冲突），值绑参数哈希（同键
    /// 异参回 conflict）；落盘
    /// idempotency.json，上限 200 条、7 天
    /// 过期滚动清理，重启后同键重试仍回放。
    private var replayStore: [String: (
        hash: String, result: [String: Any],
        atMs: Int64)] = [:]
    private var replayLoaded = false
    static let replayCap = 200
    static let replayTTLms: Int64 =
        7 * 86_400_000

    static func replayBoundKey(
        tool: String, source: String,
        key: String) -> String {
        BridgeHash.sha256Hex(Data(
            (source + "\n" + tool + "\n" + key)
                .utf8))
    }

    private var replayPath: String {
        snapshotsDir + "/idempotency.json"
    }

    private func loadReplayIfNeeded() {
        guard !replayLoaded else { return }
        replayLoaded = true
        guard let data = try? Data(contentsOf:
                URL(fileURLWithPath: replayPath)),
              let obj = try? JSONSerialization
                .jsonObject(with: data)
                as? [String: Any],
              let arr = obj["entries"]
                as? [[String: Any]]
        else { return }
        let cutoff = Library.epochMs()
            - Self.replayTTLms
        for e in arr {
            guard let k = e["k"] as? String,
                  let h = e["h"] as? String,
                  let r = e["r"] as? [String: Any],
                  let at = (e["at"] as? NSNumber)?
                      .int64Value,
                  at >= cutoff
            else { continue }
            replayStore[k] = (h, r, at)
        }
        pruneReplay()
    }

    private func pruneReplay() {
        let cutoff = Library.epochMs()
            - Self.replayTTLms
        replayStore = replayStore.filter {
            $0.value.atMs >= cutoff
        }
        if replayStore.count > Self.replayCap {
            let sorted = replayStore.sorted {
                $0.value.atMs < $1.value.atMs
            }
            for (k, _) in sorted.prefix(
                replayStore.count - Self.replayCap) {
                replayStore.removeValue(forKey: k)
            }
        }
    }

    private func saveReplay() {
        pruneReplay()
        let obj: [String: Any] = [
            "entries": replayStore.map {
                [
                    "k": $0.key,
                    "h": $0.value.hash,
                    "r": $0.value.result,
                    "at": $0.value.atMs,
                ] as [String: Any]
            },
        ]
        if let data = BridgeCanonical.data(obj) {
            try? data.write(
                to: URL(fileURLWithPath: replayPath),
                options: .atomic)
        }
    }
    /// 写会话快照复用（会话 = 同一 idempotencyKey
    /// 前缀的一批连续调用，方案 §9.3 触发点口径）。
    private var sessionSnapshots: [String: String] = [:]

    enum Replay {
        case hit([String: Any])
        case conflict
        case miss
    }

    func replay(
        tool: String, source: String,
        key: String, hash: String) -> Replay {
        loadReplayIfNeeded()
        let bound = Self.replayBoundKey(
            tool: tool, source: source, key: key)
        guard let rec = replayStore[bound] else {
            return .miss
        }
        return rec.hash == hash
            ? .hit(rec.result) : .conflict
    }

    /// 快照目录：Application Support/bridge-
    /// snapshots/（与资料库同域、独立目录，不进
    /// 用户备份 ZIP、不进 Diag 域）。
    var snapshotsDir: String {
        let base = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask)[0]
        let d = base.appendingPathComponent(
            "bridge-snapshots").path
        try? FileManager.default.createDirectory(
            atPath: d, withIntermediateDirectories: true)
        return d
    }

    /// 写前快照：以只读 FFI 句柄直调 exportBackup
    /// （存储层导出是纯读查询 + 写 zip 文件，不触
    /// 碰库写面；与在席写句柄并存安全）——不走
    /// Library.exportZip，不更新 lastExportTs、
    /// 不记备份操作记录，不污染用户备份新鲜度口
    /// 径（方案 §9.3）。失败回 snapshot_failed，
    /// 调用方必须中止写。
    func takeSnapshot(
        library: Library, reason: String
    ) -> Result<String, BridgeToolError> {
        guard library.isDbOpen else {
            return .failure(.libraryUnavailable)
        }
        let dir = snapshotsDir
        let id = "snap-\(Library.epochMs())-"
            + String(UUID().uuidString.prefix(6))
                .lowercased()
        let path = dir + "/" + id + ".zip"
        // 清单计数口径（四方同源，fix_snapshot_zip_
        // domain）：memoCount 以自产 zip 的实测条目
        // 数为准——导出后立即以同一只读句柄走
        // validate 回读计数入册，清单 ≡ zip 由构造
        // 恒等。旧口径取应用镜像（library.memos）
        // 过滤计数：镜像与 DB 分叉时（备忘已从镜
        // 像删除、DB 行尚在）清单 count 与 zip 条
        // 目必然对不上，恢复 verify 的计数格随之
        // 必红、多出的行在恢复后成孤儿（0.9.67 桥
        // 自办 drill 步 5 实证）。preHash 仍走 FFI
        // 规范域（与恢复 verify 同面）。回读失败
        // 即整份快照失败——清单不可信的快照不入
        // 册，不留半成品。
        let zipMemoCount: Int
        do {
            let ro = try MomentLibrary.openReadonly(
                path: library.storeDir + "/moment.db")
            try ro.exportBackup(zipPath: path)
            let stats = try ro.validateBackup(
                zipPath: path)
            guard let n = Self.parseValidateCount(
                stats, key: "memos") else {
                throw BridgeToolError(
                    code: "snapshot_failed",
                    message: "snapshot validate "
                        + "returned no memo count: "
                        + stats)
            }
            zipMemoCount = n
        } catch let e as BridgeToolError {
            DiagLog.shared.log(.error,
                "BRIDGE snapshot failed reason=\(reason) "
                + "err=\(e.message) src=bridge")
            return .failure(e)
        } catch {
            DiagLog.shared.log(.error,
                "BRIDGE snapshot failed reason=\(reason) "
                + "err=\(error) src=bridge")
            return .failure(BridgeToolError(
                code: "snapshot_failed",
                message: "pre-write snapshot failed: "
                    + "\(error)"))
        }
        var bytes: Int64 = -1
        if let attrs = try? FileManager.default
            .attributesOfItem(atPath: path),
           let size = attrs[.size] as? NSNumber {
            bytes = size.int64Value
        }
        appendManifest(id: id, reason: reason,
                       library: library, bytes: bytes,
                       memoCount: zipMemoCount)
        pruneSnapshots()
        DiagLog.shared.log(.info,
            "BRIDGE snapshot id=\(id) reason=\(reason) "
            + "bytes=\(bytes)")
        return .success(id)
    }

    /// 快照 zip 实测条目数（四方对账的 zip 面读
    /// 数，fix_snapshot_zip_domain）：以只读句柄
    /// 走 validate 回读指定快照 zip 的 memos 计
    /// 数。场景以此与清单 memoCount（入册时同法
    /// 测自产 zip 而得）对照——zip ≡ 清单的运行
    /// 对账格；任一环失败回 nil（调用方判红，不
    /// 猜数）。
    func snapshotZipMemoCount(
        library: Library, id: String) -> Int? {
        guard let record = snapshotRecord(id: id),
              let ro = try? MomentLibrary.openReadonly(
                path: library.storeDir + "/moment.db"),
              let stats = try? ro.validateBackup(
                zipPath: record.path)
        else { return nil }
        return Self.parseValidateCount(
            stats, key: "memos")
    }

    /// 会话级快照：同前缀只在首个写操作前生成一
    /// 份；force 时（如永久删除）每次强制新生成。
    func ensureSnapshot(
        library: Library, args: [String: Any],
        reason: String, force: Bool
    ) -> Result<String, BridgeToolError> {
        if !force,
           let key = args["idempotencyKey"] as? String,
           !key.isEmpty {
            let prefix = String(key.split(
                separator: ":", maxSplits: 1).first
                ?? Substring(key))
            if let existing = sessionSnapshots[prefix] {
                return .success(existing)
            }
            let r = takeSnapshot(
                library: library, reason: reason)
            if case .success(let id) = r {
                sessionSnapshots[prefix] = id
            }
            return r
        }
        return takeSnapshot(library: library,
                            reason: reason)
    }

    private struct SnapshotEntry {
        var id: String
        var atMs: Int64
        var reason: String
        var preHash: String
        var memoCount: Int
        var bytes: Int64
    }

    private var manifestPath: String {
        snapshotsDir + "/manifest.json"
    }

    private func loadManifest() -> [SnapshotEntry] {
        guard let data = try? Data(contentsOf:
                URL(fileURLWithPath: manifestPath)),
              let obj = try? JSONSerialization
                .jsonObject(with: data)
                as? [String: Any],
              let arr = obj["snapshots"]
                as? [[String: Any]]
        else { return [] }
        return arr.map {
            SnapshotEntry(
                id: $0["id"] as? String ?? "",
                atMs: ($0["atMs"] as? NSNumber)?
                    .int64Value ?? 0,
                reason: $0["reason"] as? String ?? "",
                preHash: $0["preHash"] as? String ?? "",
                memoCount: ($0["memoCount"]
                    as? NSNumber)?.intValue ?? 0,
                bytes: ($0["bytes"] as? NSNumber)?
                    .int64Value ?? 0)
        }
    }

    private func saveManifest(_ entries: [SnapshotEntry]) {
        let obj: [String: Any] = ["snapshots": entries
            .map {
                [
                    "id": $0.id, "atMs": $0.atMs,
                    "reason": $0.reason,
                    "preHash": $0.preHash,
                    "memoCount": $0.memoCount,
                    "bytes": $0.bytes,
                ] as [String: Any]
            }]
        if let data = try? JSONSerialization.data(
            withJSONObject: obj) {
            try? data.write(
                to: URL(fileURLWithPath: manifestPath),
                options: .atomic)
        }
    }

    /// validate 统计行（`memos=N attachments=M`）
    /// 逐键解析；键缺失或值非数回 nil（调用方按
    /// 快照失败处置，不猜数）。
    static func parseValidateCount(
        _ stats: String, key: String) -> Int? {
        for part in stats.split(separator: " ") {
            let kv = part.split(
                separator: "=", maxSplits: 1)
            if kv.count == 2, String(kv[0]) == key {
                return Int(String(kv[1]))
            }
        }
        return nil
    }

    private func appendManifest(
        id: String, reason: String,
        library: Library, bytes: Int64,
        memoCount: Int) {
        var entries = loadManifest()
        entries.append(SnapshotEntry(
            id: id, atMs: Library.epochMs(),
            reason: reason,
            preHash: library.libraryHash(),
            memoCount: memoCount,
            bytes: bytes))
        saveManifest(entries)
    }

    /// 保留策略：最近 10 份且不超过 7 天，超限删
    /// 旧（zip + 清单条目）并记 Diag。
    private func pruneSnapshots() {
        var entries = loadManifest()
        let cutoff = Library.epochMs() - 7 * 86_400_000
        var kept: [SnapshotEntry] = []
        var dropped: [SnapshotEntry] = []
        let sorted = entries.sorted {
            $0.atMs > $1.atMs
        }
        for (i, e) in sorted.enumerated() {
            if i < 10 && e.atMs >= cutoff {
                kept.append(e)
            } else {
                dropped.append(e)
            }
        }
        if !dropped.isEmpty {
            for e in dropped {
                try? FileManager.default.removeItem(
                    atPath: snapshotsDir + "/" + e.id
                        + ".zip")
                DiagLog.shared.log(.info,
                    "BRIDGE snapshot pruned id=\(e.id)")
            }
            entries = kept.sorted { $0.atMs < $1.atMs }
            saveManifest(entries)
        }
        // 无清单 zip 面（用户 2026-12-01 裁，
        // [206] 补）：铸造中途被杀的快照 zip
        // 不入清单、上方清单面 prune 看不见
        // 它，会永久滞留——按文件 mtime 超
        // 7 天清，与清单面同链同点（本函数
        // 即铸造后与后台任务两触发面共用
        // 点）。分工：本面只管清单外 zip，
        // 清单内快照一律不碰（留存仍归上
        // 方清单面）；只删 zip 本体，不动
        // 清单与任何注册表数据。
        let orphan = Self.sweepUnlistedSnapshotZips(
            dir: snapshotsDir,
            listedIds: Set(entries.map { $0.id }),
            cutoffMs: cutoff) { line in
            DiagLog.shared.log(.info, line)
        }
        if orphan.n > 0 {
            DiagLog.shared.log(.info,
                "BRIDGE snapshot orphan sweep "
                + "n=\(orphan.n) "
                + "freed=\(orphan.freed)")
        }
    }

    /// 无清单 zip 清扫核（纯 Foundation 实
    /// 现，verify [206] OR206-7 抽段以宿主
    /// swiftc 编译实跑三态断言——本函数不
    /// 得引用 DiagLog/Library 等应用面符
    /// 号，记行经 log 闭包出）：目录内
    /// `.zip` 文件名（去后缀）不在 listedIds
    /// 内者为无清单 zip；mtime 早于
    /// cutoffMs（即超 7 天）才删，mtime
    /// ≤7 天一律保留（可能刚铸造未及登
    /// 记）；属性读不到者保留（判不准不
    /// 删）；删除逐个经 log 记行（文件名
    /// +mtime+字节）；非 zip 文件一律不
    /// 碰。回（删除数，回收字节）。
    static func sweepUnlistedSnapshotZips(
        dir: String, listedIds: Set<String>,
        cutoffMs: Int64,
        log: (String) -> Void
    ) -> (n: Int, freed: Int64) {
        let fm = FileManager.default
        guard let names = try? fm
            .contentsOfDirectory(atPath: dir)
        else { return (0, 0) }
        var n = 0
        var freed: Int64 = 0
        for name in names.sorted()
        where name.hasSuffix(".zip") {
            let stem = String(name.dropLast(4))
            if listedIds.contains(stem) {
                continue
            }
            let path = dir + "/" + name
            guard let attrs = try? fm
                    .attributesOfItem(atPath: path),
                  let mdate = attrs[.modificationDate]
                    as? Date
            else { continue }
            let mtimeMs = Int64(
                mdate.timeIntervalSince1970 * 1000)
            if mtimeMs >= cutoffMs { continue }
            let bytes = (attrs[.size] as? NSNumber)?
                .int64Value ?? -1
            do {
                try fm.removeItem(atPath: path)
            } catch {
                log("BRIDGE snapshot orphan prune "
                    + "failed name=\(name) "
                    + "err=\(error)")
                continue
            }
            n += 1
            freed += max(bytes, 0)
            log("BRIDGE snapshot orphan pruned "
                + "name=\(name) mtime=\(mtimeMs) "
                + "bytes=\(bytes)")
        }
        return (n, freed)
    }

    /// BGProcessingTask 消费点（权限批矩阵 #21）：
    /// 后台任务里按同一保留策略清理快照。
    func pruneForBackground() {
        pruneSnapshots()
    }

    /// 快照查册（M3 恢复工具的唯一查册点）：清
    /// 单条目与 zip 实体都在才回记录，任一缺失
    /// 回 nil（不存在与已被保留策略清掉的过期
    /// 快照同归 nil，调用方回 snapshot_not_
    /// found）。preHash/memoCount 为快照生成时
    /// 的清单对账值（恢复后 verifyStore 对账的
    /// 期望侧，口径见 appendManifest）。
    func snapshotRecord(id: String)
        -> (preHash: String, memoCount: Int,
            bytes: Int64, path: String)? {
        guard let entry = loadManifest().first(
            where: { $0.id == id }) else {
            return nil
        }
        let path = snapshotsDir + "/" + id + ".zip"
        guard FileManager.default.fileExists(
            atPath: path) else { return nil }
        return (entry.preHash, entry.memoCount,
                entry.bytes, path)
    }

    /// 快照清单读面（2026-12-28 缺口补齐
    /// backup_snapshots_list）：manifest 单
    /// 源现读、新→旧序，zip 实体在位标记
    /// 逐项如实（清单在而 zip 被清者
    /// restorable=false，恢复面同判
    /// snapshot_not_found，不虚报可恢复）。
    func snapshotList() -> [[String: Any]] {
        loadManifest()
            .sorted { $0.atMs > $1.atMs }
            .map { e in
                let exists = FileManager.default
                    .fileExists(
                        atPath: snapshotsDir + "/"
                            + e.id + ".zip")
                return [
                    "id": e.id,
                    "snapshotId": e.id,
                    "atMs": e.atMs,
                    "reason": e.reason,
                    "memoCount": e.memoCount,
                    "bytes": e.bytes,
                    "libraryHash": e.preHash,
                    "restorable": exists,
                ] as [String: Any]
            }
    }

    /// 写完成收口：幂等结果登记 + 操作流水追加
    /// （只记元数据，不记正文/参数全文）+ BRIDGE
    /// write 结果行（方案 §9.5 口径）。
    func recordCompletion(
        tool: String, source: String = "ai",
        idemKey: String?,
        idemHash: String, payload: [String: Any]) {
        if let idemKey {
            loadReplayIfNeeded()
            let bound = Self.replayBoundKey(
                tool: tool, source: source,
                key: idemKey)
            replayStore[bound] = (
                hash: idemHash, result: payload,
                atMs: Library.epochMs())
            saveReplay()
        }
        var line: [String: Any] = [
            "ts": Library.epochMs(),
            "tool": tool, "code": "ok",
        ]
        if let idemKey {
            line["keyHash"] = String(BridgeHash
                .sha256Hex(Data(idemKey.utf8))
                .prefix(16))
        }
        if let t = payload["targetId"] as? String {
            line["target"] = t
        }
        if let p = payload["preDocHash"] as? String {
            line["pre"] = String(p.prefix(12))
        }
        if let p = payload["postDocHash"] as? String {
            line["post"] = String(p.prefix(12))
        }
        if let s = payload["snapshotId"] as? String {
            line["snap"] = s
        }
        if let text = BridgeJSON.stringify(line) {
            let path = snapshotsDir
                + "/operations.jsonl"
            let data = Data((text + "\n").utf8)
            if let fh = FileHandle(
                forWritingAtPath: path) {
                defer { try? fh.close() }
                _ = try? fh.seekToEnd()
                try? fh.write(contentsOf: data)
            } else {
                try? data.write(
                    to: URL(fileURLWithPath: path))
            }
        }
        if let target = payload["targetId"] as? String {
            let pre = (payload["preDocHash"]
                as? String).map {
                    String($0.prefix(12)) } ?? "-"
            let post = (payload["postDocHash"]
                as? String).map {
                    String($0.prefix(12)) } ?? "-"
            let snap = payload["snapshotId"]
                as? String ?? "-"
            DiagLog.shared.log(.info,
                "BRIDGE write tool=\(tool) "
                + "target=\(target) pre=\(pre) "
                + "post=\(post) snap=\(snap)")
        }
    }
}

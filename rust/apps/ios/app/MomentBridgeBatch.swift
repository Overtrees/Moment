// ── Moment 扩展批量事务（阶段三）──
// notes_batch：多操作一事务、全成全败。受理面
// 限正文/结构写六件（notes_create 与块四件 +
// editor_delete_block/editor_move_block）；含删
// 块的批经分发器两段提交（dryRun 令牌绑全参
// 数哈希，与单工具同管线合流）。原子性三层：
// ①受理前结构校验（工具白名单/参数形/块规格/
// 目标在册）；②强制快照先行；③执行中任一失
// 败整批回滚（已改篇按批前 raw 还原 persist、
// 已建篇软删+真删出库），回 batch_rolled_back
// 点名失败 op 序。批内 expectedDocHash 可省
// （以执行时演进哈希填充，批级原子性+快照替
// 代逐 op 乐观并发）；显式给出则逐 op 校验。
// 批级 idempotencyKey 必填，op 键派生
// "<batchKey>:<index>" 入幂等/快照会话账。

import Foundation

enum BridgeBatchTools {
    static let allowedOps: Set<String> = [
        "notes_create",
        "editor_insert_block",
        "editor_update_block",
        "editor_set_block_type",
        "editor_delete_block",
        "editor_move_block",
    ]
    static let maxOps = 50

    /// 批是否含破坏性 op（分发器两段提交判据）。
    static func containsDestructive(
        _ args: [String: Any]) -> Bool {
        let ops = args["ops"] as? [[String: Any]]
            ?? []
        return ops.contains {
            ($0["tool"] as? String)
                == "editor_delete_block"
        }
    }

    private static func parseOps(
        _ args: [String: Any]
    ) -> Result<[(tool: String,
                  args: [String: Any])],
                BridgeToolError> {
        guard let raw = args["ops"]
                as? [[String: Any]],
              !raw.isEmpty, raw.count <= maxOps
        else {
            return .failure(.invalidParams(
                "ops required (1...\(maxOps))"))
        }
        var ops: [(String, [String: Any])] = []
        for (i, op) in raw.enumerated() {
            guard let tool = op["tool"] as? String,
                  allowedOps.contains(tool) else {
                return .failure(.invalidParams(
                    "op \(i) tool not allowed in "
                    + "batch: "
                    + "\(op["tool"] as? String ?? "?")"))
            }
            let a = op["arguments"]
                as? [String: Any] ?? [:]
            // 块规格受理前校验（插块/新建块表）。
            if tool == "editor_insert_block" {
                guard let spec = a["block"]
                        as? [String: Any] else {
                    return .failure(.invalidParams(
                        "op \(i) block required"))
                }
                if case .failure(let e) =
                    BridgeBodyTools.makeNode(spec) {
                    return .failure(e)
                }
            }
            if tool == "notes_create",
               let specs = a["blocks"]
                as? [[String: Any]] {
                for spec in specs {
                    if case .failure(let e) =
                        BridgeBodyTools
                            .makeNode(spec) {
                        return .failure(e)
                    }
                }
            }
            ops.append((tool, a))
        }
        return .success(ops)
    }

    static func runBatch(
        _ args: [String: Any], library: Library,
        declaredTools: Set<String>? = nil
    ) -> Result<[String: Any], BridgeToolError> {
        guard let batchKey = args["idempotencyKey"]
                as? String, !batchKey.isEmpty else {
            return .failure(.invalidParams(
                "idempotencyKey required"))
        }
        // batch 子 op 逐件认声明（一期契约）：
        // 插件只声明 notes_batch 不扩权到子工具；
        // MCP 直调 declaredTools=nil 不适用此门。
        if let declaredTools,
           let rawOps = args["ops"] as? [[String: Any]] {
            for (i, op) in rawOps.enumerated() {
                if let t = op["tool"] as? String,
                   !declaredTools.contains(t) {
                    return .failure(BridgeToolError(
                        code: "scope_denied",
                        message: "batch op \(i) tool "
                            + "not declared: \(t)"))
                }
            }
        }
        let ops: [(tool: String, args: [String: Any])]
        switch parseOps(args) {
        case .success(let v): ops = v
        case .failure(let e): return .failure(e)
        }
        // 目标在册受理校验（notes_create 无目标）。
        var targetIds: [String] = []
        for (i, op) in ops.enumerated()
        where op.tool != "notes_create" {
            guard let mid = op.args["memoId"]
                    as? String, !mid.isEmpty else {
                return .failure(.invalidParams(
                    "op \(i) memoId required"))
            }
            guard BridgeReadTools.allMemos(library)
                .contains(where: { $0.id == mid })
            else {
                return .failure(
                    BridgeWriteTools.memoNotFound(mid))
            }
            if !targetIds.contains(mid) {
                targetIds.append(mid)
            }
        }
        if (args["dryRun"] as? Bool) == true {
            return .success([
                "dryRun": true,
                "opCount": ops.count,
                "tools": ops.map { $0.tool },
                "targetIds": targetIds,
                "destructive":
                    containsDestructive(args),
            ])
        }
        // 批前状态捕获（回滚真值）+ 强制快照。
        var captured: [String: [String: Any]] = [:]
        for mid in targetIds {
            if let item = BridgeReadTools
                .allMemos(library)
                .first(where: { $0.id == mid }) {
                var raw = item.raw
                raw["id"] = item.id
                raw["title"] = item.title
                raw["pinned"] = item.pinned
                raw["createdAt"] = item.createdAt
                raw["updatedAt"] = item.updatedAt
                raw["doc"] = item.blocks.map {
                    $0.flushedNode() }
                captured[mid] = raw
            }
        }
        let snap: String
        switch BridgeWriteSupport.shared
            .ensureSnapshot(
                library: library, args: args,
                reason: "notes_batch", force: true) {
        case .success(let s): snap = s
        case .failure(let e): return .failure(e)
        }
        var createdIds: [String] = []
        var results: [[String: Any]] = []
        for (i, op) in ops.enumerated() {
            var a = op.args
            a["idempotencyKey"] = "\(batchKey):\(i)"
            if op.tool != "notes_create",
               a["expectedDocHash"] == nil,
               let mid = a["memoId"] as? String,
               let cur = BridgeReadTools
                .allMemos(library)
                .first(where: { $0.id == mid }) {
                a["expectedDocHash"] =
                    BridgeDocHash.of(cur) ?? ""
            }
            let r: Result<[String: Any],
                          BridgeToolError>
            switch op.tool {
            case "notes_create":
                r = BridgeBodyTools.createNote(
                    a, library: library)
            case "editor_insert_block":
                r = BridgeBodyTools.insertBlock(
                    a, library: library)
            case "editor_update_block":
                r = BridgeBodyTools.updateBlock(
                    a, library: library)
            case "editor_set_block_type":
                r = BridgeBodyTools.setBlockType(
                    a, library: library)
            case "editor_delete_block":
                r = BridgeWriteTools.deleteBlock(
                    a, library: library)
            default:
                r = BridgeWriteTools.moveBlock(
                    a, library: library)
            }
            switch r {
            case .success(let p):
                if op.tool == "notes_create",
                   let cid = p["targetId"]
                    as? String {
                    createdIds.append(cid)
                }
                results.append(p)
            case .failure(let e):
                rollback(
                    captured: captured,
                    createdIds: createdIds,
                    library: library)
                DiagLog.shared.log(.error,
                    "BRIDGE batch rolled_back "
                    + "op=\(i) tool=\(op.tool) "
                    + "code=\(e.code) src=bridge")
                return .failure(BridgeToolError(
                    code: "batch_rolled_back",
                    message: "op \(i) (\(op.tool)) "
                        + "failed [\(e.code)] "
                        + "\(e.message); whole batch "
                        + "rolled back, snapshot "
                        + snap))
            }
        }
        return .success([
            "targetId": targetIds.first
                ?? createdIds.first ?? "",
            "opCount": ops.count,
            "results": results,
            "createdIds": createdIds,
            "snapshotId": snap,
        ])
    }

    /// 整批回滚：已改篇按批前 raw 还原（persist
    /// 刷新 updatedAt 为回滚时刻，内容逐字回
    /// 复）；已建篇软删后真删出库。回滚自身失
    /// 败只记 Diag（快照在册可人工恢复），不掩
    /// 盖原失败码。
    private static func rollback(
        captured: [String: [String: Any]],
        createdIds: [String], library: Library
    ) {
        for cid in createdIds {
            if let item = library.memos.first(
                where: { $0.id == cid }) {
                library.softRemove(item)
            }
            if library.pendingDeletions[cid] != nil {
                library.commitPendingDeletion(id: cid)
            }
        }
        for (mid, raw) in captured {
            let item = MemoItem(
                id: mid,
                title: raw["title"] as? String ?? "",
                pinned: raw["pinned"] as? Bool
                    ?? false,
                // locked 存储形单源：回滚恢复同
                // makeItem 解析，不靠 raw 计算形，
                // 防 persist 摘键丢锁。
                locked: raw["locked"] as? Bool
                    ?? false,
                createdAt: raw["createdAt"]
                    as? String ?? "",
                updatedAt: raw["updatedAt"]
                    as? String ?? "",
                blocks: (raw["doc"]
                    as? [[String: Any]] ?? [])
                    .map { BlockState(node: $0) },
                raw: raw)
            library.persist(item)
            if library.memos.firstIndex(
                where: { $0.id == mid }) == nil {
                library.memos.append(item)
                library.touchMemos()
            }
        }
    }
}

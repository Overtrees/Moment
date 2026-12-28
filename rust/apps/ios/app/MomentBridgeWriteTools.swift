// MomentBridgeWriteTools.swift：MCP 桥数据/结构写工具（自 MomentBridgeTools.swift 拆分）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentBridgeTools.swift 迁出，分发器留在原文件。
import Foundation

// ── 数据/结构写工具（M2）──
// 删除系走 Library 现行软删/撤销/到期真删同路；
// 块级结构写（删块/移块）走 Library 文档路径：
// 以 flushedNode 规范形重组块序 → Library
// .persist 落盘 → 回读校验。口径注记：目标篇正
// 在编辑器中打开时，编辑器持有独立的块状态副
// 本，其下一次保存会以编辑器态为准覆盖本路径
// 结果——在席检测（memo_busy）已随 U0 地基接
// 线（EditorSeatRegistry，见 BridgeEditorSeat
// .seatedConflict：在席即拒），docHash 守卫 +
// 写后回读仍作第二道保底；U0 定案 impl_uitest
// _u0.md。正文级写（新建/插块/改块/类型转换）
// 阶段三已入册（MomentBridgeBodyTools，强制
// 端到端加密帧）；guardedMemo/persistBlocks
// 放宽 internal 供正文写与批量共用同一守卫链。


enum BridgeWriteTools {

    static func memoNotFound(
        _ id: String) -> BridgeToolError {
        BridgeToolError(code: "memo_not_found",
                        message: "no memo with id \(id)")
    }

    /// doc 守卫三件套：memoId/idempotencyKey/
    /// expectedDocHash 必填校验 + 目标查找 +
    /// 哈希比对（不匹配回 revision_conflict）。
    static func guardedMemo(
        _ args: [String: Any], library: Library
    ) -> Result<(MemoItem, String), BridgeToolError> {
        guard let id = args["memoId"] as? String,
              !id.isEmpty else {
            return .failure(.invalidParams(
                "memoId required"))
        }
        guard let key = args["idempotencyKey"]
                as? String, !key.isEmpty else {
            return .failure(.invalidParams(
                "idempotencyKey required"))
        }
        guard let expected = args["expectedDocHash"]
                as? String, !expected.isEmpty else {
            return .failure(.invalidParams(
                "expectedDocHash required"))
        }
        guard let item = BridgeReadTools.allMemos(
            library).first(where: { $0.id == id })
        else { return .failure(memoNotFound(id)) }
        // 锁定篇桥/插件不可写不可删（note_locked，
        // 与正文读取同门；先于哈希比对，不作
        // docHash 探针）。
        if item.locked {
            return .failure(
                BridgeReadTools.lockedError(id))
        }
        let pre = BridgeDocHash.of(item) ?? ""
        guard expected == pre else {
            return .failure(BridgeToolError(
                code: "revision_conflict",
                message: "expectedDocHash mismatch; "
                    + "re-read with notes_get first"))
        }
        return .success((item, pre))
    }

    static func softDelete(
        _ args: [String: Any], library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        let item: MemoItem
        let pre: String
        switch guardedMemo(args, library: library) {
        case .success(let v): (item, pre) = v
        case .failure(let e): return .failure(e)
        }
        if item.deletedAtMs != nil
            || library.pendingDeletions[item.id] != nil {
            return .failure(.invalidParams(
                "memo already soft-deleted: \(item.id)"))
        }
        // 在席守卫（U1 补齐，主线裁定在席即拒）：
        // 在席篇软删后，编辑器下一次保存会以其
        // 副本整篇 persist 回列表——软删被静默
        // 复活，与块写的覆盖面同型、同守卫。
        if let busy = BridgeEditorSeat.seatedConflict(
            memoId: item.id, library: library,
            purpose: "soft-deleting a memo the "
                + "editor holds") {
            return .failure(busy)
        }
        let snap: String
        switch BridgeWriteSupport.shared.ensureSnapshot(
            library: library, args: args,
            reason: "notes_soft_delete", force: false) {
        case .success(let s): snap = s
        case .failure(let e): return .failure(e)
        }
        library.softRemove(item)
        guard let pending = library
            .pendingDeletions[item.id] else {
            return .failure(BridgeToolError(
                code: "write_outcome_unknown",
                message: "soft delete did not register "
                    + "in the pending set",
                retryable: true))
        }
        return .success([
            "id": item.id, "targetId": item.id,
            "deletedAtMs": pending.atMs,
            // 两态模型（feat_recycle_bin）：软删即
            // 进回收页、无到期——旧「撤销到期时刻」
            // 返回字段随窗语义退役，不再回。
            "snapshotId": snap,
            "preDocHash": pre,
            // 待删态哈希含 deletedAt 键，与 pre 不同
            // （同 deletePermanent 的口径注记）。
            "postDocHash": BridgeDocHash
                .of(pending.item) ?? pre,
        ])
    }

    /// 恢复：回收集内任意一篇（feat_recycle_bin
    /// 核心补齐——旧形态只支持最近一篇、非最近回
    /// 专用「不支持」错误码，该受限形态与错误码
    /// 随核心 restorePendingDeletion 落地一并退
    /// 役）；本体走核心恢复单点，与回收页恢复、
    /// 首页撤销同体。
    static func restoreDeleted(
        _ args: [String: Any], library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        guard let id = args["memoId"] as? String,
              !id.isEmpty else {
            return .failure(.invalidParams(
                "memoId required"))
        }
        guard let key = args["idempotencyKey"]
                as? String, !key.isEmpty else {
            return .failure(.invalidParams(
                "idempotencyKey required"))
        }
        guard let pending = library
            .pendingDeletions[id]
        else { return .failure(memoNotFound(id)) }
        if pending.item.locked {
            return .failure(
                BridgeReadTools.lockedError(id))
        }
        let snap: String
        switch BridgeWriteSupport.shared.ensureSnapshot(
            library: library, args: args,
            reason: "notes_restore_deleted",
            force: false) {
        case .success(let s): snap = s
        case .failure(let e): return .failure(e)
        }
        library.restorePendingDeletion(id: id)
        guard library.pendingDeletions[id] == nil,
              let after = library.memos.first(
                where: { $0.id == id }) else {
            return .failure(BridgeToolError(
                code: "write_outcome_unknown",
                message: "restore did not take effect",
                retryable: true))
        }
        var payload = BridgeReadTools.memoSummary(after)
        payload["targetId"] = id
        payload["snapshotId"] = snap
        payload["postDocHash"] =
            BridgeDocHash.of(after) ?? ""
        return .success(payload)
    }

    /// 永久删除（ops + 两段提交，分发器已验令
    /// 牌）：仅限待删集内备忘；强制单独快照；
    /// 真删走 Library.commitPendingDeletion 同路。
    static func deletePermanent(
        _ args: [String: Any], library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        guard let id = args["memoId"] as? String,
              !id.isEmpty else {
            return .failure(.invalidParams(
                "memoId required"))
        }
        guard let key = args["idempotencyKey"]
                as? String, !key.isEmpty else {
            return .failure(.invalidParams(
                "idempotencyKey required"))
        }
        guard args["confirmMemoId"] as? String == id
        else {
            return .failure(BridgeToolError(
                code: "confirmation_required",
                message: "confirmMemoId must repeat "
                    + "memoId verbatim"))
        }
        guard let pending = library
            .pendingDeletions[id] else {
            if BridgeReadTools.allMemos(library)
                .contains(where: { $0.id == id }) {
                return .failure(.invalidParams(
                    "memo is active; permanent delete "
                    + "only accepts memos already "
                    + "soft-deleted (pending set)"))
            }
            return .failure(memoNotFound(id))
        }
        if pending.item.locked {
            return .failure(
                BridgeReadTools.lockedError(id))
        }
        // 待删态的 docHash 含 deletedAt 键，与软删
        // 前的哈希不同——调用方须以待删态回读值
        // 为准（notes_list includeDeleted/notes_get）。
        let pre = BridgeDocHash.of(pending.item) ?? ""
        guard let expected = args["expectedDocHash"]
                as? String, !expected.isEmpty else {
            return .failure(.invalidParams(
                "expectedDocHash required"))
        }
        guard expected == pre else {
            return .failure(BridgeToolError(
                code: "revision_conflict",
                message: "expectedDocHash mismatch; "
                    + "re-read the pending memo first"))
        }
        let snap: String
        switch BridgeWriteSupport.shared.ensureSnapshot(
            library: library, args: args,
            reason: "notes_delete_permanent",
            force: true) {
        case .success(let s): snap = s
        case .failure(let e): return .failure(e)
        }
        library.commitPendingDeletion(id: id)
        guard library.pendingDeletions[id] == nil,
              !BridgeReadTools.allMemos(library)
                .contains(where: { $0.id == id }) else {
            return .failure(BridgeToolError(
                code: "write_outcome_unknown",
                message: "permanent delete did not "
                    + "take effect", retryable: true))
        }
        return .success([
            "id": id, "targetId": id,
            "deleted": true,
            "snapshotId": snap,
            "preDocHash": pre, "postDocHash": "",
        ])
    }

    /// 块级结构写的重组落盘共用路：规范节点数组
    /// 经变换后以 BlockState 重建、Library
    /// .persist 落盘、回读块序校验。
    static func persistBlocks(
        item: MemoItem, nodes: [[String: Any]],
        library: Library
    ) -> Result<(MemoItem, String), BridgeToolError> {
        var newItem = item
        newItem.blocks = nodes.map { BlockState(node: $0) }
        library.persist(newItem)
        guard let after = library.memos.first(
            where: { $0.id == item.id }) else {
            return .failure(BridgeToolError(
                code: "write_outcome_unknown",
                message: "persist did not reflect in "
                    + "the library mirror",
                retryable: true))
        }
        let post = BridgeDocHash.of(after) ?? ""
        return .success((after, post))
    }

    static func deleteBlock(
        _ args: [String: Any], library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        let item: MemoItem
        let pre: String
        switch guardedMemo(args, library: library) {
        case .success(let v): (item, pre) = v
        case .failure(let e): return .failure(e)
        }
        guard item.deletedAtMs == nil else {
            return .failure(.invalidParams(
                "memo is soft-deleted: \(item.id)"))
        }
        guard let blockId = args["blockId"] as? String,
              !blockId.isEmpty else {
            return .failure(.invalidParams(
                "blockId required"))
        }
        if let busy = BridgeEditorSeat.seatedConflict(
            memoId: item.id, library: library,
            purpose: "block writes on the library "
                + "path") {
            return .failure(busy)
        }
        var nodes = item.blocks.map { $0.flushedNode() }
        guard let idx = nodes.firstIndex(where: {
            ($0["id"] as? String) == blockId
        }) else {
            return .failure(BridgeToolError(
                code: "block_not_found",
                message: "no block with id \(blockId)"))
        }
        let removed = nodes.remove(at: idx)
        let snap: String
        switch BridgeWriteSupport.shared.ensureSnapshot(
            library: library, args: args,
            reason: "editor_delete_block", force: false) {
        case .success(let s): snap = s
        case .failure(let e): return .failure(e)
        }
        switch persistBlocks(item: item, nodes: nodes,
                             library: library) {
        case .failure(let e):
            return .failure(e)
        case .success(let (after, post)):
            guard !after.blocks.contains(
                where: { $0.id == blockId }) else {
                return .failure(BridgeToolError(
                    code: "write_outcome_unknown",
                    message: "block still present "
                        + "after delete",
                    retryable: true))
            }
            return .success([
                "memoId": item.id, "targetId": item.id,
                "deletedBlock": [
                    "id": blockId,
                    "type": removed["type"]
                        as? String ?? "",
                    "index": idx,
                ],
                "blockOrder": after.blocks.map { $0.id },
                "docHash": post,
                "preDocHash": pre, "postDocHash": post,
                "snapshotId": snap,
            ])
        }
    }

    static func moveBlock(
        _ args: [String: Any], library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        let item: MemoItem
        let pre: String
        switch guardedMemo(args, library: library) {
        case .success(let v): (item, pre) = v
        case .failure(let e): return .failure(e)
        }
        guard item.deletedAtMs == nil else {
            return .failure(.invalidParams(
                "memo is soft-deleted: \(item.id)"))
        }
        guard let blockId = args["blockId"] as? String,
              !blockId.isEmpty else {
            return .failure(.invalidParams(
                "blockId required"))
        }
        if let busy = BridgeEditorSeat.seatedConflict(
            memoId: item.id, library: library,
            purpose: "block writes on the library "
                + "path") {
            return .failure(busy)
        }
        if args["targetColumn"] != nil {
            return .failure(.invalidParams(
                "targetColumn is not supported on "
                + "the library document path"))
        }
        var nodes = item.blocks.map { $0.flushedNode() }
        guard let from = nodes.firstIndex(where: {
            ($0["id"] as? String) == blockId
        }) else {
            return .failure(BridgeToolError(
                code: "block_not_found",
                message: "no block with id \(blockId)"))
        }
        let moving = nodes.remove(at: from)
        let insertAt: Int
        if let to = (args["toIndex"] as? NSNumber)?
            .intValue {
            insertAt = min(max(0, to), nodes.count)
        } else if let before = args["beforeBlockId"]
            as? String {
            guard let t = nodes.firstIndex(where: {
                ($0["id"] as? String) == before
            }) else {
                return .failure(BridgeToolError(
                    code: "block_not_found",
                    message: "no block with id \(before)"))
            }
            insertAt = t
        } else if let after = args["afterBlockId"]
            as? String {
            guard let t = nodes.firstIndex(where: {
                ($0["id"] as? String) == after
            }) else {
                return .failure(BridgeToolError(
                    code: "block_not_found",
                    message: "no block with id \(after)"))
            }
            insertAt = t + 1
        } else {
            return .failure(.invalidParams(
                "one of toIndex/beforeBlockId/"
                + "afterBlockId is required"))
        }
        nodes.insert(moving, at: insertAt)
        let expectedOrder = nodes.map {
            $0["id"] as? String ?? ""
        }
        let snap: String
        switch BridgeWriteSupport.shared.ensureSnapshot(
            library: library, args: args,
            reason: "editor_move_block", force: false) {
        case .success(let s): snap = s
        case .failure(let e): return .failure(e)
        }
        switch persistBlocks(item: item, nodes: nodes,
                             library: library) {
        case .failure(let e):
            return .failure(e)
        case .success(let (after, post)):
            let order = after.blocks.map { $0.id }
            guard order == expectedOrder else {
                return .failure(BridgeToolError(
                    code: "write_outcome_unknown",
                    message: "block order mismatch "
                        + "after move", retryable: true))
            }
            return .success([
                "memoId": item.id, "targetId": item.id,
                "blockId": blockId,
                "fromIndex": from,
                "toIndex": insertAt,
                "blockOrder": order,
                "docHash": post,
                "preDocHash": pre, "postDocHash": post,
                "snapshotId": snap,
            ])
        }
    }
}

// ── notes_update_meta 标题/置顶写（2026-12-28
// 缺口补齐 §8.2）：write 层 + 强制加密帧
// （BridgeE2E.requiredTools）。守卫链与正
// 文写同：guardedMemo（docHash 乐观并发 +
// 锁定拒）+ 未删 + 在席拒（编辑器副本下
// 一次保存整篇覆写，标题同被覆盖）+ 写前
// 快照。title/pinned 至少一项；pinned 变
// 化认 togglePin 同口径 pinnedAt 独立记时
// 刻（置顶写 isoNow、取消删键），persist
// 单源落盘并刷新 updatedAt/重排。标题长
// 度上限与新建同面无硬限，此处只拒控制字
// 符（防标题注入日志/呈现面）。
extension BridgeWriteTools {
    static func updateMeta(
        _ args: [String: Any], library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        let item: MemoItem
        let pre: String
        switch guardedMemo(args, library: library) {
        case .success(let v): (item, pre) = v
        case .failure(let e): return .failure(e)
        }
        guard item.deletedAtMs == nil,
              library.pendingDeletions[item.id]
                == nil
        else {
            return .failure(.invalidParams(
                "memo is soft-deleted: \(item.id)"))
        }
        let hasTitle = args["title"] != nil
        let hasPinned = args["pinned"] != nil
        guard hasTitle || hasPinned else {
            return .failure(.invalidParams(
                "title and/or pinned required"))
        }
        var newTitle = item.title
        if hasTitle {
            guard let t = args["title"] as? String,
                  t.unicodeScalars.allSatisfy({
                      $0.value >= 0x20
                          && $0.value != 0x7f
                  })
            else {
                return .failure(.invalidParams(
                    "title must be a string "
                    + "without control characters"))
            }
            newTitle = t
        }
        var newPinned = item.pinned
        if hasPinned {
            guard let p = args["pinned"]
                    as? NSNumber,
                  String(cString: p.objCType) == "c"
            else {
                return .failure(.invalidParams(
                    "pinned must be a boolean"))
            }
            newPinned = p.boolValue
        }
        if let busy = BridgeEditorSeat
            .seatedConflict(
                memoId: item.id, library: library,
                purpose: "meta writes on the "
                    + "library path") {
            return .failure(busy)
        }
        let snap: String
        switch BridgeWriteSupport.shared
            .ensureSnapshot(
                library: library, args: args,
                reason: "notes_update_meta",
                force: false) {
        case .success(let s): snap = s
        case .failure(let e): return .failure(e)
        }
        var next = item
        next.title = newTitle
        if newPinned != item.pinned {
            next.pinned = newPinned
            if newPinned {
                next.raw["pinnedAt"] =
                    Clock.isoNow()
            } else {
                next.raw.removeValue(
                    forKey: "pinnedAt")
            }
        }
        library.persist(next)
        guard let after = library.memos.first(
            where: { $0.id == item.id }),
              after.title == newTitle,
              after.pinned == newPinned
        else {
            return .failure(BridgeToolError(
                code: "write_outcome_unknown",
                message: "meta write did not "
                    + "reflect in the library "
                    + "mirror", retryable: true))
        }
        DiagLog.shared.log(.info,
            "BRIDGE notes_update_meta "
            + "id=\(item.id) "
            + "title=\(hasTitle ? 1 : 0) "
            + "pinned=\(newPinned ? 1 : 0) "
            + "src=bridge-write")
        var payload = BridgeReadTools.memoSummary(
            library.persistedView(after))
        payload["targetId"] = item.id
        payload["snapshotId"] = snap
        payload["preDocHash"] = pre
        payload["postDocHash"] =
            BridgeDocHash.of(after) ?? ""
        return .success(payload)
    }
}

// MomentBridgeEditorTools.swift：MCP 桥在席判定与编辑器工具（自 MomentBridgeTools.swift 拆分）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentBridgeTools.swift 迁出，分发器留在原文件。
import Foundation

// ── 在席冲突判定（U0 地基的消费点）──
// 目标篇正在编辑器中打开时，编辑器持有独立的块
// 状态副本，其后任何一次保存（防抖/saveNow）都
// 以编辑器态整篇落盘——文档路径此刻的写入必然
// 被覆盖，故在席即回 memo_busy（不分脏净；补救
// 是关编辑器，不是 editor_save_now：在席不因落
// 盘而解除）。消费点三处：删块/移块（文档路径
// 写被覆盖）、软删（U1 补齐：在席篇被软删后，
// 编辑器下一次保存以其副本 persist 回列表 =
// 复活面，与块写同型）。恢复/永删不设守卫：其
// 目标恒在待删集，而待删集与在席恒不相交——
// softRemove 把篇移出 memos，在席登记只可能源
// 于 memos 在册篇的打开路径（列表/关联/导航通
// 道查册同口径），且一切软删路径（列表滑动、
// 本守卫后的桥软删、驱动清理[先关编辑器]）都
// 不会在篇在席时把它送进待删集（U1 逐路核
// 对，见 impl_uitest_u1.md）。dirty 只作消息注
// 记：编辑器活态与落盘态的规范形比对（标题/块
// 序/bgColor/bgImage/layout，与 docHash 同口径）。
enum BridgeEditorSeat {

    static func seatedConflict(
        memoId: String, library: Library,
        purpose: String
    ) -> BridgeToolError? {
        let seat = EditorSeatRegistry.shared
        guard let editor = seat.currentEditor,
              seat.currentMemoId == memoId else {
            return nil
        }
        let dirty = isDiverged(editor: editor,
                               library: library)
        return BridgeToolError(
            code: "memo_busy",
            message: "memo \(memoId) is open in the "
                + "editor (dirty=\(dirty ? 1 : 0)); "
                + "close the editor before "
                + "\(purpose)")
    }

    /// 编辑器活态 vs 落盘态分叉判定（规范 JSON 哈
    /// 希比对）。落盘态以 Library 当前在册条目为
    /// 准（persist 后同步更新）。
    static func isDiverged(editor: EditorModel,
                           library: Library) -> Bool {
        guard let stored = library.memos.first(
            where: { $0.id == editor.item.id })
        else { return true }
        if editor.title != stored.title { return true }
        let liveBg = editor.bgColor ?? ""
        let storedBg = stored.raw["bgColor"]
            as? String ?? ""
        if liveBg != storedBg { return true }
        let liveBgImg = editor.bgImageFileId ?? ""
        let storedBgImg = stored.bgImageFileId ?? ""
        if liveBgImg != storedBgImg { return true }
        let liveNodes = editor.blocks.map {
            $0.flushedNode()
        }
        let storedNodes = stored.blocks.map {
            $0.flushedNode()
        }
        if BridgeCanonical.sha256Hex(liveNodes)
            != BridgeCanonical.sha256Hex(storedNodes) {
            return true
        }
        let liveLayout = editor.layout.flatMap {
            BridgeCanonical.sha256Hex($0)
        } ?? ""
        let storedLayout = (stored.raw["layout"]
            as? [String: Any]).flatMap {
            BridgeCanonical.sha256Hex($0)
        } ?? ""
        return liveLayout != storedLayout
    }
}

// ── 编辑器在席工具（U1 入册）──
// 地基是 U0 的在席注册表 + 导航通道（见
// impl_uitest_u0.md），本批只做分发组装：
// open 走导航通道（错误原样带出 nav 错误域，
// 两码 nav_unavailable/nav_timeout 随本批正
// 式登记进错误表——BPROTO 登记注记、中继描
// 述、连接器 CONNECTOR.md 三方同步）；
// get_state 只出结构（块 id+type 序）不出正
// 文摘要——桥方案 §5.3 的「文本摘要」与 M2
// 期定下的正文红线（块级工具只载 id/序号/哈
// 希）冲突时以后者为准，摘要不入回包（主线
// 裁认口径，见 impl_uitest_u1.md）。
enum BridgeEditorTools {

    /// 锁定篇编辑器面拒绝（note_locked）：桥/
    /// 插件不得代开/代读在席结构/代聚焦/代存
    /// 锁定篇，用户在 App 内验证解锁后亦不经
    /// 桥放行（默认不可读口径）。
    static func lockedRefusal(
        memoId: String, library: Library?
    ) -> BridgeToolError? {
        guard let library,
              let item = BridgeReadTools
                .allMemos(library)
                .first(where: { $0.id == memoId }),
              item.locked
        else { return nil }
        return BridgeReadTools.lockedError(memoId)
    }

    static func navError(
        _ e: BridgeNavError) -> BridgeToolError {
        switch e {
        case .navUnavailable:
            return BridgeToolError(
                code: "nav_unavailable",
                message: "navigation channel not "
                    + "wired (list not in the "
                    + "hierarchy / safe mode)",
                retryable: true)
        case .readOnlyMode:
            return BridgeToolError(
                code: "read_only_mode",
                message: "library is open "
                    + "read-only; editor cannot "
                    + "persist")
        case .memoNotFound(let id):
            return BridgeToolError(
                code: "memo_not_found",
                message: "no memo with id \(id) "
                    + "(or soft-deleted / pending)")
        case .seatOccupied(let id):
            return BridgeToolError(
                code: "memo_busy",
                message: "memo \(id) is open in "
                    + "the editor")
        case .seatTimeout:
            return BridgeToolError(
                code: "nav_timeout",
                message: "timed out waiting for "
                    + "the editor seat to settle",
                retryable: true)
        }
    }

    /// 在席状态回包（editor_open 的返回即
    /// editor_get_state 形态，方案 §5.3）。
    static func seatDict(
        _ snap: EditorSeatSnapshot,
        library: Library?) -> [String: Any] {
        var d: [String: Any] = [
            "seated": true,
            "memoId": snap.memoId,
            "title": snap.title,
            "focusBlockId": snap.focusBlockId
                ?? NSNull(),
            "editingBlockId": snap.editingBlockId
                ?? NSNull(),
            "draggingId": snap.draggingId
                ?? NSNull(),
            "blocks": zip(snap.blockIds,
                          snap.blockTypes).map {
                ["id": $0.0, "type": $0.1]
                    as [String: Any]
            },
            "columnsActive": snap.columnsActive,
        ]
        if let library,
           let editor = EditorSeatRegistry.shared
            .currentEditor {
            d["dirty"] = BridgeEditorSeat
                .isDiverged(editor: editor,
                            library: library)
        }
        // 选区读面（2026-12-28 缺口补齐）：
        // 只回块 id + 字符口径 start/length
        // （+跨段 endBlockId/endStart），不回
        // 选区正文（get_state 不出正文红线不
        // 变；正文经 notes_get 读）。无编辑
        // 会话/无活选区回 null 不猜测。
        d["selection"] = selectionDict()
            ?? NSNull()
        return d
    }

    /// 活选区单点（与 EditorModel.currentSel
    /// 同口径：编辑块 textView 实时选区优先，
    /// 游程坐标经 RunMap locate 归属到块再
    /// 字符换算；其次焦点请求在飞落点）。
    static func selectionDict()
        -> [String: Any]? {
        guard let editor = EditorSeatRegistry
            .shared.currentEditor
        else { return nil }
        if let bid = editor.editingBlockId,
           let tv = editor.tvForBlock(bid) {
            if let rc = tv.delegate
                as? RunCoordinator {
                let r = tv.selectedRange
                if let s = rc.runMap.locate(
                        r.location),
                   let e = rc.runMap.locate(
                        r.location + r.length) {
                    let loc = EditorModel.charOffset(
                        text: s.block.text,
                        utf16Offset: s.local)
                    let end = EditorModel.charOffset(
                        text: e.block.text,
                        utf16Offset: e.local)
                    var out: [String: Any] = [
                        "blockId": s.block.id,
                        "start": loc,
                        "length": s.block.id
                                == e.block.id
                            ? max(0, end - loc) : 0,
                    ]
                    if s.block.id != e.block.id {
                        out["endBlockId"] = e.block.id
                        out["endStart"] = end
                    }
                    return out
                }
            }
            let text = tv.text ?? ""
            let r = tv.selectedRange
            let loc = EditorModel.charOffset(
                text: text, utf16Offset: r.location)
            let end = EditorModel.charOffset(
                text: text,
                utf16Offset: r.location + r.length)
            return [
                "blockId": bid, "start": loc,
                "length": max(0, end - loc),
            ]
        }
        if let fid = editor.focusBlockId,
           let off = editor.pendingCaretOffset {
            return [
                "blockId": fid, "start": off,
                "length":
                    editor.pendingSelectionLength,
            ]
        }
        return nil
    }

    static func open(
        _ args: [String: Any], library: Library?,
        completion: @escaping (
            Result<[String: Any], BridgeToolError>)
            -> Void) {
        guard let memoId = args["memoId"]
                as? String, !memoId.isEmpty else {
            completion(.failure(.invalidParams(
                "memoId required")))
            return
        }
        if let e = lockedRefusal(
            memoId: memoId, library: library) {
            completion(.failure(e))
            return
        }
        BridgeNavigationChannel.shared.requestOpen(
            memoId: memoId) { result in
            switch result {
            case .success(let snap):
                completion(.success(seatDict(
                    snap, library: library)))
            case .failure(let e):
                completion(.failure(navError(e)))
            }
        }
    }

    static func getState(
        _ args: [String: Any], library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        if let want = args["memoId"] as? String,
           !want.isEmpty,
           let e = lockedRefusal(
               memoId: want, library: library) {
            return .failure(e)
        }
        let seat = EditorSeatRegistry.shared
        guard let snap = seat.snapshot() else {
            if let want = args["memoId"] as? String,
               !want.isEmpty {
                return .failure(BridgeToolError(
                    code: "nav_unavailable",
                    message: "no editor is open"))
            }
            return .success(["seated": false])
        }
        if let want = args["memoId"] as? String,
           !want.isEmpty, want != snap.memoId {
            return .failure(BridgeToolError(
                code: "memo_busy",
                message: "memo \(snap.memoId) is "
                    + "open in the editor, not "
                    + "\(want)"))
        }
        if let e = lockedRefusal(
            memoId: snap.memoId, library: library) {
            return .failure(e)
        }
        return .success(seatDict(
            snap, library: library))
    }

    /// 在席归属校验（focus_block/save_now 共
    /// 用）：无在席 → nav_unavailable；在席他篇
    /// → memo_busy（消息点名在席篇）。
    private static func requireSeat(
        _ memoId: String) -> BridgeToolError? {
        let seat = EditorSeatRegistry.shared
        guard let cur = seat.currentMemoId else {
            return BridgeToolError(
                code: "nav_unavailable",
                message: "no editor is open")
        }
        guard cur == memoId else {
            return BridgeToolError(
                code: "memo_busy",
                message: "memo \(cur) is open in "
                    + "the editor, not \(memoId)")
        }
        return nil
    }

    static func focusBlock(
        _ args: [String: Any],
        library: Library? = nil
    ) -> Result<[String: Any], BridgeToolError> {
        guard let memoId = args["memoId"]
                as? String, !memoId.isEmpty else {
            return .failure(.invalidParams(
                "memoId required"))
        }
        guard let blockId = args["blockId"]
                as? String, !blockId.isEmpty else {
            return .failure(.invalidParams(
                "blockId required"))
        }
        if let e = lockedRefusal(
            memoId: memoId, library: library) {
            return .failure(e)
        }
        if let e = requireSeat(memoId) {
            return .failure(e)
        }
        // caret 口径（方案 §5.3 的 end/offset；
        // 2026-12-28 缺口补齐 offset）：缺省与
        // "end" 落块尾、"start" 落块首；offset
        // 为块内字符口径落点（与 pendingCaret
        // Offset/get_state selection 同单位），
        // 在场时优先于 caret 两态，投递认编辑
        // 器既有 pendingCaretOffset 链（游程/
        // 单块双面同消费），不另起落点机制。
        // offset 越界（负/超块文本长）明确拒
        // 绝不钳制假装。length 选区区间设置
        // （2026-12-28 census 余 1 真缺口）：
        // 非负整数、须与 offset 同给（区间起
        // 点单源），offset+length 超块长拒不
        // 钳制；投递认 pendingSelectionLength
        // 既有链（selectionDict 在飞回读同源）。
        let caretEnd: Bool
        switch args["caret"] as? String {
        case nil, "end": caretEnd = true
        case "start": caretEnd = false
        default:
            return .failure(.invalidParams(
                "caret must be end or start"))
        }
        var offset: Int?
        if let raw = args["offset"] {
            guard let n = raw as? NSNumber,
                  String(cString: n.objCType) != "c",
                  n.doubleValue
                    == n.doubleValue.rounded(),
                  n.intValue >= 0
            else {
                return .failure(.invalidParams(
                    "offset must be a "
                    + "non-negative integer"))
            }
            offset = n.intValue
        }
        var length: Int?
        if let raw = args["length"] {
            guard let n = raw as? NSNumber,
                  String(cString: n.objCType) != "c",
                  n.doubleValue
                    == n.doubleValue.rounded(),
                  n.intValue >= 0
            else {
                return .failure(.invalidParams(
                    "length must be a "
                    + "non-negative integer"))
            }
            guard offset != nil else {
                return .failure(.invalidParams(
                    "length requires offset"))
            }
            length = n.intValue
        }
        guard let editor = EditorSeatRegistry
                .shared.currentEditor,
              let block = editor.blocks.first(
                where: { $0.id == blockId })
        else {
            return .failure(BridgeToolError(
                code: "block_not_found",
                message: "no block with id "
                    + "\(blockId) in the open memo"))
        }
        if let offset, offset > block.text.count {
            return .failure(.invalidParams(
                "offset \(offset) beyond block "
                + "text length \(block.text.count)"))
        }
        if let offset, let length,
           offset + length > block.text.count {
            return .failure(.invalidParams(
                "offset+length \(offset + length) "
                + "beyond block text length "
                + "\(block.text.count)"))
        }
        // 先置落点意图再置焦点：focusBlockId
        // 发布触发视图更新轮，投递链同轮读到
        // pendingCaretOffset（同块已聚焦亦然）。
        if let offset {
            editor.pendingSelectionLength =
                length ?? 0
            editor.pendingCaretOffset = offset
        }
        guard EditorSeatRegistry.shared.focusBlock(
            blockId, caretEnd: offset == nil
                && caretEnd) else {
            return .failure(BridgeToolError(
                code: "block_not_found",
                message: "no block with id "
                    + "\(blockId) in the open memo"))
        }
        var out: [String: Any] = [
            "memoId": memoId,
            "focusBlockId": blockId,
            "caretEnd": offset == nil && caretEnd,
        ]
        if let offset { out["offset"] = offset }
        if let length { out["length"] = length }
        return .success(out)
    }

    static func saveNow(
        _ args: [String: Any], library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        guard let memoId = args["memoId"]
                as? String, !memoId.isEmpty else {
            return .failure(.invalidParams(
                "memoId required"))
        }
        if let e = lockedRefusal(
            memoId: memoId, library: library) {
            return .failure(e)
        }
        if let e = requireSeat(memoId) {
            return .failure(e)
        }
        guard EditorSeatRegistry.shared.saveNow()
        else {
            return .failure(BridgeToolError(
                code: "nav_unavailable",
                message: "no editor is open"))
        }
        // 落盘后回读对账（方案 §5.3）：以资料
        // 库镜像的 docHash/libraryHash 为准，
        // verifyStore 计数对照附带回读。
        guard let after = library.memos.first(
            where: { $0.id == memoId }) else {
            return .failure(BridgeToolError(
                code: "write_outcome_unknown",
                message: "memo missing from the "
                    + "library mirror after save",
                retryable: true))
        }
        var payload: [String: Any] = [
            "memoId": memoId,
            "targetId": memoId,
            "docHash": BridgeDocHash.of(after)
                ?? "",
            "libraryHash": library.libraryHash(),
        ]
        if let editor = EditorSeatRegistry.shared
            .currentEditor {
            payload["dirty"] = BridgeEditorSeat
                .isDiverged(editor: editor,
                            library: library)
        }
        if let store = library.verifyStore() {
            payload["storeMemoCount"] = store.count
            // 待删拆分（audit_perf_data F7 A-1）：
            // storeMemoCount 含待删标记篇，与
            // app_state 的可见篇数对照须先扣此数。
            payload["storePendingCount"] = store.pending
        }
        return .success(payload)
    }
}

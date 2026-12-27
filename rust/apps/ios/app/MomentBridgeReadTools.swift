// MomentBridgeReadTools.swift：MCP 桥只读工具（自 MomentBridgeTools.swift 拆分）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentBridgeTools.swift 迁出，分发器留在原文件。
import Foundation
import PDFKit
import UIKit


// ── 只读工具实现 ──

enum BridgeReadTools {

    static func bootModeDict(
        _ library: Library) -> [String: Any] {
        switch library.bootMode {
        case .normal:
            return ["mode": "normal"]
        case .safe(let streak, let step, let source):
            return ["mode": "safe", "streak": streak,
                    "step": step, "source": source]
        }
    }

    static func bridgeStatus(
        coordinator: BridgeCoordinator) -> [String: Any] {
        [
            "enabled": coordinator.enabled,
            "linkState": coordinator.linkState,
            "paired": coordinator.isPaired,
            "scopes": coordinator.scopes,
            "protocolVersion": BridgeProto.protocolVersion,
            "manifestHash": BridgeProto.manifestHash,
            "appSessionId": coordinator.appSessionId,
            "bootSessionId": coordinator.bootSessionId,
            "dispatcherForm": coordinator.dispatcherForm,
            "opsDisabled": coordinator.opsDisabled,
            "relayHost": BridgeProto.relayHost,
            "fingerprint": coordinator.deviceFingerprint ?? "",
            // 加密帧协商面（阶段三）：版本 + 设备
            // E2E 公钥，客户端据此封帧；旧客户端
            // 忽略未知键。
            "e2eVersion": BridgeE2E.version,
            "e2ePubKeyB64":
                BridgeE2E.publicKeyB64() ?? "",
        ]
    }

    static func appState(library: Library) -> [String: Any] {
        // 驱动夹具残留顺手扫（只报不删，方案
        // plan_ui_selftest_driver.md §5.1）。
        UITestFixtureSweep.noteOrphans(in: library)
        let info = Bundle.main.infoDictionary ?? [:]
        let scene: String
        switch UIApplication.shared.applicationState {
        case .active: scene = "active"
        case .background: scene = "background"
        case .inactive: scene = "inactive"
        @unknown default: scene = "unknown"
        }
        let activeCount = library.memos
            .filter { $0.deletedAtMs == nil }.count
        return [
            "appVersion": info[
                "CFBundleShortVersionString"] as? String ?? "?",
            "build": info["CFBundleVersion"] as? String ?? "?",
            "bootMode": bootModeDict(library),
            "scene": scene,
            "dbOpen": library.isDbOpen,
            "didLoad": library.didLoad,
            "loadFailed": library.loadFailed,
            "memoCount": activeCount,
            "pendingDeletionCount":
                library.pendingDeletions.count,
            "uitestFixtureOrphans":
                UITestFixtureSweep.orphans(
                    in: library).count,
            "libraryHash": library.libraryHash(),
            "lang": LangStore.shared.code,
            "opsBootApplied": BridgeOpsFormat.setDict(
                library.bootAppliedOps),
        ]
    }

    // ── Diag 读 ──

    private static func levelRank(_ level: String) -> Int {
        // trace 流水档 rank -1（Diag 分级双端同规，
        // 与 diagFiltered 同值）：info 门槛不含流水。
        switch level {
        case "warn": return 1
        case "error": return 2
        case "trace", "all": return -1
        default: return 0
        }
    }

    private static func entryDict(
        _ e: DiagEntry) -> [String: Any] {
        ["ts": Int64(e.ts * 1000), "level": e.level,
         "text": e.text]
    }

    /// scope 解析：today 或指定 stamp 的归档；归档
    /// 不存在回 nil（调用方转 invalid_params）。
    private static func scopedEntries(
        _ args: [String: Any]) -> [DiagEntry]? {
        DiagLog.shared.loadIfNeeded()
        let scope = args["scope"] as? String ?? "today"
        if scope == "archive" {
            guard let stamp = args["archiveStamp"]
                    as? String,
                  let arc = DiagLog.shared.archives
                    .first(where: { $0.stamp == stamp })
            else { return nil }
            return arc.entries
        }
        return DiagLog.shared.today
    }

    /// 字节守卫：整包超上限时从最旧端裁（尾读语义
    /// 保最新），至少留 1 条。
    private static func byteGuard(
        _ entries: [DiagEntry]) -> [DiagEntry] {
        var out = entries
        while out.count > 1 {
            let payload: [String: Any] = [
                "entries": out.map(entryDict),
            ]
            let size = BridgeCanonical.data(payload)?
                .count ?? 0
            if size <= BridgeProto.maxDiagBytes { break }
            out.removeFirst()
        }
        return out
    }

    static func diagTail(
        _ args: [String: Any]) -> [String: Any]? {
        guard let all = scopedEntries(args) else {
            return nil
        }
        let minRank = levelRank(
            args["minLevel"] as? String ?? "all")
        var filtered = all.filter {
            levelRank($0.level) >= minRank
        }
        if let before = (args["beforeTs"] as? NSNumber)?
            .doubleValue {
            filtered = filtered.filter {
                $0.ts * 1000 < before
            }
        }
        let limit = min(200, max(1,
            (args["limit"] as? NSNumber)?.intValue ?? 50))
        let tail = Array(filtered.suffix(limit))
        let guarded = byteGuard(tail)
        var payload: [String: Any] = [
            "scope": args["scope"] as? String ?? "today",
            "entries": guarded.map(entryDict),
            "returned": guarded.count,
        ]
        if guarded.count < filtered.count,
           let first = guarded.first {
            payload["nextBeforeTs"] =
                Int64(first.ts * 1000)
        }
        if let stamp = args["archiveStamp"] as? String {
            payload["archiveStamp"] = stamp
        }
        return payload
    }

    static func diagSearch(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let query = args["query"] as? String,
              !query.isEmpty else {
            return .failure(.invalidParams("query required"))
        }
        guard let all = scopedEntries(args) else {
            return .failure(.invalidParams(
                "archive not found"))
        }
        let limit = min(200, max(1,
            (args["limit"] as? NSNumber)?.intValue ?? 50))
        var matched: [DiagEntry] = []
        if args["regex"] as? Bool == true {
            guard query.count <= 200,
                  let re = try? NSRegularExpression(
                    pattern: query) else {
                return .failure(.invalidParams(
                    "bad regex"))
            }
            matched = all.filter {
                re.firstMatch(
                    in: $0.text,
                    range: NSRange(
                        location: 0,
                        length: $0.text.utf16.count)) != nil
            }
        } else {
            matched = all.filter { $0.text.contains(query) }
        }
        let total = matched.count
        let page = byteGuard(Array(matched.suffix(limit)))
        return .success([
            "scope": args["scope"] as? String ?? "today",
            "query": query,
            "totalMatched": total,
            "entries": page.map(entryDict),
            "returned": page.count,
        ])
    }

    // ── 笔记读 ──

    /// 全集（memos + 待删集补遗，按 id 去重）。
    /// 写面（BridgeWriteTools，同文件）共用。
    static func allMemos(
        _ library: Library) -> [MemoItem] {
        var out: [MemoItem] = []
        var seen = Set<String>()
        for m in library.memos
        where seen.insert(m.id).inserted {
            out.append(m)
        }
        for (_, pair) in library.pendingDeletions
        where seen.insert(pair.item.id).inserted {
            out.append(pair.item)
        }
        return out
    }

    /// 拒读 toast 聚合账（锁定批三）：10s 窗内
    /// 被拒的锁定篇 id 集，toast 明示 N 篇未被
    /// 读取（批量逐篇试读只更新同一条计数，
    /// 不逐篇刷条）。窗外新拒重置计数。
    private static var refusedIds: Set<String> = []
    private static var refusedWindowStart = Date
        .distantPast
    private static let refusedLock = NSLock()

    /// 锁定拒绝单点（桥/插件默认不可读锁定
    /// 正文）：正文读取/导出/写面统一回明确
    /// 拒绝码 note_locked，不回正文/摘要/哈希。
    /// 文案认 removes the lock——会话解锁不放
    /// 行桥面（locked 标记在即拒），只有用户
    /// 在 App 内移除锁定后才可读，旧文案
    /// unlocks it 会误导调用方重试。
    static func lockedError(
        _ id: String) -> BridgeToolError {
        refusedLock.lock()
        let now = Date()
        if now.timeIntervalSince(
            refusedWindowStart) > 10 {
            refusedIds = []
            refusedWindowStart = now
        }
        refusedIds.insert(id)
        let n = refusedIds.count
        refusedLock.unlock()
        DispatchQueue.main.async {
            FailToast.shared.showWarn(Lang.tf(
                "lock.bridge_refused_n",
                ["n": String(n)]))
        }
        DiagLog.shared.log(.info,
            "LOCK bridge refused id=\(id) n=\(n) "
            + "src=bridge-locked")
        return BridgeToolError(
            code: "note_locked",
            message: "note \(id) is locked; "
                + "bridge/plugin access to its "
                + "body is refused until the "
                + "user removes the lock in "
                + "the app (session unlock does "
                + "not grant bridge access)")
    }

    static func memoSummary(
        _ item: MemoItem) -> [String: Any] {
        // 锁定篇列表面只回 id+标题+锁定标记
        // （保标题遮正文）：摘要/标签/块数/哈希/
        // 时间戳一律不回，防正文侧信道。
        if item.locked {
            return ["id": item.id,
                    "title": item.title,
                    "locked": true]
        }
        var s: [String: Any] = [
            "id": item.id,
            "title": item.title,
            "pinned": item.pinned,
            "createdAt": item.createdAt,
            "updatedAt": item.updatedAt,
            "blockCount": item.blocks.count,
            "snippet": item.snippet,
            // 列表面标签派生读面（fix_hashtag_
            // list_surface_20261204，红线第 9 条
            // 检测路补齐）：调用点恒喂落盘态视图
            // （notesList/notesSearch/notesGet
            // 三面同口径），tags 即卡面派生单点
            // MemoItem.tags 的同值——桥侧据此对
            // 账「正文有 # 而卡面应呈的标签集」，
            // 与 home.row 面 tags 状态键同源同值。
            "tags": item.tags,
            "docHash": BridgeDocHash.of(item) ?? "",
            "locked": false,
        ]
        if let d = item.deletedAtMs {
            s["deletedAt"] = d
        }
        return s
    }

    // ── 字节守卫与分块（一期契约）──

    static func payloadBytes(
        _ payload: [String: Any]) -> Int {
        BridgeCanonical.data(payload)?.count ?? Int.max
    }

    /// UTF-8 字节分片：offset 须落码点边界，
    /// 切片尾不拆码点；非法偏移回 nil。
    static func utf8Slice(
        _ str: String, offset: Int, maxBytes: Int
    ) -> (text: String, returnedBytes: Int,
          nextOffset: Int?)? {
        let bytes = Array(str.utf8)
        guard offset >= 0, offset <= bytes.count
        else { return nil }
        if offset > 0, offset < bytes.count,
           bytes[offset] & 0xC0 == 0x80 {
            return nil
        }
        var end = min(bytes.count, offset + maxBytes)
        while end > offset, end < bytes.count,
              bytes[end] & 0xC0 == 0x80 {
            end -= 1
        }
        let text = String(
            decoding: bytes[offset..<end], as: UTF8.self)
        return (text, end - offset,
                end < bytes.count ? end : nil)
    }

    /// 单件摘要超预算：截标题/摘要/标签并明示
    /// truncated，不静默截断。
    static func fitSummary(
        _ item: [String: Any]) -> [String: Any] {
        guard payloadBytes(item)
                > BridgeProto.maxPayloadBytes
        else { return item }
        var out = item
        // 锁定最小形不补摘要/标签键（只截标题）。
        if (out["locked"] as? Bool) != true {
            out["snippet"] = ""
            out["tags"] = [String]()
        }
        out["truncated"] = true
        var title = out["title"] as? String ?? ""
        while !title.isEmpty,
              payloadBytes(out)
                > BridgeProto.maxPayloadBytes {
            let over = payloadBytes(out)
                - BridgeProto.maxPayloadBytes + 16
            let keep = max(0, title.utf8.count - over)
            title = utf8Slice(title, offset: 0,
                              maxBytes: keep)?.text ?? ""
            out["title"] = title
        }
        return out
    }

    /// 摘要页字节裁页：至少留 1 件，裁掉的经
    /// nextCursor 续读不丢件。
    static func trimSummaryPage(
        _ items: [[String: Any]],
        makeOut: ([[String: Any]]) -> [String: Any]
    ) -> [[String: Any]] {
        var page = items
        while page.count > 1,
              payloadBytes(makeOut(page))
                > BridgeProto.maxPayloadBytes {
            page.removeLast()
        }
        if page.count == 1 {
            page[0] = fitSummary(page[0])
        }
        return page
    }

    static func notesList(
        _ args: [String: Any],
        library: Library) -> [String: Any] {
        let includeDeleted = args["includeDeleted"]
            as? Bool ?? false
        var items = allMemos(library)
        if !includeDeleted {
            items = items.filter {
                $0.deletedAtMs == nil
                    && library.pendingDeletions[$0.id] == nil
            }
        }
        let limit = min(100, max(1,
            (args["limit"] as? NSNumber)?.intValue ?? 20))
        let offset = max(0, Int(
            args["cursor"] as? String ?? "0") ?? 0)
        let slice = Array(items.dropFirst(offset)
            .prefix(limit))
        // 读面口径（fix_persist_premutation_
        // leak）：摘要恒落盘态（persistedView）。
        let summaries = slice.map {
            memoSummary(library.persistedView($0))
        }
        let page = trimSummaryPage(summaries) { pg in
            ["items": pg, "total": items.count,
             "nextCursor": String(offset + pg.count)]
        }
        var payload: [String: Any] = [
            "items": page,
            "total": items.count,
        ]
        if offset + page.count < items.count {
            payload["nextCursor"] =
                String(offset + page.count)
        }
        return payload
    }

    static func notesSearch(
        _ args: [String: Any], library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        guard let query = args["query"] as? String,
              !query.trimmingCharacters(
                in: .whitespaces).isEmpty else {
            return .failure(.invalidParams("query required"))
        }
        guard let ids = library.bridgeSearchIds(query)
        else {
            return .failure(.libraryUnavailable)
        }
        let limit = min(100, max(1,
            (args["limit"] as? NSNumber)?.intValue ?? 20))
        let offset = max(0, Int(
            args["cursor"] as? String ?? "0") ?? 0)
        let byId = Dictionary(
            uniqueKeysWithValues: allMemos(library)
                .map { ($0.id, $0) })
        // 锁定篇搜索只认标题命中：正文命中不回
        // （否则查询词可探正文内容侧信道），
        // 标题命中回最小形（memoSummary 单点）。
        let visibleIds = ids.filter { id in
            guard let m = byId[id] else { return false }
            if !m.locked { return true }
            return m.title.localizedCaseInsensitiveContains(
                query.trimmingCharacters(
                    in: .whitespaces))
        }
        let items = visibleIds.dropFirst(offset)
            .prefix(limit)
            .compactMap { byId[$0] }
        let summaries = items.map {
            memoSummary(library.persistedView($0))
        }
        let page = trimSummaryPage(summaries) { pg in
            ["items": pg,
             "totalMatched": visibleIds.count,
             "nextCursor": String(offset + pg.count)]
        }
        var payload: [String: Any] = [
            "items": page,
            "totalMatched": visibleIds.count,
        ]
        if offset + page.count < visibleIds.count {
            payload["nextCursor"] =
                String(offset + page.count)
        }
        return .success(payload)
    }

    static func notesGet(
        _ args: [String: Any], library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        guard let id = args["id"] as? String,
              !id.isEmpty else {
            return .failure(.invalidParams("id required"))
        }
        guard let rawItem = allMemos(library)
            .first(where: { $0.id == id }) else {
            return .failure(BridgeToolError(
                code: "note_not_found",
                message: "no memo with id \(id)"))
        }
        // 锁定篇正文读取明确拒绝（note_locked）。
        if rawItem.locked {
            return .failure(lockedError(id))
        }
        // 读面口径（fix_persist_premutation_
        // leak）：摘要 / docHash / 块回读一律取
        // 落盘态视图——编辑会话中（防抖窗内）不
        // 再回未落盘态（核实账 S9）；在席分叉由
        // 下方 editorDirty 标明「所读为落盘态、
        // 编辑器另有未落盘分叉」，读方据此决定
        // 等落盘或改走编辑器面。
        let item = library.persistedView(rawItem)
        let offset = max(0,
            (args["blockCursor"] as? NSNumber)?.intValue ?? 0)
        let maxBlocks = min(100, max(1,
            (args["maxBlocks"] as? NSNumber)?.intValue ?? 50))
        let textOffset = max(0,
            (args["blockTextOffset"] as? NSNumber)?
                .intValue ?? 0)
        var payload = fitSummary(memoSummary(item))
        payload["totalBlocks"] = item.blocks.count
        // 单块文本续读（一期契约）：blockText-
        // Offset>0 或首块本身超预算时回文本分片
        // 形，nextBlockTextOffset 续同块、读尽
        // nextBlockCursor 进下一块。
        if offset < item.blocks.count {
            let first = blockDict(
                item.blocks[offset], index: offset)
            var probe = payload
            probe["blocks"] = [first]
            if textOffset > 0
                || payloadBytes(probe)
                    > BridgeProto.maxPayloadBytes {
                let text = (first["text"] as? String)
                    ?? ((first["items"]
                        as? [[String: Any]] ?? [])
                        .compactMap {
                            $0["text"] as? String
                        }.joined(separator: "\n"))
                guard let chunk = utf8Slice(
                    text, offset: textOffset,
                    maxBytes: max(1024,
                        BridgeProto.maxPayloadBytes - 4096))
                else {
                    return .failure(.invalidParams(
                        "blockTextOffset out of range"))
                }
                var block: [String: Any] = [
                    "id": first["id"] ?? "",
                    "type": first["type"] ?? "",
                    "index": offset,
                    "text": chunk.text,
                    "textTruncated": true,
                    "textBytes": text.utf8.count,
                ]
                if let next = chunk.nextOffset {
                    block["nextTextOffset"] = next
                    payload["nextBlockCursor"] = offset
                    payload["nextBlockTextOffset"] = next
                } else if offset + 1 < item.blocks.count {
                    payload["nextBlockCursor"] = offset + 1
                }
                payload["blocks"] = [block]
                if let editor = EditorSeatRegistry.shared
                    .currentEditor, editor.item.id == id,
                   BridgeEditorSeat.isDiverged(
                       editor: editor, library: library) {
                    payload["editorDirty"] = true
                }
                return .success(payload)
            }
        }
        var blocks = Array(item.blocks.dropFirst(offset)
            .prefix(maxBlocks))
        while blocks.count > 1 {
            var probe = payload
            probe["blocks"] = blocks.enumerated().map {
                (i, b) in blockDict(b, index: offset + i)
            }
            probe["nextBlockCursor"] =
                offset + blocks.count
            if payloadBytes(probe)
                <= BridgeProto.maxPayloadBytes { break }
            blocks.removeLast()
        }
        payload["blocks"] = blocks.enumerated().map {
            (i, b) in blockDict(b, index: offset + i)
        }
        if offset + blocks.count < item.blocks.count {
            payload["nextBlockCursor"] =
                offset + blocks.count
        }
        // 在席分叉标（audit_perf_data_20261130
        // R-5）：本面回落盘镜像；目标篇正被编辑
        // 且活态与落盘态分叉（防抖窗内未落盘）
        // 时读方无从知晓回读已旧——置 editorDirty
        // 供读方决定等落盘或改走编辑器面。无在
        // 席/未分叉时不置键（回包形态不变）。
        if let editor = EditorSeatRegistry.shared
            .currentEditor, editor.item.id == id,
           BridgeEditorSeat.isDiverged(
               editor: editor, library: library) {
            payload["editorDirty"] = true
        }
        return .success(payload)
    }

    /// PDF 制面自持（异步完成即清，同探针口径）。
    private static var retainedPdfMaker: PdfMaker?

    /// 导出生产化（阶段五 export_note，read
    /// 层；2026-12-27 导出探针数据层插件化扩面）：
    /// 单篇四格式走生产导出同链（ExportContext-
    /// Builder 自备忘构建 + ExportMarkdown/
    /// ExportHtml/PdfMaker/ShareCard 出口，与导出
    /// 菜单同口径，区别于测试面 export_probe 夹具
    /// 断言）。md/html 回文本；pdf/card 只回元数据
    /// （字节/页数/尺寸/标题命中），二进制不出桥。
    /// metaOnly=true 时 md/html 亦只回元数据 +
    /// audit 完整性标记（非空/死引用/BOM/页眉），
    /// 供官方导出核对插件逐篇核对不撞回包上限。
    /// 读落盘态视图；文本回传上限 512KiB，超限回
    /// export_too_large 不截断冒充完整（metaOnly
    /// 不受此限；md/html 带 offset/maxBytes 分块
    /// 续读逐块有界，metaOnly/pdf/card 不分块）。
    /// 失败诚实回码：note_not_found /
    /// invalid_params / export_failed。加密帧可选
    /// 覆盖，正文敏感场景客户端应带 _e2e。
    static func exportNote(
        _ args: [String: Any], library: Library,
        completion: @escaping (
            Result<[String: Any], BridgeToolError>
        ) -> Void
    ) {
        guard let id = args["id"] as? String,
              !id.isEmpty else {
            completion(.failure(
                .invalidParams("id required")))
            return
        }
        let format = (args["format"] as? String)
            ?? "md"
        guard ["md", "html", "pdf", "card"]
            .contains(format) else {
            completion(.failure(.invalidParams(
                "format must be md, html, pdf or card")))
            return
        }
        let metaOnly =
            (args["metaOnly"] as? NSNumber)?.boolValue
            ?? false
        guard let rawItem = allMemos(library)
            .first(where: { $0.id == id }) else {
            completion(.failure(BridgeToolError(
                code: "note_not_found",
                message: "no memo with id \(id)")))
            return
        }
        // 锁定篇导出明确拒绝（note_locked，
        // metaOnly 亦拒：不回正文字节数/哈希）。
        if rawItem.locked {
            completion(.failure(lockedError(id)))
            return
        }
        let item = library.persistedView(rawItem)
        let ctx = ExportContextBuilder.build(
            memo: item, library: library)
        func base(_ bytes: Int) -> [String: Any] {
            [
                "id": item.id,
                "title": item.title,
                "format": format,
                "bytes": bytes,
                "docHash": BridgeDocHash.of(item) ?? "",
                "missingFiles": ctx.missingFiles,
            ]
        }
        func logDone(
            _ bytes: Int, chunk: String? = nil
        ) {
            DiagLog.shared.log(.info,
                "BRIDGE export_note id=\(id) "
                + "format=\(format) bytes=\(bytes) "
                + "meta=\(metaOnly ? 1 : 0) "
                + (chunk.map { "chunk=\($0) " } ?? "")
                + "src=bridge-export")
        }
        switch format {
        case "md", "html":
            let content = format == "md"
                ? ExportMarkdown.document(ctx: ctx)
                : ExportHtml.document(ctx: ctx)
            let bytes = content.utf8.count
            let audit: [String: Any] = [
                "nonEmpty": !content.trimmingCharacters(
                    in: .whitespacesAndNewlines).isEmpty,
                "noDeadRef":
                    !content.contains("attachment://"),
                "hasBom": content.utf8.starts(
                    with: [0xEF, 0xBB, 0xBF]),
                "hasChrome": content.contains(
                    "moment-export-header"),
            ]
            // 分块续读（一期契约）：metaOnly 时不回
            // content、分块参数忽略；pdf/card 只回
            // 元数据不分块（switch 另支）。
            if !metaOnly,
               args["maxBytes"] != nil
                || args["offset"] != nil {
                let maxBytes =
                    (args["maxBytes"] as? NSNumber)?
                        .intValue ?? 131072
                let offset =
                    (args["offset"] as? NSNumber)?
                        .intValue ?? 0
                guard (1024...262144).contains(maxBytes),
                      offset >= 0 else {
                    completion(.failure(.invalidParams(
                        "maxBytes must be 1024...262144 "
                        + "and offset >= 0")))
                    return
                }
                guard let chunk = utf8Slice(
                    content, offset: offset,
                    maxBytes: maxBytes) else {
                    completion(.failure(.invalidParams(
                        "offset out of range or inside "
                        + "a UTF-8 code point")))
                    return
                }
                var out = base(bytes)
                out["content"] = chunk.text
                out["offset"] = offset
                out["returnedBytes"] =
                    chunk.returnedBytes
                if let next = chunk.nextOffset {
                    out["nextOffset"] = next
                }
                out["audit"] = audit
                logDone(bytes, chunk:
                    "\(offset)+\(chunk.returnedBytes)")
                completion(.success(out))
                return
            }
            if !metaOnly,
               bytes > BridgeProto.maxExportBytes {
                completion(.failure(BridgeToolError(
                    code: "export_too_large",
                    message: "export is \(bytes) bytes, "
                        + "over the 512KiB bridge "
                        + "return cap; use offset/maxBytes "
                        + "chunked read or in-app export")))
                return
            }
            var out = base(bytes)
            out["audit"] = audit
            if !metaOnly { out["content"] = content }
            logDone(bytes)
            completion(.success(out))
        case "pdf":
            let maker = PdfMaker()
            retainedPdfMaker = maker
            maker.make(
                ctx: ctx,
                fileName: "export-audit.pdf"
            ) { url in
                retainedPdfMaker = nil
                guard let url,
                      let data = try? Data(
                        contentsOf: url),
                      !data.isEmpty else {
                    DiagLog.shared.log(.error,
                        "BRIDGE export_note pdf failed "
                        + "id=\(id) src=bridge-export")
                    completion(.failure(BridgeToolError(
                        code: "export_failed",
                        message: "pdf export failed")))
                    return
                }
                try? FileManager.default
                    .removeItem(at: url)
                let doc = PDFDocument(data: data)
                let text = doc?.string ?? ""
                var out = base(data.count)
                out["audit"] = [
                    "nonEmpty": data.count > 1000,
                    "pages": doc?.pageCount ?? 0,
                    "hasTitle": item.title.isEmpty
                        || text.contains(item.title),
                ]
                logDone(data.count)
                completion(.success(out))
            }
        default: // card
            let title = item.title.trimmingCharacters(
                in: .whitespacesAndNewlines)
            let resolved = title.isEmpty
                ? Lang.t("editor.untitled") : title
            let texts = ctx.blocks.map {
                EditorModel.plainText(of: $0)
            }
            let sections = ShareCardCore.cardSections(
                from: texts, title: resolved)
            var firstImage: UIImage?
            for block in ctx.blocks {
                guard ["image", "gallery",
                       "imgTextCard", "imageTextRow"]
                    .contains(block.type),
                      let fid = block.fileId
                        ?? (ExportFiles
                            .galleryItems(block).first?[
                                "fileId"] as? String),
                      let entry = ctx.files[fid],
                      entry.isImage,
                      let comma = entry.dataURL
                        .firstIndex(of: ","),
                      let data = Data(base64Encoded:
                        String(entry.dataURL[
                            entry.dataURL.index(
                                after: comma)...])),
                      let decoded = MediaDecode.decode(
                        data, maxPixel: nil)
                else { continue }
                firstImage = decoded
                break
            }
            let image = ShareCardImageComposer.compose(
                title: resolved,
                summary: sections.summary,
                body: sections.body,
                source: Lang.t("share.source"),
                dark: ctx.dark, image: firstImage)
            guard let image,
                  let png = image.pngData(),
                  !png.isEmpty else {
                DiagLog.shared.log(.error,
                    "BRIDGE export_note card failed "
                    + "id=\(id) src=bridge-export")
                completion(.failure(BridgeToolError(
                    code: "export_failed",
                    message: "card export failed")))
                return
            }
            var out = base(png.count)
            out["audit"] = [
                "nonEmpty": png.count > 1000,
                "width": Int(image.size.width),
                "height": Int(image.size.height),
                "hasImage": firstImage != nil,
                "summaryChars": sections.summary.count,
                "bodyChars": sections.body.count,
            ]
            logDone(png.count)
            completion(.success(out))
        }
    }

    /// 块回读形态：文本块回正文/runs/勾选；列表块
    /// 回子项文本；原子块只回类型 + attrs 元信息
    /// （附件只到 fileId/url/name 一层，不回字节）。
    private static func blockDict(
        _ b: BlockState, index: Int) -> [String: Any] {
        var d: [String: Any] = [
            "id": b.id, "index": index, "type": b.type,
        ]
        if b.isText {
            d["text"] = b.text
            if b.type == "todo" { d["checked"] = b.checked }
            if b.type == "heading" { d["level"] = b.level }
            let flushed = b.flushedNode()
            if let runs = flushed["runs"] {
                d["runs"] = runs
            }
        } else if b.isList {
            d["items"] = b.itemStates.map {
                ["id": $0.id, "text": $0.text,
                 "checked": $0.checked] as [String: Any]
            }
        } else {
            let flushed = b.flushedNode()
            let attrs = flushed["attrs"]
                as? [String: Any] ?? [:]
            d["attrs"] = attrs
            if let items = attrs["items"]
                as? [[String: Any]] {
                d["items"] = items.map { it in
                    var m: [String: Any] = [:]
                    for k in ["fileId", "url", "name"]
                    where it[k] is String {
                        m[k] = it[k]
                    }
                    return m
                }
            }
        }
        return d
    }
}

/// docHash：persist 同构的落盘文档（raw 为底、
/// 已知键覆写、doc 键 = flushedNode 序）作规范
/// JSON 的 sha256——与 App 内实际落盘字节口径一
/// 致，写前校验（M2 expectedDocHash）同源。
enum BridgeDocHash {
    static func of(_ item: MemoItem) -> String? {
        var doc = item.raw
        doc["id"] = item.id
        doc["title"] = item.title
        doc["pinned"] = item.pinned
        doc["createdAt"] = item.createdAt
        doc["updatedAt"] = item.updatedAt
        doc["doc"] = item.blocks.map { $0.flushedNode() }
        return BridgeCanonical.sha256Hex(doc)
    }
}
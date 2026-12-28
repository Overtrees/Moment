// ── Moment 扩展正文写工具（阶段三）──
// notes_create / editor_insert_block /
// editor_update_block / editor_set_block_type：
// scope=write（配对勾选默认不授）+ 强制端到端
// 加密帧（BridgeE2E.requiredTools，分发器受理
// 前解帧）。写路与块级结构写同体：guardedMemo
// （idempotencyKey + expectedDocHash 乐观并发）
// → 在席守卫 memo_busy → 快照先行 → flushedNode
// 重组 → Library.persist → 回读校验。
// 块型面：文本族 paragraph/heading/todo/quote/
// callout/codeBlock + 公式 mathBlock/formula +
// 列表 bulleted-list/numbered-list + divider +
// 卡族 musicCard/link-card（url 必填、status
// loading 同粘贴成卡形）/imgTextCard/
// imageTextRow（text 占位同斜杠形，图经附件
// 通道后塞）。image/gallery/attachment/video/
// embedCard 构造不在本面（字节须附件句柄通道，
// iOS 注入未落地，调用回 invalid_params 点名，
// 不造空源卡）。2026-12-28 编辑页 census 补齐
// （docs/EDITOR-COVERAGE-CENSUS.md）：不新造
// 工具，扩既有三件入参面，注册表仍 65 件。

import Foundation

enum BridgeBodyTools {
    static let textTypes: [String] = [
        "paragraph", "heading", "todo", "quote",
        "callout", "codeBlock",
        "mathBlock", "formula",
    ]
    static let listTypes: [String] = [
        "bulleted-list", "numbered-list",
    ]
    /// 卡族：music/link 认 url（+可选 title），
    /// 图文两型认 text（图位留附件通道）。
    static let cardTypes: [String] = [
        "musicCard", "link-card",
        "imgTextCard", "imageTextRow",
    ]
    static var creatableTypes: [String] {
        textTypes + listTypes + cardTypes
            + ["divider"]
    }

    private static func newBlockId() -> String {
        "b-" + UUID().uuidString.prefix(8).lowercased()
    }

    /// 块节点构造单点（参数形 → 规范节点形，
    /// 与斜杠 makeAtomNode 同形）：text 必填于文
    /// 本族；列表认 items[{text,checked}] 或 text
    /// 单项；heading level 钳 1...3；todo checked
    /// 缺省 false；callout variant 五值钳制；
    /// codeBlock lang 经归一单点。
    static func makeNode(
        _ spec: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let type = spec["type"] as? String,
              creatableTypes.contains(type) else {
            return .failure(.invalidParams(
                "block type must be one of "
                + creatableTypes.sorted()
                    .joined(separator: ",")))
        }
        let id = (spec["id"] as? String)
            .flatMap { $0.isEmpty ? nil : $0 }
            ?? newBlockId()
        if type == "divider" {
            return .success(["id": id, "type": type])
        }
        if listTypes.contains(type) {
            var items: [[String: Any]] = []
            if let raw = spec["items"]
                as? [[String: Any]] {
                for it in raw {
                    guard let t = it["text"]
                            as? String else {
                        return .failure(.invalidParams(
                            "list item text required"))
                    }
                    var node: [String: Any] = [
                        "type": "list-item",
                        "children": [["text": t]],
                    ]
                    if let c = it["checked"]
                        as? Bool {
                        node["attrs"] = ["checked": c]
                    }
                    items.append(node)
                }
            } else if let t = spec["text"] as? String {
                items = [[
                    "type": "list-item",
                    "children": [["text": t]],
                ]]
            }
            guard !items.isEmpty else {
                return .failure(.invalidParams(
                    "list block requires items or text"))
            }
            var node: [String: Any] = [
                "id": id, "type": type,
                "children": items,
            ]
            if type == "numbered-list" {
                // 起始号：start>1 落 attrs.start，
                // =1 缺省形不落键（core 同口径）。
                var attrs = [String: Any]()
                if let st = (spec["start"]
                        as? NSNumber)?.intValue,
                   st > 1 {
                    attrs["start"] = st
                }
                node["attrs"] = attrs
            }
            return .success(node)
        }
        if cardTypes.contains(type) {
            if type == "musicCard"
                || type == "link-card" {
                guard let url = spec["url"]
                        as? String,
                      url.hasPrefix("http://")
                        || url.hasPrefix("https://")
                else {
                    return .failure(.invalidParams(
                        "card block requires "
                        + "http(s) url"))
                }
                var node: [String: Any] = [
                    "id": id, "type": type,
                    "url": url,
                    "status": "loading",
                ]
                if let t = spec["title"]
                        as? String, !t.isEmpty {
                    node["title"] = t
                }
                return .success(node)
            }
            // 图文两型：text 占位同斜杠落盘形
            // （node.text），图经附件通道后塞
            // fileId，不在本面造空源图。
            let text = spec["text"] as? String ?? ""
            return .success([
                "id": id, "type": type,
                "text": text,
            ])
        }
        guard let text = spec["text"] as? String else {
            return .failure(.invalidParams(
                "block text required"))
        }
        var node: [String: Any] = [
            "id": id, "type": type,
            "children": [["text": text]],
        ]
        switch type {
        case "heading":
            let lv = (spec["level"] as? NSNumber)?
                .intValue ?? 2
            node["attrs"] = [
                "level": min(3, max(1, lv))]
        case "todo":
            node["attrs"] = [
                "checked": spec["checked"]
                    as? Bool ?? false]
        case "callout":
            let v = (spec["variant"] as? String
                ?? "note").lowercased()
            node["calloutType"] = [
                "note", "warning", "tip",
                "important", "caution",
            ].contains(v) ? v : "note"
        case "codeBlock":
            if let lang = BlockState.normalizeCodeLang(
                spec["lang"] as? String) {
                node["attrs"] = ["lang": lang]
            }
        default:
            break
        }
        return .success(node)
    }

    /// 节点纯文本（更新/转型的正文取材：children
    /// 文本递归，列表子项逐行）。
    static func nodeText(_ node: [String: Any])
        -> String {
        BlockState.atomPlainText(node)
    }

    /// 新建笔记：title 可空、blocks 可空（空则一
    /// 空段落，与 App 新建同形）；pinned 可选。
    /// 落盘后回读在册才算成。
    static func createNote(
        _ args: [String: Any], library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        guard let key = args["idempotencyKey"]
                as? String, !key.isEmpty else {
            return .failure(.invalidParams(
                "idempotencyKey required"))
        }
        var nodes: [[String: Any]] = []
        if let specs = args["blocks"]
            as? [[String: Any]] {
            for spec in specs {
                switch makeNode(spec) {
                case .success(let n): nodes.append(n)
                case .failure(let e):
                    return .failure(e)
                }
            }
        }
        if nodes.isEmpty {
            nodes = [[
                "id": newBlockId(),
                "type": "paragraph",
                "children": [["text": ""]],
            ]]
        }
        let snap: String
        switch BridgeWriteSupport.shared.ensureSnapshot(
            library: library, args: args,
            reason: "notes_create", force: false) {
        case .success(let s): snap = s
        case .failure(let e): return .failure(e)
        }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "m-" + UUID().uuidString
                .prefix(12).lowercased(),
            title: args["title"] as? String ?? "",
            pinned: args["pinned"] as? Bool ?? false,
            createdAt: now, updatedAt: now,
            blocks: nodes.map { BlockState(node: $0) })
        library.persist(item)
        // persist 只更新在册镜像；新篇入列与
        // Library.create 同路（只读态已由分发器
        // 前置门拒，此处恒非只读）。
        if library.memos.firstIndex(
            where: { $0.id == item.id }) == nil {
            library.memos.insert(item, at: 0)
            library.touchMemos()
        }
        guard let after = library.memos.first(
            where: { $0.id == item.id }) else {
            return .failure(BridgeToolError(
                code: "write_outcome_unknown",
                message: "created memo not in "
                    + "library mirror",
                retryable: true))
        }
        var payload = BridgeReadTools.memoSummary(
            library.persistedView(after))
        payload["targetId"] = item.id
        payload["snapshotId"] = snap
        payload["blockOrder"] = after.blocks.map {
            $0.id }
        payload["postDocHash"] =
            BridgeDocHash.of(after) ?? ""
        return .success(payload)
    }

    /// 块写共用守卫链：guardedMemo + 未删 +
    /// 在席拒 + 节点序取出。
    private static func guardedNodes(
        _ args: [String: Any], library: Library
    ) -> Result<(MemoItem, String,
                 [[String: Any]]), BridgeToolError> {
        let item: MemoItem
        let pre: String
        switch BridgeWriteTools.guardedMemo(
            args, library: library) {
        case .success(let v): (item, pre) = v
        case .failure(let e): return .failure(e)
        }
        guard item.deletedAtMs == nil else {
            return .failure(.invalidParams(
                "memo is soft-deleted: \(item.id)"))
        }
        if let busy = BridgeEditorSeat.seatedConflict(
            memoId: item.id, library: library,
            purpose: "body writes on the library "
                + "path") {
            return .failure(busy)
        }
        return .success((
            item, pre,
            item.blocks.map { $0.flushedNode() }))
    }

    private static func commitNodes(
        item: MemoItem, pre: String,
        nodes: [[String: Any]], args: [String: Any],
        library: Library, reason: String,
        extra: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        let snap: String
        switch BridgeWriteSupport.shared.ensureSnapshot(
            library: library, args: args,
            reason: reason, force: false) {
        case .success(let s): snap = s
        case .failure(let e): return .failure(e)
        }
        switch BridgeWriteTools.persistBlocks(
            item: item, nodes: nodes,
            library: library) {
        case .failure(let e):
            return .failure(e)
        case .success(let (after, post)):
            var payload: [String: Any] = [
                "memoId": item.id,
                "targetId": item.id,
                "blockOrder": after.blocks.map {
                    $0.id },
                "docHash": post,
                "preDocHash": pre,
                "postDocHash": post,
                "snapshotId": snap,
            ]
            for (k, v) in extra { payload[k] = v }
            return .success(payload)
        }
    }

    /// 插块：block 参数形同 makeNode；落点
    /// toIndex / beforeBlockId / afterBlockId 三
    /// 选一，缺省文末。
    static func insertBlock(
        _ args: [String: Any], library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        let item: MemoItem
        let pre: String
        var nodes: [[String: Any]]
        switch guardedNodes(args, library: library) {
        case .success(let v):
            (item, pre, nodes) = v
        case .failure(let e): return .failure(e)
        }
        guard let spec = args["block"]
                as? [String: Any] else {
            return .failure(.invalidParams(
                "block required"))
        }
        let node: [String: Any]
        switch makeNode(spec) {
        case .success(let n): node = n
        case .failure(let e): return .failure(e)
        }
        let newId = node["id"] as? String ?? ""
        guard !nodes.contains(where: {
            ($0["id"] as? String) == newId
        }) else {
            return .failure(.invalidParams(
                "block id already exists: \(newId)"))
        }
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
                    message: "no block with id "
                        + before))
            }
            insertAt = t
        } else if let after = args["afterBlockId"]
            as? String {
            guard let t = nodes.firstIndex(where: {
                ($0["id"] as? String) == after
            }) else {
                return .failure(BridgeToolError(
                    code: "block_not_found",
                    message: "no block with id "
                        + after))
            }
            insertAt = t + 1
        } else {
            insertAt = nodes.count
        }
        nodes.insert(node, at: insertAt)
        return commitNodes(
            item: item, pre: pre, nodes: nodes,
            args: args, library: library,
            reason: "editor_insert_block",
            extra: ["blockId": newId,
                    "index": insertAt])
    }

    /// 改块：text/checked/level/variant/lang/
    /// items 逐项可选，至少一项；型不变（转型
    /// 走 editor_set_block_type）。媒体/卡块只
    /// 许改 caption 文本位之外的面一律拒，不冲
    /// 附件字段。
    static func updateBlock(
        _ args: [String: Any], library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        let item: MemoItem
        let pre: String
        var nodes: [[String: Any]]
        switch guardedNodes(args, library: library) {
        case .success(let v):
            (item, pre, nodes) = v
        case .failure(let e): return .failure(e)
        }
        guard let blockId = args["blockId"]
                as? String, !blockId.isEmpty else {
            return .failure(.invalidParams(
                "blockId required"))
        }
        guard let idx = nodes.firstIndex(where: {
            ($0["id"] as? String) == blockId
        }) else {
            return .failure(BridgeToolError(
                code: "block_not_found",
                message: "no block with id \(blockId)"))
        }
        var node = nodes[idx]
        let type = node["type"] as? String ?? ""
        var touched = false
        if listTypes.contains(type),
           let raw = args["items"]
            as? [[String: Any]] {
            var spec: [String: Any] = [
                "type": type, "id": blockId,
                "items": raw,
            ]
            if let s = args["start"] { spec["start"] = s }
            switch makeNode(spec) {
            case .success(let n): node = n
            case .failure(let e):
                return .failure(e)
            }
            touched = true
        } else if textTypes.contains(type) {
            if let text = args["text"] as? String {
                node["children"] = [["text": text]]
                touched = true
            }
            var attrs = node["attrs"]
                as? [String: Any] ?? [:]
            if type == "todo",
               let c = args["checked"] as? Bool {
                attrs["checked"] = c
                touched = true
            }
            if type == "heading",
               let lv = (args["level"] as? NSNumber)?
                .intValue {
                attrs["level"] = min(3, max(1, lv))
                touched = true
            }
            if type == "codeBlock",
               args["lang"] != nil {
                if let lang = BlockState
                    .normalizeCodeLang(
                        args["lang"] as? String) {
                    attrs["lang"] = lang
                } else {
                    attrs.removeValue(forKey: "lang")
                }
                touched = true
            }
            if !attrs.isEmpty { node["attrs"] = attrs }
            if type == "callout",
               let v = args["variant"] as? String {
                let lv = v.lowercased()
                node["calloutType"] = [
                    "note", "warning", "tip",
                    "important", "caution",
                ].contains(lv) ? lv : "note"
                touched = true
            }
        } else if type == "numbered-list",
                  let st = (args["start"]
                      as? NSNumber)?.intValue {
            // 仅改起始号不重建 items（正文保真）。
            var attrs = node["attrs"]
                as? [String: Any] ?? [:]
            if st > 1 { attrs["start"] = st }
            else { attrs.removeValue(forKey: "start") }
            node["attrs"] = attrs
            touched = true
        } else if cardTypes.contains(type)
            || type == "image"
            || type == "gallery" {
            // 卡/媒体既有块只改文本位：图文
            // text、媒体 caption、音乐/链接
            // url+title；fileId/items 等附件
            // 字段恒不动（字节通道不在本面）。
            if type == "imgTextCard"
                || type == "imageTextRow",
               let text = args["text"] as? String {
                node["text"] = text
                touched = true
            }
            if type == "image" || type == "gallery",
               let cap = args["caption"] as? String {
                if cap.isEmpty {
                    node.removeValue(forKey: "caption")
                } else {
                    node["caption"] = cap
                }
                touched = true
            }
            if type == "musicCard"
                || type == "link-card" {
                if let url = args["url"] as? String {
                    guard url.hasPrefix("http://")
                        || url.hasPrefix("https://")
                    else {
                        return .failure(
                            .invalidParams(
                                "card url must be "
                                + "http(s)"))
                    }
                    node["url"] = url
                    node["status"] = "loading"
                    touched = true
                }
                if let t = args["title"] as? String {
                    node["title"] = t
                    touched = true
                }
            }
        }
        guard touched else {
            return .failure(.invalidParams(
                "no updatable field for block type "
                + "\(type) (text/checked/level/"
                + "variant/lang/items/start/"
                + "caption/url/title)"))
        }
        nodes[idx] = node
        return commitNodes(
            item: item, pre: pre, nodes: nodes,
            args: args, library: library,
            reason: "editor_update_block",
            extra: ["blockId": blockId,
                    "index": idx])
    }

    /// 块转型：目标型限 creatableTypes；正文取
    /// 材保真（文本族互转保 text、列表转文本逐
    /// 项换行、文本转列表单项、divider 丢正文
    /// 位与 core 定形同口径）；id 不变。
    static func setBlockType(
        _ args: [String: Any], library: Library
    ) -> Result<[String: Any], BridgeToolError> {
        let item: MemoItem
        let pre: String
        var nodes: [[String: Any]]
        switch guardedNodes(args, library: library) {
        case .success(let v):
            (item, pre, nodes) = v
        case .failure(let e): return .failure(e)
        }
        guard let blockId = args["blockId"]
                as? String, !blockId.isEmpty else {
            return .failure(.invalidParams(
                "blockId required"))
        }
        guard let target = args["type"] as? String,
              creatableTypes.contains(target) else {
            return .failure(.invalidParams(
                "type must be one of "
                + creatableTypes.sorted()
                    .joined(separator: ",")))
        }
        guard let idx = nodes.firstIndex(where: {
            ($0["id"] as? String) == blockId
        }) else {
            return .failure(BridgeToolError(
                code: "block_not_found",
                message: "no block with id \(blockId)"))
        }
        let old = nodes[idx]
        let oldType = old["type"] as? String ?? ""
        var spec: [String: Any] = [
            "type": target, "id": blockId,
        ]
        if listTypes.contains(target) {
            if listTypes.contains(oldType) {
                spec["items"] = (old["children"]
                    as? [[String: Any]] ?? []).map {
                    ["text": nodeText($0)] }
            } else {
                spec["text"] = nodeText(old)
            }
            if let st = args["start"] {
                spec["start"] = st
            }
        } else if target != "divider" {
            if listTypes.contains(oldType) {
                spec["text"] = (old["children"]
                    as? [[String: Any]] ?? [])
                    .map { nodeText($0) }
                    .joined(separator: "\n")
            } else {
                spec["text"] = nodeText(old)
            }
            if let lv = args["level"] {
                spec["level"] = lv
            }
            if let c = args["checked"] {
                spec["checked"] = c
            }
            if let v = args["variant"] {
                spec["variant"] = v
            }
            if let l = args["lang"] {
                spec["lang"] = l
            }
            // 转卡族：url/title 透传（music/link
            // 缺 url 由 makeNode 点名拒，不造空卡）。
            if let u = args["url"] {
                spec["url"] = u
            }
            if let t = args["title"] {
                spec["title"] = t
            }
            if let st = args["start"] {
                spec["start"] = st
            }
        }
        switch makeNode(spec) {
        case .success(let n): nodes[idx] = n
        case .failure(let e): return .failure(e)
        }
        return commitNodes(
            item: item, pre: pre, nodes: nodes,
            args: args, library: library,
            reason: "editor_set_block_type",
            extra: ["blockId": blockId,
                    "fromType": oldType,
                    "toType": target,
                    "index": idx])
    }
}

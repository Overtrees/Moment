// 行内原子全型助手（除表格外全型原子化）：逐型节点形
// 读/写单点（构造/取材/写回/标题键）+ 混排物化本体。
// 型集 MomentBlockKind、面渲染 MomentMdFace、分流
// Slash*、物化接入面 MomentEditorModelMdHandoff。
import Foundation

extension BlockState {
    /// 原子标题级别（attrs.level 优先；别名型
    /// heading1/2/3 取尾数字；钳 1...3）。
    static func atomLevel(_ c: [String: Any]) -> Int {
        if let l = (c["attrs"] as? [String: Any])?["level"] as? Int {
            return min(3, max(1, l))
        }
        switch c["type"] as? String {
        case "heading1": return 1
        case "heading3": return 3
        default: return 2
        }
    }

    /// 原子待办勾选（attrs.checked，块级 todo 同读法）。
    static func atomChecked(_ c: [String: Any]) -> Bool {
        (c["attrs"] as? [String: Any])?["checked"] as? Bool ?? false
    }

    /// 原子有序起始号（attrs.start，缺省 1）。
    static func atomStart(_ c: [String: Any]) -> Int {
        let s = (c["attrs"] as? [String: Any])?["start"] as? Int ?? 1
        return max(1, s)
    }

    /// 原子媒体件数（gallery items 计数；image/
    /// imageTextRow 有源记 1、无源 0）。
    static func atomMediaCount(_ c: [String: Any]) -> Int {
        let attrs = c["attrs"] as? [String: Any]
        if let items = attrs?["items"] as? [[String: Any]] {
            return items.count
        }
        let has = (attrs?["fileId"] as? String) != nil
            || (attrs?["url"] as? String) != nil
            || (attrs?["src"] as? String) != nil
            || (c["fileId"] as? String) != nil
        return has ? 1 : 0
    }

    /// 原子正文取材单点（子编辑草稿/面文/导出共用）：
    /// divider 取装饰字（attrs.text）、媒体取说明
    /// （imageTextRow 顶层 text/caption、image/gallery
    /// attrs.caption）、其余递归纯文本（列表子递归同账）。
    static func atomBodyText(_ c: [String: Any]) -> String {
        switch BlockKind.canonicalAtomType(c) {
        case "divider":
            return (c["attrs"] as? [String: Any])?["text"] as? String
                ?? c["text"] as? String ?? ""
        case "image", "gallery":
            // 说明认顶层 caption（core 头 JSON 字段面），
            // attrs.caption 旧形兼容读。
            let cap = (c["caption"] as? String)
                ?? (c["attrs"] as? [String: Any])?["caption"] as? String ?? ""
            return cap.isEmpty ? atomPlainText(c) : cap
        case "imageTextRow":
            // 正文认 children 文本（core 同形），顶层
            // text/caption 存量兼容读。
            let inner = atomPlainText(c)
            return inner.isEmpty
                ? ((c["text"] as? String) ?? (c["caption"] as? String) ?? "")
                : inner
        default:
            return atomPlainText(c)
        }
    }

    /// 空草稿整删型集：正文型清空 = 整删原子；divider/
    /// 媒体无正文语义，空草稿 = 去装饰/去说明、原子
    /// 保留（删除走键盘整删）。
    static func atomEmptyDeletes(_ c: [String: Any]) -> Bool {
        switch BlockKind.canonicalAtomType(c) {
        case "divider", "image", "gallery", "imageTextRow":
            return false
        default:
            return true
        }
    }

    /// 子编辑面板标题语言键（斜杠项键单源）。
    static func atomTitleKey(_ c: [String: Any]) -> String {
        switch BlockKind.canonicalAtomType(c) {
        case "callout": return "slash.callout"
        case "codeBlock": return "slash.code_block"
        case "heading":
            return "slash.heading\(atomLevel(c))"
        case "todo": return "slash.todo"
        case "bulleted-list": return "slash.bullet_list"
        case "numbered-list": return "slash.number_list"
        case "mathBlock": return "slash.math_block"
        case "formula": return "slash.formula"
        case "divider": return "slash.divider"
        case "image": return "slash.image"
        case "gallery": return "slash.gallery"
        case "imageTextRow": return "slash.image_text_row"
        default: return "slash.quote"
        }
    }

    /// 原子节点构造（斜杠 act → 规范节点形，
    /// makeInlineAtom 本体）：heading 落
    /// attrs.level、todo 落 attrs.checked=false、
    /// 列表落 list-item 子（块级同形）、媒体落
    /// 空源占位（image attrs 空、gallery items
    /// 空列、imageTextRow text=说明）、divider
    /// 装饰字落 attrs.text（空则无 attrs）。
    static func makeAtomNode(act: String,
                             body: String,
                             variant: String,
                             id: String?,
                             children: [[String: Any]]? = nil,
                             lang: String? = nil)
        -> [String: Any] {
        var n: [String: Any] = [
            "id": id ?? "a-" + UUID().uuidString
                .prefix(8).lowercased(),
        ]
        // children 位（线 I3 标记构造器）：升格正文
        // 带标记 children 直入，缺省单文本节点。
        func kids() {
            n["children"] = children ?? [["text": body]]
        }
        switch act {
        case "heading1", "heading2", "heading3",
             "heading":
            n["type"] = "heading"
            let lv = act == "heading1" ? 1
                : act == "heading3" ? 3 : 2
            n["attrs"] = ["level": lv]
            kids()
        case "todo":
            n["type"] = "todo"
            n["attrs"] = ["checked": false]
            kids()
        case "bulletList", "bulleted-list":
            n["type"] = "bulleted-list"
            n["children"] = [[
                "type": "list-item",
                "children": children ?? [["text": body]],
            ]]
        case "numberList", "numbered-list":
            n["type"] = "numbered-list"
            // start=1 缺省形不落键（core 同口径）。
            n["attrs"] = [String: Any]()
            n["children"] = [[
                "type": "list-item",
                "children": children ?? [["text": body]],
            ]]
        case "mathBlock", "formula":
            n["type"] = act
            kids()
        case "divider":
            // 无内文型（core 定形）：装饰分割线维持
            // 块级，原子不带 attrs.text。
            n["type"] = "divider"
        case "image":
            n["type"] = "image"
            n["attrs"] = [String: Any]()
            if !body.isEmpty { n["caption"] = body }
        case "gallery":
            n["type"] = "gallery"
            n["attrs"] = ["items": [[String: Any]]()]
            if !body.isEmpty { n["caption"] = body }
        case "imageTextRow":
            n["type"] = "imageTextRow"
            n["attrs"] = [String: Any]()
            n["children"] = children ?? [["text": body]]
        case "callout":
            n["type"] = "callout"
            n["calloutType"] = variant
            kids()
        case "codeBlock":
            n["type"] = "codeBlock"
            // 语言落 attrs.lang（归一单点）；无语言
            // 不落 attrs 键与存量逐字一致。
            if let l = normalizeCodeLang(lang) {
                n["attrs"] = ["lang": l]
            }
            kids()
        default:
            // quote 及未知 act 兜底原形。
            n["type"] = act
            kids()
        }
        return n
    }

    /// 原子正文写回单点（子编辑提交/占位合并回收
    /// 共用）：身份 id 与未编辑字段（媒体 items/
    /// fileId、callout 变体外字段）全保，逐型只换
    /// 正文位；level/checked/start/variant/lang 由
    /// 子编辑会话传入（nil = 不动，lang 空串=清除）。
    static func atomWithBody(
        _ atom: [String: Any], body: String,
        level: Int? = nil, checked: Bool? = nil,
        start: Int? = nil, variant: String? = nil,
        lang: String? = nil,
        children: [[String: Any]]? = nil) -> [String: Any] {
        // children 非 nil = 草稿物化标记节点（I4）。
        let kids = children ?? [["text": body]]
        var n = atom
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        switch BlockKind.canonicalAtomType(atom) {
        case "heading":
            n["type"] = "heading"
            attrs["level"] = min(3, max(1, level ?? atomLevel(atom)))
            n["attrs"] = attrs
            n["children"] = kids
            n.removeValue(forKey: "text")
        case "todo":
            attrs["checked"] = checked ?? atomChecked(atom)
            n["attrs"] = attrs
            n["children"] = kids
            n.removeValue(forKey: "text")
        case "bulleted-list", "numbered-list":
            // 保 list-item 形：首子为 list-item
            // 时只换其 children，余形直换。
            if var first = (n["children"]
                as? [[String: Any]])?.first,
               first["type"] as? String
                   == "list-item" {
                first["children"] = kids
                n["children"] = [first]
            } else {
                n["children"] = kids
            }
            n.removeValue(forKey: "text")
            if BlockKind.canonicalAtomType(atom) == "numbered-list" {
                let st = max(1, start ?? atomStart(atom))
                if st > 1 { attrs["start"] = st }
                else { attrs.removeValue(forKey: "start") }
                n["attrs"] = attrs
            }
        case "divider":
            // 无内文型：写回恒剥装饰位（core validate
            // 口径，装饰维持块级）。
            n["type"] = "divider"
            attrs.removeValue(forKey: "text")
            n["attrs"] = attrs.isEmpty ? nil : attrs
            n.removeValue(forKey: "children")
            n.removeValue(forKey: "text")
        case "image", "gallery":
            attrs.removeValue(forKey: "caption")
            n["attrs"] = attrs
            if body.isEmpty {
                n.removeValue(forKey: "caption")
            } else {
                n["caption"] = body
            }
        case "imageTextRow":
            n["children"] = kids
            n.removeValue(forKey: "text")
        case "callout":
            if let variant { n["calloutType"] = variant }
            n["children"] = kids
            n.removeValue(forKey: "text")
        case "codeBlock":
            // lang nil=保原值、空串=清除、值=归一落
            // attrs.lang（子编辑 chip 单点）。
            if let lang {
                if let l = normalizeCodeLang(lang) {
                    attrs["lang"] = l
                } else {
                    attrs.removeValue(forKey: "lang")
                }
                n["attrs"] = attrs.isEmpty ? nil : attrs
            }
            n["children"] = [["text": body]]
            n.removeValue(forKey: "text")
        default:
            n["children"] = kids
            n.removeValue(forKey: "text")
        }
        return n
    }
}

extension EditorModel {
    /// 原子斜杠项集（除表格外全型，2026-12-12 裁
    /// 定）：段内有他文走行内原子、空段/整段选区回
    /// 块级本体（forge/媒体块/公式字面包裹），分流
    /// 判据 shouldInsertInlineAtom 单点。table 不入
    /// 集（段中拆段保文本）；卡块冻结不入。空段首
    /// 插例外见 emptyHeadAtomActs。
    static var atomSlashActs: Set<String> {
        ["quote", "callout", "codeBlock",
         "heading1", "heading2", "heading3",
         "todo", "bulletList", "numberList",
         "mathBlock", "formula", "divider",
         "image", "gallery", "imageTextRow"]
    }

    /// 空段首插产原子集（Web EMPTY_HEAD_ATOM_
    /// ACTS 同口径）：空段落 forge 骨架占整行
    /// 无同行槽（日志 14:28:30）。标题/列表/
    /// 待办不入集（Web 三型定案 1ad6bacf，
    /// SLASHHEAD 改判）：层级/多项续行编号/
    /// 勾选即身份，原子+面板破坏之；空段保
    /// forge 续行，混排靠再斜杠逐项升格保
    /// checked/start。表格/分隔/媒体不入。
    static var emptyHeadAtomActs: Set<String> {
        ["quote", "callout", "codeBlock",
         "formula", "mathBlock"]
    }

    /// runs 字符区间切片（拆段保文本：标记/_atom
    /// 身份随段走，边界 run 切分复制）。
    func sliceRuns(_ runs: [[String: Any]],
                   from: Int, to: Int) -> [[String: Any]] {
        var out: [[String: Any]] = []
        var pos = 0
        for r in runs {
            let t = r["text"] as? String ?? ""
            let rl = t.count
            let segS = max(pos, from)
            let segE = min(pos + rl, to)
            if segS < segE {
                var nr = r
                nr["text"] = String(t.dropFirst(segS - pos)
                    .prefix(segE - segS))
                out.append(nr)
            }
            pos += rl
        }
        return out
    }

    /// table 段中拆段保文本（表格恒块级）：触发段有
    /// 他文时不整段 forge 吞文——token 剥离后按落点
    /// 拆前后段（原文 runs 逐字保、原子身份随段），
    /// 中间插表格骨架段（选区文入表头、余种子表头
    /// 同 forge 空段形），空侧不留空段。落焦表格段
    /// 种子选中。仅顶层 paragraph/todo 宿主；其余回
    /// false 走既有 forge。
    func splitSegmentForTable(_ b: BlockState) -> Bool {
        guard b.type == "paragraph" || b.type == "todo",
              let idx = blocks.firstIndex(where: { $0 === b })
        else { return false }
        removeRunRange(b, start: slashTokenStart, len: slashTokenLen)
        var (s, l) = adjustedSel(
            slashSelStart, slashSelLen,
            tokenStart: slashTokenStart, tokenLen: slashTokenLen)
        (s, l) = trimmedSel(b, s, l)
        // 选区含原子不压平入表头（F2-3）：选区
        // 文随前后段保全、表格按落点拆段插入。
        if l > 0, sliceRuns(b.runs, from: s,
                            to: s + l).contains(
                where: { $0["_atom"] != nil }) {
            DiagLog.shared.log(.info,
                "EDIT atom table split "
                + "sel-atom-preserve \(b.id)")
            l = 0
            s = slashTokenStart
        }
        // 前后段含原子+字面先物化（F2-2），选区/
        // 落点按映射表换算。
        var tokAt = slashTokenStart
        if let map = materializeAtomSegment(b) {
            if l > 0 {
                (s, l) = mapMixRange(
                    map, start: s, len: l)
            }
            tokAt = mapMixOffset(map, tokAt)
        }
        let total = b.text.count
        let cut = l > 0 ? s
            : max(0, min(tokAt, total))
        let before = sliceRuns(b.runs, from: 0,
                               to: cut)
        let after = sliceRuns(
            b.runs, from: l > 0 ? s + l : cut,
            to: total)
        let selText = l > 0
            ? sliceRuns(b.runs, from: s, to: s + l)
                .compactMap {
                    ($0["_atom"] as? [String: Any])
                        .map(BlockState.atomBodyText)
                        ?? $0["text"] as? String
                }.joined()
                .trimmingCharacters(
                    in: .whitespacesAndNewlines)
            : ""
        let seed1 = selText.isEmpty
            ? Lang.t(SlashCmds.spec("table")?
                .seedKey ?? "")
            : selText
                .replacingOccurrences(of: "|",
                                      with: "\\|")
        let seed2 = Lang.t("editor.table_col2")
        let tableRuns: [[String: Any]] = [
            ["text": "| **\(seed1)** | **\(seed2)** |"],
            ["text": "\n"],
            ["text": "| --- | --- |"],
            ["text": "\n"],
            ["text": "|  |  |"],
        ]
        func paraBlock(
            _ runs: [[String: Any]]) -> BlockState {
            let p = BlockState(node: [
                "id": "b-" + UUID().uuidString
                    .prefix(8).lowercased(),
                "type": "paragraph",
                "children": BlockState
                    .childrenFrom(runs: runs),
            ])
            p.runs = runs
            p.text = runs.compactMap {
                $0["text"] as? String }.joined()
            return p
        }
        func nonEmpty(_ runs: [[String: Any]])
            -> Bool {
            runs.contains {
                !(($0["text"] as? String ?? "")
                    .trimmingCharacters(
                        in: .whitespacesAndNewlines)
                    .isEmpty)
                    || $0["_atom"] != nil
            }
        }
        let table = paraBlock(tableRuns)
        var insert: [BlockState] = []
        if nonEmpty(before) {
            // 触发块留作前段（身份/落点账不断）。
            b.runs = before
            b.text = before.compactMap {
                $0["text"] as? String }.joined()
            b.node = ["id": b.id,
                      "type": "paragraph",
                      "children": BlockState
                        .childrenFrom(runs: before)]
            b.checked = false
            b.nodeVersion += 1
            insert.append(table)
        } else {
            // 无前段：触发块本体变表格段。
            b.runs = tableRuns
            b.text = table.text
            b.node = ["id": b.id,
                      "type": "paragraph",
                      "children": BlockState
                        .childrenFrom(runs: tableRuns)]
            b.checked = false
            b.nodeVersion += 1
        }
        if nonEmpty(after) {
            insert.append(paraBlock(after))
        }
        blocks.insert(contentsOf: insert,
                      at: idx + 1)
        let focus = nonEmpty(before) ? table : b
        noteFocusSessionBegan(focus.id)
        focusBlockId = focus.id
        focusCaretEnd = false
        pendingCaretOffset = 4
        pendingSelectionLength = seed1.count
        DiagLog.shared.log(.info,
            "EDIT atom table split \(b.id) "
            + "before=\(nonEmpty(before) ? 1 : 0) "
            + "after=\(nonEmpty(after) ? 1 : 0) "
            + "sel=\(l > 0 ? 1 : 0)")
        return true
    }
}

extension EditorModel {
    /// 原子整选打字拦截：选区恰罩一枚原子格时
    /// 打字/组字/粘贴进子编辑作草稿，不替换销
    /// 毁胶囊。回车/退格/罩原子+他文不拦。双协
    /// 调器 shouldChange 共用，组字期亦先判。
    func interceptAtomSelectionEdit(
        block: BlockState, range: NSRange,
        replacement: String) -> Bool {
        guard range.length == 1,
              !replacement.isEmpty,
              replacement != "\n",
              atomEdit == nil
        else { return false }
        let ns = block.text as NSString
        guard range.location >= 0,
              range.location < ns.length,
              ns.substring(with: range)
                  == BlockState.atomPlaceholder
        else { return false }
        let charOff = ns.substring(
            to: range.location).count
        var pos = 0
        var atom: [String: Any]?
        for r in block.runs {
            let rl = (r["text"] as? String ?? "").count
            if pos == charOff,
               let a = r["_atom"] as? [String: Any],
               BlockState.isInlineAtom(a) {
                atom = a
                break
            }
            pos += rl
        }
        guard let atom else { return false }
        openAtomEdit(block: block, atom: atom)
        guard atomEdit != nil else { return false }
        atomEdit?.draft = replacement
        DiagLog.shared.log(.info,
            "EDIT atom select-type intercept "
            + "\(block.id) type=\(atomEdit?.type ?? "")"
            + " len=\(replacement.count)")
        return true
    }

    /// 斜杠触发字符消费守卫：零长 token 而落点
    /// 前恰有词界 / 时并入剥离；词中 / 不吞。
    func consumeSlashTriggerIfNeeded(
        _ b: BlockState) {
        guard slashTokenLen == 0, slashSelLen == 0,
              slashTokenStart > 0
        else { return }
        let chars = Array(b.text)
        let i = slashTokenStart - 1
        guard i < chars.count, chars[i] == "/"
        else { return }
        let prevOK = i == 0
            || chars[i - 1].isWhitespace
            || String(chars[i - 1])
                == BlockState.atomPlaceholder
        guard prevOK else { return }
        slashTokenStart = i
        slashTokenLen = 1
        DiagLog.shared.log(.info,
            "EDIT slash trigger consume \(b.id) "
            + "at=\(i)")
    }
}

extension EditorModel {
    /// MD 骨架升格混排（Web promote_skeleton_
    /// atoms 同口径）：骨架先逐项升格原子再与
    /// 新原子混排；令牌段首新原子居前、其余
    /// 居后。表格/多行代码/H4-6 回 false。
    func promoteSkeletonAtom(
        _ act: String, on b: BlockState,
        seed: String, via: String) -> Bool {
        guard b.type == "paragraph",
              slashSelLen == 0,
              !b.runs.contains(where: {
                  ($0["_atom"] as? [String: Any])
                      .map(BlockState.isInlineAtom)
                      == true
              })
        else { return false }
        let kind = mdKind(for: b)
        // 短引用骨架（> 甲）分类守卫判 none——
        // 骨架意图仍在，原始形升格不回字面。
        let trimmed = b.text.trimmingCharacters(
            in: .whitespacesAndNewlines)
        let shortQuote = kind == "none"
            && trimmed.hasPrefix(">")
            && !trimmed.hasPrefix("> [!")
        guard ["quote", "callout", "heading",
               "list", "code", "divider"]
                .contains(kind) || shortQuote
        else { return false }
        // token 已由 applyInlineAtomSlash 预剥，
        // slashTokenStart 为剥前落点。
        let tokAt = slashTokenStart
        // 剥 token 后重判：骨架正文行集（token
        // 不入正文）；短引用走原始形。
        let hostAct: String
        var body = ""
        // 升格正文标记 children（线 I3）：strip
        // runs 已带标记、逐行 childrenFrom 保真，
        // 不再 lineText 压平丢标记；code/divider
        // 字面/无文型恒 nil。
        var bodyChildren: [[String: Any]]? = nil
        var variant = "note"
        var hosts: [[String: Any]] = []
        var codeLang: String? = nil
        if shortQuote {
            hostAct = "quote"
            let t = b.text.trimmingCharacters(
                in: .whitespacesAndNewlines)
            body = String(t.dropFirst())
                .trimmingCharacters(
                    in: .whitespaces)
            guard !body.isEmpty else { return false }
            bodyChildren = Self.markedChildren(body)
        } else {
            guard let strip = stripMdContent(b)
            else { return false }
            let lineText = { (lr: [[String: Any]]) in
                lr.compactMap {
                    $0["text"] as? String
                }.joined()
            }
            // strip runs → children：只留数据键
            // （runin/kvChip 呈现键不入数据）。
            let lineKids = {
                (lr: [[String: Any]])
                    -> [[String: Any]] in
                let keys: Set<String> = [
                    "text", "bold", "italic",
                    "underline", "strikethrough",
                    "code", "highlight", "wiki",
                    "sup", "sub", "_link", "_atom",
                ]
                return BlockState.childrenFrom(
                    runs: lr.map { r in
                        r.filter { keys.contains($0.key) }
                    })
            }
            let linesKids = {
                (lines: [(runs: [[String: Any]],
                          checked: Bool?)])
                    -> [[String: Any]] in
                var out: [[String: Any]] = []
                for (idx, line) in lines.enumerated() {
                    if idx > 0 {
                        out.append(["text": "\n"])
                    }
                    out += lineKids(line.runs)
                }
                return out.isEmpty
                    ? [["text": ""]] : out
            }
            switch kind {
            case "quote":
                hostAct = "quote"
                body = strip.lines.map {
                    lineText($0.runs)
                }.joined(separator: "\n")
                bodyChildren = linesKids(strip.lines)
            case "callout":
                hostAct = "callout"
                body = strip.lines.map {
                    lineText($0.runs)
                }.joined(separator: "\n")
                bodyChildren = linesKids(strip.lines)
                if let h = strip.calloutHeader,
                   let s = h.range(of: "[!"),
                   let e = h.range(
                       of: "]",
                       range: s.upperBound..<h.endIndex) {
                    variant = String(
                        h[s.upperBound..<e.lowerBound])
                        .lowercased()
                }
            case "heading":
                let hashes = b.text.prefix(
                    while: { $0 == "#" }).count
                guard (1...3).contains(hashes)
                else { return false }
                hostAct = "heading\(hashes)"
                body = strip.lines.first.map {
                    lineText($0.runs) } ?? ""
                bodyChildren = strip.lines.first.map {
                    lineKids($0.runs) }
            case "list":
                // 逐项单项原子（Web 定案）：多项
                // 塞一原子丢余项/待办串型；逐项
                // 保 checked、编号 start 递增。
                hostAct = "list"
                for (i, line) in
                    strip.lines.enumerated() {
                    let act = line.checked != nil
                        ? "todo"
                        : strip.listStart != nil
                            ? "numberList"
                            : "bulletList"
                    var n = BlockState.makeInlineAtom(
                        type: act,
                        children: lineKids(line.runs))
                    var attrs = n["attrs"]
                        as? [String: Any] ?? [:]
                    if let c = line.checked {
                        attrs["checked"] = c
                    }
                    if act == "numberList" {
                        let st = (strip.listStart
                            ?? 1) + i
                        if st > 1 {
                            attrs["start"] = st
                        }
                    }
                    if !attrs.isEmpty {
                        n["attrs"] = attrs
                    }
                    hosts.append(n)
                }
            case "code":
                body = strip.lines.map {
                    lineText($0.runs)
                }.joined(separator: "\n")
                guard !body.contains("\n")
                else { return false }
                hostAct = "codeBlock"
                // 围栏开行 info 首词收语言（I2）。
                codeLang = BlockState.normalizeCodeLang(
                    strip.codeFence.map {
                        String($0.drop(while: {
                            $0 == "`" || $0 == "~"
                        }))
                    })
            default:
                hostAct = "divider"
            }
        }
        var host = BlockState.makeInlineAtom(
            type: hostAct, text: body,
            variant: variant, children: bodyChildren,
            lang: codeLang)
        let node = BlockState.makeInlineAtom(
            type: act, text: seed)
        let hostRuns = (hosts.isEmpty
            ? [host] : hosts).map {
            BlockState.inlineAtomRun($0) }
        let newRun = BlockState.inlineAtomRun(node)
        // 落点正文首感知（线X项2）：≤ 正文首居
        // 前、其后居后；旧 tokAt==0 二分使正文
        // 首落点恒居宿主后。
        let bodyStart = Self.skeletonBodyStart(
            text: b.text, kind: kind,
            shortQuote: shortQuote)
        let before = tokAt < bodyStart
            || (tokAt == bodyStart
                && bodyStart < b.text.count)
        b.runs = before
            ? [newRun] + hostRuns
            : hostRuns + [newRun]
        b.text = b.runs.compactMap {
            $0["text"] as? String }.joined()
        b.node = ["id": b.id, "type": "paragraph",
                  "children": BlockState
                    .childrenFrom(runs: b.runs)]
        b.checked = false
        b.nodeVersion += 1
        if editingBlockId == b.id {
            editingBlockId = nil
        }
        focusBlockId = b.id
        focusCaretEnd = false
        pendingCaretOffset =
            before ? 1 : hostRuns.count + 1
        pendingSelectionLength = 0
        DiagLog.shared.log(.info,
            "EDIT atom skeleton-promote \(hostAct)"
            + "+\(act) \(b.id) via=\(via)"
            + " tokAt=\(tokAt)")
        return true
    }
}

// 原子草稿/身份扩展（线 I4，合流自 Handoff 迁入
// 本文件按作用归位：Handoff 已载 I3 物化本体，
// 体量锁 1000 无豁免）。
extension BlockState {
    /// 文本型原子集（core is_text_atom_type 同
    /// 口径）：children 为行内标记节点、子编辑
    /// 草稿走字面标记形；字面型/无内文型草稿
    /// 恒纯文本不解标记。
    static func isTextAtom(_ c: [String: Any]) -> Bool {
        ["quote", "callout", "heading", "todo",
         "bulleted-list", "numbered-list",
         "imageTextRow"].contains(
            BlockKind.canonicalAtomType(c) ?? "")
    }

    /// 原子子编辑草稿单点（I4，core atom_body_
    /// draft 同口径）：文本型 children 标记折字
    /// 面形（**粗**/*斜*/~~删~~/`码`/<u>线</u>/
    /// [链](url)，高亮 == 原样），旧口径草稿 =
    /// 纯文本、提交单文本节点回写压平标记。列
    /// 表取首项 children，余型回 atomBodyText。
    static func atomDraftText(_ c: [String: Any])
        -> String {
        let ty = BlockKind.canonicalAtomType(c) ?? ""
        if ty == "bulleted-list"
            || ty == "numbered-list",
           let first = (c["children"]
               as? [[String: Any]])?.first,
           first["type"] as? String == "list-item" {
            return draftFromChildren(
                first["children"]
                    as? [[String: Any]] ?? [])
        }
        if isTextAtom(c),
           let kids = c["children"]
               as? [[String: Any]], !kids.isEmpty {
            return draftFromChildren(kids)
        }
        return atomBodyText(c)
    }

    private static func draftFromChildren(
        _ kids: [[String: Any]]) -> String {
        var out = ""
        for n in kids { draftNode(n, into: &out) }
        return out
    }

    private static func draftNode(
        _ n: [String: Any], into out: inout String) {
        if n["type"] as? String == "link" {
            var inner = ""
            for k in n["children"]
                as? [[String: Any]] ?? [] {
                draftNode(k, into: &inner)
            }
            if inner.isEmpty {
                inner = atomPlainText(n)
            }
            let url = n["url"] as? String
                ?? (n["attrs"] as? [String: Any])?[
                    "url"] as? String ?? ""
            let wrapped = url.contains(
                where: { ") \t\n".contains($0) })
                ? "<\(url)>" : url
            out += "[\(inner)](\(wrapped))"
            return
        }
        if let text = n["text"] as? String {
            if text.isEmpty { return }
            // highlight 字段键折 == 字面草稿（I1
            // 字段规范形，提交经 MD 解析回字段）。
            var marks: [(String, String)] = []
            if n["underline"] as? Bool == true {
                marks.append(("<u>", "</u>"))
            }
            if n["bold"] as? Bool == true {
                marks.append(("**", "**"))
            }
            if n["italic"] as? Bool == true {
                marks.append(("*", "*"))
            }
            if n["strikethrough"] as? Bool == true {
                marks.append(("~~", "~~"))
            }
            if n["highlight"] as? Bool == true {
                marks.append(("==", "=="))
            }
            let isCode = n["code"] as? Bool == true
            for (i, line) in text.split(
                separator: "\n",
                omittingEmptySubsequences: false
            ).enumerated() {
                if i > 0 { out += "\n" }
                let s = String(line)
                let core = s.trimmingCharacters(
                    in: .whitespaces)
                if core.isEmpty
                    || (marks.isEmpty && !isCode) {
                    out += s
                    continue
                }
                let lead = String(s.prefix(
                    while: { $0.isWhitespace }))
                let trail = String(s.reversed().prefix(
                    while: { $0.isWhitespace })
                    .reversed())
                // code 逐行定界（core draft_wrapped
                // 同口径）：含反引号双定界，core 以
                // 反引号起止再加空格 padding。
                var lineMarks = marks
                if isCode {
                    if core.contains("`") {
                        let pad = core.hasPrefix("`")
                            || core.hasSuffix("`")
                        lineMarks.append(pad
                            ? ("`` ", " ``")
                            : ("``", "``"))
                    } else {
                        lineMarks.append(("`", "`"))
                    }
                }
                out += lead
                    + lineMarks.map { $0.0 }.joined()
                    + core
                    + lineMarks.reversed()
                        .map { $0.1 }.joined()
                    + trail
            }
            return
        }
        for k in n["children"]
            as? [[String: Any]] ?? [] {
            draftNode(k, into: &out)
        }
    }

    /// 草稿 → 原子 children（core draft_to_atom_
    /// children 同口径）：逐行经 core MD 行内解
    /// 析 FFI 物化标记/link，手打标记同路成形；
    /// 解析出嵌套 typed 节点（[[moment-…]] 不
    /// 许嵌套）或整行被骨架吞没（# 题/> 引）
    /// 时该行回字面文本，不吞字不嵌套。
    static func atomChildrenFromDraft(
        _ draft: String) -> [[String: Any]] {
        var out: [[String: Any]] = []
        func pushText(_ t: String) {
            if t.isEmpty { return }
            if var last = out.last,
               last["type"] == nil,
               last.count == 1,
               let lt = last["text"] as? String {
                last["text"] = lt + t
                out[out.count - 1] = last
            } else {
                out.append(["text": t])
            }
        }
        for (i, line) in draft.split(
            separator: "\n",
            omittingEmptySubsequences: false
        ).enumerated() {
            if i > 0 { pushText("\n") }
            let s = String(line)
            if s.isEmpty { continue }
            let json = inlineAtomMdLineChildrenJson(
                line: s)
            let parsed = (try? JSONSerialization
                .jsonObject(with: Data(json.utf8)))
                as? [[String: Any]] ?? []
            let nested = parsed.contains {
                let t = $0["type"] as? String
                return t != nil && t != "link"
            }
            if nested || parsed.isEmpty {
                pushText(s)
            } else {
                for n in parsed {
                    if n["type"] == nil,
                       n.count == 1,
                       let t = n["text"] as? String {
                        pushText(t)
                    } else {
                        out.append(n)
                    }
                }
            }
        }
        return out.isEmpty ? [["text": ""]] : out
    }
}

extension EditorModel {
    /// 选区含既有原子判据（I4 套用保身份单点）：
    /// 字符区间内任一 _atom run 即真。
    func selContainsAtom(_ b: BlockState,
                         start: Int, len: Int) -> Bool {
        len > 0 && sliceRuns(b.runs, from: start,
                             to: start + len)
            .contains { $0["_atom"] != nil }
    }

    /// 子编辑写回节点（I4）：未改草稿原 children
    /// 逐字保（只换变体/级别/勾选/起始号），改
    /// 过的文本型草稿物化标记 children，字面型
    /// 纯文本回写。决策记行供 Diag 对账。
    func atomEditNode(orig: [String: Any],
                      draft: String, origDraft: String,
                      level: Int, checked: Bool,
                      start: Int, variant: String,
                      lang: String? = nil)
        -> [String: Any] {
        let unchanged = draft == origDraft
        let kids: [[String: Any]]? = unchanged
            ? (orig["children"] as? [[String: Any]])
            : (BlockState.isTextAtom(orig)
               ? BlockState.atomChildrenFromDraft(draft)
               : nil)
        DiagLog.shared.log(.info,
            "EDIT atom draft commit type="
            + "\(BlockKind.canonicalAtomType(orig) ?? "")"
            + " unchanged=\(unchanged ? 1 : 0)"
            + " kids=\(kids?.count ?? -1)" + " src=editor-atom")
        // 列表未改：children 为 list-item 集，
        // atomWithBody 会把 kids 落首项内——未改
        // 时传首项 children 保形。
        var effKids = kids
        let ty = BlockKind.canonicalAtomType(orig)
        if unchanged,
           ty == "bulleted-list"
               || ty == "numbered-list",
           let first = kids?.first,
           first["type"] as? String == "list-item" {
            effKids = first["children"]
                as? [[String: Any]]
        }
        return BlockState.atomWithBody(
            orig, body: draft, level: level,
            checked: checked, start: start,
            variant: variant, lang: lang,
            children: effKids)
    }
}


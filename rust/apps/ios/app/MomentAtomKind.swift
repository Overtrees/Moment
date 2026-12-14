// 行内原子全型助手（2026-12-12 用户裁定：除
// 表格外全型原子化同行混排）：逐型节点形读/
// 写单点——构造（斜杠 act → 规范节点）、正文
// 取材（子编辑草稿/面文）、写回（子编辑提交/
// 占位合并回收共用，身份与未编辑字段全保）、
// 子编辑标题键。型集登记在 MomentBlockKind
// （inlineAtomTypes/别名），面渲染在
// MomentMdFace InlineAtomFace，分流在
// MomentEditorModelSlash*。
import Foundation

extension BlockState {
    /// 原子标题级别（attrs.level 优先；别名型
    /// heading1/2/3 取尾数字；钳 1...3）。
    static func atomLevel(_ c: [String: Any]) -> Int {
        if let l = (c["attrs"] as? [String: Any])?[
            "level"] as? Int {
            return min(3, max(1, l))
        }
        switch c["type"] as? String {
        case "heading1": return 1
        case "heading3": return 3
        default: return 2
        }
    }

    /// 原子待办勾选（attrs.checked，块级 todo
    /// 同读法）。
    static func atomChecked(_ c: [String: Any]) -> Bool {
        (c["attrs"] as? [String: Any])?["checked"]
            as? Bool ?? false
    }

    /// 原子有序起始号（attrs.start，缺省 1）。
    static func atomStart(_ c: [String: Any]) -> Int {
        let s = (c["attrs"] as? [String: Any])?[
            "start"] as? Int ?? 1
        return max(1, s)
    }

    /// 原子媒体件数（gallery items 计数；image/
    /// imageTextRow 有源记 1、无源 0）。
    static func atomMediaCount(
        _ c: [String: Any]) -> Int {
        let attrs = c["attrs"] as? [String: Any]
        if let items = attrs?["items"]
            as? [[String: Any]] {
            return items.count
        }
        let has = (attrs?["fileId"] as? String) != nil
            || (attrs?["url"] as? String) != nil
            || (attrs?["src"] as? String) != nil
            || (c["fileId"] as? String) != nil
        return has ? 1 : 0
    }

    /// 原子正文取材单点（子编辑草稿/面文/导出
    /// 共用）：divider 取装饰字（attrs.text）、
    /// 媒体取说明（imageTextRow 顶层 text/
    /// caption、image/gallery attrs.caption）、
    /// 其余递归纯文本（列表原子 list-item 子
    /// 递归同账）。
    static func atomBodyText(_ c: [String: Any])
        -> String {
        switch BlockKind.canonicalAtomType(c) {
        case "divider":
            return (c["attrs"] as? [String: Any])?[
                "text"] as? String
                ?? c["text"] as? String ?? ""
        case "image", "gallery":
            // 说明认顶层 caption（core 头 JSON
            // 字段面），attrs.caption 旧形兼容读。
            let cap = (c["caption"] as? String)
                ?? (c["attrs"] as? [String: Any])?[
                    "caption"] as? String ?? ""
            return cap.isEmpty ? atomPlainText(c) : cap
        case "imageTextRow":
            // 正文认 children 文本（core 同形），
            // 顶层 text/caption 存量兼容读。
            let inner = atomPlainText(c)
            return inner.isEmpty
                ? ((c["text"] as? String)
                   ?? (c["caption"] as? String) ?? "")
                : inner
        default:
            return atomPlainText(c)
        }
    }

    /// 空草稿整删型集：正文型清空 = 整删原子；
    /// divider/媒体无正文语义，空草稿 = 去装
    /// 饰/去说明、原子保留（删除走键盘整删）。
    static func atomEmptyDeletes(
        _ c: [String: Any]) -> Bool {
        switch BlockKind.canonicalAtomType(c) {
        case "divider", "image", "gallery",
             "imageTextRow":
            return false
        default:
            return true
        }
    }

    /// 子编辑面板标题语言键（斜杠项键单源）。
    static func atomTitleKey(
        _ c: [String: Any]) -> String {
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
                             id: String?)
        -> [String: Any] {
        var n: [String: Any] = [
            "id": id ?? "a-" + UUID().uuidString
                .prefix(8).lowercased(),
        ]
        func kids() { n["children"] = [["text": body]] }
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
                "children": [["text": body]],
            ]]
        case "numberList", "numbered-list":
            n["type"] = "numbered-list"
            // start=1 缺省形不落键（core 同口径）。
            n["attrs"] = [String: Any]()
            n["children"] = [[
                "type": "list-item",
                "children": [["text": body]],
            ]]
        case "mathBlock", "formula":
            n["type"] = act
            kids()
        case "divider":
            // 无内文型（core 定形）：装饰分割线
            // 维持块级，原子不带 attrs.text。
            n["type"] = "divider"
        case "image":
            n["type"] = "image"
            n["attrs"] = [String: Any]()
            if !body.isEmpty { n["caption"] = body }
        case "gallery":
            n["type"] = "gallery"
            n["attrs"] = [
                "items": [[String: Any]]()]
            if !body.isEmpty { n["caption"] = body }
        case "imageTextRow":
            n["type"] = "imageTextRow"
            n["attrs"] = [String: Any]()
            n["children"] = [["text": body]]
        case "callout":
            n["type"] = "callout"
            n["calloutType"] = variant
            kids()
        default:
            // quote/codeBlock 及未知 act 兜底原形。
            n["type"] = act
            kids()
        }
        return n
    }

    /// 原子正文写回单点（子编辑提交/占位合并
    /// 回收共用）：身份 id 与未编辑字段（媒体
    /// items/fileId、callout 变体外字段）全保，
    /// 逐型只换正文位；level/checked/start/
    /// variant 由子编辑会话传入（nil = 不动）。
    static func atomWithBody(
        _ atom: [String: Any], body: String,
        level: Int? = nil, checked: Bool? = nil,
        start: Int? = nil,
        variant: String? = nil) -> [String: Any] {
        var n = atom
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        switch BlockKind.canonicalAtomType(atom) {
        case "heading":
            n["type"] = "heading"
            attrs["level"] = min(
                3, max(1, level ?? atomLevel(atom)))
            n["attrs"] = attrs
            n["children"] = [["text": body]]
            n.removeValue(forKey: "text")
        case "todo":
            attrs["checked"] = checked
                ?? atomChecked(atom)
            n["attrs"] = attrs
            n["children"] = [["text": body]]
            n.removeValue(forKey: "text")
        case "bulleted-list", "numbered-list":
            // 保 list-item 形：首子为 list-item
            // 时只换其 children，余形直换。
            if var first = (n["children"]
                as? [[String: Any]])?.first,
               first["type"] as? String
                   == "list-item" {
                first["children"] = [["text": body]]
                n["children"] = [first]
            } else {
                n["children"] = [["text": body]]
            }
            n.removeValue(forKey: "text")
            if BlockKind.canonicalAtomType(atom)
                == "numbered-list" {
                let st = max(1, start ?? atomStart(atom))
                if st > 1 { attrs["start"] = st }
                else { attrs.removeValue(forKey: "start") }
                n["attrs"] = attrs
            }
        case "divider":
            // 无内文型：写回恒剥装饰位（core
            // validate 口径，装饰维持块级）。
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
            n["children"] = [["text": body]]
            n.removeValue(forKey: "text")
        case "callout":
            if let variant { n["calloutType"] = variant }
            n["children"] = [["text": body]]
            n.removeValue(forKey: "text")
        default:
            n["children"] = [["text": body]]
            n.removeValue(forKey: "text")
        }
        return n
    }
}

extension EditorModel {
    /// 原子斜杠项集（除表格外全型，2026-12-12
    /// 裁定）：段内有他文走行内原子、空段/整段
    /// 选区回块级本体（forge/媒体块/公式字面
    /// 包裹），分流判据 shouldInsertInlineAtom
    /// 单点。table 不入集（段中拆段保文本，
    /// splitSegmentForTable）；卡块冻结不入。
    static var atomSlashActs: Set<String> {
        [
            "quote", "callout", "codeBlock",
            "heading1", "heading2", "heading3",
            "todo", "bulletList", "numberList",
            "mathBlock", "formula", "divider",
            "image", "gallery", "imageTextRow",
        ]
    }

    /// runs 字符区间切片（拆段保文本：标记/
    /// _atom 身份随段走，边界 run 切分复制）。
    func sliceRuns(_ runs: [[String: Any]],
                   from: Int, to: Int)
        -> [[String: Any]] {
        var out: [[String: Any]] = []
        var pos = 0
        for r in runs {
            let t = r["text"] as? String ?? ""
            let rl = t.count
            let segS = max(pos, from)
            let segE = min(pos + rl, to)
            if segS < segE {
                var nr = r
                nr["text"] = String(
                    t.dropFirst(segS - pos)
                        .prefix(segE - segS))
                out.append(nr)
            }
            pos += rl
        }
        return out
    }

    /// table 段中拆段保文本（表格恒块级）：触
    /// 发段有他文时不整段 forge 吞文——token
    /// 剥离后按落点拆前后段（原文 runs 逐字
    /// 保、原子身份随段），中间插表格骨架段
    /// （选区文入表头、余种子表头同 forge 空
    /// 段形），空侧不留空段。落焦表格段种子
    /// 选中。仅顶层 paragraph/todo 宿主；其
    /// 余回 false 走既有 forge。
    func splitSegmentForTable(_ b: BlockState)
        -> Bool {
        guard b.type == "paragraph"
                || b.type == "todo",
              let idx = blocks.firstIndex(
                where: { $0 === b })
        else { return false }
        removeRunRange(b, start: slashTokenStart,
                       len: slashTokenLen)
        var (s, l) = adjustedSel(
            slashSelStart, slashSelLen,
            tokenStart: slashTokenStart,
            tokenLen: slashTokenLen)
        (s, l) = trimmedSel(b, s, l)
        let total = b.text.count
        let cut = l > 0 ? s
            : max(0, min(slashTokenStart, total))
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
    /// 原子整选打字拦截（2026-12-12 Web 生产
    /// 域实测同查对齐）：选区恰罩一枚原子格
    /// （一格占位）时打字/组字首字/粘贴不得
    /// 替换销毁胶囊变纯文本——消费本次变更、
    /// 进子编辑，输入文作草稿（取消即恢复原
    /// 正文，保存写回同身份原子）。回车不拦
    /// （拆段语义）、退格不拦（整删语义）、
    /// 选区罩原子+他文不拦（标准替换）。双协
    /// 调器 shouldChange 共用本单点，组字期
    /// （marked 在位）亦先判本面再放行。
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

    /// 斜杠触发字符消费守卫（第二次插入尾随
    /// / 未被吞同查）：token 快照零长（浏览/
    /// 选区入口）而落点前恰有词界 /（前字空
    /// 白/原子格/段首）时，该 / 是触发字符、
    /// 并入 token 剥离；词中 /（a/b）不吞。
    /// executeSlash 分发前单点调用。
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
    /// MD 骨架升格混排（首行引用根治 2026-12-13，
    /// Web promote_skeleton_atom 同口径）：空段斜杠
    /// 落骨架源码段（`> 引用文字`，无原子节点），
    /// 此后同段斜杠旧形态把新原子直接插进骨架
    /// 源码——段分类翻转/面宽量测在骨架宽上算、
    /// 引用样式吞同行且菜单后页面卡死（真机
    /// 1.1.6）。骨架本身即同行伙伴：先升格为对应
    /// 原子（内容逐字保真，stripMdContent 全树
    /// 走查取正文行）再与新原子混排；令牌段首新
    /// 原子居前、其余居后。表格/多行代码/4..6
    /// 级标题无原子形回 false，调用方走既有路
    /// （shouldInsertInlineAtom 已先行否决）。
    /// 仅无选区：选区包裹语义不变。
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
        var variant = "note"
        var checked = false
        if shortQuote {
            hostAct = "quote"
            let t = b.text.trimmingCharacters(
                in: .whitespacesAndNewlines)
            body = String(t.dropFirst())
                .trimmingCharacters(
                    in: .whitespaces)
            guard !body.isEmpty else { return false }
        } else {
            guard let strip = stripMdContent(b)
            else { return false }
            let lineText = { (lr: [[String: Any]]) in
                lr.compactMap {
                    $0["text"] as? String
                }.joined()
            }
            switch kind {
            case "quote":
                hostAct = "quote"
                body = strip.lines.map {
                    lineText($0.runs)
                }.joined(separator: "\n")
            case "callout":
                hostAct = "callout"
                body = strip.lines.map {
                    lineText($0.runs)
                }.joined(separator: "\n")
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
            case "list":
                if strip.lines.count == 1,
                   let c = strip.lines[0].checked {
                    hostAct = "todo"
                    checked = c
                    body = lineText(
                        strip.lines[0].runs)
                } else {
                    hostAct = strip.listStart != nil
                        ? "numberList" : "bulletList"
                    body = strip.lines.map {
                        lineText($0.runs)
                    }.joined(separator: "\n")
                }
            case "code":
                body = strip.lines.map {
                    lineText($0.runs)
                }.joined(separator: "\n")
                guard !body.contains("\n")
                else { return false }
                hostAct = "codeBlock"
            default:
                hostAct = "divider"
            }
        }
        var host = BlockState.makeInlineAtom(
            type: hostAct, text: body,
            variant: variant)
        if hostAct == "todo", checked {
            var attrs = host["attrs"]
                as? [String: Any] ?? [:]
            attrs["checked"] = true
            host["attrs"] = attrs
        }
        let node = BlockState.makeInlineAtom(
            type: act, text: seed)
        let hostRun = BlockState.inlineAtomRun(host)
        let newRun = BlockState.inlineAtomRun(node)
        b.runs = tokAt == 0
            ? [newRun, hostRun] : [hostRun, newRun]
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
        pendingCaretOffset = tokAt == 0 ? 1 : 2
        pendingSelectionLength = 0
        DiagLog.shared.log(.info,
            "EDIT atom skeleton-promote \(hostAct)"
            + "+\(act) \(b.id) via=\(via)"
            + " tokAt=\(tokAt)")
        return true
    }
}

extension EditorModel {
    /// 混排物化（fix_ios_mix_head_bold 2026-12-14
    /// 真机：已有 MD 长段行首插原子后整段退回骨架
    /// 源码态、加粗等字面标记同行混排显原始骨架）：
    /// 原子入段后 mdKind 含原子门恒 none，段永不进
    /// MD 预览，段内字面 MD（块骨架行/行内标记定
    /// 界符）恒以源码面渲染——promoteSkeletonAtom
    /// 只承接单型骨架整段，Rich/多行混合段与已含
    /// 原子段无人承接。物化单点：原子/行内标记落
    /// 段前把字面 MD 转真混排形态——块骨架行逐行
    /// 升格对应原子（标题/引用/callout/单行代码
    /// 围栏/待办/列表/分隔线/单行 $$ 公式）、行内
    /// 标记定界符剥除落 runs 标记（bold/italic/
    /// strikethrough/code/highlight，formula 升
    /// 公式原子），既有原子与 runs 标记原样保留。
    /// 表格行/多行代码围栏无原子形整段回 nil 不
    /// 物化（表格恒块级、多行代码维持围栏双态，
    /// 调用方走既有路）。返回旧字符偏移→新偏移
    /// 映射表（长度旧长+1），无可物化内容回 nil
    /// 零改动。Diag 记物化账（行升格/标记数）。
    func materializeMixSegment( _ b: BlockState) -> [Int]? {
        struct Cell {
            var ch: Character
            var run: [String: Any]
            var old: Int
        }
        var cells: [Cell] = []
        var pos = 0
        for r in b.runs {
            for ch in (r["text"] as? String ?? "") {
                cells.append(Cell(ch: ch, run: r, old: pos))
                pos += 1
            }
        }
        guard !cells.isEmpty else { return nil }
        let oldLen = pos
        // 按行切（换行格独立保留）。
        var lines: [[Cell]] = [[]]
        var breaks: [Cell] = []
        for c in cells {
            if c.ch == "\n" {
                breaks.append(c)
                lines.append([])
            } else {
                lines[lines.count - 1].append(c)
            }
        }
        func lineText(_ l: [Cell]) -> String {
            String(l.map { $0.ch })
        }
        func hasAtom(_ l: [Cell]) -> Bool {
            l.contains {
                ($0.run["_atom"] as? [String: Any]) .map(BlockState.isInlineAtom)
                    == true
            }
        }
        // 字面标记剥定界符（原子正文取材）：内文
        // 递归同剥，散标记不成对原样保留。
        func stripDelims(_ s: String) -> String {
            let spans = Self.inlineMarkSpans(s)
            guard !spans.isEmpty else { return s }
            let ns = s as NSString
            var out = ""
            var cur = 0
            for sp in spans {
                out += ns.substring(with: NSRange( location: cur, length: sp.full.location - cur))
                out += stripDelims( ns.substring(with: sp.inner))
                cur = sp.full.location
                    + sp.full.length
            }
            out += ns.substring(from: cur)
            return out
        }
        var outCells: [Cell] = []
        var map = [Int](repeating: -1, count: oldLen + 1)
        var changed = false
        var lineAtoms = 0
        var markCount = 0
        // 发射一格：旧偏移映射落新位。
        func emit(_ c: Cell) {
            map[c.old] = outCells.count
            outCells.append(c)
        }
        // 整组升格原子：组首旧偏移落原子前、余
        // 旧偏移落原子后（行首插入新原子居前、
        // 行尾居后，与骨架升格同口径）。
        func emitAtom(_ group: [Cell], node: [String: Any]) {
            let at = outCells.count
            for (i, c) in group.enumerated() {
                map[c.old] = i == 0 ? at : at + 1
            }
            outCells.append(Cell( ch: Character( BlockState.atomPlaceholder), run: BlockState.inlineAtomRun(node), old: group.first?.old ?? oldLen))
            changed = true
            lineAtoms += 1
        }
        // 普通行：字面标记物化（定界符格映射落
        // 内文首/尾，内文格加 runs 标记；formula
        // 升公式原子；含原子占位的跨度不物化）。
        func emitPlain(_ l: [Cell]) {
            let text = lineText(l)
            let ns = text as NSString
            let spans = Self.inlineMarkSpans(text) .filter { sp in
                    !ns.substring(with: sp.full) .contains( BlockState .atomPlaceholder)
                }
            guard !spans.isEmpty else {
                l.forEach(emit)
                return
            }
            // UTF16 偏移→行内格序。
            func cellIdx(_ u: Int) -> Int {
                ns.substring(to: u).count
            }
            var cur = 0
            for sp in spans {
                let fs = cellIdx(sp.full.location)
                let fe = cellIdx(sp.full.location
                                 + sp.full.length)
                let is_ = cellIdx(sp.inner.location)
                let ie = cellIdx(sp.inner.location
                                 + sp.inner.length)
                for i in cur..<fs { emit(l[i]) }
                if sp.kind == "formula" {
                    let tex = ns.substring( with: sp.inner)
                    emitAtom( Array(l[fs..<fe]), node: BlockState .makeInlineAtom( type: "formula", text: tex))
                    markCount += 1
                } else {
                    for i in fs..<is_ {
                        map[l[i].old]
                            = outCells.count
                    }
                    for i in is_..<ie {
                        var c = l[i]
                        var r = c.run
                        r[sp.kind] = true
                        c.run = r
                        emit(c)
                    }
                    for i in ie..<fe {
                        map[l[i].old]
                            = outCells.count
                    }
                    changed = true
                    markCount += 1
                }
                cur = fe
            }
            for i in cur..<l.count { emit(l[i]) }
        }
        let mdLines = b.type == "paragraph"
        var i = 0
        while i < lines.count {
            let l = lines[i]
            let text = lineText(l)
            let trimmed = text.trimmingCharacters( in: .whitespaces)
            // 表格行恒块级：整段不物化。
            if mdLines, !hasAtom(l), trimmed.hasPrefix("|"), trimmed.dropFirst().contains("|") {
                DiagLog.shared.log(.info, "EDIT mix materialize veto "
                    + "table \(b.id)")
                return nil
            }
            // 代码围栏组：单行正文升代码原子，
            // 多行无原子形整段不物化。
            if mdLines, !hasAtom(l), trimmed.hasPrefix("```")
                || trimmed.hasPrefix("~~~") {
                var j = i + 1
                var body: [String] = []
                var group = l
                while j < lines.count {
                    group += [breaks[j - 1]]
                        + lines[j]
                    let t = lineText(lines[j]) .trimmingCharacters( in: .whitespaces)
                    if t.hasPrefix("```")
                        || t.hasPrefix("~~~") {
                        break
                    }
                    body.append(lineText(lines[j]))
                    j += 1
                }
                guard j < lines.count, body.count == 1
                else {
                    DiagLog.shared.log(.info, "EDIT mix materialize "
                        + "veto code-multiline "
                        + "\(b.id)")
                    return nil
                }
                // 围栏语言登记（F1）：codeBlock 节点无 lang 字段（core Attrs 无此位），语言不入原子、只保正文。
                emitAtom(group, node: BlockState .makeInlineAtom( type: "codeBlock", text: body[0]))
                i = j
                if i < breaks.count { emit(breaks[i]) }
                i += 1; continue
            }
            // callout 组：头行 + 续引用行升一原子。
            if mdLines, !hasAtom(l), trimmed.hasPrefix("> [!"), let close = trimmed.firstIndex( of: "]") {
                let variant = String(trimmed[ trimmed.index( trimmed.startIndex, offsetBy: 4)..<close]) .lowercased()
                var group = l
                // 头行正文入 body 首行（F1）：core 头行尾巴=自定义标题，callout 节点无标题字段（calloutTitle 只回变体默认）不入 attrs 冒充，首行保真不丢字（种子 mx7/st8 单行形）；折叠符 +/- 同 core 剥。
                var tail = String(trimmed[trimmed.index(after: close)...])
                if tail.hasPrefix("+") || tail.hasPrefix("-") { tail = String(tail.dropFirst()) }
                tail = tail.trimmingCharacters(in: .whitespaces)
                var body: [String] = tail.isEmpty ? [] : [stripDelims(tail)]
                var j = i + 1
                while j < lines.count, lineText(lines[j]) .trimmingCharacters( in: .whitespaces) .hasPrefix(">") {
                    group += [breaks[j - 1]]
                        + lines[j]
                    var t = lineText(lines[j]) .trimmingCharacters( in: .whitespaces)
                    t = String(t.dropFirst())
                    if t.hasPrefix(" ") {
                        t = String(t.dropFirst())
                    }
                    body.append(stripDelims(t))
                    j += 1
                }
                emitAtom(group, node: BlockState .makeInlineAtom( type: "callout", text: body.joined( separator: "\n"), variant: variant))
                i = j - 1
                if i < breaks.count { emit(breaks[i]) }
                i += 1; continue
            }
            // 单行骨架升格（逐型）。
            var node: [String: Any]?
            if mdLines, !hasAtom(l) {
                let hashes = text.prefix( while: { $0 == "#" }).count
                if (1...3).contains(hashes), text.dropFirst(hashes) .hasPrefix(" ") {
                    node = BlockState.makeInlineAtom( type: "heading\(hashes)", text: stripDelims(String( text.dropFirst( hashes + 1))))
                } else if trimmed.hasPrefix("> "), !trimmed.hasPrefix( "> [!") {
                    node = BlockState.makeInlineAtom( type: "quote", text: stripDelims(String( trimmed.dropFirst(2))))
                } else if trimmed.hasPrefix( "- [ ] ")
                    || trimmed.hasPrefix( "- [x] ")
                    || trimmed.hasPrefix( "- [X] ") {
                    var n = BlockState.makeInlineAtom( type: "todo", text: stripDelims(String( trimmed.dropFirst(6))))
                    if !trimmed.hasPrefix("- [ ]") {
                        var attrs = n["attrs"]
                            as? [String: Any] ?? [:]
                        attrs["checked"] = true
                        n["attrs"] = attrs
                    }
                    node = n
                } else if trimmed.hasPrefix("- ")
                    || trimmed.hasPrefix("+ ") {
                    node = BlockState.makeInlineAtom( type: "bulletList", text: stripDelims(String( trimmed.dropFirst(2))))
                } else if let dot = trimmed .firstIndex(of: "."), dot > trimmed.startIndex, trimmed[..<dot].allSatisfy( { $0.isNumber }), trimmed[trimmed.index( after: dot)...] .hasPrefix(" ") {
                    var n = BlockState.makeInlineAtom( type: "numberList", text: stripDelims(String( trimmed[trimmed.index( dot, offsetBy: 2)...])))
                    let start = Int(trimmed[..<dot]) ?? 1 // 起始号入 attrs.start 保真（F1，>1 才落键同 core/atomWithBody）
                    if start > 1 { var a = n["attrs"] as? [String: Any] ?? [:]; a["start"] = start; n["attrs"] = a }
                    node = n
                } else if ["---", "***", "___"] .contains(trimmed) {
                    node = BlockState.makeInlineAtom( type: "divider", text: "")
                } else if trimmed.hasPrefix("$$"), trimmed.hasSuffix("$$"), trimmed.count > 4 {
                    node = BlockState.makeInlineAtom( type: "mathBlock", text: String(trimmed .dropFirst(2) .dropLast(2)))
                }
            }
            if let node, !l.isEmpty { emitAtom(l, node: node) } else { emitPlain(l) }
            if i < breaks.count { emit(breaks[i]) }
            i += 1
        }
        guard changed else { return nil }
        map[oldLen] = outCells.count
        // 相邻同属性格合并 runs（原子格恒独立）。
        var runs: [[String: Any]] = []
        for c in outCells {
            if var last = runs.last, last["_atom"] == nil, c.run["_atom"] == nil, NSDictionary(dictionary: last) .isEqual(to: {
                       var r = c.run
                       r["text"] = last["text"]
                       return r
                   }()) {
                last["text"] = (last["text"]
                    as? String ?? "")
                    + String(c.ch)
                runs[runs.count - 1] = last
            } else {
                var r = c.run
                r["text"] = String(c.ch)
                runs.append(r)
            }
        }
        b.runs = runs
        b.text = String(outCells.map { $0.ch })
        b.node = ["id": b.id, "type": b.type, "children": BlockState .childrenFrom(runs: runs)]
        b.nodeVersion += 1
        DiagLog.shared.log(.info, "EDIT mix materialize \(b.id) "
            + "lineAtoms=\(lineAtoms) "
            + "marks=\(markCount) "
            + "len=\(oldLen)->\(outCells.count)")
        return map
    }
}
extension EditorModel {
    /// 原子段行内标记落 runs 标记（混排加粗显原始
    /// 骨架根治）：含原子段永不进 MD 预览、字面定
    /// 界符恒源码面——五标记型改落 runs 标记（选
    /// 区 markRunRange、无选区标记种子选中），段
    /// 内既有字面 MD 先物化；余回 false 走字面双态。
    func applyInlineMarkInAtomSegment( _ act: String, on b: BlockState, selStart: Int, selLen: Int) -> Bool {
        let markKeys: Set<String> = ["bold", "italic", "code", "strikethrough", "highlight"]
        guard markKeys.contains(act), b.runs.contains(where: {
            ($0["_atom"] as? [String: Any]).map(BlockState.isInlineAtom) == true
        }) else { return false }
        var s = selStart, l = selLen
        var at = slashTokenStart
        if let map = materializeMixSegment(b) {
            func m(_ x: Int) -> Int {
                map[max(0, min(x, map.count - 1))]
            }
            if l > 0 {
                let e = m(s + l)
                s = m(s)
                l = max(0, e - s)
            }
            at = m(at)
        }
        if l > 0 {
            pendingSelectionLength = 0
            markRunRange(b, start: s, len: l, key: act)
            pendingCaretOffset = s + l
        } else {
            let seed = Lang.t(SlashCmds.spec(act)? .seedKey ?? "")
            insertRun(b, at: at, run: ["text": seed, act: true])
            pendingCaretOffset = at
            pendingSelectionLength = seed.count
            DiagLog.shared.log(.info, "EDIT slash inline seed selected act=\(act) len=\(seed.count) src=0 \(b.id)")
        }
        focusBlockId = b.id
        focusCaretEnd = false
        return true
    }
}

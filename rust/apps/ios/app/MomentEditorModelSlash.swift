// MomentEditorModelSlash.swift：EditorModel 作用域拆分（斜杠命令执行面）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentEditorModel.swift 迁出，核心状态留在原文件。
import Foundation
import SwiftUI
import UIKit
extension EditorModel {
    /// runs 按字符区间删除（token 剥离），同步 text。
    func removeRunRange(_ b: BlockState, start: Int,
                                len: Int) {
        guard len > 0 else { return }
        var out: [[String: Any]] = []
        var pos = 0
        for r in b.runs {
            let t = r["text"] as? String ?? ""
            let rl = t.count
            let rEnd = pos + rl
            if rEnd <= start || pos >= start + len {
                out.append(r)
            } else {
                let cutL = max(0, start - pos)
                let cutR = min(rl, start + len - pos)
                let kept = String(t.prefix(cutL))
                    + String(t.dropFirst(cutR))
                if !kept.isEmpty {
                    var nr = r
                    nr["text"] = kept
                    out.append(nr)
                }
            }
            pos = rEnd
        }
        b.runs = out
        var cs = Array(b.text)
        let lo = max(0, min(start, cs.count))
        let hi = max(lo, min(start + len, cs.count))
        cs.removeSubrange(lo..<hi)
        b.text = String(cs)
        b.nodeVersion += 1
    }

    /// runs 区间打标记（边界切分；原子 run 跳过
    /// 保身份 I4，标记只落文本段）。
    func markRunRange(_ b: BlockState, start: Int,
                              len: Int, key: String,
                              value: Any = true) {
        guard len > 0 else { return }
        var out: [[String: Any]] = []
        var pos = 0; var atomSkipped = 0
        for r in b.runs {
            let t = r["text"] as? String ?? ""
            let rl = t.count
            let segS = max(pos, start)
            let segE = min(pos + rl, start + len)
            if segS >= segE || r["_atom"] != nil {
                if segS < segE { atomSkipped += 1 }
                out.append(r); pos += rl; continue
            }
            let l = segS - pos
            let rr = segE - pos
            if l > 0 {
                var a = r
                a["text"] = String(t.prefix(l))
                out.append(a)
            }
            var mid = r
            mid["text"] = String(t.dropFirst(l).prefix(rr - l))
            mid[key] = value
            out.append(mid)
            if rr < rl {
                var c = r
                c["text"] = String(t.dropFirst(rr))
                out.append(c)
            }
            pos += rl
        }
        b.runs = out; b.nodeVersion += 1
        if atomSkipped > 0 {
            DiagLog.shared.log(.info,
                "EDIT mark sel-atom-preserve \(b.id) "
                + "key=\(key) atoms=\(atomSkipped)")
        }
    }

    /// runs 指定字符偏移插入一个 run，同步 text。
    func insertRun(_ b: BlockState, at: Int,
                           run: [String: Any]) {
        let insText = run["text"] as? String ?? ""
        var out: [[String: Any]] = []
        var pos = 0
        var done = false
        for r in b.runs {
            let t = r["text"] as? String ?? ""
            let rl = t.count
            if !done && at >= pos && at <= pos + rl {
                let l = at - pos
                if l > 0 {
                    var a = r
                    a["text"] = String(t.prefix(l))
                    out.append(a)
                }
                out.append(run)
                if l < rl {
                    var c = r
                    c["text"] = String(t.dropFirst(l))
                    out.append(c)
                }
                done = true
            } else {
                out.append(r)
            }
            pos += rl
        }
        if !done { out.append(run) }
        b.runs = out
        var cs = Array(b.text)
        cs.insert(contentsOf: Array(insText),
                  at: max(0, min(at, cs.count)))
        b.text = String(cs)
        b.nodeVersion += 1
    }

    /// token 剥离后的选区修正（Web applyInline 偏移
    /// 口径）。参数化（F-13）：即时剥离（applyInline-
    /// Slash 传 slash* 快照）与提交延迟剥离（apply-
    /// Link 传 link* 快照）共用同一换算，两路落点同。
    func adjustedSel(_ s0: Int, _ l0: Int,
                             tokenStart ts: Int,
                             tokenLen tl: Int) -> (Int, Int) {
        var s = s0
        var l = l0
        let te = ts + tl
        if s >= te {
            s -= tl
        } else if s + l > ts {
            let overlap = min(s + l, te) - max(s, ts)
            l = max(0, l - overlap)
            if s > ts { s = ts }
        }
        return (s, l)
    }

    /// 选区首尾空白外置（Web 口径）：全空白选区不收缩。
    func trimmedSel(_ b: BlockState, _ s: Int,
                            _ l: Int) -> (Int, Int) {
        let cs = Array(b.text)
        guard l > 0, s >= 0, s + l <= cs.count
        else { return (s, l) }
        var lead = 0
        while lead < l && cs[s + lead].isWhitespace {
            lead += 1
        }
        var trail = 0
        while trail < l - lead
            && cs[s + l - 1 - trail].isWhitespace {
            trail += 1
        }
        if lead + trail >= l { return (s, l) }
        return (s + lead, l - lead - trail)
    }

    /// runs 按行切分（行内标记随行保留）：以 run
    /// 文本内的 \n 为界、标记键随片段复制；行集
    /// 尾随空行按 Rust lines() 口径摘一（全文以
    /// \n 结尾时末行空段不计）。
    private func runsSplitByLine(_ runs: [[String: Any]])
        -> [[[String: Any]]] {
        var lines: [[[String: Any]]] = [[]]
        var fullText = ""
        for r in runs {
            let t = r["text"] as? String ?? ""
            fullText += t
            if t.isEmpty { continue }
            let parts = t.components(separatedBy: "\n")
            for (k, p) in parts.enumerated() {
                if k > 0 { lines.append([]) }
                if !p.isEmpty {
                    var nr = r
                    nr["text"] = p
                    lines[lines.count - 1].append(nr)
                }
            }
        }
        if fullText.hasSuffix("\n"), lines.count > 1,
           lines[lines.count - 1].isEmpty {
            lines.removeLast()
        }
        return lines
    }

    /// MD 源段内容行走查结果（forge 输入单点）：
    /// 内容行集 + 换项保真元数据（callout 头行/
    /// 代码围栏开行原文、有序起始号），同项重选
    /// 逐字幂等。
    struct MdStrip {
        var lines: [(runs: [[String: Any]],
                      checked: Bool?)] = []
        var calloutHeader: String? = nil
        var codeFence: String? = nil
        var listStart: Int? = nil
    }

    /// MD 源段纯内容行（M-05/F-07）：md_parse_json
    /// 全树走查；树含 Table/Footnotes/未知回 nil
    /// 走源 runs 原路，非 MD 段回 nil。
    func stripMdContent(_ b: BlockState)
        -> MdStrip? {
        // 回 nil 原因记行（决策可读：forge 走源
        // runs 原路的断点不再静默）。
        func bail(_ reason: String) -> MdStrip? {
            DiagLog.shared.log(.trace,
                "EDIT md forge strip nil \(b.id) "
                + "reason=\(reason)")
            return nil
        }
        guard b.type == "paragraph" else {
            return bail("notParagraph")
        }
        guard mdKind(for: b) != "none" else {
            return bail("notMd")
        }
        let json = mdParseJson(text: b.text)
        let parsed = (try? JSONSerialization.jsonObject(
            with: Data(json.utf8))) as? [Any] ?? []
        guard !parsed.isEmpty else {
            return bail("parseEmpty")
        }
        // 单 Para 树（纯行内语法段）回 nil 走源
        // runs 原路：其「骨架」只是行内定界符本
        // 身、活在文本里，转 runs 反丢预览保真
        // （与旧形态逐字一致，非走查面）。
        if parsed.count == 1,
           let d = parsed.first as? [String: Any],
           d.keys.first == "Para" {
            return bail("singlePara")
        }
        var strip = MdStrip()
        var walkFail = "unsupportedNode"
        func plainLines(_ s: String)
            -> [[[String: Any]]] {
            var ls = s.components(separatedBy: "\n")
                .map { $0.isEmpty
                    ? [[String: Any]]()
                    : [["text": $0]] }
            if s.hasSuffix("\n"), ls.count > 1 {
                ls.removeLast()
            }
            return ls
        }
        func walkList(_ v: [String: Any]) -> Bool {
            for itemAny in v["items"] as? [Any]
                ?? [] {
                let item = itemAny as? [String: Any]
                    ?? [:]
                strip.lines.append((
                    MdRender.runs(
                        item["segs"] as? [Any] ?? []),
                    item["checked"] as? Bool))
                for sub in item["sub"] as? [Any]
                    ?? [] {
                    if !walk(sub) { return false }
                }
            }
            return true
        }
        func walk(_ node: Any) -> Bool {
            if let s = node as? String {
                // 单元变体仅 Divider。
                if s == "Divider" {
                    strip.lines.append((
                        [["text": "---"]], nil))
                    return true
                }
                walkFail = "unknownUnit:\(s)"
                return false
            }
            guard let d = node as? [String: Any],
                  let k = d.keys.first,
                  let v = d[k] as? [String: Any]
            else {
                walkFail = "malformedNode"
                return false
            }
            switch k {
            case "Heading", "Para":
                strip.lines.append((
                    MdRender.runs(
                        v["segs"] as? [Any] ?? []),
                    nil))
            case "Code":
                for lr in plainLines(
                    v["code"] as? String ?? "") {
                    strip.lines.append((lr, nil))
                }
            case "Math":
                for lr in plainLines(
                    v["tex"] as? String ?? "") {
                    strip.lines.append((lr, nil))
                }
            case "List":
                return walkList(v)
            case "Quote", "Callout":
                for sub in v["blocks"] as? [Any]
                    ?? [] {
                    if !walk(sub) { return false }
                }
            default:
                // Table / Footnotes / 未知：整段
                // 回 nil 走源 runs 原路。
                walkFail = "unsupportedNode:\(k)"
                return false
            }
            return true
        }
        for n in parsed {
            if !walk(n) { return bail(walkFail) }
        }
        // 换项保真元数据（仅源首块决定，与树首
        // 块同位）：callout 头行与代码围栏开行取
        // 源文本首行原文（树内 style/title 已归
        // 一、原文才是逐字真值）；有序起始号取
        // 树 start。
        if let first = parsed.first
            as? [String: Any],
           let k = first.keys.first,
           let v = first[k] as? [String: Any] {
            let firstLine = b.text.components(
                separatedBy: "\n").first ?? ""
            let t = firstLine.trimmingCharacters(
                in: .whitespaces)
            switch k {
            case "Callout":
                if t.hasPrefix("> [!") {
                    strip.calloutHeader = t
                }
            case "Code":
                if t.hasPrefix("```")
                    || t.hasPrefix("~~~") {
                    strip.codeFence = t
                }
            case "List":
                if (v["ordered"] as? Bool) == true {
                    strip.listStart = v["start"]
                        as? Int
                }
            default:
                break
            }
        }
        return strip
    }

    /// 列表项升格：把列表项提出为独立段落（原列表按
    /// 前/后项拆成两段，尾段有序编号续接），返回升格
    /// 后的段落状态，供块型命令按顶层口径继续转换。
    private func promoteListItem(list: BlockState,
                                 item: BlockState)
        -> BlockState {
        guard let li = blocks.firstIndex(
                where: { $0 === list }),
              let ii = list.itemStates.firstIndex(
                where: { $0 === item })
        else { return item }
        let before = Array(list.itemStates[..<ii])
        let after = Array(list.itemStates[(ii + 1)...])
        let promoted = BlockState(node: [
            "id": item.id,
            "type": "paragraph",
            "children": BlockState.childrenFrom(
                runs: item.runs),
        ])
        promoted.runs = item.runs
        promoted.text = item.text
        blocks.remove(at: li)
        var insertAt = li
        if !before.isEmpty {
            list.itemStates = before
            list.nodeVersion += 1
            blocks.insert(list, at: insertAt)
            insertAt += 1
        }
        blocks.insert(promoted, at: insertAt)
        insertAt += 1
        if !after.isEmpty {
            var n = list.node
            n["id"] = "b-" + UUID().uuidString
                .prefix(8).lowercased()
            n["children"] = [[String: Any]]()
            if list.type == "numbered-list" {
                var attrs = n["attrs"] as? [String: Any]
                    ?? [:]
                // 起始号走 listStart 单点（A-5）：未
                // 钳值不再写回落盘。
                attrs["start"] = listStart(of: list)
                    + before.count + 1
                n["attrs"] = attrs
            }
            let tail = BlockState(node: n)
            tail.itemStates = after
            blocks.insert(tail, at: insertAt)
        }
        return promoted
    }

    /// 行内斜杠命令：剥 token 后按修正选区包裹，
    /// 无选区插种子选中。载体统一字面标记（轮4，
    /// 规格 sourcePrefix/Suffix 单源，InlineDerive
    /// 恒涂）；含原子段五标记落 runs 标记、hashtag
    /// 先物化（F2）。link 转链接表单。
    private func applyInlineSlash(_ act: String,
                                  on b: BlockState) {
        if act == "link" {
            // F-13 延迟剥离（根治取消丢字）：打开表
            // 单只记账——token 不剥、选区记剥前原坐
            // 标；提交（applyLink）时才剥除并以同一
            // 换算映射选区。取消/Esc 只清会话字段，
            // 原文一字不动（Web openSlashLink 保留
            // 会话、submit 才剥 token 同口径）。
            linkSelStart = slashSelStart
            linkSelLen = slashSelLen
            linkTokenStart = slashTokenStart
            linkTokenLen = slashTokenLen
            capturePanelCaret(blockId: b.id,
                              via: "link-open")
            linkFormBlockId = b.id
            return
        }
        removeRunRange(b, start: slashTokenStart,
                       len: slashTokenLen)
        var (s, l) = adjustedSel(slashSelStart,
                                 slashSelLen,
                                 tokenStart: slashTokenStart,
                                 tokenLen: slashTokenLen)
        (s, l) = trimmedSel(b, s, l)
        // hashtag 入含原子段先物化（F2-2）：既有
        // 字面 MD 转真混排，选区/落点按表换算；
        // # 本身字面涂装形态不变。
        var at0 = slashTokenStart
        if act == "hashtag",
           let map = materializeAtomSegment(b) {
            if l > 0 {
                let e = mapMixOffset(map, s + l)
                s = mapMixOffset(map, s)
                l = max(0, e - s)
            }
            at0 = mapMixOffset(map, at0)
        }
        // 原子段行内标记物化（助手单点 AtomKind）。
        if applyInlineMarkInAtomSegment(act, on: b,
            selStart: s, selLen: l) { return }
        let spec = SlashCmds.spec(act)
        if l > 0 {
            pendingSelectionLength = 0
            if act == "hashtag" {
                // 标签（2026-12-04 裁定恢复）：'#'
                // 字面文本只加前缀，不入 runs 标记。
                let mark = SlashCmds.spec(act)?
                    .sourcePrefix ?? "#"
                insertRun(b, at: s, run: ["text": mark])
                slashSession.appliedStart = s + mark.count
                slashSession.appliedLen = l
                pendingCaretOffset = s + l + mark.count
            } else {
                let pre = spec?.sourcePrefix ?? ""
                let suf = spec?.sourceSuffix ?? ""
                insertRun(b, at: s + l, run: ["text": suf])
                insertRun(b, at: s, run: ["text": pre])
                slashSession.appliedStart = s + pre.count
                slashSession.appliedLen = l
                pendingCaretOffset = s + l + pre.count
            }
        } else {
            let at = at0
            // 种子选中（①）：caret=种子起点、selectionLength=种子长，经
            // 既有投递面落活选区（hashtag 选 # 后、字面选标记内）。
            if act == "hashtag" {
                // 无选区 '#'+种子文纯文本；不走通例
                // 标记 run（hashtag 非标记型）。
                let mark = spec?.sourcePrefix ?? "#"
                let seed = Lang.t(spec?.seedKey ?? "")
                insertRun(b, at: at,
                          run: ["text": mark + seed])
                pendingCaretOffset = at + mark.count
                pendingSelectionLength = seed.count
            } else {
                // 种子走语言包键；公式恒 x（$x$ 过数学门控即渲染）。
                let pre = spec?.sourcePrefix ?? ""
                let suf = spec?.sourceSuffix ?? ""
                let seed = act == "formula"
                    ? "x" : Lang.t(spec?.seedKey ?? "")
                insertRun(b, at: at,
                          run: ["text": pre + seed + suf])
                pendingCaretOffset = at + pre.count
                pendingSelectionLength = seed.count
            }
            DiagLog.shared.log(.info,
                "EDIT slash inline seed selected "
                + "act=\(act) len=\(pendingSelectionLength) "
                + "src=1 \(b.id)")
        }
        focusBlockId = b.id
        focusCaretEnd = false
    }

    /// 斜杠命令执行·token 入口（入口①打 /，Web
    /// 分流口径）：触发块可在顶层或列表项内（块
    /// 型命令先升格）；执行本体收口 executeSlash
    /// （三入口单点，17:12 增补）。
    func applySlash(_ act: String) {
        guard let bid = slashBlockId else { return }
        var found: BlockState?
        var parentList: BlockState?
        if let b = blocks.first(where: { $0.id == bid }) {
            found = b
        } else {
            for l in blocks where l.isList {
                if let it = l.itemStates.first(
                    where: { $0.id == bid }) {
                    found = it
                    parentList = l
                    break
                }
            }
        }
        guard let target = found
        else {
            DiagLog.shared.log(.warn,
                "EDIT slash target missing "
                + "\(slashBlockId ?? "?")")
            invalidateSlashSession(
                reason: "targetMissing")
            return
        }
        executeSlash(act, target: target,
                     parentList: parentList, via: "token")
    }


    /// 斜杠执行体（三入口单点）：行内命令就地
    /// 标记；MD 语法项走 forge 双态路；图片/画
    /// 廊等卡片项落占位块 + 尾随空段。入口差异
    /// 只在快照预置（token/选区/浏览），本体不
    /// 分叉。
    func executeSlash(_ act: String,
                              target: BlockState,
                              parentList: BlockState?,
                              via: String) {
        // 未知 act 首判否决：任何副作用之前否决，
        // 不剥 token/不压历史/不落盘，会话保留。
        guard Self.slashKnownActs.contains(act)
        else {
            DiagLog.shared.log(.warn,
                "EDIT slash veto unknown act=\(act) "
                + "via=\(via) \(target.id)")
            return
        }
        // 组字查询清除：套用前清 marked（查询非
        // 正文），防 /+查询复活；token 坐标不变。
        if let tv = tvForBlock(target.id),
           tv.markedTextRange != nil {
            tv.setMarkedText(
                "", selectedRange: NSRange(
                    location: 0, length: 0))
            DiagLog.shared.log(.info,
                "EDIT slash marked query cleared"
                + " act=\(act) \(target.id)")
        }
        // 触发字符消费守卫：零长 token 而落点
        // 前有词界 / 时并入剥离（尾随 / 不残留）。
        consumeSlashTriggerIfNeeded(target)
        // link 例外（F-13）：开表单不压历史/不落
        // 盘，提交时 applyLink 压栈，取消零副作用。
        if act != "link" {
            invalidateSlashSession(
                reason: "execute")
            SlashCmds.recordRecent(act)
            pushHistory()
        }
        DiagLog.shared.log(.info,
            "EDIT md apply \(act) via=\(via)")
        // 行内原子插入（atomSlashActs 单源）：有
        // 同行伙伴落原子，空段/整段选区回块级本
        // 体；列表项 bullet/number 整表换型优先。
        if Self.atomSlashActs.contains(act),
           !(parentList != nil
             && (act == "bulletList"
                 || act == "numberList")),
           shouldInsertInlineAtom(target, act: act) {
            applyInlineAtomSlash(act, on: target,
                                 via: via)
            scheduleSave()
            DiagLog.shared.log(.info,
                "EDIT slash \(act) \(target.id)")
            return
        }
        // table 恒块级：段中有他文拆段保文本；
        // 含原子段整段选区亦拆段（F2-3，forge
        // 压平丢原子禁行），空段走 forge 本体。
        if act == "table",
           shouldInsertInlineAtom(target, act: act)
               || segmentHasInlineAtom(target),
           splitSegmentForTable(target) {
            scheduleSave()
            DiagLog.shared.log(.info,
                "EDIT slash \(act) \(target.id)")
            return
        }
        // divider 入含原子段整段选区：原子插入保
        // 内容（F2-3），不走 forge 压平整段。
        if act == "divider",
           segmentHasInlineAtom(target) {
            slashSelStart = slashTokenStart
            slashSelLen = 0
            applyInlineAtomSlash(act, on: target,
                                 via: via)
            scheduleSave()
            DiagLog.shared.log(.info,
                "EDIT slash \(act) \(target.id)")
            return
        }
        if Self.slashInlineActs.contains(act) {
            applyInlineSlash(act, on: target)
            if act != "link" { scheduleSave() }
            DiagLog.shared.log(.info,
                "EDIT slash \(act) \(target.id)")
            return
        }
        removeRunRange(target, start: slashTokenStart,
                       len: slashTokenLen)
        // 列表项 × 列表命令 = 整表换型（F-04，convert_list_whole 早路同构）：
        // 只改父表 type/清 start，项集全保留。
        if let list = parentList,
           act == "bulletList" || act == "numberList" {
            var n = list.node
            n["type"] = act == "bulletList"
                ? "bulleted-list" : "numbered-list"
            if var attrs = n["attrs"] as? [String: Any] {
                attrs.removeValue(forKey: "start")
                n["attrs"] = attrs.isEmpty ? nil : attrs
            }
            list.node = n
            list.nodeVersion += 1
            focusBlockId = target.id
            focusCaretEnd = false
            pendingCaretOffset = min(slashTokenStart,
                                     target.text.count)
            scheduleSave()
            DiagLog.shared.log(.info,
                "EDIT list convert whole \(act) "
                + "\(target.id) "
                + "items=\(list.itemStates.count)")
            DiagLog.shared.log(.info,
                "EDIT slash \(act) \(target.id)")
            return
        }
        var b = target
        if let list = parentList {
            b = promoteListItem(list: list, item: target)
        }
        // MD 语法项走 forgeMd 单点（mdForgeActs
        // 单源）；paragraph = 脱骨架回普通段。
        if Self.mdForgeActs.contains(act) {
            // divider 选即渲染只属 token/浏览入
            // 口（Web op_convert 特例）；选区入口
            // （via=sel）与多段同走 forge 编辑态
            // （Web op_md_apply_span 口径）。
            forgeMd(act, on: b,
                    dividerImmediate: via != "sel")
            scheduleSave()
            DiagLog.shared.log(.info,
                "EDIT slash \(act) \(b.id)")
            return
        }
        switch act {
        case "image", "gallery":
            if act == "image" {
                b.node = ["id": b.id, "type": "image",
                          "attrs": [String: Any]()]
            } else {
                b.node = ["id": b.id, "type": "gallery",
                          "attrs": ["items":
                            [[String: Any]]()] as [String: Any]]
            }
            b.nodeVersion += 1
            // 尾随已有空段则直接落焦，不重复插（Web
            // next-empty 口径）。
            if let i = blocks.firstIndex(
                where: { $0 === b }),
               i + 1 < blocks.count,
               blocks[i + 1].type == "paragraph",
               blocks[i + 1].text.isEmpty {
                focusBlockId = blocks[i + 1].id
            } else {
                let p = trailingParagraph(after: b)
                focusBlockId = p.id
            }
            focusCaretEnd = false
            pendingCaretOffset = 0; pendingSelectionLength = 0
        case "imgTextCard", "imageTextRow":
            // imgTextCard 段内有文拆段保文本
            // （F2-4），不整段换卡吞文。
            if act == "imgTextCard",
               splitSegmentForCard(act, on: b) {
                break
            }
            // 占位文案语言包键解析落盘纯文本（存量不迁移），
            // 尾随空段承接焦点。
            let ph = Lang.t(
                SlashCmds.spec(act)?.seedKey ?? "")
            b.node = ["id": b.id, "type": act, "text": ph]
            b.text = ph
            b.nodeVersion += 1
            let p = trailingParagraph(after: b)
            focusBlockId = p.id
            focusCaretEnd = false
            pendingCaretOffset = 0; pendingSelectionLength = 0
        case "musicCard":
            // musicCard 段内有文拆段保文本（F2-4）。
            if splitSegmentForCard(act, on: b) {
                break
            }
            b.node = ["id": b.id, "type": "musicCard",
                      "status": "input", "url": ""]
            b.nodeVersion += 1
            _ = trailingParagraph(after: b)
            // 焦点落输入胶囊本身（Web 口径）。
            focusMusicId = b.id
            focusBlockId = nil; pendingCaretOffset = nil; pendingSelectionLength = 0
        default:
            break
        }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT slash \(act) \(b.id)")
    }

    /// MD 骨架构造单点（§5.3 forge）：内容行按
    /// 项骨架包裹、块归一 paragraph、落焦编辑
    /// 态；源 MD 段先剥旧骨架（stripMdContent，
    /// 换项不叠前缀）。含原子段先过守卫（F2）。
    func forgeMd(_ act: String,
                         on b: BlockState,
                         dividerImmediate: Bool = true) {
        // 非 forge 集直调否决：switch default 是
        // paragraph 脱骨架臂，未知 act 误入即吞
        // 骨架——与执行体首判同口径记行 no-op。
        guard Self.mdForgeActs.contains(act) else {
            DiagLog.shared.log(.warn,
                "EDIT slash veto forge act=\(act) "
                + "\(b.id)")
            return
        }
        // 含原子段守卫（F2-2/3）：paragraph 先物
        // 化、段级项原子化套用、table/divider/
        // 多行 code/math 否决，骨架不包原子。
        if forgeAtomSegmentGuard(act, on: b) {
            return
        }
        // 内容行集：(runs, 源任务勾选态) + 换项
        // 保真元数据（callout 头/围栏/起始号）。
        var lines: [(runs: [[String: Any]],
                      checked: Bool?)] = []
        var strip: MdStrip? = nil
        if b.type == "paragraph",
           let s = stripMdContent(b) {
            strip = s
            lines = s.lines
        } else if b.type == "todo" {
            for (i, lr) in runsSplitByLine(b.runs)
                .enumerated() {
                lines.append((lr, i == 0
                    ? b.checked : nil))
            }
        } else {
            for lr in runsSplitByLine(b.runs) {
                lines.append((lr, nil))
            }
        }
        if lines.isEmpty { lines.append(([], nil)) }
        // 落点基准：token 起点（剥后坐标）在源
        // 文本中的行/列（选区入口 = 选区起点、
        // 浏览入口 = 选区末，同字段同口径）。
        let srcText = b.text
        let tokOff = min(slashTokenStart,
                         srcText.count)
        let preSrc = String(srcText.prefix(tokOff))
        let tokLine = preSrc.filter { $0 == "\n" }
            .count
        let tokCol = preSrc.split(
            separator: "\n",
            omittingEmptySubsequences: false)
            .last?.count ?? 0
        // 骨架化行集：(行 runs, 骨架前缀长)。
        var forged: [(runs: [[String: Any]],
                      pre: Int)] = []
        func wrap(_ prefix: String,
                  _ lr: [[String: Any]]) {
            forged.append((
                prefix.isEmpty ? lr
                    : [["text": prefix]] + lr,
                prefix.count))
        }
        // 骨架模板单源：前缀/围栏读 core 规格行。
        var tableSeedSel = 0
        let spec = SlashCmds.spec(act)
        let specPrefix = spec?.sourcePrefix ?? ""
        switch act {
        case "heading1", "heading2", "heading3":
            for (i, l) in lines.enumerated() {
                wrap(i == 0 ? specPrefix : "", l.runs)
            }
        case "quote":
            for l in lines { wrap(specPrefix, l.runs) }
        case "callout":
            let cont = SlashCmds.spec("quote")?
                .sourcePrefix ?? "> "
            if let header = strip?.calloutHeader {
                // 源即 callout：头行原文整行保留
                // （样式/标题/折叠符逐字幂等），
                // 正文行自次行起逐行续行前缀。
                forged.append(([["text": header]],
                               header.count))
                for l in lines { wrap(cont, l.runs) }
            } else {
                for (i, l) in lines.enumerated() {
                    wrap(i == 0 ? specPrefix : cont,
                         l.runs)
                }
            }
        case "todo":
            let checkedPrefix = specPrefix
                .replacingOccurrences(
                    of: "[ ]", with: "[x]")
            for l in lines {
                wrap(l.checked == true
                    ? checkedPrefix : specPrefix, l.runs)
            }
        case "bulletList":
            for l in lines { wrap(specPrefix, l.runs) }
        case "numberList":
            // 源为有序列表时起始号保真（同项重
            // 选不 renumber），余从 1 起。编号形
            // 由规格 {n} 模板派生。
            let start = strip?.listStart ?? 1
            for (i, l) in lines.enumerated() {
                wrap(specPrefix.replacingOccurrences(
                    of: "{n}", with: "\(start + i)"),
                    l.runs)
            }
        case "codeBlock", "mathBlock":
            // 源代码块围栏开行原文保留，闭行取围栏符列。
            let open = act == "codeBlock"
                ? (strip?.codeFence ?? specPrefix)
                : specPrefix
            let close = act == "codeBlock"
                ? String(open.prefix(while: {
                    $0 == "`" || $0 == "~"
                })) : (spec?.sourceSuffix ?? specPrefix)
            forged.append(([["text": open]],
                           open.count))
            for l in lines { wrap("", l.runs) }
            forged.append(([["text": close]],
                           close.count))
        case "table":
            // 表格骨架（2026-12-09 补项）：源已是
            // 表格走源行原路幂等；空正文双列种子
            // 表头（粗体过门控）+ 分隔行 + 空数据
            // 行，首列种子选中打字替换；有正文首
            // 行表头、余行数据行（与 core
            // slash_table_source 同形，竖线转义）。
            if mdKind(for: b) == "table" {
                for l in lines { wrap("", l.runs) }
            } else {
                let seed1 = Lang.t(spec?.seedKey ?? "")
                let seed2 = Lang.t("editor.table_col2")
                let bodyLines = lines.map { l in
                    l.runs.compactMap {
                        $0["text"] as? String
                    }.joined()
                }
                let esc = { (t: String) in
                    t.replacingOccurrences(
                        of: "|", with: "\\|")
                }
                if bodyLines.allSatisfy({
                    $0.trimmingCharacters(
                        in: .whitespaces).isEmpty
                }) {
                    forged = [
                        ([["text":
                            "| **\(seed1)** | **\(seed2)** |"]], 4),
                        ([["text": "| --- | --- |"]], 0),
                        ([["text": "|  |  |"]], 0),
                    ]
                    tableSeedSel = seed1.count
                } else {
                    let head = esc(bodyLines[0]
                        .trimmingCharacters(
                            in: .whitespaces))
                    forged = [
                        ([["text":
                            "| **\(head)** | **\(seed2)** |"]], 4),
                        ([["text": "| --- | --- |"]], 0),
                    ]
                    let rest = Array(bodyLines.dropFirst())
                    if rest.isEmpty {
                        forged.append(
                            ([["text": "|  |  |"]], 0))
                    } else {
                        for l in rest {
                            forged.append(([["text":
                                "| \(esc(l.trimmingCharacters(in: .whitespaces))) |  |"]], 0))
                        }
                    }
                }
            }
        case "divider":
            forged = [([["text": specPrefix]],
                       specPrefix.count)]
        default:
            // paragraph：脱骨架回普通段（内容行
            // 原样、无前缀）。
            for l in lines { wrap("", l.runs) }
        }
        // 行 runs 以 \n 连接成块 runs（joined-
        // LineRuns 同式）。
        var out: [[String: Any]] = []
        for (i, f) in forged.enumerated() {
            if i > 0 { out.append(["text": "\n"]) }
            out += f.runs
        }
        b.node = ["id": b.id, "type": "paragraph",
                  "children": BlockState
                    .childrenFrom(runs: out)]
        b.runs = out
        b.text = out.compactMap {
            $0["text"] as? String
        }.joined()
        b.checked = false
        b.nodeVersion += 1
        // 落点内容坐标（线X）：源行/列先剥旧骨架
        // （围栏/callout头占首行、前缀占列）再套新行偏移。
        let srcHead = (strip?.codeFence != nil || strip?.calloutHeader != nil) ? 1 : 0
        let contentLine = max(0, min(tokLine - srcHead, lines.count - 1))
        let srcLines = srcText.split(separator: "\n", omittingEmptySubsequences: false)
        let contentLen = lines[contentLine].runs.compactMap { $0["text"] as? String }.joined().count
        let oldPre = strip == nil ? 0 : max(0, (srcLines.indices.contains(tokLine) ? srcLines[tokLine].count : 0) - contentLen)
        let contentCol = max(0, tokCol - oldPre)
        let newHead = (act == "codeBlock" || act == "mathBlock" || (act == "callout" && strip?.calloutHeader != nil)) ? 1 : 0
        let caretLine = min(contentLine + newHead, forged.count - 1)
        var caret = 0
        var acc = 0
        for (i, f) in forged.enumerated() {
            let lineLen = f.runs.compactMap {
                $0["text"] as? String
            }.joined().count
            if i == caretLine {
                caret = acc + f.pre + min(
                    contentCol, lineLen - f.pre)
            }
            acc += lineLen + 1
        }
        if act == "divider", dividerImmediate {
            // 分隔线选即渲染（Web ops.rs divider
            // 特例）：落 --- 源码形态但不进编辑
            // 态（清 editing、焦点不落本块 → 派
            // 生 preview），尾随空段承接光标
            // （已有空段复用，dividerTrail 单
            // 点）；去向记行。
            if editingBlockId == b.id {
                editingBlockId = nil
            }
            let trail = dividerTrail(after: b)
            focusBlockId = trail.block.id
            focusCaretEnd = false
            pendingCaretOffset = 0
            DiagLog.shared.log(.info,
                "EDIT md forge divider \(b.id) "
                + "immediate-render "
                + "trail=\(trail.block.id) "
                + "reused=\(trail.reused ? 1 : 0)")
            return
        }
        noteFocusSessionBegan(b.id)
        focusBlockId = b.id
        focusCaretEnd = false
        pendingCaretOffset = caret
        pendingSelectionLength = tableSeedSel
        if tableSeedSel > 0 {
            pendingSelectionLength = tableSeedSel
            DiagLog.shared.log(.info,
                "EDIT slash table seed selected "
                + "len=\(tableSeedSel) \(b.id)")
        }
        DiagLog.shared.log(.info,
            "EDIT md forge \(act) \(b.id) "
            + "kind=\(mdKind(for: b))")
    }

}

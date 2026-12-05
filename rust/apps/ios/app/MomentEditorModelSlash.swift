// MomentEditorModelSlash.swift：EditorModel 作用域拆分（斜杠命令执行面）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentEditorModel.swift 迁出，核心状态留在原文件。
import Foundation
import SwiftUI
import UIKit
extension EditorModel {
    /// 文本变化时跟随（Web 桥 processInput 口径）：光标
    /// 前最后一个「/」起、无空白至光标为 token（块内任意
    /// 位置可触发，含列表项）；URL 形 token 抑制；查询
    /// ≤30 字。token 区间与选区以字符偏移记下，执行时
    /// 按偏移剥离/包裹（审计 C S-1/S-3）。
    func updateSlash(for block: BlockState,
                     selUTF16: NSRange,
                     caretX: CGFloat? = nil,
                     caretLineTop: CGFloat? = nil,
                     caretLineBottom: CGFloat? = nil) {
        // 触发面守卫集（M-01，Web 口径对齐）：Web
        // 于 heading/quote 内不弹（原版 use-slash +
        // blockquote 守卫，audit2 §3.2）；此前仅排
        // codeBlock/callout，heading/quote 仍可弹。
        // 对齐后可弹集 = paragraph / todo / list-item。
        let eligible = (block.isText
            || block.type == "list-item")
            && block.type != "codeBlock"
            && block.type != "callout"
            && block.type != "heading"
            && block.type != "quote"
        guard eligible else {
            if slashBlockId == block.id { slashBlockId = nil }
            return
        }
        let ns = block.text as NSString
        let start16 = min(selUTF16.location, ns.length)
        let end16 = min(selUTF16.location
            + selUTF16.length, ns.length)
        let selStart = ns.substring(to: start16).count
        let caret = ns.substring(to: end16).count
        let selLen = caret - selStart
        let chars = Array(block.text)
        var tokenStart: Int? = nil
        var i = caret
        while i > 0 {
            let c = chars[i - 1]
            if c == " " || c == "\n" || c == "\t" || c == "　" {
                break
            }
            if c == "/" { tokenStart = i - 1; break }
            i -= 1
        }
        func close() {
            if slashBlockId == block.id {
                slashBlockId = nil
            }
        }
        guard let ts = tokenStart else { close(); return }
        // URL 抑制（B-04/m-03 根治，Web editor.js
        // processInput 逐字移植）：含本斜杠的非空白
        // token（自斜杠向前至空白为止、含斜杠本身）
        // 剥前导括号引号后，大小写不敏感地以
        // http://、https:// 或 www. 开头者抑制——该
        // 斜杠是手打 URL 的一部分、非命令触发。旧
        // 口径（前字为 : 或 / 抑制 + 所在词词首判、
        // 大小写敏感、无剥除）在 HTTP://、(www. 等
        // 形态与 Web 分叉，已废。
        var tokStart = ts
        while tokStart > 0
            && !chars[tokStart - 1].isWhitespace {
            tokStart -= 1
        }
        var tok = String(chars[tokStart...ts])
        let leadChars: Set<Character> = [
            "(", "[", "{", "<", "\"", "'", "‘",
        ]
        while let f = tok.first, leadChars.contains(f) {
            tok.removeFirst()
        }
        let tokLow = tok.lowercased()
        if tokLow.hasPrefix("http://")
            || tokLow.hasPrefix("https://")
            || tokLow.hasPrefix("www.") {
            close()
            return
        }
        let query = String(chars[(ts + 1)..<caret])
        guard query.count <= 30 else { close(); return }
        if let caretX { slashAnchorX = caretX }
        if let caretLineTop, let caretLineBottom {
            // 纵向行锚与触发块绑定（B-03）：面板只
            // 对绑定块用行锚，异块/缺失走块底回退。
            slashAnchorTopY = caretLineTop
            slashAnchorBottomY = caretLineBottom
            slashAnchorBlockId = block.id
        }
        if slashBlockId != block.id || slashQuery != query {
            // 新开面板/查询变更：选中归零（首行）。
            slashSel = 0
        }
        if slashBlockId != block.id {
            // 面板新开打点（结果侧量测）：锚点 X 在位
            // 与否据此判读 F18 链路。
            DiagLog.shared.log(.info,
                "SLASH open id=\(block.id) "
                + "anchorX=\(Int(slashAnchorX))")
        }
        slashBlockId = block.id
        slashQuery = query
        slashTokenStart = ts
        slashTokenLen = caret - ts
        slashSelStart = selStart
        slashSelLen = selLen
    }


    /// runs 按字符区间删除（token 剥离），同步 text。
    private func removeRunRange(_ b: BlockState, start: Int,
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

    /// runs 区间打标记（必要时在边界切分 run）。
    private func markRunRange(_ b: BlockState, start: Int,
                              len: Int, key: String,
                              value: Any = true) {
        guard len > 0 else { return }
        var out: [[String: Any]] = []
        var pos = 0
        for r in b.runs {
            let t = r["text"] as? String ?? ""
            let rl = t.count
            let segS = max(pos, start)
            let segE = min(pos + rl, start + len)
            if segS >= segE {
                out.append(r)
                pos += rl
                continue
            }
            let l = segS - pos
            let rr = segE - pos
            if l > 0 {
                var a = r
                a["text"] = String(t.prefix(l))
                out.append(a)
            }
            var mid = r
            mid["text"] = String(t.dropFirst(l)
                .prefix(rr - l))
            mid[key] = value
            out.append(mid)
            if rr < rl {
                var c = r
                c["text"] = String(t.dropFirst(rr))
                out.append(c)
            }
            pos += rl
        }
        b.runs = out
        b.nodeVersion += 1
    }

    /// runs 指定字符偏移插入一个 run，同步 text。
    private func insertRun(_ b: BlockState, at: Int,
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
    private func adjustedSel(_ s0: Int, _ l0: Int,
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
    private func trimmedSel(_ b: BlockState, _ s: Int,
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

    func trailingParagraph(after b: BlockState)
        -> BlockState {
        let p = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "paragraph",
            "children": [["text": ""]],
        ])
        if let i = blocks.firstIndex(where: { $0 === b }) {
            blocks.insert(p, at: i + 1)
        } else {
            blocks.append(p)
        }
        return p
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

    /// MD 源段落的纯内容行（Web strip_md_prefixes
    /// 的真块型等价，M-05）：经 md_parse_json 同
    /// 一解析器（与 Web strip 所用 classify 同源
    /// core）取载荷——Code 取 code 逐行、List 取
    /// 各项 segs、Callout/Quote 取各段 segs、
    /// Heading 取标题 segs；行内标记经 MdRender
    /// .runs 保真为真 runs（F-07 口径：原生保
    /// runs 优于 Web 的源段落形态）。Rich/Table/
    /// Divider 三类 Web strip 为恒等、非 MD 段落
    /// 同——一律返回 nil 走 runs 原路（恒等价）；
    /// 解析形态与分类不符、子块无 segs 时亦回
    /// nil 兜底（保内容优先于剥前缀）。解析直调
    /// FFI 不走 mdKind/mdBlocks 缓存对：该缓存在
    /// 文本变更时只清 blocks 不复位 done 标记，
    /// 转换路径若经它取树可能读到陈旧空树致剥
    /// 前缀静默失效（隐患定性见 E3 报告，归预览
    /// 领地另行处置）。
    private func stripMdLineRuns(_ b: BlockState)
        -> [[[String: Any]]]? {
        guard b.type == "paragraph" else { return nil }
        let kind = mdKind(for: b)
        guard ["Code", "List", "Callout", "Quote",
               "Heading"].contains(kind) else {
            return nil
        }
        let json = mdParseJson(text: b.text)
        let parsed = (try? JSONSerialization.jsonObject(
            with: Data(json.utf8))) as? [Any] ?? []
        guard let first = parsed.first,
              let d = first as? [String: Any],
              let k = d.keys.first, k == kind,
              let v = d[k] as? [String: Any]
        else { return nil }
        func plainLines(_ s: String) -> [[[String: Any]]] {
            var ls = s.components(separatedBy: "\n")
                .map { $0.isEmpty
                    ? [[String: Any]]()
                    : [["text": $0]] }
            if s.hasSuffix("\n"), ls.count > 1 {
                ls.removeLast()
            }
            return ls
        }
        switch kind {
        case "Code":
            return plainLines(v["code"] as? String ?? "")
        case "List":
            return (v["items"] as? [Any] ?? []).map {
                MdRender.runs(
                    ($0 as? [String: Any])?["segs"]
                        as? [Any] ?? [])
            }
        case "Callout", "Quote":
            var out: [[[String: Any]]] = []
            for sub in v["blocks"] as? [Any] ?? [] {
                guard let sd = sub as? [String: Any],
                      let sk = sd.keys.first,
                      let sv = sd[sk] as? [String: Any],
                      let segs = sv["segs"] as? [Any]
                else { return nil }
                out.append(MdRender.runs(segs))
            }
            return out
        case "Heading":
            return [MdRender.runs(
                v["segs"] as? [Any] ?? [])]
        default:
            return nil
        }
    }

    /// 转列表的行集（F-06/M-05）：MD 源段落先剥
    /// 前缀取纯内容行，其余按 runs 内换行逐行切分。
    private func listLineRuns(_ b: BlockState)
        -> [[[String: Any]]] {
        if let stripped = stripMdLineRuns(b) {
            return stripped
        }
        return runsSplitByLine(b.runs)
    }

    /// 行 runs 以 \n 连接成单块 runs（转提示取纯
    /// 内容后重组正文用）。
    private func joinedLineRuns(
        _ lines: [[[String: Any]]]) -> [[String: Any]] {
        var out: [[String: Any]] = []
        for (i, lr) in lines.enumerated() {
            if i > 0 { out.append(["text": "\n"]) }
            out += lr
        }
        return out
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

    /// 行内斜杠命令（Web applyInline 口径）：剥 token 后
    /// 按修正选区包裹；无选区插入占位「文字」并打标，
    /// 光标落其后。link 转链接表单（提交时按选区挂链
    /// 或插入字面链接）。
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
        if l > 0 {
            if act == "hashtag" {
                // 标签（2026-12-04 用户裁定恢复，原版
                // inline_hashtag ['#','']）：与行内公式
                // 同族——'#' 是字面文本（编辑态保留字
                // 面、落盘纯文本），只在选区首加前缀、
                // 无后缀；产出由首页标签扫描（Home
                // tags）派生卡面胶囊，不入 runs 标记
                // 模型、不造第二格式。
                insertRun(b, at: s, run: ["text": "#"])
                pendingCaretOffset = s + l + 1
            } else if act == "highlight" {
                insertRun(b, at: s + l, run: ["text": "=="])
                insertRun(b, at: s, run: ["text": "=="])
                pendingCaretOffset = s + l + 2
            } else if act == "mathInline" {
                // 行内公式（原生增强，原版无）：与高亮
                // 同族——$ 是字面文本（编辑态保留字面、
                // 预览经 core has_math_syntax/split_math
                // 切分），不入 runs 标记模型。
                insertRun(b, at: s + l, run: ["text": "$"])
                insertRun(b, at: s, run: ["text": "$"])
                pendingCaretOffset = s + l + 1
            } else {
                markRunRange(b, start: s, len: l, key: act)
                pendingCaretOffset = s + l
            }
        } else {
            let at = slashTokenStart
            if act == "hashtag" {
                // 无选区占位：'#'+种子文纯文本（同高亮
                // 占位口径：写入时按当前语言解析、落盘
                // 纯文本）；不走下方通例——通例会给种
                // 子文打 act 标记键，hashtag 非标记型、
                // 打标即造第二格式。
                let ph = "#\(Lang.t("editor.inline_seed"))"
                insertRun(b, at: at, run: ["text": ph])
                pendingCaretOffset = at + ph.count
            } else if act == "highlight" {
                // 占位文走语言包键（fix_factory_seed_
                // i18n_2，同种子文口径）：写入时按当前
                // 语言解析、落盘仍为纯文本，存量已落盘
                // 字面量是用户内容、不迁移不改写。
                let ph = "==\(Lang.t("editor.inline_seed"))=="
                insertRun(b, at: at, run: ["text": ph])
                pendingCaretOffset = at + ph.count
            } else if act == "mathInline" {
                // 无选区占位不用「文字」：core 内容启
                // 发式（mathml looks_like_math_expr-
                // ession）只认数学形态内容，CJK 占位
                // 过不了门控——段落不入 MD 预览、插
                // 入如无操作（与高亮 ==文字== 占位即
                // 渲染分叉）。单个 ASCII 字母恒过门
                // 控，$x$ 插入即渲染、光标落其后（与
                // 高亮占位同落点口径）。
                // 改判注（2026-11-30）：门控已按用户
                // 裁定放宽（纯字母词形也认定，见
                // feat_math_gate_loosen），CJK 占位现
                // 亦过门控；占位仍用 $x$——插入即渲染
                // 的确定性口径不依赖放宽面。
                insertRun(b, at: at, run: ["text": "$x$"])
                pendingCaretOffset = at + 3
            } else {
                let ph = Lang.t("editor.inline_seed")
                insertRun(b, at: at,
                          run: ["text": ph, act: true])
                pendingCaretOffset = at + ph.count
            }
        }
        focusBlockId = b.id
        focusCaretEnd = false
    }

    /// 斜杠命令执行（Web 分流口径）：行内命令就地标记；
    /// 图片/画廊落占位块 + 尾随空段；其余转块型。触发
    /// 块可在顶层或列表项内（块型命令先升格）。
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
            slashBlockId = nil
            return
        }
        // link 例外：表单在斜杠面板内原地替换列表，
        // 会话保留到表单收口；最近使用也改到提交成功
        // 时记录（Web 口径）。F-13：开表单不压历史、
        // 不落盘——历史在提交时由 applyLink 压栈，
        // 取消路径零副作用（原文不丢字、无幽灵撤销
        // 步）。
        if act != "link" {
            slashBlockId = nil
            SlashCmds.recordRecent(act)
            pushHistory()
        }
        let inlineActs: Set<String> = [
            "bold", "italic", "code", "strikethrough", "hashtag",
            "highlight", "link", "mathInline",
        ]
        if inlineActs.contains(act) {
            applyInlineSlash(act, on: target)
            if act != "link" { scheduleSave() }
            DiagLog.shared.log(.info,
                "EDIT slash \(act) \(target.id)")
            return
        }
        removeRunRange(target, start: slashTokenStart,
                       len: slashTokenLen)
        // 列表项 × 列表命令 = 整表换型（F-04，Web
        // op_convert Item 臂）：只改父表 type 并清
        // start，项集/序/runs 全保留，不升格拆表；
        // 落点回触发项 token 起点（Web D-11 同位）。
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
                "EDIT slash \(act) \(target.id)")
            return
        }
        var b = target
        if let list = parentList {
            b = promoteListItem(list: list, item: target)
        }
        func convert(_ type: String,
                     level: Int? = nil) {
            // children 以当前 runs 重组（token 已剥
            // 离），类型字段走转换单点（清旧设新，
            // E3）；calloutType 不在此写——重转保
            // 留变体、新转入缺省 note（M-04）。
            var n = b.node
            n["children"] = BlockState.childrenFrom(
                runs: b.runs)
            b.node = n
            convertNodeType(b, type: type,
                            level: level ?? 2)
            b.text = b.runs.compactMap {
                $0["text"] as? String
            }.joined()
            b.nodeVersion += 1
        }
        switch act {
        case "heading1": convert("heading", level: 1)
        case "heading2": convert("heading", level: 2)
        case "heading3": convert("heading", level: 3)
        case "paragraph": convert("paragraph")
        case "quote": convert("quote")
        case "todo":
            convert("todo")
            // 尾随空段（M-03）：顶层路径补（Web
            // op_convert Top 臂口径）；列表项升格
            // 路 Web Item 臂不补、同口径不补。
            if parentList == nil {
                ensureTrailingEmptyPara(after: b)
            }
        case "codeBlock": convert("codeBlock")
        case "mathBlock":
            // 公式块（原生增强，原版无）：$$ 围栏包
            // 裹既有正文后走段落转换落盘（MD 公式无
            // 独立块型，段落即其落盘形态）；失焦预览
            // 经 core 切分，独占段成块级公式（md.rs
            // 独占段 Math 分支）。B-01 根治：旧整体
            // 替换 runs 静默弃正文，与其余 23 项转换
            // 保内容通例分叉；改以围栏两行夹住原
            // runs（行内标记随行保留），正文为空时
            // 产出与旧围栏三行逐字同。光标落中行行
            // 首（偏移 3），尾段统一落点不覆盖（已
            // 入下方排除名单）。
            if b.text.isEmpty {
                b.runs = [["text": "$$\n\n$$"]]
            } else {
                b.runs = [["text": "$$\n"]] + b.runs
                    + [["text": "\n$$"]]
            }
            convert("paragraph")
            focusBlockId = b.id
            focusCaretEnd = false
            pendingCaretOffset = 3
        case "callout":
            // M-05：顶层 MD 源段落先剥前缀取纯内
            // 容再转（Web strip 后入 Callout 臂）；
            // 列表项升格路 Web Item 臂不剥、同口
            // 径不剥。转代码块例外不剥——真块型
            // 口径下正文原样入 codeBlock（F-07 定
            // 案：保 runs），与 Web 围栏臂保留原文
            // 同果（D-13）。
            if parentList == nil,
               let lines = stripMdLineRuns(b) {
                b.runs = joinedLineRuns(lines)
            }
            convert("callout")
            // 尾随空段：顶层路径补（Web op_convert
            // 顶层臂 callout 与 todo 同臂，斜杠审计
            // S7）；列表项升格路 Web Item 臂不补、
            // 同口径不补。
            if parentList == nil {
                ensureTrailingEmptyPara(after: b)
            }
        case "divider":
            b.node = ["id": b.id, "type": "divider"]
            b.nodeVersion += 1
            let p = trailingParagraph(after: b)
            focusBlockId = p.id
            focusCaretEnd = false
        case "bulletList", "numberList":
            // 逐行拆项（F-06）：多行文本按行成项
            // （MD 源段落先剥前缀，M-05；行集口径
            // 见 listLineRuns）。本 case 只达顶层源
            // （列表项 × 列表命令已在上方整表换型
            // 早路返回）。
            let lineRuns = listLineRuns(b)
            var items: [BlockState] = []
            for lr in lineRuns {
                let item = BlockState(node: [
                    "id": "b-" + UUID().uuidString
                        .prefix(8).lowercased(),
                    "type": "list-item",
                    "children": BlockState.childrenFrom(
                        runs: lr),
                ])
                item.runs = lr
                item.text = lr.compactMap {
                    $0["text"] as? String
                }.joined()
                items.append(item)
            }
            if items.isEmpty {
                let item = BlockState(node: [
                    "id": "b-" + UUID().uuidString
                        .prefix(8).lowercased(),
                    "type": "list-item",
                    "children": [[String: Any]](),
                ])
                items.append(item)
            }
            b.node = [
                "id": b.id,
                "type": act == "bulletList"
                    ? "bulleted-list" : "numbered-list",
                "children": [],
            ]
            b.itemStates = items
            b.nodeVersion += 1
            // 落点回 token 所在行/行内偏移（token 已
            // 剥离，按剥离后文本计行）；单行时与旧口
            // 径同值。
            let pre = String(b.text.prefix(
                min(slashTokenStart, b.text.count)))
            let caretLine = pre.filter { $0 == "\n" }.count
            let lineOff = pre.split(
                separator: "\n",
                omittingEmptySubsequences: false)
                .last?.count ?? 0
            let ci = items[min(caretLine, items.count - 1)]
            focusBlockId = ci.id
            focusCaretEnd = false
            pendingCaretOffset = min(lineOff, ci.text.count)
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
        case "imgTextCard", "imageTextRow":
            // 占位文案落数据（原版口径），尾随空段承接
            // 焦点（原子卡本身无文本面可落）。文案走
            // 语言包键（fix_seed_placeholder_i18n，
            // 双端同改）：写入时按当前语言解析、落盘
            // 仍为纯文本（与标题回退 editor.untitled
            // 落盘同式），存量文档已落盘字面量是用户
            // 内容、不迁移不改写。
            let ph = act == "imgTextCard"
                ? Lang.t("media.imgtext_seed")
                : Lang.t("media.imgtext_row_seed")
            b.node = ["id": b.id, "type": act, "text": ph]
            b.text = ph
            b.nodeVersion += 1
            let p = trailingParagraph(after: b)
            focusBlockId = p.id
            focusCaretEnd = false
        case "musicCard":
            b.node = ["id": b.id, "type": "musicCard",
                      "status": "input", "url": ""]
            b.nodeVersion += 1
            _ = trailingParagraph(after: b)
            // 焦点落输入胶囊本身（Web 口径）。
            focusMusicId = b.id
        default:
            break
        }
        if act != "divider" && act != "image"
            && act != "gallery" && act != "musicCard"
            && act != "bulletList" && act != "numberList"
            && act != "imgTextCard" && act != "imageTextRow"
            && act != "mathBlock" {
            // 转块型后光标落 token 起点（Web pos 口径）。
            focusBlockId = b.id
            focusCaretEnd = false
            pendingCaretOffset = min(slashTokenStart,
                                     b.text.count)
        }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT slash \(act) \(b.id)")
    }

    /// 链接表单提交（Web applyLink 口径）：有选区按区
    /// 间挂链；无选区在 token 处插入字面 MD 链接（文本
    /// 取语言包键 editor.link_seed，URL 括号先转义）。
    @discardableResult
    func applyLink(url: String) -> Bool {
        guard let bid = linkFormBlockId else { return false }
        var found: BlockState?
        if let b = blocks.first(where: { $0.id == bid }) {
            found = b
        } else {
            for l in blocks where l.isList {
                if let it = l.itemStates.first(
                    where: { $0.id == bid }) {
                    found = it
                    break
                }
            }
        }
        guard let b = found
        else { linkFormBlockId = nil; return false }
        let trimmed = url.trimmingCharacters(
            in: .whitespaces)
        // 校验面（SL-16 随 B-04 批对齐）：Web
        // submit_slash_link 以 URL 解析 + 协议白
        // 名单（http:/https:）判；旧原生仅前缀判，
        // 「http://」空串、内含空白等不可解析形也
        // 放行（判定面更宽）。改解析口径：可解析、
        // scheme 为 http/https、host 非空才过。
        guard let parsed = URL(string: trimmed),
              let scheme = parsed.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              let host = parsed.host, !host.isEmpty
        else { return false }
        linkFormBlockId = nil
        slashBlockId = nil
        SlashCmds.recordRecent("link")
        pushHistory()
        // F-13 提交时剥 token：打开时只记账未剥，
        // 此刻剥除，再以打开同式换算（adjustedSel
        // + trimmedSel，序列与旧即时剥离逐字同）把
        // 快照选区映射到剥后坐标。无选区插入点
        // linkTokenStart 在剥后坐标系同位，不变。
        // 校验不过的提交在上方已 return，token 与
        // 正文俱在、不丢字。
        removeRunRange(b, start: linkTokenStart,
                       len: linkTokenLen)
        var (ls, ll) = adjustedSel(linkSelStart,
                                   linkSelLen,
                                   tokenStart: linkTokenStart,
                                   tokenLen: linkTokenLen)
        (ls, ll) = trimmedSel(b, ls, ll)
        linkSelStart = ls
        linkSelLen = ll
        if linkSelLen > 0 {
            markRunRange(b, start: linkSelStart,
                         len: linkSelLen, key: "_link",
                         value: trimmed)
            markRunRange(b, start: linkSelStart,
                         len: linkSelLen, key: "underline")
            pendingCaretOffset = linkSelStart + linkSelLen
        } else {
            let esc = trimmed
                .replacingOccurrences(of: "(", with: "%28")
                .replacingOccurrences(of: ")", with: "%29")
            // 链接文本走语言包键（fix_factory_seed_
            // i18n_2，同种子文口径）：写入时按当前语言
            // 解析、落盘仍为纯文本，存量不迁移。
            let literal = "[\(Lang.t("editor.link_seed"))](\(esc))"
            insertRun(b, at: linkTokenStart,
                      run: ["text": literal])
            pendingCaretOffset = linkTokenStart
                + literal.count
        }
        focusBlockId = b.id
        focusCaretEnd = false
        scheduleSave()
        return true
    }

    /// 标题/Callout 回车（Web 口径）：不拆文本，整段保
    /// 留、其后插空段落并落焦。
    func headingEnter(_ block: BlockState) {
        pushHistory()
        let p = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "paragraph",
            "children": [["text": ""]],
        ])
        if let i = blocks.firstIndex(
            where: { $0 === block }) {
            blocks.insert(p, at: i + 1)
        } else {
            blocks.append(p)
        }
        focusBlockId = p.id
        focusCaretEnd = false
        scheduleSave()
        presentRun(anchorId: block.id,
                   reason: "heading-enter")
    }

}

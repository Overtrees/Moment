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
        // 浏览模式（入口③）：面板无 token 开启时
        // 触发块跳过 token 重判（打字不关面板、
        // 查询恒空）；焦点已离触发块则浏览自清、
        // 回落常规判读。
        if slashBrowse {
            if slashBlockId == block.id { return }
            slashBrowse = false
        }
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
    /// FFI 不走 mdBlocks 缓存（取当前文本的树、
    /// 与缓存世代无关）。
    /// 大小写根治（fix_editor_md_dual_state，
    /// P-9 复核销账）：mdKind 的分类串是 FFI
    /// md_classify 的小写口径（code/list/…），
    /// 解析树键是 serde 外部标签的大写口径
    /// （Code/List/…）——旧形态以大写集比对
    /// mdKind 恒不命中、本函数恒回 nil（剥前缀
    /// 静默失效、换项叠前缀的根源），现以映射
    /// 表对齐两口径、switch 按小写分类分流。
    private func stripMdLineRuns(_ b: BlockState)
        -> [[[String: Any]]]? {
        guard b.type == "paragraph" else { return nil }
        let kind = mdKind(for: b)
        let keyByKind = ["code": "Code", "list": "List",
                         "callout": "Callout",
                         "quote": "Quote",
                         "heading": "Heading"]
        guard let pkey = keyByKind[kind] else {
            return nil
        }
        let json = mdParseJson(text: b.text)
        let parsed = (try? JSONSerialization.jsonObject(
            with: Data(json.utf8))) as? [Any] ?? []
        guard let first = parsed.first,
              let d = first as? [String: Any],
              let k = d.keys.first, k == pkey,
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
        case "code":
            return plainLines(v["code"] as? String ?? "")
        case "list":
            return (v["items"] as? [Any] ?? []).map {
                MdRender.runs(
                    ($0 as? [String: Any])?["segs"]
                        as? [Any] ?? [])
            }
        case "callout", "quote":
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
        case "heading":
            return [MdRender.runs(
                v["segs"] as? [Any] ?? [])]
        default:
            return nil
        }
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
            slashBlockId = nil
            return
        }
        executeSlash(act, target: target,
                     parentList: parentList, via: "token")
    }

    /// 斜杠命令执行·选区入口（入口②，17:12 增
    /// 补）：选区条点项即套用——按活视图选区现
    /// 取现算，快照以零长 token 预置（token 起
    /// 点 = 选区起点），执行体读同一组 slash*
    /// 字段：剥离恒空操作、选区修正恒等、行内
    /// 包裹与段级 forge 与 token 路逐字同路，
    /// 不另立第二套套用逻辑。
    func applySlashFromSelection(_ act: String) {
        guard let sel = liveTextSelection() else {
            DiagLog.shared.log(.warn,
                "EDIT md apply \(act) via=sel miss")
            return
        }
        slashTokenStart = sel.start
        slashTokenLen = 0
        slashSelStart = sel.start
        slashSelLen = sel.len
        executeSlash(act, target: sel.block,
                     parentList: sel.parentList,
                     via: "sel")
        // 行内套用的选区保真（17:07 增补）：包裹
        // 后选区保持罩住原文——执行体按 token 路
        // 口径把落点收在原文之后，本入口按原文
        // 区间重投（前缀位移按项计：高亮 ==、公
        // 式 $、标签 # 各自的前缀长；标记型零位
        // 移）。link 开表单不入此面。
        let wrapPre: [String: Int] = [
            "highlight": 2, "mathInline": 1,
            "hashtag": 1, "bold": 0, "italic": 0,
            "code": 0, "strikethrough": 0,
        ]
        if sel.len > 0, let pre = wrapPre[act] {
            pendingCaretOffset = sel.start + pre
            pendingSelectionLength = sel.len
        }
    }

    /// 斜杠面板·浏览入口（入口③，17:12 增补）：
    /// 仅光标无选区时由工具栏钮开面板——快照以
    /// 零长 token + 当前选区（或光标位）预置、
    /// slashBrowse 置位，面板行仍走 applySlash
    /// token 入口（tokenLen=0 使剥离为空操作）；
    /// 段级项套当前段、行内项按快照选区包裹。
    func openSlashBrowse() {
        guard let sel = liveTextSelection() else {
            DiagLog.shared.log(.warn,
                "EDIT slash browse miss")
            return
        }
        slashTokenStart = sel.start + sel.len
        slashTokenLen = 0
        slashSelStart = sel.start
        slashSelLen = sel.len
        slashQuery = ""
        slashSel = 0
        slashBrowse = true
        slashBlockId = sel.block.id
        DiagLog.shared.log(.info,
            "EDIT slash browse \(sel.block.id)")
    }

    /// 活选区现取（套用执行时点）：聚焦文本视
    /// 图的选区 → 字符口径 (块, 父表, 起点, 长
    /// 度)。游程面经 runMap.locate 换算、终点
    /// 钳制在起始块内（行内套用不跨段，17:07
    /// 增补边界；段级项只消费起始块）；单块面
    /// 选区即块内偏移。无活视图/无定位回 nil。
    func liveTextSelection() -> (block: BlockState,
        parentList: BlockState?, start: Int,
        len: Int)? {
        guard let bid = liveSelBlockId
                ?? focusBlockId ?? editingBlockId,
              let tv = tvForBlock(bid)
        else { return nil }
        let range = tv.selectedRange
        if let rc = tv.delegate as? RunCoordinator {
            guard let s = rc.runMap.locate(
                    range.location),
                  let seg = rc.runMap.segment(
                    forBlockId: s.block.id)
            else { return nil }
            let endLoc = rc.runMap.locate(
                range.location + range.length)
            let endLocal = endLoc?.block === s.block
                ? (endLoc?.local ?? seg.range.length)
                : seg.range.length
            let ns = s.block.text as NSString
            let start = ns.substring(
                to: min(s.local, ns.length)).count
            let end = ns.substring(
                to: min(endLocal, ns.length)).count
            return (s.block, rc.listHost, start,
                    max(0, end - start))
        }
        guard let tc = tv.delegate
                as? BlockTextView.Coordinator
        else { return nil }
        let block = tc.parent.block
        let ns = block.text as NSString
        let start = ns.substring(
            to: min(range.location, ns.length)).count
        let end = ns.substring(to: min(
            range.location + range.length,
            ns.length)).count
        return (block, tc.parent.listParent, start,
                max(0, end - start))
    }

    /// 斜杠执行体（三入口单点）：行内命令就地
    /// 标记；MD 语法项走 forge 双态路；图片/画
    /// 廊等卡片项落占位块 + 尾随空段。入口差异
    /// 只在快照预置（token/选区/浏览），本体不
    /// 分叉。
    private func executeSlash(_ act: String,
                              target: BlockState,
                              parentList: BlockState?,
                              via: String) {
        // link 例外：表单在斜杠面板内原地替换列表，
        // 会话保留到表单收口；最近使用也改到提交成功
        // 时记录（Web 口径）。F-13：开表单不压历史、
        // 不落盘——历史在提交时由 applyLink 压栈，
        // 取消路径零副作用（原文不丢字、无幽灵撤销
        // 步）。
        if act != "link" {
            slashBlockId = nil
            slashBrowse = false
            SlashCmds.recordRecent(act)
            pushHistory()
        }
        DiagLog.shared.log(.info,
            "EDIT md apply \(act) via=\(via)")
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
        // MD 语法项（双态 forge 路，fix_editor_md_
        // dual_state）：骨架构造单点 forgeMd——块
        // 归一 paragraph + 骨架文本、落焦入编辑
        // 态；旧类型转换路（convert 闭包 + 各转
        // 换臂）整替退役。paragraph 项 = 脱骨架
        // 回普通段（同路）。
        let mdActs: Set<String> = [
            "heading1", "heading2", "heading3",
            "paragraph", "quote", "callout", "todo",
            "codeBlock", "mathBlock", "divider",
            "bulletList", "numberList",
        ]
        if mdActs.contains(act) {
            forgeMd(act, on: b)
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
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT slash \(act) \(b.id)")
    }

    /// MD 段解析树首个 List 块顶层项的勾选序列
    /// （forge 待办骨架的勾选保真源）：与 strip-
    /// MdLineRuns 的 List 支同序（顶层项逐项）；
    /// 非 List 段回空。嵌套子项不在 strip 行集
    /// 内（该面既有口径），本序列与之对齐。
    private func mdTaskChecks(_ b: BlockState)
        -> [Bool?] {
        guard b.type == "paragraph",
              mdKind(for: b) == "list"
        else { return [] }
        for n in mdBlocks(for: b) {
            if let d = n as? [String: Any],
               let lv = d["List"] as? [String: Any],
               let items = lv["items"] as? [Any] {
                return items.map {
                    ($0 as? [String: Any])?["checked"]
                        as? Bool
                }
            }
        }
        return []
    }

    /// MD 骨架构造单点（设计 §5.3 forge）：源块
    /// 内容行按项骨架包裹 → 块归一 paragraph →
    /// 落焦入编辑态。三入口（token/选区/浏览）
    /// 与编辑态内换项共用本点：源为 MD 段先剥
    /// 旧骨架（stripMdLineRuns，换项不叠前缀、
    /// 往返逐字不变）；typed 块摘语义取纯文本
    /// 行（todo 首行继承勾选）；列表项已由执行
    /// 体升格。骨架只在此整串构造（§5.4 构造
    /// 原子性），落点恒在骨架前缀之后。
    private func forgeMd(_ act: String,
                         on b: BlockState) {
        // 内容行集：(runs, 源任务勾选态)。
        var lines: [(runs: [[String: Any]],
                      checked: Bool?)] = []
        if b.type == "paragraph",
           let stripped = stripMdLineRuns(b) {
            let checks = mdTaskChecks(b)
            for (i, lr) in stripped.enumerated() {
                lines.append((lr, i < checks.count
                    ? checks[i] : nil))
            }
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
        switch act {
        case "heading1", "heading2", "heading3":
            let p = act == "heading1" ? "# "
                : act == "heading2" ? "## " : "### "
            for (i, l) in lines.enumerated() {
                wrap(i == 0 ? p : "", l.runs)
            }
        case "quote":
            for l in lines { wrap("> ", l.runs) }
        case "callout":
            for (i, l) in lines.enumerated() {
                wrap(i == 0 ? "> [!NOTE] " : "> ",
                     l.runs)
            }
        case "todo":
            for l in lines {
                wrap(l.checked == true
                    ? "- [x] " : "- [ ] ", l.runs)
            }
        case "bulletList":
            for l in lines { wrap("- ", l.runs) }
        case "numberList":
            for (i, l) in lines.enumerated() {
                wrap("\(i + 1). ", l.runs)
            }
        case "codeBlock", "mathBlock":
            let fence = act == "codeBlock"
                ? "```" : "$$"
            forged.append(([["text": fence]],
                           fence.count))
            for l in lines { wrap("", l.runs) }
            forged.append(([["text": fence]],
                           fence.count))
        case "divider":
            forged = [([["text": "---"]], 3)]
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
        // 落点：骨架行（围栏项 +1 行）的内容起
        // 点 + 行内列（钳到该行内容长）。
        let caretLine = act == "codeBlock"
            || act == "mathBlock"
            ? min(tokLine + 1, forged.count - 1)
            : min(tokLine, forged.count - 1)
        var caret = 0
        var acc = 0
        for (i, f) in forged.enumerated() {
            let lineLen = f.runs.compactMap {
                $0["text"] as? String
            }.joined().count
            if i == caretLine {
                caret = acc + f.pre + min(
                    tokCol, lineLen - f.pre)
            }
            acc += lineLen + 1
        }
        editingBlockId = b.id
        focusBlockId = b.id
        focusCaretEnd = false
        pendingCaretOffset = caret
        DiagLog.shared.log(.info,
            "EDIT md forge \(act) \(b.id) "
            + "kind=\(mdKind(for: b))")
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

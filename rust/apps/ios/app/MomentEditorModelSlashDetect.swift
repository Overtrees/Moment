// MomentEditorModelSlashDetect.swift：斜杠触发检测面
// （[216] 体量拆分自 Slash，纯搬移行为等价；applyLink/
// 行内原子插入/子编辑并入，区间原语 internal 共用）。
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
                     caretLineBottom: CGFloat? = nil,
                     anchorTV: EditorTextView? = nil,
                     selectionOnly: Bool = false) {
        // 光标行窗位单点喂入（noteCaretRect，
        // 同值不发布防 body 环）。
        if let caretLineTop, let caretLineBottom {
            noteCaretRect(CGRect(
                x: caretX ?? 0, y: caretLineTop,
                width: 0,
                height: caretLineBottom
                    - caretLineTop))
        }
        // 纯选区移动（点按他段/方向键跨段）且会话
        // 属他块 = 焦点已转移：整关不接管——audit/
        // mdios 的跨块关闭只接在文本变更路（打字
        // 移块），选区路两协调器旧门恒以「会话属
        // 本块」限定刷新，点他段永不达本判定、面
        // 板跨块残留且点项仍在原段执行（模拟器
        // 复现）。选区路不做 token 接管：光标恰落
        // 他段既有 / 之后也不续开（焦点转移即关
        // 口径）；打字路（selectionOnly=false）照
        // 旧接管/关闭判定。
        if selectionOnly, let open = slashBlockId,
           open != block.id {
            invalidateSlashSession(
                reason: "focusMovedBlock")
            return
        }
        // 浏览模式（入口③）：面板无 token 开启时
        // 触发块跳过 token 重判（打字不关面板、
        // 查询恒空）；焦点/打字已移他块则旧会话
        // 整关（浏览位 + 面板同清）、回落常规判
        // 读——旧形态只清浏览位、blockId 残留，
        // 其后无 token 的 close 又被 ifBlock 限定
        // 挡下，面板跨块残留（根治判定单点即下
        // 方 close，不再按块限定）。
        if slashBrowse {
            if slashBlockId == block.id {
                // 快照随活选区刷新（线X项1）：同
                // 块打字/移光标/改选区，执行落点
                // 认当前位不认开面板时旧位。
                refreshBrowseSnapshot(
                    block: block, selUTF16: selUTF16)
                // 面板锚动态跟随输入行（用户
                // 2026-12-08 裁定）：锚 X 随光标
                // 横移即时跟随（不绑纵向位移条
                // 件），纵向锚只在行真移位时写。
                if let caretX {
                    notePanelAnchorX(blockId: block.id,
                        windowX: caretX, tv: anchorTV)
                }
                if let caretX, let caretLineTop,
                   let caretLineBottom, abs(caretLineTop
                       - (panelAnchorWindowRect()?.minY
                          ?? -9999)) > 0.5 {
                    notePanelAnchor(blockId: block.id,
                        windowRect: CGRect(x: caretX,
                            y: caretLineTop, width: 0,
                            height: caretLineBottom
                                - caretLineTop),
                        tv: anchorTV)
                }
                return
            }
            invalidateSlashSession(
                reason: "browseMovedBlock")
        }
        // 关闭判定单点：本块无 token / 不可弹 /
        // URL 抑制 / 查询过长，任一成立即关现存
        // 会话——不论会话属本块还是旧块（移块打
        // 字无 token 时旧面板必须关）；本块有合
        // 法 token 时下方直接接管会话（移块续开
        // 不经关闭）。原因细分入 Diag，跨块关闭
        // 标 CrossBlock 后缀可读去向。
        func close(_ reason: String) {
            let cross = slashBlockId != nil
                && slashBlockId != block.id
            invalidateSlashSession(
                reason: cross
                    ? reason + "CrossBlock" : reason)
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
            close("ineligible")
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
        guard let ts = tokenStart else {
            close("tokenGone"); return
        }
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
        // 链接字面内斜杠同抑制（⑤根治）：插入的
        // [文](https://…) 中 token 自空白起为
        // 「文](https://」——不以 http 开头、旧抑
        // 制漏判，链接插入后打字即以 URL 内 '/'
        // 重开面板（No matching commands 残留、
        // 打字续写恒命中）。判据扩为 token 内含
        // 「](」链接目标开界或内嵌 scheme「://」
        // （含相对目标 ](a/b) 形）：该斜杠属链接
        // 目标/URL 本体、非命令触发。真命令
        // token（/query）不含此二形、不受影响。
        // 裸域名路径同抑制（fix/long-url-typing，
        // 任务22 遗留，Web isUrlSlashToken 同口
        // 径）：example.com/very/long/… 无 scheme
        // 无 www，旧判据漏判、面板随打字常开，回
        // 车执行过滤命中的命令剥 token/转块丢字。
        // 判据 = token 首个 '/' 前尾随 host 段为多
        // 标签域名（末标签纯字母 ≥2 或全标签纯数
        // 字=IPv4，可带 :port）或单标签 host:port
        // （localhost:8080 形）；v1.2/todo、a.b/c
        // 不抑制、命令触发照常。
        var domainPath = false
        if let firstSlash = tok.firstIndex(of: "/") {
            let head = tok[..<firstSlash]
            var hostChars: [Character] = []
            for c in head.reversed() {
                let ascii = c.isASCII
                    && (c.isLetter || c.isNumber
                        || c == "." || c == "-"
                        || c == ":")
                if !ascii { break }
                hostChars.insert(c, at: 0)
            }
            var host = String(hostChars)
            var hasPort = false
            if let colon = host.lastIndex(of: ":") {
                let port = host[host.index(
                    after: colon)...]
                if !port.isEmpty,
                   port.allSatisfy({ $0.isNumber }) {
                    hasPort = true
                    host = String(host[..<colon])
                } else {
                    host = ""
                }
            }
            let labels = host.split(
                separator: ".",
                omittingEmptySubsequences: false)
            if !labels.isEmpty,
               labels.allSatisfy({ !$0.isEmpty }) {
                if labels.count == 1 {
                    domainPath = hasPort
                        && labels[0].contains(
                            where: { $0.isLetter })
                } else if let last = labels.last {
                    domainPath =
                        (last.count >= 2
                            && last.allSatisfy(
                                { $0.isLetter }))
                        || labels.allSatisfy({
                            $0.allSatisfy(
                                { $0.isNumber })
                        })
                }
            }
        }
        // 半截 scheme/www 拍（https:/、www./，含
        // 中文前缀形）：token 恰止于该斜杠时同抑
        // 制，与 Web 半截口径对齐，免单斜杠拍开
        // 面板与后续键入竞序。
        if tokLow.hasPrefix("http://")
            || tokLow.hasPrefix("https://")
            || tokLow.hasPrefix("www.")
            || tok.contains("](")
            || tokLow.contains("://")
            || tokLow.hasSuffix("https:/")
            || tokLow.hasSuffix("http:/")
            || tokLow.hasSuffix("www./")
            || domainPath {
            close("urlSuppress")
            return
        }
        let query = String(chars[(ts + 1)..<caret])
        guard query.count <= 30 else {
            close("queryTooLong"); return
        }
        if let caretX, let caretLineTop,
           let caretLineBottom {
            // 锚认宿主相对坐标单点（F11/B-03）。
            notePanelAnchor(blockId: block.id,
                windowRect: CGRect(x: caretX,
                    y: caretLineTop, width: 0,
                    height: caretLineBottom
                        - caretLineTop),
                tv: anchorTV)
        } else if let caretX {
            notePanelAnchorX(blockId: block.id,
                windowX: caretX, tv: anchorTV)
        }
        if slashBlockId != block.id || slashQuery != query {
            // 新开面板/查询变更：选中归零（首行）。
            slashSel = 0
        }
        if slashBlockId != block.id {
            // 面板新开打点（F18 链路判读）。
            DiagLog.shared.log(.trace, "SLASH open id=\(block.id) anchorX=\(Int(panelAnchorWindowRect()?.minX ?? -1)) src=panel")
        }
        slashBlockId = block.id
        slashQuery = query
        slashTokenStart = ts
        slashTokenLen = caret - ts
        slashSelStart = selStart
        slashSelLen = selLen
    }
    /// 斜杠面板·浏览入口（入口③）：工具栏钮开面板，零长 token 快照预置、
    /// slashBrowse 置位，面板行走 applySlash token 入口（剥离为空操作）。
    func openSlashBrowse() {
        guard atomEdit == nil,
              let sel = liveTextSelection() else {
            DiagLog.shared.log(.warn,
                "EDIT slash browse miss atom=\(atomEdit?.type ?? "none") src=editor-slash")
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
        // 浏览入口同写相对锚（F11），免浮层回退。
        if let tv = tvForBlock(sel.block.id),
           let end = tv.position(
               from: tv.beginningOfDocument,
               offset: tv.selectedRange.location
                   + tv.selectedRange.length) {
            let rect = tv.convert(
                tv.caretRect(for: end), to: nil)
            notePanelAnchor(blockId: sel.block.id,
                            windowRect: rect, tv: tv)
        }
        DiagLog.shared.log(.trace, "EDIT slash browse \(sel.block.id) anchorX=\(Int(panelAnchorWindowRect()?.minX ?? -1)) anchorY=\(Int(panelAnchorWindowRect()?.minY ?? -1)) src=panel")
    }

    /// 活选区现取：字符口径 (块, 父表, 起点,
    /// 长度, 终点块)；无活视图回 nil。
    func liveTextSelection() -> (block: BlockState,
        parentList: BlockState?, start: Int,
        len: Int, endBlock: BlockState?)? {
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
                    max(0, end - start), endLoc?.block)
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
                max(0, end - start), block)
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
    // ── 选区套用区（自 MomentEditorModelSlash.swift
    // 迁入，audit_md_menu_census_20261205 体量锁
    // [216] 拆分）：与 liveTextSelection 同文件，
    // 入口②③ 的数据与执行同处。
    /// MD 段级项集（forge 路项集单源）：执行
    /// 体分流与多段套用共读本集。
    static var mdForgeActs: Set<String> {
        [
            "heading1", "heading2", "heading3",
            "paragraph", "quote", "callout", "todo",
            "codeBlock", "mathBlock", "divider", "table",
            "bulletList", "numberList",
        ]
    }

    /// 行内项集（执行体分流单源）：link 亦在
    /// 此集、表单例外在执行体首判。
    static var slashInlineActs: Set<String> {
        [
            "bold", "italic", "code",
            "strikethrough", "hashtag",
            "highlight", "link", "formula",
        ]
    }

    /// 执行体已知 act 全集（未知 act 否决判据单
    /// 点）：forge 集 + 行内集 + 卡片/媒体集，
    /// 与 executeSlash 各臂逐项对账——新增命令
    /// 臂必同步入集，否则执行体首判否决记行
    /// （静默破坏改为可读 no-op）。
    static var slashKnownActs: Set<String> {
        mdForgeActs.union(slashInlineActs).union([
            "image", "gallery", "imgTextCard",
            "imageTextRow", "musicCard",
        ])
    }

    /// 分隔线尾随承接段：下一块现成空段复用，
    /// 否则新插；返回承接段与是否复用。
    func dividerTrail(after b: BlockState)
        -> (block: BlockState, reused: Bool) {
        if let i = blocks.firstIndex(
                where: { $0 === b }),
           i + 1 < blocks.count,
           blocks[i + 1].type == "paragraph",
           blocks[i + 1].text.isEmpty {
            return (blocks[i + 1], true)
        }
        return (trailingParagraph(after: b), false)
    }

    /// 斜杠选区入口（入口②）：活选区现取、
    /// 零长 token 快照，执行体同路。
    func applySlashFromSelection(_ act: String) {
        guard let sel = liveTextSelection() else {
            DiagLog.shared.log(.warn,
                "EDIT md apply \(act) via=sel miss src=editor-slash")
            return
        }
        if Self.mdForgeActs.contains(act),
           sel.parentList == nil,
           let endBlock = sel.endBlock,
           endBlock !== sel.block,
           sel.block.type == "paragraph",
           endBlock.type == "paragraph",
           applyMdSpan(act, from: sel.block,
                       to: endBlock,
                       firstCaret: sel.start) {
            return
        }
        slashTokenStart = sel.start
        slashTokenLen = 0
        slashSelStart = sel.start
        slashSelLen = sel.len
        slashSession.appliedStart = -1
        slashSession.appliedLen = 0
        executeSlash(act, target: sel.block,
                     parentList: sel.parentList,
                     via: "sel")
        // 行内套用的选区保真（F2-6）：回投读执行
        // 体真实套用区间（appliedStart/Len，物化
        // 剥定界/前缀位移已含），不再按规格
        // sourcePrefix 推算——原子段标记落 runs
        // 无前缀、物化先剥定界时旧式恒错移。执行
        // 体未回写（如 formula 原子替换选区）不
        // 重投、落点归执行体。link 开表单不入。
        let wrapActs: Set<String> = [
            "highlight", "formula", "hashtag",
            "bold", "italic", "code",
            "strikethrough",
        ]
        if sel.len > 0, wrapActs.contains(act),
           slashSession.appliedStart >= 0 {
            pendingCaretOffset
                = slashSession.appliedStart
            pendingSelectionLength
                = slashSession.appliedLen
            DiagLog.shared.log(.info,
                "EDIT slash sel reproject \(act) "
                + "at=\(slashSession.appliedStart) "
                + "len=\(slashSession.appliedLen) "
                + "src=applied \(sel.block.id)")
        }
    }

    /// 多段选区逐段套用：逆序 forge、落点归
    /// 首段；不足两段回 false。
    @discardableResult
    private func applyMdSpan(_ act: String,
                             from: BlockState,
                             to: BlockState,
                             firstCaret: Int) -> Bool {
        guard let lo = blocks.firstIndex(
                where: { $0 === from }),
              let hi = blocks.firstIndex(
                where: { $0 === to }), hi > lo
        else { return false }
        let range = Array(blocks[lo...hi])
        let targets = range.filter {
            $0.type == "paragraph"
        }
        guard targets.count >= 2 else { return false }
        invalidateSlashSession(reason: "span")
        SlashCmds.recordRecent(act)
        pushHistory()
        DiagLog.shared.log(.info,
            "EDIT md apply \(act) via=span src=editor-md")
        var atomSkipped = 0
        for b in targets.reversed() {
            // 多段非 paragraph forge 入含原子段跳过
            // （F2-3/I4）：压平内层原子身份禁行，余
            // 段照常；paragraph 物化脱骨架不跳。
            if act != "paragraph",
               segmentHasInlineAtom(b) {
                atomSkipped += 1
                DiagLog.shared.log(.info,
                    "EDIT md forge veto \(act) "
                    + "atom-identity \(b.id) via=span src=editor-slash")
                continue
            }
            slashTokenStart = b === from
                ? firstCaret : 0
            slashTokenLen = 0
            // 多段套用 divider 不走选即渲染特例
            // （Web op_md_apply_span 口径：逐段
            // forge 入编辑态、落点归首段）；特例
            // 只属 token/浏览入口（op_convert）。
            forgeMd(act, on: b,
                    dividerImmediate: false)
        }
        DiagLog.shared.log(.info,
            "EDIT md apply span \(act) "
            + "units=\(targets.count) "
            + "skipped=\(range.count - targets.count) "
            + "atomSkipped=\(atomSkipped) src=editor-slash")
        scheduleSave()
        return true
    }

    /// 行内原子落点判定：有同行伙伴才混排，
    /// 整段选区回 forge；空段胶囊五型
    /// （emptyHeadAtomActs）同产原子不落骨架。
    func shouldInsertInlineAtom(
        _ b: BlockState, act: String) -> Bool {
        guard b.type == "paragraph"
                || b.type == "todo"
                || b.type == "list-item"
        else { return false }
        let cs = Array(b.text)
        let ts = max(0, min(slashTokenStart,
                            cs.count))
        let te = max(ts, min(
            slashTokenStart + slashTokenLen,
            cs.count))
        let rest = String(cs[..<ts])
            + String(cs[te...])
        let restTrimmed = rest.trimmingCharacters(
            in: .whitespacesAndNewlines)
        if slashSelLen > 0 {
            // 选区罩满整段非空白区 = 整段转换
            // 意图，走 forge；部分选区包原子。
            let selLo = max(0, min(slashSelStart,
                                   cs.count))
            let selHi = max(selLo, min(
                slashSelStart + slashSelLen,
                cs.count))
            let sel = String(cs[selLo..<selHi])
            if act == "codeBlock" {
                let body = plainRunSubstring(
                    b, start: selLo,
                    len: selHi - selLo)
                    .trimmingCharacters(
                        in: .whitespacesAndNewlines)
                if body.contains("\n")
                    || body.contains("\r") {
                    DiagLog.shared.log(.info,
                        "EDIT atom insert veto "
                        + "codeBlock multiline "
                        + "\(b.id) via=slash src=editor-atom")
                    return false
                }
            }
            return sel.trimmingCharacters(
                in: .whitespacesAndNewlines)
                != restTrimmed
                || restTrimmed.isEmpty == false
                    && sel.count < rest.count
        }
        // 无原子形骨架不承接混排（表格/多行代码/
        // 4..6 级标题）：回 forge 换项，不把原子
        // 插进骨架源码（首行根治同门）。
        if b.type == "paragraph",
           !b.runs.contains(where: {
               ($0["_atom"] as? [String: Any])
                   .map(BlockState.isInlineAtom)
                   == true
           }) {
            let kind = mdKind(for: b)
            if kind == "table" { return false }
            if kind == "heading",
               b.text.prefix(while: { $0 == "#" })
                   .count > 3 { return false }
            if kind == "code",
               rest.contains("\n") {
                // 围栏两行本身含换行不算多行正文：
                // 剥首尾围栏行后仍含换行才否决。
                let ls = rest.components(
                    separatedBy: "\n")
                if ls.count > 3 { return false }
            }
        }
        // 空段首插：胶囊五型产原子，余 forge。
        return !restTrimmed.isEmpty
            || Self.emptyHeadAtomActs.contains(act)
    }

    /// runs 字符区间纯文本展开（原子段展开正
    /// 文、占位字不入）：选区包原子时选区内既
    /// 有原子压平入新原子正文，不嵌套不丢字。
    private func plainRunSubstring(
        _ b: BlockState, start: Int, len: Int)
        -> String {
        var out = ""
        var pos = 0
        for r in b.runs {
            let t = r["text"] as? String ?? ""
            let rl = t.count
            let segS = max(pos, start)
            let segE = min(pos + rl, start + len)
            if segS < segE {
                if let a = r["_atom"]
                    as? [String: Any] {
                    out += BlockState.atomPlainText(a)
                } else {
                    out += String(t.dropFirst(
                        segS - pos)
                        .prefix(segE - segS))
                }
            }
            pos += rl
        }
        return out
    }

    /// 行内原子斜杠插入：剥 token 后有选区则
    /// 选区文本入原子正文、无选区落种子文；
    /// 原子 run 一格占位入 runs/text 同账，落
    /// 点在原子之后（续打普通文本不并入原子，
    /// 改原子正文走点按子编辑面板）。
    func applyInlineAtomSlash(
        _ act: String, on b: BlockState,
        via: String) {
        removeRunRange(b, start: slashTokenStart,
                       len: slashTokenLen)
        var (s, l) = adjustedSel(
            slashSelStart, slashSelLen,
            tokenStart: slashTokenStart,
            tokenLen: slashTokenLen)
        (s, l) = trimmedSel(b, s, l)
        // 种子逐型（Web ops.rs 同键）：代码/公式
        // 恒 code/x，标题/待办以项名为种子，分
        // 隔线/媒体空种子，余走规格 seedKey。
        let seed: String
        switch act {
        case "codeBlock": seed = "code"
        case "formula", "mathBlock": seed = "x"
        case "divider", "image", "gallery":
            seed = ""
        case "quote":
            seed = Lang.t("editor.quote_seed")
        case "heading1", "heading2", "heading3",
             "todo":
            seed = Lang.t("slash.\(act)")
        default:
            let k = SlashCmds.spec(act)?.seedKey ?? ""
            seed = k.isEmpty
                ? Lang.t("editor.inline_seed")
                : Lang.t(k)
        }
        // 骨架升格优先（首行引用根治）。
        if l == 0, promoteSkeletonAtom(
            act, on: b, seed: seed, via: via) {
            return
        }
        // 混排物化：选区区间映射（组相交扩张
        // 保整原子）、落点点映射正文首感知。
        var at0 = slashTokenStart
        if let map = materializeMixSegment(b) {
            if l > 0 {
                (s, l) = mapMixRange(
                    map, start: s, len: l)
            }
            at0 = mapMixOffset(map, at0)
        }
        // 选区含原子保身份（I4）：不压平入正文，
        // 种子原子落选区首、选区全保。
        if selContainsAtom(b, start: s, len: l) {
            DiagLog.shared.log(.info,
                "EDIT atom insert sel-atom-preserve "
                + "\(act) \(b.id)")
            at0 = s; l = 0
        }
        let body: String
        let at: Int
        if l > 0 {
            body = plainRunSubstring(b, start: s,
                                     len: l)
            removeRunRange(b, start: s, len: l)
            at = s
        } else {
            body = seed
            at = at0
        }
        // 空段首插：插入即开面板改种子（Web 同口径）。
        let emptyHead = l == 0
            && Self.emptyHeadAtomActs.contains(act)
            && b.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let node = BlockState.makeInlineAtom(
            type: act, text: body)
        insertRun(b, at: at,
                  run: BlockState.inlineAtomRun(node))
        focusBlockId = b.id
        focusCaretEnd = false
        pendingCaretOffset = at + 1
        pendingSelectionLength = 0
        DiagLog.shared.log(.info,
            "EDIT atom insert \(act) \(b.id) "
            + "via=\(via) sel=\(l > 0 ? 1 : 0) "
            + "atom=\(node["id"] as? String ?? "")")
        if emptyHead {
            DiagLog.shared.log(.info, "EDIT slash head atom insert \(act) \(b.id) form=atom panel=open")
            openAtomEdit(block: b, atom: node)
        }
    }

    /// 原子子编辑开启：草稿=正文、变体随节
    /// 点；会话单点 atomEdit，面板锚触发块。
    func openAtomEdit(block: BlockState,
                      atom: [String: Any]) {
        guard BlockState.isInlineAtom(atom) else {
            return
        }
        capturePanelCaret(blockId: block.id,
                          via: "atom-open")
        atomEdit = AtomEditState(
            blockId: block.id,
            atomId: atom["id"] as? String ?? "",
            type: BlockKind.canonicalAtomType(atom)
                ?? "quote",
            variant: BlockState.atomVariant(atom),
            draft: BlockState.atomDraftText(atom),
            origDraft: BlockState.atomDraftText(atom),
            level: BlockState.atomLevel(atom),
            lang: BlockState.atomLang(atom) ?? "",
            checked: BlockState.atomChecked(atom),
            start: BlockState.atomStart(atom))
        DiagLog.shared.log(.info,
            "EDIT atom edit open \(block.id) "
            + "type=\(atomEdit?.type ?? "") "
            + "atom=\(atomEdit?.atomId ?? "")")
    }

    /// 原子子编辑提交：按 atomId 定位写回原
    /// 节点（身份保）；草稿空=整删。落点回后。
    func commitAtomEdit() {
        guard let st = atomEdit else { return }
        // 会话清零归 closePanel 单点（线X 项4）：
        // 各分流终局经关闭单点写落点意图。
        // 标记面分流写回单点 commitMarkEdit。
        if st.srcFullLen > 0 { commitMdMarkEdit(st); return }
        if !st.markKind.isEmpty {
            commitMarkEdit(st)
            return
        }
        var found: BlockState?
        if let b = blocks.first(
            where: { $0.id == st.blockId }) {
            found = b
        } else {
            for l in blocks where l.isList {
                if let it = l.itemStates.first(
                    where: { $0.id == st.blockId }) {
                    found = it
                    break
                }
            }
        }
        guard let b = found else {
            DiagLog.shared.log(.warn,
                "EDIT atom edit commit miss "
                + "\(st.blockId) src=editor-atom")
            closePanel(restore: .snapshot,
                       via: "atom-miss")
            return
        }
        var pos = 0
        var hit: (index: Int, offset: Int)?
        for (i, r) in b.runs.enumerated() {
            let t = r["text"] as? String ?? ""
            if let a = r["_atom"] as? [String: Any],
               (a["id"] as? String ?? "") == st.atomId,
               BlockState.isInlineAtom(a) {
                hit = (i, pos)
                break
            }
            pos += t.count
        }
        guard let hit else {
            DiagLog.shared.log(.warn,
                "EDIT atom edit commit noatom "
                + "\(st.blockId) atom=\(st.atomId)" + " src=editor-atomedit")
            closePanel(restore: .snapshot,
                       via: "atom-noatom")
            return
        }
        pushHistory()
        var landing = hit.offset + 1
        // 单行门：草稿换行归一空格（mathBlock 除外允多行）。
        var draft = st.draft
        if st.type == "codeBlock"
            || st.type == "formula"
            || st.type == "mathBlock",
           draft.contains("\n")
            || draft.contains("\r") {
            draft = draft
                .replacingOccurrences(
                    of: "\r\n", with: " ")
                .replacingOccurrences(
                    of: "\n", with: " ")
                .replacingOccurrences(
                    of: "\r", with: " ")
            DiagLog.shared.log(.info,
                "EDIT atom edit code newline-fold "
                + "\(b.id) atom=\(st.atomId)")
        }
        let orig = b.runs[hit.index]["_atom"]
            as? [String: Any] ?? [:]
        if draft.trimmingCharacters(
            in: .whitespacesAndNewlines).isEmpty,
           BlockState.atomEmptyDeletes(orig) {
            removeRunRange(b, start: hit.offset,
                           len: 1)
            landing = hit.offset
            DiagLog.shared.log(.info,
                "EDIT atom edit delete \(b.id) "
                + "atom=\(st.atomId)")
        } else {
            // 写回单点：逐型正文位+级别/勾选/起始号/变体，身份全保。
            let node = atomEditNode(
                orig: orig, draft: draft,
                origDraft: st.origDraft,
                level: st.level,
                checked: st.checked,
                start: st.start,
                variant: st.variant,
                lang: st.type == "codeBlock" ? st.lang : nil)
            b.runs[hit.index] =
                BlockState.inlineAtomRun(node)
            b.nodeVersion += 1
            landing = hit.offset + 1
            DiagLog.shared.log(.info,
                "EDIT atom edit commit \(b.id) "
                + "type=\(st.type) "
                + "variant=\(st.variant) "
                + "level=\(st.level) "
                + "checked=\(st.checked ? 1 : 0) "
                + "lang=\(st.lang.isEmpty ? "-" : st.lang) len=\(draft.count)" + " src=editor-atomedit")
        }
        closePanel(restore: .landing(
            blockId: b.id, offset: landing, selLen: 0),
            via: "atom-save")
        scheduleSave()
        presentRun(anchorId: b.id,
                   reason: "atom-edit")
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
        focusBlockId = p.id; focusCaretEnd = false
        // 落点意图显式单源（splitBlock 同口径）：新段首经 pending 投递，不被 deliver 守卫吞。
        pendingCaretOffset = 0
        pendingSelectionLength = 0
        landEditingSession(from: block.id, to: p.id,
                           via: "heading-enter")
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT styled-enter \(block.type) "
            + "\(block.id) -> para \(p.id)")
        presentRun(anchorId: block.id,
                   reason: "heading-enter")
    }

    /// 链接表单提交（Web applyLink 口径）：有选区按区
    /// 间挂链；无选区在 token 处插入字面 MD 链接（文本
    /// 取规格 seed_key 语言包键，URL 括号先转义）。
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
        else {
            closePanel(restore: .snapshot,
                       via: "link-miss")
            return false
        }
        let trimmed = url.trimmingCharacters(
            in: .whitespaces)
        // 校验面（SL-16）：URL 可解析、scheme 为
        // http/https、host 非空才过（Web 同口径）。
        guard let parsed = URL(string: trimmed),
              let scheme = parsed.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              let host = parsed.host, !host.isEmpty
        else {
            // 校验否决记行（红线第 9 条决策点覆
            // 盖，audit_md_menu_census_20261205
            // 补）：表单错误行是呈现面、Diag 此
            // 前无行、否决去向不可稽。
            DiagLog.shared.log(.warn,
                "EDIT md link invalid \(bid)")
            return false
        }
        // linkFormBlockId 清零归尾段 closePanel 单点。
        invalidateSlashSession(reason: "linkSubmit")
        SlashCmds.recordRecent("link")
        pushHistory()
        // F-13 提交时剥 token：打开时只记账，此刻
        // 剥除并以同式换算映射选区到剥后坐标；校
        // 验不过已 return，token 与正文俱在。
        removeRunRange(b, start: linkTokenStart,
                       len: linkTokenLen)
        var (ls, ll) = adjustedSel(linkSelStart,
                                   linkSelLen,
                                   tokenStart: linkTokenStart,
                                   tokenLen: linkTokenLen)
        (ls, ll) = trimmedSel(b, ls, ll)
        // link 入含原子段先物化（F2-2）：选区/落
        // 点按表换算；物化只在提交成功后。
        let atomSeg = segmentHasInlineAtom(b)
        var at = linkTokenStart
        if let map = materializeAtomSegment(b) {
            if ll > 0 {
                (ls, ll) = mapMixRange(
                    map, start: ls, len: ll)
            }
            at = mapMixOffset(map, at)
        }
        linkSelStart = ls
        linkSelLen = ll
        var landingOff = at
        var landingLen = 0
        if linkSelLen > 0 {
            markRunRange(b, start: linkSelStart,
                         len: linkSelLen, key: "_link",
                         value: trimmed)
            markRunRange(b, start: linkSelStart,
                         len: linkSelLen, key: "underline")
            landingOff = linkSelStart + linkSelLen
            landingLen = 0
        } else {
            let esc = trimmed
                .replacingOccurrences(of: "(", with: "%28")
                .replacingOccurrences(of: ")", with: "%29")
            // 链接文走语言包键、落盘纯文本；种子选中（①）。
            let seed = Lang.t(SlashCmds.spec("link")?.seedKey ?? "")
            if atomSeg {
                // 原子段种子落 _link runs（F2-2）：
                // childrenFrom 重组 link 节点，面恒
                // 链接涂装不显字面骨架。
                insertRun(b, at: at, run: [
                    "text": seed, "_link": trimmed,
                    "underline": true,
                ])
                landingOff = at
            } else {
                let literal = "[\(seed)](\(esc))"
                insertRun(b, at: at,
                          run: ["text": literal])
                landingOff = at + 1
            }
            landingLen = seed.count
            DiagLog.shared.log(.info, "EDIT slash inline seed selected act=link len=\(seed.count) \(b.id)")
        }
        closePanel(restore: .landing(
            blockId: b.id, offset: landingOff,
            selLen: landingLen), via: "link-save")
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT md link apply \(b.id) "
            + "sel=\(linkSelLen)")
        presentRun(anchorId: b.id,
                   reason: "link-apply")
        return true
    }
}

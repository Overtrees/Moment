// MomentEditorModelSlashDetect.swift：EditorModel 作用域拆分（斜杠触发检测面）
// [216] 体量锁拆分（fix_sz216_split_20261205）：斜杠触发
// 跟随（updateSlash）/浏览入口/活选区现取/尾随空段自
// MomentEditorModelSlash.swift 迁出，纯搬移、行为等价；
// 命令执行本体（executeSlash/forgeMd/applyLink）留原文件。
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
}


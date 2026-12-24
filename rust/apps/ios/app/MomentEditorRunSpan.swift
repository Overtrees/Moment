// MomentEditorRunSpan.swift：RunCoordinator 作用域拆分（跨段替换面）
// [216] 体量锁拆分（0.9.123 合流门）：跨段替换单点 replaceRunSpan
// 及其私有助手（接合落点/段删除/新块插入/新块构造）自
// MomentEditorRunCoordinator.swift 迁出，纯搬移、行为等价；
// 访问级不变（replaceRunSpan internal、四助手 private 同文件内消费）。
import Foundation
import SwiftUI
import UIKit

extension RunCoordinator {
    // ── 跨段替换单点 ───────────────────────────

    /// 跨段替换（EDIT replace run-span）：range
    /// 覆盖 ≥1 分隔符的整段替换/删除/跨段粘贴。
    /// 语义（原生文本视图的模型对应）：首段保型
    /// 吃 [首段头 + 插入首行]、尾段保型吃 [插入
    /// 末行 + 尾段尾]、中间行成新段落（列表游程
    /// 内成新项）、全覆盖的中间段整删。历史恰压
    /// 一次（pushHistory 单点）、落点落接合处。
    /// 返回接合点 (块, 字符偏移)——跨段回车两拍
    /// 分发消费；纯替换面忽略返回值。
    @discardableResult
    func replaceRunSpan(
        tv: UITextView, range: NSRange, text: String
    ) -> (block: BlockState, caretChar: Int)? {
        guard let ed = editor,
              let start = runMap.locate(range.location),
              let end = runMap.locate(
                range.location + range.length),
              let headSeg = runMap.segment(
                forBlockId: start.block.id),
              let tailSeg = runMap.segment(
                forBlockId: end.block.id)
        else { return nil }
        let head = start.block
        let tail = end.block
        // 终点段首归一（线 P 异常2，Web op_replace_
        // range 同账）：选区终点落在后段段首（拖拽
        // 至行尾/Shift+Down 至行首的原生终点形态）
        // 时后段未被选中，块模型无段间字符，后段
        // 不得作尾并入插入末行被吞——后段原样保
        // 存，尾行内归零、删除面只到后段之前。
        let headIdx0 = runMap.segments.firstIndex {
            $0.block.id == head.id
        } ?? 0
        let tailIdx0 = runMap.segments.firstIndex {
            $0.block.id == tail.id
        } ?? headIdx0
        let endAtSegStart = end.local == 0
            && tailIdx0 > headIdx0
        let storage = tv.textStorage
        let headAttr = storage.attributedSubstring(
            from: NSRange(
                location: headSeg.range.location,
                length: start.local))
        let tailAttr = endAtSegStart
            ? NSAttributedString()
            : storage.attributedSubstring(
                from: NSRange(
                    location: tailSeg.range.location
                        + end.local,
                    length: tailSeg.range.length
                        - end.local))
        let lines = text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .components(separatedBy: "\n")
        ed.pushHistory()
        let headBase = Marks.baseFont(for: head)
        func plainAttr(_ s: String, base: UIFont,
                       block: BlockState)
            -> NSAttributedString {
            NSAttributedString(
                string: s,
                attributes: [
                    .font: base,
                    .foregroundColor: BlockTextView
                        .baseColorUI(for: block),
                ])
        }
        // 容器（顶层块序 / 列表项序）与下标。
        let headIdx = runMap.segments.firstIndex {
            $0.block.id == head.id
        } ?? 0
        let tailIdx = runMap.segments.firstIndex {
            $0.block.id == tail.id
        } ?? headIdx
        var deleted = 0
        if lines.count == 1 {
            // 单行替换：首尾合一——首段吃全部、尾
            // 段与中间段整删（head == tail 时即段
            // 内大区间替换，不删块）。
            let merged = NSMutableAttributedString(
                attributedString: headAttr)
            merged.append(plainAttr(
                lines[0], base: headBase, block: head))
            merged.append(tailAttr)
            head.runs = Marks.runs(
                from: merged, base: headBase,
                suppressStrikethrough: head.type == "todo"
                    && head.checked)
            head.text = merged.string
            head.nodeVersion += 1
            if tailIdx > headIdx {
                // 终点段首归一：后段（tail）原样保
                // 存，删除面只到其前一段。
                let through = endAtSegStart
                    ? tailIdx - 1 : tailIdx
                if through >= headIdx + 1 {
                    deleted = through - headIdx
                    removeSegments(
                        from: headIdx + 1,
                        through: through)
                }
            }
            let caret = headAttr.length
                + (lines[0] as NSString).length
            focusJunction(ed, block: head,
                          utf16: caret)
            DiagLog.shared.log(.info,
                "EDIT replace run-span head=\(head.id) "
                + "tail=\(tail.id) del=\(deleted) "
                + "lines=1 endnorm=\(endAtSegStart ? 1 : 0)")
            ed.scheduleSave()
            presentFromModel(reason: "span")
            return (head, EditorModel.charOffset(
                text: head.text, utf16Offset: caret))
        }
        // 多行：首段吃首行、中间行成新块、尾段吃
        // 末行 + 尾（尾段恒存活保型）。终点段首归
        // 一时尾段原样保存不吃末行：次行起逐行成
        // 新块（末行空=回车形态不立空块、光标落
        // 尾段段首），光标落末新块行尾。
        let headMerged = NSMutableAttributedString(
            attributedString: headAttr)
        headMerged.append(plainAttr(
            lines[0], base: headBase, block: head))
        head.runs = Marks.runs(
            from: headMerged, base: headBase,
            suppressStrikethrough: head.type == "todo"
                && head.checked)
        head.text = headMerged.string
        head.nodeVersion += 1
        if !endAtSegStart {
            let tailBase = Marks.baseFont(for: tail)
            let tailMerged = NSMutableAttributedString()
            tailMerged.append(plainAttr(
                lines[lines.count - 1], base: tailBase,
                block: tail))
            tailMerged.append(tailAttr)
            tail.runs = Marks.runs(
                from: tailMerged, base: tailBase,
                suppressStrikethrough: tail.type == "todo"
                    && tail.checked)
            tail.text = tailMerged.string
            tail.nodeVersion += 1
        }
        // 全覆盖中间段整删（首尾之间的段）。
        if tailIdx > headIdx + 1 {
            deleted = tailIdx - headIdx - 1
            removeSegments(
                from: headIdx + 1, through: tailIdx - 1)
        }
        // 中间行新块（插于首段后、尾段前）；归一
        // 时末行亦成新块（非空时）。
        var newBlocks: [BlockState] = []
        let midEnd = endAtSegStart
            ? lines.count : lines.count - 1
        for li in 1..<midEnd {
            // 归一回车形态：末行空不立空块。
            if endAtSegStart, li == lines.count - 1,
               lines[li].isEmpty {
                continue
            }
            newBlocks.append(makeSpanBlock(
                text: lines[li], head: head))
        }
        if !newBlocks.isEmpty {
            insertBlocks(newBlocks, after: head)
        }
        if endAtSegStart {
            if let last = newBlocks.last {
                let caret = (last.text as NSString).length
                focusJunction(ed, block: last,
                              utf16: caret)
                DiagLog.shared.log(.info,
                    "EDIT replace run-span head=\(head.id) "
                    + "tail=\(tail.id) del=\(deleted) "
                    + "lines=\(lines.count) endnorm=1")
                ed.scheduleSave()
                presentFromModel(reason: "span")
                return (last, EditorModel.charOffset(
                    text: last.text, utf16Offset: caret))
            }
            focusJunction(ed, block: tail, utf16: 0)
            DiagLog.shared.log(.info,
                "EDIT replace run-span head=\(head.id) "
                + "tail=\(tail.id) del=\(deleted) "
                + "lines=\(lines.count) endnorm=1")
            ed.scheduleSave()
            presentFromModel(reason: "span")
            return (tail, 0)
        }
        let caret = (lines[lines.count - 1]
            as NSString).length
        focusJunction(ed, block: tail, utf16: caret)
        DiagLog.shared.log(.info,
            "EDIT replace run-span head=\(head.id) "
            + "tail=\(tail.id) del=\(deleted) "
            + "lines=\(lines.count) endnorm=0")
        ed.scheduleSave()
        presentFromModel(reason: "span")
        return (tail, EditorModel.charOffset(
            text: tail.text, utf16Offset: caret))
    }

    // ── 跨段粘贴面（线X C2 项6）──────────────

    /// 跨段选区收敛为接合点：首段 before + 尾段
    /// after 合入首段、中间与尾段整删，恰
    /// replaceRunSpan 单行空替换的模型语义（不
    /// 含历史与呈现——历史由调用方在收敛前恰
    /// 压一次、呈现由调用方在单块路径后统一
    /// presentFromModel）。回接合块与双端 runs
    /// 供成卡单块路径切分复用；caretChar 为接
    /// 合处字符偏移。
    func collapseSpanToJunction(
        tv: UITextView, range: NSRange
    ) -> (block: BlockState,
          beforeRuns: [[String: Any]],
          afterRuns: [[String: Any]],
          caretChar: Int)? {
        guard let start = runMap.locate(range.location),
              let end = runMap.locate(
                  range.location + range.length),
              let headSeg = runMap.segment(
                  forBlockId: start.block.id),
              let tailSeg = runMap.segment(
                  forBlockId: end.block.id)
        else { return nil }
        let head = start.block
        let tail = end.block
        // 终点段首归一（线 P 异常2）：终点在后段段
        // 首时后段未被选中——收敛面尾归零、后段原
        // 样保存，删除面只到其前一段。
        let headIdx = runMap.segments.firstIndex {
            $0.block.id == head.id
        } ?? 0
        let tailIdx = runMap.segments.firstIndex {
            $0.block.id == tail.id
        } ?? headIdx
        let endAtSegStart = end.local == 0
            && tailIdx > headIdx
        let storage = tv.textStorage
        let headAttr = storage.attributedSubstring(
            from: NSRange(
                location: headSeg.range.location,
                length: start.local))
        let tailAttr = endAtSegStart
            ? NSAttributedString()
            : storage.attributedSubstring(
                from: NSRange(
                    location: tailSeg.range.location
                        + end.local,
                    length: tailSeg.range.length
                        - end.local))
        let beforeRuns = Marks.runs(
            from: headAttr,
            base: Marks.baseFont(for: head),
            suppressStrikethrough:
                head.type == "todo" && head.checked)
        let afterRuns = Marks.runs(
            from: tailAttr,
            base: Marks.baseFont(for: tail),
            suppressStrikethrough:
                tail.type == "todo" && tail.checked)
        let merged = NSMutableAttributedString(
            attributedString: headAttr)
        merged.append(tailAttr)
        head.runs = Marks.runs(
            from: merged,
            base: Marks.baseFont(for: head),
            suppressStrikethrough:
                head.type == "todo" && head.checked)
        head.text = merged.string
        head.nodeVersion += 1
        var deleted = 0
        if tailIdx > headIdx {
            let through = endAtSegStart
                ? tailIdx - 1 : tailIdx
            if through >= headIdx + 1 {
                deleted = through - headIdx
                removeSegments(
                    from: headIdx + 1, through: through)
            }
        }
        let caretChar = EditorModel.charOffset(
            text: head.text,
            utf16Offset: headAttr.length)
        DiagLog.shared.log(.info,
            "EDIT spanpaste collapse head=\(head.id) "
            + "tail=\(tail.id) del=\(deleted) "
            + "caret=\(caretChar) "
            + "endnorm=\(endAtSegStart ? 1 : 0) "
            + "src=editor-run")
        return (head, beforeRuns, afterRuns, caretChar)
    }

    /// 结构化跨段粘贴单点（线X C2 项6）：首段
    /// before + 载荷 runs + 尾段 after splice
    /// 入首段（模型 splice 核与单段结构化粘贴
    /// 共用 applyPastedInlinesSplice），中间与
    /// 尾段整删、历史恰压一次、落点落载荷末
    /// 接合处。字面宿主（代码块）/无原子载荷
    /// 回 false，调用方回落纯文本跨段粘贴
    /// （shouldChange 的 replaceRunSpan 支）。
    func replaceRunSpanRuns(
        tv: UITextView, range: NSRange,
        children: [[String: Any]]) -> Bool {
        guard let ed = editor,
              let start = runMap.locate(range.location),
              let end = runMap.locate(
                  range.location + range.length),
              let headSeg = runMap.segment(
                  forBlockId: start.block.id),
              let tailSeg = runMap.segment(
                  forBlockId: end.block.id)
        else { return false }
        let head = start.block
        let tail = end.block
        guard !ed.pasteStaysLiteral(head) else {
            DiagLog.shared.log(.info,
                "EDIT spanpaste literal-host "
                + "\(head.id) type=\(head.type)")
            return false
        }
        let payloadRuns = BlockState.runsFrom(
            children: children)
        let atoms = payloadRuns.filter {
            $0["_atom"] != nil
        }.count
        guard atoms > 0 else { return false }
        // 终点段首归一（线 P 异常2）：终点在后段段
        // 首时后段未被选中——splice 尾归零、后段
        // 原样保存，删除面只到其前一段。
        let headIdx = runMap.segments.firstIndex {
            $0.block.id == head.id
        } ?? 0
        let tailIdx = runMap.segments.firstIndex {
            $0.block.id == tail.id
        } ?? headIdx
        let endAtSegStart = end.local == 0
            && tailIdx > headIdx
        let storage = tv.textStorage
        let headAttr = storage.attributedSubstring(
            from: NSRange(
                location: headSeg.range.location,
                length: start.local))
        let tailAttr = endAtSegStart
            ? NSAttributedString()
            : storage.attributedSubstring(
                from: NSRange(
                    location: tailSeg.range.location
                        + end.local,
                    length: tailSeg.range.length
                        - end.local))
        let beforeRuns = Marks.runs(
            from: headAttr,
            base: Marks.baseFont(for: head),
            suppressStrikethrough:
                head.type == "todo" && head.checked)
        let afterRuns = Marks.runs(
            from: tailAttr,
            base: Marks.baseFont(for: tail),
            suppressStrikethrough:
                tail.type == "todo" && tail.checked)
        ed.pushHistory()
        let caretChar = ed.applyPastedInlinesSplice(
            block: head, beforeRuns: beforeRuns,
            payloadRuns: payloadRuns,
            afterRuns: afterRuns)
        var deleted = 0
        if tailIdx > headIdx {
            let through = endAtSegStart
                ? tailIdx - 1 : tailIdx
            if through >= headIdx + 1 {
                deleted = through - headIdx
                removeSegments(
                    from: headIdx + 1, through: through)
            }
        }
        ed.noteFocusSessionBegan(head.id)
        focusJunction(
            ed, block: head,
            utf16: EditorModel.utf16Offset(
                text: head.text, charOffset: caretChar))
        DiagLog.shared.log(.info,
            "EDIT spanpaste structured head=\(head.id) "
            + "tail=\(tail.id) del=\(deleted) "
            + "atoms=\(atoms) caret=\(caretChar) "
            + "endnorm=\(endAtSegStart ? 1 : 0) "
            + "src=editor-run")
        ed.scheduleSave()
        presentFromModel(reason: "span-paste")
        return true
    }

    /// 跨段选区恢复投递（线X C2 项6）：按现行
    /// runMap 双端偏移直设 tv.selectedRange
    /// （restoreAnchorRun 双端形态），字符偏移
    /// 经 utf16Offset 换算、段界钳制由
    /// runMap.offset 承接。任一端不在本游程
    /// 回 false（调用方已由 pending 投递落首
    /// 端光标，尾端缺失记 miss 行）。
    @discardableResult
    func applySpanSelection(
        _ sel: UndoSel, tv: UITextView) -> Bool {
        // 组字期零自研选区写入（221 census）。
        guard tv.markedTextRange == nil,
              let sSeg = runMap.segment(
                  forBlockId: sel.blockId),
              let eSeg = runMap.segment(
                  forBlockId: sel.endBlockId),
              let sOff = runMap.offset(
                  blockId: sel.blockId,
                  local: EditorModel.utf16Offset(
                      text: sSeg.block.text,
                      charOffset: sel.location)),
              let eOff = runMap.offset(
                  blockId: sel.endBlockId,
                  local: EditorModel.utf16Offset(
                      text: eSeg.block.text,
                      charOffset: sel.endLocation)),
              eOff >= sOff
        else {
            DiagLog.shared.log(.warn,
                "EDIT undo span-restore miss "
                + "\(sel.blockId)..\(sel.endBlockId) src=editor-run")
            return false
        }
        tv.selectedRange = NSRange(
            location: sOff, length: eOff - sOff)
        DiagLog.shared.log(.info,
            "EDIT undo span-restore "
            + "\(sel.blockId)@\(sel.location).."
            + "\(sel.endBlockId)@\(sel.endLocation) src=editor-run")
        return true
    }

    /// 接合落点投递：focusBlockId 意图 + pending-
    /// CaretOffset（字符口径，消费面换算单点）。
    private func focusJunction(
        _ ed: EditorModel, block: BlockState,
        utf16: Int) {
        ed.focusBlockId = block.id
        ed.focusCaretEnd = false
        ed.pendingCaretOffset = EditorModel.charOffset(
            text: block.text, utf16Offset: utf16)
        ed.pendingSelectionLength = 0
    }

    /// 段删除（容器差分）：顶层自 editor.blocks
    /// 删、列表游程自宿主 itemStates 删（嵌套子
    /// 游程的段不在本游程映射内、不经此面）。
    private func removeSegments(
        from lo: Int, through hi: Int) {
        guard let ed = editor, lo <= hi else { return }
        let ids = runMap.segments[lo...hi].map {
            $0.block.id
        }
        if let list = listHost {
            list.itemStates.removeAll {
                ids.contains($0.id)
            }
            list.nodeVersion += 1
        } else {
            ed.blocks.removeAll { ids.contains($0.id) }
        }
    }

    /// 中间行新块插入（首段之后）：节点构造与
    /// splitBlock 同式（新 id、纯文本 children）。
    private func insertBlocks(
        _ newBlocks: [BlockState], after head: BlockState
    ) {
        guard let ed = editor else { return }
        if let list = listHost {
            if let i = list.itemStates.firstIndex(
                where: { $0.id == head.id }) {
                list.itemStates.insert(
                    contentsOf: newBlocks, at: i + 1)
            } else {
                list.itemStates.append(contentsOf: newBlocks)
            }
            list.nodeVersion += 1
        } else if let i = ed.blocks.firstIndex(
            where: { $0.id == head.id }) {
            ed.blocks.insert(
                contentsOf: newBlocks, at: i + 1)
        } else {
            ed.blocks.append(contentsOf: newBlocks)
        }
    }

    /// 中间行新块构造：顶层 = paragraph、列表游
    /// 程 = list-item（与 splitBlock 的新块节点
    /// 同式）。
    private func makeSpanBlock(
        text: String, head: BlockState) -> BlockState {
        let type = listHost != nil
            ? "list-item" : "paragraph"
        let node: [String: Any] = [
            "id": "b-" + UUID().uuidString.prefix(8)
                .lowercased(),
            "type": type,
            "children": [["text": text]],
        ]
        let nb = BlockState(node: node)
        nb.text = text
        nb.runs = [["text": text]]
        return nb
    }


    // ── 未同步原生写入冲刷单点（fix_plain_
    // text_enter_sync）：didChange 同步体整
    // 替为本点，分发前（shouldChange 回车/
    // 结构键）与 didChange 共用——活串已变
    // 而段账/模型未同步的窗口（pendingEdit
    // 在途、insertText/听写缺账、组字提交
    // 拍 wasComposing）在此对账收敛，分发
    // 判据恒读已同步真值，不按陈旧 runMap
    // 切分丢字。无未同步事实（三分证皆无）
    // 且非 didChange 拍恒空转不记行；冲刷
    // 决策行 EDIT run flush-<reason> 携目
    // 标段/delta/pending 三值，断点可读：
    // 回车前无 flush 行而二行消失 = 冲刷未
    // 达位。组字期（marked 在位）不冲刷：
    // 模型组字期冻结、段账归组字平移支。
    @discardableResult
    func flushUnsyncedEdit(
        _ tv: UITextView, reason: String
    ) -> Bool {
        guard let ed = editor,
              tv.markedTextRange == nil
        else { return false }
        let delta0 = unsyncedDelta(tv)
        let hadPending = pendingEdit != nil
        guard reason == "didChange" || hadPending
            || delta0 != 0 || wasComposing
        else { return false }
        let commitTransition = wasComposing
        wasComposing = false
        inputMeter.noteChange(memoId: ed.item.id)
        let storage = tv.textStorage
        // 同步目标块：pendingEdit 优先（should-
        // Change 放行支的记账）；缺账时以光标块
        // 兜底（听写等不经 shouldChange 的原生写
        // 入面），长度对账恒以游程总长差为据。
        var targetId = pendingEdit?.blockId
        if targetId == nil {
            // 缺账同步目标单点（RunSpan）：插入
            // 点归编辑段优先，光标 locate 兜底。
            targetId = syncFallbackTarget(tv)
            if targetId != nil {
                DiagLog.shared.logOnce(
                    "run-sync-fallback", .info,
                    "EDIT run sync-fallback "
                    + "\(targetId ?? "") src=editor-run")
            }
        }
        pendingEdit = nil
        // 组字提交拍成形账：主 repaint 的 tags
        // 增量供 commit-form 记行消费（块面同
        // 口径：提交拍成形记 commit-form、直
        // 打拍记 derive）。
        var formedTargetN: Int? = nil
        if let targetId,
           let seg = runMap.segment(forBlockId: targetId) {
            let block = seg.block
            let delta = storage.length - runMap.length
            let newLen = seg.range.length + delta
            if newLen >= 0 {
                let newRange = NSRange(
                    location: seg.range.location,
                    length: newLen)
                let segAttr = storage.attributedSubstring(
                    from: newRange)
                block.runs = Marks.runs(
                    from: segAttr,
                    base: Marks.baseFont(for: block),
                    suppressStrikethrough:
                        block.type == "todo" && block.checked)
                block.text = (storage.string as NSString)
                    .substring(with: newRange)
                runMap.shift(afterBlockId: block.id,
                             delta: delta)
                // 段样式同步（RunStyle 单点注）：活
                // 串段样式与重建串等价，空段首打字
                // 即带段间基距、步长恒 39 不跳。
                storage.beginEditing()
                RunStyle.applySegmentStyle(
                    to: storage, range: newRange,
                    for: block,
                    isFirst: members.first?.id
                        == block.id,
                    gap: runGap,
                    hasPrev: editor.map {
                        $0.blocks.first?.id
                            != members.first?.id
                    } ?? false)
                storage.endEditing()
                parent.onChange()
                refreshSlash(tv)
                // 派生重涂：字面派生恒涂不分编辑态
                // （轮4统一，F-2 编辑中标签抑制退
                // 役）——行内标记内文/标签蓝/高亮
                // 底键入同拍对账，种子替换后标记
                // 仍在、样式即时重涂。记行只认分
                // 账（tags/inlineMarks 各自真实变
                // 更才记，高亮单变不冒充）。
                let rp = InlineDerive.repaint(
                    storage: storage, range: newRange,
                    block: block)
                formedTargetN = rp.tags
                if let n = rp.tags, !commitTransition {
                    DiagLog.shared.log(.info,
                        "EDIT hashtag derive "
                        + "\(block.id) n=\(n) src=md-view")
                }
                if rp.changed {
                    refreshTypingAttributes(
                        tv, for: block,
                        reason: "repaint")
                }
            } else {
                // 长度对账失衡（理论不可达）：整游
                // 程重建兜底（可靠性维，设计稿 §
                // 三.2）——签名作废触发重载门整表
                // 重建、决策行入账。
                DiagLog.shared.log(.warn,
                    "EDIT run rebuild sync-mismatch "
                    + "\(block.id) delta=\(delta) "
                    + "segLen=\(seg.range.length) "
                    + "storage=\(storage.length) "
                    + "mapLen=\(runMap.length) "
                    + "sel=\(tv.selectedRange.location)"
                    + "+\(tv.selectedRange.length) "
                    + "src=editor-run")
                lastSignature = ""
            }
        }
        // 组字提交拍记行：成形增量认主 repaint
        // 与光标段补漏 repaint 之并（主拍已成
        // 形时补漏 repaint 增量恒空，旧形态只
        // 认补漏增量致 commit-form 行结构性
        // 缺失；块面单 repaint 按拍选名无此
        // 病）。无成形增量恒不记行（负对照：
        // 无标签组字提交不记）。
        if commitTransition {
            if let n = formedTargetN,
               let targetId {
                DiagLog.shared.log(.info,
                    "EDIT hashtag commit-form "
                    + "\(targetId) n=\(n) src=editor-hashtag")
            }
            if let caret = runMap.locate(
                   tv.selectedRange.location),
               let seg = runMap.segment(
                   forBlockId: caret.block.id),
               seg.block.id != targetId,
               let n = InlineDerive.repaint(
                   storage: storage, range: seg.range,
                   block: seg.block).tags {
                DiagLog.shared.log(.info,
                    "EDIT hashtag commit-form "
                    + "\(seg.block.id) n=\(n) src=editor-hashtag")
            }
        }
        if reason != "didChange" {
            DiagLog.shared.log(.info,
                (reason == "enter" ? "EDIT run flush-enter " : "EDIT run flush-dispatch ")
                + "\(targetId ?? "none") "
                + "delta=\(delta0) "
                + "pending=\(hadPending ? 1 : 0)")
        }
        return targetId != nil
    }

    // ── 未同步原生变更归属（fix_ios_quote_
    // edit_exit 二报，27.2 模拟器 Diag 实证
    // run 48498099922）：insertText/听写等
    // 不经 shouldChange 的原生写入无
    // pendingEdit 账，选区回调先于 didChange
    // 到达——段末插入一位光标越界落尾随段
    // 起点，旧形态会话先迁尾随段（EDIT md
    // leave via=commit-other-block）、
    // didChange 再以光标 locate 误归尾随段
    // 同步（EDIT run sync-fallback），引用
    // 转 preview 且字符不入引用。真机制非
    // 失焦清会话、非插入回滚：活串与段账的
    // 长度差即在途变更的见证——差非零时选
    // 区非焦点转移事实（与 pendingEdit 在
    // 途同口径），didChange 同步目标按插入
    // 点（光标回退 delta）归属编辑段。

    /// 活串与段账长度差（未同步原生变更量）。
    func unsyncedDelta(_ tv: UITextView) -> Int {
        tv.textStorage.length - runMap.length
    }

    /// didChange 缺 pendingEdit 账时的同步
    /// 目标：插入点（光标回退 delta）所在
    /// 段为真值——段末追加插入点=本段末
    /// locate 归本段、新空段首打插入点=新
    /// 段首 locate 归新段；光标（插入后位）
    /// locate 可越界落尾随段、恒不作首选。
    /// 编辑段与插入点段一致时记 sync-
    /// editing（引用二报判读名保留），不一
    /// 致（split 落点会话陈旧等）记 sync-
    /// point 并认插入点段，不认陈旧会话。
    func syncFallbackTarget(
        _ tv: UITextView
    ) -> String? {
        let delta = unsyncedDelta(tv)
        if delta != 0 {
            let sel = tv.selectedRange.location
            let point = delta > 0 ? sel - delta : sel
            if let hit = runMap.locate(point) {
                if hit.block.id
                    == editor?.editingBlockId {
                    DiagLog.shared.logOnce(
                        "run-sync-editing", .info,
                        "EDIT run sync-editing "
                        + "\(hit.block.id) "
                        + "delta=\(delta)")
                } else {
                    DiagLog.shared.logOnce(
                        "run-sync-point", .info,
                        "EDIT run sync-point "
                        + "\(hit.block.id) "
                        + "delta=\(delta) "
                        + "editing="
                        + "\(editor?.editingBlockId ?? "nil")")
                }
                return hit.block.id
            }
        }
        return runMap.locate(
            tv.selectedRange.location)?.block.id
    }
}

extension RunCoordinator {
    /// 全篇块载荷粘贴（v2）：光标段切
    /// before/after 交模型块 splice；列表游
    /// 程锚宿主块整插其后。
    func handlePasteBlocks(
        nodes: [[String: Any]],
        tv: UITextView) -> Bool {
        guard let ed = editor else { return false }
        if let host = listHost {
            return ed.insertPastedBlocks(
                nodes: nodes, anchorId: host.id,
                beforeRuns: nil, afterRuns: nil)
        }
        // 跨段选区：先收敛接合点整删中间/尾段
        // （与成卡/图片同口径），历史恰压一次，
        // 不以首段段界钳制留尾段残文。
        let range = tv.selectedRange
        if runMap.segmentIndices(
               intersecting: range).count > 1 {
            ed.pushHistory()
            guard let j = collapseSpanToJunction(
                      tv: tv, range: range)
            else { return false }
            return ed.insertPastedBlocks(
                nodes: nodes, anchorId: j.block.id,
                beforeRuns: j.beforeRuns,
                afterRuns: j.afterRuns,
                recordHistory: false)
        }
        guard let caret = runMap.locate(
                tv.selectedRange.location),
              let seg = runMap.segment(
                forBlockId: caret.block.id)
        else { return false }
        let block = caret.block
        let base = Marks.baseFont(for: block)
        let suppress = block.type == "todo"
            && block.checked
        let segAttr = tv.textStorage
            .attributedSubstring(from: seg.range)
        let selLocal = NSRange(
            location: caret.local,
            length: max(0, min(
                tv.selectedRange.length,
                seg.range.length - caret.local)))
        let beforeAttr = segAttr
            .attributedSubstring(from: NSRange(
                location: 0,
                length: selLocal.location))
        let afterStart = selLocal.location
            + selLocal.length
        let afterAttr = segAttr
            .attributedSubstring(from: NSRange(
                location: afterStart,
                length: segAttr.length
                    - afterStart))
        return ed.insertPastedBlocks(
            nodes: nodes, anchorId: block.id,
            beforeRuns: Marks.runs(
                from: beforeAttr, base: base,
                suppressStrikethrough: suppress),
            afterRuns: Marks.runs(
                from: afterAttr, base: base,
                suppressStrikethrough: suppress))
    }
}

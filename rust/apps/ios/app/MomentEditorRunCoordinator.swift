// ── 游程协调器（文本层原生化重构 S1/S3）──
// RunTextView 的 UITextViewDelegate：与块协调器
// (BlockTextView.Coordinator) 逐支同构的分发面，
// 坐标经 RunMap 单点换算——
//   · 块内变更：换算块内坐标后走块协调器同支
//     （撤销检查点馈入 + 原生放行，didChange 单
//     块同步 + InlineDerive 派生重涂）；
//   · 结构键（回车/段首退格/块末前删）：换算后
//     调 EditorModel 既有结构 op 单点（split-
//     Block/headingEnter/exitEmptyBlock/merge*/
//     insertLines/exitListItem，模型零改动）；
//   · 跨段变更：新单点 replaceRunSpan（记
//     EDIT replace run-span，替退役的 EDIT
//     replace range）。
// 选区/焦点面：editingBlockId 由光标归属派生、
// 选区记行 EDIT sel run；长按分工的段级否决点
// 在 shouldAllowSelectionPress（游程视图与拾
// 起共用一视图，否决须按触点段裁决——块面否
// 决点的段级等价形态，见该注）。

import Foundation
import SwiftUI
import UIKit

final class RunCoordinator: NSObject,
    UITextViewDelegate {

    var parent: RunTextView
    /// 重载门签名（成员 id/类型/层级/版本/勾选
    /// 逐块拼接 + 字体代次）：RunTextView.update-
    /// UIView 的 runReloadGate 单点消费。
    var lastSignature = ""
    var fontEpoch = -1
    /// 持焦期间类别变更的待补重建旗（块协调器
    /// 同名同义）。
    var pendingFontRefresh = false
    /// 聚焦请求认领账（块协调器同口径：请求换
    /// 目标即归零、成功/耗尽同清）。
    var focusClaimFor: String?
    var focusClaimAttempts = 0
    /// 落焦意图投递账（fix_run_present_
    /// residuals_20261205 F-6）：updateUIView
    /// 上轮所见 focusBlockId 值——已持焦投递
    /// 面以「意图值变化」为边沿触发（同一意图
    /// 只投一次，防投递后用户手移光标被后续
    /// 渲染轮拽回；新意图换值即再投）。
    var lastFocusIntent: String?
    /// 组字在途旗（块协调器同名单点语义）。
    var wasComposing = false
    /// 选区行跨度记行签名（块协调器同口径）。
    var selSpanSig = ""
    let inputMeter = InputLatencyMeter()
    /// 已做全量布局的文本签名（量测去重，块协调
    /// 器 laidOutSig 同口径）。
    var laidOutSig = ""
    /// 游程映射（RunTextView.reloadRun 整表重
    /// 建、didChange 增量平移——双路维护见设计
    /// 稿 §三.2）。
    var runMap = RunMap()
    /// 段间基距（顶层 6 / 列表 2，reloadRun 按
    /// 宿主有无喂入）：段盒换算的相邻差口径。
    var runGap: CGFloat = 6
    /// 段帧（文本视图坐标系，布局面喂入）：缘饰
    /// 子视图定位 / 拾起命中帧 / BlockState 量测
    /// 回写的共同读面。
    var segmentFrames: [String: CGRect] = [:]
    /// 段首行字形中心 y（文本视图坐标系，布局面
    /// 与段帧同遍喂入）：待办勾选钮的纵向锚单点
    /// 读面（fix_native_123_verdicts_20261205
    /// 件 4——锚对象 = 首行字形中心，非段帧并集
    /// 中点：并集含全段行距分配、多行段系统性偏
    /// 移，F-4 段帧中心锚装机未达位）。
    var segmentFirstLineCenters: [String: CGFloat] = [:]
    /// 待办锚判读记行闩（首达帧每钮记一行
    /// glyph/btn/segmid 三值、装机读数定锚真值）。
    var todoAnchorLogged = false
    /// 段盒（文本视图坐标系）：段帧 + 间距账换
    /// 算出的行盒等价矩形（顶/高）——量测回写与
    /// 拾起命中帧的共同读面（布局面整表重算）。
    var segmentBoxes: [String: (top: CGFloat,
                                height: CGFloat)] = [:]
    /// 游程布局委托（段面饰的片段工厂）：make-
    /// UIView 安装、refreshDecorContext
    /// 喂上下文。
    let layoutDelegate = RunLayoutDelegate()
    /// 已向 DragPressEngine 注册的成员 id 集
    /// （成员变更时差分注销）。
    var registeredDragIds: Set<String> = []
    /// 缘饰子视图池（待办勾选钮 / 提示标题行，
    /// 按块 id 持有、布局面复位）。
    var edgeButtons: [String: UIButton] = [:]
    var edgeTitles: [String: UIView] = [:]
    weak var tvRef: EditorTextView?
    /// 重载门 skip 记行去重签名（fix_run_decor_
    /// todo_hashtag：同因 skip 只记一行、新签名
    /// 再记）。
    var reloadSkipSig = ""
    /// 布局面 Diag 闩（首帧记行 / 空帧记行，
    /// fix_run_decor_todo_hashtag）。
    var layoutFirstLogged = false
    var layoutEmptyLogged = false

    /// 原生放行编辑的待同步账（shouldChange 放
    /// 行支记、didChange 消费）：块内编辑恒被分
    /// 诊限定在单块内，故同步只需 (块, 块内区
    /// 间, 替换文本) 三元组。
    struct PendingEdit {
        var blockId: String
        var range: NSRange
        var replacement: String
    }
    var pendingEdit: PendingEdit?

    init(_ p: RunTextView) { parent = p }

    deinit { inputMeter.invalidate() }

    var editor: EditorModel? { parent.editor }
    var members: [BlockState] { parent.memberBlocks }
    var listHost: BlockState? { parent.listHost }

    // ── 会话面 ─────────────────────────────────

    func textViewDidBeginEditing(_ tv: UITextView) {
        guard let ed = editor else { return }
        let caret = runMap.locate(tv.selectedRange.location)
        let bid = caret?.block.id ?? members.first?.id ?? ""
        DiagLog.shared.log(.info,
            "EDIT focus begin \(bid)")
        ed.noteFocusSessionBegan(bid)
        // 聚焦意图退役单点（块面同口径）：意图指
        // 向本游程任一成员即在此退役。
        if let fid = ed.focusBlockId,
           runMap.contains(blockId: fid) {
            ed.focusBlockId = nil
        }
        ed.selectedBlockId = nil
    }

    func textViewDidEndEditing(_ tv: UITextView) {
        inputMeter.flush()
        guard let ed = editor else { return }
        if let eid = ed.editingBlockId,
           runMap.contains(blockId: eid) {
            ed.revokePendingFocusRequest(
                target: eid, via: "endEditing")
            ed.editingBlockId = nil
        }
        if pendingFontRefresh {
            // 呈现单点收口（fix_run_decor_
            // carrier）：重建 + 签名/代次落账经
            // presentFromModel 单点（旧内联形态
            // 退役，P-1）。
            presentFromModel(reason: "font",
                             deliverCaret: false)
        }
    }

    // ── 变更分诊（shouldChange）────────────────

    /// 撤销检查点馈入（块协调器 feedUndoCheck-
    /// point 的游程版）：块内坐标换算后同点调
    /// noteTextWillChange。
    private func feedUndoCheckpoint(
        block: BlockState, localRange: NSRange,
        replacement: String) {
        editor?.noteTextWillChange(
            blockId: block.id, text: block.text,
            range: localRange, replacement: replacement)
    }

    func textView(_ tv: UITextView,
                  shouldChangeTextIn range: NSRange,
                  replacementText text: String) -> Bool {
        guard let ed = editor,
              tv.markedTextRange == nil,
              !runMap.isEmpty
        else { return true }
        let idxs = runMap.segmentIndices(
            intersecting: range)
        guard !idxs.isEmpty else { return true }
        let firstSeg = runMap.segments[idxs.lowerBound]
        let localLoc = range.location - firstSeg.range.location

        if text.contains("\n") {
            if idxs.count > 1 {
                // 跨段选择 + 回车：先整段删除收敛为
                // 单块接合点，再走单块回车分发；多
                // 行粘贴跨段同走 replaceRunSpan 的
                // 行分发。
                if text == "\n" {
                    guard let junction = replaceRunSpan(
                        tv: tv, range: range, text: "")
                    else { return false }
                    return enterDispatch(
                        tv: tv, block: junction.block,
                        caretChar: junction.caretChar,
                        text: text)
                }
                replaceRunSpan(tv: tv, range: range,
                               text: text)
                return false
            }
            return enterDispatch(
                tv: tv, block: firstSeg.block,
                range: range, localLoc: localLoc,
                text: text)
        }
        if text.isEmpty {
            // 段首退格（分隔符删除形态）：range 恰
            // 覆盖某段前分隔符（位置 = 该段起点
            // −1、长 1）→ 该段并入前段。
            if range.length == 1,
               let k = runMap.segments.firstIndex(
                   where: {
                       range.location
                           == $0.range.location - 1
                   }) {
                let target = runMap.segments[k].block
                if let list = listHost {
                    ed.mergeListItemBackward(
                        list: list, item: target)
                } else {
                    ed.mergeBlockBackward(target)
                }
                return false
            }
            // 游程首段首退格（(0,0) 空变更形态，与
            // 块面段首退格同形）：并入游程外前块。
            if range.length == 0, range.location == 0,
               idxs.lowerBound == 0 {
                let target = firstSeg.block
                if let list = listHost {
                    ed.mergeListItemBackward(
                        list: list, item: target)
                } else {
                    ed.mergeBlockBackward(target)
                }
                return false
            }
            // 块末前删（分隔符删除形态）：range 恰
            // 覆盖某段后分隔符（位置 = 该段末、长
            // 1、段非末段）→ 该段并入后段。斜杠面
            // 板在位时不并块（块面同守卫）：吞掉本
            // 次删除（块面 (loc,0) 形态下原生删除
            // 在块末本为无操作，吞 = 等价无操作）。
            if range.length == 1,
               let k = runMap.segments.firstIndex(
                   where: {
                       range.location == $0.range.location
                           + $0.range.length
                   }),
               k < runMap.segments.count - 1 {
                guard ed.slashBlockId == nil else {
                    return false
                }
                let target = runMap.segments[k].block
                if let list = listHost {
                    ed.mergeListItemForward(
                        list: list, item: target)
                } else {
                    ed.mergeBlockForward(target)
                }
                return false
            }
            // 游程末段末前删（(len,0) 空变更形态，
            // 块面同形）。
            if range.length == 0,
               range.location == runMap.length,
               let last = runMap.segments.last,
               ed.slashBlockId == nil {
                if let list = listHost {
                    ed.mergeListItemForward(
                        list: list, item: last.block)
                } else {
                    ed.mergeBlockForward(last.block)
                }
                return false
            }
        }
        if idxs.count > 1 {
            // 跨段替换/删除（覆打、整段删除、多字
            // 粘贴跨段）：replaceRunSpan 单点。
            replaceRunSpan(tv: tv, range: range,
                           text: text)
            return false
        }
        // 块内普通变更（键入/删除/块内粘贴）：撤
        // 销检查点馈入后放行原生应用，didChange
        // 按 pendingEdit 单块同步。
        let block = firstSeg.block
        let local = NSRange(
            location: max(0, localLoc),
            length: range.length)
        feedUndoCheckpoint(block: block,
                           localRange: local,
                           replacement: text)
        pendingEdit = PendingEdit(
            blockId: block.id, range: local,
            replacement: text)
        return true
    }

    /// 回车/多行分发（块协调器 \n 支的游程版）：
    /// before/after 取段内属性串切分（与块面全
    /// 串切分同口径、段域等价）。
    private func enterDispatch(
        tv: UITextView, block: BlockState,
        range: NSRange, localLoc: Int,
        text: String) -> Bool {
        guard let ed = editor,
              let seg = runMap.segment(
                forBlockId: block.id) else { return false }
        let segAttr = tv.textStorage.attributedSubstring(
            from: seg.range)
        let loc = max(0, min(localLoc, segAttr.length))
        let end = max(loc, min(
            range.location + range.length
                - seg.range.location,
            segAttr.length))
        let before = segAttr.attributedSubstring(
            from: NSRange(location: 0, length: loc))
        let after = segAttr.attributedSubstring(
            from: NSRange(location: end,
                          length: segAttr.length - end))
        return enterDispatch(
            tv: tv, block: block, before: before,
            after: after, text: text)
    }

    /// 接合点回车分发（跨段删除收敛后）：before/
    /// after 按接合字符偏移自块派生串切分。
    private func enterDispatch(
        tv: UITextView, block: BlockState,
        caretChar: Int, text: String) -> Bool {
        let built = InlineDerive.buildBlock(block).attr
        let off = EditorModel.utf16Offset(
            text: block.text,
            charOffset: max(0, min(caretChar,
                                   block.text.count)))
        let before = built.attributedSubstring(
            from: NSRange(location: 0, length: off))
        let after = built.attributedSubstring(
            from: NSRange(location: off,
                          length: built.length - off))
        return enterDispatch(
            tv: tv, block: block, before: before,
            after: after, text: text)
    }

    /// 回车分发本体（块协调器同支序）：斜杠执行
    /// → Shift 软换行放行 → 标题/提示 heading-
    /// Enter → 空待办/空引用 exitEmptyBlock →
    /// 顶层拆块 → 空项退出列表 → insertLines。
    private func enterDispatch(
        tv: UITextView, block: BlockState,
        before: NSAttributedString,
        after: NSAttributedString,
        text: String) -> Bool {
        guard let ed = editor else { return false }
        if text == "\n",
           ed.slashBlockId == block.id {
            ed.slashApplySelected()
            return false
        }
        if text == "\n",
           (tv as? EditorTextView)?.shiftHeld == true {
            // Shift+Enter 软换行：块内换行放行原
            // 生插入（检查点同普通支）——didChange
            // 按段长增量同步、块内 \n 归本段。
            let local = NSRange(
                location: before.length, length: 0)
            feedUndoCheckpoint(
                block: block, localRange: local,
                replacement: text)
            pendingEdit = PendingEdit(
                blockId: block.id, range: local,
                replacement: text)
            return true
        }
        if text == "\n", ed.isMdEditing(block) {
            // MD 回车分界（F10，audit_md_
            // menu_census_20261205）：执行单
            // 点 mdEnterPerform 四路、块面同
            // 位同式；续行回 true 本面记账放
            // 行（检查点 + 待同步账）。
            if ed.mdEnterPerform(block,
                    caretLine: EditorModel.mdCaretLine(
                        before: before.string,
                        after: after.string),
                    caretChar: before.string.count) {
                let local = NSRange(
                    location: before.length, length: 0)
                feedUndoCheckpoint(block: block,
                    localRange: local, replacement: text)
                pendingEdit = PendingEdit(
                    blockId: block.id, range: local,
                    replacement: text)
                return true
            }
            return false
        }
        let lines = text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .components(separatedBy: "\n")
        if text == "\n" && listHost == nil
            && (block.type == "heading"
                || block.type == "callout") {
            ed.headingEnter(block)
        } else if text == "\n" && listHost == nil
            && (block.type == "todo"
                || block.type == "quote")
            && block.text.isEmpty {
            ed.exitEmptyBlock(block)
        } else if text == "\n" && listHost == nil {
            ed.splitBlock(block, before: before,
                          after: after)
        } else if text == "\n", let list = listHost,
                  block.text.isEmpty {
            ed.exitListItem(list: list, item: block)
        } else {
            ed.insertLines(block, listParent: listHost,
                           before: before, lines: lines,
                           after: after)
        }
        return false
    }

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
        let storage = tv.textStorage
        let headAttr = storage.attributedSubstring(
            from: NSRange(
                location: headSeg.range.location,
                length: start.local))
        let tailAttr = storage.attributedSubstring(
            from: NSRange(
                location: tailSeg.range.location
                    + end.local,
                length: tailSeg.range.length - end.local))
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
                deleted = tailIdx - headIdx
                removeSegments(
                    from: headIdx + 1, through: tailIdx)
            }
            let caret = headAttr.length
                + (lines[0] as NSString).length
            focusJunction(ed, block: head,
                          utf16: caret)
            DiagLog.shared.log(.info,
                "EDIT replace run-span head=\(head.id) "
                + "tail=\(tail.id) del=\(deleted) "
                + "lines=1")
            ed.scheduleSave()
            presentFromModel(reason: "span")
            return (head, EditorModel.charOffset(
                text: head.text, utf16Offset: caret))
        }
        // 多行：首段吃首行、中间行成新块、尾段吃
        // 末行 + 尾（尾段恒存活保型）。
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
        // 全覆盖中间段整删（首尾之间的段）。
        if tailIdx > headIdx + 1 {
            deleted = tailIdx - headIdx - 1
            removeSegments(
                from: headIdx + 1, through: tailIdx - 1)
        }
        // 中间行新块（插于首段后、尾段前）。
        var newBlocks: [BlockState] = []
        for line in lines[1..<lines.count - 1] {
            newBlocks.append(makeSpanBlock(
                text: line, head: head))
        }
        if !newBlocks.isEmpty {
            insertBlocks(newBlocks, after: head)
        }
        let caret = (lines[lines.count - 1]
            as NSString).length
        focusJunction(ed, block: tail, utf16: caret)
        DiagLog.shared.log(.info,
            "EDIT replace run-span head=\(head.id) "
            + "tail=\(tail.id) del=\(deleted) "
            + "lines=\(lines.count)")
        ed.scheduleSave()
        presentFromModel(reason: "span")
        return (tail, EditorModel.charOffset(
            text: tail.text, utf16Offset: caret))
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

    // ── 变更同步（didChange）───────────────────

    func textViewDidChange(_ tv: UITextView) {
        guard let ed = editor else { return }
        ed.resetArrowGoal()
        if tv.markedTextRange != nil {
            wasComposing = true
        }
        guard tv.markedTextRange == nil else { return }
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
            targetId = runMap.locate(
                tv.selectedRange.location)?.block.id
            if targetId != nil {
                DiagLog.shared.logOnce(
                    "run-sync-fallback", .info,
                    "EDIT run sync-fallback "
                    + "\(targetId ?? "")")
            }
        }
        pendingEdit = nil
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
                parent.onChange()
                refreshSlash(tv)
                // 派生重涂：受影响段按当前文本重
                // 涂高亮；标签在编辑中块恒字面
                // （fix_run_present_residuals_
                // 20261205 F-2，整替 121「成形
                // 主路径」口径——didChange 在持
                // 焦编辑面即时成形与 HT236 文件
                // 头口径及双态模型相悖、桥景
                // hashtag_pill_roundtrip step 2
                // 实证）：formTags 按持焦态传
                // ——持焦恒不形（派生集恒空、既
                // 有标记同路清除）、非持焦的程
                // 序化写入面照旧成形。记行只认
                // tags 分账（fix_run_decor_
                // todo_hashtag）：高亮单变不再
                // 冒充 derive 行。
                let rp = InlineDerive.repaint(
                    storage: storage, range: newRange,
                    block: block,
                    formTags: !tv.isFirstResponder)
                if let n = rp.tags {
                    DiagLog.shared.log(.info,
                        "EDIT hashtag derive "
                        + "\(block.id) n=\(n)")
                }
                if rp.changed {
                    tv.typingAttributes = [
                        .font: Marks.baseFont(for: block),
                        .foregroundColor: BlockTextView
                            .baseColorUI(for: block),
                    ]
                }
            } else {
                // 长度对账失衡（理论不可达）：整游
                // 程重建兜底（可靠性维，设计稿 §
                // 三.2）——签名作废触发重载门整表
                // 重建、决策行入账。
                DiagLog.shared.log(.warn,
                    "EDIT run rebuild sync-mismatch "
                    + "\(block.id)")
                lastSignature = ""
            }
        }
        // 组字提交拍（T3 覆盖面保留，主线裁定
        // 4）：提交后对光标段再派生一遍——主拍
        // repaint 已按 F-2 分工在持焦时抑制成
        // 形（逐键直打恒字面），组字提交是契约
        // 内的「提交」成形点（桥景 hashtag_
        // pill_roundtrip step 7 锁：IME 提交后
        // 持焦态成形 + 本记行；step 2 只禁直打
        // 逐键成形、两步不相悖）——本拍恒成形
        // （formTags 默认真），与单块面 Text-
        // Coordinator 的 commit-form 面同规同
        // 名。
        if commitTransition,
           let caret = runMap.locate(
               tv.selectedRange.location),
           let seg = runMap.segment(
               forBlockId: caret.block.id) {
            if let n = InlineDerive.repaint(
                storage: storage, range: seg.range,
                block: seg.block).tags {
                DiagLog.shared.log(.info,
                    "EDIT hashtag commit-form "
                    + "\(seg.block.id) n=\(n)")
            }
        }
    }

    // ── 选区面 ─────────────────────────────────

    func textViewDidChangeSelection(_ tv: UITextView) {
        guard let ed = editor else { return }
        let caret = runMap.locate(
            tv.selectedRange.location)
        if let caret {
            // navBlockId 随光标归属保鲜（长按否决
            // 点与按键钩的块读面）。
            (tv as? EditorTextView)?.navBlockId
                = caret.block.id
            // 输入属性按光标段基准维护（新键入文
            // 字的字体/前景归属本段，Marks.runs
            // 回读的基准扣除同源）。
            if tv.markedTextRange == nil {
                tv.typingAttributes = [
                    .font: Marks.baseFont(
                        for: caret.block),
                    .foregroundColor: BlockTextView
                        .baseColorUI(for: caret.block),
                ]
            }
            if tv.isFirstResponder {
                ed.editingBlockId = caret.block.id
            }
        }
        if tv.markedTextRange == nil {
            noteSelSpan(tv)
        }
        // 选区条分流源回写（MD 菜单入口②③）：
        // 选区起点块 + 非零选区位单点回写（块
        // 面 TextCoordinator 同点同式）。
        if tv.markedTextRange == nil, let caret {
            ed.liveSelBlockId = caret.block.id
            ed.liveSelHasRange =
                tv.selectedRange.length > 0
        }
        if tv.markedTextRange == nil,
           let caret,
           ed.slashBlockId == caret.block.id {
            refreshSlash(tv)
        }
    }

    /// 选区记行（EDIT sel run）：块归属 + 块内
    /// 起点 + 总长 + 游程内视觉行跨度（块协调器
    /// noteSelSpan 的游程版；收拢记 clear）。
    private func noteSelSpan(_ tv: UITextView) {
        let r = tv.selectedRange
        guard let start = runMap.locate(r.location)
        else { return }
        if r.length == 0 {
            if !selSpanSig.isEmpty {
                selSpanSig = ""
                DiagLog.shared.log(.info,
                    "EDIT sel run \(start.block.id) clear")
            }
            return
        }
        guard let lm = tv.textLayoutManager else { return }
        let a = Self.lineIndex(lm, offset: r.location)
        let b = Self.lineIndex(
            lm, offset: r.location + r.length)
        let sig = "\(start.block.id):\(r.location)"
            + ":\(r.length):\(a)-\(b)"
        if sig != selSpanSig {
            selSpanSig = sig
            DiagLog.shared.log(.info,
                "EDIT sel run \(start.block.id) "
                + "loc=\(start.local) len=\(r.length) "
                + "lines=\(a)-\(b)")
        }
    }

    /// 偏移 → 视觉行序（块协调器同量测口径的就
    /// 地实现，TextKit 2 片段顺序枚举）。
    /// 成本口径（fix_run_decor_todo_hashtag）：
    /// 旧形态先对整文档 ensureLayout 再枚举——
    /// 本函数挂在 textViewDidChangeSelection，
    /// 每键一次，等于每键强制整游程全量布局
    /// （块时代同口径以单块为域、成本随域放大
    /// 为整游程，是键入延迟的构成项）。改判：
    /// 不预 ensure、枚举自 docStart 增量推进
    /// （枚举过程自身按需布局、命中即停），成
    /// 本 = 光标前行数而非全文。
    private static func lineIndex(
        _ lm: NSTextLayoutManager, offset: Int
    ) -> Int {
        let docStart = lm.documentRange.location
        var idx = 0
        var result = 1
        var found = false
        lm.enumerateTextLayoutFragments(
            from: docStart, options: []
        ) { frag in
            let fs = lm.offset(
                from: docStart,
                to: frag.rangeInElement.location)
            for line in frag.textLineFragments {
                idx += 1
                let s = fs + line.characterRange.location
                let e = s + line.characterRange.length
                if offset >= s && offset <= e {
                    result = idx
                    found = true
                    return false
                }
            }
            return !found
        }
        return result
    }

    // ── 斜杠量测 ───────────────────────────────

    /// 斜杠量测 + 刷新（块协调器 refreshSlash 的
    /// 游程版）：选区换算块内 UTF-16 区间、光标
    /// 矩形取游程末端位置（同点同值）。
    func refreshSlash(_ tv: UITextView) {
        guard let ed = editor,
              let caret = runMap.locate(
                tv.selectedRange.location)
        else { return }
        var caretX: CGFloat? = nil
        var caretLineTop: CGFloat? = nil
        var caretLineBottom: CGFloat? = nil
        if let end = tv.position(
            from: tv.beginningOfDocument,
            offset: tv.selectedRange.location
                + tv.selectedRange.length) {
            let rect = tv.convert(
                tv.caretRect(for: end), to: nil)
            caretX = rect.minX
            caretLineTop = rect.minY
            caretLineBottom = rect.maxY
        }
        let seg = runMap.segment(
            forBlockId: caret.block.id)
        let localSel = NSRange(
            location: caret.local,
            length: seg.map {
                max(0, min(tv.selectedRange.length,
                    $0.range.length - caret.local))
            } ?? 0)
        ed.updateSlash(
            for: caret.block, selUTF16: localSel,
            caretX: caretX, caretLineTop: caretLineTop,
            caretLineBottom: caretLineBottom)
    }

    // ── 粘贴面 ─────────────────────────────────

    /// 粘贴图片成块（块协调器同点）：锚 = 光标
    /// 段（列表游程锚宿主列表块）。
    func handlePasteImage(data: Data) -> Bool {
        guard let ed = editor else { return false }
        let anchor = listHost
            ?? runMap.locate(
                tvRef?.selectedRange.location ?? 0)?.block
            ?? members.first
        guard let anchor else { return false }
        ed.insertPastedImage(block: anchor, data: data)
        return true
    }

    /// 粘贴文本分流（块协调器同口径）：当前段切
    /// before/after 交 EditorModel 判成卡（仅顶
    /// 层游程；列表游程不入成卡分流、放行原生
    /// 粘贴走 shouldChange 的 insertLines 支）。
    func handlePaste(text: String, tv: UITextView)
        -> Bool {
        guard listHost == nil, let ed = editor,
              let caret = runMap.locate(
                tv.selectedRange.location),
              let seg = runMap.segment(
                forBlockId: caret.block.id)
        else { return false }
        let block = caret.block
        let base = Marks.baseFont(for: block)
        let suppress = block.type == "todo" && block.checked
        let segAttr = tv.textStorage.attributedSubstring(
            from: seg.range)
        let selLocal = NSRange(
            location: caret.local,
            length: max(0, min(tv.selectedRange.length,
                seg.range.length - caret.local)))
        let beforeAttr = segAttr.attributedSubstring(
            from: NSRange(location: 0,
                          length: selLocal.location))
        let afterStart = selLocal.location + selLocal.length
        let afterAttr = segAttr.attributedSubstring(
            from: NSRange(location: afterStart,
                length: segAttr.length - afterStart))
        return ed.handlePaste(
            block: block, text: text,
            beforeRuns: Marks.runs(
                from: beforeAttr, base: base,
                suppressStrikethrough: suppress),
            afterRuns: Marks.runs(
                from: afterAttr, base: base,
                suppressStrikethrough: suppress))
    }

    // ── 长按分工的段级否决 ─────────────────────

    /// 段级长按否决（块面 gestureRecognizer-
    /// ShouldBegin 否决点的游程等价形态）：游程
    /// 视图与拾起共用一视图，否决须按触点段裁
    /// 决——触点段为正在编辑段才放行选区长按，
    /// 其余段否决、长按归 DragPressEngine 拾起
    /// （与块面「非本块编辑中即否决」逐段同
    /// 值）。裁决与记行同点同值（EDIT sel run
    /// veto 行）。
    func shouldAllowSelectionPress(
        tv: UITextView, point: CGPoint) -> Bool {
        guard let ed = editor else { return true }
        // 触点 → 段：按段帧纵向定位（段帧由布局
        // 面喂入；未喂入时以光标段近似——布局未
        // 成的窗口内拾起亦未注册，否决从严）。
        var hitId: String? = nil
        let sorted = runMap.segments.sorted {
            (segmentFrames[$0.block.id]?.minY ?? 0)
                < (segmentFrames[$1.block.id]?.minY ?? 0)
        }
        for seg in sorted {
            if let f = segmentFrames[seg.block.id],
               point.y < f.maxY {
                hitId = seg.block.id
                break
            }
        }
        if hitId == nil {
            hitId = sorted.last?.block.id
        }
        guard let hitId else { return true }
        let allow = ed.isEditingTextBlock(
            hitId, isText: true)
        DiagLog.shared.log(.info,
            "EDIT sel run veto \(hitId) "
            + "editing=\(allow ? 1 : 0) "
            + "allow=\(allow ? 1 : 0)")
        return allow
    }
}

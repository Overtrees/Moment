// MomentEditorModelBlocks.swift：EditorModel 作用域拆分（块结构编辑面）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentEditorModel.swift 迁出，核心状态留在原文件。
import Foundation
import SwiftUI
import UIKit
extension EditorModel {

    /// 有序列表起始号读取（Web list_start 口
    /// 径）：非 numbered 恒 1；字段缺失/非法
    /// （<1）读 1（存量无 start 按 1，读取不回写）。
    /// 有序列表起始号单点：非 numbered 恒 1、<1
    /// 钳 1。可见性为内部级（audit_full_20261129
    /// A-5）：呈现面 marker（MomentBlockViews）与
    /// promoteListItem 尾表共用此单点——旧形态两
    /// 处手写直读 attrs 无钳制，异常存量（start
    /// ≤0）下呈现显 0./-1.、尾表把未钳值写回落
    /// 盘，与模型运算口径分叉。与 shiftListStart
    /// 跨文件共用同式。
    func listStart(of list: BlockState) -> Int {
        guard list.type == "numbered-list" else { return 1 }
        let attrs = list.node["attrs"] as? [String: Any]
        let s = attrs?["start"] as? Int ?? 1
        return s >= 1 ? s : 1
    }

    /// 有序列表起始号写入（Web set_list_start
    /// 口径）：仅 numbered 生效；start ≤ 1 删字
    /// 段（常态不落冗余字节）。
    private func setListStart(_ list: BlockState,
                              _ start: Int) {
        guard list.type == "numbered-list" else { return }
        var n = list.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        if start <= 1 {
            attrs.removeValue(forKey: "start")
        } else {
            attrs["start"] = start
        }
        n["attrs"] = attrs.isEmpty ? nil : attrs
        list.node = n
    }

    /// 列表头部摘除 removed 项后 start 递增
    /// （Web shift_list_start 口径）：存续项显示
    /// 号不变（F-05）。可见性为内部级：跨文件
    /// 消费方（ModelCards 等）共用此单点，不另
    /// 写一份。
    func shiftListStart(_ list: BlockState,
                        by removed: Int) {
        guard removed > 0 else { return }
        setListStart(list, listStart(of: list) + removed)
    }

    /// 待办勾选切换（具名入口，U4a 抽取）：勾选钮
    /// 与自检驱动共用同一体——压历史、翻转、回写
    /// node attrs、版本自增、排保存，五步恒同序。
    /// 呈现收口（fix_run_decor_carrier 改判）：
    /// 翻转记行 EDIT todo toggle 后经 present-
    /// Run 直达游程呈现单点（presentFromModel
    /// 整游程重建，不经 SwiftUI 重演算/签名门
    /// 中转）；旧 refreshTodoPresentation 的属
    /// 性 splice 旁路已整段退役（F-2）。单块面
    /// 成员由 BlockRow 的 @ObservedObject
    /// block 自刷、不经此路（present 行缺失即
    /// 读作单块面，判读口径见 DiagCoverage）。
    func toggleTodoChecked(_ b: BlockState) {
        pushHistory()
        b.checked.toggle()
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        attrs["checked"] = b.checked
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT todo toggle \(b.id) "
            + "checked=\(b.checked ? 1 : 0)")
        presentRun(anchorId: b.id, reason: "toggle")
    }

    /// 游程呈现直达转接（fix_run_decor_carrier_
    /// 20261205，普查 P-1）：结构/状态 op 的呈
    /// 现收口单点——经视图注册表定位锚块的游
    /// 程视图、调其协调器 presentFromModel 同
    /// 步重建（执行体在 RunCoordinator 布局
    /// 面）。锚块不在游程（单块面成员/行形成
    /// 变化面）时无操作：单块面由 BlockRow 直
    /// 观察 block 自收敛、行形成变化由行重建
    /// + makeUIView 承接。锚为游程型却无协调
    /// 器（视图未注册）记 miss 行留账（红线
    /// 9：非事件可读）。
    func presentRun(anchorId: String, reason: String) {
        if let tv = tvForBlock(anchorId),
           let rc = tv.runCoordinator {
            rc.presentFromModel(reason: reason)
        } else if let b = blocks.first(
            where: { $0.id == anchorId }),
            RunFormation.isRunType(b) {
            DiagLog.shared.log(.warn,
                "EDIT run present \(reason) "
                + "miss \(anchorId) src=editor-run")
        }
    }


    func addImageBlock(fileId: String) {
        pushHistory()
        let b = BlockState(node: [
            "id": "b-" + UUID().uuidString.prefix(8).lowercased(),
            "type": "image",
            "attrs": ["fileId": fileId],
            "children": [],
        ])
        blocks.append(b)
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT add image block \(fileId)")
    }

    /// 视频块新建（F-15，2026-11-27 裁定原生增强；
    /// Web 无插入路、仅存量呈现）：节点形与 image 块
    /// 同位（attrs.fileId 为规范位——Web blocks.rs 的
    /// video 分支正是按 file_id 渲染 BlobMedia、原生
    /// VideoBlockView 亦按 block.fileId 取数），入块
    /// 路由在附件/选片两处按 UTType.movie 分流。
    func addVideoBlock(fileId: String) {
        pushHistory()
        let b = BlockState(node: [
            "id": "b-" + UUID().uuidString.prefix(8).lowercased(),
            "type": "video",
            "attrs": ["fileId": fileId],
            "children": [],
        ])
        blocks.append(b)
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT add video block \(fileId)")
    }

    /// 粘贴图片成块（E17）：存附件后在当前块后插图片
    /// 块；图后非文本块则补尾随空段并落焦（原子块收尾
    /// 口径），是文本块则落焦其首。
    func insertPastedImage(
        block: BlockState, data: Data,
        prepare: (() -> Void)? = nil) {
        // 入店失败不成块：不留引用空附件的死块。
        guard let fid = library.storeAttachment(data)
        else {
            DiagLog.shared.log(.error,
                "粘贴图片未成块（附件入店失败）")
            return
        }
        pushHistory()
        // 跨段粘贴收敛钩（线X C2 项6）：入店成功
        // 且历史已压（快照为收敛前态）后、成块
        // 前执行选区收敛——入店失败时零改动，全
        // 程恰一步历史。
        prepare?()
        let b = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "image",
            "attrs": ["fileId": fid],
            "children": [],
        ])
        if let i = blocks.firstIndex(
            where: { $0 === block }) {
            blocks.insert(b, at: i + 1)
            if i + 2 < blocks.count, blocks[i + 2].isText {
                focusBlockId = blocks[i + 2].id
                focusCaretEnd = false
            } else {
                let p = trailingParagraph(after: b)
                focusBlockId = p.id
                focusCaretEnd = false
            }
        } else {
            blocks.append(b)
        }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT paste image -> block \(fid)")
    }

    func addAttachmentBlock(fileId: String, name: String,
                            size: Int) {
        pushHistory()
        let b = BlockState(node: [
            "id": "b-" + UUID().uuidString.prefix(8).lowercased(),
            "type": "attachment",
            "attrs": ["fileId": fileId, "name": name,
                      "size": size],
            "children": [],
        ])
        blocks.append(b)
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT attach \(fileId) \(name)")
    }

    func deleteBlock(_ b: BlockState) {
        pushHistory()
        // 卡状态机卫生（fix_card_edit_chrome_
        // lifecycle）：删的正是编辑/菜单在席块时
        // 在本单点收口——旧形态只有卡菜单删除项
        // 一处手动预清，经其他路径删块（撤销链/
        // 块菜单）后 cardEditBlockId 悬空指向已删
        // 块：框无处呈现而状态非空、撤销复活该块
        // 时框无由重现。收口后菜单项不再手动预清。
        if cardEditBlockId == b.id {
            exitCardEdit(via: "delete")
        }
        if cardMenuBlockId == b.id {
            cardMenuBlockId = nil
        }
        if selectedBlockId == b.id {
            selectedBlockId = nil
        }
        // 聚焦请求收口（fix_focus_request_
        // revoke）：待投递请求指向被删块时在删
        // 除同点撤销——目标块消失后无视图可消费
        // 请求，旧形态 focusBlockId 永久悬空
        // （mdBranch/currentSel 读面被陈旧值
        // 污染）。经撤销单点、目标限定形。
        revokePendingFocusRequest(
            target: b.id, via: "delete")
        blocks.removeAll { $0.id == b.id }
        if blocks.isEmpty {
            blocks.append(BlockState(
                node: Self.emptyParagraphNode()))
        }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT delete block \(b.id) type=\(b.type)")
    }

    /// 回车拆块（Web 口径）：当前块留 before，新块承
    /// after 并聚焦（光标落新块首）。
    func splitBlock(_ b: BlockState,
                    before: NSAttributedString,
                    after: NSAttributedString) {
        pushHistory()
        let base = Marks.baseFont(for: b)
        b.runs = Marks.runs(from: before, base: base)
        b.text = before.string
        b.nodeVersion += 1
        var node: [String: Any] = [
            "id": "b-" + UUID().uuidString.prefix(8)
                .lowercased(),
            "type": (b.type == "heading"
                || b.type == "quote")
                ? "paragraph" : b.type,
            "children": [["text": after.string]],
        ]
        if b.type == "todo" {
            node["attrs"] = ["checked": false]
        }
        let nb = BlockState(node: node)
        nb.runs = Marks.runs(from: after, base: base)
        nb.text = after.string
        if let i = blocks.firstIndex(where: { $0.id == b.id }) {
            blocks.insert(nb, at: i + 1)
        } else {
            blocks.append(nb)
        }
        focusBlockId = nb.id
        focusCaretEnd = false
        // 落点意图显式单源（2026-12-14 回车光
        // 标跳首行）：split 落点恒新段首，经
        // pendingCaretOffset 投递（insertLines
        // 同口径）——旧形态只置 focus 意图，
        // deliverFocusCaret「光标已在落点段不
        // 扰」守卫在重建扰动选区落入新段界时
        // 吞掉落点校正，caret 停扰动位。pending
        // 在位恒优先投递、不经守卫。
        pendingCaretOffset = 0
        pendingSelectionLength = 0
        landEditingSession(from: b.id, to: nb.id,
                           via: "split")
        scheduleSave()
        DiagLog.shared.log(.info, "EDIT split \(b.type) \(b.id) -> \(nb.id) beforeLen=\(before.length) afterLen=\(after.length) caretIntent=0 src=editor-split")
        presentRun(anchorId: b.id, reason: "split")
    }

    /// T-4：空待办/空引用回车——自身转段落退出该类
    /// 型（摘 todo 的 checked 属性），不拆块、光标留
    /// 原块。非空时不走此路（回车仍拆块产同型新块）。
    func exitEmptyBlock(_ b: BlockState) {
        pushHistory()
        var n = b.node
        n["type"] = "paragraph"
        n.removeValue(forKey: "attrs")
        b.node = n
        b.nodeVersion += 1
        focusBlockId = b.id
        focusCaretEnd = true
        pendingCaretOffset = 0
        pendingSelectionLength = 0
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT split-exit-styled \(b.id)")
        presentRun(anchorId: b.id, reason: "exit-empty")
    }

    /// 字符区间替换单点（MD 回车两 op 共用）：
    /// text 与 runs 同位替换——runs 按字符偏移
    /// 走查切分（toggleMdTaskItem 同位改写同
    /// 式），跨界 run 保其标记分头尾、插入串自
    /// 成无标记 run。区间按全文钳制。
    func mdSpliceText(
        _ block: BlockState,
        charRange: Range<Int>, replacement: String) {
        let chars = Array(block.text)
        let lo = max(0, min(charRange.lowerBound,
                            chars.count))
        let hi = max(lo, min(charRange.upperBound,
                             chars.count))
        var out = chars
        out.replaceSubrange(lo..<hi,
                            with: Array(replacement))
        block.text = String(out)
        var newRuns: [[String: Any]] = []
        var acc = 0
        var placed = replacement.isEmpty
        for run in block.runs {
            let t = run["text"] as? String ?? ""
            let start = acc
            let end = acc + t.count
            acc = end
            if end <= lo {
                newRuns.append(run)
                continue
            }
            if start >= hi {
                if !placed {
                    newRuns.append(
                        ["text": replacement])
                    placed = true
                }
                newRuns.append(run)
                continue
            }
            let rc = Array(t)
            let head = String(rc[0..<max(0, lo - start)])
            let tailFrom = min(rc.count, hi - start)
            let tail = tailFrom < rc.count
                ? String(rc[tailFrom...]) : ""
            if !head.isEmpty {
                var r = run
                r["text"] = head
                newRuns.append(r)
            }
            if !placed {
                newRuns.append(["text": replacement])
                placed = true
            }
            if !tail.isEmpty {
                var r = run
                r["text"] = tail
                newRuns.append(r)
            }
        }
        if !placed {
            newRuns.append(["text": replacement])
        }
        if newRuns.isEmpty {
            newRuns = [["text": block.text]]
        }
        block.runs = newRuns
    }

    /// MD 列表续项（F10）：光标处插入换行 + 下
    /// 一项骨架，光标后文本顺延为新项正文；块
    /// 留在编辑态、落点经 pendingCaretOffset
    /// 投递至骨架末尾（已聚焦块落点支消费）。
    /// 非折叠选区先删后插（Web mdInsertText-
    /// Range 先 deleteContents 同口径）：选区长
    /// 由 mdEnterPerform 经活选区读面
    /// （mdLiveSelectionLength）折算传入，本点
    /// 以 [caret, caret+sel) 整段替换为续项骨
    /// 架——旧形态只在 caret 处插入、选区文本
    /// 原样顺延成新项正文（回车不删选区，与
    /// 原生插入/ Web 双分叉）。
    func mdEnterNextItem(_ block: BlockState,
                         caretChar: Int, prefix: String,
                         selCharLength: Int = 0) {
        pushHistory()
        let insert = "\n" + prefix
        let c = max(0, min(caretChar, block.text.count))
        let selEnd = max(c, min(
            c + max(0, selCharLength),
            block.text.count))
        mdSpliceText(block, charRange: c..<selEnd,
                     replacement: insert)
        block.nodeVersion += 1
        focusBlockId = block.id
        focusCaretEnd = false
        pendingCaretOffset = c + insert.count
        pendingSelectionLength = 0
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT md next-item \(block.id) "
            + "at=\(c) sel=\(selEnd - c)")
        presentRun(anchorId: block.id,
                   reason: "md-next-item")
    }

    /// 表格回车行进（与 Web table-row 同规）：
    /// 列数自表头竖线数派生；表头/分隔行只移
    /// 光标至首数据行首格（无数据行补一行）；
    /// 数据行在行尾下加空行、光标落首格。不
    /// 劈行、表结构恒完整。
    func mdEnterTableRow(_ block: BlockState,
                         caretChar: Int) {
        let chars = Array(block.text)
        let c = max(0, min(caretChar, chars.count))
        var starts = [0]
        for (i, ch) in chars.enumerated()
        where ch == "\n" { starts.append(i + 1) }
        let li = starts.lastIndex { $0 <= c } ?? 0
        let lineEnd: Int = li + 1 < starts.count
            ? starts[li + 1] - 1 : chars.count
        let headEnd: Int = starts.count > 1
            ? starts[1] - 1 : chars.count
        let cols = max(1, chars[0..<headEnd]
            .filter { $0 == "|" }.count - 1)
        let row = "|" + String(
            repeating: "  |", count: cols)
        focusBlockId = block.id
        focusCaretEnd = false
        pendingSelectionLength = 0
        if li <= 1 {
            if starts.count > 2 {
                pendingCaretOffset = starts[2] + 2
            } else {
                pushHistory()
                mdSpliceText(block,
                    charRange: chars.count..<chars.count,
                    replacement: "\n" + row)
                block.nodeVersion += 1
                pendingCaretOffset = chars.count + 3
                scheduleSave()
            }
        } else {
            pushHistory()
            mdSpliceText(block,
                charRange: lineEnd..<lineEnd,
                replacement: "\n" + row)
            block.nodeVersion += 1
            pendingCaretOffset = lineEnd + 3
            scheduleSave()
        }
        DiagLog.shared.log(.info,
            "EDIT md table-row \(block.id) "
            + "li=\(li) cols=\(cols)")
        presentRun(anchorId: block.id,
                   reason: "md-table-row")
    }

    /// MD 列表空项退出（F10）：删光标所在行整
    /// 行（含一侧换行符）后提交转渲染态（Web
    /// drop-commit 同形）；提交收口走 commit-
    /// MdEdit 单点（辞焦/物化/撤销同点）。
    func mdEnterDropItemAndCommit(
        _ block: BlockState, caretChar: Int) {
        pushHistory()
        let chars = Array(block.text)
        let c = max(0, min(caretChar, chars.count))
        var start = c
        while start > 0, chars[start - 1] != "\n" {
            start -= 1
        }
        var end = c
        while end < chars.count, chars[end] != "\n" {
            end += 1
        }
        var lo = start
        var hi = end
        if hi < chars.count {
            hi += 1
        } else if lo > 0 {
            lo -= 1
        }
        if lo < hi {
            mdSpliceText(block, charRange: lo..<hi,
                         replacement: "")
            block.nodeVersion += 1
        }
        commitMdEdit(block)
        presentRun(anchorId: block.id,
                   reason: "md-drop-item")
    }

    /// 向前找最近的文本块（跳过原子块，T-11 口径）。
    func nearestTextBlock(before i: Int) -> BlockState? {
        var j = i - 1
        while j >= 0 {
            if blocks[j].isText { return blocks[j] }
            j -= 1
        }
        return nil
    }

    /// 段首退格并块（Web 口径）：并入上一文本块，光标
    /// 落接合处；当前块为空时删块并向前跳过原子块落
    /// 最近文本块末尾（T-11，无目标则保留空块）；prev
    /// 为列表块时并入其末项（T-13）。结构守卫成员
    /// （isStructuralAtomic，卡片机制）两向例外：自身
    /// 为成员时不并入前块、prev 为成员时落 F-08 选
    /// 中支（impl_card_guard_unify；Web 文本流口径的
    /// 有意偏离，仅限成员集）。
    /// 空文本块键盘删除（2026-12-22 文本族拾起
    /// 全删前置）：任一方向有最近文本块即删块落
    /// 焦（优先按压方向）；双向皆无文本块而篇内
    /// 尚有他块时删块不落焦（卡间/卡后唯一文本
    /// 块不再被困）；全篇仅此空块时保留（文档恒
    /// 至少一块）。返回是否已处理。
    func deleteEmptyTextBlock(_ b: BlockState,
                              preferBefore: Bool) -> Bool {
        guard b.text.isEmpty, b.isText,
              let i = blocks.firstIndex(
                where: { $0.id == b.id })
        else { return false }
        let before = nearestTextBlock(before: i)
        let after = nearestTextBlock(after: i)
        let target = preferBefore
            ? (before ?? after) : (after ?? before)
        if target == nil && blocks.count <= 1 {
            DiagLog.shared.log(.info,
                "EDIT merge empty \(b.id) kept "
                + "(sole block)" + " src=editor-merge")
            return true
        }
        pushHistory()
        blocks.remove(at: i)
        if let target {
            focusBlockId = target.id
            focusCaretEnd = target === before
            if target === after {
                pendingCaretOffset = 0
            }
            presentRun(anchorId: target.id,
                       reason: preferBefore
                           ? "merge-back" : "merge-fwd")
        } else {
            editingBlockId = nil
            focusBlockId = nil
        }
        DiagLog.shared.log(.info,
            "EDIT merge empty \(b.id) deleted -> "
            + "\(target?.id ?? "none")"
            + " src=editor-merge")
        scheduleSave()
        return true
    }

    func mergeBlockBackward(_ b: BlockState) {
        guard let i = blocks.firstIndex(
            where: { $0.id == b.id }) else { return }
        // 删除边界（2026-12-23 用户裁定，与 Web
        // 口径对齐）：紧邻上块为图卡等结构原子
        // （列表除外）时段首退格恒停当前段首——
        // 空段不删块跳卡落上段、非空不选中卡，
        // 光标不动；删上部分须滚动点按定位。
        if i > 0 {
            let prev = blocks[i - 1]
            let prevIsList = prev.isList
                && !prev.itemStates.isEmpty
            if prev.isStructuralAtomic && !prevIsList {
                focusBlockId = b.id
                focusCaretEnd = false
                pendingCaretOffset = 0
                DiagLog.shared.log(.info,
                    "EDIT merge backspace card-boundary "
                    + "prev=\(prev.id) cur=\(b.id) "
                    + "empty=\(b.text.isEmpty ? 1 : 0) "
                    + "kept src=editor-merge")
                return
            }
        }
        if b.text.isEmpty {
            _ = deleteEmptyTextBlock(b,
                                     preferBefore: true)
            return
        }
        guard i > 0 else { return }
        let prev = blocks[i - 1]
        if b.isStructuralAtomic {
            // 结构守卫·自身支（卡片机制，
            // impl_card_guard_unify）：成员（代码块）
            // 段首退格不并入前块——并入即块身份与字
            // 面内容一并溶解（卡片无文本、天然无此
            // 路）。按键已在 shouldChange 吞掉，此处
            // 只落 Diag、不动数据，与 F-08 原子支同
            // 为「键盘无结构动作」收口。空成员自删走
            // 上方空支（无内容可失，不在守卫面内）。
            DiagLog.shared.log(.info,
                "EDIT merge backspace guarded self "
                + "\(b.id) kept (no merge)" + " src=editor-merge")
        } else if prev.isText && !prev.isStructuralAtomic {
            pushHistory()
            let junction = prev.text.count
            prev.runs = prev.runs + b.runs
            prev.text = prev.text + b.text
            prev.nodeVersion += 1
            blocks.remove(at: i)
            focusBlockId = prev.id
            focusCaretEnd = false
            pendingCaretOffset = junction
            DiagLog.shared.log(.info,
                "EDIT merge \(b.id) -> \(prev.id) "
                + "at \(junction)" + " src=editor-merge")
            presentRun(anchorId: prev.id,
                       reason: "merge-back")
        } else if prev.type == "bulleted-list"
            || prev.type == "numbered-list",
            let last = prev.itemStates.last {
            // T-13：段落并入列表末项，光标落接合处。
            pushHistory()
            let junction = last.text.count
            last.runs = last.runs + b.runs
            last.text = last.text + b.text
            last.nodeVersion += 1
            prev.nodeVersion += 1
            blocks.remove(at: i)
            focusBlockId = last.id
            focusCaretEnd = false
            pendingCaretOffset = junction
            DiagLog.shared.log(.info,
                "EDIT merge \(b.id) -> list-item "
                + "\(last.id)" + " src=editor-merge")
            presentRun(anchorId: last.id,
                       reason: "merge-back")
        } else {
            // 原子前驱已由上方删除边界支收口，
            // 本支仅防御不可达形态：不删不并、
            // 光标停当前段首。
            focusBlockId = b.id
            focusCaretEnd = false
            pendingCaretOffset = 0
            DiagLog.shared.log(.info,
                "EDIT merge backspace card-boundary "
                + "prev=\(prev.id) cur=\(b.id) "
                + "empty=0 kept src=editor-merge")
        }
        scheduleSave()
    }

    /// 向后找最近的文本块（跳过原子块与列表，
    /// nearestTextBlock(before:) 的镜像）。
    func nearestTextBlock(after i: Int)
        -> BlockState? {
        var j = i + 1
        while j < blocks.count {
            if blocks[j].isText { return blocks[j] }
            j += 1
        }
        return nil
    }

    /// 块末前向删除并块（B-05，Web op_merge_forward
    /// 同口径）：与段首退格严格对称——内容恒并入
    /// 较早的存活块、光标落接合处。当前块为空时删
    /// 块、向后跳过原子块落最近文本块块首（无目标
    /// 保留空块）；下一块为列表时其首项并入当前
    /// 块；下一块为原子块时不删、只带入选中态。结
    /// 构守卫成员两向例外与退格镜像：自身为成员时
    /// 不吸收后块、next 为成员时落选中支
    /// （impl_card_guard_unify）。
    func mergeBlockForward(_ b: BlockState) {
        guard let i = blocks.firstIndex(
            where: { $0.id == b.id }) else { return }
        if b.text.isEmpty {
            _ = deleteEmptyTextBlock(b,
                                     preferBefore: false)
            return
        } else if i < blocks.count - 1 {
            let next = blocks[i + 1]
            if b.isStructuralAtomic {
                // 结构守卫·自身支（段首退格自守卫的
                // 镜像）：成员（代码块）块末前向删除
                // 不吸收后块入内，只落 Diag、不动数据。
                DiagLog.shared.log(.info,
                    "EDIT merge fwd guarded self "
                    + "\(b.id) kept (no merge)" + " src=editor-merge")
            } else if next.isText && !next.isStructuralAtomic {
                pushHistory()
                let junction = b.text.count
                b.runs = b.runs + next.runs
                b.text = b.text + next.text
                b.nodeVersion += 1
                blocks.remove(at: i + 1)
                focusBlockId = b.id
                focusCaretEnd = false
                pendingCaretOffset = junction
                DiagLog.shared.log(.info,
                    "EDIT merge fwd \(next.id) "
                    + "-> \(b.id) at \(junction)" + " src=editor-merge")
                presentRun(anchorId: b.id,
                           reason: "merge-fwd")
            } else if next.isList,
                      let first = next.itemStates.first {
                // T-13 镜像：下一列表首项并入当前
                // 块，存续首项原号不变 → start +1；
                // 表空删表。
                pushHistory()
                let junction = b.text.count
                b.runs = b.runs + first.runs
                b.text = b.text + first.text
                b.nodeVersion += 1
                next.itemStates.remove(at: 0)
                if next.itemStates.isEmpty {
                    blocks.remove(at: i + 1)
                } else {
                    shiftListStart(next, by: 1)
                }
                next.nodeVersion += 1
                focusBlockId = b.id
                focusCaretEnd = false
                pendingCaretOffset = junction
                DiagLog.shared.log(.info,
                    "EDIT merge fwd list-item "
                    + "\(first.id) -> \(b.id) "
                    + "at \(junction)" + " src=editor-merge")
                presentRun(anchorId: b.id,
                           reason: "merge-fwd")
            } else {
                // 原子后继（F-08 镜像）：不删原子
                // 块、不并文本，只带入选中态，两块
                // 全保留；删卡走卡菜单明路。
                selectedBlockId = next.id
                DiagLog.shared.log(.info,
                    "EDIT merge fwd before atomic "
                    + "\(next.id) selected (kept)" + " src=editor-merge")
            }
        } else {
            // 末块块末：无下一块、无动作。
            return
        }
        scheduleSave()
    }

    /// 前向删除并块的按键面入口：按 blockId 定位
    /// 编辑单元——顶层文本块走 mergeBlockForward、
    /// 列表项（含嵌套）走 mergeListItemForward；
    /// 定位不到放行原生（理论不可达）。
    func mergeForwardFromKey(blockId: String) -> Bool {
        if let b = blocks.first(
            where: { $0.id == blockId }), b.isText {
            mergeBlockForward(b)
            return true
        }
        for list in blocks where list.isList {
            if let hit = findItem(blockId, in: list) {
                mergeListItemForward(list: hit.list,
                                     item: hit.item)
                return true
            }
        }
        return false
    }

    /// 在列表（含嵌套子表）内按 id 找列表项。
    private func findItem(
        _ id: String, in list: BlockState
    ) -> (list: BlockState, item: BlockState)? {
        for item in list.itemStates {
            if item.id == id { return (list, item) }
            if let nested = item.nestedList,
               let hit = findItem(id, in: nested) {
                return hit
            }
        }
        return nil
    }

    /// 多行文本插入（回车于列表项 / 粘贴多行共用，E17）：
    /// 当前块保留 before+首行，其余行逐行成新块（列表项
    /// 或同类文本块，heading 降段落），末行拼 after。
    func insertLines(_ b: BlockState,
                     listParent: BlockState?,
                     before: NSAttributedString,
                     lines: [String],
                     after: NSAttributedString) {
        guard !lines.isEmpty else { return }
        if lines.count > 1,
           pasteStaysLiteral(b)
            || Self.pasteIsSkeletonConstruct(lines) {
            // MD 源码段多行粘贴整段留字面（Web
            // mdsrc/codeBlock 粘贴不拆块同口径，
            // canvas paste 支）：源码的换行是数据
            // 本身，逐行拆块会把骨架行拆成独立段
            // 落、源码毁形。before/after 已按选区
            // 切分（两协调器同式），整段替换选区
            // 插入本块、光标落粘贴末尾，块留编辑
            // 态。判定单点 pasteStaysLiteral
            // （ModelMd）；成卡分流面（ModelCards
            // handlePaste）同点接线见回报。
            pushHistory()
            let paste = lines.joined(separator: "\n")
            let base = Marks.baseFont(for: b)
            b.runs = Marks.runs(from: before, base: base)
                + [["text": paste]]
                + Marks.runs(from: after, base: base)
            b.text = before.string + paste + after.string
            b.nodeVersion += 1
            listParent?.nodeVersion += 1
            focusBlockId = b.id
            focusCaretEnd = false
            pendingCaretOffset = before.string.count
                + paste.count
            pendingSelectionLength = 0
            scheduleSave()
            DiagLog.shared.log(.info,
                "EDIT md paste literal \(b.id) "
                + "lines=\(lines.count) "
                + "chars=\(paste.count) "
                + "kind=\(mdKind(for: b))")
            presentRun(anchorId: b.id, reason: "insert")
            return
        }
        pushHistory()
        let base = Marks.baseFont(for: b)
        func plainRuns(_ s: String) -> [[String: Any]] {
            s.isEmpty ? [] : [["text": s]]
        }
        let beforeRuns = Marks.runs(from: before, base: base)
        let afterRuns = Marks.runs(from: after, base: base)
        b.runs = beforeRuns + plainRuns(lines[0])
        b.text = before.string + lines[0]
        b.nodeVersion += 1
        var lastBlock = b
        if lines.count > 1 {
            for k in 1..<lines.count {
                let isLast = k == lines.count - 1
                let segRuns = plainRuns(lines[k])
                    + (isLast ? afterRuns : [])
                let segText = lines[k]
                    + (isLast ? after.string : "")
                if let list = listParent {
                    let node: [String: Any] = [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": "list-item",
                        "children": [["text": segText]],
                    ]
                    let nb = BlockState(node: node)
                    nb.runs = segRuns
                    nb.text = segText
                    if let i = list.itemStates.firstIndex(
                        where: { $0 === lastBlock }) {
                        list.itemStates.insert(nb, at: i + 1)
                    } else {
                        list.itemStates.append(nb)
                    }
                    lastBlock = nb
                } else {
                    var node: [String: Any] = [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": b.type == "heading"
                            ? "paragraph" : b.type,
                        "children": [["text": segText]],
                    ]
                    if b.type == "todo" {
                        node["attrs"] = ["checked": false]
                    }
                    let nb = BlockState(node: node)
                    nb.runs = segRuns
                    nb.text = segText
                    if let i = blocks.firstIndex(
                        where: { $0 === lastBlock }) {
                        blocks.insert(nb, at: i + 1)
                    } else {
                        blocks.append(nb)
                    }
                    lastBlock = nb
                }
            }
        } else {
            b.runs = b.runs + afterRuns
            b.text = b.text + after.string
            b.nodeVersion += 1
        }
        listParent?.nodeVersion += 1
        focusBlockId = lastBlock.id
        landEditingSession(from: b.id,
                           to: lastBlock.id,
                           via: "insert-lines")
        focusCaretEnd = lines.count == 1
        pendingSelectionLength = 0
        if lines.count > 1 {
            focusCaretEnd = false
            // 光标落末块 = 末行文本长度（不含 after 时为行末）
            pendingCaretOffset = lines[lines.count - 1].count
        } else {
            pendingCaretOffset = lastBlock.text.count
        }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT insert lines \(lines.count) into \(b.id)")
        presentRun(anchorId: b.id, reason: "insert")
    }

    /// 空项回车退出列表（Web 口径）：该项转空段落落到
    /// 列表后，其后子项自成新列表（列表被劈开）。
    func exitListItem(list: BlockState, item: BlockState) {
        guard let idx = list.itemStates.firstIndex(
            where: { $0 === item }) else {
            // 身份守卫落空记行（决策点不静默，
            // focusBelowMd 同口径）：捕获项与活表
            // 不同一时退出路在此留可读断点。
            DiagLog.shared.log(.warn,
                "EDIT exit list-item \(item.id) "
                + "list=\(list.id) -> stale-item src=editor-block")
            return
        }
        pushHistory()
        let trailing = Array(
            list.itemStates.dropFirst(idx + 1))
        list.itemStates.removeSubrange(idx...)
        let p = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "paragraph",
            "children": [["text": ""]],
        ])
        if let li = blocks.firstIndex(where: { $0 === list }) {
            if list.itemStates.isEmpty && trailing.isEmpty {
                blocks[li] = p
            } else if list.itemStates.isEmpty {
                blocks[li] = p
                let nl = BlockState(node: [
                    "id": "b-" + UUID().uuidString
                        .prefix(8).lowercased(),
                    "type": list.type,
                    "children": [],
                ])
                nl.itemStates = trailing
                // 尾表 start 按首项号传递（F-05，
                // Web op_split 同式：原 start +
                // idx + 1，被退出项占一号）。
                setListStart(nl, listStart(of: list)
                             + idx + 1)
                blocks.insert(nl, at: li + 1)
            } else {
                blocks.insert(p, at: li + 1)
                if !trailing.isEmpty {
                    let nl = BlockState(node: [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": list.type,
                        "children": [],
                    ])
                    nl.itemStates = trailing
                    setListStart(nl, listStart(of: list)
                                 + idx + 1)
                    blocks.insert(nl, at: li + 2)
                }
            }
        }
        list.nodeVersion += 1
        focusBlockId = p.id
        landEditingSession(from: item.id, to: p.id,
                           via: "exit-list")
        focusCaretEnd = false
        pendingCaretOffset = 0
        pendingSelectionLength = 0
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT exit list-item \(item.id) "
            + "list=\(list.id) idx=\(idx) "
            + "trailing=\(trailing.count) "
            + "remain=\(list.itemStates.count) "
            + "-> \(p.id) src=editor-block")
        // 列表侧呈现直达（锚 = 存续首项；新段落
        // 的行形成走行重建承接）。
        if let survivor = list.itemStates.first {
            presentRun(anchorId: survivor.id,
                       reason: "exit-list")
        }
    }

}

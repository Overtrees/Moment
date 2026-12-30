// MomentEditorSelectAll.swift：焦点区全选
// 模型单点（线H F6/F9，自 RunPaste 拆出保
// 体量锁）。
import Foundation
import SwiftUI
import UIKit

// ── 焦点区全选族（线H F6/F9 整替全选全篇死族）──
extension EditorModel {

    /// 焦点游程成员判据单点（卡隔断上提模型
    /// 层）：入游程型且非卡面段（callout/math/
    /// code 编辑面为界、quote 文本面不隔断）
    /// 且非 MD 预览段（失焦预览断游程，与
    /// RunFormation.units 同账）；行内原子占
    /// 位不切界（249 真机）。双栏分界不入判
    /// 据——游程认全文序，栏只是宿主切片。
    func isFocusRunMember(_ b: BlockState) -> Bool {
        guard RunFormation.isRunType(b) else {
            return false
        }
        if let face = RunStyle.editFace(b),
           face.kind != .quote {
            return false
        }
        if b.type == "paragraph",
           mdKind(for: b) != "none",
           editingBlockId != b.id,
           focusBlockId != b.id {
            return false
        }
        return true
    }

    /// 全文焦点区单点：锚块向两侧扩至隔断
    /// 为界（锚本身为隔断/单块面只选本块，
    /// quote 扩相邻文本）；列表项锚认宿主切
    /// 片（嵌套断片与呈现同单点）。回叶块
    /// id 列（顶层块或列表项，文档序）。
    func focusRunBlockIds(anchorId: String)
        -> [String] {
        if let idx = blocks.firstIndex(
            where: { $0.id == anchorId }) {
            let anchor = blocks[idx]
            guard isFocusRunMember(anchor) else {
                return [anchorId]
            }
            var lo = idx, hi = idx
            while lo > 0,
                  isFocusRunMember(blocks[lo - 1]) {
                lo -= 1
            }
            while hi + 1 < blocks.count,
                  isFocusRunMember(blocks[hi + 1]) {
                hi += 1
            }
            return blocks[lo...hi].map(\.id)
        }
        for host in blocks where host.isList {
            if let slice = RunFormation
                .listSlices(host: host)
                .first(where: {
                    $0.contains { $0.id == anchorId }
                }) {
                return slice.map(\.id)
            }
        }
        return [anchorId]
    }

    /// 全选入口单点（游程/块面/承载同注入）：
    /// 算全文焦点区，游程全在宿主内回本地
    /// 模式（系统选区单源、虚拟态清），伸出
    /// 宿主置虚拟态并同步各宿主投影绘制。
    /// 回 (游程 id 列, 是否虚拟)。
    @discardableResult
    func beginFocusSelectAll(
        anchorId: String,
        hostBlockIds: Set<String>,
        src: String) -> (ids: [String], virtual: Bool) {
        // D 线全选系统化（2026-12-30 裁定）：
        // 系统档焦点区虚拟态永不置——全选认
        // 系统整宿主（单列整篇切片/双栏认
        // 当前栏宿主），跨栏整篇系统给不了
        // 登记波3 单宿主判别，不预设焦点区
        // 式收窄。残留虚拟态同拍清。
        if SystemBehaviorGate.on {
            if focusSelectAllIds != nil {
                clearFocusSelectAll(
                    reason: "system-select-all")
            }
            DiagLog.shared.log(.info,
                "EDIT sel select-all scope "
                + "anchor=\(anchorId) blocks=0 "
                + "virtual=0 sys=1 src=\(src)")
            return ([anchorId], false)
        }
        let ids = focusRunBlockIds(anchorId: anchorId)
        let virtual = !Set(ids)
            .isSubset(of: hostBlockIds)
        if virtual {
            focusSelectAllIds = ids
            syncFocusSelectAllPaint()
        } else if focusSelectAllIds != nil {
            clearFocusSelectAll(reason: "reselect-local")
        }
        DiagLog.shared.log(.info,
            "EDIT sel select-all scope "
            + "anchor=\(anchorId) blocks=\(ids.count) "
            + "virtual=\(virtual ? 1 : 0) src=\(src)")
        return (ids, virtual)
    }

    var focusSelectAllActive: Bool {
        focusSelectAllIds != nil
    }

    /// 叶块解析（顶层或列表项，文档序认账面
    /// id 列序）。
    func focusSelectAllBlocks() -> [BlockState] {
        guard let ids = focusSelectAllIds
        else { return [] }
        return ids.compactMap { id in
            blocks.first { $0.id == id }
                ?? blocks.filter(\.isList)
                    .flatMap(\.itemStates)
                    .first { $0.id == id }
        }
    }

    /// 投影绘制同步：各编辑宿主按游程 id 集
    /// 投影本宿主区间（游程宿主认段表、块面
    /// 认整块），MD 承载认归属块在集内才绘；
    /// 清态塌缩非焦点宿主。组字期零写入。
    func syncFocusSelectAllPaint() {
        let ids = Set(focusSelectAllIds ?? [])
        var seen = Set<ObjectIdentifier>()
        for (bid, box) in tvRegistry {
            guard let tv = box.tv,
                  tv.markedTextRange == nil,
                  seen.insert(
                    ObjectIdentifier(tv)).inserted
            else { continue }
            _ = bid
            if focusSelectAllIds == nil {
                if !tv.isFirstResponder {
                    tv.selectedRange = NSRange(
                        location: min(
                            tv.selectedRange.location,
                            tv.textStorage.length),
                        length: 0)
                }
                continue
            }
            if let rc = tv.runCoordinator {
                let segs = rc.runMap.segments.filter {
                    ids.contains($0.block.id)
                }
                if let first = segs.first,
                   let last = segs.last {
                    tv.selectedRange = NSRange(
                        location: first.range.location,
                        length: last.range.location
                            + last.range.length
                            - first.range.location)
                } else if !tv.isFirstResponder {
                    tv.selectedRange = NSRange(
                        location: min(
                            tv.selectedRange.location,
                            tv.textStorage.length),
                        length: 0)
                }
            } else if let navId = tv.navBlockId,
                      ids.contains(navId) {
                tv.selectedRange = NSRange(
                    location: 0,
                    length: tv.textStorage.length)
            } else if !tv.isFirstResponder {
                tv.selectedRange = NSRange(
                    location: min(
                        tv.selectedRange.location,
                        tv.textStorage.length),
                    length: 0)
            }
        }
        mdCarrierRegistry = mdCarrierRegistry.filter {
            $0.value.tv != nil
        }
        for box in mdCarrierRegistry.values {
            guard let carrier = box.tv else { continue }
            let on = carrier.carrierBlockId.map {
                ids.contains($0)
            } ?? false
            carrier.applyFocusSelectAll(on)
        }
    }

    /// 独立清选区单点（F9 活副作用整替）：塌
    /// 缩全部非焦点宿主选区，粘贴 splice 与
    /// 清态共用，不依赖虚拟态在位。
    func collapseNonFocusSelections() {
        var seen = Set<ObjectIdentifier>()
        for box in tvRegistry.values {
            guard let tv = box.tv,
                  tv.markedTextRange == nil,
                  !tv.isFirstResponder,
                  seen.insert(
                    ObjectIdentifier(tv)).inserted
            else { continue }
            tv.selectedRange = NSRange(
                location: min(
                    tv.selectedRange.location,
                    tv.textStorage.length),
                length: 0)
        }
        for box in mdCarrierRegistry.values {
            box.tv?.applyFocusSelectAll(false)
        }
    }

    func clearFocusSelectAll(reason: String) {
        guard focusSelectAllIds != nil else { return }
        focusSelectAllIds = nil
        syncFocusSelectAllPaint()
        DiagLog.shared.log(.info,
            "EDIT sel select-all clear reason="
            + "\(reason) src=editor-selection")
    }

    /// 原生选区收起即撤虚拟态（点按他处不留
    /// 投影残留）。
    func noteNativeSelection(length: Int) {
        if focusSelectAllActive, length == 0 {
            clearFocusSelectAll(
                reason: "selection-collapse")
        }
    }

    /// 焦点区复制：块载荷 + 纯文本展开双写
    /// （粘回恢复块型/原子，他 App 读 plain）。
    @discardableResult
    func copyFocusSelectAll() -> Bool {
        guard focusSelectAllActive else { return false }
        let leafs = focusSelectAllBlocks()
        let text = leafs.map(\.expandedText)
            .joined(separator: "\n")
        let nodes = leafs.map { $0.flushedNode() }
        if !ClipboardInlines.writeBlocks(
            nodes: nodes, plain: text) {
            UIPasteboard.general.string = text
        }
        DiagLog.shared.log(.info,
            "EDIT sel select-all copy len="
            + "\(text.count) blocks=\(nodes.count) "
            + "src=editor-selection")
        return true
    }

    /// 焦点区删除单点（剪切/退格/覆打/粘贴
    /// 文本共用）：顶层游程整删并在原位立承
    /// 接段（replacement 或空段），隔断/卡块
    /// 不在账面恒存活；列表项游程删项、宿主
    /// 空则整删立承接段。一步历史可撤销。
    @discardableResult
    func deleteFocusSelectAll(
        replacement: String = ""
    ) -> BlockState? {
        guard let ids = focusSelectAllIds
        else { return nil }
        pushHistory()
        let idSet = Set(ids)
        let head = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "paragraph",
            "children": [[ "text": replacement ]],
        ])
        var focus: BlockState = head
        if let firstIdx = blocks.firstIndex(
            where: { idSet.contains($0.id) }) {
            blocks.removeAll { idSet.contains($0.id) }
            blocks.insert(
                head, at: min(firstIdx, blocks.count))
        } else if let hostIdx = blocks.firstIndex(
            where: { host in
                host.isList && host.itemStates
                    .contains { idSet.contains($0.id) }
            }) {
            let host = blocks[hostIdx]
            host.itemStates.removeAll {
                idSet.contains($0.id)
            }
            host.nodeVersion += 1
            if host.itemStates.isEmpty {
                blocks.remove(at: hostIdx)
                blocks.insert(head, at: hostIdx)
            } else if !replacement.isEmpty {
                blocks.insert(head, at: hostIdx)
            } else {
                focus = host.itemStates[0]
            }
        } else {
            blocks.insert(head, at: 0)
        }
        focusSelectAllIds = nil
        collapseNonFocusSelections()
        selectedBlockId = nil
        editingBlockId = focus.id
        focusBlockId = focus.id
        focusCaretEnd = !replacement.isEmpty
        pendingCaretOffset = focus === head
            ? replacement.count : 0
        pendingSelectionLength = 0
        scheduleSave()
        presentRun(anchorId: focus.id,
                   reason: "select-all-delete")
        DiagLog.shared.log(.info,
            "EDIT sel select-all delete "
            + "blocks=\(ids.count) "
            + "repl=\(replacement.count) "
            + "src=editor-selection")
        return focus
    }

    /// 焦点区粘贴文本：剪贴板有文本即整区替
    /// 换并回 true，无文本回 false 走后续分流。
    @discardableResult
    func pasteFocusSelectAllText() -> Bool {
        guard focusSelectAllActive,
              let s = UIPasteboard.general.string,
              !s.isEmpty else { return false }
        deleteFocusSelectAll(
            replacement: s.replacingOccurrences(
                of: BlockState.atomPlaceholder,
                with: ""))
        return true
    }

    /// 焦点区粘贴块载荷：整区替换为载荷块列
    /// （一步历史），隔断外块不动。
    @discardableResult
    func replaceFocusSelectAllWithBlocks(
        nodes: [[String: Any]]) -> Bool {
        guard let ids = focusSelectAllIds
        else { return false }
        let fresh = nodes.map { BlockState(node: $0) }
        guard !fresh.isEmpty else { return false }
        pushHistory()
        let idSet = Set(ids)
        if let firstIdx = blocks.firstIndex(
            where: { idSet.contains($0.id) }) {
            blocks.removeAll { idSet.contains($0.id) }
            blocks.insert(
                contentsOf: fresh,
                at: min(firstIdx, blocks.count))
        } else if let hostIdx = blocks.firstIndex(
            where: { host in
                host.isList && host.itemStates
                    .contains { idSet.contains($0.id) }
            }) {
            let host = blocks[hostIdx]
            host.itemStates.removeAll {
                idSet.contains($0.id)
            }
            host.nodeVersion += 1
            if host.itemStates.isEmpty {
                blocks.remove(at: hostIdx)
                blocks.insert(
                    contentsOf: fresh, at: hostIdx)
            } else {
                blocks.insert(
                    contentsOf: fresh, at: hostIdx)
            }
        } else {
            blocks.insert(contentsOf: fresh, at: 0)
        }
        focusSelectAllIds = nil
        collapseNonFocusSelections()
        let focus = fresh.last!
        noteFocusSessionBegan(focus.id)
        editingBlockId = focus.id
        focusBlockId = focus.id
        focusCaretEnd = true
        pendingCaretOffset = focus.text.count
        pendingSelectionLength = 0
        scheduleSave()
        presentRun(anchorId: focus.id,
                   reason: "paste-blocks-replace")
        DiagLog.shared.log(.info,
            "EDIT clip paste blocks replace="
            + "\(fresh.count) src=editor-paste")
        return true
    }
}

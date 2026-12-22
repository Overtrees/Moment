// MomentEditorModelSelectAll.swift：全选全篇族（自 Nav 按作用拆出，体量锁）。
import Foundation
import SwiftUI
import UIKit
extension EditorModel {

    // ── 全选全篇（线 N，2026-12-22）──────────
    // 根因：游程/单块/列表各为独立 UITextView，
    // 原生 selectAll 作用域 = 焦点宿主，混合块
    // （表格/公式/代码/列表/分隔断游程）只选局
    // 部，与 Web 线 E/M 同病（D-3 内部取舍非用
    // 户裁定）。机制整替：全篇选区为模型级虚拟
    // 选区态 docSelectAll——行面高亮全篇、复制/
    // 剪切/删除/覆打/粘贴文本全经本族单点消费，
    // 不动各宿主文本存储、不触发段同步，离开清
    // 态零副作用。源码态（codeBlock/MD 源码段）
    // 渐进：首按限本块、再按扩全篇（Web 口径，
    // 判定在 EditorTextView.selectAll）。

    /// 全篇纯文本序列化（文档序逐块）：文本块
    /// 展开文本、列表逐项一行、真分隔块记 ---、
    /// 原子/卡块展开文本（空则不占行）。
    func docSelectAllText() -> String {
        var parts: [String] = []
        for b in blocks {
            if b.isList {
                parts += b.itemStates.map {
                    $0.expandedText
                }
            } else if b.type == "divider" {
                parts.append("---")
            } else if b.isText
                        || !b.expandedText.isEmpty {
                parts.append(b.expandedText)
            }
        }
        return parts.joined(separator: "\n")
    }

    /// 全篇选区单轨呈现（207 真机双色缺陷根
    /// 治）：原生选区只保留范围事实供系统菜单，
    /// 其深蓝绘制与段落手柄经 tint 清除隐藏，
    /// 全篇只认行面统一高亮一轨；清态恢复继承。
    func syncDocSelectAllPaint() {
        // 系统选区单一真源：全篇态各宿主原生
        // 全选（系统样式绘制、焦点宿主手柄可
        // 拖），清态非焦点宿主选区塌缩。
        for box in tvRegistry.values {
            guard let tv = box.tv else { continue }
            tv.tintColor = nil
            if docSelectAll {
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
        // MD 预览承载同轨（方案 A）：骨架块
        // 承载全篇态可选+全长系统选区，清态
        // 恢复基态；卡/图/公式/分隔无承载不绘。
        mdCarrierRegistry = mdCarrierRegistry.filter {
            $0.value.tv != nil
        }
        for box in mdCarrierRegistry.values {
            box.tv?.applyDocSelectAll(docSelectAll)
        }
    }

    /// 全篇态粘贴文本单点（编辑宿主与 MD
    /// 承载菜单共用）：剪贴板有文本即整篇
    /// 替换并回 true；无文本回 false 由调用
    /// 方走各自后续分流（图片成块等）。
    @discardableResult
    func pasteDocSelectAllText() -> Bool {
        guard docSelectAll,
              let s = UIPasteboard.general.string,
              !s.isEmpty else { return false }
        deleteDocSelectAll(
            replacement: s.replacingOccurrences(
                of: BlockState.atomPlaceholder,
                with: ""))
        return true
    }

    func beginDocSelectAll(
        from blockId: String?,
        anchor: UIView? = nil
    ) {
        docSelectAll = true
        syncDocSelectAllPaint()
        selectedBlockId = nil
        DiagLog.shared.log(.info,
            "EDIT sel select-all doc blocks="
            + "\(blocks.count) from="
            + "\(blockId ?? "none")"
            + " src=editor-selection")
        // 全篇态自动呈现系统编辑菜单（209 真
        // 机：点全选后工具栏不自动弹出）：锚定
        // 起手宿主选区首矩形，下一拍呈现避旧
        // 菜单消退竞态；菜单消退不清态，点选
        // 区重现（touchesBegan 分流）。
        let host = anchor
            ?? blockId.flatMap { tvForBlock($0) }
            ?? tvRegistry.values.first {
                $0.tv?.isFirstResponder == true
            }?.tv
        if let host {
            DispatchQueue.main.async { [weak self] in
                guard self?.docSelectAll == true
                else { return }
                self?.presentDocSelectAllMenu(
                    from: host)
            }
        }
    }

    /// 系统编辑菜单呈现单点（全篇态自动弹
    /// 出/点选区重现共用）：锚矩形认宿主选
    /// 区首分片，无选区分片退宿主 bounds。
    func presentDocSelectAllMenu(from host: UIView) {
        var rect = host.bounds
        if let tv = host as? UITextView,
           let range = tv.selectedTextRange {
            let frags = tv.selectionRects(for: range)
                .map(\.rect)
                .filter { !$0.isNull && $0.width > 0 }
            if let first = frags.first {
                rect = first
            }
        }
        UIMenuController.shared.showMenu(
            from: host, rect: rect)
        DiagLog.shared.log(.info,
            "EDIT sel menu present"
            + " src=editor-selection")
    }

    /// 全篇态点按裁决单点（编辑宿主/承载共
    /// 用）：点中选区分片（蓝区）重现菜单不
    /// 退出、吞点按；点手柄邻域放行系统拖
    /// 柄；点选区外清态放行落焦。回 true =
    /// 已吞（调用方不走 super）。
    func docSelectAllTapVerdict(
        host: UITextView, point: CGPoint
    ) -> Bool {
        guard docSelectAll,
              let range = host.selectedTextRange
        else { return false }
        let frags = host.selectionRects(for: range)
            .map(\.rect)
            .filter { !$0.isNull && $0.width > 0 }
        // 手柄邻域（选区首尾分片两端）放行。
        if let first = frags.first,
           let last = frags.last {
            let handles = [
                CGPoint(x: first.minX, y: first.minY),
                CGPoint(x: last.maxX, y: last.maxY),
            ]
            if handles.contains(where: {
                hypot($0.x - point.x,
                      $0.y - point.y) < 32
            }) {
                return false
            }
        }
        if frags.contains(where: {
            $0.insetBy(dx: -4, dy: -4).contains(point)
        }) {
            presentDocSelectAllMenu(from: host)
            return true
        }
        clearDocSelectAll(reason: "tap-outside")
        return false
    }

    /// 原生选区收起即撤全篇高亮（207 残留
    /// 缺陷）：点按他处/菜单消退使宿主选区塌
    /// 缩为光标时虚拟态同步清，不留浅蓝残留。
    func noteNativeSelection(length: Int) {
        if docSelectAll, length == 0 {
            clearDocSelectAll(
                reason: "selection-collapse")
        }
    }

    func clearDocSelectAll(reason: String) {
        guard docSelectAll else { return }
        docSelectAll = false
        syncDocSelectAllPaint()
        DiagLog.shared.log(.info,
            "EDIT sel select-all clear reason="
            + "\(reason) src=editor-selection")
    }

    /// 全篇复制：剪贴板认全篇纯文本（逐块完
    /// 整、文档序）；结构化载荷不带（跨宿主原
    /// 子身份恢复不在本线，粘回走纯文本分流）。
    @discardableResult
    func copyDocSelectAll() -> Bool {
        guard docSelectAll else { return false }
        let text = docSelectAllText()
        UIPasteboard.general.string = text
        DiagLog.shared.log(.info,
            "EDIT sel select-all copy len="
            + "\(text.count) src=editor-selection")
        return true
    }

    /// 全篇删除（剪切/退格/覆打/粘贴文本共用
    /// 单点）：pushHistory 一步可撤销；文本块与
    /// 列表整删、结构原子（图片/卡/真分隔等）
    /// 存活（Web 删除口径），文首补一空段（或
    /// replacement 段）承接光标。返回新落焦块。
    @discardableResult
    func deleteDocSelectAll(
        replacement: String = ""
    ) -> BlockState? {
        guard docSelectAll else { return nil }
        pushHistory()
        let kept = blocks.filter {
            !$0.isText && !$0.isList
        }
        let head = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "paragraph",
            "children": [["text": replacement]],
        ])
        blocks = [head] + kept
        docSelectAll = false
        syncDocSelectAllPaint()
        selectedBlockId = nil
        editingBlockId = head.id
        focusBlockId = head.id
        focusCaretEnd = !replacement.isEmpty
        pendingCaretOffset = replacement.count
        pendingSelectionLength = 0
        scheduleSave()
        presentRun(anchorId: head.id,
                   reason: "select-all-delete")
        DiagLog.shared.log(.info,
            "EDIT sel select-all delete kept="
            + "\(kept.count) repl="
            + "\(replacement.count)"
            + " src=editor-selection")
        return head
    }

}

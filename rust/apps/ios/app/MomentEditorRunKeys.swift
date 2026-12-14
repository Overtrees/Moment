// ── 游程硬件按键面（文本层原生化重构 S3）──
// RunCoordinator 的按键分发扩展，自 MomentEditor-
// RunCoordinator.swift 拆出（体量锁 [216]）：分发
// 序与 EditorModel.handleKey 同构、游程内归原生
// 的裁定见 handleRunKey 注。
import Foundation
import SwiftUI
import UIKit

// ── 硬件按键面（游程版）──────────────────────
extension RunCoordinator {

    /// 硬件按键分发（EditorTextView.pressesBegan
    /// 的游程路由面）：与 EditorModel.handleKey
    /// 同序（Web keydown 口径：组字守卫最先、斜
    /// 杠支在 meta 支之前）——斜杠面板面（非组
    /// 字；组字期回车/↑↓归输入法）→ Cmd 撤销单
    /// 轨（组字期吞键不撤；非 Z/Y 的 Cmd 键不
    /// 在此截断、落穿下支与块面同形，旧形态
    /// Cmd 支末 return false 使 Cmd+↑↓/Enter
    /// 永不达斜杠支、与块面/Web 分叉）→ B-05
    /// 块末前删 → 方向键仅在游程边缘消费（游程
    /// 内移动/扩选全归原生：跨段选择原生、Shift
    /// 扩选不越游程界 = D-2、Cmd+A 原生限本游
    /// 程 = D-3，均不入本面）。
    func handleRunKey(_ tv: EditorTextView,
                      press: UIPress) -> Bool {
        guard let ed = editor, let key = press.key
        else { return false }
        let code = key.keyCode
        if ed.slashBlockId != nil,
           tv.markedTextRange == nil {
            switch code {
            case .keyboardUpArrow:
                ed.slashMoveSel(-1)
                return true
            case .keyboardDownArrow:
                ed.slashMoveSel(1)
                return true
            case .keyboardReturnOrEnter, .keypadEnter:
                ed.slashApplySelected()
                return true
            case .keyboardHome:
                ed.slashSelEdge(last: false)
                return true
            case .keyboardEnd:
                ed.slashSelEdge(last: true)
                return true
            default:
                break
            }
        }
        if key.modifierFlags.contains(.command),
           code == .keyboardZ || code == .keyboardY {
            // 组字期不撤且吞键（块面同守卫）：放
            // 行 super 会经转发 undoManager 绕守
            // 卫达撤销漏斗。
            guard tv.markedTextRange == nil
            else { return true }
            if code == .keyboardY
                || key.modifierFlags.contains(.shift) {
                ed.redo()
            } else {
                ed.undo()
            }
            return true
        }
        // B-05 块末前向删除并块（handleKey 同支）：
        // 光标落段末（块内坐标）才接管。
        if code == .keyboardDeleteForward,
           ed.slashBlockId == nil,
           key.modifierFlags.intersection(
               [.shift, .alternate, .control, .command])
               .isEmpty,
           tv.markedTextRange == nil,
           tv.selectedRange.length == 0,
           let caret = runMap.locate(
               tv.selectedRange.location),
           caret.local
               == (caret.block.text as NSString).length {
            return ed.mergeForwardFromKey(
                blockId: caret.block.id)
        }
        let dir: String
        switch code {
        case .keyboardUpArrow: dir = "↑"
        case .keyboardDownArrow: dir = "↓"
        case .keyboardLeftArrow: dir = "←"
        case .keyboardRightArrow: dir = "→"
        default:
            ed.resetArrowGoal()
            return false
        }
        if dir == "←" || dir == "→" {
            ed.resetArrowGoal()
        }
        let mods = key.modifierFlags.intersection(
            [.shift, .alternate, .control, .command])
        guard mods.isEmpty else { return false }
        guard tv.markedTextRange == nil else {
            return false
        }
        guard tv.selectedRange.length == 0 else {
            return false
        }
        return runEdgeArrow(tv: tv, dir: dir)
    }

    /// 游程边缘方向键：←/→ 仅在游程首/尾跳相邻
    /// 单元、↑/↓ 仅在游程首/末视觉行跳相邻单元
    /// （目标列 hit-test 与落焦走 EditorModel 既
    /// 有 lineBoxes/hitOffset/navFocus 单点，偏
    /// 移按目标视图文本坐标计——目标为游程视图
    /// 时即其游程坐标）；游程内一律不消费、归
    /// UITextView 原生移动（跨段同理原生）。
    private func runEdgeArrow(
        tv: EditorTextView, dir: String) -> Bool {
        guard let ed = editor else { return false }
        let caretRun = tv.selectedRange.location
        let runLen = (tv.text as NSString).length
        let units = ed.textUnits()
        switch dir {
        case "←":
            guard caretRun == 0,
                  let first = members.first,
                  let idx = units.firstIndex(where: {
                      $0.block.id == first.id
                  }), idx > 0
            else { return false }
            return ed.navFocus(units[idx - 1],
                               offset: nil, from: first.id,
                               dir: dir)
        case "→":
            guard caretRun == runLen,
                  let last = members.last,
                  let idx = units.firstIndex(where: {
                      $0.block.id == last.id
                  }), idx < units.count - 1
            else { return false }
            return ed.navFocus(units[idx + 1],
                               offset: 0, from: last.id,
                               dir: dir)
        case "↑", "↓":
            let up = dir == "↑"
            let lines = ed.lineBoxes(tv)
            guard let caretPos = tv.position(
                from: tv.beginningOfDocument,
                offset: caretRun)
            else { return false }
            let caretWin = tv.convert(
                tv.caretRect(for: caretPos), to: nil)
            if ed.arrowGoalX == nil {
                ed.arrowGoalX = caretWin.minX
            }
            let goalX = ed.arrowGoalX ?? caretWin.minX
            // 当前视觉行（caretLineIndex 单点认
            // midY，空段首/末 ↑↓ 边缘判定不误认）。
            let li = ed.caretLineIndex(
                lines: lines, caretWin: caretWin,
                dir: dir)
            let atEdge = up ? li == 0
                : li >= lines.count - 1
            guard atEdge else { return false }
            let anchor = up ? members.first : members.last
            guard let anchor,
                  let idx = units.firstIndex(where: {
                      $0.block.id == anchor.id
                  })
            else { return false }
            let nIdx = up ? idx - 1 : idx + 1
            guard nIdx >= 0, nIdx < units.count
            else { return false }
            let unit = units[nIdx]
            guard let tv2 = ed.tvForBlock(unit.block.id)
            else {
                ed.focusBlockId = unit.block.id
                ed.focusCaretEnd = up
                ed.pendingCaretOffset = up
                    ? unit.block.text.count : 0
                ed.pendingSelectionLength = 0
                DiagLog.shared.log(.trace,
                    "EDIT caret cross-block \(dir) "
                    + "from \(anchor.id)")
                return true
            }
            let lines2 = ed.lineBoxes(tv2)
            let offset: Int
            if lines2.isEmpty {
                offset = up
                    ? (tv2.text as NSString).length : 0
            } else {
                let target = up
                    ? lines2[lines2.count - 1]
                    : lines2[0]
                offset = ed.hitOffset(
                    tv: tv2, line: target,
                    xWindow: goalX)
            }
            return ed.navFocus(unit, offset: offset,
                               tv: tv2, from: anchor.id,
                               dir: dir)
        default:
            return false
        }
    }
}

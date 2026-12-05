// MomentEditorModelNav.swift：EditorModel 作用域拆分（键盘与跨块导航面）
// 上帝文件第二轮·纯搬移、行为等价；自
// MomentEditorModel.swift 迁出，核心状态留在原文件。
import Foundation
import SwiftUI
import UIKit
extension EditorModel {

    /// 方向键移选（Web 桥 moveSel：环绕）。
    func slashMoveSel(_ dir: Int) {
        let n = SlashCmds.rowCommands(slashQuery).count
        guard n > 0 else { return }
        slashSel = ((slashSel + dir) % n + n) % n
    }

    /// Home/End 跳首/尾（Web 桥 selEdge）。
    func slashSelEdge(last: Bool) {
        let n = SlashCmds.rowCommands(slashQuery).count
        guard n > 0 else { return }
        slashSel = last ? n - 1 : 0
    }

    /// 回车执行选中行（Web 桥 Enter 分支）：按
    /// slashSel 取行序命令走 applySlash 单路（link
    /// 在其内分流表单、行内命令在其内分流包裹）。
    func slashApplySelected() {
        let cmds = SlashCmds.rowCommands(slashQuery)
        guard !cmds.isEmpty else { return }
        let i = min(max(slashSel, 0), cmds.count - 1)
        applySlash(cmds[i].act)
    }

    // ── 跨块方向键导航（Web crossBlockArrow） ──────
    final class WeakTVBox {
        weak var tv: EditorTextView?
    }

    func registerTV(_ tv: EditorTextView, blockId: String) {
        let box = WeakTVBox()
        box.tv = tv
        tvRegistry[blockId] = box
    }

    func unregisterTV(_ tv: EditorTextView) {
        tvRegistry = tvRegistry.filter {
            $0.value.tv != nil && $0.value.tv !== tv
        }
    }

    /// 可见性为内部级：跨块选区二期扩展的几何量
    /// 测（MomentXSelBridge.swift 的 EditorModel
    /// 扩展）共用注册表/行盒/hit-test 三单点，不
    /// 另写一份（shiftListStart 跨文件共用先例）。
    func tvForBlock(_ id: String) -> EditorTextView? {
        tvRegistry[id]?.tv
    }

    /// 拾起收敛选区（0.9.49，Web pickup 的
    /// removeAllRanges 对应动作）：按压引擎与
    /// UITextView 选区长按现并行放开，文本块被拾起
    /// 的瞬间，本块文本视图可能已同步起了选区（放
    /// 大镜/选区柄）——拾起即清选区；本视图若因此
    /// 次长按持了焦点则一并辞焦（武装口径下本块不
    /// 是正在编辑的块，辞焦不伤编辑态）。返回是否
    /// 实际收敛（供行侧留痕）。非文本块无注册视图，
    /// 直接返回 false。
    func convergeSelectionOnPickup(blockId: String)
        -> Bool {
        guard let tv = tvForBlock(blockId) else {
            return false
        }
        var acted = false
        if tv.selectedTextRange != nil {
            tv.selectedTextRange = nil
            acted = true
        }
        if tv.isFirstResponder {
            // 游程视图分工（文本层原生化重构）：
            // 第一响应者会话可能属于同游程的他段
            // （正在编辑）——拾起他段只收敛选区、
            // 不辞焦（被拾起段自身从未持焦，块面
            // 辞焦的段域等价在此即不辞）。
            if !(tv.delegate is RunCoordinator) {
                tv.resignFirstResponder()
                acted = true
            }
        }
        return acted
    }

    /// 可编辑文本单元（Web 扁平链 .text-block,
    /// .callout-edit, .li-text 的 DOM 序）：顶层文本
    /// 块（isText 含 quote/callout）直入；列表递归
    /// itemStates + nestedList（父项先于其嵌套项）。
    struct NavUnit {
        var block: BlockState
        var listParent: BlockState?
    }

    func textUnits() -> [NavUnit] {
        var out: [NavUnit] = []
        func walkList(_ list: BlockState) {
            for item in list.itemStates {
                out.append(NavUnit(block: item,
                                   listParent: list))
                if let nested = item.nestedList {
                    walkList(nested)
                }
            }
        }
        for b in blocks {
            if b.isText {
                out.append(NavUnit(block: b, listParent: nil))
            } else if b.isList {
                walkList(b)
            }
        }
        return out
    }


    func resetArrowGoal() {
        arrowGoalX = nil
        arrowManual = false
    }

    /// 硬件键盘按键分发（EditorTextView.pressesBegan
    /// 钩调）：true = 已消费（默认处理不发生）。分
    /// 发序（Web keydown 口径）：斜杠面板开时 ↑↓/
    /// Enter/Home/End 归面板（Esc 不在此消费、归页
    /// 眉既有 Esc 链）；方向键无修饰、非组字、选区
    /// 折叠才进 crossBlockArrow；其余放行（非方向
    /// 键与 ←/→ 散目标列会话）。
    func handleKey(_ tv: EditorTextView, blockId: String,
                   press: UIPress) -> Bool {
        guard let key = press.key else { return false }
        let code = key.keyCode
        // F-09 一期跨块选区命令面（Web keydown 同序、
        // 置撤销拦截之前）：xsel 在位时 Cmd+A 重选全
        // 文、Cmd+C/X 走选区文本（剪贴板写在本面、
        // 模型层不碰）；Cmd+Z/Y 与其余 Cmd 组合先清
        // 选再放行（Web「Ctrl/Cmd 按下清 xsel」口径，
        // 撤销由下方 E2 支照常接管）。xsel 不在位时
        // Cmd+A 建立全文选区（源码态块内不触发，
        // Web !isSrcBlock 同口径）。
        if key.modifierFlags.contains(.command) {
            if xsel != nil {
                switch code {
                case .keyboardA:
                    selectAllXSel()
                    return true
                case .keyboardC:
                    if let t = xselClipboardText(),
                       !t.isEmpty {
                        UIPasteboard.general.string = t
                    }
                    return true
                case .keyboardX:
                    if let t = cutXSelText(), !t.isEmpty {
                        UIPasteboard.general.string = t
                    }
                    return true
                default:
                    clearXSel()
                }
            } else if code == .keyboardA,
                      !isXSelSourceBlock(blockId) {
                selectAllXSel()
                return true
            }
        }
        // E2/F-12 撤销快捷键单轨：Cmd+Z / Cmd+Shift+Z
        // / Cmd+Y 在此拦截消费（pressesBegan 不再上
        // 抛 super），与菜单、三指手势同走 undo()/
        // redo() 漏斗；正文视图 undoManager 已钉
        // nil（EditorTextView），系统撤销轨不介入、
        // 不双撤。
        if key.modifierFlags.contains(.command) {
            if code == .keyboardZ {
                if key.modifierFlags.contains(.shift) {
                    redo()
                } else {
                    undo()
                }
                return true
            }
            if code == .keyboardY {
                redo()
                return true
            }
        }
        if slashBlockId != nil {
            switch code {
            case .keyboardUpArrow:
                slashMoveSel(-1)
                return true
            case .keyboardDownArrow:
                slashMoveSel(1)
                return true
            case .keyboardReturnOrEnter, .keypadEnter:
                slashApplySelected()
                return true
            case .keyboardHome:
                slashSelEdge(last: false)
                return true
            case .keyboardEnd:
                slashSelEdge(last: true)
                return true
            default:
                break
            }
        }
        // F-09 一期：xsel 在位时的编辑键接管（Web
        // keydown xsel 支同序）——删除/回车/覆打/
        // Esc/无修饰方向收拢；组字中不消费（组字开
        // 始已收拢、marked 在位本面整体让路）。Shift
        // +方向 = 二期端点扩展（桥接层 xselExtend，
        // Web 同支）：接管成立即消费；未命中（焦点
        // 视图不可测）按 Web 未命中口径收拢到焦点
        // 端后放行原生块内扩展。其余功能键收拢后
        // 放行（Web else 支）。
        if xsel != nil, tv.markedTextRange == nil {
            let xmods = key.modifierFlags.intersection(
                [.shift, .alternate, .control, .command])
            switch code {
            case .keyboardDeleteOrBackspace,
                 .keyboardDeleteForward:
                if xmods.isEmpty {
                    resetArrowGoal()
                    replaceXSel(text: "", enter: false)
                    return true
                }
            case .keyboardReturnOrEnter, .keypadEnter:
                if xmods.isEmpty || xmods == [.shift] {
                    resetArrowGoal()
                    replaceXSel(text: "", enter: true)
                    return true
                }
            case .keyboardEscape:
                collapseXSel()
                return true
            case .keyboardLeftArrow, .keyboardUpArrow:
                if xmods.isEmpty {
                    collapseXSel(toOrderedStart: true)
                    return true
                }
                if xmods == [.shift] {
                    resetArrowGoal()
                    if xselExtend(
                        dir: code == .keyboardLeftArrow
                            ? .left : .up) {
                        return true
                    }
                    collapseXSel()
                    return false
                }
            case .keyboardRightArrow, .keyboardDownArrow:
                if xmods.isEmpty {
                    collapseXSel(toOrderedStart: false)
                    return true
                }
                if xmods == [.shift] {
                    resetArrowGoal()
                    if xselExtend(
                        dir: code == .keyboardRightArrow
                            ? .right : .down) {
                        return true
                    }
                    collapseXSel()
                    return false
                }
            default:
                break
            }
            let chars = key.characters
            if xmods.isEmpty || xmods == [.shift],
               chars.count == 1,
               chars.unicodeScalars.allSatisfy({
                   !CharacterSet.controlCharacters
                       .contains($0)
               }) {
                // 覆打：无命令/控制修饰的单字符键
                // （Web xk.length === 1 支）；控制字
                // 符（Tab 等）不入、落下方收拢放行。
                resetArrowGoal()
                replaceXSel(text: chars, enter: false)
                return true
            }
            collapseXSel()
            return false
        }
        // F-09 二期：无 xsel 时 Shift+方向的跨块步
        // 进接管（Web keydown 的 else-if 支同位）——
        // 端点源 = 本视图原生选区两端（活动端推定
        // 见 EditorTextView.noteXSelSelection）；
        // 桥接层判块内步进/非边缘行内移动不接管
        // （返回 false）→ 落下方 mods 守卫放行原生
        // 块内扩展。组字中不接管（Web 组字守卫同
        // 位）；Cmd/Ctrl/Alt 组合不入（上方命令面
        // 已各行其道）。
        if tv.markedTextRange == nil,
           key.modifierFlags.contains(.shift),
           key.modifierFlags.intersection(
               [.alternate, .control, .command]).isEmpty {
            let sr = tv.selectedRange
            let nat = (blockId: blockId, loc: sr.location,
                       len: sr.length,
                       focusAtEnd: tv.xselFocusAtEnd)
            switch code {
            case .keyboardLeftArrow:
                if xselExtend(dir: .left, native: nat) {
                    resetArrowGoal()
                    return true
                }
            case .keyboardRightArrow:
                if xselExtend(dir: .right, native: nat) {
                    resetArrowGoal()
                    return true
                }
            case .keyboardUpArrow:
                if xselExtend(dir: .up, native: nat) {
                    resetArrowGoal()
                    return true
                }
            case .keyboardDownArrow:
                if xselExtend(dir: .down, native: nat) {
                    resetArrowGoal()
                    return true
                }
            default:
                break
            }
        }
        // B-05 块末前向删除并块（硬件键盘 Delete，
        // 与段首退格对称）：无修饰、非组字、折叠光
        // 标落块末才接管；不在块末放行原生删下一
        // 字。斜杠面板在位不接管（其按键支已先行
        // 处理导航键，Delete 落到此处须让路）。
        if code == .keyboardDeleteForward,
           slashBlockId == nil,
           key.modifierFlags.intersection(
               [.shift, .alternate, .control, .command])
               .isEmpty,
           tv.markedTextRange == nil,
           tv.selectedRange.length == 0,
           tv.selectedRange.location
               == (tv.text as NSString).length {
            return mergeForwardFromKey(blockId: blockId)
        }
        let dir: String
        switch code {
        case .keyboardUpArrow: dir = "↑"
        case .keyboardDownArrow: dir = "↓"
        case .keyboardLeftArrow: dir = "←"
        case .keyboardRightArrow: dir = "→"
        default:
            resetArrowGoal()
            return false
        }
        if dir == "←" || dir == "→" { resetArrowGoal() }
        let mods = key.modifierFlags.intersection(
            [.shift, .alternate, .control, .command])
        guard mods.isEmpty else { return false }
        guard tv.markedTextRange == nil else { return false }
        guard tv.selectedRange.length == 0 else {
            return false
        }
        return crossBlockArrow(tv: tv, blockId: blockId,
                               dir: dir)
    }

    /// 跨块方向键（Web crossBlockArrow 逐支移植）：
    /// ←/→ 仅在块首/块尾跳相邻单元（首/尾）；↑↓ 按
    /// 视觉行量测——块内未跳跃过放行原生默认，跳跃
    /// 过或跨块按目标列窗口 X hit-test 相邻行、超
    /// 宽钳行尾。消费返回 true。
    func crossBlockArrow(tv: EditorTextView,
                         blockId: String, dir: String)
        -> Bool {
        let units = textUnits()
        guard let idx = units.firstIndex(where: {
            $0.block.id == blockId
        }) else { return false }
        let len = (tv.text as NSString).length
        let caret = tv.selectedRange.location
        switch dir {
        case "←":
            guard caret == 0, idx > 0 else { return false }
            return navFocus(units[idx - 1], offset: nil,
                            from: blockId, dir: dir)
        case "→":
            guard caret == len, idx < units.count - 1
            else { return false }
            return navFocus(units[idx + 1], offset: 0,
                            from: blockId, dir: dir)
        case "↑", "↓":
            let up = dir == "↑"
            let lines = lineBoxes(tv)
            guard let caretPos = tv.position(
                from: tv.beginningOfDocument, offset: caret)
            else { return false }
            let caretWin = tv.convert(
                tv.caretRect(for: caretPos), to: nil)
            if arrowGoalX == nil {
                arrowGoalX = caretWin.minX
            }
            let goalX = arrowGoalX ?? caretWin.minX
            // 当前视觉行（caretRect.minY 落行区间）。
            var li = lines.count - 1
            for (i, l) in lines.enumerated()
            where caretWin.minY >= l.rect.minY - 1
                && caretWin.minY < l.rect.maxY + 1 {
                li = i
                break
            }
            if lines.isEmpty { li = 0 }
            let inBlock = up ? li > 0 : li < lines.count - 1
            if inBlock {
                // 块内：未跳跃过放行原生默认移动。
                guard arrowManual else { return false }
                let target = lines[up ? li - 1 : li + 1]
                tv.selectedRange = NSRange(
                    location: hitOffset(tv: tv, line: target,
                                        xWindow: goalX),
                    length: 0)
                return true
            }
            // 跨块：相邻单元的目标行（↑ 取末行、↓ 取
            // 首行）按目标列 hit-test；无行量测（空
            // 块）退化 ↑ 末尾/↓ 首（Web setCaretEdge
            // 兜底的原生对应）。
            let nIdx = up ? idx - 1 : idx + 1
            guard nIdx >= 0, nIdx < units.count else {
                return false
            }
            let unit = units[nIdx]
            guard let tv2 = tvForBlock(unit.block.id) else {
                // 目标视图未注册（理论不可达：整页同
                // 帧渲染）：退 focusBlockId 块首落焦。
                // 落点旗同置块首（audit_full_20261129
                // A-4）：旧形态只写 focusBlockId，
                // focusCaretEnd 吃模型级残留值，落点
                // 随上次操作漂移、与本注不符。
                focusBlockId = unit.block.id
                focusCaretEnd = false
                DiagLog.shared.log(
                    .info,
                    "EDIT caret cross-block \(dir) from \(blockId)")
                return true
            }
            let lines2 = lineBoxes(tv2)
            var offset: Int
            if lines2.isEmpty {
                offset = up
                    ? (tv2.text as NSString).length : 0
            } else {
                let target = up ? lines2[lines2.count - 1]
                    : lines2[0]
                offset = hitOffset(tv: tv2, line: target,
                                   xWindow: goalX)
            }
            arrowManual = true
            return navFocus(unit, offset: offset,
                            tv: tv2, from: blockId, dir: dir)
        default:
            return false
        }
    }

    /// 跨块落焦兑现：目标视图同步成第一响应者 + 定
    /// 选区（offset nil = 文本末尾），记 Diag（Web
    /// dispatch caretMove 同式）。可见性内部级：
    /// 游程边缘方向键（RunCoordinator.runEdge-
    /// Arrow）共用本落焦单点（目标偏移按目标视图
    /// 文本坐标计，游程视图同口径），不另写一份。
    func navFocus(_ unit: NavUnit, offset: Int?,
                          tv known: EditorTextView? = nil,
                          from: String, dir: String) -> Bool {
        guard let tv2 = known ?? tvForBlock(unit.block.id)
        else {
            // 未注册兜底（A-4）：落点旗按本函数口径
            // 显式置（offset nil = 文末、非 nil = 块
            // 首近似）——旧形态不写 focusCaretEnd，
            // 落点吃模型级残留旗随上次操作漂移。
            focusBlockId = unit.block.id
            focusCaretEnd = offset == nil
            DiagLog.shared.log(
                .info,
                "EDIT caret cross-block \(dir) from \(from)")
            return true
        }
        let len = (tv2.text as NSString).length
        let off = min(max(offset ?? len, 0), len)
        // 落焦投递（fix_editor_tap_session 机制
        // 替换后形态）：目标恒就绪（可选性恒
        // 开、无门可开），意图先行 + 直投。意
        // 图退役口径：投递成功不清 focusBlockId
        // （回 true 不证会话建立、意图须存活至
        // begin，退役单点在 Coordinator.did-
        // BeginEditing；旧「成功即经撤销单点清
        // 意图」已删）。只清落点副产物（防已持
        // 焦落点支以陈旧落点覆盖本处选区）；投
        // 递未成或受理未接合时意图留账、由认领
        // 单点后续轮兜底（其 isFirstResponder
        // 守卫防二次投递已持焦视图）。沿革：
        // SEL238 时代此处曾同步开选区门（apply-
        // SelGate），门退役后该调用整段删除。
        focusBlockId = unit.block.id
        if tv2.becomeFirstResponder() {
            pendingCaretOffset = nil
            pendingSelectionLength = 0
            tv2.selectedRange = NSRange(
                location: off, length: 0)
        }
        if dir == "↑" || dir == "↓" { arrowManual = true }
        DiagLog.shared.log(
            .info,
            "EDIT caret cross-block \(dir) from \(from)")
        return true
    }

    /// 视觉行盒（TextKit 2 行片段量测，坐标统一到
    /// 窗口系与 caretRect 同口径）：片段帧 + 行
    /// typographicBounds + 容器内距。可见性内部
    /// 级（跨文件共用，见 tvForBlock 注）。
    struct LineBox {
        var range: NSRange
        var rect: CGRect
    }

    func lineBoxes(_ tv: EditorTextView)
        -> [LineBox] {
        guard let lm = tv.textLayoutManager else { return [] }
        lm.ensureLayout(for: lm.documentRange)
        var out: [LineBox] = []
        let docStart = lm.documentRange.location
        lm.enumerateTextLayoutFragments(
            from: docStart, options: [.ensuresLayout]
        ) { frag in
            let fragStart = lm.offset(
                from: docStart, to: frag.rangeInElement.location)
            for line in frag.textLineFragments {
                var r = line.typographicBounds
                r.origin.x += frag.layoutFragmentFrame.origin.x
                    + tv.textContainerInset.left
                r.origin.y += frag.layoutFragmentFrame.origin.y
                    + tv.textContainerInset.top
                let win = tv.convert(r, to: nil)
                out.append(LineBox(
                    range: NSRange(
                        location: fragStart
                            + line.characterRange.location,
                        length: line.characterRange.length),
                    rect: win))
            }
            return true
        }
        return out
    }

    /// 行内目标列 hit-test（Web caretRangeFromPoint
    /// 的原生等价）：逐偏移取 caretRect 窗口 X、取
    /// 最近者；X 超行尾钳到行末偏移。
    func hitOffset(tv: EditorTextView, line: LineBox,
                   xWindow: CGFloat) -> Int {
        let len = (tv.text as NSString).length
        let start = line.range.location
        let end = min(line.range.location
            + line.range.length, len)
        guard end > start else { return start }
        var best = start
        var bestD = CGFloat.greatestFiniteMagnitude
        for off in start...end {
            guard let pos = tv.position(
                from: tv.beginningOfDocument, offset: off)
            else { continue }
            let x = tv.convert(tv.caretRect(for: pos),
                               to: nil).minX
            let d = abs(x - xWindow)
            if d < bestD {
                bestD = d
                best = off
            }
        }
        return best
    }

}

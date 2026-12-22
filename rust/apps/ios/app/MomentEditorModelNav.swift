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

    /// 可见性为内部级：游程协调器与导航面共用
    /// 注册表/行盒/hit-test 三单点，不另写一份
    /// （shiftListStart 跨文件共用先例）。
    func tvForBlock(_ id: String) -> EditorTextView? {
        tvRegistry[id]?.tv
    }

    final class WeakCarrierBox {
        weak var tv: MdCarrierTextView?
    }

    /// MD 预览承载注册（全选方案 A）：make/
    /// update 同点调用，编辑器变更时旧册由
    /// 承载侧先注销再入新册；注册即按当前
    /// 全篇态对齐绘制（滚动中新承载入册即
    /// 全蓝，不等下一次 sync）。
    func registerMdCarrier(_ tv: MdCarrierTextView) {
        let isNew = mdCarrierRegistry[
            ObjectIdentifier(tv)]?.tv !== tv
        let box = WeakCarrierBox()
        box.tv = tv
        mdCarrierRegistry[ObjectIdentifier(tv)] = box
        // 新入册或全篇态才对齐绘制；已入册
        // 非全篇态不碰选区（update 每拍注册
        // 不得塌缩承载局部选区）。
        if isNew || docSelectAll {
            tv.applyDocSelectAll(docSelectAll)
        }
    }

    func unregisterMdCarrier(_ tv: MdCarrierTextView) {
        mdCarrierRegistry.removeValue(
            forKey: ObjectIdentifier(tv))
    }

    /// 承载绘制快照（景判读面）：活承载的
    /// 可选性/选区长/文本长/基态交互逐项，
    /// 景锁行为不锁注册表内部形。
    func mdCarrierSnapshot()
        -> [(selectable: Bool, selLen: Int,
             textLen: Int, baseInteractive: Bool)] {
        mdCarrierRegistry.values.compactMap { box in
            guard let tv = box.tv else { return nil }
            return (tv.isSelectable,
                    tv.selectedRange.length,
                    tv.textStorage.length,
                    tv.baseInteractive)
        }
    }

    /// 焦点会话开始单点（件 3a）：新会话的
    /// editingBlockId 置位必经本点（置位 + 起点
    /// 盖戳同拍）——写点 = 两协调器 textViewDid-
    /// BeginEditing、MD 双态回编辑入口、斜杠锻
    /// 造落点；会话内光标迁移的 editingBlockId
    /// 写点（RunCoordinator 选区跟踪）不经本点、
    /// 不动戳（其语义是会话延续、非开启）。
    func noteFocusSessionBegan(_ blockId: String) {
        editingBlockId = blockId
        focusSessionBeganAt
            = CFAbsoluteTimeGetCurrent()
    }

    /// 结构落点会话迁移单点（fix_plain_text_
    /// enter_sync，用户 2026-12-10 新建首行
    /// 回车二行回车组字/直打异常）：split/
    /// headingEnter/insertLines/exitListItem
    /// 只置 focusBlockId 意图、editingBlockId
    /// 滞留源段——程序化落点不触发选区回调，
    /// 会话不随落点迁移，后续组字平移/缺账
    /// 同步按陈旧 editingBlockId 认错段。
    /// 落点同拍迁移会话（不动会话起点戳：
    /// 会话延续非开启，与选区跟踪写点同义）；
    /// from 非 nil 时仅源段正是编辑段才迁
    /// （结构 op 不劫持他段会话），deliver-
    /// FocusCaret 落点面 from=nil 无条件随
    /// 光标收敛。决策行 EDIT session land。
    func landEditingSession(
        from: String? = nil, to blockId: String,
        via: String
    ) {
        if let from, editingBlockId != from {
            return
        }
        guard editingBlockId != blockId else {
            return
        }
        // 提交边界物化（F2-1）：会话转移即提交，
        // 源段含原子+字面先物化（拆块/落点/选区
        // 转移统一承接）；他段落点按块身份锚还
        // 原，源段长度变化不扰。
        if let prevId = editingBlockId,
           let prevBlock = blocks.first(
               where: { $0.id == prevId }) {
            commitMaterializeMixSegment(
                prevBlock, via: "transfer")
        }
        let prev = editingBlockId ?? "nil"
        editingBlockId = blockId
        DiagLog.shared.log(.info,
            "EDIT session land \(blockId) "
            + "from=\(prev) via=\(via) src=editor-session")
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
    /// pressStart（件 3a）：引擎按压认领时刻——
    /// 桥/驱动面直调拾起时为 nil（无按压事实、
    /// 走旧行为）。游程面的辞焦豁免以会话起点戳
    /// 分诊（见 isFirstResponder 支）。
    func convergeSelectionOnPickup(
        blockId: String,
        pressStart: CFAbsoluteTime? = nil) -> Bool {
        guard let tv = tvForBlock(blockId) else {
            return false
        }
        var acted = false
        if tv.selectedTextRange != nil {
            tv.selectedTextRange = nil
            acted = true
        }
        if tv.isFirstResponder {
            if tv.delegate is RunCoordinator {
                // 游程视图分工（文本层原生化重
                // 构）：第一响应者会话可能属于同
                // 游程的他段（正在编辑）——拾起
                // 他段只收敛选区、不辞焦（被拾起
                // 段自身从未持焦，块面辞焦的段域
                // 等价在此即不辞）。
                // 豁免的例外（件 3a，用户 0.9.122
                // 判读「长按拾起弹键盘」）：键盘
                // 收起态长按正文段，按压自身令游
                // 程视图落焦开会话（textViewDid-
                // BeginEditing 同拍盖戳）——会话
                // 起点 ≥ 按压认领时刻且会话块 ==
                // 被拾起块时，该会话由本次按压开
                // 启、非先存编辑，拾起即辞焦收键
                // 盘；落点不恢复（无先存会话可
                // 恢复、自创会话随拾起消亡）。
                if let ps = pressStart,
                   editingBlockId == blockId,
                   focusSessionBeganAt >= ps {
                    tv.resignFirstResponder()
                    acted = true
                    DiagLog.shared.log(.trace,
                        "DRAG converge kb-suppress "
                        + "id=\(blockId)")
                }
            } else {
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
    /// 发序（Web keydown 口径，md-session.js：组字
    /// 守卫最先、斜杠支在 meta 支之前）：斜杠面板
    /// 开且非组字时 ↑↓/Enter/Home/End 归面板（含
    /// Cmd 同按，Web 斜杠支不查修饰键；Esc 不在此
    /// 消费、归页眉既有 Esc 链）；组字期回车/↑↓归
    /// 输入法（提交组字/选候选），不执行斜杠；其
    /// 后 Cmd 撤销单轨（组字期吞键不撤，见下）；
    /// 方向键无修饰、非组字、选区折叠才进
    /// crossBlockArrow；其余放行（非方向键与
    /// ←/→ 散目标列会话）。
    func handleKey(_ tv: EditorTextView, blockId: String,
                   press: UIPress) -> Bool {
        guard let key = press.key else { return false }
        let code = key.keyCode
        if slashBlockId != nil,
           tv.markedTextRange == nil {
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
        // E2/F-12 撤销快捷键单轨：Cmd+Z / Cmd+Shift+Z
        // / Cmd+Y 在此拦截消费（pressesBegan 不再上
        // 抛 super），与菜单、三指手势同走 undo()/
        // redo() 漏斗；系统撤销轨只经转发
        // undoManager 达同一漏斗、不双撤。组字期
        // 守卫（Web meta 支 !composing 同口径）：不
        // 撤且吞键消费——放行 super 会经转发
        // undoManager 绕守卫达漏斗，守卫即虚设。
        if key.modifierFlags.contains(.command) {
            if code == .keyboardZ
                || code == .keyboardY {
                guard tv.markedTextRange == nil
                else { return true }
                if code == .keyboardY
                    || key.modifierFlags
                        .contains(.shift) {
                    redo()
                } else {
                    undo()
                }
                return true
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
            // 当前视觉行（caretLineIndex 单点认
            // midY，空段展开光标不误认上一行）。
            let li = caretLineIndex(
                lines: lines, caretWin: caretWin,
                dir: dir)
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
                // 目标视图未注册：md 预览段恒走本支
                // （预览面无文本视图注册，线 P 异常1
                // iOS 面）——预览段在导航序列内不跳
                // 段，落焦意图激活回源码。落点旗按
                // 方向置（↑ 段尾、↓ 段首，行边缘落
                // 点）：旧恒 false 使 ↑ 入预览段落源
                // 码段首（错行）；audit_full_20261129
                // A-4 残留旗教训同守（显式置旗）。
                // 目标列精确映射待预览承载命中面暴
                // 露给导航（点按映射单点在预览面
                // 内），登记遗留不冒充。
                focusBlockId = unit.block.id
                focusCaretEnd = up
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

    /// 光标所在视觉行序单点（游程边缘/块面跨
    /// 块方向键共用，体检线3 A2）：认光标矩形
    /// 中心 midY 落行区间，不认 minY——空段光
    /// 标被展开至 36pt 并居中于钳制 10pt 行
    /// （TextView caretRect），minY 上移约 13pt
    /// 落入上一行行盒：空段为游程末段时 ↓ 误判
    /// 倒数第二行、非边缘放行原生永不跨块；空
    /// 段为首段时 ↑ 无行命中退化末行同样不跨。
    /// midY 恒落光标所在行（展开居中、非空段
    /// 原生光标与行盒同心）。无命中退化：midY
    /// 在首行之上取 0、末行之下取末行（不旧退
    /// 化恒末行）。决策记行：li/n/midY 一行可
    /// 判边缘判定断在哪段。
    func caretLineIndex(lines: [LineBox],
                        caretWin: CGRect,
                        dir: String) -> Int {
        guard !lines.isEmpty else { return 0 }
        let midY = caretWin.midY
        var li = midY < lines[0].rect.minY
            ? 0 : lines.count - 1
        for (i, l) in lines.enumerated()
        where midY >= l.rect.minY - 1
            && midY < l.rect.maxY + 1 {
            li = i
            break
        }
        DiagLog.shared.log(.trace,
            "EDIT caret line dir=\(dir) "
            + "li=\(li) n=\(lines.count) "
            + "midY=\(Int(midY)) "
            + "caretH=\(Int(caretWin.height))")
        return li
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
    /// 的原生等价）：逐簇界偏移取 caretRect 窗口
    /// X、取最近者；X 超行尾钳到行末偏移。候选
    /// 只迭代簇界（线 X 项3：旧逐 UTF-16 偏移
    /// 迭代、候选可落代理对/ZWJ 簇中间，落点
    /// 再由系统钳制不可控）。
    func hitOffset(tv: EditorTextView, line: LineBox,
                   xWindow: CGFloat) -> Int {
        let len = (tv.text as NSString).length
        let start = line.range.location
        let end = min(line.range.location
            + line.range.length, len)
        guard end > start else { return start }
        var best = start
        var bestD = CGFloat.greatestFiniteMagnitude
        let candidates = ScalarGrapheme
            .utf16Boundaries(tv.text)
            .filter { $0 >= start && $0 <= end }
        for off in candidates {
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

// ── I1 编辑会话显式化（refactor_i1_ios_session）──
/// 斜杠会话值类型：面板存亡（blockId）、查询与
/// 选中、浏览位、token/选区快照、面板锚收为一
/// 值——旧形态为 EditorModel 上 12 个散字段，失效
/// 写点散在 7 文件各自置 nil、浏览位漏清即残留。
/// 现失效只经 invalidateSlashSession 单点；字段
/// 语义与旧散字段逐项等价（关闭后末值保留）。
struct SlashSession {
    var blockId: String?
    var query = ""
    var sel = 0
    var browse = false
    var tokenStart = 0
    var tokenLen = 0
    var selStart = 0
    var selLen = 0
    // 执行体真实套用区间（F2-6）：行内套用落定
    // 后由执行体回写（物化剥定界/前缀位移已含
    // 在内），选区入口回投只读本面、不再按规格
    // sourcePrefix 推算错移；-1 = 本次未回写。
    var appliedStart = -1
    var appliedLen = 0
    var anchorX: CGFloat = 0
    var anchorTopY: CGFloat = 0
    var anchorBottomY: CGFloat = 0
    var anchorBlockId: String?
    /// 面板在场判据（消费面原读 slashBlockId != nil
    /// 同义，新代码优先本名）。
    var isOpen: Bool { blockId != nil }
}

/// MD 双态会话派生（I1 宿主稳定化）：段落的
/// editing/preview/source/na 四态单点派生——旧
/// 形态 BlockRow.mdBranch 与 RunRow.branchOf 各
/// 写一份同式、isMdEditing/isMdPreview 另两式，
/// 四面靠注释对齐。现四面共读本派生，判据分叉
/// 构造上不可能；mdKind 求值仍在末位（短路序与
/// 缓存副作用同旧）。
enum MdSessionState: String {
    case na, editing, preview, source
}

extension EditorModel {
    /// 斜杠会话失效单点：关面板 + 浏览位同清 +
    /// 决策记行（事件→去向）。ifBlock 在位时仅当
    /// 会话属该块才失效（updateSlash 守卫口径）；
    /// 已关闭时为无操作不记行（防流水噪音）。
    func invalidateSlashSession(
        reason: String, ifBlock: String? = nil
    ) {
        guard let bid = slashSession.blockId,
              ifBlock == nil || ifBlock == bid
        else { return }
        slashSession.blockId = nil
        slashSession.browse = false
        DiagLog.shared.log(.trace,
            "SLASH close id=\(bid) via=\(reason)")
    }

    /// 浏览快照刷新单点（线X项1）：浏览面板在
    /// 位时同块打字/移光标/改选区，快照（零长
    /// token 落选区尾、选区起长）随活选区刷新
    /// ——旧形态同块只更新锚不刷快照，执行落
    /// 开面板时旧位。换算与 updateSlash 尾段
    /// 同式（UTF16→字符）；快照真变化才记
    /// trace，同值零噪音。
    func refreshBrowseSnapshot(
        block: BlockState, selUTF16: NSRange) {
        let ns = block.text as NSString
        let start16 = min(selUTF16.location,
                          ns.length)
        let end16 = min(selUTF16.location
            + selUTF16.length, ns.length)
        let selStart = ns.substring(
            to: start16).count
        let caret = ns.substring(to: end16).count
        applyBrowseSnapshot(block: block,
                            selStart: selStart,
                            selLen: caret - selStart)
    }

    /// 浏览快照落值单点（字符口径）：refresh
    /// 与 applySlash 活选区兜底共用，变化判读
    /// 与 Diag 记行只在此处。
    func applyBrowseSnapshot(
        block: BlockState, selStart: Int,
        selLen: Int) {
        let tokenStart = selStart + selLen
        guard slashTokenStart != tokenStart
                || slashTokenLen != 0
                || slashSelStart != selStart
                || slashSelLen != selLen
        else { return }
        slashTokenStart = tokenStart
        slashTokenLen = 0
        slashSelStart = selStart
        slashSelLen = selLen
        DiagLog.shared.log(.trace,
            "EDIT slash browse refresh "
            + "\(block.id) tok=\(tokenStart) "
            + "sel=\(selStart)+\(selLen)")
    }

    /// 浏览执行前活选区兜底（线X项1）：
    /// applySlash 浏览时现取 liveTextSelection
    /// ——块不符（焦点已移、面板残留）整关不
    /// 执行，相符刷新快照再执行；非浏览恒放
    /// 行。回 false = 已失效、调用方停执行。
    func browseLiveRefreshOrClose() -> Bool {
        guard slashBrowse else { return true }
        guard let sel = liveTextSelection(),
              sel.block.id == slashBlockId
        else {
            invalidateSlashSession(
                reason: "browseLiveMismatch")
            return false
        }
        applyBrowseSnapshot(block: sel.block,
                            selStart: sel.start,
                            selLen: sel.len)
        return true
    }

    /// MD 双态单点派生（见 MdSessionState 注）。
    func mdSessionState(
        for block: BlockState) -> MdSessionState {
        guard block.type == "paragraph" else {
            return .na
        }
        if editingBlockId == block.id
            || focusBlockId == block.id {
            return .editing
        }
        return mdKind(for: block) != "none"
            ? .preview : .source
    }

    /// 行面 branch 读数（旧 mdBranch/branchOf 同式
    /// 的字符串面，驱动状态与迁移记行消费）。
    func mdBranch(for block: BlockState) -> String {
        mdSessionState(for: block).rawValue
    }

    /// 聚焦认领耗尽收口单点（I1，beginMdEdit 认领
    /// 失败收口）：两消费面（块面/游程面
    /// consumeFocusRequest）有界重试耗尽时同调本
    /// 点。旧形态只清 focusBlockId——beginMdEdit
    /// 已先置 editingBlockId 盖会话戳，认领永不到
    /// 达时 editing 悬空、段落滞留源码态且键盘不
    /// 起（会话无见证者）。现：清聚焦请求与落点
    /// 副产物；editing 属本块且无活视图持焦时同
    /// 清并物化尾随段（与 commitMdEdit 收口同
    /// 形），决策全程记行可读断点。活视图持焦
    /// （他面已建立会话）时不动 editing。
    func focusClaimExhausted(
        blockId: String, via: String) {
        let held = tvForBlock(blockId)?
            .isFirstResponder == true
        if focusBlockId == blockId {
            focusBlockId = nil
        }
        pendingCaretOffset = nil
        pendingSelectionLength = 0
        var clearedEditing = false
        if editingBlockId == blockId, !held {
            editingBlockId = nil
            clearedEditing = true
            materializeMdTrails()
        }
        DiagLog.shared.log(.warn,
            "EDIT focus claim exhausted \(blockId) "
            + "via=\(via) held=\(held ? 1 : 0) "
            + "editingCleared=\(clearedEditing ? 1 : 0)" + " src=editor-focus")
    }
    /// 双栏开关（Web toggle_twopane 口径）：翻转模式、
    /// 写用户级默认、按当前分界把 layout 重写为带新
    /// mode 的名单落库（切 flow 也写锚）。
    func toggleTwoPane() {
        pushHistory()
        let b = columnBoundaryIndex
        twoPaneIndependent.toggle()
        UserDefaults.standard.set(
            twoPaneIndependent,
            forKey: "editorIndependentScroll")
        let ids = blocks.map { $0.id }
        let bb = min(b, ids.count)
        layout = ["version": 1,
                  "mode": twoPaneIndependent
                      ? "independent" : "flow",
                  "left": Array(ids[..<bb]),
                  "right": Array(ids[bb...])]
        scheduleSave()
        DiagLog.shared.log(.trace,
            "EDIT twoPane toggled -> "
            + (twoPaneIndependent ? "independent" : "flow"))
    }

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

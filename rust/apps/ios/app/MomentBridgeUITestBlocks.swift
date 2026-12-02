// ── 桥内 UI 自检驱动 · 块矩阵与撤销重做场景族 ──
// 自 MomentBridgeUITest.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。

import Foundation
import SwiftUI
import UIKit

// ── EDT-16/17 块矩阵：block_type_matrix ──
// 全块型在位（类型序对模板）+ 帧落定（块顶序
// 单调）+ 待办勾选两轮落盘回读（toggleTodo-
// Checked 具名入口）+ 未知块再保存保真 + 转换
// 清字段（E3 落码后语义：转出待办清 checked、
// 转出标题清 level；E3 未落前本步预期红，依
// 赖见 impl_uitest_u4a.md）。

enum UITestScenarioBlockMatrix {

    static func notesBlocks(
        _ ctx: UITestRunContext
    ) -> [[String: Any]] {
        switch BridgeReadTools.notesGet(
            ["id": ctx.fixtureId],
            library: ctx.library) {
        case .success(let p):
            return p["blocks"]
                as? [[String: Any]] ?? []
        case .failure:
            return []
        }
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            // 在位 + 帧落定。
            UITestStep(
                kind: "assert",
                label: "all types in place") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                    .seatedEditor(ctx) else {
                    out.ok = false
                    out.note = "no seated "
                        + "fixture editor"
                    done(out)
                    return
                }
                let want = ctx.store["blockTypes"]
                    as? [String] ?? []
                let got = ed.blocks.map { $0.type }
                out.assertions.append(UITestShared.a(
                    "types_match_template",
                    got == want,
                    want.joined(separator: ","),
                    got.joined(separator: ",")))
                // 帧落定：编辑器宽两测一致后，
                // 块顶 frameMinY 随序不递减且末
                // 块低于首块（布局已真实发生）。
                let view = ctx.surface(
                    "editor.view")
                ctx.waitLayout(
                    probe: {
                        view?.frameInWindow()
                            .map {
                                Double($0.width)
                            }
                    },
                    timeoutMs: 5000) { lok, _ in
                    out.assertions.append(
                        UITestShared.a(
                            "layout_settled", lok,
                            "two reads within "
                                + "0.5pt",
                            lok ? "settled"
                                : "unstable"))
                    let ys = ed.blocks.map {
                        $0.frameMinY
                    }
                    let mono = zip(ys, ys.dropFirst())
                        .allSatisfy { $0 <= $1 }
                    out.assertions.append(
                        UITestShared.a(
                            "frames_ordered",
                            mono
                                && (ys.last ?? 0)
                                    > (ys.first
                                        ?? 0),
                            "non-decreasing, "
                                + "last > first",
                            ys.map { "\(Int($0))" }
                                .joined(
                                    separator: ",")))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 待办勾选两轮（EDT-16）：入口切换
            // → saveNow → 回读 checked；再切回。
            UITestStep(
                kind: "invoke",
                label: "todo toggle persists") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let tid = (ctx.store[
                        "blockIdByType"]
                        as? [String: String])?[
                            "todo"],
                      let todo = ed.blocks.first(
                        where: { $0.id == tid })
                else {
                    out.ok = false
                    out.note = "todo fixture "
                        + "missing"
                    done(out)
                    return
                }
                ed.toggleTodoChecked(todo)
                out.assertions.append(UITestShared.a(
                    "checked_on_in_model",
                    todo.checked,
                    "true", "\(todo.checked)"))
                ed.saveNow()
                let on = notesBlocks(ctx).first {
                    ($0["id"] as? String) == tid
                }
                out.assertions.append(UITestShared.a(
                    "checked_on_readback",
                    (on?["checked"] as? Bool)
                        == true,
                    "true",
                    "\(String(describing: on?["checked"]))"))
                ed.toggleTodoChecked(todo)
                ed.saveNow()
                let off = notesBlocks(ctx).first {
                    ($0["id"] as? String) == tid
                }
                out.assertions.append(UITestShared.a(
                    "checked_off_readback",
                    (off?["checked"] as? Bool)
                        == false,
                    "false",
                    "\(String(describing: off?["checked"]))"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            // 未知块保真（EDT-17）：saveNow 后
            // 回读类型仍在、模型正文未吞。
            UITestStep(
                kind: "assert",
                label: "unknown block preserved") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let uid = (ctx.store[
                        "blockIdByType"]
                        as? [String: String])?[
                            "futureWidget"],
                      let unk = ed.blocks.first(
                        where: { $0.id == uid })
                else {
                    out.ok = false
                    out.note = "unknown fixture "
                        + "missing"
                    done(out)
                    return
                }
                ed.saveNow()
                let rb = notesBlocks(ctx).first {
                    ($0["id"] as? String) == uid
                }
                out.assertions.append(UITestShared.a(
                    "unknown_type_readback",
                    (rb?["type"] as? String)
                        == "futureWidget",
                    "futureWidget",
                    (rb?["type"] as? String)
                        ?? "none"))
                out.assertions.append(UITestShared.a(
                    "unknown_text_kept",
                    unk.text == "自检未知块正文",
                    "自检未知块正文", unk.text))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            // 转换清字段（E3 语义）：已勾待办转
            // 段落 → node 无 checked 残留；标题
            // 转段落 → 无 level 残留；段落转待
            // 办 → checked=false 在位。
            UITestStep(
                kind: "invoke",
                label: "conversion clears fields") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let byType = ctx.store[
                        "blockIdByType"]
                        as? [String: String],
                      let tid = byType["todo"],
                      let todo = ed.blocks.first(
                        where: { $0.id == tid }),
                      let hid = byType["heading"],
                      let head = ed.blocks.first(
                        where: { $0.id == hid })
                else {
                    out.ok = false
                    out.note = "matrix fixture "
                        + "missing"
                    done(out)
                    return
                }
                if !todo.checked {
                    ed.toggleTodoChecked(todo)
                }
                ed.setBlockType(todo,
                                type: "paragraph")
                let todoAttrs = todo.node["attrs"]
                    as? [String: Any] ?? [:]
                out.assertions.append(UITestShared.a(
                    "todo_out_clears_checked",
                    todoAttrs["checked"] == nil,
                    "checked absent",
                    "\(String(describing: todoAttrs["checked"]))"))
                ed.setBlockType(head,
                                type: "paragraph")
                let headAttrs = head.node["attrs"]
                    as? [String: Any] ?? [:]
                out.assertions.append(UITestShared.a(
                    "heading_out_clears_level",
                    headAttrs["level"] == nil,
                    "level absent",
                    "\(String(describing: headAttrs["level"]))"))
                ed.setBlockType(todo,
                                type: "todo")
                let backAttrs = todo.node["attrs"]
                    as? [String: Any] ?? [:]
                out.assertions.append(UITestShared.a(
                    "todo_in_checked_false",
                    (backAttrs["checked"]
                        as? Bool) == false
                        && todo.checked == false,
                    "checked=false",
                    "\(String(describing: backAttrs["checked"]))"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            UITestShared.closeStep(),
        ]
    }
}

// ── EDT-14 撤销/重做回路（U4b）：undo_redo_roundtrip ──
// 被测面 = E2 撤销漏斗（EditorModel.undo()/redo()
// + UndoHistoryCore，impl_editor_undo_e2.md）：
// 爆发合并（600ms 窗内连续键入一撤整段）、幻影
// 免疫（焦点事件不记账——无变更会话零压栈、
// 重做尾存活，refactor_undo_history_core 改
// 判：会话锚 + 历史屏障整组退役，旧形态一轮
// 为压同 key 锚 + 去重消费、二轮为屏障整跳
// 记录；两轮都在记录侧留了生产污染面，本轮
// 改判为焦点面根本不进历史——会话返回点由
// 首键馈入的变更前快照给出）、选区恢复
// （Diag focus= 回读串 + 焦点真落回）、新编辑
// 清重做尾、100 上限钳制、漏斗单消费（一次调
// 用恰一步）、视图同步（委托链直调键入 →
// 漏斗撤销 → 持焦视图即时回退 + 光标恢复 +
// 续打回车不丢字，fix_undo_redo_apply 立、
// fix_undo_view_sync_step7 量法更正：insert-
// Text 绕过 shouldChange、非键盘路径等价
// 物）。喂入与真实链同构：键入经 noteText-
// WillChange 检查点（shouldChangeTextIn 普通
// 文本放行点的同一馈入口）+ didChange 的模型
// 侧同步（text/runs 重建 + updateSlash）；会
// 话开始经焦点请求面（focusBlockId/pending*
// 投递 → 真实 textViewDidBeginEditing——该面
// 现零历史副作用，幻影步以此为据改判）。
// Cmd+Z 的物理投递不在证据面；三指手势由
// 编辑器滚动视图级 UndoSwipeEngine 单主投
// 递（fix_undo_view_sync_step7：系统编辑手
// 势面真机从未达 undoManager 转发面、已关
// 闭退场；摇一摇/菜单撤销项仍经 Engine-
// UndoManager 转发），其物理识别为装机终判
// 面（接线由构建期 [125] 锁、判读 = Diag 路
// 线行 + 余栈变化对账）。

enum UITestScenarioUndoRedo {

    // ── 同构喂入面 ──

    /// 按 id 现取块（撤销/重做整表换实例，旧引用
    /// 读到的是换前对象——每步现取）。
    static func block(
        _ ed: EditorModel, _ id: String
    ) -> BlockState? {
        ed.blocks.first { $0.id == id }
    }

    /// 焦点请求（应用自身在拆/并/撤销恢复后用的
    /// 同一面）：置 pending 两值后以 focusBlockId
    /// 收口，等真实 didBeginEditing 置 editing-
    /// BlockId（两轮一致才算落定）。
    static func requestFocus(
        _ ctx: UITestRunContext, _ ed: EditorModel,
        blockId: String, caret: Int, selLen: Int,
        done: @escaping (Bool) -> Void) {
        ed.pendingCaretOffset = caret
        ed.pendingSelectionLength = selLen
        ed.focusBlockId = blockId
        var streak = 0
        ctx.poll(timeoutMs: 5000) {
            if ed.editingBlockId == blockId {
                streak += 1
            } else {
                streak = 0
            }
            return streak >= 2
        } done: { ok in done(ok) }
    }

    /// 辞焦（完成路径 finishEditing 的同一体：向
    /// 响应链发 resignFirstResponder），等
    /// editingBlockId 清空（两轮一致）。
    static func resignFocus(
        _ ctx: UITestRunContext, _ ed: EditorModel,
        done: @escaping (Bool) -> Void) {
        UIApplication.shared.sendAction(
            #selector(
                UIResponder.resignFirstResponder),
            to: nil, from: nil, for: nil)
        var streak = 0
        ctx.poll(timeoutMs: 5000) {
            if ed.editingBlockId == nil {
                streak += 1
            } else {
                streak = 0
            }
            return streak >= 2
        } done: { ok in done(ok) }
    }

    /// 键入一键（普通文本放行点同构）：变更前经
    /// 检查点馈入（range 为变更前文本内的替换范
    /// 围、UTF-16 口径，与 feedUndoCheckpoint 的
    /// 传参同式），再按 didChange 的模型侧效果
    /// 同步 text/runs 并跟随 updateSlash。
    static func typeReplace(
        _ ed: EditorModel, _ block: BlockState,
        range: NSRange, _ replacement: String) {
        ed.noteTextWillChange(
            blockId: block.id, text: block.text,
            range: range, replacement: replacement)
        let newText = (block.text as NSString)
            .replacingCharacters(
                in: range, with: replacement)
        block.text = newText
        block.runs = BlockState.runsFrom(
            children: [["text": newText]])
        ed.updateSlash(
            for: block,
            selUTF16: NSRange(
                location: range.location
                    + (replacement as NSString).length,
                length: 0),
            caretX: nil)
    }

    /// 末尾追加一键（range = 文末零长）。
    static func typeAppend(
        _ ed: EditorModel, _ block: BlockState,
        _ ch: String) {
        typeReplace(
            ed, block,
            range: NSRange(
                location: (block.text as NSString)
                    .length,
                length: 0),
            ch)
    }

    /// 真实委托链键入（fix_undo_view_sync_
    /// step7 量法更正）：UITextView.insertText
    /// 直写文本存储——didChange 照常触发、模型
    /// 照常入字，却绕过 shouldChangeTextIn（真
    /// 机计数器实证：0.9.76 场景步 7 庚入模而
    /// 检查点馈入零发生〔merged/dedup/深度全
    /// 不动〕、撤销弹的是更早的旧条目、视图回
    /// 退过一格）。真机键盘路径 = shouldChange
    /// （检查点馈入/结构分流）→ 放行才落字 →
    /// didChange 同步；本面按同序直调委托二法
    /// 复刻该链——被调的是应用本体代码，合成
    /// 的只有调用动作本身。shouldChange 返假
    /// （回车拆块等结构支自行落模）即止：不代
    /// 落字、不补 didChange（与 UIKit 同序）。
    static func typeViaDelegateChain(
        _ tv: UITextView, _ s: String) {
        guard let del = tv.delegate else { return }
        let range = tv.selectedRange
        guard del.textView?(
            tv, shouldChangeTextIn: range,
            replacementText: s) ?? true
        else { return }
        if let sel = tv.selectedTextRange {
            tv.replace(sel, withText: s)
        }
        del.textViewDidChange?(tv)
    }

    // ── Diag 判读 ──

    /// 窗口内最后一条撤销/重做步行（含「余栈」标
    /// 记，与 dedup/clamp 事件行分开）。
    static func lastStepLine(
        _ ctx: UITestRunContext,
        _ prefix: String) -> String? {
        ctx.windowEntries().last {
            $0.text.hasPrefix(prefix)
                && $0.text.contains("余栈")
        }?.text
    }

    /// 步行内 `key=<整数>` 字段解析。
    static func field(
        _ line: String?, _ key: String) -> Int? {
        guard let line,
              let r = line.range(of: key + "=")
        else { return nil }
        let digits = line[r.upperBound...]
            .prefix { $0.isNumber }
        return Int(digits)
    }

    /// 步行内 focus= 回读串（行尾字段）。
    static func focusField(
        _ line: String?) -> String? {
        guard let line,
              let r = line.range(of: "focus=")
        else { return nil }
        return String(line[r.upperBound...])
    }

    // ── 落盘回读 ──

    static func nodeText(
        _ node: [String: Any]) -> String {
        var s = node["text"] as? String ?? ""
        for c in node["children"]
            as? [[String: Any]] ?? [] {
            s += nodeText(c)
        }
        return s
    }

    /// 夹具某块的落盘文本（notesGet 回读）。
    static func notesText(
        _ ctx: UITestRunContext,
        _ blockId: String) -> String? {
        switch BridgeReadTools.notesGet(
            ["id": ctx.fixtureId],
            library: ctx.library) {
        case .success(let p):
            let blocks = p["blocks"]
                as? [[String: Any]] ?? []
            guard let b = blocks.first(where: {
                ($0["id"] as? String) == blockId
            }) else { return nil }
            return nodeText(b)
        case .failure:
            return nil
        }
    }

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            baselineStep(),
            burstStep(),
            redoTailStep(),
            selectionStep(),
            phantomStep(),
            viewSyncStep(),
            clampStep(),
            revokeDeleteStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 聚焦 G3（fix_adjudicate_0993_cells 附
    /// 带格，FR191 装机判读补格）：待投递聚
    /// 焦请求的目标块被删 → 请求在删除同点
    /// 撤销（focus 判读为空 + 撤销记行
    /// via=delete）；删他块时请求不动（目标
    /// 限定负对照）。置下与两次删除同在一步
    /// 的同步段内完成——消费面（视图更新
    /// 轮）无从介入，删时请求必然仍待投递、
    /// 判读无时序偶合；判读全走模型直读 +
    /// Diag 步窗，不经注册面中介。目标取现
    /// 行块序末两段（动态选取、不与夹具文
    /// 本耦合，前步对块集的增删不影响本格
    /// 前提）。
    static func revokeDeleteStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "focus G3: delete revokes "
                + "pending request") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx) else {
                out.ok = false
                out.note = "no seated fixture editor"
                done(out)
                return
            }
            let paras = ed.blocks.filter {
                $0.type == "paragraph"
            }
            guard paras.count >= 2 else {
                out.ok = false
                out.note = "g3 needs >= 2 paragraphs"
                done(out)
                return
            }
            let target = paras[paras.count - 2]
            let other = paras[paras.count - 1]
            // 置下待投递请求（与 requestFocus
            // 同面同序：pending 两值后置
            // focusBlockId 收口）。
            ed.pendingCaretOffset = 0
            ed.pendingSelectionLength = 0
            ed.focusBlockId = target.id
            // 负对照：删他块——目标限定撤销不
            // 得误伤指向 target 的请求。
            ed.deleteBlock(other)
            out.assertions.append(a(
                "g3_other_delete_keeps_request",
                ed.focusBlockId == target.id
                    && ed.pendingCaretOffset != nil,
                "request stays on target",
                "focus="
                    + "\(ed.focusBlockId ?? "nil")"))
            // 正格：删目标块——删除同点撤销、
            // focus 判读为空。
            ed.deleteBlock(target)
            let caretText = ed.pendingCaretOffset
                .map(String.init) ?? "nil"
            out.assertions.append(a(
                "g3_focus_cleared",
                ed.focusBlockId == nil
                    && ed.pendingCaretOffset == nil,
                "focus nil + caret nil",
                "focus="
                    + "\(ed.focusBlockId ?? "nil")"
                    + " caret=" + caretText))
            out.assertions.append(a(
                "g3_target_removed",
                !ed.blocks.contains {
                    $0.id == target.id
                },
                "target block gone", "present"))
            ctx.waitDiag(
                pattern: "EDIT focus revoke "
                    + "\(target.id) via=delete",
                timeoutMs: 3000) { lines in
                out.assertions.append(a(
                    "g3_revoke_logged",
                    !lines.isEmpty,
                    "EDIT focus revoke via=delete x1",
                    lines.first?.text ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 空栈基线：开编即 canUndo/canRedo 皆假
    /// （打开既有篇不落焦、不压栈——落焦意图只
    /// 在新建篇置位），空栈 undo()/redo() 为
    /// no-op——缺席窗内无步行（以时间谓词实现
    /// 的缺席断言，非事件等待）。
    static func baselineStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "empty history no-op") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                .seatedEditor(ctx) else {
                out.ok = false
                out.note = "no seated fixture editor"
                done(out)
                return
            }
            out.assertions.append(a(
                "canUndo_false_at_open", !ed.canUndo,
                "false", "\(ed.canUndo)"))
            out.assertions.append(a(
                "canRedo_false_at_open", !ed.canRedo,
                "false", "\(ed.canRedo)"))
            ed.undo()
            ed.redo()
            let t0 = Date()
            ctx.poll(timeoutMs: 900) {
                Date() >= t0.addingTimeInterval(0.6)
            } done: { _ in
                let lines = ctx.windowEntries()
                    .filter { $0.text.contains("余栈") }
                out.assertions.append(a(
                    "empty_undo_redo_silent",
                    lines.isEmpty, "no step lines",
                    lines.first?.text ?? "none"))
                out.assertions.append(a(
                    "flags_still_false",
                    !ed.canUndo && !ed.canRedo,
                    "false/false",
                    "\(ed.canUndo)/\(ed.canRedo)"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 爆发合并：焦点请求开会话（焦点零记账——
    /// 落焦后 canUndo 恒假，refactor_undo_
    /// history_core 改判；旧形态在此压会话锚
    /// 并断言落焦即可撤销）后连续 5 键入（首
    /// 键馈入压爆发前快照起链；余 4 键窗内合
    /// 并）——一次 undo 整段回退（merged=4）
    /// 且落盘回读同值，一次 redo 整段恢复。
    static func burstStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "burst merges into one undo"
        ) { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pid = (ctx.store["paragraphIds"]
                    as? [String])?.first,
                  let block = block(ed, pid)
            else {
                out.ok = false
                out.note = "fixture block missing"
                done(out)
                return
            }
            ctx.store["undoBlockA"] = pid
            let baseText = block.text
            ctx.store["undoBaseText"] = baseText
            requestFocus(
                ctx, ed, blockId: pid,
                caret: baseText.count, selLen: 0
            ) { ok in
                out.assertions.append(a(
                    "focus_claimed", ok,
                    "editing=\(pid)",
                    ed.editingBlockId ?? "none"))
                out.assertions.append(a(
                    "no_record_on_focus",
                    !ed.canUndo, "false",
                    "\(ed.canUndo)"))
                for ch in ["甲", "乙", "丙", "丁", "戊"] {
                    typeAppend(ed, block, ch)
                }
                let burstText = baseText + "甲乙丙丁戊"
                ctx.store["undoBurstText"] = burstText
                out.assertions.append(a(
                    "burst_text_applied",
                    block.text == burstText,
                    burstText, block.text))
                ed.saveNow()
                let rb = notesText(ctx, pid)
                out.assertions.append(a(
                    "burst_text_readback",
                    rb == burstText,
                    burstText, rb ?? "none"))
                ed.undo()
                ctx.waitDiag(
                    pattern: "EDIT undo 余栈",
                    timeoutMs: 5000) { _ in
                    let line = lastStepLine(
                        ctx, "EDIT undo")
                    out.assertions.append(a(
                        "burst_merged_4",
                        field(line, "merged") == 4,
                        "merged=4", line ?? "none"))
                    let reverted = Self.block(ed, pid)
                    out.assertions.append(a(
                        "one_undo_reverts_burst",
                        reverted?.text == baseText,
                        baseText,
                        reverted?.text ?? "none"))
                    out.assertions.append(a(
                        "canRedo_after_undo",
                        ed.canRedo, "true",
                        "\(ed.canRedo)"))
                    ed.saveNow()
                    let rb2 = notesText(ctx, pid)
                    out.assertions.append(a(
                        "reverted_readback",
                        rb2 == baseText,
                        baseText, rb2 ?? "none"))
                    ed.redo()
                    ctx.waitDiag(
                        pattern: "EDIT redo 余栈",
                        timeoutMs: 5000) { _ in
                        let restored = Self.block(ed, pid)
                        out.assertions.append(a(
                            "redo_restores_burst",
                            restored?.text == burstText,
                            burstText,
                            restored?.text ?? "none"))
                        out.assertions.append(a(
                            "canRedo_consumed",
                            !ed.canRedo, "false",
                            "\(ed.canRedo)"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
        }
    }

    /// 清重做尾：再撤一次回到爆发前（undo 栈抽
    /// 干、redo 载爆发态），此时一次新键入必须
    /// 清空 redo 尾（canRedo 归假、新文本落位）。
    static func redoTailStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "new edit clears redo tail"
        ) { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pid = ctx.store["undoBlockA"]
                    as? String,
                  let baseText = ctx.store[
                    "undoBaseText"] as? String
            else {
                out.ok = false
                out.note = "burst state missing"
                done(out)
                return
            }
            ed.undo()
            ctx.waitDiag(
                pattern: "EDIT undo 余栈",
                timeoutMs: 5000) { _ in
                let back = block(ed, pid)
                out.assertions.append(a(
                    "back_to_base",
                    back?.text == baseText,
                    baseText, back?.text ?? "none"))
                out.assertions.append(a(
                    "redo_armed", ed.canRedo,
                    "true", "\(ed.canRedo)"))
                out.assertions.append(a(
                    "undo_drained", !ed.canUndo,
                    "false", "\(ed.canUndo)"))
                guard let cur = back else {
                    out.ok = false
                    done(out)
                    return
                }
                typeAppend(ed, cur, "己")
                out.assertions.append(a(
                    "redo_tail_cleared", !ed.canRedo,
                    "false", "\(ed.canRedo)"))
                out.assertions.append(a(
                    "new_text_applied",
                    cur.text == baseText + "己",
                    baseText + "己", cur.text))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 选区恢复：辞焦后以非零选区替换键入（检查
    /// 点 sel = 被替换范围 (1,2)）再续一键入（窗
    /// 内合并）——撤销后文本回退、Diag 步行
    /// focus= 回读串恰为 A@1+2、焦点真落回 A；
    /// 撤销后 undo 深度记入 store 供幻影步判
    /// 据。注：恢复认领的 didBeginEditing 现零
    /// 历史副作用（refactor_undo_history_
    /// core：会话锚/屏障整组退役）——焦点回落
    /// 不压栈、不清重做尾；一轮形态在此压同
    /// key 锚（后续撤销先消费锚且重做尾被
    /// recordOpBoundary 清空，0.9.75 真机菜单
    /// 撤销实证）、二轮以屏障整跳，均已退役。
    static func selectionStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "selection restored on undo"
        ) { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pid = ctx.store["undoBlockA"]
                    as? String,
                  let block = block(ed, pid)
            else {
                out.ok = false
                out.note = "burst state missing"
                done(out)
                return
            }
            let curText = block.text
            resignFocus(ctx, ed) { ok in
                out.assertions.append(a(
                    "resigned_before", ok,
                    "editing=nil",
                    ed.editingBlockId ?? "none"))
                typeReplace(
                    ed, block,
                    range: NSRange(
                        location: 1, length: 2),
                    "甲乙")
                typeAppend(ed, block, "丙")
                let expected = (curText as NSString)
                    .replacingCharacters(
                        in: NSRange(
                            location: 1, length: 2),
                        with: "甲乙") + "丙"
                ctx.store["undoReplacedText"] = expected
                out.assertions.append(a(
                    "replace_typed",
                    block.text == expected,
                    expected, block.text))
                ed.undo()
                ctx.waitDiag(
                    pattern: "EDIT undo 余栈",
                    timeoutMs: 5000) { _ in
                    let line = lastStepLine(
                        ctx, "EDIT undo")
                    let reverted = Self.block(ed, pid)
                    out.assertions.append(a(
                        "text_reverted",
                        reverted?.text == curText,
                        curText,
                        reverted?.text ?? "none"))
                    out.assertions.append(a(
                        "focus_restored_sel",
                        focusField(line)
                            == "\(pid)@1+2",
                        "\(pid)@1+2",
                        focusField(line) ?? "none"))
                    if let d = field(line, "undo") {
                        ctx.store["undoDepthBase"] = d
                    }
                    out.assertions.append(a(
                        "depth_recorded",
                        ctx.store["undoDepthBase"]
                            != nil,
                        "depth", line ?? "none"))
                    var streak = 0
                    ctx.poll(timeoutMs: 5000) {
                        if ed.editingBlockId == pid {
                            streak += 1
                        } else {
                            streak = 0
                        }
                        return streak >= 2
                    } done: { ok2 in
                        out.assertions.append(a(
                            "focus_landed_back", ok2,
                            "editing=\(pid)",
                            ed.editingBlockId ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
        }
    }

    /// 幻影步（refactor_undo_history_core 改
    /// 判）：三次「开会话→辞焦」全程零变更，且
    /// 当前态恰为选区步撤销刚应用之态——焦点
    /// 事件根本不记账：窗内退役机制行（barrier
    /// 行）恰 0、不压任何条目、重做尾（选区步
    /// 被撤的替换态）全程存活；其后 redo 必须
    /// 真达替换态，redo 步行深度恰 n0+1（会话
    /// 零压栈的深度证明），末次 undo 回稳态、
    /// （沿革：本步 redo 的 Diag focus= 旧形态
    /// 为 @0(fallback)——选区步撤销在辞焦态调用、
    /// 实时选区抓空；fix_undo_step7_adjudicate
    /// 后重做落点由条目 selAfter 记录传递、同
    /// 步行应呈映射落点 @<替换末位>，本步判据
    /// 不锁该行、仅登记预期变化），
    /// 深度恰回 n0。沿革：一轮形态为恢复认领
    /// 先压同 key 锚并清掉重做尾、后续撤销先
    /// 消费锚（真机呈「撤销无事发生 + 重做消
    /// 失」）；二轮改判屏障整跳（barrier 行恰
    /// 3）——屏障只罩「刚应用之态」，焦点在其
    /// 他态上的压锚/清尾污染仍在（0.9.78 真机
    /// dedup 暴涨 + 重做尾无步进消失），本轮
    /// 连根退役。
    static func phantomStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "no phantom steps") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pid = ctx.store["undoBlockA"]
                    as? String,
                  let n0 = ctx.store["undoDepthBase"]
                    as? Int,
                  let replaced = ctx.store[
                    "undoReplacedText"] as? String,
                  let block = block(ed, pid)
            else {
                out.ok = false
                out.note = "selection state missing"
                done(out)
                return
            }
            let stableText = block.text
            resignFocus(ctx, ed) { _ in
                requestFocus(
                    ctx, ed, blockId: pid,
                    caret: 0, selLen: 0) { ok1 in
                    out.assertions.append(a(
                        "session1_claimed", ok1,
                        "editing=\(pid)",
                        ed.editingBlockId ?? "none"))
                    resignFocus(ctx, ed) { _ in
                        requestFocus(
                            ctx, ed, blockId: pid,
                            caret: 0, selLen: 0) { ok2 in
                            out.assertions.append(a(
                                "session2_claimed", ok2,
                                "editing=\(pid)",
                                ed.editingBlockId
                                    ?? "none"))
                            resignFocus(ctx, ed) { _ in
                                requestFocus(
                                    ctx, ed,
                                    blockId: pid,
                                    caret: 0,
                                    selLen: 0) { ok3 in
                                    out.assertions.append(a(
                                        "session3_claimed",
                                        ok3,
                                        "editing=\(pid)",
                                        ed.editingBlockId
                                            ?? "none"))
                                    let skips = ctx
                                        .windowEntries()
                                        .filter {
                                            $0.text.contains(
                                                "EDIT undo barrier")
                                        }
                                    out.assertions.append(a(
                                        "no_phantom_records",
                                        skips.count == 0,
                                        "0",
                                        "\(skips.count)"))
                                    out.assertions.append(a(
                                        "redo_tail_survives_sessions",
                                        ed.canRedo,
                                        "true",
                                        "\(ed.canRedo)"))
                                    ed.redo()
                                    ctx.waitDiag(
                                        pattern: "EDIT redo 余栈",
                                        timeoutMs: 5000) { _ in
                                        let rline =
                                            lastStepLine(
                                                ctx,
                                                "EDIT redo")
                                        let after = Self
                                            .block(ed, pid)
                                        out.assertions
                                            .append(a(
                                                "redo_reaches_replaced",
                                                after?.text
                                                    == replaced,
                                                replaced,
                                                after?.text
                                                    ?? "none"))
                                        out.assertions
                                            .append(a(
                                                "redo_depth_n0_plus_1",
                                                field(rline,
                                                      "undo")
                                                    == n0 + 1,
                                                "undo=\(n0 + 1)",
                                                rline
                                                    ?? "none"))
                                        ed.undo()
                                        ctx.waitDiag(
                                            pattern: "EDIT undo 余栈",
                                            timeoutMs: 5000) { _ in
                                            let uline =
                                                lastStepLine(
                                                    ctx,
                                                    "EDIT undo")
                                            let back = Self
                                                .block(ed, pid)
                                            out.assertions
                                                .append(a(
                                                    "undo_back_to_stable",
                                                    back?.text
                                                        == stableText,
                                                    stableText,
                                                    back?.text
                                                        ?? "none"))
                                            out.assertions
                                                .append(a(
                                                    "depth_back_to_base",
                                                    field(uline,
                                                          "undo")
                                                        == n0,
                                                    "undo=\(n0)",
                                                    uline
                                                        ?? "none"))
                                            out.ok = out
                                                .assertions
                                                .allSatisfy {
                                                    $0.pass
                                                }
                                            done(out)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    /// 视图同步步（fix_undo_redo_apply 立、
    /// fix_undo_view_sync_step7 量法更正；
    /// fix_undo_step7_adjudicate 前提补正：
    /// 「文末键入」的落点前提不在 requestFocus
    /// 完成判据内，键入前显式落文末并回读断
    /// 言，见步内注）：
    /// 症 2/3 的真实路径面——焦点真落块 A 后
    /// 经委托链键入（typeViaDelegateChain：
    /// shouldChange 检查点 + didChange 同步；
    /// 旧量法 tv.insertText 绕过 shouldChange、
    /// 馈入零发生、撤销弹旧条目回退过一格，
    /// 0.9.76 真机实证——insertText 不是键盘
    /// 路径的等价物），再经漏斗 undo（菜单同
    /// 入口）：持焦中视图文本必须即时回退（不
    /// 辞焦）、光标落恢复点；其后原地续打 +
    /// 回车拆块，新字必须留存于模型（旧形态：
    /// 协调器指整表替换前的孤儿块——did-
    /// Change 写孤儿、拆块把 before 写进孤儿，
    /// 新字整段消失；且持焦重载门落空、视图须
    /// 失焦才刷新）。
    static func viewSyncStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "undo syncs focused view") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let pid = ctx.store["undoBlockA"]
                    as? String,
                  let block = block(ed, pid)
            else {
                out.ok = false
                out.note = "view-sync state missing"
                done(out)
                return
            }
            let baseText = block.text
            requestFocus(
                ctx, ed, blockId: pid,
                caret: baseText.count, selLen: 0
            ) { ok in
                out.assertions.append(a(
                    "focus_claimed", ok,
                    "editing=\(pid)",
                    ed.editingBlockId ?? "none"))
                guard let tv = ed.tvForBlock(pid)
                else {
                    out.ok = false
                    out.note = "no text view for block"
                    done(out)
                    return
                }
                // 前提显式化（fix_undo_step7_
                // adjudicate 裁定，2026-11-30）：
                // 本步意图「文末键入」，但入步选
                // 区为步 6 终态 @0+0（幻影步会话
                // 三连以 caret 0 认领、其末次
                // undo 按条目所附 @0+0 恢复——
                // 皆设计内行为）；requestFocus
                // 的完成判据只覆盖 editingBlockId
                // （其契约 = 等 didBeginEditing
                // 落定），块已在编辑中时可零焦点
                // 事件「成功」返回、落点不在判据
                // 内。0.9.80 装机步 7 两红即此：
                // 庚落在现光标 0 处入文本首，撤
                // 销按馈入所记 0+0 恢复——应用两
                // 面均按其记录忠实执行，坏的是
                // 场景前提未立未验。故键入前显
                // 式落文末并回读断言（判据本体
                // real_path_type_in_model /
                // caret_restored 一字未动）。
                let wantCaret = (baseText as NSString)
                    .length
                tv.selectedRange = NSRange(
                    location: wantCaret, length: 0)
                out.assertions.append(a(
                    "caret_at_end_before_type",
                    tv.selectedRange.location
                        == wantCaret
                        && tv.selectedRange.length
                            == 0,
                    "sel=\(wantCaret)+0",
                    "sel=\(tv.selectedRange.location)"
                        + "+\(tv.selectedRange.length)"))
                typeViaDelegateChain(tv, "庚")
                let typedText = baseText + "庚"
                let liveAfterType = Self.block(ed, pid)
                out.assertions.append(a(
                    "real_path_type_in_model",
                    liveAfterType?.text == typedText,
                    typedText,
                    liveAfterType?.text ?? "none"))
                ed.undo()
                var streak = 0
                ctx.poll(timeoutMs: 5000) {
                    // 整表换实例后视图以现取为准
                    // （行身份恒 id、实例恒同体，
                    // 现取只防陈旧引用误判）。
                    if let now = ed.tvForBlock(pid),
                       now.text == baseText
                        && now.isFirstResponder {
                        streak += 1
                    } else {
                        streak = 0
                    }
                    return streak >= 2
                } done: { ok2 in
                    let now = ed.tvForBlock(pid)
                    out.assertions.append(a(
                        "view_reverts_while_focused",
                        ok2, "tv=\(baseText) focused",
                        "tv=\(now?.text ?? "nil") "
                            + "fr=\(now?.isFirstResponder ?? false)"))
                    out.assertions.append(a(
                        "caret_restored",
                        now?.selectedRange.location
                            == wantCaret
                            && now?.selectedRange.length
                                == 0,
                        "sel=\(wantCaret)+0",
                        "sel=\(now?.selectedRange.location ?? -1)"
                            + "+\(now?.selectedRange.length ?? -1)"))
                    if let now {
                        typeViaDelegateChain(now, "辛")
                        typeViaDelegateChain(now, "\n")
                    }
                    ctx.poll(timeoutMs: 5000) {
                        ed.blocks.contains {
                            $0.text.contains("辛")
                        }
                    } done: { ok3 in
                        let joined = ed.blocks
                            .map { $0.text }
                            .joined(separator: "|")
                        out.assertions.append(a(
                            "post_undo_type_survives_split",
                            ok3,
                            "辛 retained in model",
                            joined))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
        }
    }

    /// 钳制与单消费：todo 勾选连翻 105 次（每次
    /// 变更经漏斗压栈、键交替不触去重）——钳制
    /// 行出现且深度恒 100；其后一次 undo 恰退
    /// 一格（步行恰 1 条）、一次 redo 恰回一格
    /// （F-12 的场景面切片：一次漏斗调用 = 一
    /// 步；物理投递的单发性不在证据面）。
    static func clampStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "history clamps at 100"
        ) { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let tid = (ctx.store["blockIdByType"]
                    as? [String: String])?["todo"],
                  let todo = block(ed, tid)
            else {
                out.ok = false
                out.note = "todo block missing"
                done(out)
                return
            }
            let startChecked = todo.checked
            for _ in 0..<105 {
                ed.toggleTodoChecked(todo)
            }
            out.assertions.append(a(
                "toggles_flipped_odd",
                todo.checked == !startChecked,
                "\(!startChecked)",
                "\(todo.checked)"))
            let clamps = ctx.windowEntries().filter {
                $0.text.contains("EDIT undo core clamp")
            }
            out.assertions.append(a(
                "clamp_logged", !clamps.isEmpty,
                ">=1 clamp line",
                clamps.last?.text ?? "none"))
            out.assertions.append(a(
                "clamp_depth_100",
                clamps.last?.text
                    .contains("depth=100") == true,
                "depth=100",
                clamps.last?.text ?? "none"))
            ed.undo()
            let t1 = block(ed, tid)
            out.assertions.append(a(
                "single_undo_one_step",
                t1?.checked == startChecked,
                "\(startChecked)",
                "\(t1?.checked ?? !startChecked)"))
            let undoLines = ctx.windowEntries()
                .filter {
                    $0.text.contains("EDIT undo 余栈")
                }
            out.assertions.append(a(
                "single_undo_one_line",
                undoLines.count == 1, "1",
                "\(undoLines.count)"))
            ed.redo()
            let t2 = block(ed, tid)
            out.assertions.append(a(
                "single_redo_one_step",
                t2?.checked == !startChecked,
                "\(!startChecked)",
                "\(t2?.checked ?? startChecked)"))
            out.ok = out.assertions
                .allSatisfy { $0.pass }
            done(out)
        }
    }
}


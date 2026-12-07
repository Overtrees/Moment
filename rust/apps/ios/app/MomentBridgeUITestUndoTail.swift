// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 撤销重做场景步段族（后半）──
// 自 MomentBridgeUITestBlocks.swift 按作用拆分迁入（只移不改）；
// UITestScenarioUndoRedo 的 extension：幻影步/视图同步步段。

import Foundation
import SwiftUI
import UIKit

extension UITestScenarioUndoRedo {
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
#endif

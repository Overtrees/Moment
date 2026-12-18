// Bridge 测试面隔离（波次 2）：仅 MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/桥验证包经 build-app2.sh 环境变量开启）；生产包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · MD 双态模型场景 ──md_dual_state（fix_editor_md_dual_state_
// 20261205 新立）：代 slash_menu_flow（触发/过滤/导航段平移入本景前段、执行段按
// 设计 §6.2 改判为状态机断言——旧「斜杠= 类型转换」type 断言整面退役，grep 硬
// 门 block_became_todo / block_became_h1 /slash applies 于 app 源码零残留）。覆盖
// §6.3 五核心交互 + 三入口分流 + 渲染态待办勾选（裁决③）+ 公式段回车提交
// （§5.9①）。驱动经具名入口与手势同体（applySelected / beginMdEdit / tapBelow
// / toggleMdTaskItem / 委托链真发回车），触摸投递与键盘呈现不在证据面。

import Foundation
import SwiftUI
import UIKit

enum UITestScenarioMdDualState {

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            // ── 迁移段一：触发（旧 slash opens
            // 平移，行为未变）。
            UITestStep(
                kind: "invoke",
                label: "slash opens") { ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = (ctx.store[
                        "paragraphIds"]
                        as? [String])?.first,
                      let block = ed.blocks.first(
                        where: { $0.id == pid })
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                ctx.store["mdBlockId"] = pid
                UITestShared.feedBlockText(
                    ed, block, "/")
                ctx.waitDiag(
                    pattern: "SLASH open",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(a(
                        "slash_open_logged",
                        !lines.isEmpty,
                        "SLASH open x1",
                        lines.first?.text ?? "none"))
                    ctx.waitState(
                        surface: "editor.slashPanel",
                        key: "open",
                        equals: "true",
                        timeoutMs: 5000) { ok, _ in
                        out.assertions.append(a(
                            "panel_open", ok, "true",
                            ctx.state(
                                "editor.slashPanel",
                                "open") ?? "none"))
                        let want = SlashCmds
                            .rowCommands("")
                            .first?.act ?? ""
                        let got = ctx.state(
                            "editor.slashPanel",
                            "selAct") ?? "none"
                        out.assertions.append(a(
                            "first_selected",
                            got == want, want, got))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            },
            // ── 迁移段二：过滤（旧 slash filters
            // 平移）。
            UITestStep(
                kind: "invoke",
                label: "slash filters by pinyin") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = ctx.store[
                        "mdBlockId"] as? String,
                      let block = ed.blocks.first(
                        where: { $0.id == pid })
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                UITestShared.feedBlockText(
                    ed, block, "/db")
                ctx.waitState(
                    surface: "editor.slashPanel",
                    key: "query",
                    equals: "db",
                    timeoutMs: 5000) { ok, _ in
                    out.assertions.append(a(
                        "query_db", ok, "db",
                        ctx.state(
                            "editor.slashPanel",
                            "query") ?? "none"))
                    let got = ctx.state(
                        "editor.slashPanel",
                        "selAct") ?? "none"
                    out.assertions.append(a(
                        "filter_hits_todo",
                        got == "todo", "todo", got))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // ── 迁移段三：导航（旧 slash keyboard
            // nav 平移）。
            UITestStep(
                kind: "invoke",
                label: "slash keyboard nav") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = ctx.store[
                        "mdBlockId"] as? String,
                      let block = ed.blocks.first(
                        where: { $0.id == pid }),
                      let panel = ctx.surface(
                        "editor.slashPanel")
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                UITestShared.feedBlockText(
                    ed, block, "/")
                let cmds = SlashCmds.rowCommands("")
                guard cmds.count >= 2 else {
                    out.ok = false
                    out.note = "command table too small"
                    done(out)
                    return
                }
                panel.actions["moveSel"]?(1)
                let got1 = ctx.state(
                    "editor.slashPanel",
                    "selAct") ?? "none"
                out.assertions.append(a(
                    "nav_down_one",
                    got1 == cmds[1].act,
                    cmds[1].act, got1))
                panel.actions["moveSel"]?(-1)
                let got0 = ctx.state(
                    "editor.slashPanel",
                    "selAct") ?? "none"
                out.assertions.append(a(
                    "nav_back_to_first",
                    got0 == cmds[0].act,
                    cmds[0].act, got0))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            // ── 交互①：菜单选入 = 编辑态（forge
            // 待办：骨架逐字在位、type 恒 para-
            // graph、branch=editing、forge 行）。
            // 线 Y 改判：段内有他文时斜杠待办走
            // 行内原子（原子期分流单点），forge
            // 面以空段选入 + 真链键入正文锁之。
            UITestStep(
                kind: "invoke",
                label: "forge todo enters editing") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = ctx.store[
                        "mdBlockId"] as? String,
                      let block = ed.blocks.first(
                        where: { $0.id == pid }),
                      let panel = ctx.surface(
                        "editor.slashPanel")
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                UITestShared.feedBlockText(
                    ed, block, "/db")
                panel.actions["applySelected"]?(nil)
                ctx.waitDiag(
                    pattern: "EDIT md forge todo",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(a(
                        "forge_logged",
                        !lines.isEmpty,
                        "EDIT md forge todo x1",
                        lines.first?.text ?? "none"))
                    let after = ed.blocks.first(
                        where: { $0.id == pid })
                    out.assertions.append(a(
                        "type_stays_paragraph",
                        after?.type == "paragraph",
                        "paragraph",
                        after?.type ?? "none"))
                    out.assertions.append(a(
                        "skeleton_empty_verbatim",
                        after?.text == "- [ ] ",
                        "- [ ] ",
                        after?.text ?? "none"))
                    out.assertions.append(a(
                        "editing_state",
                        ed.editingBlockId == pid
                            && ed.isMdEditing(block),
                        "editing \(pid)",
                        "editing="
                            + "\(ed.editingBlockId ?? "nil")"))
                    out.assertions.append(a(
                        "panel_closed",
                        ctx.state(
                            "editor.slashPanel",
                            "open") == "false",
                        "false",
                        ctx.state(
                            "editor.slashPanel",
                            "open") ?? "none"))
                    ctx.poll(timeoutMs: 5000) {
                        guard let t = ed.tvForBlock(pid)
                        else { return false }
                        if t.text == block.text {
                            return true
                        }
                        guard let rc = t.delegate
                            as? RunCoordinator,
                              let seg = rc.runMap
                                  .segment(
                                      forBlockId: pid)
                        else { return false }
                        return (t.textStorage.string
                            as NSString).substring(
                                with: seg.range)
                            == block.text
                    } done: { converged in
                        guard let tv = ed.tvForBlock(pid)
                        else {
                            out.assertions.append(a(
                                "skeleton_text_verbatim",
                                false, "- [ ] 买菜",
                                "tv missing"))
                            out.ok = false
                            done(out)
                            return
                        }
                        _ = tv.becomeFirstResponder()
                        ctx.poll(timeoutMs: 5000) {
                            tv.isFirstResponder
                        } done: { focused in
                            if converged, focused {
                                tv.selectedRange = NSRange(
                                    location: segOffset(
                                        tv, pid)
                                        + (block.text
                                            as NSString)
                                            .length,
                                    length: 0)
                                UITestScenarioUndoRedo
                                    .typeViaDelegateChain(
                                        tv, "买菜")
                            }
                            ctx.poll(timeoutMs: 5000) {
                                block.text
                                    == "- [ ] 买菜"
                            } done: { typed in
                                out.assertions.append(a(
                                    "skeleton_text_verbatim",
                                    typed
                                        && block.text
                                            == "- [ ] 买菜",
                                    "- [ ] 买菜",
                                    block.text))
                                out.ok = out.assertions
                                    .allSatisfy {
                                        $0.pass
                                    }
                                done(out)
                            }
                        }
                    }
                }
            },
            // ── 交互②⑤（F10 改判注血统，
            // audit_md_menu_census_20261205
            // F10、用户 2026-12-05 22:22
            // 裁）：待办非空项回车 = 续项（仍
            // 编辑态、续项逐字、块数不变——
            // 负对照：不提交不拆段）；续出的
            // 空项再回车 = 删行提交（preview、
            // 文本复原逐字）。旧形「一回车即
            // commit」随 F10 消除。
            UITestStep(
                kind: "invoke",
                label: "enter commits to preview") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = ctx.store[
                        "mdBlockId"] as? String,
                      let block = ed.blocks.first(
                        where: { $0.id == pid })
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                let countBefore = ed.blocks.count
                // 两拍共用体 enterTwice：第一拍
                // 续项（mid 断言）、收敛后第二拍
                // 空项删行提交（终态断言自续）。
                UITestShared.enterTwice(
                    ctx, ed, block, mid: {
                    // 第一拍（F10 续项）：非空项
                    // 回车不提交（见 mid 三断言）。
                    [a("continued_text",
                       block.text
                           == "- [ ] 买菜\n- [ ] ",
                       "- [ ] 买菜\\n- [ ] ", block.text),
                     a("still_editing_after_continue",
                       ed.isMdEditing(block), "editing",
                       "editing="
                           + "\(ed.editingBlockId ?? "nil")"),
                     a("no_split_after_continue",
                       ed.blocks.count == countBefore,
                       "\(countBefore)",
                       "\(ed.blocks.count)")]
                }) { ok, acc in
                    out.assertions += acc
                    guard ok else {
                        out.ok = false
                        out.note = acc.isEmpty
                            ? "enter not sent"
                            : "enter pair incomplete"
                        done(out)
                        return
                    }
                    ctx.waitDiag(
                        pattern: "EDIT md commit",
                        timeoutMs: 5000) { lines in
                        out.assertions.append(a(
                            "commit_logged", !lines.isEmpty,
                            "EDIT md commit x1",
                            lines.first?.text ?? "none"))
                        out.assertions.append(a(
                            "no_split",
                            ed.blocks.count == countBefore,
                            "\(countBefore)",
                            "\(ed.blocks.count)"))
                        out.assertions.append(a(
                            "text_unchanged",
                            block.text == "- [ ] 买菜",
                            "- [ ] 买菜", block.text))
                        out.assertions.append(a(
                            "dismissed_to_preview",
                            ed.editingBlockId != pid
                                && ed.isMdPreview(block),
                            "preview", "editing="
                                + "\(ed.editingBlockId ?? "nil")"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            },
            // ── 交互③：点渲染态 = 回编辑态（驱
            // 动同体 beginMdEdit），再经 F10 两
            // 拍（续项→空项删行提交）回渲染态、
            // 往返逐字不变。
            UITestStep(
                kind: "invoke",
                label: "preview tap re-enters editing") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = ctx.store[
                        "mdBlockId"] as? String,
                      let block = ed.blocks.first(
                        where: { $0.id == pid }),
                      let rowEntry = row(pid)
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                rowEntry.actions["beginMdEdit"]?(nil)
                ctx.waitDiag(
                    pattern: "EDIT md enter",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(a(
                        "enter_logged", !lines.isEmpty,
                        "EDIT md enter x1",
                        lines.first?.text ?? "none"))
                    out.assertions.append(a(
                        "editing_again",
                        ed.editingBlockId == pid, pid,
                        ed.editingBlockId ?? "nil"))
                    // F10 两拍回渲染态：续形断言
                    // 已由上步 continued_text 同面
                    // 锁定，本步 mid 不重复。
                    UITestShared.enterTwice(
                        ctx, ed, block, mid: { [] }
                    ) { ok, _ in
                        guard ok else {
                            out.ok = false
                            out.note =
                                "enter pair incomplete"
                            done(out)
                            return
                        }
                        ctx.poll(timeoutMs: 5000) {
                            ed.isMdPreview(block)
                        } done: { back in
                            out.assertions.append(a(
                                "roundtrip_preview",
                                back, "preview",
                                "editing="
                                    + "\(ed.editingBlockId ?? "nil")"))
                            out.assertions.append(a(
                                "roundtrip_text_verbatim",
                                block.text
                                    == "- [ ] 买菜",
                                "- [ ] 买菜",
                                block.text))
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                        }
                    }
                }
            },
            // ── 交互④＋③负对照：点 below 带 =
            // 下方一行行首落点（紧随块 = 夹具标
            // 题块）、MD 块保持渲染态不入编辑。
            UITestStep(
                kind: "invoke",
                label: "tap below focuses next head") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = ctx.store[
                        "mdBlockId"] as? String,
                      let block = ed.blocks.first(
                        where: { $0.id == pid }),
                      let rowEntry = row(pid),
                      let idx = ed.blocks.firstIndex(
                        where: { $0 === block }),
                      idx + 1 < ed.blocks.count
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                let nextId = ed.blocks[idx + 1].id
                rowEntry.actions["tapBelow"]?(nil)
                ctx.waitDiag(
                    pattern: "EDIT md below",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(a(
                        "below_logged",
                        !lines.isEmpty,
                        "EDIT md below x1",
                        lines.first?.text ?? "none"))
                    out.assertions.append(a(
                        "focus_on_next",
                        ed.focusBlockId == nextId,
                        nextId,
                        ed.focusBlockId ?? "nil"))
                    out.assertions.append(a(
                        "caret_at_head",
                        ed.pendingCaretOffset == 0,
                        "0",
                        "\(ed.pendingCaretOffset ?? -1)"))
                    out.assertions.append(a(
                        "md_stays_preview",
                        ed.editingBlockId != pid
                            && ed.isMdPreview(block),
                        "preview",
                        "editing="
                            + "\(ed.editingBlockId ?? "nil")"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // ── 裁决③：渲染态待办勾选钮可点
            // （具名入口 toggleMdTaskItem 与钮同
            // 体）：源文本标记翻转、仍渲染态。
            UITestStep(
                kind: "invoke",
                label: "rendered todo toggles") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = ctx.store[
                        "mdBlockId"] as? String,
                      let block = ed.blocks.first(
                        where: { $0.id == pid })
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                ed.toggleMdTaskItem(block, ordinal: 0)
                out.assertions.append(a(
                    "marker_flipped",
                    block.text == "- [x] 买菜",
                    "- [x] 买菜", block.text))
                out.assertions.append(a(
                    "toggle_logged",
                    diagCount(ctx,
                        "EDIT md task toggle") >= 1,
                    "EDIT md task toggle x1",
                    "\(diagCount(ctx, "EDIT md task toggle"))"))
                out.assertions.append(a(
                    "still_preview",
                    ed.isMdPreview(block),
                    "preview", "not preview"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            // ── 入口②段级套用：整段选区装进骨
            // 架（乙段全选 → 标题套全段、原文逐
            // 字不变；部分选区包原子、整段选区
            // 回 forge——原子期分流单点）。
            UITestStep(
                kind: "invoke",
                label: "selection applies heading") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = (ctx.store[
                        "paragraphIds"]
                        as? [String])?[safe: 1],
                      let block = ed.blocks.first(
                        where: { $0.id == pid }),
                      let tv = ed.tvForBlock(pid)
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                ctx.store["selBlockId"] = pid
                let baseText = block.text
                _ = tv.becomeFirstResponder()
                ctx.poll(timeoutMs: 5000) {
                    tv.isFirstResponder
                } done: { focused in
                    guard focused else {
                        out.ok = false
                        out.note = "focus not landed"
                        done(out)
                        return
                    }
                    tv.selectedRange = NSRange(
                        location: segOffset(tv, pid),
                        length: (baseText as NSString)
                            .length)
                    ed.applySlashFromSelection(
                        "heading1")
                    out.assertions.append(a(
                        "whole_para_forged",
                        block.text
                            == "# " + baseText,
                        "# " + baseText, block.text))
                    out.assertions.append(a(
                        "apply_via_sel_logged",
                        diagCount(ctx,
                            "EDIT md apply heading1 "
                            + "via=sel") >= 1,
                        "via=sel x1",
                        "\(diagCount(ctx, "EDIT md apply"))"))
                    out.assertions.append(a(
                        "editing_state",
                        ed.editingBlockId == pid,
                        pid,
                        ed.editingBlockId ?? "nil"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // ── 入口②行内套用：选区被骨架包裹、
            // 选区保持罩住原文（填充一段选「填
            // 充」→ ==填充==、待投递选区 = 原文
            // 区间）。
            UITestStep(
                kind: "invoke",
                label: "selection inline keeps selection") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = (ctx.store[
                        "paragraphIds"]
                        as? [String])?[safe: 2],
                      let block = ed.blocks.first(
                        where: { $0.id == pid }),
                      let tv = ed.tvForBlock(pid)
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                ctx.store["inlineBlockId"] = pid
                _ = tv.becomeFirstResponder()
                ctx.poll(timeoutMs: 5000) {
                    tv.isFirstResponder
                } done: { focused in
                    guard focused else {
                        out.ok = false
                        out.note = "focus not landed"
                        done(out)
                        return
                    }
                    // 「自检填充 1」：选区 = 第
                    // 3–4 字「填充」（块内偏移 2、
                    // 长 2）。
                    tv.selectedRange = NSRange(
                        location: segOffset(tv, pid)
                            + 2,
                        length: 2)
                    ed.applySlashFromSelection(
                        "highlight")
                    out.assertions.append(a(
                        "wrapped_in_place",
                        block.text.contains(
                            "==填充=="),
                        "∋ ==填充==", block.text))
                    out.assertions.append(a(
                        "selection_covers_source",
                        ed.pendingSelectionLength == 2
                            && ed.pendingCaretOffset
                                == 4,
                        "off=4 len=2",
                        "off="
                            + "\(ed.pendingCaretOffset ?? -1)"
                            + " len="
                            + "\(ed.pendingSelectionLength)"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // ── 入口③：仅光标 → 浏览开面板（无
            // 打字）→ 选行执行经同一 apply 路
            // （via=token、面板关闭）。
            UITestStep(
                kind: "invoke",
                label: "browse opens and applies") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = (ctx.store[
                        "paragraphIds"]
                        as? [String])?[safe: 3],
                      let block = ed.blocks.first(
                        where: { $0.id == pid }),
                      let tv = ed.tvForBlock(pid),
                      let panel = ctx.surface(
                        "editor.slashPanel")
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                _ = tv.becomeFirstResponder()
                ctx.poll(timeoutMs: 5000) {
                    tv.isFirstResponder
                } done: { focused in
                    guard focused else {
                        out.ok = false
                        out.note = "focus not landed"
                        done(out)
                        return
                    }
                    tv.selectedRange = NSRange(
                        location: segOffset(tv, pid)
                            + 1,
                        length: 0)
                    ed.openSlashBrowse()
                    out.assertions.append(a(
                        "browse_armed",
                        ed.slashBrowse
                            && ed.slashBlockId == pid,
                        "browse on \(pid)",
                        "browse="
                            + "\(ed.slashBrowse)"))
                    ctx.waitState(
                        surface: "editor.slashPanel",
                        key: "open",
                        equals: "true",
                        timeoutMs: 5000) { ok, _ in
                        out.assertions.append(a(
                            "panel_open", ok, "true",
                            ctx.state(
                                "editor.slashPanel",
                                "open") ?? "none"))
                        let wantAct = SlashCmds
                            .rowCommands("")
                            .first?.act ?? ""
                        panel.actions[
                            "applySelected"]?(nil)
                        out.assertions.append(a(
                            "applied_via_token",
                            diagCount(ctx,
                                "EDIT md apply "
                                + wantAct
                                + " via=token") >= 1,
                            "via=token \(wantAct)",
                            "\(diagCount(ctx, "EDIT md apply"))"))
                        out.assertions.append(a(
                            "panel_closed",
                            ed.slashBlockId == nil
                                && !ed.slashBrowse,
                            "closed",
                            "slash="
                                + "\(ed.slashBlockId ?? "nil")"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            },
            // ── 交互①负对照：卡片项不入 MD 编
            // 辑态（行形成卡行、forge 行缺失）。
            UITestStep(
                kind: "invoke",
                label: "card act stays out of md") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = (ctx.store[
                        "paragraphIds"]
                        as? [String])?[safe: 4],
                      let block = ed.blocks.first(
                        where: { $0.id == pid }),
                      let panel = ctx.surface(
                        "editor.slashPanel")
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                UITestShared.feedBlockText(
                    ed, block, "/yykp")
                panel.actions["applySelected"]?(nil)
                ctx.waitDiag(
                    pattern: "EDIT slash musicCard",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(a(
                        "card_applied",
                        !lines.isEmpty
                            && block.type
                                == "musicCard",
                        "musicCard",
                        block.type))
                    out.assertions.append(a(
                        "no_forge_line",
                        diagCount(ctx,
                            "EDIT md forge musicCard")
                            == 0,
                        "forge musicCard x0",
                        "\(diagCount(ctx, "EDIT md forge"))"))
                    out.assertions.append(a(
                        "not_md_editing",
                        ed.editingBlockId != pid,
                        "not editing \(pid)",
                        ed.editingBlockId ?? "nil"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // ── 公式回车改判（2026-12-08 用户裁
            // 定）：含公式段非空行回车续行留编
            // 辑态、空行回车才提交转渲染；未闭
            // 合 $ 不被补闭合（无拆段、无 delim
            // 记行）。
            UITestStep(
                kind: "invoke",
                label: "math para enter newline then empty commits") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = (ctx.store[
                        "paragraphIds"]
                        as? [String])?[safe: 5],
                      let block = ed.blocks.first(
                        where: { $0.id == pid })
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                UITestShared.feedBlockText(
                    ed, block, "$x$ 与 $y")
                ctx.poll(timeoutMs: 5000) {
                    ed.mdKind(for: block) != "none"
                        && row(pid) != nil
                } done: { ready in
                    guard ready,
                          let rowEntry = row(pid)
                    else {
                        out.ok = false
                        out.note = "md row not ready"
                        done(out)
                        return
                    }
                    let countBefore = ed.blocks.count
                    rowEntry.actions[
                        "beginMdEdit"]?(nil)
                    UITestShared.sendEnter(
                        ctx, ed, block) { sent in
                        guard sent else {
                            out.ok = false
                            out.note = "enter not sent"
                            done(out)
                            return
                        }
                        // 首回车：非空行续行，仍
                        // 编辑态、文本尾加换行。
                        ctx.poll(timeoutMs: 5000) {
                            block.text.hasSuffix("\n")
                                && ed.isMdEditing(block)
                        } done: { continued in
                            out.assertions.append(a(
                                "enter_continues_line",
                                continued,
                                "editing+newline",
                                block.text))
                            // 空行再回车：提交转渲染。
                            UITestShared.sendEnter(
                                ctx, ed, block) { _ in
                            ctx.poll(timeoutMs: 5000) {
                                ed.isMdPreview(block)
                            } done: { back in
                            out.assertions.append(a(
                                "empty_line_commits",
                                back, "preview",
                                "editing="
                                    + "\(ed.editingBlockId ?? "nil")"))
                            out.assertions.append(a(
                                "text_literal_unchanged",
                                block.text
                                    == "$x$ 与 $y\n",
                                "$x$ 与 $y\\n", block.text))
                            out.assertions.append(a(
                                "no_split",
                                ed.blocks.count
                                    == countBefore,
                                "\(countBefore)",
                                "\(ed.blocks.count)"))
                            out.assertions.append(a(
                                "no_delim_line",
                                diagCount(ctx,
                                    "EDIT delim")
                                    == 0,
                                "delim x0",
                                "\(diagCount(ctx, "EDIT delim"))"))
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                            }
                            }
                        }
                    }
                }
            },
            // ── 公式点按精确落点（公式源区间线
            // 2026-12-05，§5.9② 改判）：解析树
            // Math 段带 start/end 源区间，经视
            // 图同款区间入口（MdSegsView 点按
            // 面所调 beginMdEdit(mathStart:)）
            // 进编辑态，光标落被点段 TeX 区间
            // 内（start + 定界符长）。同 tex 两
            // 段重复出现时命中第二段本身——扫
            // 描首命中旧口径在此必红（负对照）。
            UITestStep(
                kind: "invoke",
                label: "math tap lands in tex range") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = (ctx.store[
                        "paragraphIds"]
                        as? [String])?[safe: 5],
                      let block = ed.blocks.first(
                        where: { $0.id == pid })
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                UITestShared.feedBlockText(
                    ed, block, "首 $$z$$ 与 $z$ 尾")
                ctx.poll(timeoutMs: 5000) {
                    ed.mdKind(for: block) != "none"
                        && row(pid) != nil
                } done: { ready in
                    guard ready else {
                        out.ok = false
                        out.note = "md row not ready"
                        done(out)
                        return
                    }
                    // 解析树全序收集带区间的
                    // Math 段（块级 Math 无
                    // start/end、不入列）。
                    var spans: [(start: Int, end: Int,
                                 display: Bool)] = []
                    func collect(_ nodes: [Any]) {
                        for n in nodes {
                            guard let d = n
                                as? [String: Any]
                            else { continue }
                            if let mv = d["Math"]
                                as? [String: Any],
                               let s = mv["start"]
                                as? Int,
                               let e = mv["end"]
                                as? Int {
                                spans.append((
                                    start: s, end: e,
                                    display: mv["display"]
                                        as? Bool ?? false))
                            }
                            for v in d.values {
                                if let arr = v
                                    as? [Any] {
                                    collect(arr)
                                } else if let sub = v
                                    as? [String: Any] {
                                    collect([sub])
                                }
                            }
                        }
                    }
                    collect(ed.mdBlocks(for: block))
                    out.assertions.append(a(
                        "spans_from_tree",
                        spans.count == 2
                            && spans.first?.start == 2
                            && spans.first?.end == 7
                            && spans.first?.display
                                == true
                            && spans.last?.start == 10
                            && spans.last?.end == 13
                            && spans.last?.display
                                == false,
                        "[(2,7,d),(10,13,i)]",
                        "\(spans)"))
                    guard spans.count == 2 else {
                        out.ok = false
                        done(out)
                        return
                    }
                    // 行内段（第二段、同 tex）：
                    // 落点 = 10 + 1 = 11 ∈ (10,13)。
                    ed.beginMdEdit(
                        block,
                        mathStart: spans[1].start,
                        openLen: 1, tex: "z")
                    out.assertions.append(a(
                        "inline_caret_in_range",
                        ed.pendingCaretOffset == 11
                            && ed.editingBlockId == pid
                            && !ed.focusCaretEnd,
                        "caret 11 editing \(pid)",
                        "caret "
                            + "\(ed.pendingCaretOffset ?? -1)"
                            + " editing "
                            + "\(ed.editingBlockId ?? "nil")"))
                    out.assertions.append(a(
                        "inline_diag",
                        diagCount(ctx,
                            "EDIT md enter \(pid) "
                                + "math@10+1") >= 1,
                        "math@10+1 x>=1",
                        "\(diagCount(ctx, "EDIT md enter"))"))
                    // display 段：落点 = 2 + 2 = 4。
                    ed.beginMdEdit(
                        block,
                        mathStart: spans[0].start,
                        openLen: 2, tex: "z")
                    out.assertions.append(a(
                        "display_caret_in_range",
                        ed.pendingCaretOffset == 4,
                        "caret 4",
                        "\(ed.pendingCaretOffset ?? -1)"))
                    out.assertions.append(a(
                        "display_diag",
                        diagCount(ctx,
                            "EDIT md enter \(pid) "
                                + "math@2+2") >= 1,
                        "math@2+2 x>=1",
                        "\(diagCount(ctx, "EDIT md enter"))"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            UITestShared.closeStep(),
        ]
    }
}

#endif

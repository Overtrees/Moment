// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · MD 双态逐项循环景 ──
// md_dual_state_cycles（audit_md_menu_census_
// 20261205 新立）：md_dual_state 主景只对
// todo 一项走完 forge/commit/回编辑全环，其
// 余菜单项无桥覆盖——本景逐项补齐：块级十
// 项 forge→回车 commit→点回编辑→往返逐字
// （列表/代码四项随 F10 改判走续项/续行→
// 空项/空行提交两拍、终态逐字同旧）；
// 脱骨架与 divider 语义；strip 全树走查的混
// 合块往返（标题+尾行/围栏+尾随段/嵌套列
// 表/单行公式）；callout 头/有序起始号/代
// 码围栏语言的同项幂等；勾选序号与解析对
// 齐（围栏内伪任务不入序、*/有序项可翻）；
// 行内八项选区套用；多段选区逐段套用。
// 驱动经具名入口与手势同体（applySlash 行
// 点按同体 / applySlashFromSelection /
// toggleMdTaskItem / beginMdEdit 行动作 /
// 委托链真发回车），触摸投递与键盘呈现不在
// 证据面（grades 同 Driver 注册文）。

import Foundation
import SwiftUI
import UIKit

enum UITestScenarioMdDualStateCycles {

    private static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    private static func row(
        _ id: String) -> UITestSurfaceEntry? {
        UITestRegistry.shared.entry(
            id: "editor.blockRow", instance: id)
    }

    private static func segOffset(
        _ tv: UITextView, _ blockId: String) -> Int {
        guard let rc = tv.delegate as? RunCoordinator,
              let seg = rc.runMap.segment(
                forBlockId: blockId)
        else { return 0 }
        return seg.range.location
    }

    private static func diagCount(
        _ ctx: UITestRunContext,
        _ pattern: String) -> Int {
        ctx.windowEntries().filter {
            $0.text.contains(pattern)
        }.count
    }

    /// 活 tv 聚焦 + 委托链真发回车（主景同路）。
    private static func sendEnter(
        _ ctx: UITestRunContext,
        _ ed: EditorModel, _ block: BlockState,
        done: @escaping (Bool) -> Void) {
        ctx.poll(timeoutMs: 5000) {
            ed.tvForBlock(block.id) != nil
        } done: { ready in
            guard ready,
                  let tv = ed.tvForBlock(block.id)
            else { done(false); return }
            _ = tv.becomeFirstResponder()
            ctx.poll(timeoutMs: 5000) {
                tv.isFirstResponder
            } done: { focused in
                guard focused else {
                    done(false); return
                }
                ctx.poll(timeoutMs: 5000) {
                    if tv.text == block.text {
                        return true
                    }
                    guard let rc = tv.delegate
                            as? RunCoordinator,
                          let seg = rc.runMap.segment(
                              forBlockId: block.id)
                    else { return false }
                    return (tv.textStorage.string
                        as NSString).substring(
                            with: seg.range)
                        == block.text
                } done: { _ in
                ctx.poll(timeoutMs: 5000) {
                    ed.editingBlockId == block.id
                } done: { _ in
                // 光标落目标段段尾（游程串末非本
                // 段尾，恒认段界——主景同口径）。
                var caret = tv.textStorage.length
                if let rc = tv.delegate
                    as? RunCoordinator,
                   let seg = rc.runMap.segment(
                       forBlockId: block.id) {
                    caret = seg.range.location
                        + seg.range.length
                }
                tv.selectedRange = NSRange(
                    location: caret, length: 0)
                UITestScenarioUndoRedo
                    .typeViaDelegateChain(tv, "\n")
                done(true)
                }
                }
            }
        }
    }

    /// 一项块级循环：喂「/」→ applySlash
    /// （行点按同体）→ 编辑态骨架 → 真链键
    /// 入种子文逐字（线 Y 改判：段内有他文
    /// 走行内原子，forge 面以空段选入锁之）
    /// → 真发回车 commit → 渲染态 + 逐字 →
    /// 行动作回编辑 → 逐字 → commitMdEdit
    /// 复位。
    /// F10 改判（audit_md_menu_census_
    /// 20261205 F10、用户 2026-12-05 22:22
    /// 裁）：列表三项与代码项的回车改两拍——
    /// 列表非空项第一拍续项（负对照：不提
    /// 交）、续出的空项第二拍删行提交；代码
    /// 第一拍在围栏行续行（文本尾随换行）、
    /// 第二拍在尾随空行提交。其余项一拍提交。
    private static func forgeCycle(
        _ ctx: UITestRunContext,
        _ ed: EditorModel, _ block: BlockState,
        _ cases: [(act: String, want: String)],
        _ idx: Int,
        _ acc: [UITestAssertion],
        _ done: @escaping ([UITestAssertion])
            -> Void) {
        if idx >= cases.count {
            done(acc)
            return
        }
        let c = cases[idx]
        var acc = acc
        // 空段首插产原子集（quote/callout/
        // code/math）：空段选入产原子非骨架，
        // forge 面改整段选区入口（种子文全选
        // 回 forge），余项空段选入 + 键入。
        if EditorModel.emptyHeadAtomActs
            .contains(c.act) {
            selectForge(ctx, ed, block,
                        "种子文", c.act) {
                var acc = acc
                acc.append(a(
                    "forge_\(c.act)_editing",
                    ed.isMdEditing(block), "editing",
                    "editing="
                        + "\(ed.editingBlockId ?? "nil")"))
                acc.append(a(
                    "forge_\(c.act)_text",
                    block.text == c.want, c.want,
                    block.text))
                proceed(acc)
            }
            return
        }
        UITestShared.feedBlockText(
            ed, block, "/")
        ed.applySlash(c.act)
        acc.append(a(
            "forge_\(c.act)_editing",
            ed.isMdEditing(block), "editing",
            "editing="
                + "\(ed.editingBlockId ?? "nil")"))
        // 骨架落定后真链键入种子文（落点 =
        // 骨架内容位：单行项段尾、围栏项内容
        // 行首）。
        ctx.poll(timeoutMs: 5000) {
            guard let t = ed.tvForBlock(block.id)
            else { return false }
            if t.text == block.text { return true }
            guard let rc = t.delegate
                as? RunCoordinator,
                  let seg = rc.runMap.segment(
                      forBlockId: block.id)
            else { return false }
            return (t.textStorage.string
                as NSString).substring(
                    with: seg.range) == block.text
        } done: { converged in
            guard let tv = ed.tvForBlock(block.id)
            else {
                var acc = acc
                acc.append(a(
                    "forge_\(c.act)_text", false,
                    c.want, "tv missing"))
                done(acc)
                return
            }
            _ = tv.becomeFirstResponder()
            ctx.poll(timeoutMs: 5000) {
                tv.isFirstResponder
            } done: { focused in
                if converged, focused {
                    let caretInBlock: Int
                    switch c.act {
                    case "codeBlock": caretInBlock = 4
                    case "mathBlock": caretInBlock = 3
                    default:
                        caretInBlock = (block.text
                            as NSString).length
                    }
                    tv.selectedRange = NSRange(
                        location: segOffset(
                            tv, block.id)
                            + caretInBlock,
                        length: 0)
                    UITestScenarioUndoRedo
                        .typeViaDelegateChain(
                            tv, "种子文")
                }
                ctx.poll(timeoutMs: 5000) {
                    block.text == c.want
                } done: { typed in
                    var acc = acc
                    acc.append(a(
                        "forge_\(c.act)_text",
                        typed && block.text == c.want,
                        c.want, block.text))
                    proceed(acc)
                }
            }
        }
        // 提交收尾（两路共用）：等渲染态 →
        // 逐字 → 行动作回编辑 → 复位 → 次项。
        func finish(_ accIn: [UITestAssertion],
                    _ finalText: String) {
            ctx.poll(timeoutMs: 5000) {
                ed.isMdPreview(block)
            } done: { back in
                var acc2 = accIn
                acc2.append(a(
                    "commit_\(c.act)_preview",
                    back, "preview",
                    "editing="
                        + "\(ed.editingBlockId ?? "nil")"
                        + " focus="
                        + "\(ed.focusBlockId ?? "nil")"
                        + " kind="
                        + ed.mdKind(for: block)))
                acc2.append(a(
                    "commit_\(c.act)_verbatim",
                    block.text == finalText,
                    finalText, block.text))
                row(block.id)?.actions[
                    "beginMdEdit"]?(nil)
                acc2.append(a(
                    "reenter_\(c.act)_editing",
                    ed.isMdEditing(block)
                        && block.text == finalText,
                    "editing + \(finalText)",
                    "editing="
                        + "\(ed.editingBlockId ?? "nil")"
                        + " text=" + block.text))
                ed.commitMdEdit(block)
                forgeCycle(ctx, ed, block, cases,
                           idx + 1, acc2, done)
            }
        }
        // F10 两拍项的续形后缀（列表 = 换行 +
        // 次项骨架；代码 = 尾随换行）。
        func proceed(_ acc: [UITestAssertion]) {
        let contSuffix: String?
        switch c.act {
        case "bulletList": contSuffix = "\n- "
        case "numberList": contSuffix = "\n2. "
        case "todo": contSuffix = "\n- [ ] "
        case "codeBlock", "mathBlock":
            contSuffix = "\n"
        default: contSuffix = nil
        }
        sendEnter(ctx, ed, block) { sent in
            guard sent else {
                var fail = acc
                fail.append(a(
                    "enter_sent_\(c.act)", false,
                    "sent", "not sent"))
                done(fail)
                return
            }
            guard let suffix = contSuffix else {
                finish(acc, c.want)
                return
            }
            var acc1 = acc
            let continued = c.want + suffix
            let route = ctx.windowEntries().last {
                $0.text.contains("EDIT md route")
            }?.text ?? "no-route"
            acc1.append(a(
                "continue_\(c.act)_text",
                block.text == continued,
                continued,
                block.text + " | " + route))
            acc1.append(a(
                "continue_\(c.act)_still_editing",
                ed.isMdEditing(block), "editing",
                "editing="
                    + "\(ed.editingBlockId ?? "nil")"
                    + " focus="
                    + "\(ed.focusBlockId ?? "nil")"
                    + " kind=" + ed.mdKind(for: block)))
            // 视图与模型收敛后发第二拍（空项/
            // 空行提交；收敛认段文本同值）。
            ctx.poll(timeoutMs: 5000) {
                guard let t = ed.tvForBlock(block.id)
                else { return false }
                if t.text == block.text { return true }
                guard let rc = t.delegate
                    as? RunCoordinator,
                      let seg = rc.runMap.segment(
                          forBlockId: block.id)
                else { return false }
                return (t.textStorage.string
                    as NSString).substring(
                        with: seg.range) == block.text
            } done: { converged in
                guard converged else {
                    var fail = acc1
                    fail.append(a(
                        "continue_\(c.act)_converged",
                        false, "tv==model",
                        "tv diverged"))
                    done(fail)
                    return
                }
                sendEnter(ctx, ed, block) { sent2 in
                    guard sent2 else {
                        var fail = acc1
                        fail.append(a(
                            "enter2_sent_\(c.act)",
                            false, "sent", "not sent"))
                        done(fail)
                        return
                    }
                    finish(acc1,
                           c.act == "codeBlock"
                            || c.act == "mathBlock"
                            ? continued : c.want)
                }
            }
        }
        }
    }

    /// 整段选区 forge（线 Y 改判）：strip 往
    /// 返与同项幂等锁 forge 剥骨架面——段内
    /// 有他文时 token 入口走行内原子，整段选
    /// 区入口回 forge（分流单点同口径），以
    /// 真选区 + 选区入口驱动。seed 尾随 token
    /// 斜杠在此剥除（选区入口零长 token）。
    private static func selectForge(
        _ ctx: UITestRunContext,
        _ ed: EditorModel, _ block: BlockState,
        _ seed: String, _ act: String,
        _ done: @escaping () -> Void) {
        let body = seed.hasSuffix("/")
            ? String(seed.dropLast()) : seed
        UITestShared.feedBlockText(ed, block, body)
        // 预览源段先回编辑面（点按同体入口），
        // 再整段选区走选区入口。
        ed.beginMdEdit(block)
        ctx.poll(timeoutMs: 5000) {
            guard let tv = ed.tvForBlock(block.id),
                  tv.isFirstResponder
            else { return false }
            if tv.text == block.text { return true }
            guard let rc = tv.delegate
                as? RunCoordinator,
                  let seg = rc.runMap.segment(
                      forBlockId: block.id)
            else { return false }
            return seg.range.length
                == (block.text as NSString).length
        } done: { ready in
            if ready,
               let tv = ed.tvForBlock(block.id) {
                tv.selectedRange = NSRange(
                    location: segOffset(tv, block.id),
                    length: (block.text as NSString)
                        .length)
                ed.applySlashFromSelection(act)
            }
            done()
        }
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            // ── 块级十项全环（主景只覆盖 todo，
            // 本步逐项补齐 forge/commit/回编
            // 辑/往返逐字）。
            UITestStep(
                kind: "invoke",
                label: "block act cycles") {
                ctx, done in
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
                ctx.store["cycleBlockId"] = pid
                let cases: [(act: String,
                              want: String)] = [
                    ("heading1", "# 种子文"),
                    ("heading2", "## 种子文"),
                    ("heading3", "### 种子文"),
                    ("quote", "> 种子文"),
                    ("bulletList", "- 种子文"),
                    ("numberList", "1. 种子文"),
                    ("todo", "- [ ] 种子文"),
                    ("callout", "> [!NOTE] 种子文"),
                    ("codeBlock", "```\n种子文\n```"),
                    ("mathBlock", "$$\n种子文\n$$"),
                ]
                forgeCycle(ctx, ed, block, cases, 0,
                           []) { assertions in
                    out.assertions = assertions
                    out.ok = assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // ── 脱骨架与 divider：标题源套
            // paragraph 回纯文本（kind=none）；
            // divider 选即渲染（改判血统：旧锁
            // divider_editing 锁选后入编辑态、
            // 回车 commit 才渲染，与 Web ops.rs
            // divider 特例分叉——现锁选即
            // preview + 尾随空段承接光标、已有
            // 空段复用不重复插）。
            UITestStep(
                kind: "invoke",
                label: "detach and divider") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = ctx.store[
                        "cycleBlockId"] as? String,
                      let block = ed.blocks.first(
                        where: { $0.id == pid })
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                UITestShared.feedBlockText(
                    ed, block, "# 种子文/")
                ed.applySlash("paragraph")
                out.assertions.append(a(
                    "detach_text",
                    block.text == "种子文",
                    "种子文", block.text))
                out.assertions.append(a(
                    "detach_kind_none",
                    ed.mdKind(for: block) == "none",
                    "none",
                    ed.mdKind(for: block)))
                ed.commitMdEdit(block)
                // 线 Y 改判：段内有他文时 divider
                // 走行内原子，选即渲染面以空段锁之。
                UITestShared.feedBlockText(
                    ed, block, "/")
                ed.applySlash("divider")
                out.assertions.append(a(
                    "divider_text",
                    block.text == "---",
                    "---", block.text))
                // 选即 preview（不进编辑态）：
                // editing/focus 均不落本块。
                out.assertions.append(a(
                    "divider_preview_immediate",
                    ed.isMdPreview(block)
                        && !ed.isMdEditing(block),
                    "preview",
                    "kind="
                        + ed.mdKind(for: block)
                        + " editing="
                        + (ed.editingBlockId
                            ?? "nil")))
                // 尾随空段承接光标：紧邻下一块
                // 为空段且焦点落之。
                let bi = ed.blocks.firstIndex(
                    where: { $0 === block })
                let trail = bi.flatMap {
                    $0 + 1 < ed.blocks.count
                        ? ed.blocks[$0 + 1] : nil
                }
                out.assertions.append(a(
                    "divider_trail_focus",
                    trail?.type == "paragraph"
                        && trail?.text.isEmpty
                            == true
                        && ed.focusBlockId
                            == trail?.id,
                    "empty trail focused",
                    "trail="
                        + (trail?.id ?? "nil")
                        + " focus="
                        + (ed.focusBlockId
                            ?? "nil")))
                out.assertions.append(a(
                    "divider_diag",
                    diagCount(
                        ctx, "immediate-render")
                        >= 1,
                    "immediate-render diag",
                    "missing"))
                // 已有空段复用：同块再选 divider
                // 不新增块、焦点仍落同一尾随段。
                let countBefore = ed.blocks.count
                UITestShared.feedBlockText(
                    ed, block, "/")
                ed.applySlash("divider")
                out.assertions.append(a(
                    "divider_trail_reused",
                    ed.blocks.count == countBefore
                        && ed.focusBlockId
                            == trail?.id
                        && ed.isMdPreview(block),
                    "reuse trail",
                    "count="
                        + "\(ed.blocks.count)"
                        + "/\(countBefore)"
                        + " focus="
                        + (ed.focusBlockId
                            ?? "nil")))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            // ── strip 全树走查往返（混合块三
            // 路 + 单行公式）：换项不丢内容、
            // 不漏骨架。
            UITestStep(
                kind: "invoke",
                label: "strip mixed roundtrips") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = ctx.store[
                        "cycleBlockId"] as? String,
                      let block = ed.blocks.first(
                        where: { $0.id == pid })
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                let cases: [(String, String,
                              String, String)] = [
                    // 标题 + 尾行（kind=rich）：
                    // 套引用——旧骨架不漏成字面。
                    ("mixed_heading_tail",
                     "# 甲\n乙/", "quote",
                     "> 甲\n> 乙"),
                    // 围栏 + 尾随段（kind=code）：
                    // 套普通文本——尾巴不丢、围
                    // 栏剥净。
                    ("mixed_fence_tail",
                     "```\nx\n```\n尾巴/",
                     "paragraph", "x\n尾巴"),
                    // 嵌套列表：套标题——嵌套项
                    // 内容不丢（摊平进行集）。
                    ("mixed_nested_list",
                     "- 甲\n  - 嵌乙/",
                     "heading1", "# 甲\n嵌乙"),
                    // 单行块级公式：重套公式块
                    // ——不产嵌套围栏坏形。
                    ("mixed_single_math",
                     "$$x$$/", "mathBlock",
                     "$$\nx\n$$"),
                ]
                func run(_ idx: Int) {
                    guard idx < cases.count else {
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                        return
                    }
                    let c = cases[idx]
                    selectForge(ctx, ed, block,
                                c.1, c.2) {
                        out.assertions.append(a(
                            c.0, block.text == c.3,
                            c.3, block.text))
                        ed.commitMdEdit(block)
                        run(idx + 1)
                    }
                }
                run(0)
            },
            // ── 同项幂等三件：callout 头（样
            // 式 + 自定义标题）、有序起始号、
            // 代码围栏语言——重选同项逐字不
            // 变。
            UITestStep(
                kind: "invoke",
                label: "reforge idempotent headers") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = ctx.store[
                        "cycleBlockId"] as? String,
                      let block = ed.blocks.first(
                        where: { $0.id == pid })
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                let cases: [(String, String,
                              String)] = [
                    ("callout_header_kept",
                     "> [!WARNING] 标题\n> 正文/",
                     "callout"),
                    ("ordered_start_kept",
                     "5. 甲\n6. 乙/", "numberList"),
                    ("code_fence_lang_kept",
                     "```swift\nlet a\n```/",
                     "codeBlock"),
                ]
                func run(_ idx: Int) {
                    guard idx < cases.count else {
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                        return
                    }
                    let c = cases[idx]
                    let want = String(c.1.dropLast())
                    selectForge(ctx, ed, block,
                                c.1, c.2) {
                        out.assertions.append(a(
                            c.0, block.text == want,
                            want, block.text))
                        ed.commitMdEdit(block)
                        run(idx + 1)
                    }
                }
                run(0)
            },
            // ── 勾选序号与解析对齐：围栏内伪
            // 任务不入序（翻序 1 = 有序项、围
            // 栏行逐字不动）；*/有序项可翻
            // （旧扫描恒 miss/错位）。
            UITestStep(
                kind: "invoke",
                label: "toggle scan aligns parse") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = ctx.store[
                        "cycleBlockId"] as? String,
                      let block = ed.blocks.first(
                        where: { $0.id == pid })
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                let seed = "- [ ] 甲\n\n```\n"
                    + "- [ ] 代码\n```\n\n"
                    + "1. [ ] 序\n\n* [ ] 星"
                UITestShared.feedBlockText(
                    ed, block, seed)
                ed.toggleMdTaskItem(block, ordinal: 1)
                out.assertions.append(a(
                    "ordered_flips_not_fence",
                    block.text
                        == seed.replacingOccurrences(
                            of: "1. [ ] 序",
                            with: "1. [x] 序"),
                    "1. [x] 序 + 围栏不动",
                    block.text))
                ed.toggleMdTaskItem(block, ordinal: 0)
                ed.toggleMdTaskItem(block, ordinal: 2)
                out.assertions.append(a(
                    "bullet_and_star_flip",
                    block.text.contains("- [x] 甲")
                        && block.text
                            .contains("* [x] 星")
                        && block.text
                            .contains("- [ ] 代码"),
                    "甲/星已勾 + 代码未动",
                    block.text))
                ed.commitMdEdit(block)
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            // ── 行内八项选区套用：标记四项与
            // 字面项同走字面定界符包裹（轮4
            // 载体统一字面标记、InlineDerive
            // 恒涂呈现，线 Y 改判锁现行载体；
            // 含原子段落 runs 标记由原子段景
            // 锁）、link 经表单提交挂链；文本
            // 除包裹外逐字不变。
            UITestStep(
                kind: "invoke",
                label: "inline act cycles") {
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
                    // feedBlockText 只写模型、
                    // storage 与 runMap 同步陈
                    // 旧（持焦且签名未变时重载
                    // 门挡 present，判别账 §3.2
                    // 续定）：feed 后经呈现单点
                    // 按模型重建段界（与真键入
                    // didChange 同步等价、光标
                    // 不投递），select 前认段长
                    // == 模型 UTF16 长且
                    // segOffset 连续两拍稳定；
                    // 不认 storage 段串。逐项链
                    // 式推进。
                    func select() {
                        tv.selectedRange = NSRange(
                            location: segOffset(
                                tv, pid),
                            length: 2)
                    }
                    func actStep(
                        _ act: String,
                        _ body: @escaping () -> Void,
                        _ next: @escaping () -> Void) {
                        UITestShared.feedBlockText(
                            ed, block, "种子文")
                        if let rc = tv.delegate
                            as? RunCoordinator {
                            rc.presentFromModel(
                                reason: "uitest-feed",
                                deliverCaret: false)
                        }
                        var lastOffset: Int? = nil
                        var stableBeats = 0
                        var segLen = -1
                        var modelLen = -1
                        var segOff = -1
                        ctx.poll(timeoutMs: 5000) {
                            modelLen = (block.text
                                as NSString).length
                            guard let rc = tv.delegate
                                    as? RunCoordinator,
                                  let seg = rc.runMap
                                    .segment(
                                        forBlockId: pid)
                            else {
                                segLen = -1
                                segOff = -1
                                stableBeats = 0
                                lastOffset = nil
                                return false
                            }
                            segLen = seg.range.length
                            segOff = seg.range.location
                            guard seg.range.length
                                    == modelLen
                            else {
                                stableBeats = 0
                                lastOffset = nil
                                return false
                            }
                            if lastOffset
                                == seg.range.location {
                                stableBeats += 1
                            } else {
                                lastOffset
                                    = seg.range.location
                                stableBeats = 1
                            }
                            return stableBeats >= 2
                        } done: { ok in
                            out.assertions.append(a(
                                "inline_\(act)"
                                + "_runmap_converged",
                                ok,
                                "runMap segLen == "
                                + "model UTF16 len, "
                                + "segOffset stable x2",
                                "segLen=\(segLen) "
                                + "modelLen=\(modelLen) "
                                + "segOffset=\(segOff) "
                                + "stable=\(stableBeats)"))
                            select()
                            body()
                            next()
                        }
                    }
                    let wraps: [(String, String)] = [
                        ("bold", "**种子**文"),
                        ("italic", "*种子*文"),
                        ("code", "`种子`文"),
                        ("strikethrough",
                         "~~种子~~文"),
                        ("highlight", "==种子==文"),
                        ("hashtag", "#种子文"),
                    ]
                    func runWraps(_ i: Int) {
                        if i >= wraps.count {
                            formulaStep()
                            return
                        }
                        let (act, want) = wraps[i]
                        actStep(act, {
                            ed.applySlashFromSelection(
                                act)
                            out.assertions.append(a(
                                "inline_\(act)_wrapped",
                                block.text == want,
                                want,
                                "\(block.runs)"))
                        }) { runWraps(i + 1) }
                    }
                    func formulaStep() {
                        // formula 部分选区走行内
                        // 原子（原子期分流）：选区
                        // 文入原子正文、占位格承
                        // 位、余文逐字。
                        actStep("formula", {
                            ed.applySlashFromSelection(
                                "formula")
                            let atom = block.runs
                                .first {
                                    ($0["_atom"] as?
                                        [String: Any])
                                        != nil
                                }?["_atom"]
                                as? [String: Any]
                            out.assertions.append(a(
                                "inline_formula_atom",
                                atom != nil
                                    && BlockState
                                        .atomPlainText(
                                            atom ?? [:])
                                        == "种子"
                                    && block.text
                                        == BlockState
                                            .atomPlaceholder
                                            + "文",
                                "formula atom 种子 + ￼文",
                                "\(block.runs)"))
                        }) { linkStep() }
                    }
                    func linkStep() {
                        actStep("link", {
                            ed.applySlashFromSelection(
                                "link")
                            let opened = ed
                                .linkFormBlockId == pid
                            let applied = opened
                                && ed.applyLink(
                                    url: "https://example.com")
                            out.assertions.append(a(
                                "inline_link_applied",
                                applied
                                    && block.runs
                                        .contains {
                                            ($0["text"]
                                                as? String)
                                                == "种子"
                                                && ($0["_link"]
                                                    as? String)
                                                    == "https://example.com"
                                        }
                                    && block.text
                                        == "种子文",
                                "_link on 种子",
                                "\(block.runs)"))
                            out.assertions.append(a(
                                "link_diag_logged",
                                diagCount(ctx,
                                    "EDIT md link apply")
                                    >= 1,
                                "EDIT md link apply x1",
                                "\(diagCount(ctx, "EDIT md link"))"))
                        }) {
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                        }
                    }
                    runWraps(0)
                }
            },
            // ── 多段选区逐段套用（17:07 裁
            // 定）：选区跨两段 → 两段同套标
            // 题、编辑态落首段、span 记行在
            // 位（旧形态只套首段）。
            UITestStep(
                kind: "invoke",
                label: "span apply across paragraphs") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pids = ctx.store[
                        "paragraphIds"] as? [String],
                      let pid1 = pids[safe: 1],
                      let pid2 = pids[safe: 2],
                      let b1 = ed.blocks.first(
                        where: { $0.id == pid1 }),
                      let b2 = ed.blocks.first(
                        where: { $0.id == pid2 }),
                      let tv = ed.tvForBlock(pid1)
                else {
                    out.ok = false
                    out.note = "fixture block missing"
                    done(out)
                    return
                }
                UITestShared.feedBlockText(
                    ed, b1, "甲段")
                UITestShared.feedBlockText(
                    ed, b2, "乙段")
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
                    let lo = segOffset(tv, pid1)
                    let hi = segOffset(tv, pid2) + 2
                    tv.selectedRange = NSRange(
                        location: lo,
                        length: hi - lo)
                    ed.applySlashFromSelection(
                        "heading1")
                    out.assertions.append(a(
                        "span_both_forged",
                        b1.text == "# 甲段"
                            && b2.text == "# 乙段",
                        "# 甲段 + # 乙段",
                        "\(b1.text) | \(b2.text)"))
                    out.assertions.append(a(
                        "span_editing_first",
                        ed.editingBlockId == pid1,
                        pid1,
                        ed.editingBlockId ?? "nil"))
                    out.assertions.append(a(
                        "span_logged",
                        diagCount(ctx,
                            "EDIT md apply span "
                            + "heading1 units=2") >= 1,
                        "span units=2 x1",
                        "\(diagCount(ctx, "EDIT md apply span"))"))
                    ed.commitMdEdit(b1)
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
        ]
    }
}

// 双态主景 helper（SZ216 拆分迁入：主景文件
// 超 1000 行上限，断言/行查/段偏/Diag 计数
// 四 helper 随 extension 落本册，行为不变）。
extension UITestScenarioMdDualState {
    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func row(
        _ id: String) -> UITestSurfaceEntry? {
        UITestRegistry.shared.entry(
            id: "editor.blockRow", instance: id)
    }

    static func segOffset(
        _ tv: UITextView, _ blockId: String) -> Int {
        guard let rc = tv.delegate as? RunCoordinator,
              let seg = rc.runMap.segment(
                forBlockId: blockId)
        else { return 0 }
        return seg.range.location
    }

    static func diagCount(
        _ ctx: UITestRunContext,
        _ pattern: String) -> Int {
        ctx.windowEntries().filter {
            $0.text.contains(pattern)
        }.count
    }

}

// 安全下标（夹具段序读取）：越界回 nil 走步
// 内 missing 支，不硬崩。模块级共享（Cycles 景同
// 用，不加 private——文件级可见跨文件即报 label 错）。
extension Array {
    subscript(safe i: Int) -> Element? {
        indices.contains(i) ? self[i] : nil
    }
}
#endif

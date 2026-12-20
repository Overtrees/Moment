// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
import UIKit

// 回车拆段场景 enter_split（fix_run_decor_
// carrier_20261205 新立，R51）：普通段落回车
// 的呈现收敛硬门——120 装机实报「回车不换
// 行」的桥侧复刻面。经委托链真发回车（与键
// 盘同序：shouldChange → splitBlock → 呈现
// 单点），断言三层同拍：模型拆段、Diag 呈现
// 行（EDIT run present split）、游程串内容与
// 落点。负对照 = Shift 软换行不拆块（同键不
// 同支，防回车支误吞/误拆）。

enum UITestScenarioEnterSplit {

    private static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    private static func liveTV(
        _ ctx: UITestRunContext
    ) -> (EditorModel, BlockState, EditorTextView)? {
        guard let ed = UITestShared.seatedEditor(ctx),
              let block = ed.blocks.first(
                where: { $0.type == "paragraph" }),
              let tv = ed.tvForBlock(block.id)
        else { return nil }
        return (ed, block, tv)
    }

    private static func segOffset(
        _ tv: UITextView, _ blockId: String) -> Int {
        guard let rc = tv.delegate as? RunCoordinator,
              let seg = rc.runMap.segment(
                forBlockId: blockId)
        else { return 0 }
        return seg.range.location
    }

    private static func presentLines(
        _ ctx: UITestRunContext,
        _ reason: String) -> Int {
        ctx.windowEntries().filter {
            $0.text.hasPrefix(
                "EDIT run present " + reason)
        }.count
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            // 步 2：段末键入两字（基线文本记账，
            // 夹具段已有文本不碍判读）。
            UITestStep(
                kind: "invoke",
                label: "type two chars") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let (ed, block, tv) = liveTV(ctx)
                else {
                    out.ok = false
                    out.note = "live tv unavailable"
                    done(out)
                    return
                }
                ctx.store["srcBlockId"] = block.id
                ctx.store["baseText"] = block.text
                ctx.store["blocksBefore"] =
                    ed.blocks.count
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
                        location: segOffset(tv, block.id)
                            + (block.text as NSString)
                                .length,
                        length: 0)
                    UITestScenarioUndoRedo
                        .typeViaDelegateChain(tv, "甲乙")
                    out.assertions.append(a(
                        "model_text_appended",
                        block.text.hasSuffix("甲乙"),
                        "…甲乙", block.text))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 步 3：光标落两字之间真发回车——模
            // 型拆段 + 呈现行 + 游程串 + 落点四锚。
            UITestStep(
                kind: "invoke",
                label: "enter splits run") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let (ed, block, tv) = liveTV(ctx)
                else {
                    out.ok = false
                    out.note = "live tv unavailable"
                    done(out)
                    return
                }
                let base = ctx.store["baseText"]
                    as? String ?? ""
                let before = ctx.store["blocksBefore"]
                    as? Int ?? ed.blocks.count
                tv.selectedRange = NSRange(
                    location: segOffset(tv, block.id)
                        + (base as NSString).length + 1,
                    length: 0)
                UITestScenarioUndoRedo
                    .typeViaDelegateChain(tv, "\n")
                ctx.poll(timeoutMs: 5000) {
                    ed.blocks.count == before + 1
                        && presentLines(ctx, "split")
                            >= 1
                } done: { presented in
                    let idx = ed.blocks.firstIndex(
                        where: { $0 === block }) ?? -1
                    let tail = idx >= 0
                        && idx + 1 < ed.blocks.count
                        ? ed.blocks[idx + 1] : nil
                    out.assertions.append(a(
                        "split_presented", presented,
                        "blocks+1 ∧ present split ≥1",
                        "blocks=\(ed.blocks.count)/"
                            + "\(before) present="
                            + "\(presentLines(ctx, "split"))"))
                    out.assertions.append(a(
                        "head_tail_texts",
                        block.text == base + "甲"
                            && tail?.text == "乙",
                        "\(base)甲 | 乙",
                        "\(block.text) | "
                            + "\(tail?.text ?? "none")"))
                    if let tail {
                        ctx.store["tailBlockId"] = tail.id
                        let joined = tv.textStorage
                            .string
                        out.assertions.append(a(
                            "run_storage_joined",
                            joined.contains(base + "甲")
                                && joined.contains("乙"),
                            "storage ∋ 甲段 ∧ 乙段",
                            joined))
                        // 落点认会话落地（focus 意图
                        // 投递后退役、恒 nil 不作判据）。
                        out.assertions.append(a(
                            "focus_on_tail",
                            ed.editingBlockId == tail.id
                                || ed.focusBlockId
                                    == tail.id,
                            tail.id,
                            "editing="
                                + "\(ed.editingBlockId ?? "nil")"
                                + " focus="
                                + "\(ed.focusBlockId ?? "none")"))
                        out.assertions.append(a(
                            "caret_at_tail_start",
                            tv.selectedRange.location
                                == segOffset(tv, tail.id)
                                && tv.selectedRange
                                    .length == 0,
                            "caret=\(segOffset(tv, tail.id))",
                            "caret=\(tv.selectedRange.location)"))
                    }
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 步 3.4（fix_plain_text_enter_sync
            // 行为锁）：尾段活串直写一字不发 did-
            // Change（未同步原生写入在途形态）后
            // 真发回车——分发前冲刷须保字拆段、
            // 会话同拍落新段；新空段 typing 不携
            // 空段钳制、组字平移认新段（源段段长
            // 不涨）、提交入新段；拾起框短行内收
            // 放开（框宽=墨宽+24、右内收越 -48）。
            UITestStep(
                kind: "invoke",
                label: "unsynced enter compose land") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let tailId = ctx.store[
                        "tailBlockId"] as? String,
                      let tail = ed.blocks.first(
                        where: { $0.id == tailId }),
                      let tv = ed.tvForBlock(tailId),
                      let rc = tv.delegate
                        as? RunCoordinator
                else {
                    out.ok = false
                    out.note = "tail tv unavailable"
                    done(out)
                    return
                }
                _ = tv.becomeFirstResponder()
                let caret = segOffset(tv, tailId)
                    + (tail.text as NSString).length
                tv.selectedRange = NSRange(
                    location: caret, length: 0)
                // 未同步写入：活串落字+光标前移，
                // 不调 didChange、无 pendingEdit 账。
                tv.textStorage.replaceCharacters(
                    in: NSRange(location: caret,
                                length: 0),
                    with: "丙")
                tv.selectedRange = NSRange(
                    location: caret + 1, length: 0)
                UITestScenarioUndoRedo
                    .typeViaDelegateChain(tv, "\n")
                let idx = ed.blocks.firstIndex(
                    where: { $0 === tail }) ?? -1
                let nb = idx >= 0
                    && idx + 1 < ed.blocks.count
                    ? ed.blocks[idx + 1] : nil
                out.assertions.append(a(
                    "unsynced_char_kept",
                    tail.text.hasSuffix("乙丙")
                        && nb?.text == "",
                    "…乙丙 | 空",
                    "\(tail.text) | "
                        + "\(nb?.text ?? "none")"))
                // 会话落地认 editingBlockId（focus
                // 意图投递后退役、不作判据）。
                out.assertions.append(a(
                    "session_landed_on_new",
                    nb != nil
                        && ed.editingBlockId == nb?.id,
                    nb?.id ?? "none",
                    "editing="
                        + "\(ed.editingBlockId ?? "nil")"))
                let diag = ctx.windowEntries()
                    .map { $0.text }
                out.assertions.append(a(
                    "flush_enter_logged",
                    diag.contains {
                        $0.hasPrefix(
                            "EDIT run flush-enter")
                    }
                        && diag.contains {
                            $0.hasPrefix(
                                "EDIT session land")
                        },
                    "flush-enter ∧ session land",
                    diag.filter {
                        $0.contains("flush")
                            || $0.contains(
                                "session land")
                    }.joined(separator: " | ")))
                if let nb {
                    ctx.store["tailBlockId"] = nb.id
                    let ps = tv.typingAttributes[
                        .paragraphStyle]
                        as? NSParagraphStyle
                    out.assertions.append(a(
                        "typing_no_empty_clamp",
                        ps != nil
                            && ps!.maximumLineHeight
                                == 0
                            && ps!.lineHeightMultiple
                                > 1,
                        "maxLine=0 multiple>1",
                        "maxLine="
                            + "\(ps?.maximumLineHeight ?? -1)"
                            + " multiple="
                            + "\(ps?.lineHeightMultiple ?? -1)"))
                    let tailLenBefore = rc.runMap
                        .segment(forBlockId: tailId)?
                        .range.length ?? -1
                    tv.setMarkedText(
                        "zhong",
                        selectedRange: NSRange(
                            location: 5, length: 0))
                    let nbLen = rc.runMap.segment(
                        forBlockId: nb.id)?
                        .range.length ?? -1
                    let tailLenAfter = rc.runMap
                        .segment(forBlockId: tailId)?
                        .range.length ?? -1
                    out.assertions.append(a(
                        "compose_shift_cursor_seg",
                        nbLen == 5
                            && tailLenAfter
                                == tailLenBefore
                            && ed.editingBlockId
                                == nb.id,
                        "nbLen=5 tailLen不变",
                        "nbLen=\(nbLen) tail="
                            + "\(tailLenBefore)->"
                            + "\(tailLenAfter)"))
                    tv.insertText("中")
                    out.assertions.append(a(
                        "compose_commit_new_seg",
                        nb.text == "中"
                            && tail.text
                                .hasSuffix("乙丙"),
                        "中 | …乙丙",
                        "\(nb.text) | \(tail.text)"))
                }
                // 期望出 DragLift 留白令牌派生
                // （线 BU 锁行为改判）：框宽恒 =
                // 墨宽+2*previewPadH、trailing
                // 恒 = padH-(盒宽-墨右缘)，且
                // 内收越过旧钳制 -4*padH。
                let ink = CGRect(x: 0, y: 15,
                                 width: 60,
                                 height: 20)
                let box = CGSize(width: 337,
                                 height: 44)
                let ins = DragLift.frameInsets(
                    ink: ink, box: box)
                let padH = DragLift.previewPadH
                let expTrailing = padH
                    - (box.width - ink.maxX)
                let expW = ink.width + 2 * padH
                out.assertions.append(a(
                    "pickup_short_line_inset_open",
                    abs(ins.trailing - expTrailing)
                        < 0.5
                        && ins.trailing < -4 * padH
                        && abs(box.width + ins.leading
                            + ins.trailing - expW)
                            < 0.5,
                    "trailing=\(expTrailing) "
                    + "框宽=墨宽+2*padH=\(expW)",
                    "trailing=\(ins.trailing) "
                        + "w=\(box.width + ins.leading + ins.trailing)"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            // 步 3.5（双态负对照，fix_editor_md_
            // dual_state §6.2 补入）：尾块喂 MD
            // 源文本成 MD 段 → 入编辑态 → 委托链
            // 真发回车——MD 臂接管：commit 生效、
            // 块数不变、无 split 呈现行（与步 3
            // 普通段正锚成对，同键不同派生态）。
            UITestStep(
                kind: "invoke",
                label: "md enter commits no split") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let tailId = ctx.store[
                        "tailBlockId"] as? String,
                      let tail = ed.blocks.first(
                        where: { $0.id == tailId })
                else {
                    out.ok = false
                    out.note = "tail unavailable"
                    done(out)
                    return
                }
                UITestShared.feedBlockText(
                    ed, tail, "# 标题行")
                // MD 行在位认行面注册（预览行不
                // 注册编辑 tv，tv 认领在回编辑后）。
                ctx.poll(timeoutMs: 5000) {
                    ed.mdKind(for: tail) != "none"
                        && UITestRegistry.shared.entry(
                            id: "editor.blockRow",
                            instance: tailId) != nil
                } done: { single in
                    guard single,
                          let entry = UITestRegistry
                            .shared.entry(
                                id: "editor.blockRow",
                                instance: tailId)
                    else {
                        out.ok = false
                        out.note = "md row not single"
                        done(out)
                        return
                    }
                    entry.actions["beginMdEdit"]?(nil)
                    let countBefore = ed.blocks.count
                    let splitBefore = presentLines(
                        ctx, "split")
                    ctx.poll(timeoutMs: 5000) {
                        ed.tvForBlock(tailId) != nil
                    } done: { tvReady in
                        guard tvReady,
                              let tv = ed.tvForBlock(
                                  tailId)
                        else {
                            out.ok = false
                            out.note = "md tv missing"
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
                        var caret = tv.textStorage
                            .length
                        if let rc = tv.delegate
                            as? RunCoordinator,
                           let seg = rc.runMap.segment(
                               forBlockId: tailId) {
                            caret = seg.range.location
                                + seg.range.length
                        }
                        tv.selectedRange = NSRange(
                            location: caret,
                            length: 0)
                        UITestScenarioUndoRedo
                            .typeViaDelegateChain(
                                tv, "\n")
                        ctx.waitDiag(
                            pattern: "EDIT md commit",
                            timeoutMs: 5000) { lines in
                            out.assertions.append(a(
                                "md_commit_logged",
                                !lines.isEmpty,
                                "EDIT md commit x1",
                                lines.first?.text
                                    ?? "none"))
                            out.assertions.append(a(
                                "md_no_new_block",
                                ed.blocks.count
                                    == countBefore,
                                "\(countBefore)",
                                "\(ed.blocks.count)"))
                            out.assertions.append(a(
                                "md_text_unchanged",
                                tail.text == "# 标题行",
                                "# 标题行", tail.text))
                            out.assertions.append(a(
                                "md_no_split_present",
                                presentLines(ctx,
                                    "split")
                                    == splitBefore,
                                "\(splitBefore)",
                                "\(presentLines(ctx, "split"))"))
                            out.assertions.append(a(
                                "md_now_preview",
                                ed.isMdPreview(tail),
                                "preview",
                                "editing="
                                    + "\(ed.editingBlockId ?? "nil")"))
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                        }
                    }
                    }
                }
            },
            // 步 5（负对照；桥景增补件改判注血
            // 统，audit_md_menu_census_20261205）：
            // Shift+回车 = 软换行——块数不变、
            // 换行入同块文本、无新拆段呈现行。
            // 旧形借步 3 的尾块落点与焦点为前
            // 提；步 3.5 插入后尾块已转 MD 标
            // 题且提交辞焦、前提失效（主线桥跑
            // 实证 soft_break_in_block 红、另两
            // 断言过）。改判为自带前提：对
            // liveTV 首段自落焦、光标置段末后
            // 施键，断言对被键入块本身；产品面
            // Shift 支行为不变。
            UITestStep(
                kind: "invoke",
                label: "shift enter soft break") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let (ed, block, tv) = liveTV(ctx)
                else {
                    out.ok = false
                    out.note = "live tv unavailable"
                    done(out)
                    return
                }
                let countBefore = ed.blocks.count
                let splitLinesBefore = presentLines(
                    ctx, "split")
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
                        location: segOffset(tv, block.id)
                            + (block.text as NSString)
                                .length,
                        length: 0)
                    tv.shiftHeld = true
                    UITestScenarioUndoRedo
                        .typeViaDelegateChain(tv, "\n")
                    tv.shiftHeld = false
                    out.assertions.append(a(
                        "no_new_block",
                        ed.blocks.count == countBefore,
                        "\(countBefore)",
                        "\(ed.blocks.count)"))
                    out.assertions.append(a(
                        "soft_break_in_block",
                        block.text.contains("\n"),
                        "block ∋ \\n", block.text))
                    out.assertions.append(a(
                        "no_split_present",
                        presentLines(ctx, "split")
                            == splitLinesBefore,
                        "\(splitLinesBefore)",
                        "\(presentLines(ctx, "split"))"))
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

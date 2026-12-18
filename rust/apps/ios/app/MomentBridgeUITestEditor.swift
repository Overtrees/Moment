// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 编辑器场景族（S1/紧凑/光标/标题/完成胶囊） ──
// 自 MomentBridgeUITest.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。

import Foundation
import SwiftUI
import UIKit

// ── S1 场景：标题胶囊二次编辑回路 ──
// 方案 §4.1 的步表（步 6 的第二轮循环展开为
// 步 6–8，步 7 收尾为步 9；核心断言在步 5：
// 截断态第二次进入、via/begin 两行成对）。

enum UITestScenarioS1 {

    static func assertion(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestAssertion(name: name, pass: pass,
                        expected: expected,
                        actual: actual)
    }

    static func steps() -> [UITestStep] {
        [
            // 步 1：经 U0 导航通道打开夹具篇。
            UITestStep(
                kind: "invoke",
                label: "nav open fixture") { ctx, done in
                var out = UITestStepOutcome()
                BridgeNavigationChannel.shared
                    .requestOpen(
                        memoId: ctx.fixtureId) {
                        result in
                        switch result {
                        case .success(let snap):
                            ctx.expectSeat = true
                            out.assertions.append(
                                assertion(
                                    "seat_matches",
                                    snap.memoId
                                        == ctx.fixtureId,
                                    "memoId="
                                        + ctx.fixtureId,
                                    snap.memoId))
                            ctx.waitDiag(
                                pattern: "TRANSITION "
                                    + "id="
                                    + ctx.fixtureId,
                                timeoutMs: 5000) {
                                lines in
                                out.assertions
                                    .append(assertion(
                                        "transition_logged",
                                        !lines.isEmpty,
                                        "TRANSITION "
                                            + "line x1",
                                        lines.first?
                                            .text
                                            ?? "none"))
                                out.ok = out
                                    .assertions
                                    .allSatisfy {
                                        $0.pass
                                    }
                                done(out)
                            }
                        case .failure(let e):
                            out.ok = false
                            out.note = "nav rejected "
                                + "code=\(e.code)"
                            done(out)
                        }
                    }
            },
            // 步 2：短标题态点按 → 会话开始。
            UITestStep(
                kind: "invoke",
                label: "capsule tap (short title)") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let cap = ctx.surface(
                    "editor.titleCapsule") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.titleCapsule"
                    done(out)
                    return
                }
                cap.actions["tap"]?(nil)
                ctx.waitDiag(
                    pattern: "EDIT title session "
                        + "begin",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(assertion(
                        "session_begin_seen",
                        lines.count == 1,
                        "EDIT title session "
                            + "begin x1",
                        lines.first?.text
                            ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 步 3：置长标题草稿 → resign 提交 →
            // 回读一致。
            UITestStep(
                kind: "setText",
                label: "set long title + resign") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let cap = ctx.surface(
                    "editor.titleCapsule") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.titleCapsule"
                    done(out)
                    return
                }
                cap.setText?(ctx.longTitle)
                cap.actions["resign"]?(nil)
                ctx.waitState(
                    surface: "editor.view",
                    key: "title",
                    equals: ctx.longTitle,
                    timeoutMs: 5000) { ok, actual in
                    out.assertions.append(assertion(
                        "title_committed", ok,
                        ctx.longTitle,
                        actual ?? "none"))
                    switch BridgeReadTools.notesGet(
                        ["id": ctx.fixtureId],
                        library: ctx.library) {
                    case .success(let p):
                        let t = p["title"]
                            as? String ?? ""
                        out.assertions.append(
                            assertion(
                                "notes_get_title",
                                t == ctx.longTitle,
                                ctx.longTitle, t))
                    case .failure(let e):
                        out.assertions.append(
                            assertion(
                                "notes_get_title",
                                false,
                                ctx.longTitle,
                                "error \(e.code)"))
                    }
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 步 4：呈现态断言——截断覆盖层在位
            // （原 bug 的发作态）+ 胶囊帧落定。
            UITestStep(
                kind: "assert",
                label: "truncated state settled") {
                ctx, done in
                var out = UITestStepOutcome()
                ctx.waitState(
                    surface: "editor.titleCapsule",
                    key: "truncated",
                    equals: "true",
                    timeoutMs: 5000) { ok, actual in
                    out.assertions.append(assertion(
                        "truncated_true", ok,
                        "true", actual ?? "none"))
                    let cap = ctx.surface(
                        "editor.titleCapsule")
                    ctx.waitLayout(
                        probe: {
                            guard let f =
                                cap?.frameInWindow()
                            else { return nil }
                            return Double(f.width)
                        },
                        timeoutMs: 5000) {
                        lok, width in
                        out.assertions.append(
                            assertion(
                                "capsule_frame_settled",
                                lok,
                                "two reads within "
                                    + "0.5pt",
                                width.map {
                                    "\($0)pt"
                                } ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            },
            // 步 5：截断态第二次进入（核心断
            // 言）：via/begin 两行成对、各 ×1、
            // 时序 via 在前。
            UITestStep(
                kind: "invoke",
                label: "capsule tap (truncated, "
                    + "core)") { ctx, done in
                coreTap(ctx: ctx, done: done)
            },
            // 步 6：再置短标题 → resign → 回读。
            UITestStep(
                kind: "setText",
                label: "set short title + resign") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let cap = ctx.surface(
                    "editor.titleCapsule") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.titleCapsule"
                    done(out)
                    return
                }
                cap.setText?(ctx.shortTitle2)
                cap.actions["resign"]?(nil)
                ctx.waitState(
                    surface: "editor.view",
                    key: "title",
                    equals: ctx.shortTitle2,
                    timeoutMs: 5000) { ok, actual in
                    out.assertions.append(assertion(
                        "title_committed_short", ok,
                        ctx.shortTitle2,
                        actual ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 步 7：回到长标题截断态（聚焦 →
            // 置长草稿 → resign → 截断在位）。
            UITestStep(
                kind: "setText",
                label: "restore long truncated") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let cap = ctx.surface(
                    "editor.titleCapsule") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.titleCapsule"
                    done(out)
                    return
                }
                cap.actions["tap"]?(nil)
                cap.setText?(ctx.longTitle)
                cap.actions["resign"]?(nil)
                ctx.waitState(
                    surface: "editor.titleCapsule",
                    key: "truncated",
                    equals: "true",
                    timeoutMs: 5000) { ok, actual in
                    out.assertions.append(assertion(
                        "truncated_again", ok,
                        "true", actual ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 步 8：长标题态第二次循环（防「修
            // 一次好一次」式假绿），断言同步 5。
            UITestStep(
                kind: "invoke",
                label: "capsule tap (truncated, "
                    + "loop 2)") { ctx, done in
                coreTap(ctx: ctx, done: done)
            },
            // 步 9：关编辑器 → 夹具清理 → 库哈
            // 希对账（卫生断言；清理本体在复原
            // 链，本步只断言收尾事实）。
            UITestStep(
                kind: "invoke",
                label: "close editor") { ctx, done in
                var out = UITestStepOutcome()
                BridgeNavigationChannel.shared
                    .requestClose { result in
                        switch result {
                        case .success:
                            ctx.expectSeat = false
                            out.assertions.append(
                                assertion(
                                    "seat_cleared",
                                    EditorSeatRegistry
                                        .shared
                                        .currentMemoId
                                        == nil,
                                    "no seat",
                                    EditorSeatRegistry
                                        .shared
                                        .currentMemoId
                                        ?? "none"))
                        case .failure(let e):
                            out.ok = false
                            out.note = "nav close "
                                + "rejected code="
                                + e.code
                        }
                        out.ok = out.ok
                            && out.assertions
                                .allSatisfy { $0.pass }
                        done(out)
                    }
            },
        ]
    }

    /// 步 5/8 共用：截断态点按 + 两行成对断言
    /// + 失败判读映射（方案 §4.1）：只有 via
    /// 无 begin = 置焦未落（原 bug 复发形态）；
    /// 两行皆无 = 注册动作未达（驱动侧问题）；
    /// begin 有但回读不对 = 提交链问题（步 3/
    /// 6 的回读断言管辖）。
    static func coreTap(
        ctx: UITestRunContext,
        done: @escaping (UITestStepOutcome) -> Void) {
        var out = UITestStepOutcome()
        guard let cap = ctx.surface(
            "editor.titleCapsule") else {
            out.ok = false
            out.note = "surface_missing: "
                + "editor.titleCapsule"
            done(out)
            return
        }
        cap.actions["tap"]?(nil)
        var via: [DiagEntry] = []
        var begin: [DiagEntry] = []
        ctx.poll(timeoutMs: 5000) {
            let w = ctx.windowEntries()
            via = w.filter {
                $0.text.contains(
                    "EDIT title focus via=capsule")
            }
            begin = w.filter {
                $0.text.contains(
                    "EDIT title session begin")
            }
            return !via.isEmpty && !begin.isEmpty
        } done: { _ in
            out.assertions.append(assertion(
                "via_seen_once", via.count == 1,
                "EDIT title focus via=capsule x1",
                via.first?.text ?? "none"))
            out.assertions.append(assertion(
                "begin_seen_once", begin.count == 1,
                "EDIT title session begin x1",
                begin.first?.text ?? "none"))
            if let v = via.first, let b = begin.first {
                out.assertions.append(assertion(
                    "pair_ordered", v.ts <= b.ts,
                    "via before begin",
                    "via=\(v.ts) begin=\(b.ts)"))
            }
            out.ok = out.assertions
                .allSatisfy { $0.pass }
            if !out.ok {
                if !via.isEmpty && begin.isEmpty {
                    out.note = "diagnosis: via only "
                        + "- focus did not land "
                        + "(original bug shape)"
                } else if via.isEmpty
                    && begin.isEmpty {
                    out.note = "diagnosis: neither "
                        + "line - registered action "
                        + "did not reach the entry "
                        + "(driver side)"
                } else if via.isEmpty {
                    out.note = "diagnosis: begin "
                        + "without via - focus set "
                        + "outside the entry"
                }
            }
            done(out)
        }
    }
}

// ── U4a 共享步 ──
// 开/关步与 S1 步 1/9 同体（S1 步表保持原样不
// 动，新景共用此处）；seatedEditor 是驱动读在
// 席模型的前置核验（在席篇必须是夹具篇，否
// 则步失败而非误读他篇）。

enum UITestShared {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestScenarioS1.assertion(
            name, pass, expected, actual)
    }

    static func seatedEditor(
        _ ctx: UITestRunContext) -> EditorModel? {
        guard let ed = EditorSeatRegistry.shared
            .currentEditor,
              ed.item.id == ctx.fixtureId else {
            return nil
        }
        return ed
    }

    static func openStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "nav open fixture") { ctx, done in
            var out = UITestStepOutcome()
            BridgeNavigationChannel.shared
                .requestOpen(
                    memoId: ctx.fixtureId) {
                    result in
                    switch result {
                    case .success(let snap):
                        ctx.expectSeat = true
                        out.assertions.append(a(
                            "seat_matches",
                            snap.memoId
                                == ctx.fixtureId,
                            "memoId=" + ctx.fixtureId,
                            snap.memoId))
                        ctx.waitDiag(
                            pattern: "TRANSITION "
                                + "id="
                                + ctx.fixtureId,
                            timeoutMs: 5000) { lines in
                            out.assertions.append(a(
                                "transition_logged",
                                !lines.isEmpty,
                                "TRANSITION line x1",
                                lines.first?.text
                                    ?? "none"))
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                        }
                    case .failure(let e):
                        out.ok = false
                        out.note = "nav rejected "
                            + "code=\(e.code)"
                        done(out)
                    }
                }
        }
    }

    static func closeStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "close editor") { ctx, done in
            var out = UITestStepOutcome()
            BridgeNavigationChannel.shared
                .requestClose { result in
                    switch result {
                    case .success:
                        ctx.expectSeat = false
                        out.assertions.append(a(
                            "seat_cleared",
                            EditorSeatRegistry.shared
                                .currentMemoId == nil,
                            "no seat",
                            EditorSeatRegistry.shared
                                .currentMemoId
                                ?? "none"))
                    case .failure(let e):
                        out.ok = false
                        out.note = "nav close "
                            + "rejected code="
                            + e.code
                    }
                    out.ok = out.ok
                        && out.assertions
                            .allSatisfy { $0.pass }
                    done(out)
                }
        }
    }

    /// 置长标题草稿 → resign 提交 → 截断态在位
    /// （S1 步 3+4 的合并形，新景共用）。
    static func setLongTruncatedStep()
        -> UITestStep {
        UITestStep(
            kind: "setText",
            label: "set long title + truncated") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let cap = ctx.surface(
                "editor.titleCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.titleCapsule"
                done(out)
                return
            }
            cap.actions["tap"]?(nil)
            cap.setText?(ctx.longTitle)
            cap.actions["resign"]?(nil)
            ctx.waitState(
                surface: "editor.view",
                key: "title",
                equals: ctx.longTitle,
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(a(
                    "title_committed", ok,
                    ctx.longTitle,
                    actual ?? "none"))
                ctx.waitState(
                    surface: "editor.titleCapsule",
                    key: "truncated",
                    equals: "true",
                    timeoutMs: 5000) { ok2, act2 in
                    out.assertions.append(a(
                        "truncated_true", ok2,
                        "true", act2 ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 块文本喂入（斜杠景）：与 BlockTextView
    /// didChange 的模型侧效果同构——纯文本 runs
    /// 重建 + 文本写入 + updateSlash 单路（选区
    /// 置文本末）。逐字输入/IME 不等价（grades
    /// 已钉），本步只喂状态机入口。
    static func feedBlockText(
        _ ed: EditorModel, _ block: BlockState,
        _ text: String) {
        block.text = text
        block.runs = BlockState.runsFrom(
            children: [["text": text]])
        ed.updateSlash(
            for: block,
            selUTF16: NSRange(
                location: (text as NSString).length,
                length: 0),
            caretX: nil)
    }

    /// 委托链真发回车（enter_split 同路，
    /// md_dual_state 步共用体自场景文件迁
    /// 入）：座 tv、落焦、光标置串末、经委
    /// 托链键入 "\n"（与键盘同序 shouldChange
    /// 链）。送达回 true。
    static func sendEnter(
        _ ctx: UITestRunContext,
        _ ed: EditorModel, _ block: BlockState,
        done: @escaping (Bool) -> Void) {
        // tv 注册随渲染拍到达（beginMdEdit 后
        // 立即发回车时注册表可能未落）：先等
        // tv 在位再落焦。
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
            guard focused else { done(false); return }
            // 存储收敛等待：forge 后 present 重
            // 建未达时段账陈旧，回车分发读陈旧
            // 段串、同步把模型文本回写成陈旧段
            // （线 Y r8 实证）——等段串与模型文
            // 本逐字相等再发回车。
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
                        with: seg.range) == block.text
            } done: { _ in
            // 会话落地等待：beginMdEdit 认领未
            // 落时先落焦会把会话迁往光标段、MD
            // 臂门失守走拆块——等 editing 归本
            // 块再发回车。
            ctx.poll(timeoutMs: 5000) {
                ed.editingBlockId == block.id
            } done: { _ in
            // 光标落目标段段尾（线 Y 改判：游
            // 程 tv 的 textStorage 末是游程末段
            // 尾、非本段尾，恒认段界）。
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

    /// F10 两拍回车共用体（md_dual_state 两
    /// 步同形）：第一拍回车 → mid 断言（续形
    /// 判读）→ 等视图文本与模型收敛 → 第二
    /// 拍回车 → done(两拍完成旗, mid 断言
    /// 集）；终态断言由调用步自续。任一拍未
    /// 送达/不收敛回 false（已集断言仍回传）。
    static func enterTwice(
        _ ctx: UITestRunContext,
        _ ed: EditorModel, _ block: BlockState,
        mid: @escaping () -> [UITestAssertion],
        done: @escaping (Bool, [UITestAssertion])
            -> Void) {
        sendEnter(ctx, ed, block) { sent in
            guard sent else { done(false, []); return }
            let acc = mid()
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
                    done(false, acc)
                    return
                }
                sendEnter(ctx, ed, block) { sent2 in
                    done(sent2, acc)
                }
            }
        }
    }
}

// ── EDT-06 紧凑坞变体：title_capsule_reedit_compact ──
// 滚动入紧凑态（scrollY>30 → 横排坞）后截断标
// 题二次进入；会话期坞态锁存（DockSession）须
// 零翻转——断言以 editor.view 的 dockCompact
// 两轮一致读为准。

enum UITestScenarioCompact {

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            UITestShared.setLongTruncatedStep(),
            // 滚入紧凑态：驱动滚动面 to(200)，
            // 等坞态两轮一致为 true 且 scrollY
            // 实测越 30。
            UITestStep(
                kind: "invoke",
                label: "scroll to compact dock") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let sc = ctx.surface(
                    "editor.scroll") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.scroll"
                    done(out)
                    return
                }
                sc.actions["to"]?(200)
                ctx.waitState(
                    surface: "editor.view",
                    key: "dockCompact",
                    equals: "true",
                    timeoutMs: 8000) { ok, _ in
                    out.assertions.append(
                        UITestShared.a(
                            "dock_compact_on", ok,
                            "true",
                            ctx.state("editor.view",
                                      "dockCompact")
                                ?? "none"))
                    let sy = Double(ctx.state(
                        "editor.view", "scrollY")
                        ?? "") ?? -1
                    out.assertions.append(
                        UITestShared.a(
                            "scrollY_over_30",
                            sy > 30,
                            ">30", "\(sy)"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 截断态点按（紧凑坞核心）：via/begin
            // 成对断言与 S1 步 5 同体。
            UITestStep(
                kind: "invoke",
                label: "capsule tap (compact, "
                    + "core)") { ctx, done in
                UITestScenarioS1.coreTap(
                    ctx: ctx, done: done)
            },
            // 会话期锁存：焦点在标题时坞态保持
            // compact（两轮一致读），resign 后标
            // 题回读一致。
            UITestStep(
                kind: "assert",
                label: "dock latched in session") {
                ctx, done in
                var out = UITestStepOutcome()
                out.assertions.append(UITestShared.a(
                    "session_focused",
                    ctx.state("editor.titleCapsule",
                              "focused") == "true",
                    "true",
                    ctx.state("editor.titleCapsule",
                              "focused") ?? "none"))
                ctx.waitState(
                    surface: "editor.view",
                    key: "dockCompact",
                    equals: "true",
                    timeoutMs: 3000) { ok, _ in
                    out.assertions.append(
                        UITestShared.a(
                            "dock_latched_compact",
                            ok, "true",
                            ctx.state("editor.view",
                                      "dockCompact")
                                ?? "none"))
                    ctx.surface("editor.titleCapsule")?
                        .actions["resign"]?(nil)
                    ctx.waitState(
                        surface: "editor.view",
                        key: "title",
                        equals: ctx.longTitle,
                        timeoutMs: 5000) { ok2, act in
                        out.assertions.append(
                            UITestShared.a(
                                "title_after_resign",
                                ok2, ctx.longTitle,
                                act ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            },
            // 滚回顶：坞态回落竖排。
            UITestStep(
                kind: "invoke",
                label: "scroll back to top") {
                ctx, done in
                var out = UITestStepOutcome()
                ctx.surface("editor.scroll")?
                    .actions["to"]?(0)
                ctx.waitState(
                    surface: "editor.view",
                    key: "dockCompact",
                    equals: "false",
                    timeoutMs: 8000) { ok, _ in
                    out.assertions.append(
                        UITestShared.a(
                            "dock_back_vertical", ok,
                            "false",
                            ctx.state("editor.view",
                                      "dockCompact")
                                ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            UITestShared.closeStep(),
        ]
    }
}

// ── EDT-07 落点断言：title_caret_assert ──
// 截断态以定点 atX 点按：预期标量在驱动侧以同
// 源量测（fieldFont + kern −0.2）+ 纯函数同式
// 算出，断言 Diag 施加行与字段回读 caretUTF16
// 双对账（算式/记号/施加三段各有断言）。

enum UITestScenarioCaret {

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            UITestShared.setLongTruncatedStep(),
            UITestStep(
                kind: "invoke",
                label: "tap at boundary 5") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let cap = ctx.surface(
                    "editor.titleCapsule"),
                      let f = cap.frameInWindow()
                else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.titleCapsule"
                    done(out)
                    return
                }
                let full = ctx.longTitle
                let disp = scalarPrefix(full, 10)
                    + "…"
                let attrs: [NSAttributedString.Key:
                    Any] = [
                    .font: TitleTextField
                        .fieldFont(),
                    .kern: -0.2,
                ]
                var widths: [Double] = []
                var prefix = ""
                for s in disp.unicodeScalars {
                    prefix.unicodeScalars
                        .append(s)
                    widths.append(Double(
                        prefix.size(
                            withAttributes: attrs)
                            .width))
                }
                let rowW = Double(f.width) - 40
                let startX = (rowW
                    - (widths.last ?? 0)) / 2
                // 瞄准第 5 边界（前 5 标量右缘）。
                let tapX = startX + widths[4]
                let expected = TitleTapCaret
                    .caretScalarIndex(
                        fullScalarCount:
                            full.unicodeScalars
                                .count,
                        prefixWidths: widths,
                        tapX: tapX, rowW: rowW)
                ctx.store["expectedCaret"] =
                    expected
                out.assertions.append(UITestShared.a(
                    "aim_is_boundary_5",
                    expected == 5,
                    "5", "\(expected)"))
                cap.actions["tap"]?(tapX)
                ctx.waitDiag(
                    pattern: "EDIT title caret "
                        + "-> \(expected)",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(
                        UITestShared.a(
                            "caret_diag_applied",
                            !lines.isEmpty,
                            "EDIT title caret -> "
                                + "\(expected)",
                            lines.first?.text
                                ?? "none"))
                    let want16 = TitleTapCaret
                        .utf16Offset(
                            ofScalarIndex: expected,
                            in: Array(
                                full.unicodeScalars))
                    let got16 = ctx.state(
                        "editor.titleCapsule",
                        "caretUTF16") ?? "none"
                    out.assertions.append(
                        UITestShared.a(
                            "caret_readback_utf16",
                            got16 == "\(want16)",
                            "\(want16)", got16))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            UITestShared.closeStep(),
        ]
    }
}

// ── EDT-08 提交/Esc：title_commit_escape ──
// Esc 还原草稿（会话起点快照）、resign 提交的
// trim 口径、空标题回退「无标题」三段。

enum UITestScenarioCommitEscape {

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            // Esc 段：改草稿 → escape → 标题未
            // 变、草稿回滚、焦点已辞。
            UITestStep(
                kind: "setText",
                label: "escape reverts draft") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let cap = ctx.surface(
                    "editor.titleCapsule") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.titleCapsule"
                    done(out)
                    return
                }
                cap.actions["tap"]?(nil)
                cap.setText?(ctx.shortTitle + "改")
                cap.actions["escape"]?(nil)
                out.assertions.append(UITestShared.a(
                    "title_unchanged",
                    ctx.state("editor.view",
                              "title")
                        == ctx.shortTitle,
                    ctx.shortTitle,
                    ctx.state("editor.view",
                              "title") ?? "none"))
                out.assertions.append(UITestShared.a(
                    "draft_reverted",
                    ctx.state("editor.titleCapsule",
                              "draftLen")
                        == "\(ctx.shortTitle.unicodeScalars.count)",
                    "\(ctx.shortTitle.unicodeScalars.count)",
                    ctx.state("editor.titleCapsule",
                              "draftLen") ?? "none"))
                out.assertions.append(UITestShared.a(
                    "focus_resigned",
                    ctx.state("editor.titleCapsule",
                              "focused") == "false",
                    "false",
                    ctx.state("editor.titleCapsule",
                              "focused") ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            // trim 段：两侧空白提交后落 trim 值。
            UITestStep(
                kind: "setText",
                label: "commit trims whitespace") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let cap = ctx.surface(
                    "editor.titleCapsule") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.titleCapsule"
                    done(out)
                    return
                }
                cap.actions["tap"]?(nil)
                cap.setText?("  " + ctx.shortTitle2
                    + "  ")
                cap.actions["resign"]?(nil)
                ctx.waitState(
                    surface: "editor.view",
                    key: "title",
                    equals: ctx.shortTitle2,
                    timeoutMs: 5000) { ok, actual in
                    out.assertions.append(
                        UITestShared.a(
                            "title_trimmed", ok,
                            ctx.shortTitle2,
                            actual ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 空回退段：纯空白提交 → 「无标题」。
            UITestStep(
                kind: "setText",
                label: "empty falls back") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let cap = ctx.surface(
                    "editor.titleCapsule") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.titleCapsule"
                    done(out)
                    return
                }
                cap.actions["tap"]?(nil)
                cap.setText?("   ")
                cap.actions["resign"]?(nil)
                ctx.waitState(
                    surface: "editor.view",
                    key: "title",
                    equals: "无标题",
                    timeoutMs: 5000) { ok, actual in
                    out.assertions.append(
                        UITestShared.a(
                            "title_fallback", ok,
                            "无标题",
                            actual ?? "none"))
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

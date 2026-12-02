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

// ── 标题居中设备量测：title_center_geometry ──
// （fix_title_center_short_text）四格：短标题
// 展示态 / 短标题编辑态 / 长标题截断对照 / 空
// 占位（编辑态清草稿、占位呈现者同体）。量测
// 经探针 title_geometry（字段帧 + 字形块两缘
// 的设备布局真读），断言只认落定（settled）
// 读数；短标题格带空转守卫（行宽 − 字形块宽
// ≥ 10，数值皆设备实读——格不具判别力时响
// 亮失败、不许空过）。占位格在编辑态量：占
// 位呈现者两态同体（applyFont 单点构造），
// 提交空草稿会落「无标题」回退串、呈现者随
// 之消失，故不清提交、以 escape 还原草稿收
// 口。占位墨迹无文本输入面可量，判读 = 字段
// 帧偏差 + 插入点偏差 + 段落样式锁（T24-11）
// 合成，grades 已钉。caret 环沿革：0.9.68
// （fix_title_caret_center）曾以占位格插入
// 点守中心（≤1.0）为期望并落字段覆盖强制
// 居中；用户 2026-11-28 18:28 裁定覆盖
// （fix_title_caret_start）：空占位时光标
// 插在占位字中间属怪异、正解为系统原行为
// 的占位块起始缘（开头位）——占位格量法
// 改以占位字形块为参照：插入点对块起始缘
// 偏差 ≤1.0。短编辑格另单独量真字选区插
// 入点——须骑在字形块内（块外偏差
// ≤1.0），与字形环分工（字形量块两缘、
// caret 量实际落点是否同环），此格不随
// 占位格改判。

enum UITestScenarioTitleCenter {

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            setShortStep(),
            measureStep(cell: "shortDisplay",
                        glyph: true,
                        placeholderCaret: false),
            focusStep(),
            measureStep(cell: "shortEdit",
                        glyph: true,
                        placeholderCaret: false,
                        selCaret: true),
            resignStep(),
            UITestShared.setLongTruncatedStep(),
            measureStep(cell: "longTruncated",
                        glyph: false,
                        placeholderCaret: false),
            placeholderStep(),
            measureStep(cell: "placeholderEdit",
                        glyph: false,
                        placeholderCaret: true),
            escapeStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 短标题提交（3 标量「自检短」：带夹具标
    /// 记、宽 ≈41 < meta ≈68，格具判别力）。
    private static func setShortStep()
        -> UITestStep {
        UITestStep(
            kind: "setText",
            label: "set short title") { ctx, done in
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
            cap.setText?("自检短")
            cap.actions["resign"]?(nil)
            ctx.waitState(
                surface: "editor.view",
                key: "title",
                equals: "自检短",
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(
                    UITestShared.a(
                        "short_committed", ok,
                        "自检短",
                        actual ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    private static func focusStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "focus title") { ctx, done in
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
            ctx.waitState(
                surface: "editor.titleCapsule",
                key: "focused",
                equals: "true",
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(
                    UITestShared.a(
                        "focused", ok, "true",
                        actual ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    private static func resignStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "resign title") { ctx, done in
            var out = UITestStepOutcome()
            guard let cap = ctx.surface(
                "editor.titleCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.titleCapsule"
                done(out)
                return
            }
            cap.actions["resign"]?(nil)
            ctx.waitState(
                surface: "editor.titleCapsule",
                key: "focused",
                equals: "false",
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(
                    UITestShared.a(
                        "resigned", ok, "false",
                        actual ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 占位格预备：聚焦后清草稿（不提交），
    /// 草稿长 0 = 占位呈现者登场。
    private static func placeholderStep()
        -> UITestStep {
        UITestStep(
            kind: "setText",
            label: "clear draft for placeholder") {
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
            cap.setText?("")
            ctx.waitState(
                surface: "editor.titleCapsule",
                key: "draftLen",
                equals: "0",
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(
                    UITestShared.a(
                        "draft_empty", ok, "0",
                        actual ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// escape 还原草稿（会话起点 = 已提交的长
    /// 标题）并辞焦，占位格无残留收口。
    private static func escapeStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "escape restores draft") {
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
            cap.actions["escape"]?(nil)
            let want = "\(ctx.longTitle.unicodeScalars.count)"
            ctx.waitState(
                surface: "editor.titleCapsule",
                key: "draftLen",
                equals: want,
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(
                    UITestShared.a(
                        "draft_restored", ok, want,
                        actual ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 量测一步：轮询探针至落定（settled），
    /// 偏差断言 + 判别力守卫；原始 payload 存
    /// ctx.store 供回读（键 titleCenter_<cell>）。
    private static func measureStep(
        cell: String, glyph: Bool,
        placeholderCaret: Bool,
        selCaret: Bool = false
    ) -> UITestStep {
        UITestStep(
            kind: "measure",
            label: "title geometry \(cell)") {
            ctx, done in
            var out = UITestStepOutcome()
            var payload: [String: Any]?
            ctx.poll(timeoutMs: 6000) {
                if case .success(let p) =
                    UITestProbes.run(
                        "title_geometry",
                        args: [:]),
                   (p["settled"] as? Bool) == true {
                    payload = p
                    return true
                }
                return false
            } done: { ok in
                guard ok, let p = payload else {
                    out.ok = false
                    out.note = "title_geometry "
                        + "unsettled/missing"
                    done(out)
                    return
                }
                ctx.store["titleCenter_" + cell] = p
                func num(_ k: String) -> Double? {
                    (p[k] as? NSNumber)?.doubleValue
                }
                func show(_ k: String) -> String {
                    num(k).map { "\($0)" }
                        ?? "missing"
                }
                out.assertions.append(
                    UITestShared.a(
                        "field_frame_centered",
                        (num("fieldCenterDev")
                            ?? 99) <= 0.5,
                        "≤0.5",
                        show("fieldCenterDev")))
                if glyph {
                    out.assertions.append(
                        UITestShared.a(
                            "glyph_centered",
                            (num("glyphCenterDev")
                                ?? 99) <= 1.0,
                            "≤1.0",
                            show("glyphCenterDev")))
                    out.assertions.append(
                        UITestShared.a(
                            "cell_discriminating",
                            (num("rowW") ?? 0)
                                - (num("glyphW")
                                    ?? 999) >= 10,
                            "rowW-glyphW ≥10",
                            "\((num("rowW") ?? 0) - (num("glyphW") ?? 999))"))
                }
                if placeholderCaret {
                    // 占位格量法（fix_title_
                    // caret_start 改判）：参照
                    // = 占位字形块起始缘，不再
                    // 以胶囊中心量光标——系统
                    // 原行为落块起始缘（开头
                    // 位）即期望态，偏差
                    // ≤1.0。块两缘由探针 p=
                    // 派生，caretX 为 caretRect
                    // 设备真读。派生基线修正
                    // （fix_bridge_verify_
                    // followups）：旧派生以占
                    // 位属性串 ph.size() 宽 +
                    // 文本矩形中心合成，与
                    // caret 的治理字体（字段
                    // 现行字体）不同基、类别
                    // 差一档恒偏 2.7（0.9.71
                    // 两跑同值）；现 p= 经
                    // TextKit 以字段现行字体
                    // 布局派生（TitleTextField
                    // 头注），判据不变；actual
                    // 附 pf/phf 两字体基读数
                    // 供复跑对照。
                    let cx = num("caretX") ?? -9999
                    let pl = num("placeholderL")
                        ?? 9999
                    out.assertions.append(
                        UITestShared.a(
                            "placeholder_caret_at_block_start",
                            abs(cx - pl) <= 1.0,
                            "|c-blockL| ≤1.0",
                            "c=\(cx) blockL="
                            + "\(pl) pf="
                            + show("fieldFontSize")
                            + " phf="
                            + show(
                                "placeholderFontSize")))
                }
                if selCaret {
                    // 真字 caret 单独量：选区起
                    // 点插入点须落在字形块区间
                    // 内（块外距离 ≤1.0）——字
                    // 形环证块居中、本断言证实
                    // 际落点骑同一块（防 caret
                    // 脱环贴字段缘/占位缘）。
                    let sx = num("selectionCaretX")
                        ?? -9999
                    let gl = num("glyphL") ?? 0
                    let gr = num("glyphR") ?? 0
                    let outside = max(gl - sx,
                                      sx - gr)
                    out.assertions.append(
                        UITestShared.a(
                            "edit_caret_on_glyph_block",
                            outside <= 1.0,
                            "outside ≤1.0",
                            "s=\(sx) block="
                            + "\(gl)..\(gr)"))
                }
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

// ── EDT-09 完成胶囊：done_capsule_cycle ──
// 触发/行序以现行机制为准（fix_donecapsule_
// retract 后）：kbVisible 唯一写点 = 键盘通知
// （Diag `EDIT kb visible=`），展开派生自该位。
// 两轮循环各断：升起序（kb=1 → expand）与点勾
// 三行序（donecapsule done → kb=0 → collapse），
// 第二轮防闩锁假绿。

enum UITestScenarioDoneCapsule {

    /// 一轮的升起步：点胶囊置焦 → 等 kb=1 与
    /// expand 两行 + expanded 态。
    static func raiseStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "focus raises capsule") {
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
                pattern: "EDIT kb visible=1",
                timeoutMs: 8000) { kb in
                out.assertions.append(UITestShared.a(
                    "kb_visible_1", !kb.isEmpty,
                    "EDIT kb visible=1 x1",
                    kb.first?.text ?? "none"))
                ctx.waitDiag(
                    pattern: "EDIT donecapsule "
                        + "expand",
                    timeoutMs: 5000) { ex in
                    out.assertions.append(
                        UITestShared.a(
                            "capsule_expand_logged",
                            !ex.isEmpty,
                            "EDIT donecapsule "
                                + "expand x1",
                            ex.first?.text
                                ?? "none"))
                    ctx.waitState(
                        surface:
                            "editor.doneCapsule",
                        key: "expanded",
                        equals: "true",
                        timeoutMs: 5000) { ok, act in
                        out.assertions.append(
                            UITestShared.a(
                                "capsule_expanded",
                                ok, "true",
                                act ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
        }
    }

    /// 一轮的点勾步：done 动作 → 三行齐且序为
    /// done < kb=0 < collapse，expanded 回落。
    static func doneStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "done retracts capsule") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let dc = ctx.surface(
                "editor.doneCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.doneCapsule"
                done(out)
                return
            }
            dc.actions["done"]?(nil)
            var dLine: DiagEntry?
            var kLine: DiagEntry?
            var cLine: DiagEntry?
            ctx.poll(timeoutMs: 8000) {
                let w = ctx.windowEntries()
                dLine = w.first {
                    $0.text.contains(
                        "EDIT donecapsule done")
                }
                kLine = w.first {
                    $0.text.contains(
                        "EDIT kb visible=0")
                }
                cLine = w.first {
                    $0.text.contains(
                        "EDIT donecapsule "
                        + "collapse")
                }
                return dLine != nil && kLine != nil
                    && cLine != nil
            } done: { _ in
                out.assertions.append(UITestShared.a(
                    "done_logged", dLine != nil,
                    "EDIT donecapsule done x1",
                    dLine?.text ?? "none"))
                out.assertions.append(UITestShared.a(
                    "kb_visible_0", kLine != nil,
                    "EDIT kb visible=0 x1",
                    kLine?.text ?? "none"))
                out.assertions.append(UITestShared.a(
                    "collapse_logged",
                    cLine != nil,
                    "EDIT donecapsule collapse x1",
                    cLine?.text ?? "none"))
                if let d = dLine, let k = kLine,
                   let c = cLine {
                    out.assertions.append(
                        UITestShared.a(
                            "triple_ordered",
                            d.ts <= k.ts
                                && k.ts <= c.ts,
                            "done <= kb0 "
                                + "<= collapse",
                            "done=\(d.ts) "
                                + "kb0=\(k.ts) "
                                + "collapse="
                                + "\(c.ts)"))
                }
                ctx.waitState(
                    surface: "editor.doneCapsule",
                    key: "expanded",
                    equals: "false",
                    timeoutMs: 5000) { ok, act in
                    out.assertions.append(
                        UITestShared.a(
                            "capsule_retracted",
                            ok, "false",
                            act ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            raiseStep(),
            doneStep(),
            raiseStep(),
            doneStep(),
            UITestShared.closeStep(),
        ]
    }
}


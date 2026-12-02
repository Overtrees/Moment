// ── 桥内 UI 自检驱动 · 公式渲染场景步段族（后半）──
// 自 MomentBridgeUITestMath.swift 按作用拆分迁入（只移不改）；
// UITestScenarioMathRender 的 extension：选行/自闭合/斜杠/重入步段。

import Foundation
import SwiftUI
import UIKit

extension UITestScenarioMathRender {
    /// 恒落 code（位置假设定罪：源码行序 +
    /// 语言包标题 + 真机 actual 三方一致）。
    /// 改走面板自有 moveSel 具名入口逐行步
    /// 进、每步直读 selAct 直至身份命中（步
    /// 数以面板 count 为界），与键盘导航同
    /// 体、零位置假设。
    static func selectSlashIdentity(
        _ ctx: UITestRunContext,
        done: @escaping (Bool, String?) -> Void) {
        guard let panel = ctx.surface(
            "editor.slashPanel") else {
            done(false, nil)
            return
        }
        let count = Int(panel.state["count"]?()
            ?? "") ?? 0
        var walked = 0
        func step() {
            let act = panel.state["selAct"]?()
            if act == "mathInline" {
                done(true, act)
                return
            }
            if walked >= max(count, 1) {
                done(false, act)
                return
            }
            walked += 1
            panel.actions["moveSel"]?(1)
            ctx.poll(timeoutMs: 1500) {
                panel.state["selAct"]?() != act
            } done: { _ in step() }
        }
        step()
    }

    /// 自动闭合格（feat_delim_autoclose）：
    /// 七格逐格入编辑 → 以指定光标位经
    /// splitBlock 漏斗回车（shouldChangeTextIn
    /// 同体）→ 判两块文本（补闭/重开逐字）+
    /// Diag 裁定行（kind / skip reason）+ 正
    /// 格首块回预览与公式终态。格表与分析器本
    /// 地用例表（25 格）同源场景子集。
    static func autocloseStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "autoclose: enter inside "
                + "delimiters") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx) else {
                out.ok = false
                out.note = "no seated fixture editor"
                done(out)
                return
            }
            struct Cell {
                let name: String
                let text: String
                let caret: Int
                let wantBefore: String
                let wantAfter: String
                let diag: String
                let math: String?
                let display: Bool
            }
            let cells: [Cell] = [
                Cell(name: "ac_inline_pair",
                     text: "$x+y$", caret: 2,
                     wantBefore: "$x$",
                     wantAfter: "$+y$",
                     diag: "kind=pair",
                     math: "x=ready", display: true),
                Cell(name: "ac_display_pair",
                     text: "$$a+b$$", caret: 3,
                     wantBefore: "$$a$$",
                     wantAfter: "$$+b$$",
                     diag: "kind=pair",
                     math: "a=ready", display: false),
                Cell(name: "ac_inline_open",
                     text: "$x+y", caret: 2,
                     wantBefore: "$x$",
                     wantAfter: "$+y$",
                     diag: "kind=open",
                     math: "x=ready", display: true),
                Cell(name: "ac_display_open",
                     text: "$$a+b", caret: 3,
                     wantBefore: "$$a$$",
                     wantAfter: "$$+b$$",
                     diag: "kind=open",
                     math: "a=ready", display: false),
                Cell(name: "nt_outside",
                     text: "价 $a$ 后", caret: 7,
                     wantBefore: "价 $a$ 后",
                     wantAfter: "",
                     diag: "skip reason=outside",
                     math: nil, display: false),
                // nt_code 光标口径裁定
                // （fix_roundtrip_adjudicate_
                // 0992）：caret = 切分标量偏移、
                // 与 wants 同口径——旧值 4（内
                // 容 a 之前）与 wants（a 之后）
                // 差一位、格表自相矛盾；产品按
                // caret=4 基线切分逐字合规（真
                // 机 actual 码 `$ / a$` 尾即其
                // 证、分析器本地复现同值），改
                // 5 对齐本格意图（代码段内、内
                // 容 a 之后、skip reason=code）。
                Cell(name: "nt_code",
                     text: "码 `$a$` 尾", caret: 5,
                     wantBefore: "码 `$a",
                     wantAfter: "$` 尾",
                     diag: "skip reason=code",
                     math: nil, display: false),
                Cell(name: "nt_gate",
                     text: "$a b$", caret: 2,
                     wantBefore: "$a",
                     wantAfter: " b$",
                     diag: "skip reason=gate",
                     math: nil, display: false),
            ]
            func runCell(_ i: Int) {
                if i >= cells.count {
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                    return
                }
                let cell = cells[i]
                guard let block = ed.blocks.first(
                        where: {
                            $0.type == "paragraph"
                                && $0.text == cell.text
                        }),
                      let row = rowEntry(block.id)
                else {
                    out.ok = false
                    out.note = "autoclose block "
                        + "missing: \(cell.name)"
                    done(out)
                    return
                }
                let bid = block.id
                row.actions["beginMdEdit"]?(nil)
                waitRow(ctx, bid, "branch",
                        "editing") { ok, act in
                    out.assertions.append(a(
                        "\(cell.name)_editing", ok,
                        "editing", act ?? "none"))
                    let chars = Array(cell.text)
                    let before = NSAttributedString(
                        string: String(
                            chars[0..<cell.caret]))
                    let after = NSAttributedString(
                        string: String(
                            chars[cell.caret...]))
                    ed.splitBlock(
                        block, before: before,
                        after: after)
                    guard let idx = ed.blocks
                            .firstIndex(
                                where: { $0.id == bid }),
                          idx + 1 < ed.blocks.count
                    else {
                        out.ok = false
                        out.note = "autoclose split "
                            + "made no block: "
                            + cell.name
                        done(out)
                        return
                    }
                    let b1 = ed.blocks[idx]
                    let b2 = ed.blocks[idx + 1]
                    out.assertions.append(a(
                        "\(cell.name)_before_text",
                        b1.text == cell.wantBefore,
                        cell.wantBefore, b1.text))
                    out.assertions.append(a(
                        "\(cell.name)_after_text",
                        b2.text == cell.wantAfter,
                        cell.wantAfter, b2.text))
                    ctx.waitDiag(
                        pattern: "EDIT delim "
                            + "autoclose \(bid) "
                            + cell.diag,
                        timeoutMs: 5000) { lines in
                        out.assertions.append(a(
                            "\(cell.name)_diag",
                            !lines.isEmpty,
                            "EDIT delim autoclose "
                                + cell.diag + " x1",
                            lines.first?.text
                                ?? "none"))
                        guard let math = cell.math
                        else {
                            runCell(i + 1)
                            return
                        }
                        waitRow(ctx, bid, "branch",
                                "preview") {
                            ok2, act2 in
                            out.assertions.append(a(
                                "\(cell.name)_preview",
                                ok2, "preview",
                                act2 ?? "none"))
                            waitRow(ctx, bid, "math",
                                    math) {
                                ok3, act3 in
                                out.assertions.append(a(
                                    "\(cell.name)_math",
                                    ok3, math,
                                    act3 ?? "none"))
                                if cell.display {
                                    waitRow(ctx, bid,
                                            "display",
                                            "attach:1") {
                                        ok4, act4 in
                                        out.assertions
                                            .append(a(
                                            "\(cell.name)"
                                                + "_display",
                                            ok4,
                                            "attach:1",
                                            act4
                                                ?? "none"))
                                        runCell(i + 1)
                                    }
                                } else {
                                    runCell(i + 1)
                                }
                            }
                        }
                    }
                }
            }
            runCell(0)
        }
    }

    /// 斜杠路（第一优先，用户实报路径）：纯
    /// 文本段（自按文本定位）入编辑 → 喂
    /// "/inline" 按身份选中 mathInline（见
    /// selectSlashIdentity）→ apply-
    /// Selected 插入 $x$ 占位 → Done → 迁移
    /// 三行序 + 公式 ready + 呈现末环
    /// display attach:1 + 本路首渲记行（queued
    /// / ready / attach 换入 / MD build 构建
    /// 行）与 ready ≤ attach 时序；tex=x 与夹
    /// 具其余段错开、记行必为本路首发。
    static func slashStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "slash path: mathInline "
                + "renders after done") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let block = ed.blocks.first(
                    where: {
                        $0.type == "paragraph"
                            && $0.text == "自检普通段落"
                    }),
                  let row = rowEntry(block.id) else {
                out.ok = false
                out.note = "plain row/block missing"
                done(out)
                return
            }
            let pid = block.id
            ctx.store["mr.plain"] = pid
            // 冷态前提密封（fix_adjudicate_
            // 0993_cells 格一）：本步末尾的
            // x_queued/x_ready/x_attach 三断言
            // 锁的是成像链事件（入队→收口→换
            // 入），而 store 记行每键每进程恰
            // 一次——同进程此前任一渲染已令
            // 'x' 暖缓存时 done 后构建直中、
            // 三事件永不发生（终态行面断言仍
            // 绿、产品无罪，0.9.93 装机实证）。
            // 步首摘 'x' 全部落定条目，本步的
            // 链事件由本步动作必然重新产生，
            // 暖/冷两态下断言口径恒等。
            MathImageStore.shared
                .evictAllForTex("x")
            row.actions["beginMdEdit"]?(nil)
            waitRow(ctx, pid, "branch", "editing",
                    timeoutMs: branchSettleMs) {
                ok, act in
                out.assertions.append(a(
                    "plain_editing", ok, "editing",
                    act ?? "none"))
                UITestShared.feedBlockText(
                    ed, block, "/")
                ctx.waitDiag(
                    pattern: "SLASH open",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(a(
                        "slash_open", !lines.isEmpty,
                        "SLASH open x1",
                        lines.first?.text ?? "none"))
                    UITestShared.feedBlockText(
                        ed, block, "/inline")
                    selectSlashIdentity(ctx) {
                        ok2, act2 in
                        out.assertions.append(a(
                            "slash_sel_mathinline",
                            ok2, "mathInline",
                            act2 ?? "none"))
                        ed.slashApplySelected()
                        out.assertions.append(a(
                            "text_is_placeholder",
                            block.text == "$x$",
                            "$x$", block.text))
                        guard let dc = ctx.surface(
                            "editor.doneCapsule")
                        else {
                            out.ok = false
                            out.note =
                                "surface_missing: "
                                + "editor.doneCapsule"
                            done(out)
                            return
                        }
                        ctx.markAction()
                        dc.actions["done"]?(nil)
                        doneOrder(ctx, pid, "slash") {
                            asserts in
                            out.assertions.append(
                                contentsOf: asserts)
                            // settle 链逐级锚在上一级
                            // 完成点（fix_roundtrip_
                            // adjudicate_0992）：迁移
                            // 状态先落定，公式请求只
                            // 在预览分支成立后才可能
                            // 发起——旧形跳过状态级直
                            // 等 math，采样点与迁移落
                            // 定点脱钩。
                            waitRow(ctx, pid, "branch",
                                    "preview",
                                    timeoutMs:
                                        branchSettleMs) {
                                okB, actB in
                                out.assertions.append(a(
                                    "slash_branch_state",
                                    okB, "preview",
                                    actB ?? "none"))
                                waitRow(ctx, pid, "math",
                                        "x=ready",
                                        timeoutMs:
                                            mathSettleMs) {
                                    ok3, act3 in
                                    out.assertions.append(a(
                                        "x_math_ready", ok3,
                                        "x=ready",
                                        act3 ?? "none"))
                                    waitRow(ctx, pid,
                                            "display",
                                            "attach:1",
                                            timeoutMs:
                                                mathSettleMs) {
                                        ok4, act4 in
                                        out.assertions.append(a(
                                            "x_display_attach",
                                            ok4, "attach:1",
                                            act4 ?? "none"))
                                        let w = ctx
                                            .actionEntries()
                                        let queued = w.filter {
                                            $0.text.contains(
                                                "MATH inline "
                                                + "queued 'x'")
                                        }
                                        let ready = w.filter {
                                            $0.text.contains(
                                                "MATH inline "
                                                + "ready 'x'")
                                        }
                                        let attach = w.filter {
                                            $0.text.contains(
                                                "MD textgroup "
                                                + "attach 0->1")
                                        }
                                        out.assertions.append(a(
                                            "x_queued_logged",
                                            !queued.isEmpty,
                                            "MATH inline "
                                                + "queued 'x' x1",
                                            queued.first?.text
                                                ?? "none"))
                                        out.assertions.append(a(
                                            "x_ready_logged",
                                            !ready.isEmpty,
                                            "MATH inline "
                                                + "ready 'x' x1",
                                            ready.first?.text
                                                ?? "none"))
                                        out.assertions.append(a(
                                            "x_attach_logged",
                                            !attach.isEmpty,
                                            "MD textgroup "
                                                + "attach 0->1 x1",
                                            attach.first?.text
                                                ?? "none"))
                                        if let r = ready.first,
                                           let at = attach.first {
                                            out.assertions.append(a(
                                                "x_ready_before_attach",
                                                r.ts <= at.ts,
                                                "ready <= attach",
                                                "ready=\(r.ts) "
                                                    + "attach="
                                                    + "\(at.ts)"))
                                        }
                                        let build = w.filter {
                                            $0.text.contains(
                                                "MD build \(pid)")
                                        }
                                        out.assertions.append(a(
                                            "x_build_logged",
                                            !build.isEmpty,
                                            "MD build \(pid) x1",
                                            build.first?.text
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

    /// 重进格（fix_math_display_link，用户实
    /// 报「即时回到首页再进来也是看不到」）：
    /// 斜杠路后关编辑器 → 重开同一夹具 →
    /// 斜杠块在全新挂载下仍 preview + ready
    /// + display attach:1——冷挂载路与编辑翻
    /// 转路同判，结构性呈现失效在此格现形。
    static func reentryStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "reentry: slash block "
                + "still renders") { ctx, done in
            var out = UITestStepOutcome()
            guard let pid = ctx.store["mr.plain"]
                    as? String else {
                out.ok = false
                out.note = "slash block id missing"
                done(out)
                return
            }
            BridgeNavigationChannel.shared
                .requestClose { result in
                switch result {
                case .failure(let e):
                    out.ok = false
                    out.note = "reentry close "
                        + "rejected code=\(e.code)"
                    done(out)
                case .success:
                    ctx.expectSeat = false
                    BridgeNavigationChannel.shared
                        .requestOpen(
                            memoId: ctx.fixtureId) {
                            result2 in
                            switch result2 {
                            case .failure(let e):
                                out.ok = false
                                out.note = "reentry "
                                    + "open rejected "
                                    + "code=\(e.code)"
                                done(out)
                            case .success:
                                ctx.expectSeat = true
                                waitRow(ctx, pid,
                                        "branch",
                                        "preview",
                                        timeoutMs:
                                            branchSettleMs) {
                                    ok, act in
                                    out.assertions
                                        .append(a(
                                            "reentry_branch",
                                            ok, "preview",
                                            act ?? "none"))
                                    waitRow(ctx, pid,
                                            "math",
                                            "x=ready",
                                            timeoutMs:
                                                mathSettleMs) {
                                        ok2, act2 in
                                        out.assertions
                                            .append(a(
                                                "reentry_math",
                                                ok2,
                                                "x=ready",
                                                act2
                                                    ?? "none"))
                                        waitRow(ctx, pid,
                                                "display",
                                                "attach:1",
                                                timeoutMs:
                                                    mathSettleMs) {
                                            ok3, act3 in
                                            out.assertions
                                                .append(a(
                                                    "reentry_display",
                                                    ok3,
                                                    "attach:1",
                                                    act3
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

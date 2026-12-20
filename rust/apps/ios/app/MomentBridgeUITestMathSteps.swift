// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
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
            if act == "formula" {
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

    /// 斜杠路（第一优先，用户实报路径）：纯
    /// 文本段（自按文本定位）入编辑 → 喂
    /// "/inline" 按身份选中 formula（见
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
            label: "slash path: formula "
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
                            "slash_sel_formula",
                            ok2, "formula",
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

// ── md_dual_state 公式两步（SZ216 体量拆分
// 自 MomentBridgeUITestMdDualState.swift 迁
// 入，判读逐字不变）：行内公式回车提交 +
// 公式点按精确落点，步表以两步函数入列。
extension UITestScenarioMdDualState {
    static func mathParaStep() -> UITestStep {
            // ── 公式回车（线 Y 改判锁现行路
            // 由）：行内公式段回车整块提交转
            // 渲染（mdEnterRoute formula 非块
            // 公式源 → commit，20261211 定案，
            // 取代 20261208 续行旧期望）；未闭
            // 合 $ 不被补闭合（文本逐字不变、
            // 无拆段、无 delim 记行）。
            UITestStep(
                kind: "invoke",
                label: "math para enter commits") {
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
                        // 回车：行内公式段整块提交
                        // 转渲染，文本逐字不变。
                        ctx.poll(timeoutMs: 5000) {
                            ed.isMdPreview(block)
                        } done: { back in
                            let route = ctx
                                .windowEntries().last {
                                $0.text.contains(
                                    "EDIT md route")
                            }?.text ?? "no-route"
                            out.assertions.append(a(
                                "enter_commits_preview",
                                back, "preview",
                                "editing="
                                    + "\(ed.editingBlockId ?? "nil")"
                                    + " | " + route))
                            out.assertions.append(a(
                                "text_literal_unchanged",
                                block.text
                                    == "$x$ 与 $y",
                                "$x$ 与 $y", block.text))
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

    static func mathTapStep() -> UITestStep {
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
                // 期望区间出夹具文本扫描派生
                // （线 BU 锁行为改判）：display
                // 段 = 首对 $$ 定界、inline 段
                // = 其后首对 $ 定界，偏移按
                // UTF-16 源坐标计，不复制
                // (2,7)/(10,13) 字面。
                let fixtureText = "首 $$z$$ 与 $z$ 尾"
                let nsText = fixtureText as NSString
                let dispOpen = nsText.range(
                    of: "$$")
                let dispClose = nsText.range(
                    of: "$$", options: [],
                    range: NSRange(
                        location: dispOpen.location
                            + dispOpen.length,
                        length: nsText.length
                            - dispOpen.location
                            - dispOpen.length))
                let expDisp = (
                    start: dispOpen.location,
                    end: dispClose.location
                        + dispClose.length)
                let inlOpen = nsText.range(
                    of: "$", options: [],
                    range: NSRange(
                        location: expDisp.end,
                        length: nsText.length
                            - expDisp.end))
                let inlClose = nsText.range(
                    of: "$", options: [],
                    range: NSRange(
                        location: inlOpen.location
                            + inlOpen.length,
                        length: nsText.length
                            - inlOpen.location
                            - inlOpen.length))
                let expInl = (
                    start: inlOpen.location,
                    end: inlClose.location
                        + inlClose.length)
                UITestShared.feedBlockText(
                    ed, block, fixtureText)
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
                            && spans.first?.start
                                == expDisp.start
                            && spans.first?.end
                                == expDisp.end
                            && spans.first?.display
                                == true
                            && spans.last?.start
                                == expInl.start
                            && spans.last?.end
                                == expInl.end
                            && spans.last?.display
                                == false,
                        "[(\(expDisp.start),"
                        + "\(expDisp.end),d),"
                        + "(\(expInl.start),"
                        + "\(expInl.end),i)]",
                        "\(spans)"))
                    guard spans.count == 2 else {
                        out.ok = false
                        done(out)
                        return
                    }
                    // 行内段（第二段、同 tex）：
                    // 落点 = 段首 + 定界符长 1，
                    // 恒在段区间内。
                    let expInlCaret = expInl.start + 1
                    ed.beginMdEdit(
                        block,
                        mathStart: spans[1].start,
                        openLen: 1, tex: "z")
                    out.assertions.append(a(
                        "inline_caret_in_range",
                        ed.pendingCaretOffset
                            == expInlCaret
                            && ed.editingBlockId == pid
                            && !ed.focusCaretEnd,
                        "caret \(expInlCaret) editing \(pid)",
                        "caret "
                            + "\(ed.pendingCaretOffset ?? -1)"
                            + " editing "
                            + "\(ed.editingBlockId ?? "nil")"))
                    out.assertions.append(a(
                        "inline_diag",
                        diagCount(ctx,
                            "EDIT md enter \(pid) "
                                + "math@\(expInl.start)+1") >= 1,
                        "math@\(expInl.start)+1 x>=1",
                        "\(diagCount(ctx, "EDIT md enter"))"))
                    // display 段：落点 = 段首 + 2。
                    let expDispCaret = expDisp.start + 2
                    ed.beginMdEdit(
                        block,
                        mathStart: spans[0].start,
                        openLen: 2, tex: "z")
                    out.assertions.append(a(
                        "display_caret_in_range",
                        ed.pendingCaretOffset
                            == expDispCaret,
                        "caret \(expDispCaret)",
                        "\(ed.pendingCaretOffset ?? -1)"))
                    out.assertions.append(a(
                        "display_diag",
                        diagCount(ctx,
                            "EDIT md enter \(pid) "
                                + "math@\(expDisp.start)+2") >= 1,
                        "math@\(expDisp.start)+2 x>=1",
                        "\(diagCount(ctx, "EDIT md enter"))"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
    }
}
#endif

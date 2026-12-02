// ── 桥内 UI 自检驱动 · 公式成像探针与斜杠执行场景族 ──
// 自 MomentBridgeUITestMath.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。

import Foundation
import SwiftUI
import UIKit


// ── EDT-21 成像链分判：math_capture_probe ──
// 沿革：fix_math_capture_device 专设的承载 ×
// 捕获面因子分判面随旧快照链整类退役
// （refactor_math_jsc_svg E18）；本景改指新
// 链（JSC 出 SVG + 原生栅格），判读三格：
// ① 生产格——唯一 tex 经 store 本体 ready +
// ink>0 + ready 行 via=jsc；② 无宿主格——
// 渲染全程窗口层级无新增视图、公式链名下无
// 网页视图（按类名计、不引其框架）；③ 度量
// 格——ready 行 WxH/d 与 store 终态 (图,
// descent) 自洽（SVG 度量真值直达记行）。
// tex 每 run 唯一（秒计数拼下标、标识符+下
// 标恒合法），进程内缓存不掩新成像。
enum UITestScenarioMathProbe {

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            probeStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 窗口层级普查（无宿主格判据）：关键窗口
    /// 子树视图总数 + 网页视图数（类名匹配）。
    static func windowCensus() -> (total: Int,
                                   web: Int) {
        let scenes = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
        let win = scenes.flatMap { $0.windows }
            .first(where: { $0.isKeyWindow })
            ?? scenes.flatMap { $0.windows }.first
        guard let win else { return (-1, -1) }
        var total = 0
        var web = 0
        var stack: [UIView] = [win]
        while let v = stack.popLast() {
            total += 1
            if String(describing: type(of: v))
                == "WKWebView" {
                web += 1
            }
            stack.append(contentsOf: v.subviews)
        }
        return (total, web)
    }

    static func probeStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "math probe: production "
                + "cell + no-host + metrics") {
            ctx, done in
            var out = UITestStepOutcome()
            let n = Int(Date()
                .timeIntervalSince1970) % 100_000
            let tex = "w_\(n)"
            let size: CGFloat = 17
            let store = MathImageStore.shared
            let before = windowCensus()
            _ = store.entry(tex: tex, fontSize: size)
            var waited = 0.0
            func finish(
                _ ready: (UIImage, CGFloat)?) {
                let after = windowCensus()
                out.assertions.append(
                    UITestShared.a(
                        "probe_prod_ready",
                        ready != nil,
                        "production entry ready",
                        ready != nil
                            ? "ready" : "not ready"))
                var ink = 0
                if let (img, _) = ready {
                    ink = MathImageStore
                        .inkPixels(img)
                }
                out.assertions.append(
                    UITestShared.a(
                        "probe_ink", ink > 0,
                        "ink>0", "ink=\(ink)"))
                let w = ctx.windowEntries()
                let readyLine = w.first {
                    $0.text.contains(
                        "MATH inline ready "
                        + "'\(tex)'")
                }
                out.assertions.append(
                    UITestShared.a(
                        "probe_via_jsc",
                        readyLine?.text.contains(
                            "via=jsc") == true,
                        "ready line via=jsc",
                        readyLine?.text ?? "none"))
                out.assertions.append(
                    UITestShared.a(
                        "probe_no_host",
                        before == after,
                        "window census unchanged "
                            + "(total, web)",
                        "before=\(before) "
                            + "after=\(after)"))
                var metricsOK = false
                var metricsAct = "none"
                if let (img, descent) = ready,
                   let line = readyLine {
                    let wh = "\(Int(img.size.width))"
                        + "x"
                        + "\(Int(img.size.height))"
                    let d = "d=" + String(
                        format: "%.1f", descent)
                    metricsOK = line.text.contains(wh)
                        && line.text.contains(d)
                    metricsAct = "want \(wh) \(d) "
                        + "in: \(line.text)"
                }
                out.assertions.append(
                    UITestShared.a(
                        "probe_metrics", metricsOK,
                        "ready line WxH/d == "
                            + "store metrics",
                        metricsAct))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
            func poll() {
                switch store.peek(tex: tex,
                                  fontSize: size) {
                case .ready(let img, let descent):
                    finish((img, descent))
                case .failed:
                    finish(nil)
                default:
                    waited += 0.25
                    if waited >= 8 {
                        finish(nil)
                    } else {
                        DispatchQueue.main
                            .asyncAfter(
                                deadline: .now()
                                    + 0.25) {
                            poll()
                        }
                    }
                }
            }
            poll()
        }
    }
}

// ── EDT-18/19 斜杠全链：slash_menu_flow ──
// 触发（SLASH open 行）→ 过滤（query/db 命中待
// 办）→ 键盘导航（moveSel 环绕的模型单路）→
// 执行（applySelected：成块型 + token 剥离 +
// 面板关闭 + EDIT slash 行）。执行抽样取块型
// 命令两例（todo/heading1）；行内命令抽样待
// U4b 块面 setText（选区态不在本批驱动面）。

enum UITestScenarioSlash {

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            // 触发段：首段喂 "/" → 面板开、首行
            // 选中 = 行序命令首项。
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
                    out.note = "fixture block "
                        + "missing"
                    done(out)
                    return
                }
                ctx.store["slashBlockId"] = pid
                UITestShared.feedBlockText(
                    ed, block, "/")
                ctx.waitDiag(
                    pattern: "SLASH open",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(
                        UITestShared.a(
                            "slash_open_logged",
                            !lines.isEmpty,
                            "SLASH open x1",
                            lines.first?.text
                                ?? "none"))
                    ctx.waitState(
                        surface:
                            "editor.slashPanel",
                        key: "open",
                        equals: "true",
                        timeoutMs: 5000) { ok, _ in
                        out.assertions.append(
                            UITestShared.a(
                                "panel_open", ok,
                                "true",
                                ctx.state(
                                    "editor.slashPanel",
                                    "open")
                                    ?? "none"))
                        let want = SlashCmds
                            .rowCommands("")
                            .first?.act ?? ""
                        let got = ctx.state(
                            "editor.slashPanel",
                            "selAct") ?? "none"
                        out.assertions.append(
                            UITestShared.a(
                                "first_selected",
                                got == want,
                                want, got))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            },
            // 过滤段：喂 "/db" → query=db、选中
            // = 待办（拼音首字母命中）。
            UITestStep(
                kind: "invoke",
                label: "slash filters by pinyin") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = ctx.store[
                        "slashBlockId"] as? String,
                      let block = ed.blocks.first(
                        where: { $0.id == pid })
                else {
                    out.ok = false
                    out.note = "fixture block "
                        + "missing"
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
                    out.assertions.append(
                        UITestShared.a(
                            "query_db", ok, "db",
                            ctx.state(
                                "editor.slashPanel",
                                "query")
                                ?? "none"))
                    let got = ctx.state(
                        "editor.slashPanel",
                        "selAct") ?? "none"
                    out.assertions.append(
                        UITestShared.a(
                            "filter_hits_todo",
                            got == "todo",
                            "todo", got))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 导航段：回空 query，moveSel ±1 环
            // 绕——选中随行序命令表走、回退复位。
            UITestStep(
                kind: "invoke",
                label: "slash keyboard nav") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = ctx.store[
                        "slashBlockId"] as? String,
                      let block = ed.blocks.first(
                        where: { $0.id == pid }),
                      let panel = ctx.surface(
                        "editor.slashPanel")
                else {
                    out.ok = false
                    out.note = "fixture block "
                        + "missing"
                    done(out)
                    return
                }
                UITestShared.feedBlockText(
                    ed, block, "/")
                let cmds = SlashCmds
                    .rowCommands("")
                guard cmds.count >= 2 else {
                    out.ok = false
                    out.note = "command table "
                        + "too small"
                    done(out)
                    return
                }
                panel.actions["moveSel"]?(1)
                let got1 = ctx.state(
                    "editor.slashPanel",
                    "selAct") ?? "none"
                out.assertions.append(UITestShared.a(
                    "nav_down_one",
                    got1 == cmds[1].act,
                    cmds[1].act, got1))
                panel.actions["moveSel"]?(-1)
                let got0 = ctx.state(
                    "editor.slashPanel",
                    "selAct") ?? "none"
                out.assertions.append(UITestShared.a(
                    "nav_back_to_first",
                    got0 == cmds[0].act,
                    cmds[0].act, got0))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            // 执行段一：/db → applySelected →
            // 段成待办、token 剥净、面板关、行
            // 在位。
            UITestStep(
                kind: "invoke",
                label: "slash applies todo") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = ctx.store[
                        "slashBlockId"] as? String,
                      let block = ed.blocks.first(
                        where: { $0.id == pid }),
                      let panel = ctx.surface(
                        "editor.slashPanel")
                else {
                    out.ok = false
                    out.note = "fixture block "
                        + "missing"
                    done(out)
                    return
                }
                UITestShared.feedBlockText(
                    ed, block, "/db")
                panel.actions["applySelected"]?(nil)
                ctx.waitDiag(
                    pattern: "EDIT slash todo",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(
                        UITestShared.a(
                            "slash_todo_logged",
                            !lines.isEmpty,
                            "EDIT slash todo x1",
                            lines.first?.text
                                ?? "none"))
                    let after = ed.blocks.first(
                        where: { $0.id == pid })
                    out.assertions.append(
                        UITestShared.a(
                            "block_became_todo",
                            after?.type == "todo",
                            "todo",
                            after?.type ?? "none"))
                    out.assertions.append(
                        UITestShared.a(
                            "token_stripped",
                            after?.text
                                .contains("/db")
                                == false,
                            "no /db in text",
                            after?.text ?? "none"))
                    out.assertions.append(
                        UITestShared.a(
                            "panel_closed",
                            ctx.state(
                                "editor.slashPanel",
                                "open") == "false",
                            "false",
                            ctx.state(
                                "editor.slashPanel",
                                "open")
                                ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 执行段二（EDT-19 抽样）：段落乙
            // /bt1 → 一级标题（level=1 落 attrs）。
            UITestStep(
                kind: "invoke",
                label: "slash applies heading1") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pids = ctx.store[
                        "paragraphIds"]
                        as? [String],
                      pids.count >= 2,
                      let block = ed.blocks.first(
                        where: { $0.id == pids[1] }),
                      let panel = ctx.surface(
                        "editor.slashPanel")
                else {
                    out.ok = false
                    out.note = "fixture block "
                        + "missing"
                    done(out)
                    return
                }
                UITestShared.feedBlockText(
                    ed, block, "/bt1")
                panel.actions["applySelected"]?(nil)
                ctx.waitDiag(
                    pattern: "EDIT slash "
                        + "heading1",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(
                        UITestShared.a(
                            "slash_h1_logged",
                            !lines.isEmpty,
                            "EDIT slash heading1 "
                                + "x1",
                            lines.first?.text
                                ?? "none"))
                    let after = ed.blocks.first(
                        where: { $0.id == pids[1] })
                    out.assertions.append(
                        UITestShared.a(
                            "block_became_h1",
                            after?.type
                                == "heading"
                                && after?.level
                                    == 1,
                            "heading level 1",
                            (after?.type ?? "none")
                                + "/"
                                + "\(after?.level ?? -1)"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            UITestShared.closeStep(),
        ]
    }
}

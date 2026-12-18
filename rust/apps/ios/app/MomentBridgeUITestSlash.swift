// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 公式成像探针场景 ──
// 自 MomentBridgeUITestMath.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。
// 斜杠执行景（旧 UITestScenarioSlash）已随
// MD 双态批迁 MomentBridgeUITestMdDualState
// .swift（景名 md_dual_state），本文件只余
// math_capture_probe。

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
            let dark = UIApplication.shared.windows
                .first(where: { $0.isKeyWindow })?
                .traitCollection.userInterfaceStyle
                == .dark
            _ = store.entry(tex: tex, fontSize: size,
                            dark: dark)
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
                                  fontSize: size,
                                  dark: dark) {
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

// ── I1 编辑会话转移景：editor_session ──
// 锁行为不锁文本：斜杠会话开→失效单点清浏览位、
// MD 双态派生四态、认领耗尽清悬空 editing、编辑
// 中 MD 段不换游程宿主。驱动经模型具名入口与
// 手势同体，键盘呈现不在证据面。
enum UITestScenarioEditorSession {
    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            UITestStep(
                kind: "assert",
                label: "session transitions") {
                ctx, done in
                var out = UITestStepOutcome()
                func a(_ n: String, _ pass: Bool,
                       _ e: String, _ got: String) {
                    out.assertions.append(
                        UITestShared.a(n, pass, e, got))
                }
                guard let ed = UITestShared
                        .seatedEditor(ctx),
                      let pid = (ctx.store[
                        "paragraphIds"]
                        as? [String])?.first,
                      let block = ed.blocks.first(
                        where: { $0.id == pid })
                else {
                    out.ok = false
                    out.note = "fixture missing"
                    done(out)
                    return
                }
                // 斜杠会话：开→失效单点同清浏览位。
                UITestShared.feedBlockText(
                    ed, block, "/")
                a("slash_session_open",
                  ed.slashSession.isOpen
                      && ed.slashBlockId == pid,
                  "open@pid",
                  "\(ed.slashBlockId ?? "nil")")
                ed.slashBrowse = true
                ed.invalidateSlashSession(
                    reason: "scene")
                a("slash_invalidate_clears_browse",
                  !ed.slashSession.isOpen
                      && !ed.slashBrowse,
                  "closed+browse=false",
                  "open=\(ed.slashSession.isOpen) "
                      + "browse=\(ed.slashBrowse)")
                // MD 双态派生：源码→编辑→预览。
                UITestShared.feedBlockText(
                    ed, block, "# 标题")
                ed.editingBlockId = nil
                ed.focusBlockId = nil
                a("md_preview_state",
                  ed.mdSessionState(for: block)
                      == .preview
                      && ed.isMdPreview(block),
                  "preview",
                  ed.mdBranch(for: block))
                ed.beginMdEdit(block)
                a("md_editing_state",
                  ed.mdSessionState(for: block)
                      == .editing
                      && ed.isMdEditing(block),
                  "editing",
                  ed.mdBranch(for: block))
                // 宿主稳定：编辑中 MD 段留在游程。
                let units = RunFormation.units(
                    for: ed.blocks, editor: ed)
                let inRun = units.contains {
                    if case .run(let bs) = $0 {
                        return bs.contains {
                            $0.id == pid
                        }
                    }
                    return false
                }
                a("md_editing_host_stable", inRun,
                  "run member while editing",
                  "units=\(units.count)")
                // 认领耗尽：悬空 editing 被收口清。
                ed.focusClaimExhausted(
                    blockId: pid, via: "scene")
                a("claim_exhausted_clears_editing",
                  ed.editingBlockId == nil
                      && ed.focusBlockId == nil
                      && ed.mdSessionState(
                          for: block) == .preview,
                  "editing/focus nil, preview",
                  "editing="
                      + "\(ed.editingBlockId ?? "nil")"
                      + " branch="
                      + ed.mdBranch(for: block))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            },
            UITestShared.closeStep(),
        ]
    }
}

// ── cycles 行内八项步（SZ216 体量拆分自
// MomentBridgeUITestMdDualStateCycles.swift
// 迁入，判读逐字不变）：选区套用八项 + runMap
// 段界两拍稳定收敛，步表以 inlineActStep()
// 入列。
extension UITestScenarioMdDualStateCycles {
    static func inlineActStep() -> UITestStep {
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
            }
    }
}
#endif

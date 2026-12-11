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
#endif

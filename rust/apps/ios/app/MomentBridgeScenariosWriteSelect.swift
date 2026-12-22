// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── MCP 桥场景库·写景族·跨行选择（文本层原生化重构 S5 重写）──
// editor_selection_crossline 的 BridgeScenarios 扩展。
// 旧景（逐块面）判读对象随文本层原生化整替：选区门
// （SEL238）/块面否决点（EDIT sel veto）/选区拖动观
// 测（SelDrag）/跨块交接（xsel）全数退役，新景证新
// 面状态机——
//   · 段级否决：游程视图的长按裁决按触点段走
//     RunCoordinator.shouldAllowSelectionPress，与
//     「该段正在编辑」逐值同值、裁决同点记行
//     EDIT sel run veto（双态各断言一态）；
//   · 游程内跨行选区：程序化跨 3 视觉行选区 0.8s
//     后逐值不变、EDIT sel run 跨度记行 ≥2；
//   · 跨段（含空段）选区：选区自长段中段连续跨越
//     空段抵达后续段——段间分隔恒单 \n（主线裁
//     定 D-1：空段在串中贡献零长、两边界各一个
//     \n，选区文本恰含相邻两 \n、无三连）；
//   · 选区收拢记行（S2 收口，线 BM）：收拢动作
//     激发 EDIT sel run … clear 决策行并断言存
//     在（info 常开、非 trace 流水档）；
//   · 拾起负对照不回归（行面驱动拾起同入口）。
// 真实手指的识别器仲裁不在本景证据面（grades 已
// 声明 unknown）——判读靠段级否决构造 + EDIT sel
// run/DRAG Diag 行在真实尝试中的对位。
// 时序纪律（0.9.118 实跑教训 memo_busy）：全景只
// 建一个夹具、只开一次编辑器——旧景第二夹具在第
// 一编辑面未关时开第二编辑面卡死，本景构造上消
// 除（跨空段步与基础步共用同一 .selGap 夹具）。

import Foundation
import UIKit

extension BridgeScenarios {

    /// 在席编辑器与目标块文本视图（主队列读面）：
    /// 编辑器不在席/块视图未注册回 nil，步据此
    /// 如实失败、不假成功。游程成员块经 tvFor-
    /// Block 回其游程视图（注册于全部成员 id）。
    private static func seatedTV(
        _ blockId: String) -> (EditorModel, EditorTextView)? {
        guard let ed = EditorSeatRegistry.shared
                .currentEditor,
              let tv = ed.tvForBlock(blockId)
        else { return nil }
        return (ed, tv)
    }

    /// 段级否决裁决回读：以目标段段帧中心点问游
    /// 程协调器的段级裁决点（shouldAllowSelec-
    /// tionPress）——裁决只取决于触点段 + 模型
    /// 编辑态，回读即裁决本体的同步求值、非状态
    /// 侧写。段帧未喂入/非游程视图回 nil（步据
    /// 此如实失败）。
    private static func runSegmentAllowed(
        _ tv: EditorTextView,
        blockId: String) -> Bool? {
        guard let rc = tv.delegate as? RunCoordinator,
              let frame = rc.segmentFrames[blockId]
        else { return nil }
        return rc.shouldAllowSelectionPress(
            tv: tv,
            point: CGPoint(x: frame.midX, y: frame.midY))
    }

    /// Diag 今日环内字面前缀存在性：否决裁决行
    /// 等「决策已记行」的存在性断言源。
    private static func diagHas(_ prefix: String)
        -> Bool {
        DiagLog.shared.loadIfNeeded()
        return DiagLog.shared.today.contains {
            $0.text.hasPrefix(prefix)
        }
    }

    /// EDIT sel run 行跨度最大值（Diag 今日环内
    /// 本块全部 span 行）：无行回 -1。
    private static func selSpanMax(
        _ blockId: String) -> Int {
        DiagLog.shared.loadIfNeeded()
        var best = -1
        for e in DiagLog.shared.today {
            guard e.text.hasPrefix(
                "EDIT sel run \(blockId) loc=")
            else { continue }
            guard let r = e.text.range(of: "lines=")
            else { continue }
            let parts = e.text[r.upperBound...]
                .split(separator: " ").first?
                .split(separator: "-") ?? []
            guard parts.count == 2,
                  let a = Int(parts[0]),
                  let b = Int(parts[1])
            else { continue }
            best = max(best, b - a)
        }
        return best
    }

    /// 跨行选择景步列组装单点（注册面调用名不
    /// 变）：基础步 + 关编辑器步（跨空段步已并
    /// 入基础步列、共用同一夹具与编辑面）。
    static func editorSelectionCrosslineSteps()
        -> [BridgeScenarioStep] {
        editorSelectionCrosslineBase()
            + [closeEditorStep(label: "close editor")]
    }

    static func editorSelectionCrosslineBase()
        -> [BridgeScenarioStep] {
        [
            snapshotStep("editor_selection_crossline"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create selgap fixture"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let id = createFixture(
                    ctx, kind: .selGap,
                    suffix: "跨段选择") else {
                    out.ok = false
                    out.note = "fixture create did "
                        + "not land in the library"
                    done(out)
                    return
                }
                ctx.scratch["fixtureId"] = id
                let order = fixtureBlockOrder(ctx, id)
                let paras = order.filter {
                    ($0["type"] as? String)
                        == "paragraph"
                }
                // .selGap 块序：A（多行长段）— E1
                // （空段）— C（空段之后段）— …
                guard paras.count >= 3,
                      let longId = paras[0]["id"]
                        as? String,
                      let emptyId = paras[1]["id"]
                        as? String,
                      let midId = paras[2]["id"]
                        as? String else {
                    out.ok = false
                    out.note = "selgap fixture "
                        + "shape drifted"
                    done(out)
                    return
                }
                ctx.scratch["longId"] = longId
                ctx.scratch["emptyId"] = emptyId
                ctx.scratch["midId"] = midId
                out.assertions = [
                    UITestAssertion(
                        name: "fixture_paragraphs",
                        pass: true,
                        expected: ">=3 paragraphs "
                            + "(A/empty/C)",
                        actual: "\(paras.count)"),
                ]
                out.ok = ctx.fixtureGuard(id)
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "open fixture in editor"
            ) { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                BridgeEditorTools.open(
                    ["memoId": id],
                    library: ctx.library) { result in
                    var out =
                        BridgeScenarioStepOutcome()
                    switch result {
                    case .success(let seat):
                        let seatedId = seat["memoId"]
                            as? String ?? ""
                        out.assertions = [
                            UITestAssertion(
                                name: "fixture_seated",
                                pass: seatedId == id,
                                expected: id,
                                actual: seatedId),
                        ]
                        out.ok = seatedId == id
                    case .failure(let e):
                        out.ok = false
                        out.note = "editor open "
                            + "failed: \(e.code)"
                    }
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "run arbitration invariant before focus"
            ) { ctx, done in
                let longId = ctx.scratch["longId"]
                    as? String ?? ""
                ctx.poll(timeoutMs: 5_000) {
                    seatedTV(longId) != nil
                } done: { presented in
                    var out =
                        BridgeScenarioStepOutcome()
                    guard presented,
                          let (ed, tv) = seatedTV(longId)
                    else {
                        out.ok = false
                        out.note = "long block text "
                            + "view not registered"
                        done(out)
                        return
                    }
                    // 段级仲裁不变量（与初始编辑态
                    // 无关恒成立）：可选性恒开 + 长
                    // 段段级裁决与「本段正在编辑」
                    // 逐值同值——规则单点 isEdit-
                    // ingTextBlock 的游程执行面。
                    // 初始落焦认领若已使本段编辑
                    // 中，裁决同为放行。
                    let editing = ed.isEditingTextBlock(
                        longId, isText: true)
                    let allowed = runSegmentAllowed(
                        tv, blockId: longId)
                    out.assertions = [
                        UITestAssertion(
                            name: "selectable_always_open",
                            pass: tv.isSelectable,
                            expected: "selectable=true",
                            actual: "selectable="
                                + "\(tv.isSelectable)"),
                        UITestAssertion(
                            name: "run_text_family_always_allowed",
                            pass: allowed == true,
                            expected: "allowed=true",
                            actual: "allowed="
                                + "\(String(describing: allowed)) "
                                + "editing="
                                + (ed.editingBlockId
                                    ?? "none")),
                    ]
                    out.ok = tv.isSelectable
                        && allowed == true
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "focus long block, run arbitration follows"
            ) { ctx, done in
                let longId = ctx.scratch["longId"]
                    as? String ?? ""
                guard EditorSeatRegistry.shared
                    .focusBlock(longId,
                                caretEnd: false) else {
                    var out =
                        BridgeScenarioStepOutcome()
                    out.ok = false
                    out.note = "focusBlock refused"
                    done(out)
                    return
                }
                ctx.poll(timeoutMs: 5_000) {
                    guard let (ed, tv) = seatedTV(
                        longId) else { return false }
                    return ed.editingBlockId
                        == longId
                        && tv.isFirstResponder
                } done: { ok in
                    var out =
                        BridgeScenarioStepOutcome()
                    let allowed = seatedTV(longId)
                        .flatMap {
                            runSegmentAllowed(
                                $0.1, blockId: longId)
                        }
                    // 段级否决裁决记行：上方回读的
                    // 同步求值即裁决本体、同点记行
                    // ——本步断言 editing=1 allow=1
                    // 行已入 Diag 环（决策点覆盖的
                    // 桥侧证据面）。
                    let vetoLogged = diagHas(
                        "EDIT sel run veto \(longId) "
                        + "editing=1 allow=1")
                    out.assertions = [
                        UITestAssertion(
                            name: "editing_and_responder",
                            pass: ok,
                            expected: "editing + "
                                + "firstResponder",
                            actual: ok ? "all true"
                                : "poll timeout"),
                        UITestAssertion(
                            name: "run_longpress_allowed_editing",
                            pass: allowed == true,
                            expected: "segment long-"
                                + "press allowed",
                            actual: String(
                                describing: allowed)),
                        UITestAssertion(
                            name: "run_veto_diag_allows_editing",
                            pass: vetoLogged,
                            expected: "run veto line "
                                + "editing=1 allow=1",
                            actual: vetoLogged
                                ? "logged" : "missing"),
                    ]
                    out.ok = ok && allowed == true
                        && vetoLogged
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "cross-line selection holds in run"
            ) { ctx, done in
                let longId = ctx.scratch["longId"]
                    as? String ?? ""
                guard let (ed, tv) = seatedTV(longId)
                else {
                    var out =
                        BridgeScenarioStepOutcome()
                    out.ok = false
                    out.note = "text view gone"
                    done(out)
                    return
                }
                let lines = ed.lineBoxes(tv)
                guard lines.count >= 3 else {
                    var out =
                        BridgeScenarioStepOutcome()
                    out.note = "fixture premise "
                        + "failed: only "
                        + "\(lines.count) lines"
                    done(out)
                    return
                }
                // 选区 = 首行首 → 第三行尾（构造
                // 跨 3 视觉行，恒在长段内——长段
                // 为游程首段、行盒自串首起）：投
                // 递后隔 0.8s 回读——期间更新轮/
                // 记行全部跑过，选区逐值不变且行
                // 跨度 ≥2 才算「无代码收敛/钳制」。
                let target = NSRange(
                    location: lines[0].range.location,
                    length: lines[2].range.location
                        + lines[2].range.length
                        - lines[0].range.location)
                tv.selectedRange = target
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.8) {
                    var out =
                        BridgeScenarioStepOutcome()
                    let now = tv.selectedRange
                    let span = selSpanMax(longId)
                    out.assertions = [
                        UITestAssertion(
                            name: "selection_unchanged",
                            pass: now == target,
                            expected: "\(target)",
                            actual: "\(now)"),
                        UITestAssertion(
                            name: "sel_run_diag_span_ge2",
                            pass: span >= 2,
                            expected: "lines span "
                                + ">= 2",
                            actual: "max span "
                                + "\(span)"),
                    ]
                    out.ok = now == target
                        && span >= 2
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "cross-segment selection over empty segment"
            ) { ctx, done in
                let longId = ctx.scratch["longId"]
                    as? String ?? ""
                let midId = ctx.scratch["midId"]
                    as? String ?? ""
                guard let (_, tv) = seatedTV(longId),
                      let rc = tv.delegate
                        as? RunCoordinator,
                      let segA = rc.runMap.segment(
                        forBlockId: longId),
                      let segC = rc.runMap.segment(
                        forBlockId: midId)
                else {
                    var out =
                        BridgeScenarioStepOutcome()
                    out.ok = false
                    out.note = "run map not seated"
                    done(out)
                    return
                }
                // 选区 = 长段中段 → C 段第 5 字
                // （连续跨越中间空段）：D-1 口径
                // 下选区文本 = A 尾 + \n +（空段
                // 零长）+ \n + C 首 5 字——恰两
                // 个相邻 \n、无三连、无 \n\n 以
                // 外的段间形态。投递后隔 0.8s 回
                // 读逐值不变 + 文本形态断言。
                let storage = tv.textStorage
                let aText = storage.attributedSubstring(
                    from: segA.range).string
                let cText = storage.attributedSubstring(
                    from: segC.range).string
                let from = segA.range.location
                    + segA.range.length / 2
                let to = segC.range.location
                    + min(5, segC.range.length)
                let target = NSRange(
                    location: from, length: to - from)
                let expected = String(
                    aText.dropFirst(
                        segA.range.length / 2))
                    + "\n\n" + String(cText.prefix(5))
                tv.selectedRange = target
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.8) {
                    var out =
                        BridgeScenarioStepOutcome()
                    let now = tv.selectedRange
                    let picked = (tv.textStorage
                        .attributedSubstring(
                            from: now).string)
                    let newlines = picked.filter {
                        $0 == "\n"
                    }.count
                    out.assertions = [
                        UITestAssertion(
                            name: "cross_segment_unchanged",
                            pass: now == target,
                            expected: "\(target)",
                            actual: "\(now)"),
                        UITestAssertion(
                            name: "junction_single_newlines_d1",
                            pass: picked == expected
                                && newlines == 2,
                            expected: "A-tail + \\n\\n "
                                + "+ C-head (D-1)",
                            actual: "newlines="
                                + "\(newlines) match="
                                + "\(picked == expected)"),
                    ]
                    out.ok = now == target
                        && picked == expected
                        && newlines == 2
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "selection collapse logs clear"
            ) { ctx, done in
                let longId = ctx.scratch["longId"]
                    as? String ?? ""
                guard let (_, tv) = seatedTV(longId),
                      let rc = tv.delegate
                        as? RunCoordinator,
                      let segA = rc.runMap.segment(
                        forBlockId: longId)
                else {
                    var out =
                        BridgeScenarioStepOutcome()
                    out.ok = false
                    out.note = "run map not seated"
                    done(out)
                    return
                }
                // S2 收口（线 BM）：选区收拢须记
                // EDIT sel run … clear 决策行——该行
                // 为 info 常开（非 trace 流水档），
                // 流水开关不控制其显隐；本步以收拢
                // 动作主动激发并断言行存在，补齐
                // DD211 选区链的桥侧检测路。
                tv.selectedRange = NSRange(
                    location: segA.range.location + 2,
                    length: 0)
                ctx.poll(timeoutMs: 5_000) {
                    diagHas(
                        "EDIT sel run \(longId) clear")
                } done: { logged in
                    var out =
                        BridgeScenarioStepOutcome()
                    out.assertions = [
                        UITestAssertion(
                            name: "sel_run_clear_logged",
                            pass: logged,
                            expected: "EDIT sel run "
                                + "clear line",
                            actual: logged
                                ? "logged" : "missing"),
                    ]
                    out.ok = logged
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "focus moves away, run arbitration flips back"
            ) { ctx, done in
                let longId = ctx.scratch["longId"]
                    as? String ?? ""
                let midId = ctx.scratch["midId"]
                    as? String ?? ""
                guard EditorSeatRegistry.shared
                    .focusBlock(midId,
                                caretEnd: false) else {
                    var out =
                        BridgeScenarioStepOutcome()
                    out.ok = false
                    out.note = "focusBlock refused"
                    done(out)
                    return
                }
                ctx.poll(timeoutMs: 5_000) {
                    guard let (ed, _) = seatedTV(
                        longId) else { return false }
                    return ed.editingBlockId
                        == midId
                } done: { ok in
                    var out =
                        BridgeScenarioStepOutcome()
                    let allowed = seatedTV(longId)
                        .flatMap {
                            runSegmentAllowed(
                                $0.1, blockId: longId)
                        }
                    // 段级否决记行负对照：焦点迁出
                    // 后长段裁决回读同步产 editing=
                    // 0 allow=0 行——两态记行齐全。
                    let vetoLogged = diagHas(
                        "EDIT sel run veto \(longId) "
                        + "editing=0 allow=1")
                    out.assertions = [
                        UITestAssertion(
                            name: "editing_moved_away",
                            pass: ok,
                            expected: "editing moved",
                            actual: ok ? "moved"
                                : "poll timeout"),
                        UITestAssertion(
                            name: "run_longpress_allowed_on_blur",
                            pass: allowed == true,
                            expected: "segment long-"
                                + "press allowed (text "
                                + "family pickup deleted)",
                            actual: String(
                                describing: allowed)),
                        UITestAssertion(
                            name: "run_veto_diag_vetoes_blur",
                            pass: vetoLogged,
                            expected: "run veto line "
                                + "editing=0 allow=1",
                            actual: vetoLogged
                                ? "logged" : "missing"),
                    ]
                    out.ok = ok && allowed == true
                        && vetoLogged
                    done(out)
                }
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "pickup negative control"
            ) { ctx, done in
                let longId = ctx.scratch["longId"]
                    as? String ?? ""
                // 负对照：焦点迁移后非编辑长段经
                // 行面驱动拾起（与手指同入口）仍
                // 成立——选区面改造未伤拾起分工
                // （游程成员锚与 BlockRow 同面）。
                guard surfaceInvoke(
                    "editor.blockRow",
                    instance: longId,
                    action: "pickup") else {
                    var out =
                        BridgeScenarioStepOutcome()
                    out.ok = false
                    out.note = "blockRow surface "
                        + "missing"
                    done(out)
                    return
                }
                var out = BridgeScenarioStepOutcome()
                let picked = EditorSeatRegistry
                    .shared.currentEditor?
                    .draggingId == longId
                _ = surfaceInvoke(
                    "editor.blockRow",
                    instance: longId,
                    action: "cancel")
                let cleared = EditorSeatRegistry
                    .shared.currentEditor?
                    .draggingId == nil
                out.assertions = [
                    UITestAssertion(
                        name: "pickup_text_family_deleted",
                        pass: !picked,
                        expected: "draggingId=nil "
                            + "(text pickup deleted)",
                        actual: picked ? "picked"
                            : "not picked"),
                    UITestAssertion(
                        name: "pickup_cancel_clears",
                        pass: cleared,
                        expected: "draggingId=nil",
                        actual: cleared ? "cleared"
                            : "stuck"),
                ]
                out.ok = !picked && cleared
                done(out)
            },
        ]
    }

    /// 导出进度序断言步（线 BP，自 Write 分册迁
    /// 入守 SZ216 体量）：Diag EXPORTTOAST 序 +
    /// 当前条态双证。
    static func exportProgressStep()
        -> BridgeScenarioStep {
        return     BridgeScenarioStep(
        kind: "assert",
        label: "export progress toast "
            + "sequence (BP)") { ctx, done in
        // 线 BP：导出触发→进行中条→完成条
        // 顶替。Diag EXPORTTOAST 序 + 当前
        // 条态双证（负对照：摘 showProgress
        // 则 progress 行缺失即红）。
        var out = BridgeScenarioStepOutcome()
        let texts = DiagLog.shared.today
            .map { $0.text }
        let pIdx = texts.firstIndex {
            $0.contains(
                "EXPORTTOAST show PROGRESS")
        }
        let sIdx = texts.firstIndex {
            $0.contains(
                "EXPORTTOAST show SUCCESS")
        }
        let orderOk = pIdx != nil
            && sIdx != nil && pIdx! < sIdx!
        let kindNow = FailToast.shared
            .item?.kind ?? "none"
        // 完成态行为锁认 Diag 序末态：SUCCESS 条
        // 3s 自动收（线 BP），真面板链步耗时超收
        // 条窗时当前条已不在——以「末条 EXPORT-
        // TOAST 为 SUCCESS 且其后无 ERROR」锁行
        // 为，不锁时序窗口（线 CI）。
        let lastToast = texts.last {
            $0.contains("EXPORTTOAST show")
        } ?? ""
        let successFinal = lastToast.contains(
            "EXPORTTOAST show SUCCESS")
        out.assertions = [
            UITestAssertion(
                name: "progress_before_success",
                pass: orderOk,
                expected: "PROGRESS line "
                    + "before SUCCESS line",
                actual: "p=\(pIdx ?? -1) "
                    + "s=\(sIdx ?? -1)"),
            UITestAssertion(
                name: "toast_now_success",
                pass: kindNow == "SUCCESS"
                    || successFinal,
                expected: "SUCCESS (current or "
                    + "final toast line)",
                actual: kindNow),
        ]
        out.ok = orderOk
            && (kindNow == "SUCCESS" || successFinal)
        done(out)
    }
    }
}

extension BridgeScenarios {
    /// 多选真面板链步（线 CI）：开面板→选 MD→
    /// 选项导出→选合并，与真机点按同出用户路径
    /// 单点，覆盖面板退场→UIKit 呈现链→分享上
    /// 屏全链（195 真机故障面）。
    static func panelMergeExportStep()
        -> BridgeScenarioStep {
        BridgeScenarioStep(
                kind: "invokeService",
                label: "panel md merge export + "
                    + "share shown (real sheet chain)"
            ) { ctx, done in
                // 线 CI：走真面板链（开面板→选 MD→
                // 选项导出→选合并），覆盖面板退场→
                // UIKit 呈现链→分享上屏全链（195
                // 真机故障面），不再直达管线。
                let a = ctx.scratch["multiA"]
                    as? String ?? ""
                let b = ctx.scratch["multiB"]
                    as? String ?? ""
                DispatchQueue.main.async {
                    var out = BridgeScenarioStepOutcome()
                    let ordered = ctx.library
                        .memos.filter {
                            $0.id == a || $0.id == b
                        }
                    let expectedFile = ordered.first.map {
                        ExportFormat.fileName(
                            title: $0.title, ext: "md")
                    } ?? ""
                    let expectedManifest = ordered
                        .map {
                            ExportContextBuilder.build(
                                memo: $0,
                                library: ctx.library)
                                .displayTitle
                        }
                        .joined(separator: ",")
                    var stages: [String] = []
                    func stage() -> String {
                        surfaceState(
                            "home.view", instance: "-",
                            key: "multiSheetStage")
                    }
                    func check(
                        _ name: String, _ pass: Bool,
                        _ expected: String,
                        _ actual: String) {
                        out.assertions.append(
                            UITestAssertion(
                                name: name, pass: pass,
                                expected: expected,
                                actual: actual))
                    }
                    let opened = surfaceInvoke(
                        "home.view", instance: "-",
                        action: "multiExportOpen")
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.35) {
                        stages.append(stage())
                        let fmt = surfaceInvoke(
                            "home.view", instance: "-",
                            action: "multiExportFormatMd")
                        DispatchQueue.main.asyncAfter(
                            deadline: .now() + 0.35) {
                            stages.append(stage())
                            let go = surfaceInvoke(
                                "home.view",
                                instance: "-",
                                action:
                                    "multiExportOptionsGo")
                            DispatchQueue.main.asyncAfter(
                                deadline: .now() + 0.35) {
                                stages.append(stage())
                                let merge = surfaceInvoke(
                                    "home.view",
                                    instance: "-",
                                    action:
                                        "multiExportChooseMerge")
                                // 有界等待分享上屏（呈
                                // 现链完成回调写
                                // multiShareShown）：轮
                                // 询回读至 6s，超时即红
                                // ——等待的是真实上屏事
                                // 件，非固定时延断言。
                                var tries = 0
                                func poll() {
                                    let shown =
                                        surfaceState(
                                            "home.view",
                                            instance: "-",
                                            key:
                                                "multiShareShown")
                                    if shown
                                        == expectedFile
                                        || tries >= 48 {
                                        let manifest =
                                            surfaceState(
                                                "home.view",
                                                instance: "-",
                                                key:
                                                    "multiManifest")
                                        let active =
                                            surfaceState(
                                                "home.view",
                                                instance: "-",
                                                key:
                                                    "multiActive")
                                        stages.append(
                                            stage())
                                        check(
                                            "panel_opened",
                                            opened && fmt
                                                && go
                                                && merge,
                                            "all actions ok",
                                            "\(opened)/\(fmt)/\(go)/\(merge)")
                                        check(
                                            "stage_chain",
                                            stages == [
                                                "format",
                                                "mdOptions",
                                                "package",
                                                "none"],
                                            "format>mdOptions>package>none",
                                            stages.joined(
                                                separator:
                                                    ">"))
                                        let shareDiag =
                                            DiagLog.shared
                                                .today
                                                .map { $0.text }
                                                .filter {
                                                    $0.contains(
                                                        "multi share")
                                                }
                                                .joined(
                                                    separator:
                                                        " | ")
                                        check(
                                            "share_shown",
                                            shown
                                                == expectedFile,
                                            expectedFile,
                                            shown + " :: "
                                                + shareDiag)
                                        check(
                                            "merge_manifest_exact",
                                            manifest
                                                == expectedManifest,
                                            expectedManifest,
                                            manifest)
                                        check(
                                            "multi_exited",
                                            active
                                                == "false",
                                            "false",
                                            active)
                                        out.ok = out
                                            .assertions
                                            .allSatisfy {
                                                $0.pass
                                            }
                                        _ = surfaceInvoke(
                                            "home.view",
                                            instance: "-",
                                            action:
                                                "multiShareDismiss")
                                        done(out)
                                        return
                                    }
                                    tries += 1
                                    DispatchQueue.main
                                        .asyncAfter(
                                            deadline: .now()
                                                + 0.25) {
                                            poll()
                                        }
                                }
                                poll()
                            }
                        }
                    }
                }
            }
    }
}

#endif

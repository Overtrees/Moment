// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检 · 正文行内标签景（HT236，呈
// 现改判 2026-12-05 21:35）──
// hashtag_pill_roundtrip（景 id 沿用、期望改
// 判）：真实输入路径实跑——经注册表取在席块
// 的真 UITextView，becomeFirstResponder 后以
// 真委托链驱动（UITestScenarioUndoRedo.type-
// ViaDelegateChain：shouldChange → 放行才
// replace → didChange 落模型；非 feedBlock-
// Text 的模型喂入）。量法更正（fix_hashtag_
// enter_form_20261205）：UITextView.insertText
// 直写文本存储、绕过 shouldChange（0.9.76 真
// 机计数器实证，见 UndoRedo 驱动件头注）——
// 旧形态以 insertText 键入回车永不达拆块支，
// 117 装机步 3 红系量法红；结构键与普通键入
// 一律走委托链，IME 组字段保留 UITextInput
// 本道（setMarkedText + insertText 提交即组
// 字投递本体、App 的提交拍挂在 didChange 消
// 费面）。断言面（改判后）：
// 键入同拍成形（轮4恒涂）→ 回车提交转预览
// （fix3 改判：含标签段有效分类 rich、失焦
// 静态呈现——branch=preview + 预览承载标记
// 段逐值 + 段首尾前景 == 标签蓝 + 段上无背
// 景属性 + preview-kind/preview-paint Diag
// 成链 + 正文/runs 逐字无污染；旧「回车拆块
// 成形」期望随双态改判退役）→ 窗口渲染像素
// 判读（预览段内有蓝墨、无整片填充）→ 回编
// 辑选区可入标签内 + 删 # 辞焦后标签溶解 →
// 与 ==高亮== 并存互不串扰（预览呈现坐标判
// 读）。
// 旧胶囊断言（片段类在位 / 胶囊填充 + 圆角）
// 随正文胶囊呈现退役改判（血统：fix_native_
// 123_verdicts_20261205 件 2；卡面胶囊不在本
// 景面、由 home_card_tagonly 守）。物理键投
// 递/IME 组字不在证据面（目录 grades 注明）。

import Foundation
import SwiftUI
import UIKit

enum UITestScenarioHashtag {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    /// 在席编辑器 + 首个文本块 + 其真文本视图
    /// （实例随重建换代，每次现取、不缓存）。
    private static func liveTV(
        _ ctx: UITestRunContext
    ) -> (EditorModel, BlockState, EditorTextView)? {
        guard let ed = UITestShared.seatedEditor(ctx),
              let block = ed.blocks.first(
                where: { $0.isText }),
              let tv = ed.tvForBlock(block.id)
        else { return nil }
        return (ed, block, tv)
    }

    static func marks(
        _ tv: UITextView) -> [NSRange] {
        HashtagTagPaint.markedRanges(
            in: tv.textStorage)
    }

    /// 段偏移（文本层原生化重构 S5 适配）：目标
    /// 块在游程串中的段首偏移——游程视图经 Run-
    /// Map 换算、单块视图恒 0。本景的键入落点与
    /// marks 期望值一律经此换算（旧面块内坐标在
    /// 游程面须加段偏移，坐标单点在此、不散落）。
    private static func segOffset(
        _ tv: UITextView, _ blockId: String) -> Int {
        guard let rc = tv.delegate as? RunCoordinator,
              let seg = rc.runMap.segment(
                forBlockId: blockId)
        else { return 0 }
        return seg.range.location
    }

    /// 键入前光标落位目标段段首（游程面：视图共
    /// 享、光标不随 becomeFirstResponder 自动落
    /// 目标段，须显式投递；单块面等价 (0,0)）。
    private static func seatCaret(
        _ tv: UITextView, _ blockId: String) {
        tv.selectedRange = NSRange(
            location: segOffset(tv, blockId),
            length: 0)
    }

    /// 预览承载查找（fix3 改判）：失焦转预览后
    /// 段不在编辑注册表（tvForBlock 无此块），
    /// 呈现面是 MdTextGroupView 只读承载——按
    /// 「不可编辑 + 呈现文本逐值」在关键窗口子
    /// 树现取活承载，标记/前景/像素判读皆读其
    /// 真 textStorage（非派生重算冒充呈现）。
    static func previewCarrier(
        text: String) -> UITextView? {
        var win: UIWindow?
        for scene in UIApplication.shared
            .connectedScenes {
            guard let ws = scene as? UIWindowScene
            else { continue }
            for w in ws.windows {
                if w.isKeyWindow { win = w }
                if win == nil { win = w }
            }
        }
        guard let win else { return nil }
        var stack: [UIView] = [win]
        while let v = stack.popLast() {
            if let tv = v as? UITextView,
               !tv.isEditable, tv.text == text {
                return tv
            }
            stack.append(contentsOf: v.subviews)
        }
        return nil
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            // 步 2：聚焦首块、真输入 #标题——字面
            // 派生恒涂（轮4改判，血统：旧 F-2 编辑
            // 中恒字面、回车成形致 #ZZ 渲染恒黑，
            // Revyl 复测两轮）：键入同拍即成形。
            UITestStep(
                kind: "invoke",
                label: "type hashtag literal") {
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
                    seatCaret(tv, block.id)
                    UITestScenarioUndoRedo
                        .typeViaDelegateChain(tv, "#标题")
                    out.assertions.append(a(
                        "model_text_synced",
                        block.text == "#标题",
                        "#标题", block.text))
                    out.assertions.append(a(
                        "formed_while_typing",
                        marks(tv) == [NSRange(
                            location: segOffset(
                                tv, block.id),
                            length: 3)],
                        "tag mark (0,3)+offset",
                        "\(marks(tv))"))
                    out.assertions.append(a(
                        "editor_seat_kept",
                        ed.editingBlockId == block.id,
                        block.id,
                        ed.editingBlockId ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
            // 步 3：回车（真输入链 → MD 提交转预
            // 览，fix3 改判）：含标签段有效分类
            // rich、回车路由 commit——branch=
            // preview、编辑会话收口、预览承载标
            // 记段逐值 == #标题 全段、正文与
            // runs 逐字无污染、段首尾前景 == 标
            // 签蓝、段上无背景属性、preview-
            // kind/preview-paint Diag 成链。旧
            // 「回车拆块成形」期望退役（血统：
            // Revyl fix3 #ZZ 失焦黑字滞留可编辑
            // 面）。尾段 focusBelowMd 为步 6 留
            // 空块（提交不再拆块产空段）。
            UITestStep(
                kind: "invoke",
                label: "enter commits to preview") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let (_, block, tv) = liveTV(ctx)
                else {
                    out.ok = false
                    out.note = "live tv unavailable"
                    done(out)
                    return
                }
                UITestScenarioUndoRedo
                    .typeViaDelegateChain(tv, "\n")
                ctx.poll(timeoutMs: 5000) {
                    guard let ed = UITestShared
                        .seatedEditor(ctx),
                          let src = ed.blocks.first(
                            where: { $0.id == block.id })
                    else { return false }
                    return ed.mdBranch(for: src)
                        == "preview"
                        && ed.editingBlockId != src.id
                        && previewCarrier(
                            text: "#标题") != nil
                } done: { formed in
                    guard let ed = UITestShared
                        .seatedEditor(ctx),
                          let src = ed.blocks.first(
                            where: { $0.id == block.id })
                    else {
                        out.ok = false
                        out.note = "source block lost"
                        done(out)
                        return
                    }
                    let carrier = previewCarrier(
                        text: "#标题")
                    let carrierMarks = carrier.map {
                        marks($0)
                    } ?? []
                    out.assertions.append(a(
                        "tag_preview_on_enter",
                        formed
                            && carrierMarks == [NSRange(
                                location: 0, length: 3)],
                        "branch=preview marks=[(0,3)]",
                        "branch="
                            + ed.mdBranch(for: src)
                            + " marks=\(carrierMarks)"))
                    out.assertions.append(a(
                        "source_text_intact",
                        src.text == "#标题",
                        "#标题", src.text))
                    let runsText = src.runs.map {
                        $0["text"] as? String ?? ""
                    }.joined()
                    out.assertions.append(a(
                        "runs_unpolluted",
                        runsText == "#标题",
                        "#标题", runsText))
                    // 涂装真值（改判）：预览承载段首
                    // （`#` 本体位）与段尾前景逐点
                    // == 标签蓝——动态色按承载
                    // traits 解析后比对；段上不得有
                    // 背景属性（无填充面）。
                    let traits = carrier?
                        .traitCollection
                        ?? UITraitCollection.current
                    let accent = T.glassLabelAccentUI
                        .resolvedColor(with: traits)
                    func rgba(_ c: UIColor)
                        -> (CGFloat, CGFloat,
                            CGFloat, CGFloat) {
                        var r: CGFloat = 0
                        var g: CGFloat = 0
                        var b: CGFloat = 0
                        var al: CGFloat = 0
                        c.getRed(&r, green: &g,
                                 blue: &b, alpha: &al)
                        return (r, g, b, al)
                    }
                    let want = rgba(accent)
                    func isAccent(_ raw: Any?) -> Bool {
                        guard let c = raw as? UIColor
                        else { return false }
                        let v = rgba(c.resolvedColor(
                            with: traits))
                        return abs(v.0 - want.0) < 0.02
                            && abs(v.1 - want.1) < 0.02
                            && abs(v.2 - want.2) < 0.02
                            && v.3 > 0.9
                    }
                    let markRange = carrierMarks.first
                    var headOK = false
                    var tailOK = false
                    var chipOK = false
                    if let carrier, let markRange {
                        headOK = isAccent(
                            carrier.textStorage
                                .attribute(
                                    .foregroundColor,
                                    at: markRange.location,
                                    effectiveRange: nil))
                        tailOK = isAccent(
                            carrier.textStorage
                                .attribute(
                                    .foregroundColor,
                                    at: markRange.location
                                        + markRange.length
                                        - 1,
                                    effectiveRange: nil))
                        // chip 底（任务39 融合改判）：
                        // 段背景 == mdFaceTagBgUI
                        // 令牌值逐点对账。
                        let chipWant = rgba(T
                            .mdFaceTagBgUI
                            .resolvedColor(
                                with: traits))
                        carrier.textStorage
                            .enumerateAttribute(
                                .backgroundColor,
                                in: markRange,
                                options: []
                            ) { v, _, _ in
                                guard let c = v
                                    as? UIColor
                                else { return }
                                let got = rgba(c
                                    .resolvedColor(
                                        with: traits))
                                if abs(got.0
                                        - chipWant.0)
                                        < 0.02,
                                   abs(got.1
                                        - chipWant.1)
                                        < 0.02,
                                   abs(got.2
                                        - chipWant.2)
                                        < 0.02,
                                   abs(got.3
                                        - chipWant.3)
                                        < 0.02 {
                                    chipOK = true
                                }
                            }
                    }
                    out.assertions.append(a(
                        "tag_color_formed",
                        headOK && tailOK,
                        "fg == accent at # and tail",
                        "head=\(headOK) "
                            + "tail=\(tailOK)"))
                    out.assertions.append(a(
                        "tag_chip_fill_attr", chipOK,
                        "background == mdFaceTagBgUI",
                        chipOK ? "chip"
                            : "absent-or-diff"))
                    // preview-kind 于键入步首评分类
                    // 时 logOnce 落账（步窗口外），
                    // 成链判读认本作业全程行集。
                    let kindHit = DiagLog.shared.today
                        .contains {
                            $0.text.contains(
                                "EDIT hashtag "
                                + "preview-kind")
                        }
                    let paintHit = ctx.windowEntries()
                        .contains {
                            $0.text.contains(
                                "EDIT hashtag "
                                + "preview-paint")
                        }
                    out.assertions.append(a(
                        "diag_preview_chain_logged",
                        kindHit && paintHit,
                        "preview-kind + "
                            + "preview-paint lines",
                        "kind=\(kindHit) "
                            + "paint=\(paintHit)"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    // 步 6 空块：预览下方落点物化空
                    // 段（提交不拆块、无尾随空段自
                    // 产——单 Para 非块级预览）。
                    ed.focusBelowMd(src)
                    done(out)
                }
            },
            pixelStep(),
            // 步 5：预览回编辑（beginMdEdit 点按
            // 同体入口）后选区可入标签内任意偏移
            // （标签是显示层、文本仍是普通字
            // 面）；删 # 后辞焦——分类回 none、
            // 段回游程面且标签溶解（收敛断言）。
            UITestStep(
                kind: "invoke",
                label: "edit in tag + dissolve") {
                ctx, done in
                var out = UITestStepOutcome()
                // 守卫退出 note 逐面区分（审计
                // 行携 note，红时可判别守卫面：
                // 夹具 id / seatedEditor 在席核
                // 验 / 源块 / tv 落焦）。
                guard let srcId = ctx.store[
                        "srcBlockId"] as? String
                else {
                    out.ok = false
                    out.note = "step5 guard: "
                        + "srcBlockId missing"
                    done(out)
                    return
                }
                guard let ed = UITestShared
                        .seatedEditor(ctx)
                else {
                    out.ok = false
                    out.note = "step5 guard: "
                        + "seatedEditor nil "
                        + "(seat/fixture mismatch)"
                    done(out)
                    return
                }
                guard let src = ed.blocks.first(
                        where: { $0.id == srcId })
                else {
                    out.ok = false
                    out.note = "step5 guard: "
                        + "source block missing "
                        + "id=\(srcId)"
                    done(out)
                    return
                }
                // 聚焦认领有界重试耗尽时产品
                // 收口清会话（focusClaim-
                // Exhausted，模拟器挂载时序方
                // 差下 3 次即时重试可全落空）：
                // 景按用户重 tap 等价有界重发
                // beginMdEdit（认领在飞时不重
                // 发），尝试数与耗尽行入断言
                // 取证，不静默掩盖。
                var attempts = 0
                func exhaustedLines() -> [String] {
                    ctx.windowEntries()
                        .filter {
                            $0.text.contains(
                                "focus claim exhausted")
                        }
                        .map { $0.text }
                }
                attempts += 1
                ed.beginMdEdit(src)
                ctx.poll(timeoutMs: 8000) {
                    if let tv = ed.tvForBlock(srcId),
                       tv.isFirstResponder {
                        return true
                    }
                    if ed.focusBlockId == nil,
                       ed.editingBlockId == nil,
                       attempts < 3 {
                        attempts += 1
                        ed.beginMdEdit(src)
                    }
                    return false
                } done: { focused in
                    guard focused,
                          let tv = ed.tvForBlock(srcId)
                    else {
                        out.ok = false
                        let tail = exhaustedLines()
                            .last ?? "none"
                        if let tvNow = ed.tvForBlock(
                            srcId) {
                            out.note = "step5 guard: "
                                + "tv focus not landed "
                                + "isFirstResponder="
                                + "\(tvNow.isFirstResponder ? 1 : 0) "
                                + "editing="
                                + "\(ed.editingBlockId ?? "nil") "
                                + "attempts=\(attempts) "
                                + "exhausted=\(tail)"
                        } else {
                            out.note = "step5 guard: "
                                + "tv missing after "
                                + "beginMdEdit editing="
                                + "\(ed.editingBlockId ?? "nil") "
                                + "attempts=\(attempts) "
                                + "exhausted=\(tail)"
                        }
                        done(out)
                        return
                    }
                    out.assertions.append(a(
                        "refocus_claimed",
                        tv.isFirstResponder,
                        "focus landed",
                        "attempts=\(attempts) "
                        + "exhausted="
                        + "\(exhaustedLines().count)"))
                    // 选区坐标 = 段首 + 块内偏移
                    // （游程换算，segOffset 单点）。
                    let off = segOffset(tv, srcId)
                    tv.selectedRange = NSRange(
                        location: off + 1, length: 1)
                    out.assertions.append(a(
                        "selection_inside_tag",
                        tv.selectedRange == NSRange(
                            location: off + 1,
                            length: 1),
                        "(seg+1,1)",
                        "\(tv.selectedRange)"))
                    // 删 # 本体：委托链以选区 (段首,
                    // 1) + 空替换投递（与旧 delete-
                    // Backward 在落点 (1,0) 的删除等
                    // 值，但经 shouldChange 真链）。
                    tv.selectedRange = NSRange(
                        location: off, length: 1)
                    UITestScenarioUndoRedo
                        .typeViaDelegateChain(tv, "")
                    out.assertions.append(a(
                        "hash_deleted",
                        src.text == "标题",
                        "标题", src.text))
                    _ = tv.resignFirstResponder()
                    ctx.poll(timeoutMs: 5000) {
                        guard let tvNow = ed.tvForBlock(
                            srcId) else { return false }
                        return marks(tvNow).isEmpty
                            && ed.mdBranch(for: src)
                                == "source"
                    } done: { dissolved in
                        var now: [NSRange] = []
                        if let tvNow = ed.tvForBlock(
                            srcId) {
                            now = marks(tvNow)
                        }
                        out.assertions.append(a(
                            "tag_dissolved_on_blur",
                            dissolved,
                            "no tag marks, "
                                + "branch=source",
                            "\(now) branch="
                                + ed.mdBranch(for: src)))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            },
            // 步 6：并存——同段 ==高亮== 与 #标签：
            // 回车提交转预览后标签只落标签段（呈
            // 现坐标：定界符不进呈现，#标签 在
            // 「高亮 与 」后下标 5 起长 3）、高亮
            // 底仍在、正文逐字不变（既有 acts 不
            // 回归）。尾段 focusBelowMd 为步 7 留
            // 空块。
            UITestStep(
                kind: "invoke",
                label: "coexist with highlight") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let ed = UITestShared
                    .seatedEditor(ctx),
                      let blank = ed.blocks.first(
                        where: { $0.isText
                            && $0.text.isEmpty }),
                      let tv = ed.tvForBlock(blank.id)
                else {
                    out.ok = false
                    out.note = "blank block unavailable"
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
                    seatCaret(tv, blank.id)
                    let literal = "==高亮== 与 #标签"
                    UITestScenarioUndoRedo
                        .typeViaDelegateChain(tv, literal)
                    UITestScenarioUndoRedo
                        .typeViaDelegateChain(tv, "\n")
                    ctx.poll(timeoutMs: 5000) {
                        guard let carrier =
                            previewCarrier(
                                text: "高亮 与 #标签")
                        else { return false }
                        return marks(carrier)
                            == [NSRange(location: 5,
                                        length: 3)]
                            && ed.mdBranch(for: blank)
                                == "preview"
                    } done: { formed in
                        var carrierMarks: [NSRange] = []
                        var tint = false
                        if let carrier =
                            previewCarrier(
                                text: "高亮 与 #标签") {
                            carrierMarks = marks(carrier)
                            carrier.textStorage
                                .enumerateAttribute(
                                    .backgroundColor,
                                    in: NSRange(
                                        location: 0,
                                        length: carrier
                                            .textStorage
                                            .length)
                                ) { v, _, _ in
                                    if v != nil {
                                        tint = true
                                    }
                                }
                        }
                        out.assertions.append(a(
                            "coexist_tag_formed", formed,
                            "preview marks == [(5,3)]",
                            "\(carrierMarks) branch="
                                + ed.mdBranch(
                                    for: blank)))
                        out.assertions.append(a(
                            "coexist_text_intact",
                            blank.text == literal,
                            literal, blank.text))
                        out.assertions.append(a(
                            "coexist_highlight_kept",
                            tint,
                            "highlight tint present",
                            tint ? "present" : "absent"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        ed.focusBelowMd(blank)
                        done(out)
                    }
                }
            },
            // 步 7：IME 组字提交成形（fix_hashtag_
            // fullchain_20261204）——以 setMarked-
            // Text/insertText 模拟组字全程（与真
            // IME 同一 delegate 链：组字期 should-
            // Change 被 marked 守卫放行、回车提交
            // 不达拆块支；提交拍 didChange 全量同
            // 步 + 成形触发）：# 直输 → 拼音组字
            // → insertText 提交。断言：提交后块
            // 仍持焦（未走失焦刷新面）而标签已成
            // 形 + 提交成形 Diag 行在账。尾段回车
            // 提交转预览 + focusBelowMd 为步 8 留
            // 空块（fix3 改判：提交不拆块）。
            UITestStep(
                kind: "invoke",
                label: "ime commit forms tag") {
                ctx, done in
                var out = UITestStepOutcome()
                ctx.poll(timeoutMs: 5000) {
                    guard let ed = UITestShared
                        .seatedEditor(ctx),
                          let blank = ed.blocks.first(
                            where: { $0.isText
                                && $0.text.isEmpty }),
                          ed.tvForBlock(blank.id) != nil
                    else { return false }
                    return true
                } done: { ready in
                    guard ready,
                          let ed = UITestShared
                            .seatedEditor(ctx),
                          let blank = ed.blocks.first(
                            where: { $0.isText
                                && $0.text.isEmpty }),
                          let tv = ed.tvForBlock(blank.id)
                    else {
                        out.ok = false
                        out.note = "blank block unavailable"
                        done(out)
                        return
                    }
                    ctx.store["imeBlockId"] = blank.id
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
                        seatCaret(tv, blank.id)
                        UITestScenarioUndoRedo
                            .typeViaDelegateChain(tv, "#")
                        tv.setMarkedText(
                            "duhang",
                            selectedRange: NSRange(
                                location: 0, length: 6))
                        tv.insertText("独行")
                        ctx.poll(timeoutMs: 5000) {
                            guard let tvNow = ed
                                .tvForBlock(blank.id)
                            else { return false }
                            // 期望段 = 段首 + 块内
                            // (0,3)（游程换算）。
                            let want = [NSRange(
                                location: segOffset(
                                    tvNow, blank.id),
                                length: 3)]
                            return tvNow.isFirstResponder
                                && marks(tvNow) == want
                        } done: { formed in
                            let tvNow = ed.tvForBlock(
                                blank.id) ?? tv
                            out.assertions.append(a(
                                "ime_commit_text",
                                blank.text == "#独行",
                                "#独行", blank.text))
                            out.assertions.append(a(
                                "ime_tag_formed_focused",
                                formed,
                                "marks == [(seg,3)] FR",
                                "\(marks(tvNow))"))
                            let diagHit = ctx
                                .windowEntries()
                                .contains {
                                    $0.text.contains(
                                        "EDIT hashtag "
                                        + "commit-form "
                                        + blank.id)
                                }
                            // actual 携末条 hashtag
                            // Diag 行取证（线 Y 判别
                            // 账 §3.3）：单轮可判别
                            // 组字支未触发 vs 行名
                            // 漂移。
                            let lastTagDiag = ctx
                                .windowEntries()
                                .last {
                                    $0.text.contains(
                                        "EDIT hashtag")
                                }?.text ?? "none"
                            out.assertions.append(a(
                                "ime_diag_commit_form",
                                diagHit,
                                "commit-form line",
                                (diagHit ? "seen"
                                    : "missing")
                                    + " last="
                                    + lastTagDiag))
                            // 尾段回车提交转预览 +
                            // 下方落点留空块（步 8）。
                            UITestScenarioUndoRedo
                                .typeViaDelegateChain(
                                    tvNow, "\n")
                            ed.focusBelowMd(blank)
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                        }
                    }
                }
            },
            // 步 8：组字提交负对照——无标签的组字
            // 提交不得成形、不得记 commit-form 行
            // （触发空转的确定性回落）。
            UITestStep(
                kind: "invoke",
                label: "ime commit plain no tag") {
                ctx, done in
                var out = UITestStepOutcome()
                ctx.poll(timeoutMs: 5000) {
                    guard let ed = UITestShared
                        .seatedEditor(ctx),
                          let blank = ed.blocks.first(
                            where: { $0.isText
                                && $0.text.isEmpty }),
                          ed.tvForBlock(blank.id) != nil
                    else { return false }
                    return true
                } done: { ready in
                    guard ready,
                          let ed = UITestShared
                            .seatedEditor(ctx),
                          let blank = ed.blocks.first(
                            where: { $0.isText
                                && $0.text.isEmpty }),
                          let tv = ed.tvForBlock(blank.id)
                    else {
                        out.ok = false
                        out.note = "blank block unavailable"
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
                        seatCaret(tv, blank.id)
                        UITestScenarioUndoRedo
                            .typeViaDelegateChain(tv, "随记")
                        tv.setMarkedText(
                            "mingtian",
                            selectedRange: NSRange(
                                location: 0, length: 8))
                        tv.insertText("明天")
                        ctx.poll(timeoutMs: 5000) {
                            blank.text == "随记明天"
                        } done: { synced in
                            out.assertions.append(a(
                                "ime_plain_text",
                                synced,
                                "随记明天", blank.text))
                            out.assertions.append(a(
                                "ime_plain_no_tag",
                                marks(tv).isEmpty,
                                "no tag marks",
                                "\(marks(tv))"))
                            let diagHit = ctx
                                .windowEntries()
                                .contains {
                                    $0.text.contains(
                                        "EDIT hashtag "
                                        + "commit-form "
                                        + blank.id)
                                }
                            out.assertions.append(a(
                                "ime_plain_no_diag",
                                !diagHit,
                                "no commit-form line",
                                diagHit ? "seen"
                                    : "absent"))
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                        }
                    }
                }
            },
            UITestShared.closeStep(),
        ]
    }

}

// ── home_card_tagonly（fix_hashtag_fullchain_
// 20261204）：整段单标签形态的列表面收口景——
// 夹具（.tagOnly：整段一标签的 run 分段三变
// 体 + 无标签段 + 待办负对照，首变体居首块）
// 的卡面标签集三面同值（行面状态键 / 派生本
// 体 / 桥读面）。旧取材（段落首子）下三变体
// 恒空集或截断值、本景恒红；取材修复（段落
// 行内纯文本拼接）后全过——分段形态命中与
// 标题位不免除呈现由期望集逐值相等守（少一
// 枚/错一字/多一枚待办标签即红）。本景置本
// 文件（标签链场景族同置；MomentBridgeUI-
// TestHome.swift 已达体量锁 1000 行）。

enum UITestScenarioHomeCardTagOnly {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestHomeSurfaces.a(
            name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            UITestStep(
                kind: "assert",
                label: "tagonly card tags three-face") {
                ctx, done in
                var out = UITestStepOutcome()
                let want = ["独行", "远方", "空首"]
                ctx.poll(timeoutMs: 5000) {
                    UITestHomeSurfaces.rowEntry(
                        ctx.fixtureId) != nil
                } done: { seated in
                    guard seated else {
                        out.ok = false
                        out.note = "fixture row "
                            + "missing"
                        done(out)
                        return
                    }
                    let rowTags = UITestHomeSurfaces
                        .rowState(ctx.fixtureId,
                                  "tags") ?? "none"
                    out.assertions.append(a(
                        "row_tags_state",
                        rowTags == want.joined(
                            separator: ","),
                        want.joined(separator: ","),
                        rowTags))
                    let memo = ctx.library.memos
                        .first(where: {
                            $0.id == ctx.fixtureId
                        })
                    let view = memo.map {
                        ctx.library.persistedView($0)
                    }
                    let derived = view?.tags ?? []
                    out.assertions.append(a(
                        "derive_tags",
                        derived == want,
                        "\(want)", "\(derived)"))
                    let summaryTags = view.flatMap {
                        BridgeReadTools.memoSummary(
                            $0)["tags"] as? [String]
                    } ?? []
                    out.assertions.append(a(
                        "readface_tags",
                        summaryTags == want,
                        "\(want)", "\(summaryTags)"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            },
        ]
    }
}
#endif

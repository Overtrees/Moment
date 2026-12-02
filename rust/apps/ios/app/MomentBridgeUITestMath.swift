// ── 桥内 UI 自检驱动 · 公式与斜杠场景族 ──
// 自 MomentBridgeUITest.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。

import Foundation
import SwiftUI
import UIKit

// ── EDT-21 公式渲染链：math_render_roundtrip ──
// 0.9.87 装机实报「点完成按钮后完全没有任何
// 渲染效果」，而编辑→预览→公式出图全链零记
// 行、零场景（fix_math_render_chain 定界）。
// 对照步先在未编辑态读五段的行分支与公式态
// （判别一：非聚焦块内的行内公式是否渲染；
// 判别二：块级式 store 路对照），其后
// Done/回车/斜杠三路各驱一段走完编辑→预览
// 迁移，以迁移行序（donecapsule done → md
// leave → md branch preview）+ 公式终态
// （peek 面）+ 成像记行收官。驱动经具名入
// 口与手势/回车/面板同体（beginMdEdit /
// finishEditing / splitBlock / slashApply-
// Selected），触摸投递与键盘呈现不在证据
// 面（见目录 grades）。
// fix_math_display_link 改序与升格：0.9.88
// 真机实报斜杠路整行空白、且第 2 步一红整
// 场中止使三路从未被收官门跑到——斜杠路
// （用户实报路径）升第一优先，三路与对照步
// 各自独立门禁（continueOnFailure、各自按
// 文本定位夹具块、单路失败不掩后续路），判
// 读加呈现末环 display 键（图已入串上屏）
// 与 MD build 构建行，末尾加重进格（关编
// 辑器重开、冷挂载同判）。
// fix_math_capture_device 三修：① 斜杠选单
// 改按身份（selectSlashIdentity 走面板
// moveSel 步进直读 selAct）——查询 "inline"
// 命中七令、行序按标题拼音排定（代码 d <
// 高亮 g < … < 行内公式 x），mathInline 恒
// 非首行，旧步等 selAct 自落 mathInline 而
// 选择从不移动、0.9.90 真机三跑恒落 code
// （位置假设定罪，源码+语言包+真机 actual
// 三方一致）；② 对照步拆两步（行内组 / 其
// 余组），单步失败面收窄；③ 时间账随成像链
// 改判（见 mathSettleMs 注）。
// fix_roundtrip_adjudicate_0992 两修
// （0.9.92 装机判读步 2/4 红）：① 计数窗
// 口改锚动作时刻（ctx.markAction /
// actionEntries，runner 每步清锚）——
// doneOrder 与斜杠路末尾记行采样改读动作
// 窗（动作前同名旧行不入计数）；斜杠路在
// doneOrder 后补 branch 状态落定等待，
// settle 链逐级锚在上一级完成点；对照步
// 二的斜杠已转段三键改合并落定（单预算、
// 逐键记名、期望不变）。② 自动闭合格
// nt_code 的 caret 与 wants 差一位（格表
// 自相矛盾、产品按规格执行无误），caret
// 改 5 对齐意图，详见格旁注。

enum UITestScenarioMathRender {

    /// math/display 等待口径（成像链常数推
    /// 导，非拍脑袋；refactor_math_jsc_svg
    /// E17 改判）：单作业 = JSC convert（语
    /// 料 max 22.8ms，V8 口径）+ 原生栅格
    /// （子集路径、毫秒级）+ 首作业 init
    /// （资产解析，device unknown），串行队
    /// 列同场至多 3 作业在途 → 初值 3000ms
    /// 覆盖健康全域（门六装机实测后回填收
    /// 口）；链看门狗仍 6s（渲染队列阻塞时
    /// 到点强制失败终态——该模式下 ready 永
    /// 不至、等待越 6s 无据）。
    static let mathSettleMs = 3000
    /// branch 等待口径：纯状态迁移、无捕获
    /// 参与，落定以毫秒计，4s 为宽余量。
    static let branchSettleMs = 4000

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func rowEntry(_ blockId: String)
        -> UITestSurfaceEntry? {
        UITestRegistry.shared.entry(
            id: "editor.blockRow", instance: blockId)
    }

    static func rowState(_ blockId: String,
                         _ key: String) -> String? {
        rowEntry(blockId)?.state[key]?()
    }

    /// 行面状态等待（连续两轮同值才算落定，
    /// 与 UITestRunContext.waitState 同口径；
    /// ctx.waitState 只寻 instance "-"，块行
    /// 面按实例注册、故在此直读注册表）。
    static func waitRow(
        _ ctx: UITestRunContext, _ blockId: String,
        _ key: String, _ equals: String,
        timeoutMs: Int = 8000,
        done: @escaping (Bool, String?) -> Void) {
        var streak = 0
        var last: String?
        ctx.poll(timeoutMs: timeoutMs) {
            last = rowState(blockId, key)
            if last == equals {
                streak += 1
            } else {
                streak = 0
            }
            return streak >= 2
        } done: { ok in done(ok, last) }
    }

    /// 迁移三行序断言（Done/斜杠两路共用）：
    /// 动作窗内 donecapsule done / md leave /
    /// md branch preview 三行齐且时序递增。
    /// 计数窗锚在 done 按下时刻（两路按下前
    /// markAction，fix_roundtrip_adjudicate_
    /// 0992）——动作前的同名旧行不入计数。
    /// 三行由 done/回车动作同步发出、5s 纯余
    /// 量（时间账见 mathSettleMs 注）。
    static func doneOrder(
        _ ctx: UITestRunContext, _ blockId: String,
        _ prefix: String,
        done: @escaping ([UITestAssertion]) -> Void) {
        var dLine: DiagEntry?
        var lLine: DiagEntry?
        var bLine: DiagEntry?
        ctx.poll(timeoutMs: 5000) {
            let w = ctx.actionEntries()
            dLine = w.first {
                $0.text.contains(
                    "EDIT donecapsule done")
            }
            lLine = w.first {
                $0.text.contains(
                    "EDIT md leave \(blockId)")
            }
            bLine = w.first {
                $0.text.contains(
                    "EDIT md branch \(blockId) preview")
            }
            return dLine != nil && lLine != nil
                && bLine != nil
        } done: { _ in
            var asserts: [UITestAssertion] = []
            asserts.append(a(
                "\(prefix)_done_logged", dLine != nil,
                "EDIT donecapsule done x1",
                dLine?.text ?? "none"))
            asserts.append(a(
                "\(prefix)_leave_logged", lLine != nil,
                "EDIT md leave x1",
                lLine?.text ?? "none"))
            asserts.append(a(
                "\(prefix)_branch_logged", bLine != nil,
                "EDIT md branch preview x1",
                bLine?.text ?? "none"))
            if let d = dLine, let l = lLine,
               let b = bLine {
                asserts.append(a(
                    "\(prefix)_triple_ordered",
                    d.ts <= l.ts && l.ts <= b.ts,
                    "done <= leave <= branch",
                    "done=\(d.ts) leave=\(l.ts) "
                        + "branch=\(b.ts)"))
            }
            done(asserts)
        }
    }

    /// 独立门禁包装：本场景各实步失败不掩后
    /// 续路（runner 以首败步收 step_failed）。
    static func gated(_ step: UITestStep)
        -> UITestStep {
        var s = step
        s.continueOnFailure = true
        return s
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            gated(slashStep()),
            gated(controlStep()),
            gated(controlRestStep()),
            gated(doneStep()),
            gated(enterStep()),
            gated(autocloseStep()),
            gated(reentryStep()),
            UITestShared.closeStep(),
        ]
    }

    /// 对照检查串行跑（两对照步共用）：等待口
    /// 径按检查键分档——math/display 走成像链
    /// 推导的 mathSettleMs、branch 走
    /// branchSettleMs（时间账见 mathSettleMs
    /// 注）。
    static func runControlChecks(
        _ ctx: UITestRunContext,
        _ checks: [(String, String, String,
                     String)],
        _ out0: UITestStepOutcome,
        _ done: @escaping (UITestStepOutcome)
            -> Void) {
        var out = out0
        func run(_ i: Int) {
            if i >= checks.count {
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
                return
            }
            let c = checks[i]
            let t = (c.2 == "math"
                     || c.2 == "display")
                ? mathSettleMs : branchSettleMs
            waitRow(ctx, c.1, c.2, c.3,
                    timeoutMs: t) { ok, act in
                out.assertions.append(a(
                    c.0, ok, c.3, act ?? "none"))
                run(i + 1)
            }
        }
        run(0)
    }

    /// 对照步二的斜杠已转段三键合并落定
    /// （fix_roundtrip_adjudicate_0992）：三
    /// 键同属斜杠路一个动作的终态——旧形经
    /// runControlChecks 逐键串行各起一条新墙
    /// 钟保险丝（4000+3000+3000），前步动作
    /// 未落定会被误读成本步逐项独立失败，且
    /// 先烧完的键在其余键等待期内落定也无人
    /// 再读（0.9.92 真机步 4 即此形：branch/
    /// math 保险丝先后烧尽、ready 落定迟数百
    /// 毫秒无人收）。合并口径：三键在同一轮
    /// 询内各连续两轮成立才算落定（与
    /// waitRow 同落定判据），预算 = 一个动
    /// 作的链推导总量（branchSettleMs +
    /// mathSettleMs）；断言仍逐键记名、期望
    /// 逐字不变——终态缺失照红。
    static func runSlashPlainChecks(
        _ ctx: UITestRunContext, _ pid: String,
        _ out0: UITestStepOutcome,
        _ done: @escaping (UITestStepOutcome)
            -> Void) {
        var out = out0
        let keys = ["branch", "math", "display"]
        let wants = ["preview", "x=ready",
                     "attach:1"]
        let names = ["slash_plain_branch",
                     "slash_plain_math",
                     "slash_plain_display"]
        var streaks = [0, 0, 0]
        var lasts: [String?] = [nil, nil, nil]
        ctx.poll(timeoutMs: branchSettleMs
                    + mathSettleMs) {
            for i in 0..<3 {
                lasts[i] = rowState(pid, keys[i])
                if lasts[i] == wants[i] {
                    streaks[i] += 1
                } else {
                    streaks[i] = 0
                }
            }
            return streaks.allSatisfy { $0 >= 2 }
        } done: { _ in
            for i in 0..<3 {
                out.assertions.append(a(
                    names[i], streaks[i] >= 2,
                    wants[i], lasts[i] ?? "none"))
            }
            out.ok = out.assertions
                .allSatisfy { $0.pass }
            done(out)
        }
    }

    /// 对照步一（判别一）：未编辑态行内两段的
    /// 分支与公式终态——单式/混排须 preview +
    /// ready + display attach:1。
    /// 对照步拆分（fix_math_capture_device）：
    /// 原对照步 13 项检查同一步、失败面与时
    /// 间账皆过宽——行内组（本步）与块级/其
    /// 余组（controlRestStep）各成一步、独立
    /// 门禁。
    static func controlStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "control: unfocused branch + "
                + "math states") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx) else {
                out.ok = false
                out.note = "no seated fixture editor"
                done(out)
                return
            }
            func find(_ t: String) -> BlockState? {
                ed.blocks.first {
                    $0.type == "paragraph"
                        && $0.text == t
                }
            }
            guard let q = find("$q$"),
                  let mix = find(
                    "自检混排 前文 $E=mc^2$ 后文")
            else {
                out.ok = false
                out.note = "fixture blocks missing"
                done(out)
                return
            }
            ctx.store["mr.q"] = q.id
            ctx.store["mr.mix"] = mix.id
            // display 键 = 呈现末环（图已入串上
            // 屏），与 math 的 store 态成对判读。
            let checks: [(String, String, String,
                           String)] = [
                ("q_branch", q.id, "branch",
                 "preview"),
                ("q_math", q.id, "math", "q=ready"),
                ("q_display", q.id, "display",
                 "attach:1"),
                ("mix_branch", mix.id, "branch",
                 "preview"),
                ("mix_math", mix.id, "math",
                 "E=mc^2=ready"),
                ("mix_display", mix.id, "display",
                 "attach:1"),
            ]
            runControlChecks(ctx, checks, out, done)
        }
    }

    /// 对照步二（判别二）：块级式 preview +
    /// display、非公式 MD preview + 无公式、
    /// 纯文本 source（或斜杠路已转公式段时的
    /// 未编辑态呈现三键）。
    static func controlRestStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "control rest: display block "
                + "+ plain states") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx) else {
                out.ok = false
                out.note = "no seated fixture editor"
                done(out)
                return
            }
            func find(_ t: String) -> BlockState? {
                ed.blocks.first {
                    $0.type == "paragraph"
                        && $0.text == t
                }
            }
            guard let disp = find(
                    "$$\n\\frac{a}{b}\n$$"),
                  let md = find(
                    "**自检粗体** 与 ==自检高亮==")
            else {
                out.ok = false
                out.note = "fixture blocks missing"
                done(out)
                return
            }
            // 块级 tex 键口径（fix_math_display_
            // link 裁定）：产品全链（core 解析 →
            // 行面 state）保留原始换行、cacheKey
            // 单源无分叉，期望按原文构造——此前
            // 期望手工去换行致本步假红、整场中止。
            // 块级终态期望改判（refactor_math_
            // jsc_svg E16）：块级入 store 后行面
            // math 键改读 peek 三态，期望 =ready
            // （旧 =display 恒记形态退役）。
            var checks: [(String, String, String,
                           String)] = [
                ("disp_branch", disp.id, "branch",
                 "preview"),
                ("disp_math", disp.id, "math",
                 "\n\\frac{a}{b}\n=ready"),
                ("md_branch", md.id, "branch",
                 "preview"),
                ("md_math", md.id, "math", "-"),
            ]
            var slashPid: String? = nil
            if let plain = find("自检普通段落") {
                ctx.store["mr.plain"] = plain.id
                checks.append(
                    ("plain_branch", plain.id,
                     "branch", "source"))
            } else if let pid = ctx.store["mr.plain"]
                        as? String {
                // 斜杠路已先行（新序第一）：纯文
                // 本段已被转为 $x$ 公式段，对照面
                // 改判其未编辑态呈现三键——三键
                // 同属斜杠路一个动作的终态，改走
                // 合并落定（runSlashPlainChecks），
                // 不逐键各起新墙钟保险丝。
                slashPid = pid
            }
            if let slashPid {
                runControlChecks(ctx, checks, out) {
                    out2 in
                    runSlashPlainChecks(
                        ctx, slashPid, out2, done)
                }
            } else {
                runControlChecks(ctx, checks, out, done)
            }
        }
    }

    /// Done 路（第一优先，用户实报跳）：$q$
    /// 段经 beginMdEdit 入编辑 → 完成胶囊
    /// done（finishEditing 本体）→ 迁移三行
    /// 序 + 回预览 + 公式 ready。
    static func doneStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "done path: $q$ re-renders") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let qblock = ed.blocks.first(
                    where: {
                        $0.type == "paragraph"
                            && $0.text == "$q$"
                    }) ?? (ctx.store["mr.q"] as? String)
                        .flatMap({ id in
                            ed.blocks.first {
                                $0.id == id
                            }
                        }),
                  let row = rowEntry(qblock.id) else {
                out.ok = false
                out.note = "q row missing"
                done(out)
                return
            }
            let qid = qblock.id
            row.actions["beginMdEdit"]?(nil)
            waitRow(ctx, qid, "branch", "editing",
                    timeoutMs: branchSettleMs) {
                ok, act in
                out.assertions.append(a(
                    "q_editing", ok, "editing",
                    act ?? "none"))
                guard let dc = ctx.surface(
                    "editor.doneCapsule") else {
                    out.ok = false
                    out.note = "surface_missing: "
                        + "editor.doneCapsule"
                    done(out)
                    return
                }
                ctx.markAction()
                dc.actions["done"]?(nil)
                doneOrder(ctx, qid, "done") {
                    asserts in
                    out.assertions.append(
                        contentsOf: asserts)
                    waitRow(ctx, qid, "branch",
                            "preview",
                            timeoutMs: branchSettleMs) {
                        ok2, act2 in
                        out.assertions.append(a(
                            "q_preview", ok2,
                            "preview", act2 ?? "none"))
                        waitRow(ctx, qid, "math",
                                "q=ready",
                                timeoutMs: mathSettleMs) {
                            ok3, act3 in
                            out.assertions.append(a(
                                "q_math_ready", ok3,
                                "q=ready",
                                act3 ?? "none"))
                            waitRow(ctx, qid,
                                    "display",
                                    "attach:1",
                                    timeoutMs:
                                        mathSettleMs) {
                                ok4, act4 in
                                out.assertions.append(a(
                                    "q_display_attach",
                                    ok4, "attach:1",
                                    act4 ?? "none"))
                                out.ok = out.assertions
                                    .allSatisfy { $0.pass }
                                done(out)
                            }
                        }
                    }
                }
            }
        }
    }

    /// 回车路：混排段入编辑 → splitBlock 漏斗
    /// （shouldChangeTextIn 回车同体、全文为
    /// before）→ 新块认领 ok=1 且首试即中
    /// （入窗驱动交付口径）→ 源段回预览 +
    /// 公式 ready。
    static func enterStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "enter path: split keeps "
                + "render") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let block = ed.blocks.first(
                    where: {
                        $0.type == "paragraph"
                            && $0.text
                                == "自检混排 前文 $E=mc^2$ 后文"
                    }) ?? (ctx.store["mr.mix"] as? String)
                        .flatMap({ id in
                            ed.blocks.first {
                                $0.id == id
                            }
                        }),
                  let row = rowEntry(block.id) else {
                out.ok = false
                out.note = "mix row/block missing"
                done(out)
                return
            }
            let mid = block.id
            row.actions["beginMdEdit"]?(nil)
            waitRow(ctx, mid, "branch", "editing",
                    timeoutMs: branchSettleMs) {
                ok, act in
                out.assertions.append(a(
                    "mix_editing", ok, "editing",
                    act ?? "none"))
                let base = Marks.baseFont(for: block)
                let before = Marks.withRhythm(
                    Marks.attributed(
                        runs: block.runs, base: base,
                        baseColor: BlockTextView
                            .baseColorUI(for: block)),
                    block: block)
                ed.splitBlock(
                    block, before: before,
                    after: NSAttributedString(
                        string: ""))
                guard let idx = ed.blocks
                        .firstIndex(
                            where: { $0.id == mid }),
                      idx + 1 < ed.blocks.count
                else {
                    out.ok = false
                    out.note = "split made no block"
                    done(out)
                    return
                }
                let newId = ed.blocks[idx + 1].id
                ctx.waitDiag(
                    pattern: "EDIT focus claim "
                        + "\(newId) ok=1",
                    timeoutMs: 6000) { lines in
                    out.assertions.append(a(
                        "claim_ok", !lines.isEmpty,
                        "EDIT focus claim ok=1 x1",
                        lines.first?.text ?? "none"))
                    if let l = lines.first {
                        out.assertions.append(a(
                            "claim_first_try",
                            l.text.contains("try=1"),
                            "try=1（入窗驱动交付）",
                            l.text))
                    }
                    waitRow(ctx, mid, "branch",
                            "preview",
                            timeoutMs: branchSettleMs) {
                        ok2, act2 in
                        out.assertions.append(a(
                            "mix_preview", ok2,
                            "preview", act2 ?? "none"))
                        waitRow(ctx, mid, "math",
                                "E=mc^2=ready",
                                timeoutMs: mathSettleMs) {
                            ok3, act3 in
                            out.assertions.append(a(
                                "mix_math_ready", ok3,
                                "E=mc^2=ready",
                                act3 ?? "none"))
                            waitRow(ctx, mid,
                                    "display",
                                    "attach:1",
                                    timeoutMs:
                                        mathSettleMs) {
                                ok4, act4 in
                                out.assertions.append(a(
                                    "mix_display_attach",
                                    ok4, "attach:1",
                                    act4 ?? "none"))
                                out.ok = out.assertions
                                    .allSatisfy { $0.pass }
                                done(out)
                            }
                        }
                    }
                }
            }
        }
    }

    /// 斜杠选单按身份选中（fix_math_capture_
    /// device）：查询 "inline" 命中七令
    /// （inline_ 家族），行序按标题 locale-
    /// Compare zh-Hans-CN 排定——代码（dài）
    /// < 高亮（gāo）< 加粗（jiā）< 链接
    /// （liàn）< 删除线（shān）< 斜体（xié）
    /// < 行内公式（xíng），mathInline 恒末
    /// 行、slashSel 恒起 0——旧步等 selAct 自
    /// 落 mathInline、选择从不移动，三跑真机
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


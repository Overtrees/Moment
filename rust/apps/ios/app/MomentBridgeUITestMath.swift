// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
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
// 高亮 g < 公式 gōng < 加粗 j < 链接 l <
// 删除线 s < 斜体 x），公式恒非首行；本步
// 按身份步进、不依赖位置（旧步等 selAct 自
// 落项而选择从不移动、0.9.90 真机三跑恒落
// code——位置假设定罪；act 名 2026-12-07
// 与 Web 统一为 formula，判据不变）；② 对照步拆两步（行内组 / 其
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
// 改 5 对齐意图，详见格旁注。（沿革注，
// 0.9.122：自动闭合格已随双态整面退役同
// 批清零，「未闭合不补闭合」行为由
// md_dual_state 景未闭合负对照承接，本
// 条仅存史。）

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
                        dark: UIApplication.shared.windows
                            .first(where: {
                                $0.isKeyWindow })?
                            .traitCollection
                            .userInterfaceStyle == .dark,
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
    /// < 高亮（gāo）< 公式（gōng）< 加粗
    /// （jiā）< 链接（liàn）< 删除线（shān）
    /// < 斜体（xié），公式恒第 3 行；本步按身
    /// 份步进、不依赖位置——旧步等 selAct 自
    /// 落项、选择从不移动，三跑真机
}

#endif

// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 卡编辑铬层/头像门/背景闪烁场景族 ──
// 自 MomentBridgeUITest.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。

import Foundation
import SwiftUI
import UIKit

// ── card_edit_chrome_lifecycle / card_edit_
// chrome_gallery（EDT-66，0.9.71 组版改号）──
// fix_card_edit_chrome_lifecycle：卡编辑态三轴
// 的状态机证据面。逐编辑卡（夹具内 editCard-
// Types 非 musicCard 者）走真链进入——进入前
// 滚目标行入视口（ensureVisible，fix_bridge_
// verify_followups：第 2/3 卡视口外不可达的
// 场景修）→ 行拾起 → 卡菜单面 edit（与菜单
// 「编辑」项同体
// cardMenuEditAction）→ 断言蓝框在席（状态机
// 谓词回读 editStroke）+ 实际半径回读
// （editRadius，EditStroke 同心派生同源；夹具
// 卡面皆 22、期望 25.0）+ 他行全 off（出现排
// 他）；再经行面 tap（与行 simultaneous-
// Gesture 同体 noteRowTap）点段落行退出、断
// 言框灭。末段切换格（≥2 卡时）：A 在席 → 进
// B → 只 B 在席；点 B 自身行不退；点段落行
// 退。手指点按的物理投递（simultaneous-
// Gesture 越子面手势/文本视图的命中）不在本
// 景证据面，归真机终判（grades 注）。

enum UITestScenarioCardEditChrome {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func rowEntry(
        _ id: String) -> UITestSurfaceEntry? {
        UITestRegistry.shared.entry(
            id: "editor.blockRow", instance: id)
    }

    static func rowState(
        _ id: String, _ key: String) -> String? {
        rowEntry(id)?.state[key]?()
    }

    static func viewState(_ key: String) -> String? {
        UITestRegistry.shared.entry(
            id: "editor.view", instance: "-")?
            .state[key]?()
    }

    static func menuEntry(
        _ id: String) -> UITestSurfaceEntry? {
        UITestRegistry.shared.entry(
            id: "editor.cardMenu", instance: id)
    }

    /// 夹具内可进持续编辑态的卡（musicCard 为
    /// 即时动作、无持续态，不入）。
    static func editCards(
        _ ctx: UITestRunContext) -> [BlockState] {
        guard let ed = UITestShared
                .seatedEditor(ctx) else { return [] }
        return ed.blocks.filter {
            EditorModel.editCardTypes.contains($0.type)
                && $0.type != "musicCard"
        }
    }

    static func paragraphId(
        _ ctx: UITestRunContext) -> String? {
        UITestShared.seatedEditor(ctx)?.blocks
            .first { $0.type == "paragraph" }?.id
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            cycleStep(),
            switchStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 进入前把目标行滚入视口（fix_bridge_
    /// verify_followups 场景修）：0.9.71 装
    /// 机复跑第 2/3 卡（image 尾卡/imgText-
    /// Card）进入超时——拾起与卡菜单呈现以
    /// 目标行在编辑器视口内为前提，夹具内
    /// 居后的卡在前卡进入/退出与内容位移后
    /// 落在视口外、驱动不可达（机制本身已
    /// 在首卡与 gallery 单卡景 proven、断点
    /// 只在驱动可达性）。行帧经注册面
    /// frameInWindow 真读，滚动经 editor.
    /// scroll 驱动面（setContentOffset 同
    /// 体），落点以复读帧入带为准；滚动面
    /// 或行帧缺失（如双栏形态）时直通拾
    /// 起、保持原行为不误杀。
    static func ensureVisible(
        _ ctx: UITestRunContext, _ id: String,
        done: @escaping () -> Void) {
        guard let sc = ctx.surface(
                "editor.scroll"),
              let f = rowEntry(id)?
                .frameInWindow()
        else { done(); return }
        if f.minY >= 170 && f.minY <= 520 {
            done()
            return
        }
        let off = Double(sc.state["offsetY"]?()
            ?? "") ?? 0
        let target = max(
            0, off + Double(f.minY) - 200)
        sc.actions["to"]?(target)
        ctx.poll(timeoutMs: 3000) {
            guard let f2 = rowEntry(id)?
                .frameInWindow()
            else { return false }
            return f2.minY >= 150
                && f2.minY <= 560
        } done: { _ in done() }
    }

    /// 经真链进入指定卡的编辑态（滚入视口 →
    /// 拾起 → 菜单面在席 → edit 动作），完成
    /// 回调回是否在席。
    static func enter(
        _ ctx: UITestRunContext, _ id: String,
        done: @escaping (Bool) -> Void) {
        ensureVisible(ctx, id) {
        guard let r = rowEntry(id) else {
            done(false)
            return
        }
        r.actions["pickup"]?(nil)
        ctx.poll(timeoutMs: 5000) {
            menuEntry(id)?.state["blockId"]?() == id
        } done: { ok in
            guard ok else { done(false); return }
            menuEntry(id)?.actions["edit"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                viewState("cardEditBlockId") == id
            } done: { done($0) }
        }
        }
    }

    /// 逐卡循环：进入 → 框在席/半径/排他 →
    /// 点段落行退出 → 框灭。
    static func cycleStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "per-card enter/exit cycle") {
            ctx, done in
            var out = UITestStepOutcome()
            let cards = editCards(ctx)
            guard !cards.isEmpty,
                  let para = paragraphId(ctx),
                  let ed = UITestShared
                    .seatedEditor(ctx) else {
                out.ok = false
                out.note = "fixture cards missing"
                done(out)
                return
            }
            func next(_ ix: Int) {
                if ix >= cards.count {
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                    return
                }
                let card = cards[ix]
                enter(ctx, card.id) { entered in
                    out.assertions.append(a(
                        "enter_\(card.type)",
                        entered,
                        "cardEditBlockId=\(card.id)",
                        "cardEditBlockId="
                        + (viewState("cardEditBlockId")
                           ?? "none")))
                    out.assertions.append(a(
                        "stroke_on_\(card.type)",
                        rowState(card.id, "editStroke")
                            == "on",
                        "on",
                        rowState(card.id, "editStroke")
                            ?? "none"))
                    out.assertions.append(a(
                        "radius_\(card.type)",
                        rowState(card.id, "editRadius")
                            == "25.0",
                        "25.0 (face 22 + concentric 3)",
                        rowState(card.id, "editRadius")
                            ?? "none"))
                    // actual 随实测生成（fix_
                    // bridge_verify_followups
                    // 顺修）：旧形态硬编码
                    // some-row-on 字面，pass 时文
                    // 案与实测相反、回报误导；
                    // 现列实际在席行型、无则直
                    // 述全 off。
                    let onOthers = ed.blocks
                        .filter {
                            $0.id != card.id
                                && rowState(
                                    $0.id, "editStroke")
                                    == "on"
                        }
                        .map { $0.type }
                    out.assertions.append(a(
                        "exclusive_\(card.type)",
                        onOthers.isEmpty,
                        "all other rows off",
                        onOthers.isEmpty
                            ? "all other rows off"
                            : "on: " + onOthers
                                .joined(
                                    separator: ",")))
                    rowEntry(para)?.actions["tap"]?(nil)
                    ctx.poll(timeoutMs: 5000) {
                        viewState("cardEditBlockId")
                            == ""
                    } done: { exited in
                        out.assertions.append(a(
                            "exit_tap_other_\(card.type)",
                            exited
                                && rowState(
                                    card.id, "editStroke")
                                    == "off",
                            "exited + stroke off",
                            "cardEditBlockId="
                            + (viewState(
                                "cardEditBlockId")
                               ?? "none")))
                        next(ix + 1)
                    }
                }
            }
            next(0)
        }
    }

    /// 切换格：A 在席 → 进 B → 只 B 在席；点 B
    /// 自身行不退；点段落行退。夹具卡数 < 2 时
    /// 本格不适用（步内注明、不断言切换语义）。
    static func switchStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "switch card + self tap") {
            ctx, done in
            var out = UITestStepOutcome()
            let cards = editCards(ctx)
            guard cards.count >= 2,
                  let para = paragraphId(ctx) else {
                out.assertions.append(a(
                    "switch_not_applicable", true,
                    "single-card fixture",
                    "\(cards.count) edit cards"))
                out.ok = true
                done(out)
                return
            }
            let aCard = cards[0], bCard = cards[1]
            enter(ctx, aCard.id) { _ in
                enter(ctx, bCard.id) { enteredB in
                    out.assertions.append(a(
                        "switch_to_second",
                        enteredB
                            && rowState(aCard.id,
                                        "editStroke")
                                == "off"
                            && rowState(bCard.id,
                                        "editStroke")
                                == "on",
                        "only second on",
                        "view="
                        + (viewState("cardEditBlockId")
                           ?? "none")))
                    rowEntry(bCard.id)?
                        .actions["tap"]?(nil)
                    ctx.poll(timeoutMs: 2000) {
                        viewState("cardEditBlockId")
                            == bCard.id
                    } done: { stillOn in
                        out.assertions.append(a(
                            "self_tap_keeps_edit",
                            stillOn,
                            "still editing second",
                            "cardEditBlockId="
                            + (viewState(
                                "cardEditBlockId")
                               ?? "none")))
                        rowEntry(para)?
                            .actions["tap"]?(nil)
                        ctx.poll(timeoutMs: 5000) {
                            viewState("cardEditBlockId")
                                == ""
                        } done: { exited in
                            out.assertions.append(a(
                                "exit_after_switch",
                                exited,
                                "exited",
                                "cardEditBlockId="
                                + (viewState(
                                    "cardEditBlockId")
                                   ?? "none")))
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

// ── avatar_longpress_gate ──
// fix_avatar_longpress_dead：头像加图门禁全链
// 的状态机证据面。常态点按 gated（与钮本体
// 同体 avatarTapAction）→ 长按进入（与 UIKit
// 识别器 .began 同体 avatarLongPressFired）→
// 蓝环/哨兵回读 → 收尾窗过后点按达选图器呈
// 现旗（夹具无自定义头像 → picker 面）→
// dismiss 收面 → 点段落行退出汇聚 → 再点按
// 复归 gated。手指物理投递（真实触摸下识别
// 器 began）不在本景证据面，归识别器 Diag
// 打点 + 真机终判（grades 注）。

enum UITestScenarioAvatarGate {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func avatar(
        _ ctx: UITestRunContext)
        -> UITestSurfaceEntry? {
        ctx.surface("editor.avatar")
    }

    static func aState(
        _ ctx: UITestRunContext,
        _ key: String) -> String? {
        avatar(ctx)?.state[key]?()
    }

    static func viewState(
        _ key: String) -> String? {
        UITestRegistry.shared.entry(
            id: "editor.view", instance: "-")?
            .state[key]?()
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            gatedTapStep(),
            longPressEnterStep(),
            pickerTapStep(),
            exitAndRegateStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 常态点按：只记 gated 行、不开任何换图
    /// 面、不进编辑态。
    static func gatedTapStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "avatar tap gated in normal state") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let av = avatar(ctx) else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.avatar"
                done(out)
                return
            }
            av.actions["tap"]?(nil)
            ctx.waitDiag(
                pattern: "EDIT avatar tap gated",
                timeoutMs: 5000) { lines in
                out.assertions.append(a(
                    "gated_diag", !lines.isEmpty,
                    "EDIT avatar tap gated x1",
                    lines.first?.text ?? "none"))
                out.assertions.append(a(
                    "no_picker_when_gated",
                    aState(ctx, "picker") == "off"
                        && aState(ctx, "choice")
                            == "off",
                    "picker/choice off",
                    "picker="
                        + (aState(ctx, "picker")
                           ?? "none")
                        + " choice="
                        + (aState(ctx, "choice")
                           ?? "none")))
                out.assertions.append(a(
                    "not_editing",
                    aState(ctx, "editing") == "off",
                    "editing off",
                    aState(ctx, "editing") ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 长按进入：哨兵入状态机、蓝环在席、enter
    /// Diag 行在窗内。
    static func longPressEnterStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "avatar long press enters edit "
                + "state") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let av = avatar(ctx) else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.avatar"
                done(out)
                return
            }
            av.actions["longPress"]?(nil)
            ctx.waitState(
                surface: "editor.avatar",
                key: "editing", equals: "on",
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(a(
                    "editing_on", ok, "on",
                    actual ?? "none"))
                out.assertions.append(a(
                    "stroke_on",
                    aState(ctx, "stroke") == "on",
                    "on",
                    aState(ctx, "stroke") ?? "none"))
                out.assertions.append(a(
                    "sentinel_in_view_state",
                    viewState("cardEditBlockId")
                        == EditorModel.avatarEditId,
                    EditorModel.avatarEditId,
                    viewState("cardEditBlockId")
                        ?? "none"))
                ctx.waitDiag(
                    pattern: "EDIT card edit enter "
                        + "__avatar__",
                    timeoutMs: 2000) { lines in
                    out.assertions.append(a(
                        "enter_diag", !lines.isEmpty,
                        "enter line x1",
                        lines.first?.text ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 编辑态点按达选图器：先等收尾抬手窗
    /// （0.3s）落定（窗内点按按设计被吞、本
    /// 步不与之相争），再点按断言 picker 呈
    /// 现旗、choice 不起（夹具无自定义头像）。
    static func pickerTapStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "tap in edit state opens picker") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let av = avatar(ctx) else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.avatar"
                done(out)
                return
            }
            ctx.poll(timeoutMs: 5000) {
                aState(ctx, "tail") == "off"
            } done: { tailOff in
                out.assertions.append(a(
                    "tail_window_passed", tailOff,
                    "tail off",
                    aState(ctx, "tail") ?? "none"))
                guard tailOff else {
                    out.ok = false
                    done(out)
                    return
                }
                av.actions["tap"]?(nil)
                ctx.waitState(
                    surface: "editor.avatar",
                    key: "picker", equals: "on",
                    timeoutMs: 5000) { ok, actual in
                    out.assertions.append(a(
                        "picker_presented", ok, "on",
                        actual ?? "none"))
                    out.assertions.append(a(
                        "choice_not_presented",
                        aState(ctx, "choice") == "off",
                        "off",
                        aState(ctx, "choice")
                            ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 退出与复归：dismiss 收选图面 → 点段落
    /// 行（与行 simultaneousGesture 同体
    /// noteRowTap）退出编辑态 → 再点按头像复
    /// 归 gated、换图面不起。
    static func exitAndRegateStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "exit via row tap + tap gated "
                + "again") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let av = avatar(ctx),
                  let ed = UITestShared
                    .seatedEditor(ctx),
                  let para = ed.blocks.first(
                    where: { $0.type == "paragraph" })?
                    .id,
                  let row = UITestRegistry.shared
                    .entry(id: "editor.blockRow",
                           instance: para)
            else {
                out.ok = false
                out.note = "fixture paragraph/avatar "
                    + "missing"
                done(out)
                return
            }
            av.actions["dismiss"]?(nil)
            out.assertions.append(a(
                "picker_dismissed",
                aState(ctx, "picker") == "off",
                "off",
                aState(ctx, "picker") ?? "none"))
            row.actions["tap"]?(nil)
            ctx.waitState(
                surface: "editor.avatar",
                key: "editing", equals: "off",
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(a(
                    "exited_via_row_tap", ok, "off",
                    actual ?? "none"))
                av.actions["tap"]?(nil)
                ctx.waitDiag(
                    pattern: "EDIT avatar tap gated",
                    timeoutMs: 5000) { lines in
                    out.assertions.append(a(
                        "gated_again", !lines.isEmpty,
                        "EDIT avatar tap gated x1",
                        lines.first?.text ?? "none"))
                    out.assertions.append(a(
                        "picker_stays_off",
                        aState(ctx, "picker") == "off"
                            && aState(ctx, "choice")
                                == "off",
                        "picker/choice off",
                        "picker="
                            + (aState(ctx, "picker")
                               ?? "none")))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }
}


#endif

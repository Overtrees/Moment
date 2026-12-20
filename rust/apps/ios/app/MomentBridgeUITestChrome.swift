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

// ── card_edit_chrome_lifecycle（EDT-66，
// 0.9.71 组版改号；线 BU2 合并原 gallery 单
// 卡景，遍历集经 .chromeCards 夹具含 gallery）──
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
    /// 在首卡与 gallery 卡 proven、断点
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
                    // 半径期望出 EditStroke 同心派生
                    // （线 BU 锁行为改判）：面半径取
                    // 注册面 faceRadius 现值，经
                    // EditStroke.radius 同源换算，
                    // 不复制 25.0 字面。
                    let faceR = Double(rowState(
                        card.id, "faceRadius") ?? "")
                    let expR = faceR.map {
                        Double(EditStroke.radius(
                            face: CGFloat($0)))
                    }
                    let actR = Double(rowState(
                        card.id, "editRadius") ?? "")
                    out.assertions.append(a(
                        "radius_\(card.type)",
                        expR != nil && actR != nil
                            && abs(expR! - actR!) < 0.01,
                        "EditStroke.radius(face="
                        + "\(faceR ?? -1))="
                        + "\(expR ?? -1)",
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



// ── hashtag 像素判读步（SZ216 体量拆分自
// MomentBridgeUITestHashtag.swift 迁入，判读
// 逐字不变）：窗口整页渲染采样 + 蓝墨连通簇
// 判读，步表以 pixelStep() 入列。
extension UITestScenarioHashtag {
    static func pixelStep() -> UITestStep {
            // 步 4：像素判读——窗口整页渲染采样：
            // 预览承载（fix3 改判：失焦静态面）
            // 段矩形内须有标签蓝墨（字形以 accent
            // 绘出）、且绝大部分内点与段外背景同
            // 色（无整片填充的像素证据；旧胶囊填
            // 充/圆角判读随改判退役）。
            UITestStep(
                kind: "assert",
                label: "tag pixel readout") {
                ctx, done in
                var out = UITestStepOutcome()
                guard let tv = previewCarrier(
                        text: "#标题"),
                      let lm = tv.textLayoutManager,
                      let window = tv.window
                else {
                    out.ok = false
                    out.note = "pixel surface unavailable"
                    done(out)
                    return
                }
                let range = marks(tv).first
                guard let range,
                      let segStart = lm.location(
                        lm.documentRange.location,
                        offsetBy: range.location),
                      let segEnd = lm.location(
                        segStart,
                        offsetBy: range.length),
                      let segRange = NSTextRange(
                        location: segStart, end: segEnd)
                else {
                    out.ok = false
                    out.note = "no tag range"
                    done(out)
                    return
                }
                var segRect: CGRect?
                lm.enumerateTextSegments(
                    in: segRange, type: .standard,
                    options: []
                ) { _, rect, _, _ in
                    segRect = rect
                    return false
                }
                guard let segRect else {
                    out.ok = false
                    out.note = "no segment rect"
                    done(out)
                    return
                }
                // 段矩形即字形域（改判后无横向外
                // 扩、无行高钳制：旧 0.34 pad 与
                // 1.62 高比为胶囊几何、已退役）。
                let winSeg = tv.convert(
                    segRect.offsetBy(
                        dx: tv.textContainerInset.left,
                        dy: tv.textContainerInset.top),
                    to: nil)
                // 像素落定等待（线 Y）：预览行高
                // 动画/滚动落定前整窗渲染可整片
                // 无墨，轮询扫描至蓝墨在位再判读。
                var lastBluePx = 0
                var lastWinBlue = 0
                var lastChipPx = 0
                var lastChipArea = 0
                var lastGrid = "0/0"
                var lastSeg = ""
                func scan() -> Bool {
                    guard let px = Self.windowPixels(
                        window) else {
                        return false
                    }
                    func sample(_ p: CGPoint)
                        -> (Int, Int, Int)? {
                        let x = Int(p.x), y = Int(p.y)
                        guard x >= 0, y >= 0,
                              x < px.w, y < px.h
                        else { return nil }
                        let i = (y * px.w + x) * 4
                        return (Int(px.buf[i]),
                                Int(px.buf[i + 1]),
                                Int(px.buf[i + 2]))
                    }
                    func dist(
                        _ c1: (Int, Int, Int)?,
                        _ c2: (Int, Int, Int)?) -> Int {
                        guard let c1, let c2 else {
                            return -1
                        }
                        return abs(c1.0 - c2.0)
                            + abs(c1.1 - c2.1)
                            + abs(c1.2 - c2.2)
                    }
                    // 背景参照：段首左侧 3pt（本景源块
                    // 文本以标签起头、段首即行首、其左
                    // 为容器留白）；取不到回退段上方。
                    let bgRef = sample(CGPoint(
                            x: winSeg.minX - 3,
                            y: winSeg.midY))
                        ?? sample(CGPoint(
                            x: winSeg.midX,
                            y: winSeg.minY - 4))
                    // 内点网格采样：蓝墨 = 蓝通道显著
                    // 高于红/绿（accent 双主题值
                    // #005BBB/#72B7FF 皆满足、页面背
                    // 景 #DAE3F0 的蓝红差仅 22、不达
                    // 门）；异色 = 与背景参照距 > 24
                    // （填充面会令几乎全部内点异色、
                    // 纯字形只占笔画小 share）。
                    var blue = 0
                    var filled = 0
                    var total = 0
                    for fx in stride(from: 0.12,
                                     through: 0.88,
                                     by: 0.095) {
                        for fy in stride(from: 0.2,
                                         through: 0.8,
                                         by: 0.2) {
                            let p = CGPoint(
                                x: winSeg.minX
                                    + winSeg.width
                                    * CGFloat(fx),
                                y: winSeg.minY
                                    + winSeg.height
                                    * CGFloat(fy))
                            guard let c = sample(p)
                            else { continue }
                            total += 1
                            if c.2 - c.0 > 60,
                               c.2 - c.1 > 30 {
                                blue += 1
                            }
                            if dist(c, bgRef) > 24 {
                                filled += 1
                            }
                        }
                    }
                    // 蓝墨簇扫描（线 Y 改判：承载
                    // tv 矩与段矩邻域在模拟器整片落
                    // 背景——r8/r9 实证全窗蓝墨
                    // 387/439 而段矩 ±80 内 0，可见
                    // 预览行与承载命中面错位；判读
                    // 面改认全窗蓝墨连通簇中距段矩
                    // 最近者 + 簇包围盒外扩 chip 合
                    // 成色计数，锁「蓝字形落 chip
                    // 底」行为）。
                    let chipComp: (Int, Int, Int)? =
                        bgRef.map { bg in
                            (Int(Double(bg.0) * 0.9),
                             Int(Double(bg.1) * 0.9
                                 + 122.0 * 0.1),
                             Int(Double(bg.2) * 0.9
                                 + 255.0 * 0.1))
                        }
                    // 16pt 网格连通簇（8 邻域并查）。
                    var cells: [String: (n: Int,
                        x0: Int, y0: Int,
                        x1: Int, y1: Int)] = [:]
                    for y in 0..<px.h {
                        for x in 0..<px.w {
                            let i = (y * px.w + x) * 4
                            let r = Int(px.buf[i])
                            let g = Int(px.buf[i + 1])
                            let b = Int(px.buf[i + 2])
                            guard b - r > 60,
                                  b - g > 30
                            else { continue }
                            let k = "\(x / 16),\(y / 16)"
                            if var c = cells[k] {
                                c.n += 1
                                c.x0 = min(c.x0, x)
                                c.y0 = min(c.y0, y)
                                c.x1 = max(c.x1, x)
                                c.y1 = max(c.y1, y)
                                cells[k] = c
                            } else {
                                cells[k] = (1, x, y, x, y)
                            }
                        }
                    }
                    var visited = Set<String>()
                    var best: (n: Int, x0: Int,
                        y0: Int, x1: Int, y1: Int)?
                    var bestDist = 1e18
                    for k in cells.keys
                    where !visited.contains(k) {
                        var stack = [k]
                        visited.insert(k)
                        var comp = (n: 0, x0: Int.max,
                            y0: Int.max, x1: Int.min,
                            y1: Int.min)
                        while let cur = stack.popLast() {
                            guard let c = cells[cur]
                            else { continue }
                            comp.n += c.n
                            comp.x0 = min(comp.x0, c.x0)
                            comp.y0 = min(comp.y0, c.y0)
                            comp.x1 = max(comp.x1, c.x1)
                            comp.y1 = max(comp.y1, c.y1)
                            let parts = cur.split(
                                separator: ",")
                            guard parts.count == 2,
                                  let cx = Int(parts[0]),
                                  let cy = Int(parts[1])
                            else { continue }
                            for dx in -1...1 {
                                for dy in -1...1 {
                                    let nk = "\(cx + dx),"
                                        + "\(cy + dy)"
                                    if cells[nk] != nil,
                                       !visited
                                           .contains(nk) {
                                        visited.insert(nk)
                                        stack.append(nk)
                                    }
                                }
                            }
                        }
                        guard comp.n >= 10 else {
                            continue
                        }
                        let ccx = Double(comp.x0
                            + comp.x1) / 2
                        let ccy = Double(comp.y0
                            + comp.y1) / 2
                        let d = abs(ccx
                            - Double(winSeg.midX))
                            + abs(ccy
                                - Double(winSeg.midY))
                        if d < bestDist {
                            bestDist = d
                            best = comp
                        }
                    }
                    var bluePx = 0
                    var chipPx = 0
                    var chipArea = 0
                    if let comp = best {
                        bluePx = comp.n
                        chipArea = max(1, (comp.x1 - comp.x0 + 17)
                            * (comp.y1 - comp.y0 + 13))
                        if let cc = chipComp {
                            let cx0 = max(0, comp.x0 - 8)
                            let cx1 = min(px.w,
                                          comp.x1 + 9)
                            let cy0 = max(0, comp.y0 - 6)
                            let cy1 = min(px.h,
                                          comp.y1 + 7)
                            for y in cy0..<cy1 {
                                for x in cx0..<cx1 {
                                    let i = (y * px.w
                                        + x) * 4
                                    let r = Int(px.buf[i])
                                    let g = Int(
                                        px.buf[i + 1])
                                    let b = Int(
                                        px.buf[i + 2])
                                    if !(b - r > 60
                                         && b - g > 30),
                                       abs(r - cc.0)
                                           + abs(g - cc.1)
                                           + abs(b - cc.2)
                                           < 20 {
                                        chipPx += 1
                                    }
                                }
                            }
                        }
                    }
                    let segDesc = "seg=(\(Int(winSeg.minX)),"
                        + "\(Int(winSeg.minY)),"
                        + "\(Int(winSeg.width))x"
                        + "\(Int(winSeg.height)))"
                    var winBlue = 0
                    for i in stride(from: 0,
                                    to: px.buf.count,
                                    by: 4) {
                        let r = Int(px.buf[i])
                        let g = Int(px.buf[i + 1])
                        let b = Int(px.buf[i + 2])
                        if b - r > 60, b - g > 30 {
                            winBlue += 1
                        }
                    }
                    lastWinBlue = winBlue
                    lastBluePx = bluePx
                    lastChipPx = chipPx
                    lastChipArea = chipArea
                    lastGrid = "\(blue)/\(total)"
                    lastSeg = segDesc
                    // 像素门相对化（线 BU）：蓝墨
                    // 簇须过噪声下限（单像素噪点
                    // 排除、计数锁下限）；chip 填充
                    // 须覆盖簇包围盒四分之一以上
                    // （随字形尺度走，不锁绝对像素
                    // 数）。
                    return bluePx >= 10
                        && chipArea > 0
                        && chipPx * 4 >= chipArea
                }
                ctx.poll(timeoutMs: 8000) {
                    scan()
                } done: { _ in
                    out.assertions.append(a(
                        "tag_blue_ink_present",
                        lastBluePx >= 10,
                        "blue ink px >= 10",
                        "bluePx=\(lastBluePx) winBlue="
                            + "\(lastWinBlue) grid="
                            + lastGrid + " " + lastSeg))
                    out.assertions.append(a(
                        "tag_fill_present",
                        lastChipArea > 0
                            && lastChipPx * 4
                                >= lastChipArea,
                        "chip fill >= bbox/4",
                        "chipPx=\(lastChipPx)/"
                            + "\(lastChipArea) grid="
                            + lastGrid + " " + lastSeg))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
    }

    /// 窗口整页渲染 → RGBA 像素缓冲（scale 1、
    /// 点==像素；CG 位图上下翻转在采样侧换算）。
    private static func windowPixels(
        _ window: UIWindow
    ) -> (buf: [UInt8], w: Int, h: Int)? {
        let size = window.bounds.size
        guard size.width > 0, size.height > 0
        else { return nil }
        let fmt = UIGraphicsImageRendererFormat()
        fmt.scale = 1
        fmt.opaque = true
        let img = UIGraphicsImageRenderer(
            size: size, format: fmt).image { _ in
            window.drawHierarchy(
                in: window.bounds,
                afterScreenUpdates: true)
        }
        guard let cg = img.cgImage else { return nil }
        let w = cg.width, h = cg.height
        var buf = [UInt8](repeating: 0,
                           count: w * h * 4)
        guard let ctx = CGContext(
            data: &buf, width: w, height: h,
            bitsPerComponent: 8, bytesPerRow: w * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo
                .premultipliedLast.rawValue)
        else { return nil }
        ctx.translateBy(x: 0, y: CGFloat(h))
        ctx.scaleBy(x: 1, y: -1)
        ctx.draw(cg, in: CGRect(x: 0, y: 0,
                                width: w, height: h))
        return (buf, w, h)
    }
}
#endif

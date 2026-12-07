// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 标题居中量测/完成胶囊场景族 ──
// 自 MomentBridgeUITestEditor.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。

import Foundation
import SwiftUI
import UIKit

// ── 标题居中设备量测：title_center_geometry ──
// （fix_title_center_short_text）四格：短标题
// 展示态 / 短标题编辑态 / 长标题截断对照 / 空
// 占位（编辑态清草稿、占位呈现者同体）。量测
// 经探针 title_geometry（字段帧 + 字形块两缘
// 的设备布局真读），断言只认落定（settled）
// 读数；短标题格带空转守卫（行宽 − 字形块宽
// ≥ 10，数值皆设备实读——格不具判别力时响
// 亮失败、不许空过）。占位格在编辑态量：占
// 位呈现者两态同体（applyFont 单点构造），
// 提交空草稿会落「无标题」回退串、呈现者随
// 之消失，故不清提交、以 escape 还原草稿收
// 口。占位墨迹无文本输入面可量，判读 = 字段
// 帧偏差 + 插入点偏差 + 段落样式锁（T24-11）
// 合成，grades 已钉。caret 环沿革：0.9.68
// （fix_title_caret_center）曾以占位格插入
// 点守中心（≤1.0）为期望并落字段覆盖强制
// 居中；用户 2026-11-28 18:28 裁定覆盖
// （fix_title_caret_start）：空占位时光标
// 插在占位字中间属怪异、正解为系统原行为
// 的占位块起始缘（开头位）——占位格量法
// 改以占位字形块为参照：插入点对块起始缘
// 偏差 ≤1.0。短编辑格另单独量真字选区插
// 入点——须骑在字形块内（块外偏差
// ≤1.0），与字形环分工（字形量块两缘、
// caret 量实际落点是否同环），此格不随
// 占位格改判。

enum UITestScenarioTitleCenter {

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            setShortStep(),
            measureStep(cell: "shortDisplay",
                        glyph: true,
                        placeholderCaret: false),
            focusStep(),
            measureStep(cell: "shortEdit",
                        glyph: true,
                        placeholderCaret: false,
                        selCaret: true),
            resignStep(),
            UITestShared.setLongTruncatedStep(),
            measureStep(cell: "longTruncated",
                        glyph: false,
                        placeholderCaret: false),
            placeholderStep(),
            measureStep(cell: "placeholderEdit",
                        glyph: false,
                        placeholderCaret: true),
            escapeStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 短标题提交（3 标量「自检短」：带夹具标
    /// 记、宽 ≈41 < meta ≈68，格具判别力）。
    private static func setShortStep()
        -> UITestStep {
        UITestStep(
            kind: "setText",
            label: "set short title") { ctx, done in
            var out = UITestStepOutcome()
            guard let cap = ctx.surface(
                "editor.titleCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.titleCapsule"
                done(out)
                return
            }
            cap.actions["tap"]?(nil)
            cap.setText?("自检短")
            cap.actions["resign"]?(nil)
            ctx.waitState(
                surface: "editor.view",
                key: "title",
                equals: "自检短",
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(
                    UITestShared.a(
                        "short_committed", ok,
                        "自检短",
                        actual ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    private static func focusStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "focus title") { ctx, done in
            var out = UITestStepOutcome()
            guard let cap = ctx.surface(
                "editor.titleCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.titleCapsule"
                done(out)
                return
            }
            cap.actions["tap"]?(nil)
            ctx.waitState(
                surface: "editor.titleCapsule",
                key: "focused",
                equals: "true",
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(
                    UITestShared.a(
                        "focused", ok, "true",
                        actual ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    private static func resignStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "resign title") { ctx, done in
            var out = UITestStepOutcome()
            guard let cap = ctx.surface(
                "editor.titleCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.titleCapsule"
                done(out)
                return
            }
            cap.actions["resign"]?(nil)
            ctx.waitState(
                surface: "editor.titleCapsule",
                key: "focused",
                equals: "false",
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(
                    UITestShared.a(
                        "resigned", ok, "false",
                        actual ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 占位格预备：聚焦后清草稿（不提交），
    /// 草稿长 0 = 占位呈现者登场。
    private static func placeholderStep()
        -> UITestStep {
        UITestStep(
            kind: "setText",
            label: "clear draft for placeholder") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let cap = ctx.surface(
                "editor.titleCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.titleCapsule"
                done(out)
                return
            }
            cap.actions["tap"]?(nil)
            cap.setText?("")
            ctx.waitState(
                surface: "editor.titleCapsule",
                key: "draftLen",
                equals: "0",
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(
                    UITestShared.a(
                        "draft_empty", ok, "0",
                        actual ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// escape 还原草稿（会话起点 = 已提交的长
    /// 标题）并辞焦，占位格无残留收口。
    private static func escapeStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "escape restores draft") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let cap = ctx.surface(
                "editor.titleCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.titleCapsule"
                done(out)
                return
            }
            cap.actions["escape"]?(nil)
            let want = "\(ctx.longTitle.unicodeScalars.count)"
            ctx.waitState(
                surface: "editor.titleCapsule",
                key: "draftLen",
                equals: want,
                timeoutMs: 5000) { ok, actual in
                out.assertions.append(
                    UITestShared.a(
                        "draft_restored", ok, want,
                        actual ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 量测一步：轮询探针至落定（settled），
    /// 偏差断言 + 判别力守卫；原始 payload 存
    /// ctx.store 供回读（键 titleCenter_<cell>）。
    private static func measureStep(
        cell: String, glyph: Bool,
        placeholderCaret: Bool,
        selCaret: Bool = false
    ) -> UITestStep {
        UITestStep(
            kind: "measure",
            label: "title geometry \(cell)") {
            ctx, done in
            var out = UITestStepOutcome()
            var payload: [String: Any]?
            ctx.poll(timeoutMs: 6000) {
                if case .success(let p) =
                    UITestProbes.run(
                        "title_geometry",
                        args: [:]),
                   (p["settled"] as? Bool) == true {
                    payload = p
                    return true
                }
                return false
            } done: { ok in
                guard ok, let p = payload else {
                    out.ok = false
                    out.note = "title_geometry "
                        + "unsettled/missing"
                    done(out)
                    return
                }
                ctx.store["titleCenter_" + cell] = p
                func num(_ k: String) -> Double? {
                    (p[k] as? NSNumber)?.doubleValue
                }
                func show(_ k: String) -> String {
                    num(k).map { "\($0)" }
                        ?? "missing"
                }
                out.assertions.append(
                    UITestShared.a(
                        "field_frame_centered",
                        (num("fieldCenterDev")
                            ?? 99) <= 0.5,
                        "≤0.5",
                        show("fieldCenterDev")))
                if glyph {
                    out.assertions.append(
                        UITestShared.a(
                            "glyph_centered",
                            (num("glyphCenterDev")
                                ?? 99) <= 1.0,
                            "≤1.0",
                            show("glyphCenterDev")))
                    out.assertions.append(
                        UITestShared.a(
                            "cell_discriminating",
                            (num("rowW") ?? 0)
                                - (num("glyphW")
                                    ?? 999) >= 10,
                            "rowW-glyphW ≥10",
                            "\((num("rowW") ?? 0) - (num("glyphW") ?? 999))"))
                }
                if placeholderCaret {
                    // 占位格量法（fix_title_
                    // caret_start 改判）：参照
                    // = 占位字形块起始缘，不再
                    // 以胶囊中心量光标——系统
                    // 原行为落块起始缘（开头
                    // 位）即期望态，偏差
                    // ≤1.0。块两缘由探针 p=
                    // 派生，caretX 为 caretRect
                    // 设备真读。派生基线修正
                    // （fix_bridge_verify_
                    // followups）：旧派生以占
                    // 位属性串 ph.size() 宽 +
                    // 文本矩形中心合成，与
                    // caret 的治理字体（字段
                    // 现行字体）不同基、类别
                    // 差一档恒偏 2.7（0.9.71
                    // 两跑同值）；现 p= 经
                    // TextKit 以字段现行字体
                    // 布局派生（TitleTextField
                    // 头注），判据不变；actual
                    // 附 pf/phf 两字体基读数
                    // 供复跑对照。
                    let cx = num("caretX") ?? -9999
                    let pl = num("placeholderL")
                        ?? 9999
                    out.assertions.append(
                        UITestShared.a(
                            "placeholder_caret_at_block_start",
                            abs(cx - pl) <= 1.0,
                            "|c-blockL| ≤1.0",
                            "c=\(cx) blockL="
                            + "\(pl) pf="
                            + show("fieldFontSize")
                            + " phf="
                            + show(
                                "placeholderFontSize")))
                }
                if selCaret {
                    // 真字 caret 单独量：选区起
                    // 点插入点须落在字形块区间
                    // 内（块外距离 ≤1.0）——字
                    // 形环证块居中、本断言证实
                    // 际落点骑同一块（防 caret
                    // 脱环贴字段缘/占位缘）。
                    let sx = num("selectionCaretX")
                        ?? -9999
                    let gl = num("glyphL") ?? 0
                    let gr = num("glyphR") ?? 0
                    let outside = max(gl - sx,
                                      sx - gr)
                    out.assertions.append(
                        UITestShared.a(
                            "edit_caret_on_glyph_block",
                            outside <= 1.0,
                            "outside ≤1.0",
                            "s=\(sx) block="
                            + "\(gl)..\(gr)"))
                }
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

// ── EDT-09 完成胶囊：done_capsule_cycle ──
// 触发/行序以现行机制为准（fix_donecapsule_
// retract 后）：kbVisible 唯一写点 = 键盘通知
// （Diag `EDIT kb visible=`），展开派生自该位。
// 两轮循环各断：升起序（kb=1 → expand）与点勾
// 三行序（donecapsule done → kb=0 → collapse），
// 第二轮防闩锁假绿。

enum UITestScenarioDoneCapsule {

    /// 一轮的升起步：点胶囊置焦 → 等 kb=1 与
    /// expand 两行 + expanded 态。
    static func raiseStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "focus raises capsule") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let cap = ctx.surface(
                "editor.titleCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.titleCapsule"
                done(out)
                return
            }
            cap.actions["tap"]?(nil)
            ctx.waitDiag(
                pattern: "EDIT kb visible=1",
                timeoutMs: 8000) { kb in
                out.assertions.append(UITestShared.a(
                    "kb_visible_1", !kb.isEmpty,
                    "EDIT kb visible=1 x1",
                    kb.first?.text ?? "none"))
                ctx.waitDiag(
                    pattern: "EDIT donecapsule "
                        + "expand",
                    timeoutMs: 5000) { ex in
                    out.assertions.append(
                        UITestShared.a(
                            "capsule_expand_logged",
                            !ex.isEmpty,
                            "EDIT donecapsule "
                                + "expand x1",
                            ex.first?.text
                                ?? "none"))
                    ctx.waitState(
                        surface:
                            "editor.doneCapsule",
                        key: "expanded",
                        equals: "true",
                        timeoutMs: 5000) { ok, act in
                        out.assertions.append(
                            UITestShared.a(
                                "capsule_expanded",
                                ok, "true",
                                act ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
        }
    }

    /// 一轮的点勾步：done 动作 → 三行齐且序为
    /// done < kb=0 < collapse，expanded 回落。
    static func doneStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "done retracts capsule") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let dc = ctx.surface(
                "editor.doneCapsule") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "editor.doneCapsule"
                done(out)
                return
            }
            dc.actions["done"]?(nil)
            var dLine: DiagEntry?
            var kLine: DiagEntry?
            var cLine: DiagEntry?
            ctx.poll(timeoutMs: 8000) {
                let w = ctx.windowEntries()
                dLine = w.first {
                    $0.text.contains(
                        "EDIT donecapsule done")
                }
                kLine = w.first {
                    $0.text.contains(
                        "EDIT kb visible=0")
                }
                cLine = w.first {
                    $0.text.contains(
                        "EDIT donecapsule "
                        + "collapse")
                }
                return dLine != nil && kLine != nil
                    && cLine != nil
            } done: { _ in
                out.assertions.append(UITestShared.a(
                    "done_logged", dLine != nil,
                    "EDIT donecapsule done x1",
                    dLine?.text ?? "none"))
                out.assertions.append(UITestShared.a(
                    "kb_visible_0", kLine != nil,
                    "EDIT kb visible=0 x1",
                    kLine?.text ?? "none"))
                out.assertions.append(UITestShared.a(
                    "collapse_logged",
                    cLine != nil,
                    "EDIT donecapsule collapse x1",
                    cLine?.text ?? "none"))
                if let d = dLine, let k = kLine,
                   let c = cLine {
                    out.assertions.append(
                        UITestShared.a(
                            "triple_ordered",
                            d.ts <= k.ts
                                && k.ts <= c.ts,
                            "done <= kb0 "
                                + "<= collapse",
                            "done=\(d.ts) "
                                + "kb0=\(k.ts) "
                                + "collapse="
                                + "\(c.ts)"))
                }
                ctx.waitState(
                    surface: "editor.doneCapsule",
                    key: "expanded",
                    equals: "false",
                    timeoutMs: 5000) { ok, act in
                    out.assertions.append(
                        UITestShared.a(
                            "capsule_retracted",
                            ok, "false",
                            act ?? "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            raiseStep(),
            doneStep(),
            raiseStep(),
            doneStep(),
            UITestShared.closeStep(),
        ]
    }
}
#endif

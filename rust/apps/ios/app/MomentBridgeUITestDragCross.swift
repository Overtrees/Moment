// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 跨栏拖拽场景（P-08）──
// drag_cross_column：independent 双栏跨栏落点
// 的模型级证据面。真机（iPhone）尺寸进不了宽
// 屏呈现，故景内以驱动同体强置模型双栏态
// （twoPaneIndependent + columnsActive +
// layout 锚）并向夹具块 BlockState 直写合成
// 双栏窗口帧（行盒 GeometryReader 的同点字段、
// 同一写路），再经 editor.blockRow 行面四入口
// 本体（pickup/dragX/drag/drop，与识别器回调
// 同一组方法）驱动。断言面 = 落点块序 +
// layout 一刀切（left++right == 文档序、锚同
// 数维护）+ 落盘块序 + DRAG trace 四段完整
// （geom captured → target → commit → anchor
// maintained）。证据上限：识别器投递与真实宽
// 屏呈现不在证据面（grades 如实声明，归真机
// iPad 终判）；合成帧与视图量测的同位性由
// verify [218] 源码锁守（winMinX/winMinY 与
// frameMinX 同点回报）。

import Foundation
import SwiftUI
import UIKit

enum UITestScenarioDragCrossColumn {

    /// 合成双栏几何：左栏 x=16、右栏 x=344、
    /// 栏宽 280（分界 ≈ 320）；行高 50、行距
    /// 6，栏内 y 自 200 累加。分界数恒 3。
    static let boundary = 3

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func row(
        _ id: String) -> UITestSurfaceEntry? {
        UITestRegistry.shared.entry(
            id: "editor.blockRow", instance: id)
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            setupColumnsStep(),
            crossLeftToRightStep(),
            crossRightToLeftStep(),
            inColumnStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 按当前文档序重写合成帧（栏归属 = 下标
    /// 与分界的相对位置，与一刀切模型同构）。
    static func applyGeom(_ ed: EditorModel) {
        var ly: CGFloat = 200
        var ry: CGFloat = 200
        for (i, blk) in ed.blocks.enumerated() {
            blk.height = 50
            blk.rowW = 280
            blk.rowMeasured = true
            if i < boundary {
                blk.winMinX = 16
                blk.winMinY = ly
                ly += 56
            } else {
                blk.winMinX = 344
                blk.winMinY = ry
                ry += 56
            }
        }
    }

    /// 块帧中心（拾起指针原点的回退口径与景
    /// 内预期同源：驱动 pickup 无点 → 模型以
    /// 被拖块帧中心为原点）。
    static func center(_ blk: BlockState)
        -> (x: CGFloat, y: CGFloat) {
        (blk.winMinX + blk.rowW / 2,
         blk.winMinY + blk.height / 2)
    }

    /// 强置双栏模型态 + 锚名单（left = 文档序
    /// 前 boundary 个、right = 其余）。
    static func setupColumnsStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "force independent columns + "
                + "anchor") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  ed.blocks.count > boundary + 2
            else {
                out.ok = false
                out.note = "editor/blocks missing"
                done(out)
                return
            }
            let ids = ed.blocks.map { $0.id }
            ed.twoPaneIndependent = true
            ed.columnsActive = true
            ed.layout = [
                "version": 1,
                "mode": "independent",
                "left": Array(ids[..<boundary]),
                "right": Array(ids[boundary...]),
            ]
            ctx.store["xcolOrder0"] = ids
            out.assertions.append(a(
                "boundary_from_anchor",
                ed.columnBoundaryIndex == boundary,
                "\(boundary)",
                "\(ed.columnBoundaryIndex)"))
            out.assertions.append(a(
                "independent_forced",
                ed.twoPaneIndependent
                    && ed.columnsActive,
                "true/true",
                "\(ed.twoPaneIndependent)/"
                + "\(ed.columnsActive)"))
            out.ok = out.assertions
                .allSatisfy { $0.pass }
            done(out)
        }
    }

    /// 左栏首块跨栏落到右栏首块之后：文档序
    /// 下标 0 → 3、分界数不变、left 名单随一
    /// 刀切重写、落盘序一致、trace 四段齐。
    static func crossLeftToRightStep()
        -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "cross L->R: first left block "
                + "after first right block") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let before = ctx.store[
                    "xcolOrder0"] as? [String],
                  ed.blocks.map({ $0.id }) == before
            else {
                out.ok = false
                out.note = "order0 missing/drifted"
                done(out)
                return
            }
            applyGeom(ed)
            let dragged = ed.blocks[0]
            let targetBlk = ed.blocks[boundary]
            guard let r = row(dragged.id) else {
                out.ok = false
                out.note = "row missing"
                done(out)
                return
            }
            let p0 = center(dragged)
            // 落点：右栏首块下半（after）。
            let px: CGFloat = targetBlk.winMinX
                + targetBlk.rowW / 2
            let py: CGFloat = targetBlk.winMinY + 40
            r.actions["pickup"]?(nil)
            r.actions["dragX"]?(Double(px - p0.x))
            r.actions["drag"]?(Double(py - p0.y))
            r.actions["drop"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ed.draggingId == nil
            } done: { ok in
                var expect = before
                let moved = expect.remove(at: 0)
                expect.insert(moved, at: boundary)
                let after = ed.blocks.map { $0.id }
                out.assertions.append(a(
                    "drop_state_cleared", ok,
                    "draggingId=nil",
                    ed.draggingId ?? "nil"))
                out.assertions.append(a(
                    "cross_order", after == expect,
                    "idx0 -> idx\(boundary)",
                    after == expect
                        ? "match" : "mismatch"))
                // 一刀切：left++right == 文档序
                // 且分界数恒（锚同数维护）。
                let left = ed.layout?["left"]
                    as? [String] ?? []
                let right = ed.layout?["right"]
                    as? [String] ?? []
                out.assertions.append(a(
                    "anchor_one_cut",
                    left + right == after
                        && left.count == boundary,
                    "left++right==order, "
                    + "|left|=\(boundary)",
                    "|left|=\(left.count) "
                    + "concat="
                    + (left + right == after
                        ? "match" : "mismatch")))
                // trace 四段完整性（本步窗口）。
                let texts = ctx.windowEntries()
                    .map { $0.text }
                func has(_ s: String) -> Bool {
                    texts.contains {
                        $0.contains(s)
                    }
                }
                out.assertions.append(a(
                    "trace_geom",
                    has("DRAG geom captured"),
                    "geom captured line",
                    has("DRAG geom captured")
                        ? "present" : "missing"))
                out.assertions.append(a(
                    "trace_target",
                    has("DRAG target to="
                        + "\(boundary) col=1"),
                    "target to=\(boundary) col=1",
                    has("DRAG target")
                        ? "present(other)"
                        : "missing"))
                out.assertions.append(a(
                    "trace_commit",
                    has("DRAG commit from=0 "
                        + "to=\(boundary) "
                        + "cross=true"),
                    "commit cross=true",
                    has("DRAG commit")
                        ? "present(other)"
                        : "missing"))
                out.assertions.append(a(
                    "trace_anchor",
                    has("EDIT drag anchor "
                        + "maintained boundary="
                        + "\(boundary)"),
                    "anchor maintained line",
                    has("drag anchor maintained")
                        ? "present" : "missing"))
                ctx.store["xcolOrder1"] = after
                ctx.poll(timeoutMs: 8000) {
                    guard let item = ctx.library
                        .memos.first(where: {
                            $0.id == ctx.fixtureId
                        }) else { return false }
                    return item.blocks.map {
                        $0.id
                    } == after
                } done: { ok2 in
                    out.assertions.append(a(
                        "persisted_order", ok2,
                        "library order == model",
                        "poll timeout"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    /// 右栏块跨栏回到左栏首位：下标 4 → 0、
    /// cross=true、分界数不变。
    static func crossRightToLeftStep()
        -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "cross R->L: right block to "
                + "left head") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let before = ctx.store[
                    "xcolOrder1"] as? [String],
                  ed.blocks.map({ $0.id }) == before
            else {
                out.ok = false
                out.note = "order1 missing/drifted"
                done(out)
                return
            }
            applyGeom(ed)
            let fromIdx = boundary + 1
            let dragged = ed.blocks[fromIdx]
            let targetBlk = ed.blocks[0]
            guard let r = row(dragged.id) else {
                out.ok = false
                out.note = "row missing"
                done(out)
                return
            }
            let p0 = center(dragged)
            // 落点：左栏首块上半（before）。
            let px: CGFloat = targetBlk.winMinX
                + targetBlk.rowW / 2
            let py: CGFloat = targetBlk.winMinY + 10
            r.actions["pickup"]?(nil)
            r.actions["dragX"]?(Double(px - p0.x))
            r.actions["drag"]?(Double(py - p0.y))
            r.actions["drop"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ed.draggingId == nil
            } done: { ok in
                var expect = before
                let moved = expect.remove(
                    at: fromIdx)
                expect.insert(moved, at: 0)
                let after = ed.blocks.map { $0.id }
                out.assertions.append(a(
                    "drop_state_cleared", ok,
                    "draggingId=nil",
                    ed.draggingId ?? "nil"))
                out.assertions.append(a(
                    "cross_order_back",
                    after == expect,
                    "idx\(fromIdx) -> idx0",
                    after == expect
                        ? "match" : "mismatch"))
                let left = ed.layout?["left"]
                    as? [String] ?? []
                let right = ed.layout?["right"]
                    as? [String] ?? []
                out.assertions.append(a(
                    "anchor_one_cut",
                    left + right == after
                        && left.count == boundary,
                    "left++right==order, "
                    + "|left|=\(boundary)",
                    "|left|=\(left.count)"))
                let texts = ctx.windowEntries()
                    .map { $0.text }
                out.assertions.append(a(
                    "trace_commit",
                    texts.contains {
                        $0.contains(
                            "DRAG commit from="
                            + "\(fromIdx) to=0 "
                            + "cross=true")
                    },
                    "commit cross=true",
                    texts.contains {
                        $0.contains("DRAG commit")
                    } ? "present(other)" : "missing"))
                ctx.store["xcolOrder2"] = after
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 栏内不回归：左栏内相邻换位（下标 1 →
    /// 2）、cross=false、左栏成员集不变。
    static func inColumnStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "in-column: adjacent swap "
                + "stays in column") { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let before = ctx.store[
                    "xcolOrder2"] as? [String],
                  ed.blocks.map({ $0.id }) == before
            else {
                out.ok = false
                out.note = "order2 missing/drifted"
                done(out)
                return
            }
            applyGeom(ed)
            let dragged = ed.blocks[1]
            let targetBlk = ed.blocks[2]
            guard let r = row(dragged.id) else {
                out.ok = false
                out.note = "row missing"
                done(out)
                return
            }
            let p0 = center(dragged)
            // 落点：同栏下邻块下半（after），
            // 指针 x 不出左栏。
            let py: CGFloat = targetBlk.winMinY + 40
            r.actions["pickup"]?(nil)
            r.actions["drag"]?(Double(py - p0.y))
            r.actions["drop"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ed.draggingId == nil
            } done: { ok in
                var expect = before
                let moved = expect.remove(at: 1)
                expect.insert(moved, at: 2)
                let after = ed.blocks.map { $0.id }
                out.assertions.append(a(
                    "drop_state_cleared", ok,
                    "draggingId=nil",
                    ed.draggingId ?? "nil"))
                out.assertions.append(a(
                    "incol_order", after == expect,
                    "idx1 -> idx2 same column",
                    after == expect
                        ? "match" : "mismatch"))
                let leftBefore = Set(
                    before[..<boundary])
                let leftAfter = Set(
                    after[..<boundary])
                out.assertions.append(a(
                    "incol_membership",
                    leftBefore == leftAfter,
                    "left set unchanged",
                    leftBefore == leftAfter
                        ? "same" : "changed"))
                let texts = ctx.windowEntries()
                    .map { $0.text }
                out.assertions.append(a(
                    "trace_commit_incol",
                    texts.contains {
                        $0.contains(
                            "DRAG commit from=1 "
                            + "to=2 cross=false")
                    },
                    "commit cross=false",
                    texts.contains {
                        $0.contains("DRAG commit")
                    } ? "present(other)" : "missing"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}
#endif

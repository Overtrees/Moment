// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── MCP 桥场景库·写景族·拖拽重排（自 MomentBridgeScenariosWrite.swift 第二轮拆分）──
// drag_semantic_reorder 的 BridgeScenarios 扩展。
// 行为等价、只移不改；跨册引用成员的访问级放宽逐处登记于拆分报告。

import Foundation
import UIKit

extension BridgeScenarios {
    // ── drag_semantic_reorder（write，夹具，
    // 方案 §2.2）──
    // 多块夹具（复用驱动多块模板，登记集共用）
    // → 移块内部同路两次（首块→尾、中间相邻
    // 两块互换）→ 库镜像回读块序逐字断言 → 关
    // 编辑器（保未在席）→ 导航通道重开 → 在席
    // 块序再回读 → 关编辑器。证据只载 id/type
    // 块序与 docHash 链；真实拾起/识别器不在
    // 本景证据面（grades 已声明 unknown）。

    private static func performMove(
        _ ctx: BridgeScenarioContext,
        keySuffix: String, blockId: String,
        toIndex: Int?, beforeBlockId: String?
    ) -> Result<[String: Any], BridgeToolError> {
        let id = ctx.scratch["fixtureId"]
            as? String ?? ""
        var args: [String: Any] = [
            "memoId": id,
            "idempotencyKey":
                "scenario:\(ctx.runId)"
                + ":\(keySuffix)",
            "expectedDocHash":
                fixtureDocHash(ctx, id),
            "blockId": blockId,
        ]
        if let toIndex { args["toIndex"] = toIndex }
        if let beforeBlockId {
            args["beforeBlockId"] = beforeBlockId
        }
        return BridgeWriteTools.moveBlock(
            args, library: ctx.library)
    }

    static func dragSemanticReorderSteps()
        -> [BridgeScenarioStep] {
        [
            snapshotStep("drag_semantic_reorder"),
            BridgeScenarioStep(
                kind: "invokeService",
                label: "create multi-block fixture"
            ) { ctx, done in
                var out = BridgeScenarioStepOutcome()
                guard let id = createFixture(
                    ctx, kind: .blocks,
                    suffix: "重排") else {
                    out.ok = false
                    out.note = "fixture create did "
                        + "not land in the library"
                    done(out)
                    return
                }
                ctx.scratch["fixtureId"] = id
                let order = fixtureBlockOrder(
                    ctx, id)
                ctx.detail["initialOrder"] = order
                let types = Set(order.map {
                    $0["type"] as? String ?? ""
                })
                out.assertions = [
                    UITestAssertion(
                        name: "block_count_ge_4",
                        pass: order.count >= 4,
                        expected: ">=4",
                        actual: "\(order.count)"),
                    UITestAssertion(
                        name: "multi_type",
                        pass: types.count >= 4,
                        expected: ">=4 types",
                        actual: "\(types.count)"),
                ]
                out.ok = order.count >= 4
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "move first block to tail"
            ) { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let ids = orderIds(
                    fixtureBlockOrder(ctx, id))
                var out = BridgeScenarioStepOutcome()
                guard ids.count >= 4 else {
                    out.ok = false
                    out.note = "fixture block "
                        + "count < 4"
                    done(out)
                    return
                }
                var expected = ids
                let first = expected.removeFirst()
                expected.append(first)
                switch performMove(
                    ctx, keySuffix: "move1",
                    blockId: first,
                    toIndex: ids.count - 1,
                    beforeBlockId: nil) {
                case .success(let p):
                    let got = p["blockOrder"]
                        as? [String] ?? []
                    ctx.scratch["expectedOrder"] =
                        expected
                    ctx.detail["docHashAfterMove1"] =
                        p["postDocHash"] ?? ""
                    out.assertions = [
                        UITestAssertion(
                            name: "order_after_move1",
                            pass: got == expected,
                            expected: expected.joined(
                                separator: ","),
                            actual: got.joined(
                                separator: ",")),
                    ]
                    out.ok = got == expected
                case .failure(let e):
                    out.ok = false
                    out.note = "moveBlock (first "
                        + "to tail) failed: "
                        + e.code
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "callInternal",
                label: "swap middle pair"
            ) { ctx, done in
                let prev = ctx.scratch[
                    "expectedOrder"] as? [String]
                    ?? []
                var out = BridgeScenarioStepOutcome()
                guard prev.count >= 4 else {
                    out.ok = false
                    out.note = "no expected order "
                        + "from move 1"
                    done(out)
                    return
                }
                var expected = prev
                expected.swapAt(1, 2)
                // 把当前第 3 块移到第 2 块之前，
                // 即中间相邻两块互换（一次移动）。
                switch performMove(
                    ctx, keySuffix: "move2",
                    blockId: prev[2],
                    toIndex: nil,
                    beforeBlockId: prev[1]) {
                case .success(let p):
                    let got = p["blockOrder"]
                        as? [String] ?? []
                    ctx.scratch["expectedOrder"] =
                        expected
                    ctx.detail["docHashAfterMove2"] =
                        p["postDocHash"] ?? ""
                    out.assertions = [
                        UITestAssertion(
                            name: "order_after_move2",
                            pass: got == expected,
                            expected: expected.joined(
                                separator: ","),
                            actual: got.joined(
                                separator: ",")),
                    ]
                    out.ok = got == expected
                case .failure(let e):
                    out.ok = false
                    out.note = "moveBlock (swap) "
                        + "failed: \(e.code)"
                }
                done(out)
            },
            BridgeScenarioStep(
                kind: "assert",
                label: "readback order matches "
                    + "after moves") { ctx, done in
                let id = ctx.scratch["fixtureId"]
                    as? String ?? ""
                let expected = ctx.scratch[
                    "expectedOrder"] as? [String]
                    ?? []
                let order = fixtureBlockOrder(
                    ctx, id)
                ctx.detail["afterMovesOrder"] =
                    order
                var out = BridgeScenarioStepOutcome()
                out.assertions = [
                    UITestAssertion(
                        name: "readback_order"
                            + "_matches",
                        pass: orderIds(order)
                            == expected,
                        expected: expected.joined(
                            separator: ","),
                        actual: orderIds(order)
                            .joined(separator: ",")),
                ]
                out.ok = orderIds(order) == expected
                done(out)
            },
            closeEditorStep(
                label: "ensure editor closed "
                    + "before reopen"),
            BridgeScenarioStep(
                kind: "callInternal",
                label: "reopen via navigation "
                    + "channel + seat readback"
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
                        let blocks = seat["blocks"]
                            as? [[String: Any]] ?? []
                        ctx.detail["reopenedOrder"] =
                            blocks
                        let expected = ctx.scratch[
                            "expectedOrder"]
                            as? [String] ?? []
                        let got = blocks.map {
                            $0["id"] as? String ?? ""
                        }
                        out.assertions = [
                            UITestAssertion(
                                name: "seat_order"
                                    + "_matches",
                                pass: got == expected,
                                expected: expected
                                    .joined(
                                        separator: ","),
                                actual: got.joined(
                                    separator: ",")),
                        ]
                        out.ok = got == expected
                    case .failure(let e):
                        out.ok = false
                        out.note = "editor open "
                            + "failed: \(e.code)"
                    }
                    done(out)
                }
            },
            closeEditorStep(label: "close editor"),
            BridgeScenarioStep(
                kind: "assert",
                label: "compose conclusion"
            ) { ctx, done in
                ctx.conclusion = [
                    "verdict": "order_preserved",
                    "stages": ["initial",
                               "afterMoves",
                               "reopened"],
                ]
                done(BridgeScenarioStepOutcome())
            },
        ]
    }

}
#endif

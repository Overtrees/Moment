// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 点按矩阵场景族 ──
// 自 MomentBridgeUITestSettings.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。

import Foundation
import SwiftUI
import UIKit

// ── image_area_tap_matrix（EDT-65，fix_image_
// area_tap_matrix；门禁统一改判 fix_image_
// edit_gate_uniform）──
// 六图面 × 状态（空/成图/失败）× 语境（常态/
// 卡编辑态）的可达格逐格一腿：经 editor.
// blockRow 注册面动作（tapFace/tapTile/
// tapEmptyTile/tapAddBar——与各图面手势同调
// MomentImageFace 分流入口，单一来源规则）触
// 发后轮询可观测锚：图片页在席（image.view）/
// 选图旗（replace/galleryAdd/galleryReplace
// 三组模型旗）/惰性（全旗落 + 无呈面）。失败
// 格先等图面落 failed 再触发（面未渲染时前
// 提记 not_rendered、不断言——惰性渲染下该格
// 的呈现面前提不在本景证据面，分流断言恒
// 立）。命中投递不在证据面（文件头纪律）：
// 本景证分流同体与锚，命中形归 verify [85]
// TM85 源码锁、真实 tap 归 §7 装机格终判。
enum UITestScenarioTapMatrix {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    enum Expect: Equatable {
        case page
        case replacePicker
        case galleryAdd
        case galleryReplace(Int)
        case none
    }

    static let missing = "att-uitest-missing"

    static func hasSrc(_ b: BlockState) -> Bool {
        b.fileId != nil || b.imageURL != nil
    }

    static func galleryItems(_ b: BlockState)
        -> [[String: Any]] {
        (b.node["attrs"] as? [String: Any])?["items"]
            as? [[String: Any]] ?? []
    }

    static func steps() -> [UITestStep] {
        let fids = UITestFixtureTemplate.mediaFids
        var out: [UITestStep] = [
            UITestShared.openStep(),
        ]
        // ── 单图块 ──
        out.append(leg(
            "image_ready_normal",
            find: { $0.type == "image"
                && $0.fileId == fids[0] },
            edit: false, action: "tapFace",
            expect: .page))
        out.append(leg(
            "image_ready_edit",
            find: { $0.type == "image"
                && $0.fileId == fids[0] },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "image_empty_normal",
            find: { $0.type == "image"
                && !hasSrc($0) },
            edit: false, action: "tapFace",
            expect: .none))
        out.append(leg(
            "image_empty_edit",
            find: { $0.type == "image"
                && !hasSrc($0) },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "image_failed_normal",
            find: { $0.type == "image"
                && $0.fileId == missing },
            edit: false, action: "tapFace",
            expect: .page, failedFace: "image.block"))
        out.append(leg(
            "image_failed_edit",
            find: { $0.type == "image"
                && $0.fileId == missing },
            edit: true, action: "tapFace",
            expect: .replacePicker,
            failedFace: "image.block"))
        // ── 画廊（瓦/空瓦/操作条）──
        out.append(leg(
            "gallery_tile0_normal",
            find: { $0.type == "gallery"
                && galleryItems($0).count == 2 },
            edit: false, action: "tapTile",
            param: 0, expect: .page))
        out.append(leg(
            "gallery_tile1_edit",
            find: { $0.type == "gallery"
                && galleryItems($0).count == 2 },
            edit: true, action: "tapTile",
            param: 1, expect: .galleryReplace(1)))
        out.append(leg(
            "gallery_empty_edit",
            find: { $0.type == "gallery"
                && galleryItems($0).isEmpty },
            edit: true, action: "tapEmptyTile",
            expect: .galleryAdd))
        out.append(leg(
            "gallery_empty_normal",
            find: { $0.type == "gallery"
                && galleryItems($0).isEmpty },
            edit: false, action: "tapEmptyTile",
            expect: .none))
        out.append(leg(
            "gallery_addbar_edit",
            find: { $0.type == "gallery"
                && galleryItems($0).count == 2 },
            edit: true, action: "tapAddBar",
            expect: .galleryAdd))
        // ── 图文卡 ──
        out.append(leg(
            "card_ready_normal",
            find: { $0.type == "imgTextCard"
                && $0.fileId == fids[1] },
            edit: false, action: "tapFace",
            expect: .page))
        out.append(leg(
            "card_ready_edit",
            find: { $0.type == "imgTextCard"
                && $0.fileId == fids[1] },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "card_empty_edit",
            find: { $0.type == "imgTextCard"
                && !hasSrc($0) },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "card_empty_normal",
            find: { $0.type == "imgTextCard"
                && !hasSrc($0) },
            edit: false, action: "tapFace",
            expect: .none))
        out.append(leg(
            "card_failed_edit",
            find: { $0.type == "imgTextCard"
                && $0.fileId == missing },
            edit: true, action: "tapFace",
            expect: .replacePicker,
            failedFace: "image.imgtext"))
        out.append(leg(
            "card_failed_normal",
            find: { $0.type == "imgTextCard"
                && $0.fileId == missing },
            edit: false, action: "tapFace",
            expect: .page,
            failedFace: "image.imgtext"))
        // ── 图文行（empty_edit = 用户实报格）──
        out.append(leg(
            "row_ready_normal",
            find: { $0.type == "imageTextRow"
                && $0.fileId == fids[2] },
            edit: false, action: "tapFace",
            expect: .page))
        out.append(leg(
            "row_ready_edit",
            find: { $0.type == "imageTextRow"
                && $0.fileId == fids[2] },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "row_empty_edit",
            find: { $0.type == "imageTextRow"
                && !hasSrc($0) },
            edit: true, action: "tapFace",
            expect: .replacePicker))
        out.append(leg(
            "row_empty_normal",
            find: { $0.type == "imageTextRow"
                && !hasSrc($0) },
            edit: false, action: "tapFace",
            expect: .none))
        out.append(leg(
            "row_failed_edit",
            find: { $0.type == "imageTextRow"
                && $0.fileId == missing },
            edit: true, action: "tapFace",
            expect: .replacePicker,
            failedFace: "image.imgtext"))
        out.append(leg(
            "row_failed_normal",
            find: { $0.type == "imageTextRow"
                && $0.fileId == missing },
            edit: false, action: "tapFace",
            expect: .page,
            failedFace: "image.imgtext"))
        // ── 附件单图面（无卡编辑语境）──
        out.append(leg(
            "attachment_single_normal",
            find: { $0.type == "attachment" },
            edit: false, action: "tapFace",
            expect: .page))
        out.append(UITestShared.closeStep())
        return out
    }

    /// 一腿：置语境（卡编辑态按腿设/清）+ 清选
    /// 图旗 → （失败格先等面前提）→ 经注册面动
    /// 作触发分流入口 → 轮询期望锚。
    static func leg(
        _ label: String,
        find: @escaping (BlockState) -> Bool,
        edit: Bool,
        action: String,
        param: Double? = nil,
        expect: Expect,
        failedFace: String? = nil
    ) -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: label) { ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let block = ed.blocks.first(
                    where: find)
            else {
                out.ok = false
                out.note = "leg target missing: "
                    + label
                done(out)
                return
            }
            ed.cardEditBlockId = edit
                ? block.id : nil
            ed.showReplacePicker = false
            ed.replaceImageBlockId = nil
            ed.showGalleryAddPicker = false
            ed.showGalleryReplacePicker = false
            ed.galleryPickBlockId = nil
            let invoke = {
                guard let row = UITestRegistry
                        .shared.entry(
                            id: "editor.blockRow",
                            instance: block.id),
                      let act = row.actions[action]
                else {
                    out.ok = false
                    out.note = "surface/action "
                        + "missing: " + action
                    done(out)
                    return
                }
                act(param)
                pollExpect(ctx, ed: ed, block: block,
                           expect: expect) {
                    ok, actual in
                    out.assertions.append(a(
                        label, ok,
                        expectText(expect),
                        actual))
                    if expect == .page {
                        closePage(ctx) { ok2 in
                            out.assertions.append(a(
                                label + "_close",
                                ok2,
                                "image.view gone",
                                ok2 ? "gone"
                                    : "present"))
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                        }
                    } else {
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
            if let failedFace {
                // 失败前提：面已注册且落 failed；
                // 面未渲染（惰性布局未及）记
                // not_rendered 不断言、仍触发分
                // 流（分流不依赖呈现面）；面在册
                // 却恒不落 failed 为真红。
                let entry = UITestRegistry.shared
                    .entry(id: failedFace,
                           instance: block.id)
                guard let entry else {
                    out.assertions.append(a(
                        label + "_premise", true,
                        "failed or not_rendered",
                        "not_rendered"))
                    invoke()
                    return
                }
                ctx.poll(timeoutMs: 6000) {
                    entry.state["failed"]?()
                        == "true"
                } done: { okF in
                    out.assertions.append(a(
                        label + "_premise", okF,
                        "face failed=true",
                        okF ? "failed"
                            : "not_failed"))
                    if okF {
                        invoke()
                    } else {
                        out.ok = false
                        done(out)
                    }
                }
            } else {
                invoke()
            }
        }
    }

    static func expectText(_ e: Expect) -> String {
        switch e {
        case .page: return "image.view present"
        case .replacePicker:
            return "replace picker for block"
        case .galleryAdd:
            return "gallery add picker for block"
        case .galleryReplace(let ix):
            return "gallery replace picker ix=\(ix)"
        case .none:
            return "no picker, no page"
        }
    }

    static func pollExpect(
        _ ctx: UITestRunContext,
        ed: EditorModel,
        block: BlockState,
        expect: Expect,
        done: @escaping (Bool, String) -> Void
    ) {
        switch expect {
        case .page:
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("image.view") != nil
            } done: { ok in
                done(ok, ok ? "present" : "absent")
            }
        case .replacePicker:
            ctx.poll(timeoutMs: 5000) {
                ed.showReplacePicker
                    && ed.replaceImageBlockId
                        == block.id
            } done: { ok in
                done(ok,
                     "show=\(ed.showReplacePicker) "
                     + "target="
                     + (ed.replaceImageBlockId
                        ?? "nil"))
            }
        case .galleryAdd:
            ctx.poll(timeoutMs: 5000) {
                ed.showGalleryAddPicker
                    && ed.galleryPickBlockId
                        == block.id
            } done: { ok in
                done(ok,
                     "show=\(ed.showGalleryAddPicker) "
                     + "target="
                     + (ed.galleryPickBlockId
                        ?? "nil"))
            }
        case .galleryReplace(let ix):
            ctx.poll(timeoutMs: 5000) {
                ed.showGalleryReplacePicker
                    && ed.galleryPickBlockId
                        == block.id
                    && ed.galleryReplaceIndex == ix
            } done: { ok in
                done(ok,
                     "show="
                     + "\(ed.showGalleryReplacePicker) "
                     + "ix="
                     + (ed.galleryReplaceIndex
                        .map(String.init) ?? "nil"))
            }
        case .none:
            // 惰性腿：给分流一个充分窗口后读全旗
            // 与呈面——任一动作为红。
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.8) {
                let clean = !ed.showReplacePicker
                    && !ed.showGalleryAddPicker
                    && !ed.showGalleryReplacePicker
                    && ed.imageTarget == nil
                    && ctx.surface("image.view")
                        == nil
                done(clean,
                     clean ? "inert"
                        : "acted: imgTarget="
                          + "\(ed.imageTarget != nil)")
            }
        }
    }

    /// 图片页腿收尾：经 image.view 注册面 close
    /// 同体关页（与 ImagePage 景同路），等在席
    /// 注销。
    static func closePage(
        _ ctx: UITestRunContext,
        done: @escaping (Bool) -> Void
    ) {
        guard let page = ctx.surface("image.view")
        else {
            done(false)
            return
        }
        page.actions["close"]?(nil)
        ctx.poll(timeoutMs: 5000) {
            ctx.surface("image.view") == nil
        } done: { ok in done(ok) }
    }
}
#endif

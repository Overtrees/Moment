// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 图片/画廊场景族与几何探针 ──
// 自 MomentBridgeUITest.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。

import Foundation
import SwiftUI
import UIKit

// ── EDT-60 图片块在席塞图（fix_image_card_load）：
// image_block_seated_load ──
// 斜杠建空图片块（闩锁旧形态在此把 failed 打
// 死）→ 程序化走 replaceImage 塞夹具图 → 全程
// 不重进备忘、断言键控重载当场出图（IMG reload
// 行 + 注册面 tone）；末步完整性抽样：同篇
// gallery 存量三图 tone 各归其项、不串件。图
// 面以 fid/块 id 为 instance 注册，ctx.state
// 只寻 instance "-"，故场景经注册表直读（既
// 有面限制，见 fix 报告）。

enum UITestScenarioImageSeated {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func faceState(
        _ id: String, _ instance: String,
        _ key: String) -> String? {
        UITestRegistry.shared.entry(
            id: id, instance: instance)?
            .state[key]?()
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            slashBuildStep(),
            seatImageStep(),
            integrityStep(),
            UITestShared.closeStep(),
        ]
    }

    static func slashBuildStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "slash builds empty image block") {
            ctx, done in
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
                out.note = "fixture block missing"
                done(out)
                return
            }
            ctx.store["imageBlockId"] = pid
            UITestShared.feedBlockText(
                ed, block, "/")
            ctx.waitDiag(
                pattern: "SLASH open",
                timeoutMs: 5000) { lines in
                out.assertions.append(a(
                    "slash_open_logged",
                    !lines.isEmpty,
                    "SLASH open x1",
                    lines.first?.text ?? "none"))
                UITestShared.feedBlockText(
                    ed, block, "/tp")
                ctx.waitState(
                    surface: "editor.slashPanel",
                    key: "selAct",
                    equals: "image",
                    timeoutMs: 5000) { ok, _ in
                    out.assertions.append(a(
                        "image_cmd_selected", ok,
                        "image",
                        ctx.state(
                            "editor.slashPanel",
                            "selAct") ?? "none"))
                    ctx.surface("editor.slashPanel")?
                        .actions["applySelected"]?(nil)
                    ctx.poll(timeoutMs: 5000) {
                        guard let b = ed.blocks.first(
                            where: { $0.id == pid })
                        else { return false }
                        return b.type == "image"
                            && b.fileId == nil
                            && b.imageURL == nil
                    } done: { okConv in
                        let b = ed.blocks.first(
                            where: { $0.id == pid })
                        out.assertions.append(a(
                            "block_now_empty_image",
                            okConv, "image/nil",
                            "\(b?.type ?? "none")/"
                            + "\(b?.fileId ?? "nil")"))
                        ctx.poll(timeoutMs: 5000) {
                            faceState(
                                "image.block", pid,
                                "hasImage") == "false"
                        } done: { okFace in
                            out.assertions.append(a(
                                "block_face_no_image",
                                okFace, "false",
                                faceState(
                                    "image.block", pid,
                                    "hasImage")
                                    ?? "none"))
                            out.ok = out.assertions
                                .allSatisfy { $0.pass }
                            done(out)
                        }
                    }
                }
            }
        }
    }

    static func seatImageStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "replaceImage seats photo") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let bid = ctx.store[
                    "imageBlockId"] as? String
            else {
                out.ok = false
                out.note = "no seated editor/block"
                done(out)
                return
            }
            let fid = "att-" + UUID().uuidString
                .prefix(12).lowercased()
            let put = UITestFixtureTemplate
                .solidPNG(255, 0, 255).map {
                    ctx.library.putAttachment(
                        fid, $0, name: "uitest.png")
                } ?? false
            out.assertions.append(a(
                "fixture_png_put", put,
                "true", "\(put)"))
            guard put else {
                out.ok = false
                done(out)
                return
            }
            ed.replaceImageBlockId = bid
            ed.replaceImage(fileId: fid)
            ctx.waitDiag(
                pattern: "IMG reload fid=\(fid)",
                timeoutMs: 5000) { lines in
                out.assertions.append(a(
                    "reload_logged", !lines.isEmpty,
                    "IMG reload fid=\(fid)",
                    lines.first?.text ?? "none"))
                ctx.poll(timeoutMs: 5000) {
                    faceState("image.block", bid,
                              "hasImage") == "true"
                        && faceState("image.block",
                                     bid, "tone")
                            == "ff00ff"
                        && faceState("image.block",
                                     bid, "failed")
                            == "false"
                } done: { okImg in
                    out.assertions.append(a(
                        "image_shows_in_place", okImg,
                        "true/ff00ff/false",
                        "\(faceState("image.block", bid, "hasImage") ?? "none")/"
                        + "\(faceState("image.block", bid, "tone") ?? "none")/"
                        + "\(faceState("image.block", bid, "failed") ?? "none")"))
                    // 不重进：编辑器仍在席同篇（全
                    // 程未 close/open，结构即证）。
                    let still = UITestShared
                        .seatedEditor(ctx)
                    out.assertions.append(a(
                        "editor_still_seated",
                        still != nil,
                        "seated \(ctx.fixtureId)",
                        still != nil
                            ? "seated" : "none"))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    static func integrityStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "stock attachments unmixed") {
            ctx, done in
            var out = UITestStepOutcome()
            let fids = UITestFixtureTemplate
                .mediaFids
            let tones = UITestFixtureTemplate
                .mediaTones
            ctx.poll(timeoutMs: 5000) {
                zip(fids, tones).allSatisfy {
                    fid, tone in
                    faceState("image.item", fid,
                              "hasImage") == "true"
                        && faceState("image.item",
                                     fid, "tone")
                            == tone
                }
            } done: { ok in
                let actual = fids.map {
                    faceState("image.item", $0,
                              "tone") ?? "none"
                }.joined(separator: "/")
                out.assertions.append(a(
                    "stock_tones_intact", ok,
                    tones.joined(separator: "/"),
                    actual))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

// ── EDT-61 gallery 图随项（fix_image_card_load）：
// gallery_items_follow ──
// 基线三瓦 tone 各归其项 → 删首项后模型余
// [gb, gc] 且注册面无红图残留（图随位则 gb
// 面呈红、判红）→ 换首项为黄图后新图当场出、
// 末项 tone 不变（存量不串件）。

enum UITestScenarioGalleryFollow {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func faceState(
        _ id: String, _ instance: String,
        _ key: String) -> String? {
        UITestRegistry.shared.entry(
            id: id, instance: instance)?
            .state[key]?()
    }

    static func galleryId(
        _ ctx: UITestRunContext) -> String? {
        (ctx.store["blockIdByType"]
            as? [String: String])?["gallery"]
    }

    static func itemsFids(
        _ ed: EditorModel, _ gid: String)
        -> [String] {
        guard let b = ed.blocks.first(
                where: { $0.id == gid }),
              let items = (b.node["attrs"]
                as? [String: Any])?["items"]
                as? [[String: Any]]
        else { return [] }
        return items.map {
            $0["fileId"] as? String ?? ""
        }
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            baselineStep(),
            removeStep(),
            followStep(),
            replaceStep(),
            UITestShared.closeStep(),
        ]
    }

    static func baselineStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "gallery baseline tones") {
            ctx, done in
            var out = UITestStepOutcome()
            let fids = UITestFixtureTemplate
                .mediaFids
            let tones = UITestFixtureTemplate
                .mediaTones
            ctx.poll(timeoutMs: 5000) {
                zip(fids, tones).allSatisfy {
                    fid, tone in
                    faceState("image.item", fid,
                              "hasImage") == "true"
                        && faceState("image.item",
                                     fid, "tone")
                            == tone
                }
            } done: { ok in
                let actual = fids.map {
                    faceState("image.item", $0,
                              "tone") ?? "none"
                }.joined(separator: "/")
                out.assertions.append(a(
                    "baseline_tones", ok,
                    tones.joined(separator: "/"),
                    actual))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    static func removeStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "remove first gallery item") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let gid = galleryId(ctx)
            else {
                out.ok = false
                out.note = "no seated editor/gallery"
                done(out)
                return
            }
            ed.applyGalleryRemove(
                blockId: gid, index: 0)
            let left = itemsFids(ed, gid)
            let want = Array(UITestFixtureTemplate
                .mediaFids.dropFirst())
            out.assertions.append(a(
                "model_items_after_remove",
                left == want,
                want.joined(separator: "/"),
                left.joined(separator: "/")))
            out.ok = out.assertions
                .allSatisfy { $0.pass }
            done(out)
        }
    }

    static func followStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "tiles follow items") {
            ctx, done in
            var out = UITestStepOutcome()
            let gb = UITestFixtureTemplate
                .mediaFids[1]
            let gc = UITestFixtureTemplate
                .mediaFids[2]
            ctx.poll(timeoutMs: 5000) {
                let gbOk = faceState(
                    "image.item", gb, "tone")
                    == "00ff00"
                let gcOk = faceState(
                    "image.item", gc, "tone")
                    == "0000ff"
                // 红残留扫描只认画廊瓦实例
                // （裸 fid 键集）：image.item
                // 键空间已按地标域分键（fix_
                // bridge_verify_followups），
                // 封面/链接/附件面实例带域前
                // 缀、不入瓦面判读——封面派生
                // 随项变色是首页自身语义。
                let redLeft = UITestRegistry
                    .shared.all()
                    .filter {
                        $0.id == "image.item"
                            && UITestFixtureTemplate
                                .mediaFids.contains(
                                    $0.instance)
                    }
                    .contains {
                        $0.state["tone"]?()
                            == "ff0000"
                    }
                return gbOk && gcOk && !redLeft
            } done: { ok in
                out.assertions.append(a(
                    "tiles_follow_items", ok,
                    "gb=00ff00/gc=0000ff/no-red",
                    "gb=\(faceState("image.item", gb, "tone") ?? "none")"
                    + "/gc=\(faceState("image.item", gc, "tone") ?? "none")"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    static func replaceStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "replace tile loads new") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let gid = galleryId(ctx)
            else {
                out.ok = false
                out.note = "no seated editor/gallery"
                done(out)
                return
            }
            let gd = "att-uitest-gd"
            let gc = UITestFixtureTemplate
                .mediaFids[2]
            let put = UITestFixtureTemplate
                .solidPNG(255, 255, 0).map {
                    ctx.library.putAttachment(
                        gd, $0, name: gd + ".png")
                } ?? false
            out.assertions.append(a(
                "fixture_png_put", put,
                "true", "\(put)"))
            guard put else {
                out.ok = false
                done(out)
                return
            }
            ed.applyGalleryReplace(
                blockId: gid, index: 0, fileId: gd)
            ctx.poll(timeoutMs: 5000) {
                faceState("image.item", gd,
                          "hasImage") == "true"
                    && faceState("image.item", gd,
                                 "tone") == "ffff00"
                    && faceState("image.item", gc,
                                 "tone") == "0000ff"
            } done: { ok in
                out.assertions.append(a(
                    "replaced_tile_shows_new", ok,
                    "gd=ffff00/gc=0000ff",
                    "gd=\(faceState("image.item", gd, "tone") ?? "none")"
                    + "/gc=\(faceState("image.item", gc, "tone") ?? "none")"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

#endif

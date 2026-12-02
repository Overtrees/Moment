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

// ── EDT-63 gallery 有图态追加（fix_native_
// gallery_batch，审计 audit_native_gallery_add
// §4）：gallery_add_append ──
// .media 夹具三项先摘至 1 项立基线 → 经选图
// sheet 消费同路（Library.putAttachment 正式
// 写面 + EditorModel.applyGalleryAdd 本体，与
// CardEditSheets 回调逐式同路、绕 PHPicker 系
// 统面）追加 2 项 → 模型序 [ga, gx, gy]（尾附
// 语义、非插入/替换）→ 新瓦当场出图且存量
// tone 不变 → 落盘回读（notesGet）同序 → 关
// 编重进仍在。夹具自洁走驱动快照复原（同
// EDT-60/61 口径，附件字节只摘引用不另清）。
// 块数不变式（fix_gallery_skeleton_spawn 扩）：
// 摘/加/落盘/重进四点全文档块清单（id:type
// 序）逐值对账——加图只许改目标块 items，
// 块清单恒等；任一新块（含空 gallery）混入
// 即红。此景旧版只断言目标块 items，块总数
// 不在断言面内，用户实报的「加图后下方多出
// 空画廊」形态在景内不可见，扩面于此。

enum UITestScenarioGalleryAddAppend {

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

    /// 落盘回读（notesGet 正式读面）：夹具篇
    /// gallery 块的落盘项序（blockDict 原子块
    /// items 直出 fileId）。
    static func persistedFids(
        _ ctx: UITestRunContext, _ gid: String)
        -> [String] {
        switch BridgeReadTools.notesGet(
            ["id": ctx.fixtureId],
            library: ctx.library) {
        case .success(let p):
            let blocks = p["blocks"]
                as? [[String: Any]] ?? []
            guard let b = blocks.first(where: {
                ($0["id"] as? String) == gid
            }), let items = b["items"]
                as? [[String: Any]]
            else { return [] }
            return items.map {
                $0["fileId"] as? String ?? ""
            }
        case .failure:
            return []
        }
    }

    /// 全文档块清单（模型面，id:type 序）：
    /// 块数不变式的对账基线与逐点读数同式。
    static func blockList(
        _ ed: EditorModel) -> [String] {
        ed.blocks.map { "\($0.id):\($0.type)" }
    }

    /// 全文档块清单（落盘面，notesGet 正式读
    /// 面）：id:type 序，与模型面同式对账。
    static func persistedBlockList(
        _ ctx: UITestRunContext) -> [String] {
        switch BridgeReadTools.notesGet(
            ["id": ctx.fixtureId],
            library: ctx.library) {
        case .success(let p):
            let blocks = p["blocks"]
                as? [[String: Any]] ?? []
            return blocks.map {
                "\(($0["id"] as? String) ?? "?")"
                + ":\(($0["type"] as? String) ?? "?")"
            }
        case .failure:
            return []
        }
    }

    static let newFids = ["att-uitest-gx",
                          "att-uitest-gy"]
    static let newColors: [(Int, Int, Int)] = [
        (255, 0, 255), (0, 255, 255),
    ]
    static let newTones = ["ff00ff", "00ffff"]

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            trimStep(),
            appendStep(),
            tilesStep(),
            persistStep(),
            UITestShared.closeStep(),
            UITestShared.openStep(),
            reenterStep(),
            UITestShared.closeStep(),
        ]
    }

    static func trimStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "trim gallery to one item") {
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
            // 块清单基线在摘项前立（摘/加同为
            // items 面变更、不许动块清单）。
            let base = blockList(ed)
            ctx.store["gaBlockList"] = base
            ed.applyGalleryRemove(
                blockId: gid, index: 2)
            ed.applyGalleryRemove(
                blockId: gid, index: 1)
            let left = itemsFids(ed, gid)
            let want = [UITestFixtureTemplate
                .mediaFids[0]]
            out.assertions.append(a(
                "trimmed_to_one",
                left == want,
                want.joined(separator: "/"),
                left.joined(separator: "/")))
            let afterTrim = blockList(ed)
            out.assertions.append(a(
                "block_list_unchanged_after_trim",
                afterTrim == base,
                base.joined(separator: "/"),
                afterTrim.joined(separator: "/")))
            out.ok = out.assertions
                .allSatisfy { $0.pass }
            done(out)
        }
    }

    static func appendStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "append two via sheet path") {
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
            // sheet 消费同路：逐张 putAttachment
            // 正式写面 → applyGalleryAdd 本体
            // （CardEditSheets 回调同式）。
            var fids: [String] = []
            var putAll = true
            for (fid, rgb) in zip(newFids,
                                  newColors) {
                let ok = UITestFixtureTemplate
                    .solidPNG(rgb.0, rgb.1, rgb.2)
                    .map {
                        ctx.library.putAttachment(
                            fid, $0,
                            name: fid + ".png")
                    } ?? false
                if ok { fids.append(fid) }
                else { putAll = false }
            }
            out.assertions.append(a(
                "fixture_pngs_put", putAll,
                "true", "\(putAll)"))
            guard putAll else {
                out.ok = false
                done(out)
                return
            }
            ed.applyGalleryAdd(blockId: gid,
                               fileIds: fids)
            let now = itemsFids(ed, gid)
            let want = [UITestFixtureTemplate
                .mediaFids[0]] + newFids
            out.assertions.append(a(
                "items_1_to_3_appended",
                now == want,
                want.joined(separator: "/"),
                now.joined(separator: "/")))
            let base = ctx.store["gaBlockList"]
                as? [String] ?? []
            let afterAdd = blockList(ed)
            out.assertions.append(a(
                "block_list_unchanged_after_add",
                afterAdd == base,
                base.joined(separator: "/"),
                afterAdd.joined(separator: "/")))
            ctx.waitDiag(
                pattern: "EDIT gallery add "
                    + "\(gid) +2",
                timeoutMs: 5000) { lines in
                out.assertions.append(a(
                    "add_diag_logged",
                    !lines.isEmpty,
                    "EDIT gallery add +2 x1",
                    lines.first?.text ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    static func tilesStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "appended tiles render") {
            ctx, done in
            var out = UITestStepOutcome()
            let ga = UITestFixtureTemplate
                .mediaFids[0]
            ctx.poll(timeoutMs: 5000) {
                let stockOk = faceState(
                    "image.item", ga, "tone")
                    == "ff0000"
                let newOk = zip(newFids, newTones)
                    .allSatisfy { fid, tone in
                        faceState("image.item",
                                  fid, "hasImage")
                            == "true"
                            && faceState(
                                "image.item", fid,
                                "tone") == tone
                    }
                return stockOk && newOk
            } done: { ok in
                // actual 分层复合读数（fix_
                // bridge_verify_followups）：
                // 条目缺失/未出图/失败/tone
                // 逐瓦分开回报——旧形态只回
                // tone 一值，条目缺失与未载
                // 同印 none、断层不可定位。
                let actual = ([ga] + newFids).map {
                    fid -> String in
                    guard let e = UITestRegistry
                        .shared.entry(
                            id: "image.item",
                            instance: fid)
                    else { return "missing" }
                    let hi = e.state["hasImage"]?()
                        ?? "?"
                    let fl = e.state["failed"]?()
                        ?? "?"
                    let tn = e.state["tone"]?()
                        ?? "?"
                    return "img=\(hi)/fail=\(fl)"
                        + "/tone=\(tn)"
                }.joined(separator: " | ")
                out.assertions.append(a(
                    "appended_tiles_render", ok,
                    "ff0000/ff00ff/00ffff",
                    actual))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    static func persistStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "append persisted") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let gid = galleryId(ctx) else {
                out.ok = false
                out.note = "no gallery id"
                done(out)
                return
            }
            let want = [UITestFixtureTemplate
                .mediaFids[0]] + newFids
            ctx.poll(timeoutMs: 5000) {
                persistedFids(ctx, gid) == want
            } done: { ok in
                out.assertions.append(a(
                    "persisted_items", ok,
                    want.joined(separator: "/"),
                    persistedFids(ctx, gid)
                        .joined(separator: "/")))
                // 落盘块清单与基线逐值对账（与
                // items 同一次落盘写、items 已达
                // 即清单同批落定）。
                let base = ctx.store["gaBlockList"]
                    as? [String] ?? []
                let persisted = persistedBlockList(ctx)
                out.assertions.append(a(
                    "persisted_block_list_unchanged",
                    persisted == base,
                    base.joined(separator: "/"),
                    persisted.joined(separator: "/")))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    static func reenterStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "reenter items intact") {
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
            let now = itemsFids(ed, gid)
            let want = [UITestFixtureTemplate
                .mediaFids[0]] + newFids
            out.assertions.append(a(
                "reenter_items",
                now == want,
                want.joined(separator: "/"),
                now.joined(separator: "/")))
            let base = ctx.store["gaBlockList"]
                as? [String] ?? []
            let afterReenter = blockList(ed)
            out.assertions.append(a(
                "block_list_unchanged_after_reenter",
                afterReenter == base,
                base.joined(separator: "/"),
                afterReenter.joined(separator: "/")))
            out.ok = out.assertions
                .allSatisfy { $0.pass }
            done(out)
        }
    }
}

// ── 几何探针（U2 五件 + U5 P4 + 标题几何，矩阵 §6.1/§6.4）──
// uitest_measure 的实装：探针只出数 + 落定标，
// 判读（期望式/阈值）在场景与调用方。量测一律
// 走 BlockState/注册面的既有量测通道，不新开
// 第二套读数路径。
//
// 几何前提账（逐项，落码与断言同读）：
// ① 坐标系：编辑器内帧恒 editorScroll 命名空间
//   （BlockState frameMinX/frameMinY/rowW/height
//   与 face 四值同系）；首页行帧恒 window 坐标
//   （home.row frameInWindow = 行 GeometryReader
//   的 .global 帧）。两系不混算，payload 逐探针
//   标 coords。
// ② 落定口径：探针内两读——首读后泵主 runloop
//   0.15s 复读，全部数值字段两读差 ≤0.5pt 才标
//   settled=true；动画中的帧不作落定数（标
//   settled=false 只出数）。动画过程断言不用探
//   针（帧数口径是 Web 侧手段，原生无等价面）。
// ③ 正文列基准（P1）：在席编辑器内最宽行派生
//   ——文本行恒满列宽、卡面恒内缩或等宽，故最宽
//   行的左右缘即正文列左右缘；无任何已量测行时
//   回 surface_missing，不以视口宽充数。
// ④ 面帧判读：faceRadius 哨兵 −2（未回报）/
//   faceW == 0 时探针回 surface_missing；−1 =
//   面在子视图（image/gallery），帧值仍为行内
//   分支实测（卡槽 = 行盒全宽，2026-11-28 卡
//   内几何改判后 image/gallery 36 内缩退役），
//   半径无行级单值。
// ⑤ lift 框（P2）：渲染本体 = 面经 LiftFrame 以
//   .padding(−Radius.liftInset) 外扩 + 按面尺寸
//   liftScale 缩放；探针回的 liftFrame 是未缩放
//   派生帧（标 derived），主判读 = 面相对行盒的
//   四边内缩量（实测）与每边间隙期望 4 的关系。

enum UITestProbes {

    static let ids = [
        "card_alignment", "lift_gaps",
        "menu_panel", "slash_panel",
        "radius_derivation", "home_geometry",
        "title_geometry", "statusbar_appearance",
        "statusbar_band",
    ]

    static func run(
        _ probe: String, args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        switch probe {
        case "card_alignment":
            return twoRead { cardAlignment(args) }
        case "lift_gaps":
            return twoRead { liftGaps(args) }
        case "menu_panel":
            return twoRead { menuPanel() }
        case "slash_panel":
            return twoRead { slashPanel() }
        case "radius_derivation":
            return twoRead { radiusDerivation() }
        case "home_geometry":
            return twoRead { homeGeometry() }
        case "title_geometry":
            return twoRead { titleGeometry() }
        case "statusbar_appearance":
            return statusbarAppearance()
        case "statusbar_band":
            return twoRead { statusbarBand() }
        default:
            return .failure(.invalidParams(
                "unknown probe: \(probe)"))
        }
    }

    // ── 落定两读 ──

    /// 首读 → 泵主 runloop 0.15s → 复读；复读值
    /// 为 payload，两读数值差 ≤0.5 标 settled。
    /// 失败结果不泵（错误即时回）。
    private static func twoRead(
        _ build: () -> Result<[String: Any],
                              BridgeToolError>
    ) -> Result<[String: Any], BridgeToolError> {
        let first = build()
        guard case .success(let a) = first else {
            return first
        }
        RunLoop.current.run(
            until: Date().addingTimeInterval(0.15))
        switch build() {
        case .failure(let e):
            return .failure(e)
        case .success(var b):
            b["settled"] = numericallyClose(a, b)
            return .success(b)
        }
    }

    /// 递归数值比对：字典内全部 NSNumber 字段两
    /// 读差 ≤0.5（字符串/布尔不参与落定判）。
    private static func numericallyClose(
        _ a: Any, _ b: Any) -> Bool {
        if let x = a as? NSNumber,
           let y = b as? NSNumber {
            return abs(x.doubleValue - y.doubleValue)
                <= 0.5
        }
        if let x = a as? [String: Any],
           let y = b as? [String: Any] {
            for (k, v) in x {
                guard let w = y[k],
                      numericallyClose(v, w) else {
                    return false
                }
            }
            return true
        }
        if let x = a as? [Any], let y = b as? [Any] {
            guard x.count == y.count else {
                return false
            }
            return zip(x, y).allSatisfy {
                numericallyClose($0, $1)
            }
        }
        return true
    }

    // ── 共用读数 ──

    private static func missing(
        _ what: String) -> BridgeToolError {
        BridgeToolError(
            code: "surface_missing",
            message: what)
    }

    private static func seatedEditor()
        -> EditorModel? {
        EditorSeatRegistry.shared.currentEditor
    }

    private static func block(
        _ ed: EditorModel, _ args: [String: Any]
    ) -> Result<BlockState, BridgeToolError> {
        guard let bid = args["blockId"] as? String,
              !bid.isEmpty else {
            return .failure(.invalidParams(
                "blockId required"))
        }
        guard let b = ed.blocks.first(
            where: { $0.id == bid }) else {
            return .failure(missing(
                "block not in seated editor: "
                + bid))
        }
        return .success(b)
    }

    private static func frameDict(
        minX: CGFloat, minY: CGFloat,
        w: CGFloat, h: CGFloat) -> [String: Any] {
        [
            "minX": Double(minX),
            "minY": Double(minY),
            "w": Double(w),
            "h": Double(h),
            "maxX": Double(minX + w),
            "maxY": Double(minY + h),
        ]
    }

    private static func rowFrame(
        _ b: BlockState) -> [String: Any] {
        frameDict(minX: b.frameMinX,
                  minY: b.frameMinY,
                  w: b.rowW, h: b.height)
    }

    /// 卡面帧：未回报（faceW == 0 或半径哨兵
    /// −2）回 nil，消费方据此转 surface_missing。
    private static func faceFrame(
        _ b: BlockState) -> [String: Any]? {
        guard b.faceW > 0, b.faceRadius != -2
        else { return nil }
        return frameDict(minX: b.faceMinX,
                         minY: b.faceMinY,
                         w: b.faceW, h: b.faceH)
    }

    // ── SB statusbar_appearance /
    // statusbar_band（fix_statusbar_appearance_
    // toggle）──
    // 状态栏两格：appearance 格编程翻转窗口外
    // 观覆盖（不滚动、不调任何引擎入口），量测
    // 引擎现答翻转的延迟与 Diag 外观翻转行——
    // 零滚动由构造保证（探针从不调 input-
    // Changed/滚动入口），旧形态下带内容面永
    // 不翻转（延迟 = ∞）即红；band 格对 key
    // window 图层直采带区条带，回采样实色/亮
    // 度/采样口径决议与引擎现答——文本类深色
    // 面（日志视窗）误判的仲裁仪器。

    /// key window（镜像根面读取法：已连接场
    /// 景的窗口集中取 isKeyWindow 优先）。
    private static func keyWindow() -> UIWindow? {
        let windows = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
        return windows.first(where: { $0.isKeyWindow })
            ?? windows.first
    }

    private static func statusbarAppearance()
        -> Result<[String: Any], BridgeToolError> {
        let engine = StatusBarEngine.shared
        guard let win = keyWindow() else {
            return .failure(missing(
                "key window unavailable"))
        }
        let original = win.overrideUserInterfaceStyle
        let first = engine.currentStyle
        func statusbarLines() -> [String] {
            DiagLog.shared.today.filter {
                $0.text.contains("STATUSBAR")
            }.map { $0.text }
        }
        func pump(until deadline: TimeInterval,
                  cond: () -> Bool) {
            let end = Date().addingTimeInterval(deadline)
            while Date() < end {
                if cond() { return }
                RunLoop.current.run(
                    until: Date()
                        .addingTimeInterval(0.02))
            }
        }
        func styleLabel(
            _ s: UIUserInterfaceStyle) -> String {
            switch s {
            case .dark: return "dark"
            case .light: return "light"
            default: return "unspecified"
            }
        }
        // 两相：按有效 trait 翻到对侧 → 量测翻
        // 转；恢复原覆盖 → 再量测。翻转判据 =
        // 引擎现答变化（内容决定目标值，探针不
        // 预设目标风格）。
        let effective = win.traitCollection
            .userInterfaceStyle
        var phases: [[String: Any]] = []
        for target in [
            effective == .dark
                ? UIUserInterfaceStyle.light : .dark,
            original,
        ] {
            let before = engine.currentStyle
            let linesBefore = statusbarLines().count
            let t0 = Date()
            win.overrideUserInterfaceStyle = target
            pump(until: 1.0) {
                engine.currentStyle != before
            }
            let latencyMs = Int(Date()
                .timeIntervalSince(t0) * 1000)
            let flipLines = statusbarLines()
                .dropFirst(linesBefore).filter {
                    $0.contains("STATUSBAR flip")
                        && $0.contains(
                            "trigger=appearance")
                }
            phases.append([
                "target": styleLabel(target),
                "from": StatusBarEngine.name(before),
                "to": StatusBarEngine.name(
                    engine.currentStyle),
                "flipped": engine.currentStyle != before,
                "latencyMs": latencyMs,
                "withinBound": engine.currentStyle
                    != before && latencyMs <= 500,
                "appearanceFlipLines": flipLines.count,
            ])
        }
        win.overrideUserInterfaceStyle = original
        pump(until: 0.3) { false }
        let lines = statusbarLines()
        return .success([
            "firstStyle": StatusBarEngine.name(first),
            "restoredStyle": StatusBarEngine.name(
                engine.currentStyle),
            "boundMs": 500,
            "phases": phases,
            "lastLine": lines.last ?? "",
        ])
    }

    private static func statusbarBand()
        -> Result<[String: Any], BridgeToolError> {
        guard let win = keyWindow() else {
            return .failure(missing(
                "key window unavailable"))
        }
        let bandH = win.windowScene?
            .statusBarManager?.statusBarFrame.height
            ?? 0
        let outcome = StatusBarPixel.bandStrip(
            layer: win.layer, bandH: bandH)
        var out: [String: Any] = [
            "bandH": Double(bandH),
            "engineStyle": StatusBarEngine.name(
                StatusBarEngine.shared.currentStyle),
        ]
        switch outcome {
        case .measured(let color):
            var r: CGFloat = 0, g: CGFloat = 0
            var b: CGFloat = 0, a: CGFloat = 0
            color.getRed(&r, green: &g, blue: &b,
                         alpha: &a)
            out["outcome"] = "measured"
            out["rgb"] = [
                "r": Double(r), "g": Double(g),
                "b": Double(b),
            ]
            // 覆盖语义已折进 outcome 本身（覆盖
            // < 半幅回 .notCovered，见 bandStrip
            // 口径），无独立 covered 读数。
            if let lum = StatusBarEngine
                .luminance(of: color) {
                out["lum"] = lum
                out["sampleStyle"] = lum
                    > StatusBarParams
                        .luminanceThreshold
                    ? "dark" : "light"
            }
        case .notReady:
            out["outcome"] = "notReady"
        case .notCovered:
            out["outcome"] = "notCovered"
        case .failed(let reason):
            out["outcome"] = "failed:\(reason.rawValue)"
        }
        let lines = DiagLog.shared.today.filter {
            $0.text.contains("STATUSBAR")
        }
        out["lastLine"] = lines.last?.text ?? ""
        return .success(out)
    }

    // ── P5 title_geometry（fix_title_center_
    // short_text）──
    // 标题胶囊几何：胶囊帧走注册面 frameIn-
    // Window（窗口坐标），字段帧/字形块两缘/
    // 插入点走 editor.titleCapsule 的 title-
    // Geometry 状态键（源 TitleFieldControl
    // 对设备布局的真读：convert + caretRect）。
    // 偏差以胶囊中心为原点逐项出数，判读在场
    // 景与调用方。截断态呈现者是覆盖层、字段
    // 字形读数不代表呈现——payload 以
    // truncated 标注，字形偏差仅 truncated=
    // false 时有判读义；空标题（占位呈现）字
    // 形块无文本输入面可量，回 caretDev 与字
    // 段帧偏差（占位墨迹的居中由帧 + 段落样
    // 式 T24-11 合成判读）。空标题时另透
    // placeholderL/R（读源 p=：占位字形块
    // 两缘派生，fix_title_caret_start）：
    // 占位格据此以块起始缘为参照判读插入
    // 点落点（系统原行为 = 开头位）；caretDev
    // 只作读数保留、场景不再以之判占位格
    // （以胶囊中心量光标的旧量法已随用户
    // 裁定退役）。非空时另透
    // selectionCaretX（当前选区起点插入点
    // 的窗口 x，fix_title_caret_center）：
    // 短编辑格据此单独判读真字 caret 是否
    // 骑在字形块上（块外即环外回潮）。

    private static func titleGeometry()
        -> Result<[String: Any], BridgeToolError> {
        guard let cap = UITestRegistry.shared
            .entry(id: "editor.titleCapsule",
                   instance: "-") else {
            return .failure(missing(
                "editor.titleCapsule not "
                + "registered"))
        }
        guard let frame = cap.frameInWindow()
        else {
            return .failure(missing(
                "editor.titleCapsule frame "
                + "unavailable"))
        }
        guard let raw = cap.state[
            "titleGeometry"]?(), !raw.isEmpty
        else {
            return .failure(missing(
                "title field geometry "
                + "unavailable"))
        }
        var fieldX: Double?
        var fieldW: Double?
        var glyphL: Double?
        var glyphR: Double?
        var caretX: Double?
        var selectionCaretX: Double?
        var placeholderL: Double?
        var placeholderR: Double?
        var fieldFontSize: Double?
        var placeholderFontSize: Double?
        var textRectX: Double?
        var textRectW: Double?
        for part in raw.split(separator: ";") {
            let kv = part.split(
                separator: "=", maxSplits: 1)
            guard kv.count == 2 else { continue }
            let vals = kv[1]
                .split(separator: ",")
                .map { Double(String($0)) }
            switch kv[0] {
            case "f":
                if vals.count == 2 {
                    fieldX = vals[0]
                    fieldW = vals[1]
                }
            case "g":
                if vals.count == 2 {
                    glyphL = vals[0]
                    glyphR = vals[1]
                }
            case "c":
                if vals.count == 1 {
                    caretX = vals[0]
                }
            case "s":
                if vals.count == 1 {
                    selectionCaretX = vals[0]
                }
            case "p":
                if vals.count == 2 {
                    placeholderL = vals[0]
                    placeholderR = vals[1]
                }
            case "pf":
                if vals.count == 1 {
                    fieldFontSize = vals[0]
                }
            case "ph":
                if vals.count == 1 {
                    placeholderFontSize = vals[0]
                }
            case "t":
                if vals.count == 2 {
                    textRectX = vals[0]
                    textRectW = vals[1]
                }
            default:
                break
            }
        }
        guard let fx = fieldX, let fw = fieldW
        else {
            return .failure(missing(
                "title field frame unparsable: "
                + raw))
        }
        let capCX = Double(
            frame.minX + frame.width / 2)
        var payload: [String: Any] = [
            "coords": "window",
            "capsule": frameDict(
                minX: frame.minX,
                minY: frame.minY,
                w: frame.width,
                h: frame.height),
            "capsuleCenterX": capCX,
            "rowX": Double(frame.minX) + 20,
            "rowW": Double(frame.width) - 40,
            "fieldX": fx,
            "fieldW": fw,
            "fieldCenterDev":
                abs(fx + fw / 2 - capCX),
            "truncated":
                (cap.state["truncated"]?()
                    ?? "") == "true",
            "focused":
                (cap.state["focused"]?()
                    ?? "") == "true",
        ]
        if let l = glyphL, let r = glyphR {
            payload["glyphL"] = l
            payload["glyphR"] = r
            payload["glyphW"] = r - l
            payload["glyphCenterDev"] =
                abs((l + r) / 2 - capCX)
        }
        if let cx = caretX {
            payload["caretX"] = cx
            payload["caretDev"] =
                abs(cx - capCX)
        }
        if let sx = selectionCaretX {
            payload["selectionCaretX"] = sx
        }
        if let pl = placeholderL,
           let pr = placeholderR {
            payload["placeholderL"] = pl
            payload["placeholderR"] = pr
            payload["placeholderW"] = pr - pl
        }
        if let v = fieldFontSize {
            payload["fieldFontSize"] = v
        }
        if let v = placeholderFontSize {
            payload["placeholderFontSize"] = v
        }
        if let tx = textRectX, let tw = textRectW {
            payload["textRectX"] = tx
            payload["textRectW"] = tw
            payload["textRectCenterDev"] =
                abs(tx + tw / 2 - capCX)
        }
        return .success(payload)
    }

    // ── P1 card_alignment ──
    // 回行盒帧 + 卡面帧 + 正文列基准 + 两缘差。
    // 判读基线（调用方按块型选期望式）：满宽卡
    // 两差 ≈0（±0.5）；image/gallery 同为 ≈0
    // （2026-11-28 卡内几何改判：36 对称内缩退
    // 役、面 = 行盒全宽，单双栏同口径；旧单栏
    // ≈36 期望式作废）。

    private static func cardAlignment(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let ed = seatedEditor() else {
            return .failure(missing(
                "no editor seated"))
        }
        let b: BlockState
        switch block(ed, args) {
        case .failure(let e): return .failure(e)
        case .success(let v): b = v
        }
        guard let face = faceFrame(b) else {
            return .failure(missing(
                "face channel unreported for "
                + "block \(b.id)"))
        }
        // 正文列基准：在席内最宽行（前提③）。
        guard let widest = ed.blocks
            .filter({ $0.rowW > 0 })
            .max(by: { $0.rowW < $1.rowW }) else {
            return .failure(missing(
                "no measured row in seated "
                + "editor"))
        }
        let colMinX = Double(widest.frameMinX)
        let colMaxX = Double(
            widest.frameMinX + widest.rowW)
        let faceMinX = face["minX"] as? Double
            ?? 0
        let faceMaxX = face["maxX"] as? Double
            ?? 0
        return .success([
            "probe": "card_alignment",
            "coords": "editorScroll",
            "blockId": b.id,
            "type": b.type,
            "row": rowFrame(b),
            "face": face,
            "column": [
                "minX": colMinX, "maxX": colMaxX,
                "w": colMaxX - colMinX,
                "basis": "widest_row",
            ],
            "leftDelta": faceMinX - colMinX,
            "rightDelta": colMaxX - faceMaxX,
            "faceRadius": Double(b.faceRadius),
        ])
    }

    // ── P2 lift_gaps ──
    // 前置：目标块正被拾起（draggingId ==
    // blockId，否则 invalid_params 明示）。回行
    // 盒/卡面实测帧 + 框派生帧（derived）+ 面相
    // 对行盒四边内缩量（实测主判读）+ 面到框四
    // 边间隙（派生恒 = liftInset，附缩放后视觉
    // 间隙期望式供调用方对读）。

    private static func liftGaps(
        _ args: [String: Any]
    ) -> Result<[String: Any], BridgeToolError> {
        guard let ed = seatedEditor() else {
            return .failure(missing(
                "no editor seated"))
        }
        let b: BlockState
        switch block(ed, args) {
        case .failure(let e): return .failure(e)
        case .success(let v): b = v
        }
        guard ed.draggingId == b.id else {
            return .failure(.invalidParams(
                "block not lifted (draggingId="
                + (ed.draggingId ?? "nil") + ")"))
        }
        guard let face = faceFrame(b) else {
            return .failure(missing(
                "face channel unreported for "
                + "block \(b.id)"))
        }
        let inset = Radius.liftInset
        let lift = frameDict(
            minX: b.faceMinX - inset,
            minY: b.faceMinY - inset,
            w: b.faceW + inset * 2,
            h: b.faceH + inset * 2)
        // liftScale 与 BlockRow.liftScale 同式
        // （Web liftScaleFor）：max((dim−8)/dim,
        // 0.9)，量测缺失回退 0.97。
        func liftScale(_ dim: CGFloat) -> CGFloat {
            dim > 0
                ? max((dim - 8) / dim, 0.9) : 0.97
        }
        let sx = liftScale(b.faceW)
        let sy = liftScale(b.faceH)
        return .success([
            "probe": "lift_gaps",
            "coords": "editorScroll",
            "blockId": b.id,
            "type": b.type,
            "dragDy": Double(ed.dragDy),
            "row": rowFrame(b),
            "face": face,
            "liftFrame": lift,
            "liftFrameDerived": true,
            "faceInsets": [
                "left": Double(
                    b.faceMinX - b.frameMinX),
                "right": Double(
                    b.frameMinX + b.rowW
                    - (b.faceMinX + b.faceW)),
                "top": Double(
                    b.faceMinY - b.frameMinY),
                "bottom": Double(
                    b.frameMinY + b.height
                    - (b.faceMinY + b.faceH)),
            ],
            "gaps": [
                "left": Double(inset),
                "right": Double(inset),
                "top": Double(inset),
                "bottom": Double(inset),
            ],
            "liftScaleX": Double(sx),
            "liftScaleY": Double(sy),
            "visualGapX": Double(
                inset + b.faceW * (1 - sx) / 2),
            "visualGapY": Double(
                inset + b.faceH * (1 - sy) / 2),
            "faceRadius": Double(b.faceRadius),
        ])
    }

    // ── P3 menu_panel / slash_panel ──
    // 三值直读注册面：contentH（内容实测）/
    // renderedH（帧实高）/cap（限高公式值）。
    // 面板未开时回 open=false 的成功 payload
    // （前置由调用方经注册面动作或场景打开，
    // 探针不代开）。

    private static func menuPanel()
        -> Result<[String: Any], BridgeToolError> {
        guard let e = UITestRegistry.shared.entry(
            id: "editor.menuPanel", instance: "-")
        else {
            return .failure(missing(
                "editor.menuPanel not registered "
                + "(no editor seated)"))
        }
        let open = e.state["open"]?() == "true"
        guard open else {
            return .success([
                "probe": "menu_panel",
                "open": false,
            ])
        }
        let contentH = Double(
            e.state["contentH"]?() ?? "") ?? 0
        let renderedH = e.frameInWindow()
            .map { Double($0.height) } ?? 0
        var viewH = 0.0
        if let v = UITestRegistry.shared.entry(
            id: "editor.view", instance: "-"),
           let f = v.frameInWindow() {
            viewH = Double(f.height)
        }
        // cap 与注册面 capped 判式同源：
        // max(200, viewH − 67)。
        let cap = max(200, viewH - 67)
        return .success([
            "probe": "menu_panel",
            "open": true,
            "contentH": contentH,
            "renderedH": renderedH,
            "cap": cap,
            "capped": contentH > cap,
        ])
    }

    private static func slashPanel()
        -> Result<[String: Any], BridgeToolError> {
        guard let e = UITestRegistry.shared.entry(
            id: "editor.slashPanel", instance: "-")
        else {
            return .failure(missing(
                "editor.slashPanel not registered "
                + "(no editor seated)"))
        }
        let open = e.state["open"]?() == "true"
        guard open else {
            return .success([
                "probe": "slash_panel",
                "open": false,
            ])
        }
        // slashPanelH 是面板实高的实测回写（内
        // 容超 cap 时即钳后值）——contentH 与
        // renderedH 同值是该通道的既有口径，
        // cap 经 slashPanelMaxH 同点回写单源。
        let h = Double(
            e.state["panelH"]?() ?? "") ?? 0
        let cap = Double(
            e.state["panelMaxH"]?() ?? "") ?? 0
        return .success([
            "probe": "slash_panel",
            "open": true,
            "contentH": h,
            "renderedH": h,
            "cap": cap,
            "capped": cap > 0 && h >= cap - 0.5,
        ])
    }

    // ── P5 radius_derivation ──
    // Radius 令牌表单源直读 + 在席编辑器逐块
    // faceRadius 派生回读。image 的子视图半径
    // 无行级单值（哨兵 −1），附调用点常量两值
    // （有图 = cardS、占位 = cardL，与
    // ImageBlockView 的 LiftFrame 挂点同值，
    // verify [68] 锁两处同源）。

    private static func radiusDerivation()
        -> Result<[String: Any], BridgeToolError> {
        var payload: [String: Any] = [
            "probe": "radius_derivation",
            "tokens": [
                "cardS": Double(Radius.cardS),
                "cardL": Double(Radius.cardL),
                "grid": Double(Radius.grid),
                "quote": Double(Radius.quote),
                "mdImage": Double(Radius.mdImage),
                "block": Double(Radius.block),
                "pill": Double(Radius.pill),
                "titleCapsule": Double(
                    Radius.titleCapsule),
                "liftInset": Double(
                    Radius.liftInset),
                "panel": Double(Radius.panel),
                "panelHero": Double(
                    Radius.panelHero),
                "panelS": Double(Radius.panelS),
                "controlS": Double(
                    Radius.controlS),
            ],
            "imageSubview": [
                "hasImage": Double(Radius.cardS),
                "placeholder": Double(
                    Radius.cardL),
            ],
        ]
        if let ed = seatedEditor() {
            payload["blocks"] = ed.blocks.map {
                b -> [String: Any] in
                [
                    "id": b.id,
                    "type": b.type,
                    "faceRadius": Double(
                        b.faceRadius),
                    "reported": b.faceRadius != -2,
                ]
            }
        }
        return .success(payload)
    }

    // ── P4 home_geometry ──
    // home.row 帧（window 坐标）关系式出数：
    // 左右边距 = 首行卡缘到窗缘；卡间距 = 同列
    // 相邻行帧差（缘到缘）；首卡距顶 = 最上行
    // minY（窗坐标原点起，含页眉区——原始值出
    // 数，期望式在调用方按当时页眉态选）；列数
    // = 首带内不同 minX 的行数。不写死常数。

    private static func homeGeometry()
        -> Result<[String: Any], BridgeToolError> {
        let rows = UITestRegistry.shared.all()
            .filter { $0.id == "home.row" }
            .compactMap { e -> (String, String,
                                CGRect)? in
                guard let f = e.frameInWindow()
                else { return nil }
                return (e.instance,
                        e.state["form"]?() ?? "",
                        f)
            }
            .sorted {
                $0.2.minY != $1.2.minY
                    ? $0.2.minY < $1.2.minY
                    : $0.2.minX < $1.2.minX
            }
        guard let first = rows.first else {
            return .failure(missing(
                "no home rows registered "
                + "(not on home surface)"))
        }
        let screen = UIScreen.main.bounds
        let leftMargin = rows.map {
            Double($0.2.minX)
        }.min() ?? 0
        let rightMargin = Double(screen.width)
            - (rows.map { Double($0.2.maxX) }
                .max() ?? 0)
        // 同列相邻间距：按 minX 分列（±1 归
        // 同），列内按 minY 序取相邻缘差。
        var gaps: [Double] = []
        let colKeys = Set(rows.map {
            Int($0.2.minX.rounded())
        })
        for key in colKeys {
            let col = rows.filter {
                Int($0.2.minX.rounded()) == key
            }
            for i in 1..<col.count {
                gaps.append(Double(
                    col[i].2.minY
                    - col[i - 1].2.maxY))
            }
        }
        // 首带列数：与首行同带（minY 差 < 首行
        // 高）的不同 minX 数。
        let band = rows.filter {
            $0.2.minY - first.2.minY
                < first.2.height
        }
        let columns = Set(band.map {
            Int($0.2.minX.rounded())
        }).count
        return .success([
            "probe": "home_geometry",
            "coords": "window",
            "windowW": Double(screen.width),
            "windowH": Double(screen.height),
            "rowCount": rows.count,
            "rows": rows.map { r -> [String: Any] in
                [
                    "id": r.0,
                    "form": r.1,
                    "frame": frameDict(
                        minX: r.2.minX,
                        minY: r.2.minY,
                        w: r.2.width,
                        h: r.2.height),
                ]
            },
            "leftMargin": leftMargin,
            "rightMargin": rightMargin,
            "cardGaps": gaps,
            "firstRowTop": Double(first.2.minY),
            "columns": columns,
        ])
    }
}


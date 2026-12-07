// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 画廊有图态追加场景 ──
// 自 MomentBridgeUITestImage.swift 按作用拆分迁入（只移不改）；
// 图片/画廊场景族见 MomentBridgeUITestImage.swift。

import Foundation
import SwiftUI
import UIKit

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

#endif

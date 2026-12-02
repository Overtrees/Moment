// ── 桥内 UI 自检驱动 · 图片页/封面场景族 ──
// 自 MomentBridgeUITest.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。

import Foundation
import SwiftUI
import UIKit

// ── image_page_open（IMG-01/02/03/06）──

enum UITestScenarioImagePage {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestHomeSurfaces.a(
            name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            openFromGalleryStep(),
            titleGeometryStep(),
            closeBackStep(),
            UITestShared.closeStep(),
        ]
    }

    /// gallery 首项入口：经路由单点 present-
    /// ImagePage 开页——与瓦面点按逐字同路
    /// （瓦面无注册动作、点按体即此调用，见
    /// grades 注；fix_image_tap_regression 起
    /// 全入口收口单点，旧直赋 imageTarget 退役）。
    static func openFromGalleryStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "gallery item -> image page") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let g = ed.blocks.first(where: {
                      $0.type == "gallery"
                  }),
                  let attrs = g.node["attrs"]
                    as? [String: Any],
                  let items = attrs["items"]
                    as? [[String: Any]],
                  let first = items.first else {
                out.ok = false
                out.note = "gallery fixture "
                    + "missing"
                done(out)
                return
            }
            let fid = first["fileId"] as? String
            ctx.store["imgFid"] = fid ?? ""
            ed.presentImagePage(
                fileId: fid,
                urlString: (first["url"]
                    as? String)
                    ?? (first["src"] as? String),
                name: first["name"] as? String)
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("image.view") != nil
            } done: { ok in
                out.assertions.append(a(
                    "image_page_present", ok,
                    "image.view registered",
                    ok ? "present" : "missing"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 标题（IMG-02：清单名优先 + 超 12 字呈
    /// 现截断）与适配几何（IMG-03：contain 关
    /// 系式——fit ⊆ 可用区、小图不放大）。
    static func titleGeometryStep() -> UITestStep {
        UITestStep(
            kind: "assert",
            label: "title + contain fit") {
            ctx, done in
            var out = UITestStepOutcome()
            ctx.poll(timeoutMs: 8000) {
                ctx.state("image.view",
                          "hasImage") == "true"
            } done: { ok in
                let name = ctx.state(
                    "image.view", "name") ?? ""
                let fid = ctx.store["imgFid"]
                    as? String ?? ""
                out.assertions.append(a(
                    "image_loaded", ok,
                    "hasImage=true",
                    ctx.state("image.view",
                        "hasImage") ?? "none"))
                out.assertions.append(a(
                    "title_is_manifest_name",
                    name == fid + ".png",
                    fid + ".png", name))
                let expectTitle =
                    name.count > 12
                    ? String(name.prefix(12)) + "…"
                    : name
                out.assertions.append(a(
                    "title_present_trunc12",
                    ctx.state("image.view",
                              "title")
                        == expectTitle,
                    expectTitle,
                    ctx.state("image.view",
                        "title") ?? "none"))
                let natW = Double(ctx.state(
                    "image.view", "natW") ?? "")
                    ?? 0
                let natH = Double(ctx.state(
                    "image.view", "natH") ?? "")
                    ?? 0
                let fitW = Double(ctx.state(
                    "image.view", "fitW") ?? "")
                    ?? -1
                let fitH = Double(ctx.state(
                    "image.view", "fitH") ?? "")
                    ?? -1
                let availW = Double(ctx.state(
                    "image.view", "availW") ?? "")
                    ?? 0
                let availH = Double(ctx.state(
                    "image.view", "availH") ?? "")
                    ?? 0
                out.assertions.append(a(
                    "contain_fit",
                    fitW >= 0
                        && fitW <= availW + 0.5
                        && fitH <= availH + 0.5
                        && fitW <= natW + 0.5
                        && fitH <= natH + 0.5,
                    "fit ⊆ avail, fit ≤ nat",
                    "fit=\(fitW)x\(fitH) "
                    + "avail=\(availW)x\(availH) "
                    + "nat=\(natW)x\(natH)"))
                // 夹具图 8x8 小图：不放大 → fit
                // == nat（scale 钳 1 的正形）。
                out.assertions.append(a(
                    "small_image_not_upscaled",
                    abs(fitW - natW) <= 0.5
                        && abs(fitH - natH) <= 0.5,
                    "fit == nat (8x8)",
                    "fit=\(fitW)x\(fitH) "
                    + "nat=\(natW)x\(natH)"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 返回（IMG-06 状态腿）：关页后编辑器仍
    /// 在席、状态未清（恢复深度归人工）。
    static func closeBackStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "close -> editor intact") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let page = ctx.surface(
                "image.view") else {
                out.ok = false
                out.note = "surface_missing: "
                    + "image.view"
                done(out)
                return
            }
            page.actions["close"]?(nil)
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("image.view") == nil
            } done: { ok in
                out.assertions.append(a(
                    "page_closed", ok,
                    "image.view gone",
                    ok ? "gone" : "present"))
                out.assertions.append(a(
                    "editor_state_intact",
                    EditorSeatRegistry.shared
                        .currentMemoId
                        == ctx.fixtureId
                        && ctx.state(
                            "editor.view", "memoId")
                            == ctx.fixtureId,
                    "seat + memoId = fixture",
                    "seat="
                    + (EditorSeatRegistry.shared
                        .currentMemoId ?? "none")))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

// ── image_page_open_cards（IMG-01 余入口）──
// 图块（fid 形/URL 形）+ 图文卡图区三腿：与各
// 面点按逐字同式经路由单点 presentImagePage
// 开页（点按体即此调用）；命中投递不在证据面
// （grades 注），命中形由 verify [70] 锁。

enum UITestScenarioImageCards {

    static func a(
        _ name: String, _ pass: Bool,
        _ expected: String, _ actual: String
    ) -> UITestAssertion {
        UITestShared.a(name, pass, expected, actual)
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            openFromImageBlockStep(),
            UITestScenarioImagePage.closeBackStep(),
            openFromImageUrlStep(),
            UITestScenarioImagePage.closeBackStep(),
            openFromImgTextStep(),
            UITestScenarioImagePage.closeBackStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 开页同体段：以给定块的 (fileId, imageURL,
    /// 节点名）经路由单点开页、poll 呈页；fid
    /// 形追加等图与标题（清单名）断言。
    private static func openLeg(
        label: String, block: BlockState,
        expectFid: String?
    ) -> UITestStep {
        UITestStep(kind: "invoke", label: label) {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx) else {
                out.ok = false
                out.note = "editor not seated"
                done(out)
                return
            }
            ed.presentImagePage(
                fileId: block.fileId,
                urlString: block.imageURL,
                name: block.node["name"] as? String)
            ctx.poll(timeoutMs: 5000) {
                ctx.surface("image.view") != nil
            } done: { ok in
                out.assertions.append(a(
                    "image_page_present", ok,
                    "image.view registered",
                    ok ? "present" : "missing"))
                guard let expectFid else {
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                    return
                }
                ctx.poll(timeoutMs: 8000) {
                    ctx.state("image.view",
                              "hasImage") == "true"
                } done: { okImg in
                    out.assertions.append(a(
                        "image_loaded", okImg,
                        "hasImage=true",
                        ctx.state("image.view",
                            "hasImage") ?? "none"))
                    let name = ctx.state(
                        "image.view", "name") ?? ""
                    out.assertions.append(a(
                        "title_is_manifest_name",
                        name == expectFid + ".png",
                        expectFid + ".png", name))
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
        }
    }

    static func openFromImageBlockStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "image block (fid) -> image page") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let b = ed.blocks.first(where: {
                      $0.type == "image"
                          && $0.fileId != nil
                  }) else {
                out.ok = false
                out.note = "image fixture missing"
                done(out)
                return
            }
            openLeg(label: "image block (fid)",
                    block: b, expectFid: b.fileId)
                .body(ctx, done)
        }
    }

    static func openFromImageUrlStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "image block (url) -> image page") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let b = ed.blocks.first(where: {
                      $0.type == "image"
                          && $0.fileId == nil
                          && $0.imageURL != nil
                  }) else {
                out.ok = false
                out.note = "url image fixture missing"
                done(out)
                return
            }
            openLeg(label: "image block (url)",
                    block: b, expectFid: nil)
                .body(ctx, done)
        }
    }

    static func openFromImgTextStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "imgTextCard area -> image page") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ed = UITestShared
                    .seatedEditor(ctx),
                  let b = ed.blocks.first(where: {
                      $0.type == "imgTextCard"
                  }) else {
                out.ok = false
                out.note = "imgText fixture missing"
                done(out)
                return
            }
            openLeg(label: "imgTextCard area",
                    block: b, expectFid: b.fileId)
                .body(ctx, done)
        }
    }
}

// ── image_reentry_cache_direct（EDT-62）──
// 首进（冷）预热至两面出图 → 关篇 → 重进：断
// 言两面（image.block 图块 / image.imgtext 图
// 文卡）出图皆经解码缓存同步直达（viaCache 机
// 制键）且 tone 为夹具本色。旧路（loader 恒异
// 步取字节、缓存只在取后被咨询）下 viaCache 恒
// false、此景必红；像素级骨架可见帧不在本景证
// 据面（grades 注），由装机格真机终判。
// 扩相（fix_editor_image_face_refactor）：重
// 进判读后整表逐出内存解码缓存（构造真机跨开
// 篇的「内存冷、磁盘热」条件——内存逐出在真
// 机由成本上限/内存压力触发、场景不可调度，
// 故以 evictAllDecoded 钩子复现条件本身），
// 再关篇重进：断言两面仍出图、tone 不串、且
// 窗口内逐 fid 有 IMG disk hit 行（派生层真
// 供图、非原始重解）。无派生层时 disk hit 行
// 无从产生、此相必红。

enum UITestScenarioImageReentry {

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

    /// 夹具两块 id（图块 fid 形 / 图文卡）。
    static func blockIds(
        _ ctx: UITestRunContext
    ) -> (img: String, itc: String)? {
        guard let ed = UITestShared
                .seatedEditor(ctx),
              let img = ed.blocks.first(where: {
                  $0.type == "image"
                      && $0.fileId != nil
              }),
              let itc = ed.blocks.first(where: {
                  $0.type == "imgTextCard"
              })
        else { return nil }
        return (img.id, itc.id)
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            warmStep(),
            UITestShared.closeStep(),
            UITestShared.openStep(),
            reentryStep(),
            evictStep(),
            UITestShared.closeStep(),
            UITestShared.openStep(),
            diskReentryStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 冷进预热：两面出图（异步路）即缓存就绪。
    static func warmStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "cold entry warms decode cache") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ids = blockIds(ctx) else {
                out.ok = false
                out.note = "fixture blocks missing"
                done(out)
                return
            }
            ctx.store["reentryImgId"] = ids.img
            ctx.store["reentryItcId"] = ids.itc
            ctx.poll(timeoutMs: 8000) {
                faceState("image.block", ids.img,
                          "hasImage") == "true"
                    && faceState("image.imgtext",
                                 ids.itc,
                                 "hasImage") == "true"
            } done: { ok in
                out.assertions.append(a(
                    "cold_images_ready", ok,
                    "both hasImage=true",
                    "block="
                    + (faceState("image.block",
                                 ids.img, "hasImage")
                       ?? "none")
                    + " itc="
                    + (faceState("image.imgtext",
                                 ids.itc, "hasImage")
                       ?? "none")))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 重进判读：两面出图 + viaCache 机制键 +
    /// tone 身份（图块 = 夹具红、图文卡 = 夹具
    /// 绿，mediaOpen 夹具序）。
    static func reentryStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "reentry via cache direct") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let imgId = ctx.store[
                    "reentryImgId"] as? String,
                  let itcId = ctx.store[
                    "reentryItcId"] as? String
            else {
                out.ok = false
                out.note = "warm ids missing"
                done(out)
                return
            }
            ctx.poll(timeoutMs: 5000) {
                faceState("image.block", imgId,
                          "hasImage") == "true"
                    && faceState("image.imgtext",
                                 itcId,
                                 "hasImage") == "true"
            } done: { ok in
                out.assertions.append(a(
                    "reentry_images_ready", ok,
                    "both hasImage=true",
                    "block="
                    + (faceState("image.block",
                                 imgId, "hasImage")
                       ?? "none")
                    + " itc="
                    + (faceState("image.imgtext",
                                 itcId, "hasImage")
                       ?? "none")))
                let bVia = faceState(
                    "image.block", imgId, "viaCache")
                let iVia = faceState(
                    "image.imgtext", itcId, "viaCache")
                out.assertions.append(a(
                    "reentry_block_via_cache",
                    bVia == "true",
                    "viaCache=true",
                    bVia ?? "none"))
                out.assertions.append(a(
                    "reentry_itc_via_cache",
                    iVia == "true",
                    "viaCache=true",
                    iVia ?? "none"))
                let bTone = faceState(
                    "image.block", imgId, "tone")
                let iTone = faceState(
                    "image.imgtext", itcId, "tone")
                out.assertions.append(a(
                    "reentry_block_tone",
                    bTone
                        == UITestFixtureTemplate
                            .mediaTones[0],
                    UITestFixtureTemplate
                        .mediaTones[0],
                    bTone ?? "none"))
                out.assertions.append(a(
                    "reentry_itc_tone",
                    iTone
                        == UITestFixtureTemplate
                            .mediaTones[1],
                    UITestFixtureTemplate
                        .mediaTones[1],
                    iTone ?? "none"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 逐出相：记两面 fid 与窗口起点 → 等派
    /// 生图落盘在位 → 整表逐出内存解码缓存
    /// → 断言内存探针归零（条件构造完成）。
    static func evictStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "evict memory cache, thumbs stay") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let imgId = ctx.store[
                    "reentryImgId"] as? String,
                  let itcId = ctx.store[
                    "reentryItcId"] as? String,
                  let fidImg = faceState(
                    "image.block", imgId, "fid"),
                  let fidItc = faceState(
                    "image.imgtext", itcId, "fid"),
                  !fidImg.isEmpty, !fidItc.isEmpty
            else {
                out.ok = false
                out.note = "face fids missing"
                done(out)
                return
            }
            ctx.store["diskFidImg"] = fidImg
            ctx.store["diskFidItc"] = fidItc
            ctx.store["diskMark"] =
                Date().timeIntervalSince1970
            let bucket = Int(MediaDecode
                .blockMaxPixel)
            ctx.poll(timeoutMs: 5000) {
                MediaThumbStore.exists(
                    fid: fidImg, bucket: bucket)
                    && MediaThumbStore.exists(
                        fid: fidItc, bucket: bucket)
            } done: { thumbsOk in
                out.assertions.append(a(
                    "thumbs_on_disk", thumbsOk,
                    "both thumbs exist",
                    "img=" + String(MediaThumbStore
                        .exists(fid: fidImg,
                                bucket: bucket))
                    + " itc=" + String(
                        MediaThumbStore.exists(
                            fid: fidItc,
                            bucket: bucket))))
                MediaDecode.evictAllDecoded()
                let coldImg = MediaDecode
                    .cachedImage(
                        for: ImageSourceKey(
                            fileId: fidImg,
                            urlString: nil),
                        maxPixel: MediaDecode
                            .blockMaxPixel) == nil
                let coldItc = MediaDecode
                    .cachedImage(
                        for: ImageSourceKey(
                            fileId: fidItc,
                            urlString: nil),
                        maxPixel: MediaDecode
                            .blockMaxPixel) == nil
                out.assertions.append(a(
                    "memory_evicted",
                    coldImg && coldItc,
                    "both probes nil",
                    "img=\(coldImg) itc=\(coldItc)"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 磁盘重进判读：两面出图 + tone 身份 +
    /// 窗口内（自逐出相起）逐 fid 的 IMG
    /// disk hit 行——派生层供图证据。
    static func diskReentryStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "reentry via disk thumbs") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let imgId = ctx.store[
                    "reentryImgId"] as? String,
                  let itcId = ctx.store[
                    "reentryItcId"] as? String,
                  let fidImg = ctx.store[
                    "diskFidImg"] as? String,
                  let fidItc = ctx.store[
                    "diskFidItc"] as? String,
                  let mark = ctx.store[
                    "diskMark"] as? TimeInterval
            else {
                out.ok = false
                out.note = "disk phase state missing"
                done(out)
                return
            }
            ctx.poll(timeoutMs: 5000) {
                faceState("image.block", imgId,
                          "hasImage") == "true"
                    && faceState("image.imgtext",
                                 itcId,
                                 "hasImage") == "true"
            } done: { ok in
                out.assertions.append(a(
                    "disk_reentry_images_ready", ok,
                    "both hasImage=true",
                    "block="
                    + (faceState("image.block",
                                 imgId, "hasImage")
                       ?? "none")
                    + " itc="
                    + (faceState("image.imgtext",
                                 itcId, "hasImage")
                       ?? "none")))
                let window = DiagLog.shared.today
                    .filter {
                        $0.ts >= mark
                    }
                for (name, fid) in [
                    ("block", fidImg),
                    ("itc", fidItc),
                ] {
                    let hit = window.contains {
                        $0.text.contains(
                            "IMG disk hit fid="
                            + fid)
                    }
                    out.assertions.append(a(
                        "disk_hit_" + name, hit,
                        "IMG disk hit fid=" + fid,
                        hit ? "present" : "absent"))
                }
                let bTone = faceState(
                    "image.block", imgId, "tone")
                let iTone = faceState(
                    "image.imgtext", itcId, "tone")
                out.assertions.append(a(
                    "disk_reentry_tones",
                    bTone
                        == UITestFixtureTemplate
                            .mediaTones[0]
                        && iTone
                            == UITestFixtureTemplate
                                .mediaTones[1],
                    "red/green",
                    "block=\(bTone ?? "none") "
                    + "itc=\(iTone ?? "none")"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

// ── image_bigset_pin_direct（EDT-67，fix_img_
// skeleton_audit）──
// 大图集篇（12 图、整集解码约 151MB 溢出共享
// 解码缓存 96MB 上限——旧机制下整集驻留物理
// 不可能、探针必缺数 fid，此景旧码必红）。三
// 相：① 温相——首进解析落定后呈现层同点探针
// （MediaDecode.cachedImage，探针先驻留层后
// 共享缓存，与 loader 首帧咨询同点）全集 12/
// 12 在位 = 会话驻留整集保证的直接判读；② 重
// 进相——关篇重进后图块/图文卡两面出图经驻
// 留/缓存两层之一供图（注册面 via ∈ pin/
// cache）+ tone 判身份（面在转场前预构建落
// 定、挂等共用预热解析，via 不落 disk/raw
// 即首帧直达机制成立）；③ 逐出相——整表逐
// 出（内存全冷、兴趣登记为会话事实不随逐出
// 清）后重进：磁盘层逐 fid 服务（窗口内 IMG
// disk hit 全集）+ 落定后探针回填全集（驻留
// 层自愈）。画廊瓦惰性物化不在注册面判读内
// （未滚动不注册），其 fid 的驻留由探针全集
// 判读覆盖——探针与呈现同点、非旁路。
enum UITestScenarioBigsetPin {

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

    /// 呈现层同点探针的全集在位数。
    static func probeCount() -> Int {
        UITestFixtureTemplate.bigFids.filter {
            MediaDecode.cachedImage(
                for: ImageSourceKey(
                    fileId: $0, urlString: nil),
                maxPixel: MediaDecode
                    .blockMaxPixel) != nil
        }.count
    }

    static func blockIds(
        _ ctx: UITestRunContext
    ) -> (img: String, itc: String)? {
        guard let ed = UITestShared
                .seatedEditor(ctx),
              let img = ed.blocks.first(where: {
                  $0.type == "image"
                      && $0.fileId != nil
              }),
              let itc = ed.blocks.first(where: {
                  $0.type == "imgTextCard"
              })
        else { return nil }
        return (img.id, itc.id)
    }

    static func steps() -> [UITestStep] {
        [
            UITestShared.openStep(),
            warmStep(),
            UITestShared.closeStep(),
            UITestShared.openStep(),
            reentryStep(),
            evictStep(),
            UITestShared.closeStep(),
            UITestShared.openStep(),
            diskStep(),
            UITestShared.closeStep(),
        ]
    }

    /// 温相：首进解析落定（图块面出图 + 探针
    /// 全集）——驻留整集保证判读点。
    static func warmStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "bigset warm pin residency") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let ids = blockIds(ctx) else {
                out.ok = false
                out.note = "fixture blocks missing"
                done(out)
                return
            }
            ctx.store["bigsetImgId"] = ids.img
            ctx.store["bigsetItcId"] = ids.itc
            ctx.poll(timeoutMs: 15000) {
                probeCount() == 12
                    && faceState("image.block",
                                 ids.img, "hasImage")
                        == "true"
            } done: { ok in
                out.assertions.append(a(
                    "warm_all_resident", ok,
                    "probe 12/12 + block hasImage",
                    "probe=\(probeCount())/12"))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 重进相：两面出图 + via 机制键（驻留/
    /// 缓存两层之一）+ tone 身份 + 探针全集
    /// 仍在位。
    static func reentryStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "reentry via pin direct") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let imgId = ctx.store[
                    "bigsetImgId"] as? String,
                  let itcId = ctx.store[
                    "bigsetItcId"] as? String
            else {
                out.ok = false
                out.note = "warm ids missing"
                done(out)
                return
            }
            ctx.poll(timeoutMs: 8000) {
                faceState("image.block", imgId,
                          "hasImage") == "true"
                    && faceState("image.imgtext",
                                 itcId, "hasImage")
                        == "true"
                    && probeCount() == 12
            } done: { ok in
                out.assertions.append(a(
                    "reentry_images_ready", ok,
                    "both hasImage + probe 12/12",
                    "probe=\(probeCount())/12"))
                for (name, fid2, inst, toneIdx)
                    in [("block", "image.block",
                         imgId, 0),
                        ("itc", "image.imgtext",
                         itcId, 2)] {
                    let via = faceState(
                        fid2, inst, "via")
                    out.assertions.append(a(
                        "reentry_\(name)_via",
                        via == "pin"
                            || via == "cache",
                        "via in {pin, cache}",
                        via ?? "none"))
                    let tone = faceState(
                        fid2, inst, "tone")
                    out.assertions.append(a(
                        "reentry_\(name)_tone",
                        UITestFixtureTemplate
                            .toneMatches(
                                tone,
                                UITestFixtureTemplate
                                    .bigTones[toneIdx]),
                        UITestFixtureTemplate
                            .bigTones[toneIdx]
                            + " ±8/ch",
                        tone ?? "none"))
                }
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 逐出相构造：记窗口起点 + 整表逐出 +
    /// 探针全集归零（内存全冷条件成立）。
    static func evictStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "evict all decoded") {
            ctx, done in
            var out = UITestStepOutcome()
            ctx.store["bigsetMark"] =
                Date().timeIntervalSince1970
            MediaDecode.evictAllDecoded()
            let n = probeCount()
            out.assertions.append(a(
                "memory_cleared", n == 0,
                "probe 0/12", "probe=\(n)/12"))
            out.ok = out.assertions
                .allSatisfy { $0.pass }
            done(out)
        }
    }

    /// 磁盘相：重进后逐 fid 磁盘层服务（窗口
    /// 内 IMG disk hit 全集）+ 两面出图 +
    /// 落定后探针回填全集（驻留自愈）。
    static func diskStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "reentry via disk + repin") {
            ctx, done in
            var out = UITestStepOutcome()
            guard let imgId = ctx.store[
                    "bigsetImgId"] as? String,
                  let itcId = ctx.store[
                    "bigsetItcId"] as? String,
                  let mark = ctx.store[
                    "bigsetMark"] as? TimeInterval
            else {
                out.ok = false
                out.note = "disk phase state missing"
                done(out)
                return
            }
            ctx.poll(timeoutMs: 10000) {
                faceState("image.block", imgId,
                          "hasImage") == "true"
                    && faceState("image.imgtext",
                                 itcId, "hasImage")
                        == "true"
                    && probeCount() == 12
            } done: { ok in
                out.assertions.append(a(
                    "disk_repinned_all", ok,
                    "both hasImage + probe 12/12",
                    "probe=\(probeCount())/12"))
                let window = DiagLog.shared.today
                    .filter { $0.ts >= mark }
                for fid in UITestFixtureTemplate
                    .bigFids {
                    let hit = window.contains {
                        $0.text.contains(
                            "IMG disk hit fid="
                            + fid)
                    }
                    out.assertions.append(a(
                        "disk_hit_" + fid, hit,
                        "IMG disk hit fid=" + fid,
                        hit ? "present" : "absent"))
                }
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }
}

// ── cover_bucket_direct（EDT-68，fix_cover_
// bucket）──
// 首页封面 P2 判读：夹具大图集篇的封面 = 数
// 据序首图 bigFids[0]（纯红）。三相：① 落定
// 相——首页封面面出图 + 封面桶探针命中层 =
// cover（解码确落封面专用池：探针按池身份判
// 读、非按桶贴标签）；② 洪流相——开篇（编辑
// 器预热 + 驻留整集 12 图约 151MB 块桶解码
// 灌满共享池 96MB 上限）落定后封面探针仍
// cover 命中（编辑浏览逐出面与封面池隔离的
// 直接判读）+ 块探针 12/12 证洪流真实发生；
// ③ 回首页相——关篇后封面面 hasImage + tone
// 判身份（±8/通道，本景局部助手）+ 探针仍
// cover；面若在编辑器在席期间注销过（注册条
// 目消失 = 回首页必经新一轮 load），新 load
// 的 via 必须 = cover（同步直达、零闪机制
// 键）；面未注销（视图恒在席）时图本就未离
// 面、via 沿首载值不作断言（分支如实记入
// actual）。旧机制（封面入共享 2048 桶池）下
// 封面探针恒不命中 cover 层、本景必红；摘
// laneCache 路由（封面写落共享池）时探针按
// 池身份回落 cache 层、①③ 随之红（负对照）。
// 首跑红裁定（fix_carryover_adjudicate，
// 0.9.92）：①③ 的判读面是视图级实现面，而
// 旧形无任何步建立「夹具卡在视口内」这一前
// 提（驱动不导航、卡位随用户库形态浮动）——
// 首跑实证行集含夹具而面零注册/零加载、探
// 针 miss。①③ 改经前提密封（编辑器/dest
// 先收）+ 行集在位分开判读（cover_row_
// present）+ 揭示扫掠（revealCoverFace）
// 后再判读，判读强度不变。
// 0.9.94 判读裁定（fix_adjudicate_0994_
// cells 格二）：② 的 cover_survives_churn
// 读数变 "pin"——AJ 线收编改读 standard
// 池后会话 pin 首次真 engage，探针（probe-
// Image）pin 先行把池内实驻遮蔽成 pin。
// 裁定 = pin ∧ cover 并存、探针词表/优先
// 级的量法问题：封面探针改池直读（probe-
// PoolImage），pin 并存态另报（断言实际值
// 后缀 +pin），池驻留判读强度不变；③ 的
// via=cover 判读不受影响（关篇后 pin 已
// 摘、面重载经 probeImage 读池命中）。
// 0.9.96 判读裁定（fix_adjudicate_0995_
// cells 格一，组 [196] AJ196）：0.9.95 run
// b9ddc88c 步 5 cover_return_via 红
// （act=disk）——Diag 时间线证伪 ③ 旧前
// 提「注册条目消失 = 回首页必经新一轮
// load」：面于编辑器在席期注销（…478643）
// 后重注册（…478668），其后至 run 终该面
// 零 load 行（IMG present 全集对读），步
// 5 读到的 hasImage/tone/via 恰为步 1 首
// 载三值——加载器（@StateObject）跨视图
// 注销/重实现存活、图从未离面，via=disk
// 是首载陈值而非回程 load。产品无罪：
// 池驻留同 run 步 1/3/5 三读皆 cover、
// run 后新鲜面实例首载即 via=cover
// sync=1（…479286），同步直达机制在位。
// 改判：via 分支键由「条目曾消失」改为
// 「关篇后确有新一轮 load」——以 Diag
// IMG present 账为准（锚 = 末个 IMG pin
// end、会话收口边界）：锚后有该 fid 的
// present 行则其 via 必须 cover；无则图
// 未离面、via 不作断言（与首载分支同口
// 径，actual 如实记分支）。旧 gone 记账
// 随之退役（零消费）。
enum UITestScenarioCoverBucket {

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

    static var coverFid: String {
        UITestFixtureTemplate.bigFids[0]
    }

    static var coverInstance: String {
        "cover:" + coverFid
    }

    /// 封面桶探针（呈现层同点、池身份判读；
    /// lane 显式 .cover——格二改判后池归属由
    /// lane 声明、桶值不再分池，缺省
    /// .standard 会读错池）。读面改判
    /// （fix_adjudicate_0994_cells 格二）：
    /// 经 probePoolImage 池直读、不经会话
    /// 驻留层——旧形经 probeImage 的 pin 先
    /// 行读：编辑会话在位时封面 fid 被收编
    /// 入 pin（键同串），池内实驻被读成
    /// pin、池隔离判读失真（0.9.94 步 3 实
    /// 证）。本探针只答池驻留；pin 并存态
    /// 经 coverPinEngaged 另报（附加保证、
    /// 不替代池驻留）。
    static func coverProbe()
        -> MediaDecode.ProbeLane? {
        MediaDecode.probePoolImage(
            for: ImageSourceKey(
                fileId: coverFid, urlString: nil),
            maxPixel: MediaDecode.coverMaxPixel,
            lane: .cover)?
            .lane
    }

    /// 封面键的会话驻留并存态：probeImage
    /// 的 pin 先行读数恰为 .pin 即 pin 已
    /// engage（会话期附加保证）。与池驻留
    /// （coverProbe）并存互不替代：pin 随
    /// 会话结束即摘，池驻留才是跨会话的隔
    /// 离判读面。
    static func coverPinEngaged() -> Bool {
        MediaDecode.probeImage(
            for: ImageSourceKey(
                fileId: coverFid, urlString: nil),
            maxPixel: MediaDecode.coverMaxPixel,
            lane: .cover)?.lane == .pin
    }

    static func laneName(
        _ lane: MediaDecode.ProbeLane?
    ) -> String {
        switch lane {
        case .pin: return "pin"
        case .cache: return "cache"
        case .cover: return "cover"
        case nil: return "miss"
        }
    }

    /// 首页承载滚动视图（与桥景 perfHomeScroll-
    /// View / HomeScrollProbe 同选取口径：键窗
    /// 根子树内面积最大且内容可滚者）。
    static func homeScrollView() -> UIScrollView? {
        let windows = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
        guard let root = windows
            .first(where: { $0.isKeyWindow })?
            .rootViewController?.view
            ?? windows.first?
                .rootViewController?.view
        else { return nil }
        var best: UIScrollView?
        var bestArea: CGFloat = 0
        func walk(_ v: UIView) {
            if let sv = v as? UIScrollView,
               sv.contentSize.height
                > sv.bounds.height * 1.2 {
                let area = sv.bounds.width
                    * sv.bounds.height
                if area > bestArea {
                    bestArea = area
                    best = sv
                }
            }
            for sub in v.subviews { walk(sub) }
        }
        walk(root)
        return best
    }

    /// 封面面落定谓词（呈现 + 池身份同点）。
    static func faceReady() -> Bool {
        faceState("image.item", coverInstance,
                  "hasImage") == "true"
            && coverProbe() == .cover
    }

    /// 揭示扫掠（fix_carryover_adjudicate）：
    /// 封面面是视图级实现面——夹具行在呈现行
    /// 集内（模型级）不等于面已实现（List 只
    /// 实现视口附近行）；本景旧形无任何步把夹
    /// 具卡送入视口，prime 在用户库形态（置顶
    /// 组在前/组内折叠/卡在视口外）下必假红
    /// （0.9.92 首跑实证：行集含夹具、面零注
    /// 册、b0 零加载行、探针 miss）。自顶起逐
    /// 屏下扫至内容底，每位停一轮询等面落定，
    /// 落定即停；扫尽未落定回 false——判读本
    /// 身不放水（池/呈现真断裂照红）。
    static func revealCoverFace(
        _ ctx: UITestRunContext,
        done: @escaping (Bool) -> Void
    ) {
        if faceReady() { done(true); return }
        guard let sv = homeScrollView() else {
            done(false)
            return
        }
        let topY = -sv.adjustedContentInset.top
        let maxY = max(topY,
            sv.contentSize.height - sv.bounds.height
                + sv.adjustedContentInset.bottom)
        let step = max(200, sv.bounds.height * 0.9)
        var positions: [CGFloat] = []
        var y = topY
        while y < maxY {
            positions.append(y)
            y += step
        }
        positions.append(maxY)
        func attempt(_ idx: Int) {
            if faceReady() { done(true); return }
            guard idx < positions.count else {
                done(faceReady())
                return
            }
            sv.setContentOffset(
                CGPoint(x: sv.contentOffset.x,
                        y: positions[idx]),
                animated: false)
            ctx.poll(timeoutMs: 800) {
                faceReady()
            } done: { ok in
                if ok { done(true); return }
                attempt(idx + 1)
            }
        }
        attempt(0)
    }

    /// 块桶探针全集在位数（洪流真实性判读，
    /// 与 bigset 景同点同口径）。
    static func blockProbeCount() -> Int {
        UITestFixtureTemplate.bigFids.filter {
            MediaDecode.cachedImage(
                for: ImageSourceKey(
                    fileId: $0, urlString: nil),
                maxPixel: MediaDecode
                    .blockMaxPixel) != nil
        }.count
    }

    /// tone 逐通道容差（±8）：夹具色板最小间
    /// 距 127、身份仍锁（量法口径与 fix_
    /// scenario_adjudicate 的 toneMatches 同
    /// 值；本景基线先行、局部助手不碰共享面）。
    static func toneNear(
        _ tone: String?, _ want: String
    ) -> Bool {
        guard let tone, tone.count == 6,
              want.count == 6 else { return false }
        func chan(_ s: String, _ i: Int) -> Int? {
            let lo = s.index(s.startIndex,
                             offsetBy: i * 2)
            let hi = s.index(lo, offsetBy: 2)
            return Int(s[lo..<hi], radix: 16)
        }
        for i in 0..<3 {
            guard let x = chan(tone, i),
                  let y = chan(want, i),
                  abs(x - y) <= 8
            else { return false }
        }
        return true
    }

    static func steps() -> [UITestStep] {
        [
            primeStep(),
            UITestShared.openStep(),
            churnStep(),
            UITestShared.closeStep(),
            returnStep(),
        ]
    }

    /// 落定相：封面面出图 + 封面探针 cover 层
    /// 命中（解码落封面池的直接判读）。前提密
    /// 封（fix_carryover_adjudicate）：驱动不
    /// 导航、判读面在首页——编辑器在席先收、
    /// dest 非空先关（与 home_surface_round-
    /// trip 自密封同式）；夹具行在呈现行集内
    /// （模型级）先单独判读（cover_row_
    /// present），再经揭示扫掠把卡送入视口等
    /// 面实现——行未立与面未实现从此分开定
    /// 级，不再混成一格假红。
    static func primeStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "cover prime in cover pool") {
            ctx, done in
            var out = UITestStepOutcome()
            func proceed() {
                if let dest = ctx.state(
                    "home.view", "dest"),
                   !dest.isEmpty {
                    ctx.surface("home.view")?
                        .actions["closeDest"]?(nil)
                }
                ctx.poll(timeoutMs: 5000) {
                    UITestHomeSurfaces.rowEntry(
                        ctx.fixtureId) != nil
                } done: { rowOk in
                    out.assertions.append(a(
                        "cover_row_present", rowOk,
                        "fixture row in home rows",
                        rowOk ? "present" : "absent"))
                    guard rowOk else {
                        out.assertions.append(a(
                            "cover_face_present",
                            false,
                            "cover hasImage + probe "
                                + "cover",
                            "row absent"))
                        out.ok = false
                        done(out)
                        return
                    }
                    revealCoverFace(ctx) { ok in
                        out.assertions.append(a(
                            "cover_face_present",
                            ok && coverProbe() == .cover,
                            "cover hasImage + probe "
                                + "cover",
                            "probe="
                                + laneName(
                                    coverProbe())))
                        let tone = faceState(
                            "image.item",
                            coverInstance, "tone")
                        out.assertions.append(a(
                            "cover_tone",
                            toneNear(tone,
                                UITestFixtureTemplate
                                    .bigTones[0]),
                            UITestFixtureTemplate
                                .bigTones[0],
                            tone ?? "none"))
                        out.ok = out.assertions
                            .allSatisfy { $0.pass }
                        done(out)
                    }
                }
            }
            if EditorSeatRegistry.shared
                .currentMemoId != nil {
                BridgeNavigationChannel.shared
                    .requestClose { _ in
                        ctx.poll(timeoutMs: 5000) {
                            EditorSeatRegistry.shared
                                .currentMemoId == nil
                        } done: { _ in proceed() }
                    }
            } else {
                proceed()
            }
        }
    }

    /// 洪流相：块探针全集落定（洪流真实发生）
    /// 后封面探针仍 cover。（回首页 via 断言
    /// 的分支事实自 AJ196 起改由 returnStep
    /// 按 Diag load 账自判，本步不再记账——
    /// 注册条目存亡与 load 发生与否已证伪
    /// 等价，见文件头 0.9.96 裁定注。）
    static func churnStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "editor churn cover intact") {
            ctx, done in
            var out = UITestStepOutcome()
            ctx.poll(timeoutMs: 15000) {
                blockProbeCount() == 12
            } done: { ok in
                out.assertions.append(a(
                    "churn_materialized", ok,
                    "block probe 12/12",
                    "probe=\(blockProbeCount())"
                        + "/12"))
                let lane = coverProbe()
                let pin = coverPinEngaged()
                out.assertions.append(a(
                    "cover_survives_churn",
                    lane == .cover,
                    "cover pool resident",
                    laneName(lane)
                        + (pin ? " +pin" : "")))
                out.ok = out.assertions
                    .allSatisfy { $0.pass }
                done(out)
            }
        }
    }

    /// 回首页相：封面面复在席出图 + tone 身
    /// 份 + 探针仍 cover；关篇后确经新一轮
    /// load 时其 via 必须 cover（同步直达零
    /// 闪）；图未离面（无回程 load）时 via
    /// 沿首载值不作断言（AJ196 改判，分支
    /// 键 = Diag load 账，见文件头裁定注）。
    static func returnStep() -> UITestStep {
        UITestStep(
            kind: "invoke",
            label: "return home cover direct") {
            ctx, done in
            var out = UITestStepOutcome()
            // 会话收口锚（AJ196）：末个 IMG
            // pin end 与末个 pin begin 配平
            // 后的 ts = 关篇边界；锚后首个
            // coverFid IMG present 行才是回
            // 程 load 的权威账（load 的发生
            // 与路径只认呈现记行，不认注册
            // 条目存亡——加载器可跨视图注销
            // 存活，run b9ddc88c 实证）。
            func sessionEndAnchor() -> Double? {
                let entries = DiagLog.shared.today
                let lastBegin = entries.last {
                    $0.text.hasPrefix("IMG pin begin")
                }?.ts
                let lastEnd = entries.last {
                    $0.text.hasPrefix("IMG pin end")
                }?.ts
                guard let lastEnd,
                      lastEnd >= (lastBegin ?? 0)
                else { return nil }
                return lastEnd
            }
            func returnLoadVia(
                after anchor: Double
            ) -> String? {
                guard let e = DiagLog.shared.today
                    .first(where: {
                        $0.ts > anchor && $0.text
                            .hasPrefix(
                                "IMG present fid="
                                + coverFid + " ")
                    }),
                      let r = e.text.range(
                        of: "via=")
                else { return nil }
                return String(
                    e.text[r.upperBound...].prefix {
                        $0 != " "
                    })
            }
            // 回首页相先揭示（与 prime 同口径，
            // fix_carryover_adjudicate）：编
            // 辑器在席期间首页滚动位置/实现集
            // 不由本景掌控，面未实现不作呈现
            // 判读。揭示前先等会话收口锚落定
            // （关篇 deinit 的 pin end 记行可
            // 能迟于 closeStep 返回）。
            func proceed() {
                revealCoverFace(ctx) { ok in
                    out.assertions.append(a(
                        "cover_return_present",
                        ok && coverProbe() == .cover,
                        "cover hasImage + probe cover",
                        "probe="
                            + laneName(coverProbe())))
                    let tone = faceState(
                        "image.item", coverInstance,
                        "tone")
                    out.assertions.append(a(
                        "cover_return_tone",
                        toneNear(tone,
                                 UITestFixtureTemplate
                                    .bigTones[0]),
                        UITestFixtureTemplate
                            .bigTones[0],
                        tone ?? "none"))
                    let via = faceState(
                        "image.item", coverInstance,
                        "via")
                    let loadVia = sessionEndAnchor()
                        .flatMap {
                            returnLoadVia(after: $0)
                        }
                    if let loadVia {
                        out.assertions.append(a(
                            "cover_return_via",
                            loadVia == "cover",
                            "via=cover (return load)",
                            "via=\(loadVia)"
                                + " (return load)"))
                    } else {
                        out.assertions.append(a(
                            "cover_return_via",
                            true,
                            "no return load (image "
                                + "never left the face)",
                            "via=\(via ?? "none") "
                                + "first-load value"))
                    }
                    out.ok = out.assertions
                        .allSatisfy { $0.pass }
                    done(out)
                }
            }
            ctx.poll(timeoutMs: 5000) {
                sessionEndAnchor() != nil
            } done: { _ in
                proceed()
            }
        }
    }
}


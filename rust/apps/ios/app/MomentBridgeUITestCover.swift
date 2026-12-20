// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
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

    /// 探针全集数出夹具 fid 集（线 BU 锁行为
    /// 改判）：期望随夹具走，不复制 12 字面。
    static var probeTotal: Int {
        UITestFixtureTemplate.bigFids.count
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
                probeCount() == probeTotal
                    && faceState("image.block",
                                 ids.img, "hasImage")
                        == "true"
            } done: { ok in
                out.assertions.append(a(
                    "warm_all_resident", ok,
                    "probe \(probeTotal)/\(probeTotal) + block hasImage",
                    "probe=\(probeCount())/\(probeTotal)"))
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
                    && probeCount() == probeTotal
            } done: { ok in
                out.assertions.append(a(
                    "reentry_images_ready", ok,
                    "both hasImage + probe \(probeTotal)/\(probeTotal)",
                    "probe=\(probeCount())/\(probeTotal)"))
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
                "probe 0/\(probeTotal)", "probe=\(n)/12"))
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
                    && probeCount() == probeTotal
            } done: { ok in
                out.assertions.append(a(
                    "disk_repinned_all", ok,
                    "both hasImage + probe \(probeTotal)/\(probeTotal)",
                    "probe=\(probeCount())/\(probeTotal)"))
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


#endif

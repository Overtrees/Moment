// Bridge 测试面隔离（波次 2）：本文件仅在
// MOMENT_BRIDGE_TESTS 编译旗开启时编入（smoke/
// 桥验证包经 build-app2.sh 环境变量开启）；生产
// 包默认不定义该旗，本文件整面不进产物。
#if MOMENT_BRIDGE_TESTS
// ── 桥内 UI 自检驱动 · 封面桶场景族 ──
// 自 MomentBridgeUITestCover.swift 按作用拆分迁入（只移不改）；
// 驱动核心与注册表见 MomentBridgeUITest.swift。

import Foundation
import SwiftUI
import UIKit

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
#endif

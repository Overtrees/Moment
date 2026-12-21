// 首页网格列数景（2026-12-17 二列网格 SZ216 拆分）：仅 sim 构建编入。
import Foundation
import SwiftUI

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    /// 首页网格列数景（2026-12-17 二列网格，
    /// 2026-12-18 判定源改窗宽；同日平滑公式
    /// 改判）：满笔记首页落定后读窗尺寸（判
    /// 定源）、量测宽（nav.homeW，安全区内
    /// 宽）与 nav 派生，按平滑公式独立判读
    /// wide/cols/cap/cardW，写 audit 行供 CI
    /// 断言。公式：≥1600 五列；Duo 展开横
    /// （duoRail 宽>高）与 iPad 横屏（pad 宽
    /// >高）形态谓词强制四列；余 ≥1130 四
    /// 列、余三列；三列容器封顶 856（卡宽
    /// 上限 260）、余 1240。手机横屏须
    /// cols=3；Duo 展开竖 669 须 cols=3、
    /// 展开横 951 须 cols=4 f4=1；iPad 横
    /// 须 f4=1；折叠 466 须单列。
    func openHomeGridColsScene() {
        openHomeManyScene()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 3.0) { [self] in
            let win = UIApplication.shared.windows
                .first(where: { $0.isKeyWindow })
                ?? UIApplication.shared.windows.first
            let s = win?.bounds.size ?? .zero
            let mw = nav.homeW
            let land = s.width > s.height
                && s.height <= 560
            let expectWide = s.width >= 600 || land
            // 独立判读：设备事实（idiom/形态/窗
            // 尺寸）重算平滑公式，不读产品派生。
            let forced = (s.width > s.height)
                && (UIDevice.current
                    .userInterfaceIdiom == .pad
                    || DuoChrome.shared.homeForm
                        == .duoRail)
            let expectCols = s.width >= 1600 ? 5
                : (forced ? 4
                    : (s.width >= 1130 ? 4 : 3))
            let expectCap: CGFloat =
                expectCols == 3 ? 856 : 1240
            // 手机横屏预留独立重算：中心线 48
            // + 半钮 28 + 间隙 14 = 90（预留随
            // 中心线反推，旧写死静态量已退役）。
            let trailPad: CGFloat = land
                ? DuoChrome.railCenterFromTrailing
                    + 28 + 14 : 24
            let contentW = min(mw, expectCap)
                - 24 - trailPad
            let cardW = expectWide
                ? (contentW
                    - CGFloat(expectCols - 1) * 14)
                    / CGFloat(expectCols)
                : 0
            let duo = DuoChrome.shared
            // 形态期望（Duo 展开竖入栏锁）：手机
            // 横屏 phoneLandscapeRail；系统竖栏
            // （safeR≥60）或展开竖签名（竖屏宽
            // 600–767、高≤1024、顶安全区≥40）
            // duoRail；余 inline。旧判定展开竖
            // form=inline 即红（负对照）。
            let duoP = s.height > s.width
                && s.width >= 600 && s.width < 768
                && s.height <= 1024
                && duo.insets.top >= 40
                && duo.insets.trailing < 60
            let expectForm = land
                ? "phoneLandscapeRail"
                : (duo.insets.trailing >= 60 || duoP
                   ? "duoRail" : "inline")
            let pass = nav.homeWide == expectWide
                && (!expectWide
                    || nav.homeCols == expectCols)
                && (!land || nav.homeCols == 3)
                && (!expectWide
                    || DuoChrome.shared
                        .gridContainerCap == expectCap)
                && (!expectWide || expectCols != 3
                    || cardW <= 260.5)
                && duo.homeForm.rawValue == expectForm
            let line = "grid-cols"
                + " \(pass ? "PASS" : "FAIL")"
                + " w=\(Int(s.width))"
                + " h=\(Int(s.height))"
                + " mw=\(Int(mw))"
                + " land=\(land ? 1 : 0)"
                + " wide=\(nav.homeWide ? 1 : 0)"
                + " cols=\(nav.homeCols)"
                + " expectWide=\(expectWide ? 1 : 0)"
                + " expectCols=\(expectCols)"
                + " cap=\(Int(expectCap))"
                + " f4=\(forced ? 1 : 0)"
                + " cardW=\(String(format: "%.1f", cardW))"
                + " form=\(duo.homeForm.rawValue)"
                + " expectForm=\(expectForm)"
                + " safeT=\(Int(duo.insets.top))"
                + " safeB=\(Int(duo.insets.bottom))"
                + " safeL=\(Int(duo.insets.leading))"
                + " safeR=\(Int(duo.insets.trailing))"
                + "\nDONE"
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask).first
            if let dir {
                try? line.write(
                    to: dir.appendingPathComponent(
                        "audit-md-home-grid-cols.txt"),
                    atomically: true,
                    encoding: .utf8)
            }
        }
    }

    /// 滚动判别景（线 V 判别账 E 节续）：网格
    /// HID 滚 / 程序化偏移 / List HID 滚三路
    /// 对照，snap 直读最大滚动视图偏移与 pan
    /// 状态，分 A-deep（HID pan 不咬合）与
    /// D（网格 ScrollView pan 产品缺陷）。
    func openHomeScrollDiscScene() {
        DiagLog.shared.setTraceEnabled(true)
        var lines: [String] = []
        func flush(done: Bool = false) {
            var out = lines
            if done { out.append("DONE") }
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask).first
            if let dir {
                try? out.joined(separator: "\n")
                    .write(
                        to: dir.appendingPathComponent(
                            "audit-md-home-scroll-disc.txt"),
                        atomically: true,
                        encoding: .utf8)
            }
        }
        func largestSV() -> UIScrollView? {
            guard let win = UIApplication.shared
                .windows.first(where: {
                    $0.isKeyWindow
                }) else { return nil }
            var best: UIScrollView?
            var bestArea: CGFloat = -1
            func visit(_ v: UIView) {
                if let sv = v as? UIScrollView {
                    let a = sv.bounds.width
                        * sv.bounds.height
                    if a > bestArea {
                        bestArea = a
                        best = sv
                    }
                }
                for s in v.subviews { visit(s) }
            }
            visit(win)
            return best
        }
        if let ws = UIApplication.shared
            .connectedScenes.compactMap({
                $0 as? UIWindowScene
            }).first {
            ws.requestGeometryUpdate(
                .iOS(interfaceOrientations:
                        .landscapeRight)) { _ in }
        }
        openHomeManyScene()
        var tick = 0
        var phase = "A"
        var bStartTick = 0
        var aMin = CGFloat.greatestFiniteMagnitude
        var aMax = -CGFloat.greatestFiniteMagnitude
        var cMin = CGFloat.greatestFiniteMagnitude
        var cMax = -CGFloat.greatestFiniteMagnitude
        var progBefore: CGFloat = -9999
        var progAfter: CGFloat = -9999
        var panSeenA = 0
        var panSeenC = 0
        var publishedA = false
        var publishedC = false
        var cPublishTick = 0
        var aPublishTick = 0
        // grid 相位落定账（线 CS-①）：发布
        // 前帧/内容高连续稳定计数，旋转+
        // 网格重排未落定时不发布（旧式
        // tick>40 一次性发布，帧在重排相位
        // 中 workflow 即起滑、pan 未咬合
        // 误红）。
        var aStable = 0
        var aLastFrame: CGRect?
        var aLastCH: CGFloat = -1
        var lastSnap = ""
        func excursion(_ lo: CGFloat,
                       _ hi: CGFloat) -> Int {
            guard lo != .greatestFiniteMagnitude,
                  hi != -.greatestFiniteMagnitude
            else { return -1 }
            return Int(hi - lo)
        }
        func snap() -> String {
            let sv = largestSV()
            let off = sv?.contentOffset.y ?? -9999
            let pan = sv?.panGestureRecognizer
                .state.rawValue ?? -1
            let panEn = sv?.panGestureRecognizer
                .isEnabled == true ? 1 : 0
            let scrollEn = sv?.isScrollEnabled
                == true ? 1 : 0
            let recN = sv?.gestureRecognizers?
                .count ?? -1
            let hPan = sv?.gestureRecognizers?
                .first {
                    $0 is UIPanGestureRecognizer
                        && $0 !== sv?.panGestureRecognizer
                }?.state.rawValue ?? -1
            let wide = nav.homeWide ? 1 : 0
            let tgtY = Int(rowFrameStore
                .frames["sim-many-3"]?.midY ?? -1)
            return "scrolldisc snap tick=\(tick)"
                + " phase=\(phase)"
                + " svOff=\(Int(off))"
                + " svCH=\(Int(sv?.contentSize.height ?? -1))"
                + " pan=\(pan)"
                + " panEn=\(panEn)"
                + " scrollEn=\(scrollEn)"
                + " recN=\(recN)"
                + " hPan=\(hPan)"
                + " scrollOff=\(Int(nav.scroll.offset))"
                + " tgtY=\(tgtY)"
                + " wide=\(wide)"
                + " form=\(duo.homeForm.rawValue)"
        }
        func poll() {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.1) { [self] in
                tick += 1
                let sv = largestSV()
                let off = sv?.contentOffset.y
                    ?? -9999
                let pan = sv?.panGestureRecognizer
                    .state.rawValue ?? -1
                if phase == "A" {
                    // 偏移账锚发布拍（线 CS-①）：
                    // 发布前偏移含旋转/重排瞬态，
                    // 不入 HID 偏移账。
                    if publishedA,
                       tick > aPublishTick + 5,
                       off > -9000 {
                        aMin = min(aMin, off)
                        aMax = max(aMax, off)
                    }
                    if pan == 1 || pan == 2 {
                        panSeenA = 1
                    }
                    // grid 相位落定门（线 CS-①）：
                    // homeWide 在位 ∧ pan 已挂载
                    // 可用 ∧ 靶帧与内容高连续 3
                    // 拍漂移 ≤1pt 才发布；相位未
                    // 落定不发布、偏移账不起。
                    if !publishedA, nav.homeWide,
                       sv?.panGestureRecognizer
                           .isEnabled == true,
                       sv?.isScrollEnabled == true,
                       let f = rowFrameStore
                           .frames["sim-many-3"] {
                        let ch = sv?.contentSize
                            .height ?? -1
                        if let lf = aLastFrame,
                           abs(f.midX - lf.midX)
                               <= 1,
                           abs(f.midY - lf.midY)
                               <= 1,
                           abs(ch - aLastCH) <= 1 {
                            aStable += 1
                        } else {
                            aStable = 0
                        }
                        aLastFrame = f
                        aLastCH = ch
                        if aStable >= 3 {
                            publishedA = true
                            aPublishTick = tick
                            let win = UIApplication
                                .shared.windows
                                .first(where: {
                                    $0.isKeyWindow
                                })?.bounds ?? .zero
                            lines.append(
                                "scrolldisc phaseA"
                                + " x=\(Int(f.midX))"
                                + " y=\(Int(f.midY))"
                                + " winW=\(Int(win.width))"
                                + " winH=\(Int(win.height))"
                                + " settleTick=\(tick)")
                            flush()
                        }
                    } else if !publishedA {
                        aStable = 0
                        aLastFrame = nil
                    }
                    // A 段收口锚发布拍（线 CS-①）：
                    // 驱动按映射轮试（win/rotA/
                    // rotB）逐试查 pan 账，窗须覆
                    // 盖三试：pan 已咬合且偏移
                    // ≥100 后留 150 拍收口，未咬
                    // 合留至发布后 500 拍，硬上限
                    // 1000 拍防无界。
                    if (publishedA
                        && ((panSeenA == 1
                            && excursion(aMin, aMax)
                                >= 100
                            && tick
                                >= aPublishTick + 150)
                            || tick
                                >= aPublishTick + 500))
                        || tick >= 1000 {
                        phase = "B"
                        bStartTick = tick
                        lines.append(
                            "scrolldisc phaseB"
                            + " aExcursion="
                            + "\(excursion(aMin, aMax))"
                            + " panSeenA=\(panSeenA)")
                        flush()
                    }
                } else if phase == "B" {
                    // B 段拍位相对化（线 CS-①）：
                    // A 段收口拍随落定门浮动，绝
                    // 对拍位（旧 470/500）会被浮
                    // 动收口跳过；认入段后相对拍。
                    if tick == bStartTick + 20,
                       let sv {
                        progBefore = off
                        sv.setContentOffset(
                            CGPoint(x: 0,
                                    y: off + 200),
                            animated: false)
                        lines.append(
                            "scrolldisc progset"
                            + " before=\(Int(off))")
                        flush()
                    }
                    if tick == bStartTick + 50 {
                        progAfter = off
                        phase = "C"
                        lines.append(
                            "scrolldisc phaseC"
                            + " progDelta="
                            + "\(Int(progAfter - progBefore))")
                        flush()
                        if let ws = UIApplication
                            .shared.connectedScenes
                            .compactMap({
                                $0 as? UIWindowScene
                            }).first {
                            ws.requestGeometryUpdate(
                                .iOS(interfaceOrientations:
                                        .portrait)) { _ in }
                        }
                    }
                } else {
                    if publishedC,
                       tick > cPublishTick + 40,
                       off > -9000 {
                        cMin = min(cMin, off)
                        cMax = max(cMax, off)
                    }
                    if pan == 1 || pan == 2 {
                        panSeenC = 1
                    }
                    if !publishedC, !nav.homeWide {
                        publishedC = true
                        cPublishTick = tick
                        let win = UIApplication
                            .shared.windows.first(
                                where: {
                                    $0.isKeyWindow
                                })?.bounds ?? .zero
                        lines.append(
                            "scrolldisc targetC"
                            + " winW=\(Int(win.width))"
                            + " winH=\(Int(win.height))")
                        flush()
                    }
                    // C 段收口相对化（线 CS-①）：
                    // 发布后留 ≥250 拍供 workflow
                    // 两滑，硬上限防无界。
                    if (publishedC
                        && tick
                            >= cPublishTick + 250)
                        || tick >= 1700 {
                        lines.append(
                            "scrolldisc verdict"
                            + " gridHidExcursion="
                            + "\(excursion(aMin, aMax))"
                            + " gridPanSeen=\(panSeenA)"
                            + " progDelta="
                            + "\(Int(progAfter - progBefore))"
                            + " listHidExcursion="
                            + "\(excursion(cMin, cMax))"
                            + " listPanSeen=\(panSeenC)")
                        lines.append(snap())
                        flush(done: true)
                        return
                    }
                }
                let s = snap()
                if tick % 5 == 0, s != lastSnap {
                    lines.append(s)
                    lastSnap = s
                    flush()
                }
                poll()
            }
        }
        poll()
    }
}
#endif

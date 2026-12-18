// 首页网格列数景（2026-12-17 二列网格 SZ216 拆分）：仅 sim 构建编入。
import Foundation
import SwiftUI

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    /// 首页网格列数景（2026-12-17 二列网格）：
    /// 满笔记首页落定后读窗尺寸与 nav 派生，
    /// 按公式（宽≥600 或横屏 h≤560 入网格；
    /// ≥1100 四列、≥768 三列、余二列）判读
    /// wide/cols，写 audit 行供 CI 断言。Duo
    /// 展开竖 669 须 cols=2；折叠 466 须单列。
    func openHomeGridColsScene() {
        openHomeManyScene()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 3.0) { [self] in
            let win = UIApplication.shared.windows
                .first(where: { $0.isKeyWindow })
                ?? UIApplication.shared.windows.first
            let s = win?.bounds.size ?? .zero
            let expectWide = s.width >= 600
                || (s.width > s.height
                    && s.height <= 560)
            let expectCols = s.width >= 1100 ? 4
                : (s.width >= 768 ? 3 : 2)
            let pass = nav.homeWide == expectWide
                && (!expectWide
                    || nav.homeCols == expectCols)
            let line = "grid-cols"
                + " \(pass ? "PASS" : "FAIL")"
                + " w=\(Int(s.width))"
                + " h=\(Int(s.height))"
                + " wide=\(nav.homeWide ? 1 : 0)"
                + " cols=\(nav.homeCols)"
                + " expectWide=\(expectWide ? 1 : 0)"
                + " expectCols=\(expectCols)"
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

    /// 网格卡左滑/长按景（线 V）：与竖屏 List
    /// 原生 swipeActions 一比一对齐判读——半程
    /// 回弹、过半吸附开（揭示宽 148 实测）、
    /// 左滑置顶/删除、长按多选、flick 开、点
    /// 按收起、滚动收起、单开互斥、过拖不删
    /// 除、吸附动画时长量级。景发布卡片实测帧
    /// 靶并轮询模型/Diag 落账，workflow 以
    /// idb 真拖拽/真长按/真滚动 + AX 树判读。
    /// 旧口径（无左滑、长按出菜单）阶段 1 恒
    /// 超时红。
    func openHomeGridSwipeScene(portrait: Bool) {
        DiagLog.shared.setTraceEnabled(true)
        let file = portrait
            ? "home-grid-swipe-portrait"
            : "home-grid-swipe"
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
                            "audit-md-\(file).txt"),
                        atomically: true,
                        encoding: .utf8)
            }
        }
        func has(_ needle: String) -> Bool {
            DiagLog.shared.today.contains {
                $0.text.contains(needle)
            }
        }
        func hasCount(_ needle: String) -> Int {
            DiagLog.shared.today.filter {
                $0.text.contains(needle)
            }.count
        }
        // 最大滚动视图直读（判别用）：键窗子
        // 树内面积最大 UIScrollView 的偏移/
        // 内距/界高/内容高与滚动视图计数。
        func svProbe() -> (off: CGFloat,
                           inset: CGFloat,
                           h: CGFloat, ch: CGFloat,
                           n: Int) {
            guard let win = UIApplication.shared
                .windows.first(where: {
                    $0.isKeyWindow
                }) else {
                return (-9999, -9999, -1, -1, 0)
            }
            var best: UIScrollView?
            var bestArea: CGFloat = -1
            var count = 0
            func visit(_ v: UIView) {
                if let sv = v as? UIScrollView {
                    count += 1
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
            guard let sv = best else {
                return (-9999, -9999, -1, -1, count)
            }
            return (sv.contentOffset.y,
                    sv.adjustedContentInset.top,
                    sv.bounds.height,
                    sv.contentSize.height, count)
        }
        // 阶段 8 入口滚回复位：阶段 7 纵滚后
        // 靶行移出屏外，程序化回落至阶段 1
        // 同偏移（360）使靶发布成立；阶段 8
        // 判读仍走真左滑与 Diag 计数。
        func scrollGridHome() {
            guard let win = UIApplication.shared
                .windows.first(where: {
                    $0.isKeyWindow
                }) else { return }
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
            // 先以当前偏移落定杀惯性（减速中直
            // 接改偏移会保留速度、停设后偏移
            // 回升），再回落 360。
            if let sv = best {
                sv.setContentOffset(
                    sv.contentOffset,
                    animated: false)
                sv.setContentOffset(
                    CGPoint(x: 0, y: 360),
                    animated: false)
            }
        }
        // 回弹逐试扫描：Diag 有序序列中找
        // axis=1 id=sim-many-0 行，其后首个
        // settled id=sim-many-0 行之前无 open
        // id=sim-many-0、无 multi enter
        // id=sim-many-0，即该试半程回弹成立。
        func reboundCleanTry() -> Bool {
            let ev = DiagLog.shared.today
            var i = 0
            while i < ev.count {
                guard ev[i].text.contains(
                    "HOME grid swipe axis=1"
                    + " id=sim-many-0") else {
                    i += 1
                    continue
                }
                var j = i + 1
                var clean = false
                while j < ev.count {
                    let t = ev[j].text
                    if t.contains(
                        "HOME grid swipe open"
                        + " id=sim-many-0")
                        || t.contains(
                            "APP multi enter"
                            + " id=sim-many-0") {
                        break
                    }
                    if t.contains(
                        "HOME grid swipe settled"
                        + " id=sim-many-0") {
                        clean = true
                        break
                    }
                    j += 1
                }
                if clean { return true }
                i += 1
            }
            return false
        }
        func settledMs() -> [Int] {
            DiagLog.shared.today.compactMap { e in
                guard e.text.contains(
                    "HOME grid swipe settled"),
                      let r = e.text.range(
                        of: "ms=") else { return nil }
                let tail = e.text[r.upperBound...]
                return Int(tail.prefix(
                    while: { $0.isNumber }))
            }
        }
        func snap(_ phase: Int) -> String {
            let m0 = library.memos.first {
                $0.id == "sim-many-0"
            }
            let alive1 = library.memos.contains {
                $0.id == "sim-many-1"
            }
            let alive2 = library.memos.contains {
                $0.id == "sim-many-2"
            }
            let tgtY = Int(rowFrameStore.frames[
                targetIdForSnap(phase)]?.midY ?? -1)
            return "gridswipe snap phase=\(phase)"
                + " multi="
                + "\(multiSelect.active ? 1 : 0)"
                + " sel=\(multiSelect.selection.count)"
                + " pin0=\(m0?.pinned == true ? 1 : 0)"
                + " alive1=\(alive1 ? 1 : 0)"
                + " alive2=\(alive2 ? 1 : 0)"
                // 滚动判别字段（线 V 判别账 E 节）：
                // scrollOff=探针发布距顶量、attach=
                // 探针挂载行数、reveal=当前揭示卡；
                // 与 tgtY（网格真滚动独立证人）合读
                // 分 A 派发/B 仲裁/C 探针未挂网格。
                + " scrollOff="
                + "\(Int(nav.scroll.offset))"
                + " attach="
                + "\(hasCount("APP home scrollprobe attach"))"
                + " reveal="
                + "\(multiSelect.gridRevealId ?? "nil")"
                // 直读最大滚动视图真值（线 V 判别
                // 轮二补）：与探针发布值对读分
                // C 探针挂错/僵死 vs pan 未动。
                + " svOff=\(Int(svProbe().off))"
                + " svInset=\(Int(svProbe().inset))"
                + " svH=\(Int(svProbe().h))"
                + " svCH=\(Int(svProbe().ch))"
                + " svN=\(svProbe().n)"
                + " settled=\(settledMs())"
                + " lastSwipe="
                + (DiagLog.shared.today.last {
                    $0.text.contains("HOME grid swipe")
                }?.text ?? "none")
                + " tgtY=\(tgtY)"
                + " cols=\(nav.homeCols)"
                + " form=\(duo.homeForm.rawValue)"
        }
        if !portrait,
           let ws = UIApplication.shared
               .connectedScenes.compactMap({
                   $0 as? UIWindowScene
               }).first {
            ws.requestGeometryUpdate(
                .iOS(interfaceOrientations:
                        .landscapeRight)) { _ in }
        }
        openHomeManyScene()
        var phase = 1
        var published = false
        var publishedB = false
        var open3AtB = -1
        var close2AtB = -1
        var lastFrame: CGRect?
        var stable = 0
        var lastSnap = ""
        // 帧通道兜底：注册对账摘行会清帧而
        // 视图仍在屏（GeometryReader 不重发
        // onAppear），靶发布认末知帧兜底。
        var lastKnown: [String: CGRect] = [:]
        func targetId() -> String {
            switch phase {
            case 1, 2: return "sim-many-0"
            case 3: return "sim-many-1"
            case 4: return "sim-many-2"
            case 5, 6: return "sim-many-3"
            // 阶段 7–10 认同行在屏卡 2/3
            // 判读（Diag 决策行计数），不
            // 依赖滚入屏外行（派发面收敛）。
            case 7: return "sim-many-3"
            case 8: return publishedB
                ? "sim-many-3" : "sim-many-2"
            case 9: return "sim-many-3"
            default: return "sim-many-2"
            }
        }
        func targetIdForSnap(_ p: Int) -> String {
            switch p {
            case 1, 2: return "sim-many-0"
            case 3: return "sim-many-1"
            case 4: return "sim-many-2"
            case 5, 6: return "sim-many-3"
            case 7: return "sim-many-3"
            case 8: return "sim-many-2"
            case 9: return "sim-many-3"
            default: return "sim-many-2"
            }
        }
        func advance(_ verdict: String) {
            lines.append(verdict)
            phase += 1
            if phase == 8 { scrollGridHome() }
            published = false
            publishedB = false
            stable = 0
            lastFrame = nil
            flush()
        }
        func poll(_ left: Int) {
            if left <= 0 {
                lines.append(
                    "gridswipe FAIL timeout"
                    + " phase=\(phase)")
                lines.append(snap(phase))
                flush(done: true)
                return
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.5) { [self] in
                let s = snap(phase)
                if s != lastSnap {
                    lines.append(s)
                    lastSnap = s
                    flush()
                }
                let pin0 = library.memos.first(
                    where: {
                        $0.id == "sim-many-0"
                    })?.pinned == true
                let alive1 = library.memos.contains(
                    where: { $0.id == "sim-many-1" })
                let alive2 = library.memos.contains(
                    where: { $0.id == "sim-many-2" })
                switch phase {
                case 1:
                    // 误入多选即退出续试（长按判读
                    // 由阶段 4 承担，同阶段 2 口径）。
                    if multiSelect.active {
                        exitMultiSelect()
                    }
                    // 回弹逐试账（线 V 判别轮修）：
                    // 一次 axis=1 拖拽至其 settled
                    // 间无 open、无 multi enter 即
                    // 半程回弹成立。旧历史门
                    // !has(multi enter) 一旦误入
                    // 多选永久封死，后续干净试
                    // 亦判不了（50283278912 实证）。
                    if pin0, reboundCleanTry() {
                        advance(
                            "gridswipe rebound PASS")
                    }
                case 2:
                    // 慢拖派发偶发误入多选（触点
                    // 驻留）：阶段 2 起点退出，长按
                    // 进多选仍由阶段 4 真长按判读。
                    if multiSelect.active {
                        exitMultiSelect()
                    }
                    if !pin0 {
                        if has("HOME grid swipe open"
                               + " id=sim-many-0"
                               + " w=148") {
                            advance(
                                "gridswipe pin PASS")
                        } else {
                            lines.append(
                                "gridswipe pin FAIL"
                                + " width")
                            flush(done: true)
                            return
                        }
                    }
                case 3:
                    if !alive1 {
                        advance(
                            "gridswipe delete PASS")
                    }
                case 4:
                    if multiSelect.active,
                       multiSelect.selection
                           .contains("sim-many-2") {
                        advance(
                            "gridswipe multi PASS")
                        exitMultiSelect()
                    }
                case 5:
                    if has("HOME grid swipe open"
                           + " id=sim-many-3") {
                        advance(
                            "gridswipe flick PASS")
                    }
                case 6:
                    if has("HOME grid swipe close"
                           + " id=sim-many-3") {
                        advance(
                            "gridswipe tapclose PASS")
                    }
                case 7:
                    // 滚入派发误入多选同阶段 2
                    // 口径退出（长按判读已由阶段
                    // 4 承担）。
                    if multiSelect.active {
                        exitMultiSelect()
                    }
                    // Diag 计数判读：卡 3 第二次
                    // open（阶段 5 flick 为一）后
                    // 第二次 close（阶段 6 点按为
                    // 一）即滚动收起成立。
                    if hasCount("HOME grid swipe open"
                           + " id=sim-many-3") >= 2,
                       hasCount("HOME grid swipe close"
                           + " id=sim-many-3") >= 2 {
                        advance(
                            "gridswipe scrollclose"
                            + " PASS")
                    }
                case 8:
                    // 全程逐轮滚回复位：阶段 7 上滚
                    // 惯性速度在减速中保留、停设后
                    // 偏移回升至靶行离屏；逐轮回落
                    // 360 直至互斥推进（偏移已在
                    // 360 时落定无变化、不误收揭示）。
                    scrollGridHome()
                    // 互斥判读认 B 靶后的新事件：
                    // 历史 open 计数（阶段 7 重开）
                    // 不得冒充互斥开卡 3。
                    if publishedB,
                       hasCount("HOME grid swipe open"
                           + " id=sim-many-3")
                           > open3AtB,
                       hasCount("HOME grid swipe close"
                           + " id=sim-many-2")
                           > close2AtB {
                        advance(
                            "gridswipe mutex PASS")
                    } else if has(
                        "HOME grid swipe open"
                        + " id=sim-many-2"),
                        published, !publishedB {
                        publishedB = true
                        published = false
                        stable = 0
                        lastFrame = nil
                        open3AtB = hasCount(
                            "HOME grid swipe open"
                            + " id=sim-many-3")
                        close2AtB = hasCount(
                            "HOME grid swipe close"
                            + " id=sim-many-2")
                    }
                case 9:
                    if hasCount("HOME grid swipe close"
                           + " id=sim-many-3") >= 3 {
                        advance(
                            "gridswipe close3 PASS")
                    }
                default:
                    if hasCount("HOME grid swipe open"
                           + " id=sim-many-2") >= 2,
                       alive2 {
                        lines.append(
                            "gridswipe overdrag PASS")
                        let ms = settledMs()
                        let okMs = ms.contains {
                            $0 >= 120 && $0 <= 700
                        }
                        lines.append(
                            "gridswipe anim"
                            + (okMs ? " PASS" : " FAIL")
                            + " ms=\(ms)")
                        flush(done: true)
                        return
                    }
                }
                if let cur = rowFrameStore
                    .frames[targetId()] {
                    lastKnown[targetId()] = cur
                }
                // 末知帧兜底防陈旧：重排后目标帧
                // 缺失而末知帧中心已被另一卡活帧
                // 覆盖时，末知帧已陈旧，不发布
                // （驱动会滑错卡）。
                let liveF = rowFrameStore
                    .frames[targetId()]
                let staleFallback = liveF == nil
                    && (lastKnown[targetId()].map {
                        lk in
                        rowFrameStore.frames.contains {
                            $0.key != targetId()
                                && $0.value.contains(
                                    CGPoint(
                                        x: lk.midX,
                                        y: lk.midY))
                        }
                    } ?? false)
                if !published, nav.homeWide,
                   !staleFallback,
                   let f = liveF
                       ?? lastKnown[targetId()] {
                    let win = UIApplication.shared
                        .windows.first(where: {
                            $0.isKeyWindow
                        })?.bounds ?? .zero
                    // B 靶认部分可见：惯性落定后靶
                    // 卡中心可贴近顶边（仍在卡面
                    // 内可滑），不滚回误收卡 2 揭示。
                    let minY: CGFloat =
                        (phase == 8 && publishedB)
                        ? 0 : 60
                    let onScreen = f.midX > 0
                        && f.midX < win.width
                        && f.midY > minY
                        && f.midY < win.height - 20
                    if onScreen {
                        if f == lastFrame {
                            stable += 1
                        } else {
                            stable = 0
                            lastFrame = f
                        }
                        if stable >= 3 {
                            published = true
                            let tag = phase == 8
                                && publishedB
                                ? "target8b"
                                : "target\(phase)"
                            // 卡间隙靶（线 V 判别账 E
                            // 节）：卡 2/3 同行帧间隙中
                            // 心，非卡面起手滚动判别
                            // B（卡面仲裁取消 pan）用；
                            // 帧缺失记 -1，驱动回落卡面。
                            let f2 = rowFrameStore
                                .frames["sim-many-2"]
                            let f3 = rowFrameStore
                                .frames["sim-many-3"]
                            let gapX = (f2 != nil
                                && f3 != nil)
                                ? Int((f2!.maxX
                                    + f3!.minX) / 2)
                                : -1
                            let gapY = f3 != nil
                                ? Int(f3!.midY) : -1
                            // 行间隙带中心（判别轮二
                            // 补）：行底 +7，起手点在
                            // 行间隙带内、触点始于非
                            // 卡面（揭示面 offset 命中
                            // 区不覆盖行间隙带）。
                            let bandY = f3 != nil
                                ? Int(f3!.maxY) + 7 : -1
                            lines.append(
                                "gridswipe \(tag) id="
                                + "\(targetId())"
                                + " x=\(Int(f.midX))"
                                + " y=\(Int(f.midY))"
                                + " gapX=\(gapX)"
                                + " gapY=\(gapY)"
                                + " bandY=\(bandY)"
                                + " winW="
                                + "\(Int(win.width))"
                                + " winH="
                                + "\(Int(win.height))"
                                + " cols="
                                + "\(nav.homeCols)"
                                + " form="
                                + duo.homeForm.rawValue)
                            flush()
                        }
                    }
                }
                poll(left - 1)
            }
        }
        poll(900)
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
                    if tick > 30, off > -9000 {
                        aMin = min(aMin, off)
                        aMax = max(aMax, off)
                    }
                    if pan == 1 || pan == 2 {
                        panSeenA = 1
                    }
                    if !publishedA, tick > 40,
                       nav.homeWide,
                       let f = rowFrameStore
                           .frames["sim-many-3"] {
                        publishedA = true
                        let win = UIApplication
                            .shared.windows.first(
                                where: {
                                    $0.isKeyWindow
                                })?.bounds ?? .zero
                        lines.append(
                            "scrolldisc phaseA"
                            + " x=\(Int(f.midX))"
                            + " y=\(Int(f.midY))"
                            + " winW=\(Int(win.width))"
                            + " winH=\(Int(win.height))")
                        flush()
                    }
                    if tick >= 450 {
                        phase = "B"
                        lines.append(
                            "scrolldisc phaseB"
                            + " aExcursion="
                            + "\(excursion(aMin, aMax))"
                            + " panSeenA=\(panSeenA)")
                        flush()
                    }
                } else if phase == "B" {
                    if tick == 470, let sv {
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
                    if tick == 500 {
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
                    if tick >= 950 {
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

    /// 竖屏 List 左滑/长按回归景（线 V）：长按
    /// 进多选（真长按）→ 景内退出 → 左滑删除
    /// → 左滑置顶。workflow 以 idb 真长按/真滑
    /// 动 + AX 树点按左滑钮，景内轮询模型落账。
    func openHomeListSwipeScene() {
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
                            "audit-md-home-list-swipe"
                            + ".txt"),
                        atomically: true,
                        encoding: .utf8)
            }
        }
        func snap(_ phase: Int) -> String {
            let m1 = library.memos.first {
                $0.id == "sim-many-1"
            }
            let alive0 = library.memos.contains {
                $0.id == "sim-many-0"
            }
            return "listswipe snap phase=\(phase)"
                + " multi="
                + "\(multiSelect.active ? 1 : 0)"
                + " sel=\(multiSelect.selection.count)"
                + " alive0=\(alive0 ? 1 : 0)"
                + " pin1=\(m1?.pinned == true ? 1 : 0)"
                + " wide=\(nav.homeWide ? 1 : 0)"
        }
        openHomeManyScene()
        if let i = library.memos.firstIndex(
            where: { $0.id == "sim-many-1" }) {
            library.memos[i].pinned = false
            library.touchMemos()
        }
        var phase = 1
        var published = false
        var lastFrame: CGRect?
        var stable = 0
        var lastSnap = ""
        var exited = false
        func targetId() -> String {
            phase == 3 ? "sim-many-1" : "sim-many-0"
        }
        func poll(_ left: Int) {
            if left <= 0 {
                lines.append(
                    "listswipe FAIL timeout"
                    + " phase=\(phase)")
                lines.append(snap(phase))
                flush(done: true)
                return
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.5) { [self] in
                let s = snap(phase)
                if s != lastSnap {
                    lines.append(s)
                    lastSnap = s
                    flush()
                }
                if phase == 1, multiSelect.active,
                   multiSelect.selection
                       .contains("sim-many-0") {
                    lines.append(
                        "listswipe longpress PASS")
                    flush()
                    if !exited {
                        exited = true
                        DispatchQueue.main.asyncAfter(
                            deadline: .now() + 1) {
                            exitMultiSelect()
                            phase = 2
                            published = false
                            stable = 0
                            lastFrame = nil
                            lines.append(
                                "listswipe exited")
                            flush()
                        }
                    }
                } else if phase == 2,
                          !library.memos.contains(
                            where: {
                                $0.id == "sim-many-0"
                            }) {
                    lines.append(
                        "listswipe swipe-delete PASS")
                    phase = 3
                    published = false
                    stable = 0
                    lastFrame = nil
                    flush()
                } else if phase == 3,
                          library.memos.first(where: {
                              $0.id == "sim-many-1"
                          })?.pinned == true {
                    lines.append(
                        "listswipe swipe-pin PASS")
                    flush(done: true)
                    return
                }
                // 靶未发布前滚回顶部：共享种子场景
                // 程序化偏移 360 会把首行靶推出
                // 屏外（列表形态靶行在顶部）。
                if !published, !nav.homeWide,
                   let win = UIApplication.shared
                       .windows.first(where: {
                           $0.isKeyWindow
                       }) {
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
                        for s in v.subviews {
                            visit(s)
                        }
                    }
                    visit(win)
                    if let sv = best {
                        sv.setContentOffset(
                            CGPoint(
                                x: 0,
                                y: -sv
                                    .adjustedContentInset
                                    .top),
                            animated: false)
                    }
                }
                if !published, !nav.homeWide,
                   let f = rowFrameStore
                       .frames[targetId()] {
                    let win = UIApplication.shared
                        .windows.first(where: {
                            $0.isKeyWindow
                        })?.bounds ?? .zero
                    let onScreen = f.midX > 0
                        && f.midX < win.width
                        && f.midY > 80
                        && f.midY < win.height - 40
                    if onScreen {
                        if f == lastFrame {
                            stable += 1
                        } else {
                            stable = 0
                            lastFrame = f
                        }
                        if stable >= 3 {
                            published = true
                            lines.append(
                                "listswipe target"
                                + "\(phase) id="
                                + "\(targetId())"
                                + " x=\(Int(f.midX))"
                                + " y=\(Int(f.midY))"
                                + " winW="
                                + "\(Int(win.width))"
                                + " winH="
                                + "\(Int(win.height))")
                            flush()
                        }
                    }
                }
                poll(left - 1)
            }
        }
        poll(480)
    }

}
#endif

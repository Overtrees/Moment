// 首页网格列数景（2026-12-17 二列网格 SZ216 拆分）：仅 sim 构建编入。
import Foundation
import SwiftUI

#if MOMENT_SIM_SCREENSHOTS

extension ListView {
    /// 网格卡左滑/长按景（线 V）：与竖屏 List
    /// 原生 swipeActions 同口径判读——半程
    /// 回弹、过半吸附开（动态钮径/揭示宽/
    /// 占宽比实测，线 AJ）、左滑置顶/删除、
    /// 长按多选、flick 开、点按收起、滚动
    /// 收起、单开互斥、过拖不删除、吸附动画
    /// 时长量级。景发布卡片实测帧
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
        func largestGridScrollView()
            -> UIScrollView? {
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
        func scrollGridHome() {
            // 先以当前偏移落定杀惯性（减速中直
            // 接改偏移会保留速度、停设后偏移
            // 回升），再回落 360 把靶行带回帧
            // 通道范围；全可见落位由发布门
            // scrollGridTargetIntoView 按实测
            // 帧收口，不认固定偏移自证。
            if let sv = largestGridScrollView() {
                sv.setContentOffset(
                    sv.contentOffset,
                    animated: false)
                sv.setContentOffset(
                    CGPoint(x: 0, y: 360),
                    animated: false)
            }
        }
        // 靶卡滚入全可见（191 定因）：固定偏移
        // 360 下首行卡心 y=43、卡顶出屏，揭示
        // 圆钮上钮被屏顶裁切致像素圆度门假红；
        // 发布前按实测帧把卡面完整滚入顶/底
        // 界内（帧为窗口坐标，偏移增量与帧
        // 位移同量），钳制认滚动视图真实可达
        // 域。落位后帧变化重置稳定计数，发布
        // 仍认落定帧。
        func scrollGridTargetIntoView(
            frame f: CGRect, top: CGFloat,
            bottom: CGFloat) {
            guard let sv = largestGridScrollView()
            else { return }
            var delta: CGFloat = 0
            if f.minY < top {
                delta = f.minY - (top + 8)
            } else if f.maxY > bottom {
                delta = f.maxY - (bottom - 8)
            }
            guard abs(delta) > 0.5 else { return }
            let minY = -sv.adjustedContentInset.top
            let maxY = max(minY,
                sv.contentSize.height
                    - sv.bounds.height
                    + sv.adjustedContentInset.bottom)
            let targetY = min(max(
                sv.contentOffset.y + delta, minY),
                maxY)
            sv.setContentOffset(
                sv.contentOffset, animated: false)
            sv.setContentOffset(
                CGPoint(x: 0, y: targetY),
                animated: false)
            DiagLog.shared.log(.info,
                "SIM gridswipe scroll phase="
                + "\(phase) to=\(Int(targetY))"
                + " minY=\(Int(f.minY))"
                + " maxY=\(Int(f.maxY))"
                + " src=sim-gridswipe")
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
                + " selIds="
                + multiSelect.selection.sorted()
                    .joined(separator: ",")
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
        var open0At12 = -1
        var retryReveal = ""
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
            // 阶段 11/12 叠卡幽灵对齐（线 AJ
            // 追加项）：折叠组首卡 sim-many-0
            // 带幽灵层，多选/左滑两态像素判读。
            case 11, 12: return "sim-many-0"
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
            case 11, 12: return "sim-many-0"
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
                        // 钮径动态判读（线 AJ）：
                        // open 决策行在位 + 钮径钳
                        // [50,66] + 揭示占卡宽比
                        // ≤42%（竖屏原生约 40%
                        // 参照上限）+ 两侧留白各
                        // 在 (0,20]（判据来源：
                        // GridSwipeMetrics.make
                        // 的 trailingInset=钮到卡
                        // 缘内缩、leadGap=卡内容
                        // 到钮间隙，两令牌角色即
                        // 留白须存在且有界；191
                        // 改判：旧等式钮径+18 锁
                        // 令牌精确和、改锁令牌角
                        // 色区间），四项同立才过。
                        let m = multiSelect
                            .gridSwipeState(
                                for: "sim-many-0")
                            .metrics
                        let ratioPct = Int(
                            m.ratio * 100)
                        if has("HOME grid swipe open"
                               + " id=sim-many-0"),
                           m.diameter >= 50,
                           m.diameter <= 66,
                           ratioPct <= 42,
                           m.trailingInset > 0,
                           m.trailingInset <= 20,
                           m.leadGap > 0,
                           m.leadGap <= 20 {
                            lines.append(
                                "gridswipe btnsize PASS"
                                + " d="
                                + "\(Int(m.diameter))"
                                + " w="
                                + "\(Int(m.revealW))"
                                + " card="
                                + "\(Int(m.cardW))"
                                + " ratio="
                                + "\(ratioPct)"
                                + " cols=\(m.cols)")
                            advance(
                                "gridswipe pin PASS")
                        } else {
                            lines.append(
                                "gridswipe pin FAIL"
                                + " width d="
                                + "\(Int(m.diameter))"
                                + " w="
                                + "\(Int(m.revealW))"
                                + " ratio=\(ratioPct)")
                            flush(done: true)
                            return
                        }
                    }
                case 3:
                    // 错卡揭示恢复（线 BU2 合流
                    // 定因）：靶帧陈旧时左滑揭示邻
                    // 卡，驱动认揭示 id 后关揭示、
                    // 重读新靶续滑，不误删邻卡。
                    // 揭示非目标卡即作废已发布靶
                    // 按活帧重发 target3。
                    if let rid = multiSelect
                        .gridRevealId,
                       rid != "sim-many-1",
                       retryReveal != rid {
                        retryReveal = rid
                        published = false
                        stable = 0
                        lastFrame = nil
                        lastKnown["sim-many-1"] = nil
                        lines.append(
                            "gridswipe deleteretry"
                            + " reveal=" + rid)
                        flush()
                    }
                    if multiSelect.gridRevealId
                        == nil {
                        retryReveal = ""
                    }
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
                    // 靶帧缺失时逐轮回落 360 把靶
                    // 行带回帧通道（阶段 7 上滚惯
                    // 性可使靶行离屏无帧）；帧在位
                    // 后全可见落位归发布门按实测
                    // 帧滚动，不再逐轮钉 360 与落
                    // 位滚动互搏。
                    if rowFrameStore
                        .frames[targetId()] == nil {
                        scrollGridHome()
                    }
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
                case 10:
                    // 过拖慢滑驻留误入多选恢复
                    // （线 BU2 合流定因）：多选在
                    // 位时左滑变切换选、open 计数
                    // 恒不增。退出多选并作废已发
                    // 布靶按活帧重发，驱动重读靶
                    // 续滑；判据不变。
                    if multiSelect.active {
                        exitMultiSelect()
                        published = false
                        stable = 0
                        lastFrame = nil
                        lastKnown["sim-many-2"] = nil
                        lines.append(
                            "gridswipe overdragretry"
                            + " sel="
                            + multiSelect.selection
                                .sorted()
                                .joined(separator: ","))
                        flush()
                    }
                    // 错卡揭示恢复：揭示非目标卡
                    // 即作废靶重发（驱动关揭示后
                    // 认新靶续滑），闩锁防刷行。
                    if let rid = multiSelect
                        .gridRevealId,
                       rid != "sim-many-2",
                       retryReveal != rid {
                        retryReveal = rid
                        published = false
                        stable = 0
                        lastFrame = nil
                        lastKnown["sim-many-2"] = nil
                        lines.append(
                            "gridswipe overdragretry"
                            + " reveal=" + rid)
                        flush()
                    }
                    if multiSelect.gridRevealId
                        == nil {
                        retryReveal = ""
                    }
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
                        // 阶段 11 入口先退多选：阶
                        // 段 7 慢滑可触发长按入多
                        // 选（191 固定包实证），多
                        // 选在位时长按变切换选、
                        // 阶段 11 入选判读失真。
                        if multiSelect.active {
                            exitMultiSelect()
                        }
                        // 阶段 11 入口：折叠文本组
                        // 使首卡带叠卡幽灵层（种子
                        // 场景默认全展开、无幽灵）。
                        if let g = groups.first(
                            where: {
                                $0.texts.contains {
                                    $0.id
                                        == "sim-many-0"
                                }
                            }) {
                            nav.expandedKeys.remove(
                                "\(g.id)-txt")
                        }
                        scrollGridHome()
                        phase = 11
                        published = false
                        stable = 0
                        lastFrame = nil
                        flush()
                    }
                case 11:
                    // 长按错卡恢复（线 BU2 合流
                    // 定因）：折叠+回滚后靶帧可能
                    // 认陈旧帧，长按落邻卡进多选
                    // 而选集不含 sim-many-0——同
                    // 阶段 1/2 误入多选口径退出
                    // 续试，并作废已发布靶（清末知
                    // 帧与稳定计数）使发布门按活帧
                    // 重发 target11，驱动重读靶续
                    // 按。选集含目标卡才判 PASS，
                    // 判据不变。
                    if multiSelect.active,
                       !multiSelect.selection
                           .contains("sim-many-0") {
                        exitMultiSelect()
                        published = false
                        stable = 0
                        lastFrame = nil
                        lastKnown["sim-many-0"] = nil
                        lines.append(
                            "gridswipe ghostretry"
                            + " sel="
                            + multiSelect.selection
                                .sorted()
                                .joined(separator: ","))
                        flush()
                    }
                    if multiSelect.active,
                       multiSelect.selection
                           .contains("sim-many-0") {
                        lines.append(
                            "gridswipe ghostmulti"
                            + " PASS")
                        flush()
                        DispatchQueue.main
                            .asyncAfter(
                                deadline: .now()
                                    + 2) {
                            exitMultiSelect()
                            open0At12 = hasCount(
                                "HOME grid swipe open"
                                + " id=sim-many-0")
                            phase = 12
                            published = false
                            stable = 0
                            lastFrame = nil
                            lines.append(
                                "gridswipe ghostexit")
                            flush()
                        }
                        phase = 13
                    }
                case 12:
                    if hasCount("HOME grid swipe open"
                           + " id=sim-many-0")
                        > open0At12 {
                        lines.append(
                            "gridswipe ghostswipe"
                            + " PASS")
                        flush(done: true)
                        return
                    }
                default:
                    break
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
                    // 发布门认卡面全可见（191 定
                    // 因）：旧门只认卡心越过顶界，
                    // 固定偏移下首行卡心 y=43 时
                    // 卡顶出屏、揭示圆钮上钮被屏
                    // 顶裁切，像素圆度门假红；再
                    // 旧魔法值 60 则同位恒不发布
                    // 超时假红。现门认实测帧完整
                    // 落入安全区顶+网格顶垫 20 与
                    // 底界 20 内，未全可见时按帧
                    // 滚入落位（落定帧才发布）。
                    // B 靶例外认部分可见：惯性落
                    // 定后靶卡中心可贴近顶边（仍
                    // 在卡面内可滑），不滚回误收
                    // 卡 2 揭示，判读认 Diag 计数
                    // 不认像素圆度。门阻记决策行。
                    let winObj = UIApplication.shared
                        .windows.first(where: {
                            $0.isKeyWindow
                        })
                    let topBound: CGFloat =
                        (winObj?.safeAreaInsets.top
                            ?? 0) + 20
                    let bottomBound = win.height - 20
                    let isBTarget = phase == 8
                        && publishedB
                    let onScreen = isBTarget
                        ? (f.midX > 0
                            && f.midX < win.width
                            && f.midY > 0
                            && f.midY < bottomBound
                            && f.maxY > 40)
                        : (f.minX >= 0
                            && f.maxX <= win.width
                            && f.minY >= topBound
                            && f.maxY <= bottomBound)
                    // 注（线 BU2 合流定因）：曾以
                    // 「靶帧中心被邻卡活帧覆盖」挡
                    // 发布防陈旧帧错卡，但离屏卡陈
                    // 旧帧可恒占靶心（懒网格离屏格
                    // 不实例化、帧不重发）致发布死
                    // 锁（target3 实证）。错卡改由
                    // 各阶段错卡恢复承接（阶段 3/10
                    // 错揭示重发靶、阶段 11 错选退
                    // 出重发），发布门不挡。
                    if f == lastFrame {
                        stable += 1
                    } else {
                        stable = 0
                        lastFrame = f
                    }
                    if !onScreen {
                        if stable == 0 {
                            DiagLog.shared.log(.info,
                                "SIM gridswipe gate phase="
                                + "\(phase) midY="
                                + "\(Int(f.midY)) minY="
                                + "\(Int(f.minY)) maxY="
                                + "\(Int(f.maxY)) top="
                                + "\(Int(topBound))"
                                + " bottom="
                                + "\(Int(bottomBound))"
                                + " src=sim-gridswipe")
                        }
                        if !isBTarget, stable == 1 {
                            scrollGridTargetIntoView(
                                frame: f,
                                top: topBound,
                                bottom: bottomBound)
                        }
                    }
                    if onScreen {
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

}
#endif

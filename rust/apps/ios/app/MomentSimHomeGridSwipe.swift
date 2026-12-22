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
        // 回顶兜底（2026-12-21 定因）：竖屏
        // List 懒实例化下固定偏移 360 使首行
        // 出可视窗、细胞未实例化无帧（portrait
        // 景 phase1 missing target1 实证：txt
        // 全集在位、fkeys 唯缺 sim-many-0）。
        // 靶帧缺失时回顶让首行实例化，发布门
        // 再按实测帧全可见落位。
        // 首行帧缺失回顶兜底（见 scrollGridTop
        // 定因）：阶段 1/2 靶同为首行，竖屏未
        // 发布前逐轮钉顶（List 锚定会在回顶后
        // 把偏移拉回 360、首行帧闪烁致发布稳
        // 定计数恒清零，50697183965 实证）。
        // 横屏不钉：偏移 360 下首行本已实例
        // 化，钉顶与发布门落位滚动互搏致恒不
        // 发布（50700647089 实证）。
        func topScrollFallback() {
            let win = UIApplication.shared
                .windows.first(where: {
                    $0.isKeyWindow
                })?.bounds ?? .zero
            if !published,
               win.height > win.width {
                scrollGridTop()
            }
        }
        func scrollGridTop() {
            if let sv = largestGridScrollView() {
                sv.setContentOffset(
                    sv.contentOffset,
                    animated: false)
                sv.setContentOffset(
                    CGPoint(
                        x: 0,
                        y: -sv
                            .adjustedContentInset
                            .top),
                    animated: false)
            }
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
                + " head=\(nofoldHeadId)"
                + " fkeys="
                + rowFrameStore.frames.keys
                    .sorted().joined(separator: ",")
                + " txt="
                + (groups.first(where: {
                    $0.texts.contains {
                        $0.id == "sim-many-2"
                    }
                })?.texts.map(\.id)
                    .joined(separator: ",") ?? "nog")
                + " exp="
                + "\(nav.expandedKeys.sorted().joined(separator: ","))"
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
        // Diag 计数认阶段入口 baseline 增量（绝对
        // 计数受先行景/重试污染，旧 >=2/>=3 假绿）。
        var phaseBase: [String: Int] = [:]
        var settledBase = 0
        func captureBase() {
            for id in ["sim-many-0", "sim-many-2", "sim-many-3"] {
                for verb in ["open", "close"] {
                    let n = "HOME grid swipe \(verb) id=\(id)"
                    phaseBase[n] = hasCount(n)
                }
            }
            settledBase = settledMs().count
        }
        func delta(_ verb: String, _ id: String) -> Int {
            let n = "HOME grid swipe \(verb) id=\(id)"
            return hasCount(n) - (phaseBase[n] ?? 0)
        }
        captureBase()
        var retryReveal = ""
        // 阶段 11/12 网格不折叠判读首卡 id：组首卡由组内序决定、不恒为
        // sim-many-0（线 BU2 定因），靶认实测首卡。断言账：锚组文子列
        // 全集 + 子列键，阶段 11 落定后核注册表全显。
        var nofoldHeadId = "sim-many-0"
        var nofoldGroupIds: [String] = []
        var nofoldKey = "", nofoldTicks = 0, nofoldDone = false
        var lastFrame: CGRect?
        var publishedFrame: CGRect? // 已发布靶帧：漂移 >2pt 重发（线 CS-①）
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
            // 阶段 11/12 网格不折叠：未展开子列组首卡多选/左滑像素判读，
            // 组卡全显由注册表断言另核。
            case 11, 12: return nofoldHeadId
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
            case 11, 12: return nofoldHeadId
            default: return "sim-many-2"
            }
        }
        func advance(_ verdict: String) {
            lines.append(verdict)
            phase += 1
            captureBase()
            if phase == 8 { scrollGridHome() }
            published = false
            publishedB = false
            publishedFrame = nil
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
                // 首卡动态认帧（线 BU2 合流定
                // 因）：组装序 texts.first 与渲
                // 染序可不一致（实测组装首
                // sim-many-0、渲染首 sim-many-2）
                // ——发布前以活帧认首卡，帧缺换认。
                if phase >= 11, !published,
                   let g = groups.first(where: {
                       $0.texts.contains {
                           $0.id == "sim-many-2"
                       }
                   }),
                   let h = g.texts.first(where: {
                       rowFrameStore.frames[$0.id]
                           != nil
                   }), h.id != nofoldHeadId {
                    nofoldHeadId = h.id
                    stable = 0
                    lastFrame = nil
                }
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
                    topScrollFallback()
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
                    topScrollFallback()
                    if !pin0 {
                        // 钮径判读（线 AJ）：open 增量
                        // + 钮径占卡宽相对带（不锁绝
                        // 对钳值）+ 揭示比 ≤42%（原生
                        // 约 40% 参照）+ 两侧留白各
                        // (0,20]（trailingInset/leadGap
                        // 令牌角色：留白存在且有界）。
                        let m = multiSelect
                            .gridSwipeState(for: "sim-many-0")
                            .metrics
                        let ratioPct = Int(m.ratio * 100)
                        if delta("open", "sim-many-0") >= 1,
                           m.cardW > 0,
                           m.diameter >= m.cardW * 0.18,
                           m.diameter <= m.cardW * 0.42,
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
                    if delta("open", "sim-many-3") >= 1 {
                        advance(
                            "gridswipe flick PASS")
                    }
                case 6:
                    if delta("close", "sim-many-3") >= 1 {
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
                    // 本阶段内再 open 后再 close 即
                    // 滚动收起成立（历史计数不冒充）。
                    if delta("open", "sim-many-3") >= 1,
                       delta("close", "sim-many-3") >= 1 {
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
                    if delta("close", "sim-many-3") >= 1 {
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
                    if delta("open", "sim-many-2") >= 1,
                       alive2 {
                        lines.append(
                            "gridswipe overdrag PASS")
                        // 动画认序位不认 ms 绝对带：
                        // 本阶段须有新 settled 且为正。
                        let ms = settledMs()
                        let okMs = ms.count > settledBase
                            && (ms.last ?? 0) > 0
                        lines.append(
                            "gridswipe anim"
                            + (okMs ? " PASS" : " FAIL")
                            + " ms=\(ms)")
                        // 阶段 11 入口先退多选（阶段 7 慢滑可触发长按入多选，
                        // 191 实证；在位时长按变切换选、入选判读失真）。
                        if multiSelect.active { exitMultiSelect() }
                        // 网格不折叠（2026-12-22 裁定）：摘除锚组文子列展开键
                        // （列表折叠态带入网格），组卡须仍全显，注册表断言在
                        // 阶段 11 落定后核。锚组认在屏卡 sim-many-2 所在组。
                        if let g = groups.first(where: {
                            $0.texts.contains { $0.id == "sim-many-2" } }) {
                            nofoldHeadId = g.texts.first?.id ?? "sim-many-0"
                            nofoldGroupIds = g.texts.map(\.id)
                            nofoldKey = "\(g.id)-txt"
                            nav.expandedKeys.remove(nofoldKey)
                        }
                        scrollGridHome()
                        phase = 11
                        published = false
                        stable = 0
                        lastFrame = nil
                        flush()
                    }
                case 11:
                    // 网格不折叠注册断言：展开键摘除落定（4 tick）后锚组文
                    // 子列全集仍在 home.row 注册表、无 home.sublist 折叠面；
                    // 旧折叠口径被折卡注销+子列面在位恒 FAIL（负对照）。
                    nofoldTicks += 1
                    if !nofoldDone, nofoldTicks >= 4 {
                        nofoldDone = true
                        let entries = UITestRegistry.shared.all()
                        let rowIds = Set(entries.filter { $0.id == "home.row" }
                            .map(\.instance))
                        let sublistHit = entries.contains {
                            $0.id == "home.sublist" && $0.instance == nofoldKey }
                        let allShown = !nofoldGroupIds.isEmpty
                            && nofoldGroupIds.allSatisfy { rowIds.contains($0) }
                        lines.append("gridswipe nofold "
                            + (allShown && !sublistHit ? "PASS" : "FAIL")
                            + " n=\(nofoldGroupIds.count)"
                            + " sublist=\(sublistHit ? 1 : 0)")
                        flush()
                    }
                    // 长按错卡恢复（线 BU2 合流
                    // 定因）：回滚后靶帧可能认陈旧
                    // 帧，长按落邻卡进多选
                    // 而选集不含 sim-many-0——同
                    // 阶段 1/2 误入多选口径退出
                    // 续试，并作废已发布靶（清末知
                    // 帧与稳定计数）使发布门按活帧
                    // 重发 target11，驱动重读靶续
                    // 按。选集含目标卡才判 PASS，
                    // 判据不变。
                    if multiSelect.active,
                       !multiSelect.selection
                           .contains(nofoldHeadId) {
                        exitMultiSelect()
                        published = false
                        stable = 0
                        lastFrame = nil
                        lastKnown[nofoldHeadId] = nil
                        lines.append(
                            "gridswipe nofoldretry"
                            + " sel="
                            + multiSelect.selection
                                .sorted()
                                .joined(separator: ","))
                        flush()
                    }
                    if nofoldDone, multiSelect.active,
                       multiSelect.selection
                           .contains(nofoldHeadId) {
                        lines.append(
                            "gridswipe nofoldmulti"
                            + " PASS")
                        flush()
                        DispatchQueue.main
                            .asyncAfter(
                                deadline: .now()
                                    + 2) {
                            exitMultiSelect()
                            open0At12 = hasCount(
                                "HOME grid swipe open"
                                + " id=" + nofoldHeadId)
                            phase = 12
                            published = false
                            stable = 0
                            lastFrame = nil
                            lines.append(
                                "gridswipe nofoldexit")
                            flush()
                        }
                        phase = 13
                    }
                case 12:
                    if hasCount("HOME grid swipe open"
                           + " id=" + nofoldHeadId)
                        > open0At12 {
                        lines.append(
                            "gridswipe nofoldswipe"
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
                    // 靶帧候选门（线 BU2 合流定
                    // 因）：发布前以左滑桥同款命中
                    // 规则（帧含点者中中心最近）核
                    // 靶心与起滑点（靶心右偏 60）候
                    // 选恒为靶卡；候选非靶卡即帧陈
                    // 旧/重叠瞬态，不计稳定不发布，
                    // 等帧通道令牌清陈旧帧后真帧落
                    // 位。旧「中心被覆盖即挡」口径
                    // 会被离屏陈旧帧死锁，候选门认
                    // 命中真值不认覆盖关系。
                    func candId(
                        _ p: CGPoint
                    ) -> String? {
                        rowFrameStore.frames.filter {
                            $0.value.contains(p)
                        }.min {
                            let a = hypot(
                                $0.value.midX - p.x,
                                $0.value.midY - p.y)
                            let b = hypot(
                                $1.value.midX - p.x,
                                $1.value.midY - p.y)
                            return a < b
                        }?.key
                    }
                    let candOk = candId(
                        CGPoint(x: f.midX,
                                y: f.midY))
                        == targetId()
                        && candId(
                            CGPoint(x: f.midX + 60,
                                    y: f.midY))
                            == targetId()
                    // 稳定判据容差式（线 CS-① 发布稳定性根治）：旧式认帧逐值
                    // 等值，竖屏懒实例化+锚定下亚像素抖动使稳定计数恒清零；
                    // 行为面认命中点稳定：漂移 ≤1pt 计稳定，发布后漂移
                    // >2pt 重发靶行（workflow 认末行），坐标不陈旧。
                    func frameDrift(_ a: CGRect, _ b: CGRect) -> CGFloat {
                        max(abs(a.midX - b.midX), abs(a.midY - b.midY),
                            abs(a.width - b.width), abs(a.height - b.height))
                    }
                    if !candOk {
                        stable = 0
                        lastFrame = nil
                    } else if let lf = lastFrame, frameDrift(f, lf) <= 1 {
                        stable += 1
                        lastFrame = f
                    } else {
                        stable = 0
                        lastFrame = f
                    }
                    if published, onScreen, let pf = publishedFrame,
                       frameDrift(f, pf) > 2 {
                        publishedFrame = f
                        let tag = phase == 8 && publishedB
                            ? "target8b" : "target\(phase)"
                        lines.append("gridswipe \(tag) id=\(targetId())"
                            + " x=\(Int(f.midX)) y=\(Int(f.midY)) repub=1"
                            + " winW=\(Int(win.width)) winH=\(Int(win.height))"
                            + " cols=\(nav.homeCols) form=\(duo.homeForm.rawValue)")
                        flush()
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
                            publishedFrame = f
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
}
#endif

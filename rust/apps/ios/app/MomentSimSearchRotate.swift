// 搜索旋转往返景（search-rotate，自 MomentSimKbCornerScenes 拆出，SZ216 体量锁 2026-12-17 合流）：仅 sim 构建编入。
import Foundation
import SwiftUI

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    /// 搜索旋转往返景（用户 2026-12-16 22:24
    /// 真机新报：竖屏点搜索正常→横屏正常→回
    /// 竖屏点胶囊无反应）：真点按三段（idb
    /// HID，workflow 驱动）+ 每段收起走提交路
    /// 径 + 回竖屏段焦点时间线探针（0.1s 一拍
    /// 记 focused/kb/第一响应者，判读置焦写
    /// 被拒还是置焦后被辞）+ 展开过渡帧账
    /// （CADisplayLink 逐帧 dt/字段宽/kbTop，
    /// 22:28 顿挫调优量测面）。断言锁行为：
    /// 三段 hold 恒 focused∧kbVisible。
    func openSearchRotateScene() {
        var lines: [String] = []
        func flush(done: Bool = false) {
            var out = lines
            // DONE 带检查总数（E 路）：计数
            // 谓词与 workflow "search-rotate
            // .* PASS|FAIL" 同式（帧账/探针
            // 行无 PASS/FAIL 不入账）。
            if done {
                out.append("DONE "
                    + SimCheckTally.suffix(
                        lines: lines,
                        prefix: "search-rotate"))
            }
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? out.joined(separator: "\n").write(
                to: dir.appendingPathComponent(
                    "audit-md-search-rotate.txt"),
                atomically: true, encoding: .utf8)
        }
        var kbTop: CGFloat = -1
        let obs = NotificationCenter.default
            .addObserver(
                forName: UIResponder
                    .keyboardDidChangeFrameNotification,
                object: nil, queue: .main) { n in
                if let v = n.userInfo?[UIResponder
                    .keyboardFrameEndUserInfoKey]
                    as? NSValue {
                    kbTop = v.cgRectValue.minY
                }
            }
        func field() -> UITextField? {
            // 认最宽字段：窗内可有隐藏/零宽字段
            // 先序命中会量错面（framesP1 wSeq
            // 全 0 实证），搜索字段展开后恒为
            // 窗内最宽 UITextField。
            var best: UITextField?
            var bestW: CGFloat = -1
            func find(_ v: UIView) {
                if let f = v as? UITextField {
                    let w = f.convert(f.bounds,
                                      to: nil).width
                    if w > bestW {
                        bestW = w
                        best = f
                    }
                }
                v.subviews.forEach(find)
            }
            UIApplication.shared.windows
                .filter { $0.windowLevel == .normal }
                .forEach(find)
            return best
        }
        func frName() -> String {
            FirstResponderCapture.current = nil
            UIApplication.shared.sendAction(
                #selector(UIResponder
                    .momentCaptureFirstResponder(_:)),
                to: nil, from: nil, for: nil)
            guard let fr = FirstResponderCapture
                .current else { return "none" }
            return String(describing: type(of: fr))
        }
        func sample(_ tag: String, _ delay: Double,
                    _ pass: @escaping () -> Bool,
                    extra: @escaping () -> String
                        = { "" }) {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + delay) {
                lines.append("search-rotate \(tag) "
                    + (pass() ? "PASS" : "FAIL")
                    + " focused="
                    + "\(self.searchFocused ? 1 : 0)"
                    + " kb=\(SearchFocusGate.shared.keyboardVisible ? 1 : 0)"
                    + " fr=" + frName() + extra())
                flush()
            }
        }
        // 帧账探针：展开过渡期逐帧 dt + 字段宽
        // + kbTop，落定后汇总（帧数/最大帧/
        // 超 25ms 帧数/落定时长）。
        let probe = RotateFrameProbe()
        func startFrames(_ tag: String) {
            probe.start {
                let w = field().map {
                    $0.convert($0.bounds, to: nil)
                        .width } ?? 0
                return (w, kbTop)
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 2.2) {
                lines.append(probe.summary(tag))
                if tag == "framesP1" {
                    // 帧时只作诊断留痕、不出判定：
                    // over25/maxMs 量的是 runner
                    // 帧抖动而非产品行为决策，帧时
                    // 门已按保留评估退役（线 CC，
                    // WORKFLOW §4.6）；行为判定只
                    // 认 hold/closed/form 三族。
                    lines.append("search-rotate "
                        + "framesDiag"
                        + " over25=\(probe.over25)"
                        + " maxMs=\(Int(probe.maxMs))")
                }
                flush()
            }
        }
        // 靶坐标逐 tick 重算发布（线 CS-①，
        // hold2 根治）：旧式每段只发布一次，
        // 旋转后竖栏/字段帧在发布后仍落定
        // （安全区与 winSize 晚到），workflow
        // 按陈旧坐标点按落空。现行口径同
        // wrap-tap-real target2：等焦点期间
        // 逐 tick 按现行帧重算，坐标漂移
        // ≥1pt 即重发 rottap 行，workflow
        // 认末行新鲜坐标。首发无字段仍落
        // FAIL 终局，重发期无字段只跳过本
        // 拍不终局（帧瞬态）。
        var lastPub: [String: (CGFloat, CGFloat)]
            = [:]
        func computeTarget(_ tag: String,
                           first: Bool)
            -> (CGFloat, CGFloat)? {
            let duo = DuoChrome.shared
            if duo.homeForm == .inline {
                guard let f = field() else {
                    if first {
                        lines.append(
                            "search-rotate \(tag)"
                            + " FAIL no-field")
                        flush(done: true)
                    }
                    return nil
                }
                let fr = f.convert(f.bounds, to: nil)
                return (fr.minX + 10, fr.midY)
            }
            // 竖栏钮坐标：x 认中心线令牌单源
            // （钮心距窗 trailing 边恒 48，
            // 截图像素实证 826=874−48；旧式
            // 再减窗 safe.right 双扣 42 致
            // x=784 落空，50802782491 实证）。
            // y 令牌式仅作回落：钮列容器顶由
            // 根 ZStack 对齐决定、令牌推导与
            // 实测差 168pt，workflow 优先认
            // AX 实测帧（线 CS-①）。
            let win = UIApplication.shared.windows
                .first { $0.windowLevel == .normal }
            let safe = win?.safeAreaInsets ?? .zero
            let btn = 56 * duo.chromeScale
            let cx = duo.winSize.width
                - DuoChrome.railCenterFromTrailing
                + duo.railOffsetX
            let cy = safe.top
                + DuoChrome.landscapeRailTopPad
                + btn + DuoChrome.railSpacing
                + btn / 2
            return (cx, cy)
        }
        func publishTarget(_ tag: String) -> Bool {
            guard let (cx, cy) = computeTarget(
                tag, first: true) else {
                return false
            }
            lastPub[tag] = (cx, cy)
            lines.append("rottap \(tag)"
                + " x=\(Int(cx)) y=\(Int(cy))"
                + " winW=\(Int(DuoChrome.shared.winSize.width))"
                + " winH=\(Int(DuoChrome.shared.winSize.height))")
            flush()
            return true
        }
        func republishTarget(_ tag: String) {
            guard let (cx, cy) = computeTarget(
                tag, first: false),
                let last = lastPub[tag],
                abs(cx - last.0) >= 1
                    || abs(cy - last.1) >= 1
            else { return }
            lastPub[tag] = (cx, cy)
            lines.append("rottap \(tag)"
                + " x=\(Int(cx)) y=\(Int(cy))"
                + " winW=\(Int(DuoChrome.shared.winSize.width))"
                + " winH=\(Int(DuoChrome.shared.winSize.height))"
                + " repub=1")
            flush()
        }
        func waitFocused(_ tag: String,
                         _ deadline: Date,
                         _ next: @escaping () -> Void) {
            if self.searchFocused {
                lines.append("rottap tapped\(tag)")
                flush()
                next()
            } else if Date() > deadline {
                lines.append("search-rotate hold\(tag)"
                    + " FAIL tap-dead focused=0"
                    + " kb=\(SearchFocusGate.shared.keyboardVisible ? 1 : 0)"
                    + " fr=" + frName())
                NotificationCenter.default
                    .removeObserver(obs)
                flush(done: true)
            } else {
                // 等焦点逐 tick 重算靶坐标：旋
                // 转落定后帧漂移即重发，workflow
                // 重试认末行（hold2 陈旧坐标根
                // 治，线 CS-①）。
                republishTarget("target\(tag)")
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.1) {
                    waitFocused(tag, deadline, next)
                }
            }
        }
        func closeSubmit(_ tag: String,
                         _ next: @escaping () -> Void) {
            // 提交路径同真机回车：先发
            // editingDidEndOnExit 触发 onSubmit，
            // 未收敛再走 resignSearch(src:submit)
            // 同状态写并记 closeVia 判读面。
            field()?.sendActions(
                for: .editingDidEndOnExit)
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.6) {
                var via = "exit"
                if self.searchFocused {
                    self.resignSearch(src: "submit")
                    via = "resign"
                }
                lines.append("search-rotate close\(tag)"
                    + " via=" + via)
                sample("closed\(tag)", 0.7) {
                    !self.searchFocused
                }
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 1.2) { next() }
            }
        }
        func rotate(landscape: Bool, formTag: String,
                    _ next: @escaping () -> Void) {
            var tries = 0
            func step(_ deadline: Date) {
                let duo = DuoChrome.shared
                let ok = landscape
                    ? duo.homeForm == .phoneLandscapeRail
                    : (duo.homeForm == .inline
                       && duo.winSize.height
                           > duo.winSize.width)
                if ok {
                    lines.append("search-rotate "
                        + "\(formTag) PASS form="
                        + duo.homeForm.rawValue
                        + " win="
                        + "\(Int(duo.winSize.width))x"
                        + "\(Int(duo.winSize.height))")
                    flush()
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 1.0) { next() }
                } else if Date() > deadline {
                    lines.append("search-rotate "
                        + "\(formTag) FAIL form="
                        + duo.homeForm.rawValue)
                    NotificationCenter.default
                        .removeObserver(obs)
                    flush(done: true)
                } else {
                    if tries < 8, let ws = UIApplication
                        .shared.connectedScenes
                        .compactMap({
                            $0 as? UIWindowScene })
                        .first {
                        tries += 1
                        ws.requestGeometryUpdate(
                            .iOS(interfaceOrientations:
                                landscape
                                ? .landscapeLeft
                                : .portrait))
                    }
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.5) {
                        step(deadline)
                    }
                }
            }
            step(Date().addingTimeInterval(25))
        }
        func phaseP2() {
            // 回竖屏段焦点时间线：发布靶起 0.1s
            // 一拍记 3s，判读置焦写被拒/后辞。
            guard publishTarget("target3") else {
                return
            }
            startFrames("framesP2")
            let t0 = Date()
            func probeStep() {
                let dt = Date().timeIntervalSince(t0)
                lines.append("search-rotate probeP2"
                    + " t=\(String(format: "%.1f", dt))"
                    + " focused="
                    + "\(self.searchFocused ? 1 : 0)"
                    + " kb=\(SearchFocusGate.shared.keyboardVisible ? 1 : 0)"
                    + " fr=" + frName())
                flush()
                if dt < 3.0 {
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.1) {
                        probeStep()
                    }
                }
            }
            probeStep()
            waitFocused("3",
                        Date().addingTimeInterval(20)) {
                sample("holdP2", 2.0) {
                    self.searchFocused
                        && SearchFocusGate.shared
                            .keyboardVisible
                } extra: { " kbTop=\(Int(kbTop))" }
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 3.2) {
                    NotificationCenter.default
                        .removeObserver(obs)
                    flush(done: true)
                }
            }
        }
        func phaseL() {
            guard publishTarget("target2") else {
                return
            }
            waitFocused("2",
                        Date().addingTimeInterval(30)) {
                sample("holdL1", 2.0) {
                    self.searchFocused
                        && SearchFocusGate.shared
                            .keyboardVisible
                } extra: { " kbTop=\(Int(kbTop))" }
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 3.0) {
                    closeSubmit("L1") {
                        rotate(landscape: false,
                               formTag: "formP2") {
                            phaseP2()
                        }
                    }
                }
            }
        }
        func phaseP1() {
            guard publishTarget("target1") else {
                return
            }
            startFrames("framesP1")
            waitFocused("1",
                        Date().addingTimeInterval(30)) {
                sample("holdP1", 2.0) {
                    self.searchFocused
                        && SearchFocusGate.shared
                            .keyboardVisible
                } extra: { " kbTop=\(Int(kbTop))" }
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 3.0) {
                    closeSubmit("P1") {
                        rotate(landscape: true,
                               formTag: "formL") {
                            phaseL()
                        }
                    }
                }
            }
        }
        rotate(landscape: false, formTag: "formP1") {
            phaseP1()
        }
    }
}

/// 旋转景帧账探针（sim 专用）：CADisplayLink
/// 逐帧记 dt/字段宽/kbTop，汇总帧数、最大
/// 帧、超 25ms 帧数与落定时长（宽与 kbTop
/// 双稳时刻）。
final class RotateFrameProbe: NSObject {
    private var link: CADisplayLink?
    private var last: CFTimeInterval = 0
    private var t0: CFTimeInterval = 0
    private var dts: [Double] = []
    private var widths: [CGFloat] = []
    private var tops: [CGFloat] = []
    private var reader: (() -> (CGFloat, CGFloat))?
    private(set) var over25 = 0
    private(set) var maxMs: Double = 0
    func start(reader: @escaping () -> (CGFloat, CGFloat)) {
        self.reader = reader
        dts = []
        widths = []
        tops = []
        last = 0
        t0 = 0
        link?.invalidate()
        let l = CADisplayLink(
            target: self,
            selector: #selector(tick(_:)))
        l.add(to: .main, forMode: .common)
        link = l
    }
    @objc private func tick(_ l: CADisplayLink) {
        if t0 == 0 { t0 = l.timestamp }
        if last > 0 {
            dts.append((l.timestamp - last) * 1000)
        }
        last = l.timestamp
        if let r = reader {
            let (w, t) = r()
            widths.append(w)
            tops.append(t)
        }
    }
    func summary(_ tag: String) -> String {
        link?.invalidate()
        link = nil
        let over = dts.filter { $0 > 25 }.count
        let mx = dts.max() ?? 0
        over25 = over
        maxMs = mx
        // 落定：宽达终值 ±2 且 kbTop 稳定的
        // 首帧时刻（相对探针起）。
        var settle = -1.0
        if let wEnd = widths.last, let tEnd = tops.last {
            for i in widths.indices
            where abs(widths[i] - wEnd) <= 2
                && abs(tops[i] - tEnd) <= 1 {
                settle = Double(i) * (1000.0 / 60.0)
                break
            }
        }
        let wSeq = widths.enumerated()
            .filter { $0.offset % 6 == 0 }
            .map { "\(Int($0.element))" }
            .joined(separator: ",")
        return "search-rotate \(tag)"
            + " frames=\(dts.count)"
            + " maxMs=\(Int(mx))"
            + " over25=\(over)"
            + " settleMs=\(Int(settle))"
            + " wSeq=" + wSeq
    }
}
#endif

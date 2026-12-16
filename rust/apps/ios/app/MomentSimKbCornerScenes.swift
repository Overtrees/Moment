// 键盘白角判别景（kb-corner2，自 MomentSimKbScenes 拆出，体量锁）：仅 sim 构建编入。
import Foundation
import SwiftUI

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    // kb-corner2 判别景（2026-12-16 真机复发）：
    // 量容器/underlay/host 帧底边 vs 键盘顶，
    // 判 underlay 是否真延展到键盘之后。
    func openKbCorner2Scene(mode: String) {
        let dark = mode.hasSuffix("-dark")
        if dark {
            UIApplication.shared.windows.first(
                where: { $0.isKeyWindow })?
                .overrideUserInterfaceStyle = .dark
        }
        if mode.contains("-red") {
            // 角区归属判别：窗根满幅红底，角红=
            // 角区透应用内容（白来自应用白区），
            // 角白=远程占位白填。
            if let w = UIApplication.shared.windows
                .first(where: {
                    $0.windowLevel.rawValue == 0
                }), let rv = w.rootViewController?.view {
                let u = UIView(frame: w.bounds)
                u.backgroundColor = .red
                u.isUserInteractionEnabled = false
                rv.addSubview(u)
                rv.sendSubviewToBack(u)
            }
        }
        if mode.contains("plain") {
            // 纯 UIKit 对照：蓝底模态+字段置焦，
            // 无 SwiftUI/无页底，量系统键盘角。
            let vc = UIViewController()
            vc.view.backgroundColor = .systemBlue
            let f = UITextField(frame: CGRect(
                x: 40, y: 120, width: 300, height: 44))
            f.backgroundColor = .white
            f.placeholder = "plain"
            vc.view.addSubview(f)
            UIApplication.shared.windows.first(
                where: { $0.isKeyWindow })?
                .rootViewController?
                .present(vc, animated: false) {
                    f.becomeFirstResponder()
                }
        } else if mode.contains("weather") {
            for i in 0..<6 {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + Double(i) * 1.5) {
                    nav.openSettings()
                }
            }
            for i in 0..<8 {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 2.0
                        + Double(i) * 1.0) {
                    focusFirstField()
                }
            }
        } else {
            for i in 0..<12 {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 1.0
                        + Double(i) * 0.5) {
                    // 已有字段第一响应者即停，
                    // 防重复置焦触发收起（横屏形态
                    // 落定晚于竖屏，须重试至落定）。
                    func hasFR(_ v: UIView) -> Bool {
                        if v.isFirstResponder {
                            return true
                        }
                        return v.subviews.contains(
                            where: hasFR)
                    }
                    let fr = UIApplication.shared
                        .windows.contains(
                            where: hasFR)
                    if !fr { activateSearch() }
                }
            }
        }
        if mode.contains("-off") {
            // 全关键盘适配层对照（过度适配审计）：
            // 键盘升起后逆转全部适配：删 underlay
            // （页底大面）、祖先链/容器/窗底色复
            // nil、键盘容器/占位复 opaque nil 底。
            // 余下即系统默认行为，与适配全开同景
            // 像素对照定每层去留。
            kbCorner2StripAdaptation()
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 7) {
                kbCorner2StripAdaptation()
            }
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 9) {
            kbCorner2Dump(mode: mode)
        }
    }

    private func focusFirstField() {
        func find(_ v: UIView) -> UITextField? {
            if let f = v as? UITextField { return f }
            for s in v.subviews {
                if let r = find(s) { return r }
            }
            return nil
        }
        if let w = UIApplication.shared.windows.first(
            where: { $0.windowLevel.rawValue == 0 }),
           let f = find(w) {
            f.becomeFirstResponder()
        }
    }

    private func kbCorner2Dump(mode: String) {
        func rgb(_ c: UIColor?) -> String {
            guard let c else { return "nil" }
            var r: CGFloat = 0, g: CGFloat = 0
            var b: CGFloat = 0, a: CGFloat = 0
            c.resolvedColor(
                with: UITraitCollection(
                    userInterfaceStyle:
                        mode.hasSuffix("-dark")
                        ? .dark : .light))
                .getRed(&r, green: &g, blue: &b,
                        alpha: &a)
            return "(\(Int(r * 255)),\(Int(g * 255)),"
                + "\(Int(b * 255)),"
                + String(format: "%.2f", a) + ")"
        }
        var lines = ["scene=\(mode)"]
        // 全层级账（2026-12-16 重启补账）：
        // 深度 12+z 序+layer 圆角/遮罩，末尾角区
        // 覆盖判定：键盘顶左右 60x60pt 角区内
        // 不透明层逐条点名，关死「本地外层宿主
        // 兜底白」一条；宿主类名（UIInputSet*、
        // UIKeyboard*、远程占位）显式标记。
        var cornerHits: [String] = []
        func dump(_ v: UIView, _ d: Int, _ z: Int) {
            guard d <= 12 else { return }
            let wf = v.convert(v.bounds, to: nil)
            let name = String(describing: type(of: v))
            let host = name.contains("InputSet")
                || name.contains("Keyboard")
                || name.contains("RemoteKeyboard")
                || name.contains("InputView")
            lines.append(
                String(repeating: "  ", count: d)
                + "\(name) z=\(z) win=\(Int(wf.minX)),"
                + "\(Int(wf.minY)) \(Int(wf.width))x"
                + "\(Int(wf.height)) bottom="
                + "\(Int(wf.maxY)) bg="
                + rgb(v.backgroundColor)
                + " op=\(v.isOpaque ? 1 : 0)"
                + " clip=\(v.clipsToBounds ? 1 : 0)"
                + " lmask=\(v.layer.masksToBounds ? 1 : 0)"
                + " lcr=\(Int(v.layer.cornerRadius))"
                + (host ? " HOST" : "")
                + (v.isFirstResponder ? " FR" : ""))
            if v.isOpaque,
               let bg = v.backgroundColor {
                var r: CGFloat = 0, g: CGFloat = 0
                var b: CGFloat = 0, a: CGFloat = 0
                bg.resolvedColor(
                    with: UITraitCollection(
                        userInterfaceStyle:
                            mode.hasSuffix("-dark")
                            ? .dark : .light))
                    .getRed(&r, green: &g,
                            blue: &b, alpha: &a)
                if a > 0.95 {
                    cornerHits.append(
                        "OPAQUE \(name) win="
                        + "\(Int(wf.minX)),"
                        + "\(Int(wf.minY)) "
                        + "\(Int(wf.width))x"
                        + "\(Int(wf.height)) bg="
                        + rgb(bg))
                }
            }
            for (i, s) in v.subviews.enumerated() {
                dump(s, d + 1, i)
            }
        }
        for w in UIApplication.shared.windows {
            lines.append("WIN \(type(of: w)) level="
                + "\(w.windowLevel.rawValue) bounds="
                + "\(Int(w.bounds.width))x"
                + "\(Int(w.bounds.height)) bg="
                + rgb(w.backgroundColor)
                + " op=\(w.isOpaque ? 1 : 0)")
            dump(w, 0, 0)
        }
        lines.append("OPAQUE-LAYERS begin")
        lines.append(contentsOf: cornerHits)
        lines.append("OPAQUE-LAYERS end count="
            + "\(cornerHits.count)")
        // 门禁判定行（2026-12-16 分层诊断验收
        // 判据）：coverage 认窗根背部满幅不透明
        // underlay 在位（父=rootView、帧=窗
        // bounds、z 背部、不交互）；host 认本地
        // 宿主类名层无不透明覆盖。off/red 判别
        // 景不走门禁断言（workflow 侧排除）。
        var coverageOK = false
        if let w = UIApplication.shared.windows
            .first(where: {
                $0.windowLevel.rawValue == 0
            }), let rv = w.rootViewController?.view,
           let u = rv.subviews.first,
           u.frame == rv.bounds, u.isOpaque,
           !u.isUserInteractionEnabled {
            coverageOK = true
        }
        let hostOK = !cornerHits.contains {
            $0.contains("InputSet")
                || $0.contains("Keyboard")
                || $0.contains("RemoteKeyboard")
        }
        lines.append("kb-corner2 coverage="
            + (coverageOK
                ? "root-underlay PASS"
                : "missing FAIL"))
        lines.append("kb-corner2 host="
            + (hostOK ? "clear PASS" : "opaque FAIL"))
        lines.append("DONE")
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? lines.joined(separator: "\n").write(
            to: dir.appendingPathComponent(
                "audit-md-\(mode).txt"),
            atomically: true, encoding: .utf8)
    }
    private func kbCorner2StripAdaptation() {
        for w in UIApplication.shared.windows {
            if w.windowLevel.rawValue == 0 {
                w.backgroundColor = nil
            }
            func walk(_ v: UIView) {
                let n = String(describing: type(of: v))
                if n == "UIKeyboardItemContainerView"
                    || n == "_UIRemoteKeyboard"
                        + "PlaceholderView" {
                    v.backgroundColor = nil
                    v.isOpaque = true
                }
                // underlay/祖先链页底面：大面+
                // 页底色者删/清（sim 判别专用）。
                if v.bounds.width > 300,
                   v.bounds.height > 300,
                   let bg = v.backgroundColor {
                    var r: CGFloat = 0, g: CGFloat = 0
                    var b: CGFloat = 0, a: CGFloat = 0
                    bg.resolvedColor(
                        with: UITraitCollection(
                            userInterfaceStyle: .light))
                        .getRed(&r, green: &g, blue: &b,
                                alpha: &a)
                    if Int(r * 255) == 218,
                       Int(g * 255) == 227,
                       Int(b * 255) == 240 {
                        v.backgroundColor = nil
                        // 只藏无子视图的 underlay 本体，
                        // 宿主/祖先只清底色不藏内容。
                        if v.subviews.isEmpty {
                            v.isHidden = true
                        }
                    }
                }
                v.subviews.forEach(walk)
            }
            walk(w)
        }
    }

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
            if done { out.append("DONE") }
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
                    lines.append("search-rotate "
                        + "framesGate "
                        + (probe.over25 == 0
                           && probe.maxMs <= 34
                           ? "PASS" : "FAIL")
                        + " over25=\(probe.over25)"
                        + " maxMs=\(Int(probe.maxMs))")
                }
                flush()
            }
        }
        func publishTarget(_ tag: String) -> Bool {
            let duo = DuoChrome.shared
            var cx: CGFloat = -1, cy: CGFloat = -1
            if duo.homeForm == .inline {
                guard let f = field() else {
                    lines.append("search-rotate \(tag)"
                        + " FAIL no-field")
                    flush(done: true)
                    return false
                }
                let fr = f.convert(f.bounds, to: nil)
                cx = fr.minX + 10
                cy = fr.midY
            } else {
                // 竖栏钮坐标认令牌单源计算（同
                // search-form 景：ax 帧 KVC 不可
                // 达，几何由 DuoChrome 令牌+窗
                // 安全区派生）。
                let win = UIApplication.shared.windows
                    .first { $0.windowLevel == .normal }
                let safe = win?.safeAreaInsets ?? .zero
                let btn = 56 * duo.chromeScale
                cx = duo.winSize.width - safe.right
                    - DuoChrome
                        .landscapeRailTrailingPad
                    - btn / 2
                cy = safe.top
                    + DuoChrome.landscapeRailTopPad
                    + btn + DuoChrome.railSpacing
                    + btn / 2
            }
            lines.append("rottap \(tag)"
                + " x=\(Int(cx)) y=\(Int(cy))"
                + " winW=\(Int(duo.winSize.width))"
                + " winH=\(Int(duo.winSize.height))")
            flush()
            return true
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

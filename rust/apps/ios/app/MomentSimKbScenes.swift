// 键盘白角/搜索键盘 sim 景（自 MomentSimScenes 拆出，体量锁）：仅 sim 构建编入。
import Foundation
import SwiftUI

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    func openSearchHoldScene() {
        var lines: [String] = []
        func sample(_ tag: String, _ delay: Double,
                    expectOpen: Bool) {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + delay) {
                let open = self.searchFocused
                    && SearchFocusGate.shared
                        .keyboardVisible
                let pass = tag == "hold1"
                    ? self.searchFocused
                    : expectOpen ? open
                    : !self.searchFocused
                lines.append("search-hold \(tag) "
                    + (pass ? "PASS" : "FAIL")
                    + " focused="
                    + "\(self.searchFocused ? 1 : 0)"
                    + " kb=\(SearchFocusGate.shared.keyboardVisible ? 1 : 0)")
            }
        }
        // 条件等待链（2026-12-16 合流 audit
        // 实证 raw 景同病）：kb 在位拍有界
        // 轮询等升起（≤9s）后 +1.5s 判保持，
        // 后续拍随链后移，不赌固定时刻。
        func waitKb(_ tries: Int,
                    _ next: @escaping () -> Void) {
            if SearchFocusGate.shared.keyboardVisible
                || tries <= 0 {
                next()
                return
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.5) {
                waitKb(tries - 1, next)
            }
        }
        func finish() {
            // DONE 带检查总数（E 路）：计数
            // 谓词与 workflow "search-hold
            // .* PASS|FAIL" 同式。
            lines.append("DONE "
                + SimCheckTally.suffix(
                    lines: lines,
                    prefix: "search-hold"))
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? lines.joined(separator: "\n").write(
                to: dir.appendingPathComponent(
                    "audit-md-search-hold.txt"),
                atomically: true, encoding: .utf8)
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.0) {
            self.activateSearch()
        }
        // hold1 只断焦点未被自动收起：冷键盘
        // didShow 可迟于升起 1.5s（run
        // 49688437714 实测 kb=0 focused=1），
        // kb 在位断言归 hold2。
        sample("hold1", 2.5, expectOpen: false)
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 3.0) {
            waitKb(18) {
                sample("hold2", 1.5, expectOpen: true)
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 2.0) {
                    self.resignSearch(src: "sim")
                    sample("closed", 1.0,
                           expectOpen: false)
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 1.5) {
                        self.activateSearch()
                        waitKb(18) {
                            sample("rehold1", 0.5,
                                   expectOpen: true)
                            sample("rehold2", 2.5,
                                   expectOpen: true)
                            DispatchQueue.main
                                .asyncAfter(
                                    deadline: .now()
                                        + 3.0) {
                                    finish()
                                }
                        }
                    }
                }
            }
        }
    }

    /// 全关对照景（过度适配审计判别实验）：
    /// 直写 searchFocused 不经 SearchFocusGate
    /// arm/verify/retry（搜索链可达最大关闭
    /// 集），升起保持两拍；再系统辞焦
    /// （resignFirstResponder 模拟 scroll-
    /// Dismiss/系统收键盘），willHide 后
    /// 0.2s 采样焦点真值——hideSync 宽限
    /// 0.4s 未到，若 FocusState 已自同步
    /// false 则 hideSync 层可整删；仍 true
    /// 则该层有存在理由。末拍直写再置焦
    /// 保持，证无门链二次点按同等正常。
    func openSearchHoldRawScene() {
        var lines: [String] = []
        func sample(_ tag: String, _ delay: Double,
                    _ pass: @escaping () -> Bool) {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + delay) {
                lines.append("search-raw \(tag) "
                    + (pass() ? "PASS" : "FAIL")
                    + " focused="
                    + "\(self.searchFocused ? 1 : 0)"
                    + " kb=\(SearchFocusGate.shared.keyboardVisible ? 1 : 0)")
            }
        }
        // 条件等待链（2026-12-16 合流 audit
        // 实证：冷键盘升起超 5.5s 固定拍误杀
        // hold2，run 49720666254）：kb 在位
        // 拍改有界轮询等升起（≤9s），升起后
        // +1.5s 再判保持；后续拍随链后移，
        // 不以固定时刻赌升起速度。
        func waitKb(_ tries: Int,
                    _ next: @escaping () -> Void) {
            if SearchFocusGate.shared.keyboardVisible
                || tries <= 0 {
                next()
                return
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.5) {
                waitKb(tries - 1, next)
            }
        }
        func finish() {
            // DONE 带检查总数（E 路）：计数
            // 谓词与 workflow "search-raw
            // .* PASS|FAIL" 同式（syshide-sync
            // 判读行无 PASS/FAIL 不入账）。
            lines.append("DONE "
                + SimCheckTally.suffix(
                    lines: lines,
                    prefix: "search-raw"))
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? lines.joined(separator: "\n").write(
                to: dir.appendingPathComponent(
                    "audit-md-search-hold-raw.txt"),
                atomically: true, encoding: .utf8)
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.0) {
            self.searchFocused = true
        }
        sample("hold1", 2.5) { self.searchFocused }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 3.0) {
            waitKb(18) {
                // 系统吞焦恢复（2026-12-16 audit
                // 49724346151 实证：直写置焦被吞、
                // kb 9s 未升）：模拟用户第二点
                // （辞焦再置焦）后等升起再判保持
                // ——对照景锁「升起后保持」，吞焦
                // 本身归 gate 景重试账，不在此误杀。
                if !SearchFocusGate.shared
                    .keyboardVisible {
                    // 辞焦后等 hideSync 0.4s 宽限
                    // 过再置焦（05:56 core 实证：
                    // +0.3 置焦被 hideSync 辞回，
                    // hold2 focused=0）。
                    self.searchFocused = false
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.7) {
                        self.searchFocused = true
                    }
                }
                waitKb(18) {
                sample("hold2", 1.5) {
                    self.searchFocused
                        && SearchFocusGate.shared
                            .keyboardVisible }
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 2.0) {
                    UIApplication.shared.sendAction(
                        #selector(UIResponder
                            .resignFirstResponder),
                        to: nil, from: nil, for: nil)
                    // 判读行非 PASS/FAIL 门：
                    // focused 值即 hideSync
                    // 去留证据，workflow 只
                    // 计数 hold/rehold 四拍。
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.2) {
                        lines.append(
                            "search-raw syshide-sync"
                            + " focused="
                            + "\(self.searchFocused ? 1 : 0)")
                    }
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 1.5) {
                        self.searchFocused = true
                        waitKb(18) {
                            sample("rehold1", 0.5) {
                                self.searchFocused
                                    && SearchFocusGate
                                        .shared
                                        .keyboardVisible }
                            sample("rehold2", 2.5) {
                                self.searchFocused
                                    && SearchFocusGate
                                        .shared
                                        .keyboardVisible }
                            DispatchQueue.main
                                .asyncAfter(
                                    deadline: .now()
                                        + 3.0) {
                                    finish()
                                }
                        }
                    }
                }
                }
            }
        }
    }

    /// 横屏/Duo 搜索保持景（用户 2026-12-16
    /// 09:59 裁定横屏/Duo 也要模拟器验证+验
    /// 证图）：竖栏搜索钮真点按（景发布无障
    /// 碍帧中心坐标，workflow idb HID tap，
    /// 非 activateSearch 程序入口）→单次点按
    /// 升起保持两拍（holds/kb）→输入→辞焦收
    /// 起→再点保持；胶囊贴键盘间距与竖栏位
    /// 置落定量测。形态由设备/方向决定（手机
    /// 横屏 phoneLandscapeRail / Duo 折展
    /// duoRail），景等形态非 inline 才发布靶
    /// 坐标，inline 超时 FAIL 不假绿。
    func openSearchHoldFormScene() {
        var lines: [String] = []
        func flush(done: Bool = false) {
            var out = lines
            // DONE 带检查总数（E 路）：计数
            // 谓词与 workflow "search-form
            // .* PASS|FAIL" 同式。
            if done {
                out.append("DONE "
                    + SimCheckTally.suffix(
                        lines: lines,
                        prefix: "search-form"))
            }
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? out.joined(separator: "\n").write(
                to: dir.appendingPathComponent(
                    "audit-md-search-hold-form.txt"),
                atomically: true, encoding: .utf8)
        }
        var kbTop: CGFloat = -1
        var kbH: CGFloat = 0
        let obs = NotificationCenter.default
            .addObserver(
                forName: UIResponder
                    .keyboardDidChangeFrameNotification,
                object: nil, queue: .main) { n in
                if let v = n.userInfo?[UIResponder
                    .keyboardFrameEndUserInfoKey]
                    as? NSValue {
                    kbTop = v.cgRectValue.minY
                    kbH = v.cgRectValue.height
                }
            }
        func axFrame(label: String) -> CGRect? {
            var found: CGRect?
            func walk(_ el: Any, _ depth: Int) {
                guard found == nil, depth <= 12
                else { return }
                if let o = el as? NSObject,
                   let lab = o.value(forKey:
                       "accessibilityLabel") as? String,
                   lab == label,
                   let fr = o.value(forKey:
                       "accessibilityFrame")
                       as? NSValue {
                    let r = fr.cgRectValue
                    if r.width >= 30, r.height >= 30 {
                        found = r
                        return
                    }
                }
                if let v = el as? UIView {
                    if let els = v.accessibilityElements {
                        els.forEach { walk($0, depth + 1) }
                    }
                    v.subviews.forEach {
                        walk($0, depth + 1)
                    }
                } else if let o = el as? NSObject,
                          let els = o.value(forKey:
                              "accessibilityElements")
                              as? [Any] {
                    els.forEach { walk($0, depth + 1) }
                }
            }
            UIApplication.shared.windows
                .filter { $0.windowLevel == .normal }
                .forEach { walk($0, 0) }
            return found
        }
        func field() -> UITextField? {
            var hit: UITextField?
            func find(_ v: UIView) {
                if hit != nil { return }
                if let f = v as? UITextField {
                    hit = f
                    return
                }
                v.subviews.forEach(find)
            }
            UIApplication.shared.windows
                .filter { $0.windowLevel == .normal }
                .forEach(find)
            return hit
        }
        func gap() -> Int {
            guard let f = field() else { return -999 }
            let fr = f.convert(f.bounds, to: nil)
            let capsuleH = DuoChrome.shared
                .searchKbCapsuleH
            let bottom = fr.maxY
                + (capsuleH - fr.height) / 2
            return Int(kbTop - bottom)
        }
        func sample(_ tag: String, _ delay: Double,
                    _ pass: @escaping () -> Bool,
                    extra: @escaping () -> String
                        = { "" }) {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + delay) {
                lines.append("search-form \(tag) "
                    + (pass() ? "PASS" : "FAIL")
                    + " focused="
                    + "\(self.searchFocused ? 1 : 0)"
                    + " kb=\(SearchFocusGate.shared.keyboardVisible ? 1 : 0)"
                    + extra())
                flush()
            }
        }
        func waitFocused(_ tag: String,
                         _ deadline: Date,
                         _ next: @escaping () -> Void) {
            if self.searchFocused {
                lines.append("formtap \(tag)")
                flush()
                next()
            } else if Date() > deadline {
                lines.append("search-form \(tag) FAIL"
                    + " tap-miss focused=0")
                NotificationCenter.default
                    .removeObserver(obs)
                flush(done: true)
            } else {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.25) {
                    waitFocused(tag, deadline, next)
                }
            }
        }
        func publishTarget(_ tag: String) -> Bool {
            // 靶坐标认令牌单源计算：SwiftUI 无障
            // 碍元素 KVC 走不到（run 49698277671
            // ax-missing 实证），竖栏几何全由
            // DuoChrome 令牌+窗安全区派生，横屏
            // 计算中心 (764,118) 与截图图标像素
            // 中心逐值吻合；ax 帧若可达只记账。
            let duo = DuoChrome.shared
            let win = UIApplication.shared.windows
                .first { $0.windowLevel == .normal }
            let safe = win?.safeAreaInsets ?? .zero
            let btn = 56 * duo.chromeScale
            let cx: CGFloat
            let cy: CGFloat
            let top: CGFloat
            if duo.homeForm == .phoneLandscapeRail {
                // 靶位认产品令牌单源：顶距走 railTopPad
                // （hasRail 时 188 落系统簇下，非横屏
                // 20；50454506717 实证旧式恒 20 致靶
                // 落空钮上方 168pt），钮心认中心线
                // railCenterFromTrailing（系统竖栏经
                // offset 探入安全区对齐环心，安全区
                // 反推式漏 offset 偏左 42pt）。
                top = duo.railTopPad
                cx = duo.winSize.width
                    - DuoChrome.railCenterFromTrailing
                cy = top + btn
                    + DuoChrome.railSpacing + btn / 2
            } else {
                top = DuoChrome.railTop
                cx = duo.winSize.width
                    - DuoChrome.railCenterFromTrailing
                cy = top + btn
                    + DuoChrome.railSpacing + btn / 2
            }
            if tag == "target1" {
                // 顶距/钮心认令牌等值（松带下界
                // 在令牌漂移时假绿）：横屏认
                // railTopPad、竖栏认 railTop，
                // 钮心认中心线令牌反推。
                let expectTop = duo.homeForm
                    == .phoneLandscapeRail
                    ? duo.railTopPad
                    : DuoChrome.railTop
                let railOK = top == expectTop
                    && cx == duo.winSize.width
                        - DuoChrome
                            .railCenterFromTrailing
                lines.append("search-form form "
                    + (duo.homeForm != .inline
                       ? "PASS" : "FAIL")
                    + " form=" + duo.homeForm.rawValue
                    + " win=\(Int(duo.winSize.width))"
                    + "x\(Int(duo.winSize.height))"
                    + " scale=\(duo.chromeScale)")
                lines.append("search-form rail "
                    + (railOK ? "PASS" : "FAIL")
                    + " btn cx=\(Int(cx))"
                    + " cy=\(Int(cy))"
                    + " top=\(Int(top))"
                    + " safeT=\(Int(safe.top))"
                    + " safeR=\(Int(safe.right))"
                    + " ax="
                    + "\(axFrame(label: Lang.t("search.trigger")) == nil ? 0 : 1)")
            }
            lines.append("formtap \(tag)"
                + " x=\(Int(cx))"
                + " y=\(Int(cy))"
                + " winW=\(Int(duo.winSize.width))"
                + " winH=\(Int(duo.winSize.height))")
            flush()
            return true
        }
        func phase2() {
            // 收起后竖栏淡回，再点保持。
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.8) {
                guard publishTarget("target2") else {
                    flush(done: true)
                    return
                }
                waitFocused("tapped2",
                            Date().addingTimeInterval(75)) {
                    sample("rehold", 2.5) {
                        self.searchFocused
                            && SearchFocusGate.shared
                                .keyboardVisible
                            && (-2...4).contains(gap())
                    } extra: {
                        " gapToKb=\(gap())"
                            + " kbTop=\(Int(kbTop))"
                            + " kbH=\(Int(kbH))"
                    }
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 3.5) {
                        NotificationCenter.default
                            .removeObserver(obs)
                        flush(done: true)
                    }
                }
            }
        }
        func phase1() {
            sample("hold1", 1.5) { self.searchFocused }
            sample("hold2", 3.5) {
                self.searchFocused
                    && SearchFocusGate.shared
                        .keyboardVisible
                    && (-2...4).contains(gap())
            } extra: {
                " gapToKb=\(gap())"
                    + " kbTop=\(Int(kbTop))"
                    + " kbH=\(Int(kbH))"
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 4.0) {
                field()?.insertText("x")
            }
            sample("typed", 4.8) {
                self.searchFocused
                    && self.nav.query.contains("x")
            } extra: {
                " query=\(self.nav.query)"
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 5.5) {
                self.resignSearch(src: "sim")
            }
            sample("closed", 6.5) {
                !self.searchFocused
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 7.0) { phase2() }
        }
        var rotateTries = 0
        func waitForm(_ deadline: Date) {
            let duo = DuoChrome.shared
            // 横屏旋转认场景内几何请求：hinge
            // orient 在部分 runner 静默失效
            // （run 49700090291 win 恒 402x874），
            // sim-only 场景自请求 landscapeLeft，
            // Duo 形态非 inline 不触发。
            if duo.homeForm == .inline,
               duo.winSize.width > 0,
               duo.winSize.width < duo.winSize.height,
               rotateTries < 6 {
                rotateTries += 1
                if let ws = UIApplication.shared
                    .connectedScenes
                    .compactMap({ $0 as? UIWindowScene })
                    .first {
                    ws.requestGeometryUpdate(
                        .iOS(interfaceOrientations:
                            .landscapeLeft))
                }
            }
            if duo.homeForm != .inline,
               duo.winSize.width > 0 {
                // 形态落定后等竖栏帧稳定再发靶。
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 1.0) {
                    guard publishTarget("target1")
                    else {
                        flush(done: true)
                        return
                    }
                    waitFocused(
                        "tapped1",
                        Date().addingTimeInterval(75)) {
                        phase1()
                    }
                }
            } else if Date() > deadline {
                lines.append("search-form form FAIL"
                    + " form=" + duo.homeForm.rawValue
                    + " win=\(Int(duo.winSize.width))"
                    + "x\(Int(duo.winSize.height))")
                NotificationCenter.default
                    .removeObserver(obs)
                flush(done: true)
            } else {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.5) {
                    waitForm(deadline)
                }
            }
        }
        waitForm(Date().addingTimeInterval(25))
    }

    /// 竖屏搜索保持景（用户 2026-12-16 11:07
    /// 「竖屏呢」补线）：inline 原地展开形态
    /// 真点按（字段窗坐标发布靶，workflow
    /// idb HID tap，非 activateSearch 程序入
    /// 口）→升起保持两拍→展开宽令牌量测→
    /// 输入→辞焦收起→再点保持。键盘角区像
    /// 素白带扫描由 workflow 对落定截图执行
    /// （边缘列逐行，kbTop 记账供换算）。
    func openSearchHoldPortraitScene() {
        var lines: [String] = []
        func flush(done: Bool = false) {
            var out = lines
            // DONE 带检查总数（E 路）：计数
            // 谓词与 workflow "search-portrait
            // .* PASS|FAIL" 同式。
            if done {
                out.append("DONE "
                    + SimCheckTally.suffix(
                        lines: lines,
                        prefix: "search-portrait"))
            }
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? out.joined(separator: "\n").write(
                to: dir.appendingPathComponent(
                    "audit-md-search-hold-portrait.txt"),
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
            var hit: UITextField?
            func find(_ v: UIView) {
                if hit != nil { return }
                if let f = v as? UITextField {
                    hit = f
                    return
                }
                v.subviews.forEach(find)
            }
            UIApplication.shared.windows
                .filter { $0.windowLevel == .normal }
                .forEach(find)
            return hit
        }
        func sample(_ tag: String, _ delay: Double,
                    _ pass: @escaping () -> Bool,
                    extra: @escaping () -> String
                        = { "" }) {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + delay) {
                lines.append("search-portrait \(tag) "
                    + (pass() ? "PASS" : "FAIL")
                    + " focused="
                    + "\(self.searchFocused ? 1 : 0)"
                    + " kb=\(SearchFocusGate.shared.keyboardVisible ? 1 : 0)"
                    + extra())
                flush()
            }
        }
        func waitFocused(_ tag: String,
                         _ deadline: Date,
                         _ next: @escaping () -> Void) {
            if self.searchFocused {
                lines.append("porttap \(tag)")
                flush()
                next()
            } else if Date() > deadline {
                lines.append("search-portrait \(tag)"
                    + " FAIL tap-miss focused=0")
                NotificationCenter.default
                    .removeObserver(obs)
                flush(done: true)
            } else {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.25) {
                    waitFocused(tag, deadline, next)
                }
            }
        }
        func publishTarget(_ tag: String) -> Bool {
            // 靶认字段窗坐标：未聚焦字段宽 0，
            // 其 minX+10 落触发钮面内（钮与字段
            // 行同 ZStack leading，钮面宽于字段
            // 行）；midY 即胶囊纵心。窗坐标实测
            // 派生，不猜文本宽。
            guard let f = field() else {
                lines.append("search-portrait \(tag)"
                    + " FAIL no-field")
                flush(done: true)
                return false
            }
            let fr = f.convert(f.bounds, to: nil)
            let duo = DuoChrome.shared
            if tag == "target1" {
                lines.append("search-portrait form "
                    + (duo.homeForm == .inline
                       && duo.winSize.height
                           > duo.winSize.width
                       ? "PASS" : "FAIL")
                    + " form=" + duo.homeForm.rawValue
                    + " win=\(Int(duo.winSize.width))"
                    + "x\(Int(duo.winSize.height))"
                    + " scale=\(duo.chromeScale)")
            }
            lines.append("porttap \(tag)"
                + " x=\(Int(fr.minX + 10))"
                + " y=\(Int(fr.midY))"
                + " winW=\(Int(duo.winSize.width))"
                + " winH=\(Int(duo.winSize.height))")
            flush()
            return true
        }
        func phase2() {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.8) {
                guard publishTarget("target2") else {
                    return
                }
                waitFocused("tapped2",
                            Date().addingTimeInterval(30)) {
                    sample("rehold", 2.5) {
                        self.searchFocused
                            && SearchFocusGate.shared
                                .keyboardVisible
                    } extra: {
                        " kbTop=\(Int(kbTop))"
                    }
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 3.5) {
                        NotificationCenter.default
                            .removeObserver(obs)
                        flush(done: true)
                    }
                }
            }
        }
        func phase1() {
            sample("hold1", 1.5) { self.searchFocused }
            sample("hold2", 3.5) {
                self.searchFocused
                    && SearchFocusGate.shared
                        .keyboardVisible
            } extra: { " kbTop=\(Int(kbTop))" }
            sample("width", 3.7) {
                guard let f = field() else {
                    return false
                }
                let w = f.convert(f.bounds,
                                  to: nil).width
                return abs(w - DuoChrome.shared
                    .searchFieldExpandedW) <= 3
            } extra: {
                let w = field().map {
                    Int($0.convert($0.bounds,
                                   to: nil).width)
                } ?? -1
                return " fieldW=\(w)"
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 4.2) {
                field()?.insertText("x")
            }
            sample("typed", 5.0) {
                self.searchFocused
                    && self.nav.query.contains("x")
            } extra: { " query=\(self.nav.query)" }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 9.0) {
                self.resignSearch(src: "sim")
            }
            sample("closed", 10.0) {
                !self.searchFocused
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 10.5) { phase2() }
        }
        func waitInline(_ deadline: Date) {
            let duo = DuoChrome.shared
            if duo.homeForm == .inline,
               duo.winSize.height > duo.winSize.width,
               field() != nil {
                // 靶发布延时 2.5s：字段入层早于开
                // 屏驻留地板（1.5s）落定，1.0s 发
                // 靶时 idb tap 落开屏面被吞（run
                // 49839852121 tap-miss 实证）。
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 2.5) {
                    guard publishTarget("target1")
                    else { return }
                    waitFocused(
                        "tapped1",
                        Date().addingTimeInterval(30)) {
                        phase1()
                    }
                }
            } else if Date() > deadline {
                lines.append("search-portrait form"
                    + " FAIL form="
                    + duo.homeForm.rawValue
                    + " win=\(Int(duo.winSize.width))"
                    + "x\(Int(duo.winSize.height))")
                NotificationCenter.default
                    .removeObserver(obs)
                flush(done: true)
            } else {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.5) {
                    waitInline(deadline)
                }
            }
        }
        waitInline(Date().addingTimeInterval(25))
    }
}
#endif
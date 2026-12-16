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
        if mode.contains("-winred")
            || mode.contains("-rootred")
            || mode.contains("-conred")
            || mode.contains("-transred")
            || mode.contains("-red") {
            // 采样面判别（fix_ios_launch_underlay_
            // spin）：先藏产品 underlay，再在候选
            // 面满幅红底——winred 挂 UIWindow 背
            // 部、rootred/-red 挂窗根视图背部、
            // conred 挂容器视图背部（托管视图之
            // 下）、transred 挂过渡视图背部。角
            // 红=该面在远程键盘 backdrop 采样面
            // 内；角白=不在采样面。判别须剥离其
            // 余满幅底色面（窗底/容器底/SwiftUI
            // 色层），否则候选红被根层级页底遮
            // 蔽、判别无效（winred 首跑实证）。
            // rootred2 另驱动 SwiftUI 更新（搜索
            // 开合/设置导航）后复量序位，验根背
            // 安装序位稳定性。
            kbHideProductUnderlay()
            if let w = UIApplication.shared.windows
                .first(where: {
                    $0.windowLevel.rawValue == 0
                }) {
                let u = UIView(frame: w.bounds)
                u.backgroundColor = .red
                u.isUserInteractionEnabled = false
                u.tag = 0x5EED
                if mode.contains("-winred") {
                    w.addSubview(u)
                    w.sendSubviewToBack(u)
                } else if mode.contains("-conred") {
                    if let cv = kbFindContainerView(w) {
                        u.frame = cv.bounds
                        cv.addSubview(u)
                        cv.sendSubviewToBack(u)
                    }
                } else if mode.contains("-transred") {
                    if let tv = w.subviews.first {
                        u.frame = tv.bounds
                        tv.addSubview(u)
                        tv.sendSubviewToBack(u)
                    }
                } else if let rv = w
                    .rootViewController?.view {
                    u.frame = rv.bounds
                    rv.addSubview(u)
                    rv.sendSubviewToBack(u)
                }
                kbStripFullFrameBgs(w, keep: u)
                if mode.contains("rootred2") {
                    for i in 0..<3 {
                        let base = Double(i) * 2.0
                        let t1: DispatchTime =
                            .now() + 2.0 + base
                        let t2: DispatchTime =
                            .now() + 3.0 + base
                        DispatchQueue.main.asyncAfter(
                            deadline: t1) {
                            self.nav.openSettings()
                        }
                        DispatchQueue.main.asyncAfter(
                            deadline: t2) {
                            self.nav.dest = nil
                        }
                    }
                }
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

    /// 找容器视图（conred 判别专用）：VC 树
    /// 递归认 ContainerViewController 的 view。
    private func kbFindContainerView(
        _ w: UIWindow
    ) -> UIView? {
        func find(_ vc: UIViewController)
            -> UIView? {
            if String(describing: type(of: vc))
                .contains("ContainerViewController") {
                return vc.view
            }
            for c in vc.children {
                if let v = find(c) { return v }
            }
            return nil
        }
        guard let root = w.rootViewController
        else { return nil }
        return find(root)
    }

    /// 剥离满幅底色面（判别景专用）：窗底色
    /// 置 nil，窗内满幅视图（帧=窗 bounds 转
    /// 换）底色置 clear+非不透明，候选红面
    /// 除外——使角区像素只认候选面采样与否。
    private func kbStripFullFrameBgs(
        _ w: UIWindow, keep: UIView
    ) {
        w.backgroundColor = nil
        func walk(_ v: UIView) {
            if v !== keep, v !== w {
                let f = v.convert(v.bounds, to: w)
                if f == w.bounds {
                    v.backgroundColor = .clear
                    v.isOpaque = false
                }
            }
            v.subviews.forEach(walk)
        }
        walk(w)
    }

    /// 藏产品 underlay（判别景专用）：窗/窗根
    /// 两面满幅、无子视图、不交互的大面即产品
    /// underlay 本体，藏之使红底判别不被产品
    /// 层遮蔽判读。
    private func kbHideProductUnderlay() {
        guard let w = UIApplication.shared.windows
            .first(where: {
                $0.windowLevel.rawValue == 0
            }) else { return }
        for v in w.subviews
        where v.frame == w.bounds
            && v.subviews.isEmpty
            && !v.isUserInteractionEnabled {
            v.isHidden = true
        }
        if let rv = w.rootViewController?.view {
            for v in rv.subviews
            where v.frame == rv.bounds
                && v.subviews.isEmpty
                && !v.isUserInteractionEnabled {
                v.isHidden = true
            }
        }
    }

    /// 冷启 underlay 景（fix_ios_launch_
    /// underlay_spin）：启动后 3s 量三不变量
    /// ——underlay 窗内恰一枚、z 在内容层之
    /// 下、首页数据就绪（didLoad）。判定全认
    /// 序位事实（underlay index 与内容宿主窗
    /// 直子祖先 index 比较），不认类名子串
    /// （线 B 探针认 "Hosting" 子串漏
    /// UIKitPlatformViewHost 假阴性前车）。
    /// topCover 负对照：把产品 underlay 顶到
    /// 窗顶层（真序位盖内容）+开搜索升键盘，
    /// 景判定须 FAIL、生产决策行须报
    /// covered:z-above-content、截屏像素须纯
    /// 页底色——三面同红才算判定有效。
    func openLaunchUnderlayScene(
        topCover: Bool = false
    ) {
        if topCover {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1) {
                if let w = UIApplication.shared
                    .windows.first(where: {
                        $0.windowLevel.rawValue == 0
                    }), let u = w.subviews.first(
                        where: {
                            $0.frame == w.bounds
                                && $0.subviews.isEmpty
                                && !$0
                                    .isUserInteractionEnabled
                                && $0.isOpaque
                        }) {
                    w.bringSubviewToFront(u)
                }
                self.activateSearch()
            }
            // 键盘升起触发 didShow 决策行落账后
            // 收键盘：键盘在独立窗、其像素会污染
            // 盖层像素负对照（run 49750832604
            // frac=0.17 假绿实证），截屏须在键盘
            // 收起后判 App 窗纯底色。
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 4.5) {
                UIApplication.shared.windows
                    .forEach { $0.endEditing(true) }
            }
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + (topCover ? 6 : 3)) {
            var lines = ["scene=launch-underlay"]
            var underlayCount = 0
            var zBelow = false
            var frameOK = false
            if let w = UIApplication.shared
                .windows.first(where: {
                    $0.windowLevel.rawValue == 0
                }), let rv = w.rootViewController?
                    .view {
                let cands = w.subviews.filter {
                    $0.frame == w.bounds
                        && $0.subviews.isEmpty
                        && !$0.isUserInteractionEnabled
                        && $0.isOpaque
                }
                underlayCount = cands.count
                if let u = cands.first,
                   let ui = w.subviews
                       .firstIndex(of: u),
                   let ri = w.subviews
                       .firstIndex(where: {
                           rv === $0
                               || rv.isDescendant(of: $0)
                       }) {
                    zBelow = ui < ri
                    frameOK = u.frame == w.bounds
                }
            }
            if let w = UIApplication.shared
                .windows.first(where: {
                    $0.windowLevel.rawValue == 0
                }) {
                for (i, v) in w.subviews.enumerated() {
                    lines.append(
                        "launch-underlay subview"
                        + " z=\(i) "
                        + "\(type(of: v)) "
                        + "\(Int(v.frame.width))x"
                        + "\(Int(v.frame.height))"
                        + " op=\(v.isOpaque ? 1 : 0)")
                }
            }
            lines.append(
                "launch-underlay count="
                + "\(underlayCount)")
            lines.append(
                "launch-underlay zBelow="
                + (zBelow ? "1" : "0"))
            lines.append(
                "launch-underlay didLoad="
                + (library.didLoad ? "1" : "0"))
            let pass = underlayCount == 1
                && zBelow && frameOK
                && library.didLoad
            lines.append(
                "launch-underlay "
                + (pass ? "PASS" : "FAIL"))
            lines.append("DONE")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? lines.joined(separator: "\n")
                .write(
                    to: dir.appendingPathComponent(
                        topCover
                            ? "audit-md-launch-underlay-top.txt"
                            : "audit-md-launch-underlay.txt"),
                    atomically: true,
                    encoding: .utf8)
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
        // 判据，fix_ios_launch_underlay_spin 改
        // 判）：coverage 认窗口背部满幅不透明
        // underlay 在位（父=window、帧=窗
        // bounds、z 在窗根视图之下、不交互）；
        // host 认本地宿主类名层无不透明覆盖。
        // off/red/winred/rootred 判别景不走门
        // 禁断言（workflow 侧排除）。
        var coverageOK = false
        if let w = UIApplication.shared.windows
            .first(where: {
                $0.windowLevel.rawValue == 0
            }), let rv = w.rootViewController?.view,
           let u = w.subviews.first(where: {
               $0.frame == w.bounds
                   && $0.isOpaque
                   && !$0.isHidden
                   && !$0.isUserInteractionEnabled
                   && $0.subviews.isEmpty
           }),
           let ui = w.subviews.firstIndex(of: u),
           let ri = w.subviews.firstIndex(where: {
               rv === $0 || rv.isDescendant(of: $0)
           }),
           ui < ri {
            coverageOK = true
        }
        let hostOK = !cornerHits.contains {
            $0.contains("InputSet")
                || $0.contains("Keyboard")
                || $0.contains("RemoteKeyboard")
        }
        lines.append("kb-corner2 coverage="
            + (coverageOK
                ? "window-underlay PASS"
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
}
#endif

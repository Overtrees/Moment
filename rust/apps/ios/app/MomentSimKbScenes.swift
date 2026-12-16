// 键盘白角/搜索键盘 sim 景（自 MomentSimScenes 拆出，体量锁）：仅 sim 构建编入。
import Foundation
import SwiftUI

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    func openHomeSearchKbScene(mode: String = "home-search-kb") {
        // 判别景：应用窗涂红，圆角外三角变红=
        // 应用窗后景、白=键盘镜像层。
        UIApplication.shared.windows.first(
            where: { $0.windowLevel.rawValue == 0 })?
            .backgroundColor = .red
        if mode == "kb-search-windowbg" {
            UIApplication.shared.windows.first(
                where: { $0.windowLevel.rawValue == 0 })?
                .backgroundColor = T.bgUI
        }
        if mode == "kb-search-underlay" {
            if let w = UIApplication.shared.windows
                .first(where: {
                    $0.windowLevel.rawValue == 0
                }), let rv = w.rootViewController?.view {
                let u = UIView(frame: w.bounds)
                u.backgroundColor = T.bgUI
                u.isUserInteractionEnabled = false
                rv.addSubview(u)
                rv.sendSubviewToBack(u)
            }
        }
        if mode == "kb-search-dark" {
            UIApplication.shared.windows.first(
                where: { $0.windowLevel.rawValue == 0 })?
                .overrideUserInterfaceStyle = .dark
        }
        if mode == "kb-plain-field" {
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
        }
        for i in 0..<12 {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1.0
                    + Double(i) * 0.5) {
                activateSearch()
            }
        }
        if mode == "kb-search-accessory" || mode == "kb-search-fieldbg" {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 3) {
                func find(_ v: UIView) -> UITextField? {
                    if let f = v as? UITextField {
                        return f
                    }
                    for s in v.subviews {
                        if let r = find(s) { return r }
                    }
                    return nil
                }
                if let w = UIApplication.shared.windows
                    .first(where: {
                        $0.windowLevel.rawValue == 0
                    }), let f = find(w) {
                    if mode == "kb-search-fieldbg" {
                        f.backgroundColor = T.bgUI
                        f.keyboardAppearance = .light
                        f.reloadInputViews()
                    }
                    let acc = UIView(frame: CGRect(
                        x: 0, y: 0, width: 402,
                        height: 1))
                    acc.backgroundColor = .clear
                    if mode == "kb-search-accessory" {
                        f.inputAccessoryView = acc
                        f.reloadInputViews()
                    }
                }
            }
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 8) {
            func rgb(_ c: UIColor?) -> String {
                guard let c else { return "nil" }
                var r: CGFloat = 0, g: CGFloat = 0
                var b: CGFloat = 0, a: CGFloat = 0
                let tc = UITraitCollection(
                    userInterfaceStyle: .light)
                c.resolvedColor(with: tc)
                    .getRed(&r, green: &g, blue: &b,
                            alpha: &a)
                return "(\(Int(r * 255)),"
                    + "\(Int(g * 255)),"
                    + "\(Int(b * 255)),"
                    + "\(String(format: "%.2f", a)))"
            }
            var lines: [String] = []
            func dump(_ v: UIView, _ d: Int) {
                guard d <= 9 else { return }
                let f = v.frame
                lines.append(
                    String(repeating: "  ", count: d)
                    + "\(type(of: v)) "
                    + "x=\(Int(f.minX)) y=\(Int(f.minY)) "
                    + "w=\(Int(f.width)) "
                    + "h=\(Int(f.height)) bg="
                    + rgb(v.backgroundColor)
                    + " opaque=\(v.isOpaque ? 1 : 0)"
                    + " cr=\(Int(v.layer.cornerRadius))"
                    + " mask=\(v.layer.masksToBounds ? 1 : 0)")
                v.subviews.forEach { dump($0, d + 1) }
            }
            for w in UIApplication.shared.windows {
                lines.append("WIN \(type(of: w)) "
                    + "level=\(w.windowLevel.rawValue) "
                    + "bg=" + rgb(w.backgroundColor))
                dump(w, 0)
            }
            func ldump(_ l: CALayer, _ d: Int) {
                guard d <= 6 else { return }
                lines.append("L" + String(
                    repeating: "  ", count: d)
                    + "\(type(of: l)) f="
                    + "\(Int(l.frame.minX)),"
                    + "\(Int(l.frame.minY)),"
                    + "\(Int(l.frame.width))x"
                    + "\(Int(l.frame.height))"
                    + " bg=\(String(describing: l.backgroundColor))"
                    + " op=\(l.isOpaque ? 1 : 0)"
                    + " cr=\(Int(l.cornerRadius))"
                    + " contents=\(l.contents == nil ? 0 : 1)")
                l.sublayers?.forEach { ldump($0, d + 1) }
            }
            for w in UIApplication.shared.windows
            where w.windowLevel.rawValue > 0 {
                ldump(w.layer, 0)
            }
            lines.append("pageRGB=(218,227,240)")
            lines.append("DONE")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? lines.joined(separator: "\n").write(
                to: dir.appendingPathComponent(
                    "audit-md-\(mode).txt"),
                atomically: true, encoding: .utf8)
        }
    }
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
}
#endif
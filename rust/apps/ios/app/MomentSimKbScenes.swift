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

    /// 搜索键盘保持景（fix_search_kb_auto-
    /// dismiss，用户 2026-12-16 真机：点搜索
    /// 键盘升起后自动收起、再点正常）：单次
    /// activateSearch 真入口（旧景 12 连发
    /// activate 每 0.5s 重 arm，自动收起被连
    /// 发掩盖、景绿假绿），升起后保持采样
    /// 两拍、辞焦、再点保持两拍，逐拍断言
    /// 焦点真值+键盘在位账。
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
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.0) {
            self.activateSearch()
        }
        // hold1 只断焦点未被自动收起：冷键盘
        // didShow 可迟于升起 1.5s（run
        // 49688437714 实测 kb=0 focused=1），
        // kb 在位断言归 hold2。
        sample("hold1", 2.5, expectOpen: false)
        sample("hold2", 4.5, expectOpen: true)
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 5.0) {
            self.resignSearch(src: "sim")
        }
        sample("closed", 6.0, expectOpen: false)
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 6.5) {
            self.activateSearch()
        }
        sample("rehold1", 8.0, expectOpen: true)
        sample("rehold2", 10.0, expectOpen: true)
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 10.5) {
            lines.append("DONE")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? lines.joined(separator: "\n").write(
                to: dir.appendingPathComponent(
                    "audit-md-search-hold.txt"),
                atomically: true, encoding: .utf8)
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
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.0) {
            self.searchFocused = true
        }
        sample("hold1", 2.5) {
            self.searchFocused && SearchFocusGate
                .shared.keyboardVisible }
        sample("hold2", 4.5) {
            self.searchFocused && SearchFocusGate
                .shared.keyboardVisible }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 5.0) {
            UIApplication.shared.sendAction(
                #selector(UIResponder
                    .resignFirstResponder),
                to: nil, from: nil, for: nil)
        }
        // 判读行非 PASS/FAIL 门：focused 值
        // 即 hideSync 去留证据，workflow 只
        // 计数 hold/rehold 四拍。
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 5.2) {
            lines.append("search-raw syshide-sync"
                + " focused="
                + "\(self.searchFocused ? 1 : 0)")
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 6.5) {
            self.searchFocused = true
        }
        sample("rehold1", 8.0) {
            self.searchFocused && SearchFocusGate
                .shared.keyboardVisible }
        sample("rehold2", 10.0) {
            self.searchFocused && SearchFocusGate
                .shared.keyboardVisible }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 10.5) {
            lines.append("DONE")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? lines.joined(separator: "\n").write(
                to: dir.appendingPathComponent(
                    "audit-md-search-hold-raw.txt"),
                atomically: true, encoding: .utf8)
        }
    }
}
#endif

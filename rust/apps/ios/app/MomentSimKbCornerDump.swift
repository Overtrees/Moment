// 键盘白角判别景图层/几何账 dump（kb-corner2，自 MomentSimKbCornerScenes 拆出，SZ216 体量锁 2026-12-17 合流）：仅 sim 构建编入。
import Foundation
import SwiftUI

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    func kbCorner2Dump(mode: String) {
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
        // 几何账+角区点位图层账（2026-12-16
        // 安全区排查）：关键视图 frame 与
        // safeAreaInsets 逐条，角区点位（键盘
        // 顶下 6pt、左缘 2pt）覆盖图层逐层列
        // （contents 有无/bg/opaque/frame），
        // 滚动面底色现值同账。
        if let w = UIApplication.shared.windows
            .first(where: {
                $0.windowLevel.rawValue == 0
            }) {
            func geom(_ tag: String, _ v: UIView?) {
                guard let v else {
                    lines.append("GEOM \(tag) absent")
                    return
                }
                let f = v.convert(v.bounds, to: w)
                let sa = v.safeAreaInsets
                lines.append(
                    "GEOM \(tag) "
                    + "\(type(of: v)) "
                    + "win=\(Int(f.minX)),"
                    + "\(Int(f.minY)) "
                    + "\(Int(f.width))x"
                    + "\(Int(f.height)) bottom="
                    + "\(Int(f.maxY)) sa=t"
                    + "\(Int(sa.top)) b"
                    + "\(Int(sa.bottom)) l"
                    + "\(Int(sa.left)) r"
                    + "\(Int(sa.right)) bg="
                    + rgb(v.backgroundColor)
                    + " op=\(v.isOpaque ? 1 : 0)")
            }
            geom("window", w)
            let cv = kbFindContainerView(w)
            if let cv {
                let regions = kbSafeRegions(
                    cv.subviews.first)
                lines.append(
                    "CONTAINER3 post boundsEq="
                    + (cv.bounds == w.bounds
                        ? "1" : "0")
                    + " saBottom="
                    + "\(Int(cv.safeAreaInsets.bottom))"
                    + " hostRegions=" + regions)
                let dir = FileManager.default.urls(
                    for: .documentDirectory,
                    in: .userDomainMask)[0]
                if let pre = try? String(
                    contentsOf: dir
                        .appendingPathComponent(
                            "kb-container3-pre.txt"),
                    encoding: .utf8) {
                    lines.append(pre)
                }
            }
            geom("container", cv)
            geom("rootVCView",
                 w.rootViewController?.view)
            geom("innerHosting", cv?.subviews.first)
            func firstScroll(_ v: UIView)
                -> UIScrollView? {
                if let s = v as? UIScrollView {
                    return s
                }
                for s in v.subviews {
                    if let r = firstScroll(s) {
                        return r
                    }
                }
                return nil
            }
            if let sv = firstScroll(w) {
                geom("scroll", sv)
                lines.append(
                    "GEOM scrollContentBg="
                    + rgb(sv.backgroundColor)
                    + " insetB="
                    + "\(Int(sv.contentInset.bottom))"
                    + " adjB="
                    + "\(Int(sv.adjustedContentInset.bottom))")
            }
            // 键盘顶认 keyboardLayoutGuide 实测
            // 帧（写死单机值换机型角区点错位）；
            // 引导缺失显式 FAIL、点位移出屏外
            // 不发假账。
            let kbGuide = cv?.keyboardLayoutGuide
                .layoutFrame
            let kbTopOpt: CGFloat? =
                (kbGuide?.height ?? 0) > 0
                ? kbGuide?.minY : nil
            if kbTopOpt == nil {
                lines.append(
                    "CORNER-PT FAIL kbtop-missing")
            }
            let kbTop = kbTopOpt ?? -100
            // kbTop 实测发布（线 B）：角区扫描认景实测
            // 键盘顶，不认 workflow 夹具字面（546 为单
            // 机竖屏值，换机型/键盘高即错位）；
            // kb_pixel_scan 认 audit 本行优先于 argv。
            // 引导缺失时 kbTop=-100，扫描回落 argv 并
            // 在账面标源，不假报实测。
            lines.append("kb-corner2 kbTop=\(Int(kbTop))")
            let pt = CGPoint(x: 2, y: kbTop + 6)
            func walkLayer(
                _ l: CALayer, _ path: String) {
                let f = l.convert(l.bounds, to: w.layer)
                if f.contains(pt), !l.isHidden,
                   l.opacity > 0.01 {
                    lines.append(
                        "CORNER-PT \(path) "
                        + "\(type(of: l)) "
                        + "contents="
                        + (l.contents != nil
                            ? "1" : "0")
                        + " bg="
                        + rgb(l.backgroundColor
                            .map {
                                UIColor(cgColor: $0)
                            })
                        + " op="
                        + (l.isOpaque ? "1" : "0")
                        + " frame="
                        + "\(Int(f.minX)),"
                        + "\(Int(f.minY)) "
                        + "\(Int(f.width))x"
                        + "\(Int(f.height))")
                }
                for (i, s) in (l.sublayers ?? [])
                    .enumerated() {
                    walkLayer(s, path + "/\(i)")
                }
            }
            walkLayer(w.layer, "win")
            // 红线角区坐标归层：左上/右上/中上
            // 三点逐点列覆盖层（自后向前），归
            // 属三选一（绘制面/磨砂透出/裁切留
            // 白）由层账实证。
            for (tag, px) in [
                ("L", 2.0),
                ("R", Double(w.bounds.width) - 2),
                ("M", Double(w.bounds.width) / 2),
            ] {
                let p = CGPoint(x: px, y: kbTop + 6)
                func attr(
                    _ l: CALayer, _ path: String) {
                    let f = l.convert(
                        l.bounds, to: w.layer)
                    if f.contains(p), !l.isHidden,
                       l.opacity > 0.01 {
                        lines.append(
                            "ATTR \(tag) \(path) "
                            + "\(type(of: l)) "
                            + "contents="
                            + (l.contents != nil
                                ? "1" : "0")
                            + " bg="
                            + rgb(l.backgroundColor
                                .map {
                                    UIColor(
                                        cgColor: $0)
                                })
                            + " op="
                            + (l.isOpaque
                                ? "1" : "0")
                            + " masks="
                            + (l.masksToBounds
                                ? "1" : "0")
                            + " lcr="
                            + "\(Int(l.cornerRadius))")
                    }
                    for (i, s) in (l.sublayers ?? [])
                        .enumerated() {
                        attr(s, path + "/\(i)")
                    }
                }
                attr(w.layer, "win")
            }
            // 容器布局引导账：additionalSafeArea
            // Insets 与 keyboardLayoutGuide 当刻
            // 值（逐帧账见 KBFRAME 文件行）。
            if let cv {
                lines.append(
                    "GUIDE addSA="
                    + "\(Int(cv.safeAreaInsets.bottom))"
                    + " kbGuideTop="
                    + "\(Int(cv.keyboardLayoutGuide.layoutFrame.minY))"
                    + " kbGuideH="
                    + "\(Int(cv.keyboardLayoutGuide.layoutFrame.height))")
                let dir = FileManager.default.urls(
                    for: .documentDirectory,
                    in: .userDomainMask)[0]
                if let frames = try? String(
                    contentsOf: dir
                        .appendingPathComponent(
                            "kb-frames.txt"),
                    encoding: .utf8) {
                    lines.append(
                        contentsOf: frames
                            .split(separator: "\n")
                            .map { String($0) })
                }
            }
            // 全窗账（2026-12-16 四方向自查动态
            // 补查）：全部窗 level/frame+键盘窗
            // 子视图树，证无我方层垫键盘玻璃下、
            // 键盘窗内无我方改动残留。
            for (wi, win) in UIApplication.shared
                .windows.enumerated() {
                lines.append(
                    "WINALL \(wi) "
                    + "\(type(of: win)) level="
                    + "\(win.windowLevel.rawValue) "
                    + "frame="
                    + "\(Int(win.frame.minX)),"
                    + "\(Int(win.frame.minY)) "
                    + "\(Int(win.frame.width))x"
                    + "\(Int(win.frame.height)) bg="
                    + rgb(win.backgroundColor)
                    + " op=\(win.isOpaque ? 1 : 0)"
                    + " key=\(win.isKeyWindow ? 1 : 0)")
                if win.windowLevel.rawValue > 0 {
                    func kwalk(
                        _ v: UIView, _ d: Int) {
                        guard d <= 8 else { return }
                        let f = v.convert(
                            v.bounds, to: win)
                        lines.append(
                            "KBWIN "
                            + String(
                                repeating: "  ",
                                count: d)
                            + "\(type(of: v)) "
                            + "frame="
                            + "\(Int(f.minX)),"
                            + "\(Int(f.minY)) "
                            + "\(Int(f.width))x"
                            + "\(Int(f.height)) bg="
                            + rgb(v.backgroundColor)
                            + " op="
                            + (v.isOpaque ? "1" : "0")
                            + " alpha="
                            + String(
                                format: "%.2f",
                                v.alpha)
                            + " hidden="
                            + (v.isHidden ? "1" : "0")
                            + " masks="
                            + (v.layer.masksToBounds
                                ? "1" : "0")
                            + " clip="
                            + (v.clipsToBounds
                                ? "1" : "0")
                            + " lcr="
                            + "\(Int(v.layer.cornerRadius))"
                            + " contents="
                            + (v.layer.contents != nil
                                ? "1" : "0")
                            + " id="
                            + (v.accessibilityIdentifier
                                ?? "-"))
                        for s in v.subviews {
                            kwalk(s, d + 1)
                        }
                    }
                    kwalk(win, 0)
                }
            }
        }
        lines.append("OPAQUE-LAYERS begin")
        lines.append(contentsOf: cornerHits)
        lines.append("OPAQUE-LAYERS end count="
            + "\(cornerHits.count)")
        // 门禁判定行（2026-12-16 分层诊断验收
        // 判据，fix_ios_launch_underlay_spin 改
        // 判）：coverage 认背景面在位
        // （identifier 认 KbBackdropSurface、
        // 可见、不透明、帧满窗）；host 认本地
        // 宿主类名层无不透明覆盖。判别景不走
        // 门禁断言（workflow 侧排除）。
        var coverageOK = false
        if let w = UIApplication.shared.windows
            .first(where: {
                $0.windowLevel.rawValue == 0
            }), let sf = kbFindBackdropSurface(w),
           !sf.isHidden, sf.isOpaque {
            let f = sf.convert(sf.bounds, to: w)
            // 采样链全透明同判（任一不透明祖先
            // 挡采样，run 49788351853 实锤）。
            var chainOK = true
            if let cv = kbFindContainerView(w) {
                var v: UIView? = sf.superview ?? cv
                while let cur = v, cur !== w {
                    if cur.isOpaque {
                        chainOK = false
                        break
                    }
                    v = cur.superview
                }
                if chainOK,
                   let inner = cv.subviews.first,
                   inner.isOpaque {
                    chainOK = false
                }
            } else {
                chainOK = false
            }
            // 前挡判定同生产口径：满幅无
            // contents 底色不透明层挡采样。
            if chainOK {
                func front(_ v: UIView) {
                    guard chainOK else { return }
                    if v !== w, v !== sf,
                       v.frame == w.bounds,
                       v.layer.contents == nil,
                       let bg = v.backgroundColor {
                        var r: CGFloat = 0
                        var g: CGFloat = 0
                        var b: CGFloat = 0
                        var a: CGFloat = 0
                        bg.resolvedColor(
                            with: UITraitCollection(
                                userInterfaceStyle:
                                    mode.hasSuffix(
                                        "-dark")
                                    ? .dark : .light))
                            .getRed(&r, green: &g,
                                    blue: &b,
                                    alpha: &a)
                        if a > 0.95 {
                            chainOK = false
                            return
                        }
                    }
                    v.subviews.forEach(front)
                }
                front(w)
            }
            if chainOK
                && f.width >= w.bounds.width - 1
                && f.height >= w.bounds.height - 1 {
                coverageOK = true
            }
        }
        let hostOK = !cornerHits.contains {
            $0.contains("InputSet")
                || $0.contains("Keyboard")
                || $0.contains("RemoteKeyboard")
        }
        lines.append("kb-corner2 coverage="
            + (coverageOK
                ? "repr-surface PASS"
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
}
#endif

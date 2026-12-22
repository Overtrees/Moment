// 键盘白角门禁景（kb-corner2，自 MomentSimKbScenes 拆出，体量锁）：仅 sim 构建编入。判别矩阵变体已于线 BU 退役，保留产品面景与 rootred2 采样面门禁。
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
        // 布局引导逐帧账（安全区排查③）：每
        // 100ms 记容器安全区底+键盘引导顶，
        // 查延迟一帧或偏差，落 kb-frames.txt
        // 供 dump 并入。
        for i in 0..<40 {
            DispatchQueue.main.asyncAfter(
                deadline: .now()
                    + Double(i) * 0.1) {
                guard let w = UIApplication.shared
                    .windows.first(where: {
                        $0.windowLevel
                            .rawValue == 0
                    }), let cv = self
                        .kbFindContainerView(w)
                else { return }
                let dir = FileManager.default.urls(
                    for: .documentDirectory,
                    in: .userDomainMask)[0]
                let line = "KBFRAME t=\(i * 100)"
                    + " saB="
                    + "\(Int(cv.safeAreaInsets.bottom))"
                    + " guideTop="
                    + "\(Int(cv.keyboardLayoutGuide.layoutFrame.minY))"
                    + " boundsH="
                    + "\(Int(cv.bounds.height))\n"
                let url = dir.appendingPathComponent(
                    "kb-frames.txt")
                if let h = try? FileHandle(
                    forWritingTo: url) {
                    h.seekToEndOfFile()
                    h.write(Data(line.utf8))
                    try? h.close()
                } else {
                    try? line.write(
                        to: url, atomically: true,
                        encoding: .utf8)
                }
            }
        }
        // 容器三查·升起前（安全区排查）：容器
        // bounds vs 窗 bounds、安全区底、托管
        // safeAreaRegions 含键盘否，升起前先记
        // 一行，dump 时记升起后一行对照。
        if let w = UIApplication.shared.windows
            .first(where: {
                $0.windowLevel.rawValue == 0
            }), let cv = kbFindContainerView(w) {
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            let regions = kbSafeRegions(
                cv.subviews.first)
            try? ("CONTAINER3 pre boundsEq="
                + (cv.bounds == w.bounds
                    ? "1" : "0")
                + " saBottom="
                + "\(Int(cv.safeAreaInsets.bottom))"
                + " hostRegions=" + regions)
                .write(
                    to: dir.appendingPathComponent(
                        "kb-container3-pre.txt"),
                    atomically: true,
                    encoding: .utf8)
        }
        if mode.contains("rootred2") {
            // 采样面门禁（线 BU 退役判别矩阵后
            // 唯一保留面）：判别矩阵定案根托管
            // 视图绘制面在采样面内，本景作常驻
            // 门禁——根视图背部满幅红+剥离其余
            // 满幅底色+驱动 SwiftUI 更新复量序
            // 位，角红=采样链通（workflow
            // ROOTRED2 gate）。其余判别变体
            // （winred/conred/transred/clearhost/
            // reprbg/drawbg/bgonly/xhost）判别
            // 任务已完成，线 BU 退役。
            kbHideBackdropSurface()
            if let w = UIApplication.shared.windows
                .first(where: {
                    $0.windowLevel.rawValue == 0
                }), let rv = w
                    .rootViewController?.view {
                let u = UIView(frame: rv.bounds)
                u.backgroundColor = .red
                u.isUserInteractionEnabled = false
                u.tag = 0x5EED
                rv.addSubview(u)
                rv.sendSubviewToBack(u)
                kbStripFullFrameBgs(w, keep: u)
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
        } else if mode.contains("editor") {
            // 编辑页对照面（安全区排查三路对
            // 照）：推编辑页+聚焦文本视图升键
            // 盘，几何/角区账同口径 dump。纯色
            // 背景锁面（线 W，2026-12-18 真机
            // 日志编辑页 coverage=chain-opaque:
            // front:MemoBackgroundLayerView）：
            // 备忘底色 #e8d0d4 纯色态，角区像
            // 素须与底色对账（workflow 像素扫
            // 描判读）；-off 负对照另清备忘层
            // 底色，角区须脱离底色判红。
            let now = Clock.isoNow()
            var item = MemoItem(
                id: "sim-kbgeom", title: "kb-geom",
                pinned: false, createdAt: now,
                updatedAt: now,
                blocks: [BlockState(node: [
                    "id": "sim-kbgeom-0",
                    "type": "paragraph",
                    "children": [[
                        "text": "几何排查正文"]],
                ])])
            item.raw["bgColor"] = "#e8d0d4"
            if mode.hasSuffix("-off") {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 3) {
                    func clearMemoBg(_ v: UIView) {
                        if v.accessibilityIdentifier
                            == "memo-background" {
                            v.backgroundColor = .clear
                            v.isOpaque = false
                        }
                        v.subviews.forEach(clearMemoBg)
                    }
                    UIApplication.shared.windows
                        .forEach(clearMemoBg)
                }
            }
            let ed = EditorModel(item: item,
                                 library: library)
            nav.editorHost.pushEditor(
                ed, kind: "open") { item in
                openLinkedMemo(item)
            }
            for i in 0..<10 {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 1.5
                        + Double(i) * 0.8) {
                    func findTV(_ v: UIView)
                        -> UITextView? {
                        if let t = v as? UITextView {
                            return t
                        }
                        for s in v.subviews {
                            if let r = findTV(s) {
                                return r
                            }
                        }
                        return nil
                    }
                    if let w = UIApplication.shared
                        .windows.first(where: {
                            $0.windowLevel
                                .rawValue == 0
                        }), let tv = findTV(w),
                       !tv.isFirstResponder {
                        tv.becomeFirstResponder()
                    }
                }
            }
        } else if mode.contains("weather") {
            for i in 0..<6 {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + Double(i) * 1.5) {
                    nav.openSettings()
                }
            }
            for i in 0..<14 {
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
            deadline: .now()
                + (mode.contains("weather")
                    ? 13 : 9)) {
            kbCorner2Dump(mode: mode)
        }
    }

    /// 找容器视图：VC 树
    /// 递归认 ContainerViewController 的 view。
    func kbFindContainerView(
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

    /// 藏产品背景面（判别景专用）：identifier
    /// 认 KbBackdropSurface 面并藏之，使红底
    /// 判别不被产品层遮蔽判读。
    private func kbHideBackdropSurface() {
        guard let w = UIApplication.shared.windows
            .first(where: {
                $0.windowLevel.rawValue == 0
            }) else { return }
        kbFindBackdropSurface(w)?.isHidden = true
    }

    /// 认背景面：identifier 事实判定（与生产
    /// kbDecisionLog 同口径）。
    func kbFindBackdropSurface(
        _ v: UIView
    ) -> UIView? {
        if v.accessibilityIdentifier
            == "kb-backdrop-surface" {
            return v
        }
        for s in v.subviews {
            if let f = kbFindBackdropSurface(s) {
                return f
            }
        }
        return nil
    }

    /// 冷启背景面景（fix_ios_launch_
    /// underlay_spin）：启动后 3s 量三不变量
    /// ——根视图零外来满幅子视图（foreign=0，
    /// 盖层形态结构性不存在）、背景面在位且
    /// 帧满窗（identifier 认面）、首页数据就
    /// 绪（didLoad）。判定全认事实（identifier
    /// +帧+根子视图枚举），不认类名子串
    /// （线 B 探针认 "Hosting" 子串漏
    /// UIKitPlatformViewHost 假阴性前车）。
    /// topCover 负对照：藏背景面+窗底染红+
    /// 开搜索升键盘，景判定须 FAIL、生产
    /// 决策行须报 none:hidden、截屏角区须
    /// 红（run 49816647218 实锤：链清后窗
    /// 底色亦被采样，藏面角区仍页底色；
    /// 染红证采样链通达窗层）——三面同判
    /// 才算判定有效。
    func openLaunchUnderlayScene(
        topCover: Bool = false
    ) {
        if topCover {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1) {
                if let w = UIApplication.shared
                    .windows.first(where: {
                        $0.windowLevel.rawValue == 0
                    }) {
                    w.backgroundColor = .red
                }
                self.kbHideBackdropSurface()
                self.activateSearch()
            }
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + (topCover ? 6 : 3)) {
            var lines = ["scene=launch-underlay"]
            var foreign = -1
            var surface = 0
            if let w = UIApplication.shared
                .windows.first(where: {
                    $0.windowLevel.rawValue == 0
                }), let rv = w.rootViewController?
                    .view {
                foreign = rv.subviews.filter {
                    $0.frame == rv.bounds
                        && $0.subviews.isEmpty
                        && !$0.isUserInteractionEnabled
                        && $0.isOpaque
                }.count
                if let sf = kbFindBackdropSurface(w),
                   !sf.isHidden {
                    let f = sf.convert(
                        sf.bounds, to: w)
                    var chainOK = true
                    if let cv = kbFindContainerView(w) {
                        var v: UIView? = sf.superview ?? cv
                        while let cur = v, cur !== w {
                            if cur.isOpaque {
                                chainOK = false
                                lines.append(
                                    "launch-underlay"
                                    + " chainBlocker="
                                    + "\(type(of: cur))")
                                break
                            }
                            v = cur.superview
                        }
                        if chainOK,
                           let inner = cv.subviews
                               .first,
                           inner.isOpaque {
                            chainOK = false
                        }
                    } else {
                        chainOK = false
                    }
                    if chainOK
                        && f.width
                            >= w.bounds.width - 1
                        && f.height
                            >= w.bounds.height - 1 {
                        surface = 1
                    }
                }
                for (i, v) in rv.subviews.enumerated() {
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
                "launch-underlay foreign="
                + "\(foreign)")
            lines.append(
                "launch-underlay surface="
                + "\(surface)")
            lines.append(
                "launch-underlay didLoad="
                + (library.didLoad ? "1" : "0"))
            let pass = foreign == 0
                && surface == 1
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

    /// safeAreaRegions 安全读取（KVC 前先
    /// responds 守卫，防 NSUnknownKey 崩）。
    func kbSafeRegions(
        _ v: UIView?
    ) -> String {
        guard let v,
              v.responds(to: NSSelectorFromString(
                  "safeAreaRegions"))
        else { return "n/a" }
        return (v.value(forKey: "safeAreaRegions")
            as? NSObject)?.description ?? "n/a"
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
                    // 页底识别认 T.bg 现算，不写死
                    // RGB（令牌改值识别面同步）。
                    var wr: CGFloat = 0
                    var wg: CGFloat = 0
                    var wb: CGFloat = 0
                    var wa: CGFloat = 0
                    T.bgUI.resolvedColor(
                        with: UITraitCollection(
                            userInterfaceStyle: .light))
                        .getRed(&wr, green: &wg,
                                blue: &wb, alpha: &wa)
                    if Int(r * 255) == Int(wr * 255),
                       Int(g * 255) == Int(wg * 255),
                       Int(b * 255) == Int(wb * 255) {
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

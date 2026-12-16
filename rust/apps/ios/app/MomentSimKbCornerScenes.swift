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
        if mode.contains("-xhost") {
            // 最小交叉对照：同一首页搜索面放纯
            // UIHostingController 作根 VC（无容
            // 器），唤起同一键盘量角区——仅容器
            // 白则锁死容器/窗配置。
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1) {
                guard let w = UIApplication.shared
                    .windows.first(where: {
                        $0.windowLevel
                            .rawValue == 0
                    }) else { return }
                let host = UIHostingController(
                    rootView: ZStack {
                        KbBackdropSurface()
                            .frame(
                                maxWidth: .infinity,
                                maxHeight: .infinity)
                            .ignoresSafeArea(
                                [.container,
                                 .keyboard])
                        ListView(library: self.library)
                    })
                w.rootViewController = host
            }
        }
        if mode.contains("-bgonly") {
            // 采样规则判别（contents vs
            // backgroundColor-only）：容器只设
            // backgroundColor=T.bgUI（无
            // contents），祖先链清透明、藏背景
            // 面。角区透页底=bgColor 面被采样；
            // 白=backdrop 只认 contents 承载。
            kbHideBackdropSurface()
            if let w = UIApplication.shared.windows
                .first(where: {
                    $0.windowLevel.rawValue == 0
                }), let cv = kbFindContainerView(w) {
                var v: UIView? = cv.superview
                while let cur = v, cur !== w {
                    cur.backgroundColor = .clear
                    cur.isOpaque = false
                    v = cur.superview
                }
                cv.layer.contents = nil
                cv.backgroundColor = T.bgUI
                cv.isOpaque = true
            }
        }
        if mode.contains("-drawbg") {
            // 备选判别（同原理零序位风险）：容器
            // 视图自身 layer.contents 绘制 T.bgUI
            // （无子视图），根托管+平台宿主清透
            // 明、藏 representable 面。角区透页底
            // =容器自绘面被采样。
            kbHideBackdropSurface()
            if let w = UIApplication.shared.windows
                .first(where: {
                    $0.windowLevel.rawValue == 0
                }), let cv = kbFindContainerView(w) {
                var v: UIView? = cv.superview
                while let cur = v, cur !== w {
                    cur.backgroundColor = .clear
                    cur.isOpaque = false
                    v = cur.superview
                }
                // trait 解析绘制（验收标准：随
                // trait 变化重绘、非缓存静态色；
                // 产品化须 traitCollectionDidChange
                // 失效重绘，本景按当刻 trait 解析）。
                let img = UIGraphicsImageRenderer(
                    size: CGSize(width: 4, height: 4)
                ).image { ctx in
                    T.bgUI.resolvedColor(
                        with: cv.traitCollection)
                        .setFill()
                    ctx.fill(CGRect(
                        x: 0, y: 0,
                        width: 4, height: 4))
                }
                cv.layer.contents = img.cgImage
                cv.layer.contentsGravity = .resize
                cv.isOpaque = true
            }
        }
        if mode.contains("-reprbg") {
            // 判别 3（编辑页同构路线）：内托管视
            // 图 index0 插满幅红 UIKit 面（仿根
            // ZStack 背景 representable 的落位）+
            // 祖先链透明。角区红=UIKit 绘制面进
            // 采样面，产品化换 T.bgUI representable
            // 背景（SwiftUI 管序位，无序位战争）。
            kbHideBackdropSurface()
            if let w = UIApplication.shared.windows
                .first(where: {
                    $0.windowLevel.rawValue == 0
                }), let cv = kbFindContainerView(w) {
                var v: UIView? = cv
                while let cur = v, cur !== w {
                    cur.backgroundColor = .clear
                    cur.isOpaque = false
                    v = cur.superview
                }
                if let inner = cv.subviews.first {
                    inner.isOpaque = false
                    let r = UIView(
                        frame: inner.bounds)
                    r.backgroundColor = .red
                    r.autoresizingMask = [
                        .flexibleWidth,
                        .flexibleHeight,
                    ]
                    inner.insertSubview(r, at: 0)
                }
            }
        }
        if mode.contains("-clearhost2") {
            // 祖先链透明判别：clearhost 只清根托
            // 管视图时搜索角区仍白（平台宿主不
            // 透明挡采样，run 49776770146）；
            // 本景清容器→根托管全祖先链（含窗内
            // 过渡/阴影视图）bg+不透明，窗底色
            // 保持产品值。角区透页底=采样链通。
            kbHideBackdropSurface()
            if let w = UIApplication.shared.windows
                .first(where: {
                    $0.windowLevel.rawValue == 0
                }) {
                var v: UIView? = kbFindContainerView(w)
                while let cur = v, cur !== w {
                    cur.backgroundColor = .clear
                    cur.isOpaque = false
                    v = cur.superview
                }
            }
        }
        if mode.contains("-clearhost") {
            // 透明宿主判别（fix_ios_launch_
            // underlay_spin）：藏产品 underlay，
            // 只把根托管视图底色置 clear+非不透
            // 明——角区透页底=backdrop 采样托管
            // 视图绘制内容（SwiftUI 色层），角区
            // 白=不采样。产品化候选：零外来子视
            // 图，结构上不可能盖内容。
            kbHideBackdropSurface()
            if let w = UIApplication.shared.windows
                .first(where: {
                    $0.windowLevel.rawValue == 0
                }), let rv = w.rootViewController?
                    .view {
                rv.backgroundColor = .clear
                rv.isOpaque = false
            }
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
            kbHideBackdropSurface()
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
        } else if mode.contains("editor") {
            // 编辑页对照面（安全区排查三路对
            // 照）：推编辑页+聚焦文本视图升键
            // 盘，几何/角区账同口径 dump。
            let now = Clock.isoNow()
            let item = MemoItem(
                id: "sim-kbgeom", title: "kb-geom",
                pinned: false, createdAt: now,
                updatedAt: now,
                blocks: [BlockState(node: [
                    "id": "sim-kbgeom-0",
                    "type": "paragraph",
                    "children": [[
                        "text": "几何排查正文"]],
                ])])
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
    private func kbFindBackdropSurface(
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
    private func kbSafeRegions(
        _ v: UIView?
    ) -> String {
        guard let v,
              v.responds(to: NSSelectorFromString(
                  "safeAreaRegions"))
        else { return "n/a" }
        return (v.value(forKey: "safeAreaRegions")
            as? NSObject)?.description ?? "n/a"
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
            let kbTop = 546.0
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

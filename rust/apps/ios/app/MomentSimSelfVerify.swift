// 自验批景（2026-12-17 用户指示：能自验的
// 执行）：深色三项像素面 / 头像真长按 /
// 导出失败回滚。仅 sim 编入，不改产品。
// 判据分工：景内断言状态与决策行，workflow
// 以 idb 真触摸驱动头像景、以像素扫描判深色
// 景（scripts/dark_scene_scan.py）。
import Foundation
import SwiftUI
import UIKit
import PDFKit
#if MOMENT_SIM_SCREENSHOTS

extension ListView {

    /// 条件等待单点（睡后断言根治）：0.25s
    /// 轮询谓词、超时仍执行 body 由断言照记
    /// 实际值判红，不固定睡猜落定。
    func svWait(_ timeout: Double,
                _ cond: @escaping () -> Bool,
                _ body: @escaping (Bool) -> Void) {
        var left = max(1, Int(timeout / 0.25))
        func tick() {
            if cond() { body(true); return }
            left -= 1
            if left <= 0 { body(false); return }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.25) { tick() }
        }
        tick()
    }

    // README 编辑景（线 BN）：打开种子篇进编辑页。
    // Duo 展开态首推可能被形态重建吞掉（在席登记
    // 在、画面不在），认编辑承载真入窗才算打开，
    // 未入窗重推；首推等加载+形态落定信号。
    func openReadmeStudioScene(id: String) {
        svWait(20, {
            self.library.didLoad
                && DuoChrome.shared.winSize.width > 0
        }) { _ in
            self.readmeStudioAttempt(id: id, tries: 6)
        }
    }

    private func readmeStudioAttempt(
        id: String, tries: Int) {
        let vis = readmeEditorVisible()
        svWrite("readme-studio", [
            "try=\(tries) visible=\(vis ? 1 : 0)",
            "seat=" + (EditorSeatRegistry.shared
                .currentMemoId ?? "nil"),
            "form=" + DuoChrome.shared.homeForm.rawValue,
            "win=" + "\(Int(DuoChrome.shared.winSize.width))"
                + "x\(Int(DuoChrome.shared.winSize.height))",
            "tops=" + readmeTopDescription(),
            "memo=" + (library.memos.contains {
                $0.id == id } ? "1" : "0")
                + " ro=" + (library
                    .readonlyEntryBlocked("open")
                    ? "1" : "0")
                + " memos=\(library.memos.count)",
        ])
        if vis { return }
        // 种子篇可能已被先行景（recycle 软删前两篇）
        // 移入回收：缺失时按种子原形补回再打开。
        if !library.memos.contains(where: { $0.id == id }) {
            // 种子原形补回：studio/mix 认专属构建器，
            // 其余 demo 种子（demo_music 等）认
            // demoSeedMemos 同源集按 id 取。
            var seed: String? = id == Library.studioSeedId
                ? Library.studioSeedMemo(now: Date())
                : id == Library.mixSeedId
                    ? Library.mixSeedMemo(now: Date())
                    : nil
            if seed == nil {
                for json in Library.demoSeedMemos(
                    now: Date()) {
                    if let (items, _) =
                        Library.parseStrict(
                            "[" + json + "]"),
                       items.first?.id == id {
                        seed = json
                        break
                    }
                }
            }
            if let seed,
               let (items, _) = Library.parseStrict(
                "[" + seed + "]"), let m = items.first {
                library.memos.insert(m, at: 0)
                library.touchMemos()
            }
        }
        if let m = library.memos.first(
            where: { $0.id == id }) {
            openMemo(m)
        }
        guard tries > 0 else { return }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2.5) {
            self.readmeStudioAttempt(
                id: id, tries: tries - 1)
        }
    }

    private func readmeTopDescription() -> String {
        var out: [String] = []
        for win in UIApplication.shared.windows {
            var stack: [UIViewController] = []
            if let r = win.rootViewController {
                stack = [r]
            }
            while let vc = stack.popLast() {
                if let nav = vc as? UINavigationController {
                    out.append(
                        "nav["
                        + nav.viewControllers.map {
                            String(describing: type(of: $0))
                        }.joined(separator: ",")
                        + "]")
                }
                stack.append(contentsOf: vc.children)
                if let p = vc.presentedViewController {
                    stack.append(p)
                }
            }
        }
        return out.joined(separator: ";")
    }

    private func readmeEditorVisible() -> Bool {
        guard let win = UIApplication.shared.windows
            .first(where: { $0.isKeyWindow }),
            let root = win.rootViewController
        else { return false }
        var stack: [UIViewController] = [root]
        while let vc = stack.popLast() {
            if vc is EditorHostingController,
               vc.view.window != nil,
               vc.navigationController?
                   .topViewController === vc {
                return true
            }
            stack.append(contentsOf: vc.children)
            if let p = vc.presentedViewController {
                stack.append(p)
            }
        }
        return false
    }

    func svWrite(_ scene: String,
                         _ lines: [String]) {
        let d = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? lines.joined(separator: "\n").write(
            to: d.appendingPathComponent(
                "audit-md-\(scene).txt"),
            atomically: true, encoding: .utf8)
    }

    /// DONE 带检查总数（E 路）：保留
    /// "DONE <name>" 旧形、总数追加其后；
    /// 计数谓词与 workflow 同式，默认行首
    /// "^PASS|^FAIL"，duoportrait/landscape
    /// 两景 P 谓词带检查名后缀逐景传入。
    func svDone(_ name: String,
                _ lines: [String],
                passHead: String = "PASS",
                failHead: String = "FAIL") -> String {
        "DONE \(name) "
            + SimCheckTally.suffixHead(
                lines: lines,
                passHead: passHead,
                failHead: failHead)
    }

    private func svDiagCount(_ needle: String)
        -> Int {
        DiagLog.shared.today.reduce(0) {
            $0 + ($1.text.contains(needle) ? 1 : 0)
        }
    }

    private func svFindAnchor() -> UIView? {
        func find(_ v: UIView) -> UIView? {
            if v is AvatarPressAnchorView {
                return v
            }
            for c in v.subviews {
                if let r = find(c) { return r }
            }
            return nil
        }
        for w in UIApplication.shared.windows {
            if let r = find(w) { return r }
        }
        return nil
    }

    /// 锚点未找到时的层级账（类名含 Avatar/
    /// Press 的视图计数），供景侧定因不猜。
    private func svAnchorCensus() -> String {
        var hits: [String] = []
        func walk(_ v: UIView) {
            let name = NSStringFromClass(
                type(of: v))
            if name.contains("Avatar")
                || name.contains("Press") {
                hits.append(name)
            }
            for c in v.subviews { walk(c) }
        }
        for w in UIApplication.shared.windows {
            walk(w)
        }
        return "wins="
            + "\(UIApplication.shared.windows.count)"
            + " hits="
            + hits.joined(separator: ",")
    }

    private func svFindTitleField() -> UIView? {
        func find(_ v: UIView) -> UIView? {
            if v is UITextField { return v }
            for c in v.subviews {
                if let r = find(c) { return r }
            }
            return nil
        }
        for w in UIApplication.shared.windows {
            if let r = find(w) { return r }
        }
        return nil
    }

    private func svMemo(id: String, title: String,
                        text: String,
                        bg: String?) -> MemoItem {
        let now = Clock.isoNow()
        var item = MemoItem(
            id: id, title: title, pinned: false,
            createdAt: now, updatedAt: now,
            blocks: [BlockState(node: [
                "id": id + "-b", "type": "paragraph",
                "children": [["text": text]],
            ])])
        if let bg { item.raw["bgColor"] = bg }
        return item
    }

    // 深色三项同景：恐龙头像 + 标题胶囊玻璃 +
    // 页眉白图标 + 斜杠面板玻璃。景内发布窗坐
    // 标几何靶，像素判读在 workflow 扫描脚本。
    func openSelfVerifyDarkScene() {
        UIApplication.shared.windows.first(
            where: { $0.isKeyWindow })?
            .overrideUserInterfaceStyle = .dark
        let item = svMemo(
            id: "sim-selfverify-dark",
            title: "深色自验",
            text: "深色三项自验正文：恐龙、玻璃、"
                + "页眉图标同景判读。",
            bg: "#C9D6C0")
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        svWait(15, {
            EditorSeatRegistry.shared.currentMemoId
                == "sim-selfverify-dark"
        }) { _ in
            ed.slashQuery = ""
            ed.slashSel = 0
            ed.slashBrowse = true
            ed.slashBlockId = "sim-selfverify-dark-b"
        }
        // 锚点轮询落定（编辑页入场动画后锚点
        // 才入窗，单发 +4s 实测落空）：12s 内
        // 找到即发布几何，超时带层级账 FAIL。
        func publish(_ left: Int) {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.5) { [self] in
            var lines: [String] = []
            func chk(_ name: String, _ ok: Bool,
                     _ extra: String = "") {
                lines.append(
                    "\(ok ? "PASS" : "FAIL") \(name)"
                    + (extra.isEmpty
                        ? "" : " \(extra)"))
            }
            guard let anchor = svFindAnchor(),
                  let win = anchor.window else {
                if left > 0 {
                    publish(left - 1)
                    return
                }
                chk("anchor-in-window", false,
                    svAnchorCensus()
                    + " bgColor="
                    + (ed.bgColor ?? "nil"))
                lines.append(svDone(
                    "selfverify-dark", lines))
                svWrite("selfverify-dark", lines)
                return
            }
            lines.append(
                "bgColor=" + (ed.bgColor ?? "nil"))
            lines.append(
                "bgapply="
                + (DiagLog.shared.today.last(
                    where: {
                        $0.text.contains("BGAPPLY")
                    })?.text ?? "none"))
            chk("anchor-in-window", true)
            chk("dark-trait",
                anchor.traitCollection
                    .userInterfaceStyle == .dark)
            let af = anchor.convert(
                anchor.bounds, to: nil)
            let winW = win.bounds.width
            let winH = win.bounds.height
            lines.append(
                "geom win=\(Int(winW))x\(Int(winH))"
                + " avatar=\(Int(af.minX)),"
                + "\(Int(af.minY)),\(Int(af.width))"
                + "x\(Int(af.height))")
            // 返回/更多采样点认逐钮实测帧中心
            // （线 S）：旧布局常数派生（39/winW-39/
            // avatar+23）顶栏布局变更即采样错位；
            // 帧缺失记 FAIL 不发估式几何。
            let backF = EditorView.EditorUI
                .simCurrent?.backBtnFrame
            let moreF = EditorView.EditorUI
                .simCurrent?.moreBtnFrame
            let framesOk = (backF?.width ?? 0) > 0
                && (moreF?.width ?? 0) > 0
            chk("header-frames", framesOk,
                framesOk ? "" : "frame-missing")
            if framesOk, let backF, let moreF {
                lines.append(
                    "geom back=\(Int(backF.midX)),"
                    + "\(Int(backF.midY))"
                    + " more=\(Int(moreF.midX)),"
                    + "\(Int(moreF.midY))")
            }
            if let field = svFindTitleField() {
                chk("title-field", true)
                let ff = field.convert(
                    field.bounds, to: nil)
                lines.append(
                    "geom capsule="
                    + "\(Int(ff.minX - 20)),"
                    + "\(Int(af.maxY + 6)),"
                    + "\(Int(ff.width + 40))x"
                    + "\(Int(DuoChrome.shared.editorTitleCapsuleBaseH))")
            } else {
                chk("title-field", false)
            }
            // 备忘背景面在位且底色未被采样链清
            // 链误清（188 回归锁）：认标识找层、
            // 解析色与 memoBgUI 深档逐值对账。
            func findBg(_ v: UIView) -> UIView? {
                if v.accessibilityIdentifier
                    == "memo-background" {
                    return v
                }
                for c in v.subviews {
                    if let r = findBg(c) {
                        return r
                    }
                }
                return nil
            }
            if let bgv = findBg(win),
               let bgc = bgv.backgroundColor {
                var r: CGFloat = 0, g: CGFloat = 0
                var b: CGFloat = 0, a: CGFloat = 0
                bgc.resolvedColor(
                    with: bgv.traitCollection)
                    .getRed(&r, green: &g,
                            blue: &b, alpha: &a)
                // 期望认 memoBgUI 产品单点现算
                // （压暗比只在产品一处，景侧不
                // 复刻 0.55 与原色分量）。
                var er: CGFloat = 0, eg: CGFloat = 0
                var eb: CGFloat = 0, ea: CGFloat = 0
                T.memoBgUI(ed.bgColor).resolvedColor(
                    with: bgv.traitCollection)
                    .getRed(&er, green: &eg, blue: &eb,
                            alpha: &ea)
                chk("bg-surface",
                    a > 0.95
                    && abs(r - er) < 0.02
                    && abs(g - eg) < 0.02
                    && abs(b - eb) < 0.02,
                    "rgb=\(Int(r * 255)),"
                    + "\(Int(g * 255)),"
                    + "\(Int(b * 255))")
            } else {
                chk("bg-surface", false,
                    "memo-background missing")
            }
            let branch = DiagLog.shared.today
                .last(where: {
                    $0.text.contains(
                        "GLASS branch=")
                })?.text ?? ""
            chk("glass-branch",
                branch.contains("GLASS branch="),
                branch)
            // 深档底色认 memoBgUI 现算发布，
            // 像素扫描认此行不认写死分量。
            var gr: CGFloat = 0, gg: CGFloat = 0
            var gb: CGFloat = 0, ga: CGFloat = 0
            T.memoBgUI(ed.bgColor).resolvedColor(
                with: UITraitCollection(
                    userInterfaceStyle: .dark))
                .getRed(&gr, green: &gg, blue: &gb,
                        alpha: &ga)
            lines.append(
                "geom bg=\(Int(gr * 255)),"
                + "\(Int(gg * 255)),"
                + "\(Int(gb * 255))")
            lines.append(svDone(
                "selfverify-dark", lines))
            svWrite("selfverify-dark", lines)
            DiagLog.shared.log(.info,
                "SIM selfverify-dark geom ready")
            }
        }
        // publish 自带锚点轮询落定，不预睡。
        publish(48)
    }

    // 头像真长按景：发布锚点窗坐标靶，workflow
    // idb 真长按（--duration 0.8）→ 编辑态 →
    // 真点按 → 选图面。景内轮询状态落账。
    func openSelfVerifyAvatarScene() {
        // 长按状态行是 trace 档（默认关）：景内
        // 开档使 began 决策行入账可断言。
        DiagLog.shared.setTraceEnabled(true)
        let item = svMemo(
            id: "sim-selfverify-avatar",
            title: "头像自验",
            text: "头像长按自验正文。",
            bg: nil)
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        var lines: [String] = []
        var stage = 0
        var lastFrame: CGRect?
        var stable = 0
        func dump() {
            svWrite("selfverify-avatar", lines)
        }
        func poll(_ left: Int) {
            if left <= 0 {
                lines.append(
                    "FAIL avatar-timeout stage=\(stage)")
                lines.append(svDone(
                    "selfverify-avatar", lines))
                dump()
                return
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.5) { [self] in
                if stage == 0,
                   let anchor = svFindAnchor(),
                   anchor.window != nil {
                    let f = anchor.convert(
                        anchor.bounds, to: nil)
                    if f == lastFrame { stable += 1 }
                    else { stable = 0 }
                    lastFrame = f
                    if stable >= 2 {
                        stage = 1
                        lines.append(
                            "PASS anchor-target x="
                            + "\(Int(f.midX)) y="
                            + "\(Int(f.midY))")
                        lines.append(
                            (svDiagCount(
                                "avatar press attach"
                                + " timeout") == 0
                             && svDiagCount(
                                "avatar press attach"
                                + " failed") == 0
                             ? "PASS" : "FAIL")
                            + " attach-clean")
                        dump()
                    }
                }
                if stage == 1,
                   ed.isCardEditing(
                       EditorModel.avatarEditId) {
                    stage = 2
                    lines.append(
                        "PASS editing-on")
                    let beganLine = DiagLog.shared
                        .today.last(where: {
                            $0.text.contains(
                                "avatar press"
                                + " state=began")
                        })?.text ?? ""
                    lines.append(
                        (beganLine.isEmpty
                         ? "FAIL" : "PASS")
                        + " press-began "
                        + beganLine)
                    dump()
                }
                if stage == 2 {
                    // 呈现链整树判读：SwiftUI
                    // photosPicker 自托管 VC 呈现，
                    // 根 VC 直读 presented 会漏。
                    func anyPresented(
                        _ vc: UIViewController?)
                        -> Bool {
                        guard let vc else {
                            return false
                        }
                        if vc.presentedViewController
                            != nil {
                            return true
                        }
                        return vc.children.contains {
                            anyPresented($0)
                        }
                    }
                    let presented = anyPresented(
                        UIApplication.shared.windows
                            .first(where: {
                                $0.isKeyWindow
                            })?.rootViewController)
                    if presented {
                        stage = 3
                        lines.append(
                            "PASS picker-presented")
                        lines.append(
                            (svDiagCount(
                                "avatar press attach"
                                + " timeout") == 0
                             ? "PASS" : "FAIL")
                            + " attach-clean-final")
                        lines.append(svDone(
                            "selfverify-avatar",
                            lines))
                        dump()
                        return
                    }
                }
                poll(left - 1)
            }
        }
        poll(720)
    }

    // 编辑页横屏形态景（Duo 交叉审计缺陷锁）：
    // 手机横屏灵动岛侧安全区可达 ≥60，编辑页
    // 分支须经 homeForm 先判横屏、不得误入 Duo
    // 竖栏。景内旋转横屏后发布形态账，workflow
    // 截图扫返回钮落点（顶栏左 vs 竖栏区）。
    func openSelfVerifyEditorLandscapeScene() {
        let item = svMemo(
            id: "sim-selfverify-landscape",
            title: "横屏形态自验",
            text: "编辑页横屏形态自验正文。",
            bg: nil)
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        svWait(15, {
            EditorSeatRegistry.shared.currentMemoId
                == "sim-selfverify-landscape"
        }) { [self] _ in
            guard let ws = UIApplication.shared
                .connectedScenes.compactMap({
                    $0 as? UIWindowScene
                }).first else { return }
            ws.requestGeometryUpdate(
                .iOS(interfaceOrientations:
                        .landscapeRight)) { _ in }
            // 旋转落定认形态+返回钮帧在位，
            // 不睡固定时后断言。
            svWait(15, {
                DuoChrome.shared.homeForm
                    == .phoneLandscapeRail
                    && (EditorView.EditorUI
                        .simCurrent?.backBtnFrame?
                        .width ?? 0) > 0
            }) { [self] _ in
                let duo = DuoChrome.shared
                var lines: [String] = []
                let form = duo.homeForm.rawValue
                lines.append(
                    "form=\(form) win="
                    + "\(Int(duo.winSize.width))x"
                    + "\(Int(duo.winSize.height))"
                    + " barTrailing="
                    + "\(Int(duo.barTrailing))"
                    + " hasRail="
                    + "\(duo.hasRail ? 1 : 0)")
                lines.append(
                    (form == "phoneLandscapeRail"
                     ? "PASS" : "FAIL")
                    + " landscape-form")
                if let anchor = svFindAnchor() {
                    let f = anchor.convert(
                        anchor.bounds, to: nil)
                    lines.append(
                        "geom avatar="
                        + "\(Int(f.minX)),"
                        + "\(Int(f.minY)),"
                        + "\(Int(f.width))x"
                        + "\(Int(f.height))")
                }
                // 返回钮实测帧供像素扫描认框
                // （横屏双侧安全区使固定框落空，
                // 扫描认 FrameMeasure 帧不认
                // 常数框）。
                if let bf = EditorView.EditorUI
                    .simCurrent?.backBtnFrame,
                   bf.width > 0 {
                    lines.append(
                        "geom back="
                        + "\(Int(bf.minX)),"
                        + "\(Int(bf.minY)),"
                        + "\(Int(bf.width))x"
                        + "\(Int(bf.height))")
                }
                lines.append(svDone(
                    "selfverify-editor-landscape",
                    lines,
                    passHead: "PASS landscape-form"))
                svWrite(
                    "selfverify-editor-landscape",
                    lines)
            }
        }
    }

    // Duo 展开竖编辑页竖栏景（2026-12-18 用
    // 户裁定展开竖页眉入栏）：展开竖冷启直开
    // 编辑页，断言形态 duoRail、返回/更多钮
    // 落右侧竖栏区（x>winW−160、更多在返回
    // 下）、标题坞头像居中于内容区（中心 x
    // 距窗心 ≤60）。旧判定展开竖 inline 时
    // 形态与钮位双红（负对照）。
    func openSelfVerifyEditorDuoPortraitScene() {
        let item = svMemo(
            id: "sim-selfverify-duoportrait",
            title: "展开竖竖栏自验",
            text: "Duo 展开竖编辑页竖栏自验正文。",
            bg: nil)
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        svWait(15, {
            DuoChrome.shared.homeForm == .duoRail
                && (EditorView.EditorUI.simCurrent?
                    .backBtnFrame?.width ?? 0) > 0
                && (EditorView.EditorUI.simCurrent?
                    .moreBtnFrame?.width ?? 0) > 0
                && self.svFindAnchor() != nil
        }) { [self] _ in
            let duo = DuoChrome.shared
            var lines: [String] = []
            let form = duo.homeForm.rawValue
            lines.append(
                "form=\(form) win="
                + "\(Int(duo.winSize.width))x"
                + "\(Int(duo.winSize.height))"
                + " safeT=\(Int(duo.insets.top))"
                + " safeR="
                + "\(Int(duo.insets.trailing))"
                + " duoP="
                + "\(duo.duoUnfoldedPortrait ? 1 : 0)")
            lines.append(
                (form == "duoRail" ? "PASS" : "FAIL")
                + " duoportrait-form")
            // 右侧竖栏钮帧认逐钮实测帧通道
            // （FrameMeasure 全局帧，线 S 纪律：
            // SwiftUI 钮无 UIButton 实体、视图树
            // 猎钮恒空）；帧缺失记 FAIL 不发估式
            // 几何。判读：返回/更多钮心同列对齐
            // 中心线令牌（钮心距右缘
            // railCenterFromTrailing=48 ±4，旧右
            // 距 20 式 53 已退役）、更多在返回下、
            // 返回顶距认安全区顶+chromeTopPad
            // （±4）。
            let backF = EditorView.EditorUI
                .simCurrent?.backBtnFrame
            let moreF = EditorView.EditorUI
                .simCurrent?.moreBtnFrame
            if let backF, let moreF,
               backF.width > 0, moreF.width > 0 {
                lines.append(
                    "btn back x=\(Int(backF.minX)) "
                    + "y=\(Int(backF.minY)) "
                    + "w=\(Int(backF.width)) "
                    + "h=\(Int(backF.height))")
                lines.append(
                    "btn more x=\(Int(moreF.minX)) "
                    + "y=\(Int(moreF.minY)) "
                    + "w=\(Int(moreF.width)) "
                    + "h=\(Int(moreF.height))")
                let expectCx = duo.winSize.width
                    - DuoChrome.railCenterFromTrailing
                let expectTop = duo.insets.top
                    + duo.chromeTopPad
                let railOK =
                    abs(backF.midX - expectCx) <= 4
                    && abs(moreF.midX - expectCx)
                        <= 4
                    && moreF.minY > backF.minY
                    && abs(backF.minY - expectTop)
                        <= 4
                lines.append(
                    (railOK ? "PASS" : "FAIL")
                    + " duoportrait-railbtns")
            } else {
                lines.append(
                    "FAIL duoportrait-railbtns"
                    + " frame-missing")
            }
            if let anchor = svFindAnchor() {
                let f = anchor.convert(
                    anchor.bounds, to: nil)
                let cx = f.midX
                lines.append(
                    "geom avatar="
                    + "\(Int(f.minX)),"
                    + "\(Int(f.minY)),"
                    + "\(Int(f.width))x"
                    + "\(Int(f.height))"
                    + " centerX=\(Int(cx))")
                lines.append(
                    (abs(cx - duo.winSize.width / 2)
                        <= 60 ? "PASS" : "FAIL")
                    + " duoportrait-dockcenter")
            } else {
                lines.append(
                    "FAIL duoportrait-dockcenter"
                    + " anchor=nil")
            }
            // pass/fail 谓词对称：同认
            // duoportrait 检查族行首，FAIL 行
            // 恒入 fails、无关 FAIL 不串账。
            lines.append(svDone(
                "selfverify-editor-duoportrait",
                lines,
                passHead: "PASS duoportrait",
                failHead: "FAIL duoportrait"))
            svWrite(
                "selfverify-editor-duoportrait",
                lines)
        }
    }

    // 导出失败回滚景（S1 模拟器层）：create/
    // nav/draw 三支受控注入走真导出链。打印面
    // 失败断言回落自绘产物有效且无半截文件；
    // 自绘失败断言回调 nil、零文件；三支同断
    // 决策行、库快照全等、注入已清。末尾无注
    // 入成功导出作正对照。
    func openSelfVerifyExportFailScene() {
        let item = svMemo(
            id: "sim-selfverify-export",
            title: "导出失败自验",
            text: "导出失败回滚自验正文，"
                + "用于真导出链失败路径。",
            bg: nil)
        let ed = EditorModel(item: item,
                             library: library)
        let ctx = ExportContextBuilder
            .build(editor: ed)
        var lines: [String] = []
        func chk(_ name: String, _ ok: Bool,
                 _ extra: String = "") {
            lines.append(
                "\(ok ? "PASS" : "FAIL") \(name)"
                + (extra.isEmpty ? "" : " \(extra)"))
        }
        func libSnap() -> String {
            library.memos.map {
                "\($0.id)|\($0.updatedAt)"
            }.sorted().joined(separator: ";")
        }
        func tempSet() -> Set<String> {
            let dir = FileManager.default
                .temporaryDirectory.path
            let items = (try? FileManager.default
                .contentsOfDirectory(atPath: dir))
                ?? []
            return Set(items)
        }
        // EditorModel init 物化会调度落盘：等其
        // 落定后再取库基线，防基线被 init 保存
        // 污染成假红（回滚断言只锁导出链改动）。
        var lib0 = ""
        var baseCreate = 0
        var baseNav = 0
        var baseDraw = 0
        chk("inject-idle",
            PdfFailInject.takeCreateReason() == nil
            && !PdfFailInject.takeNav()
            && !PdfFailInject.takeDraw())
        let maker = PdfMaker()
        let drawMaker = PdfDrawMaker()
        // 保持 maker 强引至链尾（异步回调）。
        var keepAlive: [AnyObject] = [maker]
        func finish() {
            chk("lib-rollback-final",
                libSnap() == lib0)
            lines.append(svDone(
                "selfverify-export-fail", lines))
            svWrite("selfverify-export-fail",
                    lines)
            keepAlive.removeAll()
            DiagLog.shared.log(.info,
                "SIM selfverify-export-fail done")
        }
        func successControl() {
            let name = "selfverify-ok-"
                + "\(UUID().uuidString.prefix(8))"
                + ".pdf"
            drawMaker.make(ctx: ctx,
                           fileName: name) { url in
                let okFile = url.flatMap {
                    PDFDocument(url: $0)?.pageCount
                } ?? 0
                chk("success-control",
                    url != nil && okFile >= 1,
                    "pages=\(okFile)")
                if let url {
                    try? FileManager.default
                        .removeItem(at: url)
                }
                finish()
            }
        }
        // 产品契约：打印面 create/nav 失败整单
        // 回落自绘（PdfMaker.make 回落链），失败
        // 路径不得留半截文件、库零改动，回落产
        // 物须为有效 PDF；自绘 draw 失败无回落，
        // 回调 nil 且零文件。两形分别断言。
        func failCase(
            _ name: String,
            _ mode: PdfFailInject.Mode,
            _ diagNeedle: String, _ base: Int,
            _ sentinel: Bool, _ fallback: Bool,
            _ run: (String,
                    @escaping (URL?) -> Void)
                -> Void,
            _ next: @escaping () -> Void
        ) {
            let fileName = "selfverify-\(name)-"
                + "\(UUID().uuidString.prefix(8))"
                + ".pdf"
            let url = FileManager.default
                .temporaryDirectory
                .appendingPathComponent(fileName)
            let sentinelBytes = Data(
                "SENTINEL-\(name)".utf8)
            if sentinel {
                try? sentinelBytes.write(to: url)
            }
            let temp0 = tempSet()
            PdfFailInject.arm(mode)
            run(fileName) { out in
                chk("\(name)-diag",
                    svDiagCount(diagNeedle)
                        == base + 1)
                if fallback {
                    let pages = out.flatMap {
                        PDFDocument(url: $0)?
                            .pageCount
                    } ?? 0
                    chk("\(name)-fallback-valid",
                        out != nil && pages >= 1,
                        "pages=\(pages)")
                    if sentinel {
                        let now = try? Data(
                            contentsOf: url)
                        chk("\(name)-no-partial",
                            now != sentinelBytes
                            && pages >= 1)
                    }
                } else {
                    chk("\(name)-nil", out == nil)
                    chk("\(name)-file-rollback",
                        !FileManager.default
                            .fileExists(
                                atPath: url.path))
                }
                chk("\(name)-lib-rollback",
                    libSnap() == lib0)
                let extra = tempSet()
                    .subtracting(temp0)
                    .subtracting([fileName])
                chk("\(name)-temp-rollback",
                    extra.isEmpty,
                    extra.sorted()
                        .joined(separator: ","))
                chk("\(name)-inject-cleared",
                    PdfFailInject
                        .takeCreateReason() == nil
                    && !PdfFailInject.takeNav()
                    && !PdfFailInject.takeDraw())
                try? FileManager.default
                    .removeItem(at: url)
                next()
            }
        }
        // 基线认库快照连续两轮稳定（init 落盘
        // 落定信号），不睡固定时。
        var lastSnap = ""
        var snapStable = 0
        svWait(15, {
            let s = libSnap()
            if s == lastSnap {
                snapStable += 1
            } else {
                snapStable = 0
                lastSnap = s
            }
            return snapStable >= 2
        }) { _ in
            lib0 = libSnap()
            baseCreate = svDiagCount(
                "PDF make create failed:")
            baseNav = svDiagCount(
                "PDF make nav failed:")
            baseDraw = svDiagCount(
                "PDF draw failed:")
        failCase("create", .createZeroPages,
                 "PDF make create failed:",
                 baseCreate, true, true,
                 { name, done in
                     maker.make(ctx: ctx,
                                fileName: name,
                                completion: done)
                 }) {
            failCase("nav", .nav,
                     "PDF make nav failed:",
                     baseNav, false, true,
                     { name, done in
                         maker.make(
                             ctx: ctx,
                             fileName: name,
                             completion: done)
                     }) {
                failCase("draw", .draw,
                         "PDF draw failed:",
                         baseDraw, false, false,
                         { name, done in
                             drawMaker.make(
                                 ctx: ctx,
                                 fileName: name,
                                 completion: done)
                         }) {
                    successControl()
                }
            }
        }
        }
    }

}
#endif

// 模拟器截图 harness 场景注册表（Actions 严格 27.2）：仅 sim 构建编入，生产包零残留。
import Foundation
import SwiftUI

#if MOMENT_SIM_SCREENSHOTS
enum SimScene { // -momentScene 驱动导航漏斗
    /// 单次账：onAppear 返回重触发覆盖量测。
    static var launched = false
    static var current: String {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-momentScene"),
              i + 1 < a.count else { return "home" }
        return a[i + 1]
    }
}

extension ListView {
    func simScreenshotScene() {
        guard !SimScene.launched else { return }
        SimScene.launched = true
        let scene = SimScene.current
        DiagLog.shared.log(.info, "SIM scene launch \(scene) once=1")
        if scene == "home" || scene == "readme-home-dark" {
            if scene == "readme-home-dark" { UIApplication.shared.windows.first(where: { $0.isKeyWindow })?.overrideUserInterfaceStyle = .dark }
            SimScene.markReady(scene, after: 4)
            return
        }
        // 等开屏地板+开库种子落定再导航（有界重试
        // 90s：冷 sim 开库可超旧 15s 窗，attempt
        // 耗尽静默放弃致景永不 dispatch、量测
        // 缺失假 INCONCLUSIVE，wave0-proto run
        // 52658873824 实证）。
        func attempt(_ left: Int) {
            guard left > 0 else { return }
            // 待删非空同证开库落定（recycle 族前景
            // 软删可把 memos 删空，旧门恒等 15 次
            // 后静默放弃、永不导航不发 ready，
            // run 52143559438 relaunch 实证）。
            if library.memos.isEmpty
                && library.pendingDeletions.isEmpty {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 1) {
                    attempt(left - 1)
                }
                return
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 2.5) {
                switch scene {
                case "editor-mix", "readme-studio",
                     "readme-music":
                    openReadmeStudioScene(
                        id: scene == "readme-studio"
                            ? "demo_studio"
                            : scene == "readme-music"
                                ? "demo_music" : "demo_mix")
                case "readme-gestures":
                    openSubpageSettingsScene()
                case "readme-home": openReadmeHomeScene()
                case "headings", "caret-blank":
                    openVerifyScene(scene)
                case "home-grid-cols": openHomeGridColsScene()
                case "home-scroll-disc":
                    openHomeScrollDiscScene()
                case "home-grid-swipe":
                    openHomeGridSwipeScene(portrait: false)
                case "home-grid-swipe-portrait":
                    openHomeGridSwipeScene(portrait: true)
                case "home-list-swipe":
                    openHomeListSwipeScene()
                case "sys27-spotlight": openSpotlightScene()
                case "home-search": openHomeManyScene(search: "")
                case "home-search-hit":
                    openHomeManyScene(search: "旅行")
                case "home-search-empty":
                    openHomeManyScene(
                        search: "不存在xyz")
                case "kb-corner2-search", "kb-corner2-search-dark", "kb-corner2-weather", "kb-corner2-weather-dark", "kb-corner2-search-off", "kb-corner2-weather-off", "kb-corner2-plain", "kb-corner2-plain-off", "kb-corner2-search-red", "kb-corner2-weather-red", "kb-corner2-search-winred", "kb-corner2-search-rootred", "kb-corner2-search-conred", "kb-corner2-search-transred", "kb-corner2-search-rootred2", "kb-corner2-weather-conred", "kb-corner2-weather-transred", "kb-corner2-weather-rootred2", "kb-corner2-weather-winred", "kb-corner2-search-clearhost", "kb-corner2-weather-clearhost", "kb-corner2-search-clearhost-dark", "kb-corner2-weather-clearhost-dark", "kb-corner2-search-clearhost2", "kb-corner2-weather-clearhost2", "kb-corner2-search-reprbg", "kb-corner2-weather-reprbg", "kb-corner2-search-reprbg-dark", "kb-corner2-weather-reprbg-dark", "kb-corner2-search-drawbg", "kb-corner2-weather-drawbg", "kb-corner2-search-drawbg-dark", "kb-corner2-weather-drawbg-dark", "kb-corner2-search-bgonly", "kb-corner2-weather-bgonly", "kb-corner2-editor", "kb-corner2-editor-off", "kb-corner2-search-xhost": openKbCorner2Scene(mode: scene)
                case "launch-underlay": openLaunchUnderlayScene()
                case "launch-underlay-top": openLaunchUnderlayScene(topCover: true)
                case "imgtext-sheet-kb", "imgtext-sheet-kb-dark", "kb-paint-appearance": scene == "kb-paint-appearance" ? openKbPaintAppearanceScene() : openImgTextSheetKbScene(dark: scene.hasSuffix("-dark"))
                case "substitutes": openSubstitutesScene()
                case "table-heading": openTableHeadingScene()
                case "empty-code", "empty-code-edit":
                    openEmptyCodeScene(scene)
                case "scroll-short", "scroll-long":
                    openScrollScene(
                        long: scene == "scroll-long")
                case "statusbar-flip": openStatusBarFlipScene()
                case "undo-blocks": openUndoBlocksScene()
                case "select-all-doc": openSelectAllDocScene()
                case "linex-c2": openLineXC2Scene()
                case "glass-subtitle-dark", "glass-subtitle-light": openGlassSubtitleScene(dark: scene.hasSuffix("-dark"))
                case "panel-menu-dark", "panel-export-dark", "panel-slash-dark", "panel-menu-light", "export-md-dark", "export-md-light", "export-html-dark", "export-html-light", "export-main-dark", "export-main-light": openPanelContrastScene(kind: scene.contains("export-main") ? "export-main" : scene.contains("export-md") ? "export-md" : scene.contains("export-html") ? "export-html" : scene.contains("export") ? "export" : scene.contains("slash") ? "slash" : "menu", dark: scene.hasSuffix("-dark"))
                case "dino-dark-line12", "dino-light-line22", "dino-light-white4": openDinoLineScene(dark: scene.hasPrefix("dino-dark"))
                case "selfverify-dark": openSelfVerifyDarkScene()
                case "scheme-toggle-home", "scheme-toggle-settings", "scheme-toggle-subpage": openSchemeToggleScene(scene)
                case "selfverify-avatar": openSelfVerifyAvatarScene()
                case "selfverify-export-fail": openSelfVerifyExportFailScene()
                case "bridge-export-probe": openBridgeExportProbeScene()
                case "bridge-uitest-md-dual-state": openBridgeUITestScene(scene, scenario: "md_dual_state")
                case "bridge-uitest-md-dual-state-cycles": openBridgeUITestScene(scene, scenario: "md_dual_state_cycles")
                case "bridge-uitest-hashtag-pill": openBridgeUITestScene(scene, scenario: "hashtag_pill_roundtrip")
                case "bridge-uitest-enter-split": openBridgeUITestScene(scene, scenario: "enter_split")
                case "bridge-scenario-selection-crossline": openBridgeScenarioScene(scene, scenario: "editor_selection_crossline")
                case "bridge-scenario-multiselect-export": openBridgeScenarioScene(scene, scenario: "multiselect_export")
                case "export-progress": openExportProgressScene(done: false)
                case "export-progress-done": openExportProgressScene(done: true)
                case "selfverify-editor-landscape": openSelfVerifyEditorLandscapeScene()
                case "selfverify-editor-duoportrait": openSelfVerifyEditorDuoPortraitScene()
                case "scroll-restore-wide": openScrollRestoreWideScene()
                case "wave0-proto": openWave0ProtoScene()
                case "single-host-editor":
                    // A 线开态截图景：正式单宿主
                    // 开键开种子篇，判面段纯编译
                    // 无黄占位/无闪退。截图=证据图
                    // 不计覆盖，level 恒 NL（[280]
                    // 假覆盖门；原 L2 登记改判，
                    // 行为面认 [430] 锁与 done 景）。
                    SingleHostEditorGate.set(true)
                    openReadmeStudioScene(
                        id: "demo_studio")
                case "md-single-host-dark",
                     "md-single-host-light":
                    // B 线开态深浅同景：MD 预览
                    // 单宿主开键开花园手记，判待
                    // 办圈文同行/正文可见（300 真
                    // 机深浅两图 tab 挤行根治）。
                    // 截图证据不计覆盖，NL。
                    MdSingleHostGate.set(true)
                    UIApplication.shared.windows
                        .first(where: { $0.isKeyWindow })?
                        .overrideUserInterfaceStyle =
                        scene.hasSuffix("-dark")
                        ? .dark : .light
                    openReadmeStudioScene(
                        id: "demo_studio")
                case "audit-md-a", "audit-md-b",
                     "audit-md-mix", "audit-md-lift",
                     "audit-md-matrix", "audit-md-slashseq", "atom-tap-real", "caret-feel", "first-line-quote", "existing-block", "existing-mix", "sel-pingpong", "enter-caret", "mix-head-bold", "mark-tap-real", "wrap-tap-real", "md-mark-preview", "slash-head", "atom-input-overflow", "caret-anchor", "compose-real", "formula-caret", "kb-avoid", "kb-reveal-landscape", "kb-avoid-tail", "kb-card-blank", "kb-avoid-emptytail", "watchdog-fg", "kb-slash-insert", "edit-bar", "caret-jump-head", "atom-panel", "callout-parity", "bg-popup-kb", "bg-color-hold", "bg-pop-flush", "linex-a", "linex-c1", "linex-b":
                    openAuditMdScene(scene)
                case "first-line-enter": openFirstLineEnterScene()
                case "next-attach":
                    openNextAttachScene()
                case "next-caret": openNextCaretScene()
                case "next-search-kb": openNextSearchKbScene()
                case "search-hold": openSearchHoldScene()
                case "search-hold-raw": openSearchHoldRawScene()
                case "search-hold-form":
                    openSearchHoldFormScene()
                case "search-hold-portrait":
                    openSearchHoldPortraitScene()
                case "search-rotate":
                    openSearchRotateScene()
                case "atom-all", "atom-all-b":
                    openAtomAllScene(partB: scene.hasSuffix("-b"))
                case "recycle", "recycle-select",
                     "recycle-confirm",
                     "subpage-recycle-dark":
                    // 分组种子（2026-12-26 改版景）：
                    // 软删前 6 篇后改登记时刻跨今天/
                    // 本周/更早三组，真渲染图可判读
                    // 分组与网格；选择/确认/深色景
                    // 同种子，深色认窗 override
                    // （同 backup-dark 式）。
                    // 种子幂等补齐（2026-12-28 定性
                    // run 52143559438）：同装同数据跨
                    // 景/重拉累积，旧式每拉再软删 6
                    // 篇耗尽 memos、偏移相对累加漂移
                    // 分组——只补齐到 6 篇，登记时刻
                    // 认绝对偏移单源。
                    let need = max(0, 6 - library
                        .pendingDeletions.count)
                    for m in library.memos.prefix(need) {
                        library.softRemove(m)
                    }
                    let dayMs: Int64 = 86_400_000
                    let offsets: [Int64] = [
                        0, -3_600_000, -2 * dayMs,
                        -5 * dayMs, -12 * dayMs,
                        -20 * dayMs]
                    for (i, id) in library
                        .pendingDeletions.keys
                        .sorted().enumerated()
                        where i < offsets.count {
                        if let e = library
                            .pendingDeletions[id] {
                            library.pendingDeletions[id] =
                                (e.item, Int64(Date()
                                    .timeIntervalSince1970
                                    * 1000) + offsets[i])
                        }
                    }
                    if scene == "subpage-recycle-dark" {
                        UIApplication.shared.windows.first(
                            where: { $0.isKeyWindow })?
                            .overrideUserInterfaceStyle = .dark
                    }
                    openSubpageSettingsScene()
                case "subpage-recycle-empty",
                     "subpage-recycle-empty-dark",
                     "subpage-language",
                     "subpage-language-dark":
                    // 空态景先恢复全部待删（同装
                    // 置数据跨景累积，空态须自清）；
                    // 语言景不种数据。深色变体认
                    // 窗 override（同 backup-dark 式）。
                    if scene.hasPrefix("subpage-recycle") {
                        for id in Array(
                            library.pendingDeletions.keys) {
                            library.restorePendingDeletion(
                                id: id)
                        }
                    }
                    if scene.hasSuffix("-dark") {
                        UIApplication.shared.windows.first(
                            where: { $0.isKeyWindow })?
                            .overrideUserInterfaceStyle = .dark
                    }
                    openSubpageSettingsScene()
                case "subpage-settings":
                    openSubpageSettingsScene()
                case "subpage-diaglog-backtap":
                    openSubpageDiaglogBacktapScene()
                case "subpage-backup", "subpage-backup-empty",
                     "subpage-diag", "subpage-bridge",
                     "subpage-bridge-status",
                     "subpage-bridge-plugins",
                     "subpage-bridge-diag",
                     "subpage-diaglog":
                    seedSubpageAuditFixtures(scene: scene)
                    openSubpageSettingsScene()
                case "empty-note": openEmptyNoteScene()
                case "settings-permissions", "settings-backup",
                     "settings-backup-export", "settings-backup-export-dark":
                    if scene.hasSuffix("-dark") {
                        UIApplication.shared.windows.first(
                            where: { $0.isKeyWindow })?
                            .overrideUserInterfaceStyle = .dark
                    }
                    nav.openSettings()
                default:
                    if scene.hasPrefix("faces-") {
                        openFacesScene(String(scene.dropFirst(6)))
                    }
                }
                SimScene.markReady(scene,
                    after: SimScene.settleSeconds(scene))
            }
        }
        attempt(90)
    }

    /// 系统搜索面场景（线 CJ/CL）：注入独特标
    /// 题篇经 touchMemos 写漏斗触发命名索引条目
    /// 提交，轮询条目物化+用户查询+水合回供三
    /// 认（读回认经典标识原形与正文逐字对账）。
    /// 注入幂等：先摘 sim-spotlight- 旧篇防重复
    /// 身份。
    func openSpotlightScene() {
        let id = "sim-spotlight-0"
        let title = "雾淞桥景测"
        library.memos.removeAll {
            $0.id.hasPrefix("sim-spotlight-")
        }
        let ts = Clock.iso(Date())
        library.memos.insert(MemoItem(
            id: id, title: title, pinned: false,
            createdAt: ts, updatedAt: ts,
            blocks: [BlockState(node: [
                "id": "sim-spotlight-b-0",
                "type": "paragraph",
                "children": [[
                    "text": title
                        + "正文，用于系统搜索面判读。"]],
            ])]), at: 0)
        library.touchMemos()
        var finished = false
        func finish(_ ok: Bool, _ detail: String) {
            if finished { return }
            finished = true
            DiagLog.shared.log(.info,
                "spotlight-scene "
                + (ok ? "PASS " : "FAIL ") + detail)
            let d = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            let body = (ok ? "spotlight-scene PASS "
                : "spotlight-scene FAIL ")
                + detail + "\nDONE\n"
            try? body.write(
                to: d.appendingPathComponent(
                    "audit-md-sys27-spotlight.txt"),
                atomically: true, encoding: .utf8)
        }
        func attempt(_ left: Int) {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 2) {
                SpotlightIndexer.shared.sceneProbe(
                    id: id, title: title) { ok, detail in
                    if ok {
                        finish(true, detail)
                    } else if left > 1 {
                        attempt(left - 1)
                    } else {
                        finish(false, detail)
                    }
                }
            }
        }
        attempt(12)
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 240) {
            finish(false, "probe-timeout")
        }
    }

    /// 首页满笔记场景：内存注入 18 篇今日文本笔记
    /// 并展开子列判读横屏网格。不落库。
    func openHomeManyScene(search: String? = nil) {
        let titles = ["周末小旅行计划", "装修踩坑清单",
            "读书摘录", "会议纪要", "购物清单",
            "灵感碎片", "工作复盘", "旅行照片说明",
            "菜谱收藏", "健身计划", "学习笔记",
            "项目想法", "生日提醒", "影评随记",
            "城市漫步", "代码片段", "年度目标",
            "随手记"]
        let now = Date()
        var items: [MemoItem] = []
        for (i, t) in titles.enumerated() {
            let ts = Clock.iso(now.addingTimeInterval(
                -Double(i) * 600))
            items.append(MemoItem(
                id: "sim-many-\(i)", title: t,
                pinned: true, createdAt: ts,
                updatedAt: ts,
                blocks: [BlockState(node: [
                    "id": "sim-many-b-\(i)",
                    "type": "paragraph",
                    "children": [[
                        "text": t + "的正文摘要，"
                            + "用于首页卡面填充判读。"]],
                ])]))
        }
        // 注入幂等（2026-12-21 定因）：前景对注入
        // 篇的置顶/软删经产品 persist 整篇 upsert
        // 入库，后景启动自库载回同 id 篇——再注入
        // 同 id 即重复身份，List 差分病态（搜索景
        // 挂死/首行帧缺实证）。注入前先摘除全部
        // sim-many- 旧篇（内存与载回同口径），使
        // 景序无关。
        library.memos = items + library.memos
            .filter { !$0.id.hasPrefix("sim-many-") }
        library.touchMemos()
        for g in groups {
            nav.expandedKeys.insert("\(g.id)-txt")
            nav.expandedKeys.insert("\(g.id)-img")
        }
        // 搜索展开场景：不滚动（胶囊在页眉顶），
        // 走点按同一入口 activateSearch 展开；
        // 查询词走字段 Binding 同式（nav.query +
        // library.search），命中/空态为真搜索面。
        // 注：2026-12-10 三设备实拍胶囊展开态未
        // 保到截图（焦点回缩、查询已生效），展开
        // 形态判读未取得，登记遗留。
        if let q = search {
            for i in 0..<10 {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 1.5
                        + Double(i) * 0.5) {
                    activateSearch()
                }
            }
            if !q.isEmpty {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 2.2) {
                    nav.query = q
                    library.search(q)
                }
            }
            return
        }
        // 横屏首屏新建方卡占高，滚至笔记网格区
        // 再截图（判读 3 列填充）。
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.5) {
            func find(_ v: UIView) -> UIScrollView? {
                if let sv = v as? UIScrollView,
                   !(v is UITextView) { return sv }
                for c in v.subviews {
                    if let r = find(c) { return r }
                }
                return nil
            }
            for w in UIApplication.shared.windows {
                if let sv = find(w) {
                    sv.setContentOffset(
                        CGPoint(x: 0, y: 360),
                        animated: false)
                    break
                }
            }
        }
    }

    /// README 首页场景（线 CA）：真实种子笔记
    /// 全分组展开（宽屏网格首屏充实），不注入
    /// 填充笔记、不滚动，滚动回顶后截图。
    func openReadmeHomeScene() {
        for g in groups {
            nav.expandedKeys.insert("\(g.id)-txt")
            nav.expandedKeys.insert("\(g.id)-img")
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.2) {
            func find(_ v: UIView) -> UIScrollView? {
                if let sv = v as? UIScrollView,
                   !(v is UITextView) { return sv }
                for c in v.subviews {
                    if let r = find(c) { return r }
                }
                return nil
            }
            for w in UIApplication.shared.windows {
                if let sv = find(w) {
                    sv.setContentOffset(.zero,
                        animated: false)
                    break
                }
            }
        }
    }

    /// 状态栏翻转场景（身份门续修）：编辑页
    /// 纯文本带下已知（零采样）后，深色面入带
    /// 须当帧采样翻转 lightContent——根视图加
    /// 深色覆盖面（sim harness 专用、生产零编
    /// 入），触发即时评估，状态行写回判定与门
    /// 账，截图判读状态栏字形转白。
    private func openStatusBarFlipScene() {
        let blocks = (0..<12).map { i in
            BlockState(node: [
                "id": "sim-sbflip-\(i)",
                "type": "paragraph",
                "children": [[
                    "text": i == 0
                        ? "## SIM statusbar-flip 待量测"
                        : "纯文本带下已知零采样对照段"
                            + " \(i)。"]],
            ])
        }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-sbflip", title: "statusbar-flip",
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2.5) {
            let before = StatusBarEngine.name(
                StatusBarEngine.shared.currentStyle)
            guard let win = UIApplication.shared
                .windows.first(where: { $0.isKeyWindow })
                ?? UIApplication.shared.windows.first,
                  let root = win.rootViewController
            else { return }
            // 覆盖面须入带采样图层树（根容器视
            // 图子树），挂窗口/框架根不在采样面。
            func findContainer(
                _ vc: UIViewController)
                -> UIViewController? {
                if String(describing: type(of: vc))
                    .contains("ContainerViewController") {
                    return vc
                }
                for c in vc.children {
                    if let r = findContainer(c) {
                        return r
                    }
                }
                return nil
            }
            let host = findContainer(root) ?? root
            let cover = UIView(frame: CGRect(
                x: 0, y: 0,
                width: host.view.bounds.width,
                height: 140))
            cover.backgroundColor = .black
            cover.isUserInteractionEnabled = false
            host.view.addSubview(cover)
            StatusBarEngine.shared.inputChanged()
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1.5) {
                let after = StatusBarEngine.name(
                    StatusBarEngine.shared.currentStyle)
                let st = "## SIM statusbar-flip before="
                    + before + " after=" + after
                blocks[0].text = st
                blocks[0].node = [
                    "id": blocks[0].id,
                    "type": "paragraph",
                    "children": [["text": st]],
                ]
                blocks[0].nodeVersion += 1
                DiagLog.shared.log(.info, "SIM " + st)
            }
        }
    }

    private func openVerifyScene(_ scene: String) {
        let texts = scene == "headings"
            ? ["# the", "", "## the", "",
               "### The", "",
               "标题三档下方正文对照行。"]
            : ["", "空行光标对照正文行。"]
        let blocks = texts.enumerated().map { i, t in
            BlockState(node: [
                "id": "sim-verify-\(i)",
                "type": "paragraph",
                "children": [["text": t]],
            ])
        }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-verify", title: scene,
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        ed.wantsInitialFocus = scene == "caret-blank"
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
    }

    /// 编辑面四型场景：目标型置首块并初始落焦进
    /// 编辑面，其余三型+标题/正文在下作预览面与
    /// 标题留白对照。内存构造篇，不落库。
    private func openFacesScene(_ target: String) {
        let texts: [(String, String)] = [
            ("formula", "$$\nE = mc^2 + 320\n$$"),
            ("code",
             "```swift\nlet total = 320 + 450\n"
             + "print(total)\n```"),
            ("quote",
             "> 旅行不是赶路，是把日子过成"
             + "值得回看的样子。"),
            ("callout",
             "> [!TIP] 提前一天把行李装好，"
             + "身份证和充电器放随身包。"),
        ]
        var ordered = texts.filter { $0.0 == target }
        ordered += texts.filter { $0.0 != target }
        var blocks: [BlockState] = []
        for (i, t) in ordered.enumerated() {
            blocks.append(BlockState(node: [
                "id": "sim-face-\(i)",
                "type": "paragraph",
                "children": [["text": t.1]],
            ]))
            if i == 0 {
                blocks.append(BlockState(node: [
                    "id": "sim-face-h",
                    "type": "paragraph",
                    "children": [["text": "## 出发前"]],
                ]))
                blocks.append(BlockState(node: [
                    "id": "sim-face-p",
                    "type": "paragraph",
                    "children": [[
                        "text": "标题与正文之间的"
                            + "留白对照行。"]],
                ]))
            }
        }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-faces", title: "编辑面四型",
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        ed.wantsInitialFocus = true
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
    }

    /// 空代码再编辑场景（2026-12-10 真机圈红
    /// 补量测）：空围栏渲染态置首段下，状态行
    /// 写回 branch/editing/pressing 与段帧宽。
    /// empty-code=预览态置 pressingId 显充能带
    /// （判同宽无灰椭圆）；empty-code-edit=预览
    /// 落定后经 beginMdEdit 点按入口进编辑态
    /// （判不卡住、编辑面同宽）。内存篇。
    private func openEmptyCodeScene(_ scene: String) {
        let texts = [
            "## SIM empty-code 待量测",
            "```\n\n```",
            "空代码下方正文对照行，充能带不得满宽罩面。",
        ]
        let blocks = texts.enumerated().map { i, t in
            BlockState(node: [
                "id": "sim-emptycode-\(i)",
                "type": "paragraph",
                "children": [[ "text": t ]],
            ])
        }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-emptycode", title: scene,
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        let code = blocks[1]
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 3) {
            if scene == "empty-code" {
                ed.pressingId = code.id
            } else {
                ed.beginMdEdit(code)
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1.5) {
                var seg = "seg=nil"
                if let tv = ed.tvForBlock(code.id),
                   let rc = tv.delegate
                       as? RunCoordinator,
                   let f = rc.segmentFrames[code.id] {
                    seg = "tvW=\(Int(tv.bounds.width))"
                        + " segX=\(Int(f.minX))"
                        + " segW=\(Int(f.width))"
                        + " segH=\(Int(f.height))"
                }
                blocks[0].text = "## SIM branch="
                    + ed.mdBranch(for: code)
                    + " editing="
                    + (ed.editingBlockId ?? "nil")
                    + " pressing="
                    + (ed.pressingId ?? "nil")
                    + " " + seg
                DiagLog.shared.log(.info,
                    "SIM empty-code " + blocks[0].text)
            }
        }
    }

    /// 代码全链路场景（2026-12-10 用户令正常
    /// 走一遍）：空段喂「/」→ applySlash 代码
    /// 项插入空围栏编辑态 → 委托链键入两行
    /// 代码 → commitMdEdit 完成渲染预览 →
    /// beginMdEdit 再点进编辑。四场景各跑链
    /// 至该阶段停住截图，状态行写回
    /// branch/editing/文本/段帧。内存篇。
    /// 裁定1+4 量测景（2026-12-11）：纯表格（无
    /// 行内信号）渲染成表、含 | 普通文本负对照保
    /// 持源码、首段选中唤出选中工具栏判读标题三
    /// 项 AA 字号梯度。状态行写回两段 mdKind。
    private func openTableHeadingScene() {
        let texts = [
            "选中这段文字看工具栏标题梯度",
            "| 城市 | 天数 | 花费 |\n| --- | --- | --- |\n| 京都 | 3 | 3200 |\n| 奈良 | 1 | 800 |",
            "选项 a | b 二选一\n就这么定，不成表。",
            "## SIM table-heading 待量测",
        ]
        let blocks = texts.enumerated().map { i, t in
            BlockState(node: [
                "id": "sim-table-\(i)",
                "type": "paragraph",
                "children": [[ "text": t ]],
            ])
        }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-table", title: "table-heading",
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        ed.wantsInitialFocus = true
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        // 首段进编辑态并选中（工具栏层条件
        // editing/focus + liveSelHasRange）；协调器
        // 选区回调可能复位 liveSelHasRange，harness
        // 有界重试保到截图（同 home-search 口径）。
        func arm(_ left: Int) {
            guard left > 0 else { return }
            ed.beginMdEdit(blocks[0])
            if let tv = ed.tvForBlock(blocks[0].id) {
                _ = tv.becomeFirstResponder()
                var off = 0
                if let rc = tv.delegate
                    as? RunCoordinator,
                   let seg = rc.runMap.segment(
                       forBlockId: blocks[0].id) {
                    off = seg.range.location
                }
                tv.selectedRange = NSRange(
                    location: off,
                    length: (texts[0] as NSString).length)
            }
            ed.liveSelHasRange = true
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.4) {
                arm(left - 1)
            }
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.5) {
            arm(24)
            let st = "## SIM table kind="
                + ed.mdKind(for: blocks[1])
                + " pipe kind="
                + ed.mdKind(for: blocks[2])
            blocks[3].text = st
            blocks[3].runs = BlockState.runsFrom(
                children: [[ "text": st ]])
            blocks[3].node = [
                "id": blocks[3].id,
                "type": "paragraph",
                "children": [[ "text": st ]],
            ]
            blocks[3].nodeVersion += 1
            DiagLog.shared.log(.info,
                "SIM table-heading " + st)
        }
    }
    private func openSubstitutesScene() {
        let texts = [
            "**结论** 本次量测达标，段首标题领起"
                + "正文同段混排，不占独立标题行。",
            "参数 `宽 466 · 高 678 · 重 12g`"
                + " 已记录，键值串成 chip 面。",
            "由 $E=mc^2$ 可得行内公式加面，"
                + "与正文同行呈现。",
            "**结论** 本次量测达标，参数"
                + " `宽 466 · 高 678`，由"
                + " $E=mc^2$ 可得（三替身同段）。",
            "负对照：前文 **强调** 与"
                + " `let x = 1` 普通代码不命中。",
        ]
        let blocks: [BlockState] = texts.enumerated()
            .map { i, t in
                BlockState(node: [
                    "id": "sim-sub-\(i)",
                    "type": "paragraph",
                    "children": [["text": t]],
                ])
            }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-substitutes", title: "三替身",
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
    }

    /// 深浅切换卡面滞后景（2026-12-22 真机：降低
    /// 透明度开时深↔浅即时切换，首页/设置/子页
    /// 卡面滞后、滚动才正常）：落定后不滚动，
    /// overrideUserInterfaceStyle 深→浅→深→浅
    /// 四拍，每拍进程内 layer.render 采样卡面带
    /// 中位亮度（禁 drawHierarchy afterScreen-
    /// Updates 掩盖滞后）。判据相对式：浅拍恒亮
    /// 于深拍且同态两拍可复现，不抄令牌数值。
    /// 降低透明度景内不可编程开启（系统辅助功
    /// 能设置无 app 内开关），rt 读数入账明示：
    /// 本景锁 env 失效依赖与 dyn 面翻转，RT 实
    /// 色支由静态锁 [273] + 真机终判承接。
    func openSchemeToggleScene(_ scene: String) {
        let page = scene.hasSuffix("settings")
            ? "settings"
            : scene.hasSuffix("subpage")
                ? "subpage" : "home"
        if page != "home" {
            openSubpageSettingsScene()
        }
        var lines: [String] = []
        func flush(done: Bool = false) {
            var out = lines
            if done {
                // DONE 带总数：认既有
                // "scheme-toggle PASS/FAIL" 行首
                // 形计数（sample/page 行不入账）。
                out.append("DONE "
                    + SimCheckTally.suffixHead(
                        lines: lines,
                        passHead: "scheme-toggle PASS",
                        failHead: "scheme-toggle FAIL"))
            }
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? out.joined(separator: "\n").write(
                to: dir.appendingPathComponent(
                    "audit-md-\(scene).txt"),
                atomically: true, encoding: .utf8)
        }
        func medianLuminance() -> Double? {
            guard let win = UIApplication.shared
                .windows.first(where: { $0.isKeyWindow })
                ?? UIApplication.shared.windows.first
            else { return nil }
            let fmt = UIGraphicsImageRendererFormat()
            fmt.scale = 1
            let img = UIGraphicsImageRenderer(
                size: win.bounds.size, format: fmt)
                .image { ctx in
                    win.layer.render(in: ctx.cgContext)
                }
            guard let cg = img.cgImage,
                  let data = cg.dataProvider?.data,
                  let bytes = CFDataGetBytePtr(data)
            else { return nil }
            let bpp = cg.bitsPerPixel / 8
            var lums: [Double] = []
            let x0 = cg.width / 10, x1 = cg.width * 9 / 10
            let y0 = cg.height * 32 / 100
            let y1 = cg.height * 62 / 100
            var y = y0
            while y < y1 {
                var x = x0
                while x < x1 {
                    let o = y * cg.bytesPerRow + x * bpp
                    let r = Double(bytes[o]) / 255
                    let g = Double(bytes[o + 1]) / 255
                    let b = Double(bytes[o + 2]) / 255
                    lums.append(0.2126 * r + 0.7152 * g
                                + 0.0722 * b)
                    x += 4
                }
                y += 4
            }
            guard !lums.isEmpty else { return nil }
            lums.sort()
            return lums[lums.count / 2]
        }
        let rt = UIAccessibility
            .isReduceTransparencyEnabled ? 1 : 0
        lines.append("scheme-toggle page=\(page) rt=\(rt)")
        flush()
        // 四拍：深/浅/深/浅，切换后不滚动、短驻
        // 留即采样（滞后形态下旧色仍在位必被抓）。
        let styles: [UIUserInterfaceStyle] =
            [.dark, .light, .dark, .light]
        var samples: [Double] = []
        func step(_ i: Int) {
            if i >= styles.count {
                let d = [samples[0], samples[2]]
                let l = [samples[1], samples[3]]
                let delta = min(l[0], l[1])
                    - max(d[0], d[1])
                let repro = abs(l[0] - l[1]) < 0.08
                    && abs(d[0] - d[1]) < 0.08
                let ok = samples.count == 4
                    && delta > 0.25 && repro
                lines.append("scheme-toggle "
                    + (ok ? "PASS" : "FAIL")
                    + " page=\(page) rt=\(rt)"
                    + " delta=\(String(format: "%.3f", delta))")
                DiagLog.shared.log(.info,
                    "SIM scheme-toggle page=\(page) "
                    + "rt=\(rt) ok=\(ok ? 1 : 0) src=sim")
                flush(done: true)
                return
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + (i == 0 ? 3.5 : 1.2)) {
                UIApplication.shared.windows.first(
                    where: { $0.isKeyWindow })?
                    .overrideUserInterfaceStyle = styles[i]
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.6) {
                    let m = medianLuminance() ?? -1
                    samples.append(m)
                    lines.append("scheme-toggle sample"
                        + " page=\(page) style="
                        + (styles[i] == .dark
                            ? "dark" : "light")
                        + " median="
                        + String(format: "%.3f", m))
                    flush()
                    step(i + 1)
                }
            }
        }
        step(0)
    }

    /// 线 S 量测景：首页点搜索胶囊升真键盘，
    /// dump 全部窗口及顶层子视图类名/帧/底色
    /// （键盘圆角外白层归属判读），截图采样
    /// 四角像素 vs 页底 T.bg。
}
#endif

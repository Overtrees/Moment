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
        if scene == "home" {
            SimScene.markReady(scene, after: 2)
            return
        }
        // 等开屏地板+开库种子落定再导航（有界重试）。
        func attempt(_ left: Int) {
            guard left > 0 else { return }
            if library.memos.isEmpty {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 1) {
                    attempt(left - 1)
                }
                return
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 2.5) {
                switch scene {
                case "editor-mix":
                    if let m = library.memos.first(
                        where: { $0.id == "demo_mix" }) {
                        openMemo(m)
                    }
                case "headings", "caret-blank":
                    openVerifyScene(scene)
                case "home-many": openHomeManyScene()
                case "home-search": openHomeManyScene(search: "")
                case "home-search-hit":
                    openHomeManyScene(search: "旅行")
                case "home-search-empty":
                    openHomeManyScene(
                        search: "不存在xyz")
                case "home-search-kb", "kb-search-accessory", "kb-search-dark", "kb-plain-field", "kb-search-underlay", "kb-search-fieldbg", "kb-search-windowbg": openHomeSearchKbScene(mode: scene)
                case "kb-corner2-search", "kb-corner2-search-dark", "kb-corner2-weather", "kb-corner2-weather-dark", "kb-corner2-search-off", "kb-corner2-weather-off", "kb-corner2-plain", "kb-corner2-plain-off", "kb-corner2-search-red", "kb-corner2-weather-red": openKbCorner2Scene(mode: scene)
                case "imgtext-sheet-kb", "imgtext-sheet-kb-dark", "kb-paint-appearance": scene == "kb-paint-appearance" ? openKbPaintAppearanceScene() : openImgTextSheetKbScene(dark: scene.hasSuffix("-dark"))
                case "substitutes": openSubstitutesScene()
                case "table-heading": openTableHeadingScene()
                case "empty-code", "empty-code-edit":
                    openEmptyCodeScene(scene)
                case "code-chain-insert",
                     "code-chain-input",
                     "code-chain-preview",
                     "code-chain-reedit":
                    openCodeChainScene(scene)
                case "scroll-short", "scroll-long":
                    openScrollScene(
                        long: scene == "scroll-long")
                case "statusbar-flip": openStatusBarFlipScene()
                case "audit-plain": openAuditPlainScene()
                case "undo-blocks": openUndoBlocksScene()
                case "glass-subtitle-dark", "glass-subtitle-light": openGlassSubtitleScene(dark: scene.hasSuffix("-dark"))
                case "dino-dark-line12", "dino-light-line22", "dino-light-white4": openDinoLineScene(dark: scene.hasPrefix("dino-dark"))
                case "audit-md-a", "audit-md-b",
                     "audit-md-mix", "audit-md-lift",
                     "audit-md-matrix", "audit-md-slashseq", "atom-tap-real", "caret-feel", "first-line-quote", "existing-block", "existing-mix", "sel-pingpong", "caret-align", "enter-caret", "mix-head-bold", "mark-tap-real", "wrap-tap-real", "md-mark-preview", "slash-head", "atom-input-overflow", "caret-anchor", "formula-caret", "kb-avoid", "edit-bar", "caret-jump-head", "atom-panel", "callout-parity", "bg-popup-kb":
                    openAuditMdScene(scene)
                case "first-line-enter": openFirstLineEnterScene()
                case "audit-mid4":
                    openAuditMid4Scene()
                case "measure-kb":
                    openMeasureKbScene()
                case "measure-formula-light",
                     "measure-formula-dark":
                    openMeasureFormulaScene(scene)
                case "measure-formula-pending":
                    openMeasurePendingScene()
                case "measure-plain-tap":
                    openMeasurePlainTapScene()
                case "next-attach":
                    openNextAttachScene()
                case "next-picker":
                    openNextPickerScene()
                case "next-caret": openNextCaretScene()
                case "next-search-kb": openNextSearchKbScene()
                case "launch-zorder":
                    openLaunchZOrderScene()
                case "search-hold": openSearchHoldScene()
                case "search-hold-raw": openSearchHoldRawScene()
                case "search-hold-form":
                    openSearchHoldFormScene()
                case "search-hold-portrait":
                    openSearchHoldPortraitScene()
                case "atom-all", "atom-all-b":
                    openAtomAllScene(partB: scene.hasSuffix("-b"))
                case "recycle":
                    for m in library.memos.prefix(2) { library.softRemove(m) }; nav.openSettings()
                case "empty-note": openEmptyNoteScene()
                case "settings-permissions", "settings-backup",
                     "settings-backup-export",
                     "settings-backup-export-dark":
                    if scene.hasSuffix("-dark") {
                        UIApplication.shared.windows.first(
                            where: { $0.isKeyWindow })?
                            .overrideUserInterfaceStyle = .dark
                    }
                    nav.openSettings()
                default:
                    if scene.hasPrefix("faces-") {
                        openFacesScene(
                            String(scene.dropFirst(6)))
                    }
                }
                SimScene.markReady(
                    scene,
                    after: SimScene
                        .settleSeconds(scene))
            }
        }
        attempt(15)
    }

    /// 首页满笔记场景：内存注入 18 篇今日文本笔记
    /// 并展开子列判读横屏网格。不落库。
    private func openHomeManyScene(
        search: String? = nil) {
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
        library.memos = items + library.memos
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
    private func openCodeChainScene(_ scene: String) {
        let stage = String(scene.dropFirst(11))
        let texts = [
            "## SIM code-chain 待量测",
            "上行正文对照，面顶距量此行。",
            "",
            "代码下方正文对照行。",
        ]
        let blocks = texts.enumerated().map { i, t in
            BlockState(node: [
                "id": "sim-chain-\(i)",
                "type": "paragraph",
                "children": [[ "text": t ]],
            ])
        }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-chain", title: scene,
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        ed.wantsInitialFocus = true
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        let code = blocks[2]
        func status() {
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
            let flat = code.text.replacingOccurrences(
                of: "\n", with: "⏎")
            let sel = ed.tvForBlock(code.id)?
                .selectedRange.location ?? -1
            let st = "## SIM \(stage) branch="
                + ed.mdBranch(for: code)
                + " kind=" + ed.mdKind(for: code)
                + " editing="
                + (ed.editingBlockId ?? "nil")
                + " slash="
                + (ed.slashBlockId ?? "nil")
                + " sel=\(sel) " + seg
                + " text=" + flat
            blocks[0].text = st
            blocks[0].node = [
                "id": blocks[0].id,
                "type": "paragraph",
                "children": [["text": st]],
            ]
            blocks[0].nodeVersion += 1
            DiagLog.shared.log(.info,
                "SIM code-chain " + blocks[0].text)
        }
        func type(_ s: String) {
            guard let tv = ed.tvForBlock(code.id),
                  let del = tv.delegate else { return }
            _ = tv.becomeFirstResponder()
            let range = tv.selectedRange
            guard del.textView?(
                tv, shouldChangeTextIn: range,
                replacementText: s) ?? true
            else { return }
            if let sel = tv.selectedTextRange {
                tv.replace(sel, withText: s)
            }
            del.textViewDidChange?(tv)
        }
        // 阶段1：喂「/」开斜杠会话 → 选代码项。
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2.5) {
            code.text = "/"
            code.runs = BlockState.runsFrom(
                children: [["text": "/"]])
            ed.updateSlash(
                for: code,
                selUTF16: NSRange(location: 1,
                                  length: 0),
                caretX: nil)
            ed.applySlash("codeBlock")
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1.2) {
                guard stage != "insert" else {
                    status(); return
                }
                // 阶段2：光标落围栏中行，委托链
                // 键入两行代码（回车续行同链）。
                if let tv = ed.tvForBlock(code.id) {
                    _ = tv.becomeFirstResponder()
                    var off = 4
                    if let rc = tv.delegate
                        as? RunCoordinator,
                       let s = rc.runMap.segment(
                           forBlockId: code.id) {
                        off += s.range.location
                    }
                    tv.selectedRange = NSRange(
                        location: off, length: 0)
                }
                for ch in "let total = 320 + 450" {
                    type(String(ch))
                }
                type("\n")
                for ch in "print(total)" {
                    type(String(ch))
                }
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 1.2) {
                    guard stage != "input" else {
                        status(); return
                    }
                    // 阶段3：完成提交渲染预览。
                    ed.commitMdEdit(code)
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 1.2) {
                        guard stage != "preview"
                        else { status(); return }
                        // 阶段4：再点进编辑。
                        ed.beginMdEdit(code)
                        DispatchQueue.main.asyncAfter(
                            deadline: .now() + 1.2) {
                            status()
                        }
                    }
                }
            }
        }
    }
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

    /// 体检线3 四项量测场景（audit-mid4，Actions
    /// 严格 27.2 精简景）：①键盘帧 ChangeFrame
    /// 跟随+hide 甄别（合成通知，Diag 决策行判
    /// 读）②空段首/末方向键行判定（caretLine-
    /// Index 对旧 minY 法负对照）③纯选区移动滚
    /// 动跟随（单列/双栏同景，iPad 宽屏走双
    /// 栏）+胶囊高令牌 ④拾起墨迹账（heading/
    /// rich/list/math/divider 收宽、todo 例外满
    /// 宽负对照、quote 收宽对照）。量测写
    /// Documents/audit-mid4.txt，workflow 取回；
    /// 合成通知/选区不冒充真机键盘与触摸。
    private func openAuditMid4Scene() {
        DiagLog.shared.setTraceEnabled(true)
        var lines: [String] = []
        func log(_ s: String) {
            lines.append(s)
            DiagLog.shared.log(.info, "MID4 " + s)
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? lines.joined(separator: "\n")
                .write(
                    to: dir.appendingPathComponent(
                        "audit-mid4.txt"),
                    atomically: true,
                    encoding: .utf8)
        }
        func para(_ id: String, _ text: String)
            -> BlockState {
            BlockState(node: [
                "id": id, "type": "paragraph",
                "children": [["text": text]],
            ])
        }
        var blocks: [BlockState] = [
            para("m4-empty-first", ""),
            para("m4-after-empty", "首空下行对照"),
            para("m4-heading", "# 短题"),
            para("m4-rich",
                 "这是 **粗体** 与 *斜体* 短行"),
            para("m4-list", "- 甲项\n- 乙项长一点"),
            para("m4-math", "$$\nx^2+1\n$$"),
            para("m4-divider", "---"),
            para("m4-todo",
                 "- [ ] 待办项\n- [ ] 第二项"),
            para("m4-quote", "> 引文短"),
        ]
        for i in 0..<36 {
            blocks.append(para(
                "m4-long-\(i)",
                "滚动跟随对照第 \(i + 1) 段："
                    + "纯选区移动下移到键盘下行"
                    + "应触发跟随滚动。"))
        }
        blocks.append(para("m4-tail", "末行对照甲"))
        blocks.append(para("m4-empty-last", ""))
        let item = MemoItem(
            id: "sim-audit-mid4", title: "audit-mid4",
            pinned: false, createdAt: Clock.isoNow(),
            updatedAt: Clock.isoNow(), blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        func fmt(_ v: CGFloat) -> String {
            String(format: "%.1f", Double(v))
        }
        func scrollOffset() -> CGFloat {
            func find(_ v: UIView) -> UIScrollView? {
                if let sv = v as? UIScrollView,
                   !(v is UITextView),
                   sv.contentSize.height
                       > sv.bounds.height + 50 {
                    return sv
                }
                for c in v.subviews {
                    if let r = find(c) { return r }
                }
                return nil
            }
            for w in UIApplication.shared.windows {
                if let sv = find(w) {
                    return sv.contentOffset.y
                }
            }
            return -1
        }
        func diagHas(_ s: String) -> Bool {
            DiagLog.shared.today.contains {
                $0.text.contains(s)
            }
        }
        // ④ 墨迹账（落定后量测）。
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 3) {
            let duo = DuoChrome.shared
            log("win=\(fmt(duo.winSize.width))x"
                + "\(fmt(duo.winSize.height)) "
                + "scale=\(duo.chromeScale) "
                + "capsuleH=\(fmt(duo.mdBarCapsuleH))")
            for id in ["m4-heading", "m4-rich",
                       "m4-list", "m4-math",
                       "m4-divider", "m4-todo",
                       "m4-quote"] {
                guard let b = blocks.first(
                    where: { $0.id == id })
                else { continue }
                let rowW = b.rowW > 0 ? b.rowW
                    : duo.winSize.width - 32
                let ratio = rowW > 0
                    ? b.mdContentW / rowW : 0
                log("ink \(id) kind="
                    + "\(ed.mdKind(for: b)) "
                    + "branch=\(ed.mdBranch(for: b)) "
                    + "x=\(fmt(b.mdContentMinX)) "
                    + "y=\(fmt(b.mdContentMinY)) "
                    + "w=\(fmt(b.mdContentW)) "
                    + "h=\(fmt(b.mdContentH)) "
                    + "rowW=\(fmt(rowW)) "
                    + "ratio=\(fmt(ratio))")
            }
            // ② 空段首：caret 落游程首空段。
            if let tv = ed.tvForBlock(
                "m4-empty-first") {
                _ = tv.becomeFirstResponder()
                tv.selectedRange = NSRange(
                    location: 0, length: 0)
                let lines = ed.lineBoxes(tv)
                if let pos = tv.position(
                    from: tv.beginningOfDocument,
                    offset: 0) {
                    let cw = tv.convert(
                        tv.caretRect(for: pos),
                        to: nil)
                    let li = ed.caretLineIndex(
                        lines: lines, caretWin: cw,
                        dir: "↑")
                    var oldLi = lines.count - 1
                    for (i, l) in lines.enumerated()
                    where cw.minY >= l.rect.minY - 1
                        && cw.minY < l.rect.maxY + 1 {
                        oldLi = i
                        break
                    }
                    log("arrow empty-first li=\(li) "
                        + "n=\(lines.count) "
                        + "oldLi=\(oldLi) "
                        + "caretH=\(fmt(cw.height)) "
                        + "pass=\(li == 0 ? 1 : 0) "
                        + "neg=\(oldLi != 0 ? 1 : 0)")
                }
            }
        }
        // ③ 纯选区移动跟随：合成键盘帧置可见，
        // 选区直移游程末（空段末）触发跟随。
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 5) {
            let winH = UIApplication.shared.windows
                .first(where: { $0.isKeyWindow })?
                .bounds.height ?? 874
            func postKb(_ name: Notification.Name,
                        h: CGFloat, top: CGFloat) {
                NotificationCenter.default.post(
                    name: name, object: nil,
                    userInfo: [
                        UIResponder
                            .keyboardFrameEndUserInfoKey:
                            CGRect(x: 0, y: top,
                                   width: 402,
                                   height: h),
                        UIResponder
                            .keyboardAnimationDurationUserInfoKey:
                            NSNumber(value: 0.25),
                    ])
            }
            postKb(UIResponder
                .keyboardWillShowNotification,
                   h: 336, top: winH - 336)
            let off0 = scrollOffset()
            let bottom0 = ed.caretWinBottom
            if let tv = ed.tvForBlock("m4-tail") {
                _ = tv.becomeFirstResponder()
                let len = (tv.text as NSString).length
                tv.selectedRange = NSRange(
                    location: len, length: 0)
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1.5) {
                let off1 = scrollOffset()
                // ② 空段末行判定（选区已落游程末
                // 空段）。
                if let tv = ed.tvForBlock(
                    "m4-empty-last") {
                    let len = (tv.text as NSString)
                        .length
                    let lines = ed.lineBoxes(tv)
                    if let pos = tv.position(
                        from: tv.beginningOfDocument,
                        offset: len) {
                        let cw = tv.convert(
                            tv.caretRect(for: pos),
                            to: nil)
                        let li = ed.caretLineIndex(
                            lines: lines,
                            caretWin: cw, dir: "↓")
                        var oldLi = lines.count - 1
                        for (i, l) in lines
                            .enumerated()
                        where cw.minY
                            >= l.rect.minY - 1
                            && cw.minY
                            < l.rect.maxY + 1 {
                            oldLi = i
                            break
                        }
                        log("arrow empty-last "
                            + "li=\(li) "
                            + "n=\(lines.count) "
                            + "oldLi=\(oldLi) "
                            + "caretH="
                            + "\(fmt(cw.height)) "
                            + "pass="
                            + "\(li == lines.count - 1 ? 1 : 0) "
                            + "neg="
                            + "\(oldLi != li ? 1 : 0)")
                    }
                }
                log("scroll off0=\(fmt(off0)) "
                    + "off1=\(fmt(off1)) "
                    + "bottom0=\(fmt(bottom0)) "
                    + "bottom1="
                    + "\(fmt(ed.caretWinBottom)) "
                    + "diagScroll="
                    + "\(diagHas("EDIT caret scroll") ? 1 : 0) "
                    + "pass="
                    + "\(off1 > off0 + 50 ? 1 : 0)")
                // ① 帧变化跟随 + hide 甄别。
                postKb(UIResponder
                    .keyboardWillChangeFrameNotification,
                       h: 240, top: winH - 240)
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.6) {
                    log("kb change240 diag="
                        + "\(diagHas("EDIT kb frame src=change visible=1 h=240") ? 1 : 0)")
                    postKb(UIResponder
                        .keyboardWillChangeFrameNotification,
                           h: 240, top: winH)
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.6) {
                        log("kb hideform diag="
                            + "\(diagHas("EDIT kb frame src=change visible=0 h=0") ? 1 : 0)")
                        log("DONE")
                    }
                }
            }
        }
    }



    /// 启动盖层 z 序取证景（2026-12-16 真机
    /// 1.3.8 纯底色卡死，H1 定案对照）：冷启
    /// 后逐拍 dump 窗层级（根视图子视图序、
    /// underlay 候选 index vs 托管视图 index、
    /// 盖层判定 covered=underlay 在托管视图
    /// 之上），触发 SwiftUI 更新（外观切换、
    /// 搜索升键盘）后复 dump 看序是否翻转。
    /// 量测写 Documents/audit-md-launch-zorder.txt。
    private func openLaunchZOrderScene() {
        var lines: [String] = []
        func flush() {
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? lines.joined(separator: "\n")
                .write(
                    to: dir.appendingPathComponent(
                        "audit-md-launch-zorder.txt"),
                    atomically: true,
                    encoding: .utf8)
        }
        func log(_ s: String) {
            lines.append(s)
            DiagLog.shared.log(
                .info, "SIM zorder " + s)
            flush()
        }
        func rgb(_ c: UIColor?) -> String {
            guard let c else { return "nil" }
            var r: CGFloat = 0, g: CGFloat = 0
            var b: CGFloat = 0, a: CGFloat = 0
            c.getRed(&r, green: &g, blue: &b,
                     alpha: &a)
            return "\(Int(r * 255)),\(Int(g * 255)),"
                + "\(Int(b * 255)),\(Int(a * 100))"
        }
        func dump(_ tag: String) {
            log("== dump \(tag) t=\(Clock.ms())")
            for w in UIApplication.shared.windows {
                log("window level="
                    + "\(w.windowLevel.rawValue) "
                    + "frame=\(Int(w.bounds.width))x"
                    + "\(Int(w.bounds.height)) "
                    + "rootVC="
                    + String(describing: type(
                        of: w.rootViewController
                            as Any)))
                guard let root = w
                    .rootViewController?.view
                else { continue }
                var hostIdx = -1
                var underIdx = -1
                for (i, v) in root.subviews
                    .enumerated() {
                    let name = String(
                        describing: type(of: v))
                    let isHost = name.contains(
                        "Hosting")
                        || v.subviews.contains {
                            String(describing:
                                type(of: $0))
                                .contains("Hosting")
                        }
                    let isUnder = !v
                        .isUserInteractionEnabled
                        && v.frame == root.bounds
                        && v.backgroundColor != nil
                        && !isHost
                    if isHost { hostIdx = i }
                    if isUnder { underIdx = i }
                    log("root[\(i)] \(name) "
                        + "frame=\(Int(v.frame.minX)),"
                        + "\(Int(v.frame.minY)),"
                        + "\(Int(v.frame.width))x"
                        + "\(Int(v.frame.height)) "
                        + "opaque=\(v.isOpaque ? 1 : 0) "
                        + "bg=\(rgb(v.backgroundColor)) "
                        + "interact="
                        + "\(v.isUserInteractionEnabled ? 1 : 0) "
                        + "hidden=\(v.isHidden ? 1 : 0) "
                        + "alpha=\(v.alpha) "
                        + "host=\(isHost ? 1 : 0) "
                        + "under=\(isUnder ? 1 : 0)")
                    for (j, sv) in v.subviews
                        .enumerated() {
                        log("  [\(i).\(j)] "
                            + String(describing:
                                type(of: sv))
                            + " frame="
                            + "\(Int(sv.frame.width))x"
                            + "\(Int(sv.frame.height)) "
                            + "opaque="
                            + "\(sv.isOpaque ? 1 : 0) "
                            + "bg="
                            + "\(rgb(sv.backgroundColor)) "
                            + "interact="
                            + "\(sv.isUserInteractionEnabled ? 1 : 0)")
                    }
                }
                let covered = underIdx >= 0
                    && hostIdx >= 0
                    && underIdx > hostIdx
                log("verdict \(tag) hostIdx="
                    + "\(hostIdx) underIdx="
                    + "\(underIdx) covered="
                    + "\(covered ? 1 : 0)")
            }
        }
        dump("t0-appear")
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2) {
            dump("t2-settled")
            library.touchMemos()
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1.5) {
                dump("after-touch")
                let win = UIApplication.shared
                    .windows.first {
                        $0.isKeyWindow
                    }
                win?.overrideUserInterfaceStyle
                    = .dark
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 1.5) {
                    dump("after-dark")
                    win?
                        .overrideUserInterfaceStyle
                        = .light
                    DispatchQueue.main
                        .asyncAfter(
                            deadline: .now()
                                + 1.5) {
                        dump("after-light")
                        activateSearch()
                        DispatchQueue.main
                            .asyncAfter(
                                deadline:
                                    .now()
                                    + 2.5) {
                            dump("after-search-kb")
                            log("DONE")
                        }
                    }
                }
            }
        }
    }

    /// 线 S 量测景：首页点搜索胶囊升真键盘，
    /// dump 全部窗口及顶层子视图类名/帧/底色
    /// （键盘圆角外白层归属判读），截图采样
    /// 四角像素 vs 页底 (218,227,240)。
}
#endif

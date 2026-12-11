// 模拟器截图 harness 场景注册表（Actions 严格 27.2
// 机位出图）：仅 sim 构建定义 MOMENT_SIM_SCREENSHOTS
// 时编入，生产包零残留（build-app2 不登记本文件）。
import Foundation
import SwiftUI

#if MOMENT_SIM_SCREENSHOTS
/// 模拟器截图 harness（Actions 优先级2机位出图，
/// 2026-12-10）：仅 sim 构建定义 MOMENT_SIM_
/// SCREENSHOTS 时编入，生产包零残留。启动参数
/// -momentScene <name> 驱动既有导航漏斗落到目标
/// 面，workflow 等待后 simctl screenshot。
enum SimScene {
    static var current: String {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-momentScene"),
              i + 1 < a.count else { return "home" }
        return a[i + 1]
    }
}

extension ListView {
    func simScreenshotScene() {
        let scene = SimScene.current
        guard scene != "home" else { return }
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
                case "home-many":
                    openHomeManyScene()
                case "home-search":
                    openHomeManyScene(search: "")
                case "home-search-hit":
                    openHomeManyScene(search: "旅行")
                case "home-search-empty":
                    openHomeManyScene(
                        search: "不存在xyz")
                case "substitutes":
                    openSubstitutesScene()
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
                case "statusbar-flip":
                    openStatusBarFlipScene()
                case "first-line-enter":
                    openFirstLineEnterScene()
                case "recycle":
                    for m in library.memos.prefix(2) {
                        library.softRemove(m)
                    }
                    nav.openSettings()
                default:
                    if scene.hasPrefix("faces-") {
                        openFacesScene(
                            String(scene.dropFirst(6)))
                    }
                }
            }
        }
        attempt(15)
    }

    /// 首页满笔记场景：内存注入 18 篇今日文本
    /// 笔记并展开子列，横屏 3 列网格填充判读。
    /// 不落库（直插 memos 不 persist）。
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
            for i in 0..<30 {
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

    /// 滚动场景（fix_ios_scroll_jank_press_
    /// state）：短篇 6 块/长篇 48 块，未编辑态
    /// 程序化滚动至中段后截图——判读无点按充
    /// 能椭圆、无缩放漂移、pressing/dragging
    /// 恒 nil（Diag 记行）。合成滚动不冒充真
    /// 手势仲裁，真机终判归用户。
    private func openScrollScene(long: Bool) {
        let n = long ? 48 : 6
        let blocks = (0..<n).map { i in
            BlockState(node: [
                "id": "sim-scroll-\(i)",
                "type": "paragraph",
                "children": [[
                    "text": "滚动对照第 \(i + 1) 段："
                        + "未编辑态上下滚动不应出现"
                        + "点按态灰色椭圆，文字不应"
                        + "放大或左右漂移。"]],
            ])
        }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-scroll",
            title: long ? "scroll-long" : "scroll-short",
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2) {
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
                    let maxY = max(0,
                        sv.contentSize.height
                            - sv.bounds.height)
                    sv.setContentOffset(
                        CGPoint(x: 0,
                                y: min(600, maxY)),
                        animated: true)
                    break
                }
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1.5) {
                DiagLog.shared.log(.info,
                    "SIM scroll long=\(long ? 1 : 0) "
                    + "pressing=\(ed.pressingId ?? "nil") "
                    + "dragging=\(ed.draggingId ?? "nil")")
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

    /// 首行回车场景（fix_ios_first_line_enter_
    /// jitter）：新建空篇初始落焦，首行输入→回车
    /// →二行输入→回车，逐拍量测首段帧 y/高、tv
    /// 帧高、tv contentOffset、pressingId，记
    /// Diag 并写末行供截图判读。合成 insertText
    /// 走 shouldChange 分发真路径，不冒充真触摸。
    private func openFirstLineEnterScene() {
        let first = BlockState(node: [
            "id": "sim-firstline-0",
            "type": "paragraph",
            "children": [["text": ""]],
        ])
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-firstline", title: "",
            pinned: false, createdAt: now,
            updatedAt: now, blocks: [first])
        let ed = EditorModel(item: item,
                             library: library)
        ed.wantsInitialFocus = true
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        var lines: [String] = []
        func measure(_ phase: String) {
            guard let tv = ed.tvForBlock(first.id),
                  let rc = tv.delegate
                    as? RunCoordinator else {
                lines.append(phase + " notv")
                return
            }
            let f = rc.segmentFrames[first.id]
                ?? .zero
            let winY = tv.convert(
                CGPoint(x: 0, y: f.minY), to: nil).y
            var sv: UIView? = tv.superview
            while let c = sv,
                  !(c is UIScrollView)
                    || c is UITextView {
                sv = c.superview
            }
            let scrollY = (sv as? UIScrollView)?
                .contentOffset.y ?? -1
            let s = phase
                + " segY=\(Int(f.minY))"
                + " segH=\(Int(f.height))"
                + " winY=\(Int(winY))"
                + " tvH=\(Int(tv.bounds.height))"
                + " offY=\(Int(tv.contentOffset.y))"
                + " press=\(ed.pressingId ?? "nil")"
                + " blocks=\(ed.blocks.count)"
                + " scrollY=\(Int(scrollY))"
            lines.append(s)
            DiagLog.shared.log(.info,
                "SIM firstline " + s)
        }
        func after(_ t: Double,
                   _ body: @escaping () -> Void) {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + t, execute: body)
        }
        after(2.0) {
            guard let tv = ed.tvForBlock(first.id)
            else { return }
            tv.becomeFirstResponder()
            measure("focus")
            tv.insertText("首行文本输入对照行")
            measure("typed1")
            after(0.6) {
                measure("typed1-settled")
                if let rc = tv.delegate
                    as? RunCoordinator {
                    _ = rc.textView(
                        tv,
                        shouldChangeTextIn:
                            tv.selectedRange,
                        replacementText: "\n")
                }
                measure("enter1")
                after(0.15) {
                    measure("enter1+150ms")
                    after(0.6) {
                        measure("enter1-settled")
                        tv.insertText("第二行文本")
                        measure("typed2")
                        after(0.6) {
                            if let rc = tv.delegate
                                as? RunCoordinator {
                                _ = rc.textView(
                                    tv,
                                    shouldChangeTextIn:
                                        tv.selectedRange,
                                    replacementText:
                                        "\n")
                            }
                            measure("enter2")
                            after(0.75) {
                                measure("enter2-settled")
                                let tail = lines.joined(
                                    separator: " / ")
                                tv.resignFirstResponder()
                                if let last = ed.blocks
                                    .last {
                                    last.text = tail
                                    last.node = [
                                        "id": last.id,
                                        "type": "paragraph",
                                        "children": [[
                                            "text": tail]],
                                    ]
                                    last.nodeVersion += 1
                                }
                                ed.blocks = ed.blocks
                            }
                        }
                    }
                }
            }
        }
    }

    /// 验证场景（2026-12-10 严格27确认）：
    /// headings=标题三档渲染间距；caret-blank=
    /// 首块空段落初始落焦看空行光标高。内存篇。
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

}
#endif

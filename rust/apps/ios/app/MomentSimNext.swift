// 模拟器补验景，仅 sim 构建编入。
import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    private func nextWrite(_ scene: String,
                           _ lines: [String]) {
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? (lines + ["DONE"]).joined(
            separator: "\n").write(
            to: dir.appendingPathComponent(
                "audit-md-\(scene).txt"),
            atomically: true, encoding: .utf8)
    }
    private func nextEditor(
        _ scene: String, _ texts: [String])
        -> (EditorModel, [BlockState]) {
        let blocks = texts.enumerated().map { i, t in
            BlockState(node: [
                "id": "sim-next-\(i)",
                "type": "paragraph",
                "children": [["text": t]],
            ])
        }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-\(scene)", title: scene,
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        return (ed, blocks)
    }

    /// 景 A 附件：真导入管线喂 3 合成文件（文
    /// 本/假 mp4/文本）验多文件并发入块；取消
    /// 一途验 pending 移除无块；末置合成进度
    /// 占位 job 供截图判占位面（进度值合成，
    /// 不冒充真拷贝进度）。picker 系统面另景。
    func openNextAttachScene() {
        let (ed, _) = nextEditor("next-attach", [
            "## SIM next-attach 附件导入",
            "下方应出现导入块与视频占位面。"])
        var lines: [String] = []
        let tmp = FileManager.default
            .temporaryDirectory
        func make(_ name: String, _ bytes: Int)
            -> URL {
            let u = tmp.appendingPathComponent(name)
            try? Data(repeating: 65, count: bytes)
                .write(to: u)
            return u
        }
        let urls = [make("sim-a.txt", 2048),
                    make("sim-v.mp4", 65536),
                    make("sim-b.txt", 1024)]
        let blocksBefore = ed.blocks.count
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2) {
            ed.startAttachImport(urls: urls)
            lines.append("start pending="
                + "\(ed.pendingImports.count) "
                + "video="
                + "\(ed.pendingImports.filter { $0.isVideo }.count)")
            func poll(_ left: Int) {
                if ed.pendingImports.isEmpty
                    || left <= 0 {
                    lines.append("imported pending="
                        + "\(ed.pendingImports.count) "
                        + "blocksDelta="
                        + "\(ed.blocks.count - blocksBefore) "
                        + "types="
                        + ed.blocks.map { $0.type }
                            .joined(separator: ","))
                    cancelPhase()
                    return
                }
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.5) {
                    poll(left - 1)
                }
            }
            func cancelPhase() {
                let big = make("sim-cancel.bin",
                               4_000_000)
                ed.startAttachImport(urls: [big])
                if let job = ed.pendingImports.first {
                    ed.cancelAttachImport(job)
                }
                let delta = ed.blocks.count
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 2) {
                    lines.append("cancel pending="
                        + "\(ed.pendingImports.count) "
                        + "blocksDeltaAfter="
                        + "\(ed.blocks.count - delta)")
                    // 合成占位面截图（进度/取消钮/
                    // 文件名体积判读）。
                    let job = AttachImportJob(
                        url: urls[1], name: "sim-v.mp4",
                        size: 65536, isVideo: true)
                    job.progress = 0.42
                    ed.pendingImports.append(job)
                    lines.append("placeholder "
                        + "syntheticProgress=0.42")
                    nextWrite("next-attach", lines)
                }
            }
            poll(40)
        }
    }

    /// 景 A2 picker 系统面：真 DocumentPicker
    /// （multi=true）呈现截图，多选形态判读；
    /// 系统面内选文件不可达，登记真机。
    func openNextPickerScene() {
        _ = nextEditor("next-picker", [
            "## SIM next-picker", "picker 呈现中"])
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2) {
            guard let win = UIApplication.shared
                .windows.first(where: { $0.isKeyWindow })
                ?? UIApplication.shared.windows.first,
                  let root = win.rootViewController
            else { return }
            var top = root
            while let p = top.presentedViewController {
                top = p
            }
            let host = UIHostingController(
                rootView: Color.clear.sheet(
                    isPresented: .constant(true)) {
                    DocumentPicker(
                        types: [.item], multi: true,
                        onPick: { _ in })
                })
            top.present(host, animated: true)
            nextWrite("next-picker",
                      ["picker presented multi=1"])
        }
    }

    /// 景 B 光标全块型：逐块合成点按走
    /// handleEditTap 真链（不冒充真触摸），
    /// MD 预览型先 beginMdEdit 入编辑面再点
    /// 按；记 kind/branch/sel 相对段偏移/
    /// firstResponder。已聚焦二次点按验移位。
    func openNextCaretScene() {
        let texts = [
            "普通文本段落光标落位对照行文字",
            "## 标题块光标落位对照",
            "- [ ] 待办项光标落位对照",
            "- 列表项光标落位对照文字",
            "```swift\nlet total = 320\n```",
            "$$\nE = mc^2 + 320\n$$",
            "> 引用块光标落位对照文字",
            "> [!TIP] 提示块光标落位对照",
        ]
        let names = ["plain", "heading", "todo",
                     "list", "code", "math",
                     "quote", "callout"]
        let (ed, blocks) = nextEditor(
            "next-caret", texts)
        var lines: [String] = []
        func tap(_ idx: Int, frac: CGFloat,
                 tag: String) {
            let b = blocks[idx]
            guard let tv = ed.tvForBlock(b.id) else {
                lines.append("\(names[idx]) \(tag) "
                    + "tv=nil kind="
                    + ed.mdKind(for: b))
                return
            }
            var segY: CGFloat = 14
            var segX: CGFloat = 0
            var segW = tv.bounds.width
            var segLoc = 0
            if let rc = tv.delegate
                as? RunCoordinator,
               let f = rc.segmentFrames[b.id] {
                segY = f.minY + f.height / 2
                segX = f.minX
                segW = f.width
            }
            if let rc = tv.delegate
                as? RunCoordinator,
               let s = rc.runMap.segment(
                   forBlockId: b.id) {
                segLoc = s.range.location
            }
            let g = SimTapGesture()
            g.pt = CGPoint(x: segX + segW * frac,
                           y: segY)
            tv.perform(
                Selector(("handleEditTap:")), with: g)
            let sel = tv.selectedRange
            lines.append("\(names[idx]) \(tag) kind="
                + ed.mdKind(for: b)
                + " branch=" + ed.mdBranch(for: b)
                + " fr="
                + "\(tv.isFirstResponder ? 1 : 0)"
                + " selRel=\(sel.location - segLoc)"
                + " selLen=\(sel.length)"
                + " segW=\(Int(segW))")
        }
        func step(_ idx: Int) {
            guard idx < blocks.count else {
                nextWrite("next-caret", lines)
                return
            }
            let b = blocks[idx]
            let kind = ed.mdKind(for: b)
            if kind != "plain" && kind != "rich" {
                ed.beginMdEdit(b)
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.9) {
                tap(idx, frac: 0.55, tag: "tap1")
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.5) {
                    tap(idx, frac: 0.2, tag: "tap2")
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.5) {
                        step(idx + 1)
                    }
                }
            }
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 3) { step(0) }
    }

    /// 景 C 搜索胶囊贴合：activateSearch 升真
    /// 键盘，量键盘帧顶/搜索字段帧/胶囊底推
    /// 算间距（字段高40居中于52*scale胶囊）、
    /// homeForm/竖栏钮帧。横屏与 Duo 矩阵同景。
    func openNextSearchKbScene() {
        for i in 0..<12 {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1.0
                    + Double(i) * 0.5) {
                activateSearch()
            }
        }
        var kbTop: CGFloat = -1
        var kbH: CGFloat = 0
        let obs = NotificationCenter.default
            .addObserver(
                forName: UIResponder
                    .keyboardDidChangeFrameNotification,
                object: nil, queue: .main) { n in
                if let v = n.userInfo?[UIResponder
                    .keyboardFrameEndUserInfoKey]
                    as? NSValue {
                    kbTop = v.cgRectValue.minY
                    kbH = v.cgRectValue.height
                }
            }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 8) {
            NotificationCenter.default
                .removeObserver(obs)
            let duo = DuoChrome.shared
            var lines: [String] = []
            lines.append("win="
                + "\(Int(duo.winSize.width))x"
                + "\(Int(duo.winSize.height)) "
                + "form=" + duo.homeForm.rawValue
                + " capsule="
                + "\(duo.searchUsesKeyboardCapsule ? 1 : 0)"
                + " scale=\(duo.chromeScale) "
                + "kbTop=\(Int(kbTop)) kbH=\(Int(kbH))")
            func findField(_ v: UIView)
                -> UITextField? {
                if let f = v as? UITextField {
                    return f
                }
                for c in v.subviews {
                    if let r = findField(c) {
                        return r
                    }
                }
                return nil
            }
            var field: UITextField?
            for w in UIApplication.shared.windows
            where w.windowLevel == .normal {
                if let f = findField(w) {
                    field = f
                    break
                }
            }
            if let f = field {
                let fr = f.convert(f.bounds, to: nil)
                let capsuleH = 52 * duo.chromeScale
                let capsuleBottom = fr.maxY
                    + (capsuleH - fr.height) / 2
                lines.append("field x=\(Int(fr.minX)) "
                    + "y=\(Int(fr.minY)) "
                    + "w=\(Int(fr.width)) "
                    + "h=\(Int(fr.height)) "
                    + "fr=\(f.isFirstResponder ? 1 : 0) "
                    + "capsuleBottom="
                    + "\(Int(capsuleBottom)) "
                    + "gapToKb="
                    + "\(Int(kbTop - capsuleBottom))")
            } else {
                lines.append("field=nil")
            }
            // 竖栏钮帧（右上两钮：不贴顶判读）。
            var btns: [String] = []
            func hunt(_ v: UIView) {
                if v is UIButton {
                    let fr = v.convert(v.bounds,
                                       to: nil)
                    if fr.width >= 40
                        && fr.minX
                            > duo.winSize.width - 160
                        && fr.minY < 320 {
                        btns.append(
                            "btn x=\(Int(fr.minX)) "
                            + "y=\(Int(fr.minY)) "
                            + "w=\(Int(fr.width)) "
                            + "h=\(Int(fr.height))")
                    }
                }
                v.subviews.forEach(hunt)
            }
            UIApplication.shared.windows
                .filter { $0.windowLevel == .normal }
                .forEach(hunt)
            lines += btns
            nextWrite("next-search-kb", lines)
        }
    }
    /// 全型原子矩阵景（2026-12-12 除表格外全
    /// 型）：逐型前文+原子+后文同行混排渲染截
    /// 图判读 + 合成验证账（mdKind 恒 none/
    /// 斜杠分流/table 拆段保文本/子编辑勾选提
    /// 交/点按面内命中面外 miss/回车拆段空行
    /// 完成），合成点按不冒充真触摸、真机终判
    /// 另记。
    func openAtomAllScene(partB: Bool = false) {
        let acts: [(String, String)] = [
            ("quote", "引用文"), ("callout", "提示文"),
            ("codeBlock", "let x = 1"),
            ("heading1", "一级题"), ("heading2", "二级题"),
            ("heading3", "三级题"), ("todo", "待办项"),
            ("bulletList", "无序项"),
            ("numberList", "有序项"),
            ("mathBlock", "E = mc^2"),
            ("formula", "a^2+b^2"),
            ("divider", ""),
            ("image", "图说明"), ("gallery", "画廊说明"),
            ("imageTextRow", "图文说明"),
        ]
        var blocks: [BlockState] = []
        let shown = partB ? Array(acts[8...])
            : Array(acts[..<8])
        for (i, pair) in shown.enumerated() {
            let atom = BlockState.makeInlineAtom(
                type: pair.0, text: pair.1,
                id: "sim-atom-\(i)")
            blocks.append(BlockState(node: [
                "id": "sim-atom-b-\(i)",
                "type": "paragraph",
                "children": [
                    ["text": "前\(pair.0) "],
                    atom,
                    ["text": " 后文"],
                ],
            ]))
        }
        // 分流/拆段靶段（合成执行后账面判读）。
        blocks.append(BlockState(node: [
            "id": "sim-atom-slash", "type": "paragraph",
            "children": [["text": "甲文 /heading1 乙文"]],
        ]))
        blocks.append(BlockState(node: [
            "id": "sim-atom-table", "type": "paragraph",
            "children": [["text": "表前文 /table 表后文"]],
        ]))
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-atom-all", title: "atom-all",
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        if partB {
            nextWrite("atom-all-b",
                      ["render partB types="
                       + shown.map { $0.0 }
                           .joined(separator: ",")])
            return
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 3) {
            var lines: [String] = []
            // mdKind 含原子恒 none（逐型）。
            let kinds = blocks.prefix(acts.count).map {
                ed.mdKind(for: $0)
            }
            lines.append("mdKindAllNone="
                + "\(kinds.allSatisfy { $0 == "none" } ? 1 : 0)")
            // 斜杠分流：段内有他文 heading1 走原子。
            if let b = ed.blocks.first(
                where: { $0.id == "sim-atom-slash" }) {
                ed.slashTokenStart = 3
                ed.slashTokenLen = 9
                ed.slashSelStart = 3
                ed.slashSelLen = 0
                ed.executeSlash(
                    "heading1", target: b,
                    parentList: nil, via: "sim")
                let hasAtom = b.runs.contains {
                    ($0["_atom"] as? [String: Any])
                        .map(BlockState.isInlineAtom)
                        == true
                }
                lines.append("slashAtom=\(hasAtom ? 1 : 0)"
                    + " text=\(b.expandedText)")
            }
            // table 段中拆段保文本。
            if let b = ed.blocks.first(
                where: { $0.id == "sim-atom-table" }) {
                let before = ed.blocks.count
                ed.slashTokenStart = 4
                ed.slashTokenLen = 6
                ed.slashSelStart = 4
                ed.slashSelLen = 0
                ed.executeSlash(
                    "table", target: b,
                    parentList: nil, via: "sim")
                let texts = ed.blocks.suffix(3).map {
                    $0.expandedText
                        .replacingOccurrences(
                            of: "\n", with: "/")
                }
                lines.append(
                    "tableSplitDelta="
                    + "\(ed.blocks.count - before)"
                    + " tail=" + texts.joined(
                        separator: " | "))
            }
            // 子编辑：todo 勾选+改文提交。
            if let b = ed.blocks.first(
                where: { $0.id == "sim-atom-b-6" }),
               let atom = b.runs.compactMap({
                   $0["_atom"] as? [String: Any]
               }).first {
                ed.openAtomEdit(block: b, atom: atom)
                ed.atomEdit?.checked = true
                ed.atomEdit?.draft = "待办已改"
                ed.commitAtomEdit()
                let after = b.runs.compactMap {
                    $0["_atom"] as? [String: Any]
                }.first
                lines.append("todoEdit checked="
                    + "\(after.map(BlockState.atomChecked) == true ? 1 : 0)"
                    + " body="
                    + (after.map(BlockState.atomBodyText)
                       ?? "nil"))
            }
            // 点按合成：面内命中开子编辑、面外空
            // 白 miss 不进（真实触摸归真机）。
            if let b = ed.blocks.first(
                where: { $0.id == "sim-atom-b-3" }),
               let tv = ed.tvForBlock(b.id) {
                let full = NSRange(
                    location: 0,
                    length: tv.textStorage.length)
                var faceRect: CGRect?
                tv.textStorage.enumerateAttribute(
                    Marks.atomKey, in: full
                ) { value, range, stop in
                    guard value != nil else { return }
                    let glyphs = tv.layoutManager
                        .glyphRange(
                            forCharacterRange: range,
                            actualCharacterRange: nil)
                    var r = tv.layoutManager
                        .boundingRect(
                            forGlyphRange: glyphs,
                            in: tv.textContainer)
                    r.origin.x += tv.textContainerInset
                        .left
                        - tv.textContainer
                            .lineFragmentPadding
                    r.origin.y += tv.textContainerInset
                        .top
                    faceRect = r
                    stop.pointee = true
                }
                if let r = faceRect {
                    let gIn = SimTapGesture()
                    gIn.pt = CGPoint(x: r.midX,
                                     y: r.midY)
                    tv.perform(
                        Selector(("handleAtomTap:")),
                        with: gIn)
                    lines.append("tapIn edit="
                        + "\(ed.atomEdit != nil ? 1 : 0)"
                        + " type="
                        + (ed.atomEdit?.type ?? "nil")
                        + " faceW=\(Int(r.width))"
                        + " faceH=\(Int(r.height))")
                    ed.atomEdit = nil
                    let gOut = SimTapGesture()
                    gOut.pt = CGPoint(
                        x: r.maxX + 24, y: r.midY)
                    tv.perform(
                        Selector(("handleAtomTap:")),
                        with: gOut)
                    lines.append("tapOut edit="
                        + "\(ed.atomEdit != nil ? 1 : 0)")
                } else {
                    lines.append("tap faceRect=nil")
                }
            } else {
                lines.append("tap tv=nil")
            }
            // 回车拆段：原子后回车出空行段、原
            // 子与前后文保全（空行完成面）。
            if let b = ed.blocks.first(
                where: { $0.id == "sim-atom-b-0" }) {
                let before = ed.blocks.count
                let base = Marks.baseFont(for: b)
                ed.splitBlock(
                    b,
                    before: Marks.attributed(
                        runs: b.runs, base: base,
                        dark: false),
                    after: NSAttributedString(
                        string: "",
                        attributes: [.font: base]))
                lines.append("enterSplitDelta="
                    + "\(ed.blocks.count - before)"
                    + " expanded=" + b.expandedText)
            }
            // 整选矩阵（Web 生产域实测同查）：
            // 打字/组字首字/粘贴进子编辑不销毁、
            // 退格整删净、取消恢复原文。
            if let b = ed.blocks.first(
                where: { $0.id == "sim-atom-b-1" }) {
                // callout 原子格在字符偏移 9
                // （"前callout " 长 9）。
                let cell = NSRange(location: 9,
                                   length: 1)
                let hitType = ed
                    .interceptAtomSelectionEdit(
                        block: b, range: cell,
                        replacement: "新")
                lines.append("selType hit="
                    + "\(hitType ? 1 : 0) edit="
                    + "\(ed.atomEdit != nil ? 1 : 0)"
                    + " draft="
                    + (ed.atomEdit?.draft ?? "nil")
                    + " atomKept="
                    + "\(b.runs.contains { $0["_atom"] != nil } ? 1 : 0)")
                ed.atomEdit = nil
                let hitComp = ed
                    .interceptAtomSelectionEdit(
                        block: b, range: cell,
                        replacement: "ni")
                lines.append("selCompose hit="
                    + "\(hitComp ? 1 : 0) draft="
                    + (ed.atomEdit?.draft ?? "nil"))
                ed.atomEdit = nil
                let hitPaste = ed
                    .interceptAtomSelectionEdit(
                        block: b, range: cell,
                        replacement: "粘贴文")
                lines.append("selPaste hit="
                    + "\(hitPaste ? 1 : 0) draft="
                    + (ed.atomEdit?.draft ?? "nil")
                    + " bodyKept=" + b.expandedText)
                ed.atomEdit = nil
                // 退格：不拦、整删后前后文净。
                let hitDel = ed
                    .interceptAtomSelectionEdit(
                        block: b, range: cell,
                        replacement: "")
                ed.removeRunRange(b, start: 9, len: 1)
                lines.append("selBackspace hit="
                    + "\(hitDel ? 1 : 0) text="
                    + b.expandedText
                    + " placeholder="
                    + "\(b.text.contains(BlockState.atomPlaceholder) ? 1 : 0)")
            }
            // 第二次斜杠插入：零长 token+尾随 /
            // （浏览形）与 token 形各一，/ 恒被吞。
            if let b = ed.blocks.first(
                where: { $0.id == "sim-atom-slash" }) {
                ed.insertRun(
                    b, at: b.text.count,
                    run: ["text": " /"])
                ed.slashTokenStart = b.text.count
                ed.slashTokenLen = 0
                ed.slashSelStart = b.text.count
                ed.slashSelLen = 0
                ed.executeSlash(
                    "todo", target: b,
                    parentList: nil, via: "sim")
                let atoms1 = b.runs.filter {
                    $0["_atom"] != nil }.count
                lines.append("slash2Browse atoms="
                    + "\(atoms1) trailingSlash="
                    + "\(b.expandedText.contains("/") ? 1 : 0)"
                    + " text=" + b.expandedText)
                ed.insertRun(
                    b, at: b.text.count,
                    run: ["text": " /quote"])
                ed.slashTokenStart = b.text.count - 6
                ed.slashTokenLen = 6
                ed.slashSelStart = b.text.count - 6
                ed.slashSelLen = 0
                ed.executeSlash(
                    "quote", target: b,
                    parentList: nil, via: "sim")
                let atoms2 = b.runs.filter {
                    $0["_atom"] != nil }.count
                lines.append("slash2Token atoms="
                    + "\(atoms2) trailingSlash="
                    + "\(b.expandedText.contains("/") ? 1 : 0)"
                    + " text=" + b.expandedText)
            }
            nextWrite("atom-all", lines)
        }
    }
}
extension AuditMdRunner {
    func planAtomTapReal() {
        // 多原子相邻逐面真触摸（fix/ios-atom-
        // tap-accuracy）：文本+代码+提示+引用同
        // 行（用户真机形态），每面中心/左缘+3/
        // 右缘-3 共 9 点，workflow idb 逐点真
        // tap，opened 型/id 须与 expect 逐一对
        // 应（旧 frac 前格抢答在此必红）。
        step(0.9) {
            self.ed.wantsInitialFocus = false
            self.ed.blocks = [
                BlockState(node: [
                    "id": "st9", "type": "paragraph",
                    "children": [
                        ["text": "红顶你顶哦"],
                        ["id": "st9k", "type": "codeBlock",
                         "children": [["text": "The"]]],
                        ["id": "st9c", "type": "callout",
                         "calloutType": "info",
                         "children": [["text": "注意 The"]]],
                        ["id": "st9q", "type": "quote",
                         "children": [["text": "The"]]],
                    ]]),
                self.para("am-below", "下行对照乙"),
            ]
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
            UIApplication.shared.sendAction(
                #selector(UIResponder.resignFirstResponder),
                to: nil, from: nil, for: nil)
        }
        step(1.5) {
            guard let tv = self.ed.tvForBlock("st9")
            else {
                self.log("realtap st9 tv=nil")
                return
            }
            let full = NSRange(
                location: 0,
                length: tv.textStorage.length)
            tv.textStorage.enumerateAttribute(
                Marks.atomKey, in: full
            ) { value, range, _ in
                guard let json = value as? String,
                      let data = json.data(using: .utf8),
                      let atom = try? JSONSerialization
                        .jsonObject(with: data)
                        as? [String: Any],
                      let p0 = tv.position(
                        from: tv.beginningOfDocument,
                        offset: range.location),
                      let p1 = tv.position(
                        from: tv.beginningOfDocument,
                        offset: range.location
                            + range.length)
                else { return }
                let r = tv.selectionRects(
                    for: tv.textRange(
                        from: p0, to: p1)!)
                    .map(\.rect)
                    .reduce(CGRect.null) {
                        $0.union($1) }
                let win = tv.convert(r, to: nil)
                let type = BlockKind
                    .canonicalAtomType(atom) ?? "?"
                let aid = atom["id"] as? String ?? "?"
                for (tag, x) in [
                    ("center", win.midX),
                    ("left", win.minX + 3),
                    ("right", win.maxX - 3)] {
                    self.log("realtap target"
                        + " expect=\(type):\(aid)"
                        + " at=\(tag)"
                        + " x=\(Int(x))"
                        + " y=\(Int(win.midY))"
                        + " face=\(self.fmt(win.minX)),"
                        + "\(self.fmt(win.minY)),"
                        + "\(self.fmt(win.width))x"
                        + "\(self.fmt(win.height))")
                }
            }
            self.snap("realtap", "before")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        // 轮询 opened 并关面板供下一点真 tap。
        for _ in 0..<90 {
            step(1) {
                if let st = self.ed.atomEdit {
                    self.log("realtap opened"
                        + " \(st.type):\(st.atomId)")
                    self.ed.atomEdit = nil
                    UIApplication.shared.sendAction(
                        #selector(
                            UIResponder
                                .resignFirstResponder),
                        to: nil, from: nil, for: nil)
                    let dir = FileManager.default.urls(
                        for: .documentDirectory,
                        in: .userDomainMask)[0]
                    try? self.lines
                        .joined(separator: "\n")
                        .write(
                            to: dir.appendingPathComponent(
                                "audit-md-"
                                + "\(self.scene).txt"),
                            atomically: true,
                            encoding: .utf8)
                }
            }
        }
        step(1) {
            self.log("realtap after edit="
                + (self.ed.atomEdit?.type ?? "nil"))
            self.snap("realtap", "after")
        }
    }
    /// 光标手感四态量测（fix/ios-caret-feel）：
    /// idb HID 真点进中段空段（点按态）→组字
    /// marked→落字→回车新空段，逐态记 caret
    /// 顶/底与所在行片段底差（底−片段底≤2、
    /// 顶差对首字=0）。
    func planCaretFeel() {
        func caretLog(_ tag: String) {
            let fid = ed.focusBlockId
                ?? ed.editingBlockId ?? "nil"
            guard let tv = ed.tvForBlock(fid),
                  let pos = tv.selectedTextRange?.start
            else {
                log("caretfeel \(tag) tv=nil focus=\(fid)")
                return
            }
            let r = tv.caretRect(for: pos)
            let off = tv.offset(
                from: tv.beginningOfDocument, to: pos)
            var fragBottom: CGFloat = -1
            if tv.textStorage.length > 0 {
                let g = tv.layoutManager
                    .glyphIndexForCharacter(
                        at: min(off,
                                tv.textStorage.length - 1))
                var er = NSRange()
                let fr = tv.layoutManager
                    .lineFragmentRect(
                        forGlyphAt: g,
                        effectiveRange: &er)
                fragBottom = fr.maxY
                    + tv.textContainerInset.top
            }
            log("caretfeel \(tag) focus=\(fid)"
                + " caretY=\(fmt(r.minY))"
                + " caretH=\(fmt(r.height))"
                + " caretBottom=\(fmt(r.maxY))"
                + " fragBottom=\(fmt(fragBottom))"
                + " bottomDelta="
                + "\(fmt(r.maxY - fragBottom))"
                + " aff="
                + "\(tv.selectionAffinity == .backward ? "b" : "f")"
                + " marked="
                + "\(tv.markedTextRange == nil ? 0 : 1)")
            flush()
        }
        step(0.9) {
            self.ed.wantsInitialFocus = false
            self.ed.blocks = [
                self.para("cf-a", "第一行文本"),
                self.para("cf-empty", ""),
                self.para("cf-b", "下行对照乙"),
            ]
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
            UIApplication.shared.sendAction(
                #selector(UIResponder.resignFirstResponder),
                to: nil, from: nil, for: nil)
        }
        step(1.5) {
            guard let tv = self.ed.tvForBlock("cf-empty")
            else {
                self.log("caretfeel target tv=nil")
                return
            }
            // 空段行片段窗位：段帧中心真点。
            let rc = tv.delegate as? RunCoordinator
            let f = rc?.segmentFrames["cf-empty"]
                ?? CGRect(x: 20, y: 40, width: 60,
                          height: 20)
            let win = tv.convert(f, to: nil)
            self.log("caretfeel target"
                + " x=\(Int(win.minX + 30))"
                + " y=\(Int(win.midY))"
                + " seg=\(self.fmt(win.minX)),"
                + "\(self.fmt(win.minY)),"
                + "\(self.fmt(win.width))x"
                + "\(self.fmt(win.height))")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        // workflow idb 真点窗口后量点按态。
        step(25) { caretLog("tap") }
        step(0.9) {
            if let tv = self.ed.tvForBlock(
                self.ed.focusBlockId ?? "cf-empty") {
                tv.setMarkedText(
                    "ming",
                    selectedRange: NSRange(
                        location: 4, length: 0))
            }
        }
        step(0.9) { caretLog("composing") }
        step(0.9) {
            if let b = self.ed.blocks.first(
                where: { $0.id == "cf-empty" }) {
                self.type("明", into: b)
            }
        }
        step(0.9) { caretLog("typed") }
        step(0.9) {
            if let b = self.ed.blocks.first(
                where: { $0.id == "cf-empty" }) {
                self.type("\n", into: b)
            }
        }
        step(0.9) {
            caretLog("enter")
            self.snap("caretfeel", "final")
        }
    }

}

extension AuditMdRunner {
    /// 首行引用真序列（2026-12-13 真机）：空段
    /// /选引用落骨架→骨架内打字→/开菜单（不
    /// 卡死、步骤续行即证）→选标题同行混排，
    /// 断言双原子并存且骨架前缀零残留。
    func planFirstLineQuote() {
        // 全块型骨架升格矩阵（用户扩围：块开头
        // 都混不了）：逐型空段 / 落骨架→骨架内
        // 打字→/ 开菜单→异型同行，断言双原子。
        let hosts: [(String, String)] = [
            ("quote", "quote"), ("callout", "callout"),
            ("heading1", "heading"),
            ("heading2", "heading"),
            ("heading3", "heading"), ("todo", "todo"),
            ("bulletList", "bulleted-list"),
            ("numberList", "numbered-list"),
            ("codeBlock", "codeBlock"),
            ("divider", "divider"),
        ]
        for (act, hostType) in hosts {
            let second = hostType == "heading"
                ? "quote" : "heading1"
            let secondType = hostType == "heading"
                ? "quote" : "heading"
            step(0.9) { self.reset() }
            step(1.2) {
                let b = self.target()
                _ = self.ed.tvForBlock(b.id)?
                    .becomeFirstResponder()
                self.type("/", into: b)
                self.ed.applySlash(act)
                self.slashSeqLog(
                    "firstline \(act) skeleton")
            }
            step(0.9) {
                let b = self.target()
                if act == "divider" {
                    self.ed.beginMdEdit(b)
                }
                self.type("甲", into: b)
                self.slashSeqLog(
                    "firstline \(act) typed")
            }
            step(0.9) {
                let b = self.target()
                self.type("/", into: b)
                self.log("firstline \(act) menu open="
                    + (self.ed.slashBlockId ?? "nil"))
            }
            step(0.9) {
                self.ed.applySlash(second)
                self.slashSeqLog(
                    "firstline \(act) promoted")
            }
            step(0.9) {
                let b = self.target()
                self.type("乙", into: b)
                let atoms = b.runs.compactMap {
                    ($0["_atom"] as? [String: Any])
                        .flatMap { BlockKind
                            .canonicalAtomType($0) }
                }
                let pass = atoms
                    == [hostType, secondType]
                self.log("firstline \(act) "
                    + (pass ? "PASS" : "FAIL")
                    + " atoms="
                    + atoms.joined(separator: ",")
                    + " text=[\(b.text)]")
                self.snap("firstline-\(act)", "final")
            }
        }
    }
}
extension AuditMdRunner { // 已有笔记真机形态：混排段+引用/代码骨架+普通段逐段真 tap，末段段首斜杠断言。
    func planExistingBlock() {
        func dump() { let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]; try? lines.joined(separator: "\n").write(to: d.appendingPathComponent("audit-md-\(scene).txt"), atomically: true, encoding: .utf8) }
        step(0.9) { self.ed.wantsInitialFocus = false
            self.ed.blocks = [BlockState(node: ["id": "ex-mix", "type": "paragraph", "children": [
                ["id": "ex-c", "type": "callout", "calloutType": "info", "children": [["text": "注意"]]],
                ["id": "ex-q", "type": "quote", "children": [["text": "引用"]]],
                ["id": "ex-k", "type": "codeBlock", "children": [["text": "The"]]]]]),
                self.para("ex-quote", "> 引用甲乙丙"), self.para("ex-code", "```\ncode甲\n```"),
                self.para("ex-plain", "普通文本段落甲"), self.para("ex-plain2", "普通文本段落乙")]; self.ed.editingBlockId = nil; self.ed.focusBlockId = nil; UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
        step(1.5) { for bid in ["ex-mix", "ex-quote", "ex-code", "ex-plain"] {
                guard let tv = self.ed.tvForBlock(bid), let rc = tv.delegate as? RunCoordinator,
                      let f = rc.segmentFrames[bid] else {
                    if let mtv = self.ed.tvForBlock("ex-mix"), let mrc = mtv.delegate as? RunCoordinator, let mf = mrc.segmentFrames["ex-mix"] {
                        let w = mtv.convert(mf, to: nil); let dy: CGFloat = bid == "ex-quote" ? 54 : 104
                        self.log("existing target \(bid) x=60 y=\(Int(w.midY + dy))") }
                    continue }
                let w = tv.convert(f, to: nil); self.log("existing target \(bid) x=\(Int(w.minX + 40)) y=\(Int(w.midY))") }
            self.snap("existing", "before"); dump() }
        var plain2Sent = false; for _ in 0..<120 { step(1) { if let st = self.ed.atomEdit {
                self.log("existing opened \(st.type):\(st.atomId)"); self.ed.atomEdit = nil }
            self.log("existing poll edit=\(self.ed.editingBlockId ?? "nil") focus=\(self.ed.focusBlockId ?? "nil")")
            if !plain2Sent, self.ed.editingBlockId == "ex-code", let tv = self.ed.tvForBlock("ex-plain"),
               let rc = tv.delegate as? RunCoordinator, let f = rc.segmentFrames["ex-plain"] {
                plain2Sent = true; let w = tv.convert(f, to: nil)
                self.log("existing target ex-plain2 x=\(Int(w.minX + 40)) y=\(Int(w.midY))") }
            dump() } }; step(0.3) { if let e = self.ed.editingBlockId { self.ed.endEditingToPreview(e) }; UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
        step(0.9) { self.ed.blocks = [self.para("ex-quote", "> 引用甲乙丙"), self.para("ex-plain", "普通文本段落甲")]; self.ed.editingBlockId = nil; self.ed.focusBlockId = nil }
        stepWait(5, { self.ed.editingBlockId == nil }) { _ in
            if let b = self.ed.blocks.first(where: { $0.id == "ex-quote" }) { self.ed.beginMdEdit(b); self.ed.focusCaretEnd = false; self.ed.pendingCaretOffset = 2 } }
        stepWait(15, { self.ed.editingBlockId == "ex-quote" && self.ed.tvForBlock("ex-quote") != nil }) { ok in
            guard ok, let b = self.ed.blocks.first(where: { $0.id == "ex-quote" }),
                  let tv = self.ed.tvForBlock(b.id) else { self.log("existing mix FAIL wait-edit"); dump(); return }
            _ = tv.becomeFirstResponder()
            if let pos = tv.position(from: tv.beginningOfDocument, offset: 2) { tv.selectedTextRange = tv.textRange(from: pos, to: pos) }; self.type("/", into: b) }
        stepWait(10, { self.ed.slashBlockId == "ex-quote" }) { ok in
            guard let b = self.ed.blocks.first(where: { $0.id == "ex-quote" }) else { return }
            self.log("existing mix menu open=\(self.ed.slashBlockId ?? "nil") text=[\(b.text)]")
            guard ok else { self.log("existing mix FAIL wait-menu"); dump(); return }; self.ed.applySlash("heading1")
            let atoms = b.runs.compactMap { ($0["_atom"] as? [String: Any]).flatMap { BlockKind.canonicalAtomType($0) } }
            // 正文首落点（偏移 2 = "> " 后）新原子
            // 居宿主前（线X项2，与 linex-a
            // lxBehaviorHeadInsert 同口径）；旧期望
            // [quote,heading] 为项2前 tokAt==0 二
            // 分残留。text 恒占位符，正文保真认引
            // 用原子 plain 文。
            let quoteBody = b.runs.compactMap { $0["_atom"] as? [String: Any] }
                .first(where: { BlockKind.canonicalAtomType($0) == "quote" })
                .map { BlockState.atomPlainText($0) } ?? ""
            let mixPass = atoms == ["heading", "quote"] && quoteBody == "引用甲乙丙"
            self.log("existing mix \(mixPass ? "PASS" : "FAIL") atoms=\(atoms.joined(separator: ",")) body=[\(quoteBody)] text=[\(b.text)]"); self.log("DONE"); dump(); self.snap("existing", "after") }
    }
}
#endif

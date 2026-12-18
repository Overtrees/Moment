// 体检/首行量测场景（audit-plain + first-line-enter，
// 2026-12-11 合流拆分：MomentSimScenes 超 1000 行
// 上限，按作用拆出）。仅 sim 构建定义
// MOMENT_SIM_SCREENSHOTS 时编入，生产包零残留
// （build-app2 不登记本文件，与 MomentSimScenes
// 同口径）。
import Foundation
import SwiftUI
import UIKit

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    /// 分面1体检场景（audit/editor-ios-plain，
    /// harness only）：后续行光标高/行距步长/空段
    /// 方向键行判定/后续行回车拆分+退格合并/MD
    /// 回车路由表/选中态工具栏。合成 insertText
    /// 走 shouldChange 真分发，不冒充真触摸/真键。
    func openAuditPlainScene() {
        let texts = ["后续行对照甲行文字", "",
                     "后续行对照乙行文字",
                     "AUDIT 待量测"]
        let blocks = texts.enumerated().map { i, t in
            BlockState(node: [
                "id": "sim-audit-\(i)",
                "type": "paragraph",
                "children": [["text": t]],
            ])
        }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-audit", title: "audit-plain",
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        ed.wantsInitialFocus = true
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        var lines: [String] = []
        func fmt(_ v: CGFloat) -> String {
            String(format: "%.1f", Double(v))
        }
        func caret(_ tv: UITextView, _ off: Int)
            -> CGRect {
            guard let pos = tv.position(
                from: tv.beginningOfDocument,
                offset: off) else { return .zero }
            return tv.convert(
                tv.caretRect(for: pos), to: nil)
        }
        func after(_ t: Double,
                   _ body: @escaping () -> Void) {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + t, execute: body)
        }
        // 委托链真发（insertText 绕 shouldChange，
        // 245c 前科）：shouldChange 分发→原生替换
        // →didChange，与 code-chain type 同式。
        func type(_ tv: UITextView, _ str: String) {
            guard let del = tv.delegate else { return }
            let range = tv.selectedRange
            guard del.textView?(
                tv, shouldChangeTextIn: range,
                replacementText: str) ?? true
            else { return }
            if let sel = tv.selectedTextRange {
                tv.replace(sel, withText: str)
            }
            del.textViewDidChange?(tv)
        }
        after(2.5) {
            guard let tv = ed.tvForBlock(blocks[0].id),
                  let rc = tv.delegate
                    as? RunCoordinator else {
                lines.append("notv"); return
            }
            _ = tv.becomeFirstResponder()
            let segs = rc.runMap.segments
            lines.append("segs=" + segs.map {
                "\($0.range.location)+\($0.range.length)"
            }.joined(separator: ","))
            for (i, b) in blocks.prefix(3).enumerated() {
                let f = rc.segmentFrames[b.id] ?? .zero
                lines.append("seg\(i)Y=\(fmt(f.minY))"
                    + "H=\(fmt(f.height))")
            }
            // 非空段末光标 vs 空段光标（原生高对账）。
            if let s2 = rc.runMap.segment(
                forBlockId: blocks[2].id) {
                let end = s2.range.location
                    + s2.range.length
                tv.selectedRange = NSRange(
                    location: end, length: 0)
                let r = caret(tv, end)
                lines.append("caretFullH=\(fmt(r.height))"
                    + "Y=\(fmt(r.minY))")
            }
            if let s1 = rc.runMap.segment(
                forBlockId: blocks[1].id) {
                let off = s1.range.location
                tv.selectedRange = NSRange(
                    location: off, length: 0)
                let r = caret(tv, off)
                lines.append("caretEmptyH=\(fmt(r.height))"
                    + "Y=\(fmt(r.minY))")
                // runEdgeArrow 同式行判定复刻量测：
                // caretWin.minY 落 lineBoxes 哪一行。
                let boxes = ed.lineBoxes(tv)
                var li = boxes.count - 1
                for (i, l) in boxes.enumerated()
                where r.minY >= l.rect.minY - 1
                    && r.minY < l.rect.maxY + 1 {
                    li = i; break
                }
                lines.append("lines=" + boxes.map {
                    "\(fmt($0.rect.minY))-\(fmt($0.rect.maxY))"
                }.joined(separator: ",")
                    + " emptyLi=\(li)/\(boxes.count)")
            }
            // MD 回车路由表（模型单点直调）。
            func route(_ t: String, _ line: String)
                -> String {
                let b = BlockState(node: [
                    "id": "sim-audit-md",
                    "type": "paragraph",
                    "children": [["text": t]],
                ])
                switch ed.mdEnterRoute(
                    for: b, caretLine: line,
                    via: "audit") {
                case .commit: return "commit"
                case .newline: return "newline"
                case .nextItem(let p):
                    return "next[\(p)]"
                case .dropItem: return "drop"
                case .tableRow: return "table"
                }
            }
            lines.append("todo=" + route(
                "- [ ] 买菜", "- [ ] 买菜"))
            lines.append("todoEmpty=" + route(
                "- [ ] ", "- [ ] "))
            lines.append("nest=" + route(
                "- 甲\n  - [x] 乙", "  - [x] 乙"))
            lines.append("star=" + route(
                "* 甲\n* 乙", "* 乙"))
            lines.append("ord=" + route(
                "1. 甲\n2. 乙", "2. 乙"))
            lines.append("code=" + route(
                "```\nlet a=1\n```", "let a=1"))
            lines.append("codeEmpty=" + route(
                "```\n\n```", ""))
            lines.append("formula=" + route(
                "$$\nx=1\n$$", "x=1"))
            lines.append("quote=" + route(
                "> 引用行", "> 引用行"))
            after(0.8) {
                // 后续行（乙行段末）回车拆分+新行输入。
                guard let tv2 = ed.tvForBlock(
                    blocks[2].id),
                      let rc2 = tv2.delegate
                        as? RunCoordinator,
                      let s2 = rc2.runMap.segment(
                        forBlockId: blocks[2].id)
                else { return }
                _ = tv2.becomeFirstResponder()
                tv2.selectedRange = NSRange(
                    location: s2.range.location
                        + s2.range.length, length: 0)
                let before = ed.blocks.count
                type(tv2, "\n")
                lines.append("enterBlocks="
                    + "\(before)->\(ed.blocks.count)"
                    + " edit=\(ed.editingBlockId ?? "nil")")
                after(0.8) {
                    type(tv2, "新行文字")
                    after(0.8) {
                        let textsNow = ed.blocks.map {
                            $0.text
                        }.joined(separator: "|")
                        lines.append("afterType="
                            + textsNow)
                        // 新行段首退格合并回乙行。
                        if let nb = ed.blocks.first(
                            where: {
                                $0.text == "新行文字"
                            }),
                           let rc3 = tv2.delegate
                            as? RunCoordinator,
                           let sn = rc3.runMap.segment(
                            forBlockId: nb.id) {
                            tv2.selectedRange = NSRange(
                                location: sn.range
                                    .location, length: 0)
                            // 段首退格委托链形态：
                            // (loc-1,1) 分隔符删除。
                            if let del = tv2.delegate {
                                _ = del.textView?(
                                    tv2,
                                    shouldChangeTextIn:
                                        NSRange(
                                            location: sn
                                                .range
                                                .location
                                                - 1,
                                            length: 1),
                                    replacementText: "")
                            }
                        }
                        after(0.8) {
                            lines.append("afterMerge="
                                + ed.blocks.map {
                                    $0.text
                                }.joined(separator: "|")
                                + " n=\(ed.blocks.count)")
                            // 选中态：甲行整选刷选区回调，
                            // 工具栏居中显 4 截图判读。
                            if let rc4 = tv2.delegate
                                as? RunCoordinator,
                               let s0 = rc4.runMap
                                .segment(
                                    forBlockId:
                                        blocks[0].id) {
                                tv2.selectedRange =
                                    s0.range
                                rc4.textViewDidChangeSelection(tv2)
                            }
                            lines.append("selRange="
                                + "\(ed.liveSelHasRange)"
                                + " delta="
                                + "\(tv2.textStorage.length)")
                            if let rc5 = tv2.delegate
                                as? RunCoordinator {
                                rc5.textViewDidChangeSelection(tv2)
                            }
                            lines.append("selRange2="
                                + "\(ed.liveSelHasRange)")
                            let st = lines.joined(
                                separator: " / ")
                            DiagLog.shared.log(.info,
                                "SIM audit-plain " + st)
                            if let last = ed.blocks
                                .last {
                                last.text = st
                                last.runs = [[
                                    "text": st]]
                                last.node = [
                                    "id": last.id,
                                    "type": "paragraph",
                                    "children": [[
                                        "text": st]],
                                ]
                                last.nodeVersion += 1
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
    /// 首行回车场景（fix_ios_first_line_enter_
    /// jitter）：新建空篇初始落焦，首行输入→回车
    /// →二行输入→回车，逐拍量测首段帧 y/高、tv
    /// 帧高、tv contentOffset、pressingId，记
    /// Diag 并写末行供截图判读。合成 insertText
    /// 走 shouldChange 分发真路径，不冒充真触摸。
    func openFirstLineEnterScene() {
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

    // ── 测量补图五景（2026-12-11，P2/公式/Q
    // 截图量测终判）：量测写 Documents/
    // audit-md-<scene>.txt（workflow audit 通道
    // 取回），DONE 收口；合成点按不冒充真触摸。
    func measureWrite(_ scene: String,
                      _ lines: [String]) {
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? lines.joined(separator: "\n").write(
            to: dir.appendingPathComponent(
                "audit-md-\(scene).txt"),
            atomically: true, encoding: .utf8)
    }
    func measureRGB(_ c: UIColor?) -> String {
        guard let c else { return "nil" }
        let r = c.resolvedColor(with:
            UITraitCollection(
                userInterfaceStyle: .light))
        var R: CGFloat = 0, G: CGFloat = 0
        var B: CGFloat = 0, A: CGFloat = 0
        r.getRed(&R, green: &G, blue: &B, alpha: &A)
        let a = String(format: "%.2f", Double(A))
        return "(\(Int(R * 255)),\(Int(G * 255)),"
            + "\(Int(B * 255)),a\(a))"
    }
    func measureLum(_ img: UIImage) -> String {
        let s = CGSize(width: 16, height: 16)
        let r = UIGraphicsImageRenderer(size: s)
        let small = r.image { _ in
            img.draw(in: CGRect(origin: .zero,
                                size: s))
        }
        guard let cg = small.cgImage else {
            return "lum=?"
        }
        var px = [UInt8](repeating: 0,
                         count: 16 * 16 * 4)
        let ctx = CGContext(
            data: &px, width: 16, height: 16,
            bitsPerComponent: 8, bytesPerRow: 64,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo
                .premultipliedLast.rawValue)
        ctx?.draw(cg, in: CGRect(x: 0, y: 0,
                                 width: 16, height: 16))
        var sum = 0.0, n = 0
        for i in stride(from: 0, to: px.count,
                        by: 4) where px[i + 3] > 200 {
            sum += (Double(px[i]) + Double(px[i + 1])
                + Double(px[i + 2])) / 3
            n += 1
        }
        return n > 0
            ? "lum=\(Int(sum / Double(n))) n=\(n)"
            : "lum=none"
    }
    func measurePeek(_ tex: String, dark: Bool)
        -> MathImageStore.Entry? {
        MathImageStore.shared.peek(
            tex: tex, fontSize: 16,
            display: true, dark: dark)
    }
    func measureBlocks(_ scene: String,
                       _ texts: [String])
        -> (EditorModel, [BlockState]) {
        let blocks = texts.enumerated().map { i, t in
            BlockState(node: [
                "id": "sim-\(scene)-\(i)",
                "type": "paragraph",
                "children": [["text": t]],
            ])
        }
        let item = MemoItem(
            id: "sim-\(scene)", title: scene,
            pinned: false, createdAt: Clock.isoNow(),
            updatedAt: Clock.isoNow(), blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        return (ed, blocks)
    }

    /// 景1 真键盘四角：普通段落焦升键盘（教程
    /// sheet 由 workflow 预置 defaults 消），
    /// 量测键盘帧+祖先链逐层底色+窗口清单写回，
    /// 截图供四角像素采样 vs 页底 (218,227,240)。
    func openMeasureKbScene() {
        let (ed, blocks) = measureBlocks(
            "measure-kb", [
                "## SIM measure-kb 真键盘四角",
                "普通文本段落，点按落焦升起真键盘，"
                + "键盘玻璃圆角外四角应露页底色。",
                "对照段二：祖先链底色同认 T.bgUI。",
            ])
        ed.wantsInitialFocus = true
        var lines: [String] = []
        var kbFrame = "kb=nil"
        let obs = NotificationCenter.default
            .addObserver(
                forName: UIResponder
                    .keyboardDidChangeFrameNotification,
                object: nil, queue: .main) { n in
                if let v = n.userInfo?[UIResponder
                    .keyboardFrameEndUserInfoKey]
                    as? NSValue {
                    let f = v.cgRectValue
                    kbFrame = "kb x=\(Int(f.minX)) "
                        + "y=\(Int(f.minY)) "
                        + "w=\(Int(f.width)) "
                        + "h=\(Int(f.height))"
                }
            }
        func arm(_ left: Int) {
            guard left > 0 else { return }
            if let tv = ed.tvForBlock(blocks[1].id),
               !tv.isFirstResponder {
                _ = tv.becomeFirstResponder()
            }
            // 教程 sheet 若在 app 窗口内呈现，
            // 找 Continue/继续钮直发（日志记账）。
            func hunt(_ v: UIView) {
                if let b = v as? UIButton {
                    let t = b.title(for: .normal) ?? ""
                    if t.contains("Continue")
                        || t.contains("继续") {
                        lines.append(
                            "tutorial-btn=\(t) tapped")
                        b.sendActions(
                            for: .touchUpInside)
                    }
                }
                v.subviews.forEach(hunt)
            }
            UIApplication.shared.windows
                .forEach(hunt)
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.6) {
                arm(left - 1)
            }
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.5) { arm(8) }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 7) {
            NotificationCenter.default
                .removeObserver(obs)
            lines.append(kbFrame)
            let tv = ed.tvForBlock(blocks[1].id)
            lines.append("firstResponder="
                + "\(tv?.isFirstResponder == true ? 1 : 0)"
                + " editing="
                + (ed.editingBlockId ?? "nil"))
            for w in UIApplication.shared.windows {
                lines.append("win "
                    + "\(type(of: w)) "
                    + "\(Int(w.bounds.width))x"
                    + "\(Int(w.bounds.height)) bg="
                    + measureRGB(w.backgroundColor))
            }
            var v: UIView? = tv
            var depth = 0
            while let cur = v, depth < 14 {
                lines.append("anc\(depth) "
                    + "\(type(of: cur)) bg="
                    + measureRGB(cur.backgroundColor))
                v = cur.superview
                depth += 1
            }
            lines.append("pageRGB=(218,227,240)")
            lines.append("DONE")
            measureWrite("measure-kb", lines)
        }
    }

    /// 景2/3 公式浅/深：预览态块公式+行内公式，
    /// 深景落定后切 override 深色，轮询 peek
    /// 明暗键 ready 时序+成图亮度写回。
    func openMeasureFormulaScene(_ scene: String) {
        let dark = scene == "measure-formula-dark"
        let tex = dark
            ? "\\sum_{k=1}^{n} k^2 = "
              + "\\frac{n(n+1)(2n+1)}{6}"
            : "\\int_0^1 x^2 dx = \\frac{1}{3}"
        let (_, blocks) = measureBlocks(scene, [
            "## SIM \(scene) 待量测",
            "$$\n\(tex)\n$$",
            "由 $E = mc^2 + 320$ 可得行内公式"
            + "与正文同行呈现。",
            "> 引文对照行，浅深切换同拍。",
        ])
        var lines: [String] = []
        let t0 = Date()
        func ms(_ d: Date) -> Int {
            Int(d.timeIntervalSince(t0) * 1000)
        }
        func pollLight(_ left: Int) {
            switch measurePeek(tex, dark: false) {
            case .ready(let img, _):
                lines.append("light readyMs=\(ms(Date()))"
                    + " \(measureLum(img)) "
                    + "size=\(Int(img.size.width))x"
                    + "\(Int(img.size.height))")
                if dark { switchDark() }
                else { finish() }
            case .failed:
                lines.append("light FAILED")
                finish()
            default:
                if left > 0 {
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.1) {
                        pollLight(left - 1)
                    }
                } else {
                    lines.append("light TIMEOUT")
                    if dark { switchDark() }
                    else { finish() }
                }
            }
        }
        func switchDark() {
            let ts = Date()
            let win = UIApplication.shared.windows
                .first(where: { $0.isKeyWindow })
                ?? UIApplication.shared.windows.first
            win?.overrideUserInterfaceStyle = .dark
            lines.append("switchDark atMs=\(ms(ts))")
            func pollDark(_ left: Int) {
                switch measurePeek(tex, dark: true) {
                case .ready(let img, _):
                    lines.append("dark readyMs="
                        + "\(ms(Date())) switchToReadyMs="
                        + "\(Int(Date().timeIntervalSince(ts) * 1000))"
                        + " \(measureLum(img))")
                    finish()
                case .failed:
                    lines.append("dark FAILED")
                    finish()
                default:
                    if left > 0 {
                        DispatchQueue.main.asyncAfter(
                            deadline: .now() + 0.05) {
                            pollDark(left - 1)
                        }
                    } else {
                        lines.append("dark TIMEOUT")
                        finish()
                    }
                }
            }
            pollDark(160)
        }
        func finish() {
            blocks[0].text = "## SIM \(scene) "
                + lines.joined(separator: " / ")
            blocks[0].nodeVersion += 1
            lines.append("DONE")
            measureWrite(scene, lines)
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1) { pollLight(100) }
    }

    /// 景4 公式 pending 时序：编辑态提交公式，
    /// 提交即 markReady 截图（pending 窗），
    /// 轮询 peek 记 pending 持续与预取记行。
    func openMeasurePendingScene() {
        let tex = "\\prod_{i=1}^{m} (1 + x_i)^{i}"
        let (ed, blocks) = measureBlocks(
            "measure-formula-pending", [
                "## SIM measure-formula-pending",
                "$$\n\(tex)\n$$",
                "提交后 pending 不上面，面随图同拍。",
            ])
        var lines: [String] = []
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.5) {
            ed.beginMdEdit(blocks[1])
            if let tv = ed.tvForBlock(blocks[1].id) {
                _ = tv.becomeFirstResponder()
            }
            lines.append("editingBefore="
                + (ed.editingBlockId ?? "nil"))
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1.5) {
                let t0 = Date()
                ed.commitMdEdit(blocks[1])
                SimScene.markReady(
                    "measure-formula-pending",
                    after: 0.05)
                lines.append("branchAfterCommit="
                    + ed.mdBranch(for: blocks[1]))
                func poll(_ left: Int) {
                    let el = Int(Date()
                        .timeIntervalSince(t0) * 1000)
                    switch measurePeek(tex, dark: false) {
                    case .ready(let img, _):
                        lines.append("readyMs=\(el) "
                            + measureLum(img))
                        done()
                    case .failed:
                        lines.append("FAILED ms=\(el)")
                        done()
                    default:
                        if left > 0 {
                            DispatchQueue.main
                                .asyncAfter(
                                    deadline: .now()
                                        + 0.05) {
                                    poll(left - 1)
                                }
                        } else {
                            lines.append(
                                "TIMEOUT ms=\(el)")
                            done()
                        }
                    }
                }
                func done() {
                    let pre = DiagLog.shared.today
                        .contains {
                            $0.text.contains(
                                "EDIT md math prefetch")
                        }
                    lines.append("prefetchDiag="
                        + "\(pre ? 1 : 0)")
                    lines.append("DONE")
                    measureWrite(
                        "measure-formula-pending",
                        lines)
                }
                poll(160)
            }
        }
    }

    /// 景5 Q 普通文本点按进编辑（混排）：未聚焦
    /// 态向普通段发点按落焦处理（合成识别器，
    /// 不冒充真触摸仲裁），记落焦/选区/拾起
    /// 不误触发，截图判编辑态与混排预览。
    func openMeasurePlainTapScene() {
        let (ed, blocks) = measureBlocks(
            "measure-plain-tap", [
                "## SIM measure-plain-tap 混排",
                "普通文本段落点按即进编辑，不必长按，"
                + "光标应落在点按位置附近继续输入。",
                "参数 `宽 466 · 高 678` 由 "
                + "$E = mc^2$ 可得，原子同行混排。",
                "> 引文块对照，点按普通段不扰预览。",
                "尾段普通文本对照行。",
            ])
        var lines: [String] = []
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 3) {
            lines.append("before editing="
                + (ed.editingBlockId ?? "nil"))
            guard let tv = ed.tvForBlock(blocks[1].id)
            else {
                lines.append("tv=nil")
                lines.append("DONE")
                measureWrite("measure-plain-tap", lines)
                return
            }
            lines.append("before firstResponder="
                + "\(tv.isFirstResponder ? 1 : 0) "
                + "tv=\(Int(tv.bounds.width))x"
                + "\(Int(tv.bounds.height))")
            let g = SimTapGesture()
            g.pt = CGPoint(
                x: tv.bounds.width * 0.55, y: 14)
            tv.perform(
                Selector(("handleEditTap:")), with: g)
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1.5) {
                let sel = tv.selectedRange
                let tapDiag = DiagLog.shared.today
                    .filter {
                        $0.text.contains(
                            "EDIT gesture=tap")
                    }.last?.text ?? "none"
                lines.append("after firstResponder="
                    + "\(tv.isFirstResponder ? 1 : 0) "
                    + "sel=\(sel.location)+\(sel.length) "
                    + "editing="
                    + (ed.editingBlockId ?? "nil")
                    + " branch="
                    + ed.mdBranch(for: blocks[1])
                    + " pressing="
                    + (ed.pressingId ?? "nil")
                    + " dragging="
                    + (ed.draggingId ?? "nil"))
                lines.append("atomBranch="
                    + ed.mdBranch(for: blocks[2])
                    + " quoteBranch="
                    + ed.mdBranch(for: blocks[3]))
                lines.append("diag \(tapDiag)")
                lines.append("DONE")
                measureWrite("measure-plain-tap", lines)
            }
        }
    }
}

/// 合成点按识别器（量测景专用）：location 回
/// 预置点位，驱动 handleEditTap 真处理链。
final class SimTapGesture: UITapGestureRecognizer {
    var pt: CGPoint = .zero
    override func location(in view: UIView?)
        -> CGPoint { pt }
}

extension SimScene {
    /// 场景落定信号（2026-12-11 模拟器加速）：
    /// workflow 条件等待本文件（场景名+落定时刻）
    /// 代替每景固定 sleep——固定等待既慢又曾截图
    /// 时场景未落定（搜索首景时序前科）。settle 为
    /// 导航派发后该景内部异步链的落定时长。
    static func markReady(_ scene: String,
                          after settle: Double) {
        DispatchQueue.main.asyncAfter(
            deadline: .now() + settle) {
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            let stamp = "\(scene) "
                + "\(Int(Date().timeIntervalSince1970))"
            try? stamp.write(
                to: dir.appendingPathComponent(
                    "sim-ready.txt"),
                atomically: true, encoding: .utf8)
            DiagLog.shared.log(
                .info, "SIM ready \(stamp)")
        }
    }

    static func settleSeconds(_ scene: String)
        -> Double {
        switch scene {
        case "home-search", "home-search-hit",
             "home-search-empty":
            return 7
        case "scroll-short", "scroll-long",
             "statusbar-flip", "subpage-settings",
             "recycle":
            return 5
        case "audit-mid4", "home-search-kb", "imgtext-sheet-kb", "imgtext-sheet-kb-dark", "kb-paint-appearance", "glass-subtitle-dark", "glass-subtitle-light", "dino-dark-line12", "dino-light-line22", "dino-light-white4", "kb-corner2-search", "kb-corner2-weather", "kb-corner2-search-off", "kb-corner2-weather-off", "kb-corner2-search-dark", "kb-corner2-weather-dark", "kb-corner2-search-winred", "kb-corner2-search-rootred", "kb-corner2-search-conred", "kb-corner2-search-transred", "kb-corner2-search-rootred2", "kb-corner2-weather-conred", "kb-corner2-weather-transred", "kb-corner2-weather-rootred2", "kb-corner2-weather-winred", "kb-corner2-search-clearhost", "kb-corner2-weather-clearhost", "kb-corner2-search-clearhost-dark", "kb-corner2-weather-clearhost-dark", "kb-corner2-search-clearhost2", "kb-corner2-weather-clearhost2", "kb-corner2-search-reprbg", "kb-corner2-weather-reprbg", "kb-corner2-search-reprbg-dark", "kb-corner2-weather-reprbg-dark", "kb-corner2-search-drawbg", "kb-corner2-weather-drawbg", "kb-corner2-search-drawbg-dark", "kb-corner2-weather-drawbg-dark", "kb-corner2-search-bgonly", "kb-corner2-weather-bgonly", "kb-corner2-editor", "kb-corner2-editor-off", "kb-corner2-search-xhost":
            return 10
        case "launch-underlay":
            return 6
        case "launch-underlay-top":
            return 10
        case "first-line-enter", "audit-plain",
             "audit-md-mix", "audit-md-lift":
            return 6
        case "measure-kb":
            return 9
        case "measure-formula-light":
            return 8
        case "measure-formula-dark":
            return 12
        case "measure-formula-pending":
            return 25
        case "measure-plain-tap":
            return 7
        case "next-attach", "next-picker":
            return 12
        case "next-caret":
            return 22
        case "next-search-kb":
            return 11
        default:
            return 2
        }
    }
}

extension ListView {
    /// 滚动场景（fix_ios_scroll_jank_press_state）：短篇 6 块/长篇 48 块，未编辑态
    /// 程序化滚动至中段后截图——判读无点按充能椭圆、无缩放漂移、pressing/dragging
    /// 恒 nil（Diag 记行）。合成滚动不冒充真
    /// 手势仲裁，真机终判归用户。
    func openScrollScene(long: Bool) {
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
}
extension AuditMdRunner {
    /// 阶段快照写 Documents/slash-<act>-<stage>.png。
    func snap(_ act: String, _ stage: String) {
        guard let win = UIApplication.shared.windows
            .first(where: { $0.isKeyWindow })
            ?? UIApplication.shared.windows.first
        else { log("\(act) snap \(stage) nowin"); return }
        let fmtImg = UIGraphicsImageRendererFormat()
        fmtImg.scale = 2
        let img = UIGraphicsImageRenderer(
            bounds: win.bounds, format: fmtImg).image {
            _ in win.drawHierarchy(
                in: win.bounds, afterScreenUpdates: true)
        }
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        let name = "slash-\(act)-\(stage).png"
        if let png = img.pngData() {
            try? png.write(
                to: dir.appendingPathComponent(name))
            log("\(act) snap \(stage) bytes=\(png.count)")
        } else {
            log("\(act) snap \(stage) pngfail")
        }
    }
    // 已有骨架段混排（2026-12-13 真机）：存量
    // 引用/代码骨架段点进编辑、段首/段内斜杠
    // 异型同行，断言双原子（新建矩阵不覆盖）。
    func planExistingMix() {
        for (bid, off, act, want) in [("em-quote", 0, "heading1", ["heading", "quote"]),
                                      ("em-code", 0, "quote", ["quote", "codeBlock"])] {
            step(0.9) { self.ed.wantsInitialFocus = false
                self.ed.blocks = [self.para("em-quote", "> 引用甲乙丙"),
                    self.para("em-code", "```\ncode甲\n```"), self.para("em-plain", "普通文本段落甲")]
                self.ed.editingBlockId = nil; self.ed.focusBlockId = nil
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
            step(0.3) { if let e = self.ed.editingBlockId { self.ed.endEditingToPreview(e) }
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
            stepWait(5, { self.ed.editingBlockId == nil }) { _ in
                guard let b = self.ed.blocks.first(where: { $0.id == bid }) else { return }
                self.ed.beginMdEdit(b); self.ed.focusCaretEnd = false; self.ed.pendingCaretOffset = off }
            // 条件等待编辑落定（editing 转移+tv 挂载），
            // 不再固定延时猜时序。
            stepWait(15, { self.ed.editingBlockId == bid && self.ed.tvForBlock(bid) != nil }) { ok in
                guard ok, let b = self.ed.blocks.first(where: { $0.id == bid }),
                      let tv = self.ed.tvForBlock(b.id) else {
                    self.log("existingmix \(bid) FAIL wait-edit timeout edit=\(self.ed.editingBlockId ?? "nil")")
                    return }
                _ = tv.becomeFirstResponder()
                let base = tv.runCoordinator?.runMap.segment(forBlockId: bid)?.range.location ?? 0
                if let pos = tv.position(from: tv.beginningOfDocument, offset: base + off) {
                    tv.selectedTextRange = tv.textRange(from: pos, to: pos)
                    let cr = tv.caretRect(for: pos)
                    self.log("existingmix \(bid) caret x=\(self.fmt(cr.minX)) y=\(self.fmt(cr.minY)) h=\(self.fmt(cr.height)) gapH=4.0") }
                self.snap("existingmix-\(bid)", "caret")
                self.type("/", into: b) }
            stepWait(10, { self.ed.slashBlockId == bid }) { ok in
                guard let b = self.ed.blocks.first(where: { $0.id == bid }) else { return }
                self.log("existingmix \(bid) menu=\(self.ed.slashBlockId ?? "nil") text=[\(b.text)]")
                guard ok else {
                    self.log("existingmix \(bid) FAIL wait-menu timeout")
                    self.snap("existingmix-\(bid)", "final"); return }
                self.ed.applySlash(act)
                let atoms = b.runs.compactMap { ($0["_atom"] as? [String: Any]).flatMap { BlockKind.canonicalAtomType($0) } }
                self.log("existingmix \(bid) \(atoms == want ? "PASS" : "FAIL") atoms=\(atoms.joined(separator: ",")) text=[\(b.text)]")
                self.snap("existingmix-\(bid)", "final") }
        }
    }
}
#endif

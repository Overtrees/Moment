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
             "statusbar-flip":
            return 5
        case "audit-mid4", "home-search-kb":
            return 10
        case "first-line-enter", "audit-plain",
             "audit-md-mix", "audit-md-lift":
            return 6
        default:
            return 2
        }
    }
}
#endif

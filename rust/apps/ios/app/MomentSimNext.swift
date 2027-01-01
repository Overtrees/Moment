// 模拟器补验景，仅 sim 构建编入。
import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    // DONE 带检查总数：传 checkPrefix 的景
    // 按 "<prefix> <name> PASS/FAIL" 谓词计
    // 数（SimCheckTally 同义）；不传只旧形。
    private func nextWrite(_ scene: String,
                           _ lines: [String],
                           checkPrefix: String? = nil) {
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        let done = checkPrefix.map {
            "DONE " + SimCheckTally.suffix(
                lines: lines, prefix: $0)
        } ?? "DONE"
        try? (lines + [done]).joined(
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
        func chk(_ n: String, _ ok: Bool, _ d: String) { lines.append("attachcheck \(n) \(ok ? "PASS" : "FAIL") \(d)") }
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
                    // 判读：pending 归零+逐文件入块
                    // （块增量=文件数，不锁型别序）。
                    chk("imported", ed.pendingImports.isEmpty && ed.blocks.count - blocksBefore == urls.count, "pending=\(ed.pendingImports.count) delta=\(ed.blocks.count - blocksBefore) files=\(urls.count)")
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
                let cancelStarted = ed.pendingImports.first != nil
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
                    // 判读：取消真启动+pending 归零
                    // +取消无块增（占位合成 job 在
                    // 判读后追加，不入账）。
                    chk("cancel", cancelStarted && ed.pendingImports.isEmpty && ed.blocks.count == delta, "started=\(cancelStarted ? 1 : 0) pending=\(ed.pendingImports.count) delta=\(ed.blocks.count - delta)")
                    // 合成占位面截图（进度/取消钮/
                    // 文件名体积判读）。
                    let job = AttachImportJob(
                        url: urls[1], name: "sim-v.mp4",
                        size: 65536, isVideo: true)
                    job.progress = 0.42
                    ed.pendingImports.append(job)
                    lines.append("placeholder "
                        + "syntheticProgress=0.42")
                    nextWrite("next-attach", lines, checkPrefix: "attachcheck")
                }
            }
            poll(40)
        }
    }

    /// 景 B 光标全块型真触摸（2026-12-23 整替）：旧合成
    /// 合成 perform 自单识别器整替（45a33019）后
    /// selector 不存在、景零驱动假覆盖。现逐块发布实测段帧
    /// 窗坐标，workflow idb HID 真 tap tap1（0.55）/tap2
    /// （0.2），景等 selRel 移位后发布下一点；断言 tap2 已
    /// 持焦移位（sel2<sel1、fr=1、len=0），native-hold
    /// 决策行由 workflow 认 diag。MD 型先 beginMdEdit。
    func openNextCaretScene() {
        let texts = ["普通文本段落光标落位对照行文字",
            "## 标题块光标落位对照", "- [ ] 待办项光标落位对照",
            "- 列表项光标落位对照文字",
            "```swift\nlet total = 320\n```",
            "$$\nE = mc^2 + 320\n$$", "> 引用块光标落位对照文字",
            "> [!TIP] 提示块光标落位对照"]
        let names = ["plain", "heading", "todo", "list",
                     "code", "math", "quote", "callout"]
        let (ed, blocks) = nextEditor("next-caret", texts)
        var lines: [String] = []
        var passCount = 0
        func flush() {
            let dir = FileManager.default.urls(
                for: .documentDirectory, in: .userDomainMask)[0]
            try? lines.joined(separator: "\n").write(
                to: dir.appendingPathComponent("audit-md-next-caret.txt"),
                atomically: true, encoding: .utf8)
        }
        func after(_ sec: Double, _ work: @escaping () -> Void) {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + sec, execute: work)
        }
        // 实测帧通道：段帧缺失/落键盘区恒 nil，调用方有界
        // 重试后显式 FAIL，不估坐标、不静默降级。
        func target(_ idx: Int, frac: CGFloat)
            -> (pt: CGPoint, selRel: Int, fr: Bool)? {
            let b = blocks[idx]
            guard let tv = ed.tvForBlock(b.id),
                  let rc = tv.delegate as? RunCoordinator,
                  let f = rc.segmentFrames[b.id],
                  let seg = rc.runMap.segment(forBlockId: b.id)
            else { return nil }
            let win = tv.convert(
                CGPoint(x: f.minX + f.width * frac,
                        y: f.minY + f.height / 2), to: nil)
            let winH = tv.window?.bounds.height ?? 852
            let winW = tv.window?.bounds.width ?? 402
            guard win.y > 50, win.y < winH - 340,
                  win.x > 0, win.x < winW else { return nil }
            return (win,
                    tv.selectedRange.location - seg.range.location,
                    tv.isFirstResponder)
        }
        func record(_ idx: Int, _ tag: String) -> Int {
            let b = blocks[idx]
            guard let tv = ed.tvForBlock(b.id) else {
                lines.append("\(names[idx]) \(tag) tv=nil kind="
                    + ed.mdKind(for: b)); flush(); return -1
            }
            var segLoc = 0, segW = tv.bounds.width
            if let rc = tv.delegate as? RunCoordinator {
                segLoc = rc.runMap.segment(forBlockId: b.id)?
                    .range.location ?? 0
                segW = rc.segmentFrames[b.id]?.width ?? segW
            }
            let sel = tv.selectedRange
            let rel = sel.location - segLoc
            lines.append("\(names[idx]) \(tag) kind="
                + ed.mdKind(for: b) + " branch="
                + ed.mdBranch(for: b) + " fr="
                + "\(tv.isFirstResponder ? 1 : 0) selRel=\(rel)"
                + " selLen=\(sel.length) segW=\(Int(segW))")
            flush(); return rel
        }
        // 状态机 begin→pub1→wait1→pub2→wait2 逐块串行
        // 握手，等待全有界、超时显式 FAIL。
        var stablePt: CGPoint? = nil; var stableTicks = 0
        func drive(_ idx: Int, _ phase: String,
                   base: Int, sel1: Int, left: Int) {
            guard idx < blocks.count else {
                lines.append(passCount == blocks.count
                    ? "nextcaret ALL PASS"
                    : "nextcaret SOME FAIL pass=\(passCount)")
                nextWrite("next-caret", lines); return
            }
            let b = blocks[idx]
            switch phase {
            case "begin":
                let kind = ed.mdKind(for: b)
                if kind != "plain" && kind != "rich" {
                    ed.beginMdEdit(b); ed.presentRun(anchorId: b.id, reason: "nextcaret")
                }
                after(0.9) { drive(idx, "pub1", base: 0, sel1: -1, left: 20) }
            case "pub1", "pub2":
                let frac: CGFloat = phase == "pub1" ? 0.55 : 0.2
                guard let t = target(idx, frac: frac) else {
                    if left > 0 {
                        after(0.5) { drive(idx, phase, base: base, sel1: sel1, left: left - 1) }
                    } else {
                        let tvD = ed.tvForBlock(b.id); let rcD = tvD?.delegate as? RunCoordinator
                        lines.append("nextcaret \(names[idx]) FAIL frame-missing phase=\(phase) tv=\(tvD?.window != nil ? 1 : 0) rc=\(rcD != nil ? 1 : 0) frame=\(rcD?.segmentFrames[b.id] != nil ? 1 : 0) seg=\(rcD?.runMap.segment(forBlockId: b.id) != nil ? 1 : 0) kind=" + ed.mdKind(for: b) + " branch=" + ed.mdBranch(for: b) + " edit=\(ed.editingBlockId ?? "nil")")
                        flush()
                        drive(idx + 1, "begin", base: 0, sel1: -1, left: 0)
                    }
                    return
                }
                // 坐标帧稳3拍再发布（308 plain tap陈旧实证）。
                if let sp = stablePt, abs(sp.x - t.pt.x) <= 1, abs(sp.y - t.pt.y) <= 1 { stableTicks += 1 } else { stablePt = t.pt; stableTicks = 0 }
                if stableTicks < 3, left > 0 { after(0.5) { drive(idx, phase, base: base, sel1: sel1, left: left - 1) }; return }
                stablePt = nil; stableTicks = 0
                lines.append("nextcaret target \(names[idx]) " + (phase == "pub1" ? "tap1" : "tap2") + " x=\(Int(t.pt.x)) y=\(Int(t.pt.y))" + " selBefore=\(t.selRel)" + " frBefore=\(t.fr ? 1 : 0)")
                flush()
                after(0.5) {
                    drive(idx, phase == "pub1" ? "wait1" : "wait2",
                          base: t.selRel, sel1: sel1, left: 30)
                }
            case "wait1", "wait2":
                let now = target(idx, frac: phase == "wait1"
                    ? 0.55 : 0.2)?.selRel
                if let now, now != base {
                    // 落定窗：pendingTap 0.35s+系统落点同拍。
                    after(0.8) {
                        if phase == "wait1" {
                            let s1 = record(idx, "tap1")
                            drive(idx, "pub2", base: 0,
                                  sel1: s1, left: 20)
                        } else {
                            let s2 = record(idx, "tap2")
                            let tv = ed.tvForBlock(b.id)
                            let ok = sel1 > 0 && s2 >= 0
                                && s2 < sel1
                                && tv?.isFirstResponder == true
                                && tv?.selectedRange.length == 0
                            if ok { passCount += 1 }
                            lines.append("nextcaret \(names[idx]) "
                                + (ok ? "PASS" : "FAIL")
                                + " sel1=\(sel1) sel2=\(s2)")
                            flush()
                            drive(idx + 1, "begin", base: 0,
                                  sel1: -1, left: 0)
                        }
                    }
                } else if left > 0 {
                    after(0.5) { drive(idx, phase, base: base,
                                       sel1: sel1, left: left - 1) }
                } else {
                    lines.append("nextcaret \(names[idx])"
                        + " FAIL tap-timeout phase=\(phase)"
                        + " base=\(base)")
                    flush()
                    drive(idx + 1, "begin", base: 0,
                          sel1: -1, left: 0)
                }
            default:
                drive(idx + 1, "begin", base: 0, sel1: -1, left: 0)
            }
        }
        after(3) { drive(0, "begin", base: 0, sel1: -1, left: 0) }
    }

    /// 景 C 搜索胶囊贴合：activateSearch 升真
    /// 键盘，量键盘帧顶/搜索字段帧/胶囊底推
    /// 算间距（字段居中于搜索胶囊令牌高）、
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
            func chk(_ n: String, _ ok: Bool, _ d: String) { lines.append("searchkbcheck \(n) \(ok ? "PASS" : "FAIL") \(d)") }
            if let f = field {
                let fr = f.convert(f.bounds, to: nil)
                let capsuleH = duo.searchKbCapsuleH
                let capsuleBottom = fr.maxY
                    + (capsuleH - fr.height) / 2
                let gap = kbTop - capsuleBottom
                lines.append("field x=\(Int(fr.minX)) "
                    + "y=\(Int(fr.minY)) "
                    + "w=\(Int(fr.width)) "
                    + "h=\(Int(fr.height)) "
                    + "fr=\(f.isFirstResponder ? 1 : 0) "
                    + "capsuleBottom="
                    + "\(Int(capsuleBottom)) "
                    + "gapToKb="
                    + "\(Int(gap))")
                // 判读：field 在窗内+持焦+胶囊底
                // 贴键盘顶上方（gap 相对判据：
                // 0≤gap<一胶囊高，不抄令牌数值；
                // kbTop 未报 -1 时 gap 必红）。
                chk("field", fr.width > 0 && fr.height > 0 && fr.minX >= 0 && fr.maxX <= duo.winSize.width, "w=\(Int(fr.width)) h=\(Int(fr.height))")
                chk("focus", f.isFirstResponder, "fr=\(f.isFirstResponder ? 1 : 0)")
                chk("gap", kbTop > 0 && gap >= 0 && gap < capsuleH, "gap=\(Int(gap)) capsuleH=\(Int(capsuleH)) kbTop=\(Int(kbTop))")
            } else {
                lines.append("field=nil")
                chk("field", false, "field=nil")
                chk("focus", false, "field=nil")
                chk("gap", false, "field=nil kbTop=\(Int(kbTop))")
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
            nextWrite("next-search-kb", lines, checkPrefix: "searchkbcheck")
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
        blocks += // 段尾邻卡靶段（314/315）：长文折行末行混排、原子为存储末格、下邻图片卡
             [BlockState(node: ["id": "sim-atom-tail", "type": "paragraph", "children": [["text": String(repeating: "wgm", count: 96) + "gm"], BlockState.makeInlineAtom(type: "heading1", text: "标题 1", id: "sim-atom-tail-h")]]), BlockState(node: ["id": "sim-atom-tail-card", "type": "image", "children": [["text": ""]]])]
        blocks.append(BlockState(node: ["id": "sim-plain-wrap", "type": "paragraph", "children": [["text": String(repeating: "wgm", count: 96) + "gm"]]]))
        blocks.append(BlockState(node: ["id": "sim-atom-slash", "type": "paragraph", "children": [["text": "甲文 /heading1 乙文"]]])) // 分流/拆段靶段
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
            func chk(_ n: String, _ ok: Bool, _ d: String = "") { lines.append("atomcheck \(n) \(ok ? "PASS" : "FAIL")\(d.isEmpty ? "" : " " + d)") }
            // mdKind 含原子恒 none（逐型）。
            let kinds = blocks.prefix(acts.count).map {
                ed.mdKind(for: $0)
            }
            lines.append("mdKindAllNone="
                + "\(kinds.allSatisfy { $0 == "none" } ? 1 : 0)")
            chk("md-kind-all-none", kinds.allSatisfy { $0 == "none" }, "kinds=\(kinds.joined(separator: ","))")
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
                chk("slash-atom", hasAtom, "text=\(b.expandedText)")
            } else { chk("slash-atom", false, "missing=1") }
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
                // 判读：拆段增块+表前/表后文保全
                // （delta 相对 >0，不锁拆段形数）。
                let tail = texts.joined(separator: " | ")
                chk("table-split", ed.blocks.count > before && tail.contains("表前文") && tail.contains("表后文"), "delta=\(ed.blocks.count - before)")
            } else { chk("table-split", false, "missing=1") }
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
                chk("todo-edit", after.map(BlockState.atomChecked) == true && after.map(BlockState.atomBodyText) == "待办已改", "body=\(after.map(BlockState.atomBodyText) ?? "nil")")
            } else { chk("todo-edit", false, "missing=1") }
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
                    chk("tap-in", ed.atomEdit != nil, "type=\(ed.atomEdit?.type ?? "nil")")
                    ed.atomEdit = nil
                    let gOut = SimTapGesture()
                    gOut.pt = CGPoint(
                        x: r.maxX + 24, y: r.midY)
                    tv.perform(
                        Selector(("handleAtomTap:")),
                        with: gOut)
                    lines.append("tapOut edit="
                        + "\(ed.atomEdit != nil ? 1 : 0)")
                    chk("tap-out", ed.atomEdit == nil, "edit=\(ed.atomEdit != nil ? 1 : 0)")
                } else {
                    lines.append("tap faceRect=nil")
                    chk("tap-in", false, "faceRect=nil"); chk("tap-out", false, "faceRect=nil")
                }
            } else {
                lines.append("tap tv=nil")
                chk("tap-in", false, "tv=nil"); chk("tap-out", false, "tv=nil")
            }
            simAtomTailChecks(ed: ed, chk: chk)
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
                chk("enter-split", ed.blocks.count - before == 1 && b.expandedText.contains("引用文") && b.expandedText.contains("后文"), "delta=\(ed.blocks.count - before)")
            } else { chk("enter-split", false, "missing=1") }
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
                chk("sel-type", hitType && ed.atomEdit?.draft == "新" && b.runs.contains { $0["_atom"] != nil }, "draft=\(ed.atomEdit?.draft ?? "nil")")
                ed.atomEdit = nil
                let hitComp = ed
                    .interceptAtomSelectionEdit(
                        block: b, range: cell,
                        replacement: "ni")
                lines.append("selCompose hit="
                    + "\(hitComp ? 1 : 0) draft="
                    + (ed.atomEdit?.draft ?? "nil"))
                chk("sel-compose", hitComp && ed.atomEdit?.draft == "ni", "draft=\(ed.atomEdit?.draft ?? "nil")")
                ed.atomEdit = nil
                let hitPaste = ed
                    .interceptAtomSelectionEdit(
                        block: b, range: cell,
                        replacement: "粘贴文")
                lines.append("selPaste hit="
                    + "\(hitPaste ? 1 : 0) draft="
                    + (ed.atomEdit?.draft ?? "nil")
                    + " bodyKept=" + b.expandedText)
                chk("sel-paste", hitPaste && ed.atomEdit?.draft == "粘贴文" && b.expandedText.contains("提示文"), "draft=\(ed.atomEdit?.draft ?? "nil")")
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
                chk("sel-backspace", !hitDel && b.expandedText.contains("前callout") && b.expandedText.contains("后文") && !b.text.contains(BlockState.atomPlaceholder), "text=\(b.expandedText)")
            } else { chk("sel-type", false, "missing=1"); chk("sel-compose", false, "missing=1"); chk("sel-paste", false, "missing=1"); chk("sel-backspace", false, "missing=1") }
            // 第二次斜杠插入：零长 token+尾随 /
            // （浏览形）与 token 形各一，/ 恒被吞。
            if let b = ed.blocks.first(
                where: { $0.id == "sim-atom-slash" }) {
                let atoms0 = b.runs.filter { $0["_atom"] != nil }.count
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
                chk("slash2-browse", atoms1 == atoms0 + 1 && !b.expandedText.contains("/"), "atoms=\(atoms0)->\(atoms1)")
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
                chk("slash2-token", atoms2 == atoms1 + 1 && !b.expandedText.contains("/"), "atoms=\(atoms1)->\(atoms2)")
            } else { chk("slash2-browse", false, "missing=1"); chk("slash2-token", false, "missing=1") }
            nextWrite("atom-all", lines, checkPrefix: "atomcheck")
        }
    }
}
extension AuditMdRunner {
    func planAtomTapReal() {
        // 多原子相邻逐面真触摸：每面中心/
        // 左缘+3/右缘-3 共 9 点真 tap，
        // opened 型/id 与 expect 逐一对应。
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
        // 帧落定条件等待（L1 frame-missing
        // 根治）：固定延时冷启动/Lazy 慢拍下
        // target 缺失；认入窗+段帧+三原子齐。
        stepWait(15, {
            guard let tv = self.ed
                    .tvForBlock("st9"),
                  tv.window != nil,
                  tv.bounds.width > 0,
                  let rc = tv.delegate
                    as? RunCoordinator,
                  rc.segmentFrames["st9"] != nil
            else { return false }
            var atoms = 0
            tv.textStorage.enumerateAttribute(
                Marks.atomKey,
                in: NSRange(
                    location: 0,
                    length: tv.textStorage.length)
            ) { value, _, _ in
                if value is String { atoms += 1 }
            }
            return atoms == 3
        }) { ok in
            guard ok,
                  let tv = self.ed.tvForBlock("st9")
            else {
                let t = self.ed.tvForBlock("st9")
                let seg = (t?.delegate
                    as? RunCoordinator)?
                    .segmentFrames["st9"] != nil
                self.log("realtap st9 FAIL"
                    + " frame-missing tv=\(t == nil ? 0 : 1)"
                    + " win=\(t?.window == nil ? 0 : 1)"
                    + " seg=\(seg ? 1 : 0)")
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
            // 空段行片段窗位：段帧中心真点；帧
            // 缺失显式 FAIL 不发估式矩形。
            let rc = tv.delegate as? RunCoordinator
            guard let f = rc?
                .segmentFrames["cf-empty"] else {
                self.log("caretfeel target FAIL"
                    + " frame-missing")
                return
            }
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
#endif

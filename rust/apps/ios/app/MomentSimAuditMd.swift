// 编辑页体检 harness：斜杠全链+混排量测，仅 sim 编入，量测写 audit-md-<scene>.txt。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    func openAuditMdScene(_ scene: String) {
        let runner = AuditMdRunner(
            scene: scene, library: library)
        // 保活：runner 自持至完成写文件。
        AuditMdRunner.retained = runner
        runner.start { ed in
            nav.editorHost.pushEditor(
                ed, kind: "open") { item in
                openLinkedMemo(item)
            }
        }
    }
}
/// 景 DONE 检查总数（存量硬编清理 E 路）：
/// workflow 判定由 PASS 下限改恒等（P 与 DONE
/// passes 逐值相等、fails=0）后，景侧 DONE
/// 须带 fails/passes/checks 总数。计数谓词
/// 与 workflow grep 同式：前缀景认
/// "<prefix> .* PASS|FAIL"（非锚定、PASS/FAIL
/// 前须有空格，"<prefix> PASS" 单空格形不
/// 计，与 grep 逐字同义），行首景认
/// "^PASS|^FAIL" 形。只数本景检查前缀行，
/// 不拿全文件 PASS 行数充数；量测/靶坐标等
/// 非检查行不入账。checks=passes+fails。
enum SimCheckTally {
    static func matches(_ line: String,
                        prefix: String,
                        verdict: String) -> Bool {
        var search = line.startIndex
        while let hit = line.range(
            of: prefix + " ",
            range: search..<line.endIndex) {
            if line.range(
                of: " " + verdict,
                range: hit.upperBound..<line.endIndex)
                != nil {
                return true
            }
            search = line.index(after: hit.lowerBound)
        }
        return false
    }

    static func tally(_ lines: [String],
                      prefix: String)
        -> (passes: Int, fails: Int) {
        var passes = 0
        var fails = 0
        for line in lines {
            if matches(line, prefix: prefix,
                       verdict: "PASS") {
                passes += 1
            }
            if matches(line, prefix: prefix,
                       verdict: "FAIL") {
                fails += 1
            }
        }
        return (passes, fails)
    }

    static func tallyHead(_ lines: [String],
                          passHead: String,
                          failHead: String)
        -> (passes: Int, fails: Int) {
        var passes = 0
        var fails = 0
        for line in lines {
            if line.hasPrefix(passHead) {
                passes += 1
            }
            if line.hasPrefix(failHead) {
                fails += 1
            }
        }
        return (passes, fails)
    }

    static func suffix(passes: Int,
                       fails: Int) -> String {
        "fails=\(fails) passes=\(passes)"
            + " checks=\(passes + fails)"
    }

    static func suffix(lines: [String],
                       prefix: String) -> String {
        let t = tally(lines, prefix: prefix)
        return suffix(passes: t.passes,
                      fails: t.fails)
    }

    static func suffixHead(lines: [String],
                           passHead: String,
                           failHead: String) -> String {
        let t = tallyHead(lines,
                          passHead: passHead,
                          failHead: failHead)
        return suffix(passes: t.passes,
                      fails: t.fails)
    }
}

final class AuditMdRunner {
    static var retained: AuditMdRunner?
    let scene: String
    let library: Library
    var ed: EditorModel!
    /// push 入口保活（bg-color-hold 重进断言用：
    /// pop 后以落盘项重建模型再 push）。
    var pushEditor: ((EditorModel) -> Void)?
    var lines: [String] = []
    var steps: [(Double, () -> Bool)] = []
    /// 检查行登记计数（E 路）：log() 为唯一
    /// 入账点，逐行按本景检查前缀谓词登记；
    /// 无 workflow PASS 计数谓词的景不登记、
    /// DONE 不带总数（不报假零）。
    var checkPasses = 0
    var checkFails = 0

    /// 景→检查行前缀，逐项与 workflow 对应
    /// 景 P 的 grep 谓词 "<prefix> .* PASS"
    /// 同源。增删景检查前缀须同步此表与
    /// workflow 谓词。audit 四景共 auditcheck
    /// （逐项末步行为判读）、slashseq 独立
    /// slashseqcheck、firstline/existingmix
    /// 沿既有 PASS/FAIL 行入账。
    var checkPrefix: String? {
        switch scene {
        case "audit-md-a", "audit-md-b",
             "audit-md-matrix", "audit-md-mix":
            return "auditcheck"
        case "audit-md-slashseq":
            return "slashseqcheck"
        case "first-line-quote": return "firstline"
        case "existing-mix": return "existingmix"
        case "atom-input-overflow":
            return "atom-overflow"
        case "caret-anchor": return "caret-anchor"
        case "compose-real": return "compose-real"
        case "formula-caret": return "formula-caret"
        case "kb-avoid": return "kbavoid"
        case "kb-reveal-landscape":
            return "kbreveal"
        case "kb-avoid-tail": return "kbavoidtail"
        case "kb-card-blank": return "kbcardblank"
        case "kb-avoid-emptytail":
            return "kbemptytail"
        case "watchdog-fg": return "watchdogfg"
        case "kb-slash-insert":
            return "kbslashinsert"
        case "edit-bar": return "edit-bar"
        case "caret-jump-head": return "caret-jump"
        case "atom-panel": return "atom-panel"
        case "callout-parity":
            return "callout-parity"
        case "bg-popup-kb", "bg-pop-flush":
            return "bgpop"
        case "bg-color-hold": return "bgcolor"
        case "linex-a": return "linex-a"
        case "md-full-types": return "mdfull"
        case "linex-c1": return "linexc1"
        default: return nil
        }
    }

    init(scene: String, library: Library) {
        self.scene = scene
        self.library = library
    }

    func log(_ s: String) {
        if let prefix = checkPrefix {
            if SimCheckTally.matches(
                s, prefix: prefix,
                verdict: "PASS") {
                checkPasses += 1
            }
            if SimCheckTally.matches(
                s, prefix: prefix,
                verdict: "FAIL") {
                checkFails += 1
            }
        }
        lines.append(s)
        DiagLog.shared.log(.info, "AUDITMD " + s)
    }

    func flush() {
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        let url = dir.appendingPathComponent(
            "audit-md-\(scene).txt")
        try? lines.joined(separator: "\n")
            .write(to: url, atomically: true,
                   encoding: .utf8)
        // DONE 追加检查总数（E 路）：保留
        // "DONE lines=" 相邻形（bg 两景 tap
        // 喂食循环认此串 break），总数追加
        // 其后不改旧形态；无谓词景只旧形。
        var done = "DONE lines=\(lines.count)"
        if checkPrefix != nil {
            done += " " + SimCheckTally.suffix(
                passes: checkPasses,
                fails: checkFails)
        }
        log(done)
        try? lines.joined(separator: "\n")
            .write(to: url, atomically: true,
                   encoding: .utf8)
    }

    func para(_ id: String, _ text: String)
        -> BlockState {
        BlockState(node: [
            "id": id, "type": "paragraph",
            "children": [["text": text]],
        ])
    }

    func start(push: @escaping (EditorModel) -> Void) {
        pushEditor = push
        // bg-color-hold 须真库项（落盘/重进回读
        // 断言认 memos 镜像）：走 library.create
        // 建真篇，其余景沿合成项。bg-pop-flush
        // 同须真库项（pop 析构后认落盘镜像）。
        if scene == "bg-color-hold"
            || scene == "bg-pop-flush" {
            let item = library.create()
            ed = EditorModel(item: item,
                             library: library)
            ed.wantsInitialFocus = false
            push(ed)
            if scene == "bg-pop-flush" {
                planBgPopFlush()
            } else {
                planBgColorHold()
            }
            step(0, { self.flush() })
            runNext()
            return
        }
        let item = MemoItem(
            id: "sim-audit-md", title: scene,
            pinned: false, createdAt: Clock.isoNow(),
            updatedAt: Clock.isoNow(),
            blocks: [para("am-anchor", "上行对照甲"),
                     para("am-target", ""),
                     para("am-below", "下行对照乙")])
        ed = EditorModel(item: item, library: library)
        ed.wantsInitialFocus = scene != "kb-avoid"
            && scene != "kb-reveal-landscape"
            && scene != "kb-avoid-tail"
            && scene != "kb-card-blank"
            && scene != "kb-avoid-emptytail"
        push(ed)
        switch scene {
        case "audit-md-a":
            for act in ["heading1", "heading2",
                        "heading3", "paragraph",
                        "quote", "callout", "todo",
                        "bulletList", "numberList",
                        "codeBlock", "mathBlock",
                        "table", "divider"] {
                planForge(act)
            }
        case "audit-md-b":
            for act in ["bold", "italic",
                        "highlight", "hashtag",
                        "code", "strikethrough",
                        "formula", "link"] {
                planInline(act)
            }
            // 卡片块（imgTextCard/musicCard）冻结
            // 除外（用户 2026-12-12 斜杠全项令）；
            // 媒体/混排三项保留全链。
            for act in ["imageTextRow",
                        "image", "gallery"] {
                planCard(act)
            }
        case "audit-md-matrix": planMatrix()
        case "audit-md-slashseq": planSlashSeq()
        case "atom-tap-real": planAtomTapReal()
        case "caret-feel": planCaretFeel()
        case "first-line-quote": planFirstLineQuote()
        case "existing-block": planExistingBlock(); case "existing-mix": planExistingMix()
        case "sel-pingpong": planSelPingpong()
        case "enter-caret": planEnterCaret()
        case "mix-head-bold": planMixHeadBold()
        case "mark-tap-real": planMarkTapReal(); case "wrap-tap-real": planWrapTapReal()
        case "md-mark-preview": planMdMarkPreview()
        case "linex-b": planLineXB()
        case "md-full-types": planMdFullTypes()
        case "slash-head": planSlashHead()
        case "atom-input-overflow": planAtomInputOverflow()
        case "caret-anchor": planCaretAnchor(); case "compose-real": planComposeReal(); case "formula-caret": planFormulaCaret(); case "kb-avoid": planKbAvoid(); case "kb-reveal-landscape": planKbRevealLandscape(); case "kb-avoid-tail": planKbAvoidTail(); case "kb-card-blank": planKbCardBlank(); case "kb-avoid-emptytail": planKbAvoidEmptyTail(); case "watchdog-fg": planWatchdogFg(); case "kb-slash-insert": planKbSlashInsert(); case "edit-bar": planEditBar(); case "caret-jump-head": planCaretJumpHead(); case "atom-panel": planAtomPanel(); case "callout-parity": planCalloutParity(); case "bg-popup-kb": planBgPopupKb(); case "linex-a": planLineXA(); case "linex-c1": planLineXC1()
        default:
            planMix(lift: scene == "audit-md-lift")
        }
        step(0, { self.flush() })
        runNext()
    }

    func step(_ delay: Double,
              _ body: @escaping () -> Void) {
        steps.append((delay, { body(); return true }))
    }

    /// 条件等待步（2026-12-13 existing-mix 时序）：
    /// 固定延时在冷 daemon/焦点延后一拍下竞态，
    /// 改轮询条件落定才执行并阻塞队列，超时以
    /// ok=false 执行收尾（FAIL 记账不静默跳过）。
    func stepWait(_ timeout: Double,
                  _ cond: @escaping () -> Bool,
                  _ body: @escaping (Bool) -> Void) {
        var left = max(1, Int(timeout / 0.25))
        steps.append((0.25, {
            if cond() { body(true); return true }
            left -= 1
            if left <= 0 { body(false); return true }
            return false
        }))
    }

    func runNext() {
        guard !steps.isEmpty else { return }
        let (delay, body) = steps.removeFirst()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + delay) {
            if !body() {
                self.steps.insert((0.25, body), at: 0)
            }
            self.runNext()
        }
    }

    // ── 量测 ──
    func measure(_ tag: String, _ b: BlockState) {
        var seg = "seg=nil"
        var face = "faceLayer=nil"
        if let tv = ed.tvForBlock(b.id),
           let rc = tv.delegate as? RunCoordinator {
            if let f = rc.segmentFrames[b.id] {
                seg = "tvW=\(fmt(tv.bounds.width))"
                    + " segX=\(fmt(f.minX))"
                    + " segY=\(fmt(f.minY))"
                    + " segW=\(fmt(f.width))"
                    + " segH=\(fmt(f.height))"
            }
            if let l = rc.faceLayers[b.id] {
                face = "faceLayerX=\(fmt(l.frame.minX))"
                    + " faceLayerY=\(fmt(l.frame.minY))"
                    + " faceLayerW=\(fmt(l.frame.width))"
                    + " faceLayerH=\(fmt(l.frame.height))"
            }
        }
        let flat = b.text.replacingOccurrences(
            of: "\n", with: "⏎")
        log("\(tag) type=\(b.type) kind=\(ed.mdKind(for: b))"
            + " branch=\(ed.mdBranch(for: b))"
            + " editing=\(ed.editingBlockId ?? "nil")"
            + " focus=\(ed.focusBlockId ?? "nil")"
            + " h=\(fmt(b.height)) y=\(fmt(b.frameMinY))"
            + " rowW=\(fmt(b.rowW))"
            + " faceX=\(fmt(b.faceMinX))"
            + " faceY=\(fmt(b.faceMinY))"
            + " faceW=\(fmt(b.faceW))"
            + " faceH=\(fmt(b.faceH))"
            + " faceR=\(fmt(b.faceRadius))"
            + " mdCW=\(fmt(b.mdContentW))"
            + " mdCH=\(fmt(b.mdContentH))"
            + " \(seg) \(face) text=[\(flat)]")
    }

    func fmt(_ v: CGFloat) -> String {
        String(format: "%.1f", Double(v))
    }


    func target() -> BlockState {
        ed.blocks.first { $0.id == "am-target" }
            ?? ed.blocks[1]
    }

    func reset() {
        ed.blocks = [para("am-anchor", "上行对照甲"),
                     para("am-target", ""),
                     para("am-below", "下行对照乙")]
        ed.editingBlockId = nil
        ed.focusBlockId = "am-target"
        ed.pressingId = nil
        ed.draggingId = nil
    }

    /// 委托链键入（与 code-chain 场景同式）：
    /// shouldChangeTextIn 先行（回车路由在此），
    /// 放行才 replace + didChange。
    func type(_ s: String, into b: BlockState) {
        // 逐字键入（真键盘同序）：整串 replace 时
        // 段帧/面层量测滞后不收敛（第二轮实测
        // mathBlock 面宽停在骨架宽），逐字走委托链
        // 与真实打字同拍、定因 harness/product。
        for ch in s {
            typeOne(String(ch), into: b)
        }
    }

    func typeOne(_ s: String, into b: BlockState) {
        guard let tv = ed.tvForBlock(b.id),
              let del = tv.delegate else {
            log("TYPE-NOTV \(b.id) [\(s)]")
            return
        }
        _ = tv.becomeFirstResponder()
        let range = tv.selectedRange
        let ok = del.textView?(
            tv, shouldChangeTextIn: range,
            replacementText: s) ?? true
        if ok, let sel = tv.selectedTextRange {
            tv.replace(sel, withText: s)
            del.textViewDidChange?(tv)
        }
    }

    func slashInsert(_ act: String) {
        let b = target()
        b.text = "/"
        b.runs = BlockState.runsFrom(
            children: [["text": "/"]])
        ed.updateSlash(
            for: b,
            selUTF16: NSRange(location: 1, length: 0),
            caretX: nil)
        log("\(act) slashOpen=\(ed.slashBlockId ?? "nil")")
        ed.applySlash(act)
    }

    // ── forge 13 项全链 ──
    func planForge(_ act: String) {
        step(0.8) { self.reset() }
        step(0.8) { self.slashInsert(act) }
        step(0.8) {
            self.measure("\(act) insert", self.target())
            self.snap(act, "insert")
        }
        // 输入单/多行（型别内容表）。
        let content: [String] = {
            switch act {
            case "heading1", "heading2", "heading3":
                return ["标题甲乙"]
            case "paragraph": return ["正文甲乙丙"]
            case "quote": return ["引用甲乙，短句。"]
            case "callout": return ["提示甲乙，短句。"]
            case "todo", "bulletList", "numberList":
                return ["第一项甲", "\n", "第二项乙"]
            case "codeBlock":
                return ["let a = 1", "\n", "print(a)"]
            case "mathBlock": return ["E = mc^2 + 1"]
            case "table": return ["甲列"]
            case "divider": return []
            default: return ["甲乙"]
            }
        }()
        for piece in content {
            step(0.45) {
                self.type(piece, into: self.target())
                self.log("\(act) typed[\(piece == "\n" ? "ENTER" : piece)]"
                    + " editing=\(self.ed.editingBlockId ?? "nil")"
                    + " text=[\(self.target().text.replacingOccurrences(of: "\n", with: "⏎"))]")
            }
        }
        step(1.4) {
            self.measure("\(act) input", self.target())
        }
        // 回车完成链：至多 3 次回车（续项/空行提交/
        // 整块提交逐次记账），仍编辑则 commitMdEdit
        // 兜底并记账（点空行完成同入口族）。
        for i in 1...3 {
            step(0.55) {
                if self.ed.editingBlockId
                    == self.target().id {
                    self.type("\n", into: self.target())
                    self.log("\(act) enter\(i)"
                        + " editing=\(self.ed.editingBlockId ?? "nil")"
                        + " branch=\(self.ed.mdBranch(for: self.target()))"
                        + " blocks=\(self.ed.blocks.count)"
                        + " text=[\(self.target().text.replacingOccurrences(of: "\n", with: "⏎"))]")
                } else {
                    self.log("\(act) enter\(i) skipped"
                        + " editing=\(self.ed.editingBlockId ?? "nil")")
                }
            }
        }
        step(0.55) {
            if self.ed.editingBlockId
                == self.target().id {
                self.log("\(act) commitFallback")
                self.ed.commitMdEdit(self.target())
            }
        }
        step(0.8) {
            self.measure("\(act) render", self.target())
            self.snap(act, "render")
            let below = self.ed.blocks.first {
                $0.id == "am-below" }
            if let below {
                self.measure("\(act) render-below",
                             below)
            }
        }
        // 点进编辑态（beginMdEdit 与预览点按同入口）。
        step(0.3) { self.ed.beginMdEdit(self.target()) }
        step(0.8) {
            self.measure("\(act) reedit", self.target())
            self.snap(act, "reedit")
        }
        // 编辑态再输入一字（代码/公式落闭合符前）。
        step(0.3) {
            let b = self.target()
            if act == "codeBlock" || act == "mathBlock",
               let tv = self.ed.tvForBlock(b.id),
               let rc = tv.delegate as? RunCoordinator,
               let seg = rc.runMap.segment(
                   forBlockId: b.id) {
                let back = act == "codeBlock" ? 4 : 3
                let off = seg.range.location
                    + max(0, (b.text as NSString).length
                          - back)
                tv.selectedRange = NSRange(
                    location: off, length: 0)
            }
            if act != "divider" {
                self.type("丙", into: b)
            }
            self.log("\(act) reedit-typed"
                + " editing=\(self.ed.editingBlockId ?? "nil")"
                + " text=[\(b.text.replacingOccurrences(of: "\n", with: "⏎"))]")
        }
        step(1.4) {
            self.measure("\(act) reedit-input",
                         self.target())
        }
        step(0.3) {
            // 单行型回车提交；多行型 commitMdEdit
            // （点空行完成同收口）。
            switch act {
            case "heading1", "heading2", "heading3",
                 "paragraph", "quote", "callout",
                 "divider":
                self.type("\n", into: self.target())
            default:
                self.ed.commitMdEdit(self.target())
            }
            self.log("\(act) final-commit"
                + " editing=\(self.ed.editingBlockId ?? "nil")")
        }
        step(0.8) {
            self.measure("\(act) final", self.target())
            self.auditForgeVerdict(act, content: content)
        }
    }

    // ── 行内 8 项 ──
    func planInline(_ act: String) {
        step(0.8) { self.reset() }
        step(0.8) { self.slashInsert(act) }
        step(0.8) {
            self.measure("\(act) insert", self.target())
            self.snap(act, "insert")
            self.log("\(act) linkForm="
                + "\(self.ed.linkFormBlockId ?? "nil")"
                + " selLen=\(self.ed.pendingSelectionLength)")
        }
        step(0.4) {
            if act == "link" {
                let ok = self.ed.applyLink(
                    url: "https://example.com/a")
                self.log("link applyLink ok=\(ok)")
            } else {
                // 种子选中态打字覆盖。
                self.type(act == "formula"
                          ? "x^2+1" : "甲乙",
                          into: self.target())
            }
            self.log("\(act) typed"
                + " editing=\(self.ed.editingBlockId ?? "nil")"
                + " text=[\(self.target().text)]")
        }
        step(1.4) {
            self.measure("\(act) input", self.target())
        }
        step(0.5) {
            self.type("\n", into: self.target())
            self.log("\(act) enter"
                + " editing=\(self.ed.editingBlockId ?? "nil")"
                + " branch=\(self.ed.mdBranch(for: self.target()))"
                + " blocks=\(self.ed.blocks.count)")
        }
        step(0.8) {
            if self.ed.editingBlockId
                == self.target().id {
                self.ed.commitMdEdit(self.target())
            }
            self.measure("\(act) render", self.target())
            self.snap(act, "render")
        }
        step(0.3) { self.ed.beginMdEdit(self.target()) }
        step(0.8) {
            self.measure("\(act) reedit", self.target())
            self.snap(act, "reedit")
        }
        step(0.3) {
            self.ed.commitMdEdit(self.target())
        }
        step(0.8) {
            self.measure("\(act) final", self.target())
            self.auditInlineVerdict(act)
        }
    }

    // ── 卡片/媒体 5 项（只验） ──
    func planCard(_ act: String) {
        step(0.8) { self.reset() }
        step(0.8) { self.slashInsert(act) }
        step(1.0) {
            self.measure("\(act) insert", self.target())
            self.snap(act, "insert")
            self.log("\(act) focusMusic="
                + "\(self.ed.focusMusicId ?? "nil")"
                + " blocks=\(self.ed.blocks.map { $0.type }.joined(separator: ","))")
            // 拾起预览留白账：pressing 充能态量测。
            self.ed.pressingId = self.target().id
        }
        step(0.7) {
            self.measure("\(act) pressing",
                         self.target())
            self.ed.pressingId = nil
        }
        // 尾随承接段输入+回车（媒体项全链后半：
        // 插入占位→焦点尾随段→输入→回车新段）。
        step(0.5) {
            if let fid = self.ed.focusBlockId ?? self.ed.editingBlockId,
               let fb = self.ed.blocks.first(
                   where: { $0.id == fid }) {
                self.type("媒体下正文甲", into: fb)
                self.type("\n", into: fb)
                self.log("\(act) trail-typed focus="
                    + "\(self.ed.focusBlockId ?? "nil")"
                    + " blocks=\(self.ed.blocks.count)"
                    + " types="
                    + self.ed.blocks.map { $0.type }
                        .joined(separator: ","))
            } else {
                self.log("\(act) trail-typed nofocus")
            }
        }
        step(0.8) {
            self.measure("\(act) render", self.target())
            self.snap(act, "render")
            self.auditCardVerdict(act)
        }
    }

    // ── 同页混排 ──
    func planMix(lift: Bool) {
        step(1.2) {
            let texts: [(String, String)] = [
                ("mix-p1", "混排首段正文，段距对照甲。"),
                ("mix-h", "# 混排标题甲"),
                ("mix-p2", "标题下正文段，段距对照乙。"),
                ("mix-quote", "> 引用短句甲乙。"),
                ("mix-p3", "引用下正文段。"),
                ("mix-callout",
                 "> [!TIP] 提示短句甲乙。"),
                ("mix-code",
                 "```swift\nlet a = 1\nprint(a)\n```"),
                ("mix-math", "$$\nE = mc^2\n$$"),
                ("mix-h3", "### 混排三级标题"),
                ("mix-todo1", "- [ ] 单项待办甲"),
                ("mix-table",
                 "| **甲列** | **乙列** |\n"
                 + "| --- | --- |\n| 一 | 二 |"),
                ("mix-table-plain",
                 "| 甲列 | 乙列 |\n| --- | --- |\n"
                 + "| 一 | 二 |"),
                ("mix-todo", "- [ ] 待办甲\n- [x] 待办乙"),
                ("mix-bullet", "- 列表甲\n- 列表乙"),
                ("mix-number", "1. 编号甲\n2. 编号乙"),
                ("mix-divider", "---"),
                ("mix-p4", "分隔线下正文段，收尾对照。"),
            ]
            var blocks = texts.map {
                self.para($0.0, $0.1)
            }
            blocks.insert(BlockState(node: [
                "id": "mix-card", "type": "imgTextCard",
                "text": "图文卡占位甲",
            ]), at: blocks.count - 1)
            self.ed.blocks = blocks
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
        }
        step(2.0) {
            var prev: BlockState? = nil
            for b in self.ed.blocks {
                self.measure("mix \(b.id)", b)
                if let p = prev {
                    self.log("mix gap \(p.id)->\(b.id)"
                        + " gap=\(self.fmt(b.frameMinY - (p.frameMinY + p.height)))")
                }
                prev = b
            }
            // 点击命中分工账：quote 内容底缘 vs
            // below 路经具名入口验证去向。
            if let q = self.ed.blocks.first(
                where: { $0.id == "mix-quote" }) {
                self.ed.focusBelowMd(q)
                self.log("mix focusBelowMd(quote)"
                    + " focus=\(self.ed.focusBlockId ?? "nil")"
                    + " quoteBranch=\(self.ed.mdBranch(for: q))")
                self.ed.focusBlockId = nil
                self.ed.editingBlockId = nil
            }
            if lift {
                self.ed.draggingId = "mix-code"
                self.log("mix lift dragging=mix-code")
            } else {
                self.ed.pressingId = "mix-quote"
                self.log("mix pressing=mix-quote")
            }
        }
        step(1.0) {
            for id in ["mix-quote", "mix-code",
                       "mix-card", "mix-todo"] {
                if let b = self.ed.blocks.first(
                    where: { $0.id == id }) {
                    self.measure("mix-state \(id)", b)
                }
            }
            self.snap("mix", "page")
            self.auditMixPageVerdict()
            self.ed.pressingId = nil
            self.ed.draggingId = nil
        }
        // 混排全链（用户 2026-12-12 追加）：块级
        // 相邻逐块点进编辑（beginMdEdit 与预览
        // 点按同入口）→输入→回车/commit 完成
        // 渲染，逐块量测+快照；卡块 mix-card 除外。
        for id in ["mix-p1", "mix-h", "mix-quote",
                   "mix-callout", "mix-code",
                   "mix-math", "mix-todo",
                   "mix-table", "mix-bullet",
                   "mix-number", "mix-divider"] {
            step(0.5) {
                guard let b = self.ed.blocks.first(
                    where: { $0.id == id })
                else { self.log("mixchain \(id) missing"); return }
                self.ed.beginMdEdit(b)
                self.log("mixchain \(id) begin branch="
                    + self.ed.mdBranch(for: b)
                    + " editing="
                    + (self.ed.editingBlockId ?? "nil"))
            }
            step(0.7) {
                guard let b = self.ed.blocks.first(
                    where: { $0.id == id }) else { return }
                self.measure("mixchain \(id) edit", b)
                self.snap("mix-\(id)", "edit")
                if id != "mix-divider" {
                    self.type("丙", into: b)
                }
                self.log("mixchain \(id) typed editing="
                    + (self.ed.editingBlockId ?? "nil")
                    + " text=[\(b.text.replacingOccurrences(of: "\n", with: "⏎"))]")
            }
            step(0.9) {
                guard let b = self.ed.blocks.first(
                    where: { $0.id == id }) else { return }
                // 单行型回车完成，多行型点空行
                // commit 同收口。
                switch id {
                case "mix-p1", "mix-h", "mix-quote",
                     "mix-callout", "mix-divider":
                    self.type("\n", into: b)
                default:
                    self.ed.commitMdEdit(b)
                }
                if self.ed.editingBlockId == b.id {
                    self.ed.commitMdEdit(b)
                }
                self.log("mixchain \(id) commit editing="
                    + (self.ed.editingBlockId ?? "nil")
                    + " branch=" + self.ed.mdBranch(for: b))
            }
            step(0.8) {
                guard let b = self.ed.blocks.first(
                    where: { $0.id == id }) else {
                    self.auditMixChainVerdict(id); return }
                self.measure("mixchain \(id) render", b)
                self.snap("mix-\(id)", "render")
                self.auditMixChainVerdict(id)
            }
        }
        // 行内原子同行混排：普通文本中段 / 插入
        // quote/callout/短代码/公式，续打普通
        // 文本、回车完成渲染，逐型快照。
        for act in ["quote", "callout",
                    "codeBlock", "formula"] {
            step(0.8) {
                self.ed.blocks = [
                    self.para("am-anchor", "上行对照甲"),
                    self.para("am-target",
                              "前文甲/后文乙"),
                    self.para("am-below", "下行对照乙"),
                ]
                self.ed.editingBlockId = nil
                self.ed.focusBlockId = "am-target"
                let b = self.target()
                self.ed.updateSlash(
                    for: b,
                    selUTF16: NSRange(location: 4,
                                      length: 0),
                    caretX: nil)
                self.log("atommix \(act) slashOpen="
                    + (self.ed.slashBlockId ?? "nil"))
                self.ed.applySlash(act)
            }
            step(0.9) {
                let b = self.target()
                self.measure("atommix \(act) insert", b)
                self.snap("atommix-\(act)", "insert")
                self.type(act == "formula" ? "y^2" : "续打丙", into: b)
                self.log("atommix \(act) typed editing="
                    + (self.ed.editingBlockId ?? "nil")
                    + " text=[\(b.text)]")
            }
            step(0.9) {
                let b = self.target()
                self.type("\n", into: b)
                if self.ed.editingBlockId == b.id {
                    self.ed.commitMdEdit(b)
                }
                self.measure("atommix \(act) render", b)
                self.snap("atommix-\(act)", "render")
            }
            step(0.6) {
                let b = self.target()
                self.ed.beginMdEdit(b)
                self.measure("atommix \(act) reedit", b)
                self.snap("atommix-\(act)", "reedit")
                self.ed.commitMdEdit(b)
                self.auditAtomMixVerdict(act)
            }
        }
    }

    // ── 全对混排矩阵（2026-12-12 用户定规）──
    // 文本×24 项中段插入 + 块×块二次插入代表对
    // （原子×原子/行内×原子/原子×forge 压平面/
    // 公式×原子），逐对量测+快照，kind/branch/
    // text 入账判样式面与编辑入口。
    func matrixReset(_ text: String) {
        ed.blocks = [para("am-anchor", "上行对照甲"),
                     para("am-target", text),
                     para("am-below", "下行对照乙")]
        ed.editingBlockId = nil
        ed.focusBlockId = "am-target"
        ed.pressingId = nil
        ed.draggingId = nil
    }
    func matrixInsert(_ act: String, at: Int) {
        let b = target()
        ed.updateSlash(for: b,
            selUTF16: NSRange(location: at, length: 0),
            caretX: nil)
        log("matrix \(act) slashOpen="
            + (ed.slashBlockId ?? "nil"))
        ed.applySlash(act)
        if act == "link" {
            _ = ed.applyLink(url: "https://example.com/a")
        }
    }
    func planMatrix() {
        let acts = ["heading1", "heading2", "heading3",
            "paragraph", "quote", "callout", "todo",
            "bulletList", "numberList", "codeBlock",
            "mathBlock", "table", "divider", "bold",
            "italic", "highlight", "hashtag", "code",
            "strikethrough", "formula", "link",
            "imageTextRow", "image", "gallery"]
        for act in acts {
            step(0.7) { self.matrixReset("前文甲/后文乙") }
            step(0.7) { self.matrixInsert(act, at: 4) }
            step(0.9) {
                let b = self.target()
                self.measure("matrix text-x-\(act) insert", b)
                self.snap("matrix-\(act)", "insert")
                self.type(act == "formula" ? "y^2" : "续丙", into: b)
            }
            step(0.9) {
                let b = self.target()
                self.type("\n", into: b)
                if self.ed.editingBlockId == b.id {
                    self.ed.commitMdEdit(b)
                }
                self.measure("matrix text-x-\(act) render", b)
                self.snap("matrix-\(act)", "render")
                self.log("matrix text-x-\(act) blocks="
                    + self.ed.blocks.map { $0.type }
                        .joined(separator: ","))
            }
            step(0.6) {
                let b = self.target()
                self.ed.beginMdEdit(b)
                self.measure("matrix text-x-\(act) reedit", b)
                self.snap("matrix-\(act)", "reedit")
                self.ed.commitMdEdit(b)
                self.auditMatrixVerdict(act)
            }
        }
        // 块×块：先插 first 于中段，再于段首二次
        // 斜杠插 second（段首加 /），判既有面保真。
        let pairs: [(String, String)] = [
            ("quote", "callout"), ("callout", "codeBlock"),
            ("codeBlock", "quote"), ("bold", "quote"),
            ("quote", "bold"), ("formula", "quote"),
            ("quote", "formula"), ("quote", "heading1"),
            ("quote", "todo"), ("callout", "table"),
            ("codeBlock", "mathBlock"), ("hashtag", "callout"),
        ]
        for (first, second) in pairs {
            step(0.7) { self.matrixReset("前文甲/后文乙") }
            step(0.7) { self.matrixInsert(first, at: 4) }
            step(0.9) {
                let b = self.target()
                // 段首二次插入：前置 / 后开会话。
                b.text = "/" + b.text
                b.runs = [["text": "/"]] + b.runs
                self.matrixInsert(second, at: 1)
                self.measure("matrix \(first)-x-\(second) insert", b)
                self.snap("matrix-\(first)-x-\(second)", "insert")
            }
            step(0.9) {
                let b = self.target()
                self.type("\n", into: b)
                if self.ed.editingBlockId == b.id {
                    self.ed.commitMdEdit(b)
                }
                self.measure("matrix \(first)-x-\(second) render", b)
                self.snap("matrix-\(first)-x-\(second)", "render")
                self.auditMatrixPairVerdict(first, second)
            }
        }
    }

}

extension AuditMdRunner { // sel-pingpong：真机 08-04 形态，13字普通末段下方真tap新建空段→真tap回caret13，乒乓计数 workflow 读 diag 定性。
    func planSelPingpong() {
        func dump() { let d = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]; try? lines.joined(separator: "\n").write(to: d.appendingPathComponent("audit-md-\(scene).txt"), atomically: true, encoding: .utf8) }
        step(0.9) { self.ed.wantsInitialFocus = false; self.ed.blocks = [self.para("sp-plain", "普通文本段落甲乙丙丁戊己庚")]; self.ed.editingBlockId = nil; self.ed.focusBlockId = nil; UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
        stepWait(10, { guard let tv = self.ed.tvForBlock("sp-plain"), let rc = tv.delegate as? RunCoordinator else { return false }; return rc.segmentFrames["sp-plain"] != nil && tv.window != nil }) { ok in
            guard ok, let tv = self.ed.tvForBlock("sp-plain"), let rc = tv.delegate as? RunCoordinator, let f = rc.segmentFrames["sp-plain"] else { self.log("selping FAIL no-tv"); dump(); return }
            let w = tv.convert(f, to: nil)
            self.log("selping target below x=\(Int(w.midX)) y=\(Int(w.maxY + 90))")
            self.snap("selping", "before"); dump() }
        var plainStableY: CGFloat = -1, plainStableTicks = 0
        stepWait(120, {
            guard self.ed.editingBlockId != nil, self.ed.editingBlockId != "sp-plain",
                  let tv = self.ed.tvForBlock("sp-plain"), let rc = tv.delegate as? RunCoordinator,
                  let f = rc.segmentFrames["sp-plain"] else { return false }
            let y = tv.convert(f, to: nil).midY
            if abs(y - plainStableY) <= 1 { plainStableTicks += 1 } else { plainStableY = y; plainStableTicks = 0 }
            return plainStableTicks >= 4 // 帧稳 4 拍再发布，reveal 滚动中坐标必陈旧
        }) { ok in
            guard ok, let tv = self.ed.tvForBlock("sp-plain"), let rc = tv.delegate as? RunCoordinator, let f = rc.segmentFrames["sp-plain"] else { self.log("selping FAIL no-plain-after-below"); dump(); return }
            let w = tv.convert(f, to: nil); var caretX = w.maxX - 4
            if let pos = tv.position(from: tv.beginningOfDocument, offset: 13) { caretX = tv.convert(tv.caretRect(for: pos), to: nil).minX - 4 }
            self.log("selping target plain x=\(Int(caretX)) y=\(Int(w.midY)) seg=\(self.fmt(w.minX)),\(self.fmt(w.minY)),\(self.fmt(w.width))x\(self.fmt(w.height))")
            dump() }
        var selPollTick = 0
        stepWait(120, {
            selPollTick += 1
            if selPollTick % 4 == 0 {
                self.log("selping poll edit=\(self.ed.editingBlockId ?? "nil") focus=\(self.ed.focusBlockId ?? "nil") sel=\(self.ed.tvForBlock("sp-plain")?.selectedRange.location ?? -1) blocks=\(self.ed.blocks.map(\.id).joined(separator: ","))")
                dump()
            }
            return self.ed.editingBlockId == "sp-plain"
        }) { _ in
            self.log("selping \(self.ed.editingBlockId == "sp-plain" ? "PASS settled" : "FAIL not-settled") edit=\(self.ed.editingBlockId ?? "nil")")
            self.snap("selping", "after"); dump() } } }
#endif

// 撤销补齐量测景（fix_ios_undo_blocks）：逐型
// 插入/删除/面板编辑/卡片直改/背景 → undo →
// redo 往返对账，仅 sim 编入。
import Foundation
import SwiftUI
import UIKit

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    func openUndoBlocksScene() {
        let runner = UndoBlocksRunner(library: library)
        UndoBlocksRunner.retained = runner
        runner.start { ed in
            nav.editorHost.pushEditor(
                ed, kind: "open") { item in
                openLinkedMemo(item)
            }
        }
    }
}

final class UndoBlocksRunner {
    static var retained: UndoBlocksRunner?
    let library: Library
    var ed: EditorModel!
    var lines: [String] = []
    var fails = 0

    init(library: Library) { self.library = library }

    func log(_ s: String) {
        lines.append(s)
        DiagLog.shared.log(.info, "AUDITUNDO " + s)
    }

    func check(_ name: String, _ ok: Bool) {
        if !ok { fails += 1 }
        log("\(name) \(ok ? "PASS" : "FAIL")")
    }

    func types() -> [String] {
        ed.blocks.map { $0.type }
    }

    func start(push: (EditorModel) -> Void) {
        let para = BlockState(node: [
            "id": "ub-para", "type": "paragraph",
            "children": [["text": "plain"]]])
        let card = BlockState(node: [
            "id": "ub-card", "type": "imageTextRow",
            "text": "card-old", "children": []])
        let item = MemoItem(
            id: "sim-undo-blocks", title: "undo-blocks",
            pinned: false, createdAt: Clock.isoNow(),
            updatedAt: Clock.isoNow(),
            blocks: [para, card])
        ed = EditorModel(item: item, library: library)
        push(ed)
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.5) { self.run() }
    }

    func run() {
        // 1 附件块插入 undo/redo
        ed.addAttachmentBlock(fileId: "f1",
                              name: "a.txt", size: 3)
        check("attach-insert",
              types().contains("attachment"))
        ed.undo()
        check("attach-undo",
              !types().contains("attachment"))
        ed.redo()
        check("attach-redo",
              types().contains("attachment"))
        ed.undo()

        // 2 块删除 undo/redo（拾起/菜单删除同单点）
        if let card = ed.blocks.first(
            where: { $0.id == "ub-card" }) {
            ed.deleteBlock(card)
        }
        check("card-delete",
              !ed.blocks.contains { $0.id == "ub-card" })
        ed.undo()
        check("card-delete-undo",
              ed.blocks.contains { $0.id == "ub-card" })
        ed.redo()
        check("card-delete-redo",
              !ed.blocks.contains { $0.id == "ub-card" })
        ed.undo()

        // 3 卡片 sheet 直改 node（无显式 pushHistory，
        // 统一事务基线捕获）
        if let card = ed.blocks.first(
            where: { $0.id == "ub-card" }) {
            card.node["text"] = "card-new"
            card.text = "card-new"
            ed.scheduleSave()
        }
        ed.undo()
        check("card-direct-undo",
              ed.blocks.first { $0.id == "ub-card" }?
                .node["text"] as? String == "card-old")
        ed.redo()
        check("card-direct-redo",
              ed.blocks.first { $0.id == "ub-card" }?
                .node["text"] as? String == "card-new")

        // 4 原子面板编辑 undo/redo
        if let para = ed.blocks.first(
            where: { $0.id == "ub-para" }) {
            let atom = BlockState.makeInlineAtom(
                type: "quote", text: "quote-old")
            para.runs = [["text": "x"],
                         BlockState.inlineAtomRun(atom)]
            para.text = "x\u{FFFC}"
            para.nodeVersion += 1
            ed.scheduleSave()
            ed.openAtomEdit(block: para, atom: atom)
            ed.atomEdit?.draft = "quote-new"
            ed.commitAtomEdit()
        }
        ed.undo()
        check("atom-panel-undo",
              ed.blocks.first { $0.id == "ub-para" }?
                .expandedText.contains("quote-old") == true)
        ed.redo()
        check("atom-panel-redo",
              ed.blocks.first { $0.id == "ub-para" }?
                .expandedText.contains("quote-new") == true)

        // 5 背景色 undo/redo（快照全集）
        ed.applyBgSheetColor("#FF0000", src: "sim")
        check("bg-set", ed.bgColor == "#FF0000")
        ed.undo()
        check("bg-undo", ed.bgColor == nil)
        ed.redo()
        check("bg-redo", ed.bgColor == "#FF0000")

        // 6 斜杠令牌整块撤销（线 BM）：令牌逐字
        // 键入（间隔 >600ms 爆发窗、中间态各成返
        // 回点）后斜杠插入原子——一次撤销须整块
        // 退回令牌前态（不回「/」令牌态、不逐字
        // 退），重做整块回来。真键入路（tv.insert-
        // Text 经 shouldChange 馈入 + didChange
        // 同步），非模型直写。
        let slashPara = BlockState(node: [
            "id": "ub-slash", "type": "paragraph",
            "children": [["text": "ab"]]])
        ed.blocks.append(slashPara)
        ed.editingBlockId = "ub-slash"
        ed.focusBlockId = "ub-slash"
        ed.pendingCaretOffset = 2
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.9) {
            guard let tv = self.ed.tvForBlock(
                "ub-slash") else {
                self.check("slash-whole-tv", false)
                self.finish()
                return
            }
            tv.becomeFirstResponder()
            tv.selectedRange = NSRange(
                location: tv.textStorage.length,
                length: 0)
            // 直写 append 的落盘捕获先行结算（基线
            // 推进到含 ub-slash 的当前态），深度基
            // 线只量令牌序列本身、不混入场景直写
            // 的捕获步。
            self.ed.saveNow()
            let depth0 = self.ed.history.undoDepth
            tv.insertText("/")
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.75) {
                tv.insertText("q")
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.75) {
                    tv.insertText("u")
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.4) {
                        self.ed.applySlash("quote")
                        let para = self.ed.blocks
                            .first {
                                $0.id == "ub-slash"
                            }
                        let hasAtom = para?.runs
                            .contains {
                                $0["_atom"] != nil
                            } == true
                        self.check(
                            "slash-whole-insert",
                            hasAtom)
                        // 整块边界恰一步：令牌逐字入
                        // 的中间返回点整组弹出、剥离
                        // 态返回点居顶（与首键返回点
                        // 同键去重），深度恒 base+1；
                        // 栈内 ub-slash 文本序列留痕
                        // 供判读。
                        let stackTexts = self.ed
                            .history.undoStack.map {
                                entry -> String in
                                let units = EditorModel
                                    .payloadTextUnits(
                                        entry.payload)
                                return units["ub-slash"]
                                    ?? "∅"
                            }
                        self.log("slash-whole-depth"
                            + " actual=\(self.ed.history.undoDepth)"
                            + " base=\(depth0)"
                            + " stack=\(stackTexts.joined(separator: "|"))")
                        self.check(
                            "slash-whole-depth",
                            self.ed.history
                                .undoDepth
                                == depth0 + 1)
                        self.ed.undo()
                        let afterUndo = self.ed
                            .blocks.first {
                                $0.id == "ub-slash"
                            }
                        self.check(
                            "slash-whole-undo",
                            afterUndo?.text == "ab")
                        // 二次撤销不得复活令牌态：再
                        // 退一步应回令牌序列之前（场
                        // 景直写 append 的捕获步，块
                        // 消失），永不回「/qu」中间
                        // 态。
                        self.ed.undo()
                        let afterUndo2 = self.ed
                            .blocks.first {
                                $0.id == "ub-slash"
                            }
                        self.check(
                            "slash-whole-undo2",
                            afterUndo2 == nil
                                || !(afterUndo2?
                                    .text
                                    .contains("/")
                                    ?? true))
                        self.ed.redo()
                        self.ed.redo()
                        let afterRedo = self.ed
                            .blocks.first {
                                $0.id == "ub-slash"
                            }
                        self.check(
                            "slash-whole-redo",
                            afterRedo?.runs.contains {
                                $0["_atom"] != nil
                            } == true)
                        self.finish()
                    }
                }
            }
        }
    }

    func finish() {
        log("DONE fails=\(fails)")
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? lines.joined(separator: "\n").write(
            to: dir.appendingPathComponent(
                "audit-undo-blocks.txt"),
            atomically: true, encoding: .utf8)
        SimScene.markReady("undo-blocks", after: 0.5)
    }
}

// 原子输入态溢出景（fix_ios_atom_input_
// overflow）：四面型骨架单行起打长文本至
// 折行，打字同拍量面层 vs 段帧——面宽须
// 包住文本右缘+右内距（封顶容器）、面高
// 包住段高、光标在面内。同拍量测不给
// layoutSubviews 掩盖面层滞后。
extension AuditMdRunner {
    func planAtomInputOverflow() {
        let cases: [(String, String)] = [
            ("quote", "> short"),
            ("callout", "> [!note] short"),
            ("code", "```\nlet a"),
            ("math", "$$x"),
        ]
        let long = " I'm going back hhjkhhhjijhh"
            + " abcdefghijklmnopqrstuvwxyz"
            + " 0123456789 longlonglong"
        for (kind, seed) in cases {
            step(0.9) {
                self.ed.blocks = [
                    self.para("am-anchor", "anchor above"),
                    self.para("am-target", seed),
                    self.para("am-below", "below line"),
                ]
                self.ed.beginMdEdit(self.target())
            }
            step(0.9) {
                let b = self.target()
                self.type(long, into: b)
                // 同拍量测：type 返回即量，不等
                // 下一布局拍。
                var pass = false
                var detail = "notv"
                if let tv = self.ed.tvForBlock(b.id),
                   let rc = tv.delegate
                       as? RunCoordinator,
                   let seg = rc.segmentFrames[b.id],
                   let face = rc.faceLayers[b.id] {
                    let wantW = min(
                        tv.bounds.width,
                        seg.maxX + T.mdFacePadH)
                    let caretX = tv.selectedTextRange
                        .map {
                            tv.caretRect(for: $0.end)
                                .maxX
                        } ?? -1
                    pass = face.frame.width
                            >= wantW - 1
                        && face.frame.height
                            >= seg.height - 1
                        && caretX
                            <= face.frame.maxX + 1
                    detail = "faceW="
                        + "\(self.fmt(face.frame.width))"
                        + " wantW=\(self.fmt(wantW))"
                        + " segMaxX="
                        + "\(self.fmt(seg.maxX))"
                        + " tvW="
                        + "\(self.fmt(tv.bounds.width))"
                        + " faceH="
                        + "\(self.fmt(face.frame.height))"
                        + " segH="
                        + "\(self.fmt(seg.height))"
                        + " caretX="
                        + "\(self.fmt(caretX))"
                }
                self.log("atom-overflow \(kind) "
                    + "\(pass ? "PASS" : "FAIL") "
                    + detail)
                self.measure(
                    "atom-overflow \(kind)", b)
                self.snap("atom-overflow", kind)
            }
        }
    }
}

// ── 全选全篇量测景（线 N，2026-12-22）──
// 混合块篇（表格/公式/分隔 MD 预览、代码、
// MD 列表组、真列表、图片原子夹普通段）：
// ①普通段起手 selectAll 复制逐块完整且文
// 档序；②全选离开（辞焦+saveNow）重开逐
// 字完整零副作用；③全选删除文本清空、图
// 片原子存活，撤销逐字恢复、重做再清空；
// ④代码起手渐进（首按限本块、再按全篇，
// Web 线 M 口径）。断言认剪贴板/块签名行
// 为，不认内部选区字段。与 undo-blocks 同
// 文件（构建清单已在位、免 273 处清单扩散）。
extension ListView {
    func openSelectAllDocScene() {
        let runner = SelectAllDocRunner(
            library: library)
        SelectAllDocRunner.retained = runner
        runner.start { ed in
            nav.editorHost.pushEditor(
                ed, kind: "open") { item in
                openLinkedMemo(item)
            }
        }
    }
}

final class SelectAllDocRunner {
    static var retained: SelectAllDocRunner?
    let library: Library
    var ed: EditorModel!
    var lines: [String] = []
    var fails = 0
    var passes = 0

    /// 逐块标记（文档序）：复制完整性与序的
    /// 判据单源，夹具文本与断言共用。
    static let marks = [
        "混合表格甲", "混合普通首段", "混合公式甲",
        "混合代码甲", "混合列表甲", "混合列表乙",
        "混合真列表甲", "混合真列表乙",
        "混合普通末段",
    ]

    init(library: Library) { self.library = library }

    func log(_ s: String) {
        lines.append(s)
        DiagLog.shared.log(.info, "AUDITSELALL " + s)
    }

    func check(_ name: String, _ ok: Bool,
               _ detail: String = "") {
        if ok { passes += 1 } else { fails += 1 }
        log("selall \(name) \(ok ? "PASS" : "FAIL")"
            + (detail.isEmpty ? "" : " " + detail))
    }

    /// 块签名：型 + 展开文本（列表逐项），
    /// 逐字对账面（离开/撤销/重开共用）。
    func signature(_ blocks: [BlockState]) -> String {
        blocks.map { b in
            if b.isList {
                return b.type + "["
                    + b.itemStates.map(\.expandedText)
                        .joined(separator: "|") + "]"
            }
            return b.type + ":" + b.expandedText
        }.joined(separator: "\n")
    }

    func para(_ id: String, _ text: String)
        -> BlockState {
        BlockState(node: [
            "id": id, "type": "paragraph",
            "children": [["text": text]]])
    }

    func start(push: (EditorModel) -> Void) {
        let list = BlockState(node: [
            "id": "sa-x-list", "type": "bulleted-list",
            "children": [
                ["id": "sa-x-ti1", "type": "list-item",
                 "children": [["text": "混合真列表甲"]]],
                ["id": "sa-x-ti2", "type": "list-item",
                 "children": [["text": "混合真列表乙"]]],
            ]])
        let code = BlockState(node: [
            "id": "sa-x-code", "type": "codeBlock",
            "children": [["text": "const 混合代码甲 = 1;"]]])
        let img = BlockState(node: [
            "id": "sa-x-img", "type": "image",
            "attrs": ["fileId": ""], "children": []])
        let item = MemoItem(
            id: "sim-select-all-doc",
            title: "select-all-doc",
            pinned: false, createdAt: Clock.isoNow(),
            updatedAt: Clock.isoNow(),
            blocks: [
                para("sa-x-table",
                     "| 混合表头甲 | 混合表头乙 |\n"
                     + "| --- | --- |\n"
                     + "| 混合表格甲 | 混合表格乙 |"),
                para("sa-x-p1", "混合普通首段文字"),
                para("sa-x-formula",
                     "$$\n\\text{混合公式甲}=x^2\n$$"),
                code,
                para("sa-x-li1", "- 混合列表甲"),
                para("sa-x-li2", "- 混合列表乙"),
                list,
                para("sa-x-divider", "---"),
                img,
                para("sa-x-p2", "混合普通末段文字"),
            ])
        // 夹具先入 memos 镜像（真实新建篇同路）：
        // persist 只更新已在镜像的项、不入新篇，
        // 不入库则离开重开恒 memo-missing（首轮
        // 50968635850 实证），与全选机制无关。
        library.memos.insert(item, at: 0)
        library.touchMemos()
        ed = EditorModel(item: item, library: library)
        push(ed)
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.8) { self.run() }
    }

    func focusTV(_ id: String) -> EditorTextView? {
        ed.editingBlockId = id
        ed.focusBlockId = id
        ed.pendingCaretOffset = 1
        guard let tv = ed.tvForBlock(id) else {
            return nil
        }
        tv.becomeFirstResponder()
        tv.selectedRange = NSRange(location: 1,
                                   length: 0)
        return tv
    }

    func clipMarksOK(_ clip: String) -> Bool {
        var pos = clip.startIndex
        for m in Self.marks {
            guard let r = clip.range(
                of: m, range: pos..<clip.endIndex)
            else { return false }
            pos = r.upperBound
        }
        return clip.contains("---")
    }

    func run() {
        ed.saveNow()
        let initial = signature(ed.blocks)
        let types = ed.blocks.map(\.type)
            .joined(separator: ",")
        log("initial blocks=\(ed.blocks.count) "
            + "types=\(types)")
        guard let tv = focusTV("sa-x-p1") else {
            check("p1-tv", false, "not registered")
            finish()
            return
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.6) {
            self.stepSelectCopy(initial)
        }
    }

    func stepSelectCopy(_ initial: String) {
        guard let tv = ed.tvForBlock("sa-x-p1")
        else {
            check("p1-tv-alive", false)
            finish()
            return
        }
        tv.becomeFirstResponder()
        UIPasteboard.general.string = ""
        tv.selectAll(nil)
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.5) {
            tv.copy(nil)
            let clip = UIPasteboard.general.string
                ?? ""
            // 单轨呈现锁：全篇态系统选区全宿主
            // 全选、虚拟覆盖轨退役。
            let tvNow = self.ed.tvForBlock("sa-x-p1")
            self.check(
                "single-track-paint",
                self.ed.docSelectAll
                    && tvNow?.selectedRange.length
                        == tvNow?.textStorage.length
                    && (tvNow?.textStorage.length ?? 0) > 0,
                "doc=\(self.ed.docSelectAll) sel="
                    + "\(tvNow?.selectedRange.length ?? -1)")
            // 方案 A 承载绘制锁：MD 预览承载全
            // 篇态可选+全长选区（骨架块绘蓝），
            // 非空承载至少一枚在册。
            let carriers = self.ed.mdCarrierSnapshot()
            let liveCarriers = carriers.filter {
                $0.textLen > 0
            }
            self.check(
                "md-carrier-paint",
                !liveCarriers.isEmpty
                    && liveCarriers.allSatisfy {
                        $0.selectable
                            && $0.selLen == $0.textLen
                    },
                "carriers=\(carriers.count) live="
                    + "\(liveCarriers.count)")
            // 非焦点宿主补绘锁（211 真机下半未
            // 绘蓝）：末段宿主非焦点、全长补绘
            // 色在位；焦点宿主不叠涂。
            let tailTV = self.ed.tvForBlock("sa-x-p2")
            self.check(
                "nonfocus-host-paint",
                tailTV != nil
                    && tailTV?.isFirstResponder
                        == false
                    && tailTV?.docPaintOn == true
                    && tvNow?.docPaintOn == false,
                "tailPaint="
                    + "\(tailTV?.docPaintOn ?? false)")
            // 全篇块载荷锁：复制写 v2 块列，
            // 解码块数与文档块数逐字同。
            let payloadNodes = ClipboardInlines
                .readPasteboardBlocks()
            self.check(
                "doc-copy-blocks-payload",
                payloadNodes?.count
                    == self.ed.blocks.count,
                "payload="
                    + "\(payloadNodes?.count ?? -1)"
                    + " blocks=\(self.ed.blocks.count)")
            self.check(
                "mixed-copy-complete-ordered",
                self.clipMarksOK(clip),
                "clipLen=\(clip.count) clip="
                + clip.replacingOccurrences(
                    of: "\n", with: "⏎"))
            // 残留清除锁：原生选区塌缩即撤虚拟
            // 高亮并恢复 tint（207 浅蓝残留）。
            tvNow?.selectedRange = NSRange(
                location: 0, length: 0)
            self.ed.noteNativeSelection(length: 0)
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.3) {
                self.check(
                    "collapse-clears-highlight",
                    !self.ed.docSelectAll,
                    "doc=\(self.ed.docSelectAll)")
                // 清态基态恢复锁：非基态交互承载
                // 清态后不可选、选区塌缩无残留。
                let after = self.ed.mdCarrierSnapshot()
                self.check(
                    "md-carrier-restore",
                    after.allSatisfy {
                        $0.selLen == 0
                            && ($0.baseInteractive
                                || !$0.selectable)
                    },
                    "carriers=\(after.count)")
                self.stepLeave(initial)
            }
        }
    }

    /// 全选离开：辞焦 + saveNow（onDisappear
    /// 同单点），等防抖窗后签名逐字 + 落盘
    /// 回读重构模型签名逐字。
    func stepLeave(_ initial: String) {
        ed.tvForBlock("sa-x-p1")?
            .resignFirstResponder()
        ed.saveNow()
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.0) {
            let now = self.signature(self.ed.blocks)
            self.check("leave-verbatim",
                       now == initial,
                       now == initial ? ""
                       : "now=" + now.replacingOccurrences(
                           of: "\n", with: "⏎"))
            var reopenOK = false
            var reopenDetail = "memo-missing"
            if let memo = self.library.memos.first(
                where: { $0.id == "sim-select-all-doc" }) {
                let ed2 = EditorModel(
                    item: memo, library: self.library)
                let sig2 = self.signature(ed2.blocks)
                reopenOK = sig2 == initial
                reopenDetail = reopenOK ? ""
                    : "sig=" + sig2.replacingOccurrences(
                        of: "\n", with: "⏎")
            }
            self.check("reopen-verbatim", reopenOK,
                       reopenDetail)
            self.stepDeleteUndo(initial)
        }
    }

    func stepDeleteUndo(_ initial: String) {
        guard let tv = focusTV("sa-x-p1") else {
            check("p1-tv-delete", false)
            finish()
            return
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.6) {
            tv.becomeFirstResponder()
            tv.selectAll(nil)
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.5) {
                tv.deleteBackward()
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.8) {
                    let sig = self.signature(
                        self.ed.blocks)
                    let marksGone = Self.marks
                        .allSatisfy { !sig.contains($0) }
                    let imgAlive = self.ed.blocks
                        .contains { $0.type == "image" }
                    self.check(
                        "delete-text-clear-atom-alive",
                        marksGone && imgAlive,
                        "marksGone=\(marksGone) "
                        + "img=\(imgAlive) sig="
                        + sig.replacingOccurrences(
                            of: "\n", with: "⏎"))
                    self.ed.undo()
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.8) {
                        let sigU = self.signature(
                            self.ed.blocks)
                        self.check(
                            "undo-restores-verbatim",
                            sigU == initial,
                            sigU == initial ? ""
                            : "sig=" + sigU
                                .replacingOccurrences(
                                    of: "\n",
                                    with: "⏎"))
                        self.ed.redo()
                        DispatchQueue.main.asyncAfter(
                            deadline: .now() + 0.8) {
                            let sigR = self.signature(
                                self.ed.blocks)
                            let goneR = Self.marks
                                .allSatisfy {
                                    !sigR.contains($0)
                                }
                            self.check(
                                "redo-clears-again",
                                goneR
                                && self.ed.blocks
                                    .contains {
                                        $0.type
                                            == "image"
                                    })
                            self.ed.undo()
                            DispatchQueue.main
                                .asyncAfter(
                                deadline: .now()
                                    + 0.8) {
                                self.stepCodeProgressive()
                            }
                        }
                    }
                }
            }
        }
    }

    /// 代码块渐进：首按限本块（复制只有代码、
    /// 无普通段），再按扩全篇（复制逐块完整）。
    func stepCodeProgressive() {
        guard let tv = focusTV("sa-x-code") else {
            check("code-tv", false, "not registered")
            finish()
            return
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.6) {
            tv.becomeFirstResponder()
            tv.selectedRange = NSRange(location: 2,
                                       length: 0)
            tv.selectAll(nil)
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.5) {
                UIPasteboard.general.string = ""
                tv.copy(nil)
                let clip1 = UIPasteboard.general
                    .string ?? ""
                self.check(
                    "code-first-local",
                    clip1.contains("混合代码甲")
                    && !clip1.contains("混合普通首段")
                    && !clip1.contains("混合普通末段"),
                    "clip=" + clip1
                        .replacingOccurrences(
                            of: "\n", with: "⏎"))
                tv.selectAll(nil)
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.5) {
                    UIPasteboard.general.string = ""
                    tv.copy(nil)
                    let clip2 = UIPasteboard.general
                        .string ?? ""
                    self.check(
                        "code-second-full-doc",
                        self.clipMarksOK(clip2),
                        "clipLen=\(clip2.count)")
                    self.finish()
                }
            }
        }
    }

    func finish() {
        log("DONE fails=\(fails) passes=\(passes) "
            + "checks=\(fails + passes)")
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? lines.joined(separator: "\n").write(
            to: dir.appendingPathComponent(
                "audit-md-select-all-doc.txt"),
            atomically: true, encoding: .utf8)
        SimScene.markReady("select-all-doc",
                           after: 0.5)
    }
}
#endif

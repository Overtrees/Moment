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
        // 波0 三指系统投递景：开关开正文面
        // .default、关 .none（自研单主）；
        // route 分责认静态锁 425。负对照：
        // 开态仍 .none 即系统投递未接通。
        let protoTV = EditorTextView()
        SystemUndoGestureGate.set(true)
        check("system-undo-proto-on",
              protoTV.editingInteractionConfiguration
                == .default)
        SystemUndoGestureGate.set(false)
        check("system-undo-proto-off",
              protoTV.editingInteractionConfiguration
                == .none
              && !SystemUndoGestureGate.on)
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
        planTailFaceOverflow()
    }
}

// ── 全选游程量测景（线 N，2026-12-22）──
// 混合块篇（表格/公式/分隔 MD 预览、代码、
// MD 列表组、真列表、图片原子夹普通段）。
// 现行口径（用户 17:57 裁定、213 真机通过）：
// 全选只认焦点游程，视觉=手柄区=复制区，
// 跨宿主骨架/卡/图不绘蓝属预期非丢块。
// ①普通段起手 selectAll 只复制焦点游程，
// 跨宿主标记全不在剪贴板（负对照）；②全
// 选离开（辞焦+saveNow）重开逐字完整零副
// 作用；③全选删除只清焦点游程，跨宿主块
// 与图片原子存活，撤销逐字恢复、重做再只
// 清游程；④代码起手两按均限本块。断言认
// 剪贴板/块签名行为，不认内部选区字段。
// 与 undo-blocks 同文件（构建清单已在位）。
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

    /// 逐块标记（文档序）：焦点游程标记与跨
    /// 宿主负对照标记的判据单源，夹具文本与
    /// 断言共用。除焦点首段外均为跨宿主标记：
    /// 复制/删除后不在场即误扩全篇，在场即
    /// 游程口径成立（预期非丢块）。
    static let marks = [
        "混合表格甲", "混合普通首段", "混合公式甲",
        "混合代码甲", "混合列表甲", "混合列表乙",
        "混合真列表甲", "混合真列表乙",
        "混合普通末段",
        "多段剪切甲段", "多段剪切丙段",
        "卡隔上段", "卡隔提示", "卡隔下段", "卡隔下尾",    ]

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
                // 多段同游程（243 全选剪切复活
                // 景）：代码宿主隔断后连续三段含
                // 行内原子，全选剪切/删除/粘贴
                // 覆打跨段面。
                BlockState(node: [
                    "id": "sa-x-msep",
                    "type": "codeBlock",
                    "children": [
                        ["text": "分隔代码"]]]),
                para("sa-x-m1", "多段剪切甲段文字"),
                BlockState(node: [
                    "id": "sa-x-m2",
                    "type": "paragraph",
                    "children": [
                        ["text": "多段乙段"],
                        ["id": "sa-x-m2q",
                         "type": "quote",
                         "children": [
                            ["text": "引文乙"]]],
                        ["text": "续文"],
                    ]]),
                para("sa-x-m3", "多段剪切丙段文字"),
                // 卡隔断形态（246 真机：上文本+卡段+下文本同游程，全选复制含卡上文本而手柄只在卡下区）
                BlockState(node: ["id": "sa-x-csep", "type": "codeBlock",
                    "children": [["text": "卡隔分隔"]]]),
                para("sa-x-cup", "卡隔上段文字"),
                BlockState(node: ["id": "sa-x-card", "type": "callout",
                    "calloutType": "info", "children": [["text": "卡隔提示文字"]]]),
                para("sa-x-clow", "卡隔下段文字"),
                BlockState(node: ["id": "sa-x-clow2", "type": "paragraph",
                    "children": [["text": "卡隔下尾"],
                        ["id": "sa-x-clow2q", "type": "quote",
                         "children": [["text": "下尾引文"]]],
                        ["text": "续文"],
                        // 行内卡型原子混排（249 真机：段内原子切界致行末全选只覆盖最近原子、文本行全选止于混排首原子）
                        ["id": "sa-x-clow2m", "type": "mathBlock",
                         "children": [["text": "混排公式"]]],
                        ["text": "混排尾文"]]]),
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

    /// 条件等待有界（263 判定：睡后断言高负载下投递未落定折叠选区 sel=15+0）。
    /// done 须带标签：双尾随闭包第二闭包无标签非法（266 判定构建步三轮红根因，
    /// primary 未覆盖景文件漏检、全模块编译才爆）。
    func waitUntil(_ left: Int = 25, _ cond: @escaping () -> Bool,
                   done: @escaping () -> Void) {
        if cond() || left == 0 { done(); return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.waitUntil(left - 1, cond, done: done) }
    }

    func focusTV(_ id: String) -> EditorTextView? {
        ed.editingBlockId = id
        ed.focusBlockId = id
        ed.pendingCaretOffset = 1
        guard let tv = ed.tvForBlock(id) else {
            return nil
        }
        tv.becomeFirstResponder()
        // 落点认段内偏移单点（251 CI：绝对
        // 偏移 1 落游程首段，卡隔断全选误认
        // 卡上段 clipLen=6 假红；pending
        // 投递未消费拍景直落须同口径）。
        let caret = tv.runCoordinator?.runMap
            .offset(blockId: id, local: 1) ?? 1
        tv.selectedRange = NSRange(location: caret,
                                   length: 0)
        return tv
    }

    /// 跨宿主标记（焦点首段之外）：复制负对
    /// 照认全不在剪贴板，删除负对照认全存活。
    static var crossHostMarks: [String] {
        marks.filter { $0 != "混合普通首段" }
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
            // 游程全选锁（17:57 裁定）：视觉=
            // 手柄区=复制区，只选焦点宿主。
            let tvNow = self.ed.tvForBlock("sa-x-p1")
            self.check(
                "run-scoped-select-all",
                !self.ed.focusSelectAllActive
                    && tvNow?.selectedRange.length
                        == tvNow?.textStorage.length
                    && (tvNow?.textStorage.length ?? 0) > 0,
                "focusAll=\(self.ed.focusSelectAllActive) sel="
                    + "\(tvNow?.selectedRange.length ?? -1)")
            self.check(
                "run-copy-scoped",
                clip.contains("混合普通首段")
                    && Self.crossHostMarks
                        .allSatisfy {
                            !clip.contains($0)
                        },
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
                    !self.ed.focusSelectAllActive,
                    "focusAll=\(self.ed.focusSelectAllActive)")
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

    /// 历史判别账（undo-restores-verbatim 真红
    /// 定因）：深度 + 栈顶/基线载荷中焦点首段
    /// 文本——区分栈空、栈顶为删除后态、恢复
    /// 后被回同步三候选。
    func histDetail(_ tag: String) -> String {
        let top = ed.history.undoStack.last.map {
            EditorModel.payloadTextUnits(
                $0.payload)["sa-x-p1"] ?? "∅"
        } ?? "none"
        let base = ed.history.baseline.map {
            EditorModel.payloadTextUnits(
                $0)["sa-x-p1"] ?? "∅"
        } ?? "none"
        return "hist[\(tag)] depth="
            + "\(ed.history.undoDepth) redo="
            + "\(ed.history.redoDepth) topP1="
            + "\(top) baseP1=\(base)"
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
                self.log(self.histDetail("pre-delete"))
                tv.deleteBackward()
                self.log(self.histDetail("post-delete"))
                // 删除必记撤销步（行为锁）：程序化
                // deleteBackward 不经 shouldChange
                // 馈入，漏斗捕获须补记返回点——深
                // 度为 0 即 undo 无步可退（真红形）。
                self.check(
                    "delete-records-undo-step",
                    self.ed.history.undoDepth >= 1,
                    self.histDetail("delete-step"))
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.8) {
                    let sig = self.signature(
                        self.ed.blocks)
                    // 游程删除锁：只清焦点首段，
                    // 跨宿主标记与图片原子全存活
                    // （负对照：误扩全篇即红）。
                    let runGone = !sig.contains(
                        "混合普通首段")
                    let crossAlive = Self
                        .crossHostMarks.allSatisfy {
                            sig.contains($0)
                        }
                    let imgAlive = self.ed.blocks
                        .contains { $0.type == "image" }
                    self.check(
                        "delete-run-scoped-cross-alive",
                        runGone && crossAlive
                            && imgAlive,
                        "runGone=\(runGone) "
                        + "crossAlive=\(crossAlive) "
                        + "img=\(imgAlive) sig="
                        + sig.replacingOccurrences(
                            of: "\n", with: "⏎"))
                    self.log(self.histDetail("pre-undo"))
                    self.ed.undo()
                    self.log(self.histDetail("post-undo"))
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 0.8) {
                        let sigU = self.signature(
                            self.ed.blocks)
                        self.check(
                            "undo-restores-verbatim",
                            sigU == initial,
                            (sigU == initial ? ""
                            : "sig=" + sigU
                                .replacingOccurrences(
                                    of: "\n",
                                    with: "⏎"))
                            + " "
                            + self.histDetail("undo-check"))
                        self.ed.redo()
                        DispatchQueue.main.asyncAfter(
                            deadline: .now() + 0.8) {
                            let sigR = self.signature(
                                self.ed.blocks)
                            let runGoneR = !sigR
                                .contains(
                                    "混合普通首段")
                            let crossAliveR = Self
                                .crossHostMarks
                                .allSatisfy {
                                    sigR.contains($0)
                                }
                            self.check(
                                "redo-run-scoped-again",
                                runGoneR
                                && crossAliveR
                                && self.ed.blocks
                                    .contains {
                                        $0.type
                                            == "image"
                                    },
                                "runGone=\(runGoneR) "
                                + "crossAlive="
                                + "\(crossAliveR)")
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

    /// 代码块两按均限本块（游程口径）：复制
    /// 只有代码、无普通段，第二按不扩全篇。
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
                        "code-second-still-local",
                        clip2.contains("混合代码甲")
                            && !clip2.contains(
                                "混合普通首段")
                            && !clip2.contains(
                                "混合普通末段"),
                        "clipLen=\(clip2.count)")
                    self.stepMultiSegCut()
                }
            }
        }
    }

    /// 多段游程全选剪切/删除/粘贴覆打
    /// （243 真机：全选剪切文本复活、光标落
    /// 首行行首）：剪切后三段标记全离模型、
    /// 剪贴板含展开文、跨宿主末段存活（负对
    /// 照）；撤销恢复；菜单 delete 同判；纯文
    /// 本粘贴覆打整段替换。
    func stepMultiSegCut() {
        guard let tv = focusTV("sa-x-m1") else {
            check("multiseg-tv", false)
            finish()
            return
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.6) {
            tv.becomeFirstResponder()
            tv.selectAll(nil)
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.5) {
                UIPasteboard.general.string = ""
                tv.cut(nil)
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.8) {
                    let sig = self.signature(
                        self.ed.blocks)
                    let clip = UIPasteboard
                        .general.string ?? ""
                    self.check(
                        "multiseg-cut-deletes",
                        !sig.contains("多段剪切甲段")
                            && !sig.contains(
                                "多段剪切丙段")
                            && !sig.contains("引文乙")
                            && sig.contains(
                                "混合普通末段"),
                        "sig=" + sig
                            .replacingOccurrences(
                                of: "\n",
                                with: "⏎"))
                    self.check(
                        "multiseg-cut-clipboard",
                        clip.contains("多段剪切甲段")
                            && clip.contains(
                                "多段剪切丙段"),
                        "clipLen=\(clip.count)")
                    self.ed.undo()
                    DispatchQueue.main
                        .asyncAfter(
                            deadline: .now()
                                + 0.8) {
                        let sigU = self.signature(
                            self.ed.blocks)
                        self.check(
                            "multiseg-cut-undo",
                            sigU.contains(
                                "多段剪切甲段")
                                && sigU.contains(
                                    "多段剪切丙段"),
                            "")
                        self.stepMultiSegDeletePaste()
                    }
                }
            }
        }
    }

    func stepMultiSegDeletePaste() {
        guard let tv = focusTV("sa-x-m1") else {
            check("multiseg-tv2", false)
            finish()
            return
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.6) {
            tv.becomeFirstResponder()
            tv.selectAll(nil)
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.5) {
                tv.delete(nil)
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.8) {
                    let sig = self.signature(
                        self.ed.blocks)
                    self.check(
                        "multiseg-menu-delete",
                        !sig.contains("多段剪切甲段")
                            && !sig.contains(
                                "多段剪切丙段")
                            && sig.contains(
                                "混合普通末段"),
                        "")
                    self.ed.undo()
                    DispatchQueue.main
                        .asyncAfter(
                            deadline: .now()
                                + 0.8) {
                        guard let tv2 = self
                            .focusTV("sa-x-m1")
                        else {
                            self.check(
                                "multiseg-tv3",
                                false)
                            self.finish()
                            return
                        }
                        tv2.becomeFirstResponder()
                        // pending 投递落定+选区非零才粘贴（263 判定折叠实证）。
                        self.waitUntil { self.ed.pendingCaretOffset == nil } done: {
                            tv2.selectAll(nil)
                            self.waitUntil { tv2.selectedRange.length > 0 } done: {
                                UIPasteboard.general.string = "粘贴替换文字"
                                tv2.paste(nil)
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                                    let sigP = self.signature(self.ed.blocks)
                                    self.check("multiseg-paste-replace",
                                        sigP.contains("粘贴替换文字")
                                            && !sigP.contains("多段剪切甲段")
                                            && !sigP.contains("多段剪切丙段")
                                            && !sigP.contains("引文乙")
                                            && sigP.contains("混合普通末段"),
                                        "sig=" + sigP.replacingOccurrences(of: "\n", with: "⏎"))
                                    self.stepMenuDeleteCollapsed()
                                }
                            }
                        }
                    }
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

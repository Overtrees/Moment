// 混排行首/加粗复现景（2026-12-14 真机 09:54，
// 178 包）：①代码/提示/样式块行首插入后该行
// 无法混排；②加粗与引用/提示/标题同行不渲染
// 显示 ** 骨架。真序列：已有长段点进编辑→真
// 键入 / 开菜单→applySlash 选单（菜单选择同
// 入口）→真键入追加/组字位→提交预览断言。
// 逐型定性 PASS/REPRODUCED/INCONCLUSIVE 写
// audit-md-mix-head-bold.txt，workflow 读定性。
import Foundation
import SwiftUI
import UIKit

#if MOMENT_SIM_SCREENSHOTS
extension AuditMdRunner {
    func mhbDump() {
        let d = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? lines.joined(separator: "\n").write(
            to: d.appendingPathComponent(
                "audit-md-\(scene).txt"),
            atomically: true, encoding: .utf8)
    }

    func mhbAtoms(_ b: BlockState) -> [String] {
        b.runs.compactMap {
            ($0["_atom"] as? [String: Any])
                .flatMap { BlockKind
                    .canonicalAtomType($0) }
        }
    }

    func mhbTarget() -> BlockState? {
        ed.blocks.first { $0.id == "mhb-target" }
    }

    func mhbState(_ tag: String) {
        guard let b = mhbTarget() else {
            log("mhb \(tag) target-missing")
            return
        }
        log("mhb \(tag) atoms="
            + mhbAtoms(b).joined(separator: ",")
            + " blocks=\(ed.blocks.count)"
            + " editing=\(ed.editingBlockId ?? "nil")"
            + " branch=\(ed.mdBranch(for: b))"
            + " kind=\(ed.mdKind(for: b))"
            + " slash=\(ed.slashBlockId ?? "nil")"
            + " text=[\(b.text.replacingOccurrences(of: "\n", with: "⏎"))]")
        mhbDump()
    }

    /// 面/属性账：段内显示串字面标记、行内标记
    /// 记账键、粗/斜/等宽 trait、描边、底色。
    func mhbMarks(_ tag: String) -> [String: Int] {
        var acc = ["lit2star": 0, "lit1star": 0,
                   "litTick": 0, "litEq": 0,
                   "markBold": 0, "markItalic": 0,
                   "markCode": 0, "traitBold": 0,
                   "traitItalic": 0, "traitMono": 0,
                   "stroke": 0, "bg": 0, "atomFace": 0]
        guard let b = mhbTarget(),
              let tv = ed.tvForBlock(b.id),
              let at0 = tv.attributedText else {
            log("mhb \(tag) marks tv=nil")
            return acc
        }
        let seg = tv.runCoordinator?.runMap
            .segment(forBlockId: b.id)?.range
            ?? NSRange(location: 0,
                       length: at0.length)
        let lo = max(0, seg.location)
        let hi = min(at0.length,
                     seg.location + seg.length)
        guard hi > lo else {
            log("mhb \(tag) marks seg-empty")
            return acc
        }
        let r = NSRange(location: lo, length: hi - lo)
        let shown = (at0.string
            as NSString).substring(with: r)
        acc["lit2star"] = shown.components(
            separatedBy: "**").count - 1
        acc["litTick"] = shown.components(
            separatedBy: "`").count - 1
        acc["litEq"] = shown.components(
            separatedBy: "==").count - 1
        let single = shown.replacingOccurrences(
            of: "**", with: "")
        acc["lit1star"] = single.components(
            separatedBy: "*").count - 1
        let at = at0
        at.enumerateAttribute(
            .momentInlineMark, in: r
        ) { v, _, _ in
            switch v as? String {
            case "bold": acc["markBold"]! += 1
            case "italic": acc["markItalic"]! += 1
            case "code": acc["markCode"]! += 1
            default: break
            }
        }
        at.enumerateAttribute(.font, in: r) { v, _, _ in
            guard let f = v as? UIFont else { return }
            let t = f.fontDescriptor.symbolicTraits
            if t.contains(.traitBold) {
                acc["traitBold"]! += 1
            }
            if t.contains(.traitItalic) {
                acc["traitItalic"]! += 1
            }
            if t.contains(.traitMonoSpace) {
                acc["traitMono"]! += 1
            }
        }
        at.enumerateAttribute(
            .strokeWidth, in: r
        ) { v, _, _ in
            if v != nil { acc["stroke"]! += 1 }
        }
        at.enumerateAttribute(
            .backgroundColor, in: r
        ) { v, _, _ in
            if v != nil { acc["bg"]! += 1 }
        }
        at.enumerateAttribute(
            Marks.atomKey, in: r
        ) { v, _, _ in
            if v != nil { acc["atomFace"]! += 1 }
        }
        log("mhb \(tag) marks "
            + acc.keys.sorted().map {
                "\($0)=\(acc[$0]!)" }
                .joined(separator: " ")
            + " shown=[\(shown.replacingOccurrences(of: "\n", with: "⏎"))]")
        mhbDump()
        return acc
    }

    func mhbReset(_ text: String? = nil) {
        ed.wantsInitialFocus = false
        if let e = ed.editingBlockId {
            ed.endEditingToPreview(e)
        }
        ed.blocks = [
            para("mhb-anchor", "上行对照甲"),
            para("mhb-target", text
                 ?? "已有长段正文甲乙丙丁戊己庚辛壬癸"
                 + "子丑寅卯辰巳午未申酉戌亥天地玄黄"
                 + "宇宙洪荒日月盈昃辰宿列张"),
            para("mhb-below", "下行对照乙"),
        ]
        ed.editingBlockId = nil
        ed.focusBlockId = nil
        ed.pressingId = nil
        ed.draggingId = nil
        UIApplication.shared.sendAction(
            #selector(UIResponder
                .resignFirstResponder),
            to: nil, from: nil, for: nil)
    }

    /// 点进已有段（beginMdEdit 与预览点按同
    /// 入口）并落 caret 至段内 offset，条件
    /// 等待编辑落定后执行 body(ok)。
    func mhbEnter(_ offset: Int,
                  text: String? = nil,
                  _ body: @escaping (Bool) -> Void) {
        step(0.9) { self.mhbReset(text) }
        stepWait(5, { self.ed.editingBlockId == nil }) { _ in
            guard let b = self.mhbTarget() else {
                body(false); return
            }
            self.ed.beginMdEdit(b)
            self.ed.focusCaretEnd = false
            self.ed.pendingCaretOffset = offset
        }
        stepWait(15, {
            self.ed.editingBlockId == "mhb-target"
                && self.ed.tvForBlock("mhb-target")
                    != nil
        }) { ok in
            if ok { self.mhbCaret(offset) }
            body(ok)
        }
    }

    func mhbCaret(_ offset: Int) {
        guard let b = mhbTarget(),
              let tv = ed.tvForBlock(b.id) else {
            return
        }
        _ = tv.becomeFirstResponder()
        let base = tv.runCoordinator?.runMap
            .segment(forBlockId: b.id)?
            .range.location ?? 0
        let loc = min(base + offset,
                      (tv.attributedText?.length ?? 0))
        if let pos = tv.position(
            from: tv.beginningOfDocument,
            offset: loc) {
            tv.selectedTextRange = tv.textRange(
                from: pos, to: pos)
        }
    }

    func mhbCaretEnd() {
        guard let b = mhbTarget(),
              let tv = ed.tvForBlock(b.id) else {
            return
        }
        let seg = tv.runCoordinator?.runMap
            .segment(forBlockId: b.id)?.range
        let end = seg.map {
            $0.location + $0.length
        } ?? (tv.attributedText?.length ?? 0)
        _ = tv.becomeFirstResponder()
        if let pos = tv.position(
            from: tv.beginningOfDocument,
            offset: min(end,
                        (tv.attributedText?.length ?? 0))) {
            tv.selectedTextRange = tv.textRange(
                from: pos, to: pos)
        }
    }

    /// 真键入 / 开菜单→选单，条件等待菜单
    /// 打开；菜单未开记 INCONCLUSIVE 不假绿。
    func mhbSlash(_ act: String, _ tag: String,
                  _ body: @escaping (Bool) -> Void) {
        step(0.6) {
            guard let b = self.mhbTarget() else {
                body(false); return
            }
            self.type("/", into: b)
            self.mhbState("\(tag) slash-typed")
        }
        stepWait(10, {
            self.ed.slashBlockId == "mhb-target"
        }) { ok in
            self.log("mhb \(tag) menu"
                + " open=\(self.ed.slashBlockId ?? "nil")"
                + " ok=\(ok)")
            guard ok else { body(false); return }
            self.ed.applySlash(act)
            self.mhbState("\(tag) applied-\(act)")
            body(true)
        }
    }

    func mhbCommit(_ tag: String) {
        step(0.7) {
            guard let b = self.mhbTarget() else {
                return
            }
            if self.ed.editingBlockId == b.id {
                self.ed.commitMdEdit(b)
            }
            if let e = self.ed.editingBlockId {
                self.ed.endEditingToPreview(e)
            }
            self.mhbState("\(tag) committed")
        }
        step(0.9) { self.mhbState("\(tag) preview") }
    }

    // ── ①行首逐型 ──
    func mhbHeadCase(_ act: String,
                     _ want: String) {
        let second = act == "quote"
            ? "heading1" : "quote"
        let secondWant = act == "quote"
            ? "heading" : "quote"
        let tag = "head-\(act)"
        var menuOk = true
        mhbEnter(0) { ok in
            if !ok { menuOk = false }
            self.mhbState("\(tag) entered")
        }
        mhbSlash(act, tag) { ok in
            if !ok { menuOk = false }
        }
        step(0.7) {
            self.mhbCaretEnd()
            if let b = self.mhbTarget() {
                self.type("续文", into: b)
            }
            self.mhbState("\(tag) appended")
        }
        mhbSlash(second, tag) { ok in
            if !ok { menuOk = false }
        }
        step(0.7) {
            self.mhbCaretEnd()
            if let b = self.mhbTarget() {
                self.type("尾", into: b)
            }
            self.mhbState("\(tag) second-typed")
        }
        mhbCommit(tag)
        step(0.6) {
            guard let b = self.mhbTarget() else {
                self.log("mhb \(tag) INCONCLUSIVE"
                    + " target-missing")
                return
            }
            let atoms = self.mhbAtoms(b)
            _ = self.mhbMarks(tag)
            let pass = atoms == [want, secondWant]
                && b.text.contains("续文")
                && self.ed.blocks.count == 3
            let verdict = !menuOk
                ? "INCONCLUSIVE"
                : (pass ? "PASS" : "REPRODUCED")
            self.log("mhb \(tag) \(verdict)"
                + " atoms=\(atoms.joined(separator: ","))"
                + " want=\(want),\(secondWant)"
                + " blocks=\(self.ed.blocks.count)"
                + " text=[\(b.text.replacingOccurrences(of: "\n", with: "⏎"))]")
            self.snap("mhb-\(tag)", "final")
            self.mhbDump()
        }
    }

    // ── ②行内标记×原子两序 ──
    func mhbMarkCase(_ mark: String,
                     _ atom: String,
                     _ atomWant: String,
                     markFirst: Bool) {
        let tag = "mark-\(mark)-\(atom)-"
            + (markFirst ? "markfirst" : "atomfirst")
        var menuOk = true
        let inner = mark == "bold" ? "粗体甲"
            : mark == "italic" ? "斜体甲"
            : mark == "code" ? "code甲" : "高亮甲"
        if markFirst {
            mhbEnter(10) { ok in
                if !ok { menuOk = false }
                self.mhbState("\(tag) entered")
            }
            mhbSlash(mark, tag) { ok in
                if !ok { menuOk = false }
            }
            step(0.7) {
                if let b = self.mhbTarget() {
                    self.type(inner, into: b)
                }
                self.mhbState("\(tag) mark-typed")
                _ = self.mhbMarks("\(tag) editing")
            }
            step(0.5) { self.mhbCaret(0) }
            mhbSlash(atom, tag) { ok in
                if !ok { menuOk = false }
            }
        } else {
            mhbEnter(0) { ok in
                if !ok { menuOk = false }
                self.mhbState("\(tag) entered")
            }
            mhbSlash(atom, tag) { ok in
                if !ok { menuOk = false }
            }
            step(0.7) {
                self.mhbCaretEnd()
                self.mhbState("\(tag) atom-placed")
            }
            mhbSlash(mark, tag) { ok in
                if !ok { menuOk = false }
            }
            step(0.7) {
                if let b = self.mhbTarget() {
                    self.type(inner, into: b)
                }
                self.mhbState("\(tag) mark-typed")
                _ = self.mhbMarks("\(tag) editing")
            }
        }
        step(0.6) {
            self.mhbCaretEnd()
            if let b = self.mhbTarget() {
                self.type("续文", into: b)
            }
            self.mhbState("\(tag) appended")
        }
        mhbCommit(tag)
        step(0.6) {
            guard let b = self.mhbTarget() else {
                self.log("mhb \(tag) INCONCLUSIVE"
                    + " target-missing")
                return
            }
            let atoms = self.mhbAtoms(b)
            let acc = self.mhbMarks(tag)
            let lit: Int
            let painted: Bool
            switch mark {
            case "bold":
                lit = acc["lit2star"] ?? 0
                painted = (acc["markBold"] ?? 0) > 0
                    || (acc["traitBold"] ?? 0) > 0
                    || (acc["stroke"] ?? 0) > 0
            case "italic":
                lit = acc["lit1star"] ?? 0
                painted = (acc["markItalic"] ?? 0) > 0
                    || (acc["traitItalic"] ?? 0) > 0
            case "code":
                lit = acc["litTick"] ?? 0
                painted = (acc["markCode"] ?? 0) > 0
                    || (acc["traitMono"] ?? 0) > 0
            default: // highlight
                lit = acc["litEq"] ?? 0
                painted = (acc["bg"] ?? 0) > 0
            }
            let pass = atoms.contains(atomWant)
                && lit == 0 && painted
                && b.text.contains(inner)
            let verdict = !menuOk
                ? "INCONCLUSIVE"
                : (pass ? "PASS" : "REPRODUCED")
            self.log("mhb \(tag) \(verdict)"
                + " atoms=\(atoms.joined(separator: ","))"
                + " lit=\(lit) painted=\(painted)"
                + " blocks=\(self.ed.blocks.count)"
                + " text=[\(b.text.replacingOccurrences(of: "\n", with: "⏎"))]")
            self.snap("mhb-\(tag)", "final")
            self.mhbDump()
        }
    }


    // ── 对照：纯加粗无原子 ──
    func mhbControlBold() {
        let tag = "control-bold-only"
        var menuOk = true
        mhbEnter(10) { ok in
            if !ok { menuOk = false }
            self.mhbState("\(tag) entered")
        }
        mhbSlash("bold", tag) { ok in
            if !ok { menuOk = false }
        }
        step(0.7) {
            if let b = self.mhbTarget() {
                self.type("粗体甲", into: b)
            }
            self.mhbState("\(tag) typed")
        }
        mhbCommit(tag)
        step(0.6) {
            let acc = self.mhbMarks(tag)
            let lit = acc["lit2star"] ?? 0
            let painted = (acc["markBold"] ?? 0) > 0
                || (acc["traitBold"] ?? 0) > 0
            let branch = self.mhbTarget().map {
                self.ed.mdBranch(for: $0)
            } ?? "none"
            let verdict = !menuOk
                ? "INCONCLUSIVE"
                : (branch == "preview"
                    ? "PASS" : "REPRODUCED")
            self.log("mhb \(tag) \(verdict)"
                + " branch=\(branch)"
                + " lit=\(lit) painted=\(painted)")
            self.snap("mhb-\(tag)", "final")
            self.mhbDump()
        }
    }

    // ── 行首变体：原子后紧跟续打+异型 ──
    func mhbHeadAfterCase(_ act: String,
                          _ want: String,
                          skeleton: Bool) {
        let second = act == "quote"
            ? "heading1" : "quote"
        let secondWant = act == "quote"
            ? "heading" : "quote"
        let tag = "head"
            + (skeleton ? "skel" : "after")
            + "-\(act)"
        var menuOk = true
        let text = skeleton
            ? "# 标题甲\n正文乙丙丁戊己庚辛壬癸"
                + "\n- 列表甲\n> 引用乙"
                + "\n正文丙丁戊己庚辛"
            : nil
        mhbEnter(0, text: text) { ok in
            if !ok { menuOk = false }
            self.mhbState("\(tag) entered")
        }
        mhbSlash(act, tag) { ok in
            if !ok { menuOk = false }
        }
        step(0.7) {
            self.mhbCaret(1)
            if let b = self.mhbTarget() {
                self.type("续文", into: b)
            }
            self.mhbState("\(tag) after-typed")
        }
        mhbSlash(second, tag) { ok in
            if !ok { menuOk = false }
        }
        step(0.7) {
            if let b = self.mhbTarget() {
                self.type("尾", into: b)
            }
            self.mhbState("\(tag) second-typed")
        }
        mhbCommit(tag)
        step(0.6) {
            guard let b = self.mhbTarget() else {
                self.log("mhb \(tag) INCONCLUSIVE"
                    + " target-missing")
                return
            }
            let atoms = self.mhbAtoms(b)
            _ = self.mhbMarks(tag)
            // 骨架段物化单源（2026-12-14 合流
            // 整档实测）：骨架行逐行升格，标题/
            // 列表/引用行随新原子同段物化，精确
            // 断言全序，不只认首两原子。
            let wantAtoms = skeleton
                ? [want, secondWant, "heading",
                   "bulleted-list", "quote"]
                : [want, secondWant]
            let pass = atoms == wantAtoms
                && b.text.contains("续文")
                && self.ed.blocks.count == 3
            let verdict = !menuOk
                ? "INCONCLUSIVE"
                : (pass ? "PASS" : "REPRODUCED")
            self.log("mhb \(tag) \(verdict)"
                + " atoms=\(atoms.joined(separator: ","))"
                + " want=\(wantAtoms.joined(separator: ","))"
                + " blocks=\(self.ed.blocks.count)"
                + " text=[\(b.text.replacingOccurrences(of: "\n", with: "⏎"))]")
            self.snap("mhb-\(tag)", "final")
            self.mhbDump()
        }
    }

    func planMixHeadBold() {
        // ①行首逐型（除表格全型代表：代码/提示/
        // 引用/标题/待办/列表/公式块/分隔线）。
        for (act, want) in [
            ("codeBlock", "codeBlock"),
            ("callout", "callout"),
            ("quote", "quote"),
            ("heading1", "heading"),
            ("todo", "todo"),
            ("bulletList", "bulleted-list"),
            ("mathBlock", "mathBlock"),
            ("divider", "divider"),
        ] {
            mhbHeadCase(act, want)
        }
        // ②加粗两序×引用/代码/标题（真机序：
        // 已有长段先 bold seed+打字→行首插原子）。
        for (atom, want) in [
            ("quote", "quote"),
            ("codeBlock", "codeBlock"),
            ("heading1", "heading"),
        ] {
            mhbMarkCase("bold", atom, want,
                        markFirst: true)
            mhbMarkCase("bold", atom, want,
                        markFirst: false)
        }
        // 斜体/行内代码/高亮同查（标记先序×引用）。
        for mark in ["italic", "code", "highlight"] {
            mhbMarkCase(mark, "quote", "quote",
                        markFirst: true)
        }
        mhbControlBold()
        for (act, want) in [
            ("codeBlock", "codeBlock"),
            ("callout", "callout"),
            ("quote", "quote"),
            ("heading1", "heading"),
        ] {
            mhbHeadAfterCase(act, want,
                             skeleton: false)
        }
        for (act, want) in [
            ("codeBlock", "codeBlock"),
            ("callout", "callout"),
        ] {
            mhbHeadAfterCase(act, want,
                             skeleton: true)
        }
        step(0.5) {
            self.log("mhb MATRIX-DONE")
            self.mhbDump()
        }
    }

    /// 标记面真触摸景（线E 2026-12-14）：图同
    /// 形混排逐面中心 idb 真 tap，opened 型须
    /// 与 expect 逐一对应（粗体/高亮/标签/链
    /// 接/代码/删除/斜体+引用原子统一面板）。
    func planMarkTapReal() {
        step(0.9) {
            self.ed.wantsInitialFocus = false
            self.ed.blocks = [
                BlockState(node: [
                    "id": "mt9", "type": "paragraph",
                    "children": [
                        ["text": "Ttt "],
                        ["id": "mt9q", "type": "quote",
                         "children": [
                            ["text": "The most"]]],
                        ["text": "文字", "bold": true],
                        ["text": "文字",
                         "highlight": true],
                        ["text": "Yy", "italic": true],
                        ["text": " #文字 "],
                        ["text": "x", "code": true],
                        ["text": "7",
                         "strikethrough": true],
                        ["type": "link",
                         "attrs": ["url":
                            "https://example.com"],
                         "children": [
                            ["text": "链"]]],
                    ]]),
                self.para("mt-below", "下行对照乙"),
            ]
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
            UIApplication.shared.sendAction(
                #selector(
                    UIResponder
                        .resignFirstResponder),
                to: nil, from: nil, for: nil)
        }
        step(1.5) {
            guard let tv = self.ed.tvForBlock("mt9"),
                  let b = self.ed.blocks.first(
                    where: { $0.id == "mt9" })
            else {
                self.log("marktap mt9 tv=nil")
                self.mhbDump()
                return
            }
            let rc = tv.delegate as? RunCoordinator
            let base = rc?.runMap.segment(
                forBlockId: "mt9")?.range.location
                ?? 0
            for f in InlineTapFaces.faces(
                blocks: [(b, base)]) {
                guard let p0 = tv.position(
                        from: tv.beginningOfDocument,
                        offset: f.storageRange
                            .location),
                      let p1 = tv.position(
                        from: tv.beginningOfDocument,
                        offset: f.storageRange.location
                            + f.storageRange.length),
                      let tr = tv.textRange(
                        from: p0, to: p1)
                else { continue }
                let r = tv.selectionRects(for: tr)
                    .map(\.rect)
                    .reduce(CGRect.null) {
                        $0.union($1) }
                let win = tv.convert(r, to: nil)
                self.log("marktap target"
                    + " expect=\(f.type)"
                    + " x=\(Int(win.midX))"
                    + " y=\(Int(win.midY))")
            }
            self.snap("marktap", "before")
            self.mhbDump()
        }
        for _ in 0..<90 {
            step(1) {
                if let st = self.ed.atomEdit {
                    self.log("marktap opened"
                        + " \(st.type)")
                    self.ed.atomEdit = nil
                    UIApplication.shared.sendAction(
                        #selector(
                            UIResponder
                                .resignFirstResponder),
                        to: nil, from: nil,
                        for: nil)
                    self.mhbDump()
                }
            }
        }
        step(1) {
            self.log("marktap after")
            self.snap("marktap", "after")
            self.mhbDump()
        }
    }
    /// 跨行样式面真触摸景（2026-12-15 真机
    /// 18:13）：标签/粗体跨行后点次行续打文
    /// 本不得开面板（union 包围矩形劫持），
    /// 点次行面分片仍开面板。4 目标 idb tap：
    /// hashtag 分片/续打 plain/bold 分片/续打。
    func planWrapTapReal() {
        let fill = String(repeating: "哦", count: 20)
        step(0.9) {
            self.ed.wantsInitialFocus = false
            self.ed.blocks = [
                BlockState(node: [
                    "id": "wt9", "type": "paragraph",
                    "children": [
                        ["text": fill + " #文字哦里咯来咯"],
                    ]]),
                BlockState(node: [
                    "id": "wt8", "type": "paragraph",
                    "children": [
                        ["text": fill + " "],
                        ["text": "文字文字", "bold": true],
                        ["text": "哦里咯来咯"],
                    ]]),
                self.para("wt-below", "下行对照乙"),
            ]
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
            UIApplication.shared.sendAction(
                #selector(
                    UIResponder
                        .resignFirstResponder),
                to: nil, from: nil, for: nil)
        }
        step(1.5) {
            // 游程宿主 tv 单枚承载两段，逐段取
            // base（tvForBlock 只认宿主段）。
            guard let tv = self.ed.tvForBlock("wt9")
                    ?? self.ed.tvForBlock("wt8")
            else {
                self.log("wraptap tv=nil")
                self.mhbDump()
                return
            }
            for bid in ["wt9", "wt8"] {
                guard let b = self.ed.blocks.first(
                        where: { $0.id == bid })
                else { continue }
                let rc = tv.delegate
                    as? RunCoordinator
                let base = rc?.runMap.segment(
                    forBlockId: bid)?.range.location
                    ?? 0
                for f in InlineTapFaces.faces(
                    blocks: [(b, base)]) {
                    guard let p0 = tv.position(
                            from: tv
                                .beginningOfDocument,
                            offset: f.storageRange
                                .location),
                          let p1 = tv.position(
                            from: tv
                                .beginningOfDocument,
                            offset: f.storageRange
                                .location
                                + f.storageRange.length),
                          let tr = tv.textRange(
                            from: p0, to: p1)
                    else { continue }
                    let frags = tv
                        .selectionRects(for: tr)
                        .map(\.rect)
                        .filter { $0.width > 0 }
                    guard let last = frags.last
                    else { continue }
                    let win = tv.convert(last, to: nil)
                    self.log("wraptap target"
                        + " expect=\(f.type)"
                        + " frags=\(frags.count)"
                        + " x=\(Int(win.midX))"
                        + " y=\(Int(win.midY))")
                    // 续打 plain 目标：面后 3 字处
                    // 同行点（面外文本落光标）。
                    let px = win.maxX + 51
                    self.log("wraptap target"
                        + " expect=plain"
                        + " frags=\(frags.count)"
                        + " x=\(Int(px))"
                        + " y=\(Int(win.midY))")
                }
            }
            self.snap("wraptap", "before")
            self.mhbDump()
        }
        var plainLogged = 0
        for _ in 0..<90 {
            step(1) {
                if let st = self.ed.atomEdit {
                    self.log("wraptap opened"
                        + " \(st.type)")
                    self.ed.atomEdit = nil
                    UIApplication.shared.sendAction(
                        #selector(
                            UIResponder
                                .resignFirstResponder),
                        to: nil, from: nil,
                        for: nil)
                    self.mhbDump()
                } else if self.ed.editingBlockId
                            != nil
                            || self.ed.focusBlockId
                            != nil {
                    // plain 点按落焦记一次/段，
                    // 辞焦后下段再认。
                    let bid = self.ed
                        .editingBlockId
                        ?? self.ed.focusBlockId
                        ?? ""
                    if bid.hasPrefix("wt"),
                       plainLogged < 2 {
                        plainLogged += 1
                        self.log("wraptap opened"
                            + " plain")
                        UIApplication.shared
                            .sendAction(
                                #selector(
                                    UIResponder
                                        .resignFirstResponder),
                                to: nil, from: nil,
                                for: nil)
                        self.ed.editingBlockId = nil
                        self.ed.focusBlockId = nil
                        self.mhbDump()
                    }
                }
            }
        }
        step(1) {
            self.log("wraptap after")
            self.snap("wraptap", "after")
            self.mhbDump()
        }
    }
    // 纯标记 MD 预览段统一面板保源码（线 E 续作）：
    // 预览态逐面真 tap 开面板，粗体提交改字面保
    // ** 定界，普通文点按进编辑。
    func planMdMarkPreview() {
        step(0.9) {
            self.ed.wantsInitialFocus = false
            self.ed.blocks = [
                self.para("mp9",
                    "普通 **粗体** ==高亮== #标签 "
                    + "[链接](https://example.com) "
                    + "注[^1]\n\n[^1]: 出处文"),
                self.para("mp-below", "下行对照乙"),
            ]
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
            UIApplication.shared.sendAction(
                #selector(
                    UIResponder
                        .resignFirstResponder),
                to: nil, from: nil, for: nil)
        }
        step(1.5) {
            func findTV(_ v: UIView) -> UITextView? {
                if let tv = v as? UITextView,
                   tv.attributedText?.string
                       .contains("粗体") == true {
                    return tv
                }
                for sub in v.subviews {
                    if let r = findTV(sub) { return r }
                }
                return nil
            }
            guard let win = UIApplication.shared
                    .connectedScenes
                    .compactMap({ $0 as? UIWindowScene })
                    .first?.windows.first,
                  let tv = findTV(win),
                  let str = tv.attributedText?.string
            else {
                self.log("mdprev tv=nil")
                self.mhbDump()
                return
            }
            let ns = str as NSString
            let faces: [(String, String)] = [
                ("bold", "粗体"),
                ("highlight", "高亮"),
                ("hashtag", "#标签"),
                ("link", "链接"),
                ("footnote", "1"),
                ("plain", "普通"),
            ]
            for (expect, needle) in faces {
                let r = ns.range(of: needle)
                guard r.location != NSNotFound,
                      let p0 = tv.position(
                        from: tv.beginningOfDocument,
                        offset: r.location),
                      let p1 = tv.position(
                        from: tv.beginningOfDocument,
                        offset: r.location + r.length),
                      let tr = tv.textRange(
                        from: p0, to: p1)
                else { continue }
                let rect = tv.selectionRects(for: tr)
                    .map(\.rect)
                    .reduce(CGRect.null) {
                        $0.union($1) }
                let w = tv.convert(rect, to: nil)
                self.log("mdprev target"
                    + " expect=\(expect)"
                    + " x=\(Int(w.midX))"
                    + " y=\(Int(w.midY))")
            }
            self.snap("mdprev", "before")
            self.mhbDump()
        }
        // plain 判据认 editing 会话不认 focus 意图
        // （合流 W3 定因）：beginMdEdit 同拍置
        // editing=mp9（noteFocusSessionBegan）与
        // focus=mp9，focus 是落焦意图、TV
        // didBeginEditing 即退役清 nil（Run-
        // Coordinator 聚焦意图退役单点），1s 轮询
        // 必漏；editing 会话持续到辞焦、轮询可
        // 靠。opened 序门（5 面全开后才认 plain，
        // plain 为第 6 tap）防面 tap 期间会话误
        // 认；闩锁防 editing 持续逐秒重记。
        var mdOpened = 0
        var mdPlainLogged = false
        for _ in 0..<90 {
            step(1) {
                if let st = self.ed.atomEdit {
                    mdOpened += 1
                    self.log("mdprev opened \(st.type)")
                    if st.type == "bold" {
                        self.ed.atomEdit?.draft = "粗改"
                        self.ed.commitAtomEdit()
                        let txt = self.ed.blocks.first(
                            where: { $0.id == "mp9" })?
                            .text ?? ""
                        self.log("mdprev commit "
                            + (txt.contains("**粗改**")
                               ? "src-preserved"
                               : "src-BROKEN " + txt))
                    } else {
                        self.ed.atomEdit = nil
                    }
                    UIApplication.shared.sendAction(
                        #selector(
                            UIResponder
                                .resignFirstResponder),
                        to: nil, from: nil,
                        for: nil)
                    self.mhbDump()
                } else if !mdPlainLogged,
                          mdOpened >= 5,
                          self.ed.editingBlockId
                            == "mp9" {
                    mdPlainLogged = true
                    self.log("mdprev plain-edit"
                        + " editing=mp9 focus="
                        + (self.ed.focusBlockId
                           ?? "nil"))
                    self.mhbDump()
                }
            }
        }
        step(1) {
            // 终态账：MISMATCH 时 txt 自带断点
            // （opened 数/plain 闩/editing/focus/
            // 面板残留/源码保否），不靠截图猜。
            let txt = self.ed.blocks.first(
                where: { $0.id == "mp9" })?.text ?? ""
            self.log("mdprev after"
                + " opened=\(mdOpened)"
                + " plain=\(mdPlainLogged ? 1 : 0)"
                + " editing="
                + (self.ed.editingBlockId ?? "nil")
                + " focus="
                + (self.ed.focusBlockId ?? "nil")
                + " panel="
                + (self.ed.atomEdit?.type ?? "nil")
                + " src="
                + (txt.contains("**粗改**")
                   ? "preserved" : "BROKEN")
                + " text=[\(txt.replacingOccurrences(of: "\n", with: "⏎"))]")
            self.snap("mdprev", "after")
            self.mhbDump()
        }
    }
}
#endif

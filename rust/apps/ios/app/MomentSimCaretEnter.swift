// 光标对齐/回车跳段首复现景（2026-12-14 真机
// 178 两图+09-44 日志），仅 sim 编入，不改产品。
// 景一 caret-align：普通行行尾 caretRect 顶/底
// vs 行片段/字面顶底量测落账。
// 景二 enter-caret：代码+引用胶囊+普通段，
// 真 tap 段末→组字递增→回车 split→组字→
// 再回车 split（真机第二次 split sel 67→54→53
// 回退跳首行行首），断言每次 split 后 sel 不
// 回退、editing 落新段、caret 在新段首+已输入。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS
extension AuditMdRunner {
    func ceDump() {
        let d = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? lines.joined(separator: "\n").write(
            to: d.appendingPathComponent(
                "audit-md-\(scene).txt"),
            atomically: true, encoding: .utf8)
    }
    func ceAtomPara(_ id: String, _ type: String,
                    _ text: String) -> BlockState {
        BlockState(node: [
            "id": id, "type": "paragraph",
            "children": [[
                "id": id + "-a", "type": type,
                "children": [["text": text]]]]])
    }
    /// 目标段窗坐标落账，workflow idb 真 tap。
    func ceTarget(_ bid: String, _ tag: String) {
        guard let tv = ed.tvForBlock(bid),
              let rc = tv.delegate as? RunCoordinator,
              let f = rc.segmentFrames[bid] else {
            log("ce target \(tag) tv=nil"); ceDump()
            return
        }
        let w = tv.convert(f, to: nil)
        // 段末字后真点：末字 caret 窗位左移 6
        // （图1 行尾光标位；段帧宽为文本宽非行宽）。
        var tx = w.maxX - 30, ty = w.maxY - 14
        if let pos = tv.position(
            from: tv.beginningOfDocument,
            offset: tv.textStorage.length) {
            let cw = tv.convert(
                tv.caretRect(for: pos), to: nil)
            tx = cw.minX - 6; ty = cw.midY
        }
        log("ce target \(tag)"
            + " x=\(Int(tx))"
            + " y=\(Int(ty))"
            + " seg=\(fmt(w.minX)),\(fmt(w.minY)),"
            + "\(fmt(w.width))x\(fmt(w.height))")
        snap("ce", tag + "-before"); ceDump()
    }
    func ceSel(_ tag: String) {
        let fid = ed.editingBlockId ?? "nil"
        let tv = ed.tvForBlock(fid)
        log("ce \(tag) edit=\(fid)"
            + " focus=\(ed.focusBlockId ?? "nil")"
            + " sel=\(tv?.selectedRange.location ?? -1)"
            + " blocks="
            + ed.blocks.map(\.id).joined(separator: ","))
        ceDump()
    }
    // ── 景一：光标垂直对齐量测 ──
    func planCaretAlign() {
        step(0.9) {
            self.ed.wantsInitialFocus = false
            self.ed.blocks = [self.para(
                "ca-plain", "Huddle明明你定个地名")]
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
            UIApplication.shared.sendAction(
                #selector(UIResponder
                    .resignFirstResponder),
                to: nil, from: nil, for: nil)
        }
        stepWait(10, {
            guard let tv = self.ed.tvForBlock("ca-plain"),
                  let rc = tv.delegate
                    as? RunCoordinator
            else { return false }
            return rc.segmentFrames["ca-plain"] != nil
                && tv.window != nil
        }) { ok in
            if ok { self.ceTarget("ca-plain", "align") }
            else { self.log("ce align FAIL no-tv") }
        }
        // 等 workflow 真 tap 落编辑态（最长 40s）。
        stepWait(40, {
            self.ed.editingBlockId == "ca-plain"
        }) { ok in
            self.log("ce align tapped ok=\(ok ? 1 : 0)")
            self.ceMeasure()
        }
        step(1.2) { self.ceMeasure(); self.snap("ce", "align-after"); self.ceDump() }
    }
    func ceMeasure() {
        guard let tv = ed.tvForBlock("ca-plain"),
              let rc = tv.delegate as? RunCoordinator
        else { log("ce measure tv=nil"); return }
        // 行尾位（图1 光标在行尾）与行首位双量。
        for off in [0, tv.textStorage.length] {
            guard let pos = tv.position(
                from: tv.beginningOfDocument,
                offset: off) else { continue }
            let caret = tv.caretRect(for: pos)
            let g = tv.layoutManager
                .glyphIndexForCharacter(
                    at: min(off,
                            max(0, tv.textStorage
                                .length - 1)))
            var er = NSRange()
            let frag = tv.layoutManager
                .lineFragmentRect(forGlyphAt: g,
                                  effectiveRange: &er)
            let used = tv.layoutManager
                .lineFragmentUsedRect(
                    forGlyphAt: g, effectiveRange: &er)
            let inset = tv.textContainerInset.top
            let font = tv.font ?? UIFont
                .systemFont(ofSize: 16)
            // 基线：片段顶+inset+ascender 近似，
            // 字面顶=基线-capHeight（拉丁）/
            // 基线-ascender（CJK 全字面）。
            let base = frag.minY + inset
                + font.ascender
            let capTop = base - font.capHeight
            let ascTop = base - font.ascender
            log("ce measure off=\(off)"
                + " caretY=\(fmt(caret.minY))"
                + " caretH=\(fmt(caret.height))"
                + " caretBottom=\(fmt(caret.maxY))"
                + " fragY=\(fmt(frag.minY + inset))"
                + " fragH=\(fmt(frag.height))"
                + " usedY=\(fmt(used.minY + inset))"
                + " usedH=\(fmt(used.height))"
                + " base=\(fmt(base))"
                + " capTop=\(fmt(capTop))"
                + " ascTop=\(fmt(ascTop))"
                + " caretTop-capTop="
                + fmt(caret.minY - capTop)
                + " caretTop-ascTop="
                + fmt(caret.minY - ascTop)
                + " caretBottom-base="
                + fmt(caret.maxY - base)
                + " fontSize=\(fmt(font.pointSize))"
                + " lineHeight=\(fmt(font.lineHeight))"
                + " segH="
                + fmt(rc.segmentFrames["ca-plain"]?
                    .height ?? -1)
                + " glyphY="
                + fmt(tv.layoutManager.boundingRect(
                    forGlyphRange: NSRange(
                        location: g, length: 1),
                    in: tv.textContainer).minY + inset)
                + " glyphH="
                + fmt(tv.layoutManager.boundingRect(
                    forGlyphRange: NSRange(
                        location: g, length: 1),
                    in: tv.textContainer).height))
        }
        ceDump()
    }
    // ── 景二：连续两次回车 split ──
    func planEnterCaret() {
        step(0.9) {
            self.ed.wantsInitialFocus = false
            // 真机 members 2->3：胶囊为 MD 骨架段
            // 独立游程，普通段游程成员=2（首轮原子
            // 同游程 3->4 未复现，v4 对齐骨架形）。
            self.ed.blocks = [
                self.para("ce-code", "```\nThe\n```"),
                self.para("ce-quote", "> The"),
                self.para("ce-plain",
                          "Huddle明明你定个地名"
                          + "明给你打给你打，魔，"
                          + "nidingnidino后公民"
                          + "哦哦哦公民命名"),
            ]
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
            UIApplication.shared.sendAction(
                #selector(UIResponder
                    .resignFirstResponder),
                to: nil, from: nil, for: nil)
        }
        stepWait(10, {
            guard let tv = self.ed.tvForBlock("ce-plain"),
                  let rc = tv.delegate
                    as? RunCoordinator
            else { return false }
            return rc.segmentFrames["ce-plain"] != nil
                && tv.window != nil
        }) { ok in
            if ok { self.ceTarget("ce-plain", "enter") }
            else { self.log("ce enter FAIL no-tv") }
        }
        stepWait(40, {
            self.ed.editingBlockId == "ce-plain"
        }) { ok in
            self.log("ce enter tapped ok=\(ok ? 1 : 0)")
            self.ceSel("tap")
        }
        // 组字递增至折行（对齐真机 sel 递增段）：
        // marked 拼音→落字，逐字记 sel。
        for ch in "明给打魔后公民哦命" {
            step(0.55) { self.ceCompose(String(ch)) }
        }
        step(0.8) { self.ceSel("pre-split1") }
        step(0.8) { self.ceEnter("split1") }
        step(0.9) { self.ceVerdict("split1") }
        for ch in "工农明明哦哦公民命名明明哦哦公民命名明" {
            step(0.55) { self.ceCompose(String(ch)) }
        }
        step(0.8) { self.ceSel("pre-split2") }
        step(0.8) { self.ceEnter("split2") }
        step(0.9) { self.ceVerdict("split2") }
        for ch in "哦哦" {
            step(0.55) { self.ceCompose(String(ch)) }
        }
        step(1.2) {
            self.ceSel("final")
            self.snap("ce", "enter-after"); self.ceDump()
        }
        for _ in 0..<8 {
            step(1) { self.ceSel("poll") }
        }
    }
    /// 组字一字：marked 拼音后落字（真 IME 序），
    /// 落字走 insertText 委托链；失败回退 type()。
    func ceCompose(_ ch: String) {
        let fid = ed.editingBlockId ?? "ce-plain"
        guard let tv = ed.tvForBlock(fid),
              let b = ed.blocks.first(
                where: { $0.id == fid }) else {
            log("ce compose tv=nil edit=\(fid)")
            return
        }
        _ = tv.becomeFirstResponder()
        tv.setMarkedText(
            "pin", selectedRange:
                NSRange(location: 3, length: 0))
        log("ce marked edit=\(fid)"
            + " sel=\(tv.selectedRange.location)")
        tv.insertText(ch)
        if tv.markedTextRange != nil {
            tv.unmarkText()
        }
        ceSel("typed-\(ch)")
        _ = b
    }
    static var ceBefore = -1
    static var ceIdsBefore: Set<String> = []
    /// 回车 split：记 before 后真回车；断言步
    /// 在 plan 队列中紧随（嵌套 step 会排到队尾，
    /// 首轮实证 verdict 迟到全程末）。
    func ceEnter(_ tag: String) {
        let fid = ed.editingBlockId ?? "ce-plain"
        Self.ceBefore = ed.tvForBlock(fid)?
            .selectedRange.location ?? -1
        Self.ceIdsBefore = Set(ed.blocks.map(\.id))
        if let b = ed.blocks.first(
            where: { $0.id == fid }) {
            type("\n", into: b)
        }
        ceSel(tag + "-immediate")
    }
    func ceVerdict(_ tag: String) {
        let now = ed.editingBlockId ?? "nil"
        let sel = ed.tvForBlock(now)?
            .selectedRange.location ?? -1
        let newIds = ed.blocks.map(\.id)
            .filter { !Self.ceIdsBefore.contains($0) }
        let back = Self.ceBefore - sel
        let verdict: String
        if now == "ce-plain" || back > 1 {
            verdict = "REPRODUCED"
        } else if newIds.contains(now) && back <= 1 {
            verdict = "PASS"
        } else {
            verdict = "INCONCLUSIVE"
        }
        log("ce \(tag) \(verdict)"
            + " selBefore=\(Self.ceBefore) selAfter=\(sel)"
            + " back=\(back) edit=\(now)"
            + " new=\(newIds.joined(separator: ","))")
        snap("ce", tag); ceDump()
    }
    // ── slash-head：空段首插（线 G 续作，Web
    // 三型定案对齐）：胶囊五型产原子+面板+
    // 同行追加；标题/待办/列表保留块级 forge
    // 续行，再斜杠逐项升格混排；表格恒块级。
    func planSlashHead() {
        for act in ["quote", "callout",
                    "codeBlock", "formula",
                    "mathBlock", "heading1",
                    "todo", "bulletList",
                    "table"] {
            slashHeadCase(act)
        }
    }
    func slashHeadCase(_ act: String) {
        let want = act == "heading1" ? "heading"
            : act == "bulletList"
                ? "bulleted-list" : act
        step(0.8) { self.reset() }
        step(0.8) {
            self.type("/", into: self.target())
        }
        step(0.6) { self.ed.applySlash(act) }
        step(0.8) {
            let b = self.target()
            let atoms = b.runs.compactMap {
                ($0["_atom"] as? [String: Any])
                    .flatMap { BlockKind
                        .canonicalAtomType($0) }
            }
            let panel = self.ed.atomEdit != nil
            let forge = ["table", "heading1",
                         "todo", "bulletList"]
                .contains(act)
            let headPass = forge
                ? atoms.isEmpty && !panel
                : atoms == [want] && panel
            self.log("slash-head \(act) head"
                + " \(headPass ? "PASS" : "FAIL")"
                + " atoms=\(atoms.joined(separator: ","))"
                + " panel=\(panel ? 1 : 0)"
                + " kind=\(self.ed.mdKind(for: b))"
                + " text=[\(b.text.replacingOccurrences(of: "\n", with: "⏎"))]")
            if panel {
                self.ed.atomEdit?.draft = "甲"
                self.ed.commitAtomEdit()
            }
            self.ceDump()
        }
        step(0.8) {
            if act != "table" {
                self.type("乙", into: self.target())
                // 中间账：乙落点先落账，终判红时
                // 分辨键入未落 vs 升格丢文。
                let b = self.target()
                self.log("slash-head \(act) typed"
                    + " sel=\(self.ed.tvForBlock(b.id)?.selectedRange.location ?? -1)"
                    + " text=[\(b.text.replacingOccurrences(of: "\n", with: "⏎"))]")
                self.ceDump()
            }
        }
        step(0.6) {
            if act != "table" {
                self.type("/", into: self.target())
                self.ed.applySlash("quote")
                if self.ed.atomEdit != nil {
                    self.ed.atomEdit?.draft = "丙"
                    self.ed.commitAtomEdit()
                }
            }
        }
        step(0.8) {
            let b = self.target()
            let atoms = b.runs.compactMap {
                ($0["_atom"] as? [String: Any])
                    .flatMap { BlockKind
                        .canonicalAtomType($0) }
            }
            // 乙去向按形态判（Web probe 同口径）：
            // 胶囊型乙为原子后普通文、forge 三型
            // 乙在骨架内容里、升格后入宿主原子正
            // 文——b.text 只剩 U+FFFC 占位格，查
            // b.text 恒假红（audit 49300927569
            // 三型 final FAIL 定因：oracle 错位非
            // 产品丢字）。展开账逐 run 原子取正文。
            let bodies = b.runs.compactMap {
                ($0["_atom"] as? [String: Any])
                    .map { BlockState.atomBodyText($0) }
            }
            let plain = b.runs.map { r in
                (r["_atom"] as? [String: Any])
                    .map { "<\(BlockState.atomBodyText($0))>" }
                    ?? (r["text"] as? String ?? "")
            }.joined()
            let forge = ["heading1", "todo",
                         "bulletList"].contains(act)
            let yiKept = forge
                ? (bodies.first?.contains("乙") ?? false)
                : plain.contains("乙")
            let pass = act == "table"
                ? atoms.isEmpty
                : atoms == [want, "quote"]
                    && yiKept
                    && self.ed.atomEdit == nil
            self.log("slash-head \(act)"
                + " \(pass ? "PASS" : "FAIL")"
                + " atoms=\(atoms.joined(separator: ","))"
                + " bodies=[\(bodies.joined(separator: "|"))]"
                + " plain=[\(plain.replacingOccurrences(of: "\n", with: "⏎"))]"
                + " text=[\(b.text.replacingOccurrences(of: "\n", with: "⏎"))]")
            self.snap("slash-head", act)
            self.ceDump()
        }
    }
    // ── edit-bar：半透明充能长条去除（线E，
    // 用户 2026-12-15 裁定）。五型胶囊行首插
    // 入→面板保存→置孤儿 pressingId（复刻真
    // 机残留态）→续打长无空格文本溢出换行；
    // 断言段帧不越容器宽、段高已换行、段落
    // 无编辑面层，截图判读无长条包裹。
    func planEditBar() {
        for act in ["quote", "callout",
                    "codeBlock", "formula",
                    "mathBlock"] {
            step(0.8) { self.reset() }
            step(0.8) {
                self.type("/", into: self.target())
            }
            step(0.6) { self.ed.applySlash(act) }
            step(0.8) {
                if self.ed.atomEdit != nil {
                    self.ed.atomEdit?.draft = "引用文字"
                    self.ed.commitAtomEdit()
                }
                // 孤儿 pressingId 复刻：旧形态此态
                // 呈现 pressBg 长条包裹整行。
                self.ed.pressingId = self.target().id
            }
            step(0.8) {
                self.type(
                    "kkkkikkkijsfjjbuuhhhggggggggggggg"
                    + "gfdfkkkkikkkijsfjjbuuhhhggggg",
                    into: self.target())
            }
            step(0.8) {
                let b = self.target()
                var segW = -1.0, segH = -1.0
                var tvW = -1.0, face = 1
                if let tv = self.ed.tvForBlock(b.id),
                   let rc = tv.delegate
                       as? RunCoordinator {
                    tvW = tv.bounds.width
                    if let f = rc.segmentFrames[b.id] {
                        segW = f.width; segH = f.height
                    }
                    face = rc.faceLayers[b.id] == nil
                        ? 0 : 1
                }
                let pass = segW > 0
                    && segW <= tvW + 1
                    && segH > 40 && face == 0
                self.log("edit-bar \(act)"
                    + " \(pass ? "PASS" : "FAIL")"
                    + " segW=\(Int(segW))"
                    + " tvW=\(Int(tvW))"
                    + " segH=\(Int(segH))"
                    + " face=\(face)"
                    + " pressing="
                    + (self.ed.pressingId ?? "nil"))
                self.snap("edit-bar", act)
                self.ed.pressingId = nil
                self.ceDump()
            }
        }
    }
    /// 线X 光标锚审计景：forge 行列映射/空项退出
    /// 意图/意图代次防误清/caret 几何高，逐项 PASS。
    func planCaretAnchor() {
        step(0.9) {
            self.ed.wantsInitialFocus = false
            let h = self.para("ca-head", "# abc")
            self.ed.blocks = [h,
                self.para("ca-plain", "plain line")]
            self.ed.slashTokenStart = 3
            self.ed.forgeMd("quote", on: h)
            let ok1 = h.text == "> abc"
                && self.ed.pendingCaretOffset == 3
            self.log("caret-anchor forge-col "
                + "\(ok1 ? "PASS" : "FAIL") text=\(h.text) "
                + "pending=\(self.ed.pendingCaretOffset ?? -1)")
            let c = self.para("ca-code", "```\nabc\n```")
            self.ed.blocks = [c]
            self.ed.slashTokenStart = 5
            self.ed.forgeMd("codeBlock", on: c)
            let ok2 = self.ed.pendingCaretOffset == 5
            self.log("caret-anchor forge-fence "
                + "\(ok2 ? "PASS" : "FAIL") "
                + "pending=\(self.ed.pendingCaretOffset ?? -1)")
            let item = BlockState(node: [
                "id": "ca-i1", "type": "list-item",
                "children": [["text": ""]]])
            let item2 = BlockState(node: [
                "id": "ca-i2", "type": "list-item",
                "children": [["text": "two"]]])
            let list = BlockState(node: [
                "id": "ca-list", "type": "bulleted-list",
                "children": []])
            list.itemStates = [item, item2]
            self.ed.blocks = [list]
            self.ed.pendingSelectionLength = 3
            self.ed.exitListItem(list: list, item: item)
            let ok3 = self.ed.pendingCaretOffset == 0
                && self.ed.pendingSelectionLength == 0
                && self.ed.focusBlockId != "ca-list"
            self.log("caret-anchor exit-list "
                + "\(ok3 ? "PASS" : "FAIL") "
                + "focus=\(self.ed.focusBlockId ?? "nil")")
            self.ed.pendingCaretOffset = 5
            let gen = self.ed.caretIntentGen
            self.ed.pendingCaretOffset = 2
            self.ed.clearCaretIntent(ifGen: gen)
            let ok4 = self.ed.pendingCaretOffset == 2
            self.log("caret-anchor intent-gen "
                + "\(ok4 ? "PASS" : "FAIL") "
                + "pending=\(self.ed.pendingCaretOffset ?? -1)")
            self.ed.blocks = [
                self.para("ca-geo", "geometry line")]
            self.ed.editingBlockId = "ca-geo"
            self.ed.focusBlockId = "ca-geo"
            self.ed.pendingCaretOffset = 8
        }
        stepWait(10, {
            self.ed.tvForBlock("ca-geo")?.window != nil
        }) { ok in
            var hgt = -1
            if ok, let tv = self.ed.tvForBlock("ca-geo"),
               let pos = tv.position(
                   from: tv.beginningOfDocument,
                   offset: 8) {
                hgt = Int(tv.caretRect(for: pos)
                    .height.rounded())
            }
            self.log("caret-anchor caret-height "
                + "\(hgt == 26 ? "PASS" : "FAIL") h=\(hgt)")
            self.snap("ca", "caret-anchor")
            self.ceDump()
        }
    }
    /// 公式后光标景：公式段已持焦投递后 focus
    /// 意图须退役（与认领路单账）；非 done 辞焦
    /// 后 editing 清、转预览，不留无光标僵尸态。
    func planFormulaCaret() {
        step(0.9) {
            self.ed.wantsInitialFocus = false
            self.ed.blocks = [
                self.para("fc-math", "$$122$$"),
                self.para("fc-tail", "")]
            self.ed.editingBlockId = "fc-math"
            self.ed.focusBlockId = "fc-math"
            self.ed.pendingCaretOffset = 7
        }
        stepWait(10, {
            self.ed.tvForBlock("fc-math")?.window != nil
        }) { ok in
            guard ok, let tv = self.ed.tvForBlock("fc-math"),
                  let rc = tv.delegate as? RunCoordinator
            else {
                self.log("formula-caret deliver FAIL no-tv")
                self.ceDump(); return
            }
            _ = tv.becomeFirstResponder()
            rc.deliverFocusCaret(tv)
            let ok1 = tv.isFirstResponder
                && self.ed.focusBlockId == nil
                && self.ed.editingBlockId == "fc-math"
                && tv.selectedRange.location == 7
            self.log("formula-caret deliver "
                + "\(ok1 ? "PASS" : "FAIL") fr="
                + "\(tv.isFirstResponder ? 1 : 0) focus="
                + "\(self.ed.focusBlockId ?? "nil") sel="
                + "\(tv.selectedRange.location)")
            self.snap("fc", "formula-caret")
            _ = tv.resignFirstResponder()
        }
        step(0.8) {
            let ok2 = self.ed.editingBlockId != "fc-math"
            self.log("formula-caret resign "
                + "\(ok2 ? "PASS" : "FAIL") editing="
                + "\(self.ed.editingBlockId ?? "nil") focus="
                + "\(self.ed.focusBlockId ?? "nil")")
            self.snap("fc", "formula-caret-resign")
            self.ceDump()
        }
    }
}

// 图文文本 sheet 键盘圆角景（fix_ios_keyboard_
// corner_surface）：开图文卡编辑 sheet 并置焦
// 升键盘，dump 窗链底色账供量测圆角外像素 vs
// sheet 相邻面色；浅/深两景，截图归 workflow。
extension ListView {
    func openImgTextSheetKbScene(dark: Bool) {
        if dark {
            UIApplication.shared.windows.first(
                where: { $0.isKeyWindow })?
                .overrideUserInterfaceStyle = .dark
        }
        let blk = BlockState(node: [
            "id": "sim-imgtext",
            "type": "imgTextCard",
            "text": "点击输入文字",
        ])
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-imgtext-kb", title: "imgtext-kb",
            pinned: false, createdAt: now,
            updatedAt: now, blocks: [blk])
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        // 块视图落定后触发图文编辑 sheet，再
        // 周期置焦 sheet 内 TextEditor 升键盘。
        for i in 0..<6 {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1.5
                    + Double(i) * 0.7) {
                blk.imgTextEditSignal += 1
            }
        }
        for i in 0..<10 {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 2.2
                    + Double(i) * 0.6) {
                func find(_ v: UIView) -> UITextView? {
                    if let tv = v as? UITextView,
                       tv.isEditable { return tv }
                    for c in v.subviews {
                        if let r = find(c) { return r }
                    }
                    return nil
                }
                for w in UIApplication.shared.windows
                where w.windowLevel.rawValue == 0 {
                    if let tv = find(w),
                       !tv.isFirstResponder {
                        tv.becomeFirstResponder()
                    }
                }
            }
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 8.5) {
            func rgb(_ c: UIColor?) -> String {
                guard let c else { return "nil" }
                var r: CGFloat = 0, g: CGFloat = 0
                var b: CGFloat = 0, a: CGFloat = 0
                c.getRed(&r, green: &g, blue: &b,
                         alpha: &a)
                return "(\(Int(r * 255)),"
                    + "\(Int(g * 255)),"
                    + "\(Int(b * 255)))"
            }
            var lines = ["scene=imgtext-sheet-kb"
                + (dark ? "-dark" : "")]
            func dump(_ v: UIView, _ d: Int) {
                guard d <= 3 else { return }
                let f = v.frame
                lines.append(
                    String(repeating: "  ", count: d)
                    + "\(type(of: v)) "
                    + "y=\(Int(f.minY)) "
                    + "h=\(Int(f.height)) bg="
                    + rgb(v.backgroundColor))
                v.subviews.forEach { dump($0, d + 1) }
            }
            for w in UIApplication.shared.windows {
                lines.append("WIN \(type(of: w)) "
                    + "level=\(w.windowLevel.rawValue)")
                dump(w, 0)
            }
            lines.append("DONE")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? lines.joined(separator: "\n").write(
                to: dir.appendingPathComponent(
                    "audit-md-imgtext-sheet-kb"
                    + (dark ? "-dark" : "") + ".txt"),
                atomically: true, encoding: .utf8)
        }
    }
}

// 玻璃副标题深/浅景（fix_ios_glass_subtitle_
// contrast）：鼠尾草备忘底（复刻用户真机图
// 中调底）+ 标题胶囊 meta + 斜杠面板副文，
// 判读 glassSubtitle 深色可读/浅色不回归。
extension ListView {
    func openGlassSubtitleScene(dark: Bool) {
        if dark {
            UIApplication.shared.windows.first(
                where: { $0.isKeyWindow })?
                .overrideUserInterfaceStyle = .dark
        }
        let blk = BlockState(node: [
            "id": "sim-glasssub",
            "type": "paragraph",
            "children": [[
                "text": "玻璃胶囊副标题可读性对照正文，"
                    + "标题胶囊与斜杠面板副文同景判读。"]],
        ])
        let now = Clock.isoNow()
        var item = MemoItem(
            id: "sim-glass-subtitle",
            title: "无标题", pinned: false,
            createdAt: now, updatedAt: now,
            blocks: [blk])
        item.raw["bgColor"] = "#C9D6C0"
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2) {
            ed.slashQuery = ""
            ed.slashSel = 0
            ed.slashBrowse = true
            ed.slashBlockId = "sim-glasssub"
            DiagLog.shared.log(.info,
                "SIM glass-subtitle dark=\(dark ? 1 : 0)"
                + " slash=open")
        }
    }

    // 恐龙头像深线宽12/浅22景（线L）：编辑页
    // 头像面判读深色细线牙列/眼部、浅色不回归。
    func openDinoLineScene(dark: Bool) {
        if dark {
            UIApplication.shared.windows.first(
                where: { $0.isKeyWindow })?
                .overrideUserInterfaceStyle = .dark
        }
        let blk = BlockState(node: [
            "id": "sim-dino",
            "type": "paragraph",
            "children": [[
                "text": "恐龙头像线宽深浅对照正文。"]],
        ])
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-dino-line", title: "无标题",
            pinned: false, createdAt: now,
            updatedAt: now, blocks: [blk])
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        DiagLog.shared.log(.info,
            "SIM dino-line dark=\(dark ? 1 : 0)")
    }

    // 键盘圆角外观切换景（fix_ios_kb_paint_
    // appearance）：深色升键盘→切浅色→量键盘
    // 容器涂色须跟随浅色备忘底→切回深色同量。
    // 备忘底 #C9D6C0：浅 (201,214,192)、深
    // ×0.55 (111,118,106)，容差 28（条带采样
    // 平均含边缘像素）。before 形态即用户照片
    // 深色残留条，after 同景截图归 workflow。
    func openKbPaintAppearanceScene() {
        let win = UIApplication.shared.windows.first(
            where: { $0.isKeyWindow })
        win?.overrideUserInterfaceStyle = .dark
        let blk = BlockState(node: [
            "id": "sim-kbpaint",
            "type": "paragraph",
            "children": [[
                "text": "键盘圆角外观切换量测正文，"
                    + "深色升键盘后切浅色判读两上角。"]],
        ])
        let now = Clock.isoNow()
        var item = MemoItem(
            id: "sim-kb-paint", title: "无标题",
            pinned: false, createdAt: now,
            updatedAt: now, blocks: [blk])
        item.raw["bgColor"] = "#C9D6C0"
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.5) {
            ed.editingBlockId = "sim-kbpaint"
            ed.focusBlockId = "sim-kbpaint"
        }
        var lines = ["scene=kb-paint-appearance"]
        // 改判（fix_ios_kb_corner_white2）：
        // 涂色机器已删，景锁新机制：窗根背部
        // underlay 在位+动态色随外观、键盘容
        // 器无涂色（bg nil）。角区像素由截图
        // 边缘白带扫描外验。
        func underlayState()
            -> (present: Bool, rgb: (Int, Int, Int)?) {
            guard let w = UIApplication.shared.windows
                .first(where: {
                    $0.windowLevel.rawValue == 0
                }), let rv = w.rootViewController?.view,
                  let u = rv.subviews.first(where: {
                      $0.frame == rv.bounds
                          && !$0.isUserInteractionEnabled
                          && $0.backgroundColor != nil
                  })
            else { return (false, nil) }
            var r: CGFloat = 0, g: CGFloat = 0
            var b: CGFloat = 0, a: CGFloat = 0
            u.backgroundColor?.resolvedColor(
                with: u.traitCollection)
                .getRed(&r, green: &g, blue: &b,
                        alpha: &a)
            return (u.frame == rv.bounds,
                    (Int(r * 255), Int(g * 255),
                     Int(b * 255)))
        }
        func check(_ label: String,
                   _ want: (Int, Int, Int)) {
            let st = underlayState()
            let ok = st.present
                && st.rgb.map {
                    $0.0 == want.0 && $0.1 == want.1
                        && $0.2 == want.2
                } ?? false
            lines.append(
                "kb-paint \(label) "
                + (ok ? "PASS" : "FAIL")
                + " rgb=\(st.rgb.map { "\($0)" } ?? "nil")"
                + " want=\(want)")
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 4.5) {
            check("dark-initial", (0, 0, 0))
            win?.overrideUserInterfaceStyle = .light
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 7) {
            check("dark-to-light", (218, 227, 240))
            win?.overrideUserInterfaceStyle = .dark
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 9.5) {
            check("light-to-dark", (0, 0, 0))
            lines.append("DONE")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? lines.joined(separator: "\n").write(
                to: dir.appendingPathComponent(
                    "audit-md-kb-paint-appearance.txt"),
                atomically: true, encoding: .utf8)
        }
    }
}

// 键盘避让景（线A fix_ios_kb_caret_visibili-
// ty）：种子 = 上方填充段把目标行压到下半屏
// + 下方长尾（复刻真机最下行下跟大图的可滚
// 域形态）。workflow idb 真点目标行升键盘，
// 量测光标行底 vs 键盘顶（胶囊余量内）与不
// 过滚（行顶不钻页眉），再真打字回车续行复
// 量。键盘顶认通知帧（与产品 kbTopWinY 同
// 源），不构造假绿。
enum KbAvoidProbe {
    static var kbTop: CGFloat = 0
    static var token: NSObjectProtocol?
}

extension AuditMdRunner {
    func planKbAvoid() {
        KbAvoidProbe.token = NotificationCenter
            .default.addObserver(
                forName: UIResponder
                    .keyboardWillChangeFrameNotification,
                object: nil, queue: .main) { n in
                if let f = n.userInfo?[UIResponder
                    .keyboardFrameEndUserInfoKey]
                    as? CGRect {
                    let winH = UIApplication.shared
                        .connectedScenes
                        .compactMap { $0 as? UIWindowScene }
                        .flatMap(\.windows)
                        .first(where: \.isKeyWindow)?
                        .bounds.height ?? 0
                    KbAvoidProbe.kbTop =
                        f.minY < winH - 1 ? f.minY : 0
                }
            }
        step(0.9) {
            var blocks: [BlockState] = (0..<13).map {
                self.para("kba-fill-\($0)",
                    "填充段落第\($0)行，用于把目标行压到屏幕下半部。")
            }
            blocks.append(self.para("kba-target",
                "最下行目标文字点我编辑"))
            blocks += (0..<10).map {
                self.para("kba-tail-\($0)",
                    "下方长尾段落第\($0)行，模拟大图占位的可滚域。")
            }
            self.ed.blocks = blocks
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
        }
        stepWait(10, {
            self.ed.tvForBlock("kba-target")?.window
                != nil
                && (self.ed.tvForBlock("kba-target")?
                    .delegate as? RunCoordinator)?
                    .segmentFrames["kba-target"] != nil
        }) { ok in
            guard ok,
                  let tv = self.ed
                      .tvForBlock("kba-target"),
                  let rc = tv.delegate
                      as? RunCoordinator,
                  let f = rc.segmentFrames["kba-target"]
            else {
                self.log("kbavoid target tv=nil FAIL")
                return
            }
            // 目标行滚定下半部再发坐标：开页滚动
            // 恢复可能晚于段帧就绪落位，先滚定后
            // 发布防坐标与真点时刻错位（景假红）。
            if let sv = EditorView.EditorUI
                .simCurrent?
                .scrollViewByKey["single"]?.sv {
                let w0 = tv.convert(f, to: nil)
                let dy = w0.maxY - 775
                if abs(dy) > 1 {
                    sv.setContentOffset(
                        CGPoint(
                            x: sv.contentOffset.x,
                            y: sv.contentOffset.y + dy),
                        animated: false)
                }
            }
            let win = tv.convert(f, to: nil)
            self.log("kbavoid target"
                + " x=\(Int(win.minX + 40))"
                + " y=\(Int(win.midY))"
                + " rowBottom=\(Int(win.maxY))"
                + " kbTop=\(Int(KbAvoidProbe.kbTop))")
            // 先落盘供 workflow 读坐标真点。
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        // workflow idb 真点窗口：等键盘升起+落焦。
        stepWait(80, {
            KbAvoidProbe.kbTop > 0
                && (self.ed.editingBlockId
                    == "kba-target"
                    || self.ed.focusBlockId
                        == "kba-target")
        }) { ok in
            self.log("kbavoid tapped ok=\(ok ? 1 : 0)"
                + " kbTop=\(Int(KbAvoidProbe.kbTop))"
                + " editing=\(self.ed.editingBlockId ?? "nil")")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        step(1.5) { self.kbAvoidMeasure("tap") }
        step(0.6) {
            if let b = self.ed.blocks.first(
                where: { $0.id == "kba-target" }) {
                self.type("\n续行打字", into: b)
            }
        }
        step(1.2) { self.kbAvoidMeasure("typing") }
    }

    func kbAvoidMeasure(_ tag: String) {
        let bid = self.ed.editingBlockId
            ?? self.ed.focusBlockId ?? "kba-target"
        var rowTop: CGFloat = -1
        var rowBottom: CGFloat = -1
        if let tv = self.ed.tvForBlock(bid),
           tv.window != nil,
           let pos = tv.position(
               from: tv.beginningOfDocument,
               offset: tv.selectedRange.location
                   + tv.selectedRange.length) {
            let r = tv.convert(
                tv.caretRect(for: pos), to: nil)
            rowTop = r.minY
            rowBottom = r.maxY
        }
        let kbTop = KbAvoidProbe.kbTop
        // 胶囊高约 32-42（随大屏档）+ 间距 1 +
        // 余量 8：行底须在 kbTop-49 之上（容差
        // 取胶囊下限档），且行顶不钻页眉占位
        // （editorTopPad 约 155）之下界 120。
        let visible = kbTop > 0 && rowBottom > 0
            && rowBottom <= kbTop - 41 + 2
        let noOvershoot = rowTop >= 120
        self.log("kbavoid \(tag)-visible "
            + "\(visible ? "PASS" : "FAIL")"
            + " rowBottom=\(Int(rowBottom))"
            + " kbTop=\(Int(kbTop))"
            + " gap=\(Int(kbTop - rowBottom))")
        self.log("kbavoid \(tag)-noovershoot "
            + "\(noOvershoot ? "PASS" : "FAIL")"
            + " rowTop=\(Int(rowTop))")
        self.snap("kbavoid", tag)
    }

    /// 尾行避让景（fix_ios_kb_avoid_tail，
    /// 2026-12-16 真机：大图卡+尾行组合点尾行
    /// 上推不足、光标行被键盘切掉约七成）：
    /// 高内容在前、目标行恒为末行（下方无长尾
    /// 段落、只有热区+底距），真点尾行→回车
    /// 新建块→续打→真点中间行→手动滚走后打字
    /// （caret 路恒跟随）→斜杠面板开合，逐面
    /// 量光标行底与键盘顶间距并记滚动面钳制账
    /// （contentH/boundsH/adjB/offset/maxY/
    /// kbPad/kbHeight）供定因对账。
    func planKbAvoidTail() {
        KbAvoidProbe.token = NotificationCenter
            .default.addObserver(
                forName: UIResponder
                    .keyboardWillChangeFrameNotification,
                object: nil, queue: .main) { n in
                if let f = n.userInfo?[UIResponder
                    .keyboardFrameEndUserInfoKey]
                    as? CGRect {
                    let winH = UIApplication.shared
                        .connectedScenes
                        .compactMap { $0 as? UIWindowScene }
                        .flatMap(\.windows)
                        .first(where: \.isKeyWindow)?
                        .bounds.height ?? 0
                    KbAvoidProbe.kbTop =
                        f.minY < winH - 1 ? f.minY : 0
                }
            }
        step(0.9) {
            var blocks: [BlockState] = (0..<11).map {
                self.para("kbt-fill-\($0)",
                    "高内容占位段落第\($0)行，模拟大图卡在前的纵向占位高度。")
            }
            blocks.append(self.para("kbt-target",
                "尾行目标来咯来咯"))
            self.ed.blocks = blocks
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
        }
        stepWait(10, {
            self.ed.tvForBlock("kbt-target")?.window
                != nil
                && (self.ed.tvForBlock("kbt-target")?
                    .delegate as? RunCoordinator)?
                    .segmentFrames["kbt-target"] != nil
        }) { ok in
            guard ok,
                  let tv = self.ed
                      .tvForBlock("kbt-target"),
                  let rc = tv.delegate
                      as? RunCoordinator,
                  let f = rc.segmentFrames["kbt-target"]
            else {
                self.log("kbavoidtail target tv=nil FAIL")
                return
            }
            // 尾行滚入屏内下半部再发点按坐标（真
            // 用户点尾行前尾行必在屏内；屏外坐标
            // idb 点不到、景假红）。
            if let sv = EditorView.EditorUI
                .simCurrent?
                .scrollViewByKey["single"]?.sv {
                let w0 = tv.convert(f, to: nil)
                let dy = w0.maxY - 640
                if dy > 0 {
                    sv.setContentOffset(
                        CGPoint(
                            x: sv.contentOffset.x,
                            y: sv.contentOffset.y + dy),
                        animated: false)
                }
            }
            let win = tv.convert(f, to: nil)
            self.log("kbavoidtail target"
                + " x=\(Int(win.minX + 40))"
                + " y=\(Int(win.midY))"
                + " rowBottom=\(Int(win.maxY))")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        stepWait(40, {
            KbAvoidProbe.kbTop > 0
                && (self.ed.editingBlockId
                    == "kbt-target"
                    || self.ed.focusBlockId
                        == "kbt-target")
        }) { ok in
            self.log("kbavoidtail tapped ok=\(ok ? 1 : 0)"
                + " kbTop=\(Int(KbAvoidProbe.kbTop))"
                + " editing=\(self.ed.editingBlockId ?? "nil")")
        }
        step(1.5) { self.kbAvoidTailMeasure("tap") }
        step(0.6) {
            if let b = self.ed.blocks.first(
                where: { $0.id == "kbt-target" }) {
                self.type("\n", into: b)
            }
        }
        step(1.2) { self.kbAvoidTailMeasure("enter") }
        step(0.6) {
            let bid = self.ed.editingBlockId
                ?? self.ed.focusBlockId ?? ""
            if let b = self.ed.blocks.first(
                where: { $0.id == bid }) {
                self.type("续行", into: b)
            }
        }
        step(1.2) { self.kbAvoidTailMeasure("typing") }
        step(0.6) {
            // 中间行真点坐标：自尾向前找键盘上方
            // 可见的填充行，写盘供 workflow 第二点。
            let kbTop = KbAvoidProbe.kbTop
            var picked: (String, CGRect)?
            for i in stride(from: 10, through: 0,
                            by: -1) {
                let id = "kbt-fill-\(i)"
                guard let tv = self.ed.tvForBlock(id),
                      tv.window != nil,
                      let rc = tv.delegate
                          as? RunCoordinator,
                      let f = rc.segmentFrames[id]
                else { continue }
                let win = tv.convert(f, to: nil)
                if win.midY > 180,
                   win.midY < kbTop - 80 {
                    picked = (id, win)
                    break
                }
            }
            guard let (midId, win) = picked else {
                self.log("kbavoidtail mid none FAIL")
                return
            }
            KbAvoidTailMid.id = midId
            self.log("kbavoidtail mid"
                + " id=\(midId)"
                + " x=\(Int(win.minX + 40))"
                + " y=\(Int(win.midY))")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        stepWait(80, {
            self.ed.editingBlockId == KbAvoidTailMid.id
                || self.ed.focusBlockId
                    == KbAvoidTailMid.id
        }) { ok in
            self.log("kbavoidtail midtapped"
                + " ok=\(ok ? 1 : 0)"
                + " editing=\(self.ed.editingBlockId ?? "nil")")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        step(1.5) { self.kbAvoidTailMeasure("mid") }
        step(0.6) {
            // 手动滚走：程序化上滚 120（探针记账
            // 为手动滚动），随后打字走 caret 路须
            // 恒跟随补推（守卫只挡键盘路抢回）。
            if let sv = EditorView.EditorUI
                .simCurrent?
                .scrollViewByKey["single"]?.sv {
                sv.setContentOffset(
                    CGPoint(x: sv.contentOffset.x,
                            y: max(0,
                                sv.contentOffset.y
                                    - 120)),
                    animated: false)
            }
        }
        step(0.8) {
            let bid = self.ed.editingBlockId
                ?? self.ed.focusBlockId ?? ""
            if let b = self.ed.blocks.first(
                where: { $0.id == bid }) {
                self.type("x", into: b)
            }
        }
        step(1.2) { self.kbAvoidTailMeasure("guard") }
        step(0.6) {
            // 尾部空白点按建行（场景二）：先把末
            // 块滚到键盘上方留出热区带，再发末块
            // 下方热区坐标供 workflow 第三点，点
            // 按经 focusBelowMd 新建一行。
            KbAvoidTailMid.blockCount =
                self.ed.blocks.count
            guard let last = self.ed.blocks.last,
                  let tv = self.ed.tvForBlock(last.id),
                  tv.window != nil,
                  let rc = tv.delegate
                      as? RunCoordinator,
                  let f = rc.segmentFrames[last.id]
            else {
                self.log("kbavoidtail blank none FAIL")
                return
            }
            if let sv = EditorView.EditorUI
                .simCurrent?
                .scrollViewByKey["single"]?.sv {
                // 末块滚到键盘顶缘上方约 46 处：新
                // 建行落点在目标线之下，reveal 必须
                // 真补推才达标（滚太高新行天然可
                // 见、景测不到场景二）。
                let w0 = tv.convert(f, to: nil)
                let dy = w0.maxY - 500
                if dy > 0 {
                    sv.setContentOffset(
                        CGPoint(
                            x: sv.contentOffset.x,
                            y: sv.contentOffset.y + dy),
                        animated: false)
                }
            }
            let win = tv.convert(f, to: nil)
            let y = min(win.maxY + 36,
                        KbAvoidProbe.kbTop - 24)
            self.log("kbavoidtail blank"
                + " x=\(Int(win.minX + 40))"
                + " y=\(Int(y))")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        stepWait(40, {
            self.ed.blocks.count
                > KbAvoidTailMid.blockCount
                && (self.ed.editingBlockId
                    == self.ed.blocks.last?.id
                    || self.ed.focusBlockId
                        == self.ed.blocks.last?.id)
        }) { ok in
            self.log("kbavoidtail blanktapped"
                + " ok=\(ok ? 1 : 0)"
                + " editing=\(self.ed.editingBlockId ?? "nil")")
            if !ok {
                self.log("kbavoidtail blank-create"
                    + " FAIL notcreated")
            }
        }
        step(1.5) { self.kbAvoidTailMeasure("blank") }
        step(0.6) {
            let bid = self.ed.editingBlockId
                ?? self.ed.focusBlockId ?? ""
            if let b = self.ed.blocks.first(
                where: { $0.id == bid }) {
                self.type("/", into: b)
            }
        }
        stepWait(10, {
            self.ed.slashBlockId != nil
        }) { ok in
            self.log("kbavoidtail panelopen"
                + " ok=\(ok ? 1 : 0)")
        }
        step(1.2) { self.kbAvoidTailMeasure("panel") }
    }

    func kbAvoidTailMeasure(_ tag: String) {
        let bid = self.ed.editingBlockId
            ?? self.ed.focusBlockId ?? "kbt-target"
        var rowTop: CGFloat = -1
        var rowBottom: CGFloat = -1
        if let tv = self.ed.tvForBlock(bid),
           tv.window != nil,
           let pos = tv.position(
               from: tv.beginningOfDocument,
               offset: tv.selectedRange.location
                   + tv.selectedRange.length) {
            let r = tv.convert(
                tv.caretRect(for: pos), to: nil)
            rowTop = r.minY
            rowBottom = r.maxY
        }
        let kbTop = KbAvoidProbe.kbTop
        let gap = kbTop - rowBottom
        let visible = kbTop > 0 && rowBottom > 0
            && gap >= 39 && rowTop >= 120
        self.log("kbavoidtail \(tag)-visible "
            + "\(visible ? "PASS" : "FAIL")"
            + " rowTop=\(Int(rowTop))"
            + " rowBottom=\(Int(rowBottom))"
            + " kbTop=\(Int(kbTop))"
            + " gap=\(Int(gap))")
        if let ui = EditorView.EditorUI.simCurrent,
           let sv = ui.scrollViewByKey["single"]?.sv {
            let adj = sv.adjustedContentInset
            let maxY = max(
                -adj.top,
                sv.contentSize.height
                    + adj.bottom
                    - sv.bounds.height)
            let mContentH = Int(sv.contentSize.height)
            let mBoundsH = Int(sv.bounds.height)
            let mAdjB = Int(adj.bottom)
            let mOffset = Int(sv.contentOffset.y)
            let mMaxY = Int(maxY)
            let mKbPad = Int(ui.kbPad)
            let mKbH = Int(ui.kbHeight)
            let mKbTop = Int(ui.kbTopWinY)
            self.log("kbavoidtail \(tag)-metrics"
                + " contentH=\(mContentH)"
                + " boundsH=\(mBoundsH)"
                + " adjB=\(mAdjB)"
                + " offset=\(mOffset)"
                + " maxY=\(mMaxY)"
                + " kbPad=\(mKbPad)"
                + " kbHeight=\(mKbH)"
                + " kbTopUI=\(mKbTop)")
        }
        self.snap("kbavoidtail", tag)
    }
}

enum KbAvoidTailMid {
    static var id = ""
    static var blockCount = 0
}

#endif

// 光标对齐/回车跳段首复现景（2026-12-14 真机
// 178 两图+09-44 日志），仅 sim 编入，不改产品。
// enter-caret 景（caret-align 量测景线 BU2
// 移除，光标几何四态由 caret-feel 锁）：代码+引用胶囊+普通段，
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
        stepWait(120, {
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
        // 组字近满行亲和（2026-12-23 真机跳行首）：光标或贴末行右缘、或落次行行首，
        // 恒不许左缘+末行同行拼合；光标全认系统。量测只认落定值：同拍 tv 帧高未涨、
        // 折行尾行在旧容器高外，caretRect 回 (0,-1) 哨兵、frags 只回首行，旧同拍
        // 量测误判拼合（哨兵与末行不同行）。置 marked 与量测分步，条件等待有效且
        // 连续两轮同账（帧高入签）才判，超时 FAIL unsettled 与产品拼合分账。
        step(0.9) {
            let fid = self.ed.editingBlockId ?? "ce-plain"
            guard let tv = self.ed.tvForBlock(fid) else {
                self.log("ce marked-full FAIL no-tv"); self.ceDump(); return
            }
            _ = tv.becomeFirstResponder()
            let py = "s le po ge he xie gong ding din er msn ren po ren po"
            Self.ceMarkedSig = ""; Self.ceMarkedStable = 0
            tv.setMarkedText(py, selectedRange: NSRange(
                location: py.utf16.count, length: 0))
            self.ceDump()
        }
        stepWait(10, { self.ceMarkedSettled() }) {
            ok in self.ceMarkedVerdict(settled: ok)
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
    static var ceMarkedSig = ""
    static var ceMarkedStable = 0
    /// 行为判据（锁行为不锁像素）：同行认 midY 落末分片行带；合法仅末行同行贴
    /// 分片右缘、或次行行首。左缘+末行同行恒假，哨兵 (0,-1) 亦假（落定门分账）。
    static func ceMarkedCoherent(caret: CGRect, last: CGRect,
                                 left: CGFloat) -> Bool {
        if caret.midY >= last.minY - 2 && caret.midY < last.maxY + 2 {
            return caret.minX > left + 2 && caret.minX >= last.maxX - 4
        }
        return caret.midY >= last.maxY - 2 && caret.minX <= left + 2
    }
    /// 量测一轮：全量布局后取 marked 末位 caretRect 与末分片，选区同位另账。
    func ceMarkedMeasure() -> (tv: UITextView, caret: CGRect, last: CGRect,
        frags: Int, left: CGFloat, right: CGFloat, selOK: Bool)? {
        let fid = ed.editingBlockId ?? "ce-plain"
        guard let tv = ed.tvForBlock(fid), tv.window != nil,
              tv.isFirstResponder, let mr = tv.markedTextRange
        else { return nil }
        tv.layoutIfNeeded()
        if let lm = tv.textLayoutManager { lm.ensureLayout(for: lm.documentRange) }
        let end = tv.offset(from: tv.beginningOfDocument, to: mr.end)
        guard let pos = tv.position(from: tv.beginningOfDocument,
                                    offset: end) else { return nil }
        let frags = tv.selectionRects(for: mr).map(\.rect).filter {
            !$0.isNull && $0.width > 0 && $0.height > 0 }
        guard let last = frags.max(by: { $0.minY < $1.minY })
        else { return nil }
        let pad = tv.textContainer.lineFragmentPadding
        return (tv, tv.caretRect(for: pos), last, frags.count,
                tv.textContainerInset.left + pad,
                tv.bounds.width - tv.textContainerInset.right - pad,
                tv.selectedRange.location == end
                    && tv.selectedRange.length == 0)
    }
    /// 落定门：矩形有效且含帧高签名连续两轮同账；哨兵/过渡帧恒不落定。
    func ceMarkedSettled() -> Bool {
        guard let m = ceMarkedMeasure() else {
            Self.ceMarkedStable = 0; return false
        }
        let c = m.caret
        guard c.minX.isFinite, c.minY.isFinite, c.height > 0,
              c.minX >= m.left - 2, c.minY >= 0, m.last.minY.isFinite
        else { Self.ceMarkedStable = 0; Self.ceMarkedSig = ""; return false }
        let sig = "\(Int(c.minX * 2)),\(Int(c.minY * 2)),\(m.frags),"
            + "\(Int(m.last.maxX * 2)),\(Int(m.last.maxY * 2)),"
            + "\(Int(m.tv.bounds.height * 2)),\(m.selOK ? 1 : 0)"
        Self.ceMarkedStable = sig == Self.ceMarkedSig
            ? Self.ceMarkedStable + 1 : 1
        Self.ceMarkedSig = sig
        return Self.ceMarkedStable >= 2
    }
    func ceMarkedVerdict(settled: Bool) {
        guard let m = ceMarkedMeasure() else {
            log("ce marked-full FAIL no-marked")
            ceDump(); return
        }
        let c = m.caret, last = m.last
        // 前提：须真折行或末分片近满行，否则亲和界未行使、PASS 假绿。
        let premise = m.frags >= 2
            || last.maxX >= m.left + (m.right - m.left) * 0.85
        // 负对照：拼合/哨兵形须拒、两合法形须受；对照不过主判不绿。
        let h = max(last.height, 1)
        func coh(_ x: CGFloat, _ y: CGFloat) -> Bool {
            Self.ceMarkedCoherent(caret: CGRect(
                x: x, y: y, width: 2, height: h), last: last, left: m.left)
        }
        let negOK = !coh(m.left, last.minY) && !coh(0, -1)
            && coh(last.maxX, last.minY) && coh(m.left, last.maxY + 2)
        log("ce marked-negctl " + (negOK ? "PASS" : "FAIL"))
        let coherent = Self.ceMarkedCoherent(
            caret: c, last: last, left: m.left)
        let pass = settled && premise && m.selOK && coherent && negOK
        let why = !settled ? " unsettled" : !premise ? " premise"
            : !m.selOK ? " sel-moved" : !coherent ? " splice"
            : !negOK ? " negctl" : ""
        log("ce marked-full " + (pass ? "PASS" : "FAIL" + why)
            + " caretX=\(Int(c.minX)) caretY=\(Int(c.minY))"
            + " caretH=\(Int(c.height)) lastMaxY=\(Int(last.maxY))"
            + " lastMaxX=\(Int(last.maxX)) frags=\(m.frags)"
            + " left=\(Int(m.left)) right=\(Int(m.right))"
            + " tvH=\(Int(m.tv.bounds.height)) selOK=\(m.selOK ? 1 : 0)")
        snap("ce", "marked-full"); m.tv.unmarkText(); ceDump()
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
                var lineH = 26.0
                if let tv = self.ed.tvForBlock(b.id),
                   let rc = tv.delegate
                       as? RunCoordinator {
                    tvW = tv.bounds.width
                    lineH = Double(tv.font?
                        .lineHeight ?? 26)
                    if let f = rc.segmentFrames[b.id] {
                        segW = f.width; segH = f.height
                    }
                    face = rc.faceLayers[b.id] == nil
                        ? 0 : 1
                    // 段高锁相对关系：长文本段须多行
                    // （段高 > 1.5 倍正文行高），不锁
                    // 单机像素值（旧 40 线 BU 改判）。
                    lineH = Double(tv.font?
                        .lineHeight ?? 26)
                }
                let pass = segW > 0
                    && segW <= tvW + 1
                    && segH > lineH * 1.5 && face == 0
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
            // 行为判读（不认类名/几何硬编）：
            // sheet 输入面=种子文可编辑
            // UITextView 在普通窗内可见在位；
            // 持焦=该面 firstResponder；键盘
            // 窗=非普通级窗与屏相交且高>0。
            func chk(_ n: String, _ ok: Bool,
                     _ d: String) {
                lines.append("imgtextcheck \(n) "
                    + (ok ? "PASS" : "FAIL")
                    + " " + d)
            }
            var inputs: [UITextView] = []
            func hunt(_ v: UIView) {
                if let tv = v as? UITextView,
                   tv.isEditable {
                    inputs.append(tv)
                }
                v.subviews.forEach(hunt)
            }
            for w in UIApplication.shared.windows
            where w.windowLevel == .normal {
                hunt(w)
            }
            let sheet = inputs.first {
                $0.text == "点击输入文字"
            } ?? inputs.first { $0.isFirstResponder }
            if let tv = sheet, let win = tv.window {
                let fr = tv.convert(tv.bounds, to: nil)
                let visible = !tv.isHidden
                    && tv.alpha > 0
                    && fr.width > 0 && fr.height > 0
                    && fr.intersects(win.bounds)
                chk("sheet-input", visible,
                    "seed=\(tv.text == "点击输入文字" ? 1 : 0)"
                    + " w=\(Int(fr.width))"
                    + " h=\(Int(fr.height))")
                // 焦点认 sheet 内任一可编辑面持焦
                // （263 判定 imgtext 红：种子面可见
                // 键盘窗在位，持焦面与种子面分叉
                // 即误红；行为是键盘焦点落 sheet）。
                let anyFR = inputs.contains {
                    $0.isFirstResponder }
                chk("keyboard-focus", anyFR,
                    "fr=\(anyFR ? 1 : 0)")
            } else {
                chk("sheet-input", false,
                    "inputs=\(inputs.count)")
                chk("keyboard-focus", false,
                    "inputs=\(inputs.count)")
            }
            let kbWin = UIApplication.shared.windows
                .first {
                    $0.windowLevel != .normal
                        && !$0.isHidden
                        && $0.bounds.height > 0
                        && $0.frame.intersects(
                            UIScreen.main.bounds)
                }
            chk("keyboard-window", kbWin != nil,
                "level="
                + "\(kbWin?.windowLevel.rawValue ?? -1)"
                + " h=\(Int(kbWin?.bounds.height ?? 0))")
            lines.append("DONE "
                + SimCheckTally.suffix(
                    lines: lines,
                    prefix: "imgtextcheck"))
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
    // 面板图标对比景（线 AT）：亮备忘底（玻璃面亮
    // 内容透出最坏界）+ 深色，更多菜单/导出子面板/
    // 斜杠面板三面同景判读图标可视性；浅色菜单景
    // 判读提亮档不伤浅色。截图归 workflow 产物。
    func openPanelContrastScene(kind: String,
                                dark: Bool) {
        if dark {
            UIApplication.shared.windows.first(
                where: { $0.isKeyWindow })?
                .overrideUserInterfaceStyle = .dark
        }
        let blk = BlockState(node: [
            "id": "sim-panelcontrast",
            "type": "paragraph",
            "children": [[
                "text": "面板图标深色可视性对照正文，"
                    + "菜单与斜杠面板同景判读。"]],
        ])
        let now = Clock.isoNow()
        var item = MemoItem(
            id: "sim-panel-contrast",
            title: "无标题", pinned: false,
            createdAt: now, updatedAt: now,
            blocks: [blk])
        // 导出主面板景（线 BA 扩围）用蓝备忘底
        // 复刻真机蓝玻璃最坏界；其余景亮底不变。
        item.raw["bgColor"] = kind == "export-main"
            ? "#3B5B8C" : "#E8E0D4"
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2) {
            switch kind {
            case "export", "export-main":
                EditorView.EditorUI.simCurrent?
                    .showMenu = true
                EditorView.EditorUI.simCurrent?
                    .showExport = true
            case "export-md", "export-html":
                // 导出子面板景（线 BA）：高保真+
                // WebP+大文件引导在位，MD/HTML
                // 两子面板深浅同景判读层级。
                let ui = EditorView.EditorUI.simCurrent
                ui?.showMenu = true
                ui?.showExport = true
                ExportImagePrefs.setTier(.high)
                ui?.exportOptsStamp += 1
                ui?.exportMdRecommendBundle = true
                ui?.exportMdFormBundle = false
                ui?.exportMdFormUser = false
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.8) {
                    ui?.exportSheetKind =
                        kind == "export-md" ? 1 : 2
                    // 子面板呈现会按估算重算引导
                    // （小样本判否），景前提在呈现
                    // 后回置，合并说明行同景可判。
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 1.2) {
                        ui?.exportMdRecommendBundle
                            = true
                        ui?.exportMdFormBundle = false
                        ui?.exportMdFormUser = false
                    }
                }
            case "slash":
                ed.slashQuery = ""
                ed.slashSel = 0
                ed.slashBrowse = true
                ed.slashBlockId = "sim-panelcontrast"
            default:
                EditorView.EditorUI.simCurrent?
                    .showMenu = true
            }
            DiagLog.shared.log(.info,
                "SIM panel-contrast kind=\(kind)"
                + " dark=\(dark ? 1 : 0)")
        }
    }

    // 恐龙头像深线宽12/浅22景（线L）：编辑页
    // 头像面判读深色细线牙列/眼部、浅色不回归。
    // 键盘圆角外观切换景（fix_ios_kb_paint_
    // appearance）：深色升键盘→切浅色→量键盘
    // 容器涂色须跟随浅色备忘底→切回深色同量。
    // underlay 期望认 T.bg 明暗档现算。
    // before 形态即用户照片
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
                   _ style: UIUserInterfaceStyle) {
            // 期望认 T.bg 现算（明暗档随令牌，
            // 写死 RGB 令牌改值即假红/假绿）。
            var wr: CGFloat = 0, wg: CGFloat = 0
            var wb: CGFloat = 0, wa: CGFloat = 0
            T.bgUI.resolvedColor(
                with: UITraitCollection(
                    userInterfaceStyle: style))
                .getRed(&wr, green: &wg, blue: &wb,
                        alpha: &wa)
            let want = (Int(wr * 255),
                        Int(wg * 255),
                        Int(wb * 255))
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
            check("dark-initial", .dark)
            win?.overrideUserInterfaceStyle = .light
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 7) {
            check("dark-to-light", .light)
            win?.overrideUserInterfaceStyle = .dark
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 9.5) {
            check("light-to-dark", .dark)
            // DONE 带检查总数（E 路）：计数
            // 谓词与 workflow "kb-paint
            // .* PASS|FAIL" 同式（首行
            // scene=kb-paint-appearance 前缀
            // 后为连字符不入账）。
            lines.append("DONE "
                + SimCheckTally.suffix(
                    lines: lines,
                    prefix: "kb-paint"))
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
}
#endif

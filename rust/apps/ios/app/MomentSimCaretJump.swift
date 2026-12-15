// 光标跳首行景（线G，2026-12-15 真机日志
// 08:39 heading2→bold→md enter 首行 quote）：
// 首行引用+文本+标题+加粗真序列断言光标恒
// 停目标段、无面板自动开；预览墨迹命中判
// 据与 mark drift 落焦恢复逐项 PASS。跨行
// 样式面真触摸景 planWrapTapReal 同文件
// （原 MixHeadBold 986 行近上限迁入）。
import Foundation
import SwiftUI
import UIKit

#if MOMENT_SIM_SCREENSHOTS
extension AuditMdRunner {
    func planCaretJumpHead() {
        step(0.9) {
            self.ed.wantsInitialFocus = false
            // 墨迹判据三态：帧内 edit、间隙空白
            // miss、底缘下 below。
            let frames = [CGRect(x: 16, y: 0,
                                 width: 120, height: 28)]
            let v1 = EditorModel.mdPreviewTapVerdict(
                location: CGPoint(x: 60, y: 14),
                frames: frames, boxH: 44)
            let v2 = EditorModel.mdPreviewTapVerdict(
                location: CGPoint(x: 300, y: 14),
                frames: frames, boxH: 44)
            let v3 = EditorModel.mdPreviewTapVerdict(
                location: CGPoint(x: 60, y: 40),
                frames: frames, boxH: 44)
            self.log("caret-jump verdict-ink "
                + "\(v1 == .edit ? "PASS" : "FAIL")"
                + " v=\(v1.rawValue)")
            self.log("caret-jump verdict-miss "
                + "\(v2 == .miss ? "PASS" : "FAIL")"
                + " v=\(v2.rawValue)")
            self.log("caret-jump verdict-below "
                + "\(v3 == .below ? "PASS" : "FAIL")"
                + " v=\(v3.rawValue)")
            self.ceDump()
        }
        // 真序列：首行引用段 + 文本段 + 目标段
        // 插标题原子后加粗种子，光标恒目标段。
        step(0.8) {
            self.ed.blocks = [
                self.para("cj-quote", "> 引用文字"),
                self.para("cj-text", "正文文本段落"),
                self.para("am-target", "")]
            self.ed.editingBlockId = "am-target"
            self.ed.focusBlockId = "am-target"
        }
        step(0.8) {
            self.type("标题前文本/", into: self.target())
        }
        step(0.6) { self.ed.applySlash("heading2") }
        step(0.8) {
            if self.ed.atomEdit != nil {
                self.ed.atomEdit?.draft = "标题"
                self.ed.commitAtomEdit()
            }
            self.type("/", into: self.target())
        }
        step(0.6) { self.ed.applySlash("bold") }
        step(0.8) {
            let ok = self.ed.editingBlockId
                    == "am-target"
                && self.ed.focusBlockId != "cj-quote"
                && self.ed.atomEdit == nil
            self.log("caret-jump bold-head "
                + "\(ok ? "PASS" : "FAIL")"
                + " edit=\(self.ed.editingBlockId ?? "nil")"
                + " focus=\(self.ed.focusBlockId ?? "nil")"
                + " atomEdit=\(self.ed.atomEdit == nil ? 0 : 1)")
            self.snap("caret-jump", "bold-head")
            self.ceDump()
        }
        // 其余标记同序：光标不跳首行。
        for act in ["italic", "highlight", "code",
                    "strikethrough", "hashtag"] {
            step(0.6) {
                self.ed.blocks = [
                    self.para("cj-quote", "> 引用文字"),
                    self.para("am-target", "文本")]
                self.ed.editingBlockId = "am-target"
                self.ed.focusBlockId = "am-target"
                self.type("/", into: self.target())
            }
            step(0.5) { self.ed.applySlash(act) }
            step(0.6) {
                let ok = self.ed.editingBlockId
                        == "am-target"
                    && self.ed.focusBlockId
                        != "cj-quote"
                self.log("caret-jump mark-\(act) "
                    + "\(ok ? "PASS" : "FAIL")"
                    + " edit="
                    + "\(self.ed.editingBlockId ?? "nil")")
                self.ceDump()
            }
        }
        // drift 提交落焦回原段不跳首行。
        step(0.6) {
            self.ed.blocks = [
                self.para("cj-quote", "> 引用文字"),
                self.para("am-target", "abcdef")]
            self.ed.focusBlockId = "cj-quote"
            let st = EditorModel.AtomEditState(
                blockId: "am-target", atomId: "",
                type: "bold", variant: "",
                draft: "xy", origDraft: "zz",
                markKind: "bold", url: "",
                markStart: 2, markLen: 2,
                markRun: ["text": "zz", "bold": true])
            self.ed.commitMarkEdit(st)
            let ok = self.ed.focusBlockId
                    == "am-target"
                && self.ed.pendingCaretOffset == 2
            self.log("caret-jump drift-focus "
                + "\(ok ? "PASS" : "FAIL")"
                + " focus=\(self.ed.focusBlockId ?? "nil")"
                + " pending="
                + "\(self.ed.pendingCaretOffset ?? -1)")
            self.snap("caret-jump", "drift")
            self.ceDump()
        }
    }

    // ── atom-panel：原子面板按钮溢出（线H，
    // 2026-12-15 真机 Callout 面板双钮半溢底
    // 缘）。锚行压下半屏逐型开面板，量测按钮
    // 行帧恒在面板帧内（底 ≤ 面板底−10）且面
    // 板不越屏底；callout 长草稿+深色复刻照
    // 片形态，quote 浅色对照。
    func planAtomPanel() {
        let types = ["callout", "quote",
                     "codeBlock", "formula",
                     "mathBlock", "heading",
                     "todo", "link", "bold",
                     "footnote"]
        step(0.9) {
            self.ed.wantsInitialFocus = false
            var blocks: [BlockState] =
                (0..<13).map {
                    self.para("ap-fill-\($0)",
                        "填充段落第\($0)行，把锚行压到下半屏。")
                }
            blocks.append(self.para(
                "am-target", "锚行原子所在段"))
            blocks += (0..<3).map {
                self.para("ap-tail-\($0)",
                    "下方长尾段落第\($0)行。")
            }
            self.ed.blocks = blocks
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
            UIApplication.shared.windows.first(
                where: { $0.isKeyWindow })?
                .overrideUserInterfaceStyle = .dark
        }
        for t in types {
            step(0.7) {
                if t == "quote" {
                    UIApplication.shared.windows
                        .first(where: { $0.isKeyWindow })?
                        .overrideUserInterfaceStyle =
                        .light
                }
                self.ed.atomPanelFrame = nil
                self.ed.atomPanelBtnFrame = nil
                self.ed.atomEdit =
                    EditorModel.AtomEditState(
                        blockId: "am-target",
                        atomId: "", type: t,
                        variant: "note",
                        draft: t == "callout"
                            ? String(repeating:
                                "提示内容长草稿溢出量测",
                                count: 12)
                            : "草稿文字",
                        origDraft: "草稿文字",
                        level: 2, lang: "swift",
                        checked: false, start: 1,
                        markKind: t == "bold"
                            ? "bold" : "",
                        url: t == "link"
                            ? "https://example.com"
                            : "")
            }
            stepWait(8, {
                self.ed.atomPanelFrame != nil
                    && self.ed.atomPanelBtnFrame
                        != nil
            }) { ok in
                let pf = self.ed.atomPanelFrame
                let bf = self.ed.atomPanelBtnFrame
                let winH = UIApplication.shared
                    .connectedScenes
                    .compactMap { $0 as? UIWindowScene }
                    .flatMap(\.windows)
                    .first(where: \.isKeyWindow)?
                    .bounds.height ?? 852
                let pass = ok && pf != nil
                    && bf != nil
                    && bf!.maxY <= pf!.maxY - 10
                    && bf!.minY >= pf!.minY
                    && pf!.maxY <= winH - 8
                    && bf!.height >= 40
                self.log("atom-panel \(t)"
                    + " \(pass ? "PASS" : "FAIL")"
                    + " panelBottom="
                    + "\(Int(pf?.maxY ?? -1))"
                    + " btnBottom="
                    + "\(Int(bf?.maxY ?? -1))"
                    + " panelH="
                    + "\(Int(pf?.height ?? -1))"
                    + " winH=\(Int(winH))")
                self.snap("atom-panel", t)
                self.ed.atomEdit = nil
                self.ceDump()
            }
        }
    }
    /// 跨行样式面真触摸景（2026-12-15 真机
    /// 18:13）：标签/粗体跨行后点次行续打文
    /// 本不得开面板（union 包围矩形劫持），
    /// 点次行面分片仍开面板。4 目标 idb tap：
    /// hashtag 分片/续打 plain/bold 分片/续打。
    /// 景几何自校准（run49525139824 定因）：
    /// 旧景固定 fill=19 按窄屏标定，393 宽下
    /// bold 整面落首行（frags=1、末端 x=385），
    /// plain 目标 maxX+51 盲算至 x=436 越界，
    /// 且 hashtag 尾全为标签字、无续打字形。
    /// 根治：先探针量实测行容量 cap（首行分片
    /// 宽/字宽），fill 由 cap 派生使面必跨行、
    /// 续打必同次行且落在 union 包围矩形内；
    /// plain 目标认续打字形 selectionRects 实
    /// 帧，不认算术偏移。几何逐项自检记行，
    /// 不成立记 BAD 由 workflow 硬门拒收。
    func planWrapTapReal() {
        step(0.9) {
            self.ed.wantsInitialFocus = false
            self.ed.blocks = [
                self.para("wt9", String(
                    repeating: "哦", count: 60)),
                self.para("wt-below", "下行对照乙"),
            ]
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
            UIApplication.shared.sendAction(
                #selector(UIResponder
                    .resignFirstResponder),
                to: nil, from: nil, for: nil)
        }
        step(1.5) {
            var cap = 0
            if let tv = self.ed.tvForBlock("wt9") {
                let rc = tv.delegate
                    as? RunCoordinator
                let base = rc?.runMap.segment(
                    forBlockId: "wt9")?.range
                    .location ?? 0
                func frags(_ r: NSRange)
                    -> [CGRect] {
                    guard let p0 = tv.position(
                            from: tv
                                .beginningOfDocument,
                            offset: r.location),
                          let p1 = tv.position(
                            from: tv
                                .beginningOfDocument,
                            offset: r.location
                                + r.length),
                          let tr = tv.textRange(
                            from: p0, to: p1)
                    else { return [] }
                    return tv.selectionRects(for: tr)
                        .map(\.rect)
                        .filter { $0.width > 0 }
                }
                let line = frags(NSRange(
                    location: base, length: 60))
                let ch = frags(NSRange(
                    location: base, length: 1))
                if let lw = line.first?.width,
                   let cw = ch.first?.width,
                   cw > 0 {
                    cap = Int((lw / cw).rounded())
                    self.log("wraptap probe cap=\(cap)"
                        + " charW=\(Int(cw))"
                        + " lineW=\(Int(lw))"
                        + " winW=\(Int(tv.window?.bounds.width ?? 0))")
                }
            }
            if cap < 12 {
                self.log("wraptap geometry BAD"
                    + " probe cap=\(cap)")
                cap = max(cap, 12)
            }
            // fill 派生：hashtag 面 #+5 字、bold
            // 面 6 字，均只余约 2 字位在首行，
            // 面体必跨至次行；续打 5 字同次行
            // 面后、union 包围矩形内（劫持景）。
            let fillTag = String(repeating: "哦",
                                 count: cap - 3)
            let fillBold = String(repeating: "哦",
                                  count: cap - 2)
            self.ed.blocks = [
                BlockState(node: [
                    "id": "wt9", "type": "paragraph",
                    "children": [
                        ["text": fillTag
                            + " #文字哦里咯 哦里咯来咯"],
                    ]]),
                BlockState(node: [
                    "id": "wt8", "type": "paragraph",
                    "children": [
                        ["text": fillBold + " "],
                        ["text": "文字文字文字",
                         "bold": true],
                        ["text": "哦里咯来咯"],
                    ]]),
                self.para("wt-below", "下行对照乙"),
            ]
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
            UIApplication.shared.sendAction(
                #selector(UIResponder
                    .resignFirstResponder),
                to: nil, from: nil, for: nil)
            self.mhbDump()
        }
        step(1.5) {
            for bid in ["wt9", "wt8"] {
                guard let tv = self.ed
                        .tvForBlock(bid),
                      let b = self.ed.blocks.first(
                        where: { $0.id == bid })
                else {
                    self.log("wraptap \(bid) tv=nil")
                    self.log("wraptap geometry BAD"
                        + " \(bid) tv=nil")
                    continue
                }
                let rc = tv.delegate
                    as? RunCoordinator
                let base = rc?.runMap.segment(
                    forBlockId: bid)?.range.location
                    ?? 0
                let winW = tv.window?.bounds.width
                    ?? 0
                func frags(_ r: NSRange)
                    -> [CGRect] {
                    guard r.location + r.length
                            <= (tv.attributedText?
                                .length ?? 0),
                          let p0 = tv.position(
                            from: tv
                                .beginningOfDocument,
                            offset: r.location),
                          let p1 = tv.position(
                            from: tv
                                .beginningOfDocument,
                            offset: r.location
                                + r.length),
                          let tr = tv.textRange(
                            from: p0, to: p1)
                    else { return [] }
                    return tv.selectionRects(for: tr)
                        .map(\.rect)
                        .filter { $0.width > 0 }
                }
                for f in InlineTapFaces.faces(
                    blocks: [(b, base)]) {
                    let ff = frags(f.storageRange)
                    guard let last = ff.last
                    else { continue }
                    let win = tv.convert(last, to: nil)
                    self.log("wraptap target"
                        + " expect=\(f.type)"
                        + " frags=\(ff.count)"
                        + " x=\(Int(win.midX))"
                        + " y=\(Int(win.midY))")
                    // 续打 plain 目标认面后字形实
                    // 帧（跳分隔空格取 3 字），不认
                    // 面端算术偏移。
                    var pLoc = f.storageRange.location
                        + f.storageRange.length
                    let ns = (tv.attributedText?
                        .string ?? "") as NSString
                    if pLoc < ns.length,
                       ns.substring(with: NSRange(
                        location: pLoc, length: 1))
                        == " " {
                        pLoc += 1
                    }
                    let plainRange = NSRange(
                        location: pLoc, length: 3)
                    let pf = frags(plainRange)
                    guard let pFirst = pf.first
                    else {
                        self.log("wraptap geometry BAD"
                            + " \(f.type) plain=nil")
                        continue
                    }
                    let pWin = tv.convert(pFirst,
                                          to: nil)
                    self.log("wraptap target"
                        + " expect=plain"
                        + " frags=\(ff.count)"
                        + " x=\(Int(pWin.midX))"
                        + " y=\(Int(pWin.midY))")
                    // 几何自检：面跨行、双目标屏
                    // 内、续打与面末分片同行且在
                    // 其右、续打中心落 union 包围
                    // 矩形内（旧劫持景真实成立）。
                    let union = ff.reduce(
                        CGRect.null) {
                        $0.union($1) }
                    let ok = ff.count >= 2
                        && win.midX >= 0
                        && win.midX < winW
                        && pWin.midX >= 0
                        && pWin.midX < winW
                        && abs(pFirst.midY
                               - last.midY) <= 2
                        && pFirst.minX >= last.maxX - 1
                        && union.contains(CGPoint(
                            x: pFirst.midX,
                            y: pFirst.midY))
                    self.log("wraptap geometry "
                        + (ok ? "ok " : "BAD ")
                        + f.type
                        + " frags=\(ff.count)"
                        + " winW=\(Int(winW))")
                }
            }
            self.snap("wraptap", "before")
            self.mhbDump()
        }
        // 序门：面开面板后辞焦清会话，plain 只
        // 认同块续打点按新落的 editing/focus，
        // 面 tap 残留会话不得冒认 plain。
        var pendingPlain: String? = nil
        var faceOpened = 0
        var plainOpened = 0
        for _ in 0..<90 {
            step(1) {
                if let st = self.ed.atomEdit {
                    faceOpened += 1
                    pendingPlain = st.blockId
                    self.log("wraptap opened"
                        + " \(st.type)")
                    self.ed.atomEdit = nil
                    UIApplication.shared.sendAction(
                        #selector(UIResponder
                            .resignFirstResponder),
                        to: nil, from: nil, for: nil)
                    self.ed.editingBlockId = nil
                    self.ed.focusBlockId = nil
                    self.mhbDump()
                } else if let want = pendingPlain,
                          (self.ed.editingBlockId
                            == want
                            || self.ed.focusBlockId
                            == want) {
                    plainOpened += 1
                    pendingPlain = nil
                    self.log("wraptap opened plain")
                    UIApplication.shared.sendAction(
                        #selector(UIResponder
                            .resignFirstResponder),
                        to: nil, from: nil, for: nil)
                    self.ed.editingBlockId = nil
                    self.ed.focusBlockId = nil
                    self.mhbDump()
                }
            }
        }
        step(1) {
            self.log("wraptap after"
                + " face=\(faceOpened)"
                + " plain=\(plainOpened)"
                + " pending="
                + (pendingPlain ?? "nil")
                + " editing="
                + (self.ed.editingBlockId ?? "nil"))
            self.snap("wraptap", "after")
            self.mhbDump()
        }
    }
}
#endif

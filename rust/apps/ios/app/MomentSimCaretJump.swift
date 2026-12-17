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
    /// 宿主自建（audit49532294758 二修定因）：
    /// cap=23/winW=402 探针成立、bold ok，唯
    /// wt9 tv=nil——非时序：hashtag 字面段经
    /// effectiveMdKind 改判 rich，失焦段
    /// mdSessionState=preview、RunFormation
    /// 断游程走 MdPreviewView，编辑宿主根本
    /// 不建、tv 永不注册（等多久都 nil）；
    /// bold 为 run 标记、文本无 MD 语法
    /// kind=none 恒 source 宿主，故独 wt9 缺。
    /// 真机 18:13 劫持发生在编辑段内（编辑
    /// 宿主 handleAtomTap 逐分片命中），景
    /// 须同路：wt9 置 editing 建游程宿主，
    /// 宿主物化（tv+window+段表）以 stepWait
    /// 条件等待不认固定延时；面/plain 四 tap
    /// 全程保编辑态不辞焦翻预览（翻预览既
    /// 漂移后续坐标、plain 亦改测预览路而非
    /// 劫持原路），plain 序门改认 caret 落
    /// 续打区间（面 tap caret 至多落面末=
    /// plain 起点，严格大于才认，残留会话
    /// 不冒认）。
    func planWrapTapReal() {
        var plainCaretRanges: [String: NSRange]
            = [:]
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
        stepWait(8, {
            guard let tv = self.ed.tvForBlock("wt9"),
                  tv.window != nil,
                  let rc = tv.delegate
                    as? RunCoordinator
            else { return false }
            return rc.runMap.segment(
                forBlockId: "wt9") != nil
        }) { hostOk in
            var cap = 0
            if !hostOk {
                self.log("wraptap geometry BAD"
                    + " probe host-timeout")
            }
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
            // 建宿主：hashtag 段失焦恒 preview
            // 无编辑宿主（定因见函数注），置
            // editing 使 RunFormation 例外保游
            // 程、mdSessionState=editing；focus
            // 不置（不触发落焦认领/键盘，量测
            // 坐标与首 tap 前形态一致）。
            self.ed.editingBlockId = "wt9"
            self.ed.focusBlockId = nil
            UIApplication.shared.sendAction(
                #selector(UIResponder
                    .resignFirstResponder),
                to: nil, from: nil, for: nil)
            self.mhbDump()
        }
        stepWait(8, {
            ["wt9", "wt8"].allSatisfy { bid in
                guard let tv = self.ed
                        .tvForBlock(bid),
                      tv.window != nil,
                      tv.bounds.width > 0,
                      let rc = tv.delegate
                        as? RunCoordinator
                else { return false }
                return rc.runMap.segment(
                    forBlockId: bid) != nil
            }
        }) { hostOk in
            if !hostOk {
                self.log("wraptap geometry BAD"
                    + " host-timeout")
            }
            for bid in ["wt9", "wt8"] {
                guard let tv = self.ed
                        .tvForBlock(bid),
                      let b = self.ed.blocks.first(
                        where: { $0.id == bid })
                else {
                    self.log("wraptap \(bid) tv=nil"
                        + " branch="
                        + (self.ed.blocks.first(
                            where: { $0.id == bid })
                            .map {
                                self.ed.mdBranch(
                                    for: $0)
                            } ?? "noblock"))
                    self.log("wraptap geometry BAD"
                        + " \(bid) tv=nil")
                    continue
                }
                self.log("wraptap host \(bid)"
                    + " branch="
                    + self.ed.mdBranch(for: b)
                    + " kind="
                    + self.ed.mdKind(for: b))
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
                    plainCaretRanges[bid]
                        = plainRange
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
        // 序门：面开面板后只关面板、保编辑态
        // （辞焦清会话会令 wt9 翻预览、漂移后
        // 续坐标且 plain 改测预览路，见函数
        // 注）；plain 只认 caret 新落续打区间
        // （严格大于 plain 起点：面 tap caret
        // 至多面末=plain 起点，残留会话/面落
        // 点不冒认；plain tap 若被 union 劫持
        // 开面板则记 opened 面型、序对不上
        // workflow 硬门拒收）。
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
                    self.mhbDump()
                } else if let want = pendingPlain,
                          let pr = plainCaretRanges[
                            want],
                          let tv = self.ed
                            .tvForBlock(want),
                          tv.selectedRange.location
                            > pr.location,
                          tv.selectedRange.location
                            <= pr.location
                                + pr.length {
                    plainOpened += 1
                    pendingPlain = nil
                    // opened 行格式恒定（workflow
                    // 逐词对序），caret 另行记账。
                    self.log("wraptap plain-caret"
                        + " \(want) caret="
                        + "\(tv.selectedRange.location)")
                    self.log("wraptap opened plain")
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

// 输入态弹窗挤压景（fix_ios_editor_popup_kb，
// 用户 2026-12-15 真机图）：输入态真点更多→
// 背景色，断言键盘收起、色圆 4 列、底表高随
// 内容。workflow idb 真点两段坐标（本景落盘）。
enum BgPopupProbe {
    static var kbTop: CGFloat = 0
    static var token: NSObjectProtocol?
}
extension AuditMdRunner {
    func bgFlush() {
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? lines.joined(separator: "\n").write(
            to: dir.appendingPathComponent(
                "audit-md-\(scene).txt"),
            atomically: true, encoding: .utf8)
    }
    func planBgPopupKb() {
        BgPopupProbe.token = NotificationCenter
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
                    BgPopupProbe.kbTop =
                        f.minY < winH - 1 ? f.minY : 0
                }
            }
        stepWait(30, {
            BgPopupProbe.kbTop > 0
                && self.ed.editingBlockId != nil
        }) { ok in
            let win = UIApplication.shared
                .connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap(\.windows)
                .first(where: \.isKeyWindow)
            let w = win?.bounds.width ?? 393
            let top = win?.safeAreaInsets.top ?? 59
            self.log("bgpop more x=\(Int(w - 39))"
                + " y=\(Int(top + 30))"
                + " kbTop=\(Int(BgPopupProbe.kbTop))"
                + " editing=\(self.ed.editingBlockId ?? "nil")"
                + " ok=\(ok ? 1 : 0)")
            self.bgFlush()
        }
        stepWait(40, {
            EditorView.EditorUI.simCurrent?
                .showMenu == true
        }) { ok in
            let ui = EditorView.EditorUI.simCurrent
            let f = ui?.menuPanelFrame ?? .zero
            // 背景行 = 面板末行：面板顶 = safeTop+56，
            // 内容高 menuPanelH 实测，末行中心 =
            // 顶+内容高-35（frame 受键盘期限高钳制，
            // 不认 frame.maxY，run49549773672 实证
            // 点中导出行）。
            let win = UIApplication.shared
                .connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap(\.windows)
                .first(where: \.isKeyWindow)
            let top = (win?.safeAreaInsets.top ?? 62)
                + 56
            let bgY = top + (ui?.menuPanelH ?? 272)
                - 35
            self.log("bgpop bgrow"
                + " x=\(Int(f.midX))"
                + " y=\(Int(bgY))"
                + " frameY=\(Int(f.minY))"
                + " frameH=\(Int(f.height))"
                + " panelH=\(Int(ui?.menuPanelH ?? 0))"
                + " menu=\(ok ? 1 : 0)"
                + " kbTop=\(Int(BgPopupProbe.kbTop))")
            self.bgFlush()
        }
        stepWait(40, {
            EditorView.EditorUI.simCurrent?
                .showBgSheet == true
        }) { ok in
            self.log("bgpop sheet-open"
                + " \(ok ? "PASS" : "FAIL")"
                + " kbTop=\(Int(BgPopupProbe.kbTop))")
        }
        step(1.2) {
            let ui = EditorView.EditorUI.simCurrent
            let cols = ui.map {
                "\($0.bgSheetColumns)"
            } ?? "?"
            let h = Double(ui?.bgSheetH ?? 0)
            self.log("bgpop kb-dismissed"
                + " \(BgPopupProbe.kbTop == 0 ? "PASS" : "FAIL")"
                + " kbTop=\(Int(BgPopupProbe.kbTop))")
            self.log("bgpop columns4"
                + " \(cols == "4" ? "PASS" : "FAIL")"
                + " cols=\(cols)")
            self.log("bgpop sheet-height"
                + " \(h > 0 && h < 460 ? "PASS" : "FAIL")"
                + " sheetH=\(Int(h))")
        }
    }
}

// 背景色保持景（线 H，用户 2026-12-17 真机报
// 8 色选后瞬间变回默认、图片正常）：真点按全
// 链——更多→背景行→色点（workflow idb 逐个真
// 点本景落盘坐标），逐色断言模型生效+落盘保持
// +渲染面底色逐值（memo-background 层解析色
// = memoBgUI(hex)）；pop 重进回读+渲染保持；
// 点色后立即 pop 的快速退出单独一支；图↔色
// 互切不串、移除色回落默认。旧景（undo-blocks
// 等）直调模型生效单点绕过点按路，本景只认真
// 点按序列。定因账（自验批 a0f9ce86 对账）：
// 根因 = 线 D 采样链清链误清备忘背景层合法满
// 幅绘制面（模型/落盘全对、渲染被抹，图片面
// 有 contents 不受清），修复 = 清链豁免该层；
// 本景早期轮次的错周期迟到经点按时刻对账定
// 性为 idb 驱动停滞使断言窗错位（49958010791
// dot-c2 迟到 48s），断言改锚底表卸载落地。
extension AuditMdRunner {
    private var bgcUI: EditorView.EditorUI? {
        EditorView.EditorUI.simCurrent
    }
    private func bgcTap(_ tag: String,
                        _ x: CGFloat, _ y: CGFloat) {
        log("bgcolor tap tag=\(tag)"
            + " x=\(Int(x)) y=\(Int(y))")
        bgFlush()
    }
    private func bgcPersisted() -> String? {
        library.memos.first {
            $0.id == ed.item.id
        }?.bgColor
    }
    /// 快轮询步（20ms）：rapidexit 支须在点按落
    /// 定后 220ms 生效窗内 pop，stepWait 的
    /// 250ms 轮询粒度不够。
    private func stepFast(
        _ timeout: Double,
        _ cond: @escaping () -> Bool,
        _ body: @escaping (Bool) -> Void) {
        var left = max(1, Int(timeout / 0.02))
        steps.append((0.02, {
            if cond() { body(true); return true }
            left -= 1
            if left <= 0 { body(false); return true }
            return false
        }))
    }
    private func bgcOpenSheet(_ tag: String,
                              _ attempt: Int = 0) {
        stepWait(30, { self.bgcUI != nil }) { _ in
            let win = UIApplication.shared
                .connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap(\.windows)
                .first(where: \.isKeyWindow)
            let w = win?.bounds.width ?? 393
            let top = win?.safeAreaInsets.top ?? 59
            self.bgcTap("more-\(tag)", w - 39,
                        top + 30)
        }
        stepWait(30, {
            self.bgcUI?.showMenu == true
        }) { _ in
            let ui = self.bgcUI
            let f = ui?.menuPanelFrame ?? .zero
            let win = UIApplication.shared
                .connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap(\.windows)
                .first(where: \.isKeyWindow)
            let top = (win?.safeAreaInsets.top ?? 62)
                + 56
            let bgY = top + (ui?.menuPanelH ?? 272)
                - 35
            self.bgcTap("bgrow-\(tag)", f.midX, bgY)
        }
        stepWait(30, {
            guard let ui = self.bgcUI,
                  ui.showBgSheet else { return false }
            return ui.bgDotFrames.count >= 8
                && ui.bgDotFrames[0].width > 0
        }) { ok in
            if !ok {
                // 开表两试：菜单/背景行真点偶发落空
                // （CI 49951933767 c4 步）重发一轮，
                // 防景侧假红冒充产品红。
                if attempt == 0 {
                    self.bgcOpenSheet(tag, 1)
                } else {
                    self.log("bgcolor sheet-\(tag) FAIL")
                    self.bgFlush()
                }
            }
        }
    }
    /// 落地锚定：底表卸载 = 色点真点落地证据。
    /// workflow idb 驱动偶发数十秒停滞（CI
    /// 49958010791 dot-c2 迟到 48s），断言窗锚
    /// 落地而非锚点按日志时刻，驱动延迟不冒充
    /// 产品红；点按落空时底表不卸载、断言照红。
    private func bgcWaitDismissed() {
        stepWait(40, {
            self.bgcUI?.showBgSheet == false
        }) { _ in }
    }
    /// 渲染面判读（线 H 根因锁）：备忘背景层
    /// （memo-background）底色解析值须等于
    /// memoBgUI(hex)——采样链清链误清合法满幅
    /// 绘制面时模型/落盘全对而渲染回默认，本
    /// 断言是唯一能红的面（自验批定因）。
    private func bgcRendered(_ hex: String)
        -> (Bool, String) {
        func find(_ v: UIView) -> UIView? {
            if v.accessibilityIdentifier
                == "memo-background" { return v }
            for c in v.subviews {
                if let r = find(c) { return r }
            }
            return nil
        }
        let win = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
        guard let win, let bgv = find(win),
              let bgc = bgv.backgroundColor else {
            return (false, "layer-missing")
        }
        var r: CGFloat = 0, g: CGFloat = 0
        var b: CGFloat = 0, a: CGFloat = 0
        bgc.resolvedColor(with: bgv.traitCollection)
            .getRed(&r, green: &g, blue: &b, alpha: &a)
        var er: CGFloat = 0, eg: CGFloat = 0
        var eb: CGFloat = 0, ea: CGFloat = 0
        T.memoBgUI(hex)
            .resolvedColor(with: bgv.traitCollection)
            .getRed(&er, green: &eg, blue: &eb,
                    alpha: &ea)
        let ok = a > 0.95
            && abs(r - er) < 0.02
            && abs(g - eg) < 0.02
            && abs(b - eb) < 0.02
        return (ok, "rgb=\(Int(r * 255)),"
            + "\(Int(g * 255)),\(Int(b * 255))")
    }
    private func bgcPick(_ idx: Int, _ tag: String) {
        bgcOpenSheet(tag)
        step(1.0) {
            let f = self.bgcUI?.bgDotFrames[idx]
                ?? .zero
            self.bgcTap("dot-\(tag)", f.midX, f.midY)
        }
        bgcWaitDismissed()
        let hex = BgSheetView.bgColors[idx]
        stepWait(8, { self.ed.bgColor == hex }) { ok in
            self.log("bgcolor c\(idx) applied"
                + " \(ok ? "PASS" : "FAIL")"
                + " bg=\(self.ed.bgColor ?? "nil")")
            self.bgFlush()
        }
        step(1.4) {
            let p = self.bgcPersisted()
            self.log("bgcolor c\(idx) persisted"
                + " \(p == hex ? "PASS" : "FAIL")"
                + " stored=\(p ?? "nil")")
            self.bgFlush()
        }
        step(1.0) {
            let (ok, rgb) = self.bgcRendered(hex)
            self.log("bgcolor c\(idx) rendered"
                + " \(ok ? "PASS" : "FAIL") \(rgb)")
            self.bgFlush()
        }
    }
    private func bgcPop() {
        EditorHostingController.active?
            .navigationController?
            .popViewController(animated: true)
    }
    private func bgcRepush() {
        stepWait(20, {
            EditorHostingController.active == nil
        }) { _ in
            guard let item = self.library.memos
                .first(where: {
                    $0.id == self.ed.item.id
                }) else { return }
            let fresh = EditorModel(
                item: item, library: self.library)
            fresh.wantsInitialFocus = false
            self.ed = fresh
            self.pushEditor?(fresh)
        }
        stepWait(20, {
            EditorHostingController.active != nil
        }) { _ in }
    }
    func planBgColorHold() {
        stepWait(30, { self.bgcUI != nil }) { ok in
            self.log("bgcolor setup"
                + " \(ok ? "ok" : "FAIL")"
                + " memo=\(self.ed.item.id)")
            self.bgFlush()
        }
        for i in 0..<8 { bgcPick(i, "c\(i)") }
        // 重进回读：pop 后以落盘项重建模型 push，
        // 认 init 回读值（真重进同路）。
        step(0.5) { self.bgcPop() }
        bgcRepush()
        let hex7 = BgSheetView.bgColors[7]
        stepWait(8, { self.ed.bgColor == hex7 }) { ok in
            self.log("bgcolor reenter"
                + " \(ok ? "PASS" : "FAIL")"
                + " bg=\(self.ed.bgColor ?? "nil")")
            self.bgFlush()
        }
        step(1.0) {
            let (ok, rgb) = self.bgcRendered(hex7)
            self.log("bgcolor reenter-rendered"
                + " \(ok ? "PASS" : "FAIL") \(rgb)")
            self.bgFlush()
        }
        // 生命周期竞态：点色落定（bgClosing 置位）
        // 后立即 pop，生效若依赖 220ms 后回调+
        // 防抖落盘，本支必红。
        bgcOpenSheet("rx")
        step(1.0) {
            let f = self.bgcUI?.bgDotFrames[3]
                ?? .zero
            self.bgcTap("dot-rx", f.midX, f.midY)
        }
        stepFast(40, {
            self.bgcUI?.bgClosing == true
        }) { ok in
            self.log("bgcolor rx-tap"
                + " \(ok ? "landed" : "FAIL")")
            self.bgFlush()
            self.bgcPop()
        }
        bgcRepush()
        let hex3 = BgSheetView.bgColors[3]
        stepWait(8, { self.ed.bgColor == hex3 }) { ok in
            self.log("bgcolor rapidexit"
                + " \(ok ? "PASS" : "FAIL")"
                + " bg=\(self.ed.bgColor ?? "nil")")
            self.bgFlush()
        }
        // 图↔色互切不串（选图回程在 sim 无真
        // picker，setBgImage 为选图落值同单点）。
        step(0.3) {
            self.ed.setBgImage("fid-bgcolor-sim")
            let ok = self.ed.bgImageFileId
                == "fid-bgcolor-sim"
            self.log("bgcolor img-set"
                + " \(ok ? "PASS" : "FAIL")")
            self.bgFlush()
        }
        bgcOpenSheet("ic")
        step(1.0) {
            let f = self.bgcUI?.bgDotFrames[1]
                ?? .zero
            self.bgcTap("dot-ic", f.midX, f.midY)
        }
        bgcWaitDismissed()
        let hex1 = BgSheetView.bgColors[1]
        stepWait(8, {
            self.ed.bgColor == hex1
                && self.ed.bgImageFileId == nil
        }) { ok in
            self.log("bgcolor img-to-color"
                + " \(ok ? "PASS" : "FAIL")"
                + " bg=\(self.ed.bgColor ?? "nil")"
                + " fid=\(self.ed.bgImageFileId ?? "nil")")
            self.bgFlush()
        }
        step(0.3) {
            self.ed.setBgImage("fid-bgcolor-sim")
            let ok = self.ed.bgImageFileId != nil
                && self.ed.bgColor == hex1
            self.log("bgcolor color-kept"
                + " \(ok ? "PASS" : "FAIL")"
                + " bg=\(self.ed.bgColor ?? "nil")")
            self.bgFlush()
        }
        step(0.3) {
            self.ed.setBgImage(nil)
            let ok = self.ed.bgImageFileId == nil
                && self.ed.bgColor == hex1
            self.log("bgcolor img-remove"
                + " \(ok ? "PASS" : "FAIL")"
                + " bg=\(self.ed.bgColor ?? "nil")")
            self.bgFlush()
        }
        // 移除色回落默认（真点移除钮）。
        bgcOpenSheet("rm")
        stepWait(10, {
            (self.bgcUI?.bgRemoveFrame?.width ?? 0)
                > 0
        }) { _ in
            let f = self.bgcUI?.bgRemoveFrame ?? .zero
            self.bgcTap("remove", f.midX, f.midY)
        }
        bgcWaitDismissed()
        stepWait(8, { self.ed.bgColor == nil }) { ok in
            self.log("bgcolor remove-applied"
                + " \(ok ? "PASS" : "FAIL")"
                + " bg=\(self.ed.bgColor ?? "nil")")
            self.bgFlush()
        }
        step(1.4) {
            let p = self.bgcPersisted()
            self.log("bgcolor remove-persisted"
                + " \(p == nil ? "PASS" : "FAIL")"
                + " stored=\(p ?? "nil")")
            self.bgFlush()
        }
    }
}
#endif

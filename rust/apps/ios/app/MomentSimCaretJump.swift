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
        // drift 提交落焦回原段不跳首行。断言锁
        // 落点结果不锁在飞意图：落焦同拍投递完
        // 成时 didBegin 退役意图（focus/pending
        // 双清，CI 50379614195 截图实证光标已落
        // am-target 偏移 2 而同拍读 focus=nil 误
        // 红），同拍读意图与投递完成竞速。改有
        // 界等落点落定：意图在飞（focus 指目标
        // +pending=2）或已投递（目标段持焦且光
        // 标簇偏移=2）任一成立，且会话不落首行
        // 引用段。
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
        }
        stepWait(8, {
            if self.ed.focusBlockId == "am-target",
               self.ed.pendingCaretOffset == 2 {
                return true
            }
            guard let tv = self.ed
                    .tvForBlock("am-target"),
                  tv.isFirstResponder,
                  let rc = tv.delegate
                    as? RunCoordinator,
                  let loc = rc.runMap.locate(
                    tv.selectedRange.location),
                  loc.block.id == "am-target"
            else { return false }
            return EditorModel.charOffset(
                text: loc.block.text,
                utf16: loc.local) == 2
        }) { landed in
            var caret = -1
            var caretBlock = "nil"
            if let tv = self.ed
                    .tvForBlock("am-target"),
               let rc = tv.delegate
                    as? RunCoordinator,
               let loc = rc.runMap.locate(
                tv.selectedRange.location) {
                caretBlock = loc.block.id
                caret = EditorModel.charOffset(
                    text: loc.block.text,
                    utf16: loc.local)
            }
            let ok = landed
                && self.ed.editingBlockId
                    != "cj-quote"
                && self.ed.focusBlockId
                    != "cj-quote"
                && caretBlock != "cj-quote"
            self.log("caret-jump drift-focus "
                + "\(ok ? "PASS" : "FAIL")"
                + " focus=\(self.ed.focusBlockId ?? "nil")"
                + " pending="
                + "\(self.ed.pendingCaretOffset ?? -1)"
                + " caret=\(caretBlock):\(caret)"
                + " edit="
                + "\(self.ed.editingBlockId ?? "nil")")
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
        // 放置钳制式判别（2026-12-24 首点面板
        // 被键盘压）：首开锚沉键盘下期望顶 461
        // 高 209 可见底界 478，未钳底 670 越界
        // （负对照），钳后底贴 466；二次锚已
        // 入可见区期望顶 234 钳制不动；键盘未
        // 升满屏底界 852 不钳。
        step(0.1) {
            let first = EditorView
                .panelTopClamped(
                    desired: 461, height: 209,
                    visBottom: 478)
            let second = EditorView
                .panelTopClamped(
                    desired: 234, height: 209,
                    visBottom: 478)
            let noKb = EditorView
                .panelTopClamped(
                    desired: 461, height: 209,
                    visBottom: 852)
            let ok = 461 + 209 > 478
                && first + 209 <= 478 - 12
                && second == 234
                && noKb == 461
            self.log("atom-panel place-clamp "
                + "\(ok ? "PASS" : "FAIL")"
                + " firstTop=\(Int(first))"
                + " secondTop=\(Int(second))"
                + " noKbTop=\(Int(noKb))")
            // 高度预算（2027-01-01 双栏真机）：
            // 可见高 270、锚下 120/锚上 54 均
            // 小于所需 251，旧账压到 120 裁
            // chip（负对照）；新账认全可见高
            // 246，顶钳 12、底 258 不越键盘顶
            // 270。单列回归：锚下 300 放得下
            // 认 300、上翻锚上 263 认 263，
            // 与旧账逐值相同。
            let duo = EditorView.panelMaxH(
                needH: 251, belowSpace: 120,
                aboveSpace: 54, visBottom: 270,
                flipped: false)
            let duoTop = EditorView
                .panelTopClamped(
                    desired: 138, height: duo,
                    visBottom: 270)
            let single = EditorView.panelMaxH(
                needH: 251, belowSpace: 300,
                aboveSpace: 54, visBottom: 478,
                flipped: false)
            let flip = EditorView.panelMaxH(
                needH: 251, belowSpace: 120,
                aboveSpace: 263, visBottom: 524,
                flipped: true)
            let hOk = duo == 246 && duo > 120
                && duoTop == 12
                && duoTop + duo <= 270 - 12
                && single == 300 && flip == 263
            self.log("atom-panel height-budget "
                + "\(hOk ? "PASS" : "FAIL")"
                + " duoMaxH=\(Int(duo))"
                + " duoTop=\(Int(duoTop))"
                + " single=\(Int(single))"
                + " flip=\(Int(flip))")
            self.ceDump()
        }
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
                self.ed.atomPanelSaveFrame = nil
                self.ed.atomPanelCancelFrame = nil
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
                // 可见底界认键盘账（首点被键盘压
                // 根治锁）：键盘在位面板底恒 ≤ 键
                // 盘顶 −8，旧断言只认屏底放行沉
                // 键盘形态。
                let kbUI = EditorView.EditorUI
                    .simCurrent
                let visBottom = (kbUI?.kbVisible
                    == true)
                    ? winH - (kbUI?.kbHeight ?? 0)
                    : winH
                let pass = ok && pf != nil
                    && bf != nil
                    && bf!.maxY <= pf!.maxY - 10
                    && bf!.minY >= pf!.minY
                    && pf!.maxY <= visBottom - 8
                    && bf!.height >= 40
                self.log("atom-panel \(t)"
                    + " \(pass ? "PASS" : "FAIL")"
                    + " panelBottom="
                    + "\(Int(pf?.maxY ?? -1))"
                    + " btnBottom="
                    + "\(Int(bf?.maxY ?? -1))"
                    + " panelH="
                    + "\(Int(pf?.height ?? -1))"
                    + " winH=\(Int(winH))"
                    + " kb=\(kbUI?.kbVisible == true ? 1 : 0)"
                    + " visBottom=\(Int(visBottom))")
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
        // 期望 opened 总数（线 CS-①）：发布
        // 期逐目标计数（面+plain 各一），收
        // 口认完成驱动不认固定拍数。
        var wrapExpectTotal = 0
        var plainCaretRanges: [String: NSRange]
            = [:]
        // 逐序目标表（坐标新鲜度根治）：景首
        // 一次性坐标在逐 tap 后因键盘/翻分支/
        // 滚动漂移失效（268 轮 plain tap 落
        // bold 面 opened bold/bold 实证）；
        // stepWait 逐 tick 只为下一序目标重算
        // 并发布 fresh 坐标，workflow 认序 tap。
        var wrapSeq: [(String, String)] = []
        var freshPublished = ""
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
                    wrapExpectTotal += 1
                    wrapSeq.append((bid, f.type))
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
                    wrapExpectTotal += 1
                    wrapSeq.append((bid, "plain"))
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
        // 完成驱动收口（线 CS-① 连跑稳定
        // 根治）：旧式固定 90 拍（90s）窗，
        // workflow 慢 runner 下逐目标 tap+
        // 等 opened+补 tap 可超窗，景先收
        // 口 plain 未落账误红。改 stepWait
        // 完成驱动：逐拍处理（target2 重
        // 算+opened 检）不变，opened 总数
        // 达发布期望即收口，280s 有界超时
        // 以未完成态记账（不静默）。
        stepWait(280, {
                if let st = self.ed.atomEdit {
                    faceOpened += 1
                    pendingPlain = st.blockId
                    self.log("wraptap opened"
                        + " \(st.type)")
                    self.ed.atomEdit = nil
                    self.mhbDump()
                } else if let want = pendingPlain,
                          let tv = self.ed
                            .tvForBlock(want),
                          let b = self.ed.blocks
                            .first(where: {
                                $0.id == want }) {
                    // 面开后宿主翻 editing 分支，
                    // 源码期 plain 区间/坐标失效
                    // （wt8 两轮 plain tap 落空
                    // 实证）：逐 tick 按现行分支
                    // 重算区间并发布 target2，
                    // workflow 认新鲜坐标 tap。
                    let rc = tv.delegate
                        as? RunCoordinator
                    let base = rc?.runMap.segment(
                        forBlockId: want)?.range
                        .location ?? 0
                    if let f = InlineTapFaces.faces(
                        blocks: [(b, base)]).first {
                        var pLoc = f.storageRange
                            .location
                            + f.storageRange.length
                        let ns = (tv.attributedText?
                            .string ?? "") as NSString
                        if pLoc < ns.length,
                           ns.substring(with: NSRange(
                            location: pLoc, length: 1))
                            == " " {
                            pLoc += 1
                        }
                        plainCaretRanges[want] = NSRange(
                            location: pLoc, length: 3)
                    }
                    if let pr = plainCaretRanges[want],
                       tv.selectedRange.location
                        > pr.location,
                       tv.selectedRange.location
                        <= pr.location + pr.length {
                        plainOpened += 1
                        pendingPlain = nil
                        // opened 行格式恒定
                        // （workflow 逐词对序），
                        // caret 另行记账。
                        self.log("wraptap plain-caret"
                            + " \(want) caret="
                            + "\(tv.selectedRange.location)")
                        self.log("wraptap opened plain")
                        self.mhbDump()
                    }
                }
                // 下一序目标新鲜坐标（坐标新鲜度
                // 根治）：逐 tick 按现行布局重算，
                // 坐标中心回映命中偏移须落目标区
                // 间才发布（plain 落面区间即不发，
                // 负对照防旧 target2 逐 tick 刷行
                // 366 次耗预算且坐标未验身份）；
                // 同坐标去重，只在序/坐标变化时
                // 发布并落盘。
                let nextSeq = faceOpened + plainOpened + 1
                if nextSeq <= wrapSeq.count {
                    let (bid, type) = wrapSeq[nextSeq - 1]
                    if let tv = self.ed.tvForBlock(bid),
                       tv.window != nil,
                       let b = self.ed.blocks.first(
                        where: { $0.id == bid }) {
                        let rc = tv.delegate
                            as? RunCoordinator
                        let base = rc?.runMap.segment(
                            forBlockId: bid)?.range
                            .location ?? 0
                        if let f = InlineTapFaces.faces(
                            blocks: [(b, base)]).first {
                            var range = f.storageRange
                            if type == "plain" {
                                var pLoc = f.storageRange
                                    .location
                                    + f.storageRange.length
                                let ns = (tv.attributedText?
                                    .string ?? "") as NSString
                                if pLoc < ns.length,
                                   ns.substring(with: NSRange(
                                    location: pLoc, length: 1))
                                    == " " {
                                    pLoc += 1
                                }
                                range = NSRange(
                                    location: pLoc, length: 3)
                                plainCaretRanges[bid] = range
                            }
                            if range.location + range.length
                                <= (tv.attributedText?
                                    .length ?? 0),
                               let p0 = tv.position(
                                from: tv.beginningOfDocument,
                                offset: range.location),
                               let p1 = tv.position(
                                from: tv.beginningOfDocument,
                                offset: range.location
                                    + range.length),
                               let tr = tv.textRange(
                                from: p0, to: p1) {
                                let rects = tv
                                    .selectionRects(for: tr)
                                    .map(\.rect)
                                    .filter { $0.width > 0 }
                                let rect = type == "plain"
                                    ? rects.first : rects.last
                                if let rect {
                                    let win = tv.convert(
                                        rect, to: nil)
                                    let center = CGPoint(
                                        x: rect.midX,
                                        y: rect.midY)
                                    let hit = tv
                                        .closestPosition(
                                            to: center)
                                        .map {
                                            tv.offset(
                                                from: tv
                                                    .beginningOfDocument,
                                                to: $0)
                                        } ?? -1
                                    let identityOk =
                                        hit >= range.location
                                        && hit <= range.location
                                            + range.length
                                        && (type != "plain"
                                            || hit
                                                > f.storageRange
                                                    .location
                                                + f.storageRange
                                                    .length - 1)
                                    if identityOk {
                                        let line = "wraptap fresh"
                                            + " seq=\(nextSeq)"
                                            + " expect=\(type)"
                                            + " x=\(Int(win.midX))"
                                            + " y=\(Int(win.midY))"
                                        if line != freshPublished {
                                            freshPublished = line
                                            self.log(line)
                                            self.mhbDump()
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                return wrapExpectTotal > 0
                    && faceOpened + plainOpened
                        >= wrapExpectTotal
        }) { _ in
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
        // 真点认实测帧（线 S）：••• 与背景行复用
        // moreBtnFrame/bgRowFrame 量测通道，删安
        // 全区估式与面板推算（与 BgColorHold 已
        // 根治落空估式逐字相同）；帧缺失显式
        // FAIL frame-missing 不静默落空。等待窗
        // 120s 锚 idb 派发延迟上界（108s 实证）。
        stepWait(120, {
            guard BgPopupProbe.kbTop > 0,
                  self.ed.editingBlockId != nil,
                  let f = EditorView.EditorUI
                      .simCurrent?.moreBtnFrame
            else { return false }
            return f.width > 0 && f.height > 0
        }) { ok in
            guard ok,
                  let f = EditorView.EditorUI
                      .simCurrent?.moreBtnFrame,
                  f.width > 0 else {
                self.log("bgpop more FAIL"
                    + " frame-missing"
                    + " kbTop=\(Int(BgPopupProbe.kbTop))"
                    + " editing=\(self.ed.editingBlockId ?? "nil")")
                self.bgFlush()
                return
            }
            self.log("bgpop more x=\(Int(f.midX))"
                + " y=\(Int(f.midY))"
                + " kbTop=\(Int(BgPopupProbe.kbTop))"
                + " editing=\(self.ed.editingBlockId ?? "nil")"
                + " ok=1")
            self.bgFlush()
        }
        // 背景行认稳定帧：面板进场动画期行帧逐帧
        // 漂移，连续两轮轮询不变才认落定（与
        // BgColorHold 同判据，CI 50043618063）。
        var bgRowLast: CGRect? = nil
        var bgRowStable = 0
        stepWait(120, {
            guard let ui = EditorView.EditorUI
                      .simCurrent,
                  ui.showMenu, !ui.showExport,
                  let f = ui.bgRowFrame,
                  f.width > 0, f.height > 0 else {
                bgRowLast = nil
                bgRowStable = 0
                return false
            }
            if f == bgRowLast {
                bgRowStable += 1
            } else {
                bgRowLast = f
                bgRowStable = 0
            }
            return bgRowStable >= 2
        }) { ok in
            let ui = EditorView.EditorUI.simCurrent
            guard ok, let f = ui?.bgRowFrame,
                  f.width > 0 else {
                self.log("bgpop bgrow FAIL"
                    + " frame-missing"
                    + " menu=\(ui?.showMenu == true ? 1 : 0)"
                    + " kbTop=\(Int(BgPopupProbe.kbTop))")
                self.bgFlush()
                return
            }
            self.log("bgpop bgrow"
                + " x=\(Int(f.midX))"
                + " y=\(Int(f.midY))"
                + " frameY=\(Int(f.minY))"
                + " frameH=\(Int(f.height))"
                + " panelH=\(Int(ui?.menuPanelH ?? 0))"
                + " menu=1"
                + " kbTop=\(Int(BgPopupProbe.kbTop))")
            self.bgFlush()
        }
        stepWait(120, {
            EditorView.EditorUI.simCurrent?
                .showBgSheet == true
        }) { ok in
            self.log("bgpop sheet-open"
                + " \(ok ? "PASS" : "FAIL")"
                + " kbTop=\(Int(BgPopupProbe.kbTop))")
        }
        step(1.2) {
            let ui = EditorView.EditorUI.simCurrent
            let cols = ui?.bgSheetColumns ?? -1
            // 期望认形态派生单点现算（横屏宽面
            // 8 列/余 4 列），不写死竖屏值。
            let expectCols = ui.map {
                BgSheetView.bgColumns(
                    fullViewH: $0.fullViewH,
                    viewW: $0.viewW)
            } ?? -2
            let h = Double(ui?.bgSheetH ?? 0)
            self.log("bgpop kb-dismissed"
                + " \(BgPopupProbe.kbTop == 0 ? "PASS" : "FAIL")"
                + " kbTop=\(Int(BgPopupProbe.kbTop))")
            self.log("bgpop columns4"
                + " \(cols == expectCols ? "PASS" : "FAIL")"
                + " cols=\(cols)"
                + " expect=\(expectCols)")
            // 高度锁比例：色板 sheet 为内容贴合的
            // 半屏面，高须为正且小于窗高六成
            // （旧 460 为单机贴合值，线 BU 改比例）。
            let winH = Double(UIApplication.shared
                .windows.first(where: { $0.isKeyWindow })?
                .bounds.height ?? 0)
            self.log("bgpop sheet-height"
                + " \(h > 0 && winH > 0 && h < winH * 0.6 ? "PASS" : "FAIL")"
                + " sheetH=\(Int(h)) winH=\(Int(winH))")
        }
    }
}

#endif

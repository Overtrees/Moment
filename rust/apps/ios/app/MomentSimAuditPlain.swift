// 首行场景（first-line-enter，measure 量测族已于线 BU 退役，
// 2026-12-11 合流拆分：MomentSimScenes 超 1000 行
// 上限，按作用拆出）。仅 sim 构建定义
// MOMENT_SIM_SCREENSHOTS 时编入，生产包零残留
// （build-app2 不登记本文件，与 MomentSimScenes
// 同口径）。
import Foundation
import SwiftUI
import UIKit

#if MOMENT_SIM_SCREENSHOTS
extension ListView {
    /// 验证场景（2026-12-10 严格27确认）：
    /// headings=标题三档渲染间距；caret-blank=
    /// 首块空段落初始落焦看空行光标高。内存篇。
    /// 首行回车场景（fix_ios_first_line_enter_
    /// jitter）：新建空篇初始落焦，首行输入→回车
    /// →二行输入→回车，逐拍量测首段帧 y/高、tv
    /// 帧高、tv contentOffset、pressingId，记
    /// Diag 并写末行供截图判读。合成 insertText
    /// 走 shouldChange 分发真路径，不冒充真触摸。
    /// 验证场景（2026-12-10 严格27确认）：
    /// headings=标题三档渲染间距；caret-blank=
    /// 首块空段落初始落焦看空行光标高。内存篇。

    // ── 测量补图五景（2026-12-11，P2/公式/Q
    // 截图量测终判）：量测写 Documents/
    // audit-md-<scene>.txt（workflow audit 通道
    // 取回），DONE 收口；合成点按不冒充真触摸。
    func openFirstLineEnterScene() {
        let first = BlockState(node: [
            "id": "sim-firstline-0",
            "type": "paragraph",
            "children": [["text": ""]],
        ])
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-firstline", title: "",
            pinned: false, createdAt: now,
            updatedAt: now, blocks: [first])
        let ed = EditorModel(item: item,
                             library: library)
        ed.wantsInitialFocus = true
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        var lines: [String] = []
        func measure(_ phase: String) {
            guard let tv = ed.tvForBlock(first.id),
                  let rc = tv.delegate
                    as? RunCoordinator else {
                lines.append(phase + " notv")
                return
            }
            let f = rc.segmentFrames[first.id]
                ?? .zero
            let winY = tv.convert(
                CGPoint(x: 0, y: f.minY), to: nil).y
            var sv: UIView? = tv.superview
            while let c = sv,
                  !(c is UIScrollView)
                    || c is UITextView {
                sv = c.superview
            }
            let scrollY = (sv as? UIScrollView)?
                .contentOffset.y ?? -1
            let s = phase
                + " segY=\(Int(f.minY))"
                + " segH=\(Int(f.height))"
                + " winY=\(Int(winY))"
                + " tvH=\(Int(tv.bounds.height))"
                + " offY=\(Int(tv.contentOffset.y))"
                + " press=\(ed.pressingId ?? "nil")"
                + " blocks=\(ed.blocks.count)"
                + " scrollY=\(Int(scrollY))"
            lines.append(s)
            DiagLog.shared.log(.info,
                "SIM firstline " + s)
        }
        func after(_ t: Double,
                   _ body: @escaping () -> Void) {
            DispatchQueue.main.asyncAfter(
                deadline: .now() + t, execute: body)
        }
        after(2.0) {
            guard let tv = ed.tvForBlock(first.id)
            else { return }
            tv.becomeFirstResponder()
            measure("focus")
            tv.insertText("首行文本输入对照行")
            measure("typed1")
            after(0.6) {
                measure("typed1-settled")
                if let rc = tv.delegate
                    as? RunCoordinator {
                    _ = rc.textView(
                        tv,
                        shouldChangeTextIn:
                            tv.selectedRange,
                        replacementText: "\n")
                }
                measure("enter1")
                after(0.15) {
                    measure("enter1+150ms")
                    after(0.6) {
                        measure("enter1-settled")
                        tv.insertText("第二行文本")
                        measure("typed2")
                        after(0.6) {
                            if let rc = tv.delegate
                                as? RunCoordinator {
                                _ = rc.textView(
                                    tv,
                                    shouldChangeTextIn:
                                        tv.selectedRange,
                                    replacementText:
                                        "\n")
                            }
                            measure("enter2")
                            after(0.75) {
                                measure("enter2-settled")
                                let tail = lines.joined(
                                    separator: " / ")
                                tv.resignFirstResponder()
                                if let last = ed.blocks
                                    .last {
                                    last.text = tail
                                    last.node = [
                                        "id": last.id,
                                        "type": "paragraph",
                                        "children": [[
                                            "text": tail]],
                                    ]
                                    last.nodeVersion += 1
                                }
                                ed.blocks = ed.blocks
                            }
                        }
                    }
                }
            }
        }
    }

    func measureWrite(_ scene: String,
                      _ lines: [String]) {
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? lines.joined(separator: "\n").write(
            to: dir.appendingPathComponent(
                "audit-md-\(scene).txt"),
            atomically: true, encoding: .utf8)
    }
    func measureRGB(_ c: UIColor?) -> String {
        guard let c else { return "nil" }
        let r = c.resolvedColor(with:
            UITraitCollection(
                userInterfaceStyle: .light))
        var R: CGFloat = 0, G: CGFloat = 0
        var B: CGFloat = 0, A: CGFloat = 0
        r.getRed(&R, green: &G, blue: &B, alpha: &A)
        let a = String(format: "%.2f", Double(A))
        return "(\(Int(R * 255)),\(Int(G * 255)),"
            + "\(Int(B * 255)),a\(a))"
    }
    func measureLum(_ img: UIImage) -> String {
        let s = CGSize(width: 16, height: 16)
        let r = UIGraphicsImageRenderer(size: s)
        let small = r.image { _ in
            img.draw(in: CGRect(origin: .zero,
                                size: s))
        }
        guard let cg = small.cgImage else {
            return "lum=?"
        }
        var px = [UInt8](repeating: 0,
                         count: 16 * 16 * 4)
        let ctx = CGContext(
            data: &px, width: 16, height: 16,
            bitsPerComponent: 8, bytesPerRow: 64,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo
                .premultipliedLast.rawValue)
        ctx?.draw(cg, in: CGRect(x: 0, y: 0,
                                 width: 16, height: 16))
        var sum = 0.0, n = 0
        for i in stride(from: 0, to: px.count,
                        by: 4) where px[i + 3] > 200 {
            sum += (Double(px[i]) + Double(px[i + 1])
                + Double(px[i + 2])) / 3
            n += 1
        }
        return n > 0
            ? "lum=\(Int(sum / Double(n))) n=\(n)"
            : "lum=none"
    }
    func measurePeek(_ tex: String, dark: Bool)
        -> MathImageStore.Entry? {
        MathImageStore.shared.peek(
            tex: tex, fontSize: 16,
            display: true, dark: dark)
    }
    func measureBlocks(_ scene: String,
                       _ texts: [String])
        -> (EditorModel, [BlockState]) {
        let blocks = texts.enumerated().map { i, t in
            BlockState(node: [
                "id": "sim-\(scene)-\(i)",
                "type": "paragraph",
                "children": [["text": t]],
            ])
        }
        let item = MemoItem(
            id: "sim-\(scene)", title: scene,
            pinned: false, createdAt: Clock.isoNow(),
            updatedAt: Clock.isoNow(), blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        return (ed, blocks)
    }

    /// 景1 真键盘四角：普通段落焦升键盘（教程
    /// sheet 由 workflow 预置 defaults 消），
    /// 量测键盘帧+祖先链逐层底色+窗口清单写回，
    /// 截图供四角像素采样 vs 页底 T.bg。
    /// 景2/3 公式浅/深：预览态块公式+行内公式，
    /// 深景落定后切 override 深色，轮询 peek
    /// 明暗键 ready 时序+成图亮度写回。
    /// 景4 公式 pending 时序：编辑态提交公式，
    /// 提交即 markReady 截图（pending 窗），
    /// 轮询 peek 记 pending 持续与预取记行。
    /// 景5 Q 普通文本点按进编辑（混排）：未聚焦
    /// 态向普通段发点按落焦处理（合成识别器，
    /// 不冒充真触摸仲裁），记落焦/选区/拾起
    /// 不误触发，截图判编辑态与混排预览。
}

/// 合成点按识别器（量测景专用）：location 回
/// 预置点位，驱动观测识别器真处理链。
final class SimTapGesture: UITapGestureRecognizer {
    var pt: CGPoint = .zero
    override func location(in view: UIView?)
        -> CGPoint { pt }
}

extension ListView {
    /// 滚动场景（fix_ios_scroll_jank_press_state）：短篇 6 块/长篇 48 块，未编辑态
    /// 程序化滚动至中段后截图——判读无点按充能椭圆、无缩放漂移、pressing/dragging
    /// 恒 nil（Diag 记行）。合成滚动不冒充真
    /// 手势仲裁，真机终判归用户。
    func openScrollScene(long: Bool) {
        let n = long ? 48 : 6
        let blocks = (0..<n).map { i in
            BlockState(node: [
                "id": "sim-scroll-\(i)",
                "type": "paragraph",
                "children": [[
                    "text": "滚动对照第 \(i + 1) 段："
                        + "未编辑态上下滚动不应出现"
                        + "点按态灰色椭圆，文字不应"
                        + "放大或左右漂移。"]],
            ])
        }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-scroll",
            title: long ? "scroll-long" : "scroll-short",
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2) {
            func find(_ v: UIView) -> UIScrollView? {
                if let sv = v as? UIScrollView,
                   !(v is UITextView) { return sv }
                for c in v.subviews {
                    if let r = find(c) { return r }
                }
                return nil
            }
            for w in UIApplication.shared.windows {
                if let sv = find(w) {
                    let maxY = max(0,
                        sv.contentSize.height
                            - sv.bounds.height)
                    sv.setContentOffset(
                        CGPoint(x: 0,
                                y: min(600, maxY)),
                        animated: true)
                    break
                }
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1.5) {
                DiagLog.shared.log(.info,
                    "SIM scroll long=\(long ? 1 : 0) "
                    + "pressing=\(ed.pressingId ?? "nil") "
                    + "dragging=\(ed.draggingId ?? "nil")")
            }
        }
    }
}
extension AuditMdRunner {
    /// 阶段快照写 Documents/slash-<act>-<stage>.png。
    func snap(_ act: String, _ stage: String) {
        guard let win = UIApplication.shared.windows
            .first(where: { $0.isKeyWindow })
            ?? UIApplication.shared.windows.first
        else { log("\(act) snap \(stage) nowin"); return }
        let fmtImg = UIGraphicsImageRendererFormat()
        fmtImg.scale = 2
        let img = UIGraphicsImageRenderer(
            bounds: win.bounds, format: fmtImg).image {
            _ in win.drawHierarchy(
                in: win.bounds, afterScreenUpdates: true)
        }
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        let name = "slash-\(act)-\(stage).png"
        if let png = img.pngData() {
            try? png.write(
                to: dir.appendingPathComponent(name))
            log("\(act) snap \(stage) bytes=\(png.count)")
        } else {
            log("\(act) snap \(stage) pngfail")
        }
    }
    // 已有骨架段混排（2026-12-13 真机）：存量
    // 引用/代码骨架段点进编辑、段首/段内斜杠
    // 异型同行，断言双原子（新建矩阵不覆盖）。
    func planExistingMix() {
        for (bid, off, act, want) in [("em-quote", 0, "heading1", ["heading", "quote"]),
                                      ("em-code", 0, "quote", ["quote", "codeBlock"])] {
            step(0.9) { self.ed.wantsInitialFocus = false
                self.ed.blocks = [self.para("em-quote", "> 引用甲乙丙"),
                    self.para("em-code", "```\ncode甲\n```"), self.para("em-plain", "普通文本段落甲")]
                self.ed.editingBlockId = nil; self.ed.focusBlockId = nil
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
            step(0.3) { if let e = self.ed.editingBlockId { self.ed.endEditingToPreview(e) }
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
            stepWait(5, { self.ed.editingBlockId == nil }) { _ in
                guard let b = self.ed.blocks.first(where: { $0.id == bid }) else { return }
                self.ed.beginMdEdit(b); self.ed.focusCaretEnd = false; self.ed.pendingCaretOffset = off }
            // 条件等待编辑落定（editing 转移+tv 挂载），
            // 不再固定延时猜时序。
            stepWait(15, { self.ed.editingBlockId == bid && self.ed.tvForBlock(bid) != nil }) { ok in
                guard ok, let b = self.ed.blocks.first(where: { $0.id == bid }),
                      let tv = self.ed.tvForBlock(b.id) else {
                    self.log("existingmix \(bid) FAIL wait-edit timeout edit=\(self.ed.editingBlockId ?? "nil")")
                    return }
                _ = tv.becomeFirstResponder()
                let base = tv.runCoordinator?.runMap.segment(forBlockId: bid)?.range.location ?? 0
                if let pos = tv.position(from: tv.beginningOfDocument, offset: base + off) {
                    tv.selectedTextRange = tv.textRange(from: pos, to: pos)
                    let cr = tv.caretRect(for: pos)  // 实测帧（线 AB）
                    self.log("existingmix \(bid) caret x=\(self.fmt(cr.minX)) y=\(self.fmt(cr.minY)) h=\(self.fmt(cr.height)) gapH=\(self.fmt(InlineAtomFace.gapH))") }
                self.snap("existingmix-\(bid)", "caret")
                self.type("/", into: b) }
            stepWait(10, { self.ed.slashBlockId == bid }) { ok in
                guard let b = self.ed.blocks.first(where: { $0.id == bid }) else { return }
                self.log("existingmix \(bid) menu=\(self.ed.slashBlockId ?? "nil") text=[\(b.text)]")
                guard ok else {
                    self.log("existingmix \(bid) FAIL wait-menu timeout")
                    self.snap("existingmix-\(bid)", "final"); return }
                self.ed.applySlash(act)
                let atoms = b.runs.compactMap { ($0["_atom"] as? [String: Any]).flatMap { BlockKind.canonicalAtomType($0) } }
                self.log("existingmix \(bid) \(atoms == want ? "PASS" : "FAIL") atoms=\(atoms.joined(separator: ",")) text=[\(b.text)]")
                self.snap("existingmix-\(bid)", "final") }
        }
    }
    /// 游程末段面底入界三格（见
    /// planAtomInputOverflow 尾调用）。
    func planTailFaceOverflow() {
        // 游程末段面底入界（294 真机 callout
        // 底角平角）：面段落游程末段（下接
        // codeBlock 断游程，照片同构）时面底
        // 内距只经 paragraphSpacing 承载、末
        // 段段后距不入 tv 高，面底越界被行
        // 裁切。断言认面底入界（overflow ≤
        // −1，正常余 inset.bottom）与面底距
        // 段帧底 = bottomPad 令牌派生，不硬
        // 编高；callout 居中对照同断言（段后
        // 距计入 tv 高，旧形态亦绿——判别认
        // 位置不认型别）。
        let tailCases: [(String, BlockState,
                         BlockState)] = [
            ("callout-tail",
             BlockState(node: [
                 "id": "am-target",
                 "type": "callout",
                 "calloutType": "info",
                 "children": [["text": "卡面："]]]),
             BlockState(node: [
                 "id": "am-code",
                 "type": "codeBlock",
                 "children": [["text": "let x = "]]])),
            ("quote-tail",
             BlockState(node: [
                 "id": "am-target",
                 "type": "quote",
                 "children": [["text": "引用面："]]]),
             BlockState(node: [
                 "id": "am-code",
                 "type": "codeBlock",
                 "children": [["text": "let x = "]]])),
            ("callout-mid",
             BlockState(node: [
                 "id": "am-target",
                 "type": "callout",
                 "calloutType": "info",
                 "children": [["text": "卡面："]]]),
             para("am-below", "卡下文本")),
        ]
        for (kind, faceBlock, below) in tailCases {
            step(0.9) {
                self.ed.blocks = [
                    self.para("am-anchor", "anchor above"),
                    faceBlock, below]
                self.ed.editingBlockId = nil
                self.ed.focusBlockId = nil
            }
            step(0.9) {
                let b = self.target()
                var pass = false
                var detail = "notv"
                if let tv = self.ed.tvForBlock(b.id),
                   let rc = tv.delegate
                       as? RunCoordinator,
                   let seg = rc.segmentFrames[b.id],
                   let face = rc.faceLayers[b.id] {
                    let overflow = face.frame.maxY
                        - tv.bounds.height
                    let pad = RunStyle.bottomPad(b)
                    pass = overflow <= -1
                        && abs(face.frame.maxY
                               - seg.maxY - pad) <= 1
                    detail = "overflow="
                        + "\(self.fmt(overflow))"
                        + " pad=\(self.fmt(pad))"
                        + " faceMaxY="
                        + "\(self.fmt(face.frame.maxY))"
                        + " tvH="
                        + "\(self.fmt(tv.bounds.height))"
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
#endif

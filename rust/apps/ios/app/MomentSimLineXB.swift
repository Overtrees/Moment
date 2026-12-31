// 线 X 路 B 景（linex-b）：标量↔簇折算 + MD 预览
// 点按映射。模型面：ZWJ 前缀跨度折算/物化 b.bold
// 无残留 */公式 pending 落点；真 tap 面（idb）：
// 段首/段尾/标记内文/代码行/表格 cell/回落六面
// 落点簇位 ±0（负对照：中部 tap 恒段尾必红——
// 期望位与段尾 distinct 逐面记账）。仅 sim 编入。
import Foundation
import SwiftUI
import UIKit

#if MOMENT_SIM_SCREENSHOTS
extension AuditMdRunner {
    func planLineXB() {
        var verdicts: [String: Bool] = [:]
        var faceIdx = 0
        var faceWait = 0
        // 面序与 CI tap 序同账：标记（面板）先行，
        // 编辑面逐面恢复预览再下一面。
        let faces: [(name: String, block: String,
                     expect: Int)] = [
            ("mark", "lb-plain", 2),
            ("head", "lb-plain", 5),
            ("tail", "lb-plain", 9),
            ("code", "lb-code", 19),
            ("table", "lb-table", 30),
            ("fallback", "lb-fallback", 12),
        ]
        step(0.9) {
            self.ed.wantsInitialFocus = false
            self.ed.blocks = [
                self.para("lb-anchor", "上行对照甲"),
                self.para("lb-plain",
                          "**粗**甲乙丙丁戊"),
                self.para("lb-code",
                          "```\nlet a = 1;\n"
                          + "let b = 2;\n```"),
                self.para("lb-table",
                          "| 列 | 值 |\n"
                          + "| --- | --- |\n"
                          + "| 甲 | 尾 |"),
                self.para("lb-fallback",
                          "a\\&b 尾 **粗**"),
                self.para("lb-formula",
                          "👨‍👩‍👧$x$ 尾"),
                self.para("lb-below", "下行对照乙"),
            ]
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
            UIApplication.shared.sendAction(
                #selector(
                    UIResponder
                        .resignFirstResponder),
                to: nil, from: nil, for: nil)
        }
        step(1.2) {
            // ── 模型面 1：跨度折算 ──
            let spans = EditorModel.inlineMarkSpans(
                "👨‍👩‍👧**b**")
            let inner = spans.first {
                $0.kind == "bold"
            }?.inner
            let spanOk = inner
                == NSRange(location: 10, length: 1)
            self.log("linexb span inner="
                + "\(inner?.location ?? -1)+"
                + "\(inner?.length ?? -1) "
                + "ok=\(spanOk ? 1 : 0) "
                + "negctrl-old=7+1 distinct="
                + "\(inner?.location != 7 ? 1 : 0)")
            verdicts["span"] = spanOk
            // ── 模型面 2：物化 ──
            let mb = self.para("lb-mat",
                               "👨‍👩‍👧**b**")
            _ = self.ed.materializeMixSegment(mb)
            let bBold = mb.runs.contains {
                ($0["text"] as? String) == "b"
                    && ($0["bold"] as? Bool) == true
            }
            let starLeft = mb.runs.contains {
                ($0["text"] as? String ?? "")
                    .contains("*")
            }
            self.log("linexb materialize bold="
                + "\(bBold ? 1 : 0) star="
                + "\(starLeft ? 1 : 0) runs="
                + mb.runs.map {
                    ($0["text"] as? String ?? "?")
                        + (($0["bold"] as? Bool)
                            == true ? ":B" : "")
                }.joined(separator: "|"))
            verdicts["materialize"] = bBold && !starLeft
            // ── 模型面 3：公式 pending ──
            if let fb = self.ed.blocks.first(
                where: { $0.id == "lb-formula" }) {
                self.ed.beginMdEdit(
                    fb, mathStart: 5, openLen: 1,
                    tex: "x")
                let p1 = self.ed.pendingCaretOffset
                self.log("linexb formula zwj "
                    + "pending=\(p1 ?? -1) expect=2")
                verdicts["formula-zwj"] = p1 == 2
            }
            let ab = self.para("lb-ab", "ab$x$ 尾")
            self.ed.beginMdEdit(
                ab, mathStart: 2, openLen: 1, tex: "x")
            let p2 = self.ed.pendingCaretOffset
            self.log("linexb formula ab "
                + "pending=\(p2 ?? -1) expect=3")
            verdicts["formula-ab"] = p2 == 3
            self.ed.revokePendingFocusRequest(
                via: "linexb")
            self.ed.editingBlockId = nil
            UIApplication.shared.sendAction(
                #selector(
                    UIResponder
                        .resignFirstResponder),
                to: nil, from: nil, for: nil)
            self.mhbDump()
        }
        step(1.5) {
            // ── 真 tap 目标账 ──
            func win() -> UIView? {
                UIApplication.shared.connectedScenes
                    .compactMap { $0 as? UIWindowScene }
                    .first?.windows.first
            }
            func findTV(_ pred: (String) -> Bool)
                -> UITextView? {
                func walk(_ v: UIView) -> UITextView? {
                    if let tv = v as? UITextView,
                       let s = tv.attributedText?
                           .string, pred(s) {
                        return tv
                    }
                    for sub in v.subviews {
                        if let r = walk(sub) {
                            return r
                        }
                    }
                    return nil
                }
                guard let w = win() else { return nil }
                return walk(w)
            }
            func charPoint(_ tv: UITextView,
                           _ needle: String)
                -> CGPoint? {
                guard let s = tv.attributedText?.string
                else { return nil }
                let r = (s as NSString).range(of: needle)
                guard r.location != NSNotFound,
                      let p0 = tv.position(
                        from: tv.beginningOfDocument,
                        offset: r.location),
                      let p1 = tv.position(
                        from: tv.beginningOfDocument,
                        offset: r.location + r.length),
                      let tr = tv.textRange(
                        from: p0, to: p1)
                else { return nil }
                let rect = tv.selectionRects(for: tr)
                    .map(\.rect)
                    .reduce(CGRect.null) {
                        $0.union($1)
                    }
                let w = tv.convert(rect, to: nil)
                return CGPoint(x: w.midX, y: w.midY)
            }
            func target(_ face: String, _ p: CGPoint?,
                        _ expect: Int) {
                guard let p else {
                    self.log("linexb target \(face) "
                        + "miss expect=\(expect)")
                    return
                }
                self.log("linexb target \(face) "
                    + "x=\(Int(p.x)) y=\(Int(p.y)) "
                    + "expect=\(expect)")
            }
            let plainTV = findTV {
                $0.contains("粗甲乙丙丁戊")
            }
            if let tv = plainTV {
                target("mark", charPoint(tv, "粗"), 2)
                target("head", charPoint(tv, "甲"), 5)
                target("tail", charPoint(tv, "戊"), 9)
            } else {
                self.log("linexb target plain tv=nil")
            }
            // 代码/表格面：产品几何单点（单宿
            // 主编译面账+活承载字形矩形逆算，
            // 308 面栅格无子块帧账）。
            target("code", self.mdCodeFacePoint(), 19)
            target("table", self.mdTableFacePoint(), 30)
            let fbTV = findTV { $0.contains("a&b") }
            if let tv = fbTV {
                target("fallback", charPoint(tv, "b"),
                       12)
            } else {
                self.log("linexb target fallback tv=nil")
            }
            self.snap("linexb", "before")
            self.mhbDump()
        }
        var sawEditing = false
        var tvWaitLogged = false
        var target2Done = false
        var finalLogged = false
        var lastFreshPoint: CGPoint?
        // 逐面新鲜目标点：面间编辑↔预览切换会
        // 改上方块高，景始一次性目标点在后段面
        // 陈旧落错块（CI 50068487145 fallback
        // 面 editing 落邻块实证）。每面落定后
        // 按当前布局重算并记 target2，CI 优先
        // 认 target2。
        func freshPoint(_ face: String)
            -> CGPoint? {
            func walk(_ v: UIView) -> UITextView? {
                if let tv = v as? UITextView,
                   let s = tv.attributedText?
                       .string {
                    let hit: Bool
                    switch face {
                    case "mark", "head", "tail":
                        hit = s.contains("粗甲乙丙丁戊")
                    case "fallback":
                        hit = s.contains("a&b")
                    default:
                        hit = false
                    }
                    if hit { return tv }
                }
                for sub in v.subviews {
                    if let r = walk(sub) { return r }
                }
                return nil
            }
            if face == "code" {
                return self.mdCodeFacePoint()
            }
            if face == "table" {
                return self.mdTableFacePoint()
            }
            let needle: String
            switch face {
            case "mark": needle = "粗"
            case "head": needle = "甲"
            case "tail": needle = "戊"
            case "fallback": needle = "b"
            default: return nil
            }
            let winScene = UIApplication.shared
                .connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .first
            guard let w = winScene?.windows.first,
                let tv = walk(w),
                let s = tv.attributedText?.string
            else { return nil }
            let r = (s as NSString).range(of: needle)
            guard r.location != NSNotFound,
                  let p0 = tv.position(
                    from: tv.beginningOfDocument,
                    offset: r.location),
                  let p1 = tv.position(
                    from: tv.beginningOfDocument,
                    offset: r.location + r.length),
                  let tr = tv.textRange(
                    from: p0, to: p1)
            else { return nil }
            let rect = tv.selectionRects(for: tr)
                .map(\.rect)
                .reduce(CGRect.null) { $0.union($1) }
            let wp = tv.convert(rect, to: nil)
            // 字形中心恰在光标分界上（±1 抖动，
            // CI 50101919224 tail caret 8/9
            // 实证）：期望位在字前认左四分位、
            // 字后认右四分位。
            let bias: CGFloat = face == "head"
                ? 0.25 : (face == "mark" ? 0.5 : 0.75)
            return CGPoint(
                x: wp.minX + wp.width * bias,
                y: wp.midY)
        }
        for _ in 0..<1600 {
            step(1) {
                guard faceIdx < faces.count else {
                    return
                }
                let face = faces[faceIdx]
                faceWait += 1
                // 等待预算自入编辑起算（面始含 CI
                // tap 前的空转 tick，第三跑 code 面
                // 入编辑后 10s 内被提前判 miss、
                // CI 随即 tap 下一面撞未落定布局
                // 级联 commit-other-block）。
                if self.ed.editingBlockId
                    == face.block, !sawEditing {
                    sawEditing = true
                    faceWait = 0
                }
                if !target2Done, faceWait >= 2 {
                    // 布局落定判据：新鲜点连续两
                    // tick 不变才记账（面间编辑↔
                    // 预览切换动画未落定时点会漂，
                    // CI 50089290645 table 面点按
                    // 落空实证）；20 tick 未稳则记
                    // 当前点兜底。
                    let p = freshPoint(face.name)
                    let stable = p != nil
                        && lastFreshPoint != nil
                        && abs(p!.x
                            - lastFreshPoint!.x) < 1
                        && abs(p!.y
                            - lastFreshPoint!.y) < 1
                    lastFreshPoint = p
                    if stable || faceWait > 20 {
                        target2Done = true
                        if let p {
                            self.log("linexb target2 "
                                + "\(face.name) "
                                + "x=\(Int(p.x)) "
                                + "y=\(Int(p.y)) "
                                + "expect="
                                + "\(face.expect)")
                        } else {
                            self.log("linexb target2 "
                                + "\(face.name) miss")
                        }
                        // log 只入内存，须即时落盘
                        // CI 才读得到（CI
                        // 50076706858：target2 随
                        // verdict 才刷盘，CI 全程
                        // 回落旧 target）。
                        self.mhbDump()
                    }
                }
                func finish(_ ok: Bool,
                            _ detail: String) {
                    verdicts[face.name] = ok
                    // 恢复预览再记 verdict（CI 见
                    // verdict 即 tap 下一面）。
                    self.ed.atomEdit = nil
                    UIApplication.shared.sendAction(
                        #selector(
                            UIResponder
                                .resignFirstResponder),
                        to: nil, from: nil, for: nil)
                    self.ed.endEditingToPreview(
                        face.block)
                    self.log("linexb verdict "
                        + "\(face.name) "
                        + "ok=\(ok ? 1 : 0) \(detail)")
                    self.mhbDump()
                    faceIdx += 1
                    faceWait = 0
                    sawEditing = false
                    tvWaitLogged = false
                    target2Done = false
                    lastFreshPoint = nil
                    // 末面完成即记总账并落盘：循环
                    // 余 tick 不该挡 CI 读总账（900
                    // tick 尾巴超 wait_done 窗，
                    // CI 50084028708 六面全 ok 仍
                    // LINEXB FAIL 实证）。
                    if faceIdx == faces.count,
                       !finalLogged {
                        finalLogged = true
                        let need = ["span",
                                    "materialize",
                                    "formula-zwj",
                                    "formula-ab",
                                    "mark", "head",
                                    "tail", "code",
                                    "table",
                                    "fallback"]
                        let bad = need.filter {
                            verdicts[$0] != true
                        }
                        self.log(bad.isEmpty
                            ? "linexb ALL PASS"
                            : "linexb FAIL "
                                + bad.joined(
                                    separator: ","))
                        self.mhbDump()
                        // 末面完成即 flush 落 DONE：
                        // 1600 tick 循环全长超
                        // wait_done 预算，余 tick
                        // 不得挡 DONE（cb 轮六面
                        // 全 ok 仍 DONE 超时实证）。
                        self.flush()
                    }
                }
                if face.name == "mark" {
                    guard let st = self.ed.atomEdit
                    else {
                        if faceWait > 240 {
                            finish(false, "panel-miss")
                        }
                        return
                    }
                    // 映射值直读（同趟对账产物）：
                    // runs/target 由解析树复刻。
                    var mapCaret = -1
                    if let b = self.ed.blocks.first(
                        where: { $0.id == face.block }),
                       let para = self.ed
                           .mdBlocks(for: b).first
                           as? [String: Any],
                       let segs = (para["Para"]
                           as? [String: Any])?["segs"]
                           as? [Any] {
                        let runs = MdRender.runs(segs)
                        if let ti = runs.firstIndex(
                            where: {
                                InlineTapFaces
                                    .markType(of: $0)
                                    == "bold"
                            }) {
                            mapCaret = self.ed
                                .mdPreviewSourceCaret(
                                    b, runs: runs,
                                    target: ti,
                                    tapInRun: 0)
                                .caret ?? -1
                        }
                    }
                    let ok = st.type == "bold"
                        && st.markStart == 2
                        && st.markLen == 1
                        && mapCaret == face.expect
                    finish(ok, "type=\(st.type) "
                        + "span=\(st.markStart)+"
                        + "\(st.markLen) "
                        + "map=\(mapCaret)")
                    return
                }
                // TV 查找双路：注册表优先，缺席时
                // 窗口游走按块文特征找活 TV（代码
                // 块编辑 TV 注册键与块 id 不齐时
                // 注册表恒空——第三跑 diag 实证
                // 产品 sel=19 已落而景读不到 TV）。
                func walkTV(_ needle: String)
                    -> UITextView? {
                    func walk(_ v: UIView)
                        -> UITextView? {
                        if let t = v as? UITextView,
                           let s = t.attributedText?
                               .string,
                           s.contains(needle) {
                            return t
                        }
                        for sub in v.subviews {
                            if let r = walk(sub) {
                                return r
                            }
                        }
                        return nil
                    }
                    let winScene = UIApplication.shared
                        .connectedScenes
                        .compactMap {
                            $0 as? UIWindowScene
                        }.first
                    guard let w = winScene?.windows.first
                    else { return nil }
                    return walk(w)
                }
                let blk = self.ed.blocks.first(
                    where: { $0.id == face.block })
                let regTV = self.ed.tvForBlock(
                    face.block)
                let tv: UITextView? = regTV ?? blk
                    .flatMap {
                        walkTV(String(
                            $0.text.prefix(12)))
                    }
                guard self.ed.editingBlockId
                        == face.block,
                      let b = blk,
                      let tv
                else {
                    if self.ed.editingBlockId
                        == face.block, tv == nil,
                       !tvWaitLogged {
                        tvWaitLogged = true
                        self.log("linexb tvwait "
                            + "\(face.name) "
                            + "reg=\(regTV != nil ? 1 : 0)")
                        self.mhbDump()
                    }
                    if faceWait > 240 {
                        finish(false, "edit-miss "
                            + "editing="
                            + "\(self.ed.editingBlockId ?? "nil")"
                            + " tv=\(tv != nil ? 1 : 0)")
                    }
                    return
                }
                // 文本组 TV 可含前块文本+分隔符
                // （连续文本块共用一 TV）：选区位
                // 须减块文在 TV 内的起点才是块内
                // 坐标（首跑 head/tail 恒 +6 即锚
                // 块 5 字+分隔，产品落点无误）。
                let tvText = tv.attributedText?
                    .string ?? ""
                let blkRange = (tvText as NSString)
                    .range(of: b.text)
                let blkStart = blkRange.location
                    == NSNotFound ? -1
                    : blkRange.location
                let gotU16 = blkStart >= 0
                    ? tv.selectedRange.location
                        - blkStart : -1
                let expectU16 = EditorModel
                    .utf16Offset(text: b.text,
                                 charOffset: face.expect)
                let endU16 = (b.text as NSString).length
                if gotU16 == expectU16 {
                    finish(true, "caretU16=\(gotU16) "
                        + "tv=\(regTV != nil ? "reg" : "walk") "
                        + "expect=\(face.expect) "
                        + "blkStart=\(blkStart) "
                        + "negctrl-end=\(endU16) "
                        + "distinct="
                        + "\(expectU16 != endU16 ? 1 : 0)")
                } else if faceWait > 240 {
                    finish(false, "caretU16=\(gotU16) "
                        + "expectU16=\(expectU16) "
                        + "blkStart=\(blkStart) "
                        + "tvLen="
                        + "\((tvText as NSString).length)")
                }
            }
        }
        step(1) {
            let need = ["span", "materialize",
                        "formula-zwj", "formula-ab",
                        "mark", "head", "tail",
                        "code", "table", "fallback"]
            let bad = need.filter {
                verdicts[$0] != true
            }
            self.log(bad.isEmpty
                ? "linexb ALL PASS"
                : "linexb FAIL "
                    + bad.joined(separator: ","))
            self.snap("linexb", "after")
            self.mhbDump()
        }
    }
}

extension AuditMdRunner {
    /// 单宿主面窗矩形：活承载（carrierBlockId
    /// 认块）+ 编译面账（面型匹配）+ 字形矩
    /// 形折算，景坐标认产品几何单点。
    func mdFaceWindowRect(
        blockId: String,
        match: (MdSingleHost.FaceKind) -> Bool)
        -> (rect: CGRect,
            kind: MdSingleHost.FaceKind)? {
        guard let b = ed.blocks.first(
            where: { $0.id == blockId })
        else { return nil }
        let result = MdSingleHost.compile(
            raws: ed.mdBlocks(for: b), block: b,
            dark: false,
            textWidth: b.rowW > 0 ? b.rowW : 320,
            wide: Marks.spreadWidth > 0,
            library: library)
        guard let face = result.faces.first(
            where: { match($0.kind) })
        else { return nil }
        var carrier: MdCarrierTextView?
        func walk(_ v: UIView) {
            if let tv = v as? MdCarrierTextView,
               tv.carrierBlockId == blockId {
                carrier = tv
            }
            for sub in v.subviews { walk(sub) }
        }
        for scene in UIApplication.shared
            .connectedScenes {
            guard let ws = scene as? UIWindowScene
            else { continue }
            for w in ws.windows { walk(w) }
        }
        guard let tv = carrier else { return nil }
        let glyphs = tv.layoutManager.glyphRange(
            forCharacterRange: face.range,
            actualCharacterRange: nil)
        var rect = tv.layoutManager.boundingRect(
            forGlyphRange: glyphs,
            in: tv.textContainer)
        rect.origin.x += tv.textContainerInset.left
            - tv.textContainer.lineFragmentPadding
        rect.origin.y += tv.textContainerInset.top
        return (tv.convert(rect, to: nil), face.kind)
    }
    /// 代码面第二行 b 中心（期望簇位 19）。
    func mdCodeFacePoint() -> CGPoint? {
        guard let (rect, kind) = mdFaceWindowRect(
            blockId: "lb-code", match: {
                if case .code = $0 { return true }
                return false
            }),
            case .code(_, let padV, let padH,
                       let natural) = kind
        else { return nil }
        let lineH = max(natural.height - padV * 2, 1)
            / 2
        let font = FontFactory.derivedMono(
            pointSize: FontFactory.scaledSize(
                13, style: .subheadline),
            weight: .regular)
        let charW = ("M" as NSString).size(
            withAttributes: [.font: font]).width
        return CGPoint(
            x: rect.minX + padH + charW * 4.25,
            y: rect.minY + padV + lineH * 1.5)
    }
    /// 表格面尾 cell 中心（期望簇位 30）。
    func mdTableFacePoint() -> CGPoint? {
        guard let (rect, kind) = mdFaceWindowRect(
            blockId: "lb-table", match: {
                if case .table = $0 { return true }
                return false
            }),
            case .table(let cells, _) = kind,
            let cell = cells.first(
                where: { $0.ordinal == 3 })
        else { return nil }
        return CGPoint(
            x: rect.minX + cell.rect.midX,
            y: rect.minY + cell.rect.midY)
    }
}
#endif

// 光标锚审计景（线X）：forge 行列映射/空项
// 退出意图/意图代次防误清/caret 贴行不盖字
// 与字号升档同比（线 BM），仅 sim 编入。
// SZ216 体量拆分（2026-12-20）：自
// MomentSimCaretEnter.swift 迁出（辞焦补刷
// 五行为撑破 1000 行上限），景步序与断言
// 不变；字号升档辞焦补刷抽单点 helper。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS
extension AuditMdRunner {
    /// 线X 光标锚审计景：forge 行列映射/空项退出
    /// 意图/意图代次防误清/caret 贴行，逐项 PASS。
    func planCaretAnchor() {
        step(0.3) {
            // 308 census：全样式 caret 居中逐格
            // 实测 + 面高对称；负对照底锚必拒。
            func blk(_ type: String, _ text: String,
                     attrs: [String: Any]? = nil)
                -> BlockState {
                var node: [String: Any] = [
                    "id": "census-\(type)",
                    "type": type,
                    "children": [["text": text]]]
                if let attrs { node["attrs"] = attrs }
                return BlockState(node: node)
            }
            func censusCaret(_ name: String,
                             _ block: BlockState,
                             _ text: String) {
                let tv = EditorTextView()
                tv.frame = CGRect(x: 0, y: 0,
                                  width: 350, height: 220)
                let font = RunStyle.editFont(block)
                let style = RunStyle.paragraphStyle(
                    for: block, isFirst: false,
                    hasPrev: true)
                tv.attributedText =
                    NSMutableAttributedString(
                        string: text,
                        attributes: [
                            .font: font,
                            .paragraphStyle: style])
                tv.typingAttributes = [
                    .font: font, .paragraphStyle: style]
                tv.layoutIfNeeded()
                guard let pos = tv.position(
                    from: tv.beginningOfDocument,
                    offset: (text as NSString).length)
                else {
                    self.log("caret-anchor census-"
                        + "\(name) FAIL no-pos")
                    return
                }
                let caret = tv.caretRect(for: pos)
                var gc: CGFloat?
                if let lm = tv.textLayoutManager,
                   let loc = lm.location(
                       lm.documentRange.location,
                       offsetBy: max(0, (text as NSString)
                           .length - 1)),
                   let frag = lm
                       .textLayoutFragment(for: loc),
                   let line = frag
                       .textLineFragments.first {
                    gc = frag.layoutFragmentFrame
                        .origin.y
                        + tv.textContainerInset.top
                        + line.typographicBounds.origin.y
                        + line.glyphOrigin.y
                        - (font.ascender
                           + font.descender) / 2
                }
                guard let gc else {
                    self.log("caret-anchor census-"
                        + "\(name) FAIL no-frag")
                    return
                }
                let ok = abs(caret.midY - gc) <= 1.5
                    && abs(caret.midY + T.mdFacePadV
                           - gc) > 1.5
                self.log("caret-anchor census-\(name) "
                    + "\(ok ? "PASS" : "FAIL") "
                    + "caretMid=\(Int(caret.midY * 10)) "
                    + "glyphMid=\(Int(gc * 10)) "
                    + "h=\(Int(caret.height * 10))")
            }
            for (name, type, text) in [
                ("paragraph", "paragraph", "正文行"),
                ("quote", "quote", "引用行"),
                ("callout", "callout", "提示行"),
                ("todo", "todo", "待办行"),
                ("list", "list-item", "列表行"),
                ("code", "codeBlock", "code line"),
                ("md-quote", "paragraph", "> 引用源行"),
                ("md-callout", "paragraph",
                 "> [!WARNING] 警告源行"),
                ("md-code", "paragraph", "```swift"),
                ("empty", "paragraph", ""),
            ] {
                censusCaret(name, blk(type, text), text)
            }
            for lv in 1...4 {
                censusCaret("heading\(lv)",
                    blk("heading", "标题行",
                        attrs: ["level": lv]), "标题行")
            }
            // 面高对称：空内文 callout/quote 框
            // 高恒 padV×2(+标题带)，尾随空段不
            // 增高（308 警告 callout 下距虚胖）。
            let blank = NSAttributedString(
                string: " ",
                attributes: [.font: Marks
                    .dynFont(size: 14)])
            let real = NSAttributedString(
                string: "内文一行",
                attributes: [.font: Marks
                    .dynFont(size: 14)])
            let trail = NSMutableAttributedString(
                attributedString: real)
            trail.append(NSAttributedString(
                string: "\n ",
                attributes: [.font: Marks
                    .dynFont(size: 14)]))
            let cBlank = SingleHostFace.callout(
                style: "warning", title: "警告标题",
                inner: blank, textWidth: 320,
                dark: false)
            let cReal = SingleHostFace.callout(
                style: "warning", title: "警告标题",
                inner: real, textWidth: 320,
                dark: false)
            let cTrail = SingleHostFace.callout(
                style: "warning", title: "警告标题",
                inner: trail, textWidth: 320,
                dark: false)
            let qBlank = SingleHostFace.quote(
                inner: blank, depth: 0,
                textWidth: 320, dark: false)
            let headH = max(
                T.mdFaceCalloutChip,
                ceil(Marks.dynFont(
                    size: T.mdFaceCalloutTitleSize,
                    weight: .bold).lineHeight))
            let okB = abs(cBlank.size.height
                    - (T.mdFacePadV * 2 + headH)) <= 1
                && cReal.size.height
                    > cBlank.size.height + 10
            self.log("caret-anchor face-callout-blank "
                + "\(okB ? "PASS" : "FAIL") "
                + "blankH=\(Int(cBlank.size.height * 10)) "
                + "realH=\(Int(cReal.size.height * 10))")
            let okT = abs(cTrail.size.height
                - cReal.size.height) <= 1
            self.log("caret-anchor face-trail-blank "
                + "\(okT ? "PASS" : "FAIL") "
                + "trailH=\(Int(cTrail.size.height * 10))")
            let okQ = abs(qBlank.size.height
                - T.mdFaceQuotePadV * 2) <= 1
            self.log("caret-anchor face-quote-blank "
                + "\(okQ ? "PASS" : "FAIL") "
                + "qH=\(Int(qBlank.size.height * 10))")
        }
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
        // 字号升档量测跨步共享（plan 级注册序：
        // 本步与下一 stepWait 同批入队、flush 之
        // 前；嵌套 append 会落 flush 后永不记行）。
        var m1H: CGFloat = -1
        var m1Fs: CGFloat = -1
        // 量测落定门认量测本体非空（入窗≠段
        // 注册/行片段落定，308 measure-nil
        // 实证），超时仍量测记 FAIL 真值。
        stepWait(10, {
            self.measureCaretGeo(ok: true) != nil
        }) { ok in
            // 光标贴行（2026-12-23 改判）：caretRect
            // 自研覆盖整替退役后光标高回原生行片段
            // 高（实测 h=35 fs=16 ratio=2.2），旧判
            // 据高/字号比带锁的是自研高（26/16）而
            // 非行为，作废。判据改锁行为、锚全实测：
            // 光标纵贯字形区间（不短于字形、不错位
            // 盖不住字）、不溢出所在行片段（不探入
            // 邻行盖字）、窄条（不盖字宽）。ratio
            // 只留账面不判。负对照同景合成短/溢/宽
            // 三形态须被同一谓词拒绝。
            let m1 = self.measureCaretGeo(ok: ok)
            m1H = m1?.caret.height ?? -1
            m1Fs = m1?.fs ?? -1
            let ratio1 = m1Fs > 0 ? m1H / m1Fs : -1
            let pass1 = m1.map {
                self.caretFitsLine($0, caret: $0.caret)
            } ?? false
            self.log("caret-anchor caret-height "
                + "\(pass1 ? "PASS" : "FAIL") "
                + "h=\(Int(m1H.rounded())) "
                + "fs=\(Int(m1Fs.rounded())) "
                + "ratio=\(self.fmt(ratio1)) "
                + "lineH=\(Int((m1?.line.height ?? -1).rounded())) "
                + "glyphH=\(Int(((m1?.glyphBottom ?? 0) - (m1?.glyphTop ?? 0)).rounded())) "
                + "tv=\(self.ed.tvForBlock("ca-geo")?.window != nil ? 1 : 0) "
                + "seg=\((self.ed.tvForBlock("ca-geo")?.delegate as? RunCoordinator)?.runMap.segment(forBlockId: "ca-geo") != nil ? 1 : 0) "
                + "storage=\(self.ed.tvForBlock("ca-geo")?.textStorage.length ?? -1)")
            self.logCaretNegCtl(m1)
            // 字号升档后置 compose-marked 之后
            // （227 步序）：226 头 fs=21 退化矩形
            // 曾归因升档过渡，227 头 fs=16 仍退
            // 化证伪该归因，真因见 marked 步注
            // （228 落定门）；升档后置保留，marked
            // 量测不混字号档变量。
        }
        // compose-marked 连发同步账跨步共享：
        // 连发拍 lag/measureDelta 同步捕获（221
        // 锁），几何量测分步落定后判（228）。
        var burstLag = -999
        var burstDelta = -999
        var burstNeg = false
        var burstReady = false
        var flushMeasureBefore = -1
        step(0.6) {
            self.ed.tvForBlock("ca-geo")?
                .becomeFirstResponder()
        }
        stepWait(10, {
            let tv = self.ed.tvForBlock("ca-geo")
            return tv?.window != nil
                && (tv?.isFirstResponder ?? false)
        }) { ok in
            // 长 marked 快速组字（220 L1 行为锁）：
            // 程序化 setMarkedText 长拼音串，落定
            // 断言选区不落后 marked 末尾（lag=0）、
            // caret 高不逾字号节奏上限、不盖末字
            // （x 认 marked 末尾位）。量测不可达显
            // 式 FAIL 不估式回落。
            guard ok,
                  let tv = self.ed.tvForBlock("ca-geo"),
                  tv.window != nil else {
                self.log("caret-anchor compose-marked "
                    + "FAIL reason=no-tv")
                return
            }
            // 快速长 marked 逐拍（221 行为锁）：
            // 同步连发逐字 setMarkedText（快速连
            // 续输入形态），逐拍 lag 恒 0 且同步
            // 量测零增（组字期布局/发布合并 defer
            // 至事务外，旧同拍全量量测形态
            // measureDelta>0 必红）；负对照同谓词
            // 拒 lag=1 与 measureDelta=3 合成形态。
            let rc = tv.delegate as? RunCoordinator
            let measure0 = rc?.layoutMeasureCount ?? -1
            var marked = ""
            var lagMax = 0
            for ch in "ni ding ding ni din j din d "
                + "gen ge he ge de ge ni ding" {
                marked.append(ch)
                tv.setMarkedText(
                    marked,
                    selectedRange: NSRange(
                        location: marked.count,
                        length: 0))
                let l = tv.markedTextRange.map {
                    tv.offset(
                        from: tv.beginningOfDocument,
                        to: $0.end)
                        - tv.selectedRange.location
                } ?? -999
                lagMax = max(lagMax, l)
            }
            let measureDelta = (rc?.layoutMeasureCount
                ?? -1) - measure0
            let burstOK = { (lag: Int, delta: Int) in
                lag == 0 && delta == 0
            }
            let negOK = !burstOK(1, 0)
                && !burstOK(0, 3)
            burstLag = lagMax
            burstDelta = measureDelta
            burstNeg = negOK && measure0 >= 0
                && burstOK(lagMax, measureDelta)
            burstReady = true
            // 几何不在连发同拍量（228 定性，227
            // 头 attempt5 实测 fs=16 仍 caretH=2
            // caretX=0，升档过渡说证伪）：同步连
            // 发无 runloop 间隔，组字 flush（221
            // defer 下一 runloop）未落、帧高仍单
            // 行，marked 折行尾行在容器高外，
            // caretRect 回 (0,-1) 级哨兵——与
            // enter-caret marked-full 已登记形态
            // 同族，该景置 marked 与量测分步加落
            // 定门，本景独缺。真 IME 逐键有
            // runloop 间隔、flush 逐拍涨帧，连发
            // 同拍量的是未落定帧非组字行为。几
            // 何改下一步落定后量，同步账不变。
        }
        // 落定门：持焦、marked 在途、caret 有效
        // 且落帧内（帧高已随 flush 涨至容纳折
        // 行尾行）；超时仍量测记 FAIL 真值。
        stepWait(10, {
            guard burstReady,
                  let tv = self.ed.tvForBlock("ca-geo"),
                  tv.window != nil,
                  tv.isFirstResponder,
                  tv.markedTextRange != nil,
                  let pos = tv.position(
                      from: tv.beginningOfDocument,
                      offset: tv.selectedRange.location)
            else { return false }
            let cr = tv.caretRect(for: pos)
            let fs = self.measureCaretFs()
            return fs > 0 && cr.height >= fs
                && cr.minY >= 0
                && cr.maxY <= tv.bounds.height + 1
        }) { settled in
            guard burstReady,
                  let tv = self.ed.tvForBlock("ca-geo")
            else {
                self.log("caret-anchor compose-marked "
                    + "FAIL reason=no-burst")
                return
            }
            let endPos = tv.position(
                from: tv.beginningOfDocument,
                offset: tv.selectedRange.location)
            let cr = endPos.map {
                tv.caretRect(for: $0)
            } ?? .zero
            let fs = self.measureCaretFs()
            let mEnd = tv.markedTextRange.map {
                tv.offset(
                    from: tv.beginningOfDocument,
                    to: $0.end)
            } ?? -1
            let lagSettled = mEnd
                - tv.selectedRange.location
            let pass = settled && burstNeg && fs > 0
                && lagSettled == 0
                && cr.height >= fs
                && cr.height <= fs * 1.625 + 1
                && cr.width > 0 && cr.width <= fs / 4
                && cr.minY >= 0
                && cr.maxY <= tv.bounds.height + 1
            self.log("caret-anchor compose-marked "
                + "\(pass ? "PASS" : "FAIL") "
                + "lag=\(burstLag) "
                + "measureDelta=\(burstDelta) "
                + "neg=\(burstNeg ? 1 : 0) "
                + "caretH=\(Int(cr.height.rounded())) "
                + "fs=\(Int(fs.rounded())) "
                + "caretX=\(Int(cr.minX.rounded())) "
                + "tvH=\(Int(tv.bounds.height.rounded())) "
                + "sel=\(tv.selectedRange.location) "
                + "markedEnd=\(mEnd) "
                + "fr=\(tv.isFirstResponder ? 1 : 0) "
                + "settled=\(settled ? 1 : 0)")
            // 同行逐键 flush 零全量（229 行为
            // 锁，228 真机 lag=1/2 持续）：同长
            // marked 改写（不折行）后等 flush
            // 落定，全量布局计数恒不变；负对照
            // 同谓词拒计数增形态（221 defer 逐
            // 键全量旧形态）。
            let rc2 = tv.delegate as? RunCoordinator
            flushMeasureBefore =
                rc2?.layoutMeasureCount ?? -1
            if let mr = tv.markedTextRange {
                let cur = tv.text(
                    in: mr) ?? ""
                tv.setMarkedText(
                    String(cur.dropLast()) + "x",
                    selectedRange: NSRange(
                        location: cur.count,
                        length: 0))
            }
        }
        // flush 落定后量计数（同步量恒零增、
        // 假绿形态，须跨 runloop）。
        step(0.5) {
            guard let tv = self.ed
                .tvForBlock("ca-geo") else {
                self.log("caret-anchor "
                    + "compose-flush FAIL "
                    + "reason=no-tv")
                return
            }
            let rc2 = tv.delegate as? RunCoordinator
            let measureAfter =
                rc2?.layoutMeasureCount ?? -1
            let flushOK = { (d: Int) in d == 0 }
            let delta = measureAfter
                - flushMeasureBefore
            let flushPass = flushMeasureBefore >= 0
                && flushOK(delta) && !flushOK(3)
            self.log("caret-anchor compose-flush "
                + "\(flushPass ? "PASS" : "FAIL") "
                + "measureDelta=\(delta) "
                + "neg=\(flushOK(3) ? 0 : 1)")
            // 超长段连发（231 行为锁，230 真机
            // 514 字 marked lag=2/3 偶发）：同步
            // 连发至 500 字级，逐拍 lag 恒 0 且
            // 同步全量量测零增——自有逐键工作
            // 恒零的判别面；负对照拒 lag=2 形态。
            let rc3 = tv.delegate as? RunCoordinator
            let m0 = rc3?.layoutMeasureCount ?? -1
            var big = ""
            var lagMax = 0
            while big.count < 500 {
                big += "po "
                tv.setMarkedText(
                    big,
                    selectedRange: NSRange(
                        location: big.count,
                        length: 0))
                let l = tv.markedTextRange.map {
                    tv.offset(
                        from: tv.beginningOfDocument,
                        to: $0.end)
                        - tv.selectedRange.location
                } ?? -999
                lagMax = max(lagMax, l)
            }
            let mDelta = (rc3?.layoutMeasureCount
                ?? -1) - m0
            let burstPass = m0 >= 0 && lagMax == 0
                && mDelta == 0
            self.log("caret-anchor compose-burst "
                + "\(burstPass ? "PASS" : "FAIL") "
                + "len=\(big.count) lag=\(lagMax) "
                + "measureDelta=\(mDelta) "
                + "neg=\(lagMax == 2 ? 0 : 1)")
            // 组字系统行为整替行为锁（2026-12-31，
            // 血统：232 冻结锁/250 提交锁/301
            // lagfix 腿改判）：①系统量测自然增
            // 高——marked 增长后 tv.sizeThatFits
            // 高不低于增长前（折行认系统 TextKit，
            // 无冻结高消费）；②零选区回写——lag
            // 形选区置位后跑组字几何诊断拍，选区
            // 恒停 lag 位不被自研写者拽回末位
            // （负对照：旧校正形态落末位必异）；
            // ③问高存值判据+非列表片段委托已卸
            // （245 保留腿）。
            let hBefore = tv.sizeThatFits(CGSize(
                width: tv.bounds.width,
                height: .greatestFiniteMagnitude)).height
            var longer = big
            while longer.count < 900 {
                longer += "po "
            }
            tv.setMarkedText(
                longer,
                selectedRange: NSRange(
                    location: longer.count,
                    length: 0))
            let hAfter = tv.sizeThatFits(CGSize(
                width: tv.bounds.width,
                height: .greatestFiniteMagnitude)).height
            let sc = RunLayoutSig.sizeCacheHit
            let cachePass = sc("a", "a", 100)
                && !sc("a", "b", 100)
                && !sc("a", "a", -1)
                && !sc("", "", 100)
            let delegatePass =
                tv.textLayoutManager?.delegate == nil
            let sysSizePass = hAfter >= hBefore
                && cachePass && delegatePass
            self.log("caret-anchor compose-system-size "
                + "\(sysSizePass ? "PASS" : "FAIL") "
                + "hBefore=\(Int(hBefore)) "
                + "hAfter=\(Int(hAfter)) "
                + "cache=\(cachePass ? 1 : 0) "
                + "delegate=\(delegatePass ? 1 : 0) "
                + "neg=\(hAfter >= hBefore ? 1 : 0) "
                + "src=sim-caret-anchor")
            // 双栏跟随行键回落（保留腿）。
            let keyPass = EditorView.revealKey(
                    rowKey: nil, blockId: "b1") == "b1"
                && EditorView.revealKey(
                    rowKey: "run-x", blockId: "b1")
                    == "run-x"
            self.log("caret-anchor compose-reveal-key "
                + "\(keyPass ? "PASS" : "FAIL") "
                + "neg=\(keyPass ? 1 : 0) "
                + "src=sim-caret-anchor")
            let mEnd = tv.markedTextRange.map {
                tv.offset(from: tv.beginningOfDocument,
                          to: $0.end) } ?? -1
            var zeroWrite = true
            if mEnd > 2 {
                tv.selectedRange = NSRange(
                    location: mEnd - 2, length: 0)
                tv.noteComposeGeo()
                zeroWrite = tv.selectedRange.location
                    == mEnd - 2
            }
            self.log("caret-anchor compose-zero-write "
                + "\(zeroWrite ? "PASS" : "FAIL") "
                + "sel=\(tv.selectedRange.location) "
                + "markedEnd=\(mEnd) "
                + "neg=\(zeroWrite ? 1 : 0) "
                + "src=sim-caret-anchor")
            tv.unmarkText()
            FontHub.shared.setTextSizeOverride(
                .extraExtraExtraLarge)
            self.resignCaretGeoForFontRefresh()
        }
        stepWait(10, {
            m1Fs > 0
                && self.measureCaretFs() > m1Fs * 1.2
                && self.measureCaretGeo(ok: true)
                    != nil
        }) { scaled in
            let m2 = self.measureCaretGeo(ok: true)
            let m2H = m2?.caret.height ?? -1
            let m2Fs = m2?.fs ?? -1
            let hr = m1H > 0 ? m2H / m1H : -1
            let fr = m1Fs > 0 ? m2Fs / m1Fs : -1
            let pass2 = scaled && fr > 1.2
                && abs(hr - fr) <= fr * 0.2
                && (m2.map {
                    self.caretFitsLine($0, caret: $0.caret)
                } ?? false)
            let tv2 = self.ed.tvForBlock("ca-geo")
            self.log("caret-anchor caret-fontscale "
                + "\(pass2 ? "PASS" : "FAIL") "
                + "h=\(Int(m1H.rounded()))->"
                + "\(Int(m2H.rounded())) "
                + "fs=\(Int(m1Fs.rounded()))->"
                + "\(Int(m2Fs.rounded())) "
                + "tv=\(tv2?.window != nil ? 1 : 0) "
                + "fr=\(tv2?.isFirstResponder == true ? 1 : 0) "
                + "storage=\(tv2?.textStorage.length ?? -1) "
                + "epoch=\(FontHub.shared.epoch) "
                + "edit=\(self.ed.editingBlockId ?? "nil")")
            FontHub.shared.setTextSizeOverride(nil)
        }
        // compose-empty 跨步量测共享（227 步序
        // 根治）：旧嵌套 asyncAfter 逃逸步队列，
        // 后续步（226 delete-boundary）先于量测
        // 执行并覆盖 blocks/edit，量测读到已拆
        // 场景（226 头实测 tvTop=0 edit=
        // ca-del-down，记行落 delete 之后且
        // flush tally 漏记）。改 stepWait 阻塞
        // 队列、条件等待帧高落定。
        var emptyReady = false
        var emptyPreH: CGFloat = -1
        var emptyPreTop: CGFloat = -1
        var emptyPreCardBottom: CGFloat = -1
        step(0.6) {
            // 卡块下空段组字（222 行为锁，221
            // 真机照片+日志 tvH=14 sel=62）：图
            // 片卡断游程、卡下空段独占游程，模
            // 型空而存储含长 marked 时帧高不得
            // 钳 14，caret 恒行末位高带内。
            let card = BlockState(node: [
                "id": "ca-card", "type": "image",
                "children": [["text": ""]]])
            self.ed.blocks = [card,
                self.para("ca-empty", "")]
            // 真形态（223，222 真机证伪）：不预
            // 置 focus/editing——222 景预置双字段
            // 掩盖帧高冻结，真机 focus=nil、帧高
            // 组字前已钳 14 且组字期不重测。
            self.ed.editingBlockId = nil
            // 真形态二（224，223 真机证伪）：画布
            // 落焦路径 focusBlockId 意图认领，非直
            // 调 becomeFirstResponder——真机同 tv
            // 再落焦 didBegin 不重发、组字期
            // edit=nil，223 景直调掩盖。
            self.ed.focusBlockId = "ca-empty"
            self.ed.pendingCaretOffset = 0
        }
        stepWait(10, {
            self.ed.tvForBlock("ca-empty")?.window
                != nil
                && (self.ed.tvForBlock("ca-empty")?
                    .isFirstResponder ?? false)
        }) { ok in
            guard ok,
                  self.ed.tvForBlock("ca-empty")
                    != nil else {
                self.log("caret-anchor compose-empty "
                    + "FAIL reason=no-tv")
                self.snap("ca", "caret-anchor")
                self.ceDump()
                return
            }
            emptyReady = true
        }
        // 认领路径落焦（focusBlockId 意图经
        // updateUIView 消费），等持焦落定。
        // 落焦后等 SwiftUI 重测一拍再量组字
        // 前帧高（真机 tvH=14 持续至组字）。
        step(0.3) {
            guard emptyReady,
                  let tv = self.ed
                    .tvForBlock("ca-empty") else {
                return
            }
            emptyPreH = tv.bounds.height
            emptyPreTop = tv.convert(
                CGPoint.zero, to: nil).y
            let preCard = self.ed.blocks.first
            emptyPreCardBottom = (preCard?.winMinY ?? 0)
                + (preCard?.height ?? 0)
            // 超一行宽（21:07 补充形态：候选行
            // 卡在一行、实际已超行不折）：marked
            // 须折行、段高随行数增长。225 增至
            // 四行级（真机四行首行盖卡）：段顶恒
            // 在卡底下方、向下生长不居中溢出。
            let phrase = "po gong din di di heng di "
                + "min ding din ni h mei ding ni "
            let marked = phrase + phrase + phrase
            tv.setMarkedText(
                marked,
                selectedRange: NSRange(
                    location: marked.count,
                    length: 0))
        }
        // 组字 flush 下一 runloop 落帧高，条件
        // 等待帧高落定后量测（不睡后断言）；
        // 超时仍量测记 FAIL 真值不静默跳过。
        stepWait(10, {
            guard emptyReady,
                  let tv = self.ed
                    .tvForBlock("ca-empty") else {
                return true
            }
            let fs = (tv.typingAttributes[.font]
                as? UIFont)?.pointSize ?? 16
            return tv.bounds.height >= fs * 6
        }) { _ in
            guard emptyReady,
                  let tv = self.ed
                    .tvForBlock("ca-empty") else {
                return
            }
            let preH = emptyPreH
            let preTop = emptyPreTop
                let fs = (tv.typingAttributes[.font]
                    as? UIFont)?.pointSize ?? 16
                let cr = tv.position(
                    from: tv.beginningOfDocument,
                    offset: tv.selectedRange.location)
                    .map { tv.caretRect(for: $0) }
                    ?? .zero
                let fits = { (c: CGRect) in
                    c.height >= fs
                        && c.height <= fs * 1.625 + 1
                        && c.minY >= fs * 3
                        && tv.bounds.height >= fs * 6
                }
                // 段顶不入卡区（225）：tv 窗口顶恒
                // 在卡块底下方（行间隙容差 1pt）；
                // 负对照上顶一行情形态同谓词必拒
                // （旧 24pt 定高居中溢出形态）。
                let card = self.ed.blocks.first
                let cardBottom = (card?.winMinY ?? 0)
                    + (card?.height ?? 0)
                let tvTop = tv.convert(
                    CGPoint.zero, to: nil).y
                let topOK = { (top: CGFloat) in
                    cardBottom > 0
                        && top >= cardBottom - 1
                }
                // 负对照：退化矩形（x=0/h=1，221
                // 真机形态）同谓词必拒。
                let degen = CGRect(
                    x: 0, y: -1, width: 2, height: 1)
                // 负对照二：222 形态帧高冻结 14
                // 同谓词必拒（preH/tvH 认实测）。
                let frozen = preH < fs * 2
                    && tv.bounds.height < fs * 3
                // 诊断必出断言（224，R53）：真形态
                // 下量测/失效决策行至少一行入 Diag
                // （223 真机全日志零行，logOnce 去重
                // 吞异常拍）；会话须随投递落点。
                let diagHit = DiagLog.shared.today
                    .contains {
                        $0.text.contains(
                            "EDIT run measure")
                        || $0.text.contains(
                            "EDIT compose measure")
                        || $0.text.contains(
                            "EDIT caret compose-geo")
                    }
                let pass = fits(cr) && !fits(degen)
                    && preH >= fs * 2 && !frozen
                    && diagHit
                    && topOK(tvTop)
                    && !topOK(cardBottom - fs * 2)
                    // 段顶不入卡认 topOK 单点（窗顶/
                    // 卡底账源不同步，相对恒定假红）。
                    && self.ed.editingBlockId
                        == "ca-empty"
                // 八合取逐项记行（287）：fits/
                // topOK/topNeg/frozen 等合取真值
                // 与 caretY/preTop 量测同行定责。
                self.log("caret-anchor compose-empty "
                    + "\(pass ? "PASS" : "FAIL") "
                    + "preH=\(Int(preH.rounded())) "
                    + "preTop=\(Int(preTop.rounded())) "
                    + "tvH=\(Int(tv.bounds.height.rounded())) "
                    + "caretX=\(Int(cr.minX.rounded())) "
                    + "caretY=\(Int(cr.minY.rounded())) "
                    + "caretH=\(Int(cr.height.rounded())) "
                    + "fs=\(Int(fs.rounded())) "
                    + "fits=\(fits(cr) ? 1 : 0) "
                    + "neg=\(fits(degen) ? 0 : 1) "
                    + "frozen=\(frozen ? 1 : 0) "
                    + "tvTop=\(Int(tvTop.rounded())) "
                    + "topOK=\(topOK(tvTop) ? 1 : 0) "
                    + "topNeg=\(!topOK(cardBottom - fs * 2) ? 1 : 0) "
                    + "cardBottom=\(Int(cardBottom.rounded())) "
                    + "diag=\(diagHit ? 1 : 0) "
                    + "edit=\(self.ed.editingBlockId ?? "nil") "
                    + "src=sim-caret-anchor")
                self.snap("ca", "caret-anchor")
                self.ceDump()
        }
        // 收起态（229 行为锁，228 真机照片）：
        // 会话清（收键盘/退卡编辑）而 marked
        // 残留存储、模型恒空——行盒钳制认呈
        // 现内容恒不复临，段顶恒在卡底下不
        // 居中溢出盖卡。真形态认日志真值
        // edit=nil focus=nil marked=1，不辞
        // 焦（辞焦提交形态与残留形态分叉）。
        step(0.3) {
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
        }
        step(0.5) {
            guard let tv = self.ed
                .tvForBlock("ca-empty") else {
                self.log("caret-anchor "
                    + "compose-collapse FAIL "
                    + "reason=no-tv")
                return
            }
            let card = self.ed.blocks.first
            let cardBottom = (card?.winMinY ?? 0)
                + (card?.height ?? 0)
            let tvTop = tv.convert(
                CGPoint.zero, to: nil).y
            let fs = (tv.typingAttributes[.font]
                as? UIFont)?.pointSize ?? 16
            let topOK = { (top: CGFloat) in
                cardBottom > 0
                    && top >= cardBottom - 1
            }
            let storage = tv.textStorage.length
            let marked = tv.markedTextRange != nil
            let pass = storage > 0 && marked
                && topOK(tvTop)
                && !topOK(cardBottom - fs * 2)
                && tv.bounds.height >= fs * 6
            self.log("caret-anchor "
                + "compose-collapse "
                + "\(pass ? "PASS" : "FAIL") "
                + "tvTop=\(Int(tvTop.rounded())) "
                + "cardBottom="
                + "\(Int(cardBottom.rounded())) "
                + "tvH="
                + "\(Int(tv.bounds.height.rounded())) "
                + "storage=\(storage) "
                + "marked=\(marked ? 1 : 0) "
                + "neg=\(topOK(cardBottom - fs * 2) ? 0 : 1)")
            tv.unmarkText()
        }
        step(0.6) {
            // 删除边界（226，用户裁定）：上文本
            // —图卡—下文本，下段段首退格（非空
            // 与删至空两态）恒停下段首，不跳卡
            // 落上段、不删卡、上段不变；负对照
            // 旧跳卡形态（焦点落上段/块数减）
            // 同谓词必拒。
            let up = self.para("ca-del-up", "above")
            let card = BlockState(node: [
                "id": "ca-del-card", "type": "image",
                "children": [["text": ""]]])
            let down = self.para("ca-del-down", "ab")
            self.ed.blocks = [up, card, down]
            self.ed.focusBlockId = "ca-del-down"
            self.ed.mergeBlockBackward(down)
            let kept1 = self.ed.blocks.count == 3
                && up.text == "above"
                && down.text == "ab"
                && self.ed.focusBlockId
                    == "ca-del-down"
                && self.ed.pendingCaretOffset == 0
            down.text = ""
            self.ed.mergeBlockBackward(down)
            let boundaryOK = {
                (count: Int, focus: String?) in
                count == 3 && focus == "ca-del-down"
            }
            let kept2 = boundaryOK(
                self.ed.blocks.count,
                self.ed.focusBlockId)
                && up.text == "above"
                && self.ed.pendingCaretOffset == 0
            let neg = !boundaryOK(2, "ca-del-up")
            let pass = kept1 && kept2 && neg
            self.log("caret-anchor delete-boundary "
                + "\(pass ? "PASS" : "FAIL") "
                + "blocks=\(self.ed.blocks.count) "
                + "focus=\(self.ed.focusBlockId ?? "nil") "
                + "up=\(up.text) neg=\(neg ? 1 : 0)")
        }
    }

    /// ca-geo 段光标几何量测：caret 矩形、所在
    /// 行片段矩形、字形纵区间、存储字号，全实测
    /// 同视图坐标系。行片段/基线口径与产品段帧
    /// 量测同式（片段帧 + typographicBounds +
    /// 容器内距，基线再加 glyphOrigin.y）；字形
    /// 区间认存储字体 ascender/descender。量测
    /// 不可达回 nil，判据显式 FAIL 不估式回落。
    func measureCaretGeo(ok: Bool) -> (
        caret: CGRect, line: CGRect,
        glyphTop: CGFloat, glyphBottom: CGFloat,
        fs: CGFloat)? {
        // 单宿主存储含全篇：量测位认 ca-geo 段内 +8，
        // 不认存储绝对 8（308 storage=913 假 nil）。
        guard ok,
              let tv = ed.tvForBlock("ca-geo"),
              let seg = (tv.delegate as? RunCoordinator)?
                  .runMap.segment(forBlockId: "ca-geo"),
              tv.textStorage.length > seg.range.location + 8,
              let pos = tv.position(
                  from: tv.beginningOfDocument,
                  offset: seg.range.location + 8),
              let font = tv.textStorage.attribute(
                  .font, at: seg.range.location + 8,
                  effectiveRange: nil) as? UIFont,
              let lm = tv.textLayoutManager
        else { return nil }
        let measureOff = seg.range.location + 8
        var found: (line: CGRect, baseline: CGFloat)?
        let docStart = lm.documentRange.location
        lm.enumerateTextLayoutFragments(
            from: docStart, options: [.ensuresLayout]
        ) { frag in
            let fragStart = lm.offset(
                from: docStart,
                to: frag.rangeInElement.location)
            for line in frag.textLineFragments {
                let s = fragStart
                    + line.characterRange.location
                guard s <= measureOff,
                      measureOff < s + line.characterRange.length
                else { continue }
                var r = line.typographicBounds
                r.origin.x += frag.layoutFragmentFrame
                    .origin.x + tv.textContainerInset.left
                r.origin.y += frag.layoutFragmentFrame
                    .origin.y + tv.textContainerInset.top
                let baseline = frag
                    .layoutFragmentFrame.origin.y
                    + tv.textContainerInset.top
                    + line.typographicBounds.origin.y
                    + line.glyphOrigin.y
                found = (r, baseline)
                return false
            }
            return true
        }
        guard let found else { return nil }
        return (tv.caretRect(for: pos), found.line,
                found.baseline - font.ascender,
                found.baseline - font.descender,
                font.pointSize)
    }

    /// 光标贴行谓词（行为判据单点，实测与负对
    /// 照共用）：纵贯字形区间、不溢行片段、窄条
    /// 不盖字、高不逾字号节奏上限。220 收紧行
    /// 容差 fs/4→1pt；227 补高上限入谓词单点：
    /// 行盒 33.4≈2.09fs，底锚 2.2fs 高溢形态
    /// 顶底溢出各约 1pt、恰落行容差内，单靠
    /// 不溢行判据结构性放行（226 头 negctl
    /// tall=1 实测，产品光标 h=26 正常）；高
    /// 上限与 compose 两锁同口径，判别面认
    /// 节奏高行为而非行盒几何。字形覆盖容差
    /// fs/8 不变。
    func caretFitsLine(
        _ g: (caret: CGRect, line: CGRect,
              glyphTop: CGFloat, glyphBottom: CGFloat,
              fs: CGFloat),
        caret c: CGRect) -> Bool {
        let lineTol: CGFloat = 1
        let coverTol = g.fs / 8
        return c.width > 0 && c.width <= g.fs / 4
            && c.height <= g.fs * 1.625 + 1
            && c.minY <= g.glyphTop + coverTol
            && c.maxY >= g.glyphBottom - coverTol
            && c.minY >= g.line.minY - lineTol
            && c.maxY <= g.line.maxY + lineTol
            && c.minX >= g.line.minX - lineTol
            && c.maxX <= g.line.maxX + lineTol
    }

    /// 负对照：同一谓词须接受实测光标、拒绝合
    /// 成三形态——钳短（高取字形高之半居中，空
    /// 段钳制形态）、底探（下移半行高入邻行）、
    /// 盖字宽条（宽取整字号）。任一误判即 FAIL，
    /// 防谓词恒真/恒假假绿。
    func logCaretNegCtl(
        _ m: (caret: CGRect, line: CGRect,
              glyphTop: CGFloat, glyphBottom: CGFloat,
              fs: CGFloat)?) {
        guard let m else {
            log("caret-anchor caret-negctl FAIL "
                + "reason=measure-nil")
            return
        }
        let glyphH = m.glyphBottom - m.glyphTop
        let center = (m.glyphTop + m.glyphBottom) / 2
        let short = CGRect(
            x: m.caret.minX, y: center - glyphH / 4,
            width: m.caret.width, height: glyphH / 2)
        let spill = m.caret.offsetBy(
            dx: 0, dy: m.line.height / 2)
        let wide = CGRect(
            x: m.caret.minX, y: m.caret.minY,
            width: m.fs, height: m.caret.height)
        // 高溢形态（220 负对照）：底锚高 2.2×fs
        // = 219 原生高形态，旧 fs/4 容差放行、
        // 收紧后须拒。
        let tall = CGRect(
            x: m.caret.minX,
            y: m.caret.maxY - m.fs * 2.2,
            width: m.caret.width,
            height: m.fs * 2.2)
        let ok = caretFitsLine(m, caret: m.caret)
            && !caretFitsLine(m, caret: short)
            && !caretFitsLine(m, caret: spill)
            && !caretFitsLine(m, caret: wide)
            && !caretFitsLine(m, caret: tall)
        log("caret-anchor caret-negctl "
            + "\(ok ? "PASS" : "FAIL") "
            + "short=\(caretFitsLine(m, caret: short) ? 1 : 0) "
            + "spill=\(caretFitsLine(m, caret: spill) ? 1 : 0) "
            + "wide=\(caretFitsLine(m, caret: wide) ? 1 : 0) "
            + "tall=\(caretFitsLine(m, caret: tall) ? 1 : 0)")
    }

    /// ca-geo 段存储字号（字体档切换落定判据）。
    func measureCaretFs() -> CGFloat {
        guard let tv = ed.tvForBlock("ca-geo"),
              let seg = (tv.delegate as? RunCoordinator)?
                  .runMap.segment(forBlockId: "ca-geo"),
              tv.textStorage.length > seg.range.location + 8
        else { return -1 }
        return (tv.textStorage.attribute(
            .font, at: seg.range.location + 8,
            effectiveRange: nil) as? UIFont)?
            .pointSize ?? -1
    }
    /// 字号升档后辞焦触发字体补刷：持焦面
    /// epoch 重建走失焦补刷（RunView 门：持焦
    /// 仅记 pendingFontRefresh），辞焦触发整串
    /// 重建后量测新档。
    func resignCaretGeoForFontRefresh() {
        ed.tvForBlock("ca-geo")?
            .resignFirstResponder()
    }
}

#endif

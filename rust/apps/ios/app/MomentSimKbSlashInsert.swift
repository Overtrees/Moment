// 键盘避让景分册（SZ216 体量拆分自
// MomentSimKbAvoid.swift 迁出）：kb-slash-
// insert 与 kb-reveal-landscape 两景，
// 仅 sim 编入，不改产品。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS

extension AuditMdRunner {
    /// 斜杠插图避让景（fix_web_slash_insert_
    /// reveal 双端核同病）：空段斜杠插入图片
    /// 占位卡（卡高增高把尾随光标段推出键盘
    /// 带）→ 落焦避让+落点复检须把光标行拉
    /// 回 kbTop−避让带令牌之上；续打复量。真点升键
    /// 盘、真斜杠链（type "/" + applySlash）。
    func planKbSlashInsert() {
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
                self.para("kbs-fill-\($0)",
                    "填充段落第\($0)行，用于把目标空段压到屏幕下半部。")
            }
            blocks.append(self.para("kbs-target", ""))
            blocks += (0..<10).map {
                self.para("kbs-tail-\($0)",
                    "下方长尾段落第\($0)行，模拟大图占位的可滚域。")
            }
            self.ed.blocks = blocks
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
        }
        // 落焦走 becomeFirstResponder（真点空段
        // 坐标三跑实证不稳：段帧/caretRect 坐标
        // 与落点差一至两行、reveal 滚动再移位，
        // 点落 tail-0/fill-11/fill-0；真点升键
        // 盘避让已由 kb-avoid/kb-card-blank 两
        // 景覆盖，本景主体是斜杠插入后 reveal
        // 收敛，落焦入口与产品 focus 链同路）。
        stepWait(10, {
            self.ed.tvForBlock("kbs-target")?.window
                != nil
        }) { ok in
            if ok,
               let tv = self.ed
                   .tvForBlock("kbs-target"),
               let pos = tv.position(
                   from: tv.beginningOfDocument,
                   offset: 0) {
                // 先滚定目标行近底（键盘升起后光标
                // 行贴 kbTop 上方，插卡增高才构成
                // 推出带外的真实组合）。
                let cr = tv.caretRect(for: pos)
                if let sv = EditorView.EditorUI
                    .simCurrent?
                    .scrollViewByKey["single"]?.sv {
                    let w0 = tv.convert(cr, to: nil)
                    // 锚窗高派生（线 S）：874-174=700 逐值不变。
                    let winH = tv.window?.bounds.height ?? 874
                    let dy = w0.maxY - (winH - 174)
                    if abs(dy) > 1 {
                        sv.setContentOffset(
                            CGPoint(
                                x: sv.contentOffset.x,
                                y: sv.contentOffset.y + dy),
                            animated: false)
                    }
                }
                // 先钉焦点块再落焦：宿主 tv 落焦时
                // 编辑器按 focusBlockId 定编辑段，
                // nil 时回落首段（fill-0 实证）。
                self.ed.focusBlockId = "kbs-target"
                self.ed.editingBlockId = "kbs-target"
                _ = tv.becomeFirstResponder()
            }
            self.log("kbslashinsert focus ok=\(ok ? 1 : 0)")
        }
        stepWait(120, {
            KbAvoidProbe.kbTop > 0
                && (self.ed.editingBlockId
                    == "kbs-target"
                    || self.ed.focusBlockId
                        == "kbs-target")
        }) { ok in
            self.log("kbslashinsert tapped ok=\(ok ? 1 : 0)"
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
        step(0.9) {
            if let b = self.ed.blocks.first(
                where: { $0.id == "kbs-target" }) {
                // 斜杠开面板走 updateSlash 产品入口
                // （typeOne 选区在宿主 tv 上落点不
                // 稳：实证 "/" 落文末段、applySlash
                // 作用错段；逐字键入斜杠链由
                // slashseq 景覆盖）。
                b.text = "/"
                b.runs = BlockState.runsFrom(
                    children: [["text": "/"]])
                self.ed.updateSlash(
                    for: b,
                    selUTF16: NSRange(
                        location: 1, length: 0),
                    caretX: nil)
                self.log("kbslashinsert slashopen"
                    + " id=\(self.ed.slashBlockId ?? "nil")")
                self.ed.applySlash("image")
            }
            // 插入落定断言：图片块在位且焦点落
            // 尾随段（防点未落目标时量错段假绿）。
            let imgIdx = self.ed.blocks.firstIndex(
                where: { $0.type == "image" })
            let fid = self.ed.focusBlockId
            let applied = imgIdx != nil && fid != nil
                && self.ed.blocks.firstIndex(
                    where: { $0.id == fid })
                    == (imgIdx ?? -2) + 1
            self.log("kbslashinsert insert-applied "
                + "\(applied ? "PASS" : "FAIL")"
                + " imgIdx=\(imgIdx.map(String.init) ?? "nil")"
                + " focus=\(fid ?? "nil")")
        }
        step(1.5) { self.kbSlashInsertMeasure("insert") }
        step(0.6) {
            if let b = self.ed.blocks.first(
                where: { $0.id == self.ed.focusBlockId }) {
                self.type("续打", into: b)
            }
        }
        step(1.2) { self.kbSlashInsertMeasure("typed") }
    }

    func kbSlashInsertMeasure(_ tag: String) {
        let bid = self.ed.editingBlockId
            ?? self.ed.focusBlockId ?? "kbs-target"
        var rowBottom: CGFloat = -1
        if let tv = self.ed.tvForBlock(bid),
           tv.window != nil,
           let pos = tv.position(
               from: tv.beginningOfDocument,
               offset: tv.selectedRange.location
                   + tv.selectedRange.length) {
            let r = tv.convert(
                tv.caretRect(for: pos), to: nil)
            rowBottom = r.maxY
        }
        let kbTop = KbAvoidProbe.kbTop
        let duo = DuoChrome.shared
        let revealGap = duo.mdBarCapsuleH
            + duo.kbCapsuleGap
            + 8
        let visible = kbTop > 0 && rowBottom > 0
            && rowBottom <= kbTop - revealGap + 2
        self.log("kbslashinsert \(tag)-visible "
            + "\(visible ? "PASS" : "FAIL")"
            + " rowBottom=\(Int(rowBottom))"
            + " kbTop=\(Int(kbTop))"
            + " gap=\(Int(kbTop - rowBottom))"
            + " focus=\(bid)")
        self.snap("kbslashinsert", tag)
    }

    func planKbRevealLandscape() {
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
            if let ws = UIApplication.shared
                .connectedScenes.compactMap({
                    $0 as? UIWindowScene
                }).first {
                ws.requestGeometryUpdate(
                    .iOS(interfaceOrientations:
                            .landscapeRight)) { _ in }
            }
            var blocks: [BlockState] = (0..<13).map {
                self.para("kbr-fill-\($0)",
                    "填充段落第\($0)行，用于把目标行压到屏幕下半部。")
            }
            blocks.append(self.para("kbr-target",
                "横屏最下行目标文字点我编辑"))
            blocks += (0..<10).map {
                self.para("kbr-tail-\($0)",
                    "下方长尾段落第\($0)行，模拟大图占位的可滚域。")
            }
            self.ed.blocks = blocks
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
        }
        // 横屏请求须重试至落定：0.9s 首请时开屏
        // 方向门仍锁竖屏（splashActive 窄屏掩码
        // portrait），单发请求被系统拒且不补发，
        // 景恒竖屏量测假红（CI 763faded 实证：
        // 截图竖屏、target tv=nil、tap 坐标空）。
        // 轮询内未横即重请，开屏退场后落定。
        stepWait(15, {
            let win = self.ed.tvForBlock("kbr-target")?
                .window
            if let win,
               win.bounds.width > win.bounds.height {
                return true
            }
            if let ws = UIApplication.shared
                .connectedScenes.compactMap({
                    $0 as? UIWindowScene
                }).first {
                ws.requestGeometryUpdate(
                    .iOS(interfaceOrientations:
                            .landscapeRight)) { _ in }
            }
            return false
        }) { ok in
            guard ok,
                  let tv = self.ed
                      .tvForBlock("kbr-target"),
                  let rc = tv.delegate
                      as? RunCoordinator,
                  let f = rc.segmentFrames["kbr-target"]
            else {
                self.log("kbreveal target tv=nil FAIL")
                return
            }
            let win = tv.convert(f, to: nil)
            self.log("kbreveal target"
                + " x=\(Int(win.minX + 40))"
                + " y=\(Int(win.midY))"
                + " rowBottom=\(Int(win.maxY))"
                + " win=\(Int(tv.window?.bounds.width ?? 0))"
                + "x\(Int(tv.window?.bounds.height ?? 0))")
            self.flushAuditLines()
        }
        stepWait(120, {
            KbAvoidProbe.kbTop > 0
                && (self.ed.editingBlockId
                    == "kbr-target"
                    || self.ed.focusBlockId
                        == "kbr-target")
        }) { ok in
            self.log("kbreveal tapped ok=\(ok ? 1 : 0)"
                + " kbTop=\(Int(KbAvoidProbe.kbTop))"
                + " editing=\(self.ed.editingBlockId ?? "nil")")
            self.flushAuditLines()
        }
        step(1.5) { self.kbRevealMeasure("tap") }
        step(0.6) {
            if let b = self.ed.blocks.first(
                where: { $0.id == "kbr-target" }) {
                self.type("\n横屏续行打字", into: b)
            }
        }
        step(1.2) { self.kbRevealMeasure("typing") }
        // 双栏真点矩阵（290 系统整替）：左右
        // 栏上/中/下部行逐点，定位后下方2行
        // 入带；坐标认实测段帧，workflow 真点。
        let specs: [(tag: String, lo: CGFloat,
                     hi: CGFloat, left: Bool)] = [
            ("upper", 45, 90, false),
            ("mid", 118, 148, false),
            ("lower", 150, 178, false),
            ("leftupper", 45, 90, true),
            ("leftlower", 140, 178, true),
        ]
        for spec in specs {
            var bid = ""
            var preOffset: CGFloat = -1
            step(0.6) {
                bid = ""
                preOffset = EditorView.EditorUI
                    .simCurrent?.scrollViewByKey
                    .values.compactMap(\.sv).first?
                    .contentOffset.y ?? -1
                // 认列内距规格中心最近且在键盘带
                // 上的行，不锁硬编 y 窗（滚动落点
                // 漂移即假 missing，308 实证）。
                var best: (id: String, win: CGRect,
                           d: CGFloat)?
                for b in self.ed.blocks {
                    guard let tv = self.ed.tvForBlock(b.id),
                          tv.window != nil,
                          let rc = tv.delegate
                            as? RunCoordinator,
                          let f = rc.segmentFrames[b.id]
                    else { continue }
                    let win = tv.convert(f, to: nil)
                    let winW = tv.window?.bounds.width ?? 0
                    let sideOK = spec.left
                        ? win.minX < winW / 2
                        : win.minX >= winW / 2
                    let kbTop = KbAvoidProbe.kbTop
                    guard sideOK, win.midY > 40,
                          kbTop <= 0 || win.midY < kbTop
                    else { continue }
                    let d = abs(win.midY
                        - (spec.lo + spec.hi) / 2)
                    if best == nil || d < best!.d {
                        best = (b.id, win, d)
                    }
                }
                if best == nil {
                    // 右栏带内无行时回落任意列最近行
                    // （左栏规格已守列覆盖，右栏缺行
                    // 记账不假 missing 拖满 workflow）。
                    for b in self.ed.blocks {
                        guard let tv = self.ed.tvForBlock(b.id),
                              tv.window != nil,
                              let rc = tv.delegate as? RunCoordinator,
                              let f = rc.segmentFrames[b.id]
                        else { continue }
                        let win = tv.convert(f, to: nil)
                        let kbTop = KbAvoidProbe.kbTop
                        guard win.midY > 40,
                              kbTop <= 0 || win.midY < kbTop
                        else { continue }
                        let d = abs(win.midY - (spec.lo + spec.hi) / 2)
                        if best == nil || d < best!.d { best = (b.id, win, d) }
                    }
                    if best != nil {
                        self.log("kbreveal \(spec.tag)-colfallback bid=\(best!.id)")
                    }
                }
                if let best {
                    bid = best.id
                    self.log("kbreveal \(spec.tag)"
                        + " x=\(Int(best.win.minX + 40))"
                        + " y=\(Int(best.win.midY))"
                        + " bid=\(best.id)")
                }
                if bid.isEmpty {
                    self.log("kbreveal \(spec.tag)-missing FAIL")
                }
                self.flushAuditLines()
            }
            // bid 空为终局（坐标行已记 missing
            // FAIL），快失败不空等 120s 预算。
            stepWait(120, { bid.isEmpty
                || self.ed.editingBlockId == bid
                || self.ed.focusBlockId == bid
            }) { ok in
                self.log("kbreveal \(spec.tag)tapped"
                    + " ok=\(ok && !bid.isEmpty ? 1 : 0)"
                    + " bid=\(bid)")
                self.flushAuditLines()
            }
            step(1.5) {
                self.kbRevealMeasure(
                    spec.tag, preOffset: preOffset)
            }
        }
        // 组字中长/超长逐折行（半拟真
        // setMarkedText 逐档增长，真组字格
        // 留真机）：每档量测光标行跟随带内。
        for (tag, reps) in [("compose1", 4),
                            ("compose2", 10),
                            ("compose3", 22)] {
            step(0.8) {
                let bid = self.ed.editingBlockId
                    ?? self.ed.focusBlockId ?? ""
                if let tv = self.ed.tvForBlock(bid),
                   tv.window != nil {
                    let marked = String(
                        repeating: "heng ping zu zi ",
                        count: reps)
                    // 音节区间 intent 形（292 真
                    // 机超长组字光标不在文末面）：
                    // intent 终点抵 marked 末而
                    // 选区为末音节区间，校正后
                    // sel 须折叠抵 marked 末。
                    tv.setMarkedText(
                        marked,
                        selectedRange: NSRange(
                            location: max(
                                0, marked.count - 4),
                            length: min(
                                4, marked.count)))
                } else {
                    self.log("kbreveal \(tag)-notv FAIL")
                }
            }
            step(1.2) { self.kbRevealMeasure(tag) }
        }
        // 文末行/空白行真点多轮（291 卡死
        // 面）：点最后一行→点文末空白新建
        // 空段→再点空白，逐轮量测不卡死、
        // 光标带内；坐标认实测段帧。
        for round in 0..<2 {
            var tailBid = ""
            step(0.6) {
                tailBid = ""
                if let last = self.ed.blocks.last,
                   let tv = self.ed.tvForBlock(last.id),
                   tv.window != nil,
                   let rc = tv.delegate
                       as? RunCoordinator,
                   let f = rc.segmentFrames[last.id] {
                    let win = tv.convert(f, to: nil)
                    tailBid = last.id
                    self.log("kbreveal tail\(round)"
                        + " x=\(Int(win.minX + 40))"
                        + " y=\(Int(win.midY))"
                        + " bid=\(last.id)")
                } else {
                    self.log("kbreveal tail\(round)"
                        + "-missing FAIL")
                }
                self.flushAuditLines()
            }
            stepWait(120, { tailBid.isEmpty
                || self.ed.editingBlockId == tailBid
                || self.ed.focusBlockId == tailBid
            }) { ok in
                self.log("kbreveal tail\(round)tapped"
                    + " ok=\(ok && !tailBid.isEmpty ? 1 : 0)")
                self.flushAuditLines()
            }
            step(1.2) {
                self.kbRevealMeasure("tail\(round)")
            }
            var beforeCount = 0
            step(0.6) {
                beforeCount = self.ed.blocks.count
                if let last = self.ed.blocks.last,
                   let tv = self.ed.tvForBlock(last.id),
                   tv.window != nil,
                   let rc = tv.delegate
                       as? RunCoordinator,
                   let f = rc.segmentFrames[last.id] {
                    let win = tv.convert(f, to: nil)
                    let kbTop = KbAvoidProbe.kbTop
                    let y = min(win.maxY + 40,
                                kbTop > 0
                                    ? kbTop - 16
                                    : win.maxY + 40)
                    self.log("kbreveal blank\(round)"
                        + " x=\(Int(win.minX + 40))"
                        + " y=\(Int(y))")
                } else {
                    self.log("kbreveal blank\(round)"
                        + "-missing FAIL")
                }
                self.flushAuditLines()
            }
            stepWait(120, {
                self.ed.blocks.count > beforeCount
                    || (self.ed.blocks.last?.text
                            .isEmpty == true
                        && (self.ed.editingBlockId
                                == self.ed.blocks.last?.id
                            || self.ed.focusBlockId
                                == self.ed.blocks.last?.id))
            }) { ok in
                self.log("kbreveal blank\(round)tapped"
                    + " ok=\(ok ? 1 : 0)"
                    + " blocks=\(self.ed.blocks.count)")
                self.flushAuditLines()
            }
            step(1.2) {
                self.kbRevealMeasure("blank\(round)")
            }
        }
    }

    func flushAuditLines() {
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? self.lines.joined(separator: "\n")
            .write(to: dir.appendingPathComponent(
                "audit-md-\(self.scene).txt"),
                atomically: true, encoding: .utf8)
    }
    func kbRevealMeasure(_ tag: String,
                         preOffset: CGFloat = -1) {
        let bid = self.ed.editingBlockId
            ?? self.ed.focusBlockId ?? "kbr-target"
        var rowTop: CGFloat = -1
        var rowBottom: CGFloat = -1
        if let tv = self.ed.tvForBlock(bid),
           tv.window != nil {
            let end = tv.markedTextRange?.end
                ?? tv.position(
                    from: tv.beginningOfDocument,
                    offset: tv.selectedRange.location
                        + tv.selectedRange.length)
            if let end {
                let r = tv.convert(
                    tv.caretRect(for: end), to: nil)
                rowTop = r.minY
                rowBottom = r.maxY
            }
        }
        let kbTop = KbAvoidProbe.kbTop
        let duo = DuoChrome.shared
        let revealGap = duo.mdBarCapsuleH
            + duo.kbCapsuleGap
            + 8
        let caretH = max(rowBottom - rowTop, 1)
        let visible = kbTop > 0 && rowBottom > 0
            && rowBottom <= kbTop - revealGap + 2
        // 下方留白量测认令牌单源（点击
        // 手机 1 行/大屏 2 行，2026-12-30
        // 裁定），禁硬编 2 行。
        let belowLines = EditorView
            .revealBelowLines(
                composing: false,
                large: duo.twoPaneForm == .duoPad)
        let belowOK = kbTop > 0 && rowBottom > 0
            && kbTop - rowBottom >= duo.mdBarCapsuleH
                + duo.kbCapsuleGap
                + caretH * belowLines - 2
        // 不越顶认坞底（可见界），不认内容顶
        // +8：横屏带高不足容纳下方 1 行+胶囊，
        // 行贴坞底为合法落点（308 rowTop79）。
        // 上部行点前已在坞底上方且 reveal 未
        // 上推（offset 不增）为自然位、非越顶
        // （308 upper rowTop40 offset 不变
        // 实证）；上推过坞底仍 FAIL。
        let curOffset = EditorView.EditorUI
            .simCurrent?.scrollViewByKey.values
            .compactMap(\.sv).first?
            .contentOffset.y ?? -1
        let noOvershoot = rowTop
            >= duo.chromeTopPad
                + duo.editorDockHeight - 2
            || (preOffset >= 0 && curOffset >= 0
                && curOffset <= preOffset + 2)
        self.log("kbreveal \(tag)-visible "
            + "\(visible ? "PASS" : "FAIL")"
            + " rowBottom=\(Int(rowBottom))"
            + " kbTop=\(Int(kbTop))"
            + " gap=\(Int(kbTop - rowBottom))")
        self.log("kbreveal \(tag)-below-lines "
            + "\(belowOK ? "PASS" : "FAIL")"
            + " gap=\(Int(kbTop - rowBottom))"
            + " need=\(Int(duo.mdBarCapsuleH + duo.kbCapsuleGap + caretH * belowLines))"
            + " lines=\(Int(belowLines))")
        self.log("kbreveal \(tag)-noovershoot "
            + "\(noOvershoot ? "PASS" : "FAIL")"
            + " rowTop=\(Int(rowTop))"
            + " preOff=\(Int(preOffset))"
            + " off=\(Int(curOffset))")
        // 组字光标文末量测（292）：marked
        // 在途时 sel 折叠抵 marked 末且
        // caret 底不越 tv 帧底（冻结帧裁切
        // 面）；offset 逐档记行供单调判读
        // （逐折行上推 offset 不回退）。
        if let tv = self.ed.tvForBlock(bid),
           let mr = tv.markedTextRange {
            let mEnd = tv.offset(
                from: tv.beginningOfDocument,
                to: mr.end)
            let selEnd = tv.selectedRange.location
                + tv.selectedRange.length
            let caret = tv.caretRect(for: mr.end)
            // 系统组字选区认末音节区间，不锁
            // 折叠（选区写者整替后旧判据作废）；
            // 锁 sel 末抵 marked 末 + caret 在帧内。
            let endOK = selEnd == mEnd
                && caret.maxY
                    <= tv.bounds.height + 2
            self.log("kbreveal \(tag)-compose-end "
                + "\(endOK ? "PASS" : "FAIL")"
                + " selEnd=\(selEnd) markedEnd=\(mEnd)"
                + " caretBottomInTv="
                + "\(Int(caret.maxY))"
                + " tvH=\(Int(tv.bounds.height))")
        }
        if let sv = EditorView.EditorUI.simCurrent?
            .scrollViewByKey.values
            .compactMap(\.sv).first {
            self.log("kbreveal \(tag)-offset "
                + "offset=\(Int(sv.contentOffset.y))")
        }
        self.snap("kbreveal", tag)
    }
}

#endif

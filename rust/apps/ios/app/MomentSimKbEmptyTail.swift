// 文末空段独占游程避让景（线 W，自 MomentSimKbAvoid 拆出，SZ216 体量锁）：仅 sim 编入。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS

extension AuditMdRunner {
    // 文末空段独占游程避让景（线 W，2026-12-18
    // 真机日志：含图笔记文末点空白落焦空块、
    // reveal 钳位短缺 127 且其后无 verified）：
    // 种子 = 填充段游程 + MD 标题单块行断游程
    // + 文末空段落独占游程（与真机图卡断游程
    // 后空块独占一游程同构）。workflow idb 真点
    // 填充行升键盘，再真点文末空白落焦空段，
    // 量测空段光标底 vs 键盘顶与段帧在位——
    // 空段无段帧时 segReady 恒假、reveal 永不
    // 执行（本景复现面）。
    func planKbAvoidEmptyTail() {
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
            var blocks: [BlockState] = (0..<30).map {
                self.para("kbe-fill-\($0)",
                    "填充段落第\($0)行，用于把文末压到屏幕下半部。")
            }
            blocks.append(self.para("kbe-mdhead",
                "# 分隔标题"))
            blocks.append(self.para("kbe-empty", ""))
            self.ed.blocks = blocks
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
        }
        stepWait(10, {
            self.ed.tvForBlock("kbe-fill-29")?.window
                != nil
                && (self.ed.tvForBlock("kbe-fill-29")?
                    .delegate as? RunCoordinator)?
                    .segmentFrames["kbe-fill-29"] != nil
        }) { ok in
            guard ok,
                  let tv = self.ed
                      .tvForBlock("kbe-fill-29"),
                  let rc = tv.delegate
                      as? RunCoordinator,
                  let f = rc.segmentFrames["kbe-fill-29"]
            else {
                self.log("kbemptytail target tv=nil FAIL")
                return
            }
            if let sv = EditorView.EditorUI
                .simCurrent?
                .scrollViewByKey["single"]?.sv {
                let w0 = tv.convert(f, to: nil)
                let winH = tv.window?.bounds.height
                    ?? 874
                let dy = w0.maxY - (winH - 99)
                if abs(dy) > 1 {
                    sv.setContentOffset(
                        CGPoint(
                            x: sv.contentOffset.x,
                            y: sv.contentOffset.y + dy),
                        animated: false)
                }
            }
            let win = tv.convert(f, to: nil)
            self.log("kbemptytail target"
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
        stepWait(120, {
            KbAvoidProbe.kbTop > 0
                && (self.ed.editingBlockId
                    == "kbe-fill-29"
                    || self.ed.focusBlockId
                        == "kbe-fill-29")
        }) { ok in
            self.log("kbemptytail tapped"
                + " ok=\(ok ? 1 : 0)"
                + " kbTop=\(Int(KbAvoidProbe.kbTop))"
                + " editing=\(self.ed.editingBlockId ?? "nil")")
        }
        step(1.5) { self.kbEmptyTailMeasure("filltap") }
        step(0.6) {
            // 文末空白坐标：内容底（contentSize
            // 底减底距 40+kbPad）滚定键盘顶上方
            // 20，空段光标底约键盘顶附近、须真
            // 补推约避让带宽才达目标线；空白点取
            // kbTop-16 落 focusHotZone（x 左侧
            // 避居中胶囊钮）。
            guard let ui = EditorView.EditorUI
                    .simCurrent,
                  let sv = ui
                    .scrollViewByKey["single"]?.sv
            else {
                self.log("kbemptytail blank none FAIL")
                return
            }
            // 空段光标底置键盘顶下 6（须真补推
            // 约 47 才达目标线，verified 终局才
            // 有推滚链可记；标题行底约在键盘顶
            // 上 24，空白点取键盘顶上 6 落标题
            // 之下空段区，不误焦标题）：段帧在
            // 位按帧底精确定位；帧缺失（修复前
            // 复现面）滚至 maxY 使光标沉键盘
            // 后、visible 判红。
            let adj = sv.adjustedContentInset
            let maxY = max(-adj.top,
                sv.contentSize.height
                    + adj.bottom - sv.bounds.height)
            var dy: CGFloat = 0
            var docEndY: CGFloat = -1
            if let tv = self.ed.tvForBlock("kbe-empty"),
               let rc = tv.delegate
                   as? RunCoordinator,
               let f = rc.segmentFrames["kbe-empty"] {
                let fb = tv.convert(f, to: nil).maxY
                docEndY = fb
                dy = fb - (KbAvoidProbe.kbTop + 6)
            } else {
                dy = maxY - sv.contentOffset.y
            }
            let target = min(
                max(sv.contentOffset.y + dy, -adj.top),
                maxY)
            sv.setContentOffset(
                CGPoint(x: sv.contentOffset.x,
                        y: target),
                animated: false)
            let docEnd = CGPoint(x: 0, y: docEndY)
            let y = KbAvoidProbe.kbTop - 6
            // 空白点 x 认滚动面实测帧左界内缩
            // （避居中胶囊钮，写死值换宽错位）。
            let svWin = sv.convert(sv.bounds,
                                   to: nil)
            let blankX = svWin.minX
                + sv.safeAreaInsets.left + 40
            self.log("kbemptytail blank"
                + " x=\(Int(blankX))"
                + " y=\(Int(y))"
                + " docEnd=\(Int(docEnd.y))")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        stepWait(120, {
            self.ed.editingBlockId == "kbe-empty"
                || self.ed.focusBlockId == "kbe-empty"
        }) { ok in
            self.log("kbemptytail blanktapped"
                + " ok=\(ok ? 1 : 0)"
                + " editing=\(self.ed.editingBlockId ?? "nil")")
            if !ok {
                self.log("kbemptytail blank-focus"
                    + " FAIL notfocused")
            }
        }
        step(0.4) { self.kbEmptyTailMeasure("empty-s1") }
        step(0.6) { self.kbEmptyTailMeasure("empty-s2") }
        step(1.2) { self.kbEmptyTailMeasure("empty") }
        step(0.6) {
            let bid = self.ed.editingBlockId
                ?? self.ed.focusBlockId ?? ""
            if let b = self.ed.blocks.first(
                where: { $0.id == bid }) {
                self.type("续", into: b)
            }
        }
        step(1.2) { self.kbEmptyTailMeasure("typed") }
    }

    func kbEmptyTailMeasure(_ tag: String) {
        let bid = self.ed.editingBlockId
            ?? self.ed.focusBlockId ?? "kbe-empty"
        var rowTop: CGFloat = -1
        var rowBottom: CGFloat = -1
        var segBottom: CGFloat = -1
        var segFrame = 0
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
            if let rc = tv.delegate
                as? RunCoordinator,
               let f = rc.segmentFrames[bid] {
                segFrame = 1
                segBottom = tv.convert(f, to: nil).maxY
            }
        }
        let kbTop = KbAvoidProbe.kbTop
        var offset: CGFloat = -1
        var maxY: CGFloat = -1
        if let ui = EditorView.EditorUI.simCurrent,
           let sv = ui.scrollViewByKey["single"]?.sv {
            let adj = sv.adjustedContentInset
            maxY = max(-adj.top,
                sv.contentSize.height
                    + adj.bottom - sv.bounds.height)
            offset = sv.contentOffset.y
        }
        self.log("kbemptytail \(tag)-metrics"
            + " bid=\(bid)"
            + " caretTop=\(Int(rowTop))"
            + " caretBottom=\(Int(rowBottom))"
            + " segBottom=\(Int(segBottom))"
            + " segFrame=\(segFrame)"
            + " kbTop=\(Int(kbTop))"
            + " offset=\(Int(offset))"
            + " maxY=\(Int(maxY))")
        if tag == "empty" || tag == "typed" {
            let duo = DuoChrome.shared
            let revealGap = duo.mdBarCapsuleH
                + duo.kbCapsuleGap
                + duo.caretRevealMargin
            let visible = kbTop > 0 && rowBottom > 0
                && rowBottom <= kbTop - revealGap + 2
                && rowTop >= duo.editorTopPad + 8 - 2
            self.log("kbemptytail \(tag)-visible "
                + "\(visible ? "PASS" : "FAIL")"
                + " caretBottom=\(Int(rowBottom))"
                + " kbTop=\(Int(kbTop))"
                + " gap=\(Int(kbTop - rowBottom))")
            // 段帧在位锁（线 W 定因面）：空段
            // 独占游程时段帧/首行中心缺失令
            // segReady 恒假、reveal 永不执行。
            self.log("kbemptytail \(tag)-segframe "
                + "\(segFrame == 1 ? "PASS" : "FAIL")"
                + " bid=\(bid)")
            let atLimit = maxY > 0
                && offset >= maxY - 0.5
            let consist = visible || atLimit
            self.log("kbemptytail \(tag)-clampconsist "
                + "\(consist ? "PASS" : "FAIL")"
                + " offset=\(Int(offset))"
                + " maxY=\(Int(maxY))"
                + " atLimit=\(atLimit ? 1 : 0)")
        }
        self.snap("kbemptytail", tag)
    }
}


#endif

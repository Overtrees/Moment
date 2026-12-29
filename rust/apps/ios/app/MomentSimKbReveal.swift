// 横屏上推真点景（SZ216 拆分自
// MomentSimKbAvoid，290 系统整替扩覆盖）：
// 双栏左右栏点上/中/下部行+下方2行、
// 组字中长/超长逐折行跟随，仅 sim 编入。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS

extension AuditMdRunner {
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
        stepWait(10, {
            (self.ed.tvForBlock("kbr-target")?
                .window?.bounds.width ?? 0)
                > (self.ed.tvForBlock("kbr-target")?
                    .window?.bounds.height ?? 1)
                && self.ed.tvForBlock("kbr-target")?
                    .window != nil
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
            step(0.6) {
                bid = ""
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
                    if win.midY >= spec.lo,
                       win.midY <= spec.hi, sideOK {
                        bid = b.id
                        self.log("kbreveal \(spec.tag)"
                            + " x=\(Int(win.minX + 40))"
                            + " y=\(Int(win.midY))"
                            + " bid=\(b.id)")
                        break
                    }
                }
                if bid.isEmpty {
                    self.log("kbreveal \(spec.tag)-missing FAIL")
                }
                self.flushAuditLines()
            }
            stepWait(120, { !bid.isEmpty
                && (self.ed.editingBlockId == bid
                    || self.ed.focusBlockId == bid)
            }) { ok in
                self.log("kbreveal \(spec.tag)tapped"
                    + " ok=\(ok ? 1 : 0) bid=\(bid)")
                self.flushAuditLines()
            }
            step(1.5) { self.kbRevealMeasure(spec.tag) }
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
                    tv.setMarkedText(
                        marked,
                        selectedRange: NSRange(
                            location: marked.count,
                            length: 0))
                } else {
                    self.log("kbreveal \(tag)-notv FAIL")
                }
            }
            step(1.2) { self.kbRevealMeasure(tag) }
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
    func kbRevealMeasure(_ tag: String) {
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
        let below2 = kbTop > 0 && rowBottom > 0
            && kbTop - rowBottom >= duo.mdBarCapsuleH
                + duo.kbCapsuleGap + caretH * 2 - 2
        let noOvershoot = rowTop
            >= duo.editorTopPad + 8 - 2
        self.log("kbreveal \(tag)-visible "
            + "\(visible ? "PASS" : "FAIL")"
            + " rowBottom=\(Int(rowBottom))"
            + " kbTop=\(Int(kbTop))"
            + " gap=\(Int(kbTop - rowBottom))")
        self.log("kbreveal \(tag)-below2 "
            + "\(below2 ? "PASS" : "FAIL")"
            + " gap=\(Int(kbTop - rowBottom))"
            + " need=\(Int(duo.mdBarCapsuleH + duo.kbCapsuleGap + caretH * 2))")
        self.log("kbreveal \(tag)-noovershoot "
            + "\(noOvershoot ? "PASS" : "FAIL")"
            + " rowTop=\(Int(rowTop))")
        self.snap("kbreveal", tag)
    }
}
}

#endif

// compose-real 真键组字景（2026-12-28
// 用户裁定立项）：只做编辑页落焦 setup
// 与状态快照，组字由 XCUITest 真键点按
// 系统拼音键盘驱动，仅 sim 编入。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS
extension AuditMdRunner {
    /// compose-real 真键组字景（2026-12-28
    /// 用户裁定立项）：本景只做编辑页落焦
    /// setup 与状态快照，组字全程由
    /// XCUITest 真键点按系统拼音键盘驱动
    /// （marked/候选/上屏时序走系统 IME，
    /// 与 setMarkedText 程序化景半等价面
    /// 互补）；app 侧零注入、零选区写。
    /// 快照 0.2s 轮询：marked/sel/textLen/
    /// caretRect/持焦，变化才记行并落盘
    /// audit-md-compose-real.txt，Diag
    /// commit-* 决策行同文件转记，CI
    /// verdict 脚本判读。提交落定（marked
    /// 曾现后清且文本非空）后 1.5s 收口
    /// 记三检查行+flush；420s 超时记
    /// FAIL 收口（环境未达由 verdict 定性
    /// INCONCLUSIVE，不冒充产品红）。
    func planComposeReal() {
        step(0.9) {
            self.ed.wantsInitialFocus = false
            self.ed.blocks = [
                self.para("cr-head", "对照行甲"),
                self.para("cr-target", ""),
                self.para("cr-below", "对照行乙")]
            self.ed.editingBlockId = "cr-target"
            self.ed.focusBlockId = "cr-target"
            self.ed.pendingCaretOffset = 0
        }
        stepWait(10, {
            self.ed.tvForBlock("cr-target")?
                .window != nil
        }) { ok in
            self.log("compose-real ready "
                + "tv=\(ok ? 1 : 0) "
                + "proto="
                + "\(ComposeZeroWriteGate.mode) "
                + "src=sim-compose-real")
            self.ed.tvForBlock("cr-target")?
                .becomeFirstResponder()
            self.composeRealPoll(
                state: ComposeRealState())
        }
    }

    final class ComposeRealState {
        var lastSnap = ""
        var diagSeen = 0
        var markedPeak = 0
        var caretYMin = Double.greatestFiniteMagnitude
        var caretYMax = -Double.greatestFiniteMagnitude
        var sawMarked = false
        var commitAt: Date?
        let start = Date()
    }

    func composeRealWrite() {
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? lines.joined(separator: "\n")
            .write(to: dir.appendingPathComponent(
                "audit-md-compose-real.txt"),
                   atomically: true,
                   encoding: .utf8)
    }

    func composeRealPoll(state: ComposeRealState) {
        let tv = ed.tvForBlock("cr-target")
        var markedLoc = -1
        var markedLen = 0
        if let tv, let mr = tv.markedTextRange {
            markedLoc = tv.offset(
                from: tv.beginningOfDocument,
                to: mr.start)
            markedLen = tv.offset(
                from: mr.start, to: mr.end)
        }
        let sel = tv?.selectedRange
            ?? NSRange(location: -1, length: 0)
        let textLen = tv?.textStorage.length ?? -1
        var caret = CGRect.zero
        if let tv, sel.location >= 0,
           let pos = tv.position(
               from: tv.beginningOfDocument,
               offset: sel.location + sel.length) {
            caret = tv.caretRect(for: pos)
        }
        let fr = (tv?.isFirstResponder ?? false)
            ? 1 : 0
        if markedLen > 0 {
            state.sawMarked = true
            state.markedPeak = max(
                state.markedPeak, markedLen)
            if caret.height > 0 {
                state.caretYMin = min(
                    state.caretYMin,
                    Double(caret.minY))
                state.caretYMax = max(
                    state.caretYMax,
                    Double(caret.minY))
            }
        }
        let snap = "marked=\(markedLoc)+\(markedLen) "
            + "sel=\(sel.location)+\(sel.length) "
            + "textLen=\(textLen) "
            + "caretX=\(Int(caret.minX.rounded())) "
            + "caretY=\(Int(caret.minY.rounded())) "
            + "caretH=\(Int(caret.height.rounded())) "
            + "fr=\(fr)"
        if snap != state.lastSnap {
            state.lastSnap = snap
            log("compose-real snap " + snap)
            composeRealWrite()
        }
        let today = DiagLog.shared.today
        if today.count > state.diagSeen {
            for e in today[state.diagSeen...]
            where e.text.contains("commit-fix")
                || e.text.contains("commit-reassert")
                || e.text.contains("commit-skip")
                || e.text.contains("compose-proto round=")
                || e.text.contains("marked-entry") {
                log("compose-real diag " + e.text)
                composeRealWrite()
            }
            state.diagSeen = today.count
        }
        let committed = state.sawMarked
            && markedLen == 0 && textLen > 0
        if committed, state.commitAt == nil {
            state.commitAt = Date()
        }
        let settled = state.commitAt.map {
            Date().timeIntervalSince($0) > 1.5
        } ?? false
        let timedOut = Date().timeIntervalSince(
            state.start) > 420
        if settled || timedOut {
            let foldSpan = state.caretYMax
                > state.caretYMin
                ? state.caretYMax - state.caretYMin
                : 0
            log("compose-real marked-peak "
                + "\(state.markedPeak >= 60 ? "PASS" : "FAIL") "
                + "peak=\(state.markedPeak)")
            log("compose-real folds "
                + "\(foldSpan >= 40 ? "PASS" : "FAIL") "
                + "span=\(Int(foldSpan.rounded()))")
            let selOK = settled
                && sel.location == textLen
                && sel.length == 0
            log("compose-real commit-sel "
                + "\(selOK ? "PASS" : "FAIL") "
                + "sel=\(sel.location) "
                + "textLen=\(textLen) "
                + "timeout=\(timedOut ? 1 : 0)")
            flush()
            return
        }
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.2) { [weak self] in
            self?.composeRealPoll(state: state)
        }
    }

}
#endif

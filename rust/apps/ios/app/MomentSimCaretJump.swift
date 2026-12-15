// 光标跳首行景（线G，2026-12-15 真机日志
// 08:39 heading2→bold→md enter 首行 quote）：
// 首行引用+文本+标题+加粗真序列断言光标恒
// 停目标段、无面板自动开；预览墨迹命中判
// 据与 mark drift 落焦恢复逐项 PASS。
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
}
#endif

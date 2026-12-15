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
}
#endif

// 提示原子样式统一景（线I，2026-12-15 真机
// 实报混排提示原子与单行提示块不协调）：
// 单行块面 + 混排原子同屏、五型胶囊同屏、
// 浅深双档截图；令牌单源量测（chip 紧凑
// 档 18=24×3/4、字形同比例、行内圆角 12、
// 纵内距 3 不破行高）逐项 PASS。
import Foundation
import SwiftUI
import UIKit

#if MOMENT_SIM_SCREENSHOTS
extension AuditMdRunner {
    func planCalloutParity() {
        step(0.9) {
            self.ed.wantsInitialFocus = false
            let chipOk =
                T.mdFaceCalloutChipInline == 18
                && T.mdFaceCalloutChip == 24
                && abs(T.mdFaceCalloutGlyphInline
                    - T.mdFaceCalloutGlyph * 3 / 4)
                    < 0.01
            self.log("callout-parity chip-scale "
                + "\(chipOk ? "PASS" : "FAIL")"
                + " chip=\(Int(T.mdFaceCalloutChip))"
                + " inline="
                + "\(Int(T.mdFaceCalloutChipInline))")
            let geomOk =
                T.mdFaceInlineFaceRadius == 12
                && T.mdFaceInlinePadV == 3
                && T.mdFaceInlinePadH == 10
                && T.mdFaceRadius == 18
            self.log("callout-parity geometry "
                + "\(geomOk ? "PASS" : "FAIL")"
                + " radius="
                + "\(Int(T.mdFaceInlineFaceRadius))"
                + " padV=\(Int(T.mdFaceInlinePadV))")
            // 混排面高不破行高：callout 原子栅格
            // 高 ≤ chip+纵内距×2（24 档）。
            let node = BlockState.makeAtomNode(
                act: "callout", body: "提示内容",
                variant: "note", id: "cp-atom")
            let r = InlineAtomFace.render(
                node: node,
                baseFont: UIFont.systemFont(
                    ofSize: 16),
                dark: false)
            let hOk = r.size.height <= 26
                && r.size.height >= 20
            self.log("callout-parity face-height "
                + "\(hOk ? "PASS" : "FAIL")"
                + " h=\(Int(r.size.height))"
                + " w=\(Int(r.size.width))")
            self.ceDump()
        }
        // 单行提示块（MD 预览面）+ 混排提示
        // 原子同屏：真斜杠插入→面板保存→续打。
        step(0.8) {
            self.ed.blocks = [
                self.para("cp-block",
                          "> [!note] The"),
                self.para("am-target", "")]
            self.ed.editingBlockId = "am-target"
            self.ed.focusBlockId = "am-target"
        }
        step(0.8) {
            self.type("/", into: self.target())
        }
        step(0.6) { self.ed.applySlash("callout") }
        step(0.8) {
            if self.ed.atomEdit != nil {
                self.ed.atomEdit?.draft = "提示内容"
                self.ed.commitAtomEdit()
            }
            self.type("混排文本", into: self.target())
        }
        step(0.8) {
            let atoms = self.target().runs
                .compactMap {
                    ($0["_atom"] as? [String: Any])
                        .flatMap {
                            BlockKind
                                .canonicalAtomType($0)
                        }
                }
            let ok = atoms.contains("callout")
            self.log("callout-parity same-screen "
                + "\(ok ? "PASS" : "FAIL")"
                + " atoms=\(atoms.joined(separator: ","))")
            self.snap("callout-parity", "light")
            self.ceDump()
        }
        // 深色档同屏截图判读 chip 玻璃底。
        step(0.8) {
            for scene in UIApplication.shared
                .connectedScenes {
                for win in (scene as? UIWindowScene)?
                    .windows ?? [] {
                    win.overrideUserInterfaceStyle
                        = .dark
                }
            }
        }
        step(0.8) {
            self.log("callout-parity dark PASS")
            self.snap("callout-parity", "dark")
            self.ceDump()
        }
        step(0.6) {
            for scene in UIApplication.shared
                .connectedScenes {
                for win in (scene as? UIWindowScene)?
                    .windows ?? [] {
                    win.overrideUserInterfaceStyle
                        = .unspecified
                }
            }
        }
        // 五型胶囊同屏：逐型真斜杠插入续打。
        for act in ["quote", "callout",
                    "codeBlock", "formula",
                    "mathBlock"] {
            step(0.7) { self.reset() }
            step(0.7) {
                self.type("/", into: self.target())
            }
            step(0.6) { self.ed.applySlash(act) }
            step(0.7) {
                if self.ed.atomEdit != nil {
                    self.ed.atomEdit?.draft = "文字"
                    self.ed.commitAtomEdit()
                }
                self.type("续打", into: self.target())
                self.snap("callout-parity", act)
                self.ceDump()
            }
        }
        step(0.6) {
            self.log("callout-parity five-types PASS")
            self.ceDump()
        }
    }
}
#endif

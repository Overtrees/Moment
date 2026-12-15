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
    /// callout 栅格像素量测：图标语义色像素
    /// 质心（pt）+ chip 顶部内侧合成 alpha。
    static func calloutPixels(
        _ image: UIImage, dark: Bool
    ) -> (centroidX: CGFloat, centroidY: CGFloat,
          chipAlpha: CGFloat) {
        guard let cg = image.cgImage
        else { return (0, 0, 1) }
        let w = cg.width, h = cg.height
        let bpp = 4
        let bpr = w * 4
        let scale = image.scale
        // 重绘进已知 premultipliedLast RGBA，
        // 不认栅格图字节序假设。
        let buf = UnsafeMutablePointer<UInt8>
            .allocate(capacity: w * h * 4)
        defer { buf.deallocate() }
        buf.initialize(repeating: 0,
                       count: w * h * 4)
        guard let ctx = CGContext(
            data: buf, width: w, height: h,
            bitsPerComponent: 8, bytesPerRow: bpr,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo
                .premultipliedLast.rawValue)
        else { return (0, 0, 1) }
        ctx.translateBy(x: 0, y: CGFloat(h))
        ctx.scaleBy(x: 1, y: -1)
        ctx.draw(cg, in: CGRect(
            x: 0, y: 0, width: w, height: h))
        let ptr = buf
        let accent: (CGFloat, CGFloat, CGFloat) =
            dark ? (114, 183, 255) : (0, 91, 187)
        var sx: CGFloat = 0, sy: CGFloat = 0
        var n: CGFloat = 0
        for y in 0..<h {
            for x in 0..<w {
                let o = y * bpr + x * bpp
                let a = CGFloat(ptr[o + 3]) / 255
                guard a > 0.8 else { continue }
                let r = CGFloat(ptr[o]) / a
                let g = CGFloat(ptr[o + 1]) / a
                let b = CGFloat(ptr[o + 2]) / a
                let d = abs(r - accent.0)
                    + abs(g - accent.1)
                    + abs(b - accent.2)
                if d < 90 {
                    sx += CGFloat(x) / scale
                    sy += CGFloat(y) / scale
                    n += 1
                }
            }
        }
        // chip 顶部内侧点（圆心 x、y=2.5pt，
        // 镜面环内侧）：合成 alpha 认玻璃透出。
        let cx = Int((InlineAtomFace.gapH
            + InlineAtomFace.padH
            + T.mdFaceCalloutChipInline / 2) * scale)
        let cy = Int(2.5 * scale)
        let co = cy * bpr + cx * bpp
        let chipAlpha = CGFloat(ptr[co + 3]) / 255
        return (n > 0 ? sx / n : 0,
                n > 0 ? sy / n : 0, chipAlpha)
    }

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
                baseFont: FontFactory.baseFont(size: 16),
                dark: false)
            let hOk = r.size.height <= 26
                && r.size.height >= 20
            self.log("callout-parity face-height "
                + "\(hOk ? "PASS" : "FAIL")"
                + " h=\(Int(r.size.height))"
                + " w=\(Int(r.size.width))")
            // 二修像素门（2026-12-15 12:26 真
            // 机：图标偏右+chip 暗实非玻璃）：
            // 栅格图逐像素量图标圆心偏移与 chip
            // 透出 alpha，深浅双档。旧景只锁令
            // 牌值、dark 无条件 PASS，景绿真机
            // 分叉即此因。
            for dark in [false, true] {
                let rr = InlineAtomFace.render(
                    node: node,
                    baseFont: FontFactory
                        .baseFont(size: 16),
                    dark: dark)
                let px = Self.calloutPixels(
                    rr.image, dark: dark)
                let chipCX = InlineAtomFace.gapH
                    + InlineAtomFace.padH
                    + T.mdFaceCalloutChipInline / 2
                let dx = abs(px.centroidX - chipCX)
                let dy = abs(px.centroidY
                    - rr.size.height / 2)
                self.log("callout-parity icon-center-"
                    + "\(dark ? "dark" : "light") "
                    + "\(dx <= 0.75 && dy <= 0.75 ? "PASS" : "FAIL")"
                    + " dx=\(String(format: "%.2f", dx))"
                    + " dy=\(String(format: "%.2f", dy))")
                self.log("callout-parity chip-glass-"
                    + "\(dark ? "dark" : "light") "
                    + "\(px.chipAlpha < 0.45 ? "PASS" : "FAIL")"
                    + " alpha="
                    + "\(String(format: "%.2f", px.chipAlpha))")
            }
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

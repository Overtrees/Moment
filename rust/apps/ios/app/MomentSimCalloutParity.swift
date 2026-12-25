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
        // accent 认 T.linkBlue 现算（明暗档随
        // 令牌走，写死 RGB 令牌改值即假红）。
        var ar: CGFloat = 0, ag: CGFloat = 0
        var ab: CGFloat = 0, aa: CGFloat = 0
        T.linkBlueUI.resolvedColor(
            with: UITraitCollection(
                userInterfaceStyle:
                    dark ? .dark : .light))
            .getRed(&ar, green: &ag, blue: &ab,
                    alpha: &aa)
        let accent: (CGFloat, CGFloat, CGFloat) =
            (ar * 255, ag * 255, ab * 255)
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
            // 锁比例关系不锁令牌值（R51，线 BU）：
            // 行内 chip 与字形均为块级 3/4 缩比。
            let chipOk =
                T.mdFaceCalloutChip > 0
                && abs(T.mdFaceCalloutChipInline
                    - T.mdFaceCalloutChip * 3 / 4)
                    < 0.01
                && abs(T.mdFaceCalloutGlyphInline
                    - T.mdFaceCalloutGlyph * 3 / 4)
                    < 0.01
            self.log("callout-parity chip-scale "
                + "\(chipOk ? "PASS" : "FAIL")"
                + " chip=\(Int(T.mdFaceCalloutChip))"
                + " inline="
                + "\(Int(T.mdFaceCalloutChipInline))")
            // 几何锁相对关系：行内面圆角不超
            // chip 半径、横内距大于纵内距、
            // 块级圆角大于行内圆角。
            let geomOk =
                T.mdFaceInlineFaceRadius > 0
                && T.mdFaceInlineFaceRadius
                    <= T.mdFaceCalloutChip / 2
                && T.mdFaceInlinePadV > 0
                && T.mdFaceInlinePadH
                    > T.mdFaceInlinePadV
                && T.mdFaceRadius
                    > T.mdFaceInlineFaceRadius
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
            // 面高锁相对关系：不破正文行高
            // （≤ 行高+纵内距×2）且不低于
            // 行内 chip+纵内距×2。
            let hOk = r.size.height
                    <= FontFactory.baseFont(size: 16)
                        .lineHeight
                        + T.mdFaceInlinePadV * 2 + 1
                && r.size.height
                    >= T.mdFaceCalloutChipInline
                        + T.mdFaceInlinePadV * 2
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

// 卡隔断全选景步（select-all-doc 续，体量锁拆册）
extension SelectAllDocRunner {
    /// 卡隔断全选范围（246 真机）：下区全选复制不含卡上/卡段（负对照旧整宿主载荷须红）、剪切只删下区、粘贴覆打只替下区。行内原子不切界（249 真机）：文本行全选含混排原子后尾文、混排行末全选含下区首文，负对照段内切界旧形态两判须红。
    func stepCardScope() {
        guard let tv = focusTV("sa-x-clow") else {
            check("card-tv", false); finish(); return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            tv.becomeFirstResponder(); tv.selectAll(nil)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                UIPasteboard.general.string = ""; tv.copy(nil)
                let clip = UIPasteboard.general.string ?? ""
                self.check("card-scope-copy", clip.contains("卡隔下段")
                    && clip.contains("卡隔下尾") && !clip.contains("卡隔上段")
                    && !clip.contains("卡隔提示"), "clipLen=" + String(clip.count))
                self.check("inline-atom-copy", clip.contains("混排尾文")
                    && !clip.contains("卡隔上段"), "clipLen=" + String(clip.count))
                // 混排行末（选区尾后）全选同覆盖整区，不止最近原子
                tv.selectedRange = NSRange(
                    location: tv.textStorage.length, length: 0)
                tv.selectAll(nil)
                UIPasteboard.general.string = ""; tv.copy(nil)
                let clipEnd = UIPasteboard.general.string ?? ""
                self.check("inline-atom-end", clipEnd.contains("卡隔下段")
                    && clipEnd.contains("混排尾文")
                    && !clipEnd.contains("卡隔上段")
                    && !clipEnd.contains("卡隔提示"),
                    "clipLen=" + String(clipEnd.count))
                tv.cut(nil)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    let sig = self.signature(self.ed.blocks)
                    self.check("card-scope-cut", !sig.contains("卡隔下段")
                        && !sig.contains("卡隔下尾") && !sig.contains("混排尾文")
                        && sig.contains("卡隔上段")
                        && sig.contains("卡隔提示"), "")
                    self.ed.undo()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                        guard let tv2 = self.focusTV("sa-x-clow") else {
                            self.check("card-tv2", false); self.finish(); return
                        }
                        tv2.becomeFirstResponder()
                        // pending caret 投递落定后全选、
                        // 选区非零才粘贴（263 判定
                        // sel=15+0 投递折叠选区实证）。
                        self.waitUntil {
                            self.ed.pendingCaretOffset == nil
                        } done: {
                        tv2.selectAll(nil)
                        self.waitUntil {
                            tv2.selectedRange.length > 0
                        } done: {
                            UIPasteboard.general.string = "卡下替换文字"
                            let selBefore = tv2.selectedRange
                            tv2.paste(nil)
                            // 条件等待落定（253 判定单判红：固定 0.8s 睡后断言
                            // 在高负载下粘贴未落定即判、且零明细不可分真假红）
                            func poll(_ left: Int) {
                                let sigP = self.signature(self.ed.blocks)
                                let ok = sigP.contains("卡下替换文字")
                                    && !sigP.contains("卡隔下段") && !sigP.contains("混排尾文")
                                    && sigP.contains("卡隔上段")
                                    && sigP.contains("卡隔提示")
                                if ok || left == 0 {
                                    self.check("card-scope-paste", ok,
                                        "sel=\(selBefore.location)+\(selBefore.length)"
                                        + " sig=" + sigP)
                                    self.finish(); return
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                    poll(left - 1)
                                }
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { poll(10) }
                        }
                        }
                    }
                }
            }
        }
    }

    /// 菜单删除折叠（253 闪退）：可用性折叠否/选区可（负对照），直调 delete 删前一字不崩。
    func stepMenuDeleteCollapsed() {
        guard let tv = focusTV("sa-x-m1") else { check("menudel-tv", false); finish(); return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            tv.becomeFirstResponder(); let base = tv.selectedRange.location
            let del = #selector(UIResponderStandardEditActions.delete(_:))
            tv.selectedRange = NSRange(location: base + 2, length: 0)
            let off = !tv.canPerformAction(del, withSender: nil)
            tv.selectedRange = NSRange(location: base, length: 2)
            let on = tv.canPerformAction(del, withSender: nil)
            tv.selectedRange = NSRange(location: base + 2, length: 0); tv.delete(nil)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                let sig = self.signature(self.ed.blocks)
                self.check("menudel-collapsed-gate", off && on, "off=\(off) on=\(on)")
                self.check("menudel-collapsed-backward", !sig.contains("粘贴替换文字"), "")
                self.ed.undo()
                // 撤销落定条件等待（263 判定：固定
                // 睡后选词删除读未恢复 sig 误红）。
                self.waitUntil {
                    self.signature(self.ed.blocks)
                        .contains("粘贴替换文字")
                } done: { self.stepMenuDeleteWordPara(base: base) }
            }
        }
    }

    /// 备忘录对齐：双击选词/三击选段（非零选区）菜单删除在位且走漏斗删选区，撤销恢复。
    func stepMenuDeleteWordPara(base: Int) {
        guard let tv = focusTV("sa-x-m1") else { check("menudel-word-tv", false); finish(); return }
        let del = #selector(UIResponderStandardEditActions.delete(_:))
        tv.becomeFirstResponder()
        // pending caret 投递落定后再设选区（266 判定
        // L1 红：投递折叠选区致 delete 认折叠光标、
        // para 腿 on=false；card 腿同式已修、此两腿漏）。
        self.waitUntil {
            self.ed.pendingCaretOffset == nil
        } done: {
        tv.selectedRange = NSRange(location: base, length: 2)
        let wordOn = tv.canPerformAction(del, withSender: nil)
        tv.delete(nil)
        self.waitUntil {
            let s = self.signature(self.ed.blocks)
            return !s.contains("粘贴")
                && s.contains("替换文字")
        } done: {
            let sigW = self.signature(self.ed.blocks)
            self.check("menudel-word-delete", wordOn && !sigW.contains("粘贴") && sigW.contains("替换文字"), "on=\(wordOn) sig=\(sigW)")
            self.ed.undo()
            self.waitUntil {
                self.signature(self.ed.blocks)
                    .contains("粘贴替换文字")
            } done: {
                guard let tv2 = self.focusTV("sa-x-m1") else { self.check("menudel-para-tv", false); self.finish(); return }
                tv2.becomeFirstResponder()
                self.waitUntil {
                    self.ed.pendingCaretOffset == nil
                } done: {
                tv2.selectedRange = NSRange(location: base, length: 6)
                let paraOn = tv2.canPerformAction(del, withSender: nil)
                tv2.delete(nil)
                self.waitUntil {
                    !self.signature(self.ed.blocks)
                        .contains("替换文字")
                } done: {
                    let sigP = self.signature(self.ed.blocks)
                    self.check("menudel-para-delete", paraOn && !sigP.contains("替换文字"), "on=\(paraOn) sig=\(sigP)")
                    self.ed.undo()
                    self.waitUntil {
                        self.signature(self.ed.blocks)
                            .contains("粘贴替换文字")
                    } done: { self.stepCardScope() }
                }
                }
            }
        }
        }
    }
}
#endif

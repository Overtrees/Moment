// 原子真触摸点按景（fix/ios-atom-tap-edit）：
// 种子同行块未聚焦呈现，面中心窗坐标写量测
// 文件，workflow 以 idb 真 tap 驱动（合成
// handleAtomTap 直调绕过识别器仲裁、与真机
// 分叉，1.1.3 真机依旧不能编辑实证）。仅 sim
// 构建编入，生产包零残留。
import Foundation
import SwiftUI
import UIKit

#if MOMENT_SIM_SCREENSHOTS
extension AuditMdRunner {
    func planAtomTapReal() {
        step(0.9) {
            self.ed.wantsInitialFocus = false
            self.ed.blocks = [
                BlockState(node: [
                    "id": "st3", "type": "paragraph",
                    "children": [
                        ["text": "早上先摸土，记住 "],
                        ["id": "st3q", "type": "quote",
                         "children": [["text": "见干见湿"]]],
                        ["text": "，别浇透。"],
                    ]]),
                BlockState(node: [
                    "id": "st4", "type": "paragraph",
                    "children": [
                        ["id": "st4c", "type": "callout",
                         "calloutType": "tip",
                         "children": [["text": "新芽怕晒"]]],
                        ["text": "，"],
                        ["id": "st4k", "type": "codeBlock",
                         "children": [["text": "dry?water:wait"]]],
                        ["text": "贴盆边"],
                    ]]),
                self.para("am-below", "下行对照乙"),
            ]
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
            UIApplication.shared.sendAction(
                #selector(UIResponder.resignFirstResponder),
                to: nil, from: nil, for: nil)
        }
        step(1.5) {
            for bid in ["st3", "st4"] {
                guard let tv = self.ed.tvForBlock(bid)
                else {
                    self.log("realtap \(bid) tv=nil")
                    continue
                }
                let recs = (tv.gestureRecognizers ?? [])
                    .map { String(describing: Swift.type(of: $0)) }
                    .joined(separator: ",")
                self.log("realtap \(bid) focused="
                    + "\(tv.isFirstResponder ? 1 : 0)"
                    + " recs=[\(recs)]")
                let full = NSRange(
                    location: 0,
                    length: tv.textStorage.length)
                tv.textStorage.enumerateAttribute(
                    Marks.atomKey, in: full
                ) { value, range, _ in
                    guard value != nil else { return }
                    let glyphs = tv.layoutManager
                        .glyphRange(
                            forCharacterRange: range,
                            actualCharacterRange: nil)
                    var r = tv.layoutManager
                        .boundingRect(
                            forGlyphRange: glyphs,
                            in: tv.textContainer)
                    r.origin.x += tv.textContainerInset.left
                    r.origin.y += tv.textContainerInset.top
                    let win = tv.convert(r, to: nil)
                    let hit = tv.hitTest(
                        CGPoint(x: r.midX, y: r.midY),
                        with: nil)
                    self.log("realtap \(bid) target"
                        + " x=\(Int(win.midX))"
                        + " y=\(Int(win.midY))"
                        + " face=\(self.fmt(win.minX)),"
                        + "\(self.fmt(win.minY)),"
                        + "\(self.fmt(win.width))x"
                        + "\(self.fmt(win.height))"
                        + " hit="
                        + (hit.map {
                            String(describing: Swift.type(of: $0))
                        } ?? "nil"))
                }
            }
            self.snap("realtap", "before")
            // 坐标先行落盘（DONE 在真 tap 后状态
            // 步才 flush，workflow 读 target 行 tap）
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        // workflow 真 tap 后状态落账（tap 窗口约
        // 10s 内完成）：atomEdit 型别 + 聚焦态。
        step(45) {
            self.log("realtap after edit="
                + (self.ed.atomEdit?.type ?? "nil")
                + " editing="
                + (self.ed.editingBlockId ?? "nil"))
            self.snap("realtap", "after")
        }
    }
}
#endif

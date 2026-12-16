// 真斜杠序列景（SZ216 体量拆分自
// MomentSimAuditMd.swift 迁出，纯搬移零行为
// 变更）：slashSeqLog/planSlashSeq，仅 sim
// 编入，不改产品。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS
extension AuditMdRunner {

    // ── 真斜杠序列（fix/slash-insert-atom-mix）──
    // 已有文本段委托链逐字键入「测试文本/」开面板
    // 选标题、续打甲/选引用、乙/选待办、丙：三原子
    // 同行并存、块数不变、无 / 残留。第二轮同序列
    // 以 marked 组字查询（拼音未上屏）选单，判组字
    // 尾不整行接管、查询不落正文。
    func slashSeqLog(_ tag: String) {
        let b = target()
        let atoms = b.runs.compactMap {
            ($0["_atom"] as? [String: Any])
                .flatMap { BlockKind
                    .canonicalAtomType($0) }
        }
        log("slashseq \(tag) type=\(b.type)"
            + " blocks=\(ed.blocks.count)"
            + " atoms=\(atoms.joined(separator: ","))"
            + " slashOpen=\(ed.slashBlockId ?? "nil")"
            + " query=[\(ed.slashQuery)]"
            + " text=[\(b.text)]")
    }
    func planSlashSeq() {
        for marked in [false, true] {
            let tag = marked ? "marked" : "plain"
            step(0.9) { self.reset() }
            step(1.5) {
                let b = self.target()
                _ = self.ed.tvForBlock(b.id)?
                    .becomeFirstResponder()
            }
            step(0.9) {
                let b = self.target()
                self.type("测试文本", into: b)
                self.slashSeqLog("\(tag) seed-text")
            }
            for (act, after) in [("heading1", "甲"),
                                 ("quote", "乙"),
                                 ("todo", "丙")] {
                step(0.9) {
                    let b = self.target()
                    if b.text.isEmpty {
                        self.type("测试文本", into: b)
                    }
                    self.type("/", into: b)
                    if marked,
                       let tv = self.ed.tvForBlock(b.id) {
                        tv.setMarkedText(
                            "biaoti",
                            selectedRange: NSRange(
                                location: 6, length: 0))
                    }
                    self.slashSeqLog(
                        "\(tag) before-\(act)")
                    self.ed.applySlash(act)
                    self.slashSeqLog(
                        "\(tag) after-\(act)")
                }
                step(0.9) {
                    let b = self.target()
                    self.type(after, into: b)
                    self.slashSeqLog(
                        "\(tag) typed-\(after)")
                }
            }
            step(0.9) {
                let b = self.target()
                self.measure("slashseq \(tag) final", b)
                self.snap("slashseq-\(tag)", "final")
            }
        }
        // 胶囊首插间距三态：上行预览胶囊 + 空段
        // 首插 callout（编辑态）→ 提交预览 → 二次
        // 进入，逐态量 seg/faceLayer 顶距账。
        step(0.9) {
            self.ed.blocks = [
                self.para("am-anchor",
                          "> [!NOTE] 上行预览胶囊"),
                self.para("am-target", ""),
                self.para("am-below", "下行对照乙"),
            ]
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = "am-target"
        }
        step(0.9) {
            let b = self.target()
            self.type("/", into: b)
            self.ed.applySlash("callout")
        }
        step(0.9) {
            let b = self.target()
            self.measure("capsule first-insert", b)
            self.snap("capsule", "first")
        }
        step(0.9) {
            let b = self.target()
            self.ed.commitMdEdit(b)
            self.measure("capsule preview", b)
            self.snap("capsule", "preview")
        }
        step(0.9) {
            let b = self.target()
            self.ed.beginMdEdit(b)
            self.measure("capsule reedit", b)
            self.snap("capsule", "reedit")
        }
        // 种子同行原子逐型点按进子编辑（demo_
        // studio st3/st4 同形载入节点）：面中心
        // 合成点按 handleAtomTap，逐原子断言
        // atomEdit 开启型别（真触摸归真机）。
        step(0.9) {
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
            self.ed.focusBlockId = "st3"
        }
        step(1.2) {
            for bid in ["st3", "st4"] {
                guard let tv = self.ed.tvForBlock(bid)
                else {
                    self.log("seedtap \(bid) tv=nil")
                    continue
                }
                var rects: [CGRect] = []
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
                    rects.append(r)
                }
                for r in rects {
                    let g = SimTapGesture()
                    g.pt = CGPoint(x: r.midX, y: r.midY)
                    tv.perform(
                        Selector(("handleAtomTap:")),
                        with: g)
                    self.log("seedtap \(bid)"
                        + " face=\(self.fmt(r.minX)),"
                        + "\(self.fmt(r.minY)),"
                        + "\(self.fmt(r.width))x"
                        + "\(self.fmt(r.height))"
                        + " edit="
                        + (self.ed.atomEdit?.type ?? "nil"))
                    self.ed.atomEdit = nil
                }
            }
            self.snap("seedtap", "final")
        }
        // 回车第二行光标/抖动量测：普通文本回车
        // 后空段 caretRect 顶/高、首字落入段帧
        // 位移（帧差）。
        step(0.9) { self.reset() }
        step(0.9) {
            let b = self.target()
            _ = self.ed.tvForBlock(b.id)?
                .becomeFirstResponder()
            self.type("第一行文本", into: b)
            self.type("\n", into: b)
        }
        step(0.9) {
            let fid = self.ed.focusBlockId ?? "nil"
            if let tv = self.ed.tvForBlock(fid),
               let pos = tv.selectedTextRange?.start {
                let r = tv.caretRect(for: pos)
                self.log("caret enter focus=\(fid)"
                    + " caretY=\(self.fmt(r.minY))"
                    + " caretH=\(self.fmt(r.height))"
                    + " tvH=\(self.fmt(tv.bounds.height))")
            } else {
                self.log("caret enter tv=nil focus=\(fid)")
            }
            self.snap("caret", "enter")
        }
        step(0.9) {
            if let b = self.ed.blocks.first(
                where: { $0.id == self.ed.focusBlockId }) {
                self.type("第", into: b)
            }
        }
        step(0.9) {
            let fid = self.ed.focusBlockId ?? "nil"
            if let tv = self.ed.tvForBlock(fid),
               let pos = tv.selectedTextRange?.start {
                let r = tv.caretRect(for: pos)
                self.log("caret typed focus=\(fid)"
                    + " caretY=\(self.fmt(r.minY))"
                    + " caretH=\(self.fmt(r.height))"
                    + " tvH=\(self.fmt(tv.bounds.height))")
            }
            self.snap("caret", "typed")
        }
    }
}

#endif

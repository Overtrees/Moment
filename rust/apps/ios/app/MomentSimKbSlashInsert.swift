// 斜杠插图避让景（SZ216 体量拆分自
// MomentSimKbAvoid.swift 迁出，纯搬移零
// 行为变更）：kb-slash-insert 景与量测，
// 仅 sim 编入，不改产品。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS

extension AuditMdRunner {
    /// 斜杠插图避让景（fix_web_slash_insert_
    /// reveal 双端核同病）：空段斜杠插入图片
    /// 占位卡（卡高增高把尾随光标段推出键盘
    /// 带）→ 落焦避让+落点复检须把光标行拉
    /// 回 kbTop-41 之上；续打复量。真点升键
    /// 盘、真斜杠链（type "/" + applySlash）。
    func planKbSlashInsert() {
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
            var blocks: [BlockState] = (0..<13).map {
                self.para("kbs-fill-\($0)",
                    "填充段落第\($0)行，用于把目标空段压到屏幕下半部。")
            }
            blocks.append(self.para("kbs-target", ""))
            blocks += (0..<10).map {
                self.para("kbs-tail-\($0)",
                    "下方长尾段落第\($0)行，模拟大图占位的可滚域。")
            }
            self.ed.blocks = blocks
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
        }
        stepWait(10, {
            self.ed.tvForBlock("kbs-target")?.window
                != nil
                && (self.ed.tvForBlock("kbs-target")?
                    .delegate as? RunCoordinator)?
                    .segmentFrames["kbs-target"] != nil
        }) { ok in
            guard ok,
                  let tv = self.ed
                      .tvForBlock("kbs-target"),
                  let rc = tv.delegate
                      as? RunCoordinator,
                  let f = rc.segmentFrames["kbs-target"]
            else {
                self.log("kbslashinsert target tv=nil FAIL")
                return
            }
            if let sv = EditorView.EditorUI
                .simCurrent?
                .scrollViewByKey["single"]?.sv {
                let w0 = tv.convert(f, to: nil)
                let dy = w0.maxY - 775
                if abs(dy) > 1 {
                    sv.setContentOffset(
                        CGPoint(
                            x: sv.contentOffset.x,
                            y: sv.contentOffset.y + dy),
                        animated: false)
                }
            }
            let win = tv.convert(f, to: nil)
            self.log("kbslashinsert target"
                + " x=\(Int(win.minX + 40))"
                + " y=\(Int(win.midY))"
                + " rowBottom=\(Int(win.maxY))"
                + " kbTop=\(Int(KbAvoidProbe.kbTop))")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        // 首点未落目标（滚动恢复晚于坐标发布、
        // 点落空白聚焦首段）：重滚定目标行并
        // 重发坐标供 workflow 二点（首跑实证
        // tapped ok=0、editing=kbs-fill-0）。
        stepWait(25, {
            KbAvoidProbe.kbTop > 0
                && (self.ed.editingBlockId
                    == "kbs-target"
                    || self.ed.focusBlockId
                        == "kbs-target")
        }) { ok in
            self.log("kbslashinsert tapped1 ok=\(ok ? 1 : 0)"
                + " kbTop=\(Int(KbAvoidProbe.kbTop))"
                + " editing=\(self.ed.editingBlockId ?? "nil")")
            if !ok,
               let tv = self.ed
                   .tvForBlock("kbs-target"),
               let rc = tv.delegate
                   as? RunCoordinator,
               let f = rc.segmentFrames["kbs-target"] {
                if let sv = EditorView.EditorUI
                    .simCurrent?
                    .scrollViewByKey["single"]?.sv {
                    let w0 = tv.convert(f, to: nil)
                    let dy = w0.maxY - 500
                    if abs(dy) > 1 {
                        sv.setContentOffset(
                            CGPoint(
                                x: sv.contentOffset.x,
                                y: sv.contentOffset.y + dy),
                            animated: false)
                    }
                }
                let win = tv.convert(f, to: nil)
                self.log("kbslashinsert target2"
                    + " x=\(Int(win.minX + 40))"
                    + " y=\(Int(win.midY))"
                    + " rowBottom=\(Int(win.maxY))")
            }
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        stepWait(60, {
            KbAvoidProbe.kbTop > 0
                && (self.ed.editingBlockId
                    == "kbs-target"
                    || self.ed.focusBlockId
                        == "kbs-target")
        }) { ok in
            self.log("kbslashinsert tapped ok=\(ok ? 1 : 0)"
                + " kbTop=\(Int(KbAvoidProbe.kbTop))"
                + " editing=\(self.ed.editingBlockId ?? "nil")")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        step(0.9) {
            if let b = self.ed.blocks.first(
                where: { $0.id == "kbs-target" }) {
                self.type("/", into: b)
                self.ed.applySlash("image")
            }
            // 插入落定断言：图片块在位且焦点落
            // 尾随段（防点未落目标时量错段假绿）。
            let imgIdx = self.ed.blocks.firstIndex(
                where: { $0.type == "image" })
            let fid = self.ed.focusBlockId
            let applied = imgIdx != nil && fid != nil
                && self.ed.blocks.firstIndex(
                    where: { $0.id == fid })
                    == (imgIdx ?? -2) + 1
            self.log("kbslashinsert insert-applied "
                + "\(applied ? "PASS" : "FAIL")"
                + " imgIdx=\(imgIdx.map(String.init) ?? "nil")"
                + " focus=\(fid ?? "nil")")
        }
        step(1.5) { self.kbSlashInsertMeasure("insert") }
        step(0.6) {
            if let b = self.ed.blocks.first(
                where: { $0.id == self.ed.focusBlockId }) {
                self.type("续打", into: b)
            }
        }
        step(1.2) { self.kbSlashInsertMeasure("typed") }
    }

    func kbSlashInsertMeasure(_ tag: String) {
        let bid = self.ed.editingBlockId
            ?? self.ed.focusBlockId ?? "kbs-target"
        var rowBottom: CGFloat = -1
        if let tv = self.ed.tvForBlock(bid),
           tv.window != nil,
           let pos = tv.position(
               from: tv.beginningOfDocument,
               offset: tv.selectedRange.location
                   + tv.selectedRange.length) {
            let r = tv.convert(
                tv.caretRect(for: pos), to: nil)
            rowBottom = r.maxY
        }
        let kbTop = KbAvoidProbe.kbTop
        let visible = kbTop > 0 && rowBottom > 0
            && rowBottom <= kbTop - 41 + 2
        self.log("kbslashinsert \(tag)-visible "
            + "\(visible ? "PASS" : "FAIL")"
            + " rowBottom=\(Int(rowBottom))"
            + " kbTop=\(Int(kbTop))"
            + " gap=\(Int(kbTop - rowBottom))"
            + " focus=\(bid)")
        self.snap("kbslashinsert", tag)
    }
}

#endif

// 键盘避让真点景族（SZ216 体量拆分自
// MomentSimCaretEnter.swift 迁出，纯搬移零
// 行为变更）：kb-avoid/kb-avoid-tail 两景与
// 量测，仅 sim 编入，不改产品。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS

// 键盘避让景（线A fix_ios_kb_caret_visibili-
// ty）：种子 = 上方填充段把目标行压到下半屏
// + 下方长尾（复刻真机最下行下跟大图的可滚
// 域形态）。workflow idb 真点目标行升键盘，
// 量测光标行底 vs 键盘顶（胶囊余量内）与不
// 过滚（行顶不钻页眉），再真打字回车续行复
// 量。键盘顶认通知帧（与产品 kbTopWinY 同
// 源），不构造假绿。
enum KbAvoidProbe {
    static var kbTop: CGFloat = 0
    static var token: NSObjectProtocol?
}

extension AuditMdRunner {
    func planKbAvoid() {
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
                self.para("kba-fill-\($0)",
                    "填充段落第\($0)行，用于把目标行压到屏幕下半部。")
            }
            blocks.append(self.para("kba-target",
                "最下行目标文字点我编辑"))
            blocks += (0..<10).map {
                self.para("kba-tail-\($0)",
                    "下方长尾段落第\($0)行，模拟大图占位的可滚域。")
            }
            self.ed.blocks = blocks
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
        }
        stepWait(10, {
            self.ed.tvForBlock("kba-target")?.window
                != nil
                && (self.ed.tvForBlock("kba-target")?
                    .delegate as? RunCoordinator)?
                    .segmentFrames["kba-target"] != nil
        }) { ok in
            guard ok,
                  let tv = self.ed
                      .tvForBlock("kba-target"),
                  let rc = tv.delegate
                      as? RunCoordinator,
                  let f = rc.segmentFrames["kba-target"]
            else {
                self.log("kbavoid target tv=nil FAIL")
                return
            }
            // 目标行滚定下半部再发坐标：开页滚动
            // 恢复可能晚于段帧就绪落位，先滚定后
            // 发布防坐标与真点时刻错位（景假红）。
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
            self.log("kbavoid target"
                + " x=\(Int(win.minX + 40))"
                + " y=\(Int(win.midY))"
                + " rowBottom=\(Int(win.maxY))"
                + " kbTop=\(Int(KbAvoidProbe.kbTop))")
            // 先落盘供 workflow 读坐标真点。
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        // workflow idb 真点窗口：等键盘升起+落焦。
        stepWait(80, {
            KbAvoidProbe.kbTop > 0
                && (self.ed.editingBlockId
                    == "kba-target"
                    || self.ed.focusBlockId
                        == "kba-target")
        }) { ok in
            self.log("kbavoid tapped ok=\(ok ? 1 : 0)"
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
        step(1.5) { self.kbAvoidMeasure("tap") }
        step(0.6) {
            if let b = self.ed.blocks.first(
                where: { $0.id == "kba-target" }) {
                self.type("\n续行打字", into: b)
            }
        }
        step(1.2) { self.kbAvoidMeasure("typing") }
    }

    func kbAvoidMeasure(_ tag: String) {
        let bid = self.ed.editingBlockId
            ?? self.ed.focusBlockId ?? "kba-target"
        var rowTop: CGFloat = -1
        var rowBottom: CGFloat = -1
        if let tv = self.ed.tvForBlock(bid),
           tv.window != nil,
           let pos = tv.position(
               from: tv.beginningOfDocument,
               offset: tv.selectedRange.location
                   + tv.selectedRange.length) {
            let r = tv.convert(
                tv.caretRect(for: pos), to: nil)
            rowTop = r.minY
            rowBottom = r.maxY
        }
        let kbTop = KbAvoidProbe.kbTop
        // 胶囊高约 32-42（随大屏档）+ 间距 1 +
        // 余量 8：行底须在 kbTop-49 之上（容差
        // 取胶囊下限档），且行顶不钻页眉占位
        // （editorTopPad 约 155）之下界 120。
        let visible = kbTop > 0 && rowBottom > 0
            && rowBottom <= kbTop - 41 + 2
        let noOvershoot = rowTop >= 120
        self.log("kbavoid \(tag)-visible "
            + "\(visible ? "PASS" : "FAIL")"
            + " rowBottom=\(Int(rowBottom))"
            + " kbTop=\(Int(kbTop))"
            + " gap=\(Int(kbTop - rowBottom))")
        self.log("kbavoid \(tag)-noovershoot "
            + "\(noOvershoot ? "PASS" : "FAIL")"
            + " rowTop=\(Int(rowTop))")
        self.snap("kbavoid", tag)
    }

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
                  let pos = tv.position(
                      from: tv.beginningOfDocument,
                      offset: 0)
            else {
                self.log("kbslashinsert target tv=nil FAIL")
                return
            }
            // 坐标认 caretRect 真实渲染行（空段段
            // 帧与渲染面差约两行高，首跑实证）。
            let cr = tv.caretRect(for: pos)
            if let sv = EditorView.EditorUI
                .simCurrent?
                .scrollViewByKey["single"]?.sv {
                let w0 = tv.convert(cr, to: nil)
                let dy = w0.maxY - 775
                if abs(dy) > 1 {
                    sv.setContentOffset(
                        CGPoint(
                            x: sv.contentOffset.x,
                            y: sv.contentOffset.y + dy),
                        animated: false)
                }
            }
            let win = tv.convert(cr, to: nil)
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
               let pos = tv.position(
                   from: tv.beginningOfDocument,
                   offset: 0) {
                // 坐标认 caretRect 真实渲染行（段帧
                // 对空段与渲染面差约两行高，二点
                // 实证点落 fill-11）。
                let cr = tv.caretRect(for: pos)
                if let sv = EditorView.EditorUI
                    .simCurrent?
                    .scrollViewByKey["single"]?.sv {
                    let w0 = tv.convert(cr, to: nil)
                    let dy = w0.maxY - 500
                    if abs(dy) > 1 {
                        sv.setContentOffset(
                            CGPoint(
                                x: sv.contentOffset.x,
                                y: sv.contentOffset.y + dy),
                            animated: false)
                    }
                }
                let win = tv.convert(cr, to: nil)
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

    /// 尾行避让景（fix_ios_kb_avoid_tail，
    /// 2026-12-16 真机：大图卡+尾行组合点尾行
    /// 上推不足、光标行被键盘切掉约七成）：
    /// 高内容在前、目标行恒为末行（下方无长尾
    /// 段落、只有热区+底距），真点尾行→回车
    /// 新建块→续打→真点中间行→手动滚走后打字
    /// （caret 路恒跟随）→斜杠面板开合，逐面
    /// 量光标行底与键盘顶间距并记滚动面钳制账
    /// （contentH/boundsH/adjB/offset/maxY/
    /// kbPad/kbHeight）供定因对账。
    func planKbAvoidTail() {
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
            var blocks: [BlockState] = (0..<11).map {
                self.para("kbt-fill-\($0)",
                    "高内容占位段落第\($0)行，模拟大图卡在前的纵向占位高度。")
            }
            blocks.append(self.para("kbt-target",
                "尾行目标来咯来咯"))
            self.ed.blocks = blocks
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
        }
        stepWait(10, {
            self.ed.tvForBlock("kbt-target")?.window
                != nil
                && (self.ed.tvForBlock("kbt-target")?
                    .delegate as? RunCoordinator)?
                    .segmentFrames["kbt-target"] != nil
        }) { ok in
            guard ok,
                  let tv = self.ed
                      .tvForBlock("kbt-target"),
                  let rc = tv.delegate
                      as? RunCoordinator,
                  let f = rc.segmentFrames["kbt-target"]
            else {
                self.log("kbavoidtail target tv=nil FAIL")
                return
            }
            // 尾行滚入屏内下半部再发点按坐标（真
            // 用户点尾行前尾行必在屏内；屏外坐标
            // idb 点不到、景假红）。
            if let sv = EditorView.EditorUI
                .simCurrent?
                .scrollViewByKey["single"]?.sv {
                let w0 = tv.convert(f, to: nil)
                let dy = w0.maxY - 640
                if dy > 0 {
                    sv.setContentOffset(
                        CGPoint(
                            x: sv.contentOffset.x,
                            y: sv.contentOffset.y + dy),
                        animated: false)
                }
            }
            let win = tv.convert(f, to: nil)
            self.log("kbavoidtail target"
                + " x=\(Int(win.minX + 40))"
                + " y=\(Int(win.midY))"
                + " rowBottom=\(Int(win.maxY))")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        stepWait(40, {
            KbAvoidProbe.kbTop > 0
                && (self.ed.editingBlockId
                    == "kbt-target"
                    || self.ed.focusBlockId
                        == "kbt-target")
        }) { ok in
            self.log("kbavoidtail tapped ok=\(ok ? 1 : 0)"
                + " kbTop=\(Int(KbAvoidProbe.kbTop))"
                + " editing=\(self.ed.editingBlockId ?? "nil")")
        }
        step(1.5) { self.kbAvoidTailMeasure("tap") }
        step(0.6) {
            if let b = self.ed.blocks.first(
                where: { $0.id == "kbt-target" }) {
                self.type("\n", into: b)
            }
        }
        step(1.2) { self.kbAvoidTailMeasure("enter") }
        step(0.6) {
            let bid = self.ed.editingBlockId
                ?? self.ed.focusBlockId ?? ""
            if let b = self.ed.blocks.first(
                where: { $0.id == bid }) {
                self.type("续行", into: b)
            }
        }
        step(1.2) { self.kbAvoidTailMeasure("typing") }
        step(0.6) {
            // 中间行真点坐标：自尾向前找键盘上方
            // 可见的填充行，写盘供 workflow 第二点。
            let kbTop = KbAvoidProbe.kbTop
            var picked: (String, CGRect)?
            for i in stride(from: 10, through: 0,
                            by: -1) {
                let id = "kbt-fill-\(i)"
                guard let tv = self.ed.tvForBlock(id),
                      tv.window != nil,
                      let rc = tv.delegate
                          as? RunCoordinator,
                      let f = rc.segmentFrames[id]
                else { continue }
                let win = tv.convert(f, to: nil)
                if win.midY > 180,
                   win.midY < kbTop - 80 {
                    picked = (id, win)
                    break
                }
            }
            guard let (midId, win) = picked else {
                self.log("kbavoidtail mid none FAIL")
                return
            }
            KbAvoidTailMid.id = midId
            self.log("kbavoidtail mid"
                + " id=\(midId)"
                + " x=\(Int(win.minX + 40))"
                + " y=\(Int(win.midY))")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        stepWait(80, {
            self.ed.editingBlockId == KbAvoidTailMid.id
                || self.ed.focusBlockId
                    == KbAvoidTailMid.id
        }) { ok in
            self.log("kbavoidtail midtapped"
                + " ok=\(ok ? 1 : 0)"
                + " editing=\(self.ed.editingBlockId ?? "nil")")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        step(1.5) { self.kbAvoidTailMeasure("mid") }
        step(0.6) {
            // 手动滚走：程序化上滚 120（探针记账
            // 为手动滚动），随后打字走 caret 路须
            // 恒跟随补推（守卫只挡键盘路抢回）。
            if let sv = EditorView.EditorUI
                .simCurrent?
                .scrollViewByKey["single"]?.sv {
                sv.setContentOffset(
                    CGPoint(x: sv.contentOffset.x,
                            y: max(0,
                                sv.contentOffset.y
                                    - 120)),
                    animated: false)
            }
        }
        step(0.8) {
            let bid = self.ed.editingBlockId
                ?? self.ed.focusBlockId ?? ""
            if let b = self.ed.blocks.first(
                where: { $0.id == bid }) {
                self.type("x", into: b)
            }
        }
        step(1.2) { self.kbAvoidTailMeasure("guard") }
        step(0.6) {
            // 尾部空白点按建行（场景二）：先把末
            // 块滚到键盘上方留出热区带，再发末块
            // 下方热区坐标供 workflow 第三点，点
            // 按经 focusBelowMd 新建一行。
            KbAvoidTailMid.blockCount =
                self.ed.blocks.count
            guard let last = self.ed.blocks.last,
                  let tv = self.ed.tvForBlock(last.id),
                  tv.window != nil,
                  let rc = tv.delegate
                      as? RunCoordinator,
                  let f = rc.segmentFrames[last.id]
            else {
                self.log("kbavoidtail blank none FAIL")
                return
            }
            if let sv = EditorView.EditorUI
                .simCurrent?
                .scrollViewByKey["single"]?.sv {
                // 末块滚到键盘顶缘上方约 46 处：新
                // 建行落点在目标线之下，reveal 必须
                // 真补推才达标（滚太高新行天然可
                // 见、景测不到场景二）。
                let w0 = tv.convert(f, to: nil)
                let dy = w0.maxY - 500
                if dy > 0 {
                    sv.setContentOffset(
                        CGPoint(
                            x: sv.contentOffset.x,
                            y: sv.contentOffset.y + dy),
                        animated: false)
                }
            }
            let win = tv.convert(f, to: nil)
            let y = min(win.maxY + 36,
                        KbAvoidProbe.kbTop - 24)
            self.log("kbavoidtail blank"
                + " x=\(Int(win.minX + 40))"
                + " y=\(Int(y))")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        stepWait(40, {
            self.ed.blocks.count
                > KbAvoidTailMid.blockCount
                && (self.ed.editingBlockId
                    == self.ed.blocks.last?.id
                    || self.ed.focusBlockId
                        == self.ed.blocks.last?.id)
        }) { ok in
            self.log("kbavoidtail blanktapped"
                + " ok=\(ok ? 1 : 0)"
                + " editing=\(self.ed.editingBlockId ?? "nil")")
            if !ok {
                self.log("kbavoidtail blank-create"
                    + " FAIL notcreated")
            }
        }
        step(1.5) { self.kbAvoidTailMeasure("blank") }
        step(0.6) {
            let bid = self.ed.editingBlockId
                ?? self.ed.focusBlockId ?? ""
            if let b = self.ed.blocks.first(
                where: { $0.id == bid }) {
                self.type("/", into: b)
            }
        }
        stepWait(10, {
            self.ed.slashBlockId != nil
        }) { ok in
            self.log("kbavoidtail panelopen"
                + " ok=\(ok ? 1 : 0)")
        }
        step(1.2) { self.kbAvoidTailMeasure("panel") }
    }

    func kbAvoidTailMeasure(_ tag: String) {
        let bid = self.ed.editingBlockId
            ?? self.ed.focusBlockId ?? "kbt-target"
        var rowTop: CGFloat = -1
        var rowBottom: CGFloat = -1
        if let tv = self.ed.tvForBlock(bid),
           tv.window != nil,
           let pos = tv.position(
               from: tv.beginningOfDocument,
               offset: tv.selectedRange.location
                   + tv.selectedRange.length) {
            let r = tv.convert(
                tv.caretRect(for: pos), to: nil)
            rowTop = r.minY
            rowBottom = r.maxY
        }
        let kbTop = KbAvoidProbe.kbTop
        let gap = kbTop - rowBottom
        let visible = kbTop > 0 && rowBottom > 0
            && gap >= 39 && rowTop >= 120
        self.log("kbavoidtail \(tag)-visible "
            + "\(visible ? "PASS" : "FAIL")"
            + " rowTop=\(Int(rowTop))"
            + " rowBottom=\(Int(rowBottom))"
            + " kbTop=\(Int(kbTop))"
            + " gap=\(Int(gap))")
        if let ui = EditorView.EditorUI.simCurrent,
           let sv = ui.scrollViewByKey["single"]?.sv {
            let adj = sv.adjustedContentInset
            let maxY = max(
                -adj.top,
                sv.contentSize.height
                    + adj.bottom
                    - sv.bounds.height)
            let mContentH = Int(sv.contentSize.height)
            let mBoundsH = Int(sv.bounds.height)
            let mAdjB = Int(adj.bottom)
            let mOffset = Int(sv.contentOffset.y)
            let mMaxY = Int(maxY)
            let mKbPad = Int(ui.kbPad)
            let mKbH = Int(ui.kbHeight)
            let mKbTop = Int(ui.kbTopWinY)
            self.log("kbavoidtail \(tag)-metrics"
                + " contentH=\(mContentH)"
                + " boundsH=\(mBoundsH)"
                + " adjB=\(mAdjB)"
                + " offset=\(mOffset)"
                + " maxY=\(mMaxY)"
                + " kbPad=\(mKbPad)"
                + " kbHeight=\(mKbH)"
                + " kbTopUI=\(mKbTop)")
        }
        self.snap("kbavoidtail", tag)
    }
}

enum KbAvoidTailMid {
    static var id = ""
    static var blockCount = 0
}

extension AuditMdRunner {
    /// 卡片-only 空白建行景（线 G，2026-12-17
    /// 真机：正文只有卡片时点下方空白新建行不
    /// 自动上推，reveal 终局 caretBottom=524
    /// kbTop=478 clamped=0 却未达 target=437）：
    /// 种子 = 四张 callout 卡（游程内有面段、
    /// 标题带+面内距几何），真点末卡升键盘 →
    /// 真点末卡下方空白（focusHotZone →
    /// focusBelowMd 新建空段并入同游程）→
    /// 多拍采样光标矩形/段帧/偏移钳制账，断言
    /// 终局 caretBottom≤kbTop-41 且钳制判定与
    /// 实际落点一致（未达标时须真抵可滚上限，
    /// 有余量未推即不一致）、落定后偏移不回缩
    /// 把光标拉回键盘下。
    func planKbCardBlank() {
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
            // 八卡使光标贴可滚上限（真机钳制面：
            // 首 reveal clampShort=87，余量过大
            // 的景测不到钳位收敛路径）。
            self.ed.blocks = (0..<8).map { i in
                BlockState(node: [
                    "id": "kbc-card-\(i)",
                    "type": "callout",
                    "calloutType": "info",
                    "children": [[
                        "text": "卡片第\(i)张正文，"
                            + "带面段落占位高度，"
                            + "模拟只有卡片的笔记正文区，"
                            + "下方空白点按新建一行。",
                    ]],
                ])
            }
            self.ed.editingBlockId = nil
            self.ed.focusBlockId = nil
        }
        stepWait(10, {
            self.ed.tvForBlock("kbc-card-7")?.window
                != nil
                && (self.ed.tvForBlock("kbc-card-7")?
                    .delegate as? RunCoordinator)?
                    .segmentFrames["kbc-card-7"] != nil
        }) { ok in
            guard ok,
                  let tv = self.ed
                      .tvForBlock("kbc-card-7"),
                  let rc = tv.delegate
                      as? RunCoordinator,
                  let f = rc.segmentFrames["kbc-card-7"]
            else {
                self.log("kbcardblank target tv=nil FAIL")
                return
            }
            // 末卡滚定下半部再发点按坐标（真点前
            // 末卡必在屏内）。
            if let sv = EditorView.EditorUI
                .simCurrent?
                .scrollViewByKey["single"]?.sv {
                let w0 = tv.convert(f, to: nil)
                let dy = w0.maxY - 640
                if dy > 0 {
                    sv.setContentOffset(
                        CGPoint(
                            x: sv.contentOffset.x,
                            y: sv.contentOffset.y + dy),
                        animated: false)
                }
            }
            let win = tv.convert(f, to: nil)
            self.log("kbcardblank card"
                + " x=\(Int(win.minX + 60))"
                + " y=\(Int(win.midY))"
                + " rowBottom=\(Int(win.maxY))")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        stepWait(40, {
            KbAvoidProbe.kbTop > 0
                && (self.ed.editingBlockId
                    == "kbc-card-7"
                    || self.ed.focusBlockId
                        == "kbc-card-7")
        }) { ok in
            self.log("kbcardblank cardtapped"
                + " ok=\(ok ? 1 : 0)"
                + " kbTop=\(Int(KbAvoidProbe.kbTop))"
                + " editing=\(self.ed.editingBlockId ?? "nil")")
        }
        step(1.5) { self.kbCardBlankMeasure("cardtap") }
        step(0.6) {
            // 末卡下方空白坐标：末段窗底 + 30 落
            // focusHotZone（上界钳键盘顶上方，
            // 点按必达热区不落键盘面）。
            KbCardBlankState.blockCount =
                self.ed.blocks.count
            guard let tv = self.ed
                      .tvForBlock("kbc-card-7"),
                  tv.window != nil,
                  let rc = tv.delegate
                      as? RunCoordinator,
                  let f = rc.segmentFrames["kbc-card-7"]
            else {
                self.log("kbcardblank blank none FAIL")
                return
            }
            // 末段底滚定键盘顶上方 44：面底约
            // +12、游程视图底约 +14，空白点取
            // kbTop-16 必落 focusHotZone（x 取左
            // 侧避居中胶囊钮）；新建行光标底约
            // kbTop、须真补推约 41 才达目标线
            // （滚太高新行天然可见、景测不到）。
            if let sv = EditorView.EditorUI
                .simCurrent?
                .scrollViewByKey["single"]?.sv {
                let w0 = tv.convert(f, to: nil)
                let dy = w0.maxY
                    - (KbAvoidProbe.kbTop - 44)
                if abs(dy) > 1 {
                    sv.setContentOffset(
                        CGPoint(
                            x: sv.contentOffset.x,
                            y: sv.contentOffset.y + dy),
                        animated: false)
                }
            }
            let win = tv.convert(f, to: nil)
            let y = KbAvoidProbe.kbTop - 16
            self.log("kbcardblank blank"
                + " x=\(Int(win.minX + 60))"
                + " y=\(Int(y))"
                + " cardBottom=\(Int(win.maxY))")
            let dir = FileManager.default.urls(
                for: .documentDirectory,
                in: .userDomainMask)[0]
            try? self.lines.joined(separator: "\n")
                .write(to: dir.appendingPathComponent(
                    "audit-md-\(self.scene).txt"),
                    atomically: true, encoding: .utf8)
        }
        stepWait(40, {
            self.ed.blocks.count
                > KbCardBlankState.blockCount
                && (self.ed.editingBlockId
                    == self.ed.blocks.last?.id
                    || self.ed.focusBlockId
                        == self.ed.blocks.last?.id)
        }) { ok in
            self.log("kbcardblank blanktapped"
                + " ok=\(ok ? 1 : 0)"
                + " editing=\(self.ed.editingBlockId ?? "nil")")
            if !ok {
                self.log("kbcardblank blank-create"
                    + " FAIL notcreated")
            }
        }
        step(0.4) { self.kbCardBlankMeasure("blank-s1") }
        step(0.6) { self.kbCardBlankMeasure("blank-s2") }
        step(1.0) { self.kbCardBlankMeasure("blank") }
        step(0.6) {
            // 续打一字后复量：首字落入空段钳制
            // 解除、行高恢复，跟随须仍达标（空段
            // 几何与有字几何双面同锁）。
            let bid = self.ed.editingBlockId
                ?? self.ed.focusBlockId ?? ""
            if let b = self.ed.blocks.first(
                where: { $0.id == bid }) {
                self.type("续", into: b)
            }
        }
        step(1.2) { self.kbCardBlankMeasure("typed") }
    }

    func kbCardBlankMeasure(_ tag: String) {
        let bid = self.ed.editingBlockId
            ?? self.ed.focusBlockId ?? "kbc-card-7"
        var rowTop: CGFloat = -1
        var rowBottom: CGFloat = -1
        var caretH: CGFloat = -1
        var segBottom: CGFloat = -1
        if let tv = self.ed.tvForBlock(bid),
           tv.window != nil,
           let pos = tv.position(
               from: tv.beginningOfDocument,
               offset: tv.selectedRange.location
                   + tv.selectedRange.length) {
            let r = tv.convert(
                tv.caretRect(for: pos), to: nil)
            rowTop = r.minY
            rowBottom = r.maxY
            caretH = r.height
            if let rc = tv.delegate
                as? RunCoordinator,
               let f = rc.segmentFrames[bid] {
                segBottom = tv.convert(f, to: nil).maxY
            }
        }
        let kbTop = KbAvoidProbe.kbTop
        var offset: CGFloat = -1
        var maxY: CGFloat = -1
        var contentH: CGFloat = -1
        if let ui = EditorView.EditorUI.simCurrent,
           let sv = ui.scrollViewByKey["single"]?.sv {
            let adj = sv.adjustedContentInset
            maxY = max(-adj.top,
                sv.contentSize.height
                    + adj.bottom - sv.bounds.height)
            offset = sv.contentOffset.y
            contentH = sv.contentSize.height
        }
        self.log("kbcardblank \(tag)-metrics"
            + " bid=\(bid)"
            + " caretTop=\(Int(rowTop))"
            + " caretBottom=\(Int(rowBottom))"
            + " caretH=\(Int(caretH))"
            + " segBottom=\(Int(segBottom))"
            + " kbTop=\(Int(kbTop))"
            + " offset=\(Int(offset))"
            + " maxY=\(Int(maxY))"
            + " contentH=\(Int(contentH))")
        if tag == "blank-s1" {
            KbCardBlankState.s1Offset = offset
            KbCardBlankState.s1Bottom = rowBottom
        }
        if tag == "blank" || tag == "typed" {
            let visible = kbTop > 0 && rowBottom > 0
                && rowBottom <= kbTop - 41 + 2
                && rowTop >= 120
            self.log("kbcardblank \(tag)-visible "
                + "\(visible ? "PASS" : "FAIL")"
                + " caretBottom=\(Int(rowBottom))"
                + " kbTop=\(Int(kbTop))"
                + " gap=\(Int(kbTop - rowBottom))")
            // 钳制一致性：未达标时须真抵可滚上限
            // （offset==maxY）；有余量未推即产品
            // clamped 判定与实际落点脱钩。
            let atLimit = maxY > 0
                && offset >= maxY - 0.5
            let consist = visible || atLimit
            self.log("kbcardblank \(tag)-clampconsist "
                + "\(consist ? "PASS" : "FAIL")"
                + " offset=\(Int(offset))"
                + " maxY=\(Int(maxY))"
                + " atLimit=\(atLimit ? 1 : 0)")
            // 量测同源：光标底须落在目标段帧底
            // 邻域（线 G 定因面：文末空段基线回
            // 落卡片末行时 caretBottom 低于段帧
            // 底约一空行高，reveal 按低估矩形推
            // 滚假收敛）。段帧与基线同源后
            // caretBottom ≈ segBottom+5。
            let caretseg = segBottom > 0
                && rowBottom >= segBottom - 2
                && rowTop <= segBottom + 2
            self.log("kbcardblank \(tag)-caretseg "
                + "\(caretseg ? "PASS" : "FAIL")"
                + " caretBottom=\(Int(rowBottom))"
                + " segBottom=\(Int(segBottom))")
        }
        if tag == "blank" {
            // 落定稳定：终局偏移不回缩（回缩超
            // 2pt 且光标随之沉回目标线下即落定
            // 后被拉回，线 G 嫌疑面）。
            let stable = offset
                >= KbCardBlankState.s1Offset - 2
                || rowBottom <= kbTop - 39
            self.log("kbcardblank blank-stable "
                + "\(stable ? "PASS" : "FAIL")"
                + " s1Offset=\(Int(KbCardBlankState.s1Offset))"
                + " offset=\(Int(offset))")
        }
        self.snap("kbcardblank", tag)
    }
}

enum KbCardBlankState {
    static var blockCount = 0
    static var s1Offset: CGFloat = -1
    static var s1Bottom: CGFloat = -1
}

#endif

// 线X C1 景（linex-c1）：项4 面板焦点恢复 +
// 项7 属性代次。真触摸 idb tap（坐标实帧派生）
// 开原子面板→点草稿框断言面板框持焦→保存断
// 言主 tv isFirstResponder 且 selectedRange
// ==原子后；取消变体断言落点==开启前快照；
// 链接取消变体断言斜杠面板在位且 tv 持焦；
// 项7 活存储字体直写（文本不变）断言段帧同
// 拍更新，负对照纯颜色 repaint 量测计数不变。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS

extension AuditMdRunner {
    func xc1Flush() {
        let dir = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask)[0]
        try? lines.joined(separator: "\n")
            .write(to: dir.appendingPathComponent(
                "audit-md-\(scene).txt"),
                atomically: true, encoding: .utf8)
    }
    func xc1AtomPoint(_ tv: UITextView)
        -> CGPoint? {
        var pt: CGPoint? = nil
        let full = NSRange(
            location: 0,
            length: tv.textStorage.length)
        tv.textStorage.enumerateAttribute(
            Marks.atomKey, in: full
        ) { value, range, stop in
            guard value != nil,
                  let p0 = tv.position(
                    from: tv.beginningOfDocument,
                    offset: range.location),
                  let p1 = tv.position(
                    from: tv.beginningOfDocument,
                    offset: range.location
                        + range.length),
                  let tr = tv.textRange(
                    from: p0, to: p1)
            else { return }
            let rects = tv.selectionRects(for: tr)
            if let r = rects.first(where: {
                $0.rect.width > 1
            }) {
                pt = tv.convert(
                    CGPoint(x: r.rect.midX,
                            y: r.rect.midY), to: nil)
                stop.pointee = true
            }
        }
        return pt
    }
    /// 目标块活 TV：注册表优先，缺席时窗内游走
    /// 认 runMap 含目标段的 TV（link-cancel 后
    /// handoff 重建使注册表短暂失配、产品焦已
    /// 恢复而景读 fr=0，CI 50141657847 实证）。
    func xc1TV() -> UITextView? {
        func walk(_ v: UIView) -> UITextView? {
            if let tv = v as? UITextView,
               tv.isFirstResponder,
               let rc = tv.delegate
                   as? RunCoordinator,
               rc.runMap.segment(
                   forBlockId: "xc1-target") != nil {
                return tv
            }
            for sub in v.subviews {
                if let r = walk(sub) { return r }
            }
            return nil
        }
        let winScene = UIApplication.shared
            .connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first
        if let w = winScene?.windows.first,
           let fr = walk(w) {
            return fr
        }
        return self.ed.tvForBlock("xc1-target")
    }
    func xc1CaretChar(_ tv: UITextView) -> Int {
        guard let rc = tv.delegate as? RunCoordinator,
              let loc = rc.runMap.locate(
                tv.selectedRange.location),
              loc.block.id == "xc1-target"
        else { return -1 }
        return EditorModel.charOffset(
            text: loc.block.text, utf16: loc.local)
    }
    func planLineXC1() {
        step(0.9) {
            self.ed.wantsInitialFocus = false
            self.ed.blocks = [
                self.para("xc1-fill-0",
                    "填充段落，把目标行放进可视域。"),
                BlockState(node: [
                    "id": "xc1-target",
                    "type": "paragraph",
                    "children": [
                        ["text": "前文甲乙"],
                        ["id": "xc1q",
                         "type": "quote",
                         "children": [
                            ["text": "引文"]]],
                        ["text": "后文续打丙丁"],
                    ]]),
                self.para("xc1-tail",
                    "下方长尾段落。"),
            ]
            self.ed.editingBlockId = nil
            // 先落焦目标段使 reveal/键盘滚动
            // 落定再发布原子坐标：未落焦 tap
            // 先触发滚动、原子移位 105pt 落空
            // （308 y287→392 实证）。
            self.ed.focusBlockId = "xc1-target"
            self.ed.focusCaretEnd = false
        }
        // 坐标帧稳 8 拍（2s）再发布：入场
        // reveal/键盘滚动中坐标陈旧、真 tap
        // 落空区（308 y287 vs 实位392 实证）。
        var stablePt: CGPoint? = nil
        var stableTicks = 0
        stepWait(12, {
            guard let tv = self.ed
                .tvForBlock("xc1-target"),
                  let rc = tv.delegate
                    as? RunCoordinator,
                  rc.segmentFrames["xc1-target"]
                    != nil, tv.window != nil,
                  tv.isFirstResponder,
                  let pt = self.xc1AtomPoint(tv)
            else { return false }
            if let sp = stablePt,
               abs(sp.x - pt.x) <= 1,
               abs(sp.y - pt.y) <= 1 {
                stableTicks += 1
            } else {
                stablePt = pt
                stableTicks = 0
            }
            return stableTicks >= 8
        }) { ok in
            guard ok,
                  let tv = self.ed
                    .tvForBlock("xc1-target"),
                  let pt = self.xc1AtomPoint(tv)
            else {
                self.log("linexc1 seed FAIL")
                self.xc1Flush()
                return
            }
            self.log("linexc1 atom x=\(Int(pt.x))"
                + " y=\(Int(pt.y))")
            self.xc1Flush()
        }
        // workflow 真点原子开面板。idb 依赖等待窗
        // 120s 锚派发延迟上界（线 S，108s 实证）。
        stepWait(120, { self.ed.atomEdit != nil && (self.ed.atomPanelFrame?.width ?? 0) > 0 }) { ok in
            guard ok, let pf = self.ed.atomPanelFrame
            else {
                self.log("linexc1 panel-open FAIL")
                self.xc1Flush()
                return
            }
            self.log("linexc1 draft"
                + " x=\(Int(pf.midX))"
                + " y=\(Int(pf.minY + 90))")
            self.xc1Flush()
        }
        // workflow 点草稿框：断言面板框持焦。
        stepWait(120, {
            guard let tv = self.ed
                .tvForBlock("xc1-target")
            else { return false }
            return !tv.isFirstResponder
                && self.ed.atomEdit != nil
                && Self.xc1PanelHoldsFocus(tv)
        }) { ok in
            let pass = ok
            let dtv = self.ed.tvForBlock("xc1-target")
            self.log("linexc1 draft-focus"
                + " \(pass ? "PASS" : "FAIL")"
                + " atomEdit=\(self.ed.atomEdit != nil ? 1 : 0)"
                + " panelFrame=\(self.ed.atomPanelFrame != nil ? 1 : 0)"
                + " saveFrame=\(self.ed.atomPanelSaveFrame != nil ? 1 : 0)"
                + " tvFR=\(dtv?.isFirstResponder == true ? 1 : 0)"
                + " panelFocus=\(dtv.map { Self.xc1PanelHoldsFocus($0) } == true ? 1 : 0)")
            // 保存钮认逐钮实测帧（线 S）：行帧内
            // 偏移假设钮宽间距，布局变更即落空；
            // 帧缺失显式 FAIL 不静默发坐标。
            if let sf = self.ed.atomPanelSaveFrame,
               sf.width > 0 {
                self.log("linexc1 save"
                    + " x=\(Int(sf.midX))"
                    + " y=\(Int(sf.midY))")
            } else {
                self.log("linexc1 save FAIL"
                    + " frame-missing")
            }
            self.xc1Flush()
        }
        // workflow 点保存：断言 tv 持焦且落点原子后。
        stepWait(120, {
            self.ed.atomEdit == nil
                && (self.xc1TV()?
                    .isFirstResponder ?? false)
        }) { ok in
            guard let tv = self.xc1TV()
            else {
                self.log("linexc1 save-focus FAIL")
                self.xc1Flush()
                return
            }
            let caret = self.xc1CaretChar(tv)
            // 前文甲乙(4)+原子(1)=5。
            let pass = ok && caret == 5
            let locId = (tv.delegate as? RunCoordinator)?
                .runMap.locate(
                    tv.selectedRange.location)?
                .block.id ?? "nil"
            self.log("linexc1 save-focus"
                + " \(pass ? "PASS" : "FAIL")"
                + " caret=\(caret) want=5"
                + " fr=\(tv.isFirstResponder ? 1 : 0)"
                + " sel=\(tv.selectedRange.location)"
                + " loc=\(locId)"
                + " edit=\(self.ed.editingBlockId ?? "nil")")
            // 取消变体预置：落点先移至 2。
            self.ed.pendingCaretOffset = 2
            self.ed.pendingSelectionLength = 0
            self.ed.focusBlockId = "xc1-target"
            self.ed.presentRun(
                anchorId: "xc1-target",
                reason: "linexc1-preset")
            self.xc1Flush()
        }
        step(1.2) {
            guard let tv = self.ed
                .tvForBlock("xc1-target"),
                  let pt = self.xc1AtomPoint(tv)
            else {
                self.log("linexc1 atom2 FAIL")
                self.xc1Flush()
                return
            }
            self.log("linexc1 atom2 x=\(Int(pt.x))"
                + " y=\(Int(pt.y))")
            self.xc1Flush()
        }
        stepWait(120, { self.ed.atomEdit != nil && (self.ed.atomPanelCancelFrame?.width ?? 0) > 0 }) { ok in
            let snap = self.ed.prePanelCaret
            self.log("linexc1 snapshot"
                + " at=\(snap?.offset ?? -1)"
                + "+\(snap?.selLen ?? -1)"
                + " open=\(ok ? 1 : 0)")
            if let cf = self.ed.atomPanelCancelFrame,
               cf.width > 0 {
                self.log("linexc1 cancel"
                    + " x=\(Int(cf.midX))"
                    + " y=\(Int(cf.midY))")
            } else {
                self.log("linexc1 cancel FAIL"
                    + " frame-missing")
            }
            self.xc1Flush()
        }
        stepWait(120, {
            self.ed.atomEdit == nil
                && (self.xc1TV()?
                    .isFirstResponder ?? false)
        }) { ok in
            guard let tv = self.xc1TV()
            else {
                self.log("linexc1 cancel-restore FAIL")
                self.xc1Flush()
                return
            }
            let caret = self.xc1CaretChar(tv)
            let want = self.lines.last(where: {
                $0.hasPrefix("linexc1 snapshot")
            }).flatMap {
                Int($0.split(separator: "=")
                    .dropFirst().first?
                    .split(separator: "+").first ?? "")
            } ?? -1
            let pass = ok && caret == want && want >= 0
            self.log("linexc1 cancel-restore"
                + " \(pass ? "PASS" : "FAIL")"
                + " caret=\(caret) want=\(want)")
            self.xc1Flush()
        }
        // 链接取消变体：斜杠 link 开表单→取消。
        step(1.0) {
            self.type("/", into: self.target())
        }
        step(0.8) { self.ed.applySlash("link") }
        stepWait(120, {
            self.ed.linkFormBlockId != nil
                && (self.ed.atomPanelCancelFrame?
                    .width ?? 0) > 0
        }) { ok in
            self.log("linexc1 link-open"
                + " \(ok ? "PASS" : "FAIL")")
            if let cf = self.ed.atomPanelCancelFrame,
               cf.width > 0 {
                self.log("linexc1 linkcancel"
                    + " x=\(Int(cf.midX))"
                    + " y=\(Int(cf.midY))")
            } else {
                self.log("linexc1 linkcancel FAIL"
                    + " frame-missing")
            }
            self.xc1Flush()
        }
        stepWait(120, {
            self.ed.linkFormBlockId == nil
                && (self.xc1TV()?
                    .isFirstResponder ?? false)
        }) { ok in
            guard let tv = self.xc1TV()
            else {
                self.log("linexc1 link-cancel FAIL")
                self.xc1Flush()
                return
            }
            let pass = ok
                && self.ed.slashBlockId != nil
                && tv.isFirstResponder
            self.log("linexc1 link-cancel"
                + " \(pass ? "PASS" : "FAIL")"
                + " slash=\(self.ed.slashBlockId ?? "nil")"
                + " fr=\(tv.isFirstResponder ? 1 : 0)")
            self.xc1Flush()
        }
        // 项7：字体直写同拍更新 + 颜色负对照。
        step(1.0) {
            // 活宿主认 xc1TV（持焦窗内游走），
            // 注册表 tv 可能陈旧未入窗、其
            // coordinator tvRef 已迁新宿主致
            // handleLayout 量错面（308 gen 增
            // meas 不增实证）。
            guard let tv = self.xc1TV(),
                  let rc = tv.delegate
                    as? RunCoordinator,
                  let seg = rc.runMap.segment(
                    forBlockId: "xc1-target")
            else {
                self.log("linexc1 attrgen FAIL")
                self.xc1Flush()
                return
            }
            if tv.markedTextRange != nil { tv.unmarkText() }
            let h0 = rc.segmentFrames["xc1-target"]?
                .height ?? 0
            let m0 = rc.layoutMeasureCount
            let g0 = rc.attrGen
            tv.textStorage.beginEditing()
            tv.textStorage.addAttribute(
                .font,
                value: FontFactory.baseFont(size: 30),
                range: seg.range)
            tv.textStorage.endEditing()
            rc.handleLayout()
            let h1 = rc.segmentFrames["xc1-target"]?
                .height ?? 0
            let pass = rc.attrGen > g0
                && rc.layoutMeasureCount > m0
                && h1 > h0 + 2
            self.log("linexc1 attrgen"
                + " \(pass ? "PASS" : "FAIL")"
                + " gen=\(g0)->\(rc.attrGen)"
                + " meas=\(m0)->\(rc.layoutMeasureCount)"
                + " h=\(Int(h0))->\(Int(h1))"
                + " marked=\(tv.markedTextRange != nil ? 1 : 0)"
                + " bounds=\(Int(tv.bounds.width))x\(Int(tv.bounds.height))"
                + " win=\(tv.window != nil ? 1 : 0)"
                + " fr=\(tv.isFirstResponder ? 1 : 0)"
                + " tvRefSame=\(rc.tvRef === tv ? 1 : 0)")
            let m1 = rc.layoutMeasureCount
            let g1 = rc.attrGen
            tv.textStorage.beginEditing()
            tv.textStorage.addAttribute(
                .foregroundColor,
                value: UIColor.red,
                range: seg.range)
            tv.textStorage.endEditing()
            rc.handleLayout()
            let neg = rc.attrGen == g1
                && rc.layoutMeasureCount == m1
            self.log("linexc1 attrgen-color-neg"
                + " \(neg ? "PASS" : "FAIL")"
                + " gen=\(rc.attrGen)"
                + " meas=\(rc.layoutMeasureCount)")
            self.snap("linex-c1", "attrgen")
            self.xc1Flush()
        }
    }
    static func xc1PanelHoldsFocus(
        _ mainTv: UITextView) -> Bool {
        var found = false
        func walk(_ v: UIView) {
            if v !== mainTv, v.isFirstResponder {
                found = true
            }
            v.subviews.forEach(walk)
        }
        if let win = mainTv.window { walk(win) }
        return found
    }
}
#endif

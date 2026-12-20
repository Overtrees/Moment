// 光标锚审计景（线X）：forge 行列映射/空项
// 退出意图/意图代次防误清/caret 几何高与
// 字号升档同比（线 BM），仅 sim 编入。
// SZ216 体量拆分（2026-12-20）：自
// MomentSimCaretEnter.swift 迁出（辞焦补刷
// 五行为撑破 1000 行上限），景步序与断言
// 不变；字号升档辞焦补刷抽单点 helper。
import Foundation
import SwiftUI
import UIKit
#if MOMENT_SIM_SCREENSHOTS
extension AuditMdRunner {
    /// 线X 光标锚审计景：forge 行列映射/空项退出
    /// 意图/意图代次防误清/caret 几何高，逐项 PASS。
    func planCaretAnchor() {
        step(0.9) {
            self.ed.wantsInitialFocus = false
            let h = self.para("ca-head", "# abc")
            self.ed.blocks = [h,
                self.para("ca-plain", "plain line")]
            self.ed.slashTokenStart = 3
            self.ed.forgeMd("quote", on: h)
            let ok1 = h.text == "> abc"
                && self.ed.pendingCaretOffset == 3
            self.log("caret-anchor forge-col "
                + "\(ok1 ? "PASS" : "FAIL") text=\(h.text) "
                + "pending=\(self.ed.pendingCaretOffset ?? -1)")
            let c = self.para("ca-code", "```\nabc\n```")
            self.ed.blocks = [c]
            self.ed.slashTokenStart = 5
            self.ed.forgeMd("codeBlock", on: c)
            let ok2 = self.ed.pendingCaretOffset == 5
            self.log("caret-anchor forge-fence "
                + "\(ok2 ? "PASS" : "FAIL") "
                + "pending=\(self.ed.pendingCaretOffset ?? -1)")
            let item = BlockState(node: [
                "id": "ca-i1", "type": "list-item",
                "children": [["text": ""]]])
            let item2 = BlockState(node: [
                "id": "ca-i2", "type": "list-item",
                "children": [["text": "two"]]])
            let list = BlockState(node: [
                "id": "ca-list", "type": "bulleted-list",
                "children": []])
            list.itemStates = [item, item2]
            self.ed.blocks = [list]
            self.ed.pendingSelectionLength = 3
            self.ed.exitListItem(list: list, item: item)
            let ok3 = self.ed.pendingCaretOffset == 0
                && self.ed.pendingSelectionLength == 0
                && self.ed.focusBlockId != "ca-list"
            self.log("caret-anchor exit-list "
                + "\(ok3 ? "PASS" : "FAIL") "
                + "focus=\(self.ed.focusBlockId ?? "nil")")
            self.ed.pendingCaretOffset = 5
            let gen = self.ed.caretIntentGen
            self.ed.pendingCaretOffset = 2
            self.ed.clearCaretIntent(ifGen: gen)
            let ok4 = self.ed.pendingCaretOffset == 2
            self.log("caret-anchor intent-gen "
                + "\(ok4 ? "PASS" : "FAIL") "
                + "pending=\(self.ed.pendingCaretOffset ?? -1)")
            self.ed.blocks = [
                self.para("ca-geo", "geometry line")]
            self.ed.editingBlockId = "ca-geo"
            self.ed.focusBlockId = "ca-geo"
            self.ed.pendingCaretOffset = 8
        }
        // 字号升档量测跨步共享（plan 级注册序：
        // 本步与下一 stepWait 同批入队、flush 之
        // 前；嵌套 append 会落 flush 后永不记行）。
        var m1H: CGFloat = -1
        var m1Fs: CGFloat = -1
        stepWait(10, {
            self.ed.tvForBlock("ca-geo")?.window != nil
        }) { ok in
            // 光标高随字号（线 BM 改判）：判据锁行
            // 为——高/字号比落行高比带内，且字号档
            // 升档后高随字号同比增长（不锁 26 定值）。
            let m1 = self.measureCaretGeo(ok: ok)
            m1H = m1.h
            m1Fs = m1.fs
            let ratio1 = m1.fs > 0 ? m1.h / m1.fs : -1
            let pass1 = ratio1 >= 1.45
                && ratio1 <= 1.8
            self.log("caret-anchor caret-height "
                + "\(pass1 ? "PASS" : "FAIL") "
                + "h=\(Int(m1.h.rounded())) "
                + "fs=\(Int(m1.fs.rounded())) "
                + "ratio=\(self.fmt(ratio1))")
            FontHub.shared.setTextSizeOverride(
                .extraExtraExtraLarge)
            self.resignCaretGeoForFontRefresh()
        }
        stepWait(10, {
            m1Fs > 0
                && self.measureCaretFs() > m1Fs * 1.2
        }) { scaled in
            let m2 = self.measureCaretGeo(ok: true)
            let hr = m1H > 0 ? m2.h / m1H : -1
            let fr = m1Fs > 0
                ? m2.fs / m1Fs : -1
            let pass2 = scaled && fr > 1.2
                && abs(hr - fr) <= fr * 0.2
            self.log("caret-anchor caret-fontscale "
                + "\(pass2 ? "PASS" : "FAIL") "
                + "h=\(Int(m1H.rounded()))->"
                + "\(Int(m2.h.rounded())) "
                + "fs=\(Int(m1Fs.rounded()))->"
                + "\(Int(m2.fs.rounded()))")
            FontHub.shared.setTextSizeOverride(nil)
            self.snap("ca", "caret-anchor")
            self.ceDump()
        }
    }

    /// ca-geo 段光标高+存储字号量测。
    func measureCaretGeo(
        ok: Bool) -> (h: CGFloat, fs: CGFloat) {
        guard ok,
              let tv = ed.tvForBlock("ca-geo"),
              let pos = tv.position(
                  from: tv.beginningOfDocument,
                  offset: 8)
        else { return (-1, -1) }
        let fs = (tv.textStorage.attribute(
            .font, at: 8,
            effectiveRange: nil) as? UIFont)?
            .pointSize ?? -1
        return (tv.caretRect(for: pos).height, fs)
    }

    /// ca-geo 段存储字号（字体档切换落定判据）。
    func measureCaretFs() -> CGFloat {
        guard let tv = ed.tvForBlock("ca-geo"),
              tv.textStorage.length > 8
        else { return -1 }
        return (tv.textStorage.attribute(
            .font, at: 8,
            effectiveRange: nil) as? UIFont)?
            .pointSize ?? -1
    }
    /// 字号升档后辞焦触发字体补刷：持焦面
    /// epoch 重建走失焦补刷（RunView 门：持焦
    /// 仅记 pendingFontRefresh），辞焦触发整串
    /// 重建后量测新档。
    func resignCaretGeoForFontRefresh() {
        ed.tvForBlock("ca-geo")?
            .resignFirstResponder()
    }
}

#endif

import Foundation
import SwiftUI
import UIKit

// SZ216 拆分：EditorTextView 点按处理（纯搬移
// 零行为变更；触摸真值存储属性留主文件）。
extension EditorTextView {
    @objc func handleTap(
        _ g: UITapGestureRecognizer) {
        // 连击守卫：同处第二击起不干预，选词/选
        // 段认系统；异处连点仍落光标（2026-12-25
        // 快速连点跟随不稳，守卫认落点距离）。
        let point = g.location(in: self)
        let tap = g as? EditorTapRecognizer
        let hold = tap.map { ProcessInfo.processInfo
            .systemUptime - $0.downAt } ?? 0
        if hold >= DragLift.pressDuration {
            // 长按松手观测拍：选区已由系统建立
            // （sel-write 跃迁行对账），本拍只记
            // census 判影子双实例/瞬时帧，零干预。
            let c = tapCensus()
            let nearOff = closestPosition(to: point)
                .map { offset(from: beginningOfDocument,
                              to: $0) } ?? -1
            DiagLog.shared.log(.info, "EDIT gesture=longpress verdict=longpress-release caret=\(selectedRange.location) selLen=\(selectedRange.length) x=\(Int(point.x)) y=\(Int(point.y)) msHold=\(Int(hold * 1000)) accessory=\(c.accessory) sysTaps=\(c.sysTaps) frCls=\(c.fr) src=editor-text")
            DiagLog.shared.log(.info, "EDIT gesture=longpress verdict=system-select caret=\(selectedRange.location) selLen=\(selectedRange.length) nearOff=\(nearOff) x=\(Int(point.x)) y=\(Int(point.y)) msHold=\(Int(hold * 1000)) src=editor-text")
            return
        }
        if let tap { lastTouchTapCount = tap.downTapCount
            lastTouchDownAt = tap.downAt }
        defer { lastTapPoint = point }
        if markedTextRange != nil {
            DiagLog.shared.log(.trace,
                "EDIT gesture=tap verdict=composing"
                + " src=editor-text")
            return
        }
        if lastTouchTapCount >= 2,
           let prev = lastTapPoint,
           hypot(point.x - prev.x,
                 point.y - prev.y) <= 44 {
            DiagLog.shared.log(.info,
                "EDIT gesture=multi-tap streak="
                + "\(lastTouchTapCount) selLen="
                + "\(selectedRange.length) "
                + "src=editor-text")
            return
        }
        if selectedRange.length > 0,
           isFirstResponder,
           let p0 = position(
               from: beginningOfDocument,
               offset: selectedRange.location),
           let p1 = position(
               from: beginningOfDocument,
               offset: selectedRange.location
                   + selectedRange.length),
           let tr = textRange(from: p0, to: p1),
           selectionRects(for: tr).contains(
               where: { !$0.rect.isNull
                   && $0.rect.width > 0
                   && $0.rect.contains(point) }) {
            DiagLog.shared.log(.info,
                "EDIT gesture=tap verdict=sel-menu"
                + " selLen=\(selectedRange.length)"
                + " x=\(Int(point.x))"
                + " y=\(Int(point.y))"
                + " src=editor-text")
            return
        }
        let pos = closestPosition(to: point)
        let caretOff = pos.map {
            offset(from: beginningOfDocument, to: $0)
        } ?? -1
        if handleAtomTap(g, caretOff: caretOff) {
            let c = tapCensus()
            DiagLog.shared.log(.info, "EDIT gesture=tap verdict=atom-observe caret=\(caretOff) accessory=\(c.accessory) sysTaps=\(c.sysTaps) frCls=\(c.fr) src=editor-text")
            return
        }
        // 纯观测收尾（259 系统单写者）：落焦与
        // 选区写恒系统，本拍只刷 typing 并记账。
        // typing 时序：观测拍可能先于系统写选
        // 区，系统写后 textViewDidChangeSelection
        // 两协调器同点再刷（游程/单块已核）；选
        // 区未变无回调时本拍刷新兜底。
        let t0 = ProcessInfo.processInfo.systemUptime
        let caretBefore = selectedRange.location
        refreshTypingAfterTap()
        let c = tapCensus()
        DiagLog.shared.log(.info,
            "EDIT gesture=tap verdict=tap-place caretBefore=\(caretBefore)"
            + " writer=system"
            + " caret=\(caretOff)"
            + " selObs=\(selectedRange.location)"
            + " storage=\(textStorage.length)"
            + " fr=\(isFirstResponder ? 1 : 0)"
            + " accessory=\(c.accessory)"
            + " sysTaps=\(c.sysTaps) frCls=\(c.fr)"
            + " x=\(Int(point.x)) y=\(Int(point.y))"
            + " coY=\(Int(contentOffset.y))"
            + " boY=\(Int(bounds.origin.y))"
            + " vpH=\(Int(textLayoutManager?.textViewportLayoutController.viewportBounds.height ?? -1))"
            + " tvH=\(Int(bounds.height))"
            + " charAt=\(characterRange(at: point).map { offset(from: beginningOfDocument, to: $0.start) } ?? -1)"
            + " word=\(characterRange(at: point).map { "\(offset(from: beginningOfDocument, to: $0.start))+\(offset(from: $0.start, to: $0.end))" } ?? "none")"
            + " vpOriginY=\(Int(textLayoutManager?.textViewportLayoutController.viewportBounds.origin.y ?? -1))"
            + " vpRange=\(viewportRangeText())"
            + " msEnsureLag=\(lastTouchDownAt > 0 && lastEnsureAt > 0 ? Int((lastEnsureAt - lastTouchDownAt) * 1000) : -1)"
            + " msEnsure=\(Int(lastEnsureMs))"
            + " msDown=\(lastTouchDownAt > 0 ? Int((t0 - lastTouchDownAt) * 1000) : -1)"
            + " msHandler=\(Int((ProcessInfo.processInfo.systemUptime - t0) * 1000))"
            + " src=editor-text")
    }
    /// 偏 = 渲染帧落后，两面可分。限频键认
    /// lag/高桶，src=editor-caret。
}

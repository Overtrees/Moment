// 编辑页光标揭示（2026-12-29 用户裁定
// 系统层面整替）：避让记账与滚动执行全
// 认系统——键盘帧事实换算 contentInset
// 单账（顶认页眉坞底、底认键盘顶扣胶
// 囊带），系统可见面即真带；执行只认
// scrollRectToVisible 最小滚动/钳位/动
// 画。isScrollEnabled=false 文本视图嵌
// 外层 ScrollView 系统不自动揭示光标
// （外查已证），自研只剩认光标矩形一
// 件事：marked∪光标并集向下扩 2 行作
// target。band 账/target 扩张/坐标守
// 卫拒绝/重试耗尽/atLimit 豁免/动画合
// 并等补丁层全删（清单见 v2.2 账）。
import Foundation
import SwiftUI
import UIKit

extension EditorModel {
    /// 组字心跳重臂揭示：同行拍 flush 早退跳
    /// 过 noteCaret 时心跳盖光标事件戳，
    /// revealCaret 据真矩形裁决、在带内静默。
    func noteComposeHeartbeat() {
        let now = CFAbsoluteTimeGetCurrent()
        guard ComposeSession.heartbeatDue(
            now: now, lastEventAt: caretEventAt)
        else { return }
        caretEventAt = now
    }
}

extension EditorView {
    /// 揭示行键单点（景直测面）：编辑块不在
    /// 行单元表时回落块 id 本身，行键只作日
    /// 志/重试键。
    static func revealKey(
        rowKey: String?, blockId: String
    ) -> String { rowKey ?? blockId }

    /// 揭示触发源：caret=落焦/选区/打字/面
    /// 板开合（恒揭示）；keyboard=键盘升起/
    /// 帧变（手动滚动后不抢回）。
    enum CaretRevealReason { case caret, keyboard }

    /// 光标揭示单点（单列/flow/双栏同一
    /// 机制，形态差只认几何）：键盘在位时
    /// 把真带（页眉坞底..键盘顶-胶囊带）
    /// 写进 contentInset 单账，系统可见面
    /// 与真带重合；target=marked∪光标并
    /// 集向下扩 2 行，scrollRectToVisible
    /// 最小滚动一次落位：带上点按顶对齐
    /// 光标顶=带顶，带下/组字折行底对齐
    /// 光标底+2 行=带底，带内系统不滚。
    /// 键盘收起撤账。触发认落焦/选区/打
    /// 字/键盘帧变/内容几何落定，几何未
    /// 就绪不重试——下一触发自然重裁决。
    func revealCaret(surface: String,
                     scope: Range<Int>?,
                     reason: CaretRevealReason
                        = .caret) {
        guard let bid = editor.editingBlockId
                ?? editor.focusBlockId,
              let idx = editor.blocks.firstIndex(
                where: { $0.id == bid })
        else {
            DiagLog.shared.logOnce(
                "caret-reveal-noblock-\(surface)",
                .info,
                "EDIT caret reveal skip surface="
                + "\(surface) reason=no-block "
                + "src=editor-caret")
            return
        }
        let key = Self.revealKey(
            rowKey: caretRowKey, blockId: bid)
        if let scope, !scope.contains(idx) {
            return
        }
        if reason == .keyboard,
           ui.kbVisibleAtUserScrollByKey[surface]
               == true,
           (ui.userScrollAtByKey[surface] ?? 0)
               > editor.caretEventAt,
           (ui.userScrollAtByKey[surface] ?? 0) > 0 {
            DiagLog.shared.logOnce(
                "caret-reveal-skip-\(surface)"
                    + "-\(Int(ui.userScrollAtByKey[surface] ?? 0))",
                .info,
                "EDIT caret reveal skip surface="
                + "\(surface) reason=userScrolled "
                + "src=editor-caret")
            return
        }
        guard let sv = ui.scrollViewByKey[surface]?.sv,
              sv.window != nil,
              let tv = editor.tvForBlock(bid),
              tv.window != nil,
              let pos = tv.markedTextRange?.end
                ?? tv.position(
                  from: tv.beginningOfDocument,
                  offset: tv.selectedRange.location
                      + tv.selectedRange.length)
        else {
            DiagLog.shared.logOnce(
                "caret-reveal-nosv-\(surface)-\(key)",
                .info,
                "EDIT caret reveal skip surface="
                + "\(surface) reason=no-sv "
                + "key=\(key) src=editor-caret")
            return
        }
        var rect = tv.caretRect(for: pos)
        // 组字末退化矩形认位（marked 末在段
        // 末时 caretRect 高 1，行底认段帧底/
        // 窗底内距）——认光标矩形自研面。
        if tv.markedTextRange != nil,
           rect.height < 16,
           let mr = tv.markedTextRange {
            let markedEnd = tv.offset(
                from: tv.beginningOfDocument,
                to: mr.end)
            if markedEnd
                >= tv.textStorage.length - 1 {
                let tvWin = tv.convert(
                    tv.bounds, to: nil)
                let bottom = tvWin.maxY
                    - tv.textContainerInset.bottom
                rect = tv.convert(
                    CGRect(x: rect.minX,
                           y: bottom - 26
                               - tvWin.minY,
                           width: max(rect.width, 1),
                           height: 26),
                    from: nil)
            } else if let rc = tv.delegate
                as? RunCoordinator,
                let seg = rc.runMap.segment(
                    forBlockId: bid),
                markedEnd >= seg.range.location
                    + seg.range.length - 1,
                let segFrame =
                    rc.segmentFrames[bid] {
                let segWin = tv.convert(
                    segFrame, to: nil)
                rect = tv.convert(
                    CGRect(x: rect.minX,
                           y: segWin.maxY - 26,
                           width: max(rect.width, 1),
                           height: 26),
                    from: nil)
            }
        }
        guard rect.height > 0, rect.minY.isFinite
        else { return }
        let svWin = sv.convert(sv.bounds, to: nil)
        let bandTop = editorTopPadNow + 8
        let capsuleBand = mdBarPresented
            ? duoChrome.mdBarCapsuleH
                + duoChrome.kbCapsuleGap : 0
        // contentInset 单账：期望 adjusted
        // 顶/底使系统可见面=真带，差额入
        // contentInset（SwiftUI 布局重置
        // inset 时下拍按差额重补、不累积）；
        // 键盘收起撤已入账差额。
        var adj = sv.adjustedContentInset
        if ui.kbVisible, ui.kbTopWinY > 0 {
            let wantTop = max(0, bandTop - svWin.minY)
            let wantBottom = max(0, svWin.maxY
                - (ui.kbTopWinY - capsuleBand))
            let dTop = wantTop - adj.top
            let dBottom = wantBottom - adj.bottom
            if abs(dTop) > 0.5 || abs(dBottom) > 0.5 {
                sv.contentInset.top += dTop
                sv.contentInset.bottom += dBottom
                var applied = ui.revealInsetByKey[surface]
                    ?? (top: 0, bottom: 0)
                applied.top += dTop
                applied.bottom += dBottom
                ui.revealInsetByKey[surface] = applied
                adj = sv.adjustedContentInset
            }
        } else if let applied =
                ui.revealInsetByKey[surface],
                applied.top != 0
                    || applied.bottom != 0 {
            sv.contentInset.top = max(
                0, sv.contentInset.top - applied.top)
            sv.contentInset.bottom = max(
                0, sv.contentInset.bottom
                    - applied.bottom)
            ui.revealInsetByKey[surface] = (0, 0)
            adj = sv.adjustedContentInset
        }
        let visH = sv.bounds.height
            - adj.top - adj.bottom
        guard visH > 0 else { return }
        let lineH = max(rect.height, 1)
        let belowNeed = min(lineH * 2,
                            max(0, visH - lineH))
        // target 只向下扩 2 行：marked 并集
        // 超系统可见高时只认光标行（marked
        // 首行推出顶为已裁定接受格）。
        var target = tv.convert(rect, to: sv)
        if let mr = tv.markedTextRange {
            let mRect = tv.convert(
                tv.firstRect(for: mr), to: sv)
            if mRect.height > 0, mRect.minY.isFinite {
                let union = target.union(mRect)
                if union.height + belowNeed <= visH {
                    target = union
                }
            }
        }
        target.size.height = min(
            visH, target.height + belowNeed)
        target.size.width = max(target.width, 1)
        let caretWin = tv.convert(rect, to: nil)
        // offset 外部写者分责（L1 决策行）：
        // 上拍系统落点预言与本拍实测偏离
        // >4、动画窗已过且非用户手势，即
        // offset 被本线外写者改写（tv 私有
        // containing-scroll 揭示/SwiftUI 锚
        // 定/系统钳位），一行分责不抢修。
        if let exp = ui.revealExpectByKey[surface],
           abs(sv.contentOffset.y - exp.offset) > 4,
           CFAbsoluteTimeGetCurrent()
               > (ui.followScrollUntilByKey[surface]
                   ?? 0),
           (ui.userScrollAtByKey[surface] ?? 0)
               <= exp.at {
            DiagLog.shared.logOnce(
                "caret-reveal-jump-\(surface)"
                    + "-\(Int(exp.offset))",
                .info,
                "EDIT caret reveal offsetjump "
                + "key=\(key) surface=\(surface) "
                + "expect=\(Int(exp.offset)) "
                + "offset=\(Int(sv.contentOffset.y)) "
                + "src=editor-caret")
        }
        DiagLog.shared.logOnce(
            "caret-reveal-\(surface)-\(key)"
                + "-\(Int(caretWin.maxY / 8))",
            .info,
            "EDIT caret reveal key=\(key) "
            + "surface=\(surface) "
            + "reason="
            + "\(reason == .keyboard ? "kb" : "caret") "
            + "caretBottom=\(Int(caretWin.maxY)) "
            + "kbTop=\(Int(ui.kbTopWinY)) "
            + "offset=\(Int(sv.contentOffset.y)) "
            + "src=editor-caret"
            + " svWin=\(Int(svWin.minY))"
            + "..\(Int(svWin.maxY))"
            + " adjTop=\(Int(adj.top))"
            + " adjBottom=\(Int(adj.bottom))"
            + " band=\(Int(bandTop))"
            + "..\(Int(svWin.maxY - adj.bottom))"
            + " targetH=\(Int(target.height))"
            + " below=\(Int(belowNeed))")
        // 系统落点预言入账（分责账）：最小
        // 滚动语义复算，钳位认合法域。
        let visTop = sv.contentOffset.y + adj.top
        let visBottom = sv.contentOffset.y
            + sv.bounds.height - adj.bottom
        var predicted = sv.contentOffset.y
        if target.minY < visTop {
            predicted = target.minY - adj.top
        } else if target.maxY > visBottom {
            predicted = target.maxY
                - sv.bounds.height + adj.bottom
        }
        let maxOffset = max(-adj.top,
            sv.contentSize.height + adj.bottom
                - sv.bounds.height)
        ui.revealExpectByKey[surface] = (
            offset: min(max(predicted, -adj.top),
                        maxOffset),
            at: CFAbsoluteTimeGetCurrent())
        ui.followScrollUntilByKey[surface] =
            CFAbsoluteTimeGetCurrent()
            + ui.kbAnimDuration + 0.25
        sv.scrollRectToVisible(
            target, animated: true)
    }

    /// 内容几何落定补揭示（底距/图卡定高/
    /// 块增删后布局入账重裁决）；键盘不在
    /// 位不触发，手动守卫同界。
    func settleRevealCaret(surface: String,
                           scope: Range<Int>?) {
        guard ui.kbVisible else { return }
        revealCaret(surface: surface,
                    scope: scope, reason: .keyboard)
    }
}

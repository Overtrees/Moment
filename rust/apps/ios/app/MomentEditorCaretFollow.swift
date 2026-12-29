// 编辑页光标揭示族（286 整替）：系统键盘
// 安全区 + 胶囊 safeAreaInset 认遮挡账，
// reveal 只认 UIScrollView.scrollRectToVisible
// 系统最小滚动。自研三账整删：顶距回收
// 76pt 动画、kbPad 底距扩容、followCaret
// 手动 delta 推滚 + SwiftUI 语义滚动第二
// 写者 KVO 守卫（判别 kb-avoid-emptytail
// 见 docs/reports/v2.2.md 286 账）。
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

    /// 光标揭示单点（单列/flow/双栏共用）：
    /// 遮挡账全认系统——键盘安全区收缩视口、
    /// 胶囊 safeAreaInset 扩底 inset，
    /// adjustedContentInset 即真值；执行只调
    /// scrollRectToVisible（系统钳位/最小滚
    /// 动/动画），不自算 delta、不直写
    /// contentOffset。触发时机：键盘升起后
    /// 光标才被盖，kbFollowSig 在 willShow
    /// 同拍触发时 inset 尚在动画，落定复检
    /// 一拍（kbAnimDuration+0.06）收敛残差；
    /// 内容高落定 settle 路同归本点。已在可
    /// 见带内恒静默（不抢用户滚动）。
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
            DiagLog.shared.logOnce(
                "caret-reveal-scope-\(surface)-\(bid)",
                .trace,
                "EDIT caret reveal skip surface="
                + "\(surface) reason=scope "
                + "idx=\(idx) src=editor-caret")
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
              sv.window != nil
        else {
            DiagLog.shared.logOnce(
                "caret-reveal-nosv-\(surface)-\(key)",
                .info,
                "EDIT caret reveal retry surface="
                + "\(surface) reason=no-sv "
                + "key=\(key) src=editor-caret")
            scheduleRevealRetry(
                surface: surface, scope: scope,
                reason: reason, key: key)
            return
        }
        // 光标矩形现取 tv 真值；段帧未就绪不
        // 裁决（空段独占游程段帧缺失曾令揭示
        // 永不执行），有界重试等就绪。
        guard let tv = editor.tvForBlock(bid),
              tv.window != nil,
              let pos = tv.position(
                  from: tv.beginningOfDocument,
                  offset: tv.selectedRange.location
                      + tv.selectedRange.length)
        else {
            scheduleRevealRetry(
                surface: surface, scope: scope,
                reason: reason, key: key)
            return
        }
        let segReady: Bool
        if let rc = tv.delegate as? RunCoordinator {
            segReady = rc.segmentFrames[bid] != nil
                && rc.segmentFirstLineCenters[bid]
                    != nil
        } else {
            segReady = true
        }
        var rect = tv.caretRect(for: pos)
        // 组字折行退化矩形派生（232 同源）：
        // marked 末在段末时行底认段帧底/窗底
        // 内距，不认 h=1 退化矩形。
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
        guard segReady, rect.height > 0,
              rect.minY.isFinite
        else {
            scheduleRevealRetry(
                surface: surface, scope: scope,
                reason: reason, key: key)
            return
        }
        ui.followRetryWorkByKey[surface]?.cancel()
        ui.followRetryWorkByKey[surface] = nil
        // 内容坐标矩形 + 揭示余量：顶界认页眉
        // 坞下线 editorTopPadNow+8（旧 targetTop
        // 同口径，reveal 不钻坞下；顶扩张钳内容
        // 顶防不可达矩形重试），底余量认
        // caretRevealMargin（胶囊本体高已入
        // safeAreaInset 底账）。
        let adj = sv.adjustedContentInset
        var target = tv.convert(rect, to: sv)
        let topMargin = editorTopPadNow + 8
        let expandedTop = max(
            target.origin.y - topMargin, -adj.top)
        target.size.height += target.origin.y
            - expandedTop
            + duoChrome.caretRevealMargin
        target.origin.y = expandedTop
        target.size.width = max(target.width, 1)
        let caretWin = tv.convert(rect, to: nil)
        let caretBottom = caretWin.maxY
        let svWin = sv.convert(sv.bounds, to: nil)
        let bandTop = topMargin
        let bandBottom = svWin.maxY - adj.bottom
            - duoChrome.caretRevealMargin
        // 判别字段（287，只记行不改判带）：
        // visible/reveal 两出口同带窗帧/调整
        // inset/可见带/target 高/可滚上限/
        // marked 末，一行分清带算错、滚不动
        // （offset 已抵 maxOffset）与组字末
        // 位未揭示三候选。
        let maxOffset = max(-adj.top,
            sv.contentSize.height + adj.bottom
                - sv.bounds.height)
        let markedEndOff = tv.markedTextRange.map {
            tv.offset(
                from: tv.beginningOfDocument,
                to: $0.end)
        } ?? -1
        let revealDiag = " svWin="
            + "\(Int(svWin.minY))"
            + "..\(Int(svWin.maxY)) "
            + "adjTop=\(Int(adj.top)) "
            + "adjBottom=\(Int(adj.bottom)) "
            + "band=\(Int(bandTop))"
            + "..\(Int(bandBottom)) "
            + "targetH=\(Int(target.height)) "
            + "maxOffset=\(Int(maxOffset)) "
            + "markedEnd=\(markedEndOff)"
        if caretWin.minY >= bandTop - 0.5,
           caretBottom <= bandBottom + 0.5 {
            DiagLog.shared.logOnce(
                "caret-reveal-visible-\(surface)"
                    + "-\(key)-\(Int(caretBottom / 8))",
                .info,
                "EDIT caret reveal visible "
                + "key=\(key) surface=\(surface) "
                + "caretBottom=\(Int(caretBottom)) "
                + "kbTop=\(Int(ui.kbTopWinY)) "
                + "offset=\(Int(sv.contentOffset.y)) "
                + "src=editor-caret" + revealDiag)
            ui.followRetryLeftByKey[surface] = 0
            return
        }
        DiagLog.shared.logOnce(
            "caret-reveal-\(surface)-\(key)"
                + "-\(Int(caretBottom / 8))",
            .info,
            "EDIT caret reveal key=\(key) "
            + "surface=\(surface) "
            + "reason="
            + "\(reason == .keyboard ? "kb" : "caret") "
            + "caretBottom=\(Int(caretBottom)) "
            + "kbTop=\(Int(ui.kbTopWinY)) "
            + "offset=\(Int(sv.contentOffset.y)) "
            + "insetBottom=\(Int(adj.bottom)) "
            + "src=editor-caret" + revealDiag)
        ui.followScrollUntilByKey[surface] =
            CFAbsoluteTimeGetCurrent()
            + ui.kbAnimDuration + 0.25
        sv.scrollRectToVisible(
            target, animated: true)
        // 落定复检：键盘 inset 动画落定后重
        // 裁决，残差由系统再滚收敛；用户手势
        // 滚动中放弃不抢回。
        scheduleRevealRetry(
            surface: surface, scope: scope,
            reason: reason, key: key,
            delay: ui.kbAnimDuration + 0.06)
    }

    /// 内容几何落定补揭示（底距/图卡定高/块
    /// 增删致内容高变化后布局入账重裁决）；
    /// 键盘不在位不触发，手动守卫同界。
    func settleRevealCaret(surface: String,
                           scope: Range<Int>?) {
        guard ui.kbVisible else { return }
        revealCaret(surface: surface,
                    scope: scope, reason: .keyboard)
    }

    /// 揭示有界重试/落定复检共用账池：50ms
    /// 一拍至多 20 拍，耗尽记终局行不静默。
    func scheduleRevealRetry(
        surface: String, scope: Range<Int>?,
        reason: CaretRevealReason, key: String,
        delay: TimeInterval = 0.05) {
        guard ui.followRetryWorkByKey[surface]
                == nil else { return }
        if (ui.followRetryLeftByKey[surface] ?? 0)
            <= 0 {
            ui.followRetryLeftByKey[surface] = 20
        }
        ui.followRetryLeftByKey[surface] =
            (ui.followRetryLeftByKey[surface] ?? 0)
            - 1
        guard (ui.followRetryLeftByKey[surface]
                ?? 0) > 0 else {
            // 异常必记（287）：耗尽是真异常，
            // 不认 logOnce 去重吞行。
            DiagLog.shared.log(.warn,
                "EDIT caret reveal exhausted "
                + "key=\(key) surface=\(surface) "
                + "src=editor-caret")
            return
        }
        let work = DispatchWorkItem {
            ui.followRetryWorkByKey[surface] = nil
            if let sv = ui.scrollViewByKey[surface]?.sv,
               sv.isDragging || sv.isTracking
                || sv.isDecelerating {
                return
            }
            revealCaret(surface: surface,
                        scope: scope, reason: reason)
        }
        ui.followRetryWorkByKey[surface] = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + delay, execute: work)
    }
}

// 编辑页光标揭示（2026-12-29 用户裁定
// 系统层面整替）：避让记账与滚动执行全
// 认系统——键盘帧事实换算 contentInset
// 单账（顶认页眉坞底、底认键盘顶扣胶
// 囊带），系统可见面即真带；执行只认
// scrollRectToVisible 最小滚动/钳位/动
// 画。isScrollEnabled=false 文本视图嵌
// 外层 ScrollView 系统不自动揭示光标
// （外查已证），自研只剩认光标矩形一
// 件事：光标行向下扩作 target（点击
// 定位手机下方 1 行、Duo/iPad 大屏
// 2 行，组字态恒 1 行，令牌
// revealBelowLines 单源）
// （marked 全域不入账，见下）。band 账/target 扩张/坐标守
// 卫拒绝/重试耗尽/atLimit 豁免等补丁层
// 全删（清单见 v2.2 账）。2026-12-31
// 用户令偶发上推下拉四条同批根治：
// ①三路触发合并窗+飞行中抑制/单调改
// 向/反向尾随；②键盘避让单账（正文
// 面退出系统键盘安全区、胶囊占位层
// 删，contentInset 差额为唯一账，入
// 账不依赖光标块/手动守卫）；③折行
// 决策认布局落定后终几何单拍落位、
// 预言钳位后比幂等；④心跳分账+手
// 动守卫覆盖 caret 路。
import Foundation
import SwiftUI
import UIKit

extension EditorModel {
    /// 组字心跳重臂揭示：同行拍 flush 早退跳
    /// 过 noteCaret 时心跳盖独立心跳戳触发
    /// 跟随签名，revealCaret 据真矩形裁决、
    /// 在带内静默。心跳不盖 caretEventAt
    /// （根治④）：手动滚开后心跳触发被手
    /// 动守卫挡下，不抢回；真打字/点按经
    /// noteCaretRect 盖 caretEventAt 才恢
    /// 复跟随。节流认两戳较新者，真动作后
    /// 0.3s 内不重臂。
    func noteComposeHeartbeat() {
        let now = CFAbsoluteTimeGetCurrent()
        guard ComposeSession.heartbeatDue(
            now: now,
            lastEventAt: max(caretEventAt,
                             composeHeartbeatAt))
        else { return }
        composeHeartbeatAt = now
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

    /// 下方留白行数令牌单源（横竖/单双
    /// 栏同机制、形态差只认此几何量）：
    /// 组字态恒下方 1 行（2026-12-30
    /// 裁定，超长组字光标行下方保一行
    /// 高、输入/组字行始终在可视区即
    /// 可）；点击定位手机（含 Duo 折
    /// 叠）下方 1 行、Duo 展开/iPad 等
    /// 大屏下方 2 行（2026-12-30 19:49
    /// 裁定，修正 12-29 全形态 2 行）。
    /// large 认 DuoChrome.twoPaneForm
    /// 形态单源（.duoPad），禁散布宽高
    /// 谓词。Web 无此令牌（系统
    /// scrollIntoView nearest），无同病。
    static func revealBelowLines(
        composing: Bool, large: Bool
    ) -> CGFloat {
        composing || !large ? 1 : 2
    }

    /// 光标揭示触发单点（单列/flow/双栏同
    /// 一机制，形态差只认几何）：三路触发
    /// （caret 落焦/选区/打字/心跳、kb 键
    /// 盘帧变、settle 内容几何落定）同入
    /// 合并账，下一 runloop 以最新几何裁
    /// 决一次（根治①③）——同拍多触发只
    /// 发一次滚动，折行拍等布局落定认终
    /// 几何单拍落位，不先推后补。合并中
    /// 新触发只升级 reason（caret 优先于
    /// keyboard，diag 分账），不另排程。
    func revealCaret(surface: String,
                     scope: Range<Int>?,
                     reason: CaretRevealReason
                        = .caret) {
        if var pending =
            ui.revealPendingByKey[surface] {
            if reason == .caret {
                pending.keyboard = false
            }
            if pending.scope == nil {
                pending.scope = scope
            }
            ui.revealPendingByKey[surface] =
                pending
            DiagLog.shared.logOnce(
                "caret-reveal-coalesce-\(surface)",
                .info,
                "EDIT caret reveal coalesce "
                + "surface=\(surface) "
                + "src=editor-caret")
            return
        }
        ui.revealPendingByKey[surface] = (
            scope: scope,
            keyboard: reason == .keyboard)
        let gen = (ui.revealGenByKey[surface]
            ?? 0) + 1
        ui.revealGenByKey[surface] = gen
        DispatchQueue.main.async { [self] in
            guard ui.revealGenByKey[surface]
                    == gen,
                  let pending = ui
                    .revealPendingByKey
                    .removeValue(forKey: surface)
            else { return }
            performRevealCaret(
                surface: surface,
                scope: pending.scope,
                reason: pending.keyboard
                    ? .keyboard : .caret)
        }
    }

    /// 键盘避让单账入账（根治②）：正文面
    /// 已退出系统键盘安全区、胶囊占位层
    /// 已删，adjustedContentInset 只剩设
    /// 备安全区基底+本账差额——期望
    /// adjusted 使系统可见面=真带（页眉坞
    /// 底..键盘顶-胶囊带），差额入
    /// contentInset 一次写定、无第二层随
    /// 键盘动画改账补写。入账不依赖光标
    /// 块/scope/手动守卫：标题编辑、双栏
    /// 非焦点栏、手动滚开后键盘帧变，底
    /// 账恒与真带同拍。键盘收起撤账。
    /// 返回入账后 adjusted。
    func applyRevealInset(surface: String,
                          sv: UIScrollView)
        -> UIEdgeInsets {
        let svWin = sv.convert(sv.bounds, to: nil)
        let bandTop = editorTopPadNow + 8
        let capsuleBand = mdBarPresented
            ? duoChrome.mdBarCapsuleH
                + duoChrome.kbCapsuleGap : 0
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
                DiagLog.shared.logOnce(
                    "caret-reveal-inset-\(surface)"
                        + "-\(Int(wantTop))"
                        + "-\(Int(wantBottom))",
                    .info,
                    "EDIT caret reveal inset "
                    + "surface=\(surface) "
                    + "wantTop=\(Int(wantTop)) "
                    + "wantBottom="
                    + "\(Int(wantBottom)) "
                    + "capsule="
                    + "\(Int(capsuleBand)) "
                    + "src=editor-caret")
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
        return adj
    }

    /// 揭示裁决（合并后单拍）：先入避让账，
    /// 再认光标 target=光标行向下扩
    /// revealBelowLines 行（组字恒 1、点
    /// 击手机 1/大屏 2），系统
    /// scrollRectToVisible 最小滚动一次落
    /// 位。手动守卫两路同界（根治④）：键
    /// 盘在位时手动滚开、其后无真光标动
    /// 作（caretEventAt 未更新，心跳不盖
    /// 此戳），caret/kb/settle 任一路均
    /// 不抢回；真打字/点按盖戳后恢复。
    func performRevealCaret(
        surface: String,
        scope: Range<Int>?,
        reason: CaretRevealReason) {
        guard let sv = ui.scrollViewByKey[surface]?.sv,
              sv.window != nil
        else {
            DiagLog.shared.logOnce(
                "caret-reveal-nosv-\(surface)",
                .info,
                "EDIT caret reveal skip surface="
                + "\(surface) reason=no-sv "
                + "src=editor-caret")
            return
        }
        let adj = applyRevealInset(
            surface: surface, sv: sv)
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
        if ui.kbVisibleAtUserScrollByKey[surface]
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
                + "trig="
                + "\(reason == .keyboard ? "kb" : "caret") "
                + "src=editor-caret")
            return
        }
        guard let tv = editor.tvForBlock(bid),
              tv.window != nil,
              let pos = tv.markedTextRange?.end
                ?? tv.position(
                  from: tv.beginningOfDocument,
                  offset: tv.selectedRange.location
                      + tv.selectedRange.length)
        else {
            DiagLog.shared.logOnce(
                "caret-reveal-notv-\(surface)-\(key)",
                .info,
                "EDIT caret reveal skip surface="
                + "\(surface) reason=no-tv "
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
        let visH = sv.bounds.height
            - adj.top - adj.bottom
        guard visH > 0 else { return }
        // 行高认行片段实测，不认 caret 钳高：
        // caretRect 高随 typingAttributes 字号
        // 钳 cap（落焦拍字号未落定可为 21），
        // belowNeed 随之短 5、gap 恒差 5
        // （L1 kb-reveal gap54 need59）；下方
        // 1 行语义是下一行行盒，认片段高单源。
        var lineH = max(rect.height, 1)
        if tv.textStorage.length > 0 {
            let off = tv.offset(
                from: tv.beginningOfDocument,
                to: pos)
            let g = tv.layoutManager
                .glyphIndexForCharacter(
                    at: min(max(off, 0),
                            tv.textStorage.length - 1))
            var er = NSRange()
            let fr = tv.layoutManager
                .lineFragmentRect(
                    forGlyphAt: g,
                    effectiveRange: &er)
            if fr.height > lineH {
                lineH = fr.height
            }
        }
        // target 分源单账（2026-12-29 291
        // 真机两缺陷同根）：光标行+下方留
        // 白行（revealBelowLines 令牌按
        // 组字态+形态派生），
        // marked 全域矩形
        // 不入 target——整高入账时系统最小
        // 滚动按整高对齐，超长组字光标被推
        // 高、留行过大且 offset 往返震荡
        // （18:26 targetH 87→254、offset
        // 9596↔9704）；marked 首行推出顶为
        // 已裁定接受格。文末下方无行时扩幅
        // 钳内容界，不扩出 contentSize 触发
        // 超界滚动尝试（文末点按卡死面）。
        var target = tv.convert(rect, to: sv)
        let composing = tv.markedTextRange != nil
        let large = duoChrome.twoPaneForm
            == .duoPad
        var belowNeed = min(
            lineH * Self.revealBelowLines(
                composing: composing,
                large: large),
            max(0, visH - lineH))
        if sv.contentSize.height > 0 {
            belowNeed = min(belowNeed, max(
                0, sv.contentSize.height
                    - target.maxY))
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
                + "delta="
                + "\(Int(sv.contentOffset.y - exp.offset)) "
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
            + " below=\(Int(belowNeed))"
            + " lineH=\(Int(lineH))"
            + " comp=\(composing ? 1 : 0)"
            + " large=\(large ? 1 : 0)")
        // 系统落点预言（最小滚动语义复算，
        // 钳位认合法域）：以 base offset 为
        // 虚拟现位裁决——飞行中认预言落点、
        // 静止认实测 offset，同一公式。
        let maxOffset = max(-adj.top,
            sv.contentSize.height + adj.bottom
                - sv.bounds.height)
        func predictedFrom(_ base: CGFloat)
            -> CGFloat {
            var p = base
            if target.minY < base + adj.top {
                p = target.minY - adj.top
            } else if target.maxY > base
                        + sv.bounds.height
                        - adj.bottom {
                p = target.maxY
                    - sv.bounds.height
                    + adj.bottom
            }
            return min(max(p, -adj.top),
                       maxOffset)
        }
        let now = CFAbsoluteTimeGetCurrent()
        // 飞行裁决（根治①）：系统动画在飞
        // 且非手动拖拽时，以预言落点为虚拟
        // 现位重裁——落点已覆盖 target 抑
        // 制重发（旧形认动画途中 offset 恒
        // 差>0.5 逐触发重启）；同向延伸半
        // 行以上是真折行、改向续推一次；
        // 反向/微差不中途重启，排尾随一拍
        // 飞行落定后以终几何重裁（gen 守
        // 卫防旧尾随误发）。手动拖拽清飞行
        // 账（noteUserScrollGesture 同点）。
        if let flight =
            ui.revealFlightByKey[surface],
           now < flight.until,
           !sv.isDragging, !sv.isTracking,
           (ui.userScrollAtByKey[surface] ?? 0)
               <= flight.at {
            let virt = predictedFrom(
                flight.predicted)
            let delta = virt - flight.predicted
            if abs(delta) <= 0.5 {
                DiagLog.shared.logOnce(
                    "caret-reveal-flight-hold"
                        + "-\(surface)"
                        + "-\(Int(flight.predicted))",
                    .info,
                    "EDIT caret reveal flight "
                    + "surface=\(surface) "
                    + "act=hold pred="
                    + "\(Int(flight.predicted)) "
                    + "src=editor-caret")
                return
            }
            let sameDir = (delta > 0)
                == (flight.dir > 0)
            if !sameDir
                || abs(delta) < lineH * 0.5 {
                let gen = (ui.revealGenByKey[
                    surface] ?? 0) + 1
                ui.revealGenByKey[surface] = gen
                DiagLog.shared.logOnce(
                    "caret-reveal-flight-tail"
                        + "-\(surface)"
                        + "-\(Int(virt))",
                    .info,
                    "EDIT caret reveal flight "
                    + "surface=\(surface) "
                    + "act=trailing pred="
                    + "\(Int(flight.predicted)) "
                    + "virt=\(Int(virt)) "
                    + "src=editor-caret")
                DispatchQueue.main.asyncAfter(
                    deadline: .now()
                        + max(0.02,
                              flight.until - now)
                ) { [self] in
                    guard ui.revealGenByKey[
                            surface] == gen
                    else { return }
                    ui.revealFlightByKey[
                        surface] = nil
                    revealCaret(
                        surface: surface,
                        scope: scope,
                        reason: reason)
                }
                return
            }
            DiagLog.shared.logOnce(
                "caret-reveal-flight-ext"
                    + "-\(surface)-\(Int(virt))",
                .info,
                "EDIT caret reveal flight "
                + "surface=\(surface) "
                + "act=extend pred="
                + "\(Int(flight.predicted)) "
                + "virt=\(Int(virt)) "
                + "src=editor-caret")
        }
        let predicted = predictedFrom(
            sv.contentOffset.y)
        ui.revealExpectByKey[surface] = (
            offset: predicted, at: now)
        // 幂等门认钳位后预言（根治③）：文
        // 末 target 越内容界时旧形未钳预言
        // 恒差>0.5，逐触发重发被系统钳回
        // 的滚动、动画重启即阶梯抖动；钳
        // 位落点即现 offset 时不发。
        guard abs(predicted - sv.contentOffset.y)
                > 0.5 else {
            ui.revealFlightByKey[surface] = nil
            return
        }
        guard !sv.isDragging, !sv.isTracking
        else { return }
        ui.followScrollUntilByKey[surface] =
            now + ui.kbAnimDuration + 0.25
        ui.revealFlightByKey[surface] = (
            predicted: predicted,
            dir: predicted - sv.contentOffset.y,
            until: now + ui.kbAnimDuration
                + 0.25,
            at: now)
        sv.scrollRectToVisible(
            target, animated: true)
    }

    /// 内容几何落定补揭示（底距/图卡定高/
    /// 块增删后布局入账重裁决）；键盘不在
    /// 位不触发，手动守卫同界。合并账统
    /// 一排程（根治①③）：与 caret/kb 路
    /// 同窗合并、布局落定后终几何裁决，
    /// 不再自有 settle 合并账双轨。
    func settleRevealCaret(surface: String,
                           scope: Range<Int>?) {
        guard ui.kbVisible else { return }
        revealCaret(surface: surface,
                    scope: scope,
                    reason: .keyboard)
    }
}

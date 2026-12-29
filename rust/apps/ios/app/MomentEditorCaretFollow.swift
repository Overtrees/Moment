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
    /// 遮挡账认键盘帧事实+胶囊带（横屏键盘
    /// 安全区不收缩、adj.bottom 不含键盘重
    /// 叠，2026-12-29 整替）；执行只调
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
                        = .caret,
                     isRetry: Bool = false) {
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
                reason: reason, key: key,
                isRetry: isRetry)
            return
        }
        // 光标矩形现取 tv 真值；段帧未就绪不
        // 裁决（空段独占游程段帧缺失曾令揭示
        // 永不执行），有界重试等就绪。
        // 认位单源（2026-12-29 横屏上推根治）：
        // 组字期认 marked 末位、无 marked 认选
        // 区末——选区 lag 1–2 字时末位已折行、
        // 选区位仍上行，旧认选区末判带内静默
        // 致组字行沉键盘后（审计第 5 项）。
        guard let tv = editor.tvForBlock(bid),
              tv.window != nil,
              let pos = tv.markedTextRange?.end
                ?? tv.position(
                  from: tv.beginningOfDocument,
                  offset: tv.selectedRange.location
                      + tv.selectedRange.length)
        else {
            scheduleRevealRetry(
                surface: surface, scope: scope,
                reason: reason, key: key,
                isRetry: isRetry)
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
                reason: reason, key: key,
                isRetry: isRetry)
            return
        }
        ui.followRetryWorkByKey[surface]?.cancel()
        ui.followRetryWorkByKey[surface] = nil
        // 遮挡单账（2026-12-29 横屏上推根治，
        // 审计第 1/2/3 项整替）：横屏紧凑高下
        // 键盘安全区不收缩（286 胶囊落键盘后
        // 实证），adjustedContentInset.bottom
        // 不含键盘重叠，旧带界算到键盘后判
        // visible 静默、scrollRectToVisible
        // 亦认小 inset 不滚——点击/组字折行
        // 上推双失效。真可见带底认键盘帧事实
        // 单源 kbTopWinY 扣胶囊带（呈现谓词
        // 同账），与系统带取小；底账差额补
        // contentInset 入系统账，target 整高
        // 锚定真带（见下锚定账）保定位行下
        // 方 2 行恒在可视区（用户裁定，组字
        // 折行同账跟随）。文档头/尾滚不够由
        // 系统钳位，带内判定认抵限豁免。
        var target = tv.convert(rect, to: sv)
        let caretWin = tv.convert(rect, to: nil)
        let caretBottom = caretWin.maxY
        let svWin = sv.convert(sv.bounds, to: nil)
        // 坐标单源守卫（289 真机 15:26–
        // 15:27 横屏双栏点击大幅推拉）：异常
        // 拍 caretBottom 650/846/811/798/
        // 564 远超窗高 393、offset 崩落
        // 816→198/791→69/561→47 后再滚回，
        // target 内容系与窗系两路量测不一致
        // （tv 注册表被跨栏 run 另一实例覆盖/
        // Lazy 行帧未落定）时 scrollRectTo
        // Visible 按错位 target 大幅滚。两路
        // 期望 target.y=offset+caretWin.minY
        // -svWin.minY，偏差>2 或 tv 不在本
        // sv 层级即量测未落定，有界重试不
        // 揭示，绝不按异常矩形滚。
        let expectedTargetY = sv.contentOffset.y
            + caretWin.minY - svWin.minY
        // 窗系合理性守卫（290 新缺陷 16:00
        // 双栏点上部行大幅上推无回调）：注册
        // 表只认 blockId、双栏同 run 块两实
        // 例互覆，错位 tv 两路量测自洽绕过
        // 偏差守卫，caretBottom 量到 752/
        // 2009/2093（窗高 393）按错位矩形
        // 大幅滚、选区被重置。点按/打字/kb
        // 落定触发时光标恒在可视面邻域，窗
        // 系超出 sv 窗帧一屏即量测错位，有
        // 界重试等正确实例入册不揭示。
        // 左右栏同病（16:06–16:08 左栏
        // caretBottom 2242/6165/-870、右栏
        // 587 offset 572→36，targetH 多拍
        // 260）：错位实例 caret 矩形高亦异
        // 常放大 belowNeed，行高超 80 即错
        // 位一并拒绝（标题行约 40 内）。
        let caretPlausible =
            caretWin.maxY >= svWin.minY
                - sv.bounds.height
            && caretWin.minY <= svWin.maxY
                + sv.bounds.height
            && rect.height <= 80
        if !tv.isDescendant(of: sv)
            || !caretPlausible
            || abs(target.origin.y
                   - expectedTargetY) > 2 {
            DiagLog.shared.logOnce(
                "caret-reveal-stale-\(surface)-\(key)",
                .info,
                "EDIT caret reveal stale "
                + "key=\(key) surface=\(surface) "
                + "caretBottom=\(Int(caretBottom)) "
                + "targetY=\(Int(target.origin.y)) "
                + "expY=\(Int(expectedTargetY)) "
                + "inSv=\(tv.isDescendant(of: sv) ? 1 : 0) "
                + "offset=\(Int(sv.contentOffset.y)) "
                + "src=editor-caret")
            scheduleRevealRetry(
                surface: surface, scope: scope,
                reason: reason, key: key,
                isRetry: isRetry)
            return
        }
        // 动画期合并（同拍账）：settle 几何
        // 变化触发（reason=kb）在 reveal 滚动
        // 动画中反复重滚，动画逐拍重启致
        // offset 蠕动后跳变（952→945→937→
        // 907→889→681→817）、光标近顶时
        // 顶扩张逐拍重扩下拉。kb 路动画期内
        // 只排一拍落定复检；caret 路（点按/
        // 打字）恒抢占即时揭示。
        if reason == .keyboard, !isRetry,
           CFAbsoluteTimeGetCurrent()
               < (ui.followScrollUntilByKey[surface]
                   ?? 0) {
            scheduleRevealRetry(
                surface: surface, scope: scope,
                reason: reason, key: key,
                delay: ui.kbAnimDuration + 0.06,
                isRetry: true)
            return
        }
        // bandTop 认页眉坞底+8（290 用户纠正
        // 2026-12-29）：页眉悬浮既有设计，
        // 上滚首行入页眉区被遮为正常接受，
        // 不压页眉扩带；下方 2 行约束只在
        // 带底（键盘/胶囊）。
        let bandTop = editorTopPadNow + 8
        let capsuleBand = mdBarPresented
            ? duoChrome.mdBarCapsuleH
                + duoChrome.kbCapsuleGap : 0
        // 旋转过渡退化带守卫（288 真机审计
        // 14:00:46）：窗已竖屏 852 而 kbTop
        // 仍横屏旧值 209，带高 167..168 退
        // 化，旧账补 delta 87 令 adjBottom
        // 冲 676、重试耗尽、落定 offset 跳
        // 242 大幅推拉。带高不足一行即几何
        // 未落定，有界重试等帧落定，不补账
        // 不揭示。正常格带高横 78/竖 278。
        if ui.kbVisible, ui.kbTopWinY > 0,
           ui.kbTopWinY - capsuleBand - bandTop
               < rect.height {
            scheduleRevealRetry(
                surface: surface, scope: scope,
                reason: reason, key: key,
                isRetry: isRetry)
            return
        }
        // 不变量补账（外查 2026-12-29 修正）：
        // UIKit safeArea 不含键盘，adjusted 里
        // 键盘高是 SwiftUI keyboard region 翻
        // 译结果，官方只保证与 safe area 一
        // 致、不保证与键盘帧一致——横屏实测
        // adjBottom=155 少算（应 217）。校验
        // svWin.maxY-adj.bottom ≤ kbTop-胶囊
        // 带，不过则差额补进 contentInset
        // .bottom 入系统账（竖屏 delta=0 自
        // 动无-op，共享几何非横屏分支）；同
        // 时扩 maxOffset 给文末下方 2 行跑道。
        // 键盘收起撤账。增量认差不累积，
        // SwiftUI 重置 inset 后下拍自动重补。
        var adj = sv.adjustedContentInset
        var insetDelta: CGFloat = 0
        if ui.kbVisible, ui.kbTopWinY > 0 {
            let desired = svWin.maxY
                - (ui.kbTopWinY - capsuleBand)
            insetDelta = max(0, desired - adj.bottom)
            if insetDelta > 0.5 {
                sv.contentInset.bottom += insetDelta
                ui.revealInsetDeltaByKey[surface] =
                    (ui.revealInsetDeltaByKey[surface]
                        ?? 0) + insetDelta
                adj = sv.adjustedContentInset
            }
        } else if let applied =
                ui.revealInsetDeltaByKey[surface],
                applied > 0 {
            sv.contentInset.bottom = max(
                0, sv.contentInset.bottom - applied)
            ui.revealInsetDeltaByKey[surface] = 0
            adj = sv.adjustedContentInset
        }
        let sysBandBottom = svWin.maxY
            - adj.bottom
        let kbBandBottom = ui.kbVisible
                && ui.kbTopWinY > 0
            ? ui.kbTopWinY - capsuleBand
            : sysBandBottom
        // belowBottom=真可见底（胶囊上缘），
        // 不扣余量：横屏带高 98..176=78 恰容
        // 定位行+下方 2 行（3×26），余量再扣
        // 即物理不可达（桥账 2026-12-29 复核：
        // 横屏 adjBottom 封顶 155、键盘重叠
        // 184 少算 29，旧 bandBottom=230 入
        // 键盘 21，caretBottom 216/224 仍判
        // visible；竖屏 adjBottom=407=374+33
        // 账平、bandBottom=kbTop-41 故成立）。
        let belowBottom = min(sysBandBottom,
                              kbBandBottom)
        let bandBottom = belowBottom
            - duoChrome.caretRevealMargin
        let lineH = max(rect.height, 1)
        // 下方 2 行认带高物理上限：标题等高
        // 行 lineH+2 行超带高时封顶带内余量，
        // 否则带内判定永假、锚顶/锚底逐拍
        // 振荡至重试耗尽。
        let belowNeed = min(lineH * 2, max(
            0, belowBottom - bandTop - lineH))
        let missingBottom = insetDelta
        // 系统可见高（scrollRectToVisible 认
        // bounds 内缩 adjustedContentInset 的
        // 最小滚动面，官方语义：rect 已在该
        // 面内即不滚）。
        let visH = sv.bounds.height
            - adj.top - adj.bottom
        // 组字认 marked 全域∪光标并集顶
        // （外查 d）：marked 跨行时首行不被
        // 最小滚动推出顶。
        var markedTopExpand: CGFloat = 0
        if let mr = tv.markedTextRange {
            let mWin = tv.convert(
                tv.firstRect(for: mr), to: nil)
            if mWin.minY.isFinite, mWin.height > 0 {
                markedTopExpand = max(
                    0, caretWin.minY - mWin.minY)
            }
        }
        // 真带整高锚定（290 真机 16:50 根
        // 治，整替顶扩张账）：系统可见窗系
        // -84..176（高 260）与真带 98..176
        // （高 78）顶差 gapTop=182——底账经
        // inset 补账已平、顶账从未入账。旧
        // 顶扩张只扩带内缺口（caretBottom57
        // 扩 67、target 窗系 -36..109 全落系
        // 统可见内），最小滚动恒不滚，点上
        // 部行定位失效、offset 连拍不变
        // （639/639、620×4 实证）；288「只
        // 认实际缺口」改判即此病源，恒扩全
        // 缺口的旧式方向对、错在与位置无关
        // 恒扩。现 target 高恒认系统可见高
        // -1（避等高对齐边歧义），按光标在
        // 带哪侧选锚：带上锚顶（target 顶=
        // 有效光标顶-gapTop，顶对齐落光标顶
        // =bandTop、底恰 belowBottom），带
        // 内/带下锚底（target 底=光标底+下
        // 方 2 行，底对齐落定位行底=真可见
        // 底-2 行）。marked 跨带高超带时锚
        // 底（首行推出顶为已裁定接受格）。
        let sysTopWin = svWin.minY + adj.top
        let gapTop = max(0, bandTop - sysTopWin)
        let effCaretTop = caretWin.minY
            - markedTopExpand
        let anchorTop = effCaretTop < bandTop - 2
            && caretBottom + belowNeed
                <= belowBottom + 2
        target.size.height = max(
            lineH + belowNeed, visH - 1)
        target.origin.y = anchorTop
            ? target.origin.y - markedTopExpand
                - gapTop
            : target.origin.y + lineH + belowNeed
                - target.height
        target.size.width = max(target.width, 1)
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
            + "below=\(Int(belowNeed)) "
            + "missB=\(Int(missingBottom)) "
            + "targetY=\(Int(target.origin.y)) "
            + "expY=\(Int(expectedTargetY)) "
            + "sysTop=\(Int(sysTopWin)) "
            + "gapTop=\(Int(gapTop)) "
            + "anchor=\(anchorTop ? "top" : "bottom") "
            + "markedEnd=\(markedEndOff)"
        // 带内静默认定位行+下方 2 行全入带；
        // atLimit 豁免收窄（290 基调审计）：
        // 仅下方确无 2 行内容（文末）才豁免，
        // 有行而滚不够不再静默判 visible。
        let atLimit = sv.contentOffset.y
            >= maxOffset - 0.5
        let caretContentBottom =
            sv.contentOffset.y + caretBottom
            - svWin.minY
        let hasBelowRows =
            sv.contentSize.height
            - caretContentBottom
            > belowNeed + 2
        // offset 外部写者分责（L1 决策行）：
        // 上拍预言落点与本拍实测偏离 >4、
        // 动画窗已过且非用户手势滚动，即
        // offset 被本线外写者改写（290 崩落
        // 639→17/620→27 拍间无 reveal 行，
        // 写者不在本线；下轮日志一行分责）。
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
        // 顶限豁免与底限对称：文首光标在带
        // 上但 offset 已抵最小、滚无可滚，
        // 下方 2 行入带即静默（页眉悬浮接
        // 受格），不重试耗尽。
        let atTopLimit = sv.contentOffset.y
            <= -adj.top + 0.5
        let inBand = caretWin.minY >= bandTop - 2
            && caretBottom + belowNeed
                <= belowBottom + 2
        if inBand
            || (caretBottom <= bandBottom + 2
                && atLimit && !hasBelowRows)
            || (atTopLimit
                && caretBottom + belowNeed
                    <= belowBottom + 2) {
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
            ui.revealExpectByKey[surface] = (
                offset: sv.contentOffset.y,
                at: CFAbsoluteTimeGetCurrent())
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
        // 预言落点入账（分责账）：锚顶对齐
        // 系统可见顶、锚底对齐系统可见底，
        // 钳位认 offset 合法域。
        let predicted = anchorTop
            ? target.origin.y - adj.top
            : target.maxY - sv.bounds.height
                + adj.bottom
        ui.revealExpectByKey[surface] = (
            offset: min(max(predicted, -adj.top),
                        maxOffset),
            at: CFAbsoluteTimeGetCurrent())
        sv.scrollRectToVisible(
            target, animated: true)
        // 落定复检：键盘 inset 动画落定后重
        // 裁决，残差由系统再滚收敛；用户手势
        // 滚动中放弃不抢回。
        scheduleRevealRetry(
            surface: surface, scope: scope,
            reason: reason, key: key,
            delay: ui.kbAnimDuration + 0.06,
            isRetry: isRetry)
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
        delay: TimeInterval = 0.05,
        isRetry: Bool = false) {
        guard ui.followRetryWorkByKey[surface]
                == nil else { return }
        // 预算只认重试拍（288 真机审计）：
        // 旧账新鲜触发（连点/连打）也扣预算，
        // 20 次触发即误报 exhausted（col1
        // 同秒 6 行）；新鲜触发重置预算，
        // 只有无新触发的重试链耗尽才记终局。
        if isRetry {
            if (ui.followRetryLeftByKey[surface]
                ?? 0) <= 0 {
                ui.followRetryLeftByKey[surface]
                    = 20
            }
            ui.followRetryLeftByKey[surface] =
                (ui.followRetryLeftByKey[surface]
                    ?? 0) - 1
        } else {
            ui.followRetryLeftByKey[surface] = 20
        }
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
                        scope: scope, reason: reason,
                        isRetry: true)
        }
        ui.followRetryWorkByKey[surface] = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + delay, execute: work)
    }
}

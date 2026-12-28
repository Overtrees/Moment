// 编辑页光标滚动跟随族（SZ216 体量拆分自
// MomentEditorViewContent.swift 迁出，纯搬移
// 零行为变更）：1pt 底标记/followCaret 单点
// 裁决/落定补推/就绪重试/钳位复检
// （extension EditorView）。
import Foundation
import SwiftUI
import UIKit

extension EditorModel {
    /// 组字心跳重臂跟随（双栏看不到输入栏
    /// 根治）：同行拍 flush 早退跳过 noteCaret
    /// 时心跳盖光标事件戳（节流判据认
    /// ComposeSession 单源），followCaret 据
    /// 真矩形裁决、在带内静默。
    func noteComposeHeartbeat() {
        let now = CFAbsoluteTimeGetCurrent()
        guard ComposeSession.heartbeatDue(
            now: now, lastEventAt: caretEventAt)
        else { return }
        caretEventAt = now
    }
}

extension EditorView {
    /// 跟随行键单点（景直测面）：编辑块不
    /// 在行单元表（图文卡内文/原子子编辑）
    /// 时回落块 id 本身——行键只作日志/重
    /// 试键、推滚认 delta 直调，旧 guard
    /// 认 nil 静默整链不跑（双栏输入栏不
    /// 可见漏网面）。
    static func followCaretKey(
        rowKey: String?, blockId: String
    ) -> String { rowKey ?? blockId }


    /// 滚动跟随 1pt 底标记（各滚动面一份，id
    /// 按面名区分防 scrollTo 串面）：锚对象恒为
    /// 本标记（旧形态锚 focusHotZone 弹性热区，
    /// 分数锚点落在热区内部、最新行被顶至距胶
    /// 囊约 279pt 空白，模拟器量测）。标记窗位
    /// 回写供位移锚换算。
    func caretScrollMarker(_ surface: String)
        -> some View {
        Color.clear
            .frame(height: 1)
            .id("caret-scroll-bottom-\(surface)")
            .onGeometryChange(
                for: CGFloat.self) { geo in
                geo.frame(in: .global).minY
            } action: { y in
                ui.caretMarkerWinYByKey[surface] = y
            }
    }

    /// 跟随触发源：caret=落焦/选区/打字/面板
    /// 开合（恒跟随）；keyboard=键盘升起/帧变/
    /// kbPad 落定（手动滚动后不抢回，见下守卫）。
    enum CaretFollowReason { case caret, keyboard }

    /// 滚动跟随光标单点（单列/flow 双栏/
    /// independent 双栏共用）。触发双路
    /// （fix_ios_kb_caret_visibility，2026-12-15
    /// 真机：点正文最下行键盘升起页面不上推）：
    /// 旧形态只挂 caretScrollSig，点按落焦与光
    /// 标矩形喂入都在键盘通知前落定、跟随判读
    /// 时 kbVisible 恒假直接返回，键盘升起后签
    /// 名再无变化、永不重判——被点行沉键盘后。
    /// 现键盘事实（可见/帧高/kbPad 落定）自成
    /// kbFollowSig 第二触发路，升起同拍重判。
    /// 光标行矩形现取 tv caretRect 窗位（不认
    /// 存储值：手动滚动/跟随自身滚动后存储值陈
    /// 旧，旧形态二次触发按陈旧行底重复滚动）；
    /// tv 不在位回落存储值。执行按 delta 直调
    /// UIScrollView contentOffset 并钳可滚域
    /// （替 1pt 标记分数锚：光标下方有大图/长
    /// 尾时标记窗位远在屏下、锚钳 0.95 过滚整
    /// 页把光标行顶到页眉下）；滚动面未注册时
    /// 回落标记锚旧路。余量 = 胶囊高（Duo-
    /// Chrome mdBarCapsuleH 单源）+ 间距
    /// kbCapsuleGap + 余量 caretRevealMargin，
    /// 行底恰停胶囊上方余量处；动画认键盘通知
    /// 时长与键盘同拍。手动滚动守卫：键盘在位
    /// 时用户已手动滚动且其后无新光标事件，键
    /// 盘帧变触发不抢回（落焦/打字走 caret 路
    /// 恒跟随）。
    /// 落定补推（fix_ios_kb_avoid_tail，2026-
    /// 12-16 真机大图卡+尾行上推不足）：值变触
    /// 发（kbFollowSig/caretScrollSig）在布局
    /// 落定前执行，钳制读的 UIScrollView
    /// contentSize 滞后 SwiftUI 状态一拍——键
    /// 盘升起首跟时 kbPad 底距未落定、可滚域
    /// 按旧内容高钳制，kbPad 落定触发的再跟同
    /// 样赶在新 contentSize 入账前，钳位残差
    /// （短缺量 = 首跟 clampShort，量级随键盘
    /// 高增长：真机九宫格约一行高）再无触发补
    /// 推。故内容几何落定（底距应用/图卡定高/
    /// 块增删致内容高变化）自成 settle 触发路
    /// （settleFollowCaret，布局后执行、钳制读
    /// 落定值），与值变双路同归本单点收敛：
    /// 已达标 delta=0 不动、手动守卫同界。
    func followCaret(_ proxy: ScrollViewProxy,
                     surface: String,
                     scope: Range<Int>?,
                     reason: CaretFollowReason = .caret) {
        // 286 判别：自研推滚停用，只认系统自动
        // reveal（判别结论入账后整替落码）。
        DiagLog.shared.logOnce(
            "caret-disc-auto-\(surface)", .info,
            "EDIT caret disc auto-reveal surface="
            + "\(surface) src=editor-caret")
        return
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
        let key = Self.followCaretKey(
            rowKey: caretRowKey, blockId: bid)
        if let scope, !scope.contains(idx) {
            // 本栏不含编辑块属正常分工（另一
            // 栏同签名触发承接），只 trace 记
            // 账不刷屏；两栏皆不含时日志可判。
            DiagLog.shared.logOnce(
                "caret-reveal-scope-\(surface)-\(bid)",
                .trace,
                "EDIT caret reveal skip surface="
                + "\(surface) reason=scope "
                + "idx=\(idx) src=editor-caret")
            return
        }
        if reason == .keyboard,
           ui.kbVisibleAtUserScrollByKey[surface] == true,
           (ui.userScrollAtByKey[surface] ?? 0)
               > editor.caretEventAt,
           (ui.userScrollAtByKey[surface] ?? 0) > 0 {
            // L1 裁决单点决策行（分级口径：只记
            // 裁决、限频去重，不记流水）。
            DiagLog.shared.logOnce(
                "caret-reveal-skip-\(surface)"
                    + "-\(Int(ui.userScrollAtByKey[surface] ?? 0))",
                .info,
                "EDIT caret reveal skip surface="
                + "\(surface) reason=userScrolled src=editor-caret")
            return
        }
        guard let win = ui.scrollWinByKey[surface],
              win.height > 0
        else {
            // 滚动面窗位未注册（双栏重建首帧
            // 竞态）：有界重试等注册，不静默
            // 整链丢弃；异常必记行带面名。
            DiagLog.shared.logOnce(
                "caret-reveal-nowin-\(surface)-\(key)",
                .info,
                "EDIT caret reveal retry surface="
                + "\(surface) reason=no-win "
                + "key=\(key) src=editor-caret")
            scheduleFollowRetry(
                proxy, surface: surface,
                scope: scope, reason: reason,
                key: key)
            return
        }
        // offset 重置守卫入口拍（219）：量测
        // 前先同拍恢复被语义位置重置的
        // offset，量测不认重置后窗位；探针
        // layout 拍同守卫先行时此处无跳变。
        ui.restoreFollowOffsetIfReset(
            surface, via: "follow-entry")
        // 光标行矩形现取（tv 在位恒真值）。
        var rowTop = editor.caretWinTop
        var rowBottom = editor.caretWinBottom
        var rectReady = false
        // 量测样本来源账（219 判别行）：tv
        // 窗帧/选区/段帧就绪/组字态随裁决
        // 行同出，样本分叉可判来源面。
        var sampleTvY = -1
        var sampleTvH = -1
        var sampleSel = -1
        var sampleSelLen = -1
        var sampleSeg = -1
        var sampleMarked = -1
        if let tv = editor.tvForBlock(bid),
           tv.window != nil,
           let pos = tv.position(
               from: tv.beginningOfDocument,
               offset: tv.selectedRange.location
                   + tv.selectedRange.length) {
            let r = tv.convert(
                tv.caretRect(for: pos), to: nil)
            // 段帧就绪判据（场景二）：游程 tv 的
            // 目标段未布局时 caretRect 不可信
            // （回落矩形/旧段几何），认未就绪。
            // 段首光标基线认首行字形中心单源
            // （线 G），中心未落定同样认未就绪，
            // 量测与就绪同源同拍。
            let segReady: Bool
            if let rc = tv.delegate as? RunCoordinator {
                segReady = rc.segmentFrames[bid] != nil
                    && rc.segmentFirstLineCenters[bid]
                        != nil
            } else {
                segReady = true
            }
            sampleTvY = Int(tv.convert(
                tv.bounds, to: nil).minY)
            sampleTvH = Int(tv.bounds.height)
            sampleSel = tv.selectedRange.location
            sampleSelLen = tv.selectedRange.length
            sampleSeg = segReady ? 1 : 0
            sampleMarked =
                tv.markedTextRange != nil ? 1 : 0
            if r.height > 0, r.minY.isFinite, segReady {
                rowTop = r.minY
                rowBottom = r.maxY
                rectReady = true
            }
            // 组字折行退化矩形派生（232 震荡同源）：
            // 折行拍 caretRect 退化 h=1/顶 -1 级，
            // 旧路认就绪后 transient-hold 迟推、
            // delta 批量跳（真机 caretBottom 61/
            // 负值 hold 后 delta 61–127）。marked
            // 末在存储末时组字行恒为段末行，行底
            // 认 tv 窗底内距同拍裁决；中段组字不
            // 派生、走既有重试。
            if sampleMarked == 1, r.height < 16,
               let mr = tv.markedTextRange {
                let markedEnd = tv.offset(
                    from: tv.beginningOfDocument,
                    to: mr.end)
                if markedEnd
                    >= tv.textStorage.length - 1 {
                    let tvWin = tv.convert(
                        tv.bounds, to: nil)
                    rowBottom = tvWin.maxY
                        - tv.textContainerInset.bottom
                    rowTop = rowBottom - 26
                    rectReady = true
                } else if let rc = tv.delegate
                    as? RunCoordinator,
                    let seg = rc.runMap.segment(
                        forBlockId: bid),
                    markedEnd >= seg.range.location
                        + seg.range.length - 1,
                    let segFrame =
                        rc.segmentFrames[bid] {
                    // 双栏审计：marked 末在段末（非
                    // 存储末）组字行恒为段末行，行
                    // 底认段帧底同拍派生——旧判据
                    // 只认存储末，右栏首块/中段组
                    // 字走 transient-hold 迟推不对称。
                    rowBottom = tv.convert(
                        segFrame, to: nil).maxY
                    rowTop = rowBottom - 26
                    rectReady = true
                }
            }
        }
        if !rectReady {
            // 几何未就绪不裁决（存储矩形是旧行
            // 几何、据此推滚必错位）：有界重试等
            // 段帧/矩形就绪后重裁决，建行后 reveal
            // 必达（fix_ios_kb_avoid_tail 场景二：
            // 尾部点按建行后各触发路都赶在几何就
            // 绪前、就绪后无触发，键盘全盖新行）。
            scheduleFollowRetry(
                proxy, surface: surface,
                scope: scope, reason: reason,
                key: key)
            return
        }
        // 就绪清账只清在途重试；预算在裁决收敛
        // （无钳位残差）时才清零，钳位复检与就
        // 绪重试共用同一有界账池防无界循环。
        ui.followRetryWorkByKey[surface]?.cancel()
        ui.followRetryWorkByKey[surface] = nil
        guard rowBottom > rowTop else { return }
        let kbTop = ui.kbTopWinY
        let targetBottom = kbTop
            - duoChrome.caretRevealReserve
        // 顶界全形态同认当刻内容顶+8（2026-
        // 12-28 真机双栏组字行顶到屏顶切掉、
        // 下方整片空白）：旧双栏支恒 8 不认页
        // 眉坞/内容顶，过推后行顶落 0–8 区不
        // 触发回拉、恒切顶；单列支本认顶距
        // +8。输入态内容顶回收 14 时顶界随之
        // 22，可见带扩而回拉界不松。
        let targetTop = win.minY
            + editorTopPadNow + 8
        // 过渡量测有效性门（219 全触发路）：
        // 218 守卫只罩 keyboard 路，caret 路
        // 同过渡量测漏网（真机 14 链 10 链
        // caret/up caretBottom=61 offset=105
        // delta=-166 后 down 814/815）。现
        // caret/keyboard/settle/复检全路同
        // 门：键盘在位且整行在顶线之上恒先
        // 认过渡态、有界重试等落定不推滚。
        // 合法上方落焦判别认稳定性：同一样
        // 本（面/行/行底/offset）持续稳定达
        // 0.2s（重试拍逐拍复测、打字触发不
        // 加速）或重试预算将耗尽即接受、照
        // 常拉回，不得永久挡；过渡样本在窗
        // 内必跳变（落定量测/offset 恢复）
        // 使样本签名变更、计时重置。
        let sampleOffset = ui.scrollViewByKey[
            surface]?.sv?.contentOffset.y ?? -9999
        if ui.kbVisible, rowBottom < targetTop {
            let sampleKey = "\(surface)|\(key)|"
                + "\(bid)|\(Int(rowBottom))|"
                + "\(Int(sampleOffset))"
            let now = CFAbsoluteTimeGetCurrent()
            if ui.followTransientKeyByKey[surface]
                != sampleKey {
                ui.followTransientKeyByKey[surface]
                    = sampleKey
                // 首见时刻不随样本跳变重置：快
                // 速打字逐键改 rowBottom 旧账恒
                // 重置稳定计时、整行在顶线之上
                // 永不接受拉回（输入栏不可见）。
                // 过渡总窗封顶 0.6s 后认合法上
                // 方照常拉回，见下方 stableMs。
                if (ui.followTransientSinceByKey[
                    surface] ?? 0) <= 0 {
                    ui.followTransientSinceByKey[
                        surface] = now
                }
            }
            let stableMs = Int(
                (now - (ui.followTransientSinceByKey[surface] ?? now))
                    * 1000)
            let budgetLast =
                ui.followRetryLeftByKey[surface] == 1
            if stableMs < 600, !budgetLast {
                DiagLog.shared.logOnce(
                    "caret-transient-hold-\(surface)"
                        + "-\(key)-\(Int(rowBottom))"
                        + "-\(ui.followChainSeqByKey[surface] ?? 0)",
                    .info,
                    "EDIT caret transient-hold "
                    + "key=\(key) surface=\(surface) "
                    + "reason="
                    + "\(reason == .keyboard ? "kb" : "caret") "
                    + "caretBottom=\(Int(rowBottom)) "
                    + "targetTop=\(Int(targetTop)) "
                    + "offset=\(Int(sampleOffset)) "
                    + "tvY=\(sampleTvY) "
                    + "tvH=\(sampleTvH) "
                    + "sel=\(sampleSel) "
                    + "selLen=\(sampleSelLen) "
                    + "seg=\(sampleSeg) "
                    + "marked=\(sampleMarked) "
                    + "stableMs=\(stableMs) "
                    + "src=editor-caret")
                scheduleFollowRetry(
                    proxy, surface: surface,
                    scope: scope, reason: reason,
                    key: key)
                return
            }
            DiagLog.shared.logOnce(
                "caret-transient-accept-\(surface)"
                    + "-\(key)-\(Int(rowBottom))"
                    + "-\(ui.followChainSeqByKey[surface] ?? 0)",
                .info,
                "EDIT caret transient-accept "
                + "key=\(key) surface=\(surface) "
                + "caretBottom=\(Int(rowBottom)) "
                + "offset=\(Int(sampleOffset)) "
                + "tvY=\(sampleTvY) sel=\(sampleSel) "
                + "seg=\(sampleSeg) "
                + "marked=\(sampleMarked) "
                + "stableMs=\(stableMs) "
                + "budgetLast=\(budgetLast ? 1 : 0) "
                + "src=editor-caret")
            ui.followTransientKeyByKey[surface] = ""
            ui.followTransientSinceByKey[surface] = 0
        } else {
            ui.followTransientKeyByKey[surface] = ""
            ui.followTransientSinceByKey[surface] = 0
        }
        // 容差 0.5：行底恰停目标线/行顶恰停顶
        // 线不算未达标（真机 delta=0 零推开链
        // 耗账池记 exhausted 假终局）。
        let delta: CGFloat
        if ui.kbVisible, kbTop > 0,
           rowBottom > targetBottom + 0.5 {
            delta = rowBottom - targetBottom
        } else if rowTop < targetTop - 0.5 {
            delta = rowTop - targetTop
        } else {
            // 本链曾推滚而到达标分支 = 动画后实际
            // 落点复核通过（线 G：收敛认实际量
            // 测、不认推滚算术），记 L1 终局行；
            // logOnce 键带链序号（线 W：同键二次
            // 收敛曾被去重吞、日志不可判读）。
            if ui.followChainRevealedByKey[surface] == true {
                DiagLog.shared.logOnce(
                    "caret-reveal-verified-\(surface)"
                        + "-\(key)-\(ui.followChainSeqByKey[surface] ?? 0)",
                    .info,
                    "EDIT caret reveal verified "
                    + "key=\(key) surface=\(surface) "
                    + "caretBottom=\(Int(rowBottom)) "
                    + "kbTop=\(Int(kbTop)) "
                    + "target=\(Int(targetBottom)) "
                    + "chain=\(ui.followChainSeqByKey[surface] ?? 0) src=editor-caret")
                ui.followChainRevealedByKey[surface] = false
                // 落定复检（线 W）：verified 采样在
                // 推滚落点、布局增长（空游程高钳
                // 制解除等）可在其后把光标再压下
                // 约 11pt 而无触发路重裁决——链内
                // 补一拍落定复检，增长则新链再推，
                // 无增长即静默收口。
                if ui.followChainSettleCheckedByKey[surface] != true {
                    ui.followChainSettleCheckedByKey[surface] = true
                    scheduleSettleRecheck(
                        proxy, surface: surface,
                        scope: scope, reason: reason,
                        key: key)
                }
            }
            // 落定落点入单真源账：其后 offset
            // 上跳重置由守卫同拍恢复本值。
            if let sv = ui.scrollViewByKey[
                surface]?.sv, sv.window != nil {
                ui.noteFollowTarget(
                    surface,
                    offset: sv.contentOffset.y)
            }
            ui.followRetryLeftByKey[surface] = 0
            return
        }
        // 与键盘同拍：键盘在位时 caret 路（打字/
        // 组字续推）同认系统时长+曲线，不再自
        // 研 0.2 easeOut 与键盘动画相位错开。
        // 231 组字折行拍即时滚：留距账本已含
        // 胶囊高（target=kbTop−41，日志逐值
        // 合），偶发挡行是折行新行先落胶囊下
        // （caretBottom 470–564）再动画 0.25s
        // 推回——快速组字动画期整行被胶囊挡。
        // 组字在途推滚零动画同拍落位（系统备
        // 忘录续打跟随同形），键盘升降路不变。
        let duration = sampleMarked == 1 ? 0
            : (reason == .keyboard || ui.kbVisible)
            ? ui.kbAnimDuration : 0.2
        ui.followScrollUntilByKey[surface] =
            CFAbsoluteTimeGetCurrent() + duration + 0.25
        // 推滚链开账（线 W）：首推开新链、链内复
        // 检再推同链；终局值逐推更新供 exhausted
        // 行对账。
        if ui.followChainRevealedByKey[surface] != true {
            ui.followChainSeqByKey[surface, default: 0] += 1
            ui.followChainRevealedByKey[surface] = true
            ui.followChainSettleCheckedByKey[surface] = false
            ui.followSettleWorkByKey[surface]?.cancel()
            ui.followSettleWorkByKey[surface] = nil
        }
        ui.followLastCaretBottomByKey[surface] = rowBottom
        ui.followLastKbTopByKey[surface] = kbTop
        ui.followLastTargetByKey[surface] = targetBottom
        ui.followLastClampShortByKey[surface] = 0
        if let sv = ui.scrollViewByKey[surface]?.sv,
           sv.window != nil {
            let minY = -sv.adjustedContentInset.top
            let maxY = max(minY,
                sv.contentSize.height
                    + sv.adjustedContentInset.bottom
                    - sv.bounds.height)
            let want = sv.contentOffset.y + delta
            let clamped = min(max(want, minY), maxY)
            // L1 裁决单点决策行（分级口径：触发
            // 路/光标底/键盘顶/目标/钳制裁决一行
            // 限频去重，真机复验对账面；逐帧流水
            // 不记）。
            ui.followLastClampShortByKey[surface] = want - clamped
            DiagLog.shared.logOnce(
                "caret-reveal-\(surface)-\(key)"
                    + "-\(ui.followChainSeqByKey[surface] ?? 0)"
                    + "-\(want - clamped > 0.5 ? 1 : 0)"
                    + "-\(Int(clamped / 8))",
                .info,
                "EDIT caret reveal key=\(key) "
                + "surface=\(surface) "
                + "reason=\(reason == .keyboard ? "kb" : "caret") "
                + "dir=\(delta > 0 ? "down" : "up") "
                + "caretBottom=\(Int(rowBottom)) "
                + "kbTop=\(Int(kbTop)) "
                + "target=\(Int(targetBottom)) "
                + "delta=\(Int(delta)) "
                + "offset=\(Int(sv.contentOffset.y)) "
                + "targetOffset=\(Int(clamped)) "
                + "clamped=\(want - clamped > 0.5 ? 1 : 0) "
                + "clampShort=\(Int(want - clamped)) "
                + "tvY=\(sampleTvY) tvH=\(sampleTvH) "
                + "sel=\(sampleSel) "
                + "selLen=\(sampleSelLen) "
                + "seg=\(sampleSeg) "
                + "marked=\(sampleMarked) "
                + "contentCaret="
                + "\(Int(rowBottom + sv.contentOffset.y)) "
                + "chain=\(ui.followChainSeqByKey[surface] ?? 0) src=editor-caret")
            ui.noteFollowTarget(
                surface, offset: clamped)
            UIView.animate(
                withDuration: duration,
                delay: 0,
                options: [
                    UIView.AnimationOptions(
                        rawValue: UInt(
                            ui.kbAnimCurve) << 16),
                    .beginFromCurrentState,
                    .allowUserInteraction]) {
                sv.contentOffset = CGPoint(
                    x: sv.contentOffset.x, y: clamped)
            } completion: { _ in
                // 面板锚滚动跟随（双栏审计 D2）：
                // 程序化滚栏落定后按活光标重写
                // 锚，面板不偏一个滚动量。
                if editor.panelSessionActive {
                    editor.refreshPanelAnchorAfterResize()
                }
            }
            if want - clamped <= 0.5 {
                // 实际落点复检（线 G 2026-12-17
                // 真机：clamped=0 算术收敛却光标
                // 仍在键盘顶下 46pt）：收敛不认推
                // 滚算术，动画落定后重测光标实际
                // 落点，未达标再推（与钳位复检同
                // 账池有界）；量测单源修复后本复
                // 检兜住内容高回缩/偏移被布局重置
                // 等一切落点分叉。达标由重裁决的
                // 无 delta 分支清账并记 verified
                // 行。用户手势滚动中不复检。
                scheduleRevealRecheck(
                    proxy, surface: surface,
                    scope: scope, reason: reason,
                    delay: duration + 0.06, key: key)
            } else {
                // 钳位残差复检：钳制读的 contentSize
                // 可能仍滞后布局一拍（几何落定触发
                // 与 scrollView contentSize 入账的先
                // 后不由本层保证），100ms 后重裁决收
                // 敛残差，有界（与就绪重试同账池）。
                // 用户手势滚动中不复检（不抢回）。
                scheduleRevealRecheck(
                    proxy, surface: surface,
                    scope: scope, reason: reason,
                    delay: 0.1, key: key)
            }
            return
        }
        // 回落：滚动面未注册（首帧竞态）走标记锚。
        // 标记锚落点不可知、单真源账作废，
        // 注册后首个 delta 落点重新记账。
        ui.followTargetOffsetByKey[surface] = nil
        guard let markerY =
                ui.caretMarkerWinYByKey[surface],
              markerY > 0
        else {
            // 回落路触发定责（F10）：滚动面未注册
            // 且标记亦缺失，推滚无执行面必记行，
            // 不静默 return 致链终局不可判。
            DiagLog.shared.logOnce(
                "caret-reveal-marker-miss-\(surface)"
                    + "-\(key)",
                .warn,
                "EDIT caret reveal key=\(key) "
                + "surface=\(surface) "
                + "fallback=marker-miss "
                + "reason=scroll-unregistered "
                + "src=editor-caret")
            return
        }
        let anchorY = min(0.95, max(0.05,
            (markerY - delta - win.minY)
                / win.height))
        if ui.followChainRevealedByKey[surface] != true {
            ui.followChainSeqByKey[surface, default: 0] += 1
            ui.followChainRevealedByKey[surface] = true
            ui.followChainSettleCheckedByKey[surface] = false
            ui.followSettleWorkByKey[surface]?.cancel()
            ui.followSettleWorkByKey[surface] = nil
        }
        ui.followLastCaretBottomByKey[surface] = rowBottom
        ui.followLastKbTopByKey[surface] = kbTop
        ui.followLastTargetByKey[surface] = targetBottom
        ui.followLastClampShortByKey[surface] = 0
        DiagLog.shared.logOnce(
            "caret-reveal-marker-\(surface)-\(key)"
                + "-\(ui.followChainSeqByKey[surface] ?? 0)",
            .info,
            "EDIT caret reveal key=\(key) "
            + "surface=\(surface) fallback=marker "
            + "reason=scroll-unregistered "
            + "caretBottom=\(Int(rowBottom)) "
            + "kbTop=\(Int(kbTop)) "
            + "target=\(Int(targetBottom)) "
            + "delta=\(Int(delta)) "
            + "markerY=\(Int(markerY)) src=editor-caret")
        withAnimation(.easeOut(duration: duration)) {
            proxy.scrollTo(
                "caret-scroll-bottom-\(surface)",
                anchor: UnitPoint(x: 0.5, y: anchorY))
        }
    }

    /// 落定补推触发（fix_ios_kb_avoid_tail）：
    /// 内容几何落定（kbPad 底距应用/图卡定高/
    /// 块增删致内容高变化）后布局已入账、钳制
    /// 读落定 contentSize，此时重判光标行可视
    /// 收敛值变触发留下的钳位残差。键盘不在位
    /// 不触发；手动滚动守卫在 followCaret 键盘
    /// 路同界（用户滚走不抢回）。内容高变化只
    /// 由布局产生、跟随自身只改 offset 不改高，
    /// 无自激环。
    func settleFollowCaret(
        _ proxy: ScrollViewProxy,
        surface: String,
        scope: Range<Int>?) {
        guard ui.kbVisible else { return }
        followCaret(proxy, surface: surface,
                    scope: scope, reason: .keyboard)
    }

    /// reveal 几何就绪有界重试：50ms 一拍、
    /// 至多 20 拍（1s，覆盖 focus claim+段帧
    /// 布局+键盘动画窗）；就绪即由 followCaret
    /// 清账。重试只等几何、不推滚，手动守卫在
    /// 重裁决时同界生效。
    /// reveal 链终局行（线 W）：账池耗尽未收敛
    /// 时记终局（钳位终值/几何未就绪），真机日
    /// 志据此判读收敛与否，不被 logOnce 吞
    /// （键带链序号、每链恰一行）。
    func logRevealExhausted(surface: String,
                            key: String,
                            reason: String) {
        // 已达标不记假终局：终值无钳位残差且
        // 光标底已在目标线上方，账池耗尽只是
        // 连续打字逐行推的账面周转，非未收敛。
        if (ui.followLastClampShortByKey[surface] ?? 0) <= 0.5,
           (ui.followLastTargetByKey[surface] ?? 0) > 0,
           (ui.followLastCaretBottomByKey[surface] ?? 0)
               <= (ui.followLastTargetByKey[surface] ?? 0) + 0.5 {
            ui.followChainRevealedByKey[surface] = false
            return
        }
        DiagLog.shared.logOnce(
            "caret-reveal-exhausted-\(surface)"
                + "-\(key)-\(ui.followChainSeqByKey[surface] ?? 0)",
            .warn,
            "EDIT caret reveal exhausted "
            + "key=\(key) surface=\(surface) "
            + "reason=\(reason) "
            + "clampShort=\(Int(ui.followLastClampShortByKey[surface] ?? 0)) "
            + "caretBottom=\(Int(ui.followLastCaretBottomByKey[surface] ?? 0)) "
            + "kbTop=\(Int(ui.followLastKbTopByKey[surface] ?? 0)) "
            + "target=\(Int(ui.followLastTargetByKey[surface] ?? 0)) "
            + "chain=\(ui.followChainSeqByKey[surface] ?? 0) src=editor-caret")
        ui.followChainRevealedByKey[surface] = false
    }

    func scheduleFollowRetry(
        _ proxy: ScrollViewProxy,
        surface: String,
        scope: Range<Int>?,
        reason: CaretFollowReason,
        key: String) {
        // 已有在途重试不重复扣账：多触发路同拍
        // 涌入只认一拍，重试触发后由 followCaret
        // 再判就绪（未就绪再排下一拍）。
        guard ui.followRetryWorkByKey[surface] == nil else { return }
        if (ui.followRetryLeftByKey[surface] ?? 0) <= 0 {
            ui.followRetryLeftByKey[surface] = 20
        }
        ui.followRetryLeftByKey[surface] =
            (ui.followRetryLeftByKey[surface] ?? 0) - 1
        guard (ui.followRetryLeftByKey[surface] ?? 0) > 0 else {
            logRevealExhausted(surface: surface,
                               key: key,
                               reason: "geometry")
            return
        }
        let work = DispatchWorkItem {
            ui.followRetryWorkByKey[surface] = nil
            followCaret(proxy, surface: surface,
                        scope: scope, reason: reason)
        }
        ui.followRetryWorkByKey[surface] = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.05, execute: work)
    }

    /// reveal 复检排程（钳位残差与实际落点
    /// 共用）：与就绪重试同账池（followRetry-
    /// Left 20 拍有界），delay 后重裁决；复检
    /// 时用户正手势滚动则放弃（手动守卫同
    /// 界，不抢回）。重裁决达标清账，未达标
    /// 再推并再排复检，账池耗尽即停。
    func scheduleRevealRecheck(
        _ proxy: ScrollViewProxy,
        surface: String,
        scope: Range<Int>?,
        reason: CaretFollowReason,
        delay: TimeInterval,
        key: String) {
        guard ui.followRetryWorkByKey[surface] == nil else { return }
        if (ui.followRetryLeftByKey[surface] ?? 0) <= 0 {
            ui.followRetryLeftByKey[surface] = 20
        }
        ui.followRetryLeftByKey[surface] =
            (ui.followRetryLeftByKey[surface] ?? 0) - 1
        guard (ui.followRetryLeftByKey[surface] ?? 0) > 0 else {
            logRevealExhausted(surface: surface,
                               key: key,
                               reason: "clamp")
            return
        }
        let work = DispatchWorkItem {
            ui.followRetryWorkByKey[surface] = nil
            if let sv = ui.scrollViewByKey[surface]?.sv,
               sv.isDragging || sv.isTracking
                || sv.isDecelerating {
                return
            }
            followCaret(proxy, surface: surface,
                        scope: scope, reason: reason)
        }
        ui.followRetryWorkByKey[surface] = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + delay, execute: work)
    }

    /// 落定复检排程（线 W）：独立工作槽——中间
    /// 收敛拍取消 followRetryWork 不得连带取消
    /// 本复检（布局增长恰发生在中间拍之后时
    /// 曾被取消、光标停在目标下 11pt 无触发
    /// 路）。新链推滚取消本槽（新链自带落定
    /// 复检），用户手势滚动放弃。
    func scheduleSettleRecheck(
        _ proxy: ScrollViewProxy,
        surface: String,
        scope: Range<Int>?,
        reason: CaretFollowReason,
        key: String) {
        ui.followSettleWorkByKey[surface]?.cancel()
        let work = DispatchWorkItem {
            ui.followSettleWorkByKey[surface] = nil
            if let sv = ui.scrollViewByKey[surface]?.sv,
               sv.isDragging || sv.isTracking
                || sv.isDecelerating {
                return
            }
            followCaret(proxy, surface: surface,
                        scope: scope, reason: reason)
        }
        ui.followSettleWorkByKey[surface] = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.35, execute: work)
    }
}

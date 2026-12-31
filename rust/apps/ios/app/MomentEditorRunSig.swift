// ── 布局签名与属性代次（线X 项7）──
// handleLayout 与双 sizeThatFits 共用同一 sig 构造
// 单点：宽/高/文本哈希/界面样式之外增 attrGen（属
// 性代次）与 FontHub epoch——活存储直写字体/段落
// 样式（文本不变）旧签名恒命中、段帧与面高陈旧。
// attrGen 由 NSTextStorageDelegate 在 editedMask
// 含 editedAttributes 且区间内含 .font/.paragraph-
// Style 时 bump；纯颜色 repaint 不 bump（量测计数
// 负对照锁此）。装饰上下文刷新同迁本文件保体量锁。
import Foundation
import SwiftUI
import UIKit

enum RunLayoutSig {
    /// 提议宽净化单点（284）：nil = 理想探
    /// 宽、0 = 最小探宽、inf = 最大探宽，
    /// 旧式 nil 回全屏宽-32、inf/0 直入量
    /// 测，HStack 认探宽答为栏理想/柔性宽
    /// 致双栏分宽劫持、邻栏挤压成条。探宽
    /// 恒认现帧宽（无帧回全屏-32 首帧兜
    /// 底），有限正提议原样认栏宽。
    static func proposalWidth(
        _ proposed: CGFloat?,
        boundsW: CGFloat) -> CGFloat {
        if let w = proposed, w > 0, w.isFinite {
            return w
        }
        return boundsW > 0
            ? boundsW
            : UIScreen.main.bounds.width - 32
    }
    static func make(width: CGFloat, height: CGFloat,
                     textHash: Int, style: Int,
                     attrGen: Int, epoch: Int) -> String {
        "L\(Int(width))x\(Int(height))|\(textHash)"
            + "|\(style)|a\(attrGen)|e\(epoch)"
    }
    /// 问高存值命中判据（234 补移植，景直测
    /// 面）：签名全等且存高有效才回存值零量测。
    static func sizeCacheHit(
        sig: String, cachedSig: String,
        cachedH: CGFloat
    ) -> Bool {
        !sig.isEmpty && sig == cachedSig
            && cachedH > 0
    }
    /// 属性变更是否影响布局量测：协调器持全存储
    /// 影子账（逐 run 的 .font/.paragraphStyle
    /// 值，装配时播种、每次 didProcess 后刷新）；
    /// editedAttributes 时以编辑区间现值对影子
    /// 账——值变才 bump。willProcess 时存储已是
    /// 改后态（景实证 will 快照对账恒等），影子
    /// 账是唯一改前真值；纯颜色 repaint 值不变
    /// 不 bump（负对照）。字符编辑使区间平移、
    /// 文本哈希已入签名，影子账只刷新不判。
    struct AttrRun {
        var range: NSRange
        var font: UIFont?
        var para: NSParagraphStyle?
    }
    static func shadow(
        _ storage: NSTextStorage) -> [AttrRun] {
        var out: [AttrRun] = []
        guard storage.length > 0 else { return out }
        storage.enumerateAttributes(
            in: NSRange(location: 0,
                        length: storage.length),
            options: []) { attrs, r, _ in
            out.append(AttrRun(
                range: r,
                font: attrs[.font] as? UIFont,
                para: attrs[.paragraphStyle]
                    as? NSParagraphStyle))
        }
        return out
    }
    /// 字符编辑影子账增量平移（229）：逐键
    /// 全存储枚举重建影子账是组字热路径同
    /// 步重活；字符增删只平移/伸缩区间，属
    /// 性值不变，增量账与全枚举等价（编辑
    /// 区间所在 run 伸缩、其后 run 平移）。
    static func shiftedShadow(
        _ shadow: inout [AttrRun], range: NSRange,
        delta: Int) {
        // 231 原地平移：compactMap 逐键新数组
        // 分配（组字热路径），原地改区间零分配，
        // 零长 run 同口径剔除。
        var w = 0
        for i in shadow.indices {
            var r = shadow[i]
            if r.range.location
                >= range.location + range.length {
                r.range.location += delta
            } else if r.range.location
                + r.range.length > range.location {
                r.range.length = max(
                    0, r.range.length + delta)
            }
            if r.range.length > 0 {
                shadow[w] = r
                w += 1
            }
        }
        shadow.removeLast(shadow.count - w)
    }
    static func layoutAttrsChanged(
        _ storage: NSTextStorage,
        range: NSRange,
        shadow: [AttrRun]) -> Bool {
        let r = NSIntersectionRange(
            range, NSRange(location: 0,
                           length: storage.length))
        guard r.length > 0 else { return false }
        var changed = false
        storage.enumerateAttributes(
            in: r, options: []) { attrs, rr, stop in
            let f = attrs[.font] as? UIFont
            let p = attrs[.paragraphStyle]
                as? NSParagraphStyle
            let old = shadow.first {
                rr.location >= $0.range.location
                    && rr.location
                        < $0.range.location
                            + $0.range.length
            }
            if old == nil || old!.font != f
                || old!.para != p {
                changed = true
                stop.pointee = true
            }
        }
        return changed
    }
    /// 影子账更新判据单点（线H F8 双式整
    /// 替）：字符编辑增量平移；组字期纯属性
    /// 编辑跳过全枚举（238，块面旧形态逐键
    /// 全枚举漏网同替）；余全枚举重建。游程/
    /// 块面两委托同消费，统计账各宿主自记。
    enum ShadowUpdate { case shift, skipAttrOnly, rebuild }
    static func shadowUpdate(
        mask: NSTextStorage.EditActions,
        composing: Bool) -> ShadowUpdate {
        if mask.contains(.editedCharacters) {
            return .shift
        }
        return composing ? .skipAttrOnly : .rebuild
    }
}

extension RunCoordinator: NSTextStorageDelegate {
    func textStorage(
        _ textStorage: NSTextStorage,
        didProcessEditing editedMask: NSTextStorage
            .EditActions,
        range editedRange: NSRange,
        changeInLength delta: Int) {
        let t0 = CFAbsoluteTimeGetCurrent()
        defer { msStorage += (CFAbsoluteTimeGetCurrent()-t0)*1000 }
        if editedMask.contains(.editedCharacters) {
            textGen &+= 1
        }
        if editedMask.contains(.editedAttributes),
           !editedMask.contains(.editedCharacters),
           RunLayoutSig.layoutAttrsChanged(
            textStorage, range: editedRange,
            shadow: attrShadow) {
            attrGen &+= 1
            DiagLog.shared.log(.trace,
                "EDIT run attrgen=\(attrGen) "
                + "range=\(editedRange.location)"
                + "+\(editedRange.length) src=run")
        }
        // 字符编辑增量平移、属性编辑全枚举
        // （229 组字热路径，见 shiftedShadow）。
        // 230：IME marked 编辑双掩同至（字符+
        // 下划线属性），229 只认纯字符支、组字
        // 逐键全枚举影子账漏网；字符在场恒增量
        // 平移（属性值变化由上方 attrGen 判据
        // 认 editedRange 现值对账，不靠影子刷新）。
        switch RunLayoutSig.shadowUpdate(
            mask: editedMask,
            composing: tvRef?.markedTextRange != nil) {
        case .shift:
            RunLayoutSig.shiftedShadow(
                &attrShadow, range: editedRange,
                delta: delta)
        case .skipAttrOnly:
            nAttrOnly += 1
        case .rebuild:
            attrShadow = RunLayoutSig.shadow(
                textStorage)
        }
    }
}

extension BlockTextView.Coordinator:
    NSTextStorageDelegate {
    func textStorage(
        _ textStorage: NSTextStorage,
        didProcessEditing editedMask: NSTextStorage
            .EditActions,
        range editedRange: NSRange,
        changeInLength delta: Int) {
        if editedMask.contains(.editedCharacters) { textGen &+= 1 }
        if editedMask.contains(.editedAttributes),
           !editedMask.contains(.editedCharacters),
           RunLayoutSig.layoutAttrsChanged(
            textStorage, range: editedRange,
            shadow: attrShadow) {
            attrGen &+= 1
            DiagLog.shared.log(.trace,
                "EDIT block attrgen=\(attrGen) "
                + "range=\(editedRange.location)"
                + "+\(editedRange.length) src=block")
        }
        // 字符编辑增量平移、属性编辑全枚举
        // （229 组字热路径，见 shiftedShadow）。
        // 230：IME marked 编辑双掩同至（字符+
        // 下划线属性），229 只认纯字符支、组字
        // 逐键全枚举影子账漏网；字符在场恒增量
        // 平移（属性值变化由上方 attrGen 判据
        // 认 editedRange 现值对账，不靠影子刷新）。
        switch RunLayoutSig.shadowUpdate(
            mask: editedMask,
            composing: wasComposing) {
        case .shift:
            RunLayoutSig.shiftedShadow(
                &attrShadow, range: editedRange,
                delta: delta)
        case .skipAttrOnly:
            break
        case .rebuild:
            attrShadow = RunLayoutSig.shadow(
                textStorage)
        }
    }
}

extension RunCoordinator {
    /// 组字期同步重活合并 defer 单点（221 根
    /// 治，用户真机快速长 marked 光标跳末字左
    /// 侧、compose-geo lag=1/2 实证选区真落
    /// 后）：选区写者 census 全清后组字期零自
    /// 研写入可达，落后源是 IME 事务内同步重
    /// 活——didChange/layoutSubviews 同拍
    /// handleLayout 全文 ensureLayout+段帧枚举
    /// +feedMetrics 发布、选区回调同拍
    /// noteCaretWinBottom 发布，快速长段逐键
    /// 全量重排+SwiftUI 更新轮重入，系统选区
    /// 落 marked 末尾被压后合并。块面组字期早
    /// 退零发布本无此病，游程面收敛同口径：
    /// 组字期两入口只登记合并、下一 runloop
    /// 事务外单次 flush（面层/跟随至多迟一
    /// 拍，签名去重防自激）；选区单源认系统
    /// marked/selectedRange，自研零写入。
    func scheduleComposeFlush() {
        guard !composeFlushScheduled else { return }
        composeFlushScheduled = true
        DispatchQueue.main.async { [weak self] in
            let ft0 = CFAbsoluteTimeGetCurrent()
            defer { self?.msFlush += (CFAbsoluteTimeGetCurrent()-ft0)*1000 }
            guard let self else { return }
            self.composeFlushScheduled = false
            guard let tv = self.tvRef else { return }
            self.composeFlushBypass = true
            // 组字期全量布局只认折行拍（229，
            // 228 真机 lag=1/2 持续实证）：221
            // defer 只挪时不减量——逐键 flush
            // 全文 ensureLayout+段帧枚举+量测
            // 回写+拖拽注册占主线程，快速连打
            // 时系统选区落 marked 末尾恒排在
            // flush 与下一键之后，lag 恒 1/2。
            // 同行逐键段帧/面层/注册无变化，
            // 全量布局只在帧高变化（折行）或
            // 组字结束拍执行；同行拍只量 needed
            // 判折行（系统量测认缓存布局）与
            // 光标跟随。判别行带 layout 真值。
            let composing = tv.markedTextRange != nil
            // 本拍 needed 锚定增量（304 根治，
            // ComposeSession 锚账注）：组字支
            // 派生、量测支消费，-1 = 未派生。
            var composeNeeded: CGFloat = -1
            var neededVia = "none"
            if !composing {
                self.handleLayout()
            }
            // 230：同行逐键 flush 零量测零发布——
            // 229 同行仍逐键 sizeThatFits 全文量
            // 测+noteCaret，15 键/秒主线程恒忙、
            // 系统选区落 marked 末尾恒排其后
            // （229 真机 lag=1/2 持续）。折行判别
            // 只量 caret 行顶（单行布局），行顶
            // 未变且帧高足两行即整拍跳过；折行/
            // 矮帧/结束拍才走下方全量+失效+跟随。
            if composing, tv.bounds.width > 0 {
                let fs0 = (tv.typingAttributes[.font]
                    as? UIFont)?.pointSize ?? 16
                // 243（239 机制移植）：逐键
                // caretRect 强制 marked 区重排是
                // 同行拍唯一重活。折行判别降频：
                // marked 增长满 6 字才查 caretTop，
                // 其余拍认上次行顶（折行检出迟
                // ≤6 键、看门狗容量拍兜底）。
                let markedNow = tv.markedTextRange.map {
                    tv.offset(from: $0.start, to: $0.end)
                } ?? 0
                var caretTop = (tv as? EditorTextView)?.compose.lastCaretTop ?? -1
                var caretChecked = false
                // 折行行顶认 marked 末位（284）：
                // 旧认 selectedRange，caret lag
                // 1–2 字时末位已折行、lag 位仍
                // 上行，折行检出迟至冻结帧溢出
                // 压盖下方注意卡。末位真值恒
                // marked 区间末。
                let markedEndOff = tv.markedTextRange
                    .map {
                        tv.offset(
                            from: tv
                                .beginningOfDocument,
                            to: $0.end)
                    } ?? tv.selectedRange.location
                if ComposeSession.caretCheckDue(
                    markedLen: markedNow,
                    lastCheckLen: (tv as? EditorTextView)?.compose.caretCheckLen ?? -1),
                   let end = tv.position(
                    from: tv.beginningOfDocument,
                    offset: markedEndOff) {
                    let ct0 = CFAbsoluteTimeGetCurrent()
                    caretTop = tv.caretRect(for: end).minY
                    self.msCaret += (CFAbsoluteTimeGetCurrent()-ct0)*1000
                    (tv as? EditorTextView)?.compose.caretCheckLen = markedNow
                    caretChecked = true
                }
                // 233 看门狗：帧高冻结时 caret 越界
                // 退化（minY=-1）使行顶判别恒假自锁
                // （232 真机 folds=0 卡死一行）。判别
                // 真值不认被冻结量测：退化即溢出、
                // marked 增长超行容量恒放行。
                let markedLen = tv.markedTextRange.map {
                    tv.offset(from: $0.start, to: $0.end)
                } ?? 0
                let capacity = max(8, Int(
                    tv.bounds.width / (fs0 * 0.6)))
                let watchdog = ComposeSession.foldWatchdog(
                    caretTop: caretChecked ? caretTop : 0,
                    markedLen: markedLen,
                    lastFoldLen: (tv as? EditorTextView)?.compose.foldMarkedLen ?? 0,
                    capacity: capacity)
                let prevTop = (tv as? EditorTextView)?
                    .compose.lastCaretTop ?? -1
                let folded = caretChecked
                    && caretTop >= 0 && prevTop >= 0
                    && caretTop - prevTop > 0.5
                // 步长单点（typing 字体行高×段落
                // 倍数，与量测下限同口径）。
                let font0 = tv.typingAttributes[.font]
                    as? UIFont
                let mult0 = (tv.typingAttributes[
                    .paragraphStyle]
                    as? NSParagraphStyle)?
                    .lineHeightMultiple ?? 0
                let step0 = (font0?.lineHeight ?? fs0)
                    * (mult0 > 0 ? mult0 : 1.2)
                if caretChecked && caretTop >= 0,
                   let etv = tv as? EditorTextView {
                    // 锚首查播种（组字前冻结/帧高
                    // 取大）；退化拍后锚已作废、
                    // 本拍以现帧高重锚，位移自此
                    // 计、已涨高度不重复计。
                    if etv.compose.baseH < 0 {
                        etv.compose.baseH = max(
                            etv.compose.frozenH,
                            tv.bounds.height)
                        // 首锚认 marked 起点行顶：
                        // 首查拍 marked 可能已多行
                        // （快速连打 flush 合并），
                        // 锚末位行顶会漏计已折行
                        // 数；起点行顶与组字前帧高
                        // 同账，位移=已折行高。退
                        // 化重锚（baseCaretTop 已有
                        // 值）认末位、已涨不重计。
                        if etv.compose.baseCaretTop < 0,
                           let mr = tv.markedTextRange {
                            let st = tv.caretRect(
                                for: mr.start).minY
                            etv.compose.baseCaretTop =
                                st >= 0 ? st
                                    : CGFloat(caretTop)
                        } else {
                            etv.compose.baseCaretTop =
                                CGFloat(caretTop)
                        }
                    }
                    composeNeeded = max(
                        ComposeSession.foldNeededDelta(
                            baseH: etv.compose.baseH,
                            baseCaretTop:
                                etv.compose.baseCaretTop,
                            caretTop: CGFloat(caretTop),
                            step: step0),
                        fs0 * 2)
                    neededVia = "delta"
                    etv.compose.lastCaretTop = caretTop
                } else if watchdog {
                    // 退化/未查拍：全宽最坏行数涨
                    // 高（宁高勿矮），锚作废待下
                    // 一有效行顶重锚。看门狗触发
                    // 但行顶有效且 needed 未超帧
                    // 高时上方 delta 支已覆盖、
                    // 不入本支（拉丁窄字未折行
                    // 不误涨）。
                    let growth = markedLen
                        - ((tv as? EditorTextView)?
                            .compose.foldMarkedLen ?? 0)
                    let lines = ComposeSession
                        .worstCaseLines(
                            growth: growth,
                            width: tv.bounds.width,
                            fontSize: fs0)
                    composeNeeded = ComposeSession
                        .foldNeeded(
                            frozenH: (tv as? EditorTextView)?.compose.frozenH ?? -1,
                            frameH: tv.bounds.height,
                            step: step0, lines: lines)
                    neededVia = caretTop < 0
                        ? "degenerate" : "capacity"
                    (tv as? EditorTextView)?
                        .compose.baseH = -1
                    DiagLog.shared.log(.info,
                        "EDIT compose fold-detect "
                        + "caretTop=\(Int(caretTop)) "
                        + "markedLen=\(markedLen) "
                        + "cap=\(capacity) "
                        + "via=\(neededVia) "
                        + "src=editor-run")
                }
                // 同行/裕量内早退：needed 未超帧
                // 高即内容恒在帧内（锚定式含一
                // 行裕量），零失效零发布。
                if (!folded && !watchdog
                    && tv.bounds.height >= fs0 * 2)
                    || (composeNeeded > 0
                    && composeNeeded
                        <= tv.bounds.height + 0.5
                    && tv.bounds.height >= fs0 * 2) {
                    // 同行早退仍盖组字心跳重臂跟
                    // 随（节流单点在 EditorModel，
                    // 不量 caretRect）：输入行在
                    // 带外时跟随不触发饥饿。
                    self.editor?.noteComposeHeartbeat()
                    self.composeFlushBypass = false
                    return
                }
            }
            // 帧高失效单点（223，222 真机证伪）：
            // 组字期无 @Published 变化、SwiftUI
            // 不重问 sizeThatFits，帧高冻结组字
            // 前量测（空段 14pt）；caret 退化使
            // noteCaretRect 同值守卫亦不发布，
            // 鸡蛋互锁永不重测。flush（IME 事务
            // 外）量测内容高与帧高不符即 bump
            // 代次触发行面重测，只在行数变化拍。
            if tv.bounds.width > 0 {
                // needed 不认钳制样式存储（224）：
                // 空段钳制 maximumLineHeight 烘入
                // 存储，tv.sizeThatFits 回 14pt 与
                // 冻结帧高相等，223 失效单点恒不
                // 触发、判别行零行。组字在途 needed
                // 下限认一行节奏高（与量测下限同
                // 口径），帧矮于两行必记行必失效。
                let fs = (tv.typingAttributes[.font]
                    as? UIFont)?.pointSize ?? 16
                // 量测单点（304 根治）：组字折行
                // needed 认锚定增量（上方派生，
                // 零全文量测）；提交拍不自量——
                // 旧形态 flush 全文 sizeThatFits
                // 与 SwiftUI 问高同拍各量一次
                // （ensureLayout 全文+量测双份），
                // 现只失效、真量测归 sizeThatFits
                // 单点（签名缓存命中时零量测）。
                let mt0 = CFAbsoluteTimeGetCurrent()
                let needed: CGFloat = composing
                    ? max(composeNeeded, fs * 2)
                    : tv.bounds.height
                if !composing { neededVia = "commit" }
                self.msMeasure += (CFAbsoluteTimeGetCurrent()-mt0)*1000
                if !composing
                    || abs(needed - tv.bounds.height)
                    > 0.5
                    || tv.bounds.height < fs * 2 {
                    // 折行拍全量布局 defer 至组字
                    // 结束（232）：handleLayout 全文
                    // ensureLayout+段帧枚举+height
                    // 逐块发布+拖拽注册，折行拍与系
                    // 统选区落位抢主线程；段帧/面层
                    // 组字期陈旧一折行、结束拍同账
                    // 收敛（laidOutSig 未消费）。放
                    // 行量测冻结一次 + 光标发布先行
                    // （follow 同拍裁决、胶囊挡行窗
                    // 口只剩一帧），再失效帧高。
                    if composing {
                        // 243：冻结高认增量 needed，
                        // 不置 foldPending 放行全文真
                        // 量测（SwiftUI 问高回冻结值）。
                        (tv as? EditorTextView)?.compose.frozenH = needed
                        (tv as? EditorTextView)?.compose.folds += 1
                        (tv as? EditorTextView)?.compose.foldMarkedLen =
                            tv.markedTextRange.map {
                                tv.offset(
                                    from: $0.start,
                                    to: $0.end)
                            } ?? 0
                        self.noteCaretWinBottom(tv)
                    }
                    tv.invalidateIntrinsicContentSize()
                    self.editor?.composeMeasureGen += 1
                    DiagLog.shared.log(.info,
                        "EDIT compose measure "
                        + "frameH=\(Int(tv.bounds.height.rounded())) "
                        + "needed=\(Int(needed.rounded())) "
                        + "marked=\(tv.markedTextRange != nil ? 1 : 0) "
                        + "via=\(neededVia) "
                        + "layout=1 "
                        + "edit=\(self.editor?.editingBlockId ?? "nil") "
                        + "src=editor-run")
                }
            }
            let nt0 = CFAbsoluteTimeGetCurrent()
            self.noteCaretWinBottom(tv)
            self.msNote += (CFAbsoluteTimeGetCurrent()-nt0)*1000
            self.composeFlushBypass = false
        }
    }

    /// 组字末态账（250 真机候选上屏光标跳末
    /// 字左侧复现：marked 332/storage 7665，
    /// lag=1/2 自 marked 224 起持续、自有分段
    /// 成本近零——系统选区落 marked 末尾在超
    /// 长 marked+大存储下恒滞后一拍，减负面
    /// 已无可减）。提交拍 caret 真值单点：末
    /// 态 marked 起点/长/存储长记账，提交拍
    /// 以存储长差派生上屏文本长与上屏末位，
    /// 系统选区呈 lag 签名（末位前 1–2）即校
    /// 正至上屏末位；远选区（点按他处上屏）
    /// 与零 lag 不扰。写入只在 marked 已清的
    /// 提交拍（IME 事务外），组字期零自研选
    /// 区写入 census 不变；部分上屏 marked
    /// 仍在途不写、末态账随拍更新。
    func noteComposeMarked(_ tv: UITextView) {
        guard let mr = tv.markedTextRange,
              let etv = tv as? EditorTextView
        else { return }
        etv.compose.noteMarked(
            start: tv.offset(
                from: tv.beginningOfDocument,
                to: mr.start),
            len: tv.offset(from: mr.start,
                           to: mr.end),
            storageLen: tv.textStorage.length)
    }
    func fixComposeCommitCaret(_ tv: UITextView) {
        (tv as? EditorTextView)?
            .fixComposeCommitCaret(
                src: "editor-caret")
    }
}

extension EditorTextView {
    /// caret 矩形决策字段（分叉点判别：
    /// 本位/前字位/分类/面宽同行，281
    /// caretX=517 超屏宽与 caretX=0 两行
    /// 无此账不可判坐标系与退化）。
    func commitCaretFields(
        end: Int
    ) -> String {
        func rectAt(_ off: Int) -> CGRect {
            position(
                from: beginningOfDocument,
                offset: off)
                .map { caretRect(for: $0) }
                ?? .zero
        }
        let cr = rectAt(end)
        let lastUnit: UInt16? =
            end > 0 && end <= textStorage.length
            ? (textStorage.string as NSString)
                .character(at: end - 1)
            : nil
        let prevOff = ComposeSession
            .reassertPrev(
                end: end, lastUnit: lastUnit)
            ?? end
        let pr = rectAt(prevOff)
        let cls = ComposeSession
            .rectClass(
                caretX: cr.minX, caretY: cr.minY,
                prevX: pr.minX, prevY: pr.minY)
        return "caretX=\(Int(cr.minX)) "
            + "caretY=\(Int(cr.minY)) "
            + "caretW=\(Int(cr.width)) "
            + "caretH=\(Int(cr.height)) "
            + "prevX=\(Int(pr.minX)) "
            + "prevY=\(Int(pr.minY)) "
            + "rect=\(cls) "
            + "tvW=\(Int(bounds.width)) "
            + "tvH=\(Int(bounds.height))"
    }
    /// 提交拍 caret 校正双面单点（游程/块
    /// 面共用，旧块面零校正漏网）：同步相
    /// 在提交拍内即重断言（快速连选下一
    /// marked 起前显示帧先落位），defer 相
    /// 在 flush 重涂/帧高塌缩后二次重断言
    /// 防塌缩盖回；defer 被新组字/移光标
    /// 吞必记 drop 行带 reason（旧静默
    /// return 致真机日志不可判），新组字
    /// 提交拍恒重断言自愈收口。affinity
    /// 只记账不改写（backward 显示在前字
    /// 右侧、非末字左侧成因，外查判别）。
    func fixComposeCommitCaret(src: String) {
        // 提交拍汇总零写账（reassert 保留）。
        if compose.markedLen > 0 {
        }
        let start = compose.markedStart
        let markedLen = compose.markedLen
        let maxLag = compose.maxLag
        let folds = compose.folds
        guard let end = compose.takeCommitEnd(
                storageLen: textStorage.length),
              end <= textStorage.length
        else {
            DiagLog.shared.log(.info,
                "EDIT caret commit-skip "
                + "sel=\(selectedRange.location) "
                + "selLen=\(selectedRange.length) "
                + "start=\(start) "
                + "markedLen=\(markedLen) "
                + "maxLag=\(maxLag) folds=\(folds) "
                + "reason=no-end src=\(src)")
            return
        }
        let sel = selectedRange
        let lagFix = ComposeSession
            .lagFix(
                selLoc: sel.location,
                selLen: sel.length,
                markedStart: start,
                commitEnd: end)
        let reassert = !lagFix && ComposeSession
            .reassertDue(
                selLoc: sel.location,
                selLen: sel.length,
                commitEnd: end)
        guard lagFix || reassert else {
            DiagLog.shared.log(.info,
                "EDIT caret commit-skip "
                + "sel=\(sel.location) "
                + "selLen=\(sel.length) "
                + "start=\(start) "
                + "markedLen=\(markedLen) "
                + "maxLag=\(maxLag) folds=\(folds) "
                + "commitEnd=\(end) "
                + "reason=sel-moved src=\(src)")
            return
        }
        // 同步相：提交拍内落位，快速连续上
        // 屏时下一 marked 起前显示帧已正。
        // 同步相在 flush 重涂/handleLayout
        // 之前（两面 didChange 同序），其后
        // 塌缩可盖回，defer 相为落定终判；
        // 双相各记一行分流盖回与去重。
        reassertComposeCaret(at: end,
                            text: textStorage.string)
        DiagLog.shared.log(.info,
            (lagFix
                ? "EDIT caret commit-fix "
                : "EDIT caret commit-reassert ")
            + "phase=sync "
            + "selBefore=\(sel.location) "
            + "commitEnd=\(end) "
            + "lag=\(end - sel.location) "
            + "maxLag=\(maxLag) folds=\(folds) "
            + commitCaretFields(end: end)
            + " aff=\(selectionAffinity == .backward ? "b" : "f") "
            + "src=\(src)")
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            let marked = self.markedTextRange != nil
            let nowSel = self.selectedRange
            guard !marked,
                  nowSel.location == end,
                  nowSel.length == 0
            else {
                DiagLog.shared.log(.info,
                    "EDIT caret commit-reassert-drop "
                    + "commitEnd=\(end) "
                    + "sel=\(nowSel.location) "
                    + "selLen=\(nowSel.length) "
                    + "marked=\(marked ? 1 : 0) "
                    + "reason="
                    + "\(marked ? "new-marked" : "sel-moved") "
                    + "src=\(src)")
                return
            }
            DiagLog.shared.log(.info,
                (lagFix
                    ? "EDIT caret commit-fix "
                    : "EDIT caret commit-reassert ")
                + "phase=defer "
                + "selBefore=\(sel.location) "
                + "commitEnd=\(end) "
                + "lag=\(end - sel.location) "
                + "maxLag=\(maxLag) folds=\(folds) "
                + self.commitCaretFields(end: end)
                + " aff=\(self.selectionAffinity == .backward ? "b" : "f") "
                + "src=\(src)")
            self.reassertComposeCaret(
                at: end,
                text: self.textStorage.string)
        }
    }
}

extension RunCoordinator {
    /// 组字冻结高判据单点（232，景直测面）：
    /// 判据认 ComposeSession 单源，本面只记
    /// 问高/命中计数账。
    func composeFrozenSize(
        _ tv: UITextView, width w: CGFloat
    ) -> CGSize? {
        composeSizeFits += 1
        guard let h = (tv as? EditorTextView)?
                .compose.frozenHeight(
                    width: w,
                    boundsW: tv.bounds.width)
        else { return nil }
        composeFrozenHits += 1
        return CGSize(width: w, height: h)
    }

    /// 装饰上下文刷新（reloadRun 尾段）：段表 +
    /// 列表标记账与 RunMap 同拍更新。
    func refreshDecorContext() {
        let ctx = RunDecorContext()
        ctx.segments = runMap.segments.map {
            ($0.block, $0.range)
        }
        if let host = parent.listHost {
            ctx.isList = true
            ctx.numbered = host.type == "numbered-list"
            ctx.listStart = editor?.listStart(of: host)
                ?? 1
            // 切片序号偏移：标记序号按宿主全项序
            // 计（切片首项在宿主中的下标）。
            if let firstId = runMap.segments
                .first?.block.id {
                ctx.indexOffset = host.itemStates
                    .firstIndex(where: {
                        $0.id == firstId
                    }) ?? 0
            }
        }
        layoutDelegate.context = ctx
        // 235 补移植装卸同口径：列表装委托绘
        // 标记，非列表卸委托认系统片段（见
        // RunView makeUIView）。
        tvRef?.textLayoutManager?.delegate =
            ctx.isList ? layoutDelegate : nil
    }

    /// 冷路径预热（236 补移植）：TK2 首片段
    /// 布局/首绘、字体塑形缓存、段帧量测首建
    /// 全压首轮逐键。持焦拍（键盘动画窗内、
    /// 首键前）异步预热全段布局+绘制+光标量
    /// 测，只首焦一次，组字在途不抢。
    func prewarmColdPath(_ tv: UITextView) {
        guard !prewarmDone else { return }
        prewarmDone = true
        DispatchQueue.main.async { [weak self, weak tv] in
            guard let self, let tv,
                  tv.markedTextRange == nil,
                  tv.bounds.width > 0,
                  let lm = tv.textLayoutManager
            else { return }
            lm.ensureLayout(for: lm.documentRange)
            self.handleLayout()
            tv.layoutIfNeeded()
            _ = tv.snapshotView(
                afterScreenUpdates: false)
            if let end = tv.position(
                from: tv.beginningOfDocument,
                offset: tv.selectedRange.location) {
                _ = tv.caretRect(for: end)
            }
            if let etv = tv as? EditorTextView,
               etv.compose.frozenH <= 0 {
                etv.compose.frozenH = tv.bounds.height
            }
            DiagLog.shared.log(.info,
                "EDIT compose prewarm storage="
                + "\(tv.textStorage.length) "
                + "h=\(Int(tv.bounds.height)) "
                + "src=editor-run")
        }
    }
}

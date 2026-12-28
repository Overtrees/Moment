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
        if editedMask.contains(.editedCharacters) {
            RunLayoutSig.shiftedShadow(
                &attrShadow, range: editedRange,
                delta: delta)
        } else if tvRef?.markedTextRange != nil {
            // 238 补移植：组字期纯属性编辑（IME
            // 下划线）跳过全存储影子重建，提交拍
            // 字符编辑增量账续接、属性真值由
            // attrGen 判据认 editedRange 现值。
            nAttrOnly += 1
        } else {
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
        if editedMask.contains(.editedCharacters) {
            RunLayoutSig.shiftedShadow(
                &attrShadow, range: editedRange,
                delta: delta)
        } else {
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
            // 本拍折行行数（251 CI compose-empty
            // tvH=71 caretH=2：marked 单拍跳增
            // 多行时增量 needed 只加一行、帧高
            // 恒矮于内容且无后续键触发再涨。
            // 行数认 marked 增长/行容量派生，
            // 逐键折行恒 1 不变）。
            var foldLines = 1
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
                var caretTop = self.lastComposeCaretTop
                var caretChecked = false
                if Self.composeCaretCheckDue(
                    markedLen: markedNow,
                    lastCheckLen: self.composeCaretCheckLen),
                   let end = tv.position(
                    from: tv.beginningOfDocument,
                    offset: tv.selectedRange.location) {
                    let ct0 = CFAbsoluteTimeGetCurrent()
                    caretTop = tv.caretRect(for: end).minY
                    self.msCaret += (CFAbsoluteTimeGetCurrent()-ct0)*1000
                    self.composeCaretCheckLen = markedNow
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
                let watchdog = Self.composeFoldWatchdog(
                    caretTop: caretChecked ? caretTop : 0,
                    markedLen: markedLen,
                    lastFoldLen: self.composeFoldMarkedLen,
                    capacity: capacity)
                let folded = watchdog
                    || (caretChecked && caretTop >= 0
                    && abs(caretTop
                        - self.lastComposeCaretTop) > 0.5)
                if watchdog {
                    foldLines = max(1, Int(ceil(
                        Double(max(0, markedLen
                            - self.composeFoldMarkedLen))
                        / Double(capacity))))
                    self.composeFoldMarkedLen = markedLen
                    DiagLog.shared.log(.info,
                        "EDIT compose fold-detect "
                        + "caretTop=\(Int(caretTop)) "
                        + "markedLen=\(markedLen) "
                        + "cap=\(capacity) "
                        + "via=\(caretTop < 0 ? "degenerate" : "capacity") "
                        + "src=editor-run")
                }
                if caretChecked && caretTop >= 0 {
                    self.lastComposeCaretTop = caretTop
                }
                if !folded
                    && tv.bounds.height >= fs0 * 2 {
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
                // 243（239 机制移植）：折行拍
                // tv.sizeThatFits 全文量测改增量
                // ——折行恰增一行节奏高，冻结高
                // +步长即 needed，组字结束拍真
                // 量测收敛漂移。
                let mt0 = CFAbsoluteTimeGetCurrent()
                var needed: CGFloat
                if composing {
                    let font = tv.typingAttributes[.font]
                        as? UIFont
                    let mult = (tv.typingAttributes[
                        .paragraphStyle]
                        as? NSParagraphStyle)?
                        .lineHeightMultiple ?? 0
                    let step = (font?.lineHeight ?? fs)
                        * (mult > 0 ? mult : 1.2)
                    needed = Self.composeFoldNeeded(
                        frozenH: self.composeFrozenH,
                        frameH: tv.bounds.height,
                        step: step, lines: foldLines)
                    needed = max(needed, fs * 2)
                } else {
                    needed = tv.sizeThatFits(CGSize(
                        width: tv.bounds.width,
                        height: .greatestFiniteMagnitude)
                    ).height
                }
                self.msMeasure += (CFAbsoluteTimeGetCurrent()-mt0)*1000
                if abs(needed - tv.bounds.height)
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
                        self.composeFrozenH = needed
                        self.composeFolds += 1
                        self.composeFoldMarkedLen =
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
        guard let mr = tv.markedTextRange else { return }
        lastMarkedStart = tv.offset(
            from: tv.beginningOfDocument, to: mr.start)
        lastMarkedLen = tv.offset(
            from: mr.start, to: mr.end)
        lastMarkedStorageLen = tv.textStorage.length
    }
    /// 上屏末位派生（景直测面）：提交后存储长
    /// 减组字外文本长 = 上屏长，起点+上屏长。
    static func composeCommitEnd(
        markedStart: Int, markedLen: Int,
        markedStorageLen: Int, storageLen: Int
    ) -> Int? {
        let committed = storageLen
            - (markedStorageLen - markedLen)
        guard markedLen > 0, committed >= 0
        else { return nil }
        return markedStart + committed
    }
    /// lag 签名判据（景直测面，258 整替 1–2
    /// 窗）：折叠选区落在 marked 区间内
    /// [start, commitEnd) 即系统滞后签名、校
    /// 正至上屏末位——256 真机 lag 2~4 漏出
    /// 旧窗、提交数值精确而 caret 显示左侧。
    /// 区间外（点按他处/零 lag/越末位）认系统。
    static func composeCommitLagFix(
        selLoc: Int, selLen: Int,
        markedStart: Int, commitEnd: Int
    ) -> Bool {
        selLen == 0
            && selLoc >= markedStart
            && selLoc < commitEnd
    }
    /// 提交拍 caret 显示重断言判据（景直测
    /// 面）：sel 精确落上屏末位且本轮组字
    /// 曾 lag 或曾折行（帧高冻结增高、上屏
    /// 布局塌缩）即重断言——2026-12-28
    /// 真机 280 竖屏长 marked 320/折行
    /// 13 轮 maxLag=0、sel=269 精确，旧
    /// 判据只认 lag 致 commit-skip、caret
    /// 显示帧停文末左侧复现。短组字零
    /// lag 零折行不扰（负对照）。
    static func composeCommitReassert(
        selLoc: Int, selLen: Int, commitEnd: Int,
        maxLag: Int, folds: Int
    ) -> Bool {
        selLen == 0 && selLoc == commitEnd
            && (maxLag > 0 || folds > 0)
    }
    func fixComposeCommitCaret(_ tv: UITextView) {
        let folds = composeFolds
        defer { lastMarkedLen = 0; composeMaxLag = 0 }
        guard let end = Self.composeCommitEnd(
            markedStart: lastMarkedStart,
            markedLen: lastMarkedLen,
            markedStorageLen: lastMarkedStorageLen,
            storageLen: tv.textStorage.length),
              end <= tv.textStorage.length
        else {
            DiagLog.shared.log(.info,
                "EDIT caret commit-skip "
                + "sel=\(tv.selectedRange.location) "
                + "selLen=\(tv.selectedRange.length) "
                + "start=\(lastMarkedStart) "
                + "markedLen=\(lastMarkedLen) "
                + "maxLag=\(composeMaxLag) "
                + "src=editor-caret")
            return
        }
        let sel = tv.selectedRange
        let lagFix = Self.composeCommitLagFix(
            selLoc: sel.location, selLen: sel.length,
            markedStart: lastMarkedStart,
            commitEnd: end)
        // sel 已精确但本轮组字期 lag>0 或折行
        // >0：系统 caret 绘制帧可停在滞后位
        // （256 显示左侧、数值对；280 零 lag
        // 折行 13 轮同症），同值重断言选区真
        // 值单点刷新系统 caret。重断言 defer
        // 至下一 runloop：本拍其后 flush 属性
        // 重涂+handleLayout 帧高塌缩，同步重
        // 断言的 caret 帧仍会被塌缩布局盖回
        // 陈旧位；defer 拍守卫 sel 仍落末位
        // 且 marked 已清，用户已移光标不扰。
        let reassert = !lagFix && Self
            .composeCommitReassert(
                selLoc: sel.location,
                selLen: sel.length, commitEnd: end,
                maxLag: composeMaxLag, folds: folds)
        guard lagFix || reassert else {
            DiagLog.shared.log(.info,
                "EDIT caret commit-skip "
                + "sel=\(sel.location) "
                + "selLen=\(sel.length) "
                + "start=\(lastMarkedStart) "
                + "markedLen=\(lastMarkedLen) "
                + "maxLag=\(composeMaxLag) "
                + "folds=\(folds) "
                + "src=editor-caret")
            return
        }
        if lagFix {
            tv.selectedRange = NSRange(
                location: end, length: 0)
        }
        let maxLag = composeMaxLag
        DispatchQueue.main.async { [weak tv] in
            guard let tv, tv.markedTextRange == nil,
                  tv.selectedRange.location == end,
                  tv.selectedRange.length == 0
            else { return }
            let cr = tv.position(
                from: tv.beginningOfDocument,
                offset: end)
                .map { tv.caretRect(for: $0) }
                ?? .zero
            DiagLog.shared.log(.info,
                (lagFix
                    ? "EDIT caret commit-fix "
                    : "EDIT caret commit-reassert ")
                + "selBefore=\(sel.location) "
                + "commitEnd=\(end) "
                + "lag=\(end - sel.location) "
                + "maxLag=\(maxLag) folds=\(folds) "
                + "caretX=\(Int(cr.minX)) "
                + "caretY=\(Int(cr.minY)) "
                + "aff=\(tv.selectionAffinity == .backward ? "b" : "f") "
                + "src=editor-caret")
            tv.selectedRange = NSRange(
                location: end, length: 0)
        }
    }

    /// caretRect 降频判据（243，景直测面）：
    /// 首查恒 due，marked 增长满 6 字再查。
    static func composeCaretCheckDue(
        markedLen: Int, lastCheckLen: Int
    ) -> Bool {
        lastCheckLen < 0
            || markedLen - lastCheckLen >= 6
            || markedLen < lastCheckLen
    }

    /// 折行增量 needed（243，景直测面）：
    /// 冻结/帧高取大 + 一行步长。
    static func composeFoldNeeded(
        frozenH: CGFloat, frameH: CGFloat,
        step: CGFloat, lines: Int = 1
    ) -> CGFloat {
        max(frozenH, frameH)
            + step * CGFloat(max(1, lines))
    }

    /// 折行看门狗纯判据（233，景直测面）：
    /// caret 退化（越冻结帧）或 marked 增长
    /// 超行容量即放行量测，冻结自解。
    static func composeFoldWatchdog(
        caretTop: Double, markedLen: Int,
        lastFoldLen: Int, capacity: Int
    ) -> Bool {
        caretTop < 0
            || markedLen - lastFoldLen >= capacity
    }

    /// 组字冻结高判据单点（232，景直测面）：
    /// 折行待量/无冻结值/宽变回 nil 走真量测，
    /// 同行回冻结高并记命中账。
    func composeFrozenSize(
        _ tv: UITextView, width w: CGFloat
    ) -> CGSize? {
        composeSizeFits += 1
        guard !composeFoldPending,
              composeFrozenH > 0,
              abs(w - tv.bounds.width) < 0.5
        else { return nil }
        composeFrozenHits += 1
        return CGSize(width: w, height: composeFrozenH)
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
            if self.composeFrozenH <= 0 {
                self.composeFrozenH =
                    tv.bounds.height
            }
            DiagLog.shared.log(.info,
                "EDIT compose prewarm storage="
                + "\(tv.textStorage.length) "
                + "h=\(Int(tv.bounds.height)) "
                + "src=editor-run")
        }
    }
}

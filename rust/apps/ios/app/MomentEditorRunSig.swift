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
            // 组字系统行为整替（2026-12-31）：
            // 冻结高/折行账/心跳整删后，flush
            // 只做两件事——失效固有尺寸使
            // SwiftUI 下一布局轮认系统
            // sizeThatFits 逐拍自然增高（超长
            // 自动换行认系统 TextKit 折行），
            // 与光标行底发布（系统事件回调
            // 驱动揭示，无心跳重臂）。组字期
            // 全量 handleLayout 仍 defer 至组
            // 字结束拍（221 同步重活合并保留，
            // 面层/段帧结束拍同账收敛）。
            let composing = tv.markedTextRange != nil
            if !composing {
                self.handleLayout()
            }
            if tv.bounds.width > 0 {
                tv.invalidateIntrinsicContentSize()
                self.editor?.composeMeasureGen += 1
                DiagLog.shared.logOnce(
                    "compose-measure-"
                    + "\(Int(tv.bounds.height / 26))"
                    + "-\(composing ? 1 : 0)",
                    .info,
                    "EDIT compose measure "
                    + "frameH=\(Int(tv.bounds.height.rounded())) "
                    + "marked=\(composing ? 1 : 0) "
                    + "via=system-sizeThatFits "
                    + "edit=\(self.editor?.editingBlockId ?? "nil") "
                    + "src=editor-run")
            }
            let nt0 = CFAbsoluteTimeGetCurrent()
            self.noteCaretWinBottom(tv)
            self.msNote += (CFAbsoluteTimeGetCurrent()-nt0)*1000
            self.composeFlushBypass = false
        }
    }
}

extension RunCoordinator {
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
            DiagLog.shared.log(.info,
                "EDIT compose prewarm storage="
                + "\(tv.textStorage.length) "
                + "h=\(Int(tv.bounds.height)) "
                + "src=editor-run")
        }
    }
}

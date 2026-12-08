// ── 游程文本视图（文本层原生化重构 S1/S2）──
// RunTextView（UIViewRepresentable）：一段连续
// 入游程块（或一个列表块的全部项）合一为单个
// EditorTextView——跨行/跨空行选择与复制由 UI-
// TextView 在单视图内原生提供（用户 2026-12-05
// 裁定的原生路线）。与 BlockTextView 的分工：
// 坐标/段落样式/缘饰全经 RunMap + RunStyle 单
// 点；内容派生经 InlineDerive 单点；焦点认领三
// 面（初始/请求/入窗）镜像块面同口径、目标为游
// 程成员块。布局面（段帧量测/BlockState 量测
// 回写/缘饰子视图/拾起锚注册）在文件后半的
// RunCoordinator 扩展。

import Foundation
import SwiftUI
import UIKit

struct RunTextView: UIViewRepresentable {
    var blocks: [BlockState] = []
    /// 非空 = 列表游程：成员 = 宿主的 itemStates。
    var listHost: BlockState? = nil
    var editor: EditorModel?
    var onChange: () -> Void
    var reduceMotion: Bool = false

    /// 成员恒为 blocks（列表游程由 RunRow 按嵌
    /// 套切分逐片传入 item 切片、listHost 只作
    /// 列表口径上下文）。
    var memberBlocks: [BlockState] { blocks }

    func makeCoordinator() -> RunCoordinator {
        RunCoordinator(self)
    }

    func makeUIView(context: Context) -> UITextView {
        let tv = EditorTextView()
        let coord = context.coordinator
        coord.tvRef = tv
        tv.navEditor = editor
        tv.navBlockId = memberBlocks.first?.id
        for b in memberBlocks {
            editor?.registerTV(tv, blockId: b.id)
        }
        tv.runCoordinator = coord
        installWindowClaim(tv)
        tv.isScrollEnabled = false
        tv.backgroundColor = .clear
        tv.textContainerInset = UIEdgeInsets(
            top: 2, left: 0, bottom: 2, right: 0)
        tv.linkTextAttributes = [
            .foregroundColor: T.linkBlueUI,
            .underlineStyle:
                NSUnderlineStyle.single.rawValue,
        ]
        tv.textContainer.lineFragmentPadding = 0
        tv.adjustsFontForContentSizeCategory = true
        tv.textDragInteraction?.isEnabled = false
        tv.delegate = coord
        // 游程布局委托（段面饰片段工厂）：委托为
        // 游程专属实例（携 RunDecorContext）；标签
        // 涂装为纯属性、无片段面（HT236 改判）。
        if let lm = tv.textLayoutManager {
            lm.delegate = coord.layoutDelegate
            DiagLog.shared.logOnce(
                "edit-hashtag-layout-ok", .info,
                "EDIT hashtag layout delegate=1")
        }
        tv.onLayoutSubviews = { [weak coord] in
            coord?.handleLayout()
        }
        reloadRun(tv)
        coord.lastSignature = signature()
        coord.fontEpoch = FontHub.shared.epoch
        tv.onPasteText = { [weak tv] text in
            guard let tv else { return false }
            return coord.handlePaste(text: text, tv: tv)
        }
        tv.onPasteImage = { [weak tv] data in
            guard tv != nil else { return false }
            return coord.handlePasteImage(data: data)
        }
        return tv
    }

    /// 尺寸口径（BlockTextView.sizeThatFits 同
    /// 式）：量测前强制全量布局（签名去重），按
    /// 提议宽度回内容高。
    func sizeThatFits(_ proposal: ProposedViewSize,
                      uiView tv: UITextView,
                      context: Context) -> CGSize? {
        let w = proposal.width
            ?? (UIScreen.main.bounds.width - 32)
        if let lm = tv.textLayoutManager {
            let sig = "\(Int(w))|"
                + "\(tv.textStorage.string.hashValue)"
            if context.coordinator.laidOutSig != sig {
                context.coordinator.laidOutSig = sig
                lm.ensureLayout(for: lm.documentRange)
            }
        }
        let h = tv.sizeThatFits(CGSize(
            width: w,
            height: .greatestFiniteMagnitude)).height
        return CGSize(width: w, height: h)
    }

    /// 重载门签名：成员 (id|类型|层级|版本|勾
    /// 选) 逐块拼接——结构/类型/版本/勾选任一
    /// 变即 sigChanged（118 不变量的游程形态：
    /// 持焦时亦触发整游程重建）。列表宿主版本
    /// 不入签名：项编辑的宿主版本递增是呈现面
    /// 记账（旧 ListBlockView 面）、入签名会让
    /// 键入自触发重建；项结构变更经项自身 id/
    /// 版本集变化入签名（同口径覆盖）。
    func signature() -> String {
        memberBlocks.map {
            "\($0.id)|\($0.type)|\($0.level)"
                + "|\($0.nodeVersion)"
                + "|\($0.checked ? 1 : 0)"
        }.joined(separator: ";")
    }

    /// 整游程重建单点（建场/重载门/失焦补刷三路
    /// 共用）：逐段 InlineDerive 派生（RunStyle
    /// 段落样式）+ 单 \n 分隔拼接（分隔符携前段
    /// 样式/字体、归前段段落）→ RunMap 整表重
    /// 建 + 装饰上下文刷新。
    func reloadRun(_ tv: UITextView) {
        let coord = tv.delegate as? RunCoordinator
        let members = memberBlocks
        let gap: CGFloat = listHost != nil ? 2 : 6
        coord?.runGap = gap
        // 成形记行基线（与块面 reloadContent 同
        // 义）：重建前各段在旧串中的标记段数——
        // 建串后逐段比对、变化才记 EDIT hashtag
        // form（成形时机判读面双面同名同义）。
        var marksBefore: [String: Int] = [:]
        if let oldMap = coord?.runMap, !oldMap.isEmpty {
            let old = tv.textStorage
            for seg in oldMap.segments {
                guard seg.range.location
                        + seg.range.length <= old.length
                else { continue }
                let sub = old.attributedSubstring(
                    from: seg.range)
                marksBefore[seg.block.id] =
                    HashtagTagPaint.markedRanges(
                        in: sub).count
            }
        }
        let joined = NSMutableAttributedString()
        for (i, b) in members.enumerated() {
            let style = RunStyle.paragraphStyle(
                for: b, isFirst: i == 0, gap: gap)
            let (seg, n) = InlineDerive.build(
                block: b, paragraphStyle: style)
            if b.type != "codeBlock",
               n != (marksBefore[b.id] ?? 0) {
                DiagLog.shared.log(.info,
                    "EDIT hashtag form \(b.id) "
                    + "n=\(n)")
            }
            let segM = NSMutableAttributedString(
                attributedString: seg)
            // 块内软换行子段：spacingBefore 只落
            // 首子段（RunStyle.styleWithoutBefore
            // 覆写首个 \n 之后的区间）。
            let text = b.text as NSString
            if text.length > 0 {
                let nl = text.range(of: "\n").location
                if nl != NSNotFound,
                   nl + 1 < segM.length {
                    segM.addAttribute(
                        .paragraphStyle,
                        value: RunStyle
                            .styleWithoutBefore(for: b),
                        range: NSRange(
                            location: nl + 1,
                            length: segM.length - nl - 1))
                }
            }
            joined.append(segM)
            if i < members.count - 1 {
                joined.append(NSAttributedString(
                    string: "\n",
                    attributes: [
                        .font: Marks.baseFont(for: b),
                        .foregroundColor: BlockTextView
                            .baseColorUI(for: b),
                        .paragraphStyle: style,
                    ]))
            }
        }
        tv.attributedText = joined
        coord?.runMap = RunMap.build(blocks: members)
        if let first = members.first {
            let baseColor = BlockTextView.baseColorUI(
                for: first)
            tv.font = Marks.baseFont(for: first)
            tv.textColor = baseColor
            // 键入属性按标记继承派生（Marks.typing-
            // Attributes 单点，轮3）：持焦重建（斜
            // 杠种子插入）按现行选区所在段采样，
            // 种子落点投递的选区回调同式再派生；
            // 非持焦回首段基准（落焦选区回调接管）。
            if tv.isFirstResponder,
               let caret = coord?.runMap.locate(
                   tv.selectedRange.location),
               let seg = coord?.runMap.segment(
                   forBlockId: caret.block.id) {
                tv.typingAttributes = Marks
                    .typingAttributes(
                        in: tv.textStorage,
                        selection: tv.selectedRange,
                        segment: seg.range,
                        block: caret.block,
                        baseColor: BlockTextView
                            .baseColorUI(
                                for: caret.block),
                        paragraphStyle: RunStyle
                            .paragraphStyle(
                                for: caret.block,
                                isFirst: members
                                    .first?.id
                                    == caret.block.id,
                                gap: gap))
            } else {
                tv.typingAttributes = Marks
                    .typingAttributes(for: first,
                        paragraphStyle: RunStyle
                            .paragraphStyle(for: first,
                                isFirst: true, gap: gap))
            }
        }
        coord?.refreshDecorContext()
    }

    static func dismantleUIView(
        _ tv: UITextView, coordinator: RunCoordinator
    ) {
        if let etv = tv as? EditorTextView {
            coordinator.unregisterDragRows(etv)
            for v in coordinator.edgeButtons.values {
                v.removeFromSuperview()
            }
            for v in coordinator.edgeTitles.values {
                v.removeFromSuperview()
            }
            coordinator.edgeButtons = [:]
            coordinator.edgeTitles = [:]
            etv.onLayoutSubviews = nil
            etv.runCoordinator = nil
            etv.navEditor?.unregisterTV(etv)
            etv.navEditor = nil
            etv.navBlockId = nil
        }
    }

    func updateUIView(_ tv: UITextView,
                      context: Context) {
        context.coordinator.parent = self
        let coord = context.coordinator
        coord.tvRef = tv as? EditorTextView
        if let etv = tv as? EditorTextView {
            etv.navEditor = editor
            for b in memberBlocks {
                editor?.registerTV(etv, blockId: b.id)
            }
            etv.runCoordinator = coord
            installWindowClaim(etv)
        }
        let sig = signature()
        let sigChanged = coord.lastSignature != sig
        // 初始落焦认领（块面同位：认领尝试先于内
        // 容重载，投递面 attemptInitialClaim）。
        let initialClaim = attemptInitialClaim(tv)
        // 重载门（runReloadGate，设计稿 §3.8）：
        // 内容不一致 / 签名变 / 字体代次变任一成
        // 立且非组字、且（未持焦或签名变）→ 整游
        // 程重建。签名含 nodeVersion 析取支 =
        // 118 两不变量的游程等价形态（回车拆块
        // 源块版本变 → 持焦亦重建、hashtag 派生
        // 同拍落位）。
        // 签名消费口径（fix_run_decor_todo_
        // hashtag）：签名只在「重建已落」或「内
        // 容核对无异」两态被消费——旧形态在门前
        // 无条件消费，门被组字/持焦挡下的一轮即
        // 把变更永久吞掉（此后 sigChanged 恒
        // 假、重建永不再触发，呈现冻结至下次文
        // 本变更；勾选翻转的整游程重建即此路）。
        // 被挡轮记 skip 行（同因去重）、签名留
        // 待下轮重演算重试（失焦发布即收敛）。
        let epoch = FontHub.shared.epoch
        let epochChanged = coord.fontEpoch != epoch
        let joinedText = memberBlocks.map { $0.text }
            .joined(separator: "\n")
        let contentMismatch = tv.text != joinedText
        if (contentMismatch || sigChanged || epochChanged)
            && tv.markedTextRange == nil
            && (!tv.isFirstResponder || sigChanged) {
            // 执行体收口呈现单点（fix_run_decor_
            // carrier_20261205，P-1）：锚捕获/重
            // 建/签名与代次落账经 presentFromModel
            // 单点（旧内联执行体退役）；落点投递
            // 仍归下方既有两面（聚焦认领/已持焦
            // 投递），故 deliverCaret=false。
            coord.presentFromModel(reason: "gate",
                                   deliverCaret: false)
        } else if epochChanged && tv.isFirstResponder
                    && tv.markedTextRange == nil {
            coord.fontEpoch = epoch
            if let caret = coord.runMap.locate(
                tv.selectedRange.location),
               let seg = coord.runMap.segment(
                   forBlockId: caret.block.id) {
                tv.font = Marks.baseFont(
                    for: caret.block)
                // 键入属性继承派生（Marks.typing-
                // Attributes 单点）：类别变更不丢
                // 光标处标记、基准随新档。
                tv.typingAttributes = Marks
                    .typingAttributes(
                        in: tv.textStorage,
                        selection: tv.selectedRange,
                        segment: seg.range,
                        block: caret.block,
                        baseColor: BlockTextView
                            .baseColorUI(
                                for: caret.block),
                         paragraphStyle: RunStyle
                             .paragraphStyle(
                                 for: caret.block,
                                 isFirst: memberBlocks
                                     .first?.id
                                     == caret.block.id,
                                 gap: coord.runGap))
            }
            coord.pendingFontRefresh = true
        } else if contentMismatch || sigChanged
                    || epochChanged {
            // 门被挡轮（组字中 / 持焦且变更非签
            // 名面）：变更未消费、签名不落账，下
            // 轮重演算重试；skip 记行同因去重。
            let why = tv.markedTextRange != nil
                ? "composing" : "focus"
            let skipKey = sig + "|" + why
            if coord.reloadSkipSig != skipKey {
                coord.reloadSkipSig = skipKey
                DiagLog.shared.log(.info,
                    "EDIT run reload-skip why=\(why)")
            }
        } else {
            // 无变更轮：内容核对无异、签名消费。
            coord.lastSignature = sig
        }
        // 缘饰呈现复位 + 段帧自愈（fix_run_
        // decor_todo_hashtag）：缘饰呈现与布局
        // 量测分离（纯状态变更每轮即达、不依赖
        // 布局 sig）；段帧空而成员非空时直调布
        // 局面补量（其 sig 守卫在帧空时自放行、
        // 量到即收敛）。
        coord.refreshEdgePresentations()
        if coord.segmentFrames.isEmpty,
           !coord.runMap.isEmpty,
           tv.bounds.width > 0 {
            coord.handleLayout()
        }
        // 聚焦请求消费（目标为游程成员时）。
        if !initialClaim, let ed = editor,
           let fid = ed.focusBlockId,
           coord.runMap.contains(blockId: fid),
           !tv.isFirstResponder {
            consumeFocusRequest(
                tv, ed: ed, targetId: fid,
                coordinator: coord)
        }
        // 已持焦落点投递（站立消费面，fix_run_
        // present_residuals_20261205 F-6 整替）：
        // 执行体收口协调器 deliverFocusCaret 单
        // 点（与 presentFromModel 的 op 同拍投递
        // 同语义——其 pending 支与旧内联面逐值
        // 等价、且为超集）。触发 = 意图边沿
        // （focusBlockId 较上轮所见值变化）∨
        // pendingCaretOffset 在位：旧内联面仅认
        // pending，focusBlockId-only 意图（桥
        // focusBlock / 插图落焦）在 tv 已持焦时
        // 无消费方——caret/editingBlockId 永不
        // 迁移、段级仲裁不翻面（crossline 景
        // step 8 实证）。投递账同拍更新：同一
        // 意图只投一次，用户手移光标不被后续
        // 渲染轮拽回。
        if let ed = editor,
           tv.isFirstResponder,
           let fid = ed.focusBlockId,
           coord.runMap.contains(blockId: fid),
           coord.lastFocusIntent != fid
               || ed.pendingCaretOffset != nil {
            coord.deliverFocusCaret(tv)
        }
        coord.lastFocusIntent = editor?.focusBlockId
        // 非编辑态派生刷新（T2 覆盖面）：逐段
        // repaint 对账（收敛即 nil、零写）；记行
        // 与块面 EDIT hashtag tags 同名成对。
        if tv.markedTextRange == nil,
           !tv.isFirstResponder {
            for seg in coord.runMap.segments {
                if let n = InlineDerive.repaint(
                    storage: tv.textStorage,
                    range: seg.range,
                    block: seg.block).tags {
                    DiagLog.shared.log(.info,
                        "EDIT hashtag tags "
                        + "\(seg.block.id) n=\(n)")
                }
            }
        }
    }

    // ── 聚焦认领三面（块面同口径、目标 = 成员块）──

    /// 初始落焦认领尝试（块面 attemptInitial-
    /// Claim 同构）：门开 + 意图在 + 游程含文档
    /// 首个文本块。
    @discardableResult
    private func attemptInitialClaim(
        _ tv: UITextView) -> Bool {
        guard let ed = editor,
              ed.wantsInitialFocus, ed.focusGateOpen,
              let first = ed.blocks.first(
                  where: { $0.isText }),
              memberBlocks.contains(
                  where: { $0.id == first.id })
        else { return false }
        claimInitialFocus(tv, ed: ed, target: first)
        return true
    }

    private func installWindowClaim(_ tv: UITextView) {
        guard let etv = tv as? EditorTextView
        else { return }
        etv.onDidMoveToWindow = { [weak etv] in
            guard let etv else { return }
            self.attemptInitialClaim(etv)
            self.attemptPendingFocusClaim(etv)
        }
    }

    /// 新建篇初始落焦认领（块面 claimInitial-
    /// Focus 同口径：入窗门 + 成功校验 + 有界重
    /// 试 ≤3 + CREATE 记账；落点按目标块换算）。
    private func claimInitialFocus(
        _ tv: UITextView, ed: EditorModel,
        target: BlockState) {
        if tv.isFirstResponder {
            ed.wantsInitialFocus = false
            return
        }
        guard tv.window != nil else { return }
        let ok = tv.becomeFirstResponder()
        if ok {
            ed.wantsInitialFocus = false
            ed.recordCreateClaim(
                ok: true, inWindow: tv.window != nil)
            ed.logCreateFocusTiming()
            deliverCaret(tv, ed: ed, target: target,
                         clearPending: true)
        } else {
            ed.createClaimAttempts += 1
            if ed.createClaimAttempts >= 3 {
                ed.wantsInitialFocus = false
                ed.recordCreateClaim(
                    ok: false, inWindow: tv.window != nil)
            } else {
                DispatchQueue.main.async { [weak tv] in
                    guard let tv, ed.wantsInitialFocus
                    else { return }
                    self.claimInitialFocus(
                        tv, ed: ed, target: target)
                }
            }
        }
    }

    /// 聚焦请求认领单点（块面 consumeFocus-
    /// Request 同口径：入窗门、成功才投落点、
    /// 失败记 EDIT focus claim 行并有界重试、耗
    /// 尽清请求；意图退役归 didBeginEditing）。
    private func consumeFocusRequest(
        _ tv: UITextView, ed: EditorModel,
        targetId: String, coordinator: RunCoordinator
    ) {
        guard let target = memberBlocks.first(
            where: { $0.id == targetId }) else { return }
        if coordinator.focusClaimFor != targetId {
            coordinator.focusClaimFor = targetId
            coordinator.focusClaimAttempts = 0
        }
        guard tv.window != nil else { return }
        let ok = tv.becomeFirstResponder()
        coordinator.focusClaimAttempts += 1
        let attempt = coordinator.focusClaimAttempts
        DiagLog.shared.log(.trace,
            "EDIT focus claim \(targetId) "
            + "ok=\(ok ? 1 : 0) try=\(attempt) "
            + "gate=\(tv.isSelectable ? 1 : 0)")
        guard ok else {
            if attempt >= 3 {
                coordinator.focusClaimFor = nil
                coordinator.focusClaimAttempts = 0
                ed.focusClaimExhausted(
                    blockId: targetId, via: "run")
                return
            }
            DispatchQueue.main.async { [weak tv] in
                guard let tv,
                      ed.focusBlockId == targetId,
                      !tv.isFirstResponder
                else { return }
                self.consumeFocusRequest(
                    tv, ed: ed, targetId: targetId,
                    coordinator: coordinator)
            }
            return
        }
        coordinator.focusClaimFor = nil
        coordinator.focusClaimAttempts = 0
        deliverCaret(tv, ed: ed, target: target,
                     clearPending: true)
        DispatchQueue.main.async {
            ed.pendingSelectionLength = 0
        }
    }

    /// 落点投递（块内字符口径 → 游程偏移换算单
    /// 点）：pendingCaretOffset 优先、focus-
    /// CaretEnd 次之、默认块首；选长同投。
    private func deliverCaret(
        _ tv: UITextView, ed: EditorModel,
        target: BlockState, clearPending: Bool) {
        guard let coord = tv.delegate as? RunCoordinator,
              let seg = coord.runMap.segment(
                  forBlockId: target.id)
        else { return }
        let text = target.text
        let caretChar: Int
        if let off = ed.pendingCaretOffset {
            caretChar = min(off, text.count)
            if clearPending {
                DispatchQueue.main.async {
                    ed.pendingCaretOffset = nil
                }
            }
        } else if ed.focusCaretEnd {
            caretChar = text.count
        } else {
            caretChar = 0
        }
        let caret = seg.range.location
            + EditorModel.utf16Offset(
                text: text, charOffset: caretChar)
        let selEnd = seg.range.location
            + EditorModel.utf16Offset(
                text: text,
                charOffset: min(
                    caretChar + ed.pendingSelectionLength,
                    text.count))
        tv.selectedRange = NSRange(
            location: caret, length: selEnd - caret)
    }

    private func attemptPendingFocusClaim(
        _ tv: UITextView) {
        guard let ed = editor,
              let fid = ed.focusBlockId,
              memberBlocks.contains(
                  where: { $0.id == fid }),
              !tv.isFirstResponder,
              let coordinator = tv.delegate
                as? RunCoordinator
        else { return }
        consumeFocusRequest(
            tv, ed: ed, targetId: fid,
            coordinator: coordinator)
    }
}

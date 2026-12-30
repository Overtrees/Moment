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
    // 外观失效（fix_ios_formula_trait_flash）：
    // 游程串内原子面为烘焙色图，colorScheme 入
    // 重载签名使切换经既有重载门整串重建（组字
    // 守卫/落点保全同门），不另设 trait 通道。
    @Environment(\.colorScheme) private var colorScheme

    /// 成员恒为 blocks（列表游程由 RunRow 按嵌
    /// 套切分逐片传入 item 切片、listHost 只作
    /// 列表口径上下文）。
    var memberBlocks: [BlockState] { blocks }

    func makeCoordinator() -> RunCoordinator {
        RunCoordinator(self)
    }

    func makeUIView(context: Context) -> UITextView {
        // 行物化判别桶（289）：建场全程入桶，
        // 与 runReload/ensureLayout 嵌套包含。
        let matStamp = ScrollPerfBuckets.stamp()
        defer {
            ScrollPerfBuckets.addStamp(
                "rowMaterialize", since: matStamp)
        }
        let tv = EditorTextView()
        let coord = context.coordinator
        coord.tvRef = tv
        tv.navEditor = editor
        tv.navBlockId = memberBlocks.first?.id
        for b in memberBlocks {
            editor?.registerTV(tv, blockId: b.id)
        }
        // accessory 承载认领（G 线，与块面同
        // 单点，开关关恒摘零残留）。
        EditorAccessoryHost.attach(tv, editor: editor)
        tv.runCoordinator = coord
        installWindowClaim(tv)
        tv.isScrollEnabled = false
        // 抗压缩降级（284 外查）：缺省 750 高
        // 于栏宽协商、整行固有宽劫持分栏；
        // 宽恒认提议、同意被栏宽挤压折行。
        tv.setContentCompressionResistancePriority(
            .defaultLow, for: .horizontal)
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
        tv.textStorage.delegate = coord
        coord.attrShadow = RunLayoutSig.shadow(
            tv.textStorage)
        // 游程布局委托（段面饰片段工厂）：委托为
        // 游程专属实例（携 RunDecorContext）；标签
        // 涂装为纯属性、无片段面（HT236 改判）。
        // 235 补移植：自定义片段只绘列表标记，
        // 非列表游程不装委托——TK2 整段片段逐
        // 键重排+重绘（243 真机 storage≈5200
        // lag=1/2 残留），自研片段子类再叠一层
        // draw 分发；非列表认系统片段。列表面
        // refreshDecorContext 同步装卸。
        if let lm = tv.textLayoutManager {
            lm.delegate = listHost == nil
                ? nil : coord.layoutDelegate
            DiagLog.shared.logOnce(
                "edit-hashtag-layout-ok", .info,
                "EDIT hashtag layout delegate=1 src=editor-hashtag")
        }
        tv.onLayoutSubviews = { [weak coord] in
            coord?.handleLayout()
        }
        coord.presentingFromModel = true
        reloadRun(tv)
        coord.presentingFromModel = false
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
        tv.onCopyRuns = { attr, range in
            coord.copyRuns(attr, range: range)
        }
        tv.onSelectAllScope = { tv in
            coord.selectAllScope(tv: tv)
        }
        tv.onPasteInlines = { [weak tv] children in
            guard let tv else { return false }
            return coord.handlePasteInlines(
                children: children, tv: tv)
        }
        tv.onPasteBlocks = { [weak tv] nodes in
            guard let tv else { return false }
            return coord.handlePasteBlocks(
                nodes: nodes, tv: tv)
        }
        return tv
    }

    /// 尺寸口径（BlockTextView.sizeThatFits 同
    /// 式）：量测前强制全量布局（签名去重），按
    /// 提议宽度回内容高。
    func sizeThatFits(_ proposal: ProposedViewSize,
                      uiView tv: UITextView,
                      context: Context) -> CGSize? {
        let w = RunLayoutSig.proposalWidth(
            proposal.width, boundsW: tv.bounds.width)
        // 波0 零写：组字期恒回冻结高零量测
        // （档1 全冻；档2 flush 算术涨高后
        // 本面只读冻结高）。
        if tv.markedTextRange != nil,
           ComposeZeroWriteGate.mode > 0,
           let etv = tv as? EditorTextView {
            if etv.compose.frozenH <= 0 {
                etv.compose.frozenH = tv.bounds.height
                etv.compose.frozenW = w
            }
            ComposeProtoLedger.blocked("measure")
            return CGSize(width: w,
                          height: etv.compose.frozenH)
        }
        // 组字量测冻结（232 成本账）：textGen 逐
        // 键 bump 使签名恒 miss，SwiftUI 布局轮
        // 逐键问高即逐键 ensureLayout(全文)+全文
        // 量测（231 真机同行 lag=1/2 持续、折行
        // 拍外无发布，占用在此）。同行高恒不变：
        // 组字期恒回冻结高零量测，flush 折行拍
        // 置 foldPending 放行一次真量测并更新冻
        // 结高；首问无冻结值走真量测播种。
        if tv.markedTextRange != nil,
           let frozen = context.coordinator
            .composeFrozenSize(tv, width: w) {
            return frozen
        }
        var sigKey = ""
        if let lm = tv.textLayoutManager {
            let sig = RunLayoutSig.make(
                width: w, height: 0,
                textHash: context.coordinator.textGen,
                style: tv.traitCollection
                    .userInterfaceStyle.rawValue,
                attrGen: context.coordinator.attrGen,
                epoch: FontHub.shared.epoch)
            sigKey = sig
            if context.coordinator.sizeLayoutSig != sig {
                context.coordinator.sizeLayoutSig = sig
                ScrollPerfBuckets.measure(
                    "ensureLayout") {
                    lm.ensureLayout(
                        for: lm.documentRange)
                }
            }
            // 问高回存值（234 补移植）：签名命中
            // 零量测。
            if RunLayoutSig.sizeCacheHit(
                sig: sig,
                cachedSig: context.coordinator
                    .sizeCacheSig,
                cachedH: context.coordinator
                    .sizeCacheH) {
                context.coordinator.sizeCacheHits += 1
                return CGSize(
                    width: w,
                    height: context.coordinator
                        .sizeCacheH)
            }
        }
        // 量测认系统（224 整替，用户裁定系统
        // 收敛）：删 222/223 空段钳高/持焦量测
        // 支与 224 下限补丁——空段呈现钳制只归
        // 段样式（reload clampE，持焦恒不钳），
        // 帧高恒 UITextView 系统量测，组字 marked
        // 增长系统量测随行高。异常矮高必记行
        // （R53 写者点+输入真值，键含状态桶防
        // 去重吞异常拍）。
        // 末段面底内距入高（294 真机 callout
        // 底角平角根治）：面底内距只经末段
        // paragraphSpacing 承载，末段段后距无
        // 后续段落不入 TextKit 内容高（与首段
        // spacingBefore 被吞同族，首段已认
        // inset.top 补偿）；面层底 = 段帧底 +
        // padV，tv 高不补即面底越界 padV −
        // inset.bottom（callout 10pt），被
        // RunRow .clipped() 切成平角、正文贴
        // 底。回高补末段 bottomPad 使 tv 高与
        // 段盒 Σ 账（末盒底 = 段帧底 +
        // bottomPad + inset.bottom）恒等，面底
        // 落界内余 inset.bottom；补量在冻结/
        // 缓存写侧之前同账，末段无面 bottomPad
        // =0 零变化。
        let h = tv.sizeThatFits(CGSize(
            width: w,
            height: .greatestFiniteMagnitude)).height
            + (memberBlocks.last.map(
                RunStyle.bottomPad) ?? 0)
        // 冻结写侧宽守卫（283）：探宽/nil 提议
        // 量测不写冻结账，只栏宽（≈bounds 宽）
        // 量测播种，防异宽高污染帧高跳变。
        if tv.markedTextRange != nil,
           abs(w - tv.bounds.width) < 0.5 {
            (tv as? EditorTextView)?.compose.frozenH = h
            (tv as? EditorTextView)?.compose.frozenW = w
            (tv as? EditorTextView)?.compose
                .foldPending = false
        }
        if !sigKey.isEmpty {
            context.coordinator.sizeCacheSig = sigKey
            context.coordinator.sizeCacheH = h
        }
        if tv.isFirstResponder, h < 32 {
            DiagLog.shared.logOnce(
                "run-measure-short-\(memberBlocks.first?.id ?? "")"
                + "-\(Int(h.rounded()))"
                + "-\(editor?.editingBlockId ?? "nil")"
                + "-\(tv.markedTextRange != nil ? 1 : 0)",
                .info,
                "EDIT run measure branch=short "
                + "seg=\(memberBlocks.first?.id ?? "-") "
                + "h=\(Int(h.rounded())) "
                + "storage=\(tv.textStorage.length) "
                + "marked=\(tv.markedTextRange != nil ? 1 : 0) "
                + "focus=\(editor?.focusBlockId ?? "nil") "
                + "edit=\(editor?.editingBlockId ?? "nil") "
                + "src=editor-run")
        }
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
        // 空段钳制是焦点的函数（光标手感线）：
        // 签名不含焦点致点按进空段永不重建、
        // clampE 不重演算。空段成员附焦点命中
        // 标记，进/出空段 sig 变触发重建。
        (colorScheme == .dark ? "dark;" : "light;")
            + memberBlocks.map { b in
            "\(b.id)|\(b.type)|\(b.level)"
                + "|\(b.nodeVersion)"
                + "|\(b.checked ? 1 : 0)"
                + (b.type == "paragraph"
                   && b.text.isEmpty
                   ? "|f\(editor?.focusBlockId == b.id || editor?.editingBlockId == b.id ? 1 : 0)"
                   : "")
        }.joined(separator: ";")
    }

    /// 整游程重建单点（建场/重载门/失焦补刷三路
    /// 共用）：逐段 InlineDerive 派生（RunStyle
    /// 段落样式）+ 单 \n 分隔拼接（分隔符携前段
    /// 样式/字体、归前段段落）→ RunMap 整表重
    /// 建 + 装饰上下文刷新。
    func reloadRun(_ tv: UITextView) {
        let reloadStamp = ScrollPerfBuckets.stamp()
        defer {
            ScrollPerfBuckets.addStamp(
                "runReload", since: reloadStamp)
        }
        let coord = tv.delegate as? RunCoordinator
        let members = memberBlocks
        // 游程首段文档上行账（胶囊首插盖上行根
        // 治）：首成员非文档首块即有上行，有面段
        // 顶距按非首段补齐。
        let runHasPrev = editor.map {
            $0.blocks.first?.id != members.first?.id
        } ?? false
        // TK2 首段 paragraphSpacingBefore 被吞
        // （slashseq 量测 segY=2、面顶盖上行实
        // 证）：游程首段有面且有上行时，顶距账
        // 改落 textContainerInset.top（topPad+
        // faceRowGapExtra，容器 gap 另计），面顶
        // 距上行与非首段/预览同量级；其余恒 2。
        if runHasPrev, let first = members.first,
           RunStyle.editFace(first) != nil {
            tv.textContainerInset.top = 2
                + RunStyle.topPad(first)
                + RunStyle.faceRowGapExtra
        } else {
            tv.textContainerInset.top = 2
        }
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
            // 聚焦空段不钳行高（2026-12-12 真机
            // 回车第二行输入抖动）：钳 10pt 的空段
            // 首字落入即跳 33pt 行盒、字形下移；
            // 聚焦段恒正常行盒，首字零跳变。非聚
            // 焦空段钳制口径不变（标题留白根治）。
            let clampE = editor?.focusBlockId != b.id
                && editor?.editingBlockId != b.id
            if b.type == "paragraph", b.text.isEmpty {
                DiagLog.shared.logOnce(
                    "run-clamp-\(b.id)-\(clampE ? 1 : 0)",
                    .info,
                    "EDIT run clamp seg=\(b.id) "
                    + "clampE=\(clampE ? 1 : 0) "
                    + "focus=\(editor?.focusBlockId ?? "nil") "
                    + "edit=\(editor?.editingBlockId ?? "nil") "
                    + "storage=\(tv.textStorage.length) "
                    + "src=editor-run")
            }
            let style = RunStyle.paragraphStyle(
                for: b, isFirst: i == 0, gap: gap,
                clampEmpty: clampE,
                hasPrev: runHasPrev)
            let (seg, n) = InlineDerive.build(
                block: b, paragraphStyle: style,
                dark: colorScheme == .dark)
            if b.type != "codeBlock",
               n != (marksBefore[b.id] ?? 0) {
                DiagLog.shared.log(.info,
                    "EDIT hashtag form \(b.id) "
                    + "n=\(n)")
            }
            let segM = NSMutableAttributedString(
                attributedString: seg)
            // 段样式落串单点（与活存储 didChange
            // 同步共用，软换行子段口径同源）。
            RunStyle.applySegmentStyle(
                to: segM,
                range: NSRange(location: 0,
                               length: segM.length),
                for: b, isFirst: i == 0, gap: gap,
                hasPrev: runHasPrev,
                clampEmpty: clampE)
            joined.append(segM)
            if i < members.count - 1 {
                joined.append(NSAttributedString(
                    string: "\n",
                    attributes: [
                        .font: Marks.baseFont(for: b),
                        .foregroundColor: BlockTextView
                            .baseColorUI(for: b),
                        // 分隔符恒未钳样式（286）：
                        // 空段钳制落分隔符会被落焦
                        // 组字 marked 继承压缩行高。
                        .paragraphStyle: RunStyle
                            .paragraphStyle(
                                for: b, isFirst: i == 0,
                                gap: gap,
                                clampEmpty: false,
                                hasPrev: runHasPrev),
                    ]))
            }
        }
        // tv.font/textColor 必须先于 attributedText
        // 赋值：UIKit 在 attributedText 在位时设
        // font 会把该字体覆写整串（2026-12-09 实
        // 证：标题首段游程全段变标题字号、常规首
        // 段游程粗体标记被抹——种子指南/音乐篇大
        // 字与粗体无效同根）。整串字体真值只认
        // InlineDerive 逐段派生。
        if let first = members.first {
            tv.font = Marks.baseFont(for: first)
            tv.textColor = BlockTextView.baseColorUI(
                for: first)
        }
        tv.attributedText = joined
        coord?.runMap = RunMap.build(blocks: members)
        if let first = members.first {
            // 并集：持焦重建按光标段刷新（标记
            // 继承在刷新单点内），非持焦回首段
            // 基准（落焦选区回调接管）。
            if tv.isFirstResponder,
               let caret = coord?.runMap.locate(
                   tv.selectedRange.location) {
                coord?.refreshTypingAttributes(
                    tv, for: caret.block,
                    reason: "reload")
            } else {
                coord?.refreshTypingAttributes(
                    tv, for: first, reason: "reload")
            }
        }
        coord?.builtAtomCap = InlineAtomFace.cap(
            textWidth: members.first?.rowW ?? 0)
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
            EditorAccessoryHost.detach(etv)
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
            EditorAccessoryHost.attach(
                etv, editor: editor)
            etv.runCoordinator = coord
            installWindowClaim(etv)
        }
        // 230：组字期 updateUIView 最小更新——
        // 签名拼接/joinedText/tv.text 全文比对
        // 逐渲染轮 O(n)，组字中结构恒不变（重
        // 载门本就组字挡下），整段跳过、结束拍
        // 首轮全量收敛。持焦组字无认领/投递面。
        if tv.markedTextRange != nil { return }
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
                // 不设 tv.font：attributedText 在位
                // 时赋值覆写整串字体（见 reloadRun
                // 注）；新档基准经 typingAttributes
                // 达键入面、整串重建走 pendingFont-
                // Refresh 失焦补刷。
                coord.refreshTypingAttributes(
                    tv, for: caret.block,
                    reason: "epoch")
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
                    "EDIT run reload-skip why=\(why) src=editor-run")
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
            deliverCaret(tv, ed: ed, target: target)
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
            where: { $0.id == targetId }) else {
            DiagLog.shared.log(.warn,
                "EDIT focus claim skip \(targetId) "
                + "why=non-member src=editor-focus")
            return
        }
        if coordinator.focusClaimFor != targetId {
            coordinator.focusClaimFor = targetId
            coordinator.focusClaimAttempts = 0
        }
        // 未入窗静默留账（与块面 consumeFocus-
        // Request 同口径）：新游程视图 update 先于
        // 入窗是构造常态（斜杠插块拆游程），请求
        // 不清、尝试不计、不记行，交付由入窗钩
        // attemptPendingFocusClaim 因果驱动；旧形
        // 态每插块刷 warn（2026-12-26 真机 8 次，
        // 同秒入窗认领全 ok=1）属噪声非异常。
        guard tv.window != nil else { return }
        DiagLog.shared.crumb(
            "EDIT focus claim-step \(targetId) pre")
        let ok = tv.becomeFirstResponder()
        DiagLog.shared.crumb(
            "EDIT focus claim-step \(targetId) ok=\(ok ? 1 : 0)")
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
        deliverCaret(tv, ed: ed, target: target)
    }

    /// 落点投递（认领面）：本体认模型单点
    /// （线H F7），本面只供游程坐标换算与
    /// typing 刷新；意图退役归 didBegin。
    private func deliverCaret(
        _ tv: UITextView, ed: EditorModel,
        target: BlockState) {
        guard let coord = tv.delegate as? RunCoordinator,
              let seg = coord.runMap.segment(
                  forBlockId: target.id)
        else { return }
        ed.deliverCaretIntent(
            tv: tv, block: target, via: "claim",
            retireFocus: false,
            rangeFor: { caretChar, selEndChar in
                let loc = seg.range.location
                    + EditorModel.utf16Offset(
                        text: target.text,
                        charOffset: caretChar)
                let endLoc = seg.range.location
                    + EditorModel.utf16Offset(
                        text: target.text,
                        charOffset: selEndChar)
                return NSRange(
                    location: loc,
                    length: max(0, endLoc - loc))
            },
            refreshTyping: {
                coord.refreshTypingAttributes(
                    tv, for: target, reason: "deliver")
            })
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

// ── 游程协调器（文本层原生化重构 S1/S3）──
// RunTextView 的 UITextViewDelegate：与块协调器逐支同构，坐标经 RunMap 单点换算。
// 块内变更走块协调器同支（撤销检查点+原生放行、didChange 同步+派生重涂）；
// 结构键调 EditorModel 既有结构 op 单点；跨段变更走 replaceRunSpan 单点。
// 选区/焦点面：editingBlockId 由光标归属派生；点按/长按
// 全认系统单写者（259），拾起仲裁归 pickupAllowed 注册面。
import Foundation
import SwiftUI
import UIKit

final class RunCoordinator: NSObject,
    UITextViewDelegate {

    var parent: RunTextView
    /// 重载门签名（成员逐块拼接+字体代次）：runReloadGate 单点消费。
    var lastSignature = ""
    var fontEpoch = -1
    /// 持焦期间类别变更的待补重建旗（块协调器同名同义）。
    var pendingFontRefresh = false
    /// 聚焦请求认领账（换目标归零、成功/耗尽同清）。
    var focusClaimFor: String?
    var focusClaimAttempts = 0
    /// 落焦意图投递账（fix_run_present_residuals_20261205 F-6）：updateUIView上轮所见 focusBlockId 值——已持焦投递面以「意
    /// 图值变化」为边沿触发（同一意图只投一次，防投递后用户手移光标被后续渲染轮拽回；新意图换值即再投）。
    var lastFocusIntent: String?
    /// 组字在途旗（块协调器同名单点语义）。
    var wasComposing = false
    /// 组字期布局/光标发布合并 defer 账（221，
    /// 调度单点 scheduleComposeFlush 见 RunSig）。
    var composeFlushScheduled = false; var composeFlushBypass = false
    var lastComposeCaretTop = -1.0; var textGen = 0 // 230
    /// 组字量测冻结+成本账（232）：同行回冻结高零量测、折行放行一次；计数供结束决策行。
    var composeFrozenH: CGFloat = -1; var composeFoldPending = false
    var composeKeys = 0; var composeSizeFits = 0
    var composeFrozenHits = 0; var composeFolds = 0
    var composeFoldMarkedLen = 0 // 233 看门狗账
    var msCaret=0.0; var msMeasure=0.0; var msNote=0.0 // 243 flush 子段账（239 机制移植）
    var composeCaretCheckLen = -1 // 243 caretRect 降频账
    // 245 补移植账：234 问高/body、236 预热、238 分段。
    var sizeCacheSig = ""; var sizeCacheH: CGFloat = -1; var sizeCacheHits = 0
    var composeBody0 = 0; var composePub0 = 0; var composeRound = 0; var prewarmDone = false; var lastMarkedStart = 0; var lastMarkedLen = 0; var lastMarkedStorageLen = 0 // 250 提交拍 caret 校正账（RunSig）
    var composeMaxLag = 0 // 258 本轮组字 lag 峰值（提交拍 caret 重断言判据）
    var msMarked=0.0; var msStorage=0.0; var msChange=0.0; var msSel=0.0; var msFlush=0.0; var msDraw=0.0; var nAttrOnly=0
    var selSpanSig = "" // 选区行跨度记行签名
    let inputMeter = InputLatencyMeter()
    /// 已做全量布局的文本签名（量测去重，块协调
    /// 器 laidOutSig 同口径）。
    var laidOutSig = ""
    /// sizeThatFits 全量布局去重签名（与布局面laidOutSig 分账：旧共享一账两格式互覆，present 同拍旧高度量测后签名命中、面帧截断不重算——公式/代码空骨架面
    /// 只裹首行真机实证）。
    var sizeLayoutSig = ""
    /// 属性代次（线X 项7）：storage delegate 在字体/
    /// 段落样式直写时 bump，入布局签名；量测计数供
    /// 景负对照（纯颜色 repaint 不得增）。
    var attrGen = 0
    var layoutMeasureCount = 0
    var attrShadow: [RunLayoutSig.AttrRun] = []
    /// 编辑面几何记行签名（面高变化才记，量测
    /// 判读整段包裹）。
    var faceLogSig = ""; var builtAtomCap: CGFloat = -1 // 建串时原子封顶（文宽变重建判据）
    /// 游程映射（RunTextView.reloadRun 整表重
    /// 建、didChange 增量平移——双路维护见设计
    /// 稿 §三.2）。
    var runMap = RunMap()
    /// 段间基距（顶层 6 / 列表 2，reloadRun 按
    /// 宿主有无喂入）：段盒换算的相邻差口径。
    var runGap: CGFloat = 6
    /// 段帧（文本视图坐标系，布局面喂入）：缘饰
    /// 子视图定位 / 拾起命中帧 / BlockState 量测
    /// 回写的共同读面。
    var segmentFrames: [String: CGRect] = [:]
    /// 段首行字形中心 y（文本视图坐标系，布局面与段帧同遍喂入）：待办勾选钮的纵向锚单点读面（fix_native_123_verdicts_20261205件 4——锚对象 = 首行字
    /// 形中心，非段帧并集中点：并集含全段行距分配、多行段系统性偏移，F-4 段帧中心锚装机未达位）。
    var segmentFirstLineCenters: [String: CGFloat] = [:]
    /// 待办锚判读记行闩（首达帧每钮记一行
    /// glyph/btn/segmid 三值、装机读数定锚真值）。
    var todoAnchorLogged = false
    /// 段盒（文本视图坐标系）：段帧 + 间距账换
    /// 算出的行盒等价矩形（顶/高）——量测回写与
    /// 拾起命中帧的共同读面（布局面整表重算）。
    var segmentBoxes: [String: (top: CGFloat,
                                height: CGFloat)] = [:]
    /// 游程布局委托（段面饰的片段工厂）：make-
    /// UIView 安装、refreshDecorContext
    /// 喂上下文。
    let layoutDelegate = RunLayoutDelegate()
    /// 已向 DragPressEngine 注册的成员 id 集
    /// （成员变更时差分注销）。
    var registeredDragIds: Set<String> = []
    /// 滚动视图级手势引擎（拾起 + 三指撤销/提示条）是否已在本游程的祖先滚动视图上武装绑定：首帧布局可能早于入窗（windownil 时 registerDragRows 早退），签名
    /// 去重后不再重试即整页手势面静默缺席——未武装时 handleLayout 每拍重试注册（入窗后首拍即达位，武装后零扰）。
    var gestureEnginesArmed = false
    /// 缘饰子视图池（待办勾选钮 / 提示标题行，
    /// 按块 id 持有、布局面复位）。
    var edgeButtons: [String: UIButton] = [:]
    var edgeTitles: [String: UIView] = [:]
    /// 编辑面层池（公式/代码/引用/callout 整
    /// 段一层，布局面复位；fix_ios_formula_
    /// edit_box 整替逐片段绘面）。
    var faceLayers: [String: CALayer] = [:]
    weak var tvRef: EditorTextView?
    /// 重载门 skip 记行去重签名（fix_run_decor_
    /// todo_hashtag：同因 skip 只记一行、新签名
    /// 再记）。
    var reloadSkipSig = ""
    var presentingFromModel = false // 呈现期选区扰动不派生会话（fix_ios_sel_pingpong，断乒乓环）
    /// 布局面 Diag 闩（首帧记行 / 空帧记行，
    /// fix_run_decor_todo_hashtag）。
    var layoutFirstLogged = false
    var layoutEmptyLogged = false

    /// 原生放行编辑的待同步账（shouldChange 放行支记、didChange 消费）：块内编辑恒被分诊限定在单块内，故同步只需 (块, 块内区间, 替换文本) 三元组。
    struct PendingEdit {
        var blockId: String
        var range: NSRange
        var replacement: String
    }
    var pendingEdit: PendingEdit?

    init(_ p: RunTextView) { parent = p }

    deinit { inputMeter.invalidate() }

    var editor: EditorModel? { parent.editor }
    var members: [BlockState] { parent.memberBlocks }
    var listHost: BlockState? { parent.listHost }

    /// 输入属性刷新单点（fix_ios_rhythm_scroll
    /// 20261208）：按光标段基准投字体/色/段落样
    /// 式（spacingBefore 含段间基距、首段为 0）。
    /// 程序化 selectedRange 落点不触发
    /// textViewDidChangeSelection——旧形态只在选
    /// 区回调刷新，回车拆块落新段后 typing-
    /// Attributes 残留上一段样式：首段回车新行
    /// 缺段间 6（步长 33 vs 正 39）、下次回车整
    /// 游程重建补齐时该行下移 6；反向残留则步
    /// 长 45。全部落点面（deliverFocusCaret/
    /// deliverCaret/选区回调/重涂/字体代次/重建）
    /// 共用本单点，落点即刷新、不靠回调。
    func refreshTypingAttributes(
        _ tv: UITextView, for block: BlockState,
        reason: String = "selection"
    ) {
        let isFirst = members.first?.id == block.id
        // 空段钳制不入 typing（RunStyle 注）：
        // 键入/组字恒未钳节奏样式。
        let style = RunStyle.paragraphStyle(
            for: block, isFirst: isFirst, gap: runGap,
            clampEmpty: false,
            hasPrev: editor.map {
                $0.blocks.first?.id
                    != members.first?.id
            } ?? false)
        // 并集：持焦且光标归属本段时按标记继承
        // 派生（清单批轮3，种子替换续打保标记）；
        // 其余回段基准。段落样式恒 rhythm 单点
        // （caret 步长根治），两机制同投不互斥。
        if tv.isFirstResponder,
           runMap.locate(tv.selectedRange.location)?
               .block.id == block.id,
           let seg = runMap.segment(
               forBlockId: block.id) {
            tv.typingAttributes = Marks
                .typingAttributes(
                    in: tv.textStorage,
                    selection: tv.selectedRange,
                    segment: seg.range, block: block,
                    baseColor: BlockTextView
                        .baseColorUI(for: block),
                    dark: tv.traitCollection.userInterfaceStyle == .dark,
                    paragraphStyle: style)
        } else {
            tv.typingAttributes = Marks
                .typingAttributes(for: block,
                    paragraphStyle: style)
        }
        if reason != "selection" {
            DiagLog.shared.log(.trace,
                "EDIT caret typing \(block.id) "
                + "first=\(isFirst ? 1 : 0) "
                + "via=\(reason)")
        }
    }

    /// 光标行底窗位刷新单点：滚动跟随的判据量。
    /// 回车拦截不走 didChange、程序化落点不触
    /// 发选区回调，旧形态只在 didChange 的
    /// refreshSlash 更新——连续回车时 caretWin-
    /// Bottom 陈旧、跟随迟滞数行才滚（模拟器量
    /// 测光标沉胶囊后 6 回车才动）。落点面与
    /// present 尾同拍调用本单点。
    func noteCaretWinBottom(_ tv: UITextView) {
        // 组字期 defer（221，RunSig 调度注）。
        if tv.markedTextRange != nil,
           !composeFlushBypass {
            scheduleComposeFlush()
            return
        }
        guard let ed = editor, tv.window != nil,
              let end = tv.position(
                from: tv.beginningOfDocument,
                offset: tv.selectedRange.location
                    + tv.selectedRange.length)
        else { return }
        let rect = tv.convert(
            tv.caretRect(for: end), to: nil)
        // 单点喂入（同值不发布防 body 环，见
        // EditorModel.noteCaretRect 注）。
        ed.noteCaretRect(rect)
    }

    // ── 会话面 ─────────────────────────────────

    func textViewDidBeginEditing(_ tv: UITextView) {
        guard let ed = editor else { return }
        let caret = runMap.locate(tv.selectedRange.location)
        // 会话归属认意图/既有编辑段优先（线G）：sel 陈旧 0 时 locate 落首段，防持焦转移拽首行。
        var intentBid: String? = nil
        if let fid = ed.focusBlockId,
           runMap.contains(blockId: fid) { intentBid = fid }
        if intentBid == nil, let eid = ed.editingBlockId,
           runMap.contains(blockId: eid) { intentBid = eid }
        let bid = intentBid ?? caret?.block.id
            ?? members.first?.id ?? ""
        DiagLog.shared.log(.trace,
            "EDIT focus begin \(bid)")
        ed.noteFocusSessionBegan(bid)
        // 聚焦意图退役单点（块面同口径）：意图指
        // 向本游程任一成员即在此退役。
        if let fid = ed.focusBlockId,
           runMap.contains(blockId: fid) {
            ed.focusBlockId = nil
        }
        ed.selectedBlockId = nil
        // 焦点转移关斜杠面板（块面同口径）：会话
        // 属本游程外块即整关；属本游程他段由选区
        // 路 selectionOnly 判定收口。
        if let open = ed.slashBlockId,
           !runMap.contains(blockId: open) {
            ed.invalidateSlashSession(
                reason: "focusMovedBlock")
        }
        prewarmColdPath(tv) }

    func textViewDidEndEditing(_ tv: UITextView) {
        inputMeter.flush()
        guard let ed = editor else { return }
        // 失焦收口与块面 TextCoordinator.didEnd-
        // Editing 同序同口径：撤销聚焦请求 → 字
        // 体待补呈现 → MD leave 记行 → 清
        // editing → 物化尾随段。旧形态只清
        // editing：游程面 MD 段失焦转预览无
        // leave 行（与 branch 行不成对、失焦链
        // 不可判读）、尾随空段不物化（块级预览
        // 段后无落点段，唯开篇/块面失焦才补）。
        let eid = ed.editingBlockId.flatMap {
            runMap.contains(blockId: $0) ? $0 : nil
        }
        if let eid {
            ed.revokePendingFocusRequest(
                target: eid, via: "endEditing")
        }
        if pendingFontRefresh {
            // 呈现单点收口（fix_run_decor_
            // carrier）：重建 + 签名/代次落账经
            // presentFromModel 单点（旧内联形态
            // 退役，P-1）。
            presentFromModel(reason: "font",
                             deliverCaret: false)
        }
        // 失焦派生对账兜底：字面派生恒涂（轮4），
        // 标签/行内标记键入同拍已成形，本面只补
        // 漏（段集未变 repaint 空转不记行）。
        for seg in runMap.segments
        where seg.block.type != "codeBlock" {
            if let n = InlineDerive.repaint(
                storage: tv.textStorage,
                range: seg.range,
                block: seg.block).tags {
                DiagLog.shared.log(.info,
                    "EDIT hashtag commit-form "
                    + "\(seg.block.id) n=\(n) "
                    + "via=endEditing src=editor-hashtag")
            }
        }
        if let eid, ed.focusBlockId == eid {
            DiagLog.shared.log(.info,
                "EDIT md transfer hold \(eid) src=editor-md")
        } else if let eid {
            // 仅 MD 段记（常态段落不入账、噪音
            // 有界，块面同守卫）；物化不分型别
            // （块面同：editing 属本面即补一趟、
            // 幂等）。
            if let block = runMap.segment(
                   forBlockId: eid)?.block,
               ed.mdKind(for: block) != "none" {
                DiagLog.shared.log(.info,
                    "EDIT md leave \(eid)" + " src=editor-run")
            }
            ed.endEditingToPreview(eid)
        }
    }

    // ── 变更分诊（shouldChange）────────────────

    /// 撤销检查点馈入（块协调器 feedUndoCheck-
    /// point 的游程版）：块内坐标换算后同点调
    /// noteTextWillChange。
    private func feedUndoCheckpoint(
        block: BlockState, localRange: NSRange,
        replacement: String) {
        editor?.noteTextWillChange(
            blockId: block.id, text: block.text,
            range: localRange, replacement: replacement)
    }

    func textView(_ tv: UITextView,
                  shouldChangeTextIn range: NSRange,
                  replacementText text: String) -> Bool {
        guard let ed = editor,
              !runMap.isEmpty
        else { return true }
        // 原子整选打字/组字/粘贴进子编辑不替
        // 换销毁（拦截单点，组字期亦先判；段
        // 内坐标换算后同判）。
        if range.length == 1 {
            let idxs0 = runMap.segmentIndices(
                intersecting: range)
            if idxs0.count == 1 {
                let seg = runMap.segments[
                    idxs0.lowerBound]
                let local = NSRange(
                    location: range.location
                        - seg.range.location,
                    length: 1)
                if ed.interceptAtomSelectionEdit(
                    block: seg.block, range: local,
                    replacement: text) {
                    return false
                }
            }
        }
        guard tv.markedTextRange == nil
        else { return true }
        // 分发前冲刷未同步原生写入（fix_plain_
        // text_enter_sync，用户 2026-12-10 新建
        // 首行回车二行消失）：直打/insertText/
        // 听写/组字提交的变更可先落活串、did-
        // Change 未到（pendingEdit 在途或长度
        // 差非零或组字提交拍），回车分发按陈旧
        // runMap 段长切 before/after——段末未
        // 同步字符被切出段外、split 后第二行
        // 消失；block.text 陈旧亦误判空段支。
        // 冲刷单点 flushUnsyncedEdit 先对账
        // （段账/模型/pending 同步清账），再按
        // 活坐标 range 分发；普通键入同口径，
        // 分发判据恒读已同步真值。
        flushUnsyncedEdit(tv, reason: text.contains("\n")
            ? "enter" : "dispatch")
        let idxs = runMap.segmentIndices(
            intersecting: range)
        guard !idxs.isEmpty else { return true }
        let firstSeg = runMap.segments[idxs.lowerBound]
        let localLoc = range.location - firstSeg.range.location

        if text.contains("\n") {
            if idxs.count > 1 {
                // 跨段选择 + 回车：先整段删除收敛为
                // 单块接合点，再走单块回车分发；多
                // 行粘贴跨段同走 replaceRunSpan 的
                // 行分发。
                if text == "\n" {
                    // 终点段首归一（线 P 异常2）：选
                    // 区终点在后段段首时分隔符已在
                    // 位——回车不切分，整段替换 "\n"
                    // 的归一支直接落光标于后段段首
                    // （两拍切分会多立一空段）。
                    let endOff = range.location
                        + range.length
                    if let k = runMap.segments
                        .firstIndex(where: {
                            $0.range.location == endOff
                        }), k > idxs.lowerBound {
                        replaceRunSpan(
                            tv: tv, range: range,
                            text: text)
                        return false
                    }
                    guard let junction = replaceRunSpan(
                        tv: tv, range: range, text: "")
                    else { return false }
                    return enterDispatch(
                        tv: tv, block: junction.block,
                        caretChar: junction.caretChar,
                        text: text)
                }
                replaceRunSpan(tv: tv, range: range,
                               text: text)
                return false
            }
            return enterDispatch(
                tv: tv, block: firstSeg.block,
                range: range, localLoc: localLoc,
                text: text)
        }
        if text.isEmpty {
            // 段首退格（分隔符删除形态）：range 恰
            // 覆盖某段前分隔符（位置 = 该段起点
            // −1、长 1）→ 该段并入前段。
            if range.length == 1,
               let k = runMap.segments.firstIndex(
                   where: {
                       range.location
                           == $0.range.location - 1
                   }) {
                let target = runMap.segments[k].block
                if let list = listHost {
                    ed.mergeListItemBackward(
                        list: list, item: target)
                } else {
                    ed.mergeBlockBackward(target)
                }
                return false
            }
            // 游程首段首退格（(0,0) 空变更形态，与
            // 块面段首退格同形）：并入游程外前块。
            if range.length == 0, range.location == 0,
               idxs.lowerBound == 0 {
                let target = firstSeg.block
                if let list = listHost {
                    ed.mergeListItemBackward(
                        list: list, item: target)
                } else {
                    ed.mergeBlockBackward(target)
                }
                return false
            }
            // 块末前删（分隔符删除形态）：range 恰
            // 覆盖某段后分隔符（位置 = 该段末、长
            // 1、段非末段）→ 该段并入后段。斜杠面
            // 板在位时不并块（块面同守卫）：吞掉本
            // 次删除（块面 (loc,0) 形态下原生删除
            // 在块末本为无操作，吞 = 等价无操作）。
            if range.length == 1,
               let k = runMap.segments.firstIndex(
                   where: {
                       range.location == $0.range.location
                           + $0.range.length
                   }),
               k < runMap.segments.count - 1 {
                guard ed.slashBlockId == nil else {
                    return false
                }
                let target = runMap.segments[k].block
                if let list = listHost {
                    ed.mergeListItemForward(
                        list: list, item: target)
                } else {
                    ed.mergeBlockForward(target)
                }
                return false
            }
            // 游程末段末前删（(len,0) 空变更形态，
            // 块面同形）。
            if range.length == 0,
               range.location == runMap.length,
               let last = runMap.segments.last,
               ed.slashBlockId == nil {
                if let list = listHost {
                    ed.mergeListItemForward(
                        list: list, item: last.block)
                } else {
                    ed.mergeBlockForward(last.block)
                }
                return false
            }
        }
        if idxs.count > 1 {
            // 跨段替换/删除（覆打、整段删除、多字
            // 粘贴跨段）：replaceRunSpan 单点。
            replaceRunSpan(tv: tv, range: range,
                           text: text)
            return false
        }
        // 块内普通变更（键入/删除/块内粘贴）：撤
        // 销检查点馈入后放行原生应用，didChange
        // 按 pendingEdit 单块同步。
        let block = firstSeg.block
        let local = NSRange(
            location: max(0, localLoc),
            length: range.length)
        feedUndoCheckpoint(block: block,
                           localRange: local,
                           replacement: text)
        pendingEdit = PendingEdit(
            blockId: block.id, range: local,
            replacement: text)
        return true
    }

    /// 回车/多行分发（块协调器 \n 支的游程版）：
    /// before/after 取段内属性串切分（与块面全
    /// 串切分同口径、段域等价）。
    private func enterDispatch(
        tv: UITextView, block: BlockState,
        range: NSRange, localLoc: Int,
        text: String) -> Bool {
        guard let ed = editor,
              let seg = runMap.segment(
                forBlockId: block.id) else { return false }
        let segAttr = tv.textStorage.attributedSubstring(
            from: seg.range)
        let loc = max(0, min(localLoc, segAttr.length))
        let end = max(loc, min(
            range.location + range.length
                - seg.range.location,
            segAttr.length))
        let before = segAttr.attributedSubstring(
            from: NSRange(location: 0, length: loc))
        let after = segAttr.attributedSubstring(
            from: NSRange(location: end,
                          length: segAttr.length - end))
        return enterDispatch(
            tv: tv, block: block, before: before,
            after: after, text: text)
    }

    /// 接合点回车分发（跨段删除收敛后）：before/
    /// after 按接合字符偏移自块派生串切分。
    private func enterDispatch(
        tv: UITextView, block: BlockState,
        caretChar: Int, text: String) -> Bool {
        let built = InlineDerive.buildBlock(
            block, dark: tv.traitCollection.userInterfaceStyle == .dark).attr
        let off = EditorModel.utf16Offset(
            text: block.text,
            charOffset: max(0, min(caretChar,
                                   block.text.count)))
        let before = built.attributedSubstring(
            from: NSRange(location: 0, length: off))
        let after = built.attributedSubstring(
            from: NSRange(location: off,
                          length: built.length - off))
        return enterDispatch(
            tv: tv, block: block, before: before,
            after: after, text: text)
    }

    /// 回车分发本体（块协调器同支序）：斜杠执行
    /// → Shift 软换行放行 → 标题/提示 heading-
    /// Enter → 空待办/空引用 exitEmptyBlock →
    /// 顶层拆块 → 空项退出列表 → insertLines。
    private func enterDispatch(
        tv: UITextView, block: BlockState,
        before: NSAttributedString,
        after: NSAttributedString,
        text: String) -> Bool {
        guard let ed = editor else { return false }
        if text == "\n",
           ed.slashBlockId == block.id {
            ed.slashApplySelected()
            return false
        }
        if text == "\n",
           (tv as? EditorTextView)?.shiftHeld == true {
            // Shift+Enter 软换行：块内换行放行原
            // 生插入（检查点同普通支）——didChange
            // 按段长增量同步、块内 \n 归本段。
            let local = NSRange(
                location: before.length, length: 0)
            feedUndoCheckpoint(
                block: block, localRange: local,
                replacement: text)
            pendingEdit = PendingEdit(
                blockId: block.id, range: local,
                replacement: text)
            return true
        }
        if text == "\n", ed.isMdEditing(block) {
            // MD 回车分界（F10，audit_md_
            // menu_census_20261205）：执行单
            // 点 mdEnterPerform 四路、块面同
            // 位同式；续行回 true 本面记账放
            // 行（检查点 + 待同步账）。
            if ed.mdEnterPerform(block,
                    caretLine: EditorModel.mdCaretLine(
                        before: before.string,
                        after: after.string),
                    caretChar: before.string.count,
                    via: "run") {
                let local = NSRange(
                    location: before.length, length: 0)
                feedUndoCheckpoint(block: block,
                    localRange: local, replacement: text)
                pendingEdit = PendingEdit(
                    blockId: block.id, range: local,
                    replacement: text)
                return true
            }
            return false
        }
        let lines = text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .components(separatedBy: "\n")
        if text == "\n" && listHost == nil
            && (block.type == "heading"
                || block.type == "callout"
                || (block.type == "quote"
                    && !block.text.isEmpty)) {
            ed.headingEnter(block)
        } else if text == "\n" && listHost == nil
            && (block.type == "todo"
                || block.type == "quote")
            && block.text.isEmpty {
            ed.exitEmptyBlock(block)
        } else if text == "\n" && listHost == nil {
            ed.splitBlock(block, before: before,
                          after: after)
        } else if text == "\n", let list = listHost,
                  block.text.isEmpty {
            ed.exitListItem(list: list, item: block)
        } else {
            ed.insertLines(block, listParent: listHost,
                           before: before, lines: lines,
                           after: after)
        }
        return false
    }

    // ── 变更同步（didChange）───────────────────

    func textViewDidChange(_ tv: UITextView) { let t0 = CFAbsoluteTimeGetCurrent(); defer { if tv.markedTextRange != nil { msChange += (CFAbsoluteTimeGetCurrent()-t0)*1000 } } // 238 计时
        guard let ed = editor else { return }
        ed.resetArrowGoal()
        if tv.markedTextRange != nil {
            // 组字期段账平移（任务28，用户真机：
            // 标题/引用编辑态中文组字首键即自动退
            // 出、光标落下一行行首）：模型文本组字
            // 期冻结（不入 runs/text），但游程串已
            // 含 marked 文本——段账不平移则光标位
            // 越过本段旧界、locate 判归尾随段，选
            // 区回调把 editingBlockId 迁走，MD 段
            // 转预览、组字在下一行继续。段长按串长
            // 差增量平移（与提交拍 didChange 的
            // delta 对账同账：提交/取消拍 delta 只
            // 剩终态差，段长终值恒 = 块文本长）。
            // 目标段认 marked 起点段（光标段，
            // fix_plain_text_enter_sync）：marked
            // 起点恒为组字插入点——段末追加时起
            // 点=本段末 locate 归本段、新空段组
            // 字起点=新段首 locate 归新段（分隔
            // 符位差一、两界不混）；光标（marked
            // 末）locate 才是陈旧段账受害面。旧
            // 形态先认 editingBlockId，split 落
            // 点会话未迁移时组字平移认错源段、
            // 新段段长不涨、提交同步串段。会话
            // 块只作 marked 起点不可达时兜底。
            let delta = tv.textStorage.length
                - runMap.length
            if delta != 0 {
                let targetId = tv.markedTextRange
                    .flatMap {
                        runMap.locate(
                            tv.offset(
                                from: tv
                                    .beginningOfDocument,
                                to: $0.start))?.block.id
                    } ?? ed.editingBlockId.flatMap {
                        runMap.contains(blockId: $0)
                            ? $0 : nil
                    }
                if let targetId {
                    if !wasComposing {
                        DiagLog.shared.log(.info,
                            "EDIT compose shift "
                            + "\(targetId) "
                            + "delta=\(delta) "
                            + "via=marked-start src=editor-run")
                    }
                    runMap.shift(
                        afterBlockId: targetId,
                        delta: delta)
                }
            }
            if !wasComposing { composeRound += 1; composeBody0 = ed.bodyPassTotal; composePub0 = ed.publishTotal }; wasComposing = true
            composeKeys += 1; noteComposeMarked(tv)
            // 面层同拍跟随（fix_ios_atom_input_
            // overflow）：面层只随 layoutSubviews
            // 更新，单行打字高度不变布局拍不达、
            // 面宽冻结、长文本溢出面外（真机引用
            // 单行实证）。文本变更即布局事实，
            // didChange 双支同拍 handleLayout。
            handleLayout()
        }
        guard tv.markedTextRange == nil else { return }
        if wasComposing {
            // 组字每键成本决策行（232 R53）：sizeFits≈keys 且 frozenHits≈0 即冻结失效回潮。
            fixComposeCommitCaret(tv) // wasComposing 消费归 flush 单点（263 hashtag 红：先清零致 commit-form 缺失）
            DiagLog.shared.log(.info, "EDIT compose cost keys=\(composeKeys) sizeFits=\(composeSizeFits) frozenHits=\(composeFrozenHits) folds=\(composeFolds) body=\(ed.bodyPassTotal - composeBody0) pub=\(ed.publishTotal - composePub0) cacheHits=\(sizeCacheHits) storage=\(tv.textStorage.length) round=\(composeRound) cold=\(composeRound <= 1 ? 1 : 0) prewarm=\(prewarmDone ? 1 : 0) tk=2 msMarked=\(Int(msMarked)) msStorage=\(Int(msStorage)) msChange=\(Int(msChange)) msSel=\(Int(msSel)) msFlush=\(Int(msFlush)) msCaret=\(Int(msCaret)) msMeasure=\(Int(msMeasure)) msNote=\(Int(msNote)) msDraw=\(Int(msDraw)) attrOnly=\(nAttrOnly) src=editor-run")
            composeKeys = 0; composeSizeFits = 0; composeFrozenHits = 0; composeFolds = 0; sizeCacheHits = 0
            msCaret=0; msMeasure=0; msNote=0; msMarked=0; msStorage=0; msChange=0; msSel=0; msFlush=0; msDraw=0; nAttrOnly=0
            composeFrozenH = -1; composeFoldPending = false; composeFoldMarkedLen = 0; composeCaretCheckLen = -1
        }
        // 同步单点 flushUnsyncedEdit（RunSpan）：
        // didChange 与分发前冲刷共用同一对账体，
        // 不再各持一份同步逻辑。
        flushUnsyncedEdit(tv, reason: "didChange")
        handleLayout()
    }
    // ── 选区面 ─────────────────────────────────

    func textViewDidChangeSelection(_ tv: UITextView) { let t0 = CFAbsoluteTimeGetCurrent(); defer { if tv.markedTextRange != nil { msSel += (CFAbsoluteTimeGetCurrent()-t0)*1000 } } // 238 计时
        // sel-step trace（229），组字期跳过（230）。
        if tv.markedTextRange == nil { DiagLog.shared.logOnce("sel-step-\(tv.selectedRange.location)-\(editor?.editingBlockId ?? "nil")-\(editor?.focusBlockId ?? "nil")", .trace, "EDIT sel-step enter sel=\(tv.selectedRange.location) edit=\(editor?.editingBlockId ?? "nil") focus=\(editor?.focusBlockId ?? "nil")") }
        guard let ed = editor else { return }
        ed.noteNativeSelection(
            length: tv.selectedRange.length)
        if presentingFromModel { DiagLog.shared.logOnce("sel-presenting-hold", .info, "EDIT sel presenting hold sel=\(tv.selectedRange.location) src=editor-run"); return }
        // 组字期选区不迁移会话（任务28）：marked
        // 中间态非焦点转移事实（与下方 commit-
        // other-block 的组字守卫同口径）——旧形
        // 态 editingBlockId 改写在守卫外，组字光
        // 标越段界一拍即把会话迁往尾随段、MD 段
        // 转预览。段账已由 didChange 组字支平移，
        // 本守卫为第二道：组字期只刷光标量测，
        // 会话归属待提交拍选区回调收敛。
        // 原生变更在途同口径（fix_ios_quote_
        // edit_exit，用户 2026-12-10 真机：引用
        // 点进编辑态在段末输入数字/英文一位即
        // 自动退出、中文正常）：直打字符不经组
        // 字，选区回调可先于 didChange 到达——
        // 此时段账尚未平移，光标已越本段旧界落
        // 尾随段起点，locate 判归尾随段、会话
        // 迁走、MD 段转预览（组字期有 marked
        // 守卫故中文不犯）。pendingEdit 在位 =
        // shouldChange 已放行、didChange 未消费
        // 的在途变更，本拍选区非焦点转移事实，
        // 只刷量测；didChange 同步段账清账后，
        // 下一拍选区回调以新段账收敛归属。
        if tv.markedTextRange != nil
            || pendingEdit != nil
            || unsyncedDelta(tv) != 0 {
            if pendingEdit != nil {
                DiagLog.shared.logOnce(
                    "run-sel-pending-edit", .info,
                    "EDIT sel pending-edit hold "
                    + "\(pendingEdit?.blockId ?? "") src=editor-run")
            } else if unsyncedDelta(tv) != 0 {
                // 不经 shouldChange 的原生写入
                // 在途（RunSpan 二报注）：长度差
                // 非零即未同步变更，本拍不迁移。
                DiagLog.shared.logOnce(
                    "run-sel-unsynced", .info,
                    "EDIT sel unsynced hold "
                    + "delta=\(unsyncedDelta(tv)) src=editor-run")
            }
            (tv as? EditorTextView)?.noteComposeGeo()
            noteCaretWinBottom(tv)
            return
        }
        let caret = runMap.locate(
            tv.selectedRange.location)
        if let caret {
            // navBlockId 随光标归属保鲜（长按否决
            // 点与按键钩的块读面）。
            (tv as? EditorTextView)?.navBlockId
                = caret.block.id
            // 输入属性按光标段基准维护（新键入文
            // 字的字体/前景归属本段，Marks.runs
            // 回读的基准扣除同源）。
            if tv.markedTextRange == nil {
                refreshTypingAttributes(
                    tv, for: caret.block)
            }
            if tv.isFirstResponder {
                // 游程内焦点转移即提交：光标移他段
                // 不经 didEndEditing，转移拍记判定
                // 行（commit-other-block）；态迁移
                // 由 editingBlockId 改写派生、尾随
                // 物化归 didEndEditing（选区回调内
                // 插块扰选区）。组字期不判转移。
                if tv.markedTextRange == nil,
                   let prev = ed.editingBlockId,
                   prev != caret.block.id,
                   let prevSeg = runMap.segment(
                       forBlockId: prev) {
                    // 焦点转移派生对账兜底（字面派生
                    // 恒涂、常态已成形）；MD leave
                    // 记行同拍（仅 MD 段）。
                    if let n = InlineDerive.repaint(
                        storage: tv.textStorage,
                        range: prevSeg.range,
                        block: prevSeg.block).tags {
                        DiagLog.shared.log(.info,
                            "EDIT hashtag commit-form "
                            + "\(prev) n=\(n) "
                            + "via=commit-other-block src=editor-hashtag")
                    }
                    if ed.mdKind(for: prevSeg.block)
                        != "none" {
                        DiagLog.shared.log(.info,
                            "EDIT md leave \(prev) "
                            + "via=commit-other-block "
                            + "to=\(caret.block.id)" + " src=editor-run")
                    }
                }
                // MD段→他段转移延后一拍+落焦意图
                // （2026-12-13点普通段闪退）：同拍
                // 改editing使MD段断游程、持焦点按
                // 宿主tv在点按栈内被拆除。先给去向
                // 段置focus+块内落点，下一拍再切
                // editing，新宿主认领落焦。
                if let prev = ed.editingBlockId,
                   prev != caret.block.id,
                   let prevSeg = runMap.segment(
                       forBlockId: prev),
                   ed.mdKind(for: prevSeg.block)
                       != "none" {
                    let local = max(0, min(
                        caret.local,
                        caret.block.text.utf16.count))
                    ed.pendingCaretOffset = String(
                        decoding: caret.block.text.utf16
                            .prefix(local),
                        as: UTF16.self).count
                    ed.focusCaretEnd = false
                    ed.focusBlockId = caret.block.id
                    let to = caret.block.id
                    DiagLog.shared.log(.info,
                        "EDIT md transfer defer "
                        + "\(prev) to=\(to) src=editor-md")
                    DispatchQueue.main.async {
                        DiagLog.shared.crumb("EDIT md transfer fire to=\(to) focus=\(ed.focusBlockId ?? "nil")")
                        if ed.focusBlockId == to {
                            ed.editingBlockId = to
                        }
                        DiagLog.shared.crumb("EDIT md transfer fired")
                    }
                } else if tv.selectedRange.length == 0 {
                    // 折叠转移经迁移单点（F2-1）。
                    ed.landEditingSession(
                        to: caret.block.id,
                        via: "sel-transfer")
                } else {
                    // 非零选区在途不物化，交接承接。
                    ed.editingBlockId = caret.block.id
                }
            }
        }
        if tv.markedTextRange == nil {
            noteSelSpan(tv)
        }
        // 选区条分流源回写（MD 菜单入口②③）：
        // 选区起点块 + 非零选区位单点回写（块
        // 面 TextCoordinator 同点同式）。
        if tv.markedTextRange == nil, let caret {
            // 同值不发布（fix_ios_panel129_freeze
            // 同机制）：选区回调在程序化落点/布局
            // 轮内反复到达，无条件写 @Published
            // 自激 body 环。
            if ed.liveSelBlockId != caret.block.id {
                ed.liveSelBlockId = caret.block.id
            }
            let hasRange = tv.selectedRange.length > 0
            if ed.liveSelHasRange != hasRange {
                ed.liveSelHasRange = hasRange
            }
        }
        // 纯选区移动刷光标行底（体检线3 A3①）：
        // 点按/方向键下移到键盘下行、caretScroll-
        // Sig 随行底变化触发滚动跟随；旧形态仅
        // 斜杠在位时经 refreshSlash 更新、无面板
        // 时行底陈旧不滚。组字/在途支已在上方同
        // 点刷新后早退，本处恒非组字。
        noteCaretWinBottom(tv)
        // 面板在位即刷（块面同口径）：属光标段重
        // 判 token、属他段焦点转移整关（旧门限本
        // 段使点他段永不达关闭判定）。
        if tv.markedTextRange == nil,
           caret != nil,
           ed.slashBlockId != nil {
            refreshSlash(tv, selectionOnly: true)
        }
    }

    /// 选区记行（EDIT sel run）：块归属 + 块内
    /// 起点 + 总长 + 游程内视觉行跨度（块协调器
    /// noteSelSpan 的游程版；收拢记 clear）。
    private func noteSelSpan(_ tv: UITextView) {
        let r = tv.selectedRange
        guard let start = runMap.locate(r.location)
        else { return }
        if r.length == 0 {
            if !selSpanSig.isEmpty {
                selSpanSig = ""
                DiagLog.shared.log(.info,
                    "EDIT sel run \(start.block.id) clear src=editor-run")
            }
            return
        }
        guard let lm = tv.textLayoutManager else { return }
        let a = Self.lineIndex(lm, offset: r.location)
        let b = Self.lineIndex(
            lm, offset: r.location + r.length)
        let sig = "\(start.block.id):\(r.location)"
            + ":\(r.length):\(a)-\(b)"
        if sig != selSpanSig {
            selSpanSig = sig
            DiagLog.shared.log(.info,
                "EDIT sel run \(start.block.id) "
                + "loc=\(start.local) len=\(r.length) "
                + "lines=\(a)-\(b) src=editor-run")
        }
    }

    /// 偏移 → 视觉行序（块协调器同量测口径的就
    /// 地实现，TextKit 2 片段顺序枚举）。
    /// 成本口径（fix_run_decor_todo_hashtag）：
    /// 旧形态先对整文档 ensureLayout 再枚举——
    /// 本函数挂在 textViewDidChangeSelection，
    /// 每键一次，等于每键强制整游程全量布局
    /// （块时代同口径以单块为域、成本随域放大
    /// 为整游程，是键入延迟的构成项）。改判：
    /// 不预 ensure、枚举自 docStart 增量推进
    /// （枚举过程自身按需布局、命中即停），成
    /// 本 = 光标前行数而非全文。
    private static func lineIndex(
        _ lm: NSTextLayoutManager, offset: Int
    ) -> Int {
        let docStart = lm.documentRange.location
        var idx = 0
        var result = 1
        var found = false
        lm.enumerateTextLayoutFragments(
            from: docStart, options: []
        ) { frag in
            let fs = lm.offset(
                from: docStart,
                to: frag.rangeInElement.location)
            for line in frag.textLineFragments {
                idx += 1
                let s = fs + line.characterRange.location
                let e = s + line.characterRange.length
                if offset >= s && offset <= e {
                    result = idx
                    found = true
                    return false
                }
            }
            return !found
        }
        return result
    }

    // ── 斜杠量测 ───────────────────────────────

    /// 斜杠量测 + 刷新（块协调器 refreshSlash 的
    /// 游程版）：选区换算块内 UTF-16 区间、光标
    /// 矩形取游程末端位置（同点同值）。
    func refreshSlash(_ tv: UITextView,
                      selectionOnly: Bool = false) {
        guard let ed = editor,
              let caret = runMap.locate(
                tv.selectedRange.location)
        else { return }
        var caretX: CGFloat? = nil
        var caretLineTop: CGFloat? = nil
        var caretLineBottom: CGFloat? = nil
        if let end = tv.position(
            from: tv.beginningOfDocument,
            offset: tv.selectedRange.location
                + tv.selectedRange.length) {
            let rect = tv.convert(
                tv.caretRect(for: end), to: nil)
            caretX = rect.minX
            caretLineTop = rect.minY
            caretLineBottom = rect.maxY
        }
        let seg = runMap.segment(
            forBlockId: caret.block.id)
        let localSel = NSRange(
            location: caret.local,
            length: seg.map {
                max(0, min(tv.selectedRange.length,
                    $0.range.length - caret.local))
            } ?? 0)
        ed.updateSlash(
            for: caret.block, selUTF16: localSel,
            caretX: caretX, caretLineTop: caretLineTop,
            caretLineBottom: caretLineBottom,
            selectionOnly: selectionOnly)
    }

    // ── 长按分工的段级否决 ─────────────────────

    /// 段级长按否决（块面 gestureRecognizer-
    /// ShouldBegin 否决点的游程等价形态）：游程
    /// 视图与拾起共用一视图，否决须按触点段裁
    /// 决——触点段为正在编辑段才放行选区长按，
}

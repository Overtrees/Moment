// 编辑器文本族（上帝文件拆分 B10 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。BlockTextView（块文本
// UIViewRepresentable + Coordinator）整段迁出；
// EditorTextView（UITextView 子类）原同居本文件，
// fix_editor_body_tap_focus 体量锁 [216] 治理时
// 独立为 MomentEditorTextView.swift（纯搬移）。
import Foundation
import SwiftUI
import UIKit

/// 引擎转发 UndoManager（fix_undo_redo_apply）：
/// 系统手势面（三指滑动撤销/重做、摇一摇、编辑
/// 菜单的撤销/重做项）的投递终点只有 undoManager
/// ——undo()/redo() 在此直达 EditorModel 漏斗、
/// canUndo/canRedo 直读引擎旗（手势可用性与菜单
/// 置灰同源）。注册面空转：UITextView 为键入登记
/// 的系统撤销动作一概不存——存之即成第二轨（系
/// 统动作回放会与模型栈对同一步各撤一次），本
/// 管理器只投递、不记账，撤销账仍只在模型栈。
final class EngineUndoManager: UndoManager {
    weak var engine: EditorModel?

    override func undo() {
        DiagLog.shared.log(.info,
            "EDIT undo route system-gesture")
        engine?.undo()
    }

    override func redo() {
        DiagLog.shared.log(.info,
            "EDIT redo route system-gesture")
        engine?.redo()
    }

    override var canUndo: Bool {
        engine?.canUndo ?? false
    }

    override var canRedo: Bool {
        engine?.canRedo ?? false
    }

    override func registerUndo(
        withTarget target: Any,
        selector: Selector,
        object anObject: Any?) {}
}

struct BlockTextView: UIViewRepresentable {
    @ObservedObject var block: BlockState
    var editor: EditorModel?
    /// 非空时本视图编辑的是该列表块的一个 list-item。
    var listParent: BlockState? = nil
    var onChange: () -> Void

    /// 【机制替换，fix_editor_tap_session】
    /// SEL238 的选区门（状态谓词逐轮同步
    /// isSelectable）已整段退役：isSelectable
    /// 是文本交互总开关而非选区开关——以状态
    /// 谓词开关它，落焦投递与会话接合被迫跨
    /// 声明式更新轮与意图生命周期对齐，
    /// 0.9.114（门关吞投递）与 0.9.115（翻转
    /// 同轮投递不接合、意图早亡门回关）连坏
    /// 于同一耦合。现行分工：可选性恒开、点
    /// 按/选区全原生；长按分工由规则单点
    /// EditorModel.isEditingTextBlock 裁决，
    /// 执行点在手势层两处（引擎行武装 drag-
    /// Allowed + EditorTextView 的识别器否
    /// 决 gestureRecognizerShouldBegin）。
    /// 本面只剩聚焦请求的投递执行（consume-
    /// FocusRequest 等）：目标恒就绪、无就绪
    /// 谓词。沿革与三问答卷见报告 fix_editor_
    /// tap_session_20261204.md。

    func makeUIView(context: Context) -> UITextView {
        let tv = EditorTextView()
        // 跨块导航注册：按键钩 + 弱注册表（落焦直达
        // 目标视图）；dismantle 时注销。
        tv.navEditor = editor
        tv.navBlockId = block.id
        editor?.registerTV(tv, blockId: block.id)
        installWindowClaim(tv)
        tv.isScrollEnabled = false
        tv.backgroundColor = .clear
        tv.textContainerInset = UIEdgeInsets(
            top: 2, left: 0, bottom: 2, right: 0)
        // 链接色（Web --md-link-color #005BBB/#72B7FF，
        // 线 1 #10；系统默认蓝与之不同）：值单源
        // T.linkBlueUI（fix_dark_mode_full 归令，此
        // 前内联 trait 闭包散写同值）。
        tv.linkTextAttributes = [
            .foregroundColor: T.linkBlueUI,
            .underlineStyle: NSUnderlineStyle.single.rawValue,
        ]
        tv.textContainer.lineFragmentPadding = 0
        // 字体类别自适应（fix_dynamic_type_follow）：
        // 纯字体面（font/typingAttributes）随类别自
        // 动缩放；attributed string 内的字体是构建
        // 快照、不在此列，由 epoch 重刷整串重建（见
        // updateUIView 的 epoch 支）。
        tv.adjustsFontForContentSizeCategory = true
        // 文本拖放 lift 关闭（0.9.49，定案
        // audit_drag_pickup_round3 五.1 二选一取「关
        // 闭」）：UITextView 自带的文本拖动交互自持长
        // 按识别器，其 lift 预览是 UI 接管而非单纯识
        // 别，并行放开也压不住；且块文本被拖出并非编
        // 辑器的行为面（Web 按压期以 user-select:none
        // 压选区、无块文本拖出路）。关闭后拾起路径上
        // 只剩选区长按一方，由引擎并行放开 + 拾起收
        // 敛选区（convergeSelectionOnPickup）覆盖。
        tv.textDragInteraction?.isEnabled = false
        // 可选性恒开（fix_editor_tap_session 机
        // 制替换）：isSelectable 不赋值、保持
        // UIKit 默认 true——长按分工走手势层仲
        // 裁（见文件头机制注），本面无门。
        tv.delegate = context.coordinator
        tv.textStorage.delegate = context.coordinator
        context.coordinator.attrShadow =
            RunLayoutSig.shadow(tv.textStorage)
        // 行内标签为纯属性涂装（HT236 改判）：无
        // 布局委托安装面——片段用系统默认类，涂
        // 装单点见 MomentEditorHashtag.swift。
        reloadContent(tv)
        // 粘贴分流（Web 口径）：裸 URL/内嵌媒体 URL 成卡。
        let coord = context.coordinator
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

    /// 尺寸口径根治：按提议宽度量高并回告该宽度——旧路
    /// 靠外部 .frame(height:) + bounds 猜宽，UITextView
    /// 会按未折行文本报固有宽，把整页撑出屏幕（真机截
    /// 图实证：正文居中溢出、两侧被裁）。
    func sizeThatFits(_ proposal: ProposedViewSize,
                      uiView tv: UITextView,
                      context: Context) -> CGSize? {
        let capW = proposal.width
            ?? (UIScreen.main.bounds.width - 32)
        // 代码块编辑面随文本自适配封顶（任务24，
        // 与预览面 WidthCappedLayout 同口径、交接
        // 零跳变）：宽 = min(最长行宽, 提议宽)，
        // 长行在封顶宽内折行（编辑面无横滚、与
        // 旧满宽折行同路）；余型恒提议宽不变。
        let w = block.type == "codeBlock"
            ? min(capW, Self.longestLineWidth(
                tv.attributedText))
            : capW
        // 组字量测冻结（232，游程面同账）：逐键
        // 签名 miss 全文 ensureLayout+量测退役，
        // 同行回冻结高、折行（caret 行顶变）才
        // 真量测；代码块宽随最长行不冻结。
        if tv.markedTextRange != nil,
           block.type != "codeBlock" {
            let coord = context.coordinator
            var top: CGFloat = -1
            if let end = tv.position(
                from: tv.beginningOfDocument,
                offset: tv.selectedRange.location) {
                top = tv.caretRect(for: end).minY
            }
            if coord.composeFrozenH > 0, top >= 0,
               abs(top - coord.composeCaretTop) < 0.5,
               abs(w - tv.bounds.width) < 0.5 {
                return CGSize(
                    width: w,
                    height: coord.composeFrozenH)
            }
            coord.composeCaretTop = top
        }
        // TextKit 2 惰性布局：长文本 sizeThatFits 只统
        // 计已布局片段、回报偏小高度——内容总高被算小
        // 后 ScrollView 判定无可滚、超帧文本被裁（三
        // 线审计布局线定案）。量测前强制全量布局；
        // 同一文本+宽度只做一次（签名缓存），滚动期
        // 的重复量测不再反复全量布局。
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
            if context.coordinator.laidOutSig != sig {
                context.coordinator.laidOutSig = sig
                lm.ensureLayout(for: lm.documentRange)
            }
            // 问高回存值（234 补移植，游程面同口径）。
            if RunLayoutSig.sizeCacheHit(
                sig: sig,
                cachedSig: context.coordinator
                    .sizeCacheSig,
                cachedH: context.coordinator
                    .sizeCacheH) {
                return CGSize(
                    width: w,
                    height: context.coordinator
                        .sizeCacheH)
            }
        }
        let h = tv.sizeThatFits(CGSize(
            width: w, height: .greatestFiniteMagnitude)).height
        if tv.markedTextRange != nil {
            context.coordinator.composeFrozenH = h
        }
        if !sigKey.isEmpty {
            context.coordinator.sizeCacheSig = sigKey
            context.coordinator.sizeCacheH = h
        }
        // 记录只入 contentH（自守卫）：本函数回的
        // 是 UITextView 内容高、布局由返回值驱动；
        // 行盒高归行盒 GeometryReader 单点喂
        // height（fix_drag_pickup_quote_face 定
        // 案），此处再写 height 即双喂回潮。
        if abs(h - block.contentH) > 0.5 {
            DispatchQueue.main.async { block.contentH = h }
        }
        return CGSize(width: w, height: h)
    }

    /// 代码块最长行宽（任务24 编辑面收宽量测单
    /// 点）：逐行以行内属性串自然宽取最大（不折
    /// 行口径，与预览面 Text fixedSize 理想宽同
    /// 源字体 13 等宽）；空串回 1 由封顶/内距兜
    /// 底，面不塌零宽。
    static func longestLineWidth(
        _ attr: NSAttributedString) -> CGFloat {
        var maxW: CGFloat = 1
        let ns = attr.string as NSString
        var start = 0
        while start <= ns.length {
            let rest = NSRange(
                location: start,
                length: ns.length - start)
            let nl = ns.range(of: "\n", range: rest)
            let end = nl.location == NSNotFound
                ? ns.length : nl.location
            if end > start {
                let line = attr.attributedSubstring(
                    from: NSRange(
                        location: start,
                        length: end - start))
                maxW = max(maxW,
                           ceil(line.size().width) + 1)
            }
            if nl.location == NSNotFound { break }
            start = nl.location + 1
        }
        return maxW
    }

    /// 块正文基准色单点（fix_dark_mode_full；
    /// 任务39 引用去灰字、正文色统一）：同一值同
    /// 时喂三面：attributed 串的 run 前景（渲染真
    /// 源）、typingAttributes（键入新字的前景）、
    /// textColor（空串/光标期的兜底）。旧形态只
    /// 喂 textColor 一面，而该通道在 TextKit 2 承
    /// 载下不达已设置 attributedText 的渲染（深
    /// 色下正文恒黑的根因，定案见 Marks.attributed
    /// 头注）；非引用块 textColor 旧值 .label 亦
    /// 在此归一为 textMainUI（与 Web --text-main
    /// 同账，.label 纯黑/纯白为近似值）。
    static func baseColorUI(for block: BlockState)
        -> UIColor {
        T.textMainUI
    }

    /// 内容重灌单点（建场 / 内容变更 / 字体代次变更
    /// 三路共用）：按现行类别重算基准字体并整串重建。
    /// attributed string 内的字体是构建时快照，类别
    /// 变更后唯有整串重建才换档（fix_dynamic_type_
    /// follow）；颜色口径见 baseColorUI 头注。
    /// 建串本体已收口 InlineDerive 单一派生单点
    /// （文本层原生化重构：attributed + 节奏 + 高
    /// 亮字面 + 标签涂装 + 完成态一遍产出，与游程
    /// 段派生共用本体；构成逐项等价）。
    func reloadContent(_ tv: UITextView) {
        let base = Marks.baseFont(for: block)
        let baseColor = Self.baseColorUI(for: block)
        tv.font = base
        tv.typingAttributes = Marks
            .typingAttributes(for: block,
                paragraphStyle:
                    Marks.rhythmStyle(for: block))
        tv.textColor = baseColor
        // 行内标签成形记行（HT236）：成形段数
        // 与建串前视图段数比对、变化才记（与刷新
        // 面的 EDIT hashtag tags 成对）。
        let before = HashtagTagPaint
            .markedRanges(in: tv.attributedText)
            .count
        let (built, n) = InlineDerive.buildBlock(
            block, dark: tv.traitCollection.userInterfaceStyle == .dark)
        if block.type != "codeBlock", n != before {
            DiagLog.shared.log(.info,
                "EDIT hashtag form \(block.id) "
                + "n=\(n)")
        }
        tv.attributedText = built
        // 键入属性按标记继承派生（Marks.typing-
        // Attributes 单点，轮3）：重建后按现行选
        // 区采样（种子落点投递随后的选区回调同
        // 式再派生），不复位基准丢标记。
        tv.typingAttributes = Marks.typingAttributes(
            in: tv.textStorage,
            selection: tv.selectedRange,
            segment: NSRange(
                location: 0,
                length: tv.textStorage.length),
            block: block, baseColor: baseColor,
            dark: tv.traitCollection.userInterfaceStyle == .dark)
        // MD 编辑态骨架弱化不在本面涂装：旧尾巴
        // （isMdEditing 门 + mdSkeletonRanges 逐
        // 区间次级色/0.85）已下沉 InlineDerive
        // 单点（fix_md_skeleton_run_reachable）
        // ——MD 编辑恒在游程面、块面涂装主路径
        // 不可达；buildBlock 与游程 build 共用
        // 本体后两面同涂，本面零残留（旧涂装消
        // 费方仅 MD 编辑一处、无非 MD 用途）。
    }

    static func dismantleUIView(_ tv: UITextView,
                                coordinator: Coordinator) {
        if let etv = tv as? EditorTextView {
            etv.navEditor?.unregisterTV(etv)
            etv.navEditor = nil
            etv.navBlockId = nil
        }
    }

    func updateUIView(_ tv: UITextView, context: Context) {
        // 协调器父级保鲜（fix_undo_redo_apply）：
        // Coordinator 在 makeCoordinator 时一次性
        // 捕获 parent——撤销/重做整表换 BlockState
        // 实例（applySnapshot）后，协调器若仍指旧
        // 实例，其全部委托回调（didChange 写 runs/
        // text、shouldChange 的拆/并块传参）都落到
        // 已脱离模型的孤儿块上：撤销后原地打字只
        // 活在视图与孤儿里、回车拆块把 before 段
        // 写进孤儿即丢字（0.9.75 真机实证）。每轮
        // 更新先把 parent 刷到当前结构体（与
        // MomentMdViews 同式），模型替换后首轮更
        // 新即归位、后续输入无从落孤儿。
        context.coordinator.parent = self
        // 导航钩保鲜（editor 实例/块身份随重组更新）。
        if let etv = tv as? EditorTextView {
            etv.navEditor = editor
            etv.navBlockId = block.id
            editor?.registerTV(etv, blockId: block.id)
            installWindowClaim(etv)
        }
        // 长按分工不在本面（fix_editor_tap_
        // session 机制替换）：SEL238 的选区门逐
        // 轮同步已整段退役——分工由手势层仲裁
        // （规则单点 isEditingTextBlock、执行点
        // dragAllowed + EditorTextView 识别器否
        // 决），本面回到纯投递/内容同步，无就绪
        // 同步段。沿革见文件头机制注。
        let key = "\(block.type)-\(block.level)-"
            + "\(block.nodeVersion)"
        let typeChanged = context.coordinator.lastTypeKey != key
        if typeChanged {
            context.coordinator.lastTypeKey = key
        }
        // 拆/并块后 nodeVersion 变化：即便本视图还持焦点
        // 也要按新 runs 重载（否则旧全文残留在已拆块里）。
        // fix_hashtag_enter_form_20261205 更正：versionChanged
        // 须进下方重载门的触发析取本身——旧形态只拿它放宽第
        // 一响应者条件，文本/类型/世代皆未变时（如回车在块末
        // 拆块、源块 before == 全文）重载永不触发，源块整串重
        // 建（含 hashtag 成形）被推迟到焦点迁走后的 blur 刷新
        // 副作用、非同拍落位（117 装机桥验实证，见该报告）。
        let versionChanged =
            context.coordinator.lastVersion != block.nodeVersion
        if versionChanged {
            context.coordinator.lastVersion = block.nodeVersion
        }
        // 新建篇初始落焦认领：首个文本块的视图认领，
        // 但须先过转场门（0.9.50 呈现重构，
        // fix_transition_refactor）：0.9.46–0.9.49 的
        // 安装帧认领让键盘动画在 push 第 0 帧即起、与
        // 转场全程重叠，真机呈接力式两段过渡（0.9.48
        // Diag 实证 kb 于 dest 后 36–67ms 起）。现呈
        // 现由 EditorTransitionHost 以 UIKit push 独占：
        // 编辑器转场前已构建，宿主在转场 completion
        // 后 openFocusGate 并以 tick 触发本轮更新，认
        // 领在此发生——键盘在页面落定后单独升起，任
        // 一时刻只有一个动画。落点口径不变（首个文本
        // 块、光标在块首）；认领走 claimInitialFocus
        // （成功校验 + 有界重试，见其注释）。认领尝
        // 试单点 attemptInitialClaim 另有入窗触发面：
        // 本块视图真入窗（didMoveToWindow）时同点重
        // 试——首拍更新未达本视图/视图尚未入窗的情
        // 形由因果事件兜底，宿主旧 0.2s 定时重开门
        // 已删（补丁债偿还批一 A-1）。
        let initialClaim = attemptInitialClaim(tv)
        // 内容重载前置（fix_undo_redo_apply）：重
        // 载门原在下方焦点/光标消费支之后——撤销
        // 恢复先按旧视图文本钳制落点、再换文本，
        // 落点所据非恢复后文本。本段前置后（字体
        // 代次注见段内），焦点置位与光标投递一律
        // 按已重载的新文本钳制/落位。
        // 字体代次（fix_dynamic_type_follow）：系统
        // 类别变更经 FontHub.epoch 到达——attributed
        // 快照的重建门此前只认内容/类型变化，类别变
        // 更永不触发重建、编辑器正文定格旧档（0.9.58
        // 真机实报的整类根因）。epochChanged 并入重
        // 建门：未持焦块即时整串重建；持焦块不打断
        // 编辑（组字/选区安全），只先换 font/typing-
        // Attributes 并登记 pendingFontRefresh，失
        // 焦时由 Coordinator 补整串重建。
        let epoch = FontHub.shared.epoch
        let epochChanged =
            context.coordinator.fontEpoch != epoch
        if (tv.text != block.text || typeChanged
                || epochChanged || versionChanged)
            && tv.markedTextRange == nil
            && (!tv.isFirstResponder || versionChanged) {
            reloadContent(tv)
            context.coordinator.fontEpoch = epoch
            context.coordinator.pendingFontRefresh = false
        } else if epochChanged && tv.isFirstResponder
                    && tv.markedTextRange == nil {
            // epoch 登记同置于处理点：组字中两支都
            // 不入、epoch 保持未消费，组字结束后的
            // 更新轮次再处理（防该块永久漏刷）。
            context.coordinator.fontEpoch = epoch
            // 不设 tv.font：attributedText 在位时
            // 赋值覆写整串字体、抹行内标记字重/字
            // 号（2026-12-09 实证，见 RunView
            // reloadRun 注）。
            // typingAttributes 与 reloadContent 同
            // 派生（Marks.typingAttributes 单点）：
            // 持焦块类别变更时不整串重建，键入新
            // 字的标记/前景靠此面跟上新档基准。
            tv.typingAttributes = Marks
                .typingAttributes(
                    in: tv.textStorage,
                    selection: tv.selectedRange,
                    segment: NSRange(
                        location: 0,
                        length: tv.textStorage.length),
                    block: block,
                    baseColor: Self.baseColorUI(
                        for: block),
                    dark: tv.traitCollection.userInterfaceStyle == .dark,
                     paragraphStyle:
                         Marks.rhythmStyle(
                             for: block))
            context.coordinator.pendingFontRefresh = true
        }
        if !initialClaim, let ed = editor,
                  ed.focusBlockId == block.id,
                  !tv.isFirstResponder {
            // 聚焦请求消费（拆块落新块、并块落接合
            // 处等）：认领成败在此定夺——旧形态丢弃
            // becomeFirstResponder 返回值且无条件清
            // 请求，视图未入窗时认领静默丢失、源块
            // 滞留编辑态永不回预览（MD 段落呈「渲染
            // 消失」）；成功校验/重试/记账见
            // consumeFocusRequest（fix_inline_math_
            // enter_vanish，与 claimInitialFocus 的
            // 0.9.48 硬化同口径）。目标恒就绪
            // （fix_editor_tap_session 机制替换：
            // 可选性恒开、无门可翻），本支回到直
            // 投形态——投递时序不再与任何状态同
            // 步耦合。
            consumeFocusRequest(
                tv, ed: ed,
                coordinator: context.coordinator)
        }
        // 已聚焦块的光标落点请求（斜杠行内命令/转块后
        // 落 token 起点）：视图已持焦点时直接落选区。
        if let ed = editor, ed.focusBlockId == block.id,
           let off = ed.pendingCaretOffset,
           tv.markedTextRange == nil,
           tv.isFirstResponder {
            // 落点/选长经字符→UTF-16 换算单点投递
            // （audit_full_20261129 A-1）。
            let text = tv.text ?? ""
            let caretChar = min(off, text.count)
            let caretNow = EditorModel.utf16Offset(
                text: text, charOffset: caretChar)
            let selEnd = EditorModel.utf16Offset(
                text: text,
                charOffset: min(
                    caretChar + ed.pendingSelectionLength,
                    text.count))
            tv.selectedRange = NSRange(
                location: caretNow, length: max(0, selEnd - caretNow))
            // 意图不清账（fix_editor_tap_session）：
            // isFirstResponder 只证响应者受理、非
            // 会话已建立——本支与认领支同点清账是
            // 0.9.115 意图早亡的第二清账点。落点副
            // 产物（落点/选长）照清；focusBlockId
            // 的退役归 didBeginEditing 单点，本支
            // 服务的已编辑块（begin 先于意图发生）
            // 其残留意图由 didEndEditing 的撤销单
            // 点收口，有界不悬空。
            let gen = ed.caretIntentGen
            DispatchQueue.main.async {
                ed.clearCaretIntent(ifGen: gen)
            }
        }
        // 行内标签的非编辑态刷新（HT236）：
        // 编辑中（第一响应者）不刷新——键入期恒字
        // 面、成形只在回车重建面（见 reloadCon-
        // tent）；失焦/外部变更后的更新轮在此按当
        // 前文本重算段集（删 # 溶解、改字面收
        // 敛），变化才记行。组字中不入。
        if tv.markedTextRange == nil,
           !tv.isFirstResponder,
           block.type != "codeBlock",
           let n = HashtagTagPaint.refresh(
               storage: tv.textStorage,
               baseColor: Self.baseColorUI(for: block)) {
            DiagLog.shared.log(.info,
                "EDIT hashtag tags \(block.id) n=\(n)")
        }
    }

    /// 初始落焦认领的尝试单点（补丁债偿还批一
    /// A-1）：门开 + 意图在 + 本块为首个文本块，
    /// 三条件齐备才投递认领，返回是否已投递
    /// （updateUIView 据此让行聚焦请求消费支）。
    /// 两个触发面共用本体：更新轮（宿主开门
    /// tick 驱动）与块视图入窗回调（真入窗的因
    /// 果时刻）——后者替代宿主旧 0.2s 定时重开
    /// 门：首拍更新未达本视图时，视图入窗瞬间
    /// 在此补认领，window != nil 由回调点保证。
    @discardableResult
    private func attemptInitialClaim(
        _ tv: UITextView) -> Bool {
        guard let ed = editor,
              ed.wantsInitialFocus, ed.focusGateOpen,
              ed.blocks.first(where: { $0.isText })?.id
                == block.id
        else { return false }
        claimInitialFocus(tv, ed: ed)
        return true
    }

    /// 入窗认领接线（A-1）：把本 representable 的
    /// 认领尝试挂到 EditorTextView 的 didMoveTo-
    /// Window 回调点；make/update 两处同挂（值随
    /// 每轮更新保鲜）。
    private func installWindowClaim(_ tv: UITextView) {
        guard let etv = tv as? EditorTextView
        else { return }
        etv.onDidMoveToWindow = { [weak etv] in
            guard let etv else { return }
            self.attemptInitialClaim(etv)
            // 未决聚焦请求同点补认领（fix_inline_
            // math_enter_vanish）：入窗是认领失败的
            // 因果解除时刻，与更新面共用认领单点。
            self.attemptPendingFocusClaim(etv)
        }
    }

    /// 新建篇初始落焦认领（0.9.48 补成功校验，治第
    /// 二轮排查 S4 脆弱点）：旧实现尝试前先清
    /// wantsInitialFocus 旗、becomeFirstResponder 返回
    /// 值直接丢弃——首轮 updateUIView 时视图尚未入
    /// 窗则认领静默丢失、永不重试（失败形态是「开
    /// 新篇无键盘」）。现口径：返回值入账（CREATE
    /// claim 行记 ok/入窗位），成功才清旗并走原落
    /// 点/计时收口；失败不清旗、下一主线程回合有
    /// 界重试（总尝试 ≤3），耗尽才清旗并记 ok=0。
    /// 入窗门（fix_math_render_chain，与 consume-
    /// FocusRequest 同点同口径）：未入窗不投递、
    /// 不计尝试——交付由入窗钩这一因果事件驱动，
    /// 不把有界尝试烧在构造上必败的拍上。
    private func claimInitialFocus(_ tv: UITextView,
                                   ed: EditorModel) {
        // 组字期零自研选区写入（221 census）。
        guard tv.markedTextRange == nil else { return }
        if tv.isFirstResponder {
            ed.wantsInitialFocus = false
            return
        }
        guard tv.window != nil else { return }
        let ok = tv.becomeFirstResponder()
        if ok {
            ed.wantsInitialFocus = false
            ed.recordCreateClaim(ok: true,
                                 inWindow: tv.window != nil)
            ed.logCreateFocusTiming()
            let text = tv.text ?? ""
            let caretChar: Int
            if let off = ed.pendingCaretOffset {
                caretChar = min(off, text.count)
                let gen = ed.caretIntentGen
                DispatchQueue.main.async {
                    ed.clearCaretIntent(ifGen: gen)
                }
            } else if ed.focusCaretEnd {
                caretChar = text.count
            } else {
                caretChar = 0
            }
            // 落点经字符→UTF-16 换算单点投递
            // （audit_full_20261129 A-1）。
            let caret = EditorModel.utf16Offset(
                text: text, charOffset: caretChar)
            tv.selectedRange = NSRange(location: caret,
                                       length: 0)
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
                    self.claimInitialFocus(tv, ed: ed)
                }
            }
        }
    }

    /// 聚焦请求认领单点（fix_inline_math_enter_
    /// vanish）：focusBlockId 的全部生产者（拆块/
    /// 并块/插行/转块/撤销恢复/跨块选区）只经
    /// updateUIView 的消费支与入窗钩两面到达此
    /// 处。旧消费形态丢弃 becomeFirstResponder
    /// 返回值、随即异步无条件清 focusBlockId——
    /// 新块视图首轮更新尚未入窗时认领失败即静默
    /// 丢失：源块文本视图仍是第一响应者、
    /// editingBlockId 滞留源块，其行永不回 MD
    /// 预览分支，段落滞留源码态（行内公式/高亮
    /// 等 MD 段落呈「渲染消失」，普通段落源码≈
    /// 呈现故不可见——缺陷独在 MD 面显形）。与
    /// claimInitialFocus 的 0.9.48 硬化同口径：
    /// 成功才投递光标并清请求；失败记账（EDIT
    /// focus claim 行）、不清请求、有界重试
    /// （≤3，含入窗钩的因果重试面）；耗尽才清
    /// 请求并记 ok=0 定账，不留无声失败。首试
    /// 成功（常态）时落点/清账与旧形态逐字同。
    /// 入窗门（fix_math_render_chain）：0.9.87
    /// 真机账显示认领恒呈 ok=0/ok=0/ok=1 try=3
    /// ——前两拍烧在尚未入窗的视图上（未入窗的
    /// becomeFirstResponder 构造上不可能成功），
    /// 交付实际靠重试兜底碰运气。现以入窗为投
    /// 递的构造前提：未入窗即留账返回（请求不
    /// 清、尝试不计、不记行），交付由 didMoveTo-
    /// Window 钩（attemptPendingFocusClaim）这
    /// 一因果事件驱动；入窗后的真失败仍走下方
    /// 有界重试，try 计数自此只计真投递。
    /// 【意图退役时点更正，fix_editor_tap_
    /// session】上文「成功才投递光标并清请求」
    /// 的清请求半句自 0.9.116 起改判：成功路径
    /// 不再清 focusBlockId——退役单点移至 did-
    /// BeginEditing（会话真建立的见证点）；本
    /// 函数内清账只余耗尽定账一处。落点投递与
    /// 重试口径逐字不变。
    private func consumeFocusRequest(
        _ tv: UITextView, ed: EditorModel,
        coordinator: Coordinator) {
        // 组字期零自研选区写入（221 census）。
        guard tv.markedTextRange == nil else { return }
        if coordinator.focusClaimFor != block.id {
            coordinator.focusClaimFor = block.id
            coordinator.focusClaimAttempts = 0
        }
        guard tv.window != nil else { return }
        let ok = tv.becomeFirstResponder()
        coordinator.focusClaimAttempts += 1
        let attempt = coordinator.focusClaimAttempts
        // gate= 投递瞬间的可选性真值（判读面）：
        // fix_editor_tap_session 机制替换后可选
        // 性恒开、本字段恒 1——0.9.114/115 时代
        // 它是「投递落在未就绪目标」的断点读数
        // （ok=1 而 gate=0 = 会话不启动）；现作
        // 恒开不变量的在位见证保留，若再现 0 即
        // 有新赋值面回潮、与 begin 有无对位直读。
        DiagLog.shared.log(.trace,
            "EDIT focus claim \(block.id) "
            + "ok=\(ok ? 1 : 0) try=\(attempt) "
            + "gate=\(tv.isSelectable ? 1 : 0)")
        guard ok else {
            if attempt >= 3 {
                // 有界耗尽：清请求防陈旧请求日后劫
                // 持焦点，失败已记账可判读。
                coordinator.focusClaimFor = nil
                coordinator.focusClaimAttempts = 0
                ed.focusClaimExhausted(
                    blockId: block.id, via: "block")
                return
            }
            DispatchQueue.main.async { [weak tv] in
                guard let tv, ed.focusBlockId == self.block.id,
                      !tv.isFirstResponder
                else { return }
                self.consumeFocusRequest(
                    tv, ed: ed, coordinator: coordinator)
            }
            return
        }
        coordinator.focusClaimFor = nil
        coordinator.focusClaimAttempts = 0
        let text = tv.text ?? ""
        let caretChar: Int
        if let off = ed.pendingCaretOffset {
            caretChar = min(off, text.count)
            let gen = ed.caretIntentGen
            DispatchQueue.main.async {
                ed.clearCaretIntent(ifGen: gen)
            }
        } else if ed.focusCaretEnd {
            caretChar = text.count
        } else {
            caretChar = 0
        }
        // E2/F-11：选区长度随落点一并投递（撤销
        // 恢复的非零选区；其余路径恒 0 = 纯光标）。
        // 落点/选长经字符→UTF-16 换算单点投递
        // （audit_full_20261129 A-1）。
        let caret = EditorModel.utf16Offset(
            text: text, charOffset: caretChar)
        let selEnd = EditorModel.utf16Offset(
            text: text,
            charOffset: min(
                caretChar + ed.pendingSelectionLength,
                text.count))
        tv.selectedRange = NSRange(
            location: caret, length: max(0, selEnd - caret))
        // 意图退役不在此处（fix_editor_tap_
        // session 更正）：旧形态在 claim 回 true
        // 的下一周期即清 focusBlockId——但回 true
        // 只证响应者受理、不证会话建立（begin 可
        // 能永不到达，0.9.115 真机账）；意图是
        // begin 之前唯一持门状态，清早一拍门即
        // 回关、滞后的会话接合被拆除。成功路径
        // 的意图退役单点 = Coordinator.textView-
        // DidBeginEditing；本处只清选长（投递副
        // 产物、与会话存亡无关）。失败耗尽与撤
        // 销面（endEditing/done/删块）的清账不
        // 在此列、逐字不变。
        if ed.pendingCaretOffset == nil {
            ed.pendingSelectionLength = 0
        }
    }

    /// 入窗时补认领未决聚焦请求（与 attempt-
    /// InitialClaim 的入窗面同位）：视图真入窗是
    /// 「未入窗认领失败」的因果解除时刻，在此对
    /// 仍挂账的 focusBlockId 同点重试（次数与更
    /// 新面共用 coordinator 账）。
    private func attemptPendingFocusClaim(
        _ tv: UITextView) {
        guard let ed = editor,
              ed.focusBlockId == block.id,
              !tv.isFirstResponder,
              let coordinator = tv.delegate
                as? Coordinator
        else { return }
        consumeFocusRequest(tv, ed: ed,
                            coordinator: coordinator)
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

}

// ── 光标位长按系统编辑菜单 ─────────────────────
// 裁决单点在 EditorTextView.gestureRecognizer-
// ShouldBegin（长按分叉）：持焦折叠光标近旁长按
// 否决系统选词（落点列向不可靠、长串选词跨行跳
// 显，249 真机），本扩展只兑现呈现——系统
// UIMenuController 编辑菜单（粘贴/全选认
// canPerformAction）锚原光标矩形，光标零移动；
// 光标外长按选词/选段全认系统。UIEditMenu-
// Interaction 的 Swift 便利构造在 tree 交叉 SDK
// stub 无符号（链接实证），不为它引入动态调用。
/// 点按识别器自记按下真值（2026-12-25 长按跳行
/// 定因）：UITap 无最长按压时限，长按松手仍触发
/// 单点折叠系统选区跳行；视图 touchesBegan 被系
/// 统认领时不投递，按下时刻改识别器自记同源。
final class EditorTapRecognizer:
    UITapGestureRecognizer {
    private(set) var downAt: TimeInterval = 0
    private(set) var downTapCount = 1
    override func touchesBegan(
        _ touches: Set<UITouch>, with event: UIEvent) {
        if let t = touches.first {
            downAt = t.timestamp
            downTapCount = t.tapCount
        }
        super.touchesBegan(touches, with: event)
    }
}

extension EditorTextView {
    /// 点按落点同拍刷 typing（程序化选区不触发
    /// 回调，旧靠原生竞态）：游程面走协调器单
    /// 点，单块面同式派生。
    /// 光标位长按自有识别器（2026-12-25 日志证
    /// shouldBegin 否决面未达、菜单偶发无反应）：
    /// 与系统并行观测，began 拍近光标即恢复折叠
    /// 光标并呈现菜单，远处只记 system-select 行
    /// 不干预；每支必记行、空转不静默。
    func installCaretLongPress() {
        let lp = UILongPressGestureRecognizer(
            target: self,
            action: #selector(handleCaretLongPress(_:)))
        lp.minimumPressDuration = DragLift.pressDuration
        lp.cancelsTouchesInView = false
        lp.delegate = self
        caretPressRecognizer = lp
        addGestureRecognizer(lp)
    }
    @objc func handleCaretLongPress(
        _ g: UILongPressGestureRecognizer) {
        guard g.state == .began else { return }
        let point = g.location(in: self)
        if caretLongPressMenuHit(point: point) {
            let caret = selectedRange.location
            DiagLog.shared.log(.info, "EDIT gesture=longpress verdict=caret-menu caret=\(caret) x=\(Int(point.x)) y=\(Int(point.y)) src=editor-text")
            presentCaretLongPressMenu(caret: caret,
                decidedAt: ProcessInfo.processInfo.systemUptime)
        } else {
            DiagLog.shared.log(.info, "EDIT gesture=longpress verdict=system-select caret=\(selectedRange.location) selLen=\(selectedRange.length) x=\(Int(point.x)) y=\(Int(point.y)) src=editor-text")
        }
    }
    func refreshTypingAfterTap() {
        if let rc = runCoordinator,
           let hit = rc.runMap.locate(
               selectedRange.location) {
            rc.refreshTypingAttributes(
                self, for: hit.block, reason: "tap")
            return
        }
        guard let ed = navEditor,
              let bid = navBlockId,
              let block = ed.blocks.first(
                  where: { $0.id == bid })
        else { return }
        typingAttributes = Marks.typingAttributes(
            in: textStorage, selection: selectedRange,
            segment: NSRange(location: 0,
                             length: textStorage.length),
            block: block,
            baseColor: BlockTextView.baseColorUI(
                for: block),
            dark: traitCollection.userInterfaceStyle
                == .dark,
            paragraphStyle: Marks.rhythmStyle(
                for: block))
    }

    /// 触点是否落在当前折叠光标近旁（光标矩形
    /// 横扩一指宽、纵扩半行：手指盖住光标长按
    /// 即命中，同行远处长按仍归系统选词）。
    func caretLongPressMenuHit(point: CGPoint) -> Bool {
        guard isFirstResponder,
              selectedRange.length == 0,
              markedTextRange == nil,
              let pos = selectedTextRange?.start
        else { return false }
        let r = caretRect(for: pos)
        guard !r.isNull, r.height > 0 else { return false }
        return r.insetBy(dx: -28, dy: -r.height * 0.6)
            .contains(point)
    }

    /// 否决拍下一 runloop 呈现（仲裁栈内不呈
    /// 现）；呈现前复核光标未动，动了即弃并记
    /// 行，不拿陈旧光标弹菜单。
    func presentCaretLongPressMenu(
        caret: Int, decidedAt: TimeInterval = 0) {
        guard isFirstResponder,
              markedTextRange == nil,
              selectedRange.location == caret,
              selectedRange.length == 0,
              let pos = selectedTextRange?.start
        else {
            DiagLog.shared.log(.info,
                "EDIT gesture=longpress "
                + "verdict=caret-menu-skip "
                + "caretBefore=\(caret) "
                + "caret=\(selectedRange.location) "
                + "selLen=\(selectedRange.length) "
                + "src=editor-text")
            return
        }
        UIMenuController.shared.showMenu(
            from: self, rect: caretRect(for: pos))
        DiagLog.shared.log(.info,
            "EDIT gesture=longpress "
            + "verdict=caret-menu-present "
            + "caret=\(caret) "
            + "msPresent=\(decidedAt > 0 ? Int((ProcessInfo.processInfo.systemUptime - decidedAt) * 1000) : -1) "
            + "src=editor-text")
    }
}

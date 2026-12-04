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

    /// 选区门就绪谓词（fix_editor_body_tap_focus
    /// 根治单点，makeUIView 初值与 updateUIView
    /// 同步共用）：门开 ⇔ 本块可受焦——正在编辑、
    /// 或聚焦意图已指向本块（focusBlockId：点按/
    /// 画布/结构操作/桥共用同一意图面）、或本块
    /// 是新建篇初始认领目标。SEL238 初版只认编辑
    /// 态一项，构成自指涉死锁：落焦投递到达时门
    /// 恒关（editingBlockId 只能由 didBegin-
    /// Editing 置位、而编辑会话在关门态下不启
    /// 动），becomeFirstResponder 回 true 却无编
    /// 辑会话（0.9.114 真机实报 + 桥复现 proven：
    /// claim ok=1 后 begin 恒缺席、键盘恒不升）。
    /// 此即「置焦时目标未就绪」反模式族（0.9.53
    /// 标题胶囊 / 0.9.56 搜索胶囊同族，彼时载体
    /// 为视图层级缺席、本次为交互门关）——谓词
    /// 含意图项后，认领在 updateUIView 内先同步
    /// 开门、后消费投递（既有调用序），构造上
    /// 「claim 时目标必已就绪」。非编辑且无意图
    /// 的块门恒关：SEL238 的长按分工（选区长按
    /// 不启动、拾起独占）逐值不变。
    static func selGateWanted(_ editor: EditorModel?,
                              blockId: String) -> Bool {
        guard let editor else { return false }
        if editor.editingBlockId == blockId {
            return true
        }
        if editor.focusBlockId == blockId {
            return true
        }
        if editor.wantsInitialFocus,
           editor.focusGateOpen,
           editor.blocks.first(where: { $0.isText })?.id
            == blockId {
            return true
        }
        return false
    }

    /// 选区门同步兑现单点：谓词求值 + 翻转落
    /// 视图 + gate 记行三件同点。updateUIView
    /// 逐轮调用（认领消费之前）；跨块导航
    /// navFocus 在同步投递前同点调用——一切落
    /// 焦投递到达目标时门必已按谓词开启（类级
    /// 机制，TF239 锁）。
    static func applySelGate(_ tv: UITextView,
                             editor: EditorModel?,
                             blockId: String) {
        let want = selGateWanted(editor,
                                 blockId: blockId)
        if tv.isSelectable != want {
            tv.isSelectable = want
            DiagLog.shared.log(.info,
                "EDIT sel gate \(blockId) "
                + (want ? "on" : "off"))
        }
    }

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
        // 选区门初值：与 updateUIView 的逐轮同
        // 步同谓词（selGateWanted 单点）——非编
        // 辑且无聚焦意图的块建场即关；beginMd-
        // Edit 先置 editingBlockId 后建场、点按/
        // 认领意图先行建场的路径在此读到就绪
        // 态、初值即开。
        tv.isSelectable = Self.selGateWanted(
            editor, blockId: block.id)
        tv.delegate = context.coordinator
        // 行内标签胶囊的布局委托安装（HT236）：片
        // 段绘制面单点，安装真值记 Diag（见
        // MomentEditorHashtag.swift）。
        HashtagPillLayout.install(into: tv)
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
        return tv
    }

    /// 尺寸口径根治：按提议宽度量高并回告该宽度——旧路
    /// 靠外部 .frame(height:) + bounds 猜宽，UITextView
    /// 会按未折行文本报固有宽，把整页撑出屏幕（真机截
    /// 图实证：正文居中溢出、两侧被裁）。
    func sizeThatFits(_ proposal: ProposedViewSize,
                      uiView tv: UITextView,
                      context: Context) -> CGSize? {
        let w = proposal.width
            ?? (UIScreen.main.bounds.width - 32)
        // TextKit 2 惰性布局：长文本 sizeThatFits 只统
        // 计已布局片段、回报偏小高度——内容总高被算小
        // 后 ScrollView 判定无可滚、超帧文本被裁（三
        // 线审计布局线定案）。量测前强制全量布局；
        // 同一文本+宽度只做一次（签名缓存），滚动期
        // 的重复量测不再反复全量布局。
        if let lm = tv.textLayoutManager {
            let sig = "\(Int(w))|"
                + "\(tv.textStorage.string.hashValue)"
            if context.coordinator.laidOutSig != sig {
                context.coordinator.laidOutSig = sig
                lm.ensureLayout(for: lm.documentRange)
            }
        }
        let h = tv.sizeThatFits(CGSize(
            width: w, height: .greatestFiniteMagnitude)).height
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

    /// 块正文基准色单点（fix_dark_mode_full）：引
    /// 用块走 quoteText、余走 textMain——同一值同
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
        block.type == "quote" ? T.quoteTextUI : T.textMainUI
    }

    /// 内容重灌单点（建场 / 内容变更 / 字体代次变更
    /// 三路共用）：按现行类别重算基准字体并整串重建。
    /// attributed string 内的字体是构建时快照，类别
    /// 变更后唯有整串重建才换档（fix_dynamic_type_
    /// follow）；颜色口径见 baseColorUI 头注。
    func reloadContent(_ tv: UITextView) {
        let base = Marks.baseFont(for: block)
        let baseColor = Self.baseColorUI(for: block)
        tv.font = base
        tv.typingAttributes = [
            .font: base,
            .foregroundColor: baseColor,
        ]
        tv.textColor = baseColor
        let built = NSMutableAttributedString(
            attributedString: Marks.withRhythm(
                Marks.attributed(runs: block.runs,
                                 base: base,
                                 baseColor: baseColor),
                block: block))
        // 行内标签胶囊涂装（HT236）：建串面单点——
        // 回车拆块/撤销/外部变更的整串重建在此成
        // 形；代码块是源码面不涂。成形段数变化记
        // 行（与刷新面的 EDIT hashtag pills 成对，
        // 判读面见 MomentEditorHashtag.swift）。
        if block.type != "codeBlock" {
            let before = HashtagPillPaint
                .markedRanges(in: tv.attributedText)
                .count
            let n = HashtagPillPaint.apply(
                to: built, baseColor: baseColor)
            if n != before {
                DiagLog.shared.log(.info,
                    "EDIT hashtag form \(block.id) "
                    + "n=\(n)")
            }
        }
        tv.attributedText = built
        applyDoneStyle(tv)
    }

    /// 待办完成态（Web 口径）：文字删除线 + 变灰——仅显
    /// 示层，回写时由 suppressStrikethrough 扣除，不落盘。
    private func applyDoneStyle(_ tv: UITextView) {
        guard block.type == "todo", block.checked,
              tv.attributedText.length > 0 else { return }
        let m = NSMutableAttributedString(
            attributedString: tv.attributedText)
        let full = NSRange(location: 0, length: m.length)
        m.addAttribute(.strikethroughStyle, value: 1,
                       range: full)
        // 完成态文字色单源 T.doneTextUI（Web
        // --md-text-muted，线 1 #15；fix_dark_mode_
        // full 归令，此前内联 trait 闭包散写同值）。
        m.addAttribute(.foregroundColor,
                       value: T.doneTextUI,
                       range: full)
        tv.attributedText = m
    }

    /// 段内分段着色（F-09 二期，Web paintXsel 段
    /// 级口径）：本块选段经 textStorage 属性层涂
    /// T.xselHighlightUI——CSS Highlight 只涂字形
    /// 段、行面留白不涂，与行级整行着色（一期全
    /// 选态近似）分工：文本块一律走本面、原子行
    /// 整行走 BlockRow 行面（xselRowCovered）。
    /// 涂前快照段内既有背景（Marks 的行内代码/
    /// 高亮背景同用 .backgroundColor 通道），收
    /// 段/移段时逐段恢复，不整段剔除、不伤标记
    /// 底。内容重灌（reloadContent 任一路径）后
    /// 属性层已是新串、本涂层不在——以「段首实
    /// 测背景 ≠ 令牌色」自愈判定重涂（不依赖各
    /// 重灌点逐个通知）。updateUIView 每轮收尾
    /// 调用（组字中除外：组字开始选区已收拢、段
    /// 恒空，且不扰 marked 呈现）。
    private func refreshXSelHighlight(
        _ tv: UITextView, coordinator: Coordinator) {
        let seg = editor?.xselSegment(forBlockId: block.id)
        let want: NSRange? = seg.flatMap { s in
            s.to > s.from
                ? NSRange(location: s.from,
                          length: s.to - s.from)
                : nil
        }
        let storage = tv.textStorage
        let token = T.xselHighlightUI
        func painted(_ r: NSRange) -> Bool {
            guard r.length > 0, r.location < storage.length
            else { return false }
            let c = storage.attribute(
                .backgroundColor, at: r.location,
                effectiveRange: nil) as? UIColor
            return c?.isEqual(token) == true
        }
        if coordinator.xselSegRange == want,
           want == nil || painted(want!) {
            return
        }
        // 收旧段：本涂层仍在才恢复快照（已被重灌
        // 冲掉时新串自带正确标记底，不恢复）。
        if let old = coordinator.xselSegRange {
            if painted(old) {
                storage.beginEditing()
                storage.removeAttribute(.backgroundColor,
                                        range: old)
                for (r, c) in coordinator.xselSegSaved {
                    if let c {
                        storage.addAttribute(
                            .backgroundColor, value: c,
                            range: r)
                    }
                }
                storage.endEditing()
            }
            coordinator.xselSegRange = nil
            coordinator.xselSegSaved = []
        }
        if let want, want.location + want.length
                <= storage.length {
            var saved: [(NSRange, UIColor?)] = []
            storage.enumerateAttribute(
                .backgroundColor, in: want, options: []
            ) { v, r, _ in
                saved.append((r, v as? UIColor))
            }
            storage.addAttribute(.backgroundColor,
                                 value: token, range: want)
            coordinator.xselSegRange = want
            coordinator.xselSegSaved = saved
        }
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
        // 选区门同步（fix_editor_crossline_
        // selection，根治长按双所有者竞态）：
        // 0.9.49 起按压引擎与 UITextView 选区长
        // 按并行放开——非编辑文本块的长按同启两
        // 路：引擎 480ms 拾起后 converge 清选区，
        // 或选区在已被拾起的块内起步、拖动被块
        // 跟随吃掉（单栏拾起只跟 Y：行内横移手
        // 指仍推进选区、纵向越行被冻结，恰为
        // 「行内可扩、越不过行界」的实报形态）。
        // 分工改由构造决定、不再靠时序：选区只
        // 在编辑块开放（isSelectable 随 editing-
        // BlockId 逐轮同步），非编辑块的文本交
        // 互根本不启动、长按恒归拾起（与武装口
        // 径 dragAllowed 同谓词、两面同源）；编
        // 辑块内选区为纯系统面、零竞争。翻转只
        // 发生在编辑态迁移点（didBegin/didEnd
        // 发布的重演算轮），记 EDIT sel gate 行
        // 供装机判读。置于聚焦认领消费之前：认
        // 领同轮投递的光标/选区已在开门态下达。
        // 【fix_editor_body_tap_focus 更正】上句
        // 在 SEL238 谓词下不成立：认领轮里
        // editingBlockId 尚未置位（只能由投递成
        // 功后的 didBeginEditing 置位），门在投
        // 递瞬间恒关——投递落在未就绪目标上被
        // 吞（0.9.114 点正文无反应定因）。谓词
        // 改走 selGateWanted 单点（含聚焦意图
        // 项）：本同步段先于认领消费执行，意图
        // 在位即同轮先开门、后投递。同步动作本
        // 体收敛 applySelGate 单点（updateUIView
        // 与跨块导航 navFocus 共用同一兑现面）。
        Self.applySelGate(tv, editor: editor,
                          blockId: block.id)
        let key = "\(block.type)-\(block.level)-"
            + "\(block.nodeVersion)"
        let typeChanged = context.coordinator.lastTypeKey != key
        if typeChanged {
            context.coordinator.lastTypeKey = key
        }
        // 拆/并块后 nodeVersion 变化：即便本视图还持焦点
        // 也要按新 runs 重载（否则旧全文残留在已拆块里）。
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
                || epochChanged)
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
            let base = Marks.baseFont(for: block)
            tv.font = base
            // typingAttributes 与 reloadContent 同
            // 构成（字体 + 基准色，fix_dark_mode_
            // full）：持焦块类别变更时不整串重建，
            // 键入新字的前景靠此面跟上。
            tv.typingAttributes = [
                .font: base,
                .foregroundColor: Self.baseColorUI(
                    for: block),
            ]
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
            // 0.9.48 硬化同口径）。
            consumeFocusRequest(
                tv, ed: ed, coordinator: context.coordinator)
        }
        // 已聚焦块的光标落点请求（斜杠行内命令/转块后
        // 落 token 起点）：视图已持焦点时直接落选区。
        if let ed = editor, ed.focusBlockId == block.id,
           let off = ed.pendingCaretOffset,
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
                location: caretNow, length: selEnd - caretNow)
            DispatchQueue.main.async {
                ed.pendingCaretOffset = nil
                ed.pendingSelectionLength = 0
                if ed.focusBlockId == block.id {
                    ed.focusBlockId = nil
                }
            }
        }
        // F-09 二期段内分段着色刷新（状态机见
        // refreshXSelHighlight）：置于内容重灌判
        // 定之后——同轮重灌的新串由其自愈判定补
        // 涂；组字中不入（见该注）。
        if tv.markedTextRange == nil {
            refreshXSelHighlight(
                tv, coordinator: context.coordinator)
        }
        // 行内标签胶囊的非编辑态刷新（HT236）：
        // 编辑中（第一响应者）不刷新——键入期恒字
        // 面、成形只在回车重建面（见 reloadCon-
        // tent）；失焦/外部变更后的更新轮在此按当
        // 前文本重算段集（删 # 溶解、改字面收
        // 敛），变化才记行。组字中同 xsel 面不入。
        if tv.markedTextRange == nil,
           !tv.isFirstResponder,
           block.type != "codeBlock",
           let n = HashtagPillPaint.refresh(
               storage: tv.textStorage,
               baseColor: Self.baseColorUI(for: block)) {
            DiagLog.shared.log(.info,
                "EDIT hashtag pills \(block.id) n=\(n)")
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
                DispatchQueue.main.async {
                    ed.pendingCaretOffset = nil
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
    private func consumeFocusRequest(
        _ tv: UITextView, ed: EditorModel,
        coordinator: Coordinator) {
        if coordinator.focusClaimFor != block.id {
            coordinator.focusClaimFor = block.id
            coordinator.focusClaimAttempts = 0
        }
        guard tv.window != nil else { return }
        let ok = tv.becomeFirstResponder()
        coordinator.focusClaimAttempts += 1
        let attempt = coordinator.focusClaimAttempts
        // gate= 投递瞬间的选区门真值（fix_editor_
        // body_tap_focus 判读面）：ok=1 而 gate=0
        // = 投递落在未就绪目标、编辑会话不启动
        // （0.9.114 病灶形态）——与随后的 EDIT
        // focus begin 有无对位，断点直读。
        DiagLog.shared.log(.info,
            "EDIT focus claim \(block.id) "
            + "ok=\(ok ? 1 : 0) try=\(attempt) "
            + "gate=\(tv.isSelectable ? 1 : 0)")
        guard ok else {
            if attempt >= 3 {
                // 有界耗尽：清请求防陈旧请求日后劫
                // 持焦点，失败已记账可判读。
                coordinator.focusClaimFor = nil
                coordinator.focusClaimAttempts = 0
                if ed.focusBlockId == block.id {
                    ed.focusBlockId = nil
                }
                ed.pendingCaretOffset = nil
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
            DispatchQueue.main.async {
                ed.pendingCaretOffset = nil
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
            location: caret, length: selEnd - caret)
        DispatchQueue.main.async {
            ed.pendingSelectionLength = 0
            if ed.focusBlockId == block.id {
                ed.focusBlockId = nil
            }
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

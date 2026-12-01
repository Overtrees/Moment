// 编辑器文本族（上帝文件拆分 B10 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。EditorTextView（自适应高度
// UITextView，系统输入法组字）+ BlockTextView（块文本
// UIViewRepresentable + Coordinator）整段迁出。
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

// ── 自适应高度 UITextView（系统输入法组字） ─────────
/// 编辑器文本视图：粘贴先过分流（成卡判定），消费则
/// 不走原生粘贴（Web paste 口径）。
final class EditorTextView: UITextView {
    var onPasteText: ((String) -> Bool)?
    var onPasteImage: ((Data) -> Bool)?
    /// 入窗回调（补丁债偿还批一 A-1）：由
    /// BlockTextView 注入——新建篇初始落焦认领
    /// 的入窗单点。视图真入窗是认领的因果时刻
    /// （window != nil 保证），替代转场宿主旧
    /// 0.2s 定时重开门的近似兜底（已删）。
    var onDidMoveToWindow: (() -> Void)?

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil {
            onDidMoveToWindow?()
        }
    }
    /// 跨块方向键导航的模型钩（BlockTextView 注入）：
    /// pressesBegan 先问 EditorModel.handleKey，消费
    /// 则默认光标移动不发生。
    weak var navEditor: EditorModel?
    var navBlockId: String?
    /// 硬件键盘 Shift 按压态（Shift+Enter 软换行判定；
    /// UITextViewDelegate 不带修饰键，只能在按键事件
    /// 层跟踪）。
    private(set) var shiftHeld = false

    /// 选区活动端推定（F-09 二期 xselExtend 的原生
    /// 端点源）：UITextView.selectedRange 不记方
    /// 向（哪端是扩展中的活动端），而 Web native-
    /// Ends 取 selection 的真实锚/焦——原生等价推
    /// 定 = 逐次选区变化中「未动的一端为锚、动端
    /// 为活动端」：从收拢光标长出选区时光标端即
    /// 锚；其后单端移动者为活动端；双端齐动（替
    /// 换式跳变）保持旧推定。程序化投递（落点/撤
    /// 销恢复选区）不经 textViewDidChangeSelection
    /// 回调、推定不更新——默认活动端在尾（初值
    /// true），与恢复选区的存储读法（location 起
    /// 向后延展）同口径。回调挂 Coordinator.text-
    /// ViewDidChangeSelection，与 xsel 在位无关恒
    /// 记（选区建立期 xsel 尚不在位）。
    private(set) var xselFocusAtEnd = true
    private var xselPrevSel = NSRange(location: NSNotFound,
                                      length: 0)

    func noteXSelSelection() {
        let cur = selectedRange
        if cur.length == 0 {
            xselFocusAtEnd = true
        } else if xselPrevSel.location != NSNotFound,
                  cur != xselPrevSel {
            if cur.location == xselPrevSel.location {
                xselFocusAtEnd = true
            } else if cur.location + cur.length
                        == xselPrevSel.location
                            + xselPrevSel.length {
                xselFocusAtEnd = false
            }
        }
        xselPrevSel = cur
    }

    // E2/F-12 单轨（fix_undo_redo_apply 改判）：
    // 系统手势面（三指滑/摇一摇/编辑菜单撤销项）
    // 只投 undoManager——旧形态钉 nil 等于把手势
    // 投进虚空；自加的三指 UISwipeGestureRecog-
    // nizer 与文本交互/滚动手势竞争、真机从未达
    // 漏斗（0.9.75 复现窗内无撤销步行、只有会话
    // 边界去重行），整套退役。现返回转发管理器
    // （EngineUndoManager）：投递直达模型漏斗、
    // 注册面空转，记账仍只在模型栈——单轨不变、
    // 无双撤，手势第一次真正接通。
    override var undoManager: UndoManager? {
        engineUndo.engine = navEditor
        return engineUndo
    }
    private let engineUndo = EngineUndoManager()

    // 三指编辑手势单主（fix_undo_view_sync_
    // step7）：系统编辑手势（三指滑/捏合/三指
    // 点按）在本应用层级从未投递达漏斗——
    // 0.9.76 真机全天路线行零命中（定因见报
    // 告）。文本面关系统面：三指滑改由编辑器
    // 滚动视图级 UndoSwipeEngine 单主投递
    // （MomentDrag.swift），防同一手势双投；
    // 捏合复制/粘贴与三指点按菜单随系统面同
    // 关（复制/粘贴与编辑菜单仍有长按选区菜
    // 单面；摇一摇与菜单撤销项走 undoManager
    // 解析、不经本面、不受影响）。
    override var editingInteractionConfiguration:
        UIEditingInteractionConfiguration { .none }

    override func paste(_ sender: Any?) {
        let pb = UIPasteboard.general
        // F-09 一期：跨块选区在位时粘贴 = 整段替换
        // （Web paste 同位）——纯文本优先于图片分流
        // （替换本体在 Coordinator.handlePaste 的
        // xsel 支）；剪贴板无文本则清选后走下方常
        // 规分流（Web 无文本清 xsel 同口径）。
        if let ed = navEditor, ed.xsel != nil {
            if let s = pb.string, let onPasteText,
               onPasteText(s) {
                return
            }
            ed.clearXSel()
        }
        if let onPasteImage, let img = pb.image,
           let data = img.pngData()
               ?? img.jpegData(compressionQuality: 0.9),
           onPasteImage(data) {
            return
        }
        if let s = pb.string,
           let onPasteText, onPasteText(s) {
            return
        }
        super.paste(sender)
    }

    /// 复制/剪切（F-09 一期菜单面）：xsel 在位时走
    /// 虚拟选区（复制 = 选区文本写剪贴板、剪切 =
    /// 复制 + 整段删除，与 Cmd+C/X 同体）；不在位
    /// 放行系统块内行为。
    override func copy(_ sender: Any?) {
        if let ed = navEditor, ed.xsel != nil {
            if let t = ed.xselClipboardText(), !t.isEmpty {
                UIPasteboard.general.string = t
            }
            return
        }
        super.copy(sender)
    }

    override func cut(_ sender: Any?) {
        if let ed = navEditor, ed.xsel != nil {
            if let t = ed.cutXSelText(), !t.isEmpty {
                UIPasteboard.general.string = t
            }
            return
        }
        super.cut(sender)
    }

    /// 全选（F-09 一期菜单面）：升为全文虚拟选区
    /// （Web Cmd+A 同口径；源码态块内不触发、保
    /// 持块内全选）。无编辑器钩时放行系统行为。
    override func selectAll(_ sender: Any?) {
        if let ed = navEditor,
           !ed.isXSelSourceBlock(navBlockId ?? "") {
            ed.selectAllXSel()
            return
        }
        super.selectAll(sender)
    }

    override func canPerformAction(
        _ action: Selector, withSender sender: Any?) -> Bool {
        // xsel 在位时原生选区收拢于锚点（长度 0），
        // 系统默认不给复制/剪切项——选区面在位即放
        // 行，动作本体走上方覆写。
        if navEditor?.xsel != nil,
           action == #selector(copy(_:))
            || action == #selector(cut(_:)) {
            return true
        }
        return super.canPerformAction(action,
                                      withSender: sender)
    }

    override func pressesBegan(_ presses: Set<UIPress>,
                               with event: UIPressesEvent?) {
        if event?.modifierFlags.contains(.shift) == true {
            shiftHeld = true
        }
        // 方向键分发（斜杠面板/跨块导航）：模型消费
        // 的按键不调 super——UITextView 的默认按键处
        // 理（光标移动/选区扩展）随之不发生。
        if let navEditor, let navBlockId {
            for p in presses
            where navEditor.handleKey(self,
                                      blockId: navBlockId,
                                      press: p) {
                return
            }
        }
        super.pressesBegan(presses, with: event)
    }

    override func touchesBegan(_ touches: Set<UITouch>,
                               with event: UIEvent?) {
        // 点按散目标列会话（Web pointerdown 口径）。
        navEditor?.resetArrowGoal()
        super.touchesBegan(touches, with: event)
    }

    override func pressesEnded(_ presses: Set<UIPress>,
                               with event: UIPressesEvent?) {
        shiftHeld = event?.modifierFlags
            .contains(.shift) ?? false
        super.pressesEnded(presses, with: event)
    }

    override func pressesCancelled(
        _ presses: Set<UIPress>,
        with event: UIPressesEvent?) {
        shiftHeld = false
        super.pressesCancelled(presses, with: event)
    }
}

struct BlockTextView: UIViewRepresentable {
    @ObservedObject var block: BlockState
    var editor: EditorModel?
    /// 非空时本视图编辑的是该列表块的一个 list-item。
    var listParent: BlockState? = nil
    var onChange: () -> Void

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
        tv.delegate = context.coordinator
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
        tv.attributedText = Marks.withRhythm(
            Marks.attributed(runs: block.runs, base: base,
                             baseColor: baseColor),
            block: block)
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
        DiagLog.shared.log(.info,
            "EDIT focus claim \(block.id) "
            + "ok=\(ok ? 1 : 0) try=\(attempt)")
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

    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: BlockTextView
        var lastTypeKey = ""
        var lastVersion = -1
        /// 已对齐的字体代次（FontHub.epoch）：-1 =
        /// 未对齐，首轮更新即按现行类别重灌一次
        /// （与建场同档、幂等）。
        var fontEpoch = -1
        /// 持焦期间类别变更的待补重建旗：失焦时由
        /// textViewDidEndEditing 消费（整串重建）。
        var pendingFontRefresh = false
        /// 聚焦请求认领账（fix_inline_math_enter_
        /// vanish）：当前认领请求的块 id 与已试次
        /// 数——请求换块即归零，成功/耗尽同清。
        var focusClaimFor: String?
        var focusClaimAttempts = 0
        /// F-09 二期分段着色状态：当前已涂段
        /// （UTF-16）与涂前段内既有背景的快照
        /// （收段时逐段恢复——Marks 自有背景[行
        /// 内代码/高亮等]不整段剔除，见
        /// refreshXSelHighlight）。
        var xselSegRange: NSRange?
        var xselSegSaved: [(NSRange, UIColor?)] = []
        /// 已做全量布局的文本签名（内容+宽度）：未变
        /// 则跳过 ensureLayout，防滚动期反复全量布局。
        var laidOutSig = ""
        init(_ p: BlockTextView) { parent = p }

        func textViewDidBeginEditing(_ tv: UITextView) {
            parent.editor?.editingBlockId = parent.block.id
            // 进入文本编辑即散原子块选中态（F-08，
            // Web clearSelect 同口径）。
            parent.editor?.selectedBlockId = nil
            // 焦点事件不记账（refactor_undo_
            // history_core）：旧形态在此压「会话
            // 锚」（撤销回到会话始），锚的产生频
            // 率由焦点抖动决定而非编辑事实，压栈
            // 顺带清重做尾/断合并链——0.9.78 真
            // 机三轮实证的生产侧污染源，整组退
            // 役。会话返回点由首键馈入的变更前快
            // 照给出（noteTextWillChange），撤销
            // 粒度不缺。
        }

        func textViewDidEndEditing(_ tv: UITextView) {
            // 聚焦请求收口（fix_focus_request_
            // revoke）：本块失焦即撤销指向本块的
            // 待投递聚焦请求——请求投递成功后的
            // 清账在异步块内，done/辞焦落在其先
            // 时残留请求会在辞焦后更新轮被重新
            // 投递、把本块拉回编辑（0.9.92 判读
            // §1.3）。目标限定：焦点迁移中他块的
            // 新请求不经此面误杀（撤销单点注）。
            parent.editor?.revokePendingFocusRequest(
                target: parent.block.id, via: "endEditing")
            // 字体待补重建（fix_dynamic_type_follow）：
            // 持焦期间类别变更只换了 font/typingAttr-
            // ibutes，失焦后在此整串重建补齐快照字体
            // （此时已非第一响应者、组字必已收口）。
            if pendingFontRefresh {
                pendingFontRefresh = false
                parent.reloadContent(tv)
            }
            if parent.editor?.editingBlockId == parent.block.id {
                // MD 段落的编辑→预览迁移记行
                // （fix_math_render_chain）：Done/
                // 失焦后「完全没有渲染效果」的定
                // 界面——本行与 BlockRow 的 EDIT
                // md branch 行成对，前者在而后者
                // 不至 = 行重评断、本行缺失 = 失
                // 焦链未达。仅 MD 段落记（常态段
                // 落不入账、噪音有界）。
                if parent.editor?.mdKind(
                    for: parent.block) != "none" {
                    DiagLog.shared.log(.info,
                        "EDIT md leave \(parent.block.id)")
                }
                parent.editor?.editingBlockId = nil
                // 失焦转预览时点补尾随空段（Web 口径）。
                parent.editor?.materializeMdTrails()
            }
        }

        /// 撤销检查点馈入（E2/F-10 爆发合并）：普通
        /// 文本放行点在变更落模型前调——快照取本键
        /// 前的模型态、选区取被替换范围（字符口径
        /// 在 EditorModel.noteTextWillChange 内换
        /// 算）。结构支（拆/并/插行）走各自 op 的
        /// pushHistory，不经此面。replacement 随行
        /// 穿入：模型侧据「非空范围被非空文本替
        /// 换」判选区替换断链（纯删除 replacement
        /// 为空、不在此列）。
        private func feedUndoCheckpoint(
            _ tv: UITextView, _ range: NSRange,
            replacement: String) {
            parent.editor?.noteTextWillChange(
                blockId: parent.block.id,
                text: tv.text ?? "", range: range,
                replacement: replacement)
        }

        func textView(_ tv: UITextView,
                      shouldChangeTextIn range: NSRange,
                      replacementText text: String) -> Bool {
            guard let ed = parent.editor,
                  tv.markedTextRange == nil,
                  parent.block.isText
                    || parent.block.type == "list-item"
            else { return true }
            // F-09 一期：跨块选区在位时一切文本变更
            // 经选区替换漏斗（Web keydown 接管的软件
            // 键盘等价面）——回车 = enter 替换，其余
            // （键入/删除/多行插入）= 整段替换；组字
            // 中不达此处（上方 marked 守卫 + 组字开
            // 始收拢双保险），斜杠等块内流程亦不达
            // （选区在位时击键先归替换，Web 同序）。
            if ed.xsel != nil {
                if text == "\n" {
                    ed.replaceXSel(text: "", enter: true)
                } else {
                    ed.replaceXSel(text: text, enter: false)
                }
                return false
            }
            let full = tv.attributedText
                ?? NSAttributedString()
            let loc = min(range.location, full.length)
            let end = min(range.location + range.length,
                          full.length)
            let before = full.attributedSubstring(
                from: NSRange(location: 0, length: loc))
            let after = full.attributedSubstring(
                from: NSRange(location: end,
                              length: full.length - end))
            if text.contains("\n") {
                if text == "\n",
                   ed.slashBlockId == parent.block.id {
                    // 斜杠面板在位时软件键盘回车 = 执行
                    // 选中命令（audit_full_20261129
                    // A-2）：硬件回车经 handleKey 同路
                    // 先行消费，软件回车旧形态直达拆块
                    // 且 slashBlockId 不清、面板悬在旧块
                    // 上——两路口径在此对齐。
                    ed.slashApplySelected()
                    return false
                }
                if parent.block.type == "codeBlock" {
                    // 代码块内换行是正文（E2 检查点：
                    // 普通文本放行前馈入撤销合并）。
                    feedUndoCheckpoint(
                        tv, range, replacement: text)
                    return true
                }
                if text == "\n",
                   (tv as? EditorTextView)?.shiftHeld
                       == true {
                    // Shift+Enter 软换行（Web 口径）：块内
                    // 换行不拆块，放行原生插入（E2 检查
                    // 点同代码块支）。
                    feedUndoCheckpoint(
                        tv, range, replacement: text)
                    return true
                }
                // 回车拆块 / 粘贴多行拆块（E17）：统一走
                // insertLines（列表项在列表内续项）。
                let lines = text
                    .replacingOccurrences(of: "\r\n", with: "\n")
                    .components(separatedBy: "\n")
                if text == "\n" && parent.listParent == nil
                    && (parent.block.type == "heading"
                        || parent.block.type == "callout") {
                    // 标题/Callout 回车不拆文本（Web 口径）：
                    // 整段保留、其后插空段落。
                    ed.headingEnter(parent.block)
                } else if text == "\n"
                    && parent.listParent == nil
                    && (parent.block.type == "todo"
                        || parent.block.type == "quote")
                    && parent.block.text.isEmpty {
                    // T-4：空待办/空引用回车 = 自身转
                    // 段落退出（Web 调优口径，不再产一
                    // 个空同型块）。
                    ed.exitEmptyBlock(parent.block)
                } else if text == "\n"
                    && parent.listParent == nil {
                    ed.splitBlock(parent.block, before: before,
                                  after: after)
                } else if text == "\n",
                          let list = parent.listParent,
                          parent.block.text.isEmpty {
                    // 空项回车 = 退出列表（Web 口径）。
                    ed.exitListItem(list: list,
                                    item: parent.block)
                } else {
                    ed.insertLines(parent.block,
                                   listParent: parent.listParent,
                                   before: before, lines: lines,
                                   after: after)
                }
                return false
            }
            if text.isEmpty && range.location == 0
                && range.length == 0 {
                // 段首退格并块（列表项走列表口径）。
                if let list = parent.listParent {
                    ed.mergeListItemBackward(
                        list: list, item: parent.block)
                } else {
                    ed.mergeBlockBackward(parent.block)
                }
                return false
            }
            if text.isEmpty && range.length == 0
                && range.location > 0
                && range.location
                    == (tv.text as NSString).length
                && ed.slashBlockId == nil {
                // 块末前向删除并块（B-05，与段首退格
                // 对称）：前向删除在块末的空变更即此
                // 形（块内删下一字是 (loc,1) 不入本
                // 支）；斜杠面板在位时不并块（按键面
                // handleKey 同守卫）。
                if let list = parent.listParent {
                    ed.mergeListItemForward(
                        list: list, item: parent.block)
                } else {
                    ed.mergeBlockForward(parent.block)
                }
                return false
            }
            // 普通文本放行（键入/删除/粘贴文本）：E2
            // 检查点——变更落模型前馈入撤销合并。
            feedUndoCheckpoint(
                tv, range, replacement: text)
            return true
        }

        /// 粘贴图片成块（E17）：当前块后插图片块。
        /// 列表项内粘图以父列表块为锚（列表后插图
        /// 片块）并恒消费（audit_full_20261129
        /// A-3）：旧形态列表项两路皆拒又不消费，穿
        /// 透 super.paste 把图片作 NSTextAttachment
        /// 插入文本，附件位 U+FFFC 随 runs 回读落盘
        /// 成不可见脏字符——图没成块、数据被污染。
        func handlePasteImage(data: Data) -> Bool {
            guard let editor = parent.editor else {
                return false
            }
            let anchor = parent.listParent ?? parent.block
            editor.insertPastedImage(block: anchor,
                                     data: data)
            return true
        }

        /// 粘贴分流入口：按当前选区切 before/after 交给
        /// EditorModel 判成卡（仅顶层文本块）。
        func handlePaste(text: String, tv: UITextView)
            -> Bool {
            // F-09 一期：跨块选区在位时粘贴 = 整段
            // 替换（Web paste 同位，先于成卡分流；
            // 锚点为列表项时亦然，Web 任意可编辑宿
            // 主同口径）。
            if let editor = parent.editor,
               editor.xsel != nil {
                editor.replaceXSel(text: text, enter: false)
                return true
            }
            guard parent.listParent == nil,
                  let editor = parent.editor else {
                return false
            }
            let base = Marks.baseFont(for: parent.block)
            let suppress = parent.block.type == "todo"
                && parent.block.checked
            let full = tv.attributedText
                ?? NSAttributedString()
            let sel = tv.selectedRange
            let beforeAttr = full.attributedSubstring(
                from: NSRange(location: 0,
                              length: sel.location))
            let afterStart = sel.location + sel.length
            let afterAttr = full.attributedSubstring(
                from: NSRange(location: afterStart,
                              length: full.length - afterStart))
            return editor.handlePaste(
                block: parent.block, text: text,
                beforeRuns: Marks.runs(
                    from: beforeAttr, base: base,
                    suppressStrikethrough: suppress),
                afterRuns: Marks.runs(
                    from: afterAttr, base: base,
                    suppressStrikethrough: suppress))
        }

        /// 斜杠量测 + 刷新单点：文本变更与纯选区移动
        /// 共用（audit_full_20261129 A-2）。斜杠面板触
        /// 发/过滤跟随文本与选区（块内任意位置 token，
        /// 含列表项；判定在 EditorModel）。横向锚
        /// （J2-F18）：选区末端光标矩形换算到窗口 X，
        /// 随本次更新一并交给 updateSlash。旧形态只有
        /// didChange 刷：打出 /he 后点按同块别处或方
        /// 向键移光标（无文本变更）面板不关、token 区
        /// 间陈旧，其后点面板行/回车按旧区间删字——
        /// didChangeSelection 对在位块同路补刷后，移
        /// 开即关、移回重判，陈旧会话不复存在。
        func refreshSlash(_ tv: UITextView) {
            var caretX: CGFloat? = nil
            var caretLineTop: CGFloat? = nil
            var caretLineBottom: CGFloat? = nil
            if let end = tv.position(
                from: tv.beginningOfDocument,
                offset: tv.selectedRange.location
                    + tv.selectedRange.length) {
                // 同一光标矩形一并给纵向行锚（B-03：
                // 行上下缘窗口 Y，面板定顶吃光标行）。
                let rect = tv.convert(
                    tv.caretRect(for: end), to: nil)
                caretX = rect.minX
                caretLineTop = rect.minY
                caretLineBottom = rect.maxY
            }
            parent.editor?.updateSlash(
                for: parent.block, selUTF16: tv.selectedRange,
                caretX: caretX, caretLineTop: caretLineTop,
                caretLineBottom: caretLineBottom)
        }

        func textViewDidChange(_ tv: UITextView) {
            // 文本变更散目标列会话（Web input 口径）。
            parent.editor?.resetArrowGoal()
            // 组字守卫（F-01，Web 组字期模型冻结口
            // 径）：marked 中间态不入模型——runs/text
            // 不写、不排保存（onChange 即 scheduleSave
            // 的 0.6s 防抖落盘）、不触发斜杠扫描；与
            // 本文件既有三处组字守卫（shouldChange 的
            // 结构拦截、方向键不消费、updateUIView 禁
            // 反写）同口径补齐最后一面。marked 清除
            // 后一拍（提交/取消的 didChange）走下方
            // 全量同步，终态同源无残留（提交瞬间全
            // 量重算 runs 的既有口径不变）。
            if tv.markedTextRange != nil {
                // F-09 一期组字收拢（Web composition-
                // start 同位，挂同一组字判定点、不另
                // 起守卫）：组字开始即收拢跨块选区到
                // 焦点端——组字文本只落焦点端块的原
                // 生面，绝不经 replaceRange（收拢本
                // 体 nil 守卫、逐 marked 更新重复调
                // 无副作用）。
                parent.editor?.collapseXSel()
            }
            guard tv.markedTextRange == nil else { return }
            parent.block.runs = Marks.runs(
                from: tv.attributedText,
                base: Marks.baseFont(for: parent.block),
                suppressStrikethrough: parent.block.type
                    == "todo" && parent.block.checked)
            parent.block.text = tv.text
            parent.onChange()
            refreshSlash(tv)
            // 智能前缀尾扫（F-02，Web inputSync 消息
            // 尾 apply_smart_prefix 同位）：文本落模
            // 型后扫全 doc 转首个命中段落；组字期已
            // 在上方守卫早退、不会以拼音中间态命中。
            parent.editor?.applySmartPrefixIfNeeded()
        }

        // F-09 一期失效对账（Web selectionchange 对
        // 账同构，挂既有选区变化回调面）：原生选区
        // 变化即与跨块选区对账——组字先收拢、非空
        // 选区或落点离锚点即清选（判定本体在桥接
        // 层 noteXSelNativeSelection，单点）。二期
        // 活动端跟踪同挂此回调、先行记（与 xsel 在
        // 位无关，推定本体在 EditorTextView.
        // noteXSelSelection）。
        func textViewDidChangeSelection(_ tv: UITextView) {
            (tv as? EditorTextView)?.noteXSelSelection()
            // 纯选区移动同路刷斜杠（A-2）：面板在位块
            // 的 token 区间随光标重判；组字期不刷（与
            // didChange 的组字守卫同口径）。
            if tv.markedTextRange == nil,
               let ed = parent.editor,
               ed.slashBlockId == parent.block.id {
                refreshSlash(tv)
            }
            guard let ed = parent.editor, ed.xsel != nil
            else { return }
            ed.noteXSelNativeSelection(
                blockId: parent.block.id,
                location: tv.selectedRange.location,
                length: tv.selectedRange.length,
                marked: tv.markedTextRange != nil)
        }
    }
}

// 编辑器文本视图（自 MomentEditorText.swift 拆出，
// fix_editor_body_tap_focus 体量锁 [216] 治理：
// EditorTextView（UITextView 子类：粘贴分流/按键
// 转发/选区活动端推定/点按落焦入口）独立成册，
// 与 BlockTextView（UIViewRepresentable）分工；
// 纯搬移零行为变更，ETEXTALL 合读面拼接序随之
// 改为本文件在先（旧单文件声明序）。
import Foundation
import SwiftUI
import UIKit

// ── 自适应高度 UITextView（系统输入法组字） ─────────
/// 编辑器文本视图：粘贴先过分流（成卡判定），消费则
/// 不走原生粘贴（Web paste 口径）。
final class EditorTextView: UITextView {
    var onPasteText: ((String) -> Bool)?
    var onPasteImage: ((Data) -> Bool)?
    /// 游程协调器路由（文本层原生化重构）：非空
    /// = 本视图是游程视图——按键面走 RunCoordi-
    /// nator.handleRunKey、长按否决走段级裁决、
    /// 选区拖动观测不装（游程内拖选原生、无跨
    /// 块交接）。RunTextView.makeUIView 注入、
    /// dismantle 时清。
    weak var runCoordinator: RunCoordinator?
    /// 布局回调钩（游程量测面）：RunTextView 注入
    /// ——layoutSubviews 后由 RunCoordinator 做
    /// 段帧量测/量测回写/缘饰定位/拾起锚注册。
    var onLayoutSubviews: (() -> Void)?

    override func layoutSubviews() {
        super.layoutSubviews()
        onLayoutSubviews?()
    }
    /// 入窗回调（补丁债偿还批一 A-1）：由
    /// BlockTextView 注入——新建篇初始落焦认领
    /// 的入窗单点。视图真入窗是认领的因果时刻
    /// （window != nil 保证），替代转场宿主旧
    /// 0.2s 定时重开门的近似兜底（已删）。
    var onDidMoveToWindow: (() -> Void)?

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil {
            // 选区拖动观测入窗重扫（迟装的文本交
            // 互识别器在此补齐观测，幂等）。游程视
            // 图不装：游程内拖选全原生、无跨块交
            // 接面（文本层原生化重构）。
            if runCoordinator == nil {
                installSelectionDragObservation()
            }
            onDidMoveToWindow?()
        } else {
            // 离窗兜底释放选区锁滚（视图拆除中识
            // 别器终态可能不再投递，锁不许悬空）。
            releaseSelScrollLock()
            // 触摸跨块会话同面兜底（fix_selection_
            // cross_empty_20261205）：会话与对账暂
            // 停面同生命周期，离窗必清、不悬空。
            // 游程视图无此会话（恒不建立）。
            if runCoordinator == nil {
                navEditor?.selDragAbort()
            }
        }
    }

    /// 长按分工的文本侧执行点（fix_editor_tap_
    /// session 机制替换，SEL238 状态门整段退役）：
    /// 本视图的可选性恒开（isSelectable 无人赋
    /// 值、UIKit 默认 true）——点按落焦与编辑中
    /// 选区全走 UIKit 原生面，无旁路识别器、无
    /// 状态门。唯一被仲裁的是长按一族（选区/放
    /// 大镜的 UILongPressGestureRecognizer）：
    /// 非本块编辑中即否决其启动，长按由此独归
    /// DragPressEngine 拾起。否决点是 UIKit 给
    /// 视图对自身识别器的唯一裁决面，裁决在识
    /// 别器将启的同步瞬间读 editingBlockId（由
    /// didBegin/EndEditing 同步置清、无声明式更
    /// 新轮介入），不存在门同步时序。规则本体
    /// 不在此重述：与拾起侧 dragAllowed 同源消
    /// 费 EditorModel.isEditingTextBlock（分工
    /// 只一处说了算，见该谓词注与报告 Q1–Q3）。
    /// 点按/双击识别器不在否决面：单点原生落
    /// 焦、双击原生选词，均为编辑会话的正道。
    override func gestureRecognizerShouldBegin(
        _ gr: UIGestureRecognizer) -> Bool {
        // 游程视图的段级否决（文本层原生化重
        // 构）：与拾起共用一视图，裁决按触点段
        // 走 RunCoordinator.shouldAllowSelection-
        // Press（块面否决点的段级等价形态）。
        if gr is UILongPressGestureRecognizer,
           let rc = runCoordinator {
            return rc.shouldAllowSelectionPress(
                tv: self, point: gr.location(in: self))
        }
        if gr is UILongPressGestureRecognizer,
           let ed = navEditor, let bid = navBlockId {
            // 否决裁决记行（fix_editor_selection_
            // drag_arbitration，红线第 9 条决策点
            // 覆盖）：本点是长按分工的唯一裁决面，
            // 此前全程无记行——真机「长按无选区」
            // 的非事件在 Diag 里不可判读（0.9.116
            // 装机三例长按后无 sel 行、裁决对错无
            // 证）。裁决与记行同点同值：vetoed 即
            // 规则单点求值的否决结论，editing/
            // allow 两值由其派生、与返回值恒同
            // 值，装机对位 EDIT sel span 行判层。
            let vetoed = !ed.isEditingTextBlock(bid, isText: true)
            DiagLog.shared.log(.info,
                "EDIT sel veto \(bid) "
                + "editing=\(vetoed ? 0 : 1) "
                + "allow=\(vetoed ? 0 : 1)")
            if vetoed { return false }
        }
        return true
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
        // 游程视图：原生全选限本游程（主线裁定
        // D-3，选区界的必然推论），不升虚拟选区。
        if runCoordinator != nil {
            super.selectAll(sender)
            return
        }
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
        // 游程视图按键面（文本层原生化重构）：走
        // RunCoordinator.handleRunKey（游程内归
        // 原生、仅边缘消费），不入块面 handleKey
        // （其块内坐标假设对游程不成立）。
        if let runCoordinator {
            for p in presses
            where runCoordinator.handleRunKey(self,
                                              press: p) {
                return
            }
            super.pressesBegan(presses, with: event)
            return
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

    // ── 选区拖动相（fix_editor_selection_drag_
    // arbitration）──
    /// 实现存在性定性（本线 git 考古 + 全树普查，
    /// 报告 §一）：编辑块内跨行拖选这条路径**自
    /// 始无应用侧实现**——历代与选区相关的代码只
    /// 有分工/状态三层（[236] 选区门、TF239 意图
    /// 谓词、116 否决点），拖动相（触点跟随/位置
    /// 推进/滚动让行）零代码、整体托付 UITextView
    /// 原生拖动；而原生拖动在本 App 的自定义容器
    /// （SwiftUI ScrollView + 交互式键盘收起 +
    /// 祖先识别器族）内从未被真机验证成立过（桥
    /// 景 grades 自诞生声明 gestureArbitration=
    /// unknown；113 报告 §2.2 已把编辑块内路径判
    /// code-clean、把「滚动面偷拖」登记为机制 S
    /// 未证推测并明确不落码，其 C2 真手指确认项
    /// ① 正是本轮 116 装机复报的同一手势）。故
    /// 病因不是「机制冲突压制了既有实现」，而是
    /// **让行从未实现**：原生拖动无所有者，116
    /// 真机 Diag 的形态（选区更新单次跳变、选区
    /// 已立后继续拖动被页面滚动接管 SCROLL
    /// v≈600 而选区冻结）是无让行时的必然呈现。
    /// 本面为拖动相首次建立应用侧所有权，三件
    /// （③为 fix_selection_cross_empty_20261205
    /// 续补：117 后跨块交接仍缺，装机实报选区跨
    /// 不了块界/空段——交接本体在 MomentEditor-
    /// SelDrag.swift，本面只转发 .changed 的窗
    /// 口点与终态收口）：
    /// ① 观测：对本视图自有识别器族（长按 + pan，
    ///    排除本视图自身滚动 pan）挂 target 观测
    ///    其状态变迁——只观测、不改其仲裁参数；
    ///    识别器清单首装时记行（平台构成入账，
    ///    iOS 版本漂移时判读有据）。
    /// ③ 跨块交接：.changed 的窗口点转发模型面
    ///    （selDragMoved），拖点越出宿主块行盒即
    ///    把选区交接给 F-09 虚拟选区；终态由
    ///    selDragEnded 收口（跨块保 xsel 并收拢
    ///    原生选区于锚、回块内交还原生选区）。
    /// ② 锁滚：任一被观测识别器在「本视图为第一
    ///    响应者」时进入 began，即按 DragPress-
    ///    Engine 拾起已证的同式锁住祖先滚动视图
    ///    （isScrollEnabled=false，pan 随之取消、
    ///    无从接管拖动相），识别器终态（ended/
    ///    cancelled/failed）即恢复。锁只存在于
    ///    选区手势存续期：点按/普通滚动（无识别
    ///    器 began）永不入锁，滚动口径零变更。
    /// 释放三面兜底：识别器终态 / 失焦（Coord-
    /// inator endEditing 调用）/ 离窗（didMove-
    /// ToWindow window==nil），恒幂等。
    private var selObservedIds: Set<ObjectIdentifier> = []
    /// 已观测识别器数（桥景回读面：观测在位判据）。
    private(set) var selObservedCount = 0
    private weak var selLockedScrollView: UIScrollView?
    private var selLockHeld = false

    /// 观测安装（makeUIView 与入窗两面调用，幂
    /// 等重扫：文本交互的识别器若迟装，入窗重扫
    /// 补齐；已观测者以身份集去重）。
    func installSelectionDragObservation() {
        var names: [String] = []
        for gr in gestureRecognizers ?? [] {
            let isLP = gr is UILongPressGestureRecognizer
            let isPan = gr is UIPanGestureRecognizer
            names.append(String(describing:
                type(of: gr)))
            guard isLP || isPan,
                  gr !== panGestureRecognizer
            else { continue }
            let oid = ObjectIdentifier(gr)
            if selObservedIds.insert(oid).inserted {
                gr.addTarget(self,
                    action: #selector(selRecognizerFired(_:)))
                selObservedCount += 1
            }
        }
        // 识别器清单记行（每会话一次）：类名全集
        // 是平台构成事实——拖动识别器的类名/在位
        // 随 iOS 版本可变，装机判读先看本行确认
        // 观测面真实构成，不凭假设。
        DiagLog.shared.logOnce(
            "sel-recog-inventory", .info,
            "EDIT sel recog n=\(names.count) "
            + names.joined(separator: ","))
    }

    @objc private func selRecognizerFired(
        _ gr: UIGestureRecognizer) {
        guard isFirstResponder,
              let bid = navBlockId else { return }
        let kind =
            gr is UILongPressGestureRecognizer
            ? "lp" : "pan"
        switch gr.state {
        case .began:
            DiagLog.shared.log(.info,
                "EDIT sel drag \(bid) kind=\(kind) "
                + "state=began loc=\(selectedRange.location) "
                + "len=\(selectedRange.length)")
            engageSelScrollLock(bid)
        case .changed:
            // 触摸跨块交接转发（fix_selection_
            // cross_empty_20261205）：窗口点 + 活
            // 动端推定交模型面裁决——未越出宿主块
            // 行盒时模型面恒不介入，块内拖选仍走
            // 平台原生路径；越出后选区交接给虚拟
            // 选区（MomentEditorSelDrag.swift）。
            navEditor?.selDragMoved(
                tv: self, originId: bid,
                focusAtEndHint: xselFocusAtEnd,
                point: gr.location(in: nil))
        case .ended, .cancelled, .failed:
            let name = gr.state == .ended ? "ended"
                : gr.state == .cancelled ? "cancelled"
                : "failed"
            DiagLog.shared.log(.info,
                "EDIT sel drag \(bid) kind=\(kind) "
                + "state=\(name) loc=\(selectedRange.location) "
                + "len=\(selectedRange.length)")
            // 跨块会话终态收口先于锁释放：收口读
            // 的是手势终局的选区端点，与锁无涉，
            // 序上先记 end 行再记 lock off 行。
            navEditor?.selDragEnded(tv: self)
            releaseSelScrollLock()
        default:
            break
        }
    }

    private func engageSelScrollLock(_ bid: String) {
        guard !selLockHeld else { return }
        var cur = superview
        while let c = cur {
            if let sv = c as? UIScrollView {
                if sv.isScrollEnabled {
                    sv.isScrollEnabled = false
                    selLockedScrollView = sv
                    selLockHeld = true
                    DiagLog.shared.log(.info,
                        "EDIT sel lock \(bid) on")
                }
                return
            }
            cur = c.superview
        }
    }

    /// 锁释放单点（恒幂等）：识别器终态 / 失焦 /
    /// 离窗三面共用；只恢复本面亲手锁住的那枚
    /// 滚动视图（与 DragPressEngine 的无条件恢
    /// 复分工：引擎锁归引擎、本面锁归本面，交
    /// 叠窗口以先终结者恢复为界——双锁同存只
    /// 发生于选区手势与他块拾起的双指交叠，无
    /// 单指路径可达）。
    func releaseSelScrollLock() {
        guard selLockHeld else { return }
        selLockHeld = false
        selLockedScrollView?.isScrollEnabled = true
        selLockedScrollView = nil
        if let bid = navBlockId {
            DiagLog.shared.log(.info,
                "EDIT sel lock \(bid) off")
        }
    }
}

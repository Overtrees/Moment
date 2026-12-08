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

    /// 光标高钳制（fix_ios_caret_enter_20261208）：
    /// 节奏段落样式 lineHeightMultiple 1.75 下，空
    /// 行（extra line fragment）系统 caretRect 高
    /// = 整行高（量测 36pt），有字行 caret 高 =
    /// 字形升降部（21pt）——回车落空行即大蓝条、
    /// 与文末小条同帧并见成双条。钳至当前输入字
    /// 体升降部高并在原矩形内居中：空/有字行光标
    /// 同高，行盒/行距/落点几何零变（导航读面取
    /// caretRect 中心带、仍落本行区间）。
    override func caretRect(
        for position: UITextPosition) -> CGRect {
        var rect = super.caretRect(for: position)
        let f = (typingAttributes[.font] as? UIFont)
            ?? font
        guard let f else { return rect }
        let h = f.ascender - f.descender
        if rect.height > h {
            rect.origin.y += (rect.height - h) / 2
            rect.size.height = h
        }
        return rect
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
            onDidMoveToWindow?()
        }
    }

    /// 长按裁决面（文本层原生化重构后）：本视
    /// 图的可选性恒开（isSelectable 无人赋值、
    /// UIKit 默认 true）——点按落焦与选区全走
    /// UIKit 原生面。长按一族仅游程视图在此裁
    /// 决（段级否决，见函数内注）；单块视图恒
    /// 放行——块面否决点已退役（设计 §1.4），
    /// 拾起仲裁归 DragPressEngine 单点。点按/
    /// 双击识别器不在裁决面：单点原生落焦、双
    /// 击原生选词，均为编辑会话的正道。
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
        // 块面否决点退役（文本层原生化重构，设
        // 计 §1.4）：非编辑态长按起选为目标行为
        // 本身（备忘录口径）、拾起仲裁归 Drag-
        // PressEngine 单点；单块文本视图（code-
        // Block/MD 段）不再在此裁决长按。
        return true
    }
    /// 跨块方向键导航的模型钩（BlockTextView 注入）：
    /// pressesBegan 先问 EditorModel.handleKey，消费
    /// 则默认光标移动不发生。
    weak var navEditor: EditorModel?
    var navBlockId: String?
    /// 硬件键盘 Shift 按压态（Shift+Enter 软换行判定；
    /// UITextViewDelegate 不带修饰键，只能在按键事件
    /// 层跟踪）。写入面 = presses 三法；内部可见是为桥
    /// 景 enter_split 的负对照留同体驱动面（UIPresses-
    /// Event 不可构造、场景无法伪造按键事件）。
    var shiftHeld = false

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

    /// 全选：系统原生行为——游程视图限本游程
    /// （主线裁定 D-3，选区界的必然推论）、单
    /// 块视图限本块；旧虚拟选区升格面（F-09）
    /// 随 xsel 体系退役（文本层原生化重构）。
    /// 复制/剪切同理走系统原生（覆写已删）。
    override func selectAll(_ sender: Any?) {
        super.selectAll(sender)
    }

    override func pressesBegan(_ presses: Set<UIPress>,
                               with event: UIPressesEvent?) {
        // 按本拍 modifierFlags 直接赋值（与
        // pressesEnded 同式）：旧形态只置 true
        // 不清——Shift 释放拍若未达本视图（失
        // 焦/事件改投），shiftHeld 陈旧恒真，
        // 其后普通回车被误判 Shift+Enter 软换
        // 行不拆块。无 event 时清（无修饰事实
        // 不臆测按压态）。
        shiftHeld = event?.modifierFlags
            .contains(.shift) ?? false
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

}
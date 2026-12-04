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

    /// 正文点按聚焦入口（fix_editor_body_tap_focus，
    /// 2026-12-04）：SEL238 选区门关闭时 UITextView
    /// 自身的点按落焦随文本交互一并停摆（0.9.114
    /// 真机实报：点正文无光标无键盘；桥复现 claim
    /// ok=1 而 EDIT focus begin 恒缺席、editing-
    /// BlockId 恒不置位）——点按入口改由本识别器
    /// 承担：非编辑块点按 → 写聚焦意图（focus-
    /// BlockId + 点位落点）→ 认领单点投递（门谓词
    /// 含意图项、投递时门已开，见 selGateWanted）。
    /// cancelsTouchesInView=false 旁观式挂载：编
    /// 辑中系统点按（落点/双击选词）全程不受扰，
    /// 本识别器只在非编辑态由 handler 守卫放行。
    override init(frame: CGRect,
                  textContainer: NSTextContainer?) {
        super.init(frame: frame,
                   textContainer: textContainer)
        installFocusTap()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        installFocusTap()
    }

    private func installFocusTap() {
        let tap = UITapGestureRecognizer(
            target: self,
            action: #selector(focusTapFired(_:)))
        tap.cancelsTouchesInView = false
        addGestureRecognizer(tap)
    }

    /// 最近一次按下时刻（点按时长守卫源）：长按
    /// 拾起后的同位松手（≥480ms）不误报点按；拖
    /// 动由点按识别器自身的移动容差自败。
    private var focusTapDownAt: Date?

    @objc private func focusTapFired(
        _ gr: UITapGestureRecognizer) {
        guard let ed = navEditor, let bid = navBlockId
        else { return }
        // 已在本块编辑中（系统点按自理落点）、意
        // 图已在途、卡菜单在席（拾起呈现面）：不
        // 重复投递。
        guard ed.editingBlockId != bid,
              ed.focusBlockId != bid,
              ed.cardMenuBlockId == nil else { return }
        if let down = focusTapDownAt,
           Date().timeIntervalSince(down) > 0.35 {
            return
        }
        var caret = -1
        if let pos = closestPosition(
            to: gr.location(in: self)) {
            // UITextInput 偏移与 selectedRange 同
            // 为 UTF-16 口径；pendingCaretOffset
            // 消费面为字符口径，换算单点在此。
            let u16 = offset(
                from: beginningOfDocument, to: pos)
            let s = text ?? ""
            caret = String(decoding:
                s.utf16.prefix(max(0, u16)),
                as: UTF16.self).count
            ed.pendingCaretOffset = caret
        } else {
            ed.focusCaretEnd = true
        }
        // 意图置位恒在落点之后：认领消费读到的落
        // 点即本点位（与画布路径同序）。
        ed.focusBlockId = bid
        DiagLog.shared.log(.info,
            "EDIT tap focus \(bid) at=\(caret)")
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
        focusTapDownAt = Date()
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

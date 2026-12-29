// ── 标题字段执行器（审计 B-4，方案
// plan_title_tap_caret.md 路径 B）──
// 标题胶囊的输入字段由 SwiftUI TextField 换为
// UITextField 的 UIViewRepresentable：SwiftUI
// TextField 无选区编程面，截断点按的落点映射
// 无处施加（B-4 proven）。建模照 BlockTextView
// 的 Coordinator 纪律。
//
// 分工钉死：titleFocused 的单一真相是
// TitleFieldControl.focused（普通 Bool 状态，
// 由 EditorHeaderView 持有）；本文件只做执行
// 器——true → becomeFirstResponder、false →
// resignFirstResponder，会话的开始/结束语义
// （快照/提交/Diag）经 onBeginEditing /
// onEndEditing 回到 EditorHeaderView 单点处
// 理，不在此复制第二份。
//
// 收敛律（方案 R1）：textFieldDidEndEditing 无
// 条件回写 focused = false——真实第一响应者
// 才是会话事实源，状态位与之漂移时以委托回
// 调为准合流（其提交与失焦支路等价，
// commitTitle 幂等防双重提交）。
//
// 尺寸契约（0.9.56 竖排渲染异常根治，定案
// fix_title_vertical_render.md）：representable
// 不实现 sizeThatFits 时，SwiftUI 按缺省口径
// 协商尺寸——字段成为纵向可伸缩的灵活视图。
// 胶囊内 VStack 总高恒 66：横排只有字段一行，
// 伸缩被自身居中吸收、无可见后果；竖排字段
// 行与定高的 meta 行共居 66，灵活行吞掉全部
// 余高（≈50），两行组不再成组居中——meta 被
// 顶到胶囊底边贴边、标题与 meta 间裂开大空
// 档（用户实报）。旧 SwiftUI TextField 横向灵
// 活、纵向定高，故无此象。契约钉死：宽随提
// 议（definite 时回告提议宽，与旧字段填满标
// 题行同义）、高恒回告字段自身按该宽量得的
// 一行自然高（量测与渲染同体、纵向提议不
// 采）——与 BlockTextView 的 sizeThatFits 纪
// 律同门。两分支共用同一 representable，契
// 约对两分支同构生效，不在分支处打补丁。

import SwiftUI
import UIKit

/// 标题字段控制面：焦点状态位（单一真相）+
/// 待施加落点记号 + 选区回读面。
final class TitleFieldControl: ObservableObject {
    /// 焦点状态位：置 true 的入口只有胶囊具名
    /// 入口（activateTitleFromCapsule）与驱动注
    /// 册动作；置 false 经 Enter/Esc/点外辞焦
    /// 与 didEndEditing 收敛回写。
    @Published var focused = false
    /// 待施加落点记号（方案 P5）：点按时刻以呈
    /// 现态几何定格（标量位 + UTF-16 偏移），聚
    /// 焦落定后只施加、不重算；消费或弃置后即
    /// 清，不跨会话残留（didEndEditing 亦清）。
    var pendingCaret: (scalar: Int, utf16: Int)?
    /// 当前选区起点 UTF-16 偏移回读（Coordinator
    /// 在选区变化与落点施加后维护）：方案 P7 的
    /// 单位实证面 + 驱动状态读的来源。
    var caretUTF16 = 0
    /// 组字态（m-01）：Coordinator 在 editingChanged
    /// / 选区变化时按字段 markedTextRange 维护、
    /// 会话结束清零；EditorView 的 handleEscape 标
    /// 题支据此让行（组字中 Esc 归输入法）。
    var composing = false
    /// 字段视图弱引用（设备几何探针的读源，
    /// fix_title_center_short_text）：represen-
    /// table 在 make/update 时登记，字段本体由
    /// SwiftUI 层级持有、此处不强引。探针经本
    /// 引用读设备真实布局（帧/caretRect），是
    /// 标题居中首次获得设备侧量测的通道——此
    /// 前三修皆只有宿主模型与截图像素两面。
    weak var fieldView: UITextField?

    /// 几何读数单串（窗口坐标，一次读成串保
    /// 同瞬）：「f=<x>,<w>;g=<l>,<r>;c=<x>;
    /// t=<x>,<w>;s=<x>;p=<l>,<r>;pf=<pt>;
    /// ph=<pt>」——f 字段帧、g 字形块两缘
    /// （非空文本时经 caretRect 取首尾插入
    /// 位 x，即字形块左右缘的布局真值）、
    /// c 空文本时插入点 x（系统原行为：落
    /// 占位行起始缘，fix_title_caret_
    /// start）、t 文本绘制矩形、s 非空文
    /// 本时当前选区起点插入点 x（短编辑格
    /// caret 单独量的读源）、p 空文本时占
    /// 位字形块两缘、pf 字段现行字体点数、
    /// ph 占位属性串字体点数（两基对照读
    /// 数，fix_bridge_verify_followups）。
    /// 无字段/未挂窗回空串，探针据此判
    /// surface_missing。占位块的居中由 f
    /// 的帧偏差 + 段落样式（T24-11）合成
    /// 判读，p 只供占位格以块起始缘为参照
    /// 量光标落点。
    ///
    /// p 派生沿革（fix_bridge_verify_
    /// followups 量法改判，判据不变）：旧
    /// 派生以占位串的 advance 和（size()
    /// 口径，字体经 FontHub 类别构造）为
    /// 宽基、文本矩形中心 ± 半宽；
    /// 而空字段 caret 由字段现行字体治理
    /// ——f.font 经 adjustsFontForContent-
    /// SizeCategory 按视图类别自动缩放，
    /// 两基不同源：类别差一档时块缘恒偏
    /// ≈2.7pt（0.9.71 装机两跑同值 c=
    /// 173.3/blockL=176.0 定性为量法基线
    /// 漂移；app 侧 caretRect 覆盖恒零、
    /// 光标即系统原行为，非光标回归）。
    /// 现派生改经 TextKit：以字段现行字
    /// 体 + 占位串自带字距/段落样式、在
    /// textRect 宽容器内布局占位串，取
    /// usedRect 两缘——与 caret 同基同
    /// 引擎，pf/ph 两读数留档对照字体基。
    func titleGeometryString() -> String {
        guard let f = fieldView, f.window != nil
        else { return "" }
        func n(_ v: CGFloat) -> String {
            String(format: "%.1f", Double(v))
        }
        let fr = f.convert(f.bounds, to: nil)
        let tr = f.convert(
            f.textRect(forBounds: f.bounds),
            to: nil)
        var g = ""
        var c = ""
        var s = ""
        var p = ""
        var pf = ""
        var phs = ""
        if let font = f.font {
            pf = n(font.pointSize)
        }
        if let text = f.text, !text.isEmpty {
            let l = f.caretRect(
                for: f.beginningOfDocument)
            let r = f.caretRect(
                for: f.endOfDocument)
            let lx = f.convert(
                CGPoint(x: l.minX, y: 0),
                to: nil).x
            let rx = f.convert(
                CGPoint(x: r.minX, y: 0),
                to: nil).x
            g = "\(n(lx)),\(n(rx))"
            if let sel = f.selectedTextRange {
                let sc = f.caretRect(
                    for: sel.start)
                s = n(f.convert(
                    CGPoint(x: sc.minX, y: 0),
                    to: nil).x)
            }
        } else {
            let cr = f.caretRect(
                for: f.beginningOfDocument)
            c = n(f.convert(
                CGPoint(x: cr.minX, y: 0),
                to: nil).x)
            if let ph = f.attributedPlaceholder,
               ph.length > 0 {
                // TextKit 布局派生（函数头注
                // 沿革）：字段现行字体 + 占
                // 位串自带字距/段落样式，
                // textRect 宽容器、usedRect
                // 两缘换窗口坐标。
                let tb = f.textRect(
                    forBounds: f.bounds)
                var attrs: [NSAttributedString
                    .Key: Any] = [:]
                if let font = f.font {
                    attrs[.font] = font
                }
                if let kern = ph.attribute(
                    .kern, at: 0,
                    effectiveRange: nil) {
                    attrs[.kern] = kern
                }
                if let para = ph.attribute(
                    .paragraphStyle, at: 0,
                    effectiveRange: nil) {
                    attrs[.paragraphStyle] = para
                }
                let storage = NSTextStorage(
                    string: ph.string,
                    attributes: attrs)
                let lm = NSLayoutManager()
                let tc = NSTextContainer(
                    size: CGSize(
                        width: tb.width,
                        height: CGFloat
                            .greatestFiniteMagnitude))
                tc.lineFragmentPadding = 0
                storage.addLayoutManager(lm)
                lm.addTextContainer(tc)
                lm.ensureLayout(for: tc)
                let used = lm.usedRect(for: tc)
                let lx = f.convert(
                    CGPoint(x: tb.minX + used.minX,
                            y: 0), to: nil).x
                let rx = f.convert(
                    CGPoint(x: tb.minX + used.maxX,
                            y: 0), to: nil).x
                p = "\(n(lx)),\(n(rx))"
                if let phf = ph.attribute(
                    .font, at: 0,
                    effectiveRange: nil) as? UIFont {
                    phs = n(phf.pointSize)
                }
            }
        }
        return "f=\(n(fr.minX)),\(n(fr.width))"
            + ";g=\(g);c=\(c)"
            + ";t=\(n(tr.minX)),\(n(tr.width))"
            + ";s=\(s);p=\(p)"
            + ";pf=\(pf);ph=\(phs)"
    }
}

/// 标题字段本体（E2/F-12）：与正文视图同轨——
/// 系统 undoManager 钉 nil（标题编辑不入系统撤
/// 销轨，文档撤销只走 EditorModel 漏斗）；硬件
/// 键盘 Cmd+Z / Cmd+Shift+Z 在 pressesBegan 拦
/// 截、经 onUndoKey 回到模型漏斗并消费（不调
/// super、不触发系统撤销）。
final class TitleField: UITextField {
    /// 顶栏铬面缩放（大屏档标题字随胶囊同
    /// 放，Web 标题字 14→16.5→18.2 同口径；
    /// 导出等非顶栏消费恒缺省 1.0 基准档）。
    var chromeScale: CGFloat = 1.0
    var onUndoKey: ((Bool) -> Void)?

    override var undoManager: UndoManager? { nil }

    // 组字期 caret 末位同正文单点（284）：
    // IME 意图末位而选区 lag 同拍校正。
    override func setMarkedText(
        _ markedText: String?,
        selectedRange: NSRange) {
        super.setMarkedText(
            markedText, selectedRange: selectedRange)
        fixMarkedCaretEnd(
            intent: selectedRange,
            markedText: markedText,
            src: "editor-title")
    }

    // 空文本插入点不设覆盖（fix_title_
    // caret_start，用户 2026-11-28 18:28
    // 裁定）：系统 caretRect 全直通——空标
    // 题占位呈现时光标落占位行起始缘（开
    // 头位）即正解。0.9.68 曾以 caretRect
    // 覆盖强制居中（fix_title_caret_
    // center），实拍光标插在占位字中间判
    // 怪异、已整段撤销零残留（T24-14 改判
    // 锁覆盖恒零）；居中命题只归字形环
    // （段落样式单点，T24-11/13），不及
    // 插入点。

    override func pressesBegan(
        _ presses: Set<UIPress>,
        with event: UIPressesEvent?) {
        for press in presses {
            guard let key = press.key,
                  key.modifierFlags.contains(.command),
                  key.keyCode == .keyboardZ
            else { continue }
            onUndoKey?(
                key.modifierFlags.contains(.shift))
            return
        }
        super.pressesBegan(presses, with: event)
    }
}

/// 标题 UITextField 承载：字段在 makeUIView 只
/// 建一次、恒在层级（[24] 字段常驻不变量的新
/// 结构形态——身份由 UIView 实例承载，常驻比
/// SwiftUI 字段更硬）。
struct TitleTextField: UIViewRepresentable {
    @ObservedObject var control: TitleFieldControl
    var text: Binding<String>
    /// 会话开始（didBeginEditing）：快照 + 记
    /// session begin 行（EditorHeaderView 提供）。
    var onBeginEditing: () -> Void
    /// 会话结束（didEndEditing）：记 session end
    /// 行 + commitTitle（EditorHeaderView 提供）。
    var onEndEditing: () -> Void
    /// 撤销键回调（E2/F-12）：true = 重做
    /// （Cmd+Shift+Z）；构造点接 EditorModel 的
    /// undo/redo 漏斗。
    /// 顶栏铬面缩放（构造点传 duo.chromeScale）。
    var chromeScale: CGFloat = 1.0
    var onUndoKey: ((Bool) -> Void)?

    func makeCoordinator() -> Coordinator {
        Coordinator(control: control)
    }

    /// 标题字体单源：14 粗体（原 semibold、
    /// 2026-11-29 字重两档改判归粗体）经
    /// UIFontMetrics 按 .body 样式缩放（文字
    /// 大小跟随系统 Dynamic Type，impl_dynamic_
    /// type_full）——与 capsuleWidth / title-
    /// PrefixWidths 的量测字体同为 Marks.
    /// dynFont(size: 14, weight: .bold)，三方
    /// 恒同源（T26-6 耦合钉子）。
    static func fieldFont(
        scale: CGFloat = 1.0) -> UIFont {
        Marks.dynFont(size: 14 * scale,
                      weight: .bold)
    }

    /// 字体三面（本体/缺省属性/占位）在建场与每
    /// 次 updateUIView 同步刷新：系统字号变更时
    /// 宿主因 @ScaledMetric 重演算、representable
    /// 随之 update，字段字体在此跟上新档。
    static func applyFont(_ f: UITextField,
                          scale: CGFloat = 1.0) {
        let font = fieldFont(scale: scale)
        f.font = font
        // 居中段落样式构造单点（占位三修 + 文本
        // 本体五修共用同一份构造，防两呈现者再
        // 漂移）：字段的两名属性串呈现者——占位
        // 串与文本本体——绘制对齐都只认属性串
        // 自带的段落样式，字段 textAlignment 不
        // 及属性串层。此前构造只给字体/字距/颜
        // 色、无段落样式，缺省即 .natural（左）：
        // 占位左偏先被 0.9.65 真机截图定案（三
        // 修 fix_title_center_short 在此给占位
        // 钉 .center、设备复验已正）；文本本体
        // 经 plain 赋值后按 defaultTextAttributes
        // 物化、同缺段落样式，0.9.66 桥自办设备
        // 实证字形环未合——帧偏差 0.05、text-
        // Rect 偏差 0.05 皆正，字形偏差 15.0/
        // 16.2，字形左缘与 textRect 左缘逐值重
        // 合、余量全在右侧（fix_title_glyph_
        // center 定案）。五修把同一法则推广到
        // 文本本体：defaultTextAttributes 同点
        // 钉入本段落样式，两呈现者同点同式；
        // 编辑态键入文本由 UIKit 按缺省属性物
        // 化、同出此点，故两态同归。与 Web 单
        // 条 text-align:center 同管文本与占位
        // 的口径等价（占位由 T24-11 锁、文本
        // 本体由 T24-13 锁）。
        let centerPara = NSMutableParagraphStyle()
        centerPara.alignment = .center
        f.defaultTextAttributes = [
            .font: font,
            .kern: -0.2,
            .foregroundColor: T.textMainUI,
            .paragraphStyle: centerPara,
        ]
        f.attributedPlaceholder = NSAttributedString(
            string: Lang.t("editor.untitled"),
            attributes: [
                .font: font,
                .kern: -0.2,
                .paragraphStyle: centerPara,
                // 占位色逐项对旧 SwiftUI 字段：
                // 其占位走系统占位色（placeholder-
                // Text），非正文主色——初版误填主
                // 色，空标题时「无标题」呈正文强度
                // （fix_title_vertical_render.md
                // 呈现对账）。
                .foregroundColor: UIColor.placeholderText,
            ])
    }

    func makeUIView(context: Context) -> UITextField {
        let f = TitleField()
        f.chromeScale = chromeScale
        f.onUndoKey = onUndoKey
        // 字体类别自适应（fix_dynamic_type_follow）：
        // 与 applyFont 的每次 update 刷新双保险——
        // 类别变更时字段字体即时换档，不等下一轮
        // 宿主重演算。
        f.adjustsFontForContentSizeCategory = true
        // 呈现与现行 SwiftUI 字段逐项对齐：居中、
        // 14 粗体（经 fieldFont 随系统字号缩
        // 放）、字距 −0.2（经 typing 属性与缺省属
        // 性）、占位「无标题」同字体。
        Self.applyFont(f, scale: chromeScale)
        f.textAlignment = .center
        f.textColor = T.textMainUI
        f.returnKeyType = .done
        f.delegate = context.coordinator
        f.addTarget(context.coordinator,
                    action: #selector(
                        Coordinator.editingChanged(_:)),
                    for: .editingChanged)
        f.text = text.wrappedValue
        context.coordinator.control = control
        control.fieldView = f
        return f
    }

    func updateUIView(_ f: UITextField,
                      context: Context) {
        // 系统字号变更经宿主重演算传到此处，字
        // 体三面随之刷新到新档（applyFont 注释）。
        Self.applyFont(f, scale: chromeScale)
        (f as? TitleField)?.chromeScale = chromeScale
        (f as? TitleField)?.onUndoKey = onUndoKey
        let coord = context.coordinator
        coord.control = control
        control.fieldView = f
        coord.text = text
        coord.onBeginEditing = onBeginEditing
        coord.onEndEditing = onEndEditing
        // 焦点执行：状态位与真实第一响应者的差
        // 异步一拍收敛（窗口未挂载时同步 become
        // 会被拒；执行时重读状态位防过期动作）。
        if control.focused, !f.isFirstResponder {
            DispatchQueue.main.async { [weak f] in
                guard let f,
                      self.control.focused,
                      !f.isFirstResponder,
                      f.window != nil else { return }
                f.becomeFirstResponder()
            }
        } else if !control.focused, f.isFirstResponder {
            DispatchQueue.main.async { [weak f] in
                guard let f,
                      !self.control.focused,
                      f.isFirstResponder else { return }
                f.resignFirstResponder()
            }
        }
        // 文本同步（方案同步纪律，verify T26-6）：
        // 编辑/组字期禁反写 field.text——每键回写
        // 会断开「@Published 发布 → 整树重演算 →
        // updateUIView」环、打断组字（B-11 同源
        // 风险）；仅非编辑态或外部变更（Esc 还原
        // 写草稿、切换笔记）时同步。
        let editing = f.isFirstResponder
            || f.markedTextRange != nil
        if !editing, f.text != text.wrappedValue {
            f.text = text.wrappedValue
        }
    }

    /// 尺寸契约（文件头注）：宽随提议、高恒为
    /// 字段自身量测的一行自然高。提议宽缺失
    /// （理想尺寸量测）时以字段内容宽兜底；高
    /// 按定格之宽向字段本体量取（sizeThatFits
    /// 为单行文本字段的内容量测，与渲染同
    /// 体），纵向提议一律不采——字段在胶囊
    /// VStack 里就此恢复旧 SwiftUI TextField
    /// 的尺寸行为：横向填满标题行、纵向定高，
    /// 余高留给 VStack 成组居中（竖排 meta 行
    /// 回到组内位置、横排同构无变化）。
    func sizeThatFits(_ proposal: ProposedViewSize,
                      uiView f: UITextField,
                      context: Context) -> CGSize? {
        // 波0 零写：标题组字期恒回冻结高
        // 零量测（fix 同点已拦选区写）。
        if f.markedTextRange != nil,
           ComposeZeroWriteGate.mode > 0,
           context.coordinator.compose.frozenH > 0,
           let w = proposal.width {
            ComposeProtoLedger.blocked("measure")
            return CGSize(width: w, height:
                context.coordinator.compose.frozenH)
        }
        let w = proposal.width
            ?? f.sizeThatFits(CGSize(
                width: CGFloat.greatestFiniteMagnitude,
                height: CGFloat
                    .greatestFiniteMagnitude)).width
        let h = f.sizeThatFits(CGSize(
            width: w,
            height: CGFloat
                .greatestFiniteMagnitude)).height
        if f.markedTextRange != nil {
            context.coordinator.compose.frozenH = h
        }
        return CGSize(width: w, height: h)
    }

    final class Coordinator: NSObject,
        UITextFieldDelegate {
        var control: TitleFieldControl
        var text: Binding<String>?
        var onBeginEditing: (() -> Void)?
        var onEndEditing: (() -> Void)?
        /// 组字会话账（线H F8）：标题面与正文
        /// 同 ComposeSession 单源，提交拍真往
        /// 返重断言认 noteComposeState 单点。
        var compose = ComposeSession()

        init(control: TitleFieldControl) {
            self.control = control
        }

        /// 键入回写：单向写草稿绑定（与现行
        /// Binding setter 等价），不在此触发提
        /// 交。
        @objc func editingChanged(_ f: UITextField) {
            control.composing = f.noteComposeState(
                &compose, src: "editor-title")
            text?.wrappedValue = f.text ?? ""
        }

        func textFieldDidBeginEditing(
            _ f: UITextField) {
            if !control.focused {
                control.focused = true
            }
            onBeginEditing?()
            applyPendingCaret(f)
        }

        func textFieldDidEndEditing(
            _ f: UITextField) {
            // 收敛律：无条件回写 false + 清记号。
            control.composing = false
            compose = ComposeSession()
            control.pendingCaret = nil
            if control.focused {
                control.focused = false
            }
            onEndEditing?()
        }

        func textFieldShouldReturn(
            _ f: UITextField) -> Bool {
            // Enter 收口：辞焦即触发 didEndEditing
            // 的提交支路（与现行 onSubmit 的
            // commitTitle + 辞焦等价合流）。
            if control.focused {
                control.focused = false
            } else {
                f.resignFirstResponder()
            }
            return false
        }

        func textFieldDidChangeSelection(
            _ f: UITextField) {
            control.composing = f.noteComposeState(
                &compose, src: "editor-title")
            if let r = f.selectedTextRange {
                control.caretUTF16 = f.offset(
                    from: f.beginningOfDocument,
                    to: r.start)
            }
        }

        /// 落点施加（方案 P6）：延后一拍（聚焦事
        /// 务内同步设选区会被 UIKit 自身落焦落点
        /// 覆盖，与 Web rAF 延后同理）；施加前复
        /// 查第一响应者/组字态/记号未消费，不满
        /// 足弃记号不重试。施加后回读 UTF-16 偏
        /// 移与期望比对（P7 单位实证），不符记异
        /// 常行。
        private func applyPendingCaret(
            _ f: UITextField) {
            guard control.pendingCaret != nil
            else { return }
            DispatchQueue.main.async { [weak f] in
                guard let f else { return }
                guard let pending =
                        self.control.pendingCaret
                else { return }
                self.control.pendingCaret = nil
                guard f.isFirstResponder,
                      f.markedTextRange == nil,
                      let pos = f.position(
                        from: f.beginningOfDocument,
                        offset: pending.utf16),
                      let range = f.textRange(
                        from: pos, to: pos)
                else { return }
                f.selectedTextRange = range
                DiagLog.shared.log(.trace,
                    "EDIT title caret -> "
                    + "\(pending.scalar)")
                let readback = f.offset(
                    from: f.beginningOfDocument,
                    to: range.start)
                self.control.caretUTF16 = readback
                if readback != pending.utf16 {
                    DiagLog.shared.log(.error,
                        "EDIT title caret readback "
                        + "mismatch want="
                        + "\(pending.utf16) got="
                        + "\(readback)")
                }
            }
        }
    }
}

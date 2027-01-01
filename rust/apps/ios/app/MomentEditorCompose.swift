// ── 组字系统行为整替（2026-12-31 用户放行）──
// 选区认系统单写者，唯一例外为 IME 意图末位
// 对齐单点（cc10 形态恢复：301 横屏+316 真机
// 横屏组字 intent 滞后 markedLen 1–2 字、光标
// 不在文末，竖屏 intent 恒等；313 竖屏正常误
// 杀横屏格后整回退，横屏格证据现齐。意图抵末
// 而实际区间/滞后、折叠意图滞后 1–2、或意图
// 重置起点且选区在起点前（混排折行 lag 全长
// 形）才同拍折叠至末；意图区间/远离末位且不
// 在起点零写入不抢
// 主动选区。增长拍/提交往返写者维持整删）；
// 组字高恒认系统 sizeThat-
// Fits 逐拍自然增高、超长自动换行认系统
// TextKit 折行（旧冻结高/折行账整删）；揭示只
// 认系统事件回调（旧组字心跳整删）。本文件只
// 留结构性保留项：空段钳制样式净化（系统无
// 对应物，见 stripMarkedClampStyle 注）与单行
// 字段/多行草稿的 UIKit 承载（替 SwiftUI 字段
// 无 marked 钩的分叉，组字本身全认系统）。

import Foundation
import SwiftUI
import UIKit

extension UITextInput {
/// 空段钳制行高净化（286 卡下组字四行重
/// 叠整替）：钳制（maximumLineHeight=10）
/// 只归非聚焦空段呈现，恒不入输入面——卡
/// 下空段建串时未聚焦钳制落存储/分隔符，
/// 落焦后组字 marked 继承钳制样式、超长
/// 组字逐行 10pt 压缩重叠。组字写者点同
/// 拍净化 typing 与 marked 区间段落样式
/// （钳制值识别单点 emptyParagraphLine-
/// Height，倍数回正文节奏 1.75），呈现账
/// 不动、输入账恒正常行高。
private func stripClampStyle(
    _ style: NSParagraphStyle?
) -> NSParagraphStyle? {
    guard let style,
          style.maximumLineHeight > 0,
          style.maximumLineHeight
              <= RunStyle.emptyParagraphLineHeight,
          let m = style.mutableCopy()
              as? NSMutableParagraphStyle
    else { return nil }
    m.maximumLineHeight = 0
    if m.lineHeightMultiple <= 1 {
        m.lineHeightMultiple = 1.75
    }
    return m
}


    /// 组字钳制净化双相（286）：typing 相在
    /// super 前、marked 相在 super 后认区间。
    func stripMarkedClampStyle(
        _ markedText: String?, phase: String) {
        guard let tv = self as? UITextView else {
            return
        }
        if phase == "typing" {
            guard let markedText,
                  !markedText.isEmpty,
                  let clean = stripClampStyle(
                      tv.typingAttributes[
                          .paragraphStyle]
                          as? NSParagraphStyle)
            else { return }
            tv.typingAttributes[.paragraphStyle]
                = clean
        } else {
            guard let mr = markedTextRange
            else { return }
            let start = offset(
                from: beginningOfDocument,
                to: mr.start)
            let len = offset(
                from: mr.start, to: mr.end)
            guard len > 0,
                  start + len
                      <= tv.textStorage.length,
                  let clean = stripClampStyle(
                      tv.textStorage.attribute(
                          .paragraphStyle, at: start,
                          effectiveRange: nil)
                          as? NSParagraphStyle)
            else { return }
            tv.textStorage.beginEditing()
            tv.textStorage.addAttribute(
                .paragraphStyle, value: clean,
                range: NSRange(location: start,
                               length: len))
            tv.textStorage.endEditing()
        }
        DiagLog.shared.logOnce(
            "compose-clamp-strip-\(phase)",
            .info,
            "EDIT compose clamp-strip "
            + "via=\(phase) src=editor-run")
    }

    /// IME 意图末位对齐单点（写者点=marked
    /// 双入口 super 后，四宿主同挂）：intent
    /// 为 IME 传入 marked 内选区。三触发形：
    /// ①意图终点抵 marked 末而实际选区非末
    /// 位折叠（末音节区间/选区滞后，cc10；
    /// 选区跳至 marked 起点前同认，意图抵
    /// 末为 IME 明示不抢主动选区）；
    /// ②折叠意图滞后 marked 末 1–2 字且实
    /// 际折叠（横屏系统意图时序滞后签名，
    /// 301 intent 229/230、248/250、258/260；
    /// 跨行 marked 全段同认，intent 落末行行
    /// 首、文末在同行后段亦折叠至末）；
    /// ③折叠意图重置 marked 起点且实际折
    /// 叠选区在起点或其前（lag 全长形，
    /// 2027-01-01 22:03 真机：混排行左侧连
    /// 续输入、组字中长态折行推原行至第二
    /// 行，光标跳原行行首不跟随组字文末；
    /// 组字期自研选区写者全零、跳位认系统
    /// 意图重置，短段同形已由②覆盖）。
    /// 意图区间未抵末/折叠远离末位且不在起
    /// 点/意图起点而选区在 marked 内=主动选
    /// 区零写入，区间实际选区只认①不抢②
    /// ③；竖屏 intent 恒等且选区在末零触
    /// 发。横竖同一机制无形态分支。判据纯
    /// 函数供锁 509 行为模型直测。
    static func markedEndAlignTarget(
        intentLoc: Int, intentLen: Int,
        markedStart: Int, markedLen: Int,
        selLoc: Int, selLen: Int) -> Int? {
        let end = markedStart + markedLen
        guard markedLen > 0,
              intentLoc >= 0, intentLen >= 0,
              selLen >= 0, selLoc >= 0,
              selLoc + selLen <= end,
              !(selLen == 0 && selLoc == end)
        else { return nil }
        let intentEnd = intentLoc + intentLen
        let intentAtEnd = intentEnd == markedLen
        let intentLag = intentLen == 0
            && selLen == 0
            && (1...2).contains(markedLen - intentLoc)
        let intentResetStart = intentLoc == 0
            && intentLen == 0
            && selLen == 0
            && selLoc <= markedStart
        guard intentAtEnd || intentLag
            || intentResetStart
        else { return nil }
        return end
    }

    func alignMarkedCaretToIntent(
        intent: NSRange, markedLen: Int,
        src: String) {
        guard let mr = markedTextRange else {
            return
        }
        let mStart = offset(
            from: beginningOfDocument, to: mr.start)
        let mLen = offset(from: mr.start, to: mr.end)
        let sel = selectedTextRange.map {
            (offset(from: beginningOfDocument,
                    to: $0.start),
             offset(from: $0.start, to: $0.end))
        } ?? (-1, -1)
        guard let target = Self.markedEndAlignTarget(
            intentLoc: intent.location,
            intentLen: intent.length,
            markedStart: mStart, markedLen: mLen,
            selLoc: sel.0, selLen: sel.1),
              let pos = position(
                from: beginningOfDocument,
                offset: target),
              let range = textRange(
                from: pos, to: pos)
        else { return }
        selectedTextRange = range
        let lag = mLen - intent.location
            - intent.length
        DiagLog.shared.logOnce(
            "caret-marked-align-\(src)-\(mLen / 10)"
                + "-\(lag)-\(sel.1)",
            .info,
            "EDIT caret marked-align "
            + "intent=\(intent.location)"
            + "+\(intent.length) "
            + "intentLag=\(lag) "
            + "marked=\(mStart)+\(mLen) "
            + "selWas=\(sel.0)+\(sel.1) "
            + "src=\(src)")
    }
}

/// 单行字段统一承载（卡内/链接/查找/原子
/// URL）：UITextField 承载，替 SwiftUI
/// TextField 无 marked 钩的分叉。
/// 焦点认外部 Bool 绑定（nil = 系统点按）。
struct ComposeTextField: UIViewRepresentable {
    var text: Binding<String>
    var placeholder: String = ""
    var fontSize: CGFloat = 14
    var mono: Bool = false
    var keyboardType: UIKeyboardType = .default
    var autocapitalization:
        UITextAutocapitalizationType = .sentences
    var autocorrection: Bool = true
    var returnKey: UIReturnKeyType = .default
    var focus: Binding<Bool>? = nil
    var src: String
    var onSubmit: (() -> Void)? = nil

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    func makeUIView(context: Context) -> UITextField {
        let f = ComposeFieldView()
        f.delegate = context.coordinator
        f.addTarget(context.coordinator,
                    action: #selector(
                        Coordinator.editingChanged(_:)),
                    for: .editingChanged)
        apply(f)
        f.text = text.wrappedValue
        return f
    }
    private func apply(_ f: UITextField) {
        f.font = FontFactory.uiFont(
            size: fontSize, weight: .regular,
            style: .body, mono: mono)
        f.textColor = T.textMainUI
        f.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [
                .foregroundColor: T.textSecondaryUI,
                .font: f.font as Any,
            ])
        f.keyboardType = keyboardType
        f.autocapitalizationType = autocapitalization
        f.autocorrectionType = autocorrection
            ? .default : .no
        f.returnKeyType = returnKey
        f.adjustsFontForContentSizeCategory = true
    }
    func updateUIView(_ f: UITextField,
                      context: Context) {
        context.coordinator.parent = self
        apply(f)
        // 编辑/组字期禁反写（断组字），外部变
        // 更在非编辑态同步（标题面同纪律）。
        if !f.isFirstResponder,
           f.markedTextRange == nil,
           f.text != text.wrappedValue {
            f.text = text.wrappedValue
        }
        if let focus {
            if focus.wrappedValue,
               !f.isFirstResponder {
                DispatchQueue.main.async { [weak f] in
                    guard let f, f.window != nil,
                          focus.wrappedValue
                    else { return }
                    f.becomeFirstResponder()
                }
            } else if !focus.wrappedValue,
                      f.isFirstResponder {
                DispatchQueue.main.async { [weak f] in
                    guard let f,
                          !focus.wrappedValue
                    else { return }
                    f.resignFirstResponder()
                }
            }
        }
    }
    func sizeThatFits(_ proposal: ProposedViewSize,
                      uiView f: UITextField,
                      context: Context) -> CGSize? {
        let w = proposal.width
            ?? f.sizeThatFits(CGSize(
                width: CGFloat.greatestFiniteMagnitude,
                height: CGFloat
                    .greatestFiniteMagnitude)).width
        let h = f.sizeThatFits(CGSize(
            width: w,
            height: CGFloat
                .greatestFiniteMagnitude)).height
        return CGSize(width: w, height: h)
    }
    final class Coordinator: NSObject,
        UITextFieldDelegate {
        var parent: ComposeTextField
        init(parent: ComposeTextField) {
            self.parent = parent
        }
        @objc func editingChanged(_ f: UITextField) {
            if parent.text.wrappedValue != (f.text ?? "") {
                parent.text.wrappedValue = f.text ?? ""
            }
        }
        func textFieldDidBeginEditing(
            _ f: UITextField) {
            parent.focus?.wrappedValue = true
        }
        func textFieldDidEndEditing(
            _ f: UITextField) {
            parent.focus?.wrappedValue = false
        }
        func textFieldShouldReturn(
            _ f: UITextField) -> Bool {
            parent.onSubmit?()
            return false
        }
    }
}

/// 多行草稿统一承载（原子子编辑）：UITextView
/// 承载，替 SwiftUI TextEditor 无 marked 钩。
struct ComposeTextEditor: UIViewRepresentable {
    var text: Binding<String>
    var fontSize: CGFloat = 14
    var mono: Bool = false
    var focus: Binding<Bool>? = nil
    var src: String

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    func makeUIView(context: Context) -> UITextView {
        let tv = ComposeDraftView()
        tv.delegate = context.coordinator
        tv.backgroundColor = .clear
        tv.textContainerInset = UIEdgeInsets(
            top: 0, left: 0, bottom: 0, right: 0)
        tv.textContainer.lineFragmentPadding = 0
        apply(tv)
        tv.text = text.wrappedValue
        return tv
    }
    private func apply(_ tv: UITextView) {
        tv.font = FontFactory.uiFont(
            size: fontSize, weight: .regular,
            style: .body, mono: mono)
        tv.textColor = T.textMainUI
        tv.adjustsFontForContentSizeCategory = true
    }
    func updateUIView(_ tv: UITextView,
                      context: Context) {
        context.coordinator.parent = self
        apply(tv)
        if !tv.isFirstResponder,
           tv.markedTextRange == nil,
           tv.text != text.wrappedValue {
            tv.text = text.wrappedValue
        }
        if let focus {
            if focus.wrappedValue,
               !tv.isFirstResponder {
                DispatchQueue.main.async { [weak tv] in
                    guard let tv, tv.window != nil,
                          focus.wrappedValue
                    else { return }
                    tv.becomeFirstResponder()
                }
            } else if !focus.wrappedValue,
                      tv.isFirstResponder {
                DispatchQueue.main.async { [weak tv] in
                    guard let tv,
                          !focus.wrappedValue
                    else { return }
                    tv.resignFirstResponder()
                }
            }
        }
    }
    final class Coordinator: NSObject,
        UITextViewDelegate {
        var parent: ComposeTextEditor
        init(parent: ComposeTextEditor) {
            self.parent = parent
        }
        func textViewDidBeginEditing(
            _ tv: UITextView) {
            parent.focus?.wrappedValue = true
        }
        func textViewDidEndEditing(
            _ tv: UITextView) {
            parent.focus?.wrappedValue = false
        }
        func textViewDidChange(_ tv: UITextView) {
            if parent.text.wrappedValue != tv.text {
                parent.text.wrappedValue = tv.text
            }
        }
    }
}

/// 单行/多行承载组字宿主：只挂 IME 意图
/// 末位对齐双入口（四宿主同病同挂），其余
/// 全认系统。
final class ComposeFieldView: UITextField {
    override func setMarkedText(
        _ markedText: String?,
        selectedRange: NSRange) {
        super.setMarkedText(
            markedText, selectedRange: selectedRange)
        alignMarkedCaretToIntent(
            intent: selectedRange,
            markedLen: markedText?.utf16.count ?? 0,
            src: "editor-field")
    }
    override func setAttributedMarkedText(
        _ markedText: NSAttributedString?,
        selectedRange: NSRange) {
        super.setAttributedMarkedText(
            markedText, selectedRange: selectedRange)
        alignMarkedCaretToIntent(
            intent: selectedRange,
            markedLen: markedText?.length ?? 0,
            src: "editor-field")
    }
}
final class ComposeDraftView: UITextView {
    override func setMarkedText(
        _ markedText: String?,
        selectedRange: NSRange) {
        super.setMarkedText(
            markedText, selectedRange: selectedRange)
        alignMarkedCaretToIntent(
            intent: selectedRange,
            markedLen: markedText?.utf16.count ?? 0,
            src: "editor-draft")
    }
    override func setAttributedMarkedText(
        _ markedText: NSAttributedString?,
        selectedRange: NSRange) {
        super.setAttributedMarkedText(
            markedText, selectedRange: selectedRange)
        alignMarkedCaretToIntent(
            intent: selectedRange,
            markedLen: markedText?.length ?? 0,
            src: "editor-draft")
    }
}

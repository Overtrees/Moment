// ── 组字系统行为整替（2026-12-31 用户放行）──
// 选区恒认系统单写者：marked 期与提交拍均零
// 自研选区回写（旧末位校正/增长拍校正/提交真
// 往返三写者整删）；组字高恒认系统 sizeThat-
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
        let f = UITextField()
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
        let tv = UITextView()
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

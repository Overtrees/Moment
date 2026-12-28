// ── 组字会话单源（线H F8）──
// marked 末态/冻结高/折行判据/心跳/提交拍
// caret 校正判据只此一账：正文游程、块面、
// 标题、卡内/原子/链接/查找字段同消费，宿
// 主只供量测（caretRect/存储长/选区）与呈现
// 回调，不再各持一份 marked 账或判据副本。
// 系统 alert 内字段（音乐 URL 编辑）为系统
// 承载、无 marked 钩，属系统面边界（DESIGN
// 选区/组字节登记），不在本单源覆盖内。

import Foundation
import SwiftUI
import UIKit

struct ComposeSession {
    // marked 末态（提交拍上屏末位派生账）。
    var markedStart = 0
    var markedLen = 0
    var markedStorageLen = 0
    // 量测冻结账：同行恒回冻结高、折行放行。
    var frozenH: CGFloat = -1
    var frozenW: CGFloat = -1
    var caretTop: CGFloat = -1
    var foldPending = false
    var foldMarkedLen = 0
    var folds = 0
    var caretCheckLen = -1
    var lastCaretTop = -1.0
    // 本轮组字系统选区 lag 峰值（决策行账）。
    var maxLag = 0

    mutating func noteMarked(start: Int, len: Int,
                             storageLen: Int) {
        markedStart = start
        markedLen = len
        markedStorageLen = storageLen
    }
    mutating func noteLag(_ lag: Int) {
        if lag > 0 { maxLag = max(maxLag, lag) }
    }
    /// 提交拍消费末态账并归零（双相重断言的
    /// defer 相认捕获值、不再读本账）。
    mutating func takeCommitEnd(
        storageLen: Int) -> Int? {
        defer { markedLen = 0; maxLag = 0 }
        return Self.commitEnd(
            markedStart: markedStart,
            markedLen: markedLen,
            markedStorageLen: markedStorageLen,
            storageLen: storageLen)
    }
    /// 上屏末位派生：提交后存储长减组字外文
    /// 本长 = 上屏长，起点+上屏长。
    static func commitEnd(markedStart: Int,
                          markedLen: Int,
                          markedStorageLen: Int,
                          storageLen: Int) -> Int? {
        let committed = storageLen
            - (markedStorageLen - markedLen)
        guard markedLen > 0, committed >= 0
        else { return nil }
        return markedStart + committed
    }
    /// 组字期 caret 末位判别（285 整替 284：
    /// 284 真机 caret 仍 po|po 停中间。284
    /// 门认 intent 末位折叠（len==0），拼音
    /// setMarkedText 的 selectedRange 认末
    /// 音节区间（loc+len=markedLen、len>0）
    /// 即永不触发。判别改认 intent 末位：
    /// 相对 marked 的意图区间终点抵 marked
    /// 末 = 输入法意图 caret 在文末（折叠或
    /// 音节区间同认），实际选区 lag 落后即
    /// 校正至 marked 末；意图终点非末位
    /// （段内选字/点按移位）恒拒、不抢选区。
    /// 回校正目标（文档偏移），nil = 不写。
    static func markedCaretTarget(
        intentLoc: Int, intentLen: Int,
        markedStart: Int, markedLen: Int,
        selLoc: Int, selLen: Int) -> Int? {
        guard markedLen > 0,
              intentLoc >= 0, intentLen >= 0,
              intentLoc + intentLen == markedLen,
              selLen == 0,
              selLoc >= markedStart,
              selLoc < markedStart + markedLen
        else { return nil }
        return markedStart + markedLen
    }
    /// lag 签名：折叠选区落在 marked 区间
    /// [start, commitEnd) 即系统滞后、校正至
    /// 上屏末位；区间外认系统（点按他处）。
    static func lagFix(selLoc: Int, selLen: Int,
                       markedStart: Int,
                       commitEnd: Int) -> Bool {
        selLen == 0
            && selLoc >= markedStart
            && selLoc < commitEnd
    }
    /// 提交拍重断言判据：sel 精确落上屏末位
    /// 恒重断言，不认 lag/折行门（281 实证
    /// 显示帧与 sel 数值分叉不可观测、门控
    /// 即漏网）；sel 已移位/非零选区必拒。
    static func reassertDue(selLoc: Int,
                            selLen: Int,
                            commitEnd: Int) -> Bool {
        selLen == 0 && selLoc == commitEnd
    }
    /// 真往返前位：同值赋值非选区变更、系统
    /// 不重算 caret 帧（281 实证）；end→前
    /// 字界→end 同拍制造真变更、终态不变。
    /// 前位避代理对低位；end=0 无前位必拒。
    static func reassertPrev(
        end: Int, lastUnit: UInt16?) -> Int? {
        guard end > 0 else { return nil }
        if let u = lastUnit,
           (0xDC00...0xDFFF).contains(u),
           end >= 2 {
            return end - 2
        }
        return end - 1
    }
    /// caretRect 分类：x>0 正常；x=0 且前字
    /// 在上一行 = 折行 forward 亲和；x=0 且
    /// 前字同行 = 布局退化。只记账不改写。
    static func rectClass(caretX: Double,
                          caretY: Double,
                          prevX: Double,
                          prevY: Double) -> String {
        if caretX > 0 { return "ok" }
        if prevX > 0, caretY > prevY + 1 {
            return "wrap-fwd"
        }
        return "degen"
    }
    /// caretRect 降频：首查恒 due，marked
    /// 增长满 2 字再查（285：6 字窗折行检
    /// 出迟、溢出压盖注意卡实证）。
    static func caretCheckDue(
        markedLen: Int, lastCheckLen: Int) -> Bool {
        lastCheckLen < 0
            || markedLen - lastCheckLen >= 2
            || markedLen < lastCheckLen
    }
    /// 折行增量 needed：冻结/帧高取大+步长。
    static func foldNeeded(frozenH: CGFloat,
                           frameH: CGFloat,
                           step: CGFloat,
                           lines: Int = 1) -> CGFloat {
        max(frozenH, frameH)
            + step * CGFloat(max(1, lines))
    }
    /// 折行看门狗：caret 退化（越冻结帧）或
    /// marked 增长超行容量即放行量测。
    static func foldWatchdog(
        caretTop: Double, markedLen: Int,
        lastFoldLen: Int, capacity: Int) -> Bool {
        caretTop < 0
            || markedLen - lastFoldLen >= capacity
    }
    /// 组字心跳节流：0.3s 内不重臂跟随。
    static func heartbeatDue(
        now: TimeInterval,
        lastEventAt: TimeInterval) -> Bool {
        now - lastEventAt > 0.3
    }
    /// 冻结高判据：折行待量/无冻结值/宽变回
    /// nil 走真量测，同行回冻结高。
    func frozenHeight(width w: CGFloat,
                      boundsW: CGFloat) -> CGFloat? {
        guard !foldPending, frozenH > 0,
              abs(w - boundsW) < 0.5,
              frozenW <= 0 || abs(w - frozenW) < 0.5
        else { return nil }
        return frozenH
    }
}

extension UITextInput {
    /// 组字期 caret 末位校正单点（285 整替）：
    /// setMarkedText 事务内同拍判别+落定相
    /// 复断言（事务内写选区可被系统 marked
    /// 内部选区盖回，下一拍仍 lag 才再写，
    /// 新组字/移位吞记 drop）。lag 而意图
    /// 终点非末位记 skip 行带 intent 真值
    /// 定责（284 无此行、未触发不可见）。
    func fixMarkedCaretEnd(
        intent: NSRange, markedText: String?,
        src: String) {
        guard let markedText, !markedText.isEmpty,
              let mr = markedTextRange,
              let sel = selectedTextRange
        else { return }
        let start = offset(
            from: beginningOfDocument, to: mr.start)
        let markedLen = offset(
            from: mr.start, to: mr.end)
        let selLoc = offset(
            from: beginningOfDocument, to: sel.start)
        let selLen = offset(from: sel.start,
                            to: sel.end)
        guard let target = ComposeSession
            .markedCaretTarget(
                intentLoc: intent.location,
                intentLen: intent.length,
                markedStart: start,
                markedLen: markedLen,
                selLoc: selLoc, selLen: selLen)
        else {
            if selLen == 0, selLoc >= start,
               selLoc < start + markedLen {
                DiagLog.shared.logOnce(
                    "caret-marked-skip-"
                    + "\(intent.location)"
                    + "+\(intent.length)"
                    + "-\(markedLen / 10)",
                    .info,
                    "EDIT caret marked-skip "
                    + "intent=\(intent.location)"
                    + "+\(intent.length) "
                    + "marked=\(start)+\(markedLen) "
                    + "sel=\(selLoc) src=\(src)")
            }
            return
        }
        writeMarkedCaretEnd(target)
        DiagLog.shared.logOnce(
            "caret-marked-fix-\(target - selLoc)"
            + "-\(markedLen / 10)",
            .info,
            "EDIT caret marked-fix "
            + "intent=\(intent.location)"
            + "+\(intent.length) "
            + "marked=\(start)+\(markedLen) "
            + "selBefore=\(selLoc) "
            + "lag=\(target - selLoc) "
            + "src=\(src)")
        DispatchQueue.main.async { [weak self] in
            guard let self,
                  let mr = self.markedTextRange,
                  let sel = self.selectedTextRange
            else { return }
            let mEnd = self.offset(
                from: self.beginningOfDocument,
                to: mr.end)
            let now = self.offset(
                from: self.beginningOfDocument,
                to: sel.start)
            let nowLen = self.offset(
                from: sel.start, to: sel.end)
            guard nowLen == 0, now < mEnd,
                  now >= target - markedLen
            else { return }
            self.writeMarkedCaretEnd(mEnd)
            DiagLog.shared.logOnce(
                "caret-marked-fix-defer-\(mEnd - now)",
                .info,
                "EDIT caret marked-fix "
                + "phase=defer selBefore=\(now) "
                + "markedEnd=\(mEnd) src=\(src)")
        }
    }
    private func writeMarkedCaretEnd(_ target: Int) {
        if let tv = self as? UITextView,
           let lm = tv.textLayoutManager {
            lm.ensureLayout(for: lm.documentRange)
        }
        guard let pos = position(
                from: beginningOfDocument,
                offset: target),
              let range = textRange(
                from: pos, to: pos)
        else { return }
        inputDelegate?.selectionWillChange(self)
        selectedTextRange = range
        inputDelegate?.selectionDidChange(self)
    }
    /// 提交拍 caret 真往返重断言单点（正文/
    /// 标题/字段同体，2148c517 机制）：成对
    /// 通知 + end→前字界→end 真选区变更驱
    /// 动系统重算 caret 帧，终态不变。只在
    /// marked 已清时调用。
    func reassertComposeCaret(at end: Int,
                              text: String) {
        guard markedTextRange == nil,
              let pos = position(
                from: beginningOfDocument,
                offset: end),
              let range = textRange(
                from: pos, to: pos)
        else { return }
        let ns = text as NSString
        let lastUnit: UInt16? =
            end > 0 && end <= ns.length
            ? ns.character(at: end - 1) : nil
        // 提交拍先落布局再重断言（283 外查候
        // 选并入）：TextKit 惰性布局未落定时
        // caret 显示帧认旧字形停末字左侧，sel
        // 数值精确与显示帧分叉。ensureLayout
        // 认提交区+layoutIfNeeded 同拍落定。
        if let tv = self as? UITextView,
           let lm = tv.textLayoutManager {
            lm.ensureLayout(for: lm.documentRange)
            tv.layoutIfNeeded()
        }
        inputDelegate?.selectionWillChange(self)
        if let prevOff = ComposeSession
            .reassertPrev(end: end,
                          lastUnit: lastUnit),
           let prevPos = position(
            from: beginningOfDocument,
            offset: prevOff),
           let prevRange = textRange(
            from: prevPos, to: prevPos) {
            selectedTextRange = prevRange
        }
        selectedTextRange = range
        inputDelegate?.selectionDidChange(self)
    }
}

extension UITextField {
    /// 字段面组字状态单点：marked 在途记末
    /// 态账；marked 清除拍按会话判据校正/
    /// 重断言（lag 区间或 sel 精确末位），
    /// sel 已移位记 skip 行定责。回是否在组字。
    @discardableResult
    func noteComposeState(
        _ session: inout ComposeSession,
        src: String) -> Bool {
        if let mr = markedTextRange {
            session.noteMarked(
                start: offset(
                    from: beginningOfDocument,
                    to: mr.start),
                len: offset(from: mr.start,
                            to: mr.end),
                storageLen: (text ?? "").utf16.count)
            return true
        }
        guard session.markedLen > 0 else {
            return false
        }
        let start = session.markedStart
        let markedLen = session.markedLen
        let maxLag = session.maxLag
        let storageLen = (text ?? "").utf16.count
        guard let end = session.takeCommitEnd(
                storageLen: storageLen),
              end <= storageLen,
              let sel = selectedTextRange
        else {
            DiagLog.shared.log(.info,
                "EDIT caret commit-skip "
                + "start=\(start) "
                + "markedLen=\(markedLen) "
                + "maxLag=\(maxLag) "
                + "reason=no-end src=\(src)")
            return false
        }
        let selLoc = offset(
            from: beginningOfDocument, to: sel.start)
        let selLen = offset(from: sel.start,
                            to: sel.end)
        let lag = ComposeSession.lagFix(
            selLoc: selLoc, selLen: selLen,
            markedStart: start, commitEnd: end)
        guard lag || ComposeSession.reassertDue(
                selLoc: selLoc, selLen: selLen,
                commitEnd: end)
        else {
            DiagLog.shared.log(.info,
                "EDIT caret commit-skip "
                + "sel=\(selLoc) selLen=\(selLen) "
                + "commitEnd=\(end) "
                + "reason=sel-moved src=\(src)")
            return false
        }
        reassertComposeCaret(at: end, text: text ?? "")
        DiagLog.shared.log(.info,
            (lag ? "EDIT caret commit-fix "
                 : "EDIT caret commit-reassert ")
            + "phase=sync selBefore=\(selLoc) "
            + "commitEnd=\(end) "
            + "lag=\(end - selLoc) "
            + "maxLag=\(maxLag) src=\(src)")
        // defer 相：布局落定后二次重断言防盖
        // 回，被新组字/移光标吞记 drop 行。
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            let marked = self.markedTextRange != nil
            let now = self.selectedTextRange.map {
                self.offset(
                    from: self.beginningOfDocument,
                    to: $0.start)
            } ?? -1
            let nowLen = self.selectedTextRange.map {
                self.offset(from: $0.start,
                            to: $0.end)
            } ?? -1
            guard !marked, now == end, nowLen == 0
            else {
                DiagLog.shared.log(.info,
                    "EDIT caret commit-reassert-drop "
                    + "commitEnd=\(end) sel=\(now) "
                    + "selLen=\(nowLen) "
                    + "marked=\(marked ? 1 : 0) "
                    + "reason="
                    + "\(marked ? "new-marked" : "sel-moved") "
                    + "src=\(src)")
                return
            }
            self.reassertComposeCaret(
                at: end, text: self.text ?? "")
            DiagLog.shared.log(.info,
                "EDIT caret commit-reassert "
                + "phase=defer commitEnd=\(end) "
                + "src=\(src)")
        }
        return false
    }
}

/// 组字 caret 末位校正承载子类（284）：
/// 字段/草稿面与正文 EditorTextView 同认
/// fixMarkedCaretEnd 单点，setMarkedText
/// 写者点判别 IME 意图、不抢段内选字。
final class ComposeField: UITextField {
    override func setMarkedText(
        _ markedText: String?,
        selectedRange: NSRange) {
        super.setMarkedText(
            markedText, selectedRange: selectedRange)
        fixMarkedCaretEnd(
            intent: selectedRange,
            markedText: markedText,
            src: "editor-field")
    }
}
final class ComposeDraftView: UITextView {
    override func setMarkedText(
        _ markedText: String?,
        selectedRange: NSRange) {
        super.setMarkedText(
            markedText, selectedRange: selectedRange)
        fixMarkedCaretEnd(
            intent: selectedRange,
            markedText: markedText,
            src: "editor-draft")
    }
}

/// 单行字段统一承载（卡内/链接/查找/原子
/// URL）：UITextField + ComposeSession，替
/// SwiftUI TextField 无 marked 钩的分叉。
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
        let f = ComposeField()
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
        var session = ComposeSession()
        init(parent: ComposeTextField) {
            self.parent = parent
        }
        @objc func editingChanged(_ f: UITextField) {
            _ = f.noteComposeState(
                &session, src: parent.src)
            if parent.text.wrappedValue != (f.text ?? "") {
                parent.text.wrappedValue = f.text ?? ""
            }
        }
        func textFieldDidChangeSelection(
            _ f: UITextField) {
            _ = f.noteComposeState(
                &session, src: parent.src)
        }
        func textFieldDidBeginEditing(
            _ f: UITextField) {
            parent.focus?.wrappedValue = true
        }
        func textFieldDidEndEditing(
            _ f: UITextField) {
            session = ComposeSession()
            parent.focus?.wrappedValue = false
        }
        func textFieldShouldReturn(
            _ f: UITextField) -> Bool {
            parent.onSubmit?()
            return false
        }
    }
}

/// 多行草稿统一承载（原子子编辑）：同会话
/// 账面，替 SwiftUI TextEditor 无 marked 钩。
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
        var session = ComposeSession()
        init(parent: ComposeTextEditor) {
            self.parent = parent
        }
        func textViewDidBeginEditing(
            _ tv: UITextView) {
            parent.focus?.wrappedValue = true
        }
        func textViewDidEndEditing(
            _ tv: UITextView) {
            session = ComposeSession()
            parent.focus?.wrappedValue = false
        }
        func textViewDidChange(_ tv: UITextView) {
            note(tv)
            if parent.text.wrappedValue != tv.text {
                parent.text.wrappedValue = tv.text
            }
        }
        func textViewDidChangeSelection(
            _ tv: UITextView) { note(tv) }
        private func note(_ tv: UITextView) {
            if let mr = tv.markedTextRange {
                session.noteMarked(
                    start: tv.offset(
                        from: tv.beginningOfDocument,
                        to: mr.start),
                    len: tv.offset(from: mr.start,
                                   to: mr.end),
                    storageLen: tv.textStorage.length)
                return
            }
            guard session.markedLen > 0 else {
                return
            }
            let start = session.markedStart
            let end = session.takeCommitEnd(
                storageLen: tv.textStorage.length)
            let sel = tv.selectedRange
            guard let end,
                  ComposeSession.lagFix(
                    selLoc: sel.location,
                    selLen: sel.length,
                    markedStart: start,
                    commitEnd: end)
                    || ComposeSession.reassertDue(
                        selLoc: sel.location,
                        selLen: sel.length,
                        commitEnd: end)
            else {
                DiagLog.shared.log(.info,
                    "EDIT caret commit-skip "
                    + "sel=\(sel.location) "
                    + "reason=sel-moved "
                    + "src=\(parent.src)")
                return
            }
            tv.reassertComposeCaret(
                at: end, text: tv.text)
            DiagLog.shared.log(.info,
                "EDIT caret commit-reassert "
                + "phase=sync commitEnd=\(end) "
                + "src=\(parent.src)")
        }
    }
}

// MomentSingleHostEditor.swift：系统行为
// 整替 A 线正式单宿主编辑面宿主（用户
// 2026-12-30 裁定直接并行）。整篇/切片单
// UITextView 自滚动（TextKit2 视口布局
// 显式三件套，禁触 layoutManager），系统
// 接管滚动/组字/选区手柄/编辑菜单/键盘
// 避让/光标揭示（纯系统揭示，不留光标下
// 扩 target 账）；自研只留产品语义：段账
// 编辑守卫（变更恒落单一直编段，跨段/
// 面段变更拒绝并记 Diag，不静默串段）、
// 写回认既有 runs/text+scheduleSave 单
// 点、回车拆块/段首退格合并认既有模型
// API、原子整选拦截认既有单点、斜杠检测
// 认 updateSlash、面段点按激活源码编辑
// （MD 认 beginMdEdit、余面型置编辑会话
// 后重编译为源码段）。全选认系统整宿主
// 全选（焦点区妥协不在本面复刻）；跨段
// 剪切/多行粘贴本批拒绝记行（登记未闭，
// 不冒充）。开关 moment.singleHostEditor
// 默认关可回退，数据零迁移。
import Foundation
import SwiftUI
import UIKit

extension EditorView {
    /// 正式单宿主资格：开关 ∧ 切片编译无
    /// 回退（任意篇、任意形态；原型种子限
    /// 定不在本面）。编译认签名缓存，body
    /// 逐轮判读命中零重编译。
    func singleHostEditorEligible(
        slice: Range<Int>, textWidth: CGFloat)
        -> Bool {
        guard singleHostEditor, textWidth > 40
        else { return false }
        // 编译移出 body：只读异步缓存，未
        // 就绪回现行面/保留上份好结果。
        return SingleHostEditorCompile
            .eligibleCached(
                editor: editor, slice: slice,
                textWidth: textWidth,
                dark: colorScheme == .dark)
    }

    var singleHostEditorTextWidth: CGFloat {
        max(40, ui.viewW
            - duoChrome.editorContentLeadingPad
            - duoChrome.editorContentTrailingPad)
    }

    /// 单列正式面：整篇一宿主。
    var singleHostEditorArea: some View {
        singleHostEditorHost(
            slice: 0..<editor.blocks.count,
            textWidth: singleHostEditorTextWidth,
            surface: "single", dual: false)
    }

    /// 当前形态资格单点（contentArea 分流
    /// 一行认本点，体量锁不扩行）：宽屏两栏
    /// 切片皆无回退才入，单列整篇无回退入。
    var singleHostEditorFormEligible: Bool {
        guard singleHostEditor else { return false }
        if !ui.wide {
            return singleHostEditorEligible(
                slice: 0..<editor.blocks.count,
                textWidth: singleHostEditorTextWidth)
        }
        let b = min(editor.columnBoundaryIndex,
                    editor.blocks.count)
        let colW = max(40, (ui.viewW
            - duoChrome.editorContentLeadingPad
            - duoChrome.editorContentTrailingPad
            - duoChrome.editorColumnGap(
                viewW: ui.viewW) - 1) / 2)
        return singleHostEditorEligible(
                slice: 0..<b, textWidth: colW)
            && singleHostEditorEligible(
                slice: b..<editor.blocks.count,
                textWidth: colW)
    }

    @ViewBuilder
    var singleHostEditorForm: some View {
        if ui.wide {
            singleHostEditorColumns
                .transition(.identity)
        } else {
            singleHostEditorArea
        }
    }

    /// 双栏正式面：两宿主同文切片（分界认
    /// columnBoundaryIndex 单源），栏间分隔
    /// 线认现行令牌；flow/independent 同认
    /// 两宿主自滚动（整替目标形态）。
    var singleHostEditorColumns: some View {
        let b = min(editor.columnBoundaryIndex,
                    editor.blocks.count)
        let n = editor.blocks.count
        let gap = duoChrome.editorColumnGap(
            viewW: ui.viewW)
        let colW = max(40, (ui.viewW
            - duoChrome.editorContentLeadingPad
            - duoChrome.editorContentTrailingPad
            - gap - 1) / 2)
        return HStack(alignment: .top, spacing: 0) {
            singleHostEditorHost(
                slice: 0..<b, textWidth: colW,
                surface: "col0", dual: true)
            Rectangle().fill(T.borderSoft)
                .frame(width: 1)
                .padding(.top,
                         duoChrome.dividerTopInset)
                .padding(.bottom,
                         duoChrome.dividerBottomInset)
            singleHostEditorHost(
                slice: b..<n, textWidth: colW,
                surface: "col1", dual: true)
        }
        .padding(.leading,
                 duoChrome.editorContentLeadingPad)
        .padding(.trailing,
                 duoChrome.editorContentTrailingPad)
        .frame(maxWidth: 1440)
    }

    private func singleHostEditorHost(
        slice: Range<Int>, textWidth: CGFloat,
        surface: String, dual: Bool) -> some View {
        SingleHostEditorView(
            editor: editor, slice: slice,
            textWidth: textWidth,
            dark: colorScheme == .dark,
            topInset: editorTopPadNow + 7,
            bottomInset: duoChrome
                .editorBottomPad(dual: dual),
            leadingPad: dual ? 0
                : duoChrome.editorContentLeadingPad,
            trailingPad: dual ? 0
                : duoChrome.editorContentTrailingPad,
            surface: surface,
            onScrollY: { y in
                // 页眉紧凑账认单列/左栏单面，
                // 双栏两面同报互扰（原型同账）。
                if surface != "col1" {
                    updateScrollY(y)
                }
            },
            onSurface: { [weak ui] tv in
                guard let ui else { return }
                if ui.scrollViewByKey[surface]?.sv
                    !== tv {
                    let box = EditorUI.WeakScrollBox()
                    box.sv = tv
                    ui.scrollViewByKey[surface] = box
                }
            })
        .transition(.identity)
    }
}

/// 正式单宿主承载：显式 TK2 三件套喂
/// UITextView(frame:textContainer:)；可编
/// 辑+可选+自滚动，键盘交互式收起认系统
/// scrollDismissesKeyboard 等价面
/// （keyboardDismissMode=.interactive）。
struct SingleHostEditorView: UIViewRepresentable {
    var editor: EditorModel
    var slice: Range<Int>
    var textWidth: CGFloat
    var dark: Bool
    var topInset: CGFloat
    var bottomInset: CGFloat
    var leadingPad: CGFloat
    var trailingPad: CGFloat
    var surface: String
    var onScrollY: (CGFloat) -> Void
    var onSurface: (UITextView) -> Void

    final class Coordinator: NSObject,
        UITextViewDelegate, UIGestureRecognizerDelegate {
        let storage = NSTextContentStorage()
        let layoutManager = NSTextLayoutManager()
        let container: NSTextContainer
        weak var editor: EditorModel?
        weak var tv: UITextView?
        var slice: Range<Int> = 0..<0
        var textWidth: CGFloat = 0
        var dark = false
        var onScrollY: (CGFloat) -> Void = { _ in }
        var segments: [SingleHostEditorCompile
            .Segment] = []
        var appliedSig = ""
        /// 自写回回声签名：本宿主打字写回后
        /// 模型发布触发 updateUIView，签名与
        /// 回声相等即不重灌串（光标/组字不扰），
        /// 段账已在写回拍平移。
        var selfEchoSig = ""
        var pendingBlockId: String?

        override init() {
            container = NSTextContainer(
                size: CGSize(
                    width: 0,
                    height: CGFloat
                        .greatestFiniteMagnitude))
            super.init()
            container.widthTracksTextView = true
            container.lineFragmentPadding = 0
            layoutManager.textContainer = container
            storage.addTextLayoutManager(
                layoutManager)
        }

        func scrollViewDidScroll(
            _ scrollView: UIScrollView) {
            onScrollY(-scrollView.contentOffset.y)
        }

        // ── 段账定位 ──────────────────────
        func segment(at loc: Int)
            -> SingleHostEditorCompile.Segment? {
            // 插入点归属：段内（含段末）优先直
            // 编段，分隔符位归后段段首。
            for seg in segments
            where loc >= seg.range.location
                && loc <= seg.range.location
                    + seg.range.length {
                if seg.kind == .editable
                    || loc < seg.range.location
                        + seg.range.length {
                    return seg
                }
            }
            return segments.last
        }

        func block(_ id: String) -> BlockState? {
            editor?.blocks.first { $0.id == id }
        }

        // ── 变更守卫 ──────────────────────
        func textView(
            _ tv: UITextView,
            shouldChangeTextIn range: NSRange,
            replacementText text: String) -> Bool {
            guard let ed = editor else { return false }
            // 原子整选打字拦截（既有单点，组字
            // 期亦先判，与双协调器同口径）。
            if range.length == 1,
               let seg = segment(at: range.location),
               seg.kind == .editable,
               let b = block(seg.blockId),
               ed.interceptAtomSelectionEdit(
                   block: b,
                   range: NSRange(
                       location: range.location
                           - seg.range.location,
                       length: 1),
                   replacement: text) {
                return false
            }
            guard tv.markedTextRange == nil else {
                // 组字期只许落在直编段内（系统组
                // 字会话不被自研校正层干预）。
                return segment(at: range.location)?
                    .kind == .editable
            }
            // 段首退格删分隔符 → 合并认模型单点。
            if text.isEmpty, range.length == 1,
               let seg = segments.first(where: {
                   range.location
                       == $0.range.location - 1
               }), let b = block(seg.blockId) {
                ed.mergeBlockBackward(b)
                return false
            }
            guard let seg = segment(at: range.location),
                  seg.kind == .editable,
                  range.location >= seg.range.location,
                  range.location + range.length
                      <= seg.range.location
                          + seg.range.length,
                  let b = block(seg.blockId)
            else {
                DiagLog.shared.logOnce(
                    "single-host-editor-cross-seg",
                    .info,
                    "SINGLEHOST editor-cross-seg "
                    + "loc=\(range.location) "
                    + "len=\(range.length) "
                    + "src=single-host-editor")
                return false
            }
            if text.contains("\n") {
                guard text == "\n" else {
                    // 多行粘贴跨段分发未闭：拒绝记
                    // 行不静默吞字（登记项）。
                    DiagLog.shared.log(.info,
                        "SINGLEHOST editor-multiline-"
                        + "paste-blocked "
                        + "len=\(text.count) "
                        + "src=single-host-editor")
                    return false
                }
                let local = range.location
                    - seg.range.location
                let segAttr = tv.attributedText
                    .attributedSubstring(
                        from: seg.range)
                let before = segAttr
                    .attributedSubstring(
                        from: NSRange(
                            location: 0, length: local))
                let after = segAttr
                    .attributedSubstring(
                        from: NSRange(
                            location: local
                                + range.length,
                            length: seg.range.length
                                - local - range.length))
                ed.splitBlock(
                    b, before: before, after: after)
                return false
            }
            ed.noteTextWillChange(
                blockId: b.id, text: b.text,
                range: NSRange(
                    location: range.location
                        - seg.range.location,
                    length: range.length),
                replacement: text)
            pendingBlockId = b.id
            return true
        }

        // ── 写回 ──────────────────────────
        func textViewDidChange(_ tv: UITextView) {
            guard let ed = editor,
                  tv.markedTextRange == nil,
                  let bid = pendingBlockId,
                  let idx = segments.firstIndex(
                      where: { $0.blockId == bid }),
                  let b = block(bid) else { return }
            pendingBlockId = nil
            let seg = segments[idx]
            let expected = segments.reduce(0) {
                $0 + $1.range.length
            } + max(0, segments.count - 1)
            let delta = tv.textStorage.length
                - expected
            let newLen = seg.range.length + delta
            guard newLen >= 0 else {
                DiagLog.shared.log(.warn,
                    "SINGLEHOST editor-sync-mismatch "
                    + "\(bid) delta=\(delta) "
                    + "src=single-host-editor")
                appliedSig = ""
                return
            }
            let newRange = NSRange(
                location: seg.range.location,
                length: newLen)
            let segAttr = tv.textStorage
                .attributedSubstring(from: newRange)
            b.runs = Marks.runs(
                from: segAttr,
                base: Marks.baseFont(for: b),
                suppressStrikethrough:
                    b.type == "todo" && b.checked)
            b.text = segAttr.string
            b.nodeVersion += 1
            // 段账平移：本段改长、后段整体移位。
            segments[idx].range = newRange
            if delta != 0 {
                for i in segments.indices
                where i > idx {
                    segments[i].range.location += delta
                }
            }
            selfEchoSig = SingleHostEditorCompile
                .signature(
                    editor: ed, slice: slice,
                    textWidth: textWidth, dark: dark)
            ed.scheduleSave()
            ed.updateSlash(
                for: b,
                selUTF16: NSRange(
                    location: max(0, tv.selectedRange
                        .location - seg.range.location),
                    length: tv.selectedRange.length))
        }

        func textViewDidChangeSelection(
            _ tv: UITextView) {
            guard let ed = editor,
                  tv.markedTextRange == nil,
                  let seg = segment(
                      at: tv.selectedRange.location),
                  seg.kind == .editable else { return }
            if ed.focusBlockId != seg.blockId {
                ed.focusBlockId = seg.blockId
            }
            if ed.editingBlockId != seg.blockId,
               block(seg.blockId)?.isText == true {
                ed.editingBlockId = seg.blockId
            }
        }

        // ── 面段点按激活 ──────────────────
        @objc func handleTap(
            _ g: UITapGestureRecognizer) {
            guard let tv, let ed = editor,
                  g.state == .ended else { return }
            let point = g.location(in: tv)
            guard let pos = tv.closestPosition(
                to: point) else { return }
            let loc = tv.offset(
                from: tv.beginningOfDocument, to: pos)
            guard let seg = segment(at: loc),
                  seg.kind == .face,
                  let b = block(seg.blockId)
            else { return }
            if b.type == "paragraph" {
                ed.beginMdEdit(
                    b, caretChar: 0,
                    src: "single-host")
            } else if b.isText {
                ed.noteFocusSessionBegan(b.id)
                ed.focusBlockId = b.id
                ed.focusCaretEnd = false
                ed.pendingCaretOffset = 0
                ed.pendingSelectionLength = 0
            } else {
                // 卡块点按认卡编辑态单点（拾起/
                // 菜单面登记未闭，不冒充）。
                ed.enterCardEdit(b)
                return
            }
            ed.editingBlockId = b.id
            DispatchQueue.main.async { [weak tv] in
                tv?.becomeFirstResponder()
            }
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith
                other: UIGestureRecognizer) -> Bool {
            true
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> UITextView {
        let coord = context.coordinator
        let tv = UITextView(
            frame: .zero,
            textContainer: coord.container)
        tv.isEditable = true
        tv.isScrollEnabled = true
        tv.backgroundColor = .clear
        tv.textContainerInset = .zero
        tv.keyboardDismissMode = .interactive
        tv.delegate = coord
        tv.accessibilityIdentifier =
            "editor.singleHostEditor.\(surface)"
        coord.tv = tv
        let tap = UITapGestureRecognizer(
            target: coord,
            action: #selector(
                Coordinator.handleTap(_:)))
        tap.delegate = coord
        tap.cancelsTouchesInView = false
        tv.addGestureRecognizer(tap)
        apply(tv, coord: coord)
        return tv
    }

    func updateUIView(_ tv: UITextView,
                      context: Context) {
        apply(tv, coord: context.coordinator)
    }

    /// 几何与编译喂入单点：inset 认现行令
    /// 牌（调用面传入）；签名变且非自写回回
    /// 声、非组字期才重灌串，选区按块+段内
    /// 偏移映射恢复（结构变更后光标不跳篇
    /// 首）；回退时不灌空串（资格门已分流，
    /// 本面只作防御记行）。
    private func apply(_ tv: UITextView,
                       coord: Coordinator) {
        coord.editor = editor
        coord.slice = slice
        coord.textWidth = textWidth
        coord.dark = dark
        coord.onScrollY = onScrollY
        let inset = UIEdgeInsets(
            top: topInset, left: 0,
            bottom: bottomInset, right: 0)
        if tv.contentInset != inset {
            tv.contentInset = inset
            tv.verticalScrollIndicatorInsets = inset
        }
        let tcInset = UIEdgeInsets(
            top: 0, left: leadingPad,
            bottom: 0, right: trailingPad)
        if tv.textContainerInset != tcInset {
            tv.textContainerInset = tcInset
        }
        onSurface(tv)
        guard let result = SingleHostEditorCompile
            .cachedResult(
                editor: editor, slice: slice,
                textWidth: textWidth, dark: dark),
              result.fallback == nil else { return }
        guard result.sig != coord.appliedSig,
              result.sig != coord.selfEchoSig,
              tv.markedTextRange == nil else {
            if result.sig == coord.selfEchoSig {
                coord.appliedSig = result.sig
            }
            return
        }
        // 选区映射：旧段账定位块+段内偏移，
        // 新段账同块落位（拆/合后认 focus 块）。
        let oldSel = tv.selectedRange
        var anchorBlock: String?
        var anchorOffset = 0
        if let seg = coord.segment(at: oldSel.location) {
            anchorBlock = seg.blockId
            anchorOffset = oldSel.location
                - seg.range.location
        }
        coord.storage.attributedString = result.attr
        coord.segments = result.segments
        coord.appliedSig = result.sig
        let targetId = editor.focusBlockId
            ?? anchorBlock
        if let targetId,
           let seg = result.segments.first(
               where: { $0.blockId == targetId }) {
            // pendingCaretOffset 认字符口径，
            // 落位换 UTF-16（段账坐标系）。
            let pending = editor.pendingCaretOffset
            let off = pending.map { p in
                editor.blocks.first {
                    $0.id == targetId
                }.map {
                    String($0.text.prefix(
                        max(0, p))).utf16.count
                } ?? 0
            } ?? anchorOffset
            let loc = seg.range.location
                + min(max(0, off), seg.range.length)
            tv.selectedRange = NSRange(
                location: min(loc, result.attr.length),
                length: 0)
        }
    }
}

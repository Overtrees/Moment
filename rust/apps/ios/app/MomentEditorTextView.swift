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
    /// 结构化剪贴板（I5）：选区 runs 提取（协调
    /// 器按段基准字体回读标记）与载荷粘贴落模型
    /// 两回调，makeUIView 注入；nil 时复制回落展
    /// 开纯文本、粘贴回落纯文本分流。
    var onCopyRuns:
        ((NSAttributedString, NSRange)
            -> [[String: Any]]?)?
    var onPasteInlines:
        (([[String: Any]]) -> Bool)?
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

    override init(frame: CGRect,
                  textContainer: NSTextContainer?) {
        super.init(frame: frame,
                   textContainer: textContainer)
        installAtomTap()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        installAtomTap()
    }

    /// 原子点按识别器（行内原子一期）：与公式
    /// 点按同机制（MdViews mathTap 先例）——
    /// UITapGestureRecognizer + cancelsTouches-
    /// InView=false 与原生落焦/选区共存。旧
    /// touchesEnded 面实测不达（游程/文本交互
    /// 识别器认领单点后取消视图触摸投递，模拟
    /// 器两轮点按均只落焦不开面板），整替为识
    /// 别器面、不在 touches 层打补丁。
    private func installAtomTap() {
        // 单识别器分流（fix/ios-atom-tap-edit 真
        // 触摸复现定根因）：旧形态 atom/edit 两枚
        // tap 识别器同挂一视图无 simultaneous 声
        // 明，平台互斥仲裁只活一枚——真 tap 引用
        // 面只升键盘落焦、子编辑面板永不开（idb
        // HID tap 模拟器严格 27.2 实证，合成直调
        // handleAtomTap 绕仲裁假绿）。整替为单枚
        // 识别器内分流：原子命中开子编辑、未命中
        // 落焦移光标，仲裁面只剩与系统识别器共存
        // （cancels=false 不变）。
        let g = UITapGestureRecognizer(
            target: self,
            action: #selector(handleTap(_:)))
        g.cancelsTouchesInView = false
        addGestureRecognizer(g)
    }

    @objc private func handleTap(
        _ g: UITapGestureRecognizer) {
        if handleAtomTap(g) { return }
        handleEditTap(g)
    }

    @objc private func handleEditTap(
        _ g: UITapGestureRecognizer) {
        // 点按落光标单点（fix_ios_caret_tap_
        // position，用户 2026-12-11 21:24：编辑
        // 页正文光标不能跟随手指点按落任意位
        // 置）：已聚焦恒不干预靠原生移光标的旧
        // 口径在真机未达（与未聚焦原生点按未达
        // 同族——SwiftUI 滚动容器内 UITextView
        // 原生点按投递不可靠），整替为点按恒显
        // 式 closestPosition 落光标：未聚焦落点
        // +落焦、已聚焦只移光标。组字期不干预
        // （marked 中间态非落点事实）；双击选词
        // 由原生面在第二击后接管（本识别器单
        // 击先落点、选词随后覆盖，不冲突）。
        guard markedTextRange == nil else {
            DiagLog.shared.log(.trace,
                "EDIT gesture=tap verdict=composing")
            return
        }
        let point = g.location(in: self)
        var caretOff = -1
        if let pos = closestPosition(to: point) {
            caretOff = offset(
                from: beginningOfDocument, to: pos)
            // 先算 affinity 后写选区：写选区同步
            // 触发选区回调换面（骨架/预览迁移），
            // 其后 caretRect 读陈旧面重入闪退
            // （2026-12-13 已有笔记点普通段）。
            DiagLog.shared.crumb(
                "EDIT tap-step pre caret=\(caretOff)")
            // selectionAffinity 写已整删（2026-12-13
            // 面包屑断点 proven：sel done 后 affinity
            // done 永不到达，逐tap普通段闪退；affinity
            // 回原生默认，tapAffinity 一并退役）。
            selectedTextRange = textRange(
                from: pos, to: pos)
            DiagLog.shared.crumb("EDIT tap-step sel done")
        }
        DiagLog.shared.crumb(
            "EDIT tap-step typing fr=\(isFirstResponder ? 1 : 0)")
        if isFirstResponder {
            refreshTypingAfterTap()
            DiagLog.shared.log(.info,
                "EDIT gesture=tap verdict=move"
                + " caret=\(caretOff)"
                + " aff=\(selectionAffinity == .backward ? "b" : "f")"
                + " x=\(Int(point.x))"
                + " y=\(Int(point.y))")
            return
        }
        let ok = becomeFirstResponder()
        if ok { refreshTypingAfterTap() }
        DiagLog.shared.log(.info,
            "EDIT gesture=tap verdict="
            + (ok ? "focus" : "failed")
            + " caret=\(caretOff)"
            + " x=\(Int(point.x)) y=\(Int(point.y))")
    }

    /// 点按落点同拍刷 typing（程序化选区不触发
    /// 回调，旧靠原生竞态）：游程面走协调器单
    /// 点，单块面同式派生。
    private func refreshTypingAfterTap() {
        if let rc = runCoordinator,
           let hit = rc.runMap.locate(
               selectedRange.location) {
            rc.refreshTypingAttributes(
                self, for: hit.block, reason: "tap")
            return
        }
        guard let ed = navEditor,
              let bid = navBlockId,
              let block = ed.blocks.first(
                  where: { $0.id == bid })
        else { return }
        typingAttributes = Marks.typingAttributes(
            in: textStorage, selection: selectedRange,
            segment: NSRange(location: 0,
                             length: textStorage.length),
            block: block,
            baseColor: BlockTextView.baseColorUI(
                for: block),
            dark: traitCollection.userInterfaceStyle
                == .dark,
            paragraphStyle: Marks.rhythmStyle(
                for: block))
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        onLayoutSubviews?()
    }

    // 光标原生直通（用户 2026-12-08 裁定）：
    // 恒 20pt 高钳制已去除，光标形态对齐
    // iOS 备忘录原生。唯一作用域例外：空段
    // 段落行高被 RunStyle 钳至 10pt 收间距
    // （标题留白根治），系统光标随行片段同
    // 钳成短竖条（2026-12-10 用户真机实
    // 报）——间距钳制与光标呈现解耦：空段
    // 光标高按该段行盒高展开居中：ceil(字体
    // 行高×段行高倍数)+2。确切量测（iPhone
    // 18 Pro/iOS 27.2 模拟器 3x，正文 16pt、
    // lineHeight 19.0938、倍数 1.75）：非空段
    // 原生光标 108px=
    // 36.0pt；只取字体行高量得 60px=20.0pt、
    // 只取行盒量得 102px=34.0pt，均短于原
    // 生（2026-12-10 用户复核指认），+2 为
    // 原生光标超出取整行盒的实测差。非空段恒
    // 原生直通、不设固定高。文本
    // 下移根治（typingAttributes 段样式单
    // 点）保留不变。
    override func caretRect(
        for position: UITextPosition) -> CGRect {
        var r = super.caretRect(for: position)
        // 光标高定值 26（用户 2026-12-13，双端
        // 同值：Web 行高 16×1.625=26）：原生
        // 36 过高贴样式边缘，居中收至 26。
        if r.height > 26 {
            r.origin.y += (r.height - 26) / 2
            r.size.height = 26
        }
        guard let rc = runCoordinator else {
            return r
        }
        let offset = self.offset(
            from: beginningOfDocument, to: position)
        // 判据认存储真值（光标手感线）：组字期
        // 模型文本冻结为空、段长已被 shift 涨过，
        // 只认 block.text 致组字全程展开底探约
        // 9.6pt 入下行。marked/段长非零恒原生。
        guard markedTextRange == nil,
              let hit = rc.runMap.locate(offset),
              hit.block.type == "paragraph",
              hit.block.text.isEmpty,
              rc.runMap.segment(
                  forBlockId: hit.block.id)?
                  .range.length == 0 else {
            return r
        }
        let h = min(26, ceil(Marks.baseFont(for: hit.block)
            .lineHeight
            * Marks.rhythmMultiple(for: hit.block))
            + 2)
        guard r.height < h else { return r }
        // 顶锚不居中（2026-12-12 真机：回车第二
        // 行首光标顶到上行）：居中展开使顶端上伸
        // 约 13pt 入上行行盒。空段钳制片段顶比
        // 首字落入后光标顶高约 7.7pt（slashseq
        // 量测 enter caretY=72.0/typed=79.7）——
        // 按行高差半距下移对齐首字光标顶，高度
        // 仍原生 36pt 不恒 20，首字零跳变。
        let font = Marks.baseFont(for: hit.block)
        r.origin.y += ceil(font.lineHeight
            * (Marks.rhythmMultiple(for: hit.block)
                - 1) / 2) - 1
        r.origin.y = r.origin.y.rounded(.down)
        r.size.height = h
        return r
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

    /// 含原子选区写剪贴板单点（复制/剪切共
    /// 用）：结构化载荷 + 展开纯文本双写（I5，
    /// ClipboardInlines.write）——粘回本应用恢
    /// 复原子身份、粘去他处只见展开正文。载荷
    /// 超限/提取失败回落展开纯文本（原子正文代
    /// 占位、面图不入剪贴板，否则系统复制把
    /// attachment 图 + FFFC 带出）。无原子选区
    /// 回 false 走系统原生（富文本复制不变）。
    private func writeAtomSelection() -> Bool {
        let r = selectedRange
        guard r.length > 0,
              r.location + r.length
                <= textStorage.length else {
            return false
        }
        let sub = textStorage.attributedSubstring(
            from: r)
        guard sub.string.contains(
            BlockState.atomPlaceholder) else {
            return false
        }
        let runs = onCopyRuns?(sub, r)
            ?? Marks.runs(
                from: sub,
                base: font
                    ?? Marks.dynFont(size: 16))
        if ClipboardInlines.write(runs: runs)
            != nil {
            return true
        }
        var out = ""
        sub.enumerateAttribute(
            Marks.atomKey,
            in: NSRange(location: 0,
                        length: sub.length)
        ) { value, range, _ in
            let piece = (sub.string as NSString)
                .substring(with: range)
            if let json = value as? String,
               let data = json.data(using: .utf8),
               let atom = try? JSONSerialization
                .jsonObject(with: data)
                as? [String: Any] {
                out += BlockState.atomPlainText(atom)
            } else {
                out += piece.replacingOccurrences(
                    of: BlockState.atomPlaceholder,
                    with: "")
            }
        }
        UIPasteboard.general.string = out
        DiagLog.shared.log(.info,
            "EDIT atom copy expand len=\(out.count)")
        return true
    }

    override func copy(_ sender: Any?) {
        if !writeAtomSelection() {
            super.copy(sender)
        }
    }

    /// 剪切含原子选区：同复制双写后删选区（删
    /// 除走原生 deleteBackward 的 shouldChange
    /// 漏斗，撤销/同步同口径）；无原子走系统原
    /// 生。此前无覆写，系统剪切带 attachment +
    /// FFFC 入剪贴板、粘回被图片分流或摘占位。
    override func cut(_ sender: Any?) {
        if writeAtomSelection() {
            deleteBackward()
        } else {
            super.cut(sender)
        }
    }

    override func paste(_ sender: Any?) {
        let pb = UIPasteboard.general
        // 结构化载荷优先（I5）：私有 UTI 在场且校
        // 验过（plain 三方对账）即恢复原子身份落
        // 模型；宿主字面（代码块/MD 源码态）回
        // false 落下方纯文本分流，展开正文不丢。
        if let children = ClipboardInlines
            .readPasteboard(),
           let onPasteInlines,
           onPasteInlines(children) {
            return
        }
        // 占位字防线：剪贴板文本含 FFFC（原子面
        // 剪切/他处复制）时摘占位字按纯文本粘
        // 贴，不走图片分流、不把占位字落盘。
        if let s = pb.string,
           s.contains(BlockState.atomPlaceholder) {
            let clean = s.replacingOccurrences(
                of: BlockState.atomPlaceholder,
                with: "")
            if !clean.isEmpty,
               let onPasteText, onPasteText(clean) {
                return
            }
            if !clean.isEmpty {
                insertText(clean)
            }
            DiagLog.shared.log(.info,
                "EDIT atom paste strip len=\(clean.count)")
            return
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

    /// 点按原子面进子编辑（行内原子一期）：逐
    /// 原子格取首尾 caretRect 围出面矩形判点落
    /// 入（与 Nav hitOffset 同 caret 几何单源，
    /// 不另算行片段坐标）；命中 quote/callout
    /// 原子即开面板，未命中恒原生落焦不变（识
    /// 别器 cancels=false，落焦已由原生面兑现）。
    /// 决策记行：命中/未命中（含原子数与点位）
    /// 均入 Diag，非事件可读断点。
    @discardableResult
    @objc private func handleAtomTap(
        _ g: UITapGestureRecognizer) -> Bool {
        guard let ed = navEditor,
              ed.atomEdit == nil else {
            DiagLog.shared.log(.info,
                "EDIT atom tap veto nav="
                + "\(navEditor == nil ? 0 : 1)"
                + " atomEdit="
                + "\(navEditor?.atomEdit == nil ? 0 : 1)")
            return false
        }
        let point = g.location(in: self)
        // 命中只认面实际帧（fix/ios-atom-tap-
        // accuracy 真机定因）：旧 charIndex 插入
        // 点语义 frac>0 时前格亦算命中——点提示
        // 左半 charIndex=提示格、frac>0，前格代
        // 码枚举先到抢答；点引用同理开提示，极
        // 少自身。插入点不是字形归属，整删该路；
        // selectionRects 面帧 contains 单判据，
        // 多面重叠取中心最近者。
        var candidates:
            [(Int, [String: Any], CGRect, CGFloat)] = []
        let full = NSRange(
            location: 0, length: textStorage.length)
        textStorage.enumerateAttribute(
            Marks.atomKey, in: full, options: []
        ) { value, range, _ in
            guard let json = value as? String,
                  let data = json.data(using: .utf8),
                  let atom = try? JSONSerialization
                    .jsonObject(with: data)
                    as? [String: Any],
                  BlockState.isInlineAtom(atom),
                  let p0 = position(
                    from: beginningOfDocument,
                    offset: range.location),
                  let p1 = position(
                    from: beginningOfDocument,
                    offset: range.location
                        + range.length)
            else { return }
            let rect = selectionRects(
                for: textRange(from: p0, to: p1)!)
                .map(\.rect)
                .reduce(CGRect.null) { $0.union($1) }
            // 热区随面收敛：只认面实际帧不扩边。
            guard rect.contains(point) else { return }
            let dx = point.x - rect.midX
            let dy = point.y - rect.midY
            candidates.append(
                (range.location, atom, rect,
                 dx * dx + dy * dy))
        }
        let hit = candidates.min { $0.3 < $1.3 }
            .map { ($0.0, $0.1, $0.2) }
        guard let (hitIndex, atom, hitRect) = hit
        else {
            DiagLog.shared.log(.info,
                "EDIT atom tap miss "
                + "x=\(Int(point.x)) y=\(Int(point.y))")
            return false
        }
        let block: BlockState?
        if let rc = runCoordinator {
            block = rc.runMap.locate(hitIndex)?.block
        } else if let bid = navBlockId {
            block = ed.blocks.first {
                $0.id == bid
            } ?? ed.blocks.filter { $0.isList }
                .flatMap { $0.itemStates }
                .first { $0.id == bid }
        } else {
            block = nil
        }
        guard let block else {
            DiagLog.shared.log(.info,
                "EDIT atom tap veto block=nil"
                + " hit=\(hitIndex)")
            return false
        }
        // 面板锚认被点面窗帧（滚动后 winMinY 陈
        // 旧、面板沉键盘区防线）：与斜杠锚同字段
        // 单源，slashLayer anchored 支消费。
        let win = convert(hitRect, to: nil)
        ed.slashAnchorX = win.minX
        ed.slashAnchorTopY = win.minY
        ed.slashAnchorBottomY = win.maxY
        ed.slashAnchorBlockId = block.id
        ed.openAtomEdit(block: block, atom: atom)
        return true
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
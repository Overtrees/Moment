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
final class EditorTextView: UITextView, UIGestureRecognizerDelegate {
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
    /// 全篇块载荷粘贴（v2）：协调器切锚块
    /// before/after 交模型块 splice。
    var onPasteBlocks:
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
        // 同时识别（20:37 日志 streak=2 后
        // selLen=0）：识别器默认互斥，我方单
        // 点第一击认领令系统连击识别器失败；
        // 声明同时识别，选词/选段/菜单认系统。
        g.delegate = self
        tapRecognizer = g
        addGestureRecognizer(g)
    }

    func gestureRecognizer(
        _ gr: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith other:
            UIGestureRecognizer) -> Bool {
        gr === tapRecognizer || other === tapRecognizer
    }

    private weak var tapRecognizer: UITapGestureRecognizer?
    private var pendingTap: DispatchWorkItem?; private var preTapRange: NSRange?
    private var lastTapAt: CFAbsoluteTime = 0
    private var lastTapPoint: CGPoint = .zero
    private var tapStreak = 0

    @objc private func handleTap(
        _ g: UITapGestureRecognizer) {
        // 连击守卫（2026-12-22 18:29 真机双击
        // 选词/三击选段无效果）：单点识别器逐
        // 击触发，第二/三击若仍走落光标折叠选
        // 区，系统选词/选段随即被覆盖（日志逐
        // 击 gesture=tap verdict=move）。17:46
        // 删自研呈现轨时连带删了双击不折叠守卫
        // ——呈现认系统、守卫须留：连击（0.4s
        // 内、32pt 内）第二击起不干预，选词/
        // 选段与菜单全由系统兑现，不显式呈现。
        let now = CFAbsoluteTimeGetCurrent()
        let point = g.location(in: self)
        if now - lastTapAt < 0.4
            && hypot(point.x - lastTapPoint.x,
                     point.y - lastTapPoint.y) < 32 {
            tapStreak += 1
        } else {
            tapStreak = 1
        }
        lastTapAt = now
        lastTapPoint = point
        if tapStreak >= 2 {
            pendingTap?.cancel()
            pendingTap = nil
            DiagLog.shared.log(.info,
                "EDIT gesture=multi-tap streak="
                + "\(tapStreak) selLen="
                + "\(selectedRange.length) "
                + "src=editor-text")
            return
        }
        // 点蓝区重现工具栏（20:37 真机未过）：
        // 落点在选区绘制分片内即不干预（原子
        // 面板同让位），菜单认系统、不退选区；
        // 选区外才走单点折叠。
        if selectedRange.length > 0,
           isFirstResponder,
           let p0 = position(
               from: beginningOfDocument,
               offset: selectedRange.location),
           let p1 = position(
               from: beginningOfDocument,
               offset: selectedRange.location
                   + selectedRange.length),
           let tr = textRange(from: p0, to: p1),
           selectionRects(for: tr).contains(
               where: { !$0.rect.isNull
                   && $0.rect.width > 0
                   && $0.rect.contains(point) }) {
            pendingTap?.cancel()
            pendingTap = nil
            DiagLog.shared.log(.info,
                "EDIT gesture=tap verdict=sel-menu"
                + " selLen=\(selectedRange.length)"
                + " x=\(Int(point.x))"
                + " y=\(Int(point.y))"
                + " src=editor-text")
            return
        }
        if handleAtomTap(g) { return }
        // 单点落光标延迟连击窗：第一击程序化
        // 折叠会重置系统连击计数；延迟 0.35s，
        // 第二击起取消待办、系统兑现选词选段。
        pendingTap?.cancel()
        let pre = preTapRange
        let work = DispatchWorkItem { [weak self] in
            self?.handleEditTap(point: point, pre: pre)
        }
        pendingTap = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.35, execute: work)
    }

    private func handleEditTap(point: CGPoint, pre: NSRange?) {
        guard markedTextRange == nil else {
            DiagLog.shared.log(.trace,
                "EDIT gesture=tap verdict=composing")
            return
        }
        // 待办认系统结果（20:54 真机：第二击未达
        // 我方识别器、待办未取消，选区菜单秒退；
        // 显式 closestPosition 覆盖系统光标右跳一
        // 字）：选区已成或系统已移光标即不干预，
        // 显式落点只兜底系统未动。
        if selectedRange.length > 0 {
            DiagLog.shared.log(.info, "EDIT gesture=tap verdict=sel-hold selLen=\(selectedRange.length) src=editor-text")
            return
        }
        if isFirstResponder, let pre, selectedRange != pre {
            refreshTypingAfterTap()
            DiagLog.shared.log(.info, "EDIT gesture=tap verdict=system-caret caret=\(selectedRange.location) src=editor-text")
            return
        }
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
                + " y=\(Int(point.y)) src=editor-text")
            return
        }
        let ok = becomeFirstResponder()
        if ok { refreshTypingAfterTap() }
        DiagLog.shared.log(.info,
            "EDIT gesture=tap verdict="
            + (ok ? "focus" : "failed")
            + " caret=\(caretOff)"
            + " x=\(Int(point.x)) y=\(Int(point.y)) src=editor-text")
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
        let offset = self.offset(
            from: beginningOfDocument, to: position)
        // 光标高随字号（线 BM，2026-12-20 裁定，
        // 替 2026-12-13 定值 26）：高 = 字号 ×
        // Web 行高比（Marks.caretHeight 单点，正
        // 文默认档 16×1.625=26 与旧定值同值），垂
        // 直锚定认字形中心（2026-12-14 真机图量
        // 测：旧居中收高使光标中心恒高于字形中心
        // 约 7.7pt——TextKit 把行高倍数放大的整行
        // 高差全量加在基线之上，原生 caret 顶锚
        // 行片段顶、字形沉行盒下部，居中收高不
        // 随字形下移）。整替为基线单源：行片段
        // glyphOrigin 派生基线（与段帧首行字形
        // 中心同式），光标高居中于字形中心
        // baseline-(ascender+descender)/2，四态
        // （普通行/空段/组字/行末）同账；x/宽仍
        // 认原生。空段新行 caret 亦由此派生 y，
        // 不认 super 对尾随空行片段的回落矩形
        // （回车后光标显示跳首行行首同根）。
        let hitBlock = runCoordinator?
            .runMap.locate(offset)?.block
        if let base = caretBaseline(offset: offset) {
            let center = base.baseline
                - (base.font.ascender
                   + base.font.descender) / 2
            let h = Marks.caretHeight(
                font: base.font,
                blockType: hitBlock?.type
                    ?? "paragraph",
                level: hitBlock?.level ?? 0)
            r.origin.y = center - h / 2
            r.size.height = h
            DiagLog.shared.logOnce(
                "caret-align-\(offset / 64)",
                .info,
                "EDIT caret align off=\(offset) "
                + "y=\(Int(r.origin.y.rounded())) "
                + "base=\(Int(base.baseline.rounded())) "
                + "h=\(Int(h)) "
                + "fs=\(Int(base.font.pointSize))")
            return r
        }
        // 基线不可达回落：原生矩形居中收至随字
        // 号高（字体认 typingAttributes、块型认
        // 落点块）并按行高差半距下移（与基线口
        // 径同量级）。
        let fbFont = (typingAttributes[.font]
            as? UIFont) ?? Marks.dynFont(size: 16)
        let fbH = Marks.caretHeight(
            font: fbFont,
            blockType: hitBlock?.type ?? "paragraph",
            level: hitBlock?.level ?? 0)
        if r.height > fbH {
            r.origin.y += (r.height - fbH) / 2
            r.size.height = fbH
        }
        guard let rc = runCoordinator else {
            return r
        }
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
        let h = min(
            Marks.caretHeight(
                font: Marks.baseFont(for: hit.block),
                blockType: hit.block.type,
                level: hit.block.level),
            ceil(Marks.baseFont(for: hit.block)
            .lineHeight
            * Marks.rhythmMultiple(for: hit.block))
            + 2)
        guard r.height < h else { return r }
        // 顶锚不居中（2026-12-12 真机：回车第二
        // 行首光标顶到上行）：空段钳制片段顶比
        // 首字落入后光标顶高约 7.7pt（slashseq
        // 量测 enter caretY=72.0/typed=79.7）——
        // 按行高差半距下移对齐首字光标顶；首字
        // 光标已改基线居中（顶再下移行高差半
        // 距），空段同量补齐、首字零跳变。
        let font = Marks.baseFont(for: hit.block)
        r.origin.y += ceil(font.lineHeight
            * (Marks.rhythmMultiple(for: hit.block)
                - 1) / 2) - 1
            + font.lineHeight
            * (Marks.rhythmMultiple(for: hit.block)
                - 1) / 2
        r.origin.y = r.origin.y.rounded(.down)
        r.size.height = h
        return r
    }

    /// 光标行基线单源：offset 所在行片段的
    /// glyphOrigin 派生（段帧首行字形中心同式：
    /// 片段帧原点 + 容器顶内距 + typographic-
    /// Bounds 原点 + glyphOrigin.y）。行归属
    /// 优先认行首恰为 offset 的行（段界/空行
    /// caret 归新行，不归前行行尾），其次认
    /// 包含 offset 的行，末行兜底。字体认
    /// offset 处存储字体（段末回退前一字），
    /// 空串认 typingAttributes 字体。
    private func caretBaseline(
        offset: Int
    ) -> (baseline: CGFloat, font: UIFont)? {
        guard let lm = textLayoutManager,
              bounds.width > 0 else { return nil }
        // 段首 offset 基线认段帧首行字形中心单
        // 源（线 G 2026-12-17 真机：卡片-only
        // 笔记点空白建行，reveal 钳制账 clamped=0
        // 却光标仍在键盘顶下 46pt）。旧路经
        // textLayoutFragment(for:) 取片段：文末
        // offset（尾随空段段首 == 存储长度）处
        // 片段归属是边界语义，真机 27.3 回落前
        // 段（卡片）片段、行选择再落包含行 =
        // 卡片末行，基线低估约一空行高
        // （padV+行高≈46pt），reveal 按低估矩形
        // 推滚、算术收敛而实际落点未达标。就绪
        // 判据（segmentFrames）与字形中心同出
        // 枚举 ensuresLayout 单源（computeSeg-
        // mentFrames），段首基线改认该中心反推，
        // 量测与就绪同源、不再认片段边界归属；
        // 中心未落定（布局未跑）回落旧路。
        if let rc = runCoordinator,
           let seg = rc.runMap.segments.first(
               where: { $0.range.location == offset }),
           let center = rc.segmentFirstLineCenters[
               seg.block.id] {
            let f = (offset < textStorage.length
                ? textStorage.attribute(
                    .font, at: offset,
                    effectiveRange: nil) as? UIFont
                : nil) ?? font
            if let f {
                return (center
                    + (f.ascender + f.descender) / 2, f)
            }
        }
        let docStart = lm.documentRange.location
        guard let loc = lm.location(
            docStart, offsetBy: max(0, offset))
        else { return nil }
        // offset 所在片段（段界 offset 归新段片
        // 段、空行 caret 归新行，不归前段行
        // 尾）；ensureLayout 使尾随空行片段帧落
        // 定，不读未布局回落矩形。offset 在文档
        // 末尾无片段时回落末片段。
        var frag = lm.textLayoutFragment(for: loc)
        if let f = frag {
            lm.ensureLayout(for: f.rangeInElement)
        }
        if frag == nil {
            lm.enumerateTextLayoutFragments(
                from: docStart,
                options: [.ensuresLayout]
            ) { f in
                frag = f
                return true
            }
        }
        guard let frag else { return nil }
        let fragStart = lm.offset(
            from: docStart,
            to: frag.rangeInElement.location)
        let lines = frag.textLineFragments
        guard !lines.isEmpty else { return nil }
        // affinity 上游（行尾落点）：归前行，与原生
        // x 同行，防 y 落下行斜跨盖字（线X C3）。
        let upstream = offset > 0
            && offset == selectedRange.location
            && selectionAffinity == .backward
        let line = (upstream ? lines.last {
            let s = fragStart
                + $0.characterRange.location
            return offset > s
                && offset <= s
                    + $0.characterRange.length
        } : nil) ?? lines.first {
            fragStart + $0.characterRange.location
                == offset
        } ?? lines.first {
            let s = fragStart
                + $0.characterRange.location
            return offset >= s
                && offset <= s
                    + $0.characterRange.length
        } ?? lines[lines.count - 1]
        let baseline = frag.layoutFragmentFrame.origin.y
            + textContainerInset.top
            + line.typographicBounds.origin.y
            + line.glyphOrigin.y
        let font: UIFont?
        if textStorage.length > 0 {
            let at = min(max(0, offset),
                         textStorage.length - 1)
            font = textStorage.attribute(
                .font, at: at,
                effectiveRange: nil) as? UIFont
        } else {
            font = typingAttributes[.font] as? UIFont
        }
        guard let font else { return nil }
        return (baseline, font)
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

    /// 拾起期抑制系统编辑菜单（长按撞车根治）。
    override func canPerformAction(
        _ action: Selector,
        withSender sender: Any?) -> Bool {
        if navEditor?.draggingId != nil {
            switch action {
            case #selector(copy(_:)),
                 #selector(cut(_:)),
                 #selector(paste(_:)),
                 #selector(selectAll(_:)),
                 #selector(delete(_:)):
                DiagLog.shared.log(.info,
                    "EDIT menu suppress pickup "
                    + "action=\(action) "
                    + "src=editor-text")
                return false
            default:
                break
            }
        }
        return super.canPerformAction(
            action, withSender: sender)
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
        // 全篇选区优先（线 N）：复制认全篇逐块
        // 文本，不认焦点宿主局部选区。
        if navEditor?.copyDocSelectAll() == true {
            return
        }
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
        if let ed = navEditor, ed.docSelectAll {
            ed.copyDocSelectAll()
            ed.deleteDocSelectAll()
            return
        }
        if writeAtomSelection() {
            deleteBackward()
        } else {
            super.cut(sender)
        }
    }

    override func paste(_ sender: Any?) {
        let pb = UIPasteboard.general
        // 全篇选区粘贴文本：整篇替换为剪贴板纯
        // 文本（一步历史）；无文本载荷时先删全
        // 篇再走既有分流（图片成块等）。
        if let ed = navEditor, ed.docSelectAll {
            if let nodes = ClipboardInlines
                .readPasteboardBlocks(),
               ed.replaceDocWithBlocks(
                   nodes: nodes) {
                return
            }
            if let s = pb.string, !s.isEmpty {
                ed.deleteDocSelectAll(
                    replacement: s.replacingOccurrences(
                        of: BlockState.atomPlaceholder,
                        with: ""))
                return
            }
            ed.deleteDocSelectAll()
        }
        // 结构化载荷优先（I5）：私有 UTI 在场且校
        // 验过（plain 三方对账）即恢复原子身份落
        // 模型；宿主字面（代码块/MD 源码态）回
        // false 落下方纯文本分流，展开正文不丢。
        if let nodes = ClipboardInlines
            .readPasteboardBlocks(),
           let onPasteBlocks,
           onPasteBlocks(nodes) {
            return
        }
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

    /// 全选全篇（线 N，2026-12-22，对齐 Web
    /// 线 E/M 口径，D-3 限本游程口径退役）：
    /// 普通段/列表起手一次覆盖全篇（模型级虚
    /// 拟选区 + 本宿主原生选区同拍）；源码态
    /// （codeBlock/MD 源码段）渐进——首按限本
    /// 块、已全选本块再按扩全篇。组字期不接
    /// 管（marked 态归输入法）。
    override func selectAll(_ sender: Any?) {
        // 全选认焦点游程区域（用户 17:57 裁
        // 定取代全篇虚拟选区）：手柄覆盖区即
        // 视觉区即复制区，系统原生全选单源，
        // 不跨宿主绘蓝避免视觉误导。
        super.selectAll(sender)
        DiagLog.shared.log(.info,
            "EDIT sel select-all run len="
            + "\(selectedRange.length)"
            + " src=editor-selection")
    }

    /// 全篇选区退格/覆打：整篇删除（原子存
    /// 活、一步撤销），不落焦点宿主局部删除。
    override func deleteBackward() {
        if navEditor?.deleteDocSelectAll() != nil {
            return
        }
        super.deleteBackward()
    }

    override func insertText(_ text: String) {
        if let ed = navEditor, ed.docSelectAll,
           markedTextRange == nil {
            ed.deleteDocSelectAll(replacement: text)
            return
        }
        super.insertText(text)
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
        // 全篇选区方向键/Esc 收拢（清态后原生
        // 移动照常，零副作用）。
        if let ed = navEditor, ed.docSelectAll {
            for p in presses {
                switch p.key?.keyCode {
                case .keyboardUpArrow,
                     .keyboardDownArrow,
                     .keyboardLeftArrow,
                     .keyboardRightArrow,
                     .keyboardEscape:
                    ed.clearDocSelectAll(
                        reason: "key")
                default:
                    break
                }
            }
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
        preTapRange = selectedRange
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
                + "\(navEditor?.atomEdit == nil ? 0 : 1) src=editor-atom")
            return false
        }
        let point = g.location(in: self)
        // 命中账认模型 runs 单源（fix_ios_inline_
        // tap_panel）：原子+标记+标签三族同账
        // （InlineTapFaces），旧账只认 atomKey
        // 致标记/标签面 tap miss 只落焦（真机
        // 日志 2026-12-14 数十次）。面帧仍认
        // selectionRects 实际帧 contains、多面
        // 重叠取中心最近、热区随面收敛不扩边
        // （fix/ios-atom-tap-accuracy 口径不变）。
        let blocks: [(BlockState, Int)]
        if let rc = runCoordinator {
            blocks = rc.runMap.segments.map {
                ($0.block, $0.range.location)
            }
        } else if let bid = navBlockId,
                  let b = (ed.blocks.first(where: {
                      $0.id == bid
                  }) ?? ed.blocks.filter { $0.isList }
                    .flatMap({ $0.itemStates })
                    .first(where: { $0.id == bid })) {
            blocks = [(b, 0)]
        } else {
            blocks = []
        }
        let faces = InlineTapFaces.faces(
            blocks: blocks)
        var candidates:
            [(InlineTapFace, CGRect, CGFloat)] = []
        var nearest: (String, CGFloat)?
        for f in faces {
            guard f.storageRange.location
                    + f.storageRange.length
                    <= textStorage.length,
                  let p0 = position(
                    from: beginningOfDocument,
                    offset: f.storageRange.location),
                  let p1 = position(
                    from: beginningOfDocument,
                    offset: f.storageRange.location
                        + f.storageRange.length),
                  let tr = textRange(from: p0, to: p1)
            else { continue }
            // 跨行面逐分片判（2026-12-15 真机
            // 日志 18:13 hashtag at=15+3 跨行，
            // 点次行续打 x=60..150 仍命中）：
            // selectionRects 分片 union 成包围
            // 矩形会覆盖次行面外文本，命中只认
            // 实际字形分片，面外落原生光标。
            let frags = selectionRects(for: tr)
                .map(\.rect)
                .filter { !$0.isNull
                    && $0.width > 0 }
            if frags.isEmpty { continue }
            let d2 = frags.map { r in
                let dx = point.x - r.midX
                let dy = point.y - r.midY
                return dx * dx + dy * dy
            }.min() ?? .greatestFiniteMagnitude
            if nearest == nil || d2 < nearest!.1 {
                nearest = (f.type, d2)
            }
            guard let hit = frags.first(where: {
                $0.contains(point)
            }) else { continue }
            candidates.append((f, hit, d2))
        }
        guard let (face, hitRect, _) =
            candidates.min(by: { $0.2 < $1.2 })
        else {
            // miss 记决策账：面数/最近面型与距
            // （pt），非事件可读断点。
            let nd = nearest.map {
                Int($0.1.squareRoot().rounded())
            } ?? -1
            DiagLog.shared.log(.info,
                "EDIT atom tap miss "
                + "x=\(Int(point.x)) y=\(Int(point.y)) "
                + "faces=\(faces.count) "
                + "nearest=\(nearest?.0 ?? "none")"
                + "@\(nd) src=editor-atom")
            return false
        }
        // 面板锚认被点面窗帧（滚动后 winMinY 陈
        // 旧、面板沉键盘区防线）：与斜杠锚同字段
        // 单源，slashLayer anchored 支消费。
        let win = convert(hitRect, to: nil)
        ed.slashAnchorX = win.minX
        ed.slashAnchorTopY = win.minY
        ed.slashAnchorBottomY = win.maxY
        ed.slashAnchorBlockId = face.block.id
        DiagLog.shared.log(.info,
            "EDIT inline tap hit type=\(face.type) "
            + "atom=\(face.isAtom ? 1 : 0) "
            + "x=\(Int(point.x)) y=\(Int(point.y))")
        if face.isAtom {
            ed.openAtomEdit(block: face.block,
                            atom: face.atom)
        } else {
            ed.openMarkEdit(face: face)
        }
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

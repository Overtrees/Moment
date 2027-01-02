// 编辑器文本视图：EditorTextView（粘贴分流/
// 按键转发/选区/点按）与 BlockTextView 分工。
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
    /// 全选范围单点（卡隔断一致性）：协调器按
    /// 焦点文本区（卡面整段为界、行内原子不
    /// 切界）回选区真
    /// 值；nil 回落系统全选（单块宿主）。
    var onSelectAllScope:
        ((EditorTextView) -> NSRange?)?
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
    /// 光标行底 note 缓存（组字长帧根治，
    /// 判据见 RunSig.caretNoteRect）：布局
    /// 拍整清，同行同帧零量测回缓存。
    var noteLineRange: NSRange?
    var noteLineRect: CGRect = .zero
    var noteLineKey = ""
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
    private func installAtomTap() {
        let g = EditorTapRecognizer(
            target: self,
            action: #selector(handleTap(_:)))
        g.cancelsTouchesInView = false
        g.delaysTouchesBegan = false
        g.delaysTouchesEnded = false
        // 纯观测识别器（259 系统单写者整替）：
        // 同时识别零选区写，只做原子命中/typing
        // 刷新/决策记行；点按落焦、双击选词、
        // 长按选词与菜单全认系统 UITextInter-
        // action 单写者，不 require、不否决。
        g.delegate = self
        g.onDown = { [weak self] in
            self?.ensureLayoutForTap()
        }
        tapRecognizer = g
        addGestureRecognizer(g)
    }
    func gestureRecognizer(
        _ gr: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith other:
            UIGestureRecognizer) -> Bool {
        gr === tapRecognizer || other === tapRecognizer
    }
    weak var tapRecognizer: EditorTapRecognizer?
    /// 选区跃迁决策行（L1/R53 写者点，259 保留）：
    /// 只记空↔非空跃迁——长按选词建立/被折叠各
    /// 一行分责任面，拖选不刷屏；零守卫零拒写，
    /// 选区写者恒系统（程序化投递面除外）。
    override var selectedTextRange: UITextRange? {
        get { super.selectedTextRange }
        set {
            let prevLen = super.selectedTextRange.map { offset(from: $0.start, to: $0.end) } ?? -1
            let newLen = newValue.map { offset(from: $0.start, to: $0.end) } ?? -1
            if (prevLen == 0) != (newLen == 0), markedTextRange == nil {
                let loc = newValue.map { offset(from: beginningOfDocument, to: $0.start) } ?? -1
                DiagLog.shared.log(.info, "EDIT gesture=sel verdict=sel-write loc=\(loc) len=\(newLen) prevLen=\(prevLen) src=editor-text")
            }
            super.selectedTextRange = newValue
        }
    }
    /// 影子光标判别 census（259，L1 决策：双实例
    /// vs 单实例瞬时帧）：点按/长按拍记窗内
    /// CursorAccessory 子视图数、第一响应者类名、
    /// 窗内系统单点识别器数（require 门控无公开
    /// 回读面，零门控由静态锁守代码面）。每拍一
    /// 行、天然限频。
    func tapCensus() -> (accessory: Int, sysTaps: Int,
                         fr: String) {
        var accessory = 0, sysTaps = 0
        var fr = "none"
        var stack: [UIView] = [window ?? self]
        var seen = 0
        while let v = stack.popLast(), seen < 4000 {
            seen += 1
            stack.append(contentsOf: v.subviews)
            if String(describing: type(of: v))
                .contains("CursorAccessory") {
                accessory += 1
            }
            if v.isFirstResponder {
                fr = String(describing: type(of: v))
            }
            for gr in v.gestureRecognizers ?? [] {
                if let tap = gr as? UITapGestureRecognizer,
                   !(tap is EditorTapRecognizer),
                   tap.numberOfTapsRequired == 1 {
                    sysTaps += 1
                }
            }
        }
        return (accessory, sysTaps, fr)
    }
    /// viewportRange 判别字段（263）：TK2 视口
    /// 布局覆盖区间偏移，系统落点吸附行末时
    /// 对账估计片段边界。
    func viewportRangeText() -> String {
        guard let lm = textLayoutManager,
              let r = lm.textViewportLayoutController
                  .viewportRange else { return "none" }
        guard let cm = lm.textContentManager
            as? NSTextContentStorage else {
            return "nostorage"
        }
        let doc = lm.documentRange.location
        return "\(cm.offset(from: doc, to: r.location))"
            + "+\(cm.offset(from: r.location, to: r.endLocation))"
    }
    var lastTapPoint: CGPoint?
    /// 触摸真值（touchesBegan 喂入）：连击认
    /// 系统 tapCount（与双击选词同源，不自研
    /// 时距常数）；按下时刻供时延决策行对账。
    private var lastTouchTapCount = 1
    private var lastTouchDownAt: TimeInterval = 0
    @objc private func handleTap(
        _ g: UITapGestureRecognizer) {
        // 连击守卫：同处第二击起不干预，选词/选
        // 段认系统；异处连点仍落光标（2026-12-25
        // 快速连点跟随不稳，守卫认落点距离）。
        let point = g.location(in: self)
        let tap = g as? EditorTapRecognizer
        let hold = tap.map { ProcessInfo.processInfo
            .systemUptime - $0.downAt } ?? 0
        if hold >= DragLift.pressDuration {
            // 长按松手观测拍：选区已由系统建立
            // （sel-write 跃迁行对账），本拍只记
            // census 判影子双实例/瞬时帧，零干预。
            let c = tapCensus()
            let nearOff = closestPosition(to: point)
                .map { offset(from: beginningOfDocument,
                              to: $0) } ?? -1
            DiagLog.shared.log(.info, "EDIT gesture=longpress verdict=longpress-release caret=\(selectedRange.location) selLen=\(selectedRange.length) x=\(Int(point.x)) y=\(Int(point.y)) msHold=\(Int(hold * 1000)) accessory=\(c.accessory) sysTaps=\(c.sysTaps) frCls=\(c.fr) src=editor-text")
            DiagLog.shared.log(.info, "EDIT gesture=longpress verdict=system-select caret=\(selectedRange.location) selLen=\(selectedRange.length) nearOff=\(nearOff) x=\(Int(point.x)) y=\(Int(point.y)) msHold=\(Int(hold * 1000)) src=editor-text")
            return
        }
        if let tap { lastTouchTapCount = tap.downTapCount
            lastTouchDownAt = tap.downAt }
        defer { lastTapPoint = point }
        if markedTextRange != nil {
            DiagLog.shared.log(.trace,
                "EDIT gesture=tap verdict=composing"
                + " src=editor-text")
            return
        }
        if lastTouchTapCount >= 2,
           let prev = lastTapPoint,
           hypot(point.x - prev.x,
                 point.y - prev.y) <= 44 {
            DiagLog.shared.log(.info,
                "EDIT gesture=multi-tap streak="
                + "\(lastTouchTapCount) selLen="
                + "\(selectedRange.length) "
                + "src=editor-text")
            return
        }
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
            DiagLog.shared.log(.info,
                "EDIT gesture=tap verdict=sel-menu"
                + " selLen=\(selectedRange.length)"
                + " x=\(Int(point.x))"
                + " y=\(Int(point.y))"
                + " src=editor-text")
            return
        }
        let pos = closestPosition(to: point)
        let caretOff = pos.map {
            offset(from: beginningOfDocument, to: $0)
        } ?? -1
        if handleAtomTap(g, caretOff: caretOff) {
            let c = tapCensus()
            DiagLog.shared.log(.info, "EDIT gesture=tap verdict=atom-observe caret=\(caretOff) accessory=\(c.accessory) sysTaps=\(c.sysTaps) frCls=\(c.fr) src=editor-text")
            return
        }
        // 纯观测收尾（259 系统单写者）：落焦与
        // 选区写恒系统，本拍只刷 typing 并记账。
        // typing 时序：观测拍可能先于系统写选
        // 区，系统写后 textViewDidChangeSelection
        // 两协调器同点再刷（游程/单块已核）；选
        // 区未变无回调时本拍刷新兜底。
        let t0 = ProcessInfo.processInfo.systemUptime
        let caretBefore = selectedRange.location
        refreshTypingAfterTap()
        let c = tapCensus()
        DiagLog.shared.log(.info,
            "EDIT gesture=tap verdict=tap-place caretBefore=\(caretBefore)"
            + " writer=system"
            + " caret=\(caretOff)"
            + " selObs=\(selectedRange.location)"
            + " storage=\(textStorage.length)"
            + " fr=\(isFirstResponder ? 1 : 0)"
            + " accessory=\(c.accessory)"
            + " sysTaps=\(c.sysTaps) frCls=\(c.fr)"
            + " x=\(Int(point.x)) y=\(Int(point.y))"
            + " coY=\(Int(contentOffset.y))"
            + " boY=\(Int(bounds.origin.y))"
            + " vpH=\(Int(textLayoutManager?.textViewportLayoutController.viewportBounds.height ?? -1))"
            + " tvH=\(Int(bounds.height))"
            + " charAt=\(characterRange(at: point).map { offset(from: beginningOfDocument, to: $0.start) } ?? -1)"
            + " word=\(characterRange(at: point).map { "\(offset(from: beginningOfDocument, to: $0.start))+\(offset(from: $0.start, to: $0.end))" } ?? "none")"
            + " vpOriginY=\(Int(textLayoutManager?.textViewportLayoutController.viewportBounds.origin.y ?? -1))"
            + " vpRange=\(viewportRangeText())"
            + " msEnsureLag=\(lastTouchDownAt > 0 && lastEnsureAt > 0 ? Int((lastEnsureAt - lastTouchDownAt) * 1000) : -1)"
            + " msEnsure=\(Int(lastEnsureMs))"
            + " msDown=\(lastTouchDownAt > 0 ? Int((t0 - lastTouchDownAt) * 1000) : -1)"
            + " msHandler=\(Int((ProcessInfo.processInfo.systemUptime - t0) * 1000))"
            + " src=editor-text")
    }
    /// 偏 = 渲染帧落后，两面可分。限频键认
    /// lag/高桶，src=editor-caret。
    private var lastGeoBucket = -1
    private var lastGeoLag = Int.min
    /// 组字几何判别行（只记账零写选区，整替
    /// 后选区恒系统单写者）：lag 仅作系统选区
    /// 滞后观测，不校正、不回写。
    func noteComposeGeo() {
        guard let mr = markedTextRange else { return }
        let mStart = offset(
            from: beginningOfDocument, to: mr.start)
        let mEnd = offset(
            from: beginningOfDocument, to: mr.end)
        let lag = mEnd - selectedRange.location
        let fs = (typingAttributes[.font] as? UIFont)?
            .pointSize ?? 16
        // 231：常态拍（lag=0 且帧高足两行）零
        // caretRect——本判别行挂选区回调逐键，
        // caretRect 强制布局量测与系统选区落
        // 位同主线程竞争（230 超长段 lag=2/3
        // 偶发）；退化/高异常只在 lag≠0 或矮
        // 帧拍量，判别面不缩。
        guard lag != 0 || bounds.height < fs * 2
        else { return }
        // 250 诊断去量测：lag 拍 caretRect 强
        // 制 marked 段重排、诊断自加重 lag
        // （245 降频后仍每 10 字一查）；判别真
        // 值只认 sel/marked/lag/帧高，caret
        // 矩形字段退役（矮帧退化面认 tvH）。
        let bucket = selectedRange.location / 10
        if bucket == lastGeoBucket
            && lag == lastGeoLag { return }
        lastGeoBucket = bucket; lastGeoLag = lag
        DiagLog.shared.logOnce(
            "caret-compose-geo-\(lag)-\(Int(bounds.height))-\(selectedRange.location / 10)",
            .info,
            "EDIT caret compose-geo "
            + "sel=\(selectedRange.location)"
            + "+\(selectedRange.length) "
            + "marked=\(mStart)+\(mEnd - mStart) "
            + "lag=\(lag) "
            + "tvH=\(Int(bounds.height.rounded())) "
            + "fs=\(Int(fs)) src=editor-caret")
    }
    // 238 补移植成本归因：系统 marked 事务整
    // 段与绘制段计时（嵌套自有回调另账，差值
    // =系统段；243 flush 子段近零后残留判别）。
    /// 固有宽撤回（284 外查候选并入）：关
    /// 滚动 UITextView 固有宽 = 未折行整行
    /// 宽，SwiftUI 协商认其为理想宽、双栏
    /// HStack 分宽被整行宽劫持致邻栏挤压/
    /// 输入行不可见。宽恒认提议（sizeThat-
    /// Fits），固有尺寸只报高。
    override var intrinsicContentSize: CGSize {
        CGSize(
            width: UIView.noIntrinsicMetric,
            height: super.intrinsicContentSize.height)
    }
    override func setMarkedText(_ markedText: String?, selectedRange: NSRange) {
        // 入口行：零行即本入口未被 IME 调用。
        DiagLog.shared.logOnce(
            "caret-marked-call-\((markedText?.utf16.count ?? -1) / 10)"
                + "-\(selectedRange.location + selectedRange.length)",
            .info,
            "EDIT caret marked-call "
            + "intent=\(selectedRange.location)"
            + "+\(selectedRange.length) "
            + "markedTextLen="
            + "\(markedText?.utf16.count ?? -1) "
            + "src=editor-caret")
        let t0 = CFAbsoluteTimeGetCurrent()
        stripMarkedClampStyle(markedText,
                               phase: "typing")
        super.setMarkedText(markedText, selectedRange: selectedRange)
        stripMarkedClampStyle(markedText,
                               phase: "marked")
        alignMarkedCaretToIntent(intent: selectedRange, markedLen: markedText?.utf16.count ?? 0, src: "editor-caret")
        runCoordinator?.msMarked += (CFAbsoluteTimeGetCurrent()-t0)*1000
        noteMarkedEnd()
    }
    // 系统组字双入口（2026-12-31 真机零
    // marked-call 行定因）：IME 实际走
    // attributed 入口，同钳制净化。
    override func setAttributedMarkedText(_ markedText: NSAttributedString?, selectedRange: NSRange) {
        DiagLog.shared.logOnce("caret-marked-call-attr-\((markedText?.length ?? -1) / 10)-\(selectedRange.location + selectedRange.length)", .info, "EDIT caret marked-call via=attr intent=\(selectedRange.location)+\(selectedRange.length) markedTextLen=\(markedText?.length ?? -1) src=editor-caret")
        stripMarkedClampStyle(markedText?.string, phase: "typing")
        super.setAttributedMarkedText(markedText, selectedRange: selectedRange)
        stripMarkedClampStyle(markedText?.string, phase: "marked")
        alignMarkedCaretToIntent(intent: selectedRange, markedLen: markedText?.length ?? 0, src: "editor-caret")
        noteMarkedEnd()
    }
    private func noteMarkedEnd() {
        // SCROLLPERF 分源：组字拍窗帧账归
        // compose，不混纯滚动 finger 账。
        ScrollFrameMeter.shared.noteComposeBeat()
    }
    override func draw(_ rect: CGRect) {
        let t0 = CFAbsoluteTimeGetCurrent()
        super.draw(rect)
        if markedTextRange != nil { runCoordinator?.msDraw += (CFAbsoluteTimeGetCurrent()-t0)*1000 }
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        noteLineRange = nil
        onLayoutSubviews?()
    }
    // offset 单写者整替（2026-12-31 真机
    // offsetjump 恒+108/+147）：系统私有
    // tv 揭示按整帧对齐与 revealCaret 抢
    // 写、光标推至带上；本点只记分叉决策
    // 行不执行，揭示恒认 revealCaret 单点。
    override func scrollRectToVisible(_ rect: CGRect, animated: Bool) {
        DiagLog.shared.logOnce("caret-tv-reveal-\(Int(rect.minY / 26))-\(Int(rect.height))", .info, "EDIT caret tv-reveal suppressed rectY=\(Int(rect.minY)) rectH=\(Int(rect.height)) coY=\(Int(contentOffset.y)) src=editor-caret")
    }
    // caret 钳高上限 1.625×字号（220：原生高
    // >行距探入上一行）；纵位认字形中心锚
    // （308），行归属认字符所在行（315）。
    override func caretRect(
        for position: UITextPosition) -> CGRect {
        var r = super.caretRect(for: position)
        // 258 纯化：字号只认 typing/font 单源，
        // 不读 textStorage 属性（组字快速连续调
        // 用时属性读触布局、caret 帧可滞后）。
        let font = (typingAttributes[.font] as? UIFont)
            ?? self.font ?? Marks.dynFont(size: 16)
        let fs = font.pointSize
        let cap = fs * 1.625
        let nativeMaxY = r.maxY
        if r.height > cap {
            r.size.height = cap
        }
        // 文末空行（点空白新建空段，段以串尾
        // 分隔符承载、选区 off==len）：所在行
        // 几何取末字片段属前行，中心锚把 caret
        // 锚回前行、新行行首无光标（组字首字
        // 落入才显形）；空段钳制行高又压 super
        // 高。此格认 super 新行位、底锚，高下
        // 限认字号（钳制 10pt 不入 caret）。
        let caretOff = offset(
            from: beginningOfDocument, to: position)
        let storageLen = textStorage.length
        if caretOff == storageLen, storageLen > 0,
           (textStorage.string as NSString)
            .character(at: storageLen - 1) == 10 {
            r.size.height = min(
                cap, max(r.height, fs * 1.2))
            r.origin.y = nativeMaxY - r.height
            DiagLog.shared.logOnce(
                "caret-empty-tail-\(caretOff / 10)",
                .info,
                "EDIT caret empty-tail "
                + "off=\(caretOff) "
                + "rect=\(Int(r.origin.x)),"
                + "\(Int(r.origin.y)),"
                + "\(Int(r.width))x"
                + "\(Int(r.height)) "
                + "src=editor-caret")
            return r
        }
        // 字形中心锚（308）；315 末折行混排
        // super 行归属吸附上一行（x/y 同错），
        // 中心不在所在行帧内时 x 认同行分片。
        // 组字末位（317 真机标题原子左侧组
        // 字）：选区恒在 marked 末（compose-
        // geo/marked-align 零行），错在绘制几
        // 何——行归属认下一字（原子折下行）时
        // caret 绘下行/行首。组字 caret 恒跟
        // marked 末字：行归属锚前字、x 恒认
        // 同行分片，不认 super 亲和。
        let markedEnd = markedTextRange.map {
            offset(from: beginningOfDocument,
                   to: $0.end)
        }
        let atMarkedEnd = markedEnd == caretOff
            && caretOff > 0
        let anchorPos = atMarkedEnd
            ? (self.position(from: position,
                             offset: -1) ?? position)
            : position
        let superMidY = r.midY
        if let geo = caretLineGeometry(
            for: anchorPos, near: superMidY,
            font: font) {
            let center = geo.center
            r.origin.y = center - r.height / 2
            if atMarkedEnd
                || superMidY < geo.lineRect.minY
                || superMidY > geo.lineRect.maxY,
               let x = caretLineX(
                for: position, centerY: center) {
                let off = offset(
                    from: beginningOfDocument,
                    to: position)
                DiagLog.shared.logOnce("caret-line-fix-\(off / 10)", .info, "EDIT caret line-fix off=\(off) superY=\(Int(superMidY)) lineY=\(Int(geo.lineRect.minY))-\(Int(geo.lineRect.maxY)) src=editor-caret")
                r.origin.x = x
            }
        } else {
            r.origin.y = nativeMaxY - r.height
        }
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
                DiagLog.shared.log(.info, "EDIT menu suppress pickup action=\(action) src=editor-text")
                return false
            default:
                break
            }
        }
        // 菜单可用性单点（253 折叠删除闪退）：复制/剪切/删除只认非零选区（焦点区虚拟除外）。
        switch action {
        case #selector(copy(_:)), #selector(cut(_:)), #selector(delete(_:)):
            return selectedRange.length > 0 || navEditor?.focusSelectAllActive == true
        default: break
        }
        return super.canPerformAction(action, withSender: sender)
    }
    // 系统识别器裁决面整删（259）：系统单点
    // 否决与长按段级否决均为死代码（系统识别
    // 器 delegate 非本视图、真机零行），点按/
    // 长按全认系统；卡块拾起仲裁归 DragPress-
    // Engine 的 pickupAllowed 注册面，不受影响。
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
    // 三指单主：默认关=系统面 .none、自研
    // UndoSwipe/Bar 投递（旧账系统零投递）；
    // 波0 原型开=.default 系统投递且 attach
    // 点不绑自研两引擎，整树重建旧识别器退
    // 场，双投结构性不可能（方案 §4）。
    override var editingInteractionConfiguration:
        UIEditingInteractionConfiguration {
        SystemUndoGestureGate.on ? .default : .none
    }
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
        // 焦点区虚拟选区优先：复制认游程逐块
        // 文本，不认焦点宿主局部选区。
        if navEditor?.copyFocusSelectAll() == true {
            return
        }
        DiagLog.shared.log(.info,
            "EDIT sel copy range loc="
            + "\(selectedRange.location) len="
            + "\(selectedRange.length) storage="
            + "\(textStorage.length)"
            + " src=editor-copy")
        if !writeAtomSelection() {
            super.copy(sender)
        }
    }
    /// 选区删除单点漏斗（243 真机全选剪切无
    /// 效根治）：程序化 deleteBackward 与系统
    /// cut/delete 菜单动作均不经 shouldChange
    /// 馈入（select-all-doc 景注实证）——活串
    /// 先删、didChange 缺账同步把跨段删除量
    /// 误归首段，段长对账为负走 sync-mismatch
    /// 整表重建，模型未删文本整段复活、光标
    /// 落覆盖区首行行首（17-05 日志 select-all
    /// len=253→clip copy atoms=4→sync-mismatch
    /// →sel=0）。删除恒先过协调器 shouldChange
    /// 分诊（跨段 replaceRunSpan/段首合并/撤销
    /// 检查点同键盘删除一轨）：分诊回 false =
    /// 模型面已兑现；回 true = 放行原生应用，
    /// 本点同拍落活串并投 didChange 同步。
    @discardableResult
    func deleteSelectionViaFunnel(
        src: String) -> Bool {
        let range = selectedRange
        guard markedTextRange == nil,
              range.length > 0,
              range.location + range.length
                <= textStorage.length
        else { return false }
        DiagLog.shared.log(.info,
            "EDIT sel delete-funnel src=\(src) "
            + "loc=\(range.location) "
            + "len=\(range.length) "
            + "storage=\(textStorage.length)")
        if let delegate,
           delegate.responds(to: #selector(
               UITextViewDelegate.textView(
                   _:shouldChangeTextIn:
                   replacementText:))) {
            guard delegate.textView?(
                self, shouldChangeTextIn: range,
                replacementText: "") == true
            else { return true }
            textStorage.replaceCharacters(
                in: range, with: "")
            selectedRange = NSRange(
                location: range.location,
                length: 0)
            delegate.textViewDidChange?(self)
            return true
        }
        super.deleteBackward()
        return true
    }
    /// 剪切：复制面同 copy 单点（焦点区/原子双
    /// 写/系统原生），删除面恒走漏斗单点——
    /// 旧形态无原子走 super.cut、含原子走
    /// deleteBackward，两路均绕 shouldChange，
    /// 跨段选区剪切同病（文本复活）。
    override func cut(_ sender: Any?) {
        if let ed = navEditor, ed.focusSelectAllActive {
            ed.copyFocusSelectAll()
            ed.deleteFocusSelectAll()
            return
        }
        copy(sender)
        deleteSelectionViaFunnel(src: "cut")
    }
    /// 菜单删除项同漏斗（系统 delete 动作绕
    /// shouldChange 与剪切同病）。
    override func delete(_ sender: Any?) {
        // 入口决策行带选区真值（253 删除拍零行）；折叠恒走 deleteBackward 键盘同链，不落 super.delete。
        DiagLog.shared.log(.info, "EDIT menu action=delete loc=\(selectedRange.location) len=\(selectedRange.length) storage=\(textStorage.length) focusAll=\(navEditor?.focusSelectAllActive == true ? 1 : 0) drag=\(navEditor?.draggingId ?? "nil") src=editor-menu")
        if navEditor?.deleteFocusSelectAll() != nil { return }
        if !deleteSelectionViaFunnel(src: "delete") { deleteBackward() }
    }
    override func paste(_ sender: Any?) {
        let pb = UIPasteboard.general
        // 焦点区粘贴文本：整区替换为剪贴板纯
        // 文本（一步历史）；无文本载荷时先删全
        // 篇再走既有分流（图片成块等）。
        if let ed = navEditor, ed.focusSelectAllActive {
            if let nodes = ClipboardInlines
                .readPasteboardBlocks(),
               ed.replaceFocusSelectAllWithBlocks(
                   nodes: nodes) {
                return
            }
            if let s = pb.string, !s.isEmpty {
                ed.deleteFocusSelectAll(
                    replacement: s.replacingOccurrences(
                        of: BlockState.atomPlaceholder,
                        with: ""))
                return
            }
            ed.deleteFocusSelectAll()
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
    /// 全选认全文焦点区单点（线H F6）：宿主
    /// 投影回范围（游程/块面同注入），跨栏
    /// 虚拟态复制/删除认模型账面；零长投影
    /// 同认不回落系统全选。组字期不接管。
    override func selectAll(_ sender: Any?) {
        // 组字期不接管（250 census 补洞：注释
        // 早立此口径、守卫漏落，marked 中写选
        // 区破 IME 事务）。
        if markedTextRange != nil {
            super.selectAll(sender); return
        }
        // 全选认焦点文本区（用户 17:57 裁定取
        // 代全篇虚拟选区；246 真机续报：同游
        // 程卡段隔断时系统全选整宿主、复制含
        // 卡上文本而手柄/视觉只在卡下区）：选
        // 区真值单源=手柄覆盖区，协调器按卡
        // 面整段为界回范围（行内原子不切界，
        // 249 真机），复制/剪切/删
        // 除/粘贴覆打恒认同一 selectedRange。
        // 零长范围（空段焦点区）同认：落光标
        // 位无选区，不回落系统全选整宿主
        // （2026-12-28 空段全选漏网根治，旧
        // length>0 把关使零长回值仍走 super）。
        if let scope = onSelectAllScope?(self),
           scope.location + scope.length
               <= textStorage.length {
            selectedRange = scope
        } else {
            super.selectAll(sender)
        }
        DiagLog.shared.log(.info,
            "EDIT sel select-all run loc="
            + "\(selectedRange.location) len="
            + "\(selectedRange.length) storage="
            + "\(textStorage.length)"
            + " src=editor-selection")
    }
    /// 焦点区退格/覆打：整区删除（隔断外
    /// 活、一步撤销），不落焦点宿主局部删除。
    override func deleteBackward() {
        if navEditor?.deleteFocusSelectAll() != nil {
            return
        }
        // 非零选区退格同漏斗（程序化/菜单面绕
        // shouldChange 跨段复活同病）；零选区
        // 单字退格认系统原生（键盘面本经分诊）。
        if selectedRange.length > 0,
           deleteSelectionViaFunnel(
               src: "delete-backward") {
            return
        }
        super.deleteBackward()
    }
    override func insertText(_ text: String) {
        if let ed = navEditor, ed.focusSelectAllActive,
           markedTextRange == nil {
            ed.deleteFocusSelectAll(replacement: text)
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
        // 焦点区方向键/Esc 收拢（清态后原生
        // 移动照常，零副作用）。
        if let ed = navEditor, ed.focusSelectAllActive {
            for p in presses {
                switch p.key?.keyCode {
                case .keyboardUpArrow,
                     .keyboardDownArrow,
                     .keyboardLeftArrow,
                     .keyboardRightArrow,
                     .keyboardEscape:
                    ed.clearFocusSelectAll(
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

    /// 按下拍落定布局（263 方案 A）：由识别器
    /// touchesBegan 同步调用（不受外层滚动
    /// delaysContentTouches 延迟），系统单击
    /// 命中前 ensureLayout 全文落定，命中布局
    /// 与显示布局同源、系统仍单写者。成本认
    /// 已落定布局增量核对（滚动起手同跑，
    /// msEnsure 决策字段量真值）；不再紧随
    /// layoutViewport（次嫌疑：按 viewportBounds
    /// 重估计界外片段打回估计态，判别字段
    /// vpOriginY/vpRange 对账）。
    private var lastEnsureAt: TimeInterval = 0
    private var lastEnsureMs: Double = -1
    func ensureLayoutForTap() {
        let t0 = ProcessInfo.processInfo.systemUptime
        lastEnsureAt = t0
        if let lm = textLayoutManager {
            lm.ensureLayout(for: lm.documentRange)
        }
        lastEnsureMs =
            (ProcessInfo.processInfo.systemUptime - t0)
            * 1000
    }

    override func touchesBegan(_ touches: Set<UITouch>,
                               with event: UIEvent?) {
        // 点按散目标列会话（Web pointerdown 口径）。
        navEditor?.resetArrowGoal()
        if touches.count == 1, let t = touches.first {
            lastTouchTapCount = t.tapCount
            lastTouchDownAt = t.timestamp
        }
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
    /// 景合成点按入口（selector 单参）。
    @discardableResult
    @objc private func handleAtomTap(_ g: UITapGestureRecognizer) -> Bool {
        let off = closestPosition(to: g.location(in: self)).map { offset(from: beginningOfDocument, to: $0) } ?? -1
        return handleAtomTap(g, caretOff: off)
    }
    @discardableResult
    private func handleAtomTap(_ g: UITapGestureRecognizer, caretOff: Int) -> Bool {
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
        // 面账按落点收敛：旧每击全块枚举面账
        // +逐面 selectionRects 量测后才落光标，
        // 长篇随面数变钝；触点面恒在落点邻域
        // （界内/界旁），只枚举落点±1 段与面。
        let scopedBlocks = caretOff >= 0 ? blocks.filter { b, base in caretOff >= base - 1 && caretOff <= base + (b.text as NSString).length + 1 } : blocks
        let faces = InlineTapFaces.faces(
            blocks: scopedBlocks).filter { f in
            caretOff < 0 || (caretOff >= f.storageRange.location - 1
                && caretOff <= f.storageRange.location + f.storageRange.length + 1) }
        var candidates: [(InlineTapFace, CGRect, CGFloat)] = []
        var nearest: (String, CGFloat, String)?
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
            // 原子命中矩形认字形真界（314 卡上混排复发：分片原点/右界非字形界，钳宽仍盖同行文本）。x 界认 caretRect 双端，高认附件 bounds 底锚分片底；标记面仍认分片。
            let attSize = f.isAtom ? (textStorage.attribute(.attachment, at: f.storageRange.location, effectiveRange: nil) as? NSTextAttachment)?.bounds.size : nil
            let caretX0 = f.isAtom ? caretRect(for: p0).minX : 0
            let caretX1 = f.isAtom ? caretRect(for: p1).minX : 0
            let frags = selectionRects(for: tr)
                .map(\.rect)
                .filter { !$0.isNull
                    && $0.width > 0 }
                .map { r -> CGRect in
                    guard let s = attSize, s.width > 0, s.height > 0 else { return r }
                    let gw = caretX1 > caretX0 ? min(caretX1 - caretX0, s.width) : s.width
                    return CGRect(x: caretX0, y: r.maxY - s.height, width: gw, height: s.height)
                }
            if frags.isEmpty { continue }
            let d2 = frags.map { r in
                let dx = point.x - r.midX
                let dy = point.y - r.midY
                return dx * dx + dy * dy
            }.min() ?? .greatestFiniteMagnitude
            if nearest == nil || d2 < nearest!.1 {
                let fr = frags[0]
                nearest = (f.type, d2, "face=\(f.storageRange.location)+\(f.storageRange.length) frag=\(Int(fr.minX)),\(Int(fr.minY)),\(Int(fr.width))x\(Int(fr.height))")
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
                Int($0.1.squareRoot().rounded()) } ?? -1
            let mx = Int(point.x), my = Int(point.y)
            let nf = faces.count
            let nt = nearest?.0 ?? "none"
            DiagLog.shared.log(.info,
                "EDIT atom tap miss x=\(mx) y=\(my) "
                + "faces=\(nf) nearest=\(nt)@\(nd) "
                + "caretOff=\(caretOff) storageLen=\(textStorage.length) " + (nearest?.2 ?? "face=none") + " src=editor-atom")
            return false
        }
        // 面板锚认被点面窗帧（滚动后 winMinY 陈
        // 旧、面板沉键盘区防线）：与斜杠锚同字段
        // 单源，slashLayer anchored 支消费。
        let win = convert(hitRect, to: nil)
        ed.notePanelAnchor(blockId: face.block.id,
                           windowRect: win, tv: self)
        DiagLog.shared.log(.info,
            "EDIT inline tap hit type=\(face.type) "
            + "atom=\(face.isAtom ? 1 : 0) "
            + "x=\(Int(point.x)) y=\(Int(point.y)) caretOff=\(caretOff) storageLen=\(textStorage.length) face=\(face.storageRange.location)+\(face.storageRange.length) frag=\(Int(hitRect.minX)),\(Int(hitRect.minY)),\(Int(hitRect.width))x\(Int(hitRect.height)) src=editor-atom")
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

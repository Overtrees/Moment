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
        // 点第一击认领令系统连击识别器失败；
        // 声明同时识别，选词/选段/菜单认系统。
        g.delegate = self
        tapRecognizer = g
        addGestureRecognizer(g)
        neutralizeSystemSingleTap()
    }
    func gestureRecognizer(
        _ gr: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith other:
            UIGestureRecognizer) -> Bool {
        gr === tapRecognizer || other === tapRecognizer
    }
    /// 点按后选区写者诊断（258 续查：15:04
    /// tap-place 后光标前移 68–103、写者无行；
    /// 自研写者走 selectedRange 不经 selected-
    /// TextRange 守卫/记行面）。tap 后 3s 内折
    /// 叠位偏离落点记行分责任面，info/src。
    override var selectedRange: NSRange {
        didSet {
            guard tapGuardCaret >= 0,
                  selectedRange.length == 0,
                  selectedRange.location != tapGuardCaret,
                  markedTextRange == nil,
                  ProcessInfo.processInfo.systemUptime
                      - tapGuardAt < 3 else { return }
            DiagLog.shared.log(.info,
                "EDIT gesture=tap verdict=sel-range-write"
                + " guard=\(tapGuardCaret)"
                + " loc=\(selectedRange.location)"
                + " prev=\(oldValue.location)"
                + " msAfterTap=\(Int((ProcessInfo.processInfo.systemUptime - tapGuardAt) * 1000))"
                + " bypass=\(tapGuardBypass ? 1 : 0)"
                + " src=editor-text")
        }
    }
    weak var tapRecognizer: EditorTapRecognizer?
    var neutralizedTaps = Set<ObjectIdentifier>()
    var tapGuardCaret = -1
    var tapGuardAt: TimeInterval = 0
    var tapGuardBypass = false
    /// 选区写者守卫：tap-place 后短窗外部折叠
    /// 改位恒拒记行，非零选区恒放行（TapGuard）。
    override var selectedTextRange: UITextRange? {
        get { super.selectedTextRange }
        set {
            if !tapGuardBypass, tapGuardCaret >= 0,
               markedTextRange == nil,
               ProcessInfo.processInfo.systemUptime
                   - tapGuardAt < 0.25,
               let r = newValue, r.isEmpty {
                let loc = offset(from: beginningOfDocument,
                                 to: r.start)
                if loc != tapGuardCaret {
                    DiagLog.shared.log(.info,
                        "EDIT gesture=tap verdict=sel-rewrite-reject"
                        + " guard=\(tapGuardCaret) loc=\(loc)"
                        + " src=editor-text")
                    return
                }
            }
            // 选区写者决策行（L1/R53 写者点）：只记空↔非空跃迁，长按选词建立/被折叠各一行分责任面，拖选不刷屏。
            let prevLen = super.selectedTextRange.map { offset(from: $0.start, to: $0.end) } ?? -1
            let newLen = newValue.map { offset(from: $0.start, to: $0.end) } ?? -1
            if (prevLen == 0) != (newLen == 0), markedTextRange == nil {
                let loc = newValue.map { offset(from: beginningOfDocument, to: $0.start) } ?? -1
                DiagLog.shared.log(.info, "EDIT gesture=sel verdict=sel-write loc=\(loc) len=\(newLen) prevLen=\(prevLen) bypass=\(tapGuardBypass ? 1 : 0) src=editor-text")
            }
            if !tapGuardBypass, tapGuardCaret >= 0,
               markedTextRange == nil,
               ProcessInfo.processInfo.systemUptime
                   - tapGuardAt < 3,
               let r = newValue, r.isEmpty {
                let loc = offset(from: beginningOfDocument,
                                 to: r.start)
                if loc != tapGuardCaret {
                    DiagLog.shared.log(.info,
                        "EDIT gesture=tap verdict=sel-textrange-write"
                        + " guard=\(tapGuardCaret) loc=\(loc)"
                        + " msAfterTap=\(Int((ProcessInfo.processInfo.systemUptime - tapGuardAt) * 1000))"
                        + " src=editor-text")
                }
            }
            super.selectedTextRange = newValue
        }
    }
    /// 系统单点中和：递归枚举子视图，系统单点只 require(toFail: 自研单点)、不禁用——禁用打断 UITextInteraction 复合状态机（255 长按震动后选区折叠）；快点按系统单点失败保单写者，长按自研自行失败后系统全放行。形状门：直属子视图/识别器数不变跳过递归枚举（layout 逐拍浪费），后到面改直属数、入窗/首响应直呼兜底。
    private var neutralizeShape = -1
    func neutralizeSystemSingleTap(force: Bool = false) {
        let shape = subviews.count * 100
            + (gestureRecognizers?.count ?? 0)
        if !force, shape == neutralizeShape { return }
        neutralizeShape = shape
        var stack: [UIView] = [self]
        while let v = stack.popLast() {
            stack.append(contentsOf: v.subviews)
            for gr in v.gestureRecognizers ?? [] {
                guard let tap = gr as? UITapGestureRecognizer,
                      !(tap is EditorTapRecognizer),
                      tap.numberOfTapsRequired == 1,
                      !neutralizedTaps.contains(
                          ObjectIdentifier(tap))
                else { continue }
                neutralizedTaps.insert(ObjectIdentifier(tap))
                if let own = tapRecognizer {
                    tap.require(toFail: own)
                }
                DiagLog.shared.log(.info, "EDIT gesture=tap verdict=sys-tap-neutralize cls=\(type(of: tap)) view=\(type(of: v)) src=editor-text")
            }
        }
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
            DiagLog.shared.log(.info, "EDIT gesture=longpress verdict=longpress-release caret=\(selectedRange.location) selLen=\(selectedRange.length) x=\(Int(point.x)) y=\(Int(point.y)) msHold=\(Int(hold * 1000)) src=editor-text")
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
            return
        }
        handleEditTap(point: point, pos: pos,
            caretOff: caretOff)
    }
    private func handleEditTap(point: CGPoint,
        pos: UITextPosition?, caretOff: Int) {
        let t0 = ProcessInfo.processInfo.systemUptime
        guard markedTextRange == nil else {
            DiagLog.shared.log(.trace,
                "EDIT gesture=tap verdict=composing")
            return
        }
        let caretBefore = selectedRange.location
        let wasFirstResponder = isFirstResponder
        if let pos {
            tapGuardBypass = true
            selectedTextRange = textRange(
                from: pos, to: pos)
            tapGuardBypass = false
            tapGuardCaret = caretOff
            tapGuardAt = ProcessInfo.processInfo.systemUptime
        }
        let ok = wasFirstResponder
            || becomeFirstResponder()
        if ok { refreshTypingAfterTap() }
        DiagLog.shared.log(.info,
            "EDIT gesture=tap verdict=tap-place"
            + " caretBefore=\(caretBefore)"
            + " caret=\(caretOff)"
            + " selAfter=\(selectedRange.location)"
            + " storage=\(textStorage.length)"
            + " fr=\(wasFirstResponder ? 1 : 0)"
            + " ok=\(ok ? 1 : 0)"
            + " x=\(Int(point.x)) y=\(Int(point.y))"
            + " msDown=\(lastTouchDownAt > 0 ? Int((t0 - lastTouchDownAt) * 1000) : -1)"
            + " msHandler=\(Int((ProcessInfo.processInfo.systemUptime - t0) * 1000))"
            + " src=editor-text")
    }
    /// 偏 = 渲染帧落后，两面可分。限频键认
    /// lag/高桶，src=editor-caret。
    private var lastGeoBucket = -1
    private var lastGeoLag = Int.min
    func noteComposeGeo() {
        guard let mr = markedTextRange else { return }
        let mStart = offset(
            from: beginningOfDocument, to: mr.start)
        let mEnd = offset(
            from: beginningOfDocument, to: mr.end)
        let lag = mEnd - selectedRange.location
        if lag > 0, let rc = runCoordinator { rc.composeMaxLag = max(rc.composeMaxLag, lag) }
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
            + "sel=\(selectedRange.location) "
            + "marked=\(mStart)+\(mEnd - mStart) "
            + "lag=\(lag) "
            + "tvH=\(Int(bounds.height.rounded())) "
            + "fs=\(Int(fs)) src=editor-caret")
    }
    // 238 补移植成本归因：系统 marked 事务整
    // 段与绘制段计时（嵌套自有回调另账，差值
    // =系统段；243 flush 子段近零后残留判别）。
    override func setMarkedText(_ markedText: String?, selectedRange: NSRange) {
        let t0 = CFAbsoluteTimeGetCurrent()
        super.setMarkedText(markedText, selectedRange: selectedRange)
        runCoordinator?.msMarked += (CFAbsoluteTimeGetCurrent()-t0)*1000
    }
    override func draw(_ rect: CGRect) {
        let t0 = CFAbsoluteTimeGetCurrent()
        super.draw(rect)
        if markedTextRange != nil { runCoordinator?.msDraw += (CFAbsoluteTimeGetCurrent()-t0)*1000 }
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        neutralizeSystemSingleTap()
        onLayoutSubviews?()
    }
    // 光标位置/亲和全认系统（2026-12-23 系统
    // 层面对齐）：旧覆盖只改 y/高、x 认原生，
    // 组字近满行折行亲和时原生 x 已落次行行
    // 首、自研 y 仍锚本行，拼出行首光标。220
    // 高面根治（219 真机快速组字光标盖候选拼
    // 音）：原生 caret 高约 35.7pt > 行距
    // 33.4pt（1.75 倍数），顶探入上一行贴字
    // 形底。现只取 super 矩形在其内部底锚钳
    // 高（上限 1.625×字号，旧自研高同值）：
    // x/宽/行归属全认 super 同一矩形，折行亲
    // 和时 super 的 x/y 同属次行，钳高结构性
    // 不可能再拼出跨行光标；底锚使 caret 底
    // 与跟随目标 caretBottom 逐值不变。
    override func caretRect(
        for position: UITextPosition) -> CGRect {
        var r = super.caretRect(for: position)
        // 258 纯化：字号只认 typing/font 单源，
        // 不读 textStorage 属性（组字快速连续调
        // 用时属性读触布局、caret 帧可滞后）。
        let fs = (typingAttributes[.font] as? UIFont)?
            .pointSize ?? font?.pointSize ?? 16
        let cap = fs * 1.625
        if r.height > cap {
            r.origin.y = r.maxY - cap
            r.size.height = cap
        }
        return r
    }
    /// 入窗回调（补丁债偿还批一 A-1）：由
    /// BlockTextView 注入——新建篇初始落焦认领
    /// 的入窗单点。视图真入窗是认领的因果时刻
    /// （window != nil 保证），替代转场宿主旧
    /// 0.2s 定时重开门的近似兜底（已删）。
    var onDidMoveToWindow: (() -> Void)?
    override func becomeFirstResponder() -> Bool {
        let ok = super.becomeFirstResponder()
        neutralizeSystemSingleTap(force: true)
        return ok
    }
    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil {
            neutralizeSystemSingleTap(force: true)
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
        // 菜单可用性单点（253 折叠删除闪退）：复制/剪切/删除只认非零选区（全篇虚拟除外）。
        switch action {
        case #selector(copy(_:)), #selector(cut(_:)), #selector(delete(_:)):
            return selectedRange.length > 0 || navEditor?.docSelectAll == true
        default: break
        }
        return super.canPerformAction(action, withSender: sender)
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
        // 单点单写者（10:53 日志：纯字母长串行
        // 自研落 144-155 后系统单点后写回行末
        // 166，中文行不覆写）：否决系统单点，
        // 落点只认自研一写；双击/长按认系统。
        if let tap = gr as? UITapGestureRecognizer,
           !(tap is EditorTapRecognizer),
           tap.numberOfTapsRequired == 1 {
            DiagLog.shared.logOnce(
                "sys-tap-veto-\(type(of: tap))", .info,
                "EDIT gesture=tap verdict=sys-tap-veto "
                + "cls=\(type(of: tap)) src=editor-text")
            return false
        }
        // 游程视图的段级否决（文本层原生化重
        // 构）：与拾起共用一视图，裁决按触点段
        // 走 RunCoordinator.shouldAllowSelection-
        // Press（块面否决点的段级等价形态）。
        if gr is UILongPressGestureRecognizer {
            let point = gr.location(in: self)
            if let rc = runCoordinator,
               !rc.shouldAllowSelectionPress(
                   tv: self, point: point) {
                return false
            }
            // 放行路同记决策行（旧静默放行，
            // 21-54 日志无行对账）：nearOff 入账
            // 判近旁判据漏命中。
            let msHold = lastTouchDownAt > 0 ? Int(
                (ProcessInfo.processInfo.systemUptime
                    - lastTouchDownAt) * 1000) : -1
            let nearOff = closestPosition(to: point)
                .map { offset(from: beginningOfDocument,
                              to: $0) } ?? -1
            DiagLog.shared.log(.info,
                "EDIT gesture=longpress verdict=system-select caret=\(selectedRange.location) selLen=\(selectedRange.length) nearOff=\(nearOff) x=\(Int(point.x)) y=\(Int(point.y)) msHold=\(msHold) src=editor-text")
            return true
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
    /// 剪切：复制面同 copy 单点（全篇/原子双
    /// 写/系统原生），删除面恒走漏斗单点——
    /// 旧形态无原子走 super.cut、含原子走
    /// deleteBackward，两路均绕 shouldChange，
    /// 跨段选区剪切同病（文本复活）。
    override func cut(_ sender: Any?) {
        if let ed = navEditor, ed.docSelectAll {
            ed.copyDocSelectAll()
            ed.deleteDocSelectAll()
            return
        }
        copy(sender)
        deleteSelectionViaFunnel(src: "cut")
    }
    /// 菜单删除项同漏斗（系统 delete 动作绕
    /// shouldChange 与剪切同病）。
    override func delete(_ sender: Any?) {
        // 入口决策行带选区真值（253 删除拍零行）；折叠恒走 deleteBackward 键盘同链，不落 super.delete。
        DiagLog.shared.log(.info, "EDIT menu action=delete loc=\(selectedRange.location) len=\(selectedRange.length) storage=\(textStorage.length) docAll=\(navEditor?.docSelectAll == true ? 1 : 0) drag=\(navEditor?.draggingId ?? "nil") src=editor-menu")
        if navEditor?.deleteDocSelectAll() != nil { return }
        if !deleteSelectionViaFunnel(src: "delete") { deleteBackward() }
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
        if let scope = onSelectAllScope?(self),
           scope.length > 0,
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
    /// 全篇选区退格/覆打：整篇删除（原子存
    /// 活、一步撤销），不落焦点宿主局部删除。
    override func deleteBackward() {
        if navEditor?.deleteDocSelectAll() != nil {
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
    @objc private func handleAtomTap(
        _ g: UITapGestureRecognizer) -> Bool {
        let off = closestPosition(
            to: g.location(in: self)).map {
            offset(from: beginningOfDocument, to: $0)
        } ?? -1
        return handleAtomTap(g, caretOff: off)
    }
    @discardableResult
    private func handleAtomTap(
        _ g: UITapGestureRecognizer,
        caretOff: Int) -> Bool {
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
        let scopedBlocks = caretOff >= 0
            ? blocks.filter { b, base in
                caretOff >= base - 1 && caretOff
                    <= base + (b.text as NSString)
                        .length + 1
            } : blocks
        let faces = InlineTapFaces.faces(
            blocks: scopedBlocks).filter { f in
            caretOff < 0 || (caretOff >= f.storageRange.location - 1
                && caretOff <= f.storageRange.location + f.storageRange.length + 1) }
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
                Int($0.1.squareRoot().rounded()) } ?? -1
            let mx = Int(point.x), my = Int(point.y)
            let nf = faces.count
            let nt = nearest?.0 ?? "none"
            DiagLog.shared.log(.info,
                "EDIT atom tap miss x=\(mx) y=\(my) "
                + "faces=\(nf) nearest=\(nt)@\(nd) "
                + "src=editor-atom")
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

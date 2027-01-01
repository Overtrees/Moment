// 编辑热区与滚动面探针（SZ216 拆分自 MomentEditorViewContent，纯搬移；
// 287 W13 滚动回报段自 ViewContent 迁入保体量锁，纯搬移）。
import Foundation
import SwiftUI
import UIKit

extension EditorView {
    /// 行间 6pt 可点带：点块间空白 → 下一行行首（无下行
    /// 则在本行末块后新建空段），与行下缘点按同体。
    /// 复用 focusBelowMd（其分支已覆盖：下一块文本 →
    /// 落其行首；下一块原子/无下一块 → trailingParagraph
    /// 新建；independent 左栏末行 gap 由其栏界截断在
    /// 本栏新建、不跳右栏），不另立第二套落点逻辑。
    ///
    /// 无障碍：纯几何命中面、无独立语义（6pt 带不适合做
    /// VoiceOver 焦点），故 accessibilityHidden 收口；等价
    /// 功能由块本体既有面承担（BlockRow/MdPreviewView 的
    /// below 落点 + 「编辑」自定义动作），见 AX218-4。
    /// 行间热区高单源（呈现与派生顶表共读，
    /// 287 W13）：空段/标题后 0、余 6。
    func gapHeight(after unit: RunFormation.Unit)
        -> CGFloat {
        unit.lastBlock.map({
            ($0.type == "paragraph"
                && $0.text.isEmpty)
                || editor.mdKind(for: $0)
                    == "heading"
        }) == true ? 0 : 6
    }

    @ViewBuilder
    func gapHotZone(after unit: RunFormation.Unit)
        -> some View {
        Color.clear
            // 空段行本身即行间留白，其后不再叠
            // 6pt 热区（标题间双份留白根因之一）。
            .frame(height: gapHeight(after: unit))
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                guard let b = unit.lastBlock else { return }
                editor.focusBelowMd(b)
            }
            .accessibilityHidden(true)
    }

    /// 正文下方空白点按落焦（Web canvasFocusRoute +
    /// 2026-12-07 跨端统一：点末块下方空白 → 末块后新建
    /// 空段、光标落其行首）。旧口径为「落本栏末文本块末
    /// 尾」——用户点空白想「新起一行」却把光标塞回已有段
    /// 落尾，与 Web 的 insertPara 不一致，原生端表现为
    /// 「下缘点不出新行」。
    /// 整页化口径：各形态内容 VStack 挂 frame
    /// (minHeight: 视口高 − 上下 padding 账) 撑满视
    /// 口，热区 minHeight 220 + 弹性吸收余高至
    /// 页底（219 设计，用户 2026-12-25 令恢复：
    /// 收键盘后文末下方保留约 6.6 行空白行数；
    /// 220 改 44 后空白过少，整替回 219 量，
    /// kbPad 单源派生不变不回双写残留）；
    /// 点按即时落焦（原生手势无 Web 的位移门/
    /// 触摸回声问题，手势内同步兑现、等价更优）。
    /// range = 本栏块序区间（单列为全文）：锚恒
    /// 取本栏末块，independent 栏尾新建由
    /// focusBelowMd 栏界截断承接、空栏在栏界位
    /// 新建（focusNewParagraph），不回退全文末
    /// 块跳栏；单列/flow 空切片回退口径不变。
    /// explicitH 非 nil = Lazy 窗口面显式高
    /// （287 W13：弹性子视图在 LazyVStack 内
    /// 高度不可判，整页落焦账改由调用方按估
    /// 高派生显式给值，≥220 下限同旧口径）；
    /// nil = flow 弹性旧形。
    func focusHotZone(range: Range<Int>,
                      explicitH: CGFloat? = nil)
        -> some View {
        Color.clear
            .frame(height: explicitH)
            .frame(minHeight: explicitH == nil
                   ? 220 : nil,
                   maxHeight: explicitH == nil
                   ? .infinity : nil)
            .contentShape(Rectangle())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(
                Lang.t("a11y.tap_to_edit"))
            .accessibilityAddTraits(.isButton)
            .onTapGesture {
                let lo = max(0, min(range.lowerBound,
                                    editor.blocks.count))
                let hi = max(lo, min(range.upperBound,
                                     editor.blocks.count))
                if lo == hi, editor.columnsActive,
                   editor.twoPaneIndependent {
                    editor.focusNewParagraph(at: lo)
                    return
                }
                let anchor = editor.blocks[lo..<hi].last
                    ?? editor.blocks.last
                guard let anchor else { return }
                // 末块已是空段（连点空白/回车留下的）：
                // 直接聚焦它，避免空段堆积。
                if anchor.isText, anchor.text.isEmpty {
                    editor.focusBlockId = anchor.id
                    editor.focusCaretEnd = false
                    editor.pendingCaretOffset = 0
                    DiagLog.shared.log(
                        .info,
                        "EDIT canvas focus -> \(anchor.id) (empty)")
                    return
                }
                editor.focusBelowMd(anchor)
            }
    }

    /// 写入独立 scrollState，发布只失效页眉子树。
    func updateScrollY(_ y: CGFloat,
                       column: Int? = nil) {
        let s = editor.scrollState
        let mode = ui.wide
            ? (editor.twoPaneIndependent ? 2 : 1) : 0
        if s.baseMode != mode {
            s.baseMode = mode
            s.baseY = nil
            s.baseYByCol = [nil, nil]
            s.colY = [0, 0]
            s.lastRawByCol = [.nan, .nan]
            // 旧形态恢复残种清（同形态种子是
            // 本形态恢复先于首探针落的，保留）。
            if s.seedMode != mode {
                s.seedY = [nil, nil, nil]
            }
        }
        // 逐栏账（independent）：基线按栏捕获
        // （恢复种子加回），页眉量认两栏最大。
        if mode == 2, let col = column,
           col == 0 || col == 1 {
            if s.baseYByCol[col] == nil {
                s.baseYByCol[col] = y
                    + (s.seedY[col + 1] ?? 0)
                s.seedY[col + 1] = nil
                DiagLog.shared.log(.trace,
                    "SCROLL base mode=2 col=\(col) "
                    + "y=\(Int(y))")
            }
            let moved = s.lastRawByCol[col].isNaN
                || abs(y - s.lastRawByCol[col]) > 0.5
            s.lastRawByCol[col] = y
            s.colY[col] = max(0,
                (s.baseYByCol[col] ?? y) - y)
            let v = max(s.colY[0], s.colY[1])
            if v > s.maxScrollY { s.maxScrollY = v }
            if moved {
                noteUserScrollGesture(
                    surface: "col\(col)")
            }
            if abs(v - s.scrollY) > 0.5 {
                s.scrollY = v
                let org = scrollOrigin(
                    surface: "col\(col)")
                ScrollFrameMeter.shared.noteActivity(
                    source: "editor-scroll",
                    key: editor.item.id,
                    origin: org.0,
                    originUntil: org.1) {
                    [weak editor] in
                    Self.scrollPerfContext(editor)
                }
            }
            // 带下内容随任一栏滚动变：最大值未
            // 变时另一栏动也要重估（旧 bandTrigger
            // 职责并入本探针，不再双挂）。
            if moved {
                StatusBarEngine.shared.inputChanged()
            }
            return
        }
        if s.baseY == nil {
            if mode != 2 && y == 0 { return }
            s.baseY = y + (s.seedY[0] ?? 0)
            s.seedY[0] = nil
            DiagLog.shared.log(.trace,
                "SCROLL base mode=\(mode) y=\(Int(y))")
        }
        let v = max(0, (s.baseY ?? y) - y)
        // SCROLL 轨迹（诊断）：探针原始值变化 ≥24pt
        // 且距上行 ≥0.3s 才记一行——一次滚动尝试的完
        // 整轨迹（起点/行程/是否回弹）据此定案。
        if s.traceY.isNaN
            || (abs(y - s.traceY) >= 24
                && Date().timeIntervalSince(s.traceAt) >= 0.3) {
            s.traceY = y
            s.traceAt = Date()
            DiagLog.shared.log(.trace,
                "SCROLL y=\(Int(y)) base=\(Int(s.baseY ?? -1)) "
                + "v=\(Int(v))")
        }
        if v > s.maxScrollY { s.maxScrollY = v }
        if abs(v - s.scrollY) > 0.5 {
            // 手动滚动记账（fix_ios_kb_caret_
            // visibility）：跟随动画窗外的位置变化
            // 认用户滚动，键盘帧变跟随据此不抢回；
            // 窗内变化是跟随自身执行、不记。
            // 手势分类（fix_ios_kb_avoid_tail 场
            // 景二）：系统光标揭示滚动/布局调整同
            // 样改 offset，旧口径一律记手动、守卫
            // 误挡键盘路补推；只认真实拖拽手势期
            // （拖拽/追踪/惯性）的位置变化为手动。
            let surface = mode == 1
                ? "flow" : "single"
            noteUserScrollGesture(surface: surface)
            s.scrollY = v
            // 滚动帧量测起臂（fix_editor_
            // scrollperf，L1 编辑面判别）：与状态
            // 栏重估同点喂，sbEval/sbSample 桶现
            // 成接线，汇总行 info 导出可见；
            // 形态账起臂快照一次、逐帧零算。
            let org = scrollOrigin(surface: surface)
            ScrollFrameMeter.shared.noteActivity(
                source: "editor-scroll",
                key: editor.item.id,
                origin: org.0,
                originUntil: org.1) { [weak editor] in
                Self.scrollPerfContext(editor)
            }
            // 状态栏带下内容随滚动变（单列/flow
            // 探针覆盖形态）：同点送引擎重估，答
            // 案跟带下实景（fix_statusbar_band_
            // content）。
            StatusBarEngine.shared.inputChanged()
        }
    }

    /// 滚动偏移探针（页眉紧凑态口径）：1pt 哨兵 +
    /// onGeometryChange 直读坐标。旧路（0 高视图挂
    /// 背景 GeometryReader 发 preference）在真机恒
    /// 报 0——0.9.9/0.9.13 两版日志合证：base 永不
    /// 捕获、轨迹全灭、maxY 恒定——观测链整体换代。
    var scrollProbe: some View {
        scrollProbe(column: nil)
    }

    /// 逐栏探针（independent 左 0/右 1）：两栏
    /// 各挂一份，基线分账、页眉认最大值；带区
    /// 触发职责并入 updateScrollY 逐栏支，旧
    /// bandTriggerProbe 退役（2026-12-28）。
    /// 287 W13：Lazy 面（单列/independent）探
    /// 针挂栈背景层顶锚——背景不随懒行回收，
    /// 滚动回报不断；恒定偏移由基线捕获吸收。
    /// flow 仍首子哨兵旧形。
    func scrollProbe(column: Int?) -> some View {
        Color.clear
            .frame(height: 1)
            .onGeometryChange(for: CGFloat.self) { geo in
                ScrollPerfBuckets.geoTransform(
                    "geoTransform-hotZone") {
                    geo.frame(in: .named("editorScroll")).minY
                }
            } action: { y in
                updateScrollY(y, column: column)
            }
    }

    /// SCROLLPERF 来源分类单点：拖拽/追踪
    /// =finger；跟随动画窗=reveal（窗界即
    /// 来源窗界）；惯性=finger；余=other
    /// （键盘升起/布局/程序化）。compose
    /// 由组字拍在量测器内夺源，不在此判。
    func scrollOrigin(surface: String)
        -> (String, TimeInterval) {
        let sv = ui.scrollViewByKey[surface]?.sv
        let now = CFAbsoluteTimeGetCurrent()
        if sv?.isDragging == true
            || sv?.isTracking == true {
            return ("finger", now + 0.35)
        }
        let followUntil =
            ui.followScrollUntilByKey[surface] ?? 0
        if now <= followUntil {
            return ("reveal", followUntil)
        }
        if sv?.isDecelerating == true {
            return ("finger", now + 0.35)
        }
        return ("other", now + 0.35)
    }

    /// 手动滚动记账单点（单列/flow/逐栏共用）：
    /// 只认真实拖拽手势期（拖拽/追踪/惯性）的
    /// 位置变化，跟随动画窗内不记。
    func noteUserScrollGesture(surface: String) {
        // 按面分键（双栏审计）：只认本面滚动
        // 视图手势，滚另一栏不挡本栏跟随；
        // 面板开着手动滚本栏同步刷新面板锚。
        let sv = ui.scrollViewByKey[surface]?.sv
        let userGesture = sv?.isDragging == true
            || sv?.isTracking == true
            || sv?.isDecelerating == true
        if userGesture {
            // 手动拖拽接管滚动：飞行/预言账
            // 清零，尾随/抑制/KVO 同拍恢复
            // 守卫不再认旧预言落点抢回
            // （根治①④、310 守卫手动滚开
            // 不抢；飞行窗内接管同清，手动
            // 时刻账仍只认窗外手势防动画
            // 几何误记）。
            ui.revealFlightByKey[surface] = nil
            ui.revealExpectByKey[surface] = nil
            if CFAbsoluteTimeGetCurrent()
                > (ui.followScrollUntilByKey[surface]
                    ?? 0) {
                ui.userScrollAtByKey[surface] =
                    CFAbsoluteTimeGetCurrent()
                ui.kbVisibleAtUserScrollByKey[surface]
                    = ui.kbVisible
                if editor.panelSessionActive {
                    editor
                        .refreshPanelAnchorAfterResize()
                }
            }
        }
    }
}

/// 滚动面认领探针（fix_ios_kb_caret_visibi-
/// lity）：挂滚动内容背景，沿 superview 链认
/// 领宿主 UIScrollView（排除 UITextView）弱注
/// 册进 EditorUI，供 revealCaret 预言
/// 落点直写。layoutSubviews/didMove-
/// ToWindow 双点认领（宽屏形态切换滚动面重建
/// 时新面自认领、旧面弱引用自失效）。
struct EditorScrollSurfaceProbe: UIViewRepresentable {
    let surface: String
    let ui: EditorView.EditorUI

    final class ProbeView: UIView {
        var onClaim: (() -> Void)?
        override func layoutSubviews() {
            super.layoutSubviews()
            onClaim?()
        }
        override func didMoveToWindow() {
            super.didMoveToWindow()
            onClaim?()
        }
    }

    func makeUIView(context: Context) -> ProbeView {
        let v = ProbeView()
        v.backgroundColor = .clear
        v.isUserInteractionEnabled = false
        return v
    }

    func updateUIView(_ v: ProbeView,
                      context: Context) {
        let surface = self.surface
        let ui = self.ui
        v.onClaim = { [weak v] in
            guard let v, v.window != nil else { return }
            var cur: UIView? = v.superview
            while let c = cur {
                if let sv = c as? UIScrollView,
                   !(c is UITextView) {
                    let old = ui
                        .scrollViewByKey[surface]?.sv
                    if old !== sv {
                        // 身份变更决策行（308 推拉
                        // 定责）：新 UIScrollView 出
                        // 生 offset=-inset.top，与
                        // offsetjump 归零拍同刻即认
                        // 身份重建写者；旧面仍在窗
                        // 认分支翻转、旧面已离窗认
                        // 整树重建。四元组 sv 身份/
                        // contentH/offset/bounds 一
                        // 行分责，导出可见级。
                        DiagLog.shared.log(.info,
                            "EDIT scroll-surface claim "
                            + "surface=\(surface) "
                            + "svId="
                            + "\(ObjectIdentifier(sv).hashValue % 100000) "
                            + "oldId="
                            + "\(old.map { ObjectIdentifier($0).hashValue % 100000 } ?? -1) "
                            + "oldInWin="
                            + "\(old?.window != nil ? 1 : 0) "
                            + "offset="
                            + "\(Int(sv.contentOffset.y)) "
                            + "contentH="
                            + "\(Int(sv.contentSize.height)) "
                            + "bounds="
                            + "\(Int(sv.bounds.width))x"
                            + "\(Int(sv.bounds.height)) "
                            + "src=editor-scroll")
                        let box = EditorView.EditorUI
                            .WeakScrollBox()
                        box.sv = sv
                        ui.scrollViewByKey[surface] = box
                        // KVO 同拍恢复守卫注册
                        // （310）：认领新面即挂
                        // contentOffset 观察，判据
                        // 单点在 EditorUI。
                        ui.observeScrollOffset(
                            surface, sv)
                    }
                    return
                }
                cur = c.superview
            }
        }
        v.onClaim?()
    }
}

// 编辑器视图正文族（上帝文件拆分第二轮二次拆分自
// MomentEditorView.swift 迁出，纯搬移零行为变更）。
// EditorView 的正文区/滚动探针/双栏整段迁出
// （extension EditorView）。
import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

extension EditorView {
    /// 正文区（单列/双栏分流；从 body 拆出以免
    /// 编译器类型检查超时）。
    @ViewBuilder
    var contentArea: some View {
        Group {
        if ui.wide {
            wideColumns
        } else {
        ScrollViewReader { proxy in
        ScrollView {
            // 行间空白由 gapHotZone 显式承载（spacing 0 +
            // 行尾 6pt 热区）：视觉总高与原 spacing 6 逐点
            // 相等，但 6pt 带成为可点面——点它落下一行行首
            // （2026-12-07 跨端统一，fix_md_below_mid_parity）。
            // 旧形 VStack(spacing: 6) 的间隙属容器、无命中面，
            // 点块间空白无任何响应（原生端「这块基本无效」
            // 的根因之一）。
            VStack(alignment: .leading, spacing: 0) {
                scrollProbe
                    .padding(.bottom, 6)
                ForEach(Array(rowUnits(for: editor.blocks)
                        .enumerated()), id: \.element.key) {
                    _, unit in
                    rowView(unit)
                        // 行插入/移除恒无转场：编辑→
                        // 预览交接与尾随行物化同帧落
                        // 定，不继承键盘动画淡入
                        // （fix_ios_h3_flash）。
                        .transition(.identity)
                        .id(unit.key)
                        // 首块可见量测记点（量测口径
                        // 统一批）：首达行 onAppear 记
                        // 戳、模型内首达为准。
                        .onAppear {
                            editor.noteFirstBlockVisible()
                        }
                    gapHotZone(after: unit)
                }
                // 滚动跟随 1pt 底标记：锚对象恒为
                // 本标记（旧形态锚 focusHotZone 弹
                // 性热区，scrollTo 分数锚点落在热
                // 区内部、最新行被顶至距胶囊约
                // 279pt 空白，模拟器量测）。标记窗
                // 位回写供位移锚换算。
                ForEach(editor.pendingImports) { job in
                    AttachImportPlaceholder(
                        job: job,
                        onCancel: {
                            editor.cancelAttachImport(job)
                        },
                        onRetry: {
                            editor.retryAttachImport(job)
                        })
                }
                caretScrollMarker("single")
                focusHotZone(slice: editor.blocks)
                backlinksSection
                    .padding(.top, 6)
            }
            // 自检驱动注册（U4a）：滚动面锚点挂单
            // 列内容——宿主视图沿 superview 链即达
            // 编辑器 UIScrollView，驱动据此程序化
            // 滚动（EDT-06 紧凑坞变体）；scrollY
            // 读滚动状态对象（探针派生单源）。
            .background(EditorScrollSurfaceProbe(
                surface: "single", ui: ui))
            .background(UITestScrollAnchor {
                UITestSurfaceEntry(
                    id: "editor.scroll",
                    kind: "scroll", instance: "-",
                    state: [
                        "scrollY": {
                            "\(editor.scrollState.scrollY)"
                        },
                    ])
            })
            // 整页落焦占位账（单列）：上 padding 155 +
            // 下 40，内容高至少视口 − 195，热区弹性吸
            // 收余高至页底。0.9.48 起下距再加 ui.kbPad
            // （键盘落定遮挡量，内容对键盘安全区免疫
            // 后的等价补偿；无键盘时恒 0、账面不变）。
            .frame(minHeight: max(0, ui.viewH - 195),
                   alignment: .top)
            .padding(.horizontal, 16)
            .padding(.top, duoChrome.editorTopPad)
            .padding(.bottom, 40 + ui.kbPad)
            .onGeometryChange(for: CGFloat.self) {
                geo in geo.size.height
            } action: { _ in
                settleFollowCaret(
                    proxy, surface: "single",
                    scope: nil)
            }
        }
        .coordinateSpace(name: "editorScroll")
        .onGeometryChange(for: CGRect.self) { geo in
            geo.frame(in: .global)
        } action: { frame in
            ui.scrollWinByKey["single"] = frame
        }
        .scrollDismissesKeyboard(.interactively)
        .onChange(of: caretScrollSig) { _ in
            followCaret(proxy, surface: "single",
                        scope: nil)
        }
        .onChange(of: kbFollowSig) { _ in
            followCaret(proxy, surface: "single",
                        scope: nil,
                        reason: .keyboard)
        }
        }
        }
        }
        // 背景不在本树（fix_bg_bottom_edge 承载重
        // 构立、fix_bg_bottom_band_5 收官）：合成
        // 面（图 > 色 > 默认三级派生）是承载宿主
        // EditorHostingController 的 UIKit 背景
        // 层（MemoBackgroundLayerView、帧 = 承载
        // bounds、值由宿主命令式同步），本树透明
        // 叠其上。旧形态经 .background 挂本 Group
        // 与 Form B 托管根专层两代，合成面均活在
        // 托管 SwiftUI 根内、底部带区两度装机复
        // 现（量测逐值同为照片止于 825.7pt），整
        // 层下沉 UIKit 后退役，见 docs/reports/
        // fix_bg_bottom_band_5.md。
    }

    /// 滚动跟随 1pt 底标记（各滚动面一份，id
    /// 按面名区分防 scrollTo 串面）：锚对象恒为
    /// 本标记（旧形态锚 focusHotZone 弹性热区，
    /// 分数锚点落在热区内部、最新行被顶至距胶
    /// 囊约 279pt 空白，模拟器量测）。标记窗位
    /// 回写供位移锚换算。
    func caretScrollMarker(_ surface: String)
        -> some View {
        Color.clear
            .frame(height: 1)
            .id("caret-scroll-bottom-\(surface)")
            .onGeometryChange(
                for: CGFloat.self) { geo in
                geo.frame(in: .global).minY
            } action: { y in
                ui.caretMarkerWinYByKey[surface] = y
            }
    }

    /// 跟随触发源：caret=落焦/选区/打字/面板
    /// 开合（恒跟随）；keyboard=键盘升起/帧变/
    /// kbPad 落定（手动滚动后不抢回，见下守卫）。
    enum CaretFollowReason { case caret, keyboard }

    /// 滚动跟随光标单点（单列/flow 双栏/
    /// independent 双栏共用）。触发双路
    /// （fix_ios_kb_caret_visibility，2026-12-15
    /// 真机：点正文最下行键盘升起页面不上推）：
    /// 旧形态只挂 caretScrollSig，点按落焦与光
    /// 标矩形喂入都在键盘通知前落定、跟随判读
    /// 时 kbVisible 恒假直接返回，键盘升起后签
    /// 名再无变化、永不重判——被点行沉键盘后。
    /// 现键盘事实（可见/帧高/kbPad 落定）自成
    /// kbFollowSig 第二触发路，升起同拍重判。
    /// 光标行矩形现取 tv caretRect 窗位（不认
    /// 存储值：手动滚动/跟随自身滚动后存储值陈
    /// 旧，旧形态二次触发按陈旧行底重复滚动）；
    /// tv 不在位回落存储值。执行按 delta 直调
    /// UIScrollView contentOffset 并钳可滚域
    /// （替 1pt 标记分数锚：光标下方有大图/长
    /// 尾时标记窗位远在屏下、锚钳 0.95 过滚整
    /// 页把光标行顶到页眉下）；滚动面未注册时
    /// 回落标记锚旧路。余量 = 胶囊高（Duo-
    /// Chrome mdBarCapsuleH 单源）+ 间距
    /// kbCapsuleGap + 余量 caretRevealMargin，
    /// 行底恰停胶囊上方余量处；动画认键盘通知
    /// 时长与键盘同拍。手动滚动守卫：键盘在位
    /// 时用户已手动滚动且其后无新光标事件，键
    /// 盘帧变触发不抢回（落焦/打字走 caret 路
    /// 恒跟随）。
    /// 落定补推（fix_ios_kb_avoid_tail，2026-
    /// 12-16 真机大图卡+尾行上推不足）：值变触
    /// 发（kbFollowSig/caretScrollSig）在布局
    /// 落定前执行，钳制读的 UIScrollView
    /// contentSize 滞后 SwiftUI 状态一拍——键
    /// 盘升起首跟时 kbPad 底距未落定、可滚域
    /// 按旧内容高钳制，kbPad 落定触发的再跟同
    /// 样赶在新 contentSize 入账前，钳位残差
    /// （短缺量 = 首跟 clampShort，量级随键盘
    /// 高增长：真机九宫格约一行高）再无触发补
    /// 推。故内容几何落定（底距应用/图卡定高/
    /// 块增删致内容高变化）自成 settle 触发路
    /// （settleFollowCaret，布局后执行、钳制读
    /// 落定值），与值变双路同归本单点收敛：
    /// 已达标 delta=0 不动、手动守卫同界。
    func followCaret(_ proxy: ScrollViewProxy,
                     surface: String,
                     scope: Range<Int>?,
                     reason: CaretFollowReason = .caret) {
        guard let key = caretRowKey,
              let bid = editor.editingBlockId
                ?? editor.focusBlockId,
              let idx = editor.blocks.firstIndex(
                where: { $0.id == bid })
        else { return }
        if let scope, !scope.contains(idx) {
            return
        }
        if reason == .keyboard,
           ui.kbVisibleAtUserScroll,
           ui.userScrollAt > editor.caretEventAt,
           ui.userScrollAt > 0 {
            // L1 裁决单点决策行（分级口径：只记
            // 裁决、限频去重，不记流水）。
            DiagLog.shared.logOnce(
                "caret-reveal-skip-\(surface)"
                    + "-\(Int(ui.userScrollAt))",
                .info,
                "EDIT caret reveal skip surface="
                + "\(surface) reason=userScrolled")
            return
        }
        guard let win = ui.scrollWinByKey[surface],
              win.height > 0
        else { return }
        // 光标行矩形现取（tv 在位恒真值）。
        var rowTop = editor.caretWinTop
        var rowBottom = editor.caretWinBottom
        var rectReady = false
        if let tv = editor.tvForBlock(bid),
           tv.window != nil,
           let pos = tv.position(
               from: tv.beginningOfDocument,
               offset: tv.selectedRange.location
                   + tv.selectedRange.length) {
            let r = tv.convert(
                tv.caretRect(for: pos), to: nil)
            // 段帧就绪判据（场景二）：游程 tv 的
            // 目标段未布局时 caretRect 不可信
            // （回落矩形/旧段几何），认未就绪。
            let segReady: Bool
            if let rc = tv.delegate as? RunCoordinator {
                segReady = rc.segmentFrames[bid] != nil
            } else {
                segReady = true
            }
            if r.height > 0, r.minY.isFinite, segReady {
                rowTop = r.minY
                rowBottom = r.maxY
                rectReady = true
            }
        }
        if !rectReady {
            // 几何未就绪不裁决（存储矩形是旧行
            // 几何、据此推滚必错位）：有界重试等
            // 段帧/矩形就绪后重裁决，建行后 reveal
            // 必达（fix_ios_kb_avoid_tail 场景二：
            // 尾部点按建行后各触发路都赶在几何就
            // 绪前、就绪后无触发，键盘全盖新行）。
            scheduleFollowRetry(
                proxy, surface: surface,
                scope: scope, reason: reason)
            return
        }
        // 就绪清账只清在途重试；预算在裁决收敛
        // （无钳位残差）时才清零，钳位复检与就
        // 绪重试共用同一有界账池防无界循环。
        ui.followRetryWork?.cancel()
        ui.followRetryWork = nil
        guard rowBottom > rowTop else { return }
        let kbTop = ui.kbTopWinY
        let capsuleH = duoChrome.mdBarCapsuleH
        let targetBottom = kbTop
            - (capsuleH + duoChrome.kbCapsuleGap
               + duoChrome.caretRevealMargin)
        let targetTop = win.minY
            + (surface.hasPrefix("col")
               ? 8 : duoChrome.editorTopPad + 8)
        let delta: CGFloat
        if ui.kbVisible, kbTop > 0,
           rowBottom > targetBottom {
            delta = rowBottom - targetBottom
        } else if rowTop < targetTop {
            delta = rowTop - targetTop
        } else {
            ui.followRetryLeft = 0
            return
        }
        let duration = reason == .keyboard
            ? ui.kbAnimDuration : 0.2
        ui.followScrollUntil =
            CFAbsoluteTimeGetCurrent() + duration + 0.25
        if let sv = ui.scrollViewByKey[surface]?.sv,
           sv.window != nil {
            let minY = -sv.adjustedContentInset.top
            let maxY = max(minY,
                sv.contentSize.height
                    + sv.adjustedContentInset.bottom
                    - sv.bounds.height)
            let want = sv.contentOffset.y + delta
            let clamped = min(max(want, minY), maxY)
            // L1 裁决单点决策行（分级口径：触发
            // 路/光标底/键盘顶/目标/钳制裁决一行
            // 限频去重，真机复验对账面；逐帧流水
            // 不记）。
            DiagLog.shared.logOnce(
                "caret-reveal-\(surface)-\(key)"
                    + "-\(want - clamped > 0.5 ? 1 : 0)"
                    + "-\(Int(clamped / 8))",
                .info,
                "EDIT caret reveal key=\(key) "
                + "surface=\(surface) "
                + "reason=\(reason == .keyboard ? "kb" : "caret") "
                + "dir=\(delta > 0 ? "down" : "up") "
                + "caretBottom=\(Int(rowBottom)) "
                + "kbTop=\(Int(kbTop)) "
                + "target=\(Int(targetBottom)) "
                + "delta=\(Int(delta)) "
                + "targetOffset=\(Int(clamped)) "
                + "clamped=\(want - clamped > 0.5 ? 1 : 0) "
                + "clampShort=\(Int(want - clamped))")
            UIView.animate(
                withDuration: duration,
                delay: 0,
                options: [.curveEaseOut,
                          .allowUserInteraction]) {
                sv.contentOffset = CGPoint(
                    x: sv.contentOffset.x, y: clamped)
            }
            if want - clamped <= 0.5 {
                ui.followRetryLeft = 0
            } else {
                // 钳位残差复检：钳制读的 contentSize
                // 可能仍滞后布局一拍（几何落定触发
                // 与 scrollView contentSize 入账的先
                // 后不由本层保证），100ms 后重裁决收
                // 敛残差，有界（与就绪重试同账池）。
                // 用户手势滚动中不复检（不抢回）。
                scheduleClampRecheck(
                    proxy, surface: surface,
                    scope: scope, reason: reason)
            }
            return
        }
        // 回落：滚动面未注册（首帧竞态）走标记锚。
        guard let markerY =
                ui.caretMarkerWinYByKey[surface],
              markerY > 0
        else { return }
        let anchorY = min(0.95, max(0.05,
            (markerY - delta - win.minY)
                / win.height))
        DiagLog.shared.logOnce(
            "caret-reveal-marker-\(surface)-\(key)",
            .info,
            "EDIT caret reveal key=\(key) "
            + "surface=\(surface) fallback=marker "
            + "caretBottom=\(Int(rowBottom)) "
            + "kbTop=\(Int(kbTop)) "
            + "target=\(Int(targetBottom)) "
            + "delta=\(Int(delta)) "
            + "markerY=\(Int(markerY))")
        withAnimation(.easeOut(duration: duration)) {
            proxy.scrollTo(
                "caret-scroll-bottom-\(surface)",
                anchor: UnitPoint(x: 0.5, y: anchorY))
        }
    }

    /// 落定补推触发（fix_ios_kb_avoid_tail）：
    /// 内容几何落定（kbPad 底距应用/图卡定高/
    /// 块增删致内容高变化）后布局已入账、钳制
    /// 读落定 contentSize，此时重判光标行可视
    /// 收敛值变触发留下的钳位残差。键盘不在位
    /// 不触发；手动滚动守卫在 followCaret 键盘
    /// 路同界（用户滚走不抢回）。内容高变化只
    /// 由布局产生、跟随自身只改 offset 不改高，
    /// 无自激环。
    func settleFollowCaret(
        _ proxy: ScrollViewProxy,
        surface: String,
        scope: Range<Int>?) {
        guard ui.kbVisible else { return }
        followCaret(proxy, surface: surface,
                    scope: scope, reason: .keyboard)
    }

    /// reveal 几何就绪有界重试：50ms 一拍、
    /// 至多 20 拍（1s，覆盖 focus claim+段帧
    /// 布局+键盘动画窗）；就绪即由 followCaret
    /// 清账。重试只等几何、不推滚，手动守卫在
    /// 重裁决时同界生效。
    func scheduleFollowRetry(
        _ proxy: ScrollViewProxy,
        surface: String,
        scope: Range<Int>?,
        reason: CaretFollowReason) {
        // 已有在途重试不重复扣账：多触发路同拍
        // 涌入只认一拍，重试触发后由 followCaret
        // 再判就绪（未就绪再排下一拍）。
        guard ui.followRetryWork == nil else { return }
        if ui.followRetryLeft <= 0 {
            ui.followRetryLeft = 20
        }
        ui.followRetryLeft -= 1
        guard ui.followRetryLeft > 0 else { return }
        let work = DispatchWorkItem {
            ui.followRetryWork = nil
            followCaret(proxy, surface: surface,
                        scope: scope, reason: reason)
        }
        ui.followRetryWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.05, execute: work)
    }

    /// 钳位残差复检排程：与就绪重试同账池
    /// （followRetryLeft 20 拍有界），100ms 一
    /// 拍等 contentSize 入账后重裁决；复检时
    /// 用户正手势滚动则放弃（手动守卫同界，
    /// 不抢回）。
    func scheduleClampRecheck(
        _ proxy: ScrollViewProxy,
        surface: String,
        scope: Range<Int>?,
        reason: CaretFollowReason) {
        guard ui.followRetryWork == nil else { return }
        if ui.followRetryLeft <= 0 {
            ui.followRetryLeft = 20
        }
        ui.followRetryLeft -= 1
        guard ui.followRetryLeft > 0 else { return }
        let work = DispatchWorkItem {
            ui.followRetryWork = nil
            if let sv = ui.scrollViewByKey[surface]?.sv,
               sv.isDragging || sv.isTracking
                || sv.isDecelerating {
                return
            }
            followCaret(proxy, surface: surface,
                        scope: scope, reason: reason)
        }
        ui.followRetryWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.1, execute: work)
    }

    // ── 行单元装配（文本层原生化重构）──────────
    /// 块序 → 行单元（RunFormation 分型单点）：
    /// 连续入游程块合一 RunRow、列表自成列表游
    /// 程、余（codeBlock/原子/MD 段）走 BlockRow
    /// 单块行。分界处必断游程 = 按栏切片各自调
    /// 本函数（blockColumn 按 range 切片传入）。
    func rowUnits(for slice: [BlockState])
        -> [RunFormation.Unit] {
        RunFormation.units(for: slice, editor: editor)
    }

    /// 滚动跟随签名（caret 路）：焦点/编辑块 +
    /// 块数 + 总字数（同块内回车拆行字数不变、
    /// 块数变；同块续打字数变）+ 光标行窗位 +
    /// 面板开合（斜杠/原子/链接面板开合重判可
    /// 视，面板自身翻转收缩保输入行、跟随只保
    /// 光标行不沉键盘）。
    var caretScrollSig: String {
        let chars = editor.blocks.reduce(0) {
            $0 + $1.text.count
        }
        let panel = editor.slashBlockId != nil
            || editor.atomEdit != nil
            || editor.linkFormBlockId != nil
        return "\(editor.focusBlockId ?? "")|"
            + "\(editor.editingBlockId ?? "")|"
            + "\(editor.blocks.count)|\(chars)|"
            + "\(Int(editor.caretWinTop))|"
            + "\(Int(editor.caretWinBottom))|"
            + "\(panel ? 1 : 0)"
    }

    /// 键盘跟随签名（keyboard 路）：可见位 +
    /// 帧高 + kbPad 落定值。键盘升起/切输入法
    /// 帧变/底距落定任一变化重判光标行可视
    /// （fix_ios_kb_caret_visibility 根因路：
    /// 旧签名不含键盘事实，升起后永不重判）。
    var kbFollowSig: String {
        "\(ui.kbVisible ? 1 : 0)|"
            + "\(Int(ui.kbHeight))|"
            + "\(Int(ui.kbPad))"
    }

    /// 光标所在行单元键（scrollTo 锚）。
    var caretRowKey: String? {
        guard let bid = editor.editingBlockId
            ?? editor.focusBlockId else { return nil }
        for unit in rowUnits(for: editor.blocks) {
            switch unit {
            case .run(let blocks)
                where blocks.contains(where: {
                    $0.id == bid
                }):
                return unit.key
            case .listRun(let host) where host.id == bid:
                return unit.key
            case .single(let block) where block.id == bid:
                return unit.key
            default:
                continue
            }
        }
        return nil
    }

    @ViewBuilder
    func rowView(_ unit: RunFormation.Unit)
        -> some View {
        switch unit {
        case .run(let blocks):
            RunRow(editor: editor, blocks: blocks)
        case .listRun(let host):
            RunRow(editor: editor, listHost: host)
        case .single(let block):
            BlockRow(editor: editor, block: block)
        }
    }

    // ── 编辑页共享段（单列/双栏共用） ──────────────
    /// 滚动偏移回报：基线 = 当前形态下首个有效探针
    /// 值（捕获制）。守卫一：形态（单列/flow/
    /// independent）切换即作废重捕，防跨形态污染；
    /// 守卫二：单列/flow 下探针真实静止值远大于 0，
    /// 首帧的偏好默认值 0 不作数、防竞态锁错基线。
    /// 写入独立 scrollState，发布只失效页眉子树。
    func updateScrollY(_ y: CGFloat) {
        let s = editor.scrollState
        let mode = ui.wide
            ? (editor.twoPaneIndependent ? 2 : 1) : 0
        if s.baseMode != mode {
            s.baseMode = mode
            s.baseY = nil
        }
        if s.baseY == nil {
            if mode != 2 && y == 0 { return }
            s.baseY = y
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
            let userGesture = ui.scrollViewByKey
                .values.contains {
                    $0.sv?.isDragging == true
                        || $0.sv?.isTracking == true
                        || $0.sv?.isDecelerating == true
                }
            if userGesture,
               CFAbsoluteTimeGetCurrent()
                > ui.followScrollUntil {
                ui.userScrollAt =
                    CFAbsoluteTimeGetCurrent()
                ui.kbVisibleAtUserScroll = ui.kbVisible
            }
            s.scrollY = v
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
        Color.clear
            .frame(height: 1)
            .onGeometryChange(for: CGFloat.self) { geo in
                geo.frame(in: .named("editorScroll")).minY
            } action: { y in
                updateScrollY(y)
            }
    }

    /// 带区触发探针（双栏 independent 右栏专用）：
    /// 右栏无 scrollProbe 喂点（其滚动不入共享
    /// scrollY 基线账），带下内容随其滚动变、答
    /// 案须跟——本探针只送状态栏引擎重估（栏内
    /// 容全局帧纵移即滚动），不写 scrollState
    /// （fix_statusbar_band_content）。左栏与单
    /// 列/flow 已由 scrollProbe 的 updateScrollY
    /// 同点送达，不在此重复挂。
    var bandTriggerProbe: some View {
        Color.clear
            .frame(height: 1)
            .onGeometryChange(for: CGFloat.self) { geo in
                geo.frame(in: .global).minY
            } action: { _ in
                StatusBarEngine.shared.inputChanged()
            }
    }

    /// 行间 6pt 可点带：点块间空白 → 下一行行首（无下行
    /// 则在本行末块后新建空段），与行下缘点按同体。
    /// 复用 focusBelowMd（其分支已覆盖：下一块文本 →
    /// 落其行首；下一块原子/无下一块 → trailingParagraph
    /// 新建），不另立第二套落点逻辑。
    ///
    /// 无障碍：纯几何命中面、无独立语义（6pt 带不适合做
    /// VoiceOver 焦点），故 accessibilityHidden 收口；等价
    /// 功能由块本体既有面承担（BlockRow/MdPreviewView 的
    /// below 落点 + 「编辑」自定义动作），见 AX218-4。
    @ViewBuilder
    func gapHotZone(after unit: RunFormation.Unit)
        -> some View {
        Color.clear
            // 空段行本身即行间留白，其后不再叠
            // 6pt 热区（标题间双份留白根因之一）。
            .frame(height: unit.lastBlock.map({
                ($0.type == "paragraph"
                    && $0.text.isEmpty)
                    || editor.mdKind(for: $0)
                        == "heading"
            }) == true ? 0 : 6)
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
    /// 口，热区 minHeight 220 + 弹性吸收余高至页
    /// 底；点按即时落焦（原生手势无 Web 的位移门/
    /// 触摸回声问题，手势内同步兑现、等价更优）。
    /// slice = 本栏块切片；栏内无块回退全文末块。
    func focusHotZone(slice: [BlockState])
        -> some View {
        Color.clear
            .frame(minHeight: 220, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                let anchor = slice.last ?? editor.blocks.last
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

    /// 反向链接区（Web .wiki-backlinks 口径）：宽
    /// min(100%, 720)、上距 24、顶分隔线 1px + 内
    /// 距 14、标题 12/650 次级、列表 gap 2；行扁平
    /// ——min-height 44、padding 6/8、radius 10 命
    /// 中形、透明底、「↗」次级前缀、标题 link 色。
    @ViewBuilder
    var backlinksSection: some View {
        if !ui.backlinks.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Rectangle()
                    .fill(T.borderSoft)
                    .frame(height: 1)
                Text(Lang.t("editor.backlinks"))
                    .font(FontFactory.font(size: f12, weight: .bold))
                    .foregroundStyle(T.textSecondary)
                    .padding(.top, 14)
                    .padding(.bottom, 6)
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(ui.backlinks) { memo in
                        Button {
                            DiagLog.shared.log(.info,
                                "WIKI backlink -> '\(memo.title)'")
                            onOpenMemo?(memo)
                        } label: {
                            HStack(spacing: 8) {
                                Text("↗")
                                    .font(FontFactory.font(size: f14, weight: .regular))
                                    .foregroundStyle(
                                        T.textSecondary)
                                Text(memo.title.isEmpty
                                     ? Lang.t("editor.untitled") : memo.title)
                                    .font(FontFactory.font(size: f14, weight: .regular))
                                    .foregroundStyle(T.linkBlue)
                                    .lineLimit(1)
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 6)
                            .frame(minHeight: 44)
                            .contentShape(RoundedRectangle(
                                cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.top, 24)
            .frame(maxWidth: 720, alignment: .leading)
        }
    }

    /// 一栏块列（双栏渲染单元）：栏尾恒挂本栏落焦热
    /// 区（解析本栏末文本块）；反向链接只挂文档末栏
    /// （showBacklinks）。minH > 0 时栏内容撑满栏高
    /// （independent 栏内独立滚动的整页落焦账）。
    @ViewBuilder
    func blockColumn(_ range: Range<Int>,
                             minH: CGFloat = 0,
                             showBacklinks: Bool = false)
        -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(rowUnits(
                for: Array(editor.blocks[range]))
                    .enumerated()), id: \.element.key) {
                _, unit in
                // 宽屏行宽（Web 口径）：文本类块（段落/
                // 标题/引用/待办，含 MD 预览的段落底块）
                // 72ch ≈ 640 居中，媒体/卡满栏。钳宽
                // 判据收口 RunFormation.Unit.textual-
                // Clamp（游程恒文本、列表不钳）。
                rowView(unit)
                    .transition(.identity)
                    // 首块可见量测记点（与单列路同点，
                    // 量测口径统一批）。
                    .onAppear {
                        editor.noteFirstBlockVisible()
                    }
                    .frame(maxWidth: (ui.wide
                                       && unit.textualClamp)
                           ? 640 : .infinity)
                    .frame(maxWidth: .infinity,
                           alignment: .center)
                // 行间 6pt 可点带（与单列同体，见
                // contentArea 注）。
                gapHotZone(after: unit)
            }
            if showBacklinks {
                ForEach(editor.pendingImports) { job in
                    AttachImportPlaceholder(
                        job: job,
                        onCancel: {
                            editor.cancelAttachImport(job)
                        },
                        onRetry: {
                            editor.retryAttachImport(job)
                        })
                }
            }
            focusHotZone(slice: Array(editor.blocks[range]))
            if showBacklinks {
                backlinksSection
                    .padding(.top, 6)
            }
        }
        .frame(minHeight: minH, alignment: .top)
        .environment(\.wikiTap) { target in
            // MD 预览内 wiki 点按跳篇（与反向链接同通道）。
            // 跳转留痕（G12）：命中记行、未命中走 once
            // 防反复点按刷屏。
            if let m = editor.library.memo(
                forWikiTarget: target) {
                DiagLog.shared.log(.info,
                    "WIKI nav '\(target)' "
                    + "from \(editor.item.id) -> \(m.id)")
                onOpenMemo?(m)
            } else {
                DiagLog.shared.logOnce(
                    "wiki-miss:\(target)", .info,
                    "WIKI nav '\(target)' miss")
            }
        }
    }

    /// 宽屏判定同步（Web 媒体查询口径）：进入宽屏且为
    /// 独立模式时触发一次性落锚。
    func syncWide(_ size: CGSize) {
        ui.viewW = size.width
        ui.viewH = size.height
        let w = (size.width >= 768 && size.height >= 600)
            || size.width >= 1100
        editor.columnsActive = w
        Marks.spreadWidth = w ? size.width : 0
        if w != ui.wide {
            ui.wide = w
            if w { editor.captureAnchorIfNeeded() }
        }
    }

    /// 双栏呈现（Web 口径）：恒两物理栏；flow 整页滚动
    /// + 规范分界，independent 锚分界 + 栏内独立滚动
    /// （栏高 = 视口余高，不照抄 Web 的 187px 页头数）。
    @ViewBuilder
    var wideColumns: some View {
        let b = min(editor.columnBoundaryIndex,
                    editor.blocks.count)
        let n = editor.blocks.count
        // 栏距（Web editor.css 口径）：clamp(28, 3.2vw,
        // 52)，两模式同值。分隔线色走 --border-color
        // 档。线位分模式：flow 居中（两侧各 (gap-1)/2）；
        // independent 按 Web 栏内距（editor.css:
        // 1006-1011）——左栏 padding-right 16 + 左栏
        // 右缘 1px 线 + 栏间 gap + 右栏 padding-left
        // 16，内容净距 = gap + 32、线贴左栏右缘。
        let gap = min(52, max(28, ui.viewW * 0.032))
        let half = (gap - 1) / 2
        if editor.twoPaneIndependent {
            // 整页落焦占位账（independent）：外层上
            // padding 155 + 下 8 → 栏滚动视口高 =
            // viewH − 163；栏内容再扣自身底 padding
            // 24 → 栏 VStack minHeight = viewH − 187，
            // 两栏热区各自吸收本栏余高。
            let colMinH = max(0, ui.viewH - 187)
            HStack(alignment: .top, spacing: 0) {
                ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        scrollProbe
                        // 左栏外层多探针 1 + 间距 6，
                        // minH 相应扣 7 保账平。
                        blockColumn(0..<b,
                                    minH: max(0, colMinH - 7),
                                    showBacklinks: b >= n)
                        caretScrollMarker("col0")
                    }
                    .padding(.trailing, 16)
                    .padding(.bottom, 24 + ui.kbPad)
                    .onGeometryChange(for: CGFloat.self) {
                        geo in geo.size.height
                    } action: { _ in
                        settleFollowCaret(
                            proxy, surface: "col0",
                            scope: 0..<b)
                    }
                    .background(EditorScrollSurfaceProbe(
                        surface: "col0", ui: ui))
                }
                .coordinateSpace(name: "editorScroll")
                .onGeometryChange(for: CGRect.self) {
                    geo in
                    geo.frame(in: .global)
                } action: { frame in
                    ui.scrollWinByKey["col0"] = frame
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: caretScrollSig) { _ in
                    followCaret(proxy, surface: "col0",
                                scope: 0..<b)
                }
                .onChange(of: kbFollowSig) { _ in
                    followCaret(proxy, surface: "col0",
                                scope: 0..<b,
                                reason: .keyboard)
                }
                }
                // 拖拽期放行裁剪（P-08 跨栏）：被
                // 拖行横移越栏时不被本栏滚动视口
                // 裁掉；静止期口径不变。
                .scrollClipDisabled(
                    editor.draggingId != nil)
                .frame(maxHeight: .infinity)
                Rectangle()
                    .fill(T.borderSoft)
                    .frame(width: 1)
                ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading,
                           spacing: 0) {
                        blockColumn(b..<n,
                                    minH: colMinH,
                                    showBacklinks: b < n)
                        caretScrollMarker("col1")
                    }
                        .padding(.leading, gap + 15)
                        .padding(.bottom, 24 + ui.kbPad)
                        .onGeometryChange(
                            for: CGFloat.self) {
                            geo in geo.size.height
                        } action: { _ in
                            settleFollowCaret(
                                proxy, surface: "col1",
                                scope: b..<n)
                        }
                        .background(bandTriggerProbe)
                        .background(EditorScrollSurfaceProbe(
                            surface: "col1", ui: ui))
                }
                .onGeometryChange(for: CGRect.self) {
                    geo in
                    geo.frame(in: .global)
                } action: { frame in
                    ui.scrollWinByKey["col1"] = frame
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: caretScrollSig) { _ in
                    followCaret(proxy, surface: "col1",
                                scope: b..<n)
                }
                .onChange(of: kbFollowSig) { _ in
                    followCaret(proxy, surface: "col1",
                                scope: b..<n,
                                reason: .keyboard)
                }
                }
                .scrollClipDisabled(
                    editor.draggingId != nil)
                .frame(maxHeight: .infinity)
            }
            .frame(maxHeight: .infinity)
            .padding(.horizontal, 16)
            .padding(.top, duoChrome.editorTopPad)
            .padding(.bottom, 8)
            .frame(maxWidth: 1440)
        } else {
            ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    scrollProbe
                    HStack(alignment: .top, spacing: 0) {
                        blockColumn(0..<b)
                            .frame(maxWidth: .infinity,
                                   alignment: .leading)
                        Rectangle()
                            .fill(T.borderSoft)
                            .frame(width: 1)
                            .padding(.horizontal, half)
                        blockColumn(b..<n)
                            .frame(maxWidth: .infinity,
                                   alignment: .leading)
                    }
                    // 栏下共享热区按栏几何分两半（与上
                    // 方栏列同构：等宽 + 1px 分隔 + half
                    // 横距），左右各解本栏末文本块；栏内
                    // 热区另覆盖高栏旁侧的矮栏空白。
                    HStack(alignment: .top, spacing: 0) {
                        focusHotZone(
                            slice: Array(editor.blocks[0..<b]))
                            .frame(maxWidth: .infinity)
                        Rectangle()
                            .fill(T.borderSoft)
                            .frame(width: 1)
                            .padding(.horizontal, half)
                        focusHotZone(
                            slice: Array(editor.blocks[b..<n]))
                            .frame(maxWidth: .infinity)
                    }
                    backlinksSection
                    caretScrollMarker("flow")
                }
                // 整页落焦占位账（flow）：上 padding
                // 155 + 下 24 → 内容高至少 viewH − 179。
                // 下距同单列加 ui.kbPad（0.9.48）。
                .frame(minHeight: max(0, ui.viewH - 179),
                       alignment: .top)
                .padding(.horizontal, 16)
                .padding(.top, duoChrome.editorTopPad)
                .padding(.bottom, 24 + ui.kbPad)
                .onGeometryChange(for: CGFloat.self) {
                    geo in geo.size.height
                } action: { _ in
                    settleFollowCaret(
                        proxy, surface: "flow",
                        scope: nil)
                }
                .background(EditorScrollSurfaceProbe(
                    surface: "flow", ui: ui))
                .frame(maxWidth: 1440)
            }
            .coordinateSpace(name: "editorScroll")
            .onGeometryChange(for: CGRect.self) {
                geo in
                geo.frame(in: .global)
            } action: { frame in
                ui.scrollWinByKey["flow"] = frame
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: caretScrollSig) { _ in
                followCaret(proxy, surface: "flow",
                            scope: nil)
            }
            .onChange(of: kbFollowSig) { _ in
                followCaret(proxy, surface: "flow",
                            scope: nil,
                            reason: .keyboard)
            }
            }
        }
    }

    /// 双栏开关行（Web 菜单首行口径）：仅宽屏呈现。
    var twoPaneRow: some View {
        HStack(spacing: 11) {
            Image(systemName: Icons.rectangleSplit2x1)
                // 字形封顶（impl_dt_layout_resilience）：
                // 同 menuItem 口径，封顶至槽宽 24。
                .font(FontFactory.font(size: min(f17, 24), weight: .regular))
                .foregroundStyle(T.accent)
                .frame(width: 24, height: 24)
            VStack(alignment: .leading, spacing: 1) {
                Text(Lang.t("menu.twopane"))
                    .font(FontFactory.font(size: f14, weight: .bold))
                    .foregroundStyle(T.textMain)
                Text(Lang.t("menu.twopane_sub"))
                    .font(FontFactory.font(size: f11, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
            Spacer()
            Toggle("", isOn: Binding(
                get: { editor.twoPaneIndependent },
                set: { _ in editor.toggleTwoPane() }))
                .labelsHidden()
                .tint(T.accent)
                // P-06：空标题 Toggle 补无障碍标签。
                .accessibilityLabel(Lang.t("menu.twopane"))
        }
        .padding(.horizontal, 10)
        // 双栏行自有度量（Web editor.css:896-935）：
        // min-height 56 / 标题 14，与普通菜单项的
        // 50/15 是两套——此前随 menuItem 取值偏小
        // （线 2 #22/#23）。
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }
}


/// 滚动面认领探针（fix_ios_kb_caret_visibi-
/// lity）：挂滚动内容背景，沿 superview 链认
/// 领宿主 UIScrollView（排除 UITextView）弱注
/// 册进 EditorUI，供 followCaret 按 delta 直
/// 调 contentOffset。layoutSubviews/didMove-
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
                    if ui.scrollViewByKey[surface]?.sv
                        !== sv {
                        let box = EditorView.EditorUI
                            .WeakScrollBox()
                        box.sv = sv
                        ui.scrollViewByKey[surface] = box
                    }
                    return
                }
                cur = c.superview
            }
        }
        v.onClaim?()
    }
}

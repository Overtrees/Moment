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

    /// 滚动跟随光标单点（单列/flow 双栏/
    /// independent 双栏共用，体检线3 A3②：旧
    /// 形态只挂单列，宽屏编辑下行沉键盘后不
    /// 滚）。scope = 本滚动面承载的块序区间
    /// （independent 栏），光标不在本栏不滚；
    /// nil = 整页单面。触发签名含 caretWin-
    /// Bottom，纯选区移动经选区回调刷新该量
    /// 后同路触发（A3①）。
    /// 视口对键盘免疫、满高：anchor nil 按满高
    /// 判可见会误判被键盘遮挡行为可见（模拟器
    /// 复验仍不滚）。仅当光标行底越过胶囊顶上
    /// 方余量才滚：余量 = 胶囊高（DuoChrome
    /// mdBarCapsuleH 单源随大屏档缩放，A3③
    /// 禁写死 32）+ 间距 1 + 余量 8。滚动量 =
    /// 行底超出量，锚位以 1pt 底标记现窗位减
    /// 超出量换算——行底恰停胶囊上方 8pt（备
    /// 忘录式贴近），不整页跳锚。
    func followCaret(_ proxy: ScrollViewProxy,
                     surface: String,
                     scope: Range<Int>?) {
        // 双向跟随（光标手感线）：旧只判行底越
        // 胶囊线向下滚，光标上移出顶/钻页眉下
        // 永不跟随。有符号 delta：底越线正滚、
        // 顶越顶界负滚，顶界=滚动框顶+页眉占
        // 位 155（单列/flow 内容上 padding 同
        // 值；双栏框已在页眉下、win.minY 更低
        // 时取框顶+8 由 max 收口近似）。
        guard let key = caretRowKey,
              let bid = editor.editingBlockId
                ?? editor.focusBlockId,
              let idx = editor.blocks.firstIndex(
                where: { $0.id == bid }),
              editor.caretWinBottom
                > editor.caretWinTop
        else { return }
        if let scope, !scope.contains(idx) {
            return
        }
        guard let win = ui.scrollWinByKey[surface],
              win.height > 0,
              let markerY =
                ui.caretMarkerWinYByKey[surface],
              markerY > 0
        else { return }
        let kbTop = ui.kbTopWinY
        let capsuleH = duoChrome.mdBarCapsuleH
        let targetBottom = kbTop
            - (capsuleH + 1 + 8)
        let targetTop = win.minY
            + (surface.hasPrefix("col")
               ? 8 : duoChrome.editorTopPad + 8)
        let delta: CGFloat
        if ui.kbVisible, kbTop > 0,
           editor.caretWinBottom > targetBottom {
            delta = editor.caretWinBottom
                - targetBottom
        } else if false, editor.caretWinTop < targetTop {
            delta = editor.caretWinTop - targetTop
        } else { return }
        let anchorY = min(0.95, max(0.05,
            (markerY - delta - win.minY)
                / win.height))
        DiagLog.shared.log(.trace,
            "EDIT caret scroll key=\(key) "
            + "surface=\(surface) "
            + "dir=\(delta > 0 ? "down" : "up") "
            + "rowTop=\(Int(editor.caretWinTop)) "
            + "rowBottom=\(Int(editor.caretWinBottom)) "
            + "targetTop=\(Int(targetTop)) "
            + "target=\(Int(targetBottom)) "
            + "delta=\(Int(delta)) "
            + "markerY=\(Int(markerY))")
        withAnimation(.easeOut(duration: 0.2)) {
            proxy.scrollTo(
                "caret-scroll-bottom-\(surface)",
                anchor: UnitPoint(x: 0.5, y: anchorY))
        }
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

    /// 滚动跟随签名：焦点/编辑块 + 块数 + 总
    /// 字数（同块内回车拆行字数不变、块数变；
    /// 同块续打字数变）。
    var caretScrollSig: String {
        let chars = editor.blocks.reduce(0) {
            $0 + $1.text.count
        }
        return "\(editor.focusBlockId ?? "")|"
            + "\(editor.editingBlockId ?? "")|"
            + "\(editor.blocks.count)|\(chars)|"
            + "\(Int(editor.caretWinTop))|"
            + "\(Int(editor.caretWinBottom))"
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
                        .background(bandTriggerProbe)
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

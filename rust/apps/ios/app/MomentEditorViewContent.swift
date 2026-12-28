// 编辑器视图正文族（上帝文件拆分第二轮二次拆分自
// MomentEditorView.swift 迁出，纯搬移零行为变更）。
// EditorView 的正文区/滚动探针/双栏整段迁出
// （extension EditorView）。
import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

extension EditorView {
    /// 横屏输入态谓词单点（2026-12-28 真机
    /// 双栏打字几乎不可用；线E F3 统一）：
    /// 手机横屏∧输入带焦点单谓词（正文/卡/
    /// 面板子编辑入、标题不入，模型单派生
    /// EditorModel.inputBandActive，标题焦
    /// 点认 EditorUI 单源）。页眉坞隐藏、内
    /// 容顶回收、分隔线内收、mdBar 同认，
    /// 动画同拍 0.25；几何令牌在
    /// DuoChrome.editorTopPad(inputBand:)。
    var inputBandActive: Bool {
        duoChrome.editorDockLandscapeCompact
            && editor.inputBandActive(
                kbVisible: ui.kbVisible,
                titleFocused:
                    ui.titleControl.focused)
    }
    var editorTopPadNow: CGFloat {
        duoChrome.editorTopPad(
            inputBand: inputBandActive)
    }
    /// 静息顶距（线E F4）：滚动锚恒认静息
    /// 口径，不认当刻输入带回收值——横屏输
    /// 入态 14 存、竖屏 159 恢复的口径漂移
    /// 整替，锚点恒落静息顶线。
    var editorRestingTopPad: CGFloat {
        duoChrome.editorTopPad
    }

    /// 正文区（单列/双栏分流；从 body 拆出以免
    /// 编译器类型检查超时）。
    @ViewBuilder
    var contentArea: some View {
        Group {
        if ui.wide {
            wideColumns
                .transition(.identity)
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
                        .background(
                            ui.findTargetKey == unit.key
                            ? T.accent.opacity(0.18)
                            : Color.clear)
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
                focusHotZone(
                    range: 0..<editor.blocks.count)
                backlinksSection
                    .padding(.top, 6)
            }
            // 自检驱动注册（U4a）：滚动面锚点挂单
            // 列内容——宿主视图沿 superview 链即达
            // 编辑器 UIScrollView，驱动据此程序化
            // 滚动（EDT-06 紧凑坞变体）；scrollY
            // 读滚动状态对象（探针派生单源）。
            .onChange(of: ui.findTargetKey) { key in
                if let key,
                   let unitKey = findUnitKey(key) {
                    withAnimation {
                        proxy.scrollTo(unitKey,
                                       anchor: .center)
                    }
                }
            }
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
            // 整页落焦占位账（单列）：内容高至少
            // 视口 − 顶距 − 底距 + 4（旧账上 155
            // + 下 40 → 视口 − 195 同式派生；手机
            // 横屏呼吸档顶 90/底 32），热区弹性吸
            // 收余高至页底。0.9.48 起下距再加 ui.kbPad
            // （键盘落定遮挡量，内容对键盘安全区免疫
            // 后的等价补偿；无键盘时恒 0、账面不变）。
            .frame(minHeight: max(0, ui.viewH
                - editorTopPadNow
                - duoChrome.editorBottomPad(dual: false)
                + 4),
                   alignment: .top)
            .padding(.leading, duoChrome.editorContentLeadingPad)
            .padding(.trailing,
                     duoChrome.editorContentTrailingPad)
            .padding(.top, editorTopPadNow)
            .padding(.bottom,
                duoChrome.editorKbBottomPad(dual: false,
                kbPad: ui.kbPad))
            // 块顶表单系（线E F4）：内容根坐标
            // 空间，行 frameMin* 恒内容坐标，
            // 与游程 convert-to-sv 同系，滚动
            // 恢复表不再靠 runIds 分系换算。
            .coordinateSpace(name: "editorContent")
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
        .editorIndicatorMargin(duoChrome)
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
        .transition(.identity)
        }
        }
        // 双栏↔单列切换：分支恒 identity 不
        // 交叉淡入（旋转半黑过渡根治，见
        // EditorUI.wideSwitchAnimated）；布局/
        // 顶距只在同尺寸手动开/关时动画插值，
        // 旋转翻转认系统旋转过渡同拍落定。
        .animation(ui.wideSwitchAnimated
            ? .easeInOut(duration: 0.3) : nil,
                   value: ui.wide)
        // 输入带同拍（线E F3）：内容顶回收与
        // 坞让位/mdBar 同认 inputBandActive、
        // 同 0.25 缓动，不再顶距跳变坞淡出。
        .animation(.easeInOut(duration: 0.25),
                   value: inputBandActive)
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
    /// 块数变；同块续打字数变）+ 光标事件戳 +
    /// 面板开合。219 去窗位项：caretWinTop/
    /// Bottom 过渡值入签名自激触发（重置拍窗
    /// 位跳变即触发 caret 路按过渡量测上拉）；
    /// 消费方评估——打字由字数/块数覆盖、落
    /// 焦由焦点块覆盖，唯同块纯选区移动（点
    /// 他行/方向键）三者皆不覆盖，故以选区事
    /// 件戳（noteCaretRect 真变化盖戳、非窗
    /// 位值）承接该触发面，滚动自身不盖戳。
    var caretScrollSig: String {
        // O(1)（234 补移植）：旧形每 body 轮全
        // 文 reduce 字数；同块续打跟随触发由
        // caretEventAt 承接，拆/合块由块数承接。
        let panel = editor.panelSessionActive
        return "\(editor.focusBlockId ?? "")|"
            + "\(editor.editingBlockId ?? "")|"
            + "\(editor.blocks.count)|"
            + "\(Int(editor.caretEventAt * 10000))|"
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
        // 全选单一真源=系统选区样式（用户
        // 2026-12-22 定性）：虚拟覆盖轨退役，
        // 各宿主原生全选绘制、手柄可拖。
        Group {
            switch unit {
            case .run(let blocks):
                RunRow(editor: editor, blocks: blocks)
            case .listRun(let host):
                RunRow(editor: editor, listHost: host)
            case .single(let block):
                BlockRow(editor: editor, block: block)
            }
        }
    }

    // ── 编辑页共享段（单列/双栏共用） ──────────────
    /// 滚动偏移回报：基线 = 当前形态下首个有效探针
    /// 值（捕获制）。守卫一：形态（单列/flow/
    /// independent）切换即作废重捕，防跨形态污染；
    /// 守卫二：单列/flow 下探针真实静止值远大于 0，
    /// 首帧的偏好默认值 0 不作数、防竞态锁错基线。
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
                ScrollFrameMeter.shared.noteActivity(
                    source: "editor-scroll") {
                    [weak editor] in
                    guard let editor else { return "" }
                    let chars = editor.blocks.reduce(0) {
                        $0 + EditorModel.plainText(
                            of: $1).count
                    }
                    return "chars=\(chars) "
                        + "blocks=\(editor.blocks.count)"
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
            noteUserScrollGesture(
                surface: mode == 1 ? "flow" : "single")
            s.scrollY = v
            // 滚动帧量测起臂（fix_editor_
            // scrollperf，L1 编辑面判别）：与状态
            // 栏重估同点喂，sbEval/sbSample 桶现
            // 成接线，汇总行 info 导出可见；
            // chars/blocks 收口取一次、逐帧零算。
            ScrollFrameMeter.shared.noteActivity(
                source: "editor-scroll") { [weak editor] in
                guard let editor else { return "" }
                let chars = editor.blocks.reduce(0) {
                    $0 + EditorModel.plainText(of: $1).count
                }
                return "chars=\(chars) "
                    + "blocks=\(editor.blocks.count)"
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
    func scrollProbe(column: Int?) -> some View {
        Color.clear
            .frame(height: 1)
            .onGeometryChange(for: CGFloat.self) { geo in
                geo.frame(in: .named("editorScroll")).minY
            } action: { y in
                updateScrollY(y, column: column)
            }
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
        if userGesture,
           CFAbsoluteTimeGetCurrent()
            > (ui.followScrollUntilByKey[surface]
                ?? 0) {
            ui.userScrollAtByKey[surface] =
                CFAbsoluteTimeGetCurrent()
            ui.kbVisibleAtUserScrollByKey[surface]
                = ui.kbVisible
            if editor.panelSessionActive {
                editor.refreshPanelAnchorAfterResize()
            }
        }
    }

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
    func focusHotZone(range: Range<Int>)
        -> some View {
        Color.clear
            .frame(minHeight: 220, maxHeight: .infinity)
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
                             showBacklinks: Bool = false,
                             alignLeading: Bool = false)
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
                    // independent 窄栏 fit-content 左对齐填栏（居中错位裁左缘，2026-12-28 真机）；代码两模式统一左锚（codeLeftAnchored）；余 flow 居中不变。两帧同认左锚，内帧居中不再推离收宽面。
                    .frame(maxWidth: (ui.wide
                                       && unit.textualClamp)
                           ? 640 : .infinity,
                           alignment: (alignLeading
                               || unit.codeLeftAnchored)
                               ? .leading : .center)
                    .frame(maxWidth: .infinity,
                           alignment: (alignLeading
                               || unit.codeLeftAnchored)
                               ? .leading : .center)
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
            focusHotZone(range: range)
            if showBacklinks {
                backlinksSection
                    .padding(.top, 6)
            }
        }
        .frame(minHeight: minH, alignment: .top)
        // 媒体限高注入（谓词 DuoChrome 单点，
        // 两栏同注、顶对齐/页眉令牌不动）。
        .environment(\.dualNarrowMediaCap,
            duoChrome.dualNarrowMediaCap(
                columnsActive: editor.columnsActive))
        .environment(\.wikiTap) { target in
            // MD 预览内 wiki 点按跳篇（与反向链接同通道）。
            // 跳转留痕（G12）：命中记行、未命中走 once
            // 防反复点按刷屏。
            if let m = editor.library.memo(
                forWikiTarget: target) {
                DiagLog.shared.log(.info,
                    "WIKI nav '\(target)' "
                    + "from \(editor.item.id) -> \(m.id) src=editor-nav")
                onOpenMemo?(m)
            } else {
                DiagLog.shared.logOnce(
                    "wiki-miss:\(target)", .info,
                    "WIKI nav '\(target)' miss src=editor-nav")
            }
        }
    }

    /// 宽屏判定同步（Web 媒体查询口径）：进入宽屏且为
    /// 独立模式时触发一次性落锚。
    func syncWide(_ size: CGSize) {
        let oldW = ui.viewW
        let oldH = ui.viewH
        ui.viewW = size.width
        ui.viewH = size.height
        let baseWide = (size.width >= 768
                && size.height >= 600)
            || size.width >= 1100
        // 手机横屏/Duo 展开竖：开关默认关时
        // 单列，手动开才入双栏（2026-12-27
        // 裁定）；通用宽屏 flow 双栏不变。
        let w = baseWide
            || (duoChrome.twoPaneVisibleNow(size)
                && editor.twoPaneIndependent)
        editor.columnsActive = w
        Marks.spreadWidth = w ? size.width : 0
        // 旋转/形态切换滚动锚会话内迁移
        // （2026-12-28 页眉等价根治）：单列/双
        // 栏不同 ScrollView 身份，旧形切换滚动
        // 归零、页眉紧凑归假。切换前按旧形态
        // capture 锚、切换后按新形态映射
        // restore（跨面映射认 restoreSurface），
        // 页眉量由恢复 offset 种子派生不归零。
        // 首同步（oldW=0）是进入不是迁移，不捕。
        if w != ui.wide {
            let anchors = oldW > 0
                ? captureScrollAnchor() : []
            // 动画只认同尺寸手动开/关双栏（页
            // 眉坞形态/顶距同拍插值不裁切）；尺
            // 寸变化驱动的翻转（旋转/折叠展开）
            // 不入动画事务——系统旋转过渡之外再
            // 叠 0.3s 淡入即半黑过渡、布局迟落
            // （2026-12-28 真机）。首同步不动画。
            let resized = oldW > 0
                && (abs(size.width - oldW) > 1
                    || abs(size.height - oldH) > 1)
            ui.wideSwitchAnimated = oldW > 0
                && !resized
            DiagLog.shared.log(.info,
                "EDIT wide flip wide=\(w ? 1 : 0) "
                + "resized=\(resized ? 1 : 0) "
                + "animated="
                + "\(ui.wideSwitchAnimated ? 1 : 0) "
                + "src=editor-wide")
            if ui.wideSwitchAnimated {
                withAnimation(
                    .easeInOut(duration: 0.3)) {
                    ui.wide = w
                }
            } else {
                ui.wide = w
            }
            if w { editor.captureAnchorIfNeeded() }
            if !anchors.isEmpty {
                attemptScrollRestore(anchors, left: 30)
            }
        }
        // 尺寸真变（旋转含宽屏→宽屏）：斜杠/
        // 原子面板锚为窗口系旧值，布局落定后
        // 重算不陈旧。
        if oldW > 0,
           abs(size.width - oldW) > 1
            || abs(size.height - oldH) > 1 {
            editor.refreshPanelAnchorAfterResize()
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
        // 档。两模式线位同居中（两侧各 (gap-1)/2、
        // 栏等宽）；independent 旧左 16/右 gap+15
        // 单侧堆叠致右栏净宽少约 27、线偏中线，
        // 2026-12-28 与 flow 对称化。
        let gap = duoChrome.editorColumnGap(
            viewW: ui.viewW)
        let half = (gap - 1) / 2
        if editor.twoPaneIndependent {
            // 整页落焦占位账（independent，2026-
            // 12-28 横屏实心栏根治）：顶/底距在栏
            // 内滚动内容上（同单列/flow），栏视口
            // 满高、内容滚到玻璃页眉下透出不截
            // 断；旧形顶距在视口外，视口自 159 起
            // 裁切、上方整幅实心栏，底距外置同理
            // 偶发底实心栏。栏内容 minHeight =
            // viewH − 顶距 − 底距（横屏呼吸档
            // 90/32），热区吸收余高。
            let colMinH = max(0, ui.viewH
                - editorTopPadNow
                - duoChrome.editorBottomPad(dual: true))
            HStack(alignment: .top, spacing: 0) {
                ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        scrollProbe(column: 0)
                        // 左栏外层多探针 1 + 间距 6，
                        // minH 相应扣 7 保账平。
                        blockColumn(0..<b,
                                    minH: max(0, colMinH - 7),
                                    showBacklinks: b >= n,
                                    alignLeading: true)
                        caretScrollMarker("col0")
                    }
                    .padding(.trailing, half)
                    .padding(.top,
                             editorTopPadNow)
                    .padding(.bottom,
                        duoChrome.editorKbBottomPad(dual: true,
                        kbPad: ui.kbPad))
                    .coordinateSpace(
                        name: "editorContent")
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
                // 双栏指示条隐藏（栏界只认中分隔线，见 DuoRail 令牌注）；滚动独立不变。
                .scrollIndicators(.hidden, axes: .vertical)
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
                // 两栏显式等宽（旧形靠内容协商分
                // 宽、分隔线偏离中线）；分隔线锁
                // 内容区中线，栏内距两侧各 half
                // 对称（废左 16/右 gap+15 单侧堆）。
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                // 分隔线持平档：手机横屏线顶 =
                // 内容顶与首行持平、线底距屏
                // 32，只在正文区（旧全高顶到屏
                // 缘穿页眉区退役）；余形态内收
                // 恒 0 全高不变。
                Rectangle().fill(T.borderSoft)
                    .frame(width: 1)
                    .padding(.top,
                             duoChrome.dividerTopInset(inputBand: inputBandActive))
                    .padding(.bottom,
                             duoChrome.dividerBottomInset)
                ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading,
                           spacing: 6) {
                        scrollProbe(column: 1)
                        // 右栏同左栏探针账：多探针
                        // 1 + 间距 6，minH 扣 7 保平，
                        // 两栏首块顶对齐不变。
                        blockColumn(b..<n,
                                    minH: max(0, colMinH - 7),
                                    showBacklinks: b < n,
                                    alignLeading: true)
                        caretScrollMarker("col1")
                    }
                        .padding(.leading, half)
                        .padding(.top,
                                 editorTopPadNow)
                        .padding(.bottom,
                            duoChrome.editorKbBottomPad(dual: true,
                            kbPad: ui.kbPad))
                        .coordinateSpace(
                            name: "editorContent")
                        .onGeometryChange(
                            for: CGFloat.self) {
                            geo in geo.size.height
                        } action: { _ in
                            settleFollowCaret(
                                proxy, surface: "col1",
                                scope: b..<n)
                        }
                        .background(EditorScrollSurfaceProbe(
                            surface: "col1", ui: ui))
                }
                // 右栏同挂 editorScroll 坐标系
                // （266）；行 frameMinY 认
                // editorContent 内容系（线E F4
                // 单系），与左栏/单列同口径。
                .coordinateSpace(name: "editorScroll")
                .onGeometryChange(for: CGRect.self) {
                    geo in
                    geo.frame(in: .global)
                } action: { frame in
                    ui.scrollWinByKey["col1"] = frame
                }
                .scrollIndicators(.hidden, axes: .vertical)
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
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(maxHeight: .infinity)
            // 横向边距在视口外不截断纵滚；顶/底距已移栏内，视口满高无实心栏。
            // 左右内距认令牌对称式（852 横屏各 11、缘距屏 70）。
            .padding(.leading, duoChrome.editorContentLeadingPad)
            .padding(.trailing,
                     duoChrome.editorContentTrailingPad)
            .frame(maxWidth: 1440)
        } else {
            ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    scrollProbe
                    // flow 落焦热区只留栏内一处
                    // （线E F5）：blockColumn 栏尾
                    // 热区已覆盖本栏空白，旧栏下共
                    // 享双半热区双份 minHeight 220
                    // 整删；栏间只留 gap 占位，分隔
                    // 线改浮层认内收令牌（下）。
                    HStack(alignment: .top, spacing: 0) {
                        blockColumn(0..<b)
                            .frame(maxWidth: .infinity,
                                   alignment: .leading)
                        Spacer(minLength: 0)
                            .frame(width: gap)
                        blockColumn(b..<n)
                            .frame(maxWidth: .infinity,
                                   alignment: .leading)
                    }
                    backlinksSection
                    caretScrollMarker("flow")
                }
                // 整页落焦占位账（flow）：内容高至
                // 少 viewH − 顶距 − 底距 + 4（旧账
                // 上 155 + 下 24 → viewH − 179 同式
                // 派生）。下距同单列加 ui.kbPad
                // （0.9.48）。
                .frame(minHeight: max(0, ui.viewH
                    - editorTopPadNow
                    - duoChrome.editorBottomPad(dual: true)
                    + 4),
                       alignment: .top)
                .padding(.leading, duoChrome.editorContentLeadingPad)
                .padding(.trailing,
                         duoChrome.editorContentTrailingPad)
                .padding(.top, editorTopPadNow)
                .padding(.bottom,
                    duoChrome.editorKbBottomPad(dual: true,
                    kbPad: ui.kbPad))
                .coordinateSpace(name: "editorContent")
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
            // flow 分隔线浮层（线E F5）：与
            // independent 同认 dividerTop/Bottom
            // Inset 内收令牌、只在正文区，旧内容
            // 内全高线穿页眉/热区整替；横位认内
            // 容中线（左右内距差折算）。
            .overlay {
                Rectangle().fill(T.borderSoft)
                    .frame(width: 1)
                    .padding(.top,
                        duoChrome.dividerTopInset(
                            inputBand: inputBandActive))
                    .padding(.bottom,
                        duoChrome.dividerBottomInset)
                    .offset(x: (duoChrome
                        .editorContentLeadingPad
                        - duoChrome
                        .editorContentTrailingPad) / 2)
                    .allowsHitTesting(false)
            }
            .coordinateSpace(name: "editorScroll")
            .onGeometryChange(for: CGRect.self) {
                geo in
                geo.frame(in: .global)
            } action: { frame in
                ui.scrollWinByKey["flow"] = frame
            }
            .scrollDismissesKeyboard(.interactively)
            .editorIndicatorMargin(duoChrome)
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
                .foregroundStyle(T.panelIcon)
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
                .tint(T.switchOn)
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
                        // 滚动面换代：旧面跟随目标
                        // 与观测账作废、不跨面恢复。
                        ui.followTargetOffsetByKey[
                            surface] = nil
                        ui.followObservedOffsetByKey[
                            surface] = nil
                        ui.observeScrollOffset(surface, sv)
                    }
                    // layout 拍 offset 重置守卫
                    // （219 单真源）：语义位置在
                    // 本拍重置 offset 时同拍恢复
                    // 跟随目标、不待呈现后上拉。
                    ui.restoreFollowOffsetIfReset(
                        surface, via: "layout")
                    return
                }
                cur = c.superview
            }
        }
        v.onClaim?()
    }
}

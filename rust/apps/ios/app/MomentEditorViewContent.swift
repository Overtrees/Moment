// 编辑器视图正文族（上帝文件拆分第二轮二次拆分自
// MomentEditorView.swift 迁出，纯搬移零行为变更）。
// EditorView 的正文区/滚动探针/双栏整段迁出
// （extension EditorView）。
import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

extension EditorView {
    /// 行栈容器单点（294 窗口化整关臂）：
    /// 默认 LazyVStack 窗口化现行；整关
    /// 开回 VStack 全常驻，内容/间距/
    /// 对齐逐字同形、只换容器物化语义。
    @ViewBuilder
    func rowStack<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {
        if scrollLazyOff {
            VStack(alignment: .leading,
                   spacing: 0) { content() }.protoTargetLayout(scrollPositionProto)
        } else {
            LazyVStack(alignment: .leading,
                       spacing: 0) { content() }.protoTargetLayout(scrollPositionProto)
        }
    }
    /// 输入带谓词单点（286 整替后只供胶囊呈现分流：正文焦点才呈胶囊、
    /// 标题不入；顶距回收/坞隐藏几何消费整删）。
    var inputBandActive: Bool {
        duoChrome.editorDockLandscapeCompact
            && editor.inputBandActive(
                kbVisible: ui.kbVisible,
                titleFocused:
                    ui.titleControl.focused)
    }
    // 286 整替：顶距恒静息口径，横屏输入态
    // 回收 76pt 动画整删（遮挡账认系统键盘
    // 安全区 + 胶囊 inset，不再回收顶距扩带）。
    var editorTopPadNow: CGFloat {
        duoChrome.editorTopPad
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
        if singleHostEditorFormEligible { singleHostEditorForm } else if ui.wide {
            wideColumns
                .transition(.identity)
        } else if singleHostEligible {
            // 波0 单宿主判别原型（默认关）：
            // 资格三重+整篇编译无回退才入，
            // 余整篇回退下方现行面逐字不变。
            singleHostArea
        } else {
        ScrollViewReader { proxy in
        ProtoScrollSurface(box: ui.scrollPosBox("single"), enabled: scrollPositionProto, onWriteback: { protoNoteWriteback(surface: "single", id: $0) }) {
            // 行间空白由 gapHotZone 显式承载（spacing 0 +
            // 行尾 6pt 热区）：视觉总高与原 spacing 6 逐点
            // 相等，但 6pt 带成为可点面——点它落下一行行首
            // （2026-12-07 跨端统一，fix_md_below_mid_parity）。
            // 旧形 VStack(spacing: 6) 的间隙属容器、无命中面，
            // 点块间空白无任何响应（原生端「这块基本无效」
            // 的根因之一）。
            // 287 W13 窗口化整替：VStack 全行常驻
            // → LazyVStack 只物化可见±预取行（原
            // 子面 CA 提交/差分残差根治序①）。探
            // 针移背景层（懒回收不吞滚动回报）、
            // 首行前 7pt（探针 1+6）并入顶距、热
            // 区显式高认估高派生账，行顶坐标与旧
            // 形逐点同账。
            rowStack {
                ForEach(Array(rowUnits(for: editor.blocks)
                        .enumerated()), id: \.element.key) {
                    _, unit in
                    rowView(unit)
                        // 行插入/移除恒无转场：编辑→
                        // 预览交接与尾随行物化同帧落
                        // 定，不继承键盘动画淡入
                        // （fix_ios_h3_flash）。
                        .transition(.identity).id(unit.key)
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
                focusHotZone(range: 0..<editor.blocks.count,
                    explicitH: hotZoneH(
                        units: rowUnits(
                            for: editor.blocks),
                        minContentH: max(0, ui.viewH
                            - editorTopPadNow
                            - duoChrome
                                .editorBottomPad(
                                    dual: false)
                            + 4) - 7), tailSurface: "single")
                backlinksSection
                    .padding(.top, 6)
            }
            .background(alignment: .top) {
                scrollProbe(column: nil)
            }
            .onAppear {
                ui.scrollToUnitByKey["single"] = {
                    key in
                    proxy.scrollTo(key, anchor: .top)
                }
            }
            // 自检驱动注册（U4a）：滚动面锚点挂单
            // 列内容——宿主视图沿 superview 链即达
            // 编辑器 UIScrollView，驱动据此程序化
            // 滚动（EDT-06 紧凑坞变体）；scrollY
            // 读滚动状态对象（探针派生单源）。
            .onChange(of: ui.findTargetKey) { key in
                if let key,
                   let unitKey = findUnitKey(key) {
                    protoExternalScroll(surface: "single", reason: "find")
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
            // 收余高至页底。286 起底距恒静息口径，
            // 键盘遮挡认系统安全区 + 胶囊 inset。
            .frame(minHeight: max(0, ui.viewH
                - editorTopPadNow
                - duoChrome.editorBottomPad(dual: false)
                - 3),
                   alignment: .top)
            .padding(.leading, duoChrome.editorContentLeadingPad)
            .padding(.trailing,
                     duoChrome.editorContentTrailingPad)
            .padding(.top, editorTopPadNow + 7)
            .padding(.bottom,
                duoChrome.editorBottomPad(dual: false))
            // 块顶表单系（线E F4）：内容根坐标
            // 空间，行 frameMin* 恒内容坐标，
            // 与游程 convert-to-sv 同系，滚动
            // 恢复表不再靠 runIds 分系换算。
            .coordinateSpace(name: "editorContent")
            .onGeometryChange(for: CGFloat.self) {
                geo in ScrollPerfBuckets.geoTransform("geoTransform-settle") { geo.size.height }
            } action: { _ in
                settleRevealCaret(
                    surface: "single",
                    scope: nil)
            }
        }
        .coordinateSpace(name: "editorScroll")
        .scrollDismissesKeyboard(.interactively)
        .editorIndicatorMargin(duoChrome)
        .onChange(of: caretScrollSig) { _ in
            protoExternalScroll(surface: "single", reason: "reveal"); revealCaret(surface: "single",
                        scope: nil)
        }
        .onChange(of: kbFollowSig) { _ in
            protoExternalScroll(surface: "single", reason: "reveal"); revealCaret(surface: "single",
                        scope: nil,
                        reason: .keyboard)
        }
        }
        .transition(.identity)
        }
        }
        // 双栏↔单列切换：分支恒 identity 不交叉淡入（旋转半黑过渡根治，见
        // EditorUI.wideSwitchAnimated）；布局/顶距只在同尺寸手动开/关时动画
        // 插值，旋转翻转认系统旋转过渡同拍落定。
        .animation(ui.wideSwitchAnimated
            ? .easeInOut(duration: 0.3) : nil,
                   value: ui.wide)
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
    /// 帧高。键盘升起/切输入法帧变任一变化
    /// 重判光标行可视（升起后才被盖，落定
    /// 复检在 revealCaret 内）
    /// （fix_ios_kb_caret_visibility 根因路：
    /// 旧签名不含键盘事实，升起后永不重判）。
    var kbFollowSig: String {
        "\(ui.kbVisible ? 1 : 0)|"
            + "\(Int(ui.kbHeight))"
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

    /// Lazy 面热区显式高派生（287 W13）：整
    /// 页落焦账 minContentH 扣行估高/gap/导入
    /// 占位/反向链接估高，余量归热区，下限
    /// 220 与旧弹性口径同值。内容超视口时恒
    /// 220；短篇行全物化实测后估高即实高、
    /// 账面收敛。
    func hotZoneH(units: [RunFormation.Unit],
                  minContentH: CGFloat,
                  tail: Bool = true) -> CGFloat {
        var used: CGFloat = 0
        for unit in units {
            used += RowEstimate.unitHeight(unit)
                + gapHeight(after: unit)
        }
        if tail {
            used += CGFloat(
                editor.pendingImports.count) * 56
        }
        if tail, !ui.backlinks.isEmpty {
            used += 66 + CGFloat(ui.backlinks.count)
                * 44
        }
        return max(220, minContentH - used)
    }

    @ViewBuilder
    func rowView(_ unit: RunFormation.Unit)
        -> some View {
        // 全选单一真源=系统选区样式（用户
        // 2026-12-22 定性）：虚拟覆盖轨退役，
        // 各宿主原生全选绘制、手柄可拖。
        // 287 W13 等值短路：行壳认 RowSnap 值
        // 差分，未变行跳过 body（帧/背景等外层
        // 修饰仍由父级同拍更新）。
        EquatableRow(
            snap: ScrollPerfBuckets.measure(
                "rowSnap") {
                RowSnap.make(
                    unit: unit, editor: editor,
                    findTargetKey:
                        ui.findTargetKey,
                    dark: colorScheme == .dark)
            }) {
            Group {
                switch unit {
                case .run(let blocks):
                    RunRow(editor: editor,
                           blocks: blocks)
                case .listRun(let host):
                    RunRow(editor: editor,
                           listHost: host)
                case .single(let block):
                    BlockRow(editor: editor,
                             block: block)
                }
            }
        }
        .equatable()
    }

    // ── 编辑页共享段（单列/双栏共用） ──────────────
    /// 滚动偏移回报：基线 = 当前形态下首个有效探针
    /// 值（捕获制）。守卫一：形态（单列/flow/
    /// independent）切换即作废重捕，防跨形态污染；
    /// 守卫二：单列/flow 下探针真实静止值远大于 0，
    /// 首帧的偏好默认值 0 不作数、防竞态锁错基线。
    /// 滚动会话形态账单点（287 W9）：起臂时求
    /// 值一次（ScrollFrameMeter 快照存串），逐
    /// 帧零算。chars/blocks/cards 沿旧口径；
    /// atoms = 行内原子面数（isInlineAtom 真面
    /// 口径）、faceBlocks = 块级面块数（引用/
    /// callout/代码/公式/表格/分隔线）、
    /// atomBlocks = 含原子或块面的块数（去重）、
    /// images = 图块数。atomDense 标记定义 =
    /// atomBlocks 占半数以上且无图无卡——286
    /// 阳台篇（23 块原子密集无图）形态在会话行
    /// 一眼可辨、与纯文本篇对照分账，不靠事后
    /// 猜篇。双栏/单列两起臂点共用本单点防漂移。
    static func scrollPerfContext(
        _ editor: EditorModel?) -> String {
        guard let editor else { return "" }
        let blocks = editor.blocks
        let chars = blocks.reduce(0) {
            $0 + EditorModel.plainText(of: $1).count
        }
        let cards = blocks.filter {
            $0.type.contains("Card")
                || $0.type == "image"
                || $0.type == "gallery"
        }.count
        let images = blocks.filter {
            $0.type == "image"
                || $0.type == "gallery"
                || $0.type == "imgTextCard"
        }.count
        let faceTypes: Set<String> = [
            "quote", "callout", "codeBlock",
            "mathBlock", "table", "divider",
        ]
        var atoms = 0
        var faceBlocks = 0
        var atomBlocks = 0
        for b in blocks {
            let n = b.runs.filter { r in
                (r["_atom"] as? [String: Any]).map {
                    BlockState.isInlineAtom($0)
                } ?? false
            }.count
            atoms += n
            let isFace = faceTypes.contains(b.type)
            if isFace { faceBlocks += 1 }
            if n > 0 || isFace { atomBlocks += 1 }
        }
        let dense = !blocks.isEmpty
            && atomBlocks * 2 >= blocks.count
            && images == 0 && cards == 0
        // 篇形态识别（289 用户更正：种子小篇
        // 顿、正常长文顺，旧上下文无篇标识致
        // 种子会话不可辨）：note/seed 认篇，
        // mdPreview=MD 预览面块数（种子单行
        // md 块主形态）、singleLine=短单行块
        // 数，与正常长段落篇分桶判读。
        let mdPreview = blocks.filter {
            editor.mdBranch(for: $0) == "preview"
        }.count
        let singleLine = blocks.filter {
            let t = EditorModel.plainText(of: $0)
            return !t.contains("\n") && t.count <= 60
        }.count
        let kind = Library.seedKind(
            for: editor.item.id)
        return "note=\(editor.item.id) "
            + "seed=\(kind == "other" ? 0 : 1) "
            + "seedKind=\(kind) "
            + "chars=\(chars) blocks=\(blocks.count) "
            + "cards=\(cards) images=\(images) "
            + "atoms=\(atoms) faceBlocks=\(faceBlocks) "
            + "atomBlocks=\(atomBlocks) "
            + "mdPreview=\(mdPreview) "
            + "singleLine=\(singleLine) "
            + "atomDense=\(dense ? 1 : 0) "
            + "scrollArm=\(ScrollArmGate.current.rawValue) "
            + "restoreOff=\(ScrollRestoreGate.off ? 1 : 0) "
            + "lazyOff=\(ScrollLazyGate.off ? 1 : 0)"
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
            .frame(maxWidth: 720, alignment: .leading).protoId(scrollPositionProto, "backlinks")
        }
    }

    /// 一栏行集（双栏渲染单元，287 W13 拆分）：
    /// 栏尾恒挂本栏落焦热区；反向链接只挂文档
    /// 末栏。hotH 非 nil = independent Lazy 面
    /// 显式热区高，nil = flow 弹性旧形。容器由
    /// 调用方定（flow VStack / independent
    /// LazyVStack 直挂栏 ScrollView 窗口化；
    /// flow 栏嵌 HStack 内懒栈尺寸未证、保留
    /// VStack 登记排期，等值短路同享）。
    @ViewBuilder
    func columnRows(_ range: Range<Int>,
                    showBacklinks: Bool = false,
                    alignLeading: Bool = false,
                    hotH: CGFloat? = nil,
                    surface: String = "flow")
        -> some View {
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
                    .transition(.identity).id(unit.key)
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
            focusHotZone(range: range,
                         explicitH: hotH,
                         tailSurface: surface == "flow" ? nil : surface)
            if showBacklinks {
                backlinksSection
                    .padding(.top, 6)
            }
    }

    /// 栏环境注入单点（媒体限高+wiki 点按，
    /// flow/independent 两容器共用防漂移）。
    func columnEnv<V: View>(_ v: V) -> some View {
        v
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

    /// flow 栏容器（VStack 旧形，见 columnRows
    /// 登记注）。
    @ViewBuilder
    func blockColumn(_ range: Range<Int>,
                     minH: CGFloat = 0,
                     showBacklinks: Bool = false,
                     alignLeading: Bool = false)
        -> some View {
        columnEnv(
            VStack(alignment: .leading, spacing: 0) {
                columnRows(range,
                           showBacklinks: showBacklinks,
                           alignLeading: alignLeading)
            }.protoTargetLayout(scrollPositionProto)
            .frame(minHeight: minH, alignment: .top))
    }

    /// independent 栏容器（287 W13）：LazyVStack
    /// 直挂栏 ScrollView 只物化可见行；热区显
    /// 式高认整页落焦账 minContentH 派生。
    @ViewBuilder
    func lazyBlockColumn(_ range: Range<Int>,
                         minContentH: CGFloat,
                         showBacklinks: Bool = false,
                         surface: String = "col0")
        -> some View {
        columnEnv(
            rowStack {
                columnRows(
                    range,
                    showBacklinks: showBacklinks,
                    alignLeading: true,
                    hotH: hotZoneH(
                        units: rowUnits(for: Array(
                            editor.blocks[range])),
                        minContentH: minContentH,
                        tail: showBacklinks),
                    surface: surface)
            })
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
                if scrollPositionProto { ui.protoPendingAnchors = anchors } else { attemptScrollRestore(anchors, left: 30) }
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
        consumeProtoPending(src: "syncWide")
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
                ProtoScrollSurface(box: ui.scrollPosBox("col0"), enabled: scrollPositionProto, onWriteback: { protoNoteWriteback(surface: "col0", id: $0) }) {
                    // 287 W13：栏 LazyVStack 直挂
                    // 窗口化，探针移背景、探针 7pt
                    // 并入顶距（行顶账不变）。
                    lazyBlockColumn(
                        0..<b,
                        minContentH: max(0, colMinH - 7),
                        showBacklinks: b >= n,
                        surface: "col0")
                    .frame(minHeight: max(0, colMinH - 7),
                           alignment: .top)
                    .background(alignment: .top) {
                        scrollProbe(column: 0)
                    }
                    .onAppear {
                        ui.scrollToUnitByKey["col0"] = {
                            key in
                            proxy.scrollTo(key,
                                           anchor: .top)
                        }
                    }
                    .padding(.trailing, half)
                    .padding(.top,
                             editorTopPadNow + 7)
                    .padding(.bottom,
                        duoChrome.editorBottomPad(dual: true))
                    .coordinateSpace(
                        name: "editorContent")
                    .onGeometryChange(for: CGFloat.self) {
                        geo in ScrollPerfBuckets.geoTransform("geoTransform-settle") { geo.size.height }
                    } action: { _ in
                        settleRevealCaret(
                            surface: "col0",
                            scope: 0..<b)
                    }
                    .background(EditorScrollSurfaceProbe(
                        surface: "col0", ui: ui))
                }
                .coordinateSpace(name: "editorScroll")
                // 双栏指示条隐藏（栏界只认中分隔线，见 DuoRail 令牌注）；滚动独立不变。
                .scrollIndicators(.hidden, axes: .vertical)
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: caretScrollSig) { _ in
                    protoExternalScroll(surface: "col0", reason: "reveal"); revealCaret(surface: "col0",
                                scope: 0..<b)
                }
                .onChange(of: kbFollowSig) { _ in
                    protoExternalScroll(surface: "col0", reason: "reveal"); revealCaret(surface: "col0",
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
                             duoChrome.dividerTopInset)
                    .padding(.bottom,
                             duoChrome.dividerBottomInset)
                ScrollViewReader { proxy in
                ProtoScrollSurface(box: ui.scrollPosBox("col1"), enabled: scrollPositionProto, onWriteback: { protoNoteWriteback(surface: "col1", id: $0) }) {
                    // 右栏同左栏 Lazy/探针账，
                    // 两栏首块顶对齐不变。
                    lazyBlockColumn(
                        b..<n,
                        minContentH: max(0, colMinH - 7),
                        showBacklinks: b < n,
                        surface: "col1")
                    .frame(minHeight: max(0, colMinH - 7),
                           alignment: .top)
                    .background(alignment: .top) {
                        scrollProbe(column: 1)
                    }
                    .onAppear {
                        ui.scrollToUnitByKey["col1"] = {
                            key in
                            proxy.scrollTo(key,
                                           anchor: .top)
                        }
                    }
                        .padding(.leading, half)
                        .padding(.top,
                                 editorTopPadNow + 7)
                        .padding(.bottom,
                            duoChrome.editorBottomPad(dual: true))
                        .coordinateSpace(
                            name: "editorContent")
                        .onGeometryChange(
                            for: CGFloat.self) {
                            geo in ScrollPerfBuckets.geoTransform("geoTransform-settle") { geo.size.height }
                        } action: { _ in
                            settleRevealCaret(
                                surface: "col1",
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
                .scrollIndicators(.hidden, axes: .vertical)
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: caretScrollSig) { _ in
                    protoExternalScroll(surface: "col1", reason: "reveal"); revealCaret(surface: "col1",
                                scope: b..<n)
                }
                .onChange(of: kbFollowSig) { _ in
                    protoExternalScroll(surface: "col1", reason: "reveal"); revealCaret(surface: "col1",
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
            ProtoScrollSurface(box: ui.scrollPosBox("flow"), enabled: scrollPositionProto, onWriteback: { protoNoteWriteback(surface: "flow", id: $0) }) {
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
                    if scrollPositionProto { Color.clear.frame(height: 1).id("tail:flow") }
                }.protoTargetLayout(scrollPositionProto)
                // 整页落焦占位账（flow）：内容高至
                // 少 viewH − 顶距 − 底距 + 4（旧账
                // 上 155 + 下 24 → viewH − 179 同式
                // 派生）。底距恒静息（286）。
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
                    duoChrome.editorBottomPad(dual: true))
                .coordinateSpace(name: "editorContent")
                .onGeometryChange(for: CGFloat.self) {
                    geo in ScrollPerfBuckets.geoTransform("geoTransform-settle") { geo.size.height }
                } action: { _ in
                    settleRevealCaret(
                        surface: "flow",
                        scope: nil)
                }
                .background(EditorScrollSurfaceProbe(
                    surface: "flow", ui: ui))
                .onAppear {
                    ui.scrollToUnitByKey["flow"] = {
                        key in
                        proxy.scrollTo(key, anchor: .top)
                    }
                }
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
duoChrome.dividerTopInset)
                    .padding(.bottom,
                        duoChrome.dividerBottomInset)
                    .offset(x: (duoChrome
                        .editorContentLeadingPad
                        - duoChrome
                        .editorContentTrailingPad) / 2)
                    .allowsHitTesting(false)
            }
            .coordinateSpace(name: "editorScroll")
            .scrollDismissesKeyboard(.interactively)
            .editorIndicatorMargin(duoChrome)
            .onChange(of: caretScrollSig) { _ in
                protoExternalScroll(surface: "flow", reason: "reveal"); revealCaret(surface: "flow",
                            scope: nil)
            }
            .onChange(of: kbFollowSig) { _ in
                protoExternalScroll(surface: "flow", reason: "reveal"); revealCaret(surface: "flow",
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


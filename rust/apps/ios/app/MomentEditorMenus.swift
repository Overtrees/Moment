// 编辑器浮层族（上帝文件第二轮拆分自 MomentEditorView.swift
// 迁出，纯搬移零行为变更）。EditorView 的卡菜单/块菜单/
// 斜杠面板/链接表单成员整段迁出为同文件 extension：
// 跨文件消费的成员与被读存储属性访问级 private→internal，
// 逐处登记于交付报告。
import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

extension EditorView {
    var cardMenuLayer: some View {
        // 锚行几何开门刷新代次（滚动优化 A）：
        // 刷新后以新帧重演算定位。
        let _ = editor.geometryEpoch
        return GeometryReader { geo in
            let menuBid = editor.cardMenuBlockId ?? ""
            let blk = editor.blocks.first { $0.id == menuBid }
            // 锚顶认窗帧换安全区系（线E F4：
            // frameMinY 已统一内容坐标，不再充
            // 视口链坐标）；未回报回落 160。
            let top = blk.map {
                $0.rowMeasured
                    ? $0.winMinY
                        - duoChrome.insets.top
                    : 160
            } ?? 160
            let place = Self.panelPlacement(
                desiredW: 216,
                anchorX: (blk?.winMinX ?? 0)
                    - duoChrome.insets.leading,
                bounds: panelColumnBounds(
                    anchorBlockId: blk?.id,
                    viewW: geo.size.width))
            let bh = blk?.height ?? 24
            let hasEdit = blk.map {
                EditorModel.editCardTypes.contains($0.type)
            } ?? false
            let panelH: CGFloat = hasEdit ? 114 : 64
            let below = top + bh + 8
            let panelTop = below + panelH
                > geo.size.height - 12
                ? max(12, top - 8 - panelH)
                : below
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    withAnimation(.easeOut(duration:
                            DragLift.menuHideDuration)) {
                        editor.cardMenuBlockId = nil
                    }
                    editor.exitCardEdit(via: "scrim")
                }
                // P-06：遮罩为冗余关闭路、无障碍隐藏。
                .accessibilityHidden(true)
                // 拾起跟手期遮罩不拦截触点（菜单骑
                // 拾起呈现、手指未抬；拦截即拖拽断
                // 流，真机 2026-12-22）。落位后恢复。
                .allowsHitTesting(
                    editor.draggingId == nil)
            cardMenuPanel(block: blk, hasEdit: hasEdit)
                .frame(width: place.width)
                .position(x: place.left
                            + place.width / 2,
                          y: panelTop + panelH / 2)
                .onAppear {
                    DiagLog.shared.log(.info,
                        "EDIT panel place kind=cardMenu"
                        + " left=\(Int(place.left))"
                        + " w=\(Int(place.width))"
                        + " top=\(Int(panelTop))"
                        + " src=panel")
                }
        }
        // 自检驱动注册（fix_card_edit_chrome_
        // lifecycle）：卡菜单面——edit 动作与菜单
        // 「编辑」项同体（cardMenuEditAction），
        // 面只在菜单在席时存在（与手指可达性同
        // 条件），场景经 拾起→本面 edit 完成进入
        // 卡编辑态的真链。
        .background(UITestAnchor(providesFrame: false) {
            UITestSurfaceEntry(
                id: "editor.cardMenu", kind: "menu",
                instance: editor.cardMenuBlockId ?? "-",
                actions: [
                    "edit": { _ in
                        // 形态 U：菜单泛化全块型
                        // 后本面在文本族菜单在席时
                        // 亦存在；edit 动作只对有
                        // 编辑项的块型可达（与菜单
                        // 项同集派生），余者恒不触
                        // 发（与手指同界）。
                        if let blk = editor.blocks.first(
                            where: {
                                $0.id
                                    == editor.cardMenuBlockId
                            }),
                           EditorModel.editCardTypes
                            .contains(blk.type) {
                            cardMenuEditAction(blk)
                        }
                    },
                ],
                state: [
                    "blockId": {
                        editor.cardMenuBlockId ?? ""
                    },
                    "hasEdit": {
                        (editor.blocks.first {
                            $0.id
                                == editor.cardMenuBlockId
                        }.map {
                            EditorModel.editCardTypes
                                .contains($0.type)
                        } ?? false) ? "true" : "false"
                    },
                ])
        })
    }

    /// 面板栏界派生（线E F2）：锚块所在栏认
    /// 分界序，几何认 DuoChrome 单源；锚缺失
    /// 或单列认视口界。flow/independent 同账。
    func panelColumnBounds(
        anchorBlockId: String?, viewW: CGFloat)
        -> (left: CGFloat, right: CGFloat) {
        let rightColumn = ui.wide
            && anchorBlockId.flatMap { id in
                editor.blocks.firstIndex {
                    $0.id == id
                        || $0.itemStates.contains {
                            $0.id == id
                        }
                }
            }.map {
                $0 >= min(editor.columnBoundaryIndex,
                          editor.blocks.count)
            } ?? false
        return duoChrome.editorPanelColumnBounds(
            viewW: viewW, wide: ui.wide,
            rightColumn: rightColumn)
    }
    /// 面板放置单点（线E F2，Web 栏钳同式）：
    /// 宽先钳栏界宽、左再钳栏内，锚 X 左偏
    /// 8；斜杠/原子/链接/卡菜单同消费，旧
    /// 只钳视口致双栏面板溢入邻栏整替。
    static func panelPlacement(
        desiredW: CGFloat, anchorX: CGFloat,
        bounds: (left: CGFloat, right: CGFloat))
        -> (left: CGFloat, width: CGFloat) {
        let width = min(desiredW,
                        max(0, bounds.right
                            - bounds.left))
        let left = min(
            max(anchorX - 8, bounds.left),
            max(bounds.left,
                bounds.right - width))
        return (left, width)
    }

    /// 删除项标题键分派（形态 U 等价账）：统一层
    /// 承接两族旧标题——卡族「删除此块」（editor.
    /// delete_block）、文本族「删除块」（menu.
    /// delete_block），五语中四语两键字面不同（仅
    /// en 同值），标题须逐族保原值（甲逐项等价底
    /// 线）。文本族判据 = 内容可打字/成列（isText/
    /// isList）且非代码块——代码块 2026-11-28 已
    /// 归卡机制、标题随卡族。本分派只决定标题字
    /// 面：不决定菜单呈现（全块型无条件）与项集
    /// （editCardTypes 派生），亦不读结构原子分类
    /// 集（解耦硬约束）。
    private func deleteTitleKey(
        for block: BlockState) -> String {
        (block.isText || block.isList)
            && block.type != "codeBlock"
            ? "menu.delete_block"
            : "editor.delete_block"
    }

    /// 拾起浮层菜单本体（Web .card-menu-panel：项
    /// 与 ••• 菜单同 menuItem 度量，浮层档、radius
    /// 22）。形态 U 后全块型共用：有编辑项的块型出
    /// 编辑+删除，余者只出删除（面板高随项数派生，
    /// 仅删除恒 64 与旧文本族面板逐值相同）。
    private func cardMenuPanel(block: BlockState?,
                               hasEdit: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if hasEdit, let block {
                menuItem(icon: Icons.pencil, title: Lang.t("cardmenu.edit"), iconColor: T.iconCreate) {
                    cardMenuEditAction(block)
                }
            }
            if let block {
                menuItem(icon: Icons.trash,
                         title: Lang.t(
                            deleteTitleKey(for: block)),
                         danger: true) {
                    // 菜单/编辑态的收口已随 delete-
                    // Block 模型单点（fix_card_edit_
                    // chrome_lifecycle），本项不再手
                    // 动预清。
                    DragLift.Haptics.delete()
                    editor.deleteBlock(block)
                    DiagLog.shared.log(.info,
                        "EDIT card menu delete \(block.id)")
                }
            }
        }
        .padding(7)
        .overlayCard()
    }

    /// 卡菜单「编辑」项入口（具名单点，fix_card_
    /// edit_chrome_lifecycle）：菜单项点按与自检
    /// 驱动 editor.view 的 cardEditEnter 动作同体
    /// ——关菜单后，音乐卡走即时输 URL 动作（Web
    /// 口径、无持续编辑态），余者经状态机
    /// enterCardEdit 进入。
    private func cardMenuEditAction(_ block: BlockState) {
        editor.cardMenuBlockId = nil
        if block.type == "musicCard" {
            ui.musicURLDraft =
                block.node["url"] as? String ?? ""
            ui.musicEditBlockId = block.id
        } else {
            editor.enterCardEdit(block)
        }
    }

    /// 斜杠/链接面板浮层（从 body 拆出独立计算属性：
    /// EditorView.body 有类型检查超时前科，呈现段一律
    /// 拆出、body 只留一行引用）。锚定触发块（Web
    /// render.rs:651-659 口径）：锚底 + 10 定顶边、放
    /// 不下按实测高上翻、限高随锚位动态收缩（min
    /// (320, 视口 − 顶边 − 16)；上翻支下限 120 为横
    /// 屏矮高保底——Web 仅 320 硬顶、无锚位下限，
    /// 此为原生保底不冲突，审计 L-3）。此前按 320
    /// 写死估高定中心，短列表顶边下移可达约 100px
    /// （线 2 #52）。占位账：纵向锚优先触发行
    /// （B-03：slashAnchor*Y 窗口系，与横向锚同通
    /// 道同源）——belowTop = 行底 + 10、上翻与限
    /// 高按行顶算；锚缺失/异块回退：优先块
    /// winMinY（.global，与浮层 .position 同系），
    /// 窗口量未到回落 160（frameMinY 为内容
    /// 坐标不充视口，线E F4）。底安全距 12（Web 判翻 vh−8
    /// 的既有近似）。本层忽略键盘安全区，使
    /// geo.size.height / 上翻阈值按满屏计。
    var slashLayer: some View {
        let _ = editor.geometryEpoch
        return GeometryReader { geo in
            let anchorId = editor.panelAnchorBlockId
            // 锚块：顶层块或列表项（原子子编辑可
            // 锚列表项，量测字段同 BlockState）。
            let blk = editor.blocks.first {
                $0.id == anchorId
            } ?? editor.blocks
                .filter { $0.isList }
                .flatMap { $0.itemStates }
                .first { $0.id == anchorId }
            let top: CGFloat = {
                guard let b = blk else { return 160 }
                // 未回报判据认 rowMeasured（窗帧
                // 有效哨兵，rowW 不再兼任）；
                // frameMinY 已统一内容坐标（线E
                // F4），不再充视口回退。
                if b.rowMeasured { return b.winMinY }
                return 160
            }()
            let bh = blk?.height ?? 24
            // 栏钳放置（线E F2）：宽先钳栏界、
            // 左再钳栏内，锚 X 窗系扣 leading
            // 安全区入 geo 系。
            let bounds = panelColumnBounds(
                anchorBlockId: anchorId,
                viewW: geo.size.width)
            // 锚相对坐标同拍重投影（F11），放置
            // 仍认 panelPlacement 栏钳（F2）。
            let anchorRect = editor.panelAnchorWindowRect()
            let place = Self.panelPlacement(
                desiredW: slashPanelWidth(
                    viewW: geo.size.width),
                anchorX: (anchorRect?.minX
                    ?? blk?.winMinX ?? 0)
                    - geo.safeAreaInsets.leading,
                bounds: bounds)
            let panelW = place.width
            let viewH = geo.size.height
            // 高度账按面板型分离（线H）：原子/链接
            // 面板认自有实测/估高，不再吃斜杠列表
            // 陈旧 slashPanelH 定帧（按钮溢出根因
            // 之一）；斜杠列表账不变。
            let hRaw = min(
                editor.atomEdit != nil
                    ? (ui.atomPanelH > 0
                        ? ui.atomPanelH
                        : atomEstimateH())
                    : editor.linkFormBlockId != nil
                        ? (ui.linkPanelH > 0
                            ? ui.linkPanelH : 180)
                        : (ui.slashPanelH > 0
                            ? ui.slashPanelH
                            : slashEstimateH()), 320)
            let anchored = blk != nil
                && editor.slashAnchorBlockId == blk?.id
                && anchorRect != nil
            let anchorTop = anchored
                ? anchorRect!.minY : top
            let belowTop = anchored
                ? anchorRect!.maxY + 10
                : top + bh + 10
            // 可见底界认键盘顶（kbHeight 单源）：
            // 旧口径按满屏 viewH 判翻，面板下半截
            // 沉到键盘后被截断且下部锚点不翻转
            // （模拟器量测：面板底延至键盘下）。
            let visBottom = ui.kbVisible
                ? viewH - ui.kbHeight : viewH
            // 动态锚输入行 + 高度随可用空间（用户
            // 2026-12-08 裁定：胶囊面板参考 / 面板
            // 锚法，保障输入行可视）：优先落在输入
            // 行下方，高度收缩至行底与键盘顶之间
            // 的可用空间（不再因 320 满高放不下整
            // 体上翻到太靠上、盖住上文）；下方可用
            // 高 < 160 且上方更宽裕才上翻，上翻高
            // 同样随上方空间收缩、底边贴输入行顶
            // 上 10。输入行恒在面板外可视。
            let belowSpace = visBottom - 12 - belowTop
            let aboveSpace = anchorTop - 10 - 12
            // 翻转判据（线H）：斜杠列表可内滚、保
            // 输入行可视优先，阈值 160 不变；原子/
            // 链接面板按钮行不可沉底，下方放不下
            // 内容所需高（hRaw）且上方更宽裕即上
            // 翻——旧 160 阈值下 callout 内容约
            // 246、下方可用约 210 不翻、帧高封顶
            // 210，按钮半溢面板底缘（真机照片）。
            let needH = editor.panelKind != "slash"
                ? hRaw : 160
            let flipped = belowSpace < needH
                && aboveSpace > belowSpace
            // 高度预算单点（2027-01-01 双栏真机）：
            // 横屏键盘升起可见高仅约 270，锚上下
            // 空间（120/54）均小于原子面板所需
            // 251，旧账只认锚侧空间把面板压到
            // 120，标题/chip/正文滚动区只剩约
            // 42、chip 半截被裁。两侧都放不下时
            // 认全可见高预算（visBottom−24），
            // 顶边钳制保底 ≤ 键盘顶−12，面板
            // 临时盖锚行换内容完整；单侧放得下
            // 时与旧账逐值相同，单列不回归。
            let maxH = Self.panelMaxH(
                needH: needH,
                belowSpace: belowSpace,
                aboveSpace: aboveSpace,
                visBottom: visBottom,
                flipped: flipped)
            let h = max(min(hRaw, maxH), 0)
            // 可见底界钳制（2026-12-24 真机首点
            // 原子面板被键盘压）：翻转只保证面板
            // 底 = 锚顶 −10，锚本身在键盘顶以下
            // （首开键盘未升、锚在下半屏，面板
            // 聚焦唤起键盘）时面板底仍沉键盘下；
            // 二次点按时锚已被 caret reveal 滚入
            // 可见区故正常。放置单点恒钳面板底
            // ≤ 可见底界 −12，键盘升起重算同拍
            // 上移，不认锚位假设。
            let desiredTop = flipped
                ? max(12, anchorTop - 10 - h)
                : belowTop
            let panelTop = Self.panelTopClamped(
                desired: desiredTop, height: h,
                visBottom: visBottom)
            // 放置决策行单点（分叉点真值，src=
            // panel 锁 L1 面板放置）：型/锚/栏界/
            // 钳后左宽顶底同行，溢栏/沉键盘可判。
            let placeLog = {
                DiagLog.shared.log(.info,
                    "EDIT panel place kind="
                    + editor.panelKind
                    + " anchorTop=\(Int(anchorTop))"
                    + " belowTop=\(Int(belowTop))"
                    + " visBottom=\(Int(visBottom))"
                    + " kb=\(ui.kbVisible ? 1 : 0)"
                    + " kbH=\(Int(ui.kbHeight))"
                    + " flipped=\(flipped ? 1 : 0)"
                    + " left=\(Int(place.left))"
                    + " w=\(Int(panelW))"
                    + " boundL=\(Int(bounds.left))"
                    + " boundR=\(Int(bounds.right))"
                    + " top=\(Int(panelTop))"
                    + " bottom=\(Int(panelTop + h))"
                    + " h=\(Int(h))"
                    + " maxH=\(Int(maxH)) src=panel")
            }
            Group {
                if editor.atomEdit != nil {
                    atomEditPanel(maxH: maxH)
                } else if editor.linkFormBlockId != nil {
                    linkFormPanel(maxH: maxH)
                } else if editor.slashBlockId != nil {
                    slashPanel(maxH: maxH)
                } else {
                    // 313 kind=none 不渲染空面板。
                    EmptyView()
                }
            }
            .frame(width: panelW)
            .clipped()
            .onGeometryChange(
                for: CGFloat.self
            ) { _ in
                maxH
            } action: { newCap in
                // cap 同点回写（U2）：maxH 与上方渲
                // 染同一局部值，零第二公式。内容高
                // slashPanelH 由面板内 VStack 实测回
                // 写（任务22：旧形态量外层渲染高，
                // ScrollView 贪高撑满 cap 后回写值恒
                // = cap，过滤剩两行仍占满高）。
                if abs(newCap - ui.slashPanelMaxH) > 0.5 {
                    ui.slashPanelMaxH = newCap
                }
            }
            .position(
                x: place.left + panelW / 2,
                y: panelTop + h / 2)
            // 放置决策行（分叉点真值）：首开键盘
            // 未升与升起后重算各一行，锚/可见底
            // 界/翻转/钳后顶底同行可判面板沉键盘
            // 断在哪段；同值不重记（onChange 认
            // 放置签名）。
            .onAppear { placeLog() }
            .onChange(of: "\(Int(panelTop))|"
                + "\(Int(visBottom))|"
                + "\(Int(place.left))|"
                + "\(flipped ? 1 : 0)") { _ in
                placeLog()
            }
        }
        // 锚 Y 为窗口系：本层须满屏忽略上下安全
        // 区，geo 原点才与窗口系重合；只忽略键盘
        // 时 geo 原点下移顶安全区（约 56），面板
        // 整体下偏同量（模拟器量测触发行下 66
        // 而非设计 10）。
        .ignoresSafeArea(.all, edges: [.top, .bottom])
        .transition(.opacity)
    }

    /// 面板放置顶边钳制单点：期望顶（锚下/
    /// 上翻）钳入 [12, 可见底界 −12 − 面板高]，
    /// 面板底恒不越可见底界（键盘顶）。景以
    /// 本式锁首开锚沉键盘下形态与二次正常形
    /// 态（负对照：未钳底越界、钳后贴界）。
    static func panelTopClamped(
        desired: CGFloat, height: CGFloat,
        visBottom: CGFloat) -> CGFloat {
        min(max(desired, 12),
            max(12, visBottom - 12 - height))
    }

    /// 面板高度预算单点（斜杠/原子/链接三型
    /// 共用骨架）：锚侧空间放得下所需高时认
    /// 锚侧（封顶 320、下限 120，旧账不变）；
    /// 两侧都放不下（横屏双栏键盘升起可见高
    /// 不足）认全可见高 visBottom−24，配合
    /// panelTopClamped 顶边钳制，面板底恒不
    /// 越键盘顶、内容不被压裁。景以本式锁
    /// 双栏真机数值与单列回归数值。
    static func panelMaxH(
        needH: CGFloat, belowSpace: CGFloat,
        aboveSpace: CGFloat, visBottom: CGFloat,
        flipped: Bool) -> CGFloat {
        let side = flipped ? aboveSpace : belowSpace
        if side >= needH {
            return min(320, max(side, 120))
        }
        return min(320, max(visBottom - 24, 120))
    }

    /// 原子面板首帧构成估高（线H，与 atomEdit-
    /// Panel 布局同账）：内距 24 + 标题 20 +
    /// 正文框 96 + 按钮行 44 + 行距 10/行；
    /// chip 型（callout/heading/todo/codeBlock/
    /// numbered-list）加 chip 行 32，link 型加
    /// URL 行 40。实测 atomPanelH 回写后以实
    /// 测为准，估高只定首帧与翻转所需高。
    func atomEstimateH() -> CGFloat {
        let t = editor.atomEdit?.type ?? "quote"
        var h: CGFloat = 24 + 20 + 96 + 44 + 20
        if ["callout", "heading", "todo",
            "codeBlock", "numbered-list"]
            .contains(t) { h += 42 }
        if t == "link" { h += 50 }
        return min(h, 320)
    }

    private func slashPanel(maxH: CGFloat) -> some View {
        let q = editor.slashQuery
        let rows = SlashCmds.rows(q)
        let hasCmd = rows.contains {
            if case .cmd = $0 { return true }
            return false
        }
        // 插件命令位可见数（PHASE3 §3）：空态
        // 认内置∪插件，插件段本体认
        // pluginSlashSection 自隐。
        let hasPluginCmd = !BridgePluginCommands
            .visible(
                installed: BridgePluginStore.shared
                    .installed,
                query: q,
                locked: editor.locked
                    && !NoteLockSession.shared
                        .isUnlocked(editor.item.id))
            .isEmpty
        return VStack(alignment: .leading, spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if !hasCmd && !hasPluginCmd {
                            slashEmptyState
                        } else {
                            ForEach(Array(rows.enumerated()),
                                    id: \.offset) { idx, row in
                                switch row {
                                case .head(let title):
                                    slashGroupHeader(
                                        title,
                                        first: idx == 0)
                                case .cmd(let cmd,
                                          let recent,
                                          let cidx):
                                    slashRow(
                                        cmd, recent: recent,
                                        selected: cidx
                                            == editor.slashSel,
                                        query: q, cidx: cidx)
                                        .id("slash-row-\(cidx)")
                                }
                            }
                            pluginSlashSection
                        }
                    }
                    .padding(8)
                    .fixedSize(horizontal: false,
                               vertical: true)
                    // 内容高实测回写（任务22，与菜单
                    // 面板 menuPanelH 同机制）：帧高 =
                    // min(内容高， maxH)，过滤后随行
                    // 数收缩；旧形态 frame(maxHeight:)
                    // 任 ScrollView 贪高撑满 cap。
                    .onGeometryChange(
                        for: CGFloat.self
                    ) { proxy in
                        proxy.size.height
                    } action: { newH in
                        if abs(newH - ui.slashPanelH) > 0.5 {
                            ui.slashPanelH = newH
                        }
                    }
                }
                // 面板内滚动面指示器隐藏（线 AI
                // 滚动条同口径盘点：卡/面板内滚
                // 动面不露系统滚动条，与其余面板
                // 面 showsIndicators:false 同账）。
                .scrollIndicators(.hidden, axes: .vertical)
                .frame(height: min(
                    ui.slashPanelH > 0
                        ? ui.slashPanelH
                        : slashEstimateH(), maxH))
                .onChange(of: editor.slashSel) { sel in
                    // 选中行跟随（Web setSel 的 scroll-
                    // IntoView nearest 口径；scrollTo
                    // 无锚点 = 最小滚动到可见）。
                    proxy.scrollTo("slash-row-\(sel)")
                }
            }
        }
        .overlayCard()
    }

    /// 斜杠空态（Web .slash-empty-state 口径，J2-F25）：
    /// 容器 padding 24/12/20、主文 13 次级色、图标
    /// 28 + opacity 0.45 + 下距 8、提示 11 次级色
    /// opacity 0.75 + 上距 8。
    private var slashEmptyState: some View {
        VStack(spacing: 0) {
            Image(systemName: Icons.magnifyingglass)
                .font(FontFactory.font(size: f28, weight: .regular))
                .foregroundStyle(T.panelGlyphMuted)
                .padding(.bottom, 8)
            Text(Lang.t("slash.no_match"))
                .font(FontFactory.font(size: f13, weight: .regular))
                .foregroundStyle(T.glassSubtitle)
            HStack(spacing: 4) {
                Text(Lang.t("slash.empty_hint_lead"))
                slashKbd("bt")
                Text(Lang.t("slash.empty_hint_1") + " ·")
                slashKbd("tp")
                Text(Lang.t("slash.empty_hint_2") + " ·")
                slashKbd("yykp")
                Text(Lang.t("slash.empty_hint_3"))
            }
            .font(FontFactory.font(size: f11, weight: .regular))
            .foregroundStyle(T.glassSubtitle)
            .opacity(colorScheme == .light ? 1 : 0.75)
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 12)
        .padding(.top, 24)
        .padding(.bottom, 20)
    }

    private func slashKbd(_ t: String) -> some View {
        Text(t)
            .font(.system(size: f10, design: .monospaced))
            .padding(.horizontal, 5)
            .padding(.vertical, 1)
            .background(T.fillHover,
                        in: RoundedRectangle(
                            cornerRadius: 4))
    }

    /// 斜杠组头（Web .slash-section-heading 口径，
    /// J2-F22）：padding 6/8/4、11/700、tracking
    /// 0.035em（=0.385pt）、uppercase、opacity 0.8；
    /// 非首组顶缘 0.5 边线（--border-color）贴组头
    /// 盒顶、不另加纵向 spacer。
    private func slashGroupHeader(_ t: String,
                                  first: Bool) -> some View {
        Text(t)
            .font(FontFactory.font(size: f11, weight: .bold))
            .tracking(0.385)
            .textCase(.uppercase)
            .foregroundStyle(
                T.glassSubtitle.opacity(colorScheme == .light ? 1 : 0.8))
            .padding(.horizontal, 8)
            .padding(.top, 6)
            .padding(.bottom, 4)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .overlay(alignment: .top) {
                if !first {
                    Rectangle()
                        .fill(T.borderSoft)
                        .frame(height: 0.5)
                }
            }
    }

    /// 斜杠行命中高亮文本（Web .slash-match）：命
    /// 中段 fill-accent-18 底 + 字重粗体（原 650、
    /// 2026-11-29 两档改判归粗体）+ 主色；padding 0 2px/radius 3 在
    /// AttributedString 无对应面（同 == 高亮先例，
    /// 登记近似：仅底色+字重+字色）。
    /// 命中切分适配（Phase 3 A7 单源）：规则在 core
    /// slash_hl_parts（raw 查询规范化在 core 内），
    /// 经 FFI JSON 解码三段；解码失败回整串无命中。
    private func slashHlParts(
        _ text: String, _ rawQuery: String
    ) -> (pre: String, mid: String?, post: String) {
        struct Parts: Decodable {
            var pre: String
            var mid: String?
            var post: String
        }
        guard let data = slashHlPartsJson(
                text: text, rawQuery: rawQuery)
                .data(using: .utf8),
              let parts = try? JSONDecoder().decode(
                Parts.self, from: data)
        else { return (text, nil, "") }
        return (parts.pre, parts.mid, parts.post)
    }

    private func slashHlText(_ text: String,
                             query: String,
                             size: CGFloat,
                             weight: Font.Weight,
                             color: Color) -> Text {
        // 字体走工厂出口（fix_search_text_font_
        // factory）：旧 .system(size:weight:) 裸构
        // 造不响应 legibility；入参 size 为已缩放
        // 喂点、工厂 SwiftUI 出口不二次缩放。
        // Font.Weight → UIFont.Weight 同名档映射
        // （工厂出口的入参域）。
        let uiWeight: UIFont.Weight
        switch weight {
        case .ultraLight: uiWeight = .ultraLight
        case .thin: uiWeight = .thin
        case .light: uiWeight = .light
        case .medium: uiWeight = .medium
        case .semibold: uiWeight = .semibold
        case .bold: uiWeight = .bold
        case .heavy: uiWeight = .heavy
        case .black: uiWeight = .black
        default: uiWeight = .regular
        }
        func seg(_ s: String) -> AttributedString {
            var a = AttributedString(s)
            a.font = FontFactory.font(size: size,
                                      weight: uiWeight)
            a.foregroundColor = color
            return a
        }
        let (pre, mid, post) = slashHlParts(
            text, query)
        guard let mid else { return Text(seg(text)) }
        var m = AttributedString(mid)
        m.font = FontFactory.font(size: size, weight: .bold)
        m.foregroundColor = T.textMain
        m.backgroundColor = T.fillAccent18
        return Text(seg(pre) + m + seg(post))
    }

    /// 斜杠命令语义色：创作粉/媒体插件紫/
    /// 链接连接橙/公式诊断青/待办安全绿。
    private func slashIconColor(_ act: String) -> Color {
        switch act {
        case "image", "gallery", "music", "video":
            return T.iconPlugin
        case "link", "embed":
            return T.iconConnect
        case "formula", "code", "table":
            return T.iconDiag
        case "todo", "checklist":
            return T.iconSafe
        default:
            return T.iconCreate
        }
    }
    private func slashRow(_ cmd: SlashCmd,
                          recent: Bool = false,
                          selected: Bool = false,
                          query: String = "",
                          cidx: Int = -1) -> some View {
        Button {
            editor.applySlash(cmd.act)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: cmd.icon)
                    // 字形封顶（impl_dt_layout_resilience）：
                    // 同 menuItem 口径，封顶至槽宽 24；标题
                    // 三项另乘 iconScale（标题梯度成比例派
                    // 生，见 SlashCmd.iconScale），H1 与其
                    // 余行同大、H2/H3 依次收窄。
                    .font(FontFactory.font(
                        size: min(f20, 24) * cmd.iconScale,
                        weight: .regular))
                    .foregroundStyle(slashIconColor(cmd.act))
                    .frame(width: 24, height: 24)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        // 栏钳宽收缩（线E F2）：标题
                        // 单行截断、副题同账，shortcut
                        // 丸不挤压变形。
                        slashHlText(cmd.title, query: query,
                                    size: f14,
                                    weight: .bold,
                                    color: T.textMain)
                            .lineLimit(1)
                            .truncationMode(.tail)
                        if recent {
                            // 最近丸（Web .slash-recent-
                            // pill + 面板覆盖口径，J2-F24）：
                            // 字 11、glass-label 色、pad
                            // 2/6、胶囊 glass-control 底 +
                            // 0.5 glass-control 边。
                            Text(Lang.t("slash.recent_pill"))
                                .font(FontFactory.font(size: f11, weight: colorScheme == .light ? .semibold : .regular))
                                .foregroundStyle(T.glassLabel)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                // 玻璃面单点（GL80）：旧
                                // 手写 tint 填充无材质层、
                                // 与单点分叉，改走
                                // glassControl 同栈。
                                .glassControl(radius: Radius.pill)
                        }
                    }
                    if !cmd.sub.isEmpty {
                        slashHlText(cmd.sub, query: query,
                                    size: f12,
                                    weight: colorScheme == .light ? .semibold : .regular,
                                    color: T.glassSubtitle)
                            .lineLimit(1)
                    }
                }
                Spacer()
                if !cmd.shortcut.isEmpty {
                    Text(cmd.shortcut)
                        .font(.system(size: f11,
                                      weight: colorScheme == .light ? .semibold : .regular,
                                      design: .monospaced))
                        .foregroundStyle(T.glassSubtitle)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(
                            T.fillHover,
                            in: RoundedRectangle(
                                cornerRadius: 6))
                        // 面板内丸整体 opacity 0.78
                        // （Web .slash-panel .slash-
                        // shortcut !important，J2-F23）。
                        .opacity(colorScheme == .light ? 1 : 0.78)
                }
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 7)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
            .background {
                // 键盘选中态（Web .slash-row.sel =
                // fill-hover）。
                if selected {
                    RoundedRectangle(cornerRadius: 14)
                        .fill(T.fillHover)
                }
            }
        }
        .buttonStyle(RowPressStyle(radius: 14))
        .onHover { hovering in
            // 指针悬停设选（Web mouseenter → setSel）。
            if hovering && cidx >= 0 {
                editor.slashSel = cidx
            }
        }
        // 行间外距（Web .slash-row margin:1px 0，
        // J2-F21）：相邻行间合成 2、首尾各 1。
        .padding(.vertical, 1)
    }

    /// 链接表单（Web .slash-link-form 口径）：面板内原
    /// 地替换列表——标题、预填 https:// 的输入框、校验
    /// 失败才出现的错误行、右对齐双胶囊钮。
    // maxH = 斜杠层可用高（impl_dt_layout_resilience）：
    // 表单自然高在大字号下约 300，矮高 × 大字号 ×
    // 低位块组合下旧形态靠测量定位、无高帽会两端
    // 溢出锚框——改限高内滚，卡面（overlayCard）
    // 挂滚动容器外层固定；默认档内容恒低于 maxH、
    // 呈现逐值不变。
    private func linkFormPanel(maxH: CGFloat) -> some View {
        // 按钮行钉底（线H）：滚动区只含标题/输入/
        // 错误行，限高时滚动区收缩、按钮恒在框内
        // 可点，不再随内容溢出面板底缘。
        VStack(alignment: .leading, spacing: 10) {
        ScrollView(.vertical, showsIndicators: false) {
        VStack(alignment: .leading, spacing: 10) {
            Text(Lang.t("slash.link_form_title"))
                .font(FontFactory.font(size: f14, weight: .bold))
                .foregroundStyle(T.textMain)
            ComposeTextField(text: Binding(
                    get: { ui.linkDraft },
                    set: { ui.linkDraft = $0
                           ui.linkError = false }),
                placeholder: "https://example.com",
                fontSize: f14, keyboardType: .URL,
                autocapitalization: .none,
                autocorrection: false,
                focus: Binding(
                    get: { ui.linkFieldFocused },
                    set: { ui.linkFieldFocused = $0 }),
                src: "editor-link-field") {
                    submitLinkForm() }
                // 输入框（Web .slash-link-input 口径，
                // J2-F26）：padding 9/11、1px
                // --border-color 边、radius 10、
                // fill-subtle 底、min-height 44。
                .padding(.horizontal, 11)
                .padding(.vertical, 9)
                .frame(minHeight: 44)
                .background(T.fillSubtle,
                            in: RoundedRectangle(
                                cornerRadius: 10))
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(T.borderSoft,
                                      lineWidth: 1)
                }
            if ui.linkError {
                // 错误行（线 BA 同类面扫）：小字认主
                // 色保对比，危险义认图标面板档。
                HStack(spacing: 5) {
                    Image(systemName:
                        Icons.exclamationmarkCircleFill)
                        .font(FontFactory.font(
                            size: f12,
                            weight: .bold))
                        .foregroundStyle(
                            T.panelIconDanger)
                    Text(Lang.t("slash.link_invalid"))
                        .font(FontFactory.font(
                            size: f12,
                            weight: .bold))
                        .foregroundStyle(T.textMain)
                }
            }
        }
        // 内容自然高+按钮账回写 linkPanelH（线H，
        // 同 atomPanelH 口径，封顶不测帧高）。
        .onGeometryChange(for: CGFloat.self) {
            $0.size.height
        } action: { newH in
            let total = newH + 78
            if abs(total - ui.linkPanelH) > 0.5 {
                ui.linkPanelH = total
            }
        }
        }
            HStack(spacing: 8) {
                Spacer()
                // 双钮同规（Web .slash-link-actions 口
                // 径，J2-F27）：字 600 13、min-width 76、
                // min-height 44、padding 0/14、1px 边、
                // radius 999；取消钮边 --border-color，
                // 提交钮边透明（同盒）。
                Button(Lang.t("action.cancel")) {
                    // 回命令列表（Web 口径，与 Esc 同）：
                    // 经关闭单点以快照恢复 tv 焦点，
                    // 斜杠会话在位不变。
                    ui.linkFieldFocused = false
                    editor.closePanel(
                        restore: .snapshot,
                        via: "link-cancel")
                }
                .font(FontFactory.font(size: f13, weight: .bold))
                .foregroundStyle(T.textMain)
                .padding(.horizontal, 14)
                .frame(minWidth: 76, minHeight: 44)
                .dialogButtonGlass()
                .background { panelCancelFrameProbe }
                Button(Lang.t("slash.link_insert")) { submitLinkForm() }
                    .font(FontFactory.font(size: f13, weight: .bold))
                    .foregroundStyle(T.onAccent)
                    .padding(.horizontal, 14)
                    .frame(minWidth: 76, minHeight: 44)
                    .dialogButtonGlass(tint: T.accent)
                    .background { panelSaveFrameProbe }
            }
            .background { panelBtnFrameProbe }
        }
        .padding(12)
        // 帧高 = min(所需高 linkPanelH， maxH)，
        // 超限滚动区收缩、按钮钉底不溢（线H）。
        .frame(height: min(
            ui.linkPanelH > 0
                ? ui.linkPanelH : 180, maxH))
        .overlayCard()
        .background { panelFrameProbe }
        .onAppear { ui.linkFieldFocused = true }
        .onDisappear { ui.linkFieldFocused = false }
    }

    private func submitLinkForm() {
        if editor.applyLink(url: ui.linkDraft) {
            ui.linkFieldFocused = false
            ui.linkDraft = ""
            ui.linkError = false
        } else {
            ui.linkError = true
        }
    }

    /// 原子子编辑 chip 行单点（变体/级别/勾
    /// 选/步进共用面语言；线E F2 栏钳宽收缩
    /// 时横滚内收，不挤压正文/溢出面板）。
    func atomChipRow(
        _ items: [(String, String)],
        selected: String,
        pick: @escaping (String) -> Void)
        -> some View {
        ScrollView(.horizontal,
                   showsIndicators: false) {
        HStack(spacing: 6) {
            ForEach(items, id: \.0) { item in
                Button(item.1) { pick(item.0) }
                    .lineLimit(1)
                    .fixedSize(horizontal: true,
                               vertical: false)
                    .accessibilityLabel(item.1)
                    .font(FontFactory.font(
                        size: f12, weight: .bold))
                    .foregroundStyle(
                        selected == item.0
                        ? T.onAccent : T.textMain)
                    .padding(.horizontal, 10)
                    .frame(minHeight: 32)
                    .background(
                        selected == item.0
                        ? T.accent : T.fillHover,
                        in: Capsule())
            }
        }
        }
    }


}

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
        GeometryReader { geo in
            let menuBid = editor.cardMenuBlockId ?? ""
            let blk = editor.blocks.first { $0.id == menuBid }
            let top = (blk?.frameMinY ?? 160)
                + (editor.twoPaneIndependent ? duoChrome.editorTopPad : 0)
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
            cardMenuPanel(block: blk, hasEdit: hasEdit)
                .frame(width: 216)
                .position(x: panelLeftX(block: blk,
                                        panelW: 216,
                                        viewW: geo.size.width)
                            + 108,
                          y: panelTop + panelH / 2)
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

    /// 浮层面板左缘（屏幕坐标）：锚触发块所在栏左缘，
    /// 视口两侧 12 钳制。单列/flow 下块的 frameMinX 已
    /// 是全内容坐标；independent 右栏是栏内坐标，须加
    /// 栏原点（边距 + 栏宽 + 栏距）。
    private func panelLeftX(block: BlockState?,
                            panelW: CGFloat,
                            viewW: CGFloat) -> CGFloat {
        guard let block else { return 16 }
        var x = 16 + block.frameMinX
        if editor.twoPaneIndependent && ui.wide,
           let idx = editor.blocks.firstIndex(
            where: { $0.id == block.id }),
           idx >= min(editor.columnBoundaryIndex,
                      editor.blocks.count) {
            let contentW = min(viewW, 1440)
            let margin = (viewW - contentW) / 2 + 16
            let gap = min(52, max(28, viewW * 0.032))
            // 右栏原点账（L-2 栏内距后）：左栏宽 =
            // （内容宽 − 横边距 32 − 线 1）/ 2，其后
            // 线 1 + 右内距（gap + 15）即右内容左缘。
            let colW = (contentW - 32 - 1) / 2
            x = margin + colW + 1 + gap + 15
                + block.frameMinX
        }
        return min(max(x, 12), max(12, viewW - panelW - 12))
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
                menuItem(icon: Icons.pencil, title: Lang.t("cardmenu.edit")) {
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
    /// 窗口量未到再退 frameMinY +（independent
    /// ? 155 : 0）。底安全距 12（Web 判翻 vh−8
    /// 的既有近似）。本层忽略键盘安全区，使
    /// geo.size.height / 上翻阈值按满屏计。
    var slashLayer: some View {
        GeometryReader { geo in
            let anchorId = editor.atomEdit?.blockId
                ?? editor.linkFormBlockId
                ?? editor.slashBlockId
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
                // 未回报判据与行宽同点：rowW==0。
                if b.rowW > 0 { return b.winMinY }
                return b.frameMinY
                    + (editor.twoPaneIndependent ? duoChrome.editorTopPad : 0)
            }()
            let bh = blk?.height ?? 24
            let panelW = slashPanelWidth(
                viewW: geo.size.width)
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
            let anchorTop = anchored
                ? editor.slashAnchorTopY : top
            let belowTop = anchored
                ? editor.slashAnchorBottomY + 10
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
            let needH = editor.atomEdit != nil
                || editor.linkFormBlockId != nil
                ? hRaw : 160
            let flipped = belowSpace < needH
                && aboveSpace > belowSpace
            let maxH = flipped
                ? min(320, max(aboveSpace, 120))
                : min(320, max(belowSpace, 120))
            let panelTop = flipped
                ? max(12, anchorTop - 10
                    - min(hRaw, maxH))
                : belowTop
            let h = max(min(hRaw, maxH), 0)
            Group {
                if editor.atomEdit != nil {
                    atomEditPanel(maxH: maxH)
                } else if editor.linkFormBlockId != nil {
                    linkFormPanel(maxH: maxH)
                } else {
                    slashPanel(maxH: maxH)
                }
            }
            .frame(width: panelW)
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
                x: slashPanelLeft(panelW: panelW,
                                  viewW: geo.size.width)
                    + panelW / 2,
                y: panelTop + h / 2)
        }
        // 锚 Y 为窗口系：本层须满屏忽略上下安全
        // 区，geo 原点才与窗口系重合；只忽略键盘
        // 时 geo 原点下移顶安全区（约 56），面板
        // 整体下偏同量（模拟器量测触发行下 66
        // 而非设计 10）。
        .ignoresSafeArea(.all, edges: [.top, .bottom])
        .transition(.opacity)
    }

    /// 斜杠面板宽（J2-F17，Web render.rs:637-650 公
    /// 式逐项移植）：每行估宽 = 24（图标槽）+ 10（行
    /// 间距）+ 标题字数 ×16 +（有 shortcut 时 8 +
    /// 其字数 ×8）+ 22（行右内距），分组命令另 +20
    /// （最近丸预留）；内容宽初值 240、全命令取大；
    /// 面板宽 = min(360, max(220, 内容宽 + 12,
    /// 视口宽 − 24))。标题取当前呈现串（SlashCmds
    /// 数据表即呈现源，与 Web 的 i18n t() 同源口
    /// 径；i18n I4 换键后自动跟随）。
    private func slashPanelWidth(viewW: CGFloat) -> CGFloat {
        var maxContent: CGFloat = 240
        for c in SlashCmds.all {
            var w: CGFloat = 24 + 10
                + CGFloat(c.title.count) * 16 + 22
            if !c.shortcut.isEmpty {
                w += 8 + CGFloat(c.shortcut.count) * 8
            }
            if c.group > 0 { w += 20 }
            if w > maxContent { maxContent = w }
        }
        return min(360, max(220, maxContent + 12,
                            viewW - 24))
    }

    /// 斜杠面板左缘（J2-F18，Web render.rs:650）：
    /// left = min(视口宽 − 面板宽 − 12, 锚 X − 8)，
    /// 再钳 ≥12（窗口左缘即视口左缘 vx=0）。
    private func slashPanelLeft(panelW: CGFloat,
                                viewW: CGFloat) -> CGFloat {
        max(min(viewW - panelW - 12,
                editor.slashAnchorX - 8), 12)
    }

    /// 斜杠面板首帧构成估高（实测回写前避免跳变）：
    /// 16（内距）+ 组头数 × 30 + 行数 × 48，钳
    /// [48, 320]；空态约 120。与 slashPanel 同源
    /// （SlashCmds.rows 单源计数）。
    private func slashEstimateH() -> CGFloat {
        let rows = SlashCmds.rows(editor.slashQuery)
        var headers = 0
        var cmds = 0
        for r in rows {
            switch r {
            case .head: headers += 1
            case .cmd: cmds += 1
            }
        }
        let est: CGFloat = cmds == 0
            && !editor.slashQuery.isEmpty
            ? 120
            : 16 + CGFloat(headers) * 30
                + CGFloat(cmds) * 48
        return min(max(est, 48), 320)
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
        return VStack(alignment: .leading, spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if !hasCmd {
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
                        }
                    }
                    .padding(8)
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
                .foregroundStyle(
                    T.glassSubtitle.opacity(0.45))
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
            .opacity(0.75)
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
                T.glassSubtitle.opacity(0.8))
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
                    .foregroundStyle(T.accent)
                    .frame(width: 24, height: 24)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        slashHlText(cmd.title, query: query,
                                    size: f14,
                                    weight: .bold,
                                    color: T.textMain)
                        if recent {
                            // 最近丸（Web .slash-recent-
                            // pill + 面板覆盖口径，J2-F24）：
                            // 字 11、glass-label 色、pad
                            // 2/6、胶囊 glass-control 底 +
                            // 0.5 glass-control 边。
                            Text(Lang.t("slash.recent_pill"))
                                .font(FontFactory.font(size: f11, weight: .regular))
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
                    slashHlText(cmd.sub, query: query,
                                size: f12, weight: .regular,
                                color: T.glassSubtitle)
                        .lineLimit(1)
                }
                Spacer()
                if !cmd.shortcut.isEmpty {
                    Text(cmd.shortcut)
                        .font(.system(size: f11,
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
                        .opacity(0.78)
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
            TextField("", text: Binding(
                        get: { ui.linkDraft },
                        set: { ui.linkDraft = $0
                               ui.linkError = false }),
                      prompt: Text("https://example.com")
                        .foregroundStyle(T.glassSubtitle))
                .font(FontFactory.font(size: f14, weight: .regular))
                .keyboardType(.URL)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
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
                .focused($linkFieldFocused)
                .onSubmit { submitLinkForm() }
            if ui.linkError {
                Text(Lang.t("slash.link_invalid"))
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.danger)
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
                    // 回命令列表（Web 口径，与 Esc 同）。
                    editor.linkFormBlockId = nil
                }
                .font(FontFactory.font(size: f13, weight: .bold))
                .foregroundStyle(T.textMain)
                .padding(.horizontal, 14)
                .frame(minWidth: 76, minHeight: 44)
                .dialogButtonGlass()
                Button(Lang.t("slash.link_insert")) { submitLinkForm() }
                    .font(FontFactory.font(size: f13, weight: .bold))
                    .foregroundStyle(T.onAccent)
                    .padding(.horizontal, 14)
                    .frame(minWidth: 76, minHeight: 44)
                    .dialogButtonGlass(tint: T.accent)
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
        .onAppear { linkFieldFocused = true }
    }

    private func submitLinkForm() {
        if editor.applyLink(url: ui.linkDraft) {
            ui.linkDraft = ""
            ui.linkError = false
        } else {
            ui.linkError = true
        }
    }

    /// 原子子编辑 chip 行单点（变体/级别/勾
    /// 选/步进共用面语言）。
    func atomChipRow(
        _ items: [(String, String)],
        selected: String,
        pick: @escaping (String) -> Void)
        -> some View {
        HStack(spacing: 6) {
            ForEach(items, id: \.0) { item in
                Button(item.1) { pick(item.0) }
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


    /// MD 悬浮条（恢复 122 mdBarLayer 形态、
    /// 用户 2026-12-06 裁定）：胶囊控件本身悬
    /// 浮于系统键盘上方、无条形底衬——有非零
    /// 选区 = 套用项胶囊横滑条（项集 = 基础组，
    /// 普查 F6；点项 applySlashFromSelection
    /// 套用不丢选区）；仅光标 = 样式钮胶囊开
    /// 浏览面板（openSlashBrowse、入口③）。呈
    /// 现条件与 122 同：编辑会话在位 ∧ 斜杠面
    /// 板未开（面板在位时条让位），挂载点在
    /// EditorView 本体 ZStack、显隐随键盘（宿
    /// 主层以 kbVisible 把关）。
    /// 停靠：底距认 EditorUI.kbHeight（键盘通知
    /// end 帧真高，与 kbVisible 同一单点喂入），
    /// 胶囊外框底边紧贴键盘顶（间距 ≤1，用户
    /// 2026-12-08 裁定；选中态套用条同层同口
    /// 径）；层帧显式满幅（Spacer 顶底定位有
    /// 据）。本层必须忽略键盘与容器底安全区
    /// ——kbHeight 帧高已含主屏指示条区，宿主
    /// ZStack 若再计容器 bottom inset（34）会
    /// 双计、胶囊距键盘约 40（模拟器量测实
    /// 证）；contentArea 已单独免疫，条须自身
    /// 双免疫才能让 kbHeight 按满屏语义生效。
    var mdBarLayer: some View {
        Group {
            if editor.slashBlockId == nil,
               editor.editingBlockId != nil
                || editor.focusBlockId != nil {
                VStack(spacing: 0) {
                    Spacer()
                    Group {
                        if editor.liveSelHasRange {
                            // 选中态工具栏整体居中、固
                            // 定显示 4 个控件、其余横滑
                            // 同样固定 4 个（用户
                            // 2026-12-08 裁定）：单控件
                            // 定宽 = 可用宽四等分（封顶
                            // 96），容器宽恒 4 控件 +
                            // 3 间距并居中，第五个起横
                            // 向滚动进入同一 4 槽位。
                            let slotW = min(
                                96 * duoChrome.chromeScale,
                                max(64 * duoChrome.chromeScale,
                                    (ui.viewW - 20 - 18)
                                        / 4))
                            ScrollView(.horizontal,
                                       showsIndicators:
                                        false) {
                                HStack(spacing: 6) {
                                    ForEach(
                                        SlashCmds.all
                                            .filter {
                                                $0.group == 0
                                            },
                                        id: \.act) {
                                        cmd in
                                        Button {
                                            editor
                                                .applySlashFromSelection(
                                                    cmd.act)
                                        } label: {
                                            HStack(
                                                spacing: 4) {
                                                // 标题三项图标
                                                // 乘 iconScale
                                                // 字号梯度（与
                                                // 斜杠行同单源，
                                                // 2026-12-11
                                                // 裁定4：此前三
                                                // 项同呈 AA 同
                                                // 号无别）；其余
                                                // 项 iconScale
                                                // 恒1不变。
                                                Image(
                                                    systemName:
                                                        cmd.icon)
                                                    .font(FontFactory
                                                        .font(
                                                            size: f13 * duoChrome.chromeScale * cmd.iconScale,
                                                            weight: .regular))
                                                Text(cmd
                                                    .title)
                                                    .lineLimit(1)
                                                    .minimumScaleFactor(0.8)
                                            }
                                            .font(FontFactory
                                                .font(
                                                    size: f13 * duoChrome.chromeScale,
                                                    weight: .regular))
                                            .foregroundStyle(
                                                T.textMain)
                                            .padding(
                                                .horizontal,
                                                10)
                                            .padding(
                                                .vertical,
                                                6 * duoChrome.chromeScale)
                                            .frame(width: slotW)
                                            .glassControl(
                                                radius:
                                                    Radius.pill)
                                        }
                                        .buttonStyle(
                                            .plain)
                                    }
                                }
                                .padding(.horizontal,
                                         0)
                            }
                            .frame(width: slotW * 4 + 18)
                            .frame(maxWidth: .infinity)
                        } else {
                            // 胶囊按钮居中（用户
                            // 2026-12-08 裁定：左侧改
                            // 居中）。
                            HStack(spacing: 0) {
                                Spacer()
                                Button {
                                    editor
                                        .openSlashBrowse()
                                } label: {
                                    // / 菜单入口字形
                                    // （斜杠+双块，
                                    // SlashMenuGlyph
                                    // 单源；胶囊尺寸/
                                    // 贴键盘间距不动）。
                                    SlashMenuGlyph()
                                        .stroke(
                                            T.textMain,
                                            style: StrokeStyle(
                                                lineWidth: 1.6 * duoChrome.chromeScale,
                                                lineCap: .round,
                                                lineJoin: .round))
                                        .frame(width: 22 * duoChrome.chromeScale,
                                               height: 22 * duoChrome.chromeScale)
                                        .frame(width: 40 * duoChrome.chromeScale,
                                               height: duoChrome.mdBarCapsuleH)
                                        .glassControl(
                                            radius:
                                                Radius.pill)
                                }
                                // P-06：纯图标钮补标签
                                // （三入口③样式钮）。
                                .accessibilityLabel(
                                    Lang.t(
                                        "a11y.md_styles"))
                                .buttonStyle(.plain)
                                Spacer()
                            }
                            .padding(.horizontal, 10)
                        }
                    }
                }
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
                .padding(.bottom,
                         ui.kbHeight
                             + duoChrome.kbCapsuleGap)
            }
        }
        .ignoresSafeArea(.all, edges: .bottom)
        // 键盘帧动画同步（体检线3 A1）：kbHeight
        // 在 WillShow/ChangeFrame 瞬时置终值，无
        // 动画事务则胶囊先于键盘到位、升降过程
        // 间距不恒 ≤1。按通知自带时长动画停靠
        // 底距，与键盘同拍落定（稳态间距仍 1）。
        .animation(.easeOut(
            duration: ui.kbAnimDuration),
            value: ui.kbHeight)
    }

}


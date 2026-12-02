// 编辑器模型层（上帝文件拆分 B14 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。SlashCmd + SlashCmds +
// ImageTarget + EditorScrollState + EditorModel（编辑器
// 状态共享最密的模型单点：块状态/选区/撤销接线/斜杠
// 命令/导出动作）整段迁出。
import Foundation
import SwiftUI
import UIKit

// ── 斜杠命令表（Web render.rs SLASH_CMDS 逐项移植：
// 标题/副标题存语言包键、呈现经 Lang.t 解析（I4 批
// 换键，与 Web 存键同构）；kw/py 为过滤全集） ──
struct SlashCmd {
    var act: String
    var oid: String
    /// 原版 type（过滤 haystack 一员，Web render.rs
    /// SLASH_CMDS.ty 逐项对表）。
    var ty: String
    var icon: String
    /// 标题/副标题存键（titleLangKey/subLangKey），
    /// title/sub 计算属性即解析面——rows 过滤/排序/
    /// 面板渲染等全部消费方零感知、随语言即时重演
    /// 算。字段名避与 PermKind.titleKey 同名（深检
    /// D4 按同名声明溯源、同名存储属性会遮蔽之）。
    var titleLangKey: String
    var subLangKey: String
    var title: String { Lang.t(titleLangKey) }
    var sub: String { Lang.t(subLangKey) }
    var shortcut: String
    var group: Int  // 0 基础、1 媒体
    var kw: String
    var py: String

    /// 斜杠行图标相对字号（标题梯度派生单点）：标题三
    /// 项共用同一 textformat.size 字形，此前与全表同号
    /// 渲染、三档无别。按编辑器标题字号梯度成比例——
    /// Marks.headingPointSize(level) / 28（梯度顶即 H1
    /// 本值）：H1 恒 1（与其余行同大）、H2 = 23/28、
    /// H3 = 20/28，单调递减且相邻差 ≥ 2.5pt（以行标准
    /// 字号 20–24 计），肉眼可辨。其余命令恒 1。消费
    /// 面（slashRow）只乘此值、不写档位数字。
    var iconScale: CGFloat {
        switch act {
        case "heading1":
            return Marks.headingPointSize(level: 1) / 28
        case "heading2":
            return Marks.headingPointSize(level: 2) / 28
        case "heading3":
            return Marks.headingPointSize(level: 3) / 28
        default: return 1
        }
    }
}

enum SlashCmds {
    static let all: [SlashCmd] = [
        .init(act: "heading1", oid: "heading", ty: "heading", icon: Icons.textformatSize, titleLangKey: "slash.heading1", subLangKey: "slash.heading1_sub", shortcut: "# ", group: 0, kw: "h1 heading 标题 一级", py: "bt1"),
        .init(act: "heading2", oid: "heading2", ty: "heading", icon: Icons.textformatSize, titleLangKey: "slash.heading2", subLangKey: "slash.heading2_sub", shortcut: "## ", group: 0, kw: "h2 heading2 标题 二级", py: "bt2"),
        .init(act: "heading3", oid: "heading3", ty: "heading", icon: Icons.textformatSize, titleLangKey: "slash.heading3", subLangKey: "slash.heading3_sub", shortcut: "### ", group: 0, kw: "h3 heading3 标题 三级", py: "bt3"),
        .init(act: "paragraph", oid: "paragraph", ty: "paragraph", icon: Icons.textAlignleft, titleLangKey: "slash.paragraph", subLangKey: "slash.paragraph_sub", shortcut: "", group: 0, kw: "p paragraph 文本", py: "wb"),
        .init(act: "quote", oid: "quote", ty: "quote", icon: Icons.quoteOpening, titleLangKey: "slash.quote", subLangKey: "slash.quote_sub", shortcut: "> ", group: 0, kw: "q quote 引用", py: "yy"),
        .init(act: "todo", oid: "todo", ty: "todo", icon: Icons.checklist, titleLangKey: "slash.todo", subLangKey: "slash.todo_sub", shortcut: "[ ] ", group: 0, kw: "t todo 待办", py: "db"),
        .init(act: "divider", oid: "divider", ty: "divider", icon: Icons.minus, titleLangKey: "slash.divider", subLangKey: "slash.divider_sub", shortcut: "---", group: 0, kw: "d divider 分割线", py: "fgx"),
        .init(act: "bold", oid: "bold", ty: "inline_bold", icon: Icons.bold, titleLangKey: "slash.bold", subLangKey: "slash.bold_sub", shortcut: "** **", group: 0, kw: "b bold 加粗 粗体", py: "jc"),
        .init(act: "italic", oid: "italic", ty: "inline_italic", icon: Icons.italic, titleLangKey: "slash.italic", subLangKey: "slash.italic_sub", shortcut: "* *", group: 0, kw: "i italic 斜体 倾斜", py: "xt"),
        .init(act: "highlight", oid: "highlight", ty: "inline_highlight", icon: Icons.highlighter, titleLangKey: "slash.highlight", subLangKey: "slash.highlight_sub", shortcut: "== ==", group: 0, kw: "h highlight 高亮", py: "gl"),
        .init(act: "codeBlock", oid: "codeBlock", ty: "code_block", icon: Icons.chevronLeftForwardslashChevronRight, titleLangKey: "slash.code_block", subLangKey: "slash.code_block_sub", shortcut: "```", group: 0, kw: "code codeblock 代码块", py: "dmk"),
        .init(act: "mathBlock", oid: "mathBlock", ty: "math_block", icon: Icons.sum, titleLangKey: "slash.math_block", subLangKey: "slash.math_block_sub", shortcut: "$$", group: 0, kw: "math formula block 公式块", py: "gsk"),
        .init(act: "bulletList", oid: "unorderedList", ty: "unordered_list", icon: Icons.listBullet, titleLangKey: "slash.bullet_list", subLangKey: "slash.bullet_list_sub", shortcut: "- ", group: 0, kw: "list ul 无序列表 列表", py: "wxl"),
        .init(act: "numberList", oid: "orderedList", ty: "ordered_list", icon: Icons.listNumber, titleLangKey: "slash.number_list", subLangKey: "slash.number_list_sub", shortcut: "1. ", group: 0, kw: "ol list 有序列表 列表", py: "yxl"),
        .init(act: "callout", oid: "callout", ty: "callout", icon: Icons.exclamationmarkBubble, titleLangKey: "slash.callout", subLangKey: "slash.callout_sub", shortcut: "> [!]", group: 0, kw: "callout note tip warning 提示 警告", py: "callout"),
        .init(act: "link", oid: "link", ty: "inline_link", icon: Icons.link, titleLangKey: "slash.link", subLangKey: "slash.link_sub", shortcut: "[](url)", group: 0, kw: "l link 链接 超链接", py: "lj"),
        .init(act: "code", oid: "code", ty: "inline_code", icon: Icons.chevronLeftForwardslashChevronRight, titleLangKey: "slash.code", subLangKey: "slash.code_sub", shortcut: "` `", group: 0, kw: "c code 代码 内联", py: "dm"),
        .init(act: "mathInline", oid: "mathInline", ty: "inline_math", icon: Icons.function, titleLangKey: "slash.math_inline", subLangKey: "slash.math_inline_sub", shortcut: "$ $", group: 0, kw: "math formula inline 公式 行内", py: "gs"),
        .init(act: "strikethrough", oid: "strikethrough", ty: "inline_strike", icon: Icons.strikethrough, titleLangKey: "slash.strikethrough", subLangKey: "slash.strikethrough_sub", shortcut: "~~ ~~", group: 0, kw: "s strike strikethrough 删除线", py: "scx"),
        .init(act: "imgTextCard", oid: "imgTextCard", ty: "imgTextCard", icon: Icons.docRichtext, titleLangKey: "slash.img_text_card", subLangKey: "slash.img_text_card_sub", shortcut: "", group: 1, kw: "image text card 图文 卡片", py: "twkp"),
        .init(act: "imageTextRow", oid: "imageTextRow", ty: "imageTextRow", icon: Icons.rectangleSplit2x1, titleLangKey: "slash.image_text_row", subLangKey: "slash.image_text_row_sub", shortcut: "", group: 1, kw: "image text row 图文 混排 左右", py: "twhp"),
        .init(act: "musicCard", oid: "musicCard", ty: "musicCard", icon: Icons.musicNote, titleLangKey: "slash.music_card", subLangKey: "slash.music_card_sub", shortcut: "", group: 1, kw: "m music 音乐 卡片", py: "yykp"),
        .init(act: "image", oid: "image", ty: "image", icon: Icons.photo, titleLangKey: "slash.image", subLangKey: "slash.image_sub", shortcut: "", group: 1, kw: "i image 图片", py: "tp"),
        .init(act: "gallery", oid: "gallery", ty: "gallery", icon: Icons.photoOnRectangleAngled, titleLangKey: "slash.gallery", subLangKey: "slash.gallery_sub", shortcut: "", group: 1, kw: "g gallery 画廊", py: "hl"),
    ]

    /// 面板行单源（Web render.rs SlashPanel 的 rows
    /// 构成）：面板渲染、首帧估高、键盘导航三方共用
    /// 同一序列——组头行 + 命令行（cidx = 命令行序，
    /// 选中态按此索引）。空查询 = 最近（置顶）+ 基
    /// 础/媒体两组（组内剔除最近）；有查询 = 命中重
    /// 排（Web 口径）：hay = title+sub+kw+ty+py 小
    /// 写 contains；前缀命中（title+kw 或 py 前缀）
    /// 优先、余按标题 localeCompare zh-Hans-CN。
    enum Row {
        case head(String)
        case cmd(SlashCmd, recent: Bool, cidx: Int)
    }

    static func normQuery(_ q: String) -> String {
        q.trimmingCharacters(in: .whitespaces).lowercased()
    }

    static func rows(_ q: String) -> [Row] {
        let query = normQuery(q)
        var out: [Row] = []
        var cidx = 0
        if query.isEmpty {
            let recents = recents()
            let recentActs = Set(recents.map(\.act))
            if !recents.isEmpty {
                out.append(.head(Lang.t("slash.recent")))
                for c in recents {
                    out.append(.cmd(c, recent: true,
                                    cidx: cidx))
                    cidx += 1
                }
            }
            for (g, key) in [(0, "slash.group_basic"),
                             (1, "slash.group_media")] {
                let items = all.filter {
                    $0.group == g
                        && !recentActs.contains($0.act)
                }
                if items.isEmpty { continue }
                out.append(.head(Lang.t(key)))
                for c in items {
                    out.append(.cmd(c, recent: false,
                                    cidx: cidx))
                    cidx += 1
                }
            }
            return out
        }
        var hits = all.filter { c in
            (c.title + " " + c.sub + " " + c.kw + " "
                + c.ty + " " + c.py)
                .lowercased().contains(query)
        }
        hits.sort { a, b in
            func starts(_ c: SlashCmd) -> Int {
                ((c.title + " " + c.kw).lowercased()
                    .hasPrefix(query)
                    || c.py.hasPrefix(query)) ? 0 : 1
            }
            let sa = starts(a), sb = starts(b)
            if sa != sb { return sa < sb }
            return a.title.compare(
                b.title,
                locale: Locale(identifier: "zh-Hans-CN"))
                == .orderedAscending
        }
        for c in hits {
            out.append(.cmd(c, recent: false, cidx: cidx))
            cidx += 1
        }
        return out
    }

    /// 行序中的命令列（键盘导航/回车执行按 slashSel
    /// 索引此列）。
    static func rowCommands(_ q: String) -> [SlashCmd] {
        rows(q).compactMap { r in
            if case .cmd(let c, _, _) = r { return c }
            return nil
        }
    }

    /// 命中切分（Web slash_hl_parts 逐字移植）：首
    /// 个大小写不敏感命中切 pre/mid/post；q 须已规
    /// 范化（小写）；文本字符的小写形须恰为单字符
    /// 且与 q 对应字符全等。无命中 mid = nil。
    static func hlParts(_ text: String, _ q: String)
        -> (pre: String, mid: String?, post: String) {
        let miss = (text, nil as String?, "")
        if q.isEmpty || text.isEmpty { return miss }
        let t = Array(text)
        let p = Array(q)
        if p.isEmpty || p.count > t.count { return miss }
        outer: for i in 0...(t.count - p.count) {
            for (j, qc) in p.enumerated() {
                let low = String(t[i + j]).lowercased()
                if low.count != 1
                    || low.first != qc {
                    continue outer
                }
            }
            return (String(t[..<i]),
                    String(t[i..<(i + p.count)]),
                    String(t[(i + p.count)...]))
        }
        return miss
    }

    static func recents() -> [SlashCmd] {
        let ids = UserDefaults.standard
            .stringArray(forKey: "slashRecentOids") ?? []
        return ids.compactMap { oid in
            all.first { $0.oid == oid }
        }
    }

    static func recordRecent(_ act: String) {
        guard let cmd = all.first(where: { $0.act == act })
        else { return }
        var ids = UserDefaults.standard
            .stringArray(forKey: "slashRecentOids") ?? []
        ids.removeAll { $0 == cmd.oid }
        ids.insert(cmd.oid, at: 0)
        UserDefaults.standard.set(Array(ids.prefix(6)),
                                  forKey: "slashRecentOids")
    }
}

// ── 编辑器 ─────────────────────────────────────────
struct ImageTarget: Identifiable {
    let id = UUID()
    var fileId: String?
    var urlString: String?
    var name: String
}

/// 编辑页滚动状态（独立对象）：scrollY 的发布只失效
/// 观察它的页眉子树。教训——ObservableObject 订阅是
/// 对象粒度，scrollY 与 EditorUI 共居一对象时，滚动
/// 逐帧发布会连带整个编辑页重演算（0.9.6 隔离无效
/// 的根源，三线审计定案）。
final class EditorScrollState: ObservableObject {
    @Published var scrollY: CGFloat = 0
    var maxScrollY: CGFloat = 0
    /// 静止基线（首个有效探针值捕获）与捕获时的形态；
    /// 形态切换即作废重捕。0.9.9 曾改常数 168 推算，
    /// 与真机探针实际静止值不符、页眉开篇即紧凑——
    /// 退回捕获制（0.9.7 真机形态）并加两道守卫。
    var baseY: CGFloat?
    var baseMode = -1
    /// SCROLL 轨迹打点节流（诊断用）：上次记行值与时刻。
    var traceY: CGFloat = .nan
    var traceAt: Date = .distantPast
}

final class EditorModel: ObservableObject {
    let scrollState = EditorScrollState()
    @Published var title: String
    @Published var blocks: [BlockState]
    @Published var draggingId: String?
    @Published var dragDy: CGFloat = 0
    /// 落位回弹（M20）：drop 后被拖块在新位的起始偏
    /// 移，弹簧归零（settleId 标记块、settleDy 偏移）。
    @Published var settleId: String?
    @Published var settleDy: CGFloat = 0
    @Published var imageTarget: ImageTarget?
    /// 图片页路由单点（fix_image_tap_regression）：
    /// 全部可开面（图块/gallery 瓦/附件整幅图与
    /// 图片文件行/图文卡图区）的点按恒经此置位
    /// imageTarget、呈现由转场宿主订阅单点承接；
    /// 无名回退（imgpage.untitled）在此收口，各
    /// 面不再自拼 ImageTarget——路由全集以本函
    /// 数调用点普查为准（verify [70] 锁）。
    func presentImagePage(fileId: String?,
                          urlString: String?,
                          name: String?) {
        imageTarget = ImageTarget(
            fileId: fileId, urlString: urlString,
            name: name ?? Lang.t("imgpage.untitled"))
    }
    @Published var bgColor: String?
    /// 背景图引用（feat_bg_image_option）：附件
    /// fileId、nil = 无图。与 bgColor 并存（选图
    /// 不清色、作回落），呈现派生图优先；生效与
    /// 清除的单点在 applyBgSheetColor/setBgImage。
    @Published var bgImageFileId: String?
    /// 双栏布局锚（Web MemoLayout 口径）：{version, mode,
    /// left, right}，left/right 为两栏块 id 名单；persist
    /// 时写回 raw["layout"]，与 Web 互通同一字段。
    @Published var layout: [String: Any]?
    /// 双栏独立滚动模式（true=independent、false=flow）。
    /// 决议序同 Web：layout.mode 在位优先；有 layout 无
    /// mode 默认 independent（G-2）；无 layout 读用户默认。
    @Published var twoPaneIndependent = false
    /// 当前是否处于宽屏双栏呈现（EditorView 同步进来，
    /// 供拖拽栏内钳制与落锚判定）。
    var columnsActive = false
    private var anchorCaptureDone = false
    @Published var focusBlockId: String?
    @Published var focusCaretEnd = false
    @Published var editingBlockId: String?
    /// 跨块虚拟选区（F-09 一期，MomentXSel.swift /
    /// MomentXSelBridge.swift）：模型层选区状态单
    /// 点，桥接层状态机维护；nil = 无跨块选区（原
    /// 生选区收拢在锚点块内）。
    @Published var xsel: XSel?
    /// 原子块选中态（F-08，Web sel_block 同位）：段
    /// 首退格撞原子前驱时置位、行面描边呈现；纯视
    /// 图态不落盘，键盘永不据此删块（Web 选中态下
    /// 退格/删除一律无操作、删块走卡菜单明路）。
    /// 清除面：进入文本编辑（didBeginEditing）、选
    /// 中块被删、再次退格撞另一原子块时覆写。
    @Published var selectedBlockId: String?
    /// 空图占位点按 → 选图替换该块（EditorView 呈现）。
    @Published var showReplacePicker = false
    var replaceImageBlockId: String?

    func replaceImage(fileId: String) {
        guard let id = replaceImageBlockId,
              let b = blocks.first(where: { $0.id == id })
        else { return }
        pushHistory()
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        attrs["fileId"] = fileId
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        replaceImageBlockId = nil
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT card replace image \(id) fid=\(fileId)")
    }

    // ── 卡片浮层菜单 + 卡编辑态（F1/F2，Web layers.rs
    // CardMenuLayer 口径）──
    // 卡片防误触机制的成员单点：拾起菜单路由（BlockRow
    // .isCardType）与结构守卫分类（BlockState
    // .isStructuralAtomic）同集消费——成员的编辑/删除
    // 只经拾起卡菜单、键盘永不删除/溶解成员。基线 =
    // Web CARD_MENU_TYPES 九型；codeBlock 与
    // embedCard 为原生扩展（用户 2026-11-28 指令：
    // 代码块接入本机制 + 全块型普查归一，定案
    // impl_card_guard_unify.md）：codeBlock 是源码态
    // 字面块（Web B11 同类），embedCard 是原子兜底
    // 块、二者原先游离于集外（代码块走文本合并流四
    // 向可溶解、embedCard 拾起误走块菜单）。与 Web
    // 的此两处差异为有意偏离、报告在案。其中可进编
    // 辑态/有编辑动作的为 editCardTypes（Web
    // has_edit 名单），musicCard 的「编辑」是即时输
    // URL 动作、不设持续编辑态；新成员不入
    // editCardTypes——菜单只出「删除此块」（与
    // divider/attachment/video/link-card 同形态），
    // 代码块打字编辑仍是点按直入（其主功能路径）。
    static let cardMenuTypes: Set<String> = [
        "imgTextCard", "imageTextRow", "image", "gallery",
        "musicCard", "link-card", "attachment", "video",
        "divider", "codeBlock", "embedCard",
    ]
    static let editCardTypes: Set<String> = [
        "imgTextCard", "imageTextRow", "image", "gallery",
        "musicCard",
    ]
    @Published var cardMenuBlockId: String?
    @Published var cardEditBlockId: String?
    /// 头像编辑态哨兵 id（feat_avatar_longpress_
    /// gate，用户 2026-11-30 裁定 D-7）：头像非
    /// 块、无块 id，其编辑态借同一 cardEditBlockId
    /// 状态机承载——判定仍走 isCardEditing 单点、
    /// 退出汇聚（行点按/容器点按/完成/Esc）与卡
    /// 全共用，不另起第二套状态。块 id 恒 b- 前
    /// 缀、与哨兵不撞。
    static let avatarEditId = "__avatar__"
    /// 块类型转换菜单（0.9.47）：由按压引擎拾起呈现
    /// （替代已删的 .contextMenu），状态与呈现见
    /// EditorView.blockMenuLayer。
    @Published var blockMenuBlockId: String?

    /// 蓝框出现谓词（单点，fix_card_edit_chrome_
    /// lifecycle）：卡编辑态的唯一判定——呈现
    /// （BlockRow 蓝框）与各消费面（拖拽退场/图
    /// 区点按分流/图库编辑门）只读本谓词，不再各
    /// 写 cardEditBlockId == id（手写出现条件曾
    /// 散在六处、任一处漂移即框与状态脱钩）。
    func isCardEditing(_ id: String) -> Bool {
        cardEditBlockId == id
    }

    /// 进入卡编辑态（状态机写单点）：卡菜单「编
    /// 辑」项唯一进入口（EditorView.cardMenuEdit-
    /// Action 消费），与 exitCardEdit 成对、Diag
    /// 同前缀。
    func enterCardEdit(_ block: BlockState) {
        cardEditBlockId = block.id
        DiagLog.shared.log(.info,
            "EDIT card edit enter \(block.id) "
            + "(\(block.type))")
    }

    /// 头像进入编辑态（与 enterCardEdit 同状态机
    /// 写面、Diag 同前缀）：标题坞头像长按唯一进
    /// 入口；进入后点按头像才走换图链（门禁与图
    /// 片类卡块同规，用户 2026-11-30 裁定）。
    func enterAvatarEdit() {
        cardEditBlockId = Self.avatarEditId
        avatarEditEnteredAt = Date()
        DiagLog.shared.log(.info,
            "EDIT card edit enter \(Self.avatarEditId) "
            + "(avatar)")
    }

    /// 头像编辑态进入时刻：区分「进入长按的收尾
    /// 抬手」与「进入后的新点按」——长按手势与钮
    /// 点按孰先孰后不押框架手势仲裁的未文档化次
    /// 序，由本时戳在分流点确定性判定（见
    /// avatarTapIsEnterTail）。
    private var avatarEditEnteredAt: Date?

    /// 头像分流点的收尾抬手判定：进入后 0.3s 内
    /// 的点按判为同触摸序列的抬手、吞掉不走换图
    /// 链；其后的点按（人类节奏恒逾此窗）放行。
    func avatarTapIsEnterTail() -> Bool {
        guard let t = avatarEditEnteredAt else {
            return false
        }
        return Date().timeIntervalSince(t) < 0.3
    }

    /// 行点按的卡编辑态退出汇聚（单点）：任一行
    /// 被点按时，若正编辑的是别的卡则退出（Web
    /// 点卡外退出编辑态口径）；点编辑卡自身行不
    /// 退（行内分流自理）。BlockRow 的
    /// simultaneousGesture 与自检驱动行面 tap 动
    /// 作同体调用本点；内容区惰性区域（行间空
    /// 白/热区）的点按由 EditorView 容器级 tap
    /// 直调 exitCardEdit。
    func noteRowTap(_ id: String) {
        if let eid = cardEditBlockId, eid != id {
            exitCardEdit(via: "tapRow")
        }
    }

    func exitCardEdit(via: String) {
        guard let id = cardEditBlockId else { return }
        cardEditBlockId = nil
        if id == Self.avatarEditId {
            avatarEditEnteredAt = nil
        }
        // 图库排序会话随卡编辑态收口（F-14）：防拖拽
        // 中途退出后 armed 旗残留、下一拖漏压历史。
        endGalleryReorder()
        DiagLog.shared.log(.info,
            "EDIT card edit exit \(id) (\(via))")
    }

    // 图库选图（编辑态）：add = 多选追加、replace =
    // 单选换指定张；状态由 EditorView 的 sheet 消费。
    @Published var showGalleryAddPicker = false
    @Published var showGalleryReplacePicker = false
    var galleryPickBlockId: String?
    var galleryReplaceIndex: Int?

    func applyGalleryAdd(blockId: String, fileIds: [String]) {
        guard let b = blocks.first(where: { $0.id == blockId }),
              !fileIds.isEmpty else { return }
        pushHistory()
        endGalleryReorder()
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        var items = attrs["items"] as? [[String: Any]] ?? []
        for fid in fileIds {
            items.append(["fileId": fid])
        }
        attrs["items"] = items
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT gallery add \(blockId) +\(fileIds.count)")
    }

    func applyGalleryReplace(blockId: String, index: Int,
                             fileId: String) {
        guard let b = blocks.first(where: { $0.id == blockId })
        else { return }
        pushHistory()
        endGalleryReorder()
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        var items = attrs["items"] as? [[String: Any]] ?? []
        guard items.indices.contains(index) else { return }
        items[index] = ["fileId": fileId]
        attrs["items"] = items
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT gallery replace \(blockId) idx=\(index)")
    }

    /// 图库删项（F-14，2026-11-27 裁定原生增强；Web
    /// 同缺）：只摘节点里的项引用——附件字节与清单
    /// 登记不删（现行口径：FFI 无附件删除面，换图/
    /// 删块同样只摘引用、字节留存待备份层处理），与
    /// applyGalleryReplace 的旧图处置同轨。删空后回
    /// GalleryBlockView 的空态双占位（加图路现成）。
    func applyGalleryRemove(blockId: String, index: Int) {
        guard let b = blocks.first(where: { $0.id == blockId })
        else { return }
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        var items = attrs["items"] as? [[String: Any]] ?? []
        guard items.indices.contains(index) else { return }
        pushHistory()
        endGalleryReorder()
        items.remove(at: index)
        attrs["items"] = items
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT gallery remove \(blockId) idx=\(index)"
            + " left=\(items.count)")
    }

    /// 图库排序会话（F-14）：编辑态瓦长按拖拽期间的
    /// 实时换位。历史只在会话首动压一次（一拖 = 一
    /// 个撤销步，与块拖拽 commitDrag 的单步口径同）；
    /// 会话由 endGalleryReorder / 退出卡编辑态收口，
    /// 其余离散操作（加/换/删）自带压栈、亦复位此旗。
    private var galleryReorderArmed = false
    /// 拖拽中的源瓦位（拖起时写、dropEntered 链式
    /// 跟进、会话收口清零）：同进程内拖拽的源位传
    /// 递走模型侧会话变量，不经 NSItemProvider 异
    /// 步读回。
    var galleryDragTileIndex: Int?

    func applyGalleryMove(blockId: String, from: Int,
                          to: Int) {
        guard from != to,
              let b = blocks.first(where: { $0.id == blockId })
        else { return }
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        var items = attrs["items"] as? [[String: Any]] ?? []
        guard items.indices.contains(from),
              items.indices.contains(to) else { return }
        if !galleryReorderArmed {
            pushHistory()
            galleryReorderArmed = true
        }
        let it = items.remove(at: from)
        items.insert(it, at: to)
        attrs["items"] = items
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT gallery move \(blockId) \(from)->\(to)")
    }

    func endGalleryReorder() {
        galleryReorderArmed = false
        galleryDragTileIndex = nil
    }
    let item: MemoItem
    let library: Library
    var saveWork: DispatchWorkItem?

    // 撤销/重做历史（E2 根治，审计 F-10/F-11）：记
    // 账单点 UndoHistoryCore（MomentUndo.swift）——
    // 返回点记录（去重 + 上限 100）+ 文本爆发合并
    // （600ms）+ 条目附选区快照（恢复用）。旧形态
    // （两裸数组、上限 50、无去重、粒度 = 整个聚
    // 焦会话、恢复不带焦点）整套退役。
    var history = UndoHistoryCore<[String: Any]>()
    @Published var canUndo = false
    @Published var canRedo = false

    /// 新建篇初始落焦意图（创建方置位）：由首个文本
    /// 块视图认领（BlockTextView.updateUIView），不经
    /// EditorView.onAppear 的状态往返。0.9.50 呈现重
    /// 构起认领须先过转场门（focusGateOpen）：旧形态
    /// 在安装帧（push 第 0 帧）即认领，键盘动画与转
    /// 场全程重叠成两段感；现由转场宿主在转场
    /// completion 后开门，键盘在页面落定后单独升起。
    var wantsInitialFocus = false

    /// 转场认领门（0.9.50）：宿主在 push 转场落定后
    /// 经 openFocusGate 打开；门未开时块视图不认领。
    /// tick 为发布型推手——开门时 +1 触发一轮块视图
    /// 更新，认领仍走 BlockTextView.claimInitialFocus
    /// 单点实现（成功校验/有界重试/记账都在那里）。
    var focusGateOpen = false
    @Published var focusGateTick = 0

    func openFocusGate() {
        focusGateOpen = true
        focusGateTick += 1
    }

    /// 转场落定发布（补丁债偿还批一 A-7）：宿主在
    /// 每次呈现的转场落定单点（transitionCompleted，
    /// push 落定与关联替换同点）经 noteTransition-
    /// Settled 推一拍。编辑页「落定后才做」的事项
    /// （••• 菜单整树惰性预建）挂此事件——旧制以
    /// EditorView.onAppear + 0.6s 经验常数定时近
    /// 似（onAppear 在转场前构建期即触发、与落定
    /// 无因果关系），已删。
    @Published var settleTick = 0

    func noteTransitionSettled() {
        settleTick += 1
    }

    // ── CREATE 计时（新建→编辑页首帧分段量测）──
    /// 四个时刻点：建篇起/止（Library.create 两端）、
    /// 模型 init 止、EditorView 出现、初始落焦认领。
    /// 仅当本篇是刚新建的那篇时 init 认领计时痕；
    /// 纯读时钟打点，不改任何业务时序。
    var traceCreateStart: CFAbsoluteTime = 0
    var traceCreateEnd: CFAbsoluteTime = 0
    var traceInitEnd: CFAbsoluteTime = 0
    var traceAppear: CFAbsoluteTime = 0
    var traceFocusLogged = false
    /// 分段点（0.9.48 补齐，第二轮排查第六节）：置
    /// 位点 dest、认领成功/收口点 claim、键盘落定近
    /// 似点 kb、EditorView body 轮数 bodypass、settle
    /// 总账。基点未记（== 0）时对应段输出 na，绝不
    /// 以 0 为基点算出量级巨值（旧 focus 段缺陷）。
    var traceDest: CFAbsoluteTime = 0
    var traceClaim: CFAbsoluteTime = 0
    /// 认领结果位（settle 的 claim 段以 ok/inwindow
    /// 形态出，0.9.50 规范化——旧形态印 ms 值、认领
    /// 未达时成「claim=nams」不可判读）。
    var traceClaimOk = false
    var traceClaimInWindow = false
    var traceKb: CFAbsoluteTime = 0
    var traceBodyPasses = 0
    var traceClaimLogged = false
    var traceSettleLogged = false
    /// 初始落焦认领已失败次数（有界重试 ≤3，见
    /// BlockTextView.claimInitialFocus）。
    var createClaimAttempts = 0

    /// 分段毫秒（0.9.48 口径）：两端基点都已记且
    /// 后者晚于前者才出数，否则 "na"——取代旧 ms()
    /// 的 -1/巨值双缺陷（基点未记时旧实现以 0 为基
    /// 点返回 Int(now×1000) 量级假数，focus 段曾不
    /// 可作判据，第二轮排查第六节定案）。
    private func traceMs(_ a: CFAbsoluteTime,
                         _ b: CFAbsoluteTime) -> String {
        (a > 0 && b > a)
            ? "\(Int((b - a) * 1000))" : "na"
    }

    /// 置位点（四新建入口在 nav.dest 置位后调用）：
    /// 把 pre 段切成「建篇+模型」与「置位→出现」。
    func noteCreateDest() {
        guard traceCreateStart > 0, traceDest == 0
        else { return }
        traceDest = CFAbsoluteTimeGetCurrent()
        DiagLog.shared.log(.info,
            "CREATE dest id=\(item.id) "
            + "model2dest=\(traceMs(traceInitEnd, traceDest))ms")
    }

    /// 认领收口点（成功或有界重试耗尽时调用）：ok
    /// 位 + 认领时刻，S4 脆弱点（静默丢失）据此与
    /// 「一次成功」分辨。
    func recordCreateClaim(ok: Bool, inWindow: Bool) {
        guard traceCreateStart > 0, !traceClaimLogged
        else { return }
        traceClaimLogged = true
        traceClaim = CFAbsoluteTimeGetCurrent()
        traceClaimOk = ok
        traceClaimInWindow = inWindow
        DiagLog.shared.log(.info,
            "CREATE claim id=\(item.id) "
            + "ok=\(ok ? 1 : 0) "
            + "inwindow=\(inWindow ? 1 : 0)")
    }

    /// 键盘落定近似点（EditorView 背景读数 safeArea
    /// Insets.bottom 首次由 0 变非零时调用）。
    func noteCreateKb() {
        guard traceCreateStart > 0, traceKb == 0
        else { return }
        traceKb = CFAbsoluteTimeGetCurrent()
        DiagLog.shared.log(.info,
            "CREATE kb id=\(item.id) "
            + "dest2kb=\(traceMs(traceDest, traceKb))ms")
    }

    /// EditorView body 轮数（S2 量测）：body 入口
    /// 每轮 +1，settle 行汇总。
    func noteBodyPass() {
        guard traceCreateStart > 0 else { return }
        traceBodyPasses += 1
    }

    /// 出现点（EditorView.onAppear 调用）：记出现
    /// 时刻，先出一行 create/pre 两段；并约 0.5s 后
    /// 出 settle 总账（转场 0.35s + 键盘落定都在窗
    /// 内，一行定案四嫌疑）。
    func markCreateAppear() {
        guard traceCreateStart > 0, traceAppear == 0
        else { return }
        traceAppear = CFAbsoluteTimeGetCurrent()
        let createMs = Int((traceCreateEnd
            - traceCreateStart) * 1000)
        let preMs = Int((traceAppear
            - traceCreateEnd) * 1000)
        DiagLog.shared.log(.info,
            "CREATE appear id=\(item.id) "
            + "create=\(createMs)ms pre=\(preMs)ms")
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 0.5) { [weak self] in
            self?.logCreateSettle()
        }
    }

    /// 落焦收口（初始落焦认领成功点调用）：全程分
    /// 段一行出齐——create=建篇（落盘+入列）、model=
    /// 模型构造、appear=模型→出现、focus=置位→认
    /// 领（0.9.48 改基点：旧口径以出现点为基，认领
    /// 早于出现点时基点未记会算出巨值；现基点未记
    /// 一律 na）。
    func logCreateFocusTiming() {
        guard traceCreateStart > 0, !traceFocusLogged
        else { return }
        traceFocusLogged = true
        DiagLog.shared.log(.info,
            "CREATE timing id=\(item.id) "
            + "create=\(traceMs(traceCreateStart, traceCreateEnd))ms "
            + "model=\(traceMs(traceCreateEnd, traceInitEnd))ms "
            + "appear=\(traceMs(traceInitEnd, traceAppear))ms "
            + "focus=\(traceMs(traceDest, traceClaim))ms")
    }

    /// settle 总账（onAppear 后 0.5s，markCreateAppear
    /// 约定）：create/model/dest/appear 分段 + 列表
    /// 归组趟数与总耗时 + 头像 FFI 耗时 + 编辑页
    /// body 轮数 + claim/kb 段，一行定案；收口后清
    /// Library 的量测开账旗。
    func logCreateSettle() {
        guard traceCreateStart > 0, !traceSettleLogged
        else { return }
        traceSettleLogged = true
        let lib = library
        let avatarSeg = lib.createTraceAvatarMs >= 0
            ? "\(lib.createTraceAvatarMs)" : "na"
        // claim 段口径（0.9.50 规范化）：与 CREATE
        // claim 行同形态 ok/inwindow；认领未达（戳未
        // 记）输出 na，不再印无判读意义的 ms 值。
        let claimSeg = traceClaim > 0
            ? "ok\(traceClaimOk ? 1 : 0)"
              + "/inwindow\(traceClaimInWindow ? 1 : 0)"
            : "na"
        DiagLog.shared.log(.info,
            "CREATE settle id=\(item.id) "
            + "create=\(traceMs(traceCreateStart, traceCreateEnd))ms "
            + "model=\(traceMs(traceCreateEnd, traceInitEnd))ms "
            + "dest=\(traceMs(traceInitEnd, traceDest))ms "
            + "appear=\(traceMs(traceDest, traceAppear))ms "
            + "listpass=\(lib.createTraceListPasses)x"
            + "\(lib.createTraceListMs)ms "
            + "avatar=\(avatarSeg)ms "
            + "bodypass=\(traceBodyPasses) "
            + "claim=\(claimSeg) "
            + "kb=\(traceMs(traceDest, traceKb))ms")
        lib.createTraceActive = false
    }

    init(item: MemoItem, library: Library) {
        // E4 量测点：init 全程计时（普查行出，见 init 末）。
        let initT0 = CFAbsoluteTimeGetCurrent()
        self.item = item
        self.library = library
        // 撤销引擎本体打点接线（AUD-E-05①）：引擎
        // 内部分支（去重/钳制逐出/空栈步进）经
        // eventSink 自记，Diag 词形在此单点承接；
        // 消费方代记（旧馈入代记两支）已删
        // 除收敛，防双记。
        history.eventSink = { event in
            DiagLog.shared.log(.info,
                "EDIT undo core " + event)
        }
        // 步进落点派生接线（fix_redo_caret_real_
        // path）：撤销步进时以载荷前后态的单单元
        // 文本差分派生重做落点——真实路径的组字
        // 提交不经馈入面、存储偏移不可作主，差分
        // 取自两态本身（deriveAfterSel 静态面、
        // 无自引用捕获）。
        history.selDeriver = { before, after in
            EditorModel.deriveAfterSel(
                before: before, after: after)
        }
        title = item.title
        blocks = item.blocks
        bgColor = item.bgColor
        bgImageFileId = item.bgImageFileId
        // 双栏决议（Web hooks/columns.rs 口径）：mode 在位
        // 优先；有 layout 无 mode 默认 independent（G-2）；
        // 无 layout 读用户级默认（开关切换时写入）。
        let rawLayout = item.raw["layout"] as? [String: Any]
        layout = rawLayout
        if let mode = rawLayout?["mode"] as? String {
            twoPaneIndependent = (mode == "independent")
        } else if rawLayout != nil {
            twoPaneIndependent = true
        } else {
            twoPaneIndependent = UserDefaults.standard.bool(
                forKey: "editorIndependentScroll")
        }
        // 空文档打开守卫（E4/F-19①）：空 doc 无块即无
        // 落焦入口的死页——打开路径补空段（删块路径同
        // 守卫，见 deleteBlock），与 Web 空 doc 有插段/
        // 落焦路径的口径对齐。物化随原子尾随同路异步
        // 落盘（只读态 persist 自有 writeBlocked 闸、
        // 无副作用）。
        if blocks.isEmpty {
            blocks.append(BlockState(
                node: Self.emptyParagraphNode()))
            DiagLog.shared.log(.info,
                "EDIT empty doc seeded memo=\(item.id)")
            DispatchQueue.main.async { [weak self] in
                self?.scheduleSave()
            }
        }
        // 原子块收尾时物化尾随空段（Web 口径）：末尾恒有
        // 可落焦的文本段，不必点原子块才能续写。
        if let last = blocks.last,
           BlockKind.isTrailEndAtomic(last.type) {
            blocks.append(BlockState(
                node: Self.emptyParagraphNode()))
            DispatchQueue.main.async { [weak self] in
                self?.scheduleSave()
            }
        }
        // 卡片补拉（Web hydrate 口径）：有 url 的音乐/
        // 链接卡打开时补走解析链，跳过条件与 Web 逐项
        // 等价——仅「已有标题 meta 且 status 非
        // loading」跳过；其余（meta 缺失/无标题、
        // status=loading、error 无标题）全补拉。旧原
        // 生口径把 loading 整类排除在补拉外：种子卡
        // （meta null + status loading）永不达解析、
        // 骨架永恒（fix_music_card_hydrate 定因）。
        let pending = blocks.filter { b in
            guard b.type == "musicCard"
                || b.type == "link-card" else { return false }
            let url = b.node["url"] as? String ?? ""
            if url.isEmpty { return false }
            let status = b.node["status"] as? String ?? ""
            let metaTitle = (b.node["meta"]
                as? [String: Any])?["title"] as? String
                ?? ""
            return metaTitle.isEmpty || status == "loading"
        }
        if !pending.isEmpty {
            let musicPending = pending.filter {
                $0.type == "musicCard" }
            if !musicPending.isEmpty {
                DiagLog.shared.log(.info,
                    "MUSIC hydrate memo=\(item.id) "
                    + "pending=\(musicPending.count) ids="
                    + musicPending.map { $0.id }
                        .joined(separator: ","))
            }
            DispatchQueue.main.async { [weak self] in
                for b in pending {
                    var n = b.node
                    n["status"] = "loading"
                    b.node = n
                    b.nodeVersion += 1
                    self?.startResolveCard(b)
                }
            }
        }
        // MD 块级预览段的尾随空段物化（打开时先行一趟，
        // 与 Web init 口径一致）。
        materializeMdTrails()
        // 开篇预解码（fix_image_first_entry_flash）：
        // 本篇全部附件图 fid 在打开单点呈 Media-
        // Decode.prefetch 后台预热共享解码缓存——
        // 手指/桥/关联三路打开全经本 init、是唯一
        // 汇合点。收集口径与呈现面同源：图块/图文
        // （fileId）、画廊（items fileId）、附件
        // （items/attrs fileId 中判图者——非图附件
        // 字节可能很大、预读纯浪费，按 attIsImage
        // 清单优先口径过滤，枚举与 Attachment-
        // BlockView.files 同形）。URL 图不预取
        // （远端面、呈现层自有异步路）。
        var pfIds: [String] = []
        for b in blocks {
            let attrs = b.node["attrs"]
                as? [String: Any]
            let items = attrs?["items"]
                as? [[String: Any]]
            if b.type == "attachment" {
                var cand: [(String, String?)] = []
                if let items {
                    cand = items.compactMap { it in
                        (it["fileId"] as? String)
                            .map {
                                ($0, it["name"]
                                    as? String)
                            }
                    }
                } else if let fid = b.fileId {
                    cand = [(fid, attrs?["name"]
                        as? String)]
                }
                for (fid, nodeName) in cand {
                    let nm = library
                        .attachmentNames[fid]
                        ?? nodeName ?? fid
                    if MemoItem.attIsImage(
                        name: nm,
                        type: library
                            .attachmentTypes[fid]) {
                        pfIds.append(fid)
                    }
                }
                continue
            }
            if let fid = b.fileId {
                pfIds.append(fid)
            }
            if b.type == "gallery", let items {
                pfIds += items.compactMap {
                    $0["fileId"] as? String
                }
            }
        }
        // 会话驻留登记（fix_img_skeleton_
        // audit）：本篇 fid 集先登记为驻留兴
        // 趣、再派预热——预热与后续面加载的
        // 解析产物经汇合点同集回填驻留层，
        // 在席期间整集不随共享解码缓存的逐
        // 出漂移（MediaDecode 驻留层注）。
        // 注销在 deinit（模型随会话收口释
        // 放、与转场宿主会话同寿）。
        MediaDecode.pinSessionBegin(
            token: ObjectIdentifier(self),
            sources: pfIds.map {
                ImageSourceKey(fileId: $0,
                               urlString: nil)
            },
            maxPixel: MediaDecode.blockMaxPixel)
        MediaDecode.prefetch(fileIds: pfIds,
                             library: library)
        // CREATE 计时认领：本篇恰为刚新建的那篇时取
        // 走计时痕（按 id 对位），普通打开零命中。
        if let tr = library.consumeCreateTrace(
            for: item.id) {
            traceCreateStart = tr.start
            traceCreateEnd = tr.end
            traceInitEnd = CFAbsoluteTimeGetCurrent()
        }
        // E4 长文档量测普查（F-19② 的自变量面）：打开
        // 每篇一行的块构成普查——UITextView 实例数 ≈
        // text + callout + listItems（呈现层全量 VStack
        // 实例化、无窗口化）；因变量（首帧构建耗时）
        // 读同 id 的 TRANSITION build= 段。样本口径与
        // 护栏裁定见 impl_editor_robust_e4.md。
        let censusText = blocks.filter { $0.isText }.count
        let censusCallout = blocks.filter {
            $0.type == "callout" }.count
        let censusItems = blocks.filter { $0.isList }
            .reduce(0) { $0 + $1.itemStates.count }
        let censusAtomic = blocks.filter {
            BlockKind.isTrailEndAtomic($0.type) }.count
        let censusUnknown = blocks.filter {
            !$0.isText && !$0.isList
                && !BlockKind.censusKnown.contains($0.type)
        }.count
        let censusChars = blocks.reduce(0) {
            $0 + Self.plainText(of: $1).count }
        let censusInitMs = Int(
            (CFAbsoluteTimeGetCurrent() - initT0) * 1000)
        DiagLog.shared.log(.info,
            "EDIT open census memo=\(item.id) "
            + "blocks=\(blocks.count) "
            + "text=\(censusText) "
            + "callout=\(censusCallout) "
            + "listItems=\(censusItems) "
            + "atomic=\(censusAtomic) "
            + "unknown=\(censusUnknown) "
            + "chars=\(censusChars) "
            + "init=\(censusInitMs)ms")
    }

    /// 会话驻留注销（fix_img_skeleton_
    /// audit）：模型随编辑器会话收口释放，
    /// 本篇驻留兴趣在此摘除（驻留图随最后
    /// 属主注销回账，见 MediaDecode.pin-
    /// SessionEnd）。
    deinit {
        MediaDecode.pinSessionEnd(
            token: ObjectIdentifier(self))
    }

    /// 空段落节点（三处共用、形状单点：打开守卫/原子
    /// 尾随物化/删块兜底——防三处字面漂移）。
    static func emptyParagraphNode() -> [String: Any] {
        [
            "id": "b-" + UUID().uuidString.prefix(8)
                .lowercased(),
            "type": "paragraph",
            "children": [["text": ""]],
        ]
    }

    // ── 双栏分界（Web editor/columns.rs 逐项移植） ──
    /// 块的纯文本（递归含列表项，与 Web plain_text 口径
    /// 一致，供估高折行）。
    static func plainText(of b: BlockState) -> String {
        var s = b.text
        for it in b.itemStates { s += plainText(of: it) }
        if let n = b.nestedList { s += plainText(of: n) }
        return s
    }

    /// 规范估高（Web est_block_height 回退表）：图片/画廊
    /// /图文卡 280，音乐/链接/嵌入卡 120，附件带图 280
    /// 否则 120，其余按 UTF-16 长度 44 字/行折行
    /// 28 + 行数×25。
    static func estBlockHeight(_ b: BlockState) -> Double {
        switch b.type {
        case "image", "gallery", "imgTextCard", "imageTextRow":
            return 280
        case "musicCard", "link-card", "embedCard":
            return 120
        case "attachment":
            return (b.node["image"] as? Bool) == true
                ? 280 : 120
        default:
            let len = plainText(of: b).utf16.count
            let lines = max(1.0, (Double(len) / 44.0)
                .rounded(.up))
            return 28 + lines * 25
        }
    }

    /// 无锚规范分界：在 [1, len-1] 取左右估高最接近点；
    /// 不足两块全归左栏。
    static func canonicalBoundary(
        blocks: [BlockState]) -> Int {
        if blocks.count < 2 { return blocks.count }
        let weights = blocks.map { estBlockHeight($0) }
        let total = weights.reduce(0, +)
        var running = 0.0
        var split = 1
        var best = Double.infinity
        for i in 1..<blocks.count {
            running += weights[i - 1]
            let diff = abs(total - running * 2)
            if diff < best { best = diff; split = i }
        }
        return split
    }

    /// 锚归一：right 名单第一个存活块为右栏起点；right
    /// 全灭时取 left 名单最后一个存活块之后；名单任一
    /// 缺失或两边无存活 id 返回 nil（视同无锚）。
    static func normalizeBoundary(
        blocks: [BlockState],
        layout: [String: Any]) -> Int? {
        guard let left = layout["left"] as? [String],
              let right = layout["right"] as? [String]
        else { return nil }
        let ids = blocks.map { $0.id }
        let positions = { (arr: [String]) in
            arr.compactMap { ids.firstIndex(of: $0) }
        }
        if let first = positions(right).min() { return first }
        if let last = positions(left).max() {
            return min(last + 1, blocks.count)
        }
        return nil
    }

    /// 当前有效分界：independent 走锚优先、flow 恒走
    /// 规范估高（Web 口径：flow 不读不写 layout 分界）。
    var columnBoundaryIndex: Int {
        if twoPaneIndependent, let l = layout,
           let b = Self.normalizeBoundary(
               blocks: blocks, layout: l) {
            return b
        }
        return Self.canonicalBoundary(blocks: blocks)
    }

    /// 独立双栏首次宽屏渲染且无有效锚时，按规范分界一
    /// 次性落锚写库（Web 落锚口径）；此后成员由锚决定。
    func captureAnchorIfNeeded() {
        if anchorCaptureDone { return }
        anchorCaptureDone = true
        guard twoPaneIndependent, blocks.count >= 2
        else { return }
        if let l = layout,
           Self.normalizeBoundary(
               blocks: blocks, layout: l) != nil {
            return
        }
        let b = Self.canonicalBoundary(blocks: blocks)
        let ids = blocks.map { $0.id }
        layout = ["version": 1, "mode": "independent",
                  "left": Array(ids[..<b]),
                  "right": Array(ids[b...])]
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT column anchor captured boundary=\(b)")
    }

    /// 并块后光标落点（字符偏移），BlockTextView 消费。
    var pendingCaretOffset: Int?
    // E2/F-11：待投递选区长度（字符口径）——撤销/
    // 重做恢复非零选区时与 pendingCaretOffset 配
    // 对投递（updateUIView 两支消费后随落点一并
    // 异步清零），其余路径恒 0。
    var pendingSelectionLength = 0
    // ── 斜杠菜单（E14） ────────────────────────────
    @Published var slashBlockId: String?
    @Published var slashQuery: String = ""
    /// 键盘选中行（命令行序索引，Web .slash-row.sel
    /// 的单源态）：查询变更/新开面板归零（首行选中，
    /// Web render sel 首行口径）。
    @Published var slashSel: Int = 0
    /// 斜杠面板横向锚（J2-F18，Web render.rs 的
    /// anchor_x 口径）：触发块 UITextView 光标矩形
    /// 换算到窗口的 X，由 textViewDidChange 在调
    /// updateSlash 时同步写入；面板 left 按 Web 公
    /// 式以此为锚（编辑器整屏呈现，窗口 X 与面板层
    /// 坐标同源）。
    @Published var slashAnchorX: CGFloat = 0
    /// 斜杠面板纵向锚（B-03）：触发行（光标行）窗
    /// 口上下缘 + 绑定块 id，与横向锚同通道写入
    /// （窗口 Y 与面板层同源，沿 slashAnchorX 既
    /// 有口径）。面板纵向定顶改吃光标行（Web 以
    /// 触发点 getBoundingClientRect 定锚）；旧按
    /// 整块底定顶，长块中段触发时面板脱锚至块尾。
    /// 锚缺失/异块时 slashLayer 逐字回退块底公式。
    @Published var slashAnchorTopY: CGFloat = 0
    @Published var slashAnchorBottomY: CGFloat = 0
    var slashAnchorBlockId: String?
    @Published var linkFormBlockId: String?
    /// 文本视图弱注册表（block.id → EditorTextView）：
    /// 方向键落焦须直接对目标视图 becomeFirstRes-
    /// ponder + 定选区（手势/按键内同步，不走 focus-
    /// BlockId 的滚动管线——那条只定块首）。
    var tvRegistry: [String: WeakTVBox] = [:]
    /// 目标列会话（Web arrowGoalX/arrowManual）：连
    /// 续 ↑↓ 维持起始列的窗口 X；会话内已手动移过
    /// 行后块内续移也走手动（原生默认列记忆口径不
    /// 同）。散场：非 ↑↓ 键、文本变更、点按。
    var arrowGoalX: CGFloat?
    var arrowManual = false
    // token 区间与触发选区（字符偏移，与 runs 同口径）。
    var slashTokenStart = 0
    var slashTokenLen = 0
    var slashSelStart = 0
    var slashSelLen = 0
    var linkSelStart = 0
    var linkSelLen = 0
    var linkTokenStart = 0
    // F-13 延迟剥离：打开表单时 token 未剥，本
    // 字段记其长，提交（applyLink）时据此剥除。
    var linkTokenLen = 0
    /// 音乐输入胶囊的聚焦请求（斜杠 musicCard 落点）。
    @Published var focusMusicId: String?
    static let musicHosts = ["music.163.com", "163cn.tv",
        "y.qq.com", "i.y.qq.com", "open.spotify.com",
        "music.apple.com"]
    var pdfMaker: PdfMaker?
}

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
    private var saveWork: DispatchWorkItem?

    // 撤销/重做历史（E2 根治，审计 F-10/F-11）：记
    // 账单点 UndoHistoryCore（MomentUndo.swift）——
    // 返回点记录（去重 + 上限 100）+ 文本爆发合并
    // （600ms）+ 条目附选区快照（恢复用）。旧形态
    // （两裸数组、上限 50、无去重、粒度 = 整个聚
    // 焦会话、恢复不带焦点）整套退役。
    private var history = UndoHistoryCore<[String: Any]>()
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

    // ── MD 预览（E16 接线；解析走 core 同一解析器） ──
    /// 段落的 MD 分类（FFI md_classify；仅 paragraph
    /// 入判据，结果按文本缓存）。
    func mdKind(for block: BlockState) -> String {
        guard block.type == "paragraph" else { return "none" }
        if block.mdCacheText == block.text {
            return block.mdCacheKind
        }
        let kind = mdClassify(text: block.text)
        // 文本已变：先经失效单点作废旧解析树（清树与
        // 复位 done 同点，fix_md_cache_stale），再回
        // 填新文本与分类。漏复位 done 时，其后 mdBlocks
        // 会以「文本已对齐 + done 为真」命中空树。
        block.invalidateMdCache()
        block.mdCacheText = block.text
        block.mdCacheKind = kind
        return kind
    }

    /// 段落的 MD 解析树（FFI md_parse_json；元素为单键
    /// dict 或单元变体字符串如 "Divider"）。
    func mdBlocks(for block: BlockState) -> [Any] {
        if block.mdCacheText == block.text,
           block.mdCacheDone {
            return block.mdCacheBlocks
        }
        let json = mdParseJson(text: block.text)
        let arr = (try? JSONSerialization.jsonObject(
            with: Data(json.utf8))) as? [Any] ?? []
        block.mdCacheText = block.text
        block.mdCacheBlocks = arr
        block.mdCacheDone = true
        // 解析实发记行（fix_math_render_chain）：
        // 只在真解析（缓存未命中）时记——块种类
        // 与公式段清单入账，预览呈现异常时据此
        // 分清「解析没出 Math 段」与「出了段但呈
        // 现链断」。缓存命中不记（呈现侧另有
        // branch/math 面判读）。
        var kinds: [String] = []
        var maths: [String] = []
        Self.mdParseSummary(arr, kinds: &kinds,
                            maths: &maths)
        DiagLog.shared.log(.info,
            "MD parse \(block.id) n=\(arr.count) "
            + "kinds=\(kinds.joined(separator: ",")) "
            + "math=[\(maths.joined(separator: ","))]")
        return arr
    }

    /// 解析树摘要收集（MD parse 记行与行面 math
    /// 判读共用）：顶层块种类 + 全树 Math 段
    /// （tex 截 40 字、:i 行内 / :d 块级）。
    static func mdParseSummary(
        _ nodes: [Any], kinds: inout [String],
        maths: inout [String]) {
        for n in nodes {
            if let s = n as? String {
                kinds.append(s)
            } else if let d = n as? [String: Any],
                      let k = d.keys.first {
                kinds.append(k)
            }
            mdCollectMath(n, maths: &maths)
        }
    }

    private static func mdCollectMath(
        _ node: Any, maths: inout [String]) {
        if let d = node as? [String: Any] {
            if let mv = d["Math"] as? [String: Any],
               let tex = mv["tex"] as? String {
                // display 判别：行内段（InlineSeg）
                // 恒带 display 键；顶层块级 Math
                // （MdBlock::Math）无此键、语义恒
                // 块级——缺键即按块级计。
                let disp = (mv["display"] as? Bool)
                    ?? true
                maths.append(
                    String(tex.prefix(40))
                    + (disp ? ":d" : ":i"))
            }
            for v in d.values {
                mdCollectMath(v, maths: &maths)
            }
        } else if let a = node as? [Any] {
            for v in a { mdCollectMath(v, maths: &maths) }
        }
    }

    /// 行面 math 判读（fix_math_render_chain，
    /// editor.blockRow 的 math 状态源）：解析树
    /// 内每个公式段的呈现态——行内与块级均走
    /// MathImageStore 的 peek（无副作用、不触
    /// 发渲染请求：unrequested = 预览从未请求
    /// 过、pending = 已请求未落定、ready/
    /// failed = 终态）。块级支改判沿革
    /// （refactor_math_jsc_svg E16）：块级随
    /// 行内同换入 store（display 维度、字号恒
    /// 16 与块级呈现面同值）后，旧「块级恒记
    /// display」退役、改读 peek 三态。无公式
    /// 段回 "-"。判读面与呈现面分开：读态不
    /// 改态，场景/桥据此分清断点在哪一环。
    func mdMathSurfaceState(for block: BlockState)
        -> String {
        var maths: [(tex: String, display: Bool)] = []
        Self.mdCollectMathPairs(mdBlocks(for: block),
                                into: &maths)
        if maths.isEmpty { return "-" }
        let size = Marks.dynFont(size: 16).pointSize
        return maths.map { m in
            let st: String
            if m.display {
                switch MathImageStore.shared.peek(
                    tex: m.tex, fontSize: 16,
                    display: true) {
                case .ready: st = "ready"
                case .failed: st = "failed"
                case .pending: st = "pending"
                case nil: st = "unrequested"
                }
            } else {
                switch MathImageStore.shared.peek(
                    tex: m.tex, fontSize: size) {
                case .ready: st = "ready"
                case .failed: st = "failed"
                case .pending: st = "pending"
                case nil: st = "unrequested"
                }
            }
            return "\(m.tex)=\(st)"
        }.joined(separator: ",")
    }

    /// 行面 display 判读（fix_math_display_
    /// link，editor.blockRow 的 display 状态
    /// 源）：活承载实际入串的附件合计（MdDis-
    /// playRegistry，只由承载从其活 UITextView
    /// 同步）——与 math 键（store 态）成对区分
    /// 「图已生成」与「图已入串上屏」：math=
    /// ready 而 display=-/attach:0 = 呈现环
    /// 断。无活承载（编辑态/未挂载/纯块级公式
    /// 块）回 "-"。
    func mdDisplaySurfaceState(for block: BlockState)
        -> String {
        guard mdKind(for: block) != "none" else {
            return "-"
        }
        if let n = MdDisplayRegistry.shared
            .attachTotal(blockId: block.id) {
            return "attach:\(n)"
        }
        return "-"
    }

    /// 行面 video 判读（diag_gaps_fill，
    /// editor.blockRow 的 video 状态源）：视频
    /// 块活承载的呈现态（VideoPresentRegistry，
    /// 只由 VideoBlockView 登记/注销、读时从活
    /// holder 派生 poster/ready/playing/
    /// buffering/failed/nosource）。非视频块与
    /// 无活承载（未挂载）回 "-"，与 math/
    /// display 键同口径；与 VIDEO prepare/
    /// present 记行成对区分「备源成」与「呈
    /// 现达」。
    func videoSurfaceState(for block: BlockState)
        -> String {
        guard block.type == "video" else {
            return "-"
        }
        return VideoPresentRegistry.shared.state(
            blockId: block.id) ?? "-"
    }

    private static func mdCollectMathPairs(
        _ node: Any,
        into out: inout [(tex: String, display: Bool)]) {
        if let d = node as? [String: Any] {
            if let mv = d["Math"] as? [String: Any],
               let tex = mv["tex"] as? String {
                // display 缺键 = 顶层块级（见
                // mdCollectMath 同注）。
                out.append((tex: tex,
                            display: (mv["display"]
                                as? Bool) ?? true))
            }
            for v in d.values {
                mdCollectMathPairs(v, into: &out)
            }
        } else if let a = node as? [Any] {
            for v in a { mdCollectMathPairs(v, into: &out) }
        }
    }

    /// 点按预览回源码（Web 口径）：光标恒落源码末尾。
    func beginMdEdit(_ block: BlockState) {
        // 预览→编辑迁移记行（fix_math_render_
        // chain）：与 EDIT md leave / branch 行
        // 成链——点按预览回源码的唯一具名入口，
        // 在此记行即全覆盖（含行面驱动同体）。
        DiagLog.shared.log(.info,
            "EDIT md enter \(block.id)")
        editingBlockId = block.id
        focusBlockId = block.id
        focusCaretEnd = true
    }

    /// 块级预览段判据（Web trail_judges 口径）。
    private func isBlockPreviewPara(_ b: BlockState)
        -> Bool {
        b.type == "paragraph" && mdKind(for: b) != "none"
            && mdIsBlockPreview(text: b.text)
    }

    /// 尾随空段物化（Web materialize_trails 口径）：块级
    /// 预览段（列表段除外）之后接文末/原子块/列表段/另
    /// 一预览段时，补一真实空段落（会落盘）；编辑中块
    /// 跳过、失焦时再补。重复调用幂等。
    func materializeMdTrails() {
        var inserted = 0
        var i = 0
        while i < blocks.count {
            let b = blocks[i]
            if isBlockPreviewPara(b),
               mdKind(for: b) != "list",
               editingBlockId != b.id {
                var need = false
                if i + 1 >= blocks.count {
                    need = true
                } else {
                    let next = blocks[i + 1]
                    need = BlockKind.trailAfterAtomic
                        .contains(next.type)
                        || next.isList
                        || mdKind(for: next) == "list"
                        || isBlockPreviewPara(next)
                }
                if need {
                    blocks.insert(BlockState(node: [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": "paragraph",
                        "children": [["text": ""]],
                    ]), at: i + 1)
                    inserted += 1
                    i += 2
                    continue
                }
            }
            i += 1
        }
        if inserted > 0 {
            scheduleSave()
            // 物化是真实改文档（会落盘）：补一行可稽
            // （audit_full_20261129 A-6）——同类物化
            // （空篇种子/落锚）皆有 Diag 行，独此路旧
            // 形态无行，空段去向无从对账。
            DiagLog.shared.log(.info,
                "EDIT md trails materialized +\(inserted)")
        }
    }

    /// 双栏开关（Web toggle_twopane 口径）：翻转模式、
    /// 写用户级默认、按当前分界把 layout 重写为带新
    /// mode 的名单落库（切 flow 也写锚）。
    func toggleTwoPane() {
        pushHistory()
        let b = columnBoundaryIndex
        twoPaneIndependent.toggle()
        UserDefaults.standard.set(
            twoPaneIndependent,
            forKey: "editorIndependentScroll")
        let ids = blocks.map { $0.id }
        let bb = min(b, ids.count)
        layout = ["version": 1,
                  "mode": twoPaneIndependent
                      ? "independent" : "flow",
                  "left": Array(ids[..<bb]),
                  "right": Array(ids[bb...])]
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT twoPane toggled -> "
            + (twoPaneIndependent ? "independent" : "flow"))
    }

    private func snapshot() -> [String: Any] {
        ["title": title,
         "doc": blocks.map { $0.flushedNode() },
         "layout": layout ?? NSNull()]
    }

    /// 快照规范键（去重判等）：JSONSerialization
    /// sortedKeys 规范序列化——同一文档恒同键。
    /// 序列化失败（理论不可达，快照全为 JSON 形）
    /// 以唯一串兜底：去重永不误并、仅退化为不去重。
    private func snapshotKey(_ s: [String: Any])
        -> String {
        guard let data = try? JSONSerialization.data(
            withJSONObject: s, options: [.sortedKeys]),
              let str = String(data: data,
                               encoding: .utf8)
        else { return UUID().uuidString }
        return str
    }

    /// 快照载荷 → 文本单元文本表（fix_redo_
    /// caret_real_path 派生面）：递归 doc 节点
    /// 树，凡带 id 的节点记其「自有文本」= 直属
    /// run 子项的 text 拼接（link 子项取其内层
    /// text；带 id 的子节点是列表项/嵌套列表、
    /// 不计入父文本、各自成条）。与 textUnit
    /// 的单元口径同集（顶层文本块 + 各层列表
    /// 项）；非文本节点自有文本恒空串、两态恒
    /// 等不入差分。
    private static func payloadTextUnits(
        _ payload: [String: Any]) -> [String: String] {
        var out: [String: String] = [:]
        func ownText(_ node: [String: Any]) -> String {
            var s = ""
            for c in node["children"]
                    as? [[String: Any]] ?? [] {
                if let t = c["text"] as? String {
                    s += t
                } else if c["type"] as? String
                            == "link" {
                    for k in c["children"]
                            as? [[String: Any]] ?? [] {
                        if let t = k["text"] as? String {
                            s += t
                        }
                    }
                }
            }
            return s
        }
        func walk(_ node: [String: Any]) {
            if let id = node["id"] as? String {
                out[id] = ownText(node)
            }
            for c in node["children"]
                    as? [[String: Any]] ?? []
            where c["id"] != nil {
                walk(c)
            }
        }
        for n in payload["doc"]
                as? [[String: Any]] ?? [] {
            walk(n)
        }
        return out
    }

    /// 步进落点派生（fix_redo_caret_real_path）：
    /// 两快照间恰一个文本单元的文本不同（且标
    /// 题相同、单元 id 集相同——无结构增删）时，
    /// 以该单元前后文本的差分落点为重做落点；
    /// 其余形态（结构变更/多单元变更/标题变
    /// 更）返回 nil，落点交回核心的记录 → 抓
    /// 取次序。派生值与忠实馈入的 selAfter 逐
    /// 值等价（undoDerivedSels），场景路径行为
    /// 不变；组字提交等馈入面未见的变更则由此
    /// 得真——整行落点恒为提交后文末。
    private static func deriveAfterSel(
        before: [String: Any],
        after: [String: Any]) -> UndoSel? {
        guard (before["title"] as? String)
                == (after["title"] as? String)
        else { return nil }
        let b = payloadTextUnits(before)
        let a = payloadTextUnits(after)
        guard Set(b.keys) == Set(a.keys)
        else { return nil }
        var hit: (id: String, b: String, a: String)?
        for (id, bt) in b {
            guard let at = a[id] else { return nil }
            if bt != at {
                if hit != nil { return nil }
                hit = (id, bt, at)
            }
        }
        guard let hit else { return nil }
        return undoDerivedSels(
            blockId: hit.id, before: hit.b,
            after: hit.a)?.after
    }

    /// 字符口径偏移 → UTF-16 偏移（charOffset 的
    /// 逆，audit_full_20261129 A-1）：pendingCaret-
    /// Offset/pendingSelectionLength 全链为字符计
    /// 数，消费面 NSRange 为 UTF-16 单位——旧形态
    /// 消费面直用字符值作 NSRange，落点之前出现
    /// astral（emoji）/ZWJ 序列/分解型组合字符时
    /// 落点按差值提前、甚至落进代理对中间由系统
    /// 自行钳制。经 prefix 的 utf16.count 求值
    /// （钳制在全文界内），BMP 文本恒等。
    static func utf16Offset(text: String,
                            charOffset: Int) -> Int {
        let clamped = min(max(charOffset, 0),
                          text.count)
        return text.prefix(clamped).utf16.count
    }

    /// UTF-16 偏移 → 字符口径偏移（与 pendingCaret-
    /// Offset 消费面 tv.text.count 同单位；越界钳
    /// 制、切代理对时回退为原值——BMP 文本恒等）。
    static func charOffset(text: String,
                           utf16Offset: Int) -> Int {
        let u = text.utf16
        let clamped = min(max(utf16Offset, 0), u.count)
        let ui = u.index(u.startIndex,
                         offsetBy: clamped)
        guard let si = String.Index(ui, within: text)
        else { return clamped }
        return text.distance(from: text.startIndex,
                             to: si)
    }

    /// 当前选区（历史条目附带，F-11）：编辑中块视
    /// 图的实时选区优先（字符口径）；其次焦点请求
    /// 在飞（其落点即选区，文末请求记 Int.max、恢
    /// 复时按目标单元长度钳制）；皆无则 nil（恢复
    /// 走兜底落点）。
    private func currentSel() -> UndoSel? {
        if let bid = editingBlockId,
           let tv = tvForBlock(bid) {
            let text = tv.text ?? ""
            let r = tv.selectedRange
            let loc = Self.charOffset(
                text: text, utf16Offset: r.location)
            let end = Self.charOffset(
                text: text,
                utf16Offset: r.location + r.length)
            return UndoSel(blockId: bid,
                           location: loc,
                           length: end - loc)
        }
        if let fid = focusBlockId {
            return UndoSel(
                blockId: fid,
                location: pendingCaretOffset
                    ?? (focusCaretEnd ? Int.max : 0),
                length: 0)
        }
        return nil
    }

    /// 操作边界记录（结构 op 的全部调用点共用单
    /// 点，签名沿旧 pushHistory、调用点零改动）：
    /// 变更前把当前状态记为返回点——去重（幻影
    /// 步根治）、上限 100、恒清重做尾、断文本合
    /// 并链。语义全在 UndoHistoryCore（E2/F-10）。
    /// 焦点事件不记账（refactor_undo_history_
    /// core）：didBeginEditing 曾在每次落焦时压
    /// 「会话锚」，锚与屏障（historyBarrierKey，
    /// 一轮 fix_undo_redo_apply 立、二轮以同态跳
    /// 步在消费侧收口）构成的生产侧污染——焦点
    /// 抖动即压栈、recordOpBoundary 顺带清重做
    /// 尾/断合并链——在 0.9.78 真机坐实（dedup
    /// 一秒暴涨、重做尾无步进消失、merged 恒
    /// 0）；本轮整组退役：会话的返回点由首键馈
    /// 入（noteTextWillChange 的变更前快照）本
    /// 身给出，粒度不缺，焦点面零历史副作用。
    func pushHistory() {
        let s = snapshot()
        let r = history.recordOpBoundary(
            payload: s, key: snapshotKey(s),
            sel: currentSel())
        if r == .pushed {
            DiagLog.shared.log(.info,
                "EDIT undo feed push depth="
                + "\(history.undoDepth) src=op")
        }
        syncHistoryFlags()
    }

    /// 文本变更前馈入（F-10 爆发合并）：should-
    /// ChangeTextIn 的普通文本放行点（代码块换行/
    /// 软换行/末尾兜底三处）在变更落模型前调——
    /// 600ms 内连续键入合并为一个返回点，撤销一
    /// 次回到爆发前（Web hist_push coalesce 同口
    /// 径）。快照取调用时刻的模型态（本键 runs 尚
    /// 未同步 = 变更前态），选区取被替换范围。非
    /// 空范围被非空文本替换（选区替换）恒起新返
    /// 回点、不被先行爆发链吞并（breaksBurst，
    /// EDT-14 步 5 定案，fix_undo_step5_selection
    /// .md）；纯删除（replacement 为空、含退格）
    /// 不置位、仍走爆发合并。
    func noteTextWillChange(blockId: String,
                            text: String,
                            range: NSRange,
                            replacement: String) {
        let loc = Self.charOffset(
            text: text, utf16Offset: range.location)
        let end = Self.charOffset(
            text: text,
            utf16Offset: range.location + range.length)
        // 快照经惰性工厂传入：窗内合并的逐键馈入
        // 不求值（不付全量快照 + 规范序列化成本）。
        // 编辑后选区（fix_undo_step7_adjudicate）：
        // 本键落定后的光标 = 替换起点 + 插入文本
        // 字符数（字符口径，与 sel 同面）——随守卫
        // 条目记入 selAfter，重做恢复据此落点，不
        // 再依赖撤销时刻的实时选区抓取（无抓取时
        // 旧形态走兜底 @0，真机实证重做后光标落
        // 开头）。
        let r = history.noteTextWillChange(
            entry: { let s = snapshot()
                     return (s, snapshotKey(s)) },
            sel: UndoSel(blockId: blockId,
                         location: loc,
                         length: end - loc),
            selAfter: UndoSel(
                blockId: blockId,
                location: loc + replacement.count,
                length: 0),
            now: ProcessInfo.processInfo.systemUptime,
            breaksBurst: range.length > 0
                && !replacement.isEmpty)
        // 馈入全结果打点（fix_redo_caret_real_
        // path）：真实馈入的记录生成此前仅
        // pushed 一面有行、碎片馈入与静默提交
        // 无从判读（0.9.81 复报定界时无证据可
        // 读）——现三结果同格落行，sel/after
        // 与核心记账同值；组字提交不经本面，
        // 其缺席由此成可判读证据、步进派生面
        // （core derive 行）接续证据链。
        let feedWord = r == .pushed ? "push"
            : r == .deduped ? "dedup" : "burst"
        DiagLog.shared.log(.info,
            "EDIT undo feed text block=\(blockId) "
            + "r=\(feedWord) "
            + "sel=@\(loc)+\(end - loc) "
            + "after=@\(loc + replacement.count)+0 "
            + "depth=\(history.undoDepth)")
        if r == .pushed {
            DiagLog.shared.log(.info,
                "EDIT undo feed push depth="
                + "\(history.undoDepth) src=text")
        }
        if r != .withinBurst { syncHistoryFlags() }
    }

    private func syncHistoryFlags() {
        canUndo = history.canUndo
        canRedo = history.canRedo
    }

    /// 快照应用的版本承接（fix_undo_redo_apply）：
    /// applySnapshot 整表换实例时新 BlockState 的
    /// nodeVersion 恒自 0 起——与协调器 lastVersion
    /// （旧实例的版本、纯打字块恒 0）相等时 update-
    /// UIView 的 versionChanged 判假，持焦块的外部
    /// 变更重载门落空（撤销已落模型、视图须等失焦
    /// 才刷新，0.9.75 真机实证）。按 id 承接旧版本
    /// +1（列表项/嵌套列表递归同规），使每个存活
    /// 块在视图侧恰呈一次「版本已变」、重载门按既
    /// 有口径放行；快照外新出现的块保持 0。
    private static func carryVersions(
        into newBlocks: [BlockState],
        from oldBlocks: [BlockState]) {
        var old: [String: Int] = [:]
        func collect(_ bs: [BlockState]) {
            for b in bs {
                old[b.id] = b.nodeVersion
                collect(b.itemStates)
                if let n = b.nestedList { collect([n]) }
            }
        }
        func apply(_ bs: [BlockState]) {
            for b in bs {
                if let v = old[b.id] {
                    b.nodeVersion = v + 1
                }
                apply(b.itemStates)
                if let n = b.nestedList { apply([n]) }
            }
        }
        collect(oldBlocks)
        apply(newBlocks)
    }

    private func applySnapshot(_ s: [String: Any]) {
        title = s["title"] as? String ?? title
        let doc = s["doc"] as? [[String: Any]] ?? []
        let fresh = doc.map { BlockState(node: $0) }
        Self.carryVersions(into: fresh, from: blocks)
        blocks = fresh
        // 历史与 doc+layout 成对回退（Web 口径）：锚随
        // 快照恢复；模式开关状态本身不入历史。
        layout = s["layout"] as? [String: Any]
        scheduleSave()
    }

    /// 按 id 找文本单元（顶层文本块或列表项）：返
    /// 回 id + 字符数（选区恢复的钳制口径）。
    private func textUnit(
        id: String) -> (id: String, chars: Int)? {
        for b in blocks {
            if b.id == id, b.isText {
                return (b.id, b.text.count)
            }
            for item in b.itemStates
            where item.id == id {
                return (item.id, item.text.count)
            }
        }
        return nil
    }

    /// 第一个文本单元（恢复兜底落点，Web restore_
    /// focus 的 first_editable 同口径）。
    private func firstTextUnit()
        -> (id: String, chars: Int)? {
        for b in blocks {
            if b.isText { return (b.id, b.text.count) }
            if let item = b.itemStates.first {
                return (item.id, item.text.count)
            }
        }
        return nil
    }

    /// 撤销/重做后选区恢复（F-11）：优先回到条目
    /// 所附选区——块在恢复后文档中仍为文本单元
    /// 时，落点按该单元字符数钳制、选区长度随附
    /// （经 focusBlockId/pendingCaretOffset/
    /// pendingSelectionLength 既有消费面投递）；
    /// 块已不存在则落第一个文本单元首；全文无文
    /// 本单元则清焦点请求。返回判读串供 Diag。
    private func restoreSelection(_ sel: UndoSel?)
        -> String {
        if let sel, let unit = textUnit(id: sel.blockId) {
            let loc = min(max(sel.location, 0),
                          unit.chars)
            focusBlockId = unit.id
            pendingCaretOffset = loc
            pendingSelectionLength = min(
                max(sel.length, 0), unit.chars - loc)
            return "\(unit.id)@\(loc)"
                + "+\(pendingSelectionLength)"
        }
        if let first = firstTextUnit() {
            focusBlockId = first.id
            pendingCaretOffset = 0
            pendingSelectionLength = 0
            return "\(first.id)@0(fallback)"
        }
        focusBlockId = nil
        pendingCaretOffset = nil
        pendingSelectionLength = 0
        return "none"
    }

    /// 聚焦请求撤销单点（fix_focus_request_
    /// revoke）：聚焦请求（focusBlockId +
    /// pendingCaretOffset + pendingSelection-
    /// Length 三元组）的生命周期收口——投递成功
    /// 后的清账在消费面异步块内（consumeFocus-
    /// Request / 已聚焦落点支），done/失焦若落在
    /// 「已置下未清账」窗口内，残留的 focusBlockId
    /// 会在辞焦后的更新轮被消费面重新投递、把已
    /// leave 的块拉回编辑（0.9.92 装机判读 §1.3
    /// 定罪：done 后 donecapsule expand 键盘重现、
    /// branch 恒 editing、须第二次 done 才落定）。
    /// 收口事件在此单点撤销待投递请求：
    /// - 无条件形（target=nil）：「完成」done——
    ///   编辑会话收口，任何待投递请求皆与之相悖；
    /// - 目标限定形：textViewDidEndEditing 与
    ///   deleteBlock——只撤销指向该块的请求。
    ///   目标限定是构造前提：拆/并/撤销的焦点迁移
    ///   中，旧块失焦恒发生在新请求投递之后（新
    ///   块 becomeFirstResponder 使旧块辞焦），无
    ///   条件撤销会误杀迁移目标的新请求（撤销/
    ///   重做的 restoreSelection 请求即此形）。
    /// focusCaretEnd 不在此清：它是落点模式旗、
    /// 由全部置下点逐次显式写（A-4 口径），且读
    /// 点恒被在飞请求门控（restoreSelection 恒
    /// 配套非空 pendingCaretOffset），残留无消费
    /// 面。撤销实际发生（有请求在飞）才记行，
    /// 常态收口零噪音。
    func revokePendingFocusRequest(
        target: String? = nil, via: String) {
        if let target, focusBlockId != target {
            return
        }
        guard focusBlockId != nil
                || pendingCaretOffset != nil else {
            return
        }
        let revoked = focusBlockId ?? "-"
        focusBlockId = nil
        pendingCaretOffset = nil
        pendingSelectionLength = 0
        DiagLog.shared.log(.info,
            "EDIT focus revoke \(revoked) via=\(via)")
    }

    /// 撤销漏斗单点（F-12）：菜单 / Cmd+Z / 三指
    /// 手势 / 标题字段 Cmd+Z 四入口只经此二函数。
    func undo() {
        let cur = snapshot()
        guard let target = history.performUndo(
            currentPayload: cur,
            currentKey: snapshotKey(cur),
            currentSel: currentSel()) else { return }
        applySnapshot(target.payload)
        let restored = restoreSelection(target.sel)
        syncHistoryFlags()
        DiagLog.shared.log(.info,
            "EDIT undo 余栈 undo=\(history.undoDepth) "
            + "redo=\(history.redoDepth) "
            + "merged=\(history.mergedCount) "
            + "dedup=\(history.dedupedCount) "
            + "focus=\(restored)")
    }

    func redo() {
        let cur = snapshot()
        guard let target = history.performRedo(
            currentPayload: cur,
            currentKey: snapshotKey(cur),
            currentSel: currentSel()) else { return }
        applySnapshot(target.payload)
        let restored = restoreSelection(target.sel)
        syncHistoryFlags()
        DiagLog.shared.log(.info,
            "EDIT redo 余栈 undo=\(history.undoDepth) "
            + "redo=\(history.redoDepth) "
            + "merged=\(history.mergedCount) "
            + "dedup=\(history.dedupedCount) "
            + "focus=\(restored)")
    }

    /// 正文字数（Web/原版同源口径：rust editor
    /// model.rs orig_char_count 逐字对原版
    /// editor.js:2454——只计顶层 paragraph 块、
    /// 去 \n、长度按 UTF-16 码元即 JS String
    /// .length，emoji 等星光平面字符算 2）。
    /// 旧原生口径以 isText 宽集（heading/todo/
    /// quote/callout/codeBlock 全入）+ 字素簇
    /// 计数，同篇在 Web 与原生显示两个数
    /// （audit_perf_data_20261130 F7 A-2）。
    /// 与 Web 余差（登记待裁）：原版只计段落
    /// 首叶子文本，原生文本模型无叶子分段、按
    /// 整段计——带行内标记的段落两端可差首叶
    /// 子外长度；复刻该 quirk 需叶子分段模型，
    /// 不在本批。
    var wordCount: Int {
        blocks.filter { $0.type == "paragraph" }
            .reduce(0) {
                $0 + $1.text
                    .replacingOccurrences(
                        of: "\n", with: "").utf16.count
            }
    }

    private func preparedItem() -> MemoItem {
        var it = item
        it.title = title
        it.blocks = blocks
        if let bg = bgColor {
            it.raw["bgColor"] = bg
        } else {
            it.raw.removeValue(forKey: "bgColor")
        }
        if let fid = bgImageFileId {
            it.raw["bgImage"] = ["fileId": fid]
        } else {
            it.raw.removeValue(forKey: "bgImage")
        }
        if let l = layout {
            it.raw["layout"] = l
        } else {
            it.raw.removeValue(forKey: "layout")
        }
        return it
    }

    func scheduleSave() {
        saveWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.library.persist(self.preparedItem())
        }
        saveWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6,
                                      execute: work)
    }

    func saveNow() {
        saveWork?.cancel()
        library.persist(preparedItem())
    }

    /// 背景底表颜色面生效单点（唯一调用点 = 底表
    /// 关闭编排）：选色/移除色恒同步清图——底表
    /// 选择语义互斥（一次只选定一个背景），图只
    /// 由 setBgImage 引入；呈现的「图优先」只管
    /// 图在位时的覆盖派生、不管选择。旧 setBgColor
    /// 即本面（调用点唯一，随图面扩容改名收口）。
    func applyBgSheetColor(_ hex: String?) {
        pushHistory()
        bgColor = hex
        bgImageFileId = nil
        scheduleSave()
    }

    /// 背景图生效单点（选图回程/移除图片）：fid
    /// 非空 = 设/换图（不清色——色是移除图后的
    /// 回落面）；nil = 移除图片（回落色/默认）。
    /// 设/换/移除三态各记一行 Diag（只记 fid）。
    func setBgImage(_ fid: String?) {
        let action = fid == nil
            ? "remove"
            : (bgImageFileId == nil ? "set" : "change")
        pushHistory()
        bgImageFileId = fid
        DiagLog.shared.log(.info,
            "EDIT bg image \(action) fid=\(fid ?? "-")")
        scheduleSave()
    }

    // ── 块型转换单点（E3，Web apply_type +
    // clear_type_fields 等价） ──
    /// 旧类型字段清理（Web clear_type_fields 等
    /// 价）：摘 attrs 的 level/checked 两键。attrs
    /// 清空后整键摘除（不留空壳，与 Web 序列化省
    /// 略空 attrs 同果）。calloutType 不清——Web
    /// clear 同口径（变体字段转出保留、转回提示
    /// 时复活，两侧一致，审计定案登记）。
    private func clearTypeFields(_ n: inout [String: Any]) {
        guard var attrs = n["attrs"] as? [String: Any]
        else { return }
        attrs.removeValue(forKey: "level")
        attrs.removeValue(forKey: "checked")
        n["attrs"] = attrs.isEmpty ? nil : attrs
    }

    /// 块型转换单点（Web apply_type 口径）：块菜
    /// 单 setBlockType 与斜杠 applySlash 的 convert
    /// 两路径共用——先清旧类型字段、再按目标设新
    /// 字段（heading 设 level、todo 恒设 checked
    /// =false），根除 checked/level 残留落盘与
    /// 「转回待办勾选复活」（F-03）；待办重转两
    /// 路径 checked 口径随之收敛一致（m-02）。
    /// calloutType 不设：重转提示保留既有变体
    /// （M-04），新转入缺省呈现 note 与旧菜单路
    /// 径同果。children 不在此动（两路径各有口
    /// 径：菜单保留原 children、斜杠以当前 runs
    /// 重组后调用本点）；checked 镜像同步（转入
    /// todo 恒 false）；nodeVersion 由调用方 bump。
    func convertNodeType(_ b: BlockState, type: String,
                         level: Int = 2) {
        var n = b.node
        n["type"] = type
        clearTypeFields(&n)
        if type == "heading" || type == "todo" {
            var attrs = n["attrs"] as? [String: Any]
                ?? [:]
            if type == "heading" {
                attrs["level"] = level
            } else {
                attrs["checked"] = false
            }
            n["attrs"] = attrs
        }
        b.node = n
        if type == "todo" { b.checked = false }
    }

    /// 尾随空段补插（Web needsTrailingParagraph
    /// 口径）：转 todo/callout 后下一块不是现成
    /// 空段就补一段（M-03，菜单/斜杠顶层路径共
    /// 用；callout 与 todo 同臂系 Web op_convert
    /// 顶层口径，斜杠审计 S7）；焦点不动。现成
    /// 空段判定与 Web is_empty_para 同式
    /// （paragraph 且纯文本 trim 后为空）。
    private func ensureTrailingEmptyPara(
        after b: BlockState) {
        if let i = blocks.firstIndex(where: { $0 === b }),
           i + 1 < blocks.count,
           blocks[i + 1].type == "paragraph",
           blocks[i + 1].text.trimmingCharacters(
               in: .whitespaces).isEmpty {
            return
        }
        _ = trailingParagraph(after: b)
    }

    /// 有序列表起始号读取（Web list_start 口
    /// 径）：非 numbered 恒 1；字段缺失/非法
    /// （<1）读 1（存量无 start 按 1，读取不回写）。
    /// 有序列表起始号单点：非 numbered 恒 1、<1
    /// 钳 1。可见性为内部级（audit_full_20261129
    /// A-5）：呈现面 marker（MomentBlockViews）与
    /// promoteListItem 尾表共用此单点——旧形态两
    /// 处手写直读 attrs 无钳制，异常存量（start
    /// ≤0）下呈现显 0./-1.、尾表把未钳值写回落
    /// 盘，与模型运算口径分叉。与 shiftListStart
    /// 跨文件共用同式。
    func listStart(of list: BlockState) -> Int {
        guard list.type == "numbered-list" else { return 1 }
        let attrs = list.node["attrs"] as? [String: Any]
        let s = attrs?["start"] as? Int ?? 1
        return s >= 1 ? s : 1
    }

    /// 有序列表起始号写入（Web set_list_start
    /// 口径）：仅 numbered 生效；start ≤ 1 删字
    /// 段（常态不落冗余字节）。
    private func setListStart(_ list: BlockState,
                              _ start: Int) {
        guard list.type == "numbered-list" else { return }
        var n = list.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        if start <= 1 {
            attrs.removeValue(forKey: "start")
        } else {
            attrs["start"] = start
        }
        n["attrs"] = attrs.isEmpty ? nil : attrs
        list.node = n
    }

    /// 列表头部摘除 removed 项后 start 递增
    /// （Web shift_list_start 口径）：存续项显示
    /// 号不变（F-05）。可见性为内部级：跨块选区
    /// replaceRange（MomentXSelBridge.swift 的
    /// EditorModel 扩展）共用此单点，不另写一份。
    func shiftListStart(_ list: BlockState,
                        by removed: Int) {
        guard removed > 0 else { return }
        setListStart(list, listStart(of: list) + removed)
    }

    /// 待办勾选切换（具名入口，U4a 抽取）：勾选钮
    /// 与自检驱动共用同一体——压历史、翻转、回写
    /// node attrs、版本自增、排保存，五步恒同序。
    func toggleTodoChecked(_ b: BlockState) {
        pushHistory()
        b.checked.toggle()
        var n = b.node
        var attrs = n["attrs"] as? [String: Any] ?? [:]
        attrs["checked"] = b.checked
        n["attrs"] = attrs
        b.node = n
        b.nodeVersion += 1
        scheduleSave()
    }

    func setBlockType(_ b: BlockState, type: String,
                      level: Int = 2) {
        pushHistory()
        convertNodeType(b, type: type, level: level)
        if type == "todo" || type == "callout" {
            ensureTrailingEmptyPara(after: b)
        }
        b.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT convert \(b.id) -> \(type)"
            + (type == "heading" ? " level=\(level)" : ""))
    }

    /// 智能前缀命中（F-02，Web ops.rs smart_prefix_
    /// match 逐条镜像）：只看首行（多行文本首行之外
    /// 的内容在 Web 转换时一并丢弃、同口径）；捕获
    /// 正文为 trim 后文本（rest 仅空白时正文为空串
    /// 仍命中，与 Web 同式）。
    private enum SmartPrefixHit {
        case heading(Int, String)
        case quote(String)
        case todo(String)
        case divider
    }

    private static func smartPrefixMatch(
        _ raw: String) -> SmartPrefixHit? {
        if raw.isEmpty { return nil }
        let firstLine = raw.prefix(while: { $0 != "\n" })
        // ### / ## / # + 字面空格 + 至少一字符。
        for (prefix, level) in [("### ", 3), ("## ", 2),
                                ("# ", 1)] {
            if firstLine.hasPrefix(prefix) {
                let rest = firstLine.dropFirst(prefix.count)
                if !rest.isEmpty {
                    return .heading(level, String(rest)
                        .trimmingCharacters(
                            in: .whitespaces))
                }
            }
        }
        // > + 至少一字符；> [!TYPE] 是标注源段、不
        // 转引用（与 md_classify 的 Callout 同界）。
        if firstLine.hasPrefix(">") {
            let rest = firstLine.dropFirst()
            if !rest.isEmpty {
                let t = rest.drop(while: { c in
                    c.unicodeScalars.allSatisfy({
                        CharacterSet.whitespaces
                            .contains($0)
                    })
                })
                var callout = false
                if t.hasPrefix("[!") {
                    let after = t.dropFirst(2)
                    if let c = after.first,
                       !c.unicodeScalars.allSatisfy({
                           CharacterSet.whitespaces
                               .contains($0)
                       }) {
                        callout = true
                    }
                }
                if !callout {
                    return .quote(String(rest)
                        .trimmingCharacters(
                            in: .whitespaces))
                }
            }
        }
        // [ ] / [] + 字面空格 + 至少一字符 → 待办。
        for prefix in ["[ ] ", "[] "] {
            if firstLine.hasPrefix(prefix) {
                let rest = firstLine.dropFirst(prefix.count)
                if !rest.isEmpty {
                    return .todo(String(rest)
                        .trimmingCharacters(
                            in: .whitespaces))
                }
            }
        }
        // 分隔线：全文恰为 ---（不 trim、全串相等）。
        if raw == "---" { return .divider }
        return nil
    }

    /// 智能前缀尾扫（F-02，Web apply_smart_prefix
    /// 口径）：扫全 doc 顶层段落（文档序），首个命
    /// 中者转块型、每次只转一处；转换形态与斜杠转
    /// 换同构（同 id、单文本子节点、类型字段走转
    /// 换单点 convertNodeType 先清后设、正文为捕
    /// 获的纯文本——行内格式随 Web 同口径不保
    /// 留）；焦点落新块文末。divider 只原地替换、
    /// 不补尾随段，焦点落 divider 本身（caret 0）。
    /// 斜杠面板/链接表单打开时跳过（Web showSlash
    /// 守卫）。调用点与 Web 文本类消息尾一一对应：
    /// didChange（inputSync）、insertLines（paste
    /// Text）、splitBlock（split）、merge 两路
    /// （merge）；组字期由 didChange 守卫天然不到
    /// 此处。
    func applySmartPrefixIfNeeded() {
        guard slashBlockId == nil,
              linkFormBlockId == nil else { return }
        for b in blocks where b.type == "paragraph" {
            guard let hit = Self.smartPrefixMatch(b.text)
            else { continue }
            pushHistory()
            switch hit {
            case .divider:
                b.node = ["id": b.id, "type": "divider"]
                b.nodeVersion += 1
                if editingBlockId == b.id {
                    editingBlockId = nil
                }
                focusBlockId = b.id
                focusCaretEnd = false
                pendingCaretOffset = 0
                DiagLog.shared.log(.info,
                    "EDIT smart prefix -> divider "
                    + "\(b.id)")
            case .heading(let level, let text):
                convertSmartPrefix(b, type: "heading",
                                   level: level, text: text)
                DiagLog.shared.log(.info,
                    "EDIT smart prefix -> heading"
                    + "\(level) \(b.id)")
            case .quote(let text):
                convertSmartPrefix(b, type: "quote",
                                   text: text)
                DiagLog.shared.log(.info,
                    "EDIT smart prefix -> quote \(b.id)")
            case .todo(let text):
                convertSmartPrefix(b, type: "todo",
                                   text: text)
                DiagLog.shared.log(.info,
                    "EDIT smart prefix -> todo \(b.id)")
            }
            scheduleSave()
            return
        }
    }

    /// 智能前缀的文本类转换落点（与 applySlash 的
    /// convert 同形：children 以新 runs 重组后走转
    /// 换单点，焦点落转换后文本末尾）。
    private func convertSmartPrefix(_ b: BlockState,
                                    type: String,
                                    level: Int = 2,
                                    text: String) {
        b.runs = text.isEmpty ? [] : [["text": text]]
        var n = b.node
        n["children"] = BlockState.childrenFrom(
            runs: b.runs)
        b.node = n
        convertNodeType(b, type: type, level: level)
        b.text = text
        b.nodeVersion += 1
        focusBlockId = b.id
        focusCaretEnd = false
        pendingCaretOffset = text.count
    }

    func addImageBlock(fileId: String) {
        pushHistory()
        let b = BlockState(node: [
            "id": "b-" + UUID().uuidString.prefix(8).lowercased(),
            "type": "image",
            "attrs": ["fileId": fileId],
            "children": [],
        ])
        blocks.append(b)
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT add image block \(fileId)")
    }

    /// 视频块新建（F-15，2026-11-27 裁定原生增强；
    /// Web 无插入路、仅存量呈现）：节点形与 image 块
    /// 同位（attrs.fileId 为规范位——Web blocks.rs 的
    /// video 分支正是按 file_id 渲染 BlobMedia、原生
    /// VideoBlockView 亦按 block.fileId 取数），入块
    /// 路由在附件/选片两处按 UTType.movie 分流。
    func addVideoBlock(fileId: String) {
        pushHistory()
        let b = BlockState(node: [
            "id": "b-" + UUID().uuidString.prefix(8).lowercased(),
            "type": "video",
            "attrs": ["fileId": fileId],
            "children": [],
        ])
        blocks.append(b)
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT add video block \(fileId)")
    }

    /// 粘贴图片成块（E17）：存附件后在当前块后插图片
    /// 块；图后非文本块则补尾随空段并落焦（原子块收尾
    /// 口径），是文本块则落焦其首。
    func insertPastedImage(block: BlockState, data: Data) {
        let fid = "att-" + UUID().uuidString
            .prefix(12).lowercased()
        // 写失败不成块：不留引用空附件的死块。
        guard library.putAttachment(fid, data) else {
            DiagLog.shared.log(.error,
                "粘贴图片未成块（附件写入失败）fid=\(fid)")
            return
        }
        pushHistory()
        let b = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "image",
            "attrs": ["fileId": fid],
            "children": [],
        ])
        if let i = blocks.firstIndex(
            where: { $0 === block }) {
            blocks.insert(b, at: i + 1)
            if i + 2 < blocks.count, blocks[i + 2].isText {
                focusBlockId = blocks[i + 2].id
                focusCaretEnd = false
            } else {
                let p = trailingParagraph(after: b)
                focusBlockId = p.id
                focusCaretEnd = false
            }
        } else {
            blocks.append(b)
        }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT paste image -> block \(fid)")
    }

    func addAttachmentBlock(fileId: String, name: String,
                            size: Int) {
        pushHistory()
        let b = BlockState(node: [
            "id": "b-" + UUID().uuidString.prefix(8).lowercased(),
            "type": "attachment",
            "attrs": ["fileId": fileId, "name": name,
                      "size": size],
            "children": [],
        ])
        blocks.append(b)
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT attach \(fileId) \(name)")
    }

    func deleteBlock(_ b: BlockState) {
        pushHistory()
        // 卡状态机卫生（fix_card_edit_chrome_
        // lifecycle）：删的正是编辑/菜单在席块时
        // 在本单点收口——旧形态只有卡菜单删除项
        // 一处手动预清，经其他路径删块（撤销链/
        // 块菜单）后 cardEditBlockId 悬空指向已删
        // 块：框无处呈现而状态非空、撤销复活该块
        // 时框无由重现。收口后菜单项不再手动预清。
        if cardEditBlockId == b.id {
            exitCardEdit(via: "delete")
        }
        if cardMenuBlockId == b.id {
            cardMenuBlockId = nil
        }
        if selectedBlockId == b.id {
            selectedBlockId = nil
        }
        // 聚焦请求收口（fix_focus_request_
        // revoke）：待投递请求指向被删块时在删
        // 除同点撤销——目标块消失后无视图可消费
        // 请求，旧形态 focusBlockId 永久悬空
        // （mdBranch/currentSel 读面被陈旧值
        // 污染）。经撤销单点、目标限定形。
        revokePendingFocusRequest(
            target: b.id, via: "delete")
        blocks.removeAll { $0.id == b.id }
        if blocks.isEmpty {
            blocks.append(BlockState(
                node: Self.emptyParagraphNode()))
        }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT delete block \(b.id) type=\(b.type)")
    }

    /// 回车拆块（Web 口径）：当前块留 before，新块承
    /// after 并聚焦（光标落新块首）。
    func splitBlock(_ b: BlockState,
                    before: NSAttributedString,
                    after: NSAttributedString) {
        var before = before
        var after = after
        // 定界符内回车自动闭合（feat_delim_
        // autoclose，原生增强、Web 无同面）：段
        // 落块拆分前在单点裁定——光标在公式段内
        // 侧/未闭合开定界符后时先补闭合/重开再
        // 拆，两块公式各自成立；裁定与调整皆纯
        // 函数（MomentDelimClose），本处只落
        // Diag 与串替换。pushHistory 在调整后
        // 单点压栈——补定界符与拆块同属一步撤
        // 销（撤销一步可回）。非段落块（待办/
        // 引用等 MD 不入判据者）不经此面。
        if b.type == "paragraph" {
            let full = before.string + after.string
            let verdict = DelimAutoclose.evaluate(
                text: full,
                caret: before.string.unicodeScalars
                    .count)
            if let plan = verdict.plan {
                let adjusted = DelimAutoclose.apply(
                    plan, before: before, after: after)
                before = adjusted.0
                after = adjusted.1
                DiagLog.shared.log(.info,
                    "EDIT delim autoclose \(b.id) "
                    + "kind=\(plan.kind) "
                    + "delim=\(plan.delim)")
            } else if full.contains("$"),
                      let reason = verdict.reason {
                DiagLog.shared.log(.info,
                    "EDIT delim autoclose \(b.id) "
                    + "skip reason=\(reason)")
            }
        }
        pushHistory()
        let base = Marks.baseFont(for: b)
        b.runs = Marks.runs(from: before, base: base)
        b.text = before.string
        b.nodeVersion += 1
        var node: [String: Any] = [
            "id": "b-" + UUID().uuidString.prefix(8)
                .lowercased(),
            "type": b.type == "heading" ? "paragraph" : b.type,
            "children": [["text": after.string]],
        ]
        if b.type == "todo" {
            node["attrs"] = ["checked": false]
        }
        let nb = BlockState(node: node)
        nb.runs = Marks.runs(from: after, base: base)
        nb.text = after.string
        if let i = blocks.firstIndex(where: { $0.id == b.id }) {
            blocks.insert(nb, at: i + 1)
        } else {
            blocks.append(nb)
        }
        focusBlockId = nb.id
        focusCaretEnd = false
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT split \(b.type) \(b.id) -> \(nb.id)")
        // 智能前缀尾扫（F-02，Web split 消息尾同位）。
        applySmartPrefixIfNeeded()
    }

    /// T-4：空待办/空引用回车——自身转段落退出该类
    /// 型（摘 todo 的 checked 属性），不拆块、光标留
    /// 原块。非空时不走此路（回车仍拆块产同型新块）。
    func exitEmptyBlock(_ b: BlockState) {
        pushHistory()
        var n = b.node
        n["type"] = "paragraph"
        n.removeValue(forKey: "attrs")
        b.node = n
        b.nodeVersion += 1
        focusBlockId = b.id
        focusCaretEnd = true
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT split-exit-styled \(b.id)")
    }

    /// 并块后光标落点（字符偏移），BlockTextView 消费。
    var pendingCaretOffset: Int?
    // E2/F-11：待投递选区长度（字符口径）——撤销/
    // 重做恢复非零选区时与 pendingCaretOffset 配
    // 对投递（updateUIView 两支消费后随落点一并
    // 异步清零），其余路径恒 0。
    var pendingSelectionLength = 0

    /// 向前找最近的文本块（跳过原子块，T-11 口径）。
    private func nearestTextBlock(before i: Int) -> BlockState? {
        var j = i - 1
        while j >= 0 {
            if blocks[j].isText { return blocks[j] }
            j -= 1
        }
        return nil
    }

    /// 段首退格并块（Web 口径）：并入上一文本块，光标
    /// 落接合处；当前块为空时删块并向前跳过原子块落
    /// 最近文本块末尾（T-11，无目标则保留空块）；prev
    /// 为列表块时并入其末项（T-13）。结构守卫成员
    /// （isStructuralAtomic，卡片机制）两向例外：自身
    /// 为成员时不并入前块、prev 为成员时落 F-08 选
    /// 中支（impl_card_guard_unify；Web 文本流口径的
    /// 有意偏离，仅限成员集）。
    func mergeBlockBackward(_ b: BlockState) {
        guard let i = blocks.firstIndex(
            where: { $0.id == b.id }), i > 0 else { return }
        let prev = blocks[i - 1]
        if b.text.isEmpty {
            guard let target = nearestTextBlock(before: i)
            else {
                // 无更早文本块：保留空块、无动作
                // （Web 同口径，Diag 对齐其 kept 行）。
                DiagLog.shared.log(.info,
                    "EDIT merge empty \(b.id) kept "
                    + "(only atomics before)")
                return
            }
            pushHistory()
            blocks.remove(at: i)
            focusBlockId = target.id
            focusCaretEnd = true
            DiagLog.shared.log(.info,
                "EDIT merge empty \(b.id) -> \(target.id)")
        } else if b.isStructuralAtomic {
            // 结构守卫·自身支（卡片机制，
            // impl_card_guard_unify）：成员（代码块）
            // 段首退格不并入前块——并入即块身份与字
            // 面内容一并溶解（卡片无文本、天然无此
            // 路）。按键已在 shouldChange 吞掉，此处
            // 只落 Diag、不动数据，与 F-08 原子支同
            // 为「键盘无结构动作」收口。空成员自删走
            // 上方空支（无内容可失，不在守卫面内）。
            DiagLog.shared.log(.info,
                "EDIT merge backspace guarded self "
                + "\(b.id) kept (no merge)")
        } else if prev.isText && !prev.isStructuralAtomic {
            pushHistory()
            let junction = prev.text.count
            prev.runs = prev.runs + b.runs
            prev.text = prev.text + b.text
            prev.nodeVersion += 1
            blocks.remove(at: i)
            focusBlockId = prev.id
            focusCaretEnd = false
            pendingCaretOffset = junction
            DiagLog.shared.log(.info,
                "EDIT merge \(b.id) -> \(prev.id) "
                + "at \(junction)")
        } else if prev.type == "bulleted-list"
            || prev.type == "numbered-list",
            let last = prev.itemStates.last {
            // T-13：段落并入列表末项，光标落接合处。
            pushHistory()
            let junction = last.text.count
            last.runs = last.runs + b.runs
            last.text = last.text + b.text
            last.nodeVersion += 1
            prev.nodeVersion += 1
            blocks.remove(at: i)
            focusBlockId = last.id
            focusCaretEnd = false
            pendingCaretOffset = junction
            DiagLog.shared.log(.info,
                "EDIT merge \(b.id) -> list-item "
                + "\(last.id)")
        } else {
            // F-08：非空块段首退格撞原子前驱——Web
            // op_merge 原子支口径：不删原子块、不并
            // 文本，只把原子块带入选中态（sel_block
            // 同位），两块与文本全保留；键盘永不删
            // 非文本块（删除走卡菜单明路）。此前三
            // 分支全不命中、按键已被 shouldChange
            // 吞掉，是无效果、无 Diag 的死键。
            selectedBlockId = prev.id
            DiagLog.shared.log(.info,
                "EDIT merge backspace before atomic "
                + "\(prev.id) selected (kept)")
        }
        scheduleSave()
        // 智能前缀尾扫（F-02，Web merge 消息尾同位）。
        applySmartPrefixIfNeeded()
    }

    /// 向后找最近的文本块（跳过原子块与列表，
    /// nearestTextBlock(before:) 的镜像）。
    private func nearestTextBlock(after i: Int)
        -> BlockState? {
        var j = i + 1
        while j < blocks.count {
            if blocks[j].isText { return blocks[j] }
            j += 1
        }
        return nil
    }

    /// 块末前向删除并块（B-05，Web op_merge_forward
    /// 同口径）：与段首退格严格对称——内容恒并入
    /// 较早的存活块、光标落接合处。当前块为空时删
    /// 块、向后跳过原子块落最近文本块块首（无目标
    /// 保留空块）；下一块为列表时其首项并入当前
    /// 块；下一块为原子块时不删、只带入选中态。结
    /// 构守卫成员两向例外与退格镜像：自身为成员时
    /// 不吸收后块、next 为成员时落选中支
    /// （impl_card_guard_unify）。
    func mergeBlockForward(_ b: BlockState) {
        guard let i = blocks.firstIndex(
            where: { $0.id == b.id }) else { return }
        if b.text.isEmpty {
            guard let target = nearestTextBlock(
                after: i) else {
                // 无更晚文本块：保留空块、无动作
                // （退格空支镜像，Diag 对齐其 kept
                // 行）。
                DiagLog.shared.log(.info,
                    "EDIT merge fwd empty \(b.id) kept "
                    + "(only atomics after)")
                return
            }
            pushHistory()
            blocks.remove(at: i)
            focusBlockId = target.id
            focusCaretEnd = false
            pendingCaretOffset = 0
            DiagLog.shared.log(.info,
                "EDIT merge fwd empty \(b.id) "
                + "-> \(target.id)")
        } else if i < blocks.count - 1 {
            let next = blocks[i + 1]
            if b.isStructuralAtomic {
                // 结构守卫·自身支（段首退格自守卫的
                // 镜像）：成员（代码块）块末前向删除
                // 不吸收后块入内，只落 Diag、不动数据。
                DiagLog.shared.log(.info,
                    "EDIT merge fwd guarded self "
                    + "\(b.id) kept (no merge)")
            } else if next.isText && !next.isStructuralAtomic {
                pushHistory()
                let junction = b.text.count
                b.runs = b.runs + next.runs
                b.text = b.text + next.text
                b.nodeVersion += 1
                blocks.remove(at: i + 1)
                focusBlockId = b.id
                focusCaretEnd = false
                pendingCaretOffset = junction
                DiagLog.shared.log(.info,
                    "EDIT merge fwd \(next.id) "
                    + "-> \(b.id) at \(junction)")
            } else if next.isList,
                      let first = next.itemStates.first {
                // T-13 镜像：下一列表首项并入当前
                // 块，存续首项原号不变 → start +1；
                // 表空删表。
                pushHistory()
                let junction = b.text.count
                b.runs = b.runs + first.runs
                b.text = b.text + first.text
                b.nodeVersion += 1
                next.itemStates.remove(at: 0)
                if next.itemStates.isEmpty {
                    blocks.remove(at: i + 1)
                } else {
                    shiftListStart(next, by: 1)
                }
                next.nodeVersion += 1
                focusBlockId = b.id
                focusCaretEnd = false
                pendingCaretOffset = junction
                DiagLog.shared.log(.info,
                    "EDIT merge fwd list-item "
                    + "\(first.id) -> \(b.id) "
                    + "at \(junction)")
            } else {
                // 原子后继（F-08 镜像）：不删原子
                // 块、不并文本，只带入选中态，两块
                // 全保留；删卡走卡菜单明路。
                selectedBlockId = next.id
                DiagLog.shared.log(.info,
                    "EDIT merge fwd before atomic "
                    + "\(next.id) selected (kept)")
            }
        } else {
            // 末块块末：无下一块、无动作。
            return
        }
        scheduleSave()
        // 智能前缀尾扫（F-02，merge 消息尾同位）。
        applySmartPrefixIfNeeded()
    }

    /// 前向删除并块的按键面入口：按 blockId 定位
    /// 编辑单元——顶层文本块走 mergeBlockForward、
    /// 列表项（含嵌套）走 mergeListItemForward；
    /// 定位不到放行原生（理论不可达）。
    func mergeForwardFromKey(blockId: String) -> Bool {
        if let b = blocks.first(
            where: { $0.id == blockId }), b.isText {
            mergeBlockForward(b)
            return true
        }
        for list in blocks where list.isList {
            if let hit = findItem(blockId, in: list) {
                mergeListItemForward(list: hit.list,
                                     item: hit.item)
                return true
            }
        }
        return false
    }

    /// 在列表（含嵌套子表）内按 id 找列表项。
    private func findItem(
        _ id: String, in list: BlockState
    ) -> (list: BlockState, item: BlockState)? {
        for item in list.itemStates {
            if item.id == id { return (list, item) }
            if let nested = item.nestedList,
               let hit = findItem(id, in: nested) {
                return hit
            }
        }
        return nil
    }

    /// 多行文本插入（回车于列表项 / 粘贴多行共用，E17）：
    /// 当前块保留 before+首行，其余行逐行成新块（列表项
    /// 或同类文本块，heading 降段落），末行拼 after。
    func insertLines(_ b: BlockState,
                     listParent: BlockState?,
                     before: NSAttributedString,
                     lines: [String],
                     after: NSAttributedString) {
        guard !lines.isEmpty else { return }
        pushHistory()
        let base = Marks.baseFont(for: b)
        func plainRuns(_ s: String) -> [[String: Any]] {
            s.isEmpty ? [] : [["text": s]]
        }
        let beforeRuns = Marks.runs(from: before, base: base)
        let afterRuns = Marks.runs(from: after, base: base)
        b.runs = beforeRuns + plainRuns(lines[0])
        b.text = before.string + lines[0]
        b.nodeVersion += 1
        var lastBlock = b
        if lines.count > 1 {
            for k in 1..<lines.count {
                let isLast = k == lines.count - 1
                let segRuns = plainRuns(lines[k])
                    + (isLast ? afterRuns : [])
                let segText = lines[k]
                    + (isLast ? after.string : "")
                if let list = listParent {
                    let node: [String: Any] = [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": "list-item",
                        "children": [["text": segText]],
                    ]
                    let nb = BlockState(node: node)
                    nb.runs = segRuns
                    nb.text = segText
                    if let i = list.itemStates.firstIndex(
                        where: { $0 === lastBlock }) {
                        list.itemStates.insert(nb, at: i + 1)
                    } else {
                        list.itemStates.append(nb)
                    }
                    lastBlock = nb
                } else {
                    var node: [String: Any] = [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": b.type == "heading"
                            ? "paragraph" : b.type,
                        "children": [["text": segText]],
                    ]
                    if b.type == "todo" {
                        node["attrs"] = ["checked": false]
                    }
                    let nb = BlockState(node: node)
                    nb.runs = segRuns
                    nb.text = segText
                    if let i = blocks.firstIndex(
                        where: { $0 === lastBlock }) {
                        blocks.insert(nb, at: i + 1)
                    } else {
                        blocks.append(nb)
                    }
                    lastBlock = nb
                }
            }
        } else {
            b.runs = b.runs + afterRuns
            b.text = b.text + after.string
            b.nodeVersion += 1
        }
        listParent?.nodeVersion += 1
        focusBlockId = lastBlock.id
        focusCaretEnd = lines.count == 1
        if lines.count > 1 {
            pendingCaretOffset = nil
            focusCaretEnd = false
            // 光标落末块 = 末行文本长度（不含 after 时为行末）
            pendingCaretOffset = lines[lines.count - 1].count
        }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT insert lines \(lines.count) into \(b.id)")
        // 智能前缀尾扫（F-02，Web pasteText 消息尾
        // 同位：「# 标题行\n正文」首块成标题）。
        applySmartPrefixIfNeeded()
    }

    /// 空项回车退出列表（Web 口径）：该项转空段落落到
    /// 列表后，其后子项自成新列表（列表被劈开）。
    func exitListItem(list: BlockState, item: BlockState) {
        guard let idx = list.itemStates.firstIndex(
            where: { $0 === item }) else { return }
        pushHistory()
        let trailing = Array(
            list.itemStates.dropFirst(idx + 1))
        list.itemStates.removeSubrange(idx...)
        let p = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "paragraph",
            "children": [["text": ""]],
        ])
        if let li = blocks.firstIndex(where: { $0 === list }) {
            if list.itemStates.isEmpty && trailing.isEmpty {
                blocks[li] = p
            } else if list.itemStates.isEmpty {
                blocks[li] = p
                let nl = BlockState(node: [
                    "id": "b-" + UUID().uuidString
                        .prefix(8).lowercased(),
                    "type": list.type,
                    "children": [],
                ])
                nl.itemStates = trailing
                // 尾表 start 按首项号传递（F-05，
                // Web op_split 同式：原 start +
                // idx + 1，被退出项占一号）。
                setListStart(nl, listStart(of: list)
                             + idx + 1)
                blocks.insert(nl, at: li + 1)
            } else {
                blocks.insert(p, at: li + 1)
                if !trailing.isEmpty {
                    let nl = BlockState(node: [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": list.type,
                        "children": [],
                    ])
                    nl.itemStates = trailing
                    setListStart(nl, listStart(of: list)
                                 + idx + 1)
                    blocks.insert(nl, at: li + 2)
                }
            }
        }
        list.nodeVersion += 1
        focusBlockId = p.id
        focusCaretEnd = false
        scheduleSave()
    }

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

    /// 方向键移选（Web 桥 moveSel：环绕）。
    func slashMoveSel(_ dir: Int) {
        let n = SlashCmds.rowCommands(slashQuery).count
        guard n > 0 else { return }
        slashSel = ((slashSel + dir) % n + n) % n
    }

    /// Home/End 跳首/尾（Web 桥 selEdge）。
    func slashSelEdge(last: Bool) {
        let n = SlashCmds.rowCommands(slashQuery).count
        guard n > 0 else { return }
        slashSel = last ? n - 1 : 0
    }

    /// 回车执行选中行（Web 桥 Enter 分支）：按
    /// slashSel 取行序命令走 applySlash 单路（link
    /// 在其内分流表单、行内命令在其内分流包裹）。
    func slashApplySelected() {
        let cmds = SlashCmds.rowCommands(slashQuery)
        guard !cmds.isEmpty else { return }
        let i = min(max(slashSel, 0), cmds.count - 1)
        applySlash(cmds[i].act)
    }

    // ── 跨块方向键导航（Web crossBlockArrow） ──────
    /// 文本视图弱注册表（block.id → EditorTextView）：
    /// 方向键落焦须直接对目标视图 becomeFirstRes-
    /// ponder + 定选区（手势/按键内同步，不走 focus-
    /// BlockId 的滚动管线——那条只定块首）。
    private final class WeakTVBox {
        weak var tv: EditorTextView?
    }
    private var tvRegistry: [String: WeakTVBox] = [:]

    func registerTV(_ tv: EditorTextView, blockId: String) {
        let box = WeakTVBox()
        box.tv = tv
        tvRegistry[blockId] = box
    }

    func unregisterTV(_ tv: EditorTextView) {
        tvRegistry = tvRegistry.filter {
            $0.value.tv != nil && $0.value.tv !== tv
        }
    }

    /// 可见性为内部级：跨块选区二期扩展的几何量
    /// 测（MomentXSelBridge.swift 的 EditorModel
    /// 扩展）共用注册表/行盒/hit-test 三单点，不
    /// 另写一份（shiftListStart 跨文件共用先例）。
    func tvForBlock(_ id: String) -> EditorTextView? {
        tvRegistry[id]?.tv
    }

    /// 拾起收敛选区（0.9.49，Web pickup 的
    /// removeAllRanges 对应动作）：按压引擎与
    /// UITextView 选区长按现并行放开，文本块被拾起
    /// 的瞬间，本块文本视图可能已同步起了选区（放
    /// 大镜/选区柄）——拾起即清选区；本视图若因此
    /// 次长按持了焦点则一并辞焦（武装口径下本块不
    /// 是正在编辑的块，辞焦不伤编辑态）。返回是否
    /// 实际收敛（供行侧留痕）。非文本块无注册视图，
    /// 直接返回 false。
    func convergeSelectionOnPickup(blockId: String)
        -> Bool {
        guard let tv = tvForBlock(blockId) else {
            return false
        }
        var acted = false
        if tv.selectedTextRange != nil {
            tv.selectedTextRange = nil
            acted = true
        }
        if tv.isFirstResponder {
            tv.resignFirstResponder()
            acted = true
        }
        return acted
    }

    /// 可编辑文本单元（Web 扁平链 .text-block,
    /// .callout-edit, .li-text 的 DOM 序）：顶层文本
    /// 块（isText 含 quote/callout）直入；列表递归
    /// itemStates + nestedList（父项先于其嵌套项）。
    struct NavUnit {
        var block: BlockState
        var listParent: BlockState?
    }

    func textUnits() -> [NavUnit] {
        var out: [NavUnit] = []
        func walkList(_ list: BlockState) {
            for item in list.itemStates {
                out.append(NavUnit(block: item,
                                   listParent: list))
                if let nested = item.nestedList {
                    walkList(nested)
                }
            }
        }
        for b in blocks {
            if b.isText {
                out.append(NavUnit(block: b, listParent: nil))
            } else if b.isList {
                walkList(b)
            }
        }
        return out
    }

    /// 目标列会话（Web arrowGoalX/arrowManual）：连
    /// 续 ↑↓ 维持起始列的窗口 X；会话内已手动移过
    /// 行后块内续移也走手动（原生默认列记忆口径不
    /// 同）。散场：非 ↑↓ 键、文本变更、点按。
    private var arrowGoalX: CGFloat?
    private var arrowManual = false

    func resetArrowGoal() {
        arrowGoalX = nil
        arrowManual = false
    }

    /// 硬件键盘按键分发（EditorTextView.pressesBegan
    /// 钩调）：true = 已消费（默认处理不发生）。分
    /// 发序（Web keydown 口径）：斜杠面板开时 ↑↓/
    /// Enter/Home/End 归面板（Esc 不在此消费、归页
    /// 眉既有 Esc 链）；方向键无修饰、非组字、选区
    /// 折叠才进 crossBlockArrow；其余放行（非方向
    /// 键与 ←/→ 散目标列会话）。
    func handleKey(_ tv: EditorTextView, blockId: String,
                   press: UIPress) -> Bool {
        guard let key = press.key else { return false }
        let code = key.keyCode
        // F-09 一期跨块选区命令面（Web keydown 同序、
        // 置撤销拦截之前）：xsel 在位时 Cmd+A 重选全
        // 文、Cmd+C/X 走选区文本（剪贴板写在本面、
        // 模型层不碰）；Cmd+Z/Y 与其余 Cmd 组合先清
        // 选再放行（Web「Ctrl/Cmd 按下清 xsel」口径，
        // 撤销由下方 E2 支照常接管）。xsel 不在位时
        // Cmd+A 建立全文选区（源码态块内不触发，
        // Web !isSrcBlock 同口径）。
        if key.modifierFlags.contains(.command) {
            if xsel != nil {
                switch code {
                case .keyboardA:
                    selectAllXSel()
                    return true
                case .keyboardC:
                    if let t = xselClipboardText(),
                       !t.isEmpty {
                        UIPasteboard.general.string = t
                    }
                    return true
                case .keyboardX:
                    if let t = cutXSelText(), !t.isEmpty {
                        UIPasteboard.general.string = t
                    }
                    return true
                default:
                    clearXSel()
                }
            } else if code == .keyboardA,
                      !isXSelSourceBlock(blockId) {
                selectAllXSel()
                return true
            }
        }
        // E2/F-12 撤销快捷键单轨：Cmd+Z / Cmd+Shift+Z
        // / Cmd+Y 在此拦截消费（pressesBegan 不再上
        // 抛 super），与菜单、三指手势同走 undo()/
        // redo() 漏斗；正文视图 undoManager 已钉
        // nil（EditorTextView），系统撤销轨不介入、
        // 不双撤。
        if key.modifierFlags.contains(.command) {
            if code == .keyboardZ {
                if key.modifierFlags.contains(.shift) {
                    redo()
                } else {
                    undo()
                }
                return true
            }
            if code == .keyboardY {
                redo()
                return true
            }
        }
        if slashBlockId != nil {
            switch code {
            case .keyboardUpArrow:
                slashMoveSel(-1)
                return true
            case .keyboardDownArrow:
                slashMoveSel(1)
                return true
            case .keyboardReturnOrEnter, .keypadEnter:
                slashApplySelected()
                return true
            case .keyboardHome:
                slashSelEdge(last: false)
                return true
            case .keyboardEnd:
                slashSelEdge(last: true)
                return true
            default:
                break
            }
        }
        // F-09 一期：xsel 在位时的编辑键接管（Web
        // keydown xsel 支同序）——删除/回车/覆打/
        // Esc/无修饰方向收拢；组字中不消费（组字开
        // 始已收拢、marked 在位本面整体让路）。Shift
        // +方向 = 二期端点扩展（桥接层 xselExtend，
        // Web 同支）：接管成立即消费；未命中（焦点
        // 视图不可测）按 Web 未命中口径收拢到焦点
        // 端后放行原生块内扩展。其余功能键收拢后
        // 放行（Web else 支）。
        if xsel != nil, tv.markedTextRange == nil {
            let xmods = key.modifierFlags.intersection(
                [.shift, .alternate, .control, .command])
            switch code {
            case .keyboardDeleteOrBackspace,
                 .keyboardDeleteForward:
                if xmods.isEmpty {
                    resetArrowGoal()
                    replaceXSel(text: "", enter: false)
                    return true
                }
            case .keyboardReturnOrEnter, .keypadEnter:
                if xmods.isEmpty || xmods == [.shift] {
                    resetArrowGoal()
                    replaceXSel(text: "", enter: true)
                    return true
                }
            case .keyboardEscape:
                collapseXSel()
                return true
            case .keyboardLeftArrow, .keyboardUpArrow:
                if xmods.isEmpty {
                    collapseXSel(toOrderedStart: true)
                    return true
                }
                if xmods == [.shift] {
                    resetArrowGoal()
                    if xselExtend(
                        dir: code == .keyboardLeftArrow
                            ? .left : .up) {
                        return true
                    }
                    collapseXSel()
                    return false
                }
            case .keyboardRightArrow, .keyboardDownArrow:
                if xmods.isEmpty {
                    collapseXSel(toOrderedStart: false)
                    return true
                }
                if xmods == [.shift] {
                    resetArrowGoal()
                    if xselExtend(
                        dir: code == .keyboardRightArrow
                            ? .right : .down) {
                        return true
                    }
                    collapseXSel()
                    return false
                }
            default:
                break
            }
            let chars = key.characters
            if xmods.isEmpty || xmods == [.shift],
               chars.count == 1,
               chars.unicodeScalars.allSatisfy({
                   !CharacterSet.controlCharacters
                       .contains($0)
               }) {
                // 覆打：无命令/控制修饰的单字符键
                // （Web xk.length === 1 支）；控制字
                // 符（Tab 等）不入、落下方收拢放行。
                resetArrowGoal()
                replaceXSel(text: chars, enter: false)
                return true
            }
            collapseXSel()
            return false
        }
        // F-09 二期：无 xsel 时 Shift+方向的跨块步
        // 进接管（Web keydown 的 else-if 支同位）——
        // 端点源 = 本视图原生选区两端（活动端推定
        // 见 EditorTextView.noteXSelSelection）；
        // 桥接层判块内步进/非边缘行内移动不接管
        // （返回 false）→ 落下方 mods 守卫放行原生
        // 块内扩展。组字中不接管（Web 组字守卫同
        // 位）；Cmd/Ctrl/Alt 组合不入（上方命令面
        // 已各行其道）。
        if tv.markedTextRange == nil,
           key.modifierFlags.contains(.shift),
           key.modifierFlags.intersection(
               [.alternate, .control, .command]).isEmpty {
            let sr = tv.selectedRange
            let nat = (blockId: blockId, loc: sr.location,
                       len: sr.length,
                       focusAtEnd: tv.xselFocusAtEnd)
            switch code {
            case .keyboardLeftArrow:
                if xselExtend(dir: .left, native: nat) {
                    resetArrowGoal()
                    return true
                }
            case .keyboardRightArrow:
                if xselExtend(dir: .right, native: nat) {
                    resetArrowGoal()
                    return true
                }
            case .keyboardUpArrow:
                if xselExtend(dir: .up, native: nat) {
                    resetArrowGoal()
                    return true
                }
            case .keyboardDownArrow:
                if xselExtend(dir: .down, native: nat) {
                    resetArrowGoal()
                    return true
                }
            default:
                break
            }
        }
        // B-05 块末前向删除并块（硬件键盘 Delete，
        // 与段首退格对称）：无修饰、非组字、折叠光
        // 标落块末才接管；不在块末放行原生删下一
        // 字。斜杠面板在位不接管（其按键支已先行
        // 处理导航键，Delete 落到此处须让路）。
        if code == .keyboardDeleteForward,
           slashBlockId == nil,
           key.modifierFlags.intersection(
               [.shift, .alternate, .control, .command])
               .isEmpty,
           tv.markedTextRange == nil,
           tv.selectedRange.length == 0,
           tv.selectedRange.location
               == (tv.text as NSString).length {
            return mergeForwardFromKey(blockId: blockId)
        }
        let dir: String
        switch code {
        case .keyboardUpArrow: dir = "↑"
        case .keyboardDownArrow: dir = "↓"
        case .keyboardLeftArrow: dir = "←"
        case .keyboardRightArrow: dir = "→"
        default:
            resetArrowGoal()
            return false
        }
        if dir == "←" || dir == "→" { resetArrowGoal() }
        let mods = key.modifierFlags.intersection(
            [.shift, .alternate, .control, .command])
        guard mods.isEmpty else { return false }
        guard tv.markedTextRange == nil else { return false }
        guard tv.selectedRange.length == 0 else {
            return false
        }
        return crossBlockArrow(tv: tv, blockId: blockId,
                               dir: dir)
    }

    /// 跨块方向键（Web crossBlockArrow 逐支移植）：
    /// ←/→ 仅在块首/块尾跳相邻单元（首/尾）；↑↓ 按
    /// 视觉行量测——块内未跳跃过放行原生默认，跳跃
    /// 过或跨块按目标列窗口 X hit-test 相邻行、超
    /// 宽钳行尾。消费返回 true。
    func crossBlockArrow(tv: EditorTextView,
                         blockId: String, dir: String)
        -> Bool {
        let units = textUnits()
        guard let idx = units.firstIndex(where: {
            $0.block.id == blockId
        }) else { return false }
        let len = (tv.text as NSString).length
        let caret = tv.selectedRange.location
        switch dir {
        case "←":
            guard caret == 0, idx > 0 else { return false }
            return navFocus(units[idx - 1], offset: nil,
                            from: blockId, dir: dir)
        case "→":
            guard caret == len, idx < units.count - 1
            else { return false }
            return navFocus(units[idx + 1], offset: 0,
                            from: blockId, dir: dir)
        case "↑", "↓":
            let up = dir == "↑"
            let lines = lineBoxes(tv)
            guard let caretPos = tv.position(
                from: tv.beginningOfDocument, offset: caret)
            else { return false }
            let caretWin = tv.convert(
                tv.caretRect(for: caretPos), to: nil)
            if arrowGoalX == nil {
                arrowGoalX = caretWin.minX
            }
            let goalX = arrowGoalX ?? caretWin.minX
            // 当前视觉行（caretRect.minY 落行区间）。
            var li = lines.count - 1
            for (i, l) in lines.enumerated()
            where caretWin.minY >= l.rect.minY - 1
                && caretWin.minY < l.rect.maxY + 1 {
                li = i
                break
            }
            if lines.isEmpty { li = 0 }
            let inBlock = up ? li > 0 : li < lines.count - 1
            if inBlock {
                // 块内：未跳跃过放行原生默认移动。
                guard arrowManual else { return false }
                let target = lines[up ? li - 1 : li + 1]
                tv.selectedRange = NSRange(
                    location: hitOffset(tv: tv, line: target,
                                        xWindow: goalX),
                    length: 0)
                return true
            }
            // 跨块：相邻单元的目标行（↑ 取末行、↓ 取
            // 首行）按目标列 hit-test；无行量测（空
            // 块）退化 ↑ 末尾/↓ 首（Web setCaretEdge
            // 兜底的原生对应）。
            let nIdx = up ? idx - 1 : idx + 1
            guard nIdx >= 0, nIdx < units.count else {
                return false
            }
            let unit = units[nIdx]
            guard let tv2 = tvForBlock(unit.block.id) else {
                // 目标视图未注册（理论不可达：整页同
                // 帧渲染）：退 focusBlockId 块首落焦。
                // 落点旗同置块首（audit_full_20261129
                // A-4）：旧形态只写 focusBlockId，
                // focusCaretEnd 吃模型级残留值，落点
                // 随上次操作漂移、与本注不符。
                focusBlockId = unit.block.id
                focusCaretEnd = false
                DiagLog.shared.log(
                    .info,
                    "EDIT caret cross-block \(dir) from \(blockId)")
                return true
            }
            let lines2 = lineBoxes(tv2)
            var offset: Int
            if lines2.isEmpty {
                offset = up
                    ? (tv2.text as NSString).length : 0
            } else {
                let target = up ? lines2[lines2.count - 1]
                    : lines2[0]
                offset = hitOffset(tv: tv2, line: target,
                                   xWindow: goalX)
            }
            arrowManual = true
            return navFocus(unit, offset: offset,
                            tv: tv2, from: blockId, dir: dir)
        default:
            return false
        }
    }

    /// 跨块落焦兑现：目标视图同步成第一响应者 + 定
    /// 选区（offset nil = 文本末尾），记 Diag（Web
    /// dispatch caretMove 同式）。
    private func navFocus(_ unit: NavUnit, offset: Int?,
                          tv known: EditorTextView? = nil,
                          from: String, dir: String) -> Bool {
        guard let tv2 = known ?? tvForBlock(unit.block.id)
        else {
            // 未注册兜底（A-4）：落点旗按本函数口径
            // 显式置（offset nil = 文末、非 nil = 块
            // 首近似）——旧形态不写 focusCaretEnd，
            // 落点吃模型级残留旗随上次操作漂移。
            focusBlockId = unit.block.id
            focusCaretEnd = offset == nil
            DiagLog.shared.log(
                .info,
                "EDIT caret cross-block \(dir) from \(from)")
            return true
        }
        let len = (tv2.text as NSString).length
        let off = min(max(offset ?? len, 0), len)
        tv2.becomeFirstResponder()
        tv2.selectedRange = NSRange(location: off, length: 0)
        if dir == "↑" || dir == "↓" { arrowManual = true }
        DiagLog.shared.log(
            .info,
            "EDIT caret cross-block \(dir) from \(from)")
        return true
    }

    /// 视觉行盒（TextKit 2 行片段量测，坐标统一到
    /// 窗口系与 caretRect 同口径）：片段帧 + 行
    /// typographicBounds + 容器内距。可见性内部
    /// 级（跨文件共用，见 tvForBlock 注）。
    struct LineBox {
        var range: NSRange
        var rect: CGRect
    }

    func lineBoxes(_ tv: EditorTextView)
        -> [LineBox] {
        guard let lm = tv.textLayoutManager else { return [] }
        lm.ensureLayout(for: lm.documentRange)
        var out: [LineBox] = []
        let docStart = lm.documentRange.location
        lm.enumerateTextLayoutFragments(
            from: docStart, options: [.ensuresLayout]
        ) { frag in
            let fragStart = lm.offset(
                from: docStart, to: frag.rangeInElement.location)
            for line in frag.textLineFragments {
                var r = line.typographicBounds
                r.origin.x += frag.layoutFragmentFrame.origin.x
                    + tv.textContainerInset.left
                r.origin.y += frag.layoutFragmentFrame.origin.y
                    + tv.textContainerInset.top
                let win = tv.convert(r, to: nil)
                out.append(LineBox(
                    range: NSRange(
                        location: fragStart
                            + line.characterRange.location,
                        length: line.characterRange.length),
                    rect: win))
            }
            return true
        }
        return out
    }

    /// 行内目标列 hit-test（Web caretRangeFromPoint
    /// 的原生等价）：逐偏移取 caretRect 窗口 X、取
    /// 最近者；X 超行尾钳到行末偏移。
    func hitOffset(tv: EditorTextView, line: LineBox,
                   xWindow: CGFloat) -> Int {
        let len = (tv.text as NSString).length
        let start = line.range.location
        let end = min(line.range.location
            + line.range.length, len)
        guard end > start else { return start }
        var best = start
        var bestD = CGFloat.greatestFiniteMagnitude
        for off in start...end {
            guard let pos = tv.position(
                from: tv.beginningOfDocument, offset: off)
            else { continue }
            let x = tv.convert(tv.caretRect(for: pos),
                               to: nil).minX
            let d = abs(x - xWindow)
            if d < bestD {
                bestD = d
                best = off
            }
        }
        return best
    }

    /// 文本变化时跟随（Web 桥 processInput 口径）：光标
    /// 前最后一个「/」起、无空白至光标为 token（块内任意
    /// 位置可触发，含列表项）；URL 形 token 抑制；查询
    /// ≤30 字。token 区间与选区以字符偏移记下，执行时
    /// 按偏移剥离/包裹（审计 C S-1/S-3）。
    func updateSlash(for block: BlockState,
                     selUTF16: NSRange,
                     caretX: CGFloat? = nil,
                     caretLineTop: CGFloat? = nil,
                     caretLineBottom: CGFloat? = nil) {
        // 触发面守卫集（M-01，Web 口径对齐）：Web
        // 于 heading/quote 内不弹（原版 use-slash +
        // blockquote 守卫，audit2 §3.2）；此前仅排
        // codeBlock/callout，heading/quote 仍可弹。
        // 对齐后可弹集 = paragraph / todo / list-item。
        let eligible = (block.isText
            || block.type == "list-item")
            && block.type != "codeBlock"
            && block.type != "callout"
            && block.type != "heading"
            && block.type != "quote"
        guard eligible else {
            if slashBlockId == block.id { slashBlockId = nil }
            return
        }
        let ns = block.text as NSString
        let start16 = min(selUTF16.location, ns.length)
        let end16 = min(selUTF16.location
            + selUTF16.length, ns.length)
        let selStart = ns.substring(to: start16).count
        let caret = ns.substring(to: end16).count
        let selLen = caret - selStart
        let chars = Array(block.text)
        var tokenStart: Int? = nil
        var i = caret
        while i > 0 {
            let c = chars[i - 1]
            if c == " " || c == "\n" || c == "\t" || c == "　" {
                break
            }
            if c == "/" { tokenStart = i - 1; break }
            i -= 1
        }
        func close() {
            if slashBlockId == block.id {
                slashBlockId = nil
            }
        }
        guard let ts = tokenStart else { close(); return }
        // URL 抑制（B-04/m-03 根治，Web editor.js
        // processInput 逐字移植）：含本斜杠的非空白
        // token（自斜杠向前至空白为止、含斜杠本身）
        // 剥前导括号引号后，大小写不敏感地以
        // http://、https:// 或 www. 开头者抑制——该
        // 斜杠是手打 URL 的一部分、非命令触发。旧
        // 口径（前字为 : 或 / 抑制 + 所在词词首判、
        // 大小写敏感、无剥除）在 HTTP://、(www. 等
        // 形态与 Web 分叉，已废。
        var tokStart = ts
        while tokStart > 0
            && !chars[tokStart - 1].isWhitespace {
            tokStart -= 1
        }
        var tok = String(chars[tokStart...ts])
        let leadChars: Set<Character> = [
            "(", "[", "{", "<", "\"", "'", "‘",
        ]
        while let f = tok.first, leadChars.contains(f) {
            tok.removeFirst()
        }
        let tokLow = tok.lowercased()
        if tokLow.hasPrefix("http://")
            || tokLow.hasPrefix("https://")
            || tokLow.hasPrefix("www.") {
            close()
            return
        }
        let query = String(chars[(ts + 1)..<caret])
        guard query.count <= 30 else { close(); return }
        if let caretX { slashAnchorX = caretX }
        if let caretLineTop, let caretLineBottom {
            // 纵向行锚与触发块绑定（B-03）：面板只
            // 对绑定块用行锚，异块/缺失走块底回退。
            slashAnchorTopY = caretLineTop
            slashAnchorBottomY = caretLineBottom
            slashAnchorBlockId = block.id
        }
        if slashBlockId != block.id || slashQuery != query {
            // 新开面板/查询变更：选中归零（首行）。
            slashSel = 0
        }
        if slashBlockId != block.id {
            // 面板新开打点（结果侧量测）：锚点 X 在位
            // 与否据此判读 F18 链路。
            DiagLog.shared.log(.info,
                "SLASH open id=\(block.id) "
                + "anchorX=\(Int(slashAnchorX))")
        }
        slashBlockId = block.id
        slashQuery = query
        slashTokenStart = ts
        slashTokenLen = caret - ts
        slashSelStart = selStart
        slashSelLen = selLen
    }

    // token 区间与触发选区（字符偏移，与 runs 同口径）。
    private var slashTokenStart = 0
    private var slashTokenLen = 0
    private var slashSelStart = 0
    private var slashSelLen = 0
    private var linkSelStart = 0
    private var linkSelLen = 0
    private var linkTokenStart = 0
    // F-13 延迟剥离：打开表单时 token 未剥，本
    // 字段记其长，提交（applyLink）时据此剥除。
    private var linkTokenLen = 0
    /// 音乐输入胶囊的聚焦请求（斜杠 musicCard 落点）。
    @Published var focusMusicId: String?

    /// runs 按字符区间删除（token 剥离），同步 text。
    private func removeRunRange(_ b: BlockState, start: Int,
                                len: Int) {
        guard len > 0 else { return }
        var out: [[String: Any]] = []
        var pos = 0
        for r in b.runs {
            let t = r["text"] as? String ?? ""
            let rl = t.count
            let rEnd = pos + rl
            if rEnd <= start || pos >= start + len {
                out.append(r)
            } else {
                let cutL = max(0, start - pos)
                let cutR = min(rl, start + len - pos)
                let kept = String(t.prefix(cutL))
                    + String(t.dropFirst(cutR))
                if !kept.isEmpty {
                    var nr = r
                    nr["text"] = kept
                    out.append(nr)
                }
            }
            pos = rEnd
        }
        b.runs = out
        var cs = Array(b.text)
        let lo = max(0, min(start, cs.count))
        let hi = max(lo, min(start + len, cs.count))
        cs.removeSubrange(lo..<hi)
        b.text = String(cs)
        b.nodeVersion += 1
    }

    /// runs 区间打标记（必要时在边界切分 run）。
    private func markRunRange(_ b: BlockState, start: Int,
                              len: Int, key: String,
                              value: Any = true) {
        guard len > 0 else { return }
        var out: [[String: Any]] = []
        var pos = 0
        for r in b.runs {
            let t = r["text"] as? String ?? ""
            let rl = t.count
            let segS = max(pos, start)
            let segE = min(pos + rl, start + len)
            if segS >= segE {
                out.append(r)
                pos += rl
                continue
            }
            let l = segS - pos
            let rr = segE - pos
            if l > 0 {
                var a = r
                a["text"] = String(t.prefix(l))
                out.append(a)
            }
            var mid = r
            mid["text"] = String(t.dropFirst(l)
                .prefix(rr - l))
            mid[key] = value
            out.append(mid)
            if rr < rl {
                var c = r
                c["text"] = String(t.dropFirst(rr))
                out.append(c)
            }
            pos += rl
        }
        b.runs = out
        b.nodeVersion += 1
    }

    /// runs 指定字符偏移插入一个 run，同步 text。
    private func insertRun(_ b: BlockState, at: Int,
                           run: [String: Any]) {
        let insText = run["text"] as? String ?? ""
        var out: [[String: Any]] = []
        var pos = 0
        var done = false
        for r in b.runs {
            let t = r["text"] as? String ?? ""
            let rl = t.count
            if !done && at >= pos && at <= pos + rl {
                let l = at - pos
                if l > 0 {
                    var a = r
                    a["text"] = String(t.prefix(l))
                    out.append(a)
                }
                out.append(run)
                if l < rl {
                    var c = r
                    c["text"] = String(t.dropFirst(l))
                    out.append(c)
                }
                done = true
            } else {
                out.append(r)
            }
            pos += rl
        }
        if !done { out.append(run) }
        b.runs = out
        var cs = Array(b.text)
        cs.insert(contentsOf: Array(insText),
                  at: max(0, min(at, cs.count)))
        b.text = String(cs)
        b.nodeVersion += 1
    }

    /// token 剥离后的选区修正（Web applyInline 偏移
    /// 口径）。参数化（F-13）：即时剥离（applyInline-
    /// Slash 传 slash* 快照）与提交延迟剥离（apply-
    /// Link 传 link* 快照）共用同一换算，两路落点同。
    private func adjustedSel(_ s0: Int, _ l0: Int,
                             tokenStart ts: Int,
                             tokenLen tl: Int) -> (Int, Int) {
        var s = s0
        var l = l0
        let te = ts + tl
        if s >= te {
            s -= tl
        } else if s + l > ts {
            let overlap = min(s + l, te) - max(s, ts)
            l = max(0, l - overlap)
            if s > ts { s = ts }
        }
        return (s, l)
    }

    /// 选区首尾空白外置（Web 口径）：全空白选区不收缩。
    private func trimmedSel(_ b: BlockState, _ s: Int,
                            _ l: Int) -> (Int, Int) {
        let cs = Array(b.text)
        guard l > 0, s >= 0, s + l <= cs.count
        else { return (s, l) }
        var lead = 0
        while lead < l && cs[s + lead].isWhitespace {
            lead += 1
        }
        var trail = 0
        while trail < l - lead
            && cs[s + l - 1 - trail].isWhitespace {
            trail += 1
        }
        if lead + trail >= l { return (s, l) }
        return (s + lead, l - lead - trail)
    }

    private func trailingParagraph(after b: BlockState)
        -> BlockState {
        let p = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "paragraph",
            "children": [["text": ""]],
        ])
        if let i = blocks.firstIndex(where: { $0 === b }) {
            blocks.insert(p, at: i + 1)
        } else {
            blocks.append(p)
        }
        return p
    }

    /// runs 按行切分（行内标记随行保留）：以 run
    /// 文本内的 \n 为界、标记键随片段复制；行集
    /// 尾随空行按 Rust lines() 口径摘一（全文以
    /// \n 结尾时末行空段不计）。
    private func runsSplitByLine(_ runs: [[String: Any]])
        -> [[[String: Any]]] {
        var lines: [[[String: Any]]] = [[]]
        var fullText = ""
        for r in runs {
            let t = r["text"] as? String ?? ""
            fullText += t
            if t.isEmpty { continue }
            let parts = t.components(separatedBy: "\n")
            for (k, p) in parts.enumerated() {
                if k > 0 { lines.append([]) }
                if !p.isEmpty {
                    var nr = r
                    nr["text"] = p
                    lines[lines.count - 1].append(nr)
                }
            }
        }
        if fullText.hasSuffix("\n"), lines.count > 1,
           lines[lines.count - 1].isEmpty {
            lines.removeLast()
        }
        return lines
    }

    /// MD 源段落的纯内容行（Web strip_md_prefixes
    /// 的真块型等价，M-05）：经 md_parse_json 同
    /// 一解析器（与 Web strip 所用 classify 同源
    /// core）取载荷——Code 取 code 逐行、List 取
    /// 各项 segs、Callout/Quote 取各段 segs、
    /// Heading 取标题 segs；行内标记经 MdRender
    /// .runs 保真为真 runs（F-07 口径：原生保
    /// runs 优于 Web 的源段落形态）。Rich/Table/
    /// Divider 三类 Web strip 为恒等、非 MD 段落
    /// 同——一律返回 nil 走 runs 原路（恒等价）；
    /// 解析形态与分类不符、子块无 segs 时亦回
    /// nil 兜底（保内容优先于剥前缀）。解析直调
    /// FFI 不走 mdKind/mdBlocks 缓存对：该缓存在
    /// 文本变更时只清 blocks 不复位 done 标记，
    /// 转换路径若经它取树可能读到陈旧空树致剥
    /// 前缀静默失效（隐患定性见 E3 报告，归预览
    /// 领地另行处置）。
    private func stripMdLineRuns(_ b: BlockState)
        -> [[[String: Any]]]? {
        guard b.type == "paragraph" else { return nil }
        let kind = mdKind(for: b)
        guard ["Code", "List", "Callout", "Quote",
               "Heading"].contains(kind) else {
            return nil
        }
        let json = mdParseJson(text: b.text)
        let parsed = (try? JSONSerialization.jsonObject(
            with: Data(json.utf8))) as? [Any] ?? []
        guard let first = parsed.first,
              let d = first as? [String: Any],
              let k = d.keys.first, k == kind,
              let v = d[k] as? [String: Any]
        else { return nil }
        func plainLines(_ s: String) -> [[[String: Any]]] {
            var ls = s.components(separatedBy: "\n")
                .map { $0.isEmpty
                    ? [[String: Any]]()
                    : [["text": $0]] }
            if s.hasSuffix("\n"), ls.count > 1 {
                ls.removeLast()
            }
            return ls
        }
        switch kind {
        case "Code":
            return plainLines(v["code"] as? String ?? "")
        case "List":
            return (v["items"] as? [Any] ?? []).map {
                MdRender.runs(
                    ($0 as? [String: Any])?["segs"]
                        as? [Any] ?? [])
            }
        case "Callout", "Quote":
            var out: [[[String: Any]]] = []
            for sub in v["blocks"] as? [Any] ?? [] {
                guard let sd = sub as? [String: Any],
                      let sk = sd.keys.first,
                      let sv = sd[sk] as? [String: Any],
                      let segs = sv["segs"] as? [Any]
                else { return nil }
                out.append(MdRender.runs(segs))
            }
            return out
        case "Heading":
            return [MdRender.runs(
                v["segs"] as? [Any] ?? [])]
        default:
            return nil
        }
    }

    /// 转列表的行集（F-06/M-05）：MD 源段落先剥
    /// 前缀取纯内容行，其余按 runs 内换行逐行切分。
    private func listLineRuns(_ b: BlockState)
        -> [[[String: Any]]] {
        if let stripped = stripMdLineRuns(b) {
            return stripped
        }
        return runsSplitByLine(b.runs)
    }

    /// 行 runs 以 \n 连接成单块 runs（转提示取纯
    /// 内容后重组正文用）。
    private func joinedLineRuns(
        _ lines: [[[String: Any]]]) -> [[String: Any]] {
        var out: [[String: Any]] = []
        for (i, lr) in lines.enumerated() {
            if i > 0 { out.append(["text": "\n"]) }
            out += lr
        }
        return out
    }

    /// 列表项升格：把列表项提出为独立段落（原列表按
    /// 前/后项拆成两段，尾段有序编号续接），返回升格
    /// 后的段落状态，供块型命令按顶层口径继续转换。
    private func promoteListItem(list: BlockState,
                                 item: BlockState)
        -> BlockState {
        guard let li = blocks.firstIndex(
                where: { $0 === list }),
              let ii = list.itemStates.firstIndex(
                where: { $0 === item })
        else { return item }
        let before = Array(list.itemStates[..<ii])
        let after = Array(list.itemStates[(ii + 1)...])
        let promoted = BlockState(node: [
            "id": item.id,
            "type": "paragraph",
            "children": BlockState.childrenFrom(
                runs: item.runs),
        ])
        promoted.runs = item.runs
        promoted.text = item.text
        blocks.remove(at: li)
        var insertAt = li
        if !before.isEmpty {
            list.itemStates = before
            list.nodeVersion += 1
            blocks.insert(list, at: insertAt)
            insertAt += 1
        }
        blocks.insert(promoted, at: insertAt)
        insertAt += 1
        if !after.isEmpty {
            var n = list.node
            n["id"] = "b-" + UUID().uuidString
                .prefix(8).lowercased()
            n["children"] = [[String: Any]]()
            if list.type == "numbered-list" {
                var attrs = n["attrs"] as? [String: Any]
                    ?? [:]
                // 起始号走 listStart 单点（A-5）：未
                // 钳值不再写回落盘。
                attrs["start"] = listStart(of: list)
                    + before.count + 1
                n["attrs"] = attrs
            }
            let tail = BlockState(node: n)
            tail.itemStates = after
            blocks.insert(tail, at: insertAt)
        }
        return promoted
    }

    /// 行内斜杠命令（Web applyInline 口径）：剥 token 后
    /// 按修正选区包裹；无选区插入占位「文字」并打标，
    /// 光标落其后。link 转链接表单（提交时按选区挂链
    /// 或插入字面链接）。
    private func applyInlineSlash(_ act: String,
                                  on b: BlockState) {
        if act == "link" {
            // F-13 延迟剥离（根治取消丢字）：打开表
            // 单只记账——token 不剥、选区记剥前原坐
            // 标；提交（applyLink）时才剥除并以同一
            // 换算映射选区。取消/Esc 只清会话字段，
            // 原文一字不动（Web openSlashLink 保留
            // 会话、submit 才剥 token 同口径）。
            linkSelStart = slashSelStart
            linkSelLen = slashSelLen
            linkTokenStart = slashTokenStart
            linkTokenLen = slashTokenLen
            linkFormBlockId = b.id
            return
        }
        removeRunRange(b, start: slashTokenStart,
                       len: slashTokenLen)
        var (s, l) = adjustedSel(slashSelStart,
                                 slashSelLen,
                                 tokenStart: slashTokenStart,
                                 tokenLen: slashTokenLen)
        (s, l) = trimmedSel(b, s, l)
        if l > 0 {
            if act == "highlight" {
                insertRun(b, at: s + l, run: ["text": "=="])
                insertRun(b, at: s, run: ["text": "=="])
                pendingCaretOffset = s + l + 2
            } else if act == "mathInline" {
                // 行内公式（原生增强，原版无）：与高亮
                // 同族——$ 是字面文本（编辑态保留字面、
                // 预览经 core has_math_syntax/split_math
                // 切分），不入 runs 标记模型。
                insertRun(b, at: s + l, run: ["text": "$"])
                insertRun(b, at: s, run: ["text": "$"])
                pendingCaretOffset = s + l + 1
            } else {
                markRunRange(b, start: s, len: l, key: act)
                pendingCaretOffset = s + l
            }
        } else {
            let at = slashTokenStart
            if act == "highlight" {
                // 占位文走语言包键（fix_factory_seed_
                // i18n_2，同种子文口径）：写入时按当前
                // 语言解析、落盘仍为纯文本，存量已落盘
                // 字面量是用户内容、不迁移不改写。
                let ph = "==\(Lang.t("editor.inline_seed"))=="
                insertRun(b, at: at, run: ["text": ph])
                pendingCaretOffset = at + ph.count
            } else if act == "mathInline" {
                // 无选区占位不用「文字」：core 内容启
                // 发式（mathml looks_like_math_expr-
                // ession）只认数学形态内容，CJK 占位
                // 过不了门控——段落不入 MD 预览、插
                // 入如无操作（与高亮 ==文字== 占位即
                // 渲染分叉）。单个 ASCII 字母恒过门
                // 控，$x$ 插入即渲染、光标落其后（与
                // 高亮占位同落点口径）。
                // 改判注（2026-11-30）：门控已按用户
                // 裁定放宽（纯字母词形也认定，见
                // feat_math_gate_loosen），CJK 占位现
                // 亦过门控；占位仍用 $x$——插入即渲染
                // 的确定性口径不依赖放宽面。
                insertRun(b, at: at, run: ["text": "$x$"])
                pendingCaretOffset = at + 3
            } else {
                let ph = Lang.t("editor.inline_seed")
                insertRun(b, at: at,
                          run: ["text": ph, act: true])
                pendingCaretOffset = at + ph.count
            }
        }
        focusBlockId = b.id
        focusCaretEnd = false
    }

    /// 斜杠命令执行（Web 分流口径）：行内命令就地标记；
    /// 图片/画廊落占位块 + 尾随空段；其余转块型。触发
    /// 块可在顶层或列表项内（块型命令先升格）。
    func applySlash(_ act: String) {
        guard let bid = slashBlockId else { return }
        var found: BlockState?
        var parentList: BlockState?
        if let b = blocks.first(where: { $0.id == bid }) {
            found = b
        } else {
            for l in blocks where l.isList {
                if let it = l.itemStates.first(
                    where: { $0.id == bid }) {
                    found = it
                    parentList = l
                    break
                }
            }
        }
        guard let target = found
        else {
            DiagLog.shared.log(.warn,
                "EDIT slash target missing "
                + "\(slashBlockId ?? "?")")
            slashBlockId = nil
            return
        }
        // link 例外：表单在斜杠面板内原地替换列表，
        // 会话保留到表单收口；最近使用也改到提交成功
        // 时记录（Web 口径）。F-13：开表单不压历史、
        // 不落盘——历史在提交时由 applyLink 压栈，
        // 取消路径零副作用（原文不丢字、无幽灵撤销
        // 步）。
        if act != "link" {
            slashBlockId = nil
            SlashCmds.recordRecent(act)
            pushHistory()
        }
        let inlineActs: Set<String> = [
            "bold", "italic", "code", "strikethrough",
            "highlight", "link", "mathInline",
        ]
        if inlineActs.contains(act) {
            applyInlineSlash(act, on: target)
            if act != "link" { scheduleSave() }
            DiagLog.shared.log(.info,
                "EDIT slash \(act) \(target.id)")
            return
        }
        removeRunRange(target, start: slashTokenStart,
                       len: slashTokenLen)
        // 列表项 × 列表命令 = 整表换型（F-04，Web
        // op_convert Item 臂）：只改父表 type 并清
        // start，项集/序/runs 全保留，不升格拆表；
        // 落点回触发项 token 起点（Web D-11 同位）。
        if let list = parentList,
           act == "bulletList" || act == "numberList" {
            var n = list.node
            n["type"] = act == "bulletList"
                ? "bulleted-list" : "numbered-list"
            if var attrs = n["attrs"] as? [String: Any] {
                attrs.removeValue(forKey: "start")
                n["attrs"] = attrs.isEmpty ? nil : attrs
            }
            list.node = n
            list.nodeVersion += 1
            focusBlockId = target.id
            focusCaretEnd = false
            pendingCaretOffset = min(slashTokenStart,
                                     target.text.count)
            scheduleSave()
            DiagLog.shared.log(.info,
                "EDIT slash \(act) \(target.id)")
            return
        }
        var b = target
        if let list = parentList {
            b = promoteListItem(list: list, item: target)
        }
        func convert(_ type: String,
                     level: Int? = nil) {
            // children 以当前 runs 重组（token 已剥
            // 离），类型字段走转换单点（清旧设新，
            // E3）；calloutType 不在此写——重转保
            // 留变体、新转入缺省 note（M-04）。
            var n = b.node
            n["children"] = BlockState.childrenFrom(
                runs: b.runs)
            b.node = n
            convertNodeType(b, type: type,
                            level: level ?? 2)
            b.text = b.runs.compactMap {
                $0["text"] as? String
            }.joined()
            b.nodeVersion += 1
        }
        switch act {
        case "heading1": convert("heading", level: 1)
        case "heading2": convert("heading", level: 2)
        case "heading3": convert("heading", level: 3)
        case "paragraph": convert("paragraph")
        case "quote": convert("quote")
        case "todo":
            convert("todo")
            // 尾随空段（M-03）：顶层路径补（Web
            // op_convert Top 臂口径）；列表项升格
            // 路 Web Item 臂不补、同口径不补。
            if parentList == nil {
                ensureTrailingEmptyPara(after: b)
            }
        case "codeBlock": convert("codeBlock")
        case "mathBlock":
            // 公式块（原生增强，原版无）：$$ 围栏包
            // 裹既有正文后走段落转换落盘（MD 公式无
            // 独立块型，段落即其落盘形态）；失焦预览
            // 经 core 切分，独占段成块级公式（md.rs
            // 独占段 Math 分支）。B-01 根治：旧整体
            // 替换 runs 静默弃正文，与其余 23 项转换
            // 保内容通例分叉；改以围栏两行夹住原
            // runs（行内标记随行保留），正文为空时
            // 产出与旧围栏三行逐字同。光标落中行行
            // 首（偏移 3），尾段统一落点不覆盖（已
            // 入下方排除名单）。
            if b.text.isEmpty {
                b.runs = [["text": "$$\n\n$$"]]
            } else {
                b.runs = [["text": "$$\n"]] + b.runs
                    + [["text": "\n$$"]]
            }
            convert("paragraph")
            focusBlockId = b.id
            focusCaretEnd = false
            pendingCaretOffset = 3
        case "callout":
            // M-05：顶层 MD 源段落先剥前缀取纯内
            // 容再转（Web strip 后入 Callout 臂）；
            // 列表项升格路 Web Item 臂不剥、同口
            // 径不剥。转代码块例外不剥——真块型
            // 口径下正文原样入 codeBlock（F-07 定
            // 案：保 runs），与 Web 围栏臂保留原文
            // 同果（D-13）。
            if parentList == nil,
               let lines = stripMdLineRuns(b) {
                b.runs = joinedLineRuns(lines)
            }
            convert("callout")
            // 尾随空段：顶层路径补（Web op_convert
            // 顶层臂 callout 与 todo 同臂，斜杠审计
            // S7）；列表项升格路 Web Item 臂不补、
            // 同口径不补。
            if parentList == nil {
                ensureTrailingEmptyPara(after: b)
            }
        case "divider":
            b.node = ["id": b.id, "type": "divider"]
            b.nodeVersion += 1
            let p = trailingParagraph(after: b)
            focusBlockId = p.id
            focusCaretEnd = false
        case "bulletList", "numberList":
            // 逐行拆项（F-06）：多行文本按行成项
            // （MD 源段落先剥前缀，M-05；行集口径
            // 见 listLineRuns）。本 case 只达顶层源
            // （列表项 × 列表命令已在上方整表换型
            // 早路返回）。
            let lineRuns = listLineRuns(b)
            var items: [BlockState] = []
            for lr in lineRuns {
                let item = BlockState(node: [
                    "id": "b-" + UUID().uuidString
                        .prefix(8).lowercased(),
                    "type": "list-item",
                    "children": BlockState.childrenFrom(
                        runs: lr),
                ])
                item.runs = lr
                item.text = lr.compactMap {
                    $0["text"] as? String
                }.joined()
                items.append(item)
            }
            if items.isEmpty {
                let item = BlockState(node: [
                    "id": "b-" + UUID().uuidString
                        .prefix(8).lowercased(),
                    "type": "list-item",
                    "children": [[String: Any]](),
                ])
                items.append(item)
            }
            b.node = [
                "id": b.id,
                "type": act == "bulletList"
                    ? "bulleted-list" : "numbered-list",
                "children": [],
            ]
            b.itemStates = items
            b.nodeVersion += 1
            // 落点回 token 所在行/行内偏移（token 已
            // 剥离，按剥离后文本计行）；单行时与旧口
            // 径同值。
            let pre = String(b.text.prefix(
                min(slashTokenStart, b.text.count)))
            let caretLine = pre.filter { $0 == "\n" }.count
            let lineOff = pre.split(
                separator: "\n",
                omittingEmptySubsequences: false)
                .last?.count ?? 0
            let ci = items[min(caretLine, items.count - 1)]
            focusBlockId = ci.id
            focusCaretEnd = false
            pendingCaretOffset = min(lineOff, ci.text.count)
        case "image", "gallery":
            if act == "image" {
                b.node = ["id": b.id, "type": "image",
                          "attrs": [String: Any]()]
            } else {
                b.node = ["id": b.id, "type": "gallery",
                          "attrs": ["items":
                            [[String: Any]]()] as [String: Any]]
            }
            b.nodeVersion += 1
            // 尾随已有空段则直接落焦，不重复插（Web
            // next-empty 口径）。
            if let i = blocks.firstIndex(
                where: { $0 === b }),
               i + 1 < blocks.count,
               blocks[i + 1].type == "paragraph",
               blocks[i + 1].text.isEmpty {
                focusBlockId = blocks[i + 1].id
            } else {
                let p = trailingParagraph(after: b)
                focusBlockId = p.id
            }
            focusCaretEnd = false
        case "imgTextCard", "imageTextRow":
            // 占位文案落数据（原版口径），尾随空段承接
            // 焦点（原子卡本身无文本面可落）。文案走
            // 语言包键（fix_seed_placeholder_i18n，
            // 双端同改）：写入时按当前语言解析、落盘
            // 仍为纯文本（与标题回退 editor.untitled
            // 落盘同式），存量文档已落盘字面量是用户
            // 内容、不迁移不改写。
            let ph = act == "imgTextCard"
                ? Lang.t("media.imgtext_seed")
                : Lang.t("media.imgtext_row_seed")
            b.node = ["id": b.id, "type": act, "text": ph]
            b.text = ph
            b.nodeVersion += 1
            let p = trailingParagraph(after: b)
            focusBlockId = p.id
            focusCaretEnd = false
        case "musicCard":
            b.node = ["id": b.id, "type": "musicCard",
                      "status": "input", "url": ""]
            b.nodeVersion += 1
            _ = trailingParagraph(after: b)
            // 焦点落输入胶囊本身（Web 口径）。
            focusMusicId = b.id
        default:
            break
        }
        if act != "divider" && act != "image"
            && act != "gallery" && act != "musicCard"
            && act != "bulletList" && act != "numberList"
            && act != "imgTextCard" && act != "imageTextRow"
            && act != "mathBlock" {
            // 转块型后光标落 token 起点（Web pos 口径）。
            focusBlockId = b.id
            focusCaretEnd = false
            pendingCaretOffset = min(slashTokenStart,
                                     b.text.count)
        }
        scheduleSave()
        DiagLog.shared.log(.info,
            "EDIT slash \(act) \(b.id)")
    }

    /// 链接表单提交（Web applyLink 口径）：有选区按区
    /// 间挂链；无选区在 token 处插入字面 MD 链接（文本
    /// 取语言包键 editor.link_seed，URL 括号先转义）。
    @discardableResult
    func applyLink(url: String) -> Bool {
        guard let bid = linkFormBlockId else { return false }
        var found: BlockState?
        if let b = blocks.first(where: { $0.id == bid }) {
            found = b
        } else {
            for l in blocks where l.isList {
                if let it = l.itemStates.first(
                    where: { $0.id == bid }) {
                    found = it
                    break
                }
            }
        }
        guard let b = found
        else { linkFormBlockId = nil; return false }
        let trimmed = url.trimmingCharacters(
            in: .whitespaces)
        // 校验面（SL-16 随 B-04 批对齐）：Web
        // submit_slash_link 以 URL 解析 + 协议白
        // 名单（http:/https:）判；旧原生仅前缀判，
        // 「http://」空串、内含空白等不可解析形也
        // 放行（判定面更宽）。改解析口径：可解析、
        // scheme 为 http/https、host 非空才过。
        guard let parsed = URL(string: trimmed),
              let scheme = parsed.scheme?.lowercased(),
              scheme == "http" || scheme == "https",
              let host = parsed.host, !host.isEmpty
        else { return false }
        linkFormBlockId = nil
        slashBlockId = nil
        SlashCmds.recordRecent("link")
        pushHistory()
        // F-13 提交时剥 token：打开时只记账未剥，
        // 此刻剥除，再以打开同式换算（adjustedSel
        // + trimmedSel，序列与旧即时剥离逐字同）把
        // 快照选区映射到剥后坐标。无选区插入点
        // linkTokenStart 在剥后坐标系同位，不变。
        // 校验不过的提交在上方已 return，token 与
        // 正文俱在、不丢字。
        removeRunRange(b, start: linkTokenStart,
                       len: linkTokenLen)
        var (ls, ll) = adjustedSel(linkSelStart,
                                   linkSelLen,
                                   tokenStart: linkTokenStart,
                                   tokenLen: linkTokenLen)
        (ls, ll) = trimmedSel(b, ls, ll)
        linkSelStart = ls
        linkSelLen = ll
        if linkSelLen > 0 {
            markRunRange(b, start: linkSelStart,
                         len: linkSelLen, key: "_link",
                         value: trimmed)
            markRunRange(b, start: linkSelStart,
                         len: linkSelLen, key: "underline")
            pendingCaretOffset = linkSelStart + linkSelLen
        } else {
            let esc = trimmed
                .replacingOccurrences(of: "(", with: "%28")
                .replacingOccurrences(of: ")", with: "%29")
            // 链接文本走语言包键（fix_factory_seed_
            // i18n_2，同种子文口径）：写入时按当前语言
            // 解析、落盘仍为纯文本，存量不迁移。
            let literal = "[\(Lang.t("editor.link_seed"))](\(esc))"
            insertRun(b, at: linkTokenStart,
                      run: ["text": literal])
            pendingCaretOffset = linkTokenStart
                + literal.count
        }
        focusBlockId = b.id
        focusCaretEnd = false
        scheduleSave()
        return true
    }

    /// 标题/Callout 回车（Web 口径）：不拆文本，整段保
    /// 留、其后插空段落并落焦。
    func headingEnter(_ block: BlockState) {
        pushHistory()
        let p = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": "paragraph",
            "children": [["text": ""]],
        ])
        if let i = blocks.firstIndex(
            where: { $0 === block }) {
            blocks.insert(p, at: i + 1)
        } else {
            blocks.append(p)
        }
        focusBlockId = p.id
        focusCaretEnd = false
        scheduleSave()
    }

    // ── 卡片解析链（E19，Web cards.rs 口径） ──────
    /// 从任意文本提第一个 http(s) URL；无 scheme 时整段
    /// 须是裸域名形态才补 https://（逐项移植 Web
    /// extract_card_url 的字符集与校验口径）。
    static func extractCardURL(_ candidate: String)
        -> String? {
        let lower = candidate.lowercased()
        if let r = lower.range(of: "http://")
            ?? lower.range(of: "https://") {
            var idx = r.lowerBound
            var end = candidate.endIndex
            let extra = Set<Character>("-@:%._+~#=?&/()")
            while idx < candidate.endIndex {
                let ch = candidate[idx]
                let scalar = ch.unicodeScalars.first?.value
                    ?? 0
                let ok = ch.isLetter || ch.isNumber
                    || extra.contains(ch)
                    || (0x4e00...0x9fa5).contains(scalar)
                if !ok { end = idx; break }
                idx = candidate.index(after: idx)
                end = idx
            }
            let url = String(candidate[r.lowerBound..<end])
            return URL(string: url) != nil ? url : nil
        }
        let t = candidate.trimmingCharacters(
            in: .whitespaces)
        if t.isEmpty
            || t.contains(where: { $0.isWhitespace }) {
            return nil
        }
        let host = t.split(whereSeparator: {
            "/?#".contains($0)
        }).first.map(String.init) ?? t
        let parts = host.components(separatedBy: ".")
        guard parts.count >= 2,
              let tld = parts.last, tld.count >= 2,
              tld.allSatisfy({ $0.isLetter }),
              let name = parts.dropLast().last,
              !name.isEmpty,
              host.allSatisfy({ $0.isLetter || $0.isNumber
                  || $0 == "-" || $0 == "." }) else {
            return nil
        }
        let url = "https://" + t
        return URL(string: url) != nil ? url : nil
    }

    static let musicHosts = ["music.163.com", "163cn.tv",
        "y.qq.com", "i.y.qq.com", "open.spotify.com",
        "music.apple.com"]

    /// 音乐平台标（Diag 用；按 url 域名归类，域名集
    /// 与 musicHosts 同源）。
    static func musicPlatformTag(_ url: String) -> String {
        if url.contains("163cn.tv")
            || url.contains("music.163.com") {
            return "netease"
        }
        if url.contains("qq.com") { return "qq" }
        if url.contains("music.apple.com") { return "apple" }
        if url.contains("open.spotify.com") {
            return "spotify"
        }
        return "other"
    }

    /// 链接元数据（Web fetchLinkMeta：GET Worker /meta）。
    /// 失败分因打点（传输错 / HTTP 非 2xx / 响应非
    /// JSON 对象三因分立），不再静默回 nil——旧形态
    /// 令「端点死 / 拉失败 / 拉到不合形」在 Diag 里
    /// 不可分辨（fix_music_card_hydrate）。
    func fetchLinkMeta(_ url: String) async
        -> [String: Any]? {
        let allowed = CharacterSet.alphanumerics.union(
            CharacterSet(charactersIn: "-._~"))
        let enc = url.addingPercentEncoding(
            withAllowedCharacters: allowed) ?? url
        guard let u = URL(string:
            "https://mynote.overtrees.workers.dev/meta"
            + "?url=\(enc)") else { return nil }
        var req = URLRequest(url: u)
        // 超时对齐原版 fetchLinkMeta 的 20s
        // （AbortController 口径）：QQ 短链活探实测
        // 15.6s 才落定，旧 10s 会把健康端点误判失败
        // （fix_music_card_hydrate 活探账）。
        req.timeoutInterval = 20
        let host = URL(string: url)?.host ?? "?"
        let data: Data
        let resp: URLResponse
        do {
            (data, resp) = try await
                URLSession.shared.data(for: req)
        } catch {
            DiagLog.shared.log(.info,
                "CARD meta fetch \(host) -> transport "
                + "error \(error.localizedDescription)")
            return nil
        }
        guard let http = resp as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            DiagLog.shared.log(.info,
                "CARD meta fetch \(host) -> http "
                + "\((resp as? HTTPURLResponse)?.statusCode ?? -1)")
            return nil
        }
        let obj = (try? JSONSerialization.jsonObject(
            with: data)) as? [String: Any]
        if obj == nil {
            DiagLog.shared.log(.info,
                "CARD meta fetch \(host) -> bad json")
        }
        return obj
    }

    /// 解析一张卡：拉 meta → title 非空 ready、否则
    /// error；竞态守卫 = 回写时 url 仍与发起时一致。
    /// 音乐卡全链 MUSIC 打点（发起/平台/状态迁移/耗
    /// 时/竞态放弃），与 CARD 行并行（CARD 为 Web 对
    /// 账口径不动）——旧形态 Diag 搜 MUSIC 零命中、
    /// 音乐路径在日志里不可见（fix_music_card_
    /// hydrate）。
    func startResolveCard(_ block: BlockState) {
        guard let url = block.node["url"] as? String,
              !url.isEmpty else { return }
        let isMusic = block.type == "musicCard"
        let fromStatus = block.node["status"] as? String
            ?? ""
        let platform = Self.musicPlatformTag(url)
        let t0 = CFAbsoluteTimeGetCurrent()
        if isMusic {
            DiagLog.shared.log(.info,
                "MUSIC resolve start \(block.id) "
                + "platform=\(platform) from=\(fromStatus)")
        }
        Task { @MainActor in
            let meta = await self.fetchLinkMeta(url)
            guard (block.node["url"] as? String) == url
            else {
                if isMusic {
                    DiagLog.shared.log(.info,
                        "MUSIC resolve \(block.id) abort "
                        + "reason=url-changed")
                }
                return
            }
            var n = block.node
            if let meta,
               let t = meta["title"] as? String,
               !t.isEmpty {
                n["meta"] = meta
                n["status"] = "ready"
            } else {
                n["meta"] = NSNull()
                n["status"] = "error"
            }
            block.node = n
            block.nodeVersion += 1
            self.scheduleSave()
            DiagLog.shared.log(.info,
                "CARD resolve \(block.id) -> "
                + (n["status"] as? String ?? ""))
            if isMusic {
                let ms = Int((CFAbsoluteTimeGetCurrent()
                    - t0) * 1000)
                let newStatus = n["status"] as? String
                    ?? ""
                let title = (n["meta"]
                    as? [String: Any])?["title"] as? String
                    ?? ""
                DiagLog.shared.log(.info,
                    "MUSIC resolve \(block.id) "
                    + "platform=\(platform) "
                    + "\(fromStatus)->\(newStatus) "
                    + "ms=\(ms) title=\(title)")
            }
        }
    }

    /// 音乐输入胶囊提交（回车或粘出 URL 时）：提出 URL
    /// 才动作——节点转 loading 走公共解析；解析后光标
    /// 落卡下（下方非文本块则补空段）。
    func submitMusicInput(_ block: BlockState,
                          rawText: String) {
        guard block.type == "musicCard",
              (block.node["status"] as? String) == "input",
              let url = Self.extractCardURL(rawText)
        else { return }
        pushHistory()
        var n = block.node
        n["url"] = url
        n["meta"] = NSNull()
        n["status"] = "loading"
        block.node = n
        block.nodeVersion += 1
        scheduleSave()
        DiagLog.shared.log(.info,
            "CARD music input resolve \(block.id) <- \(url)")
        startResolveCard(block)
        // 落点：卡下方现成文本块直接用，否则补空段。
        if let i = blocks.firstIndex(
            where: { $0 === block }) {
            if i + 1 < blocks.count,
               blocks[i + 1].isText {
                focusBlockId = blocks[i + 1].id
            } else {
                let p = trailingParagraph(after: block)
                focusBlockId = p.id
            }
            focusCaretEnd = false
        }
    }

    /// 粘贴成卡（Web op_paste_card 口径）：当前块留
    /// before 段，卡插其后（音乐域名 → musicCard、其余
    /// → link-card，status=loading 走公共解析），余文与
    /// after 段各成一段落，焦点按 Web 序落位。
    func pasteCard(block: BlockState, url: String,
                   remain: String,
                   beforeRuns: [[String: Any]],
                   afterRuns: [[String: Any]]) {
        guard let i = blocks.firstIndex(
            where: { $0 === block }) else { return }
        pushHistory()
        block.runs = beforeRuns
        block.text = beforeRuns.compactMap {
            $0["text"] as? String
        }.joined()
        block.nodeVersion += 1
        let isMusic = Self.musicHosts.contains {
            url.contains($0)
        }
        let card = BlockState(node: [
            "id": "b-" + UUID().uuidString
                .prefix(8).lowercased(),
            "type": isMusic ? "musicCard" : "link-card",
            "url": url, "status": "loading",
        ])
        var at = i + 1
        blocks.insert(card, at: at)
        at += 1
        var focus: (String, Bool)?  // (id, 落末尾?)
        let remainT = remain.trimmingCharacters(
            in: .whitespaces)
        if !remainT.isEmpty {
            let p = BlockState(node: [
                "id": "b-" + UUID().uuidString
                    .prefix(8).lowercased(),
                "type": "paragraph",
                "children": [["text": remainT]],
            ])
            p.runs = [["text": remainT]]
            p.text = remainT
            blocks.insert(p, at: at)
            at += 1
            focus = (p.id, true)
        }
        let afterText = afterRuns.compactMap {
            $0["text"] as? String
        }.joined()
        if !afterText.isEmpty {
            let p = BlockState(node: [
                "id": "b-" + UUID().uuidString
                    .prefix(8).lowercased(),
                "type": "paragraph",
                "children": BlockState.childrenFrom(
                    runs: afterRuns),
            ])
            p.runs = afterRuns
            p.text = afterText
            blocks.insert(p, at: at)
            at += 1
            if focus == nil { focus = (p.id, false) }
        }
        if focus == nil {
            let cardIdx = i + 1
            if cardIdx + 1 < blocks.count,
               blocks[cardIdx + 1].isText {
                focus = (blocks[cardIdx + 1].id, false)
            } else {
                let p = trailingParagraph(after: card)
                focus = (p.id, false)
            }
        }
        if let f = focus {
            focusBlockId = f.0
            focusCaretEnd = f.1
        }
        scheduleSave()
        startResolveCard(card)
    }

    /// 粘贴分流（Web paste 口径）：整段是裸 URL、或内嵌
    /// 媒体 URL 时成卡并消费粘贴；其余放行原生粘贴。
    /// before/after 由调用方按当前选区切好。
    func handlePaste(block: BlockState, text: String,
                     beforeRuns: [[String: Any]],
                     afterRuns: [[String: Any]]) -> Bool {
        // 块型守卫（M-02）：codeBlock 内粘贴恒留字
        // 面、不走成卡判定——Web 代码块全路（打字
        // 换行/多行粘贴/斜杠）皆字面口径，成卡会改
        // 写块 children 并在块后插卡、毁代码内容。
        // 返回 false 后上层走 super.paste 原生插入，
        // shouldChange 的 codeBlock 支放行块内换行。
        if block.type == "codeBlock" { return false }
        let trimmed = text.trimmingCharacters(
            in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return false }
        let mediaHosts = Self.musicHosts
            + ["b23.tv", "xiaohongshu.com", "xhslink.com"]
        // 整段裸 URL（无空白、scheme 开头、含域名点）。
        if !trimmed.contains(where: { $0.isWhitespace }),
           trimmed.hasPrefix("http://")
            || trimmed.hasPrefix("https://"),
           let url = Self.extractCardURL(trimmed),
           url == trimmed {
            pasteCard(block: block, url: url, remain: "",
                      beforeRuns: beforeRuns,
                      afterRuns: afterRuns)
            return true
        }
        // 内嵌媒体 URL：提 URL 成卡，余文成段。
        if let url = Self.extractCardURL(trimmed),
           mediaHosts.contains(where: {
               url.contains($0) }) {
            let remain = trimmed.replacingOccurrences(
                of: url, with: "")
            pasteCard(block: block, url: url,
                      remain: remain,
                      beforeRuns: beforeRuns,
                      afterRuns: afterRuns)
            return true
        }
        return false
    }

    /// 列表项段首退格（Web 口径）：空项删项；首项转段落
    /// 移到列表前；其余并入上一项、光标落接合处。
    func mergeListItemBackward(list: BlockState,
                               item: BlockState) {
        guard let idx = list.itemStates.firstIndex(
            where: { $0 === item }) else { return }
        let li = blocks.firstIndex(where: { $0 === list })
        if idx == 0, let li {
            // T-14/T-15：首项退格按 prev_sibling 分类
            // （Web op_merge 口径），不再一律提出成段。
            if item.text.isEmpty {
                // 空首项：删项、光标向前跳过原子块落
                // 最近文本块末尾；无目标且列表只剩此
                // 项时整表转空段；再无路则无动作。
                if let target = nearestTextBlock(before: li) {
                    pushHistory()
                    list.itemStates.remove(at: 0)
                    if list.itemStates.isEmpty {
                        blocks.remove(at: li)
                    } else {
                        // 首项摘除、存续首项原号不
                        // 变 → start +1（F-05）。
                        shiftListStart(list, by: 1)
                    }
                    focusBlockId = target.id
                    focusCaretEnd = true
                } else if list.itemStates.count == 1 {
                    pushHistory()
                    let p = BlockState(node: [
                        "id": "b-" + UUID().uuidString
                            .prefix(8).lowercased(),
                        "type": "paragraph",
                        "children": [["text": ""]],
                    ])
                    blocks[li] = p
                    focusBlockId = p.id
                    focusCaretEnd = true
                    scheduleSave()
                    DiagLog.shared.log(.info,
                        "EDIT merge list-item \(item.id) "
                        + "case=whole-list")
                    return
                } else {
                    return
                }
            } else if li > 0, blocks[li - 1].isText,
                      !blocks[li - 1].isStructuralAtomic {
                // 非空首项 + 前为文本块：并入前块末
                // 尾，光标落接合处。结构守卫成员（代码
                // 块）除外——分类单点 isStructuralAtomic，
                // 落下方原子支只选中不并入。
                let prev = blocks[li - 1]
                pushHistory()
                let junction = prev.text.count
                prev.runs = prev.runs + item.runs
                prev.text = prev.text + item.text
                prev.nodeVersion += 1
                list.itemStates.remove(at: 0)
                if list.itemStates.isEmpty {
                    blocks.remove(at: li)
                } else {
                    shiftListStart(list, by: 1)
                }
                focusBlockId = prev.id
                focusCaretEnd = false
                pendingCaretOffset = junction
            } else if li > 0,
                      blocks[li - 1].isStructuralAtomic,
                      !(blocks[li - 1].isList
                        && !blocks[li - 1].itemStates
                            .isEmpty) {
                // F-08：非空首项段首退格撞原子前驱
                // ——Web op_merge 对 Item(li,0) 经
                // classify_top 同归原子支：不删不
                // 提，只把原子块带入选中态（与顶层
                // mergeBlockBackward 原子支同口径；
                // 此前误记「无动作」、实为死键）。分
                // 类 2026-11-28 起经 isStructuralAtomic
                // 单点（原 !isText 直判与之等价域外，
                // 新增代码块同入此支）。
                selectedBlockId = blocks[li - 1].id
                DiagLog.shared.log(.info,
                    "EDIT merge backspace before atomic "
                    + "\(blocks[li - 1].id) selected "
                    + "(kept)")
                return
            } else {
                // 无前块：不删不提、无动作（Web 无
                // prev 同口径）。
                return
            }
            list.nodeVersion += 1
            scheduleSave()
            let mergeCase = item.text.isEmpty
                ? "first-empty" : "first-merge"
            DiagLog.shared.log(.info,
                "EDIT merge list-item \(item.id) "
                + "case=\(mergeCase)")
            // 智能前缀尾扫（F-02，Web merge 消息尾）。
            applySmartPrefixIfNeeded()
            return
        }
        pushHistory()
        if item.text.isEmpty {
            list.itemStates.remove(at: idx)
            if list.itemStates.isEmpty {
                let p = BlockState(node: [
                    "id": "b-" + UUID().uuidString
                        .prefix(8).lowercased(),
                    "type": "paragraph",
                    "children": [["text": ""]],
                ])
                if let li = blocks.firstIndex(
                    where: { $0 === list }) {
                    blocks[li] = p
                }
                focusBlockId = p.id
                focusCaretEnd = true
            } else {
                let target = list.itemStates[
                    min(idx, list.itemStates.count - 1)]
                focusBlockId = target.id
                focusCaretEnd = true
            }
            DiagLog.shared.log(.info,
                "EDIT merge list-item \(item.id) case=empty")
        } else if idx == 0 {
            // li 缺失的兜底旧路（理论不达）：提出成段。
            list.itemStates.remove(at: idx)
            let p = BlockState(node: [
                "id": item.id,
                "type": "paragraph",
                "children": [["text": item.text]],
            ])
            p.runs = item.runs
            p.text = item.text
            if let li = blocks.firstIndex(
                where: { $0 === list }) {
                blocks.insert(p, at: li)
                if list.itemStates.isEmpty {
                    blocks.remove(at: li + 1)
                } else {
                    shiftListStart(list, by: 1)
                }
            }
            focusBlockId = p.id
            focusCaretEnd = true
            DiagLog.shared.log(.info,
                "EDIT merge list-item \(item.id) "
                + "case=promote")
        } else {
            let prev = list.itemStates[idx - 1]
            let junction = prev.text.count
            prev.runs = prev.runs + item.runs
            prev.text = prev.text + item.text
            prev.nodeVersion += 1
            list.itemStates.remove(at: idx)
            focusBlockId = prev.id
            focusCaretEnd = false
            pendingCaretOffset = junction
            DiagLog.shared.log(.info,
                "EDIT merge list-item \(item.id) case=merge")
        }
        list.nodeVersion += 1
        scheduleSave()
        // 智能前缀尾扫（F-02，Web merge 消息尾同位）。
        applySmartPrefixIfNeeded()
    }

    /// 列表项块末前向删除（B-05，mergeListItem-
    /// Backward 镜像）：非末项在表内处理（空项删
    /// 项落下一项块首、非空并入下一项）；末项按列
    /// 表的下一顶层块分类（文本并入项内、列表取
    /// 其首项、原子块选中、无后块无动作）；空末
    /// 项删项后向后跳过原子块落最近文本块块首，
    /// 无目标且表只剩此项时整表转空段。
    func mergeListItemForward(list: BlockState,
                              item: BlockState) {
        guard let idx = list.itemStates.firstIndex(
            where: { $0 === item }) else { return }
        let li = blocks.firstIndex(where: { $0 === list })
        if idx < list.itemStates.count - 1 {
            // 表内支（退格项内支镜像）。
            pushHistory()
            if item.text.isEmpty {
                list.itemStates.remove(at: idx)
                let target = list.itemStates[idx]
                focusBlockId = target.id
                focusCaretEnd = false
                pendingCaretOffset = 0
                DiagLog.shared.log(.info,
                    "EDIT merge list-item fwd "
                    + "\(item.id) case=empty")
            } else {
                let next = list.itemStates[idx + 1]
                let junction = item.text.count
                item.runs = item.runs + next.runs
                item.text = item.text + next.text
                item.nodeVersion += 1
                list.itemStates.remove(at: idx + 1)
                focusBlockId = item.id
                focusCaretEnd = false
                pendingCaretOffset = junction
                DiagLog.shared.log(.info,
                    "EDIT merge list-item fwd "
                    + "\(item.id) case=merge")
            }
            list.nodeVersion += 1
            scheduleSave()
            applySmartPrefixIfNeeded()
            return
        }
        // 末项支：须列表在顶层才有「下一块」可考；
        // 嵌套表末项无顶层后继、无动作（退格首项
        // li 缺失兜底同级口径）。
        guard let li else { return }
        if item.text.isEmpty {
            // 空末项（退格空首项镜像）：删项、向后
            // 跳过原子块落最近文本块块首；无目标且
            // 表只剩此项时整表转空段；再无路无动作。
            var diagCase: String?
            if let target = nearestTextBlock(
                after: li) {
                pushHistory()
                list.itemStates.remove(at: idx)
                if list.itemStates.isEmpty {
                    blocks.remove(at: li)
                } else {
                    list.nodeVersion += 1
                }
                focusBlockId = target.id
                focusCaretEnd = false
                pendingCaretOffset = 0
                diagCase = "last-empty"
            } else if list.itemStates.count == 1 {
                pushHistory()
                let p = BlockState(node: [
                    "id": "b-" + UUID().uuidString
                        .prefix(8).lowercased(),
                    "type": "paragraph",
                    "children": [["text": ""]],
                ])
                blocks[li] = p
                focusBlockId = p.id
                focusCaretEnd = false
                pendingCaretOffset = 0
                diagCase = "whole-list"
            }
            guard let diagCase else { return }
            scheduleSave()
            DiagLog.shared.log(.info,
                "EDIT merge list-item fwd "
                + "\(item.id) case=\(diagCase)")
            applySmartPrefixIfNeeded()
            return
        }
        guard li < blocks.count - 1 else { return }
        let next = blocks[li + 1]
        if next.isText && !next.isStructuralAtomic {
            pushHistory()
            let junction = item.text.count
            item.runs = item.runs + next.runs
            item.text = item.text + next.text
            item.nodeVersion += 1
            blocks.remove(at: li + 1)
            focusBlockId = item.id
            focusCaretEnd = false
            pendingCaretOffset = junction
            DiagLog.shared.log(.info,
                "EDIT merge list-item fwd "
                + "\(item.id) case=last-merge")
        } else if next.isList,
                  let first = next.itemStates.first {
            pushHistory()
            let junction = item.text.count
            item.runs = item.runs + first.runs
            item.text = item.text + first.text
            item.nodeVersion += 1
            next.itemStates.remove(at: 0)
            if next.itemStates.isEmpty {
                blocks.remove(at: li + 1)
            } else {
                shiftListStart(next, by: 1)
            }
            next.nodeVersion += 1
            focusBlockId = item.id
            focusCaretEnd = false
            pendingCaretOffset = junction
            DiagLog.shared.log(.info,
                "EDIT merge list-item fwd "
                + "\(item.id) case=last-list")
        } else {
            // 原子后继（F-08 镜像）：只带入选中态。
            selectedBlockId = next.id
            DiagLog.shared.log(.info,
                "EDIT merge fwd before atomic "
                + "\(next.id) selected (kept)")
            return
        }
        list.nodeVersion += 1
        scheduleSave()
        applySmartPrefixIfNeeded()
    }

    /// 拖拽态单点复位（M-10）：手势取消与行卸载两
    /// 路共用——除跟手量外，拾起骑乘的卡片/块菜单
    /// 一并按 id 清除，防取消后孤儿菜单残留在已复
    /// 位行上（Web 菜单会话随手势终局消亡、无此残
    /// 留面）。原地松手（onDrop → commitDrag）不
    /// 经此路：菜单留待点选是定案设计。
    func clearDragState(for id: String) {
        if draggingId == id {
            draggingId = nil
            dragDy = 0
        }
        if cardMenuBlockId == id {
            cardMenuBlockId = nil
        }
        if blockMenuBlockId == id {
            blockMenuBlockId = nil
        }
    }

    /// 拖拽落点按各块实测高累加（Web 口径；固定步距对
    /// 高块必错位）。行间隙 6 与 BlockRow 排版一致。
    func commitDrag() {
        guard let id = draggingId,
              let from = blocks.firstIndex(where: { $0.id == id })
        else { draggingId = nil; dragDy = 0; return }
        let gap: CGFloat = 6
        var to = from
        if dragDy > 0 {
            var acc: CGFloat = 0
            var j = from
            while j + 1 < blocks.count {
                let h = (blocks[j + 1].height > 0
                    ? blocks[j + 1].height : 40) + gap
                if dragDy > acc + h / 2 {
                    acc += h
                    j += 1
                    to = j
                } else { break }
            }
        } else if dragDy < 0 {
            var acc: CGFloat = 0
            var j = from
            while j - 1 >= 0 {
                let h = (blocks[j - 1].height > 0
                    ? blocks[j - 1].height : 40) + gap
                if -dragDy > acc + h / 2 {
                    acc += h
                    j -= 1
                    to = j
                } else { break }
            }
        }
        // 双栏呈现时落点钳制在来源栏内（跨栏拖拽单列一
        // 步，未做）；单栏时不钳制。M-09：钳制只对
        // independent 成立——flow 分界是内容派生、无
        // 栏界可钳，旧与 independent 共用钳制令 flow
        // 拖拽被隐形栏界截断（Web move_block 无任何
        // 钳制）；与 dragShift 的栏界门同源同改。
        if columnsActive, twoPaneIndependent,
           blocks.count > 1 {
            let b = columnBoundaryIndex
            if from < b {
                to = min(to, b - 1)
            } else {
                to = max(to, b)
            }
        }
        // F-16 拖拽维护 layout 锚：重排前以现 layout
        // 记有效分界数（锚不存在则分界纯由内容决
        // 定、无锚可维护）；independent 锚在位时，
        // 重排后名单按新序以同一分界数切分重写、
        // mode 保留——否则窄屏休眠期跨锚拖拽令名
        // 单与新序脱钩、回宽屏时分界跳位（Web
        // move_block 拖拽维护同口径）。flow 不读不
        // 写 layout 分界，不在此列。
        let anchorMode = layout?["mode"] as? String
            ?? "independent"
        let anchorBoundary = layout.flatMap {
            Self.normalizeBoundary(blocks: blocks,
                                   layout: $0)
        }
        if to != from {
            pushHistory()
            let moved = blocks.remove(at: from)
            blocks.insert(moved, at: to)
            if anchorMode == "independent",
               let ab = anchorBoundary {
                let ids = blocks.map { $0.id }
                layout = ["version": 1,
                          "mode": anchorMode,
                          "left": Array(ids[..<ab]),
                          "right": Array(ids[ab...])]
                DiagLog.shared.log(.info,
                    "EDIT drag anchor maintained "
                    + "boundary=\(ab)")
            }
            scheduleSave()
        }
        draggingId = nil; dragDy = 0
    }

    // ── 单篇导出（Web 口径：MD/HTML/PDF 三路） ──
    private var pdfMaker: PdfMaker?

    private var exportBaseName: String {
        let t = title.trimmingCharacters(in: .whitespaces)
        let bad = CharacterSet(charactersIn: "/:\\?%*|\"<>")
        let cleaned = t.components(separatedBy: bad)
            .joined(separator: "_")
        return cleaned.isEmpty ? Lang.t("editor.untitled") : cleaned
    }

    func exportFile(format: String) -> URL? {
        let content = format == "md"
            ? ExportGen.markdown(title: title, blocks: blocks)
            : ExportGen.html(title: title, blocks: blocks)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(
                "\(exportBaseName).\(format)")
        do {
            try content.write(to: url, atomically: true,
                              encoding: .utf8)
            DiagLog.shared.log(.info,
                "单篇导出 \(format) ok bytes="
                + "\(content.utf8.count) id=\(item.id)")
            return url
        } catch {
            DiagLog.shared.log(.error,
                "单篇导出 \(format) 失败: \(error)")
            return nil
        }
    }

    func exportPDF(completion: @escaping (URL?) -> Void) {
        let html = ExportGen.html(title: title, blocks: blocks)
        let maker = PdfMaker()
        pdfMaker = maker
        maker.make(html: html,
                   fileName: "\(exportBaseName).pdf") {
            [weak self] url in
            self?.pdfMaker = nil
            if url != nil {
                DiagLog.shared.log(.info,
                    "单篇导出 pdf ok id="
                    + "\(self?.item.id ?? "?")")
            } else {
                DiagLog.shared.log(.error,
                    "单篇导出 pdf 失败")
                ErrBadge.shared.addError(Lang.t("errbadge.pdf_failed"))
            }
            completion(url)
        }
    }
}

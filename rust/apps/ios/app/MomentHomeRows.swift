import Foundation

// ── 首页行集派生核心（fix_single_delete_crash）──
// 背景（证据分级见 docs/reports/fix_single_
// delete_crash.md）：2026-11-29 连删与 2026-
// 11-30 单删两次真机死亡同签名——模型层（打
// 标/落盘/摘除/登记/arm）逐行落定后，进程死于
// 首页行移除的呈现同步窗、「APP home rows
// sync」行独缺；呈现尾流全链源码普查无 Swift
// 层陷阱面（强解/下标/除零全零），剩余面只有
// List 的差分更新机器本身。此前 List 的行集
// 以「外层 ForEach(组) × 内层 ForEach(子列)
// × 静态兄弟行」三层嵌套在 body 内即席拼装，
// 注册对账（shownRows）另起一趟同义派生——行
// 集与视图两处维护、差分面是全应用最复杂的一
// 处。本文件把行集派生收为纯函数单点：
//   · fold —— 子列折叠规则（>2 未展开只显首
//     卡），只属列表形态（2026-12-22 用户裁
//     定 iOS 网格对齐 Web 不折叠），规则全仓
//     一份；
//   · cardRows —— 呈现卡行集（组序 → 图子列
//     → 文子列），注册对账 shownRows 的唯一
//     出处；folding 入参定形态：列表折叠、
//     网格全显无提示；
//   · listRows —— 窄屏 List 的完整行阵（结构
//     行 + 卡行），List body 以单一 ForEach
//     渲染、行身份显式命名空间化，差分面收敛
//     为一趟平铺 diff。
// 纯 Foundation、无 UI 依赖：折叠/升位/组消
// 失/身份唯一等形态学由 verify [141] SD141-4
// 宿主表驱动实跑锁定。宽屏网格的视觉构成经
// groups 全显呈现（不在两次事故的死亡窗
// 内），其卡集与注册口径由本派生同源保证
// （cardRows folding=false 与网格渲染同集
// 同序）。

/// 卡行折叠提示（呈现数据，闭包由视图层按
/// 组键重建——与旧 sublist 内的 expand/collapse
/// 提示逐项同义：展开提示挂折叠态所示首卡、
/// 带子列全数；收起提示挂展开态末卡）。
enum HomeRowHint: Equatable {
    case none
    case expand(count: Int)
    case collapse
}

/// 窄屏 List 的一行（结构行 + 卡行同列）：id
/// 显式命名空间化（row: 前缀 + 种类 + 业务
/// 键），全阵内唯一——卡行键 = memo id、组头/
/// 间隔键 = 组 id，同阵不撞（SD141-4 锁）。
enum HomeListRow: Equatable, Identifiable {
    case topSpacer
    case readonlyBanner
    case notice
    case newCard
    case groupHeader(groupId: String, isFirst: Bool)
    case card(memoId: String, groupId: String,
              isImage: Bool, hint: HomeRowHint)
    case sublistDivider(groupId: String)
    case bottomSpacer
    case emptyState

    var id: String {
        switch self {
        case .topSpacer: return "row:top"
        case .readonlyBanner: return "row:banner"
        case .notice: return "row:notice"
        case .newCard: return "row:new"
        case .groupHeader(let g, _):
            return "row:gh:\(g)"
        case .card(let m, _, _, _):
            return "row:card:\(m)"
        case .sublistDivider(let g):
            return "row:div:\(g)"
        case .bottomSpacer: return "row:bottom"
        case .emptyState: return "row:empty"
        }
    }

    /// 卡行的备忘 id（注册对账/签名消费面）。
    var memoId: String? {
        if case .card(let m, _, _, _) = self {
            return m
        }
        return nil
    }

    /// 卡行的图/文判（签名消费面）。
    var isImageCard: Bool {
        if case .card(_, _, let img, _) = self {
            return img
        }
        return false
    }
}

/// 组形（派生输入）：组 id + 图/文子列的备忘
/// id 序（组装分区口径在 MemoGroup 单点，本
/// 形只搬 id，不重判图/文）。
struct HomeGroupShape: Equatable {
    let id: String
    let imageIds: [String]
    let textIds: [String]
}

/// 结构行开关（ListView 由 Library 现行态填，
/// 与旧 body 内条件逐项同义）。
struct HomeListFlags: Equatable {
    /// 只读横幅行（isReadOnly）。
    var isReadOnly = false
    /// notice 行（notice 非空）。
    var hasNotice = false
    /// 新建卡行（!loadFailed && !isReadOnly）。
    var showNewCard = false
    /// 底部留白行（可见备忘非空）。
    var hasVisible = false
    /// 空态行（可见备忘为空 && didLoad）。
    var showEmpty = false
}

enum HomeRows {

    /// 子列折叠规则单点：>2 且未展开 ⇒ 折叠
    /// （只显首卡）；否则全显。shown = 折叠
    /// 时 1、否则 total。
    static func fold(total: Int, expanded: Bool)
        -> (shown: Int, folded: Bool) {
        let folded = total > 2 && !expanded
        return (folded ? 1 : total, folded)
    }

    /// 单子列的卡行。folding=true（列表形态）：
    /// 折叠/提示口径与旧 sublist 逐项同义（展
    /// 开提示 = 折叠态首卡 + 全数；收起提示 =
    /// 展开态（total > 2）末卡）。folding=
    /// false（网格形态，2026-12-22 裁定对齐
    /// Web）：全显、无提示，expandedKeys 不参
    /// 与——折叠是列表密度呈现，网格不折叠。
    private static func sublistCards(
        groupId: String, isImage: Bool,
        ids: [String], expandedKeys: Set<String>,
        folding: Bool
    ) -> [HomeListRow] {
        let key = "\(groupId)-\(isImage ? "img" : "txt")"
        let (shown, folded) = folding
            ? fold(total: ids.count,
                   expanded: expandedKeys.contains(key))
            : (shown: ids.count, folded: false)
        return ids.prefix(shown).enumerated().map {
            idx, mid in
            let hint: HomeRowHint
            if folded && idx == 0 {
                hint = .expand(count: ids.count)
            } else if folding && !folded
                        && ids.count > 2
                        && idx == shown - 1 {
                hint = .collapse
            } else {
                hint = .none
            }
            return .card(memoId: mid, groupId: groupId,
                         isImage: isImage, hint: hint)
        }
    }

    /// 呈现卡行集：组序 → 组内图子列 → 文子
    /// 列（与 body 渲染同序同集，注册对账的
    /// 唯一出处）。folding 定形态（列表 true
    /// 折叠 / 网格 false 全显），调用方按现行
    /// 形态显式传入、无缺省。
    static func cardRows(
        groups: [HomeGroupShape],
        expandedKeys: Set<String>,
        folding: Bool) -> [HomeListRow] {
        var out: [HomeListRow] = []
        for g in groups {
            out += sublistCards(
                groupId: g.id, isImage: true,
                ids: g.imageIds,
                expandedKeys: expandedKeys,
                folding: folding)
            out += sublistCards(
                groupId: g.id, isImage: false,
                ids: g.textIds,
                expandedKeys: expandedKeys,
                folding: folding)
        }
        return out
    }

    /// 窄屏 List 完整行阵：结构行序与旧 body
    /// 逐项同序（顶占位 → 横幅 → notice →
    /// 新建卡 → 逐组［组头 → 图卡 → 图/文
    /// 间隔（两子列皆非空才在）→ 文卡］→
    /// 底部留白 → 空态）。
    static func listRows(
        groups: [HomeGroupShape],
        expandedKeys: Set<String>,
        flags: HomeListFlags) -> [HomeListRow] {
        var out: [HomeListRow] = [.topSpacer]
        if flags.isReadOnly { out.append(.readonlyBanner) }
        if flags.hasNotice { out.append(.notice) }
        if flags.showNewCard { out.append(.newCard) }
        for (i, g) in groups.enumerated() {
            out.append(.groupHeader(
                groupId: g.id, isFirst: i == 0))
            out += sublistCards(
                groupId: g.id, isImage: true,
                ids: g.imageIds,
                expandedKeys: expandedKeys,
                folding: true)
            if !g.imageIds.isEmpty && !g.textIds.isEmpty {
                out.append(.sublistDivider(groupId: g.id))
            }
            out += sublistCards(
                groupId: g.id, isImage: false,
                ids: g.textIds,
                expandedKeys: expandedKeys,
                folding: true)
        }
        if flags.hasVisible { out.append(.bottomSpacer) }
        if flags.showEmpty { out.append(.emptyState) }
        return out
    }
}

// ── TITLEROW-CORE-BEGIN ──
/// 首页行卡标题行布局纯核心（fix_card_align_
/// native_runtime_20261204）：标题帧宽 / 标签
/// 区宽 / 每枚胶囊的配宽与呈现串的唯一决定
/// 点。沿革：AF225（align_card_face_text_
/// image）已把两卡的上限口径收敛（标题上限
/// = 标题区全宽、胶囊单枚上限 chipCap），但
/// 布局本体仍由 titleRow 内的 SwiftUI 协商
/// 分配（标题与标签区同为 maxWidth 软帧 +
/// Spacer）——0.9.110 装机实测（用户截图 +
/// 桥真值 + 逐像素量，判据见本线报告）：标
/// 题实渲染宽 140.7 / 153.7pt 均未达上限
/// 164.5、欠量随内容漂移；胶囊被协商压至
/// 标签区约 1/3（43–47pt），chipCap 80.25
/// 从不生效、单枚字数随协商结果漂移。本核
/// 心把分配改为构造性定额：宽度全由本函数
/// 算定（标题帧定宽、标签区定宽、胶囊等额
/// 水位配宽 + 呈现串按实测宽预截断），视图
/// 侧只按数落帧，不再有协商面——同内容输入
/// 必得同布局（本函数无卡种入参，图/文两卡
/// 同路同规由签名构造保证）。字形度量经
/// measure 注入（消费方以 UIFont 实测喂入，
/// 与渲染字体同源同值）；本核心纯 Foundation
/// 无 UI 依赖，形态由 verify [226] AF226 抽
/// 段宿主表驱动实跑锁（含负对照扫掠）。
enum HomeTitleRowMath {
    /// 标题组 ↔ 标签区间距（HStack spacing，
    /// 视图侧同值消费）。
    static let rowSpacing: CGFloat = 6
    /// 胶囊间距（标签区 HStack spacing）。
    static let chipSpacing: CGFloat = 4
    /// 胶囊单侧横向 padding（胶囊总宽 = 呈
    /// 现串实测宽 + 2×本值，视图侧同值消费）。
    static let chipPaddingH: CGFloat = 5
    /// 置顶圆点区（点 6 + 间距 6）。
    static let pinZone: CGFloat = 12
    /// 锁标区（内联锁标 13 + 间距 6，方案 A
    /// 标题让位，与 Web lock-badge 同值）。
    static let lockZone: CGFloat = 19

    /// 一枚胶囊的呈现决定：呈现串（标签值
    /// 本体、无 # 前缀——卡面纯展示口径
    /// impl_card_tag_no_hash_20261204，
    /// 0.9.111 合流叠加；超配宽时已带 …
    /// 尾截断）与总宽。
    struct Chip: Equatable {
        var text: String
        var width: CGFloat
    }

    /// 一行标题行的布局决定：标题文本帧宽
    /// （不含置顶圆点区）、标签区宽（无标签
    /// 时 0）、胶囊决定序（与输入标签同序、
    /// 至多 3 枚）。
    struct Layout: Equatable {
        var titleWidth: CGFloat
        var tagAreaWidth: CGFloat
        var chips: [Chip]
    }

    static func layout(rowWidth w: CGFloat,
                       pinned: Bool,
                       locked: Bool = false,
                       tags: [String],
                       measure: (String) -> CGFloat)
        -> Layout {
        let pin = (pinned ? pinZone : 0)
            + (locked ? lockZone : 0)
        let shown = Array(tags.prefix(3))
        if shown.isEmpty {
            return Layout(titleWidth: max(0, w - pin),
                          tagAreaWidth: 0, chips: [])
        }
        // 对半定额（AF225 口径）：标题区 = 行
        // 宽半宽，标题上限 = 区全宽；标签区 =
        // 余宽（减组间距）。
        let mainW = w * 0.5
        let titleWidth = max(0, mainW - pin)
        let tagArea = max(0, w - mainW - rowSpacing)
        // 胶囊单枚上限（AF225 口径，与 Web
        // calc(50% − 2px) 同式 = 标签区半宽 −2，
        // 以行宽表为 w×0.25 − 2）。
        let chipCap = w * 0.25 - 2
        let full = shown
        let ideals = full.map {
            measure($0) + chipPaddingH * 2
        }
        let bases = ideals.map { min($0, chipCap) }
        let avail = max(0, tagArea
            - chipSpacing * CGFloat(shown.count - 1))
        var widths = bases
        if bases.reduce(0, +) > avail {
            widths = waterFill(bases: bases, avail: avail)
        }
        var chips: [Chip] = []
        for i in shown.indices {
            var text = full[i]
            if widths[i] < ideals[i] - 0.001 {
                text = truncated(full[i], width: widths[i],
                                 measure: measure)
            }
            chips.append(Chip(text: text, width: widths[i]))
        }
        return Layout(titleWidth: titleWidth,
                      tagAreaWidth: tagArea, chips: chips)
    }

    /// 等额水位配宽：Σbase 超 avail 时自最大
    /// 枚起等额削减——基数 ≤ 当前水位者冻结于
    /// 自身基数（短胶囊不被拉长也不再削），余
    /// 者同落水位，Σ 恒 = avail（avail ≥ 0）。
    /// 结果只取决于（bases, avail），与卡种、
    /// 内容来源无关。
    private static func waterFill(bases: [CGFloat],
                                  avail: CGFloat)
        -> [CGFloat] {
        var result = [CGFloat](
            repeating: 0, count: bases.count)
        var pool = avail
        var open = Array(bases.indices)
        while !open.isEmpty {
            let level = pool / CGFloat(open.count)
            let freezing = open.filter {
                bases[$0] <= level
            }
            if freezing.isEmpty {
                for i in open { result[i] = level }
                open.removeAll()
            } else {
                for i in freezing {
                    result[i] = bases[i]
                    pool -= bases[i]
                }
                open.removeAll { freezing.contains($0) }
            }
        }
        return result
    }

    /// 尾截断：取最长前缀 + 「…」使呈现串实测
    /// 宽 + 双侧 padding ≤ 配宽 − 0.5（0.5 安
    /// 全隙：防渲染侧同值测量的浮点尾差再触
    /// 发 SwiftUI 二次截断、使呈现串与本决定
    /// 逐字一致）。measure 对前缀长度单调不
    /// 减（加字不缩宽），二分取最长可入前缀；
    /// 连省略号都不可入的退化宽回「…」本串。
    private static func truncated(
        _ full: String, width: CGFloat,
        measure: (String) -> CGFloat) -> String {
        let budget = width - chipPaddingH * 2 - 0.5
        if budget <= 0 { return "…" }
        let chars = Array(full)
        var lo = 0
        var hi = chars.count
        while lo < hi {
            let mid = (lo + hi + 1) / 2
            let cand = String(chars.prefix(mid)) + "…"
            if measure(cand) <= budget {
                lo = mid
            } else {
                hi = mid - 1
            }
        }
        return String(chars.prefix(lo)) + "…"
    }
}
// ── TITLEROW-CORE-END ──

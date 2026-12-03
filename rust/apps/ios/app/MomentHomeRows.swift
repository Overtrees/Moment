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
//     卡），ListView.shownInSublist 与本派生
//     同消费，规则全仓一份；
//   · cardRows —— 呈现卡行集（组序 → 图子列
//     → 文子列），注册对账 shownRows 的唯一
//     出处；
//   · listRows —— 窄屏 List 的完整行阵（结构
//     行 + 卡行），List body 以单一 ForEach
//     渲染、行身份显式命名空间化，差分面收敛
//     为一趟平铺 diff。
// 纯 Foundation、无 UI 依赖：折叠/升位/组消
// 失/身份唯一等形态学由 verify [141] SD141-4
// 宿主表驱动实跑锁定。宽屏网格的视觉构成仍
// 经 groups + shownInSublist 呈现（不在两次
// 事故的死亡窗内），其卡集与注册口径由本派
// 生同源保证（cardRows 与 shownInSublist 共
// 消费 fold + 同序扫描）。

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

    /// 单子列的卡行（折叠/提示口径与旧 sublist
    /// 逐项同义：展开提示 = 折叠态首卡 + 全数；
    /// 收起提示 = 展开态（total > 2）末卡）。
    private static func sublistCards(
        groupId: String, isImage: Bool,
        ids: [String], expandedKeys: Set<String>
    ) -> [HomeListRow] {
        let key = "\(groupId)-\(isImage ? "img" : "txt")"
        let (shown, folded) = fold(
            total: ids.count,
            expanded: expandedKeys.contains(key))
        return ids.prefix(shown).enumerated().map {
            idx, mid in
            let hint: HomeRowHint
            if folded && idx == 0 {
                hint = .expand(count: ids.count)
            } else if !folded && ids.count > 2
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
    /// 唯一出处）。
    static func cardRows(
        groups: [HomeGroupShape],
        expandedKeys: Set<String>) -> [HomeListRow] {
        var out: [HomeListRow] = []
        for g in groups {
            out += sublistCards(
                groupId: g.id, isImage: true,
                ids: g.imageIds,
                expandedKeys: expandedKeys)
            out += sublistCards(
                groupId: g.id, isImage: false,
                ids: g.textIds,
                expandedKeys: expandedKeys)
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
                expandedKeys: expandedKeys)
            if !g.imageIds.isEmpty && !g.textIds.isEmpty {
                out.append(.sublistDivider(groupId: g.id))
            }
            out += sublistCards(
                groupId: g.id, isImage: false,
                ids: g.textIds,
                expandedKeys: expandedKeys)
        }
        if flags.hasVisible { out.append(.bottomSpacer) }
        if flags.showEmpty { out.append(.emptyState) }
        return out
    }
}

// ── PURE-CORE-BEGIN ──
/// 折叠计数缩写纯核心（fix_expand_count_format
/// _20261203，用户 2026-12-03 定案）：首页时间流
/// 分组折叠态「展开 N 条」的 N 单点格式化，Web
/// countfmt.rs 逐项同义、全仓只此一份。规则：
/// 缩写恒保留 1 位小数（绝不两位）、整数部分最
/// 多 3 位、再大跳下一单位；四舍五入（半进、整
/// 数算术无浮点误差）；单位按语言自动——中文
/// 万/亿、日 万/億、韩 만/억 系（×10⁴ 档、
/// <10000 原样整数），英文 k/M 系（×10³ 档、
/// <1000 原样整数）。跳档一径：某档四舍五入后
/// 整数部分 ≥1000（4 位）即升档重算（999.95k
/// →1.0M、999.9万+→亿）。纯函数无副作用，边
/// 界集由 verify [222] CF222 抽段表驱动实跑锁。
enum ExpandCountCore {
    /// 语言 →（档位表（除数, 后缀）自小到大,
    /// 原样整数上限）。未知码回 zh-CN（底包同源）。
    private static func table(
        _ lang: String
    ) -> (steps: [(Int, String)], plainBelow: Int) {
        switch lang {
        case "zh-TW":
            return ([(1, ""), (10_000, "萬"),
                     (100_000_000, "億"),
                     (1_000_000_000_000, "兆")], 10_000)
        case "ja-JP":
            return ([(1, ""), (10_000, "万"),
                     (100_000_000, "億"),
                     (1_000_000_000_000, "兆")], 10_000)
        case "ko-KR":
            return ([(1, ""), (10_000, "만"),
                     (100_000_000, "억"),
                     (1_000_000_000_000, "조")], 10_000)
        case "en-US":
            return ([(1, ""), (1_000, "k"),
                     (1_000_000, "M"),
                     (1_000_000_000, "B"),
                     (1_000_000_000_000, "T")], 1_000)
        default:
            return ([(1, ""), (10_000, "万"),
                     (100_000_000, "亿"),
                     (1_000_000_000_000, "兆")], 10_000)
        }
    }

    static func format(_ n: Int, lang: String) -> String {
        // 计数无负值，防御性原样返回。
        if n < 0 { return "\(n)" }
        let (steps, plainBelow) = table(lang)
        if n < plainBelow { return "\(n)" }
        // 起始档 = 除数 ≤ n 的最大档（n ≥ 首缩写
        // 档除数恒成立，下限锁在首缩写档）。
        var i = steps.count - 1
        while i > 1 && steps[i].0 > n { i -= 1 }
        // tenths = (n*10 + 除数/2) / 除数（整数
        // 除法 = 四舍五入到 1 位小数）；整数部分
        // ≥1000 即升档重算，最高档无处可升时原
        // 样出（计数域不可达）。
        while true {
            let d = steps[i].0
            let tenths = (n * 10 + d / 2) / d
            if tenths / 10 >= 1000 && i + 1 < steps.count {
                i += 1
                continue
            }
            return "\(tenths / 10).\(tenths % 10)\(steps[i].1)"
        }
    }
}
// ── PURE-CORE-END ──

/// 折叠计数缩写门面：语言取 LangStore 当前生效
/// 码，规则本体在 ExpandCountCore 纯核心。
enum ExpandCount {
    static func format(_ n: Int) -> String {
        ExpandCountCore.format(
            n, lang: LangStore.shared.code)
    }
}

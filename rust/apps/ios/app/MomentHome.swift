// 首页族（上帝文件拆分 B15 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。段 30–36：MemoItem 首页
// 派生扩展 + DinoView + AvatarHolder/AvatarView +
// Notification.Name 扩展 + HomeScrollProbe /
// HomeHeaderMath / ScrollOffsetSanitizer +
// ListView（首页）整段迁出。
import Foundation
import SwiftUI
import UIKit

// ── 首页派生（封面/摘要/相对时间/标签，口径同 Web list） ──
struct ListView: View {
    @ObservedObject var library: Library
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject var weather =
        WeatherService.shared
    // 字体代次观察（fix_home_font_hub_follow）：
    // 首页字号原只剩 SwiftUI 环境 → @ScaledMetric
    // 单通道，根容器嵌套承载下类别变更的送达无
    // 在仓证据（diag_home_system_follow §1 定
    // 性）；改与编辑链同式——观察 FontHub（UIKit
    // 通知直达），epoch 一变整树重演，下方喂点
    // 由 hub 显式 traits 派生、与环境穿透脱钩。
    @ObservedObject private var fontHub = FontHub.shared
    @StateObject var nav = NavState()
    /// 列表多选会话（impl_list_multiselect）：
    /// 模式/勾选集/呈现态住 MultiSelectStore，
    /// 行修饰器与操作栏同读一份。
    @StateObject var multiSelect = MultiSelectStore()
    @StateObject private var groupsCache = GroupsCache()
    /// 归组增量事实盒（D2）：与 groupsCache 同持有
    /// 形态，跨 ListView 值重构存续增量账。
    @StateObject private var groupFactsStore =
        GroupFactsStore()
    /// 首页行帧通道（U5）：行 GeometryReader 回报
    /// （window 坐标），供 home.row 注册面的
    /// frameInWindow 与 P4 home_geometry 探针量
    /// 测；纯存储盒（无 @Published，写不触发重演
    /// 算，与 GroupsCache 同例），键 = memo.id。
    final class RowFrameStore: ObservableObject {
        var frames: [String: CGRect] = [:]
    }
    @StateObject var rowFrameStore =
        RowFrameStore()
    /// 首页行注册对账盒（fix_home_row_registry）：
    /// home.row 注册/注销改由 syncRowRegistry 按
    /// 呈现行集对账单点管辖，本盒只存已管辖行
    /// 的注册 owner（id → UUID）；纯存储盒（无
    /// @Published，与 RowFrameStore 同例）。旧
    /// 制注册/注销挂在行视图的锚点 update/
    /// dismantle 上——即 List 细胞实现/拆卸时
    /// 机：新建行场景窗内未注册、删行条目残留
    /// 成幽灵行且帧永不清（0.9.64 U5 三景 +
    /// home_geometry 探针实跑实证），故废锚点
    /// 制、注册真值源改回呈现行集本身。
    final class RowRegistryStore: ObservableObject {
        var owners: [String: UUID] = [:]
        /// 折叠子列面 owner（fix_scenario_row_
        /// lookup）：home.sublist 注册与行面同一
        /// 对账点管辖（syncRowRegistry），键 =
        /// 子列键（组 id + img/txt）。
        var sublistOwners: [String: UUID] = [:]
    }
    @StateObject var rowRegistryStore =
        RowRegistryStore()
    /// 首页呈现段分段打点盒（fix_delete_crash_
    /// 0981）：只存 List 行阵派生签名的上一值，
    /// listRows 派生时签名真变才记耐久行（P1）；
    /// 纯存储盒（无 @Published，与 RowFrameStore
    /// 同例，写不触发重演算）。
    final class PresentMarkStore: ObservableObject {
        var lastDerivedSig: String?
        /// 上次行阵派生快照（fix_create_
        /// transition_flicker 转场冻结的回读
        /// 面）：非冻结派生每趟回写，冻结期
        /// listRowsDerived 恒回本快照（与
        /// lastDerivedSig 同盒同例，纯存储、
        /// 写不触发重演算）。
        var lastRows: [HomeListRow] = []
        /// 冻结记行去重（audit_diag_decision_
        /// coverage）：每段在飞期只落一行
        /// HOME derive frozen，非冻结派生
        /// 收口时复位。
        var frozeLogged = false
    }
    @StateObject var presentMarkStore =
        PresentMarkStore()
    /// 首页行回查索引盒（fix_home_scroll_perf）：
    /// id → MemoItem 字典随 memosVersion 懒重建，
    /// 把 liveMemo 的每行线性扫消解为 O(1) 查；
    /// 纯存储盒（无 @Published，与 RowFrameStore
    /// 同例，写不触发重演算）。
    final class MemoIndexStore: ObservableObject {
        var version = -1
        var byId: [String: MemoItem] = [:]
    }
    @StateObject var memoIndexStore =
        MemoIndexStore()
    /// 搜索输入焦点 = 搜索胶囊展开态的单一真相
    /// （Web onblur 收起同构）：胶囊开合只由此派
    /// 生，任何让键盘消失的路径（回车 onSubmit、
    /// 滚动收起、离开首页、清除）都经辞焦收敛到
    /// 同一状态，不再有独立的开合标志可脱钩（旧
    /// searchOpen 标志只有清除钮一个关写者，回车
    /// 辞焦后胶囊永停展开态——用户实报）。
    @FocusState var searchFocused: Bool

    /// 归组缓存键：归组的全部输入面——memos/manifest
    /// 版本（Library 写点同步 bump）、搜索命中集、语
    /// 言（组标题经语言包解析，切换即失效）、本地
    /// 日期（audit_perf_data_20261130 R-6：分桶以
    /// 组装时刻的本地日界定，旧键无日期分量——App
    /// 跨午夜不重启且无写操作时今天/昨天桶恒停在
    /// 昨日口径；加日期分量后次日首次求值即重装）。
    struct GroupsKey: Equatable {
        var memos: Int
        var manifest: Int
        var hits: Set<String>?
        var lang: String
        var day: String
        /// 时区偏移（fix_timezone_list_detail）：
        /// 分桶以本地日界定、跨时区本地日串可不变，
        /// 无此分量归组恒停旧时区桶、与详情活算分叉。
        var tz: Int
    }

    /// 本地日期键（归组缓存代际分量）：Calendar
    /// .current 本地日界，与分桶口径同一时区源。
    private static func localDayKey(_ d: Date)
        -> String {
        let c = Calendar.current.dateComponents(
            [.year, .month, .day], from: d)
        return "\(c.year ?? 0)-\(c.month ?? 0)"
            + "-\(c.day ?? 0)"
    }

    /// 归组结果缓存（引用盒，跨 ListView 值重构存续；
    /// @StateObject 持有故须 ObservableObject，与
    /// NavState 同例——无 @Published，纯存储盒）。
    final class GroupsCache: ObservableObject {
        var key: GroupsKey?
        var value: [MemoGroup] = []
    }

    /// 归组增量事实盒（fix_scroll_arch_debt D2）：
    /// 与 GroupsCache 同例的引用盒，装两层增量账——
    /// ① per-memo 桶事实：桶键只由（createdAt、
    /// updatedAt、清单版本、本地日）决定，四者未变
    /// 即命中，归组热路径（搜索逐键、单篇编辑）不
    /// 再逐篇重跑日期分桶；② 组复用账：组 id →
    /// （签名， 组值），签名 = 成员 id 序 + 成员
    /// updatedAt 序 + 清单版本 + 语言——组的值
    /// （分区/标题/清单引用）皆为签名的函数（清单
    /// 内容经版本门、标题经桶键与语言门），签名
    /// 一致即整组复用、只重建受影响组。等价前提：
    /// 备忘内容突变必经 Library persist 刷新
    /// updatedAt（全写点不变量），内容变而
    /// updatedAt 不变不存在。
    final class GroupFactsStore: ObservableObject {
        struct Facts {
            var createdAt: String
            var updatedAt: String
            var manifest: Int
            var dayKey: String
            var tz: Int
            var bucket: String
        }
        var byId: [String: Facts] = [:]
        var groupsById: [String: (sig: GroupSig,
                                  group: MemoGroup)] = [:]
    }

    /// 组复用签名（D2）：见 GroupFactsStore 注释。
    struct GroupSig: Equatable {
        var members: [String]
        var stamps: [String]
        var manifest: Int
        var lang: String
    }
    // 文字大小跟随系统 Dynamic Type（Web 分级是无系统
    // API 时的替代口径，原生走更优路）。喂点派生
    // （fix_home_font_hub_follow）：全数经 FontFactory
    // .scaledSize 以 FontHub 显式 traits 计算——与
    // @ScaledMetric 共用 UIFontMetrics 同一张缩放
    // 表、类别正确时逐值不变；刷新由上方 fontHub
    // 观察驱动，不再押 SwiftUI 环境穿透嵌套承载。
    var groupFontSize: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    var metaFontSize: CGFloat {
        FontFactory.scaledSize(12, style: .body)
    }
    var titleFontScale: CGFloat {
        FontFactory.scaledSize(1.0, style: .body)
    }
    var f44: CGFloat {
        FontFactory.scaledSize(44, style: .largeTitle)
    }
    var f19: CGFloat {
        FontFactory.scaledSize(19, style: .title3)
    }
    var f11: CGFloat {
        FontFactory.scaledSize(11, style: .caption2)
    }
    var f10: CGFloat {
        FontFactory.scaledSize(10, style: .caption2)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革：
    // relativeTo = 被替样式本身，现为派生 style）。
    var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    private var f15: CGFloat {
        FontFactory.scaledSize(15, style: .subheadline)
    }
    var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var f17: CGFloat {
        FontFactory.scaledSize(17, style: .body)
    }
    // 搜索图标喂点（fix_search_capsule_glyph_
    // size 改判，supersede feat_home_b_tuning
    // 的 18/20 自立喂点）：与同面文本同喂一
    // 值——展开面 = 字段文字 f15、触发面 =
    // 触发文字 groupFontSize。推导：Web SVG
    // 的 18/20 是盒边、不是字形尺寸——其字
    // 形主体（圆直径 = 盒 × 16/24）触发面
    // 13.3 / 展开面 12.0，与汉字字形高同量
    // 级（CJK 字形高/字号实测 ≈ 0.92：触发
    // 14 → 12.9、展开 15 → 13.8）；SF 符号
    // 按与同字号文本调和设计（同字号下字形
    // 高 ≈ 汉字字形高，本仓 SetRow 图标与
    // 标题同 f16 同喂为既有同值先例）。旧
    // 法把盒边当字号喂 SF：触发面字形实高
    // ≈ 0.92 × 20 = 18.4 对文本字形高
    // 12.9、大 1.43 倍——用户 2026-11-30
    // 实报「文本比图标小」即此。同喂后两面
    // 字形高恒等、图标与文本同 style 派生、
    // Dynamic Type 全档比值恒定；定盒
    // （CA133）盒边随喂点同行（展开 15 /
    // 触发 14），锁义不变；关系锁 CP138。
    private var searchIconIn: CGFloat {
        f15
    }
    private var searchIconOut: CGFloat {
        groupFontSize
    }

    final class NavState: ObservableObject {
        @Published var dest: Dest?
        /// 设置页打开单点（fix_nav_push_animation）：
        /// 编程式 navigationDestination 写不包
        /// withAnimation 时 SwiftUI 恒以 animated=0
        /// push（NAVTRANS willShow 实证）、进入无
        /// 过渡；返回 dismiss 走 UIKit pop 故有动
        /// 画。全部打开写经本点包系统默认动画，
        /// 与编辑器 UIKit push 口径一致；绑定回写
        /// （pop 后 dest=nil）不经本点。
        func openSettings() {
            withAnimation { dest = .settings }
        }
        /// 编辑器转场宿主（0.9.50 呈现重构）：新建/打
        /// 开/关联打开三路呈现都经它以 UIKit push 承
        /// 载（见 MomentEditorTransition.swift）；导航
        /// 控制器由 EditorNavProbe 在根视图入窗后登记。
        let editorHost = EditorTransitionHost()
        /// 编辑器转场在飞（fix_create_transition_
        /// flicker）：宿主经 onFlightChange 回调写
        /// 入（init 接线），groups/listRows 两派生
        /// 点据此冻结——在飞期间恒回上次快照，库
        /// 变更的呈现统一推到转场落定后一趟（见
        /// 两派生点注与宿主在飞发布注）。
        @Published var editorFlight = false

        init() {
            editorHost.onFlightChange = {
                [weak self] f in
                self?.editorFlight = f
            }
        }
        @Published var query = ""
        /// 搜索胶囊收起来源（Diag 归因，纯记账不发
        /// 布）：程序化辞焦前由发起方写明（submit/
        /// clear/nav），系统侧辞焦（滚动收起等）走
        /// 默认 system；胶囊状态本体不存于此——由
        /// ListView 的 @FocusState 单一派生（见
        /// searchCapsule 与 fix_home_search_layout）。
        var searchCloseSrc = "system"
        @Published var expandedKeys: Set<String> = []
        /// 距顶滚动量（页眉紧凑进度 compactP 的唯一
        /// 输入）：独立对象 HomeScrollOffset 持有
        /// （fix_home_scroll_perf 订阅粒度根治：滚动
        /// 送达只重演观察它的页眉子树，不再经本对象
        /// 的 @Published 扇出到 ListView 全 body）；
        /// 写入路径不变——HomeScrollProbe 直读承载
        /// 滚动视图的 contentOffset +
        /// adjustedContentInset（fix_home_
        /// regressions_0957 替代旧基线捕获制——基线
        /// 字段 firstRowMinY 已退役删除，零残留）。
        let scroll = HomeScrollOffset()
        /// 首页宽屏网格形态（Web 口径自带判定：宽≥768
        /// 或横屏且高≤560，与编辑页宽屏判定不同）。
        @Published var homeWide = false
        @Published var homeCols = 3
        /// 手机横屏紧凑页眉（高≤560 横屏）：页眉
        /// 与网格顶占位同消费此单点，防两处分叉。
        @Published var homeCompact = false
        /// 首页容器实测宽（≥1280 页眉同轴约束用，
        /// C-A4；0 = 未量测、页眉回退 20）。
        @Published var homeW: CGFloat = 0
    }

    /// 栈内目的地（0.9.50 起只剩设置）：编辑器呈现已
    /// 移交 EditorTransitionHost 的 UIKit push，旧
    /// .editor 目的地退役删除（零残留）。
    enum Dest: Identifiable {
        case settings
        var id: String { "settings" }
    }

    var visibleMemos: [MemoItem] {
        guard let hits = library.searchHits else {
            return library.memos
        }
        return library.memos.filter { hits.contains($0.id) }
    }

    struct MemoGroup: Identifiable {
        let id: String
        let title: String
        let memos: [MemoItem]
        // 附件清单名表/MIME 表（组装时由 ListView
        // 注入，图文卡判定按清单判图需要：名兜底、
        // MIME 优先）。
        let manifestNames: [String: String]
        let manifestTypes: [String: String]
        // 图/文分区在组装时一次算清（存量属性）：
        // 此前 images/texts 为计算属性，ListView
        // 每次 body 求值对每组各访问两次（sublist
        // 实参 + isEmpty 检查），每次访问都对全组
        // 备忘重跑 hasImageShape（块扫描 + hasCover
        // 全树探针）——单次 body 即 4 趟全库节点遍
        // 历，且新建点按的同一轮更新里正撞上（转
        // 场首帧前的主线程长尾，见 fix_new_note_
        // transition）。分区口径与原计算属性逐项
        // 等价（同谓词、同序）。
        let images: [MemoItem]
        let texts: [MemoItem]

        init(id: String, title: String,
             memos: [MemoItem],
             manifestNames: [String: String],
             manifestTypes: [String: String]) {
            self.id = id
            self.title = title
            self.memos = memos
            self.manifestNames = manifestNames
            self.manifestTypes = manifestTypes
            var imgs: [MemoItem] = []
            var txts: [MemoItem] = []
            for m in memos {
                if m.hasImageShape(names: manifestNames,
                                   types: manifestTypes) {
                    imgs.append(m)
                } else {
                    txts.append(m)
                }
            }
            images = imgs
            texts = txts
        }
    }

    /// 归组（0.9.48 根治 S1 的趟基数）：按输入版本读
    /// 缓存——body 每趟重演算时版本未变直接回缓存，
    /// 不再逐篇重跑日期解析与封面探针；版本一变才
    /// 整组重装一趟（assembleGroups）。旧实现是 body
    /// 内计算属性：转场窗内点按发布与头像缓存发布
    /// 各引爆一趟全库重算（T2/T7，第二轮排查定案）。
    var groups: [MemoGroup] {
        // 转场冻结（fix_create_transition_
        // flicker）：编辑器 push 在飞期间恒回上
        // 次归组快照——在飞期的库变更（新建入
        // 列/编辑落盘/桥写）待落定后下一趟统一
        // 呈现，不在转场窗内引爆归组与 List 差
        // 分（0.9.97 真机实证：新建回合归组在
        // dest 后 6ms 落、窗内细胞换挂致封面
        // 闪）。从未归组过（key 为 nil）不冻结、
        // 照常首算。
        if nav.editorFlight, groupsCache.key != nil {
            if !presentMarkStore.frozeLogged {
                presentMarkStore.frozeLogged = true
                DiagLog.shared.log(.trace,
                    "HOME derive frozen src=flight")
            }
            return groupsCache.value
        }
        let key = GroupsKey(
            memos: library.memosVersion,
            manifest: library.manifestVersion,
            hits: library.searchHits,
            lang: langStore.code,
            day: Self.localDayKey(Date()),
            tz: Fmt.tzOffsetKey)
        if groupsCache.key == key {
            return groupsCache.value
        }
        let t0 = CFAbsoluteTimeGetCurrent()
        let value = assembleGroups()
        if library.createTraceActive {
            let ms = Int((CFAbsoluteTimeGetCurrent()
                - t0) * 1000)
            library.createTraceListPasses += 1
            library.createTraceListMs += ms
            DiagLog.shared.log(.trace,
                "CREATE listpass "
                + "n=\(library.createTraceListPasses) "
                + "ms=\(ms)")
        }
        groupsCache.key = key
        groupsCache.value = value
        return value
    }

    /// 归组按 createdAt（Web 口径）：置顶/今天/昨天/过去
    /// 7天/过去30天/{m}月（同年）/{y}年（跨年）。
    /// 分桶键（D2 抽共用）：归组键与语言无关（组
    /// id / 展开键在语言切换前后稳定），标题在组
    /// 装时经语言包解析。本体自原 assembleGroups
    /// 局部 bucket 逐字迁出——事实缓存与组装扫描
    /// 共用此单点，桶口径无第二实现。
    private func groupBucketKey(_ d: Date, now: Date,
                                cal: Calendar) -> String {
        let days = cal.dateComponents(
            [.day], from: cal.startOfDay(for: d),
            to: cal.startOfDay(for: now)).day ?? 999
        if days <= 0 { return "today" }
        if days == 1 { return "yesterday" }
        // 边界含端点（H1）：Web section_label 与
        // 归档原版两真源同为 diff ≤7 入「过去
        // 7天」、≤30 入「过去30天」；此前 <7/<30
        // 把恰 7/30 天整的备忘错分下一档。
        if days <= 7 { return "week" }
        if days <= 30 { return "month" }
        let y = cal.component(.year, from: d)
        if y == cal.component(.year, from: now) {
            return "m-\(cal.component(.month, from: d))"
        }
        return "y-\(y)"
    }

    private func assembleGroups() -> [MemoGroup] {
        // 增量归组（fix_scroll_arch_debt D2）：
        // GroupsKey 门未变时本函数根本不被调用
        // （getter 命中缓存）；被调用时（搜索逐键、
        // 单篇编辑等）旧实现全量重装——逐篇重跑
        // 分桶 + 逐组重跑 MemoGroup.init（内含逐
        // 篇封面探针）。现两层增量：桶走 per-memo
        // 事实缓存（内容键未变即命中）、组走签名
        // 复用（成员与版本签名未变即整组复用，
        // init 不重跑）——只动受影响组，组序/组
        // 内序/分区由构造保持逐值不变（组复用值
        // 与同输入新建值恒等：MemoGroup 为不可变
        // 值、其全部派生输入被签名覆盖）。
        let t0 = CFAbsoluteTimeGetCurrent()
        let manifestNames = library.attachmentNames
        let manifestTypes = library.attachmentTypes
        let manifestV = library.manifestVersion
        let lang = langStore.code
        let dayKey = Self.localDayKey(Date())
        let now = Date()
        let cal = Calendar.current
        var factsHit = 0
        var factsMiss = 0
        var groupsReused = 0
        var groupsBuilt = 0
        // 事实账防膨胀：已删篇的事实在账面超库量
        // 两倍时按现行 id 集修剪（罕见路径）。
        if groupFactsStore.byId.count
            > library.memos.count * 2 + 16 {
            let live = Set(library.memos.map(\.id))
            groupFactsStore.byId = groupFactsStore.byId
                .filter { live.contains($0.key) }
        }
        func facts(of m: MemoItem)
            -> GroupFactsStore.Facts {
            if let f = groupFactsStore.byId[m.id],
               f.createdAt == m.createdAt,
               f.updatedAt == m.updatedAt,
               f.manifest == manifestV,
               f.dayKey == dayKey,
               f.tz == Fmt.tzOffsetKey {
                factsHit += 1
                return f
            }
            factsMiss += 1
            let f = GroupFactsStore.Facts(
                createdAt: m.createdAt,
                updatedAt: m.updatedAt,
                manifest: manifestV,
                dayKey: dayKey,
                tz: Fmt.tzOffsetKey,
                bucket: groupBucketKey(m.bucketDate,
                                       now: now, cal: cal))
            groupFactsStore.byId[m.id] = f
            return f
        }
        func group(id: String, title: String,
                   memos: [MemoItem]) -> MemoGroup {
            let sig = GroupSig(
                members: memos.map(\.id),
                stamps: memos.map(\.updatedAt),
                manifest: manifestV, lang: lang)
            if let cached = groupFactsStore
                .groupsById[id], cached.sig == sig {
                groupsReused += 1
                return cached.group
            }
            groupsBuilt += 1
            let g = MemoGroup(
                id: id, title: title, memos: memos,
                manifestNames: manifestNames,
                manifestTypes: manifestTypes)
            groupFactsStore.groupsById[id] = (sig, g)
            return g
        }
        func bucketTitle(_ key: String) -> String {
            switch key {
            case "today": return Lang.t("group.today")
            case "yesterday":
                return Lang.t("group.yesterday")
            case "week": return Lang.t("group.week")
            case "month": return Lang.t("group.month")
            default:
                if key.hasPrefix("m-") {
                    return Lang.tf(
                        "group.month_of_year",
                        ["m": String(key.dropFirst(2))])
                }
                return Lang.tf(
                    "group.year",
                    ["y": String(key.dropFirst(2))])
            }
        }
        let pinned = visibleMemos.filter { $0.pinned }
        let rest = visibleMemos.filter { !$0.pinned }
        var out: [MemoGroup] = []
        if !pinned.isEmpty {
            out.append(group(
                id: "pinned",
                title: Lang.t("group.pinned"),
                memos: pinned))
        }
        // 组序 = 扫描遇见序（审计二轮小差 6）：Web
        // build_groups 按标签遇见序成组、归档
        // groupedItems 同口径。rest 沿库序（置顶
        // 在前、其余 updatedAt 倒序）扫描，桶按首
        // 次遇见的先后成序——常态下与时序桶序一
        // 致；编辑旧篇时其 createdAt 桶随扫描位被
        // 顶到前面，与两真源一致。此前固定桶序在
        // 该场景分叉。
        var byBucket: [String: [MemoItem]] = [:]
        var names: [String] = []
        for m in rest {
            let b = facts(of: m).bucket
            if byBucket[b] == nil { names.append(b) }
            byBucket[b, default: []].append(m)
        }
        for name in names {
            if let g = byBucket[name], !g.isEmpty {
                out.append(group(
                    id: name, title: bucketTitle(name),
                    memos: g))
            }
        }
        // 量测行（D2 判读面）：有真实重算（事实未
        // 命中或组重建）或耗时 ≥2ms 才记——搜索逐
        // 键的全复用装配不刷屏；场景增量步以行内
        // facts/groups 计数判读增量性。
        let ms = (CFAbsoluteTimeGetCurrent() - t0) * 1000
        if factsMiss > 0 || groupsBuilt > 0 || ms >= 2 {
            DiagLog.shared.log(.trace,
                "HOME groups assemble ms=\(Int(ms)) "
                + "facts=\(factsHit)/\(factsMiss) "
                + "groups=\(groupsReused)/\(out.count)")
        }
        return out
    }

    // 首页形态对齐 Web 原版：自定义页眉（右上玻璃动作钮 +
    // 34/800 大标题）+ 玻璃搜索胶囊 + 新建卡 + 分组胶囊卡。
    // 滚动/左滑用原生 List（无 Section，梯子定案禁区）。
    var body: some View {
        // 渲染探针（fix_i18n_live_refresh）：首组
        // 头本帧渲染串入账（宽窄两布局同源同值，
        // 组头 Text 恒渲 group.title 本值）。
        RenderedLangProbe.record(
            "home.firstGroupTitle",
            groups.first?.title ?? "")
        return NavigationStack {
            ZStack(alignment: .top) {
                if nav.homeWide {
                    gridHome
                } else {
                List {
                    // 行阵单点渲染（fix_single_
                    // delete_crash）：行集由派生
                    // 核心 HomeRows.listRows 一趟
                    // 算清（结构行 + 卡行同阵、
                    // 身份显式唯一），本 List 只
                    // 以单一 ForEach 平铺渲染——
                    // 旧形态「ForEach(组) ×
                    // ForEach(子列) × 静态兄弟
                    // 行」三层嵌套即席拼装退役：
                    // 两次真机删除死亡（2026-
                    // 11-29 连删 / 2026-11-30 单
                    // 删）同死于行移除的呈现同步
                    // 窗，差分面收敛为一趟平铺
                    // diff；行视图本体逐项复用既
                    // 有构造件（listRowView 分
                    // 发），度量/序/提示逐项不变。
                    ForEach(listRows) { row in
                        listRowView(row)
                    }
                }
                // 最小行高归零（fix_home_spacer_
                // minrow）：List 的 defaultMinList-
                // RowHeight（名义 44、随 Dynamic
                // Type 缩放，真机 ≈52.4）会把一切
                // 矮行槽钳到该值——0.9.68 真机实
                // 测（桥 home_geometry 探针 + 用
                // 户截图同组对读）：组内图/文间隔
                // 行设计 6 被钳成 52.47（卡到卡
                // 58.47 ≠ F30-14 账面 12）、组头
                // 行 45.5 被钳成 ≈52.3（跨组
                // 58.33 ≠ 账面 51.5）、底部留白
                // 行 17 被钳成 52.47（末卡下
                // ≈55.5 ≠ C-A8 账面 20）、notice/
                // 横幅行同钳。本 List 全行高均由
                // insets + 内容显式合成（F30-13
                // 零默认依赖），最小行高是唯一未
                // 声明的系统默认——在此单点归
                // 零，全行按设计高落位；锁 verify
                // F30-25，定因与全行对账见
                // docs/reports/fix_home_spacer_
                // minrow.md。
                .environment(\.defaultMinListRowHeight, 0)
                .listStyle(.plain)
                .scrollDismissesKeyboard(.interactively)
                .scrollContentBackground(.hidden)
                }
                HomeFloatingHeader(
                    nav: nav,
                    library: library,
                    scroll: nav.scroll,
                    searchFocused: $searchFocused,
                    onResignSearch: { resignSearch() },
                    onActivateSearch: { activateSearch() })
                // 撤销 toast 呈现面（feat_recycle_
                // bin）：绑 undoToastId 呈现态而非待
                // 删集——集是持久状态（回收页），
                // toast 只是软删后短时的纯反馈 + 快
                // 捷撤销，退场不带动任何删除状态。
                // toast 动画作用域（fix_delete_
                // crash_0981）：进出场动画只挂本
                // toast 子树——旧形态 .animation
                // 挂在根 ZStack 上、以 undoToastId
                // 为值，删除同周期内 List 的行移
                // 除也被这支 spring 捕获进同一支
                // 显式动画事务（呈现复合周期的放
                // 大器）；收口后 List 的 diff 不再
                // 被 toast 的动画值驱动，toast 自
                // 身的 220ms 弹簧上滑 + 淡入口径
                // （transition 在 undoToast 本体）
                // 由本动画值原样提供、逐值不变。
                Group {
                    if library.undoToastId != nil {
                        undoToast
                            .frame(maxWidth: .infinity,
                                   maxHeight: .infinity,
                                   alignment: .bottom)
                    }
                }
                .animation(.spring(response: 0.28,
                                   dampingFraction: 0.86),
                           value: library.undoToastId ?? "")
                // 多选操作栏呈现面（impl_list_
                // multiselect）：绑 multiSelect.
                // active——栏是多选模式的瞬时呈现，
                // 勾选集是会话状态，两者分开（与撤
                // 销 toast 同纪律）；动画作用域只挂
                // 本栏子树（同 toast 的作用域教训，
                // 不驱动 List diff）。导出面板与分
                // 享面挂本 Group（恒在树，呈现由
                // store 态驱动）。
                Group {
                    if multiSelect.active {
                        multiSelectBar
                            .frame(maxWidth: .infinity,
                                   maxHeight: .infinity,
                                   alignment: .bottom)
                    }
                }
                .animation(.spring(response: 0.28,
                                   dampingFraction: 0.86),
                           value: multiSelect.active)
                .sheet(isPresented:
                        multiExportSheetPresented) {
                    multiExportSheet
                }
                .sheet(item: $multiSelect.shareItem) {
                    item in
                    ShareSheet(
                        url: item.url,
                        previewTitle: item.previewTitle,
                        previewImage: item.previewImage)
                }
            }
            // 自检驱动注册（U5）：首页根面——状态
            // 读（搜索/命中/紧凑派生/目的地/空态/
            // 待删）与动作同体（focusSearch =
            // activateSearch 具名入口、setText =
            // 搜索字段 Binding 的 set 同式、行动作
            // 见 home.row）；closeDest 为导航绑定
            // 写（系统返回的等价写面，非业务动作）。
            .background(UITestAnchor(
                providesFrame: false) {
                UITestSurfaceEntry(
                    id: "home.view", kind: "page",
                    instance: "-",
                    actions: [
                        "focusSearch": { _ in
                            activateSearch()
                        },
                        "blurSearch": { _ in
                            nav.searchCloseSrc = "system"
                            searchFocused = false
                        },
                        "submitSearch": { _ in
                            nav.searchCloseSrc = "submit"
                            searchFocused = false
                        },
                        "tapAvatar": { _ in
                            resignSearch()
                            nav.openSettings()
                        },
                        "closeDest": { _ in
                            nav.dest = nil
                        },
                        "undoDelete": { _ in
                            library.undoDeletion()
                        },
                        // 多选桥面（impl_list_multi-
                        // select 场景驱动面）：删除/
                        // 退出经 ListView 同名用户路
                        // 径；导出经 runMultiExport 同
                        // 链——桥动作只收数值参数，格
                        // 式×打包以两个具名动作定格
                        // （ZIP-MD / 合并-HTML，场景
                        // 验管线而非格式矩阵，矩阵归
                        // verify 宿主表），产物清单经
                        // multiManifest 状态回读对账。
                        "multiDelete": { _ in
                            multiDelete()
                        },
                        "multiExit": { _ in
                            exitMultiSelect()
                        },
                        "multiExportZip": { _ in
                            multiSelect.format = "md"
                            runMultiExport(
                                package: .zip)
                        },
                        "multiExportMerge": { _ in
                            multiSelect.format = "html"
                            runMultiExport(
                                package: .merge)
                        },
                    ],
                    state: [
                        // 首组头渲染回读（fix_i18n_
                        // live_refresh）：探针本帧渲
                        // 染值，语言切换场景对账用。
                        "firstGroupTitleRendered": {
                            RenderedLangProbe.read(
                                "home.firstGroupTitle")
                        },
                        "query": { nav.query },
                        "searchFocused": {
                            searchFocused
                                ? "true" : "false"
                        },
                        "hitsActive": {
                            library.searchHits != nil
                                ? "true" : "false"
                        },
                        "hitsCount": {
                            library.searchHits.map {
                                "\($0.count)"
                            } ?? ""
                        },
                        "visibleCount": {
                            "\(visibleMemos.count)"
                        },
                        "totalCount": {
                            "\(library.memos.count)"
                        },
                        "compactP": {
                            "\(HomeHeaderMath.compactP(forOffset: nav.scroll.offset))"
                        },
                        "scrollOffset": {
                            "\(nav.scroll.offset)"
                        },
                        "wide": {
                            nav.homeWide
                                ? "true" : "false"
                        },
                        "cols": { "\(nav.homeCols)" },
                        "dest": { nav.dest?.id ?? "" },
                        "avatarShown": { "true" },
                        "emptyShown": {
                            (visibleMemos.isEmpty
                             && library.searchHits != nil)
                                ? "true" : "false"
                        },
                        "emptyLibrary": {
                            library.memos.isEmpty
                                ? "true" : "false"
                        },
                        "pendingDeletionId": {
                            library.pendingDeletion?.id
                                ?? ""
                        },
                        // 多选态回读（impl_list_multi-
                        // select 场景断言面）：模式在
                        // 位/实存勾选数/最近导出清单。
                        "multiActive": {
                            multiSelect.active
                                ? "true" : "false"
                        },
                        "multiCount": {
                            "\(multiSelectedMemos.count)"
                        },
                        "multiManifest": {
                            multiSelect.lastManifest
                        },
                        "readOnly": {
                            library.isReadOnly
                                ? "true" : "false"
                        },
                        "noticeShown": {
                            !library.notice.isEmpty
                                ? "true" : "false"
                        },
                        // 天气呈现判读（diag_gaps_
                        // fill）：呈现态/数据新旧/
                        // 失败 reason 三键，派生单
                        // 点在 WeatherService
                        // （presentState/present-
                        // Stale/lastFailReason），
                        // 只报状态不报内容；与
                        // WEATHER present 记行成
                        // 对判读。
                        "weather": { weather.presentState },
                        "weatherStale": {
                            weather.presentStale.map {
                                $0 ? "true" : "false"
                            } ?? ""
                        },
                        "weatherFail": {
                            weather.lastFailReason ?? ""
                        },
                    ],
                    setText: { q in
                        nav.query = q
                        library.search(q)
                    })
            })
            // 行注册对账触发（fix_home_row_
            // registry）：在位即对账一次，其后呈
            // 现行集签名一变即对账（签名 = 呈现
            // 行 id/形态/判图串，见 rowSyncSigna-
            // ture）；离场全注销。注册真值不经
            // 行视图生命周期。
            .onAppear {
                syncRowRegistry()
                consumeSystemNoteRequests()
            }
            .onReceive(NotificationCenter.default
                .publisher(for: SystemNoteBridge
                    .requestNotification)) { _ in
                consumeSystemNoteRequests()
            }
            .onChange(of: rowSyncSignature) { _ in
                syncRowRegistry()
            }
            .onDisappear { clearRowRegistry() }
            // 搜索胶囊状态迁移打点（展开/回缩各一
            // 行、回缩带来源）：供桥 diag_tail 复核
            // 「键盘消失 ⇒ 胶囊回缩」的同源关系。
            .onChange(of: searchFocused) { open in
                if open {
                    DiagLog.shared.log(.trace,
                        "APP search capsule open")
                } else {
                    DiagLog.shared.log(.trace,
                        "APP search capsule close src="
                        + nav.searchCloseSrc)
                    nav.searchCloseSrc = "system"
                }
            }
            // 页眉紧凑态迁移打点两钩（APP home
            // compact / compactband）已随页眉迁入
            // HomeFloatingHeader（fix_home_scroll_
            // perf）：其观察值 compactP 只在页眉树
            // 内随滚动变化，钩挂点随迁、行文不变。
            .overlay {
                // 首页宽屏判定量测（Web 口径）：宽≥768
                // 或横屏且高≤560 进网格；列数 ≥1100 四列。
                GeometryReader { geo in
                    Color.clear
                        .onAppear { syncHomeSize(geo.size) }
                        .onChange(of: geo.size) { s in
                            syncHomeSize(s)
                        }
                }
                .allowsHitTesting(false)
            }
            .background(T.bg)
            // 转场宿主的导航控制器登记（0.9.50）：探针
            // 入窗后沿响应链找到本 NavigationStack 的
            // UINavigationController 交给宿主，此后编
            // 辑器呈现由宿主以 UIKit push 承载。
            .background(EditorNavProbe { nc in
                nav.editorHost.attach(navController: nc)
                // 桥导航通道接线（U0 地基，与 attach
                // 同点位、幂等）：桥侧经通道请求开/关
                // 编辑器，走宿主 pushEditor 正规路径；
                // 安全模式下本视图不构建、通道恒未接线。
                BridgeNavigationChannel.shared.wire(
                    host: nav.editorHost,
                    library: library) { item in
                    openLinkedMemo(item)
                }
                // 在席边界辞焦接线（fix_home_regres-
                // sions_0957，与上同点位、幂等覆盖）：
                // 编辑器会话开始（seat 是手指/桥/关联
                // 全部呈现路径的单点）即收敛搜索焦
                // 点——桥路径直调宿主 push、不经首页
                // 各辞焦点，焦点若残存于编辑器之下，
                // 返回时被 SwiftUI 焦点系统重新施加、
                // 首页无点按自弹键盘（S1）。不变量在
                // 会话边界收口，不逐路径补辞焦。
                EditorSeatRegistry.shared.onSeatChange = {
                    seated in
                    if seated { resignSearch(src: "seat") }
                }
            })
            // 首页滚动探针接线（fix_home_regres-
            // sions_0957）：距顶滚动量直读滚动视图
            // 真值写 nav.scroll.offset（compactP 唯
            // 一输入），见 HomeScrollProbe。
            .background(HomeScrollProbe { d in
                noteHomeScrolled(d)
            })
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: Binding(
                get: { nav.dest != nil },
                set: { if !$0 { nav.dest = nil } })) {
                switch nav.dest {
                case .settings:
                    SettingsView(library: library)
                case nil:
                    EmptyView()
                }
            }
            .onAppear {
                Library.markScene(LaunchStep.sceneHome)
                library.markFirstFrame()
                if library.memos.isEmpty { library.load() }
                // S13 guard 点：指令点名天气自动刷新
                // 即跳过（天气块走既有缓存/手动刷新）。
                if OpsDirectives.cached().isDisabled(
                    OpsStep.weatherRefresh) {
                    DiagLog.shared.logOnce(
                        "ops-skip-weather", .info,
                        "OPS skip step="
                        + OpsStep.weatherRefresh)
                } else {
                    WeatherService.shared.refreshIfNeeded()
                }
                #if MOMENT_SIM_SCREENSHOTS
                simScreenshotScene()
                #endif
            }
        }
    }

}

#if MOMENT_SIM_SCREENSHOTS
/// 模拟器截图 harness（Actions 优先级2机位出图，
/// 2026-12-10）：仅 sim 构建定义 MOMENT_SIM_
/// SCREENSHOTS 时编入，生产包零残留。启动参数
/// -momentScene <name> 驱动既有导航漏斗落到目标
/// 面，workflow 等待后 simctl screenshot。
enum SimScene {
    static var current: String {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-momentScene"),
              i + 1 < a.count else { return "home" }
        return a[i + 1]
    }
}

extension ListView {
    func simScreenshotScene() {
        let scene = SimScene.current
        guard scene != "home" else { return }
        // 等开屏地板+开库种子落定再导航（有界重试）。
        func attempt(_ left: Int) {
            guard left > 0 else { return }
            if library.memos.isEmpty {
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 1) {
                    attempt(left - 1)
                }
                return
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 2.5) {
                switch scene {
                case "editor-mix":
                    if let m = library.memos.first(
                        where: { $0.id == "demo_mix" }) {
                        openMemo(m)
                    }
                case "headings", "caret-blank":
                    openVerifyScene(scene)
                case "home-many":
                    openHomeManyScene()
                case "empty-code", "empty-code-edit":
                    openEmptyCodeScene(scene)
                case "code-chain-insert",
                     "code-chain-input",
                     "code-chain-preview",
                     "code-chain-reedit":
                    openCodeChainScene(scene)
                case "recycle":
                    for m in library.memos.prefix(2) {
                        library.softRemove(m)
                    }
                    nav.openSettings()
                default:
                    if scene.hasPrefix("faces-") {
                        openFacesScene(
                            String(scene.dropFirst(6)))
                    }
                }
            }
        }
        attempt(15)
    }

    /// 首页满笔记场景：内存注入 18 篇今日文本
    /// 笔记并展开子列，横屏 3 列网格填充判读。
    /// 不落库（直插 memos 不 persist）。
    private func openHomeManyScene() {
        let titles = ["周末小旅行计划", "装修踩坑清单",
            "读书摘录", "会议纪要", "购物清单",
            "灵感碎片", "工作复盘", "旅行照片说明",
            "菜谱收藏", "健身计划", "学习笔记",
            "项目想法", "生日提醒", "影评随记",
            "城市漫步", "代码片段", "年度目标",
            "随手记"]
        let now = Date()
        var items: [MemoItem] = []
        for (i, t) in titles.enumerated() {
            let ts = Clock.iso(now.addingTimeInterval(
                -Double(i) * 600))
            items.append(MemoItem(
                id: "sim-many-\(i)", title: t,
                pinned: true, createdAt: ts,
                updatedAt: ts,
                blocks: [BlockState(node: [
                    "id": "sim-many-b-\(i)",
                    "type": "paragraph",
                    "children": [[
                        "text": t + "的正文摘要，"
                            + "用于首页卡面填充判读。"]],
                ])]))
        }
        library.memos = items + library.memos
        library.touchMemos()
        for g in groups {
            nav.expandedKeys.insert("\(g.id)-txt")
            nav.expandedKeys.insert("\(g.id)-img")
        }
        // 横屏首屏新建方卡占高，滚至笔记网格区
        // 再截图（判读 3 列填充）。
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1.5) {
            func find(_ v: UIView) -> UIScrollView? {
                if let sv = v as? UIScrollView,
                   !(v is UITextView) { return sv }
                for c in v.subviews {
                    if let r = find(c) { return r }
                }
                return nil
            }
            for w in UIApplication.shared.windows {
                if let sv = find(w) {
                    sv.setContentOffset(
                        CGPoint(x: 0, y: 360),
                        animated: false)
                    break
                }
            }
        }
    }

    /// 验证场景（2026-12-10 严格27确认）：
    /// headings=标题三档渲染间距；caret-blank=
    /// 首块空段落初始落焦看空行光标高。内存篇。
    private func openVerifyScene(_ scene: String) {
        let texts = scene == "headings"
            ? ["# the", "", "## the", "",
               "### The", "",
               "标题三档下方正文对照行。"]
            : ["", "空行光标对照正文行。"]
        let blocks = texts.enumerated().map { i, t in
            BlockState(node: [
                "id": "sim-verify-\(i)",
                "type": "paragraph",
                "children": [["text": t]],
            ])
        }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-verify", title: scene,
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        ed.wantsInitialFocus = scene == "caret-blank"
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
    }

    /// 编辑面四型场景：目标型置首块并初始落焦进
    /// 编辑面，其余三型+标题/正文在下作预览面与
    /// 标题留白对照。内存构造篇，不落库。
    private func openFacesScene(_ target: String) {
        let texts: [(String, String)] = [
            ("formula", "$$\nE = mc^2 + 320\n$$"),
            ("code",
             "```swift\nlet total = 320 + 450\n"
             + "print(total)\n```"),
            ("quote",
             "> 旅行不是赶路，是把日子过成"
             + "值得回看的样子。"),
            ("callout",
             "> [!TIP] 提前一天把行李装好，"
             + "身份证和充电器放随身包。"),
        ]
        var ordered = texts.filter { $0.0 == target }
        ordered += texts.filter { $0.0 != target }
        var blocks: [BlockState] = []
        for (i, t) in ordered.enumerated() {
            blocks.append(BlockState(node: [
                "id": "sim-face-\(i)",
                "type": "paragraph",
                "children": [["text": t.1]],
            ]))
            if i == 0 {
                blocks.append(BlockState(node: [
                    "id": "sim-face-h",
                    "type": "paragraph",
                    "children": [["text": "## 出发前"]],
                ]))
                blocks.append(BlockState(node: [
                    "id": "sim-face-p",
                    "type": "paragraph",
                    "children": [[
                        "text": "标题与正文之间的"
                            + "留白对照行。"]],
                ]))
            }
        }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-faces", title: "编辑面四型",
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        ed.wantsInitialFocus = true
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
    }

    /// 空代码再编辑场景（2026-12-10 真机圈红
    /// 补量测）：空围栏渲染态置首段下，状态行
    /// 写回 branch/editing/pressing 与段帧宽。
    /// empty-code=预览态置 pressingId 显充能带
    /// （判同宽无灰椭圆）；empty-code-edit=预览
    /// 落定后经 beginMdEdit 点按入口进编辑态
    /// （判不卡住、编辑面同宽）。内存篇。
    private func openEmptyCodeScene(_ scene: String) {
        let texts = [
            "## SIM empty-code 待量测",
            "```\n\n```",
            "空代码下方正文对照行，充能带不得满宽罩面。",
        ]
        let blocks = texts.enumerated().map { i, t in
            BlockState(node: [
                "id": "sim-emptycode-\(i)",
                "type": "paragraph",
                "children": [[ "text": t ]],
            ])
        }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-emptycode", title: scene,
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        let code = blocks[1]
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 3) {
            if scene == "empty-code" {
                ed.pressingId = code.id
            } else {
                ed.beginMdEdit(code)
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1.5) {
                var seg = "seg=nil"
                if let tv = ed.tvForBlock(code.id),
                   let rc = tv.delegate
                       as? RunCoordinator,
                   let f = rc.segmentFrames[code.id] {
                    seg = "tvW=\(Int(tv.bounds.width))"
                        + " segX=\(Int(f.minX))"
                        + " segW=\(Int(f.width))"
                        + " segH=\(Int(f.height))"
                }
                blocks[0].text = "## SIM branch="
                    + ed.mdBranch(for: code)
                    + " editing="
                    + (ed.editingBlockId ?? "nil")
                    + " pressing="
                    + (ed.pressingId ?? "nil")
                    + " " + seg
                DiagLog.shared.log(.info,
                    "SIM empty-code " + blocks[0].text)
            }
        }
    }

    /// 代码全链路场景（2026-12-10 用户令正常
    /// 走一遍）：空段喂「/」→ applySlash 代码
    /// 项插入空围栏编辑态 → 委托链键入两行
    /// 代码 → commitMdEdit 完成渲染预览 →
    /// beginMdEdit 再点进编辑。四场景各跑链
    /// 至该阶段停住截图，状态行写回
    /// branch/editing/文本/段帧。内存篇。
    private func openCodeChainScene(_ scene: String) {
        let stage = String(scene.dropFirst(11))
        let texts = [
            "## SIM code-chain 待量测",
            "上行正文对照，面顶距量此行。",
            "",
            "代码下方正文对照行。",
        ]
        let blocks = texts.enumerated().map { i, t in
            BlockState(node: [
                "id": "sim-chain-\(i)",
                "type": "paragraph",
                "children": [[ "text": t ]],
            ])
        }
        let now = Clock.isoNow()
        let item = MemoItem(
            id: "sim-chain", title: scene,
            pinned: false, createdAt: now,
            updatedAt: now, blocks: blocks)
        let ed = EditorModel(item: item,
                             library: library)
        ed.wantsInitialFocus = true
        nav.editorHost.pushEditor(ed, kind: "open") {
            item in openLinkedMemo(item)
        }
        let code = blocks[2]
        func status() {
            var seg = "seg=nil"
            if let tv = ed.tvForBlock(code.id),
               let rc = tv.delegate
                   as? RunCoordinator,
               let f = rc.segmentFrames[code.id] {
                seg = "tvW=\(Int(tv.bounds.width))"
                    + " segX=\(Int(f.minX))"
                    + " segW=\(Int(f.width))"
                    + " segH=\(Int(f.height))"
            }
            let flat = code.text.replacingOccurrences(
                of: "\n", with: "⏎")
            let sel = ed.tvForBlock(code.id)?
                .selectedRange.location ?? -1
            let st = "## SIM \(stage) branch="
                + ed.mdBranch(for: code)
                + " kind=" + ed.mdKind(for: code)
                + " editing="
                + (ed.editingBlockId ?? "nil")
                + " slash="
                + (ed.slashBlockId ?? "nil")
                + " sel=\(sel) " + seg
                + " text=" + flat
            blocks[0].text = st
            blocks[0].node = [
                "id": blocks[0].id,
                "type": "paragraph",
                "children": [["text": st]],
            ]
            blocks[0].nodeVersion += 1
            DiagLog.shared.log(.info,
                "SIM code-chain " + blocks[0].text)
        }
        func type(_ s: String) {
            guard let tv = ed.tvForBlock(code.id),
                  let del = tv.delegate else { return }
            _ = tv.becomeFirstResponder()
            let range = tv.selectedRange
            guard del.textView?(
                tv, shouldChangeTextIn: range,
                replacementText: s) ?? true
            else { return }
            if let sel = tv.selectedTextRange {
                tv.replace(sel, withText: s)
            }
            del.textViewDidChange?(tv)
        }
        // 阶段1：喂「/」开斜杠会话 → 选代码项。
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2.5) {
            code.text = "/"
            code.runs = BlockState.runsFrom(
                children: [["text": "/"]])
            ed.updateSlash(
                for: code,
                selUTF16: NSRange(location: 1,
                                  length: 0),
                caretX: nil)
            ed.applySlash("codeBlock")
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 1.2) {
                guard stage != "insert" else {
                    status(); return
                }
                // 阶段2：光标落围栏中行，委托链
                // 键入两行代码（回车续行同链）。
                if let tv = ed.tvForBlock(code.id) {
                    _ = tv.becomeFirstResponder()
                    var off = 4
                    if let rc = tv.delegate
                        as? RunCoordinator,
                       let s = rc.runMap.segment(
                           forBlockId: code.id) {
                        off += s.range.location
                    }
                    tv.selectedRange = NSRange(
                        location: off, length: 0)
                }
                for ch in "let total = 320 + 450" {
                    type(String(ch))
                }
                type("\n")
                for ch in "print(total)" {
                    type(String(ch))
                }
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 1.2) {
                    guard stage != "input" else {
                        status(); return
                    }
                    // 阶段3：完成提交渲染预览。
                    ed.commitMdEdit(code)
                    DispatchQueue.main.asyncAfter(
                        deadline: .now() + 1.2) {
                        guard stage != "preview"
                        else { status(); return }
                        // 阶段4：再点进编辑。
                        ed.beginMdEdit(code)
                        DispatchQueue.main.asyncAfter(
                            deadline: .now() + 1.2) {
                            status()
                        }
                    }
                }
            }
        }
    }
}
#endif

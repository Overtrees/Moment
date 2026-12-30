import Foundation
import SwiftUI

// ── 子页骨架标题胶囊（SZ216 拆分：自
// MomentSettings.swift 迁入子页令牌文件，纯搬
// 移零行为变更） ─────────────────────────
// ── 子页骨架（Web 口径：左上玻璃返回圆钮 + 居中紧凑标题
// 胶囊 + 内容 81 顶距） ─────────────────────────────
struct CompactTitle: View {
    var text: String
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 语义字体喂点（fix_dynamic_type_follow 沿革）：
    // headline = body 尺寸 + 粗体字重。
    private var f17: CGFloat {
        FontFactory.scaledSize(17, style: .body)
            * SubpageLayout.tier.chromeScale
    }
    @ObservedObject private var duo = DuoChrome.shared
    var body: some View {
        Text(text)
            // 单行不折（Web .page-title.compact 的
            // nowrap 口径）：长名横向溢出由外层居中承
            // 载。此前漏设，长文件名在胶囊内折成多行
            // ——用户实报的图片页标题异形（排查 #2 只
            // 对了「无截断」一半、漏了 nowrap 一半）。
            .lineLimit(1)
            .font(FontFactory.font(size: f17, weight: .bold))
            .tracking(-0.3)
            .foregroundStyle(T.textMain)
            .padding(.horizontal,
                     16 * SubpageLayout.tier.chromeScale)
            .padding(.vertical,
                     6 * SubpageLayout.tier.chromeScale)
            // 材质档：标题胶囊是铬面控件、与返回
            // 圆钮/编辑标题胶囊同认 glassControl
            // 系统玻璃（26+ 无染 glassEffect）。
            // 此前误认浮层 overlay 档：菜单可读
            // 染层升至白 0.72 后全页标题被染成
            // 近纯白实心、玻璃感被洗掉（2026-12-28
            // 用户真机指图）；浮层档只归菜单/弹窗
            // 面。Web .page-title.compact 同改
            // --glass-control-* 同账。
            .glassControl(radius: Radius.panelS)
    }
}


// ── 子页大屏布局单点（fix_subpages_bigscreen_ios）──
// 设置族/回收/诊断/日志/救援等子页此前只有 720
// 居中钳一档：内容列居中了，但页头返回钮仍贴屏
// 边（iPad 实测列左缘 176、钮左缘 16，脱节
// 160pt）、行高/内距/图标槽/标题胶囊全是手机档，
// 大屏上呈「手机页居中悬浮」。本文件收敛子页大
// 屏判定与全部尺寸令牌：档位阈值与缩放值与编辑
// 页铬面令牌同值（缩放 1.0/1.18/1.3）；档位
// 阈值经 Duo 实测改判：展开竖屏窗宽 669、并行
// 线 chromeScale 的 700 阈值恰漏展开态，故
// regular 阈值取 600（折叠 466/iPhone 竖屏
// ≤430 仍 compact，展开/小平板入 regular），
// large ≥1000 不变。2026-12-13 全页顶栏审计
// 已同步：chromeScale 阈值统一 600+高<560
// 不放大，本处改读该令牌、本地派生已删。
// 判定输入单点 =
// DuoChrome.shared.winSize（根探针量测），各子页
// 只消费令牌、不自写常数；档位变化记 Diag
// SUBPAGE 行（设备档/栏宽/缩放），非事件可读断点。
enum SubpageTier: Equatable {
    case compact
    case regular
    case large

    init(winWidth: CGFloat) {
        if winWidth >= 1000 {
            self = .large
        } else if winWidth >= 600 {
            self = .regular
        } else {
            self = .compact
        }
    }

    var name: String {
        switch self {
        case .compact: return "compact"
        case .regular: return "regular"
        case .large: return "large"
        }
    }

    /// 铬面缩放单源（2026-12-13 全页顶栏审
    /// 计）：直读 DuoChrome.chromeScale，本地
    /// 派生整删——旧本地 600 阈值与编辑页 700
    /// 分叉，Duo 展开回收页头返回钮 1.18、
    /// 编辑钮 1.0 同排不等径。档位本体只管
    /// 列数/栏宽/底 sheet 等布局面。
    var chromeScale: CGFloat {
        DuoChrome.shared.chromeScale
    }

    /// 内容列横内距（compact 20 为既有设置族约定）。
    var contentPadH: CGFloat {
        switch self {
        case .compact: return 20
        case .regular: return 24
        case .large: return 28
        }
    }

    /// 内容顶距：既有 81 随铬面缩放，页头长高后
    /// 内容同步下移、不被标题胶囊压；手机横屏
    /// 认呼吸档内容顶 90 与编辑同账（坞顶距
    /// 14+坞高 64+间隙 12，令牌单源 DuoChrome）。
    var contentTop: CGFloat {
        DuoChrome.shared.homeForm
            == .phoneLandscapeRail
            ? DuoChrome.landscapeContentTop
            : 81 * chromeScale
    }
    /// 内容底距：手机横屏呼吸档 32 与编辑同
    /// 账，其余形态既有 40 不变。
    var contentBottom: CGFloat {
        DuoChrome.shared.homeForm
            == .phoneLandscapeRail
            ? DuoChrome.landscapeBottomPad : 40
    }

    /// 行内距缩放（SetRow/BackupRow/手势行共用）：
    /// 行高随档呼吸，字号仍归 Dynamic Type 单点。
    var rowPadV: CGFloat { chromeScale }
    var rowPadH: CGFloat { chromeScale }

    /// 双列最小列宽（线 AH 改判，用户
    /// 2026-12-19 裁定 B）：双列下联系行改
    /// 上下叠（标签上、邮箱下），行需宽由
    /// 横排的标签+邮箱降为邮箱单行内在宽
    /// 159.7+卡垫上限档 2×16×1.3=41.6
    /// =201.3，取 202；旧下限 290（横排
    /// 82+159.7+38+8=287.7，260 档邮箱
    /// 截断）随上下叠形态退役。双列判定
    /// 认内容可用宽 ≥2×202+槽距，不认方
    /// 向——Duo 展开竖可用宽 550 入双列
    /// （列宽 261，邮箱完整），折叠
    /// 334/手机竖屏单列。
    static let minColumnWidth: CGFloat = 202

    /// 双列槽距单源（272 批容器谓词根治）：
    /// 谓词阈值与消费方 HStack/Grid spacing
    /// 同读本令牌，退役谓词/间距双写字面。
    /// group=分组双栏、card=独立卡网格、
    /// inner=卡内并排小卡。
    static let groupGutter: CGFloat = 28
    static let cardGutter: CGFloat = 20
    static let innerGutter: CGFloat = 12
    /// 弹窗内容横距单源（详情/权限/调用详情
    /// 页眉·底栏·内容同账，禁各面手抄 20）。
    static let sheetPadH: CGFloat = 20

    /// 内容可用宽单点：安全区宽 − 竖栏尾距
    /// 补差，钳有效 cap（手机横屏认
    /// LandscapeContentEdge 重算钳宽、余形态
    /// cap 定案不变），再扣双侧实际内距
    /// （手机横屏缘距式、余形态 contentPadH
    /// 对称）。这是整页容器宽；右栏/sheet
    /// 等子容器由调用方传实际容器宽（见
    /// 下），不再直喂整窗谓词致半栏内再双
    /// 列。谓词与内容框同账：852 横屏可用
    /// 宽 712（缘距双侧 70），双栏每栏
    /// (712−28)/2=342。
    func usableContentWidth(
        _ column: SubpageColumn
    ) -> CGFloat {
        let duo = DuoChrome.shared
        let safeW = duo.winSize.width
            - duo.insets.leading
            - duo.insets.trailing
        let lead = LandscapeContentEdge
            .leadingPad(fallback: contentPadH)
        let trail = LandscapeContentEdge
            .trailingPad(fallback: contentPadH)
            + SubpageLayout.railTrailingExtra
        return min(safeW
            - SubpageLayout.railTrailingExtra,
            SubpageLayout.effectiveCap(
                column, tier: self)) - lead - trail
    }

    /// 容器谓词核心（272 批）：认实际容器
    /// 内容宽（已扣容器内距），不认整窗。
    /// 整页是容器=可用宽的特例；扩展右栏/
    /// sheet/救援传各自容器宽同走本核心。
    func twoColumn(
        containerW: CGFloat,
        gutter: CGFloat
    ) -> Bool {
        containerW
            >= 2 * Self.minColumnWidth + gutter
    }

    func twoColumn(
        _ column: SubpageColumn,
        gutter: CGFloat
    ) -> Bool {
        twoColumn(
            containerW: usableContentWidth(column),
            gutter: gutter)
    }

    /// 容器内列数（独立卡网格消费）。
    func columnCount(
        containerW: CGFloat,
        gutter: CGFloat
    ) -> Int {
        twoColumn(containerW: containerW,
                  gutter: gutter) ? 2 : 1
    }

    /// 双栏分栏后单栏容器宽：右栏/sheet 内
    /// 子面以此为容器宽再判自身形态；未双
    /// 栏时即整容器宽。
    func splitColumnWidth(
        containerW: CGFloat,
        gutter: CGFloat
    ) -> CGFloat {
        twoColumn(containerW: containerW,
                  gutter: gutter)
            ? (containerW - gutter) / 2
            : containerW
    }

    /// 回收页网格列数（2026-12-26 用户裁定首页式
    /// 网格）：认首页公式同源谓词——网格形态（窗宽
    /// ≥600 或手机横屏高 ≤560，与首页 grid 触发同
    /// 式）列数直读 DuoChrome.gridCols（600 三列/
    /// 1130 四列/1600 五列，Duo/iPad 横屏强制四列
    /// 同源）；非网格形态（手机竖屏）单列行卡。
    /// 与独立卡族 cardColumns（202/20 封顶双列）
    /// 并存、互不回退。
    var recycleColumns: Int {
        let duo = DuoChrome.shared
        let grid = duo.winSize.width >= 600
            || (duo.winSize.width > duo.winSize.height
                && duo.winSize.height <= 560
                && duo.winSize.height > 0)
        return grid ? duo.gridCols : 1
    }

    /// 独立卡页（语言/指南）网格列数，
    /// 同谓词（槽距 20 独立卡口径）。
    var cardColumns: Int {
        columnCount(
            containerW: usableContentWidth(.wide),
            gutter: Self.cardGutter)
    }

    /// 设置首页双栏：分组彼此独立，左右两栏
    /// 分组（左外观/技巧/关于、右数据），槽
    /// 距认 groupGutter；权限页两组同谓词（左需要授权、
    /// 右已声明）。备份/诊断/桥/
    /// 高级四页双列谓词见下；天气双卡认
    /// cardColumns、说明卡全宽豁免登记。
    var settingsTwoColumn: Bool {
        twoColumn(.wide, gutter: Self.groupGutter)
    }

    /// 备份页双栏（线 AI，用户 2026-12-19
    /// 实报遗漏）：内容按特性分栏——左主操作
    /// （状态 hero/超期横幅/导出导入/风险注）、
    /// 右操作历史（独立记录列）；谓词与设置
    /// 首页同源同槽距。线 CT 双列常驻（用户
    /// 2026-12-21 裁定）：历史为空右栏呈空态
    /// 卡、版式不随历史有无跳变。
    var backupTwoColumn: Bool {
        twoColumn(.wide, gutter: Self.groupGutter)
    }

    /// 诊断页双栏（线 AI）：左设置卡+当天
    /// 终端卡+导出行（配置与当日主面），右
    /// 历史归档+库状态（记录与状态面）；列
    /// 形态认 terminal（日志行长受益于宽，
    /// 双列后右栏记录行仍完整），谓词同源。
    var diagTwoColumn: Bool {
        twoColumn(.terminal, gutter: Self.groupGutter)
    }

    /// 扩展主页双栏：左控制面（hero 连接/
    /// 安全卡/入口/权限行），右当前子页
    /// （插件/高级）；右栏内
    /// 子面以分栏容器宽再判（272 批），不
    /// 直喂本整页谓词。整页谓词同源。
    var bridgeTwoColumn: Bool {
        twoColumn(.wide, gutter: Self.groupGutter)
    }

    /// 设置联系行形态单点（线 AH，用户裁定
    /// B）：双列时联系行上下叠（标签在上、
    /// 邮箱在下、邮箱完整不截断），单列时
    /// 横排逐值不变。与 settingsTwoColumn
    /// 同决策同源，消费方只读本令牌。
    var settingsContactStacked: Bool {
        settingsTwoColumn
    }

    /// 自定义底 sheet 限宽（确认面/看门狗浮条）：
    /// compact 600 为既有值，大屏随档放宽。
    var sheetCap: CGFloat {
        switch self {
        case .compact: return 600
        case .regular: return 660
        case .large: return 720
        }
    }

    /// 多选底 sheet detent 高：随档放宽。
    var sheetDetentH: CGFloat {
        switch self {
        case .compact: return 300
        case .regular: return 340
        case .large: return 380
        }
    }
}

/// 扩展分档单源（2026-12-29 用户裁定，效果
/// 图敲定）：谓词只认实际容器宽 W/高 H，不认
/// 设备名/整窗。A W<432 单列 push；B H≤560
/// 且 W≥432（手机横）整页特性双列、子页 push
/// 整页；C 432≤W<892 整页特性双列 push；
/// D W≥892 才有条件左主右子。阈值派生不写
/// 死：432=2×最小列宽+组槽距（特性双列下
/// 限），892=2×432+组槽距（左右两栏各自再
/// 入特性双列的下限，右栏认栏宽判内双列）。
/// 弹窗传 sheet 实际容器 W/H 同走本谓词。
enum ExtensionTier: Equatable {
    case a, b, c, d

    static var featureMinWidth: CGFloat {
        2 * SubpageTier.minColumnWidth
            + SubpageTier.groupGutter
    }
    static var masterDetailMinWidth: CGFloat {
        2 * featureMinWidth
            + SubpageTier.groupGutter
    }
    /// 手机横高界（与 DuoChrome 横屏形态同值）。
    static let landscapeMaxHeight: CGFloat = 560

    init(containerW: CGFloat,
         containerH: CGFloat) {
        if containerW < Self.featureMinWidth {
            self = .a
        } else if containerW
            >= Self.masterDetailMinWidth {
            self = .d
        } else if containerH > 0
            && containerH
                <= Self.landscapeMaxHeight {
            self = .b
        } else {
            self = .c
        }
    }

    var name: String {
        switch self {
        case .a: return "A"
        case .b: return "B"
        case .c: return "C"
        case .d: return "D"
        }
    }
    /// 特性双列可达（B/C 整页、D 右栏内双列
    /// 认栏宽重算本谓词后同判）。
    var featureTwoColumn: Bool { self != .a }
    /// 左主右子仅 D 可达（B/C 子页恒 push，
    /// wideSub/selected/锤子寄居随之退役）。
    var masterDetail: Bool { self == .d }
}

/// 子页内容列形态：standard 列表列、wide 设置
/// 双栏列、terminal 日志终端列（行长受益于宽）。
/// 页头对齐与内容限宽共用同一 cap，单点派生。
enum SubpageColumn {
    case standard
    case wide
    case terminal
    /// 回收页列（2026-12-26 首页式网格）：网格形
    /// 态容器上限认首页 gridContainerCap（856/
    /// 1240），卡宽与首页同账；单列形态 720 同
    /// standard compact。
    case recycle

    func cap(_ tier: SubpageTier) -> CGFloat {
        if self == .recycle {
            return tier.recycleColumns > 1
                ? DuoChrome.shared.gridContainerCap
                : 720
        }
        switch (self, tier) {
        case (.standard, .compact): return 720
        case (.standard, .regular): return 760
        case (.standard, .large): return 800
        case (.wide, .compact): return 720
        case (.wide, .regular): return 760
        case (.wide, .large): return 1020
        case (.terminal, .compact): return 720
        case (.terminal, .regular): return 880
        case (.terminal, .large): return 1020
        case (.recycle, _): return 720
        }
    }
}

enum SubpageLayout {
    static var tier: SubpageTier {
        SubpageTier(
            winWidth: DuoChrome.shared.winSize.width)
    }

    /// 子页页头钮心对齐单点（线 AD，用户
    /// 2026-12-18 问子页是否同步对齐、扩围
    /// 横屏全页面统一）：竖栏形态（Duo 三形
    /// 态 + 手机横屏）子页页头钮入右竖栏列，
    /// 与编辑页竖栏同构——返回在上、右槽钮
    /// 在下、钮距 railSpacing、列几何同消费
    /// railColumnWidth/railTrailingPad/
    /// railOffsetX/railTopPad 令牌，钮心恒对
    /// 齐中心线（Duo 认系统状态环心 48；手
    /// 机横屏认安全区右缘 48，与首页竖栏钮
    /// 心同列——首页横屏钮心距屏右缘实测
    /// 115.2，安全区右缘内缩 67.2）；标题坞
    /// 居中不变。inline 形态（手机竖屏/
    /// iPad）钮贴内容列缘逐值不变。旧机制
    /// 钮列贴内容列缘（横距 16）：系统竖栏
    /// 形态内容列被安全区内缩，回收页右钮
    /// 心距屏右缘 123（折叠）/181（展开
    /// 横），展开竖 43.1 偏环心 4.6，手机横
    /// 屏 106 偏首页栏列 9.2。
    enum HeaderAlign {
        case column, rail
    }
    static var headerAlign: HeaderAlign {
        DuoChrome.shared.homeForm == .inline
            ? .column : .rail
    }

    /// 竖栏形态内容尾距补差（线 AD）：栏列钮
    /// 浮于内容右上，内容列右缘须让出栏预留
    /// （同首页网格 railContentReserve 口径）
    /// 防卡面钻钮下；系统竖栏形态内容已在安
    /// 全区内、预留 24 与内容内距相抵补差
    /// ≈0；Duo 展开竖补差 = 预留 − 内容内
    /// 距。手机横屏恒 0：右缘改认
    /// LandscapeContentEdge 缘距式（净空
    /// 12 单源），再叠预留补差即双扣回旧
    /// 缘距 83。inline 恒 0。
    static var railTrailingExtra: CGFloat {
        guard headerAlign == .rail,
              DuoChrome.shared.homeForm
                != .phoneLandscapeRail
        else { return 0 }
        return max(0,
            DuoChrome.shared.railContentReserve
                - tier.contentPadH)
    }

    /// 有效钳宽单点（2026-12-28 横屏同步）：
    /// 手机横屏钳宽重算——cap 抬至安全区宽
    /// 使钳不绑定、内容缘距只认
    /// LandscapeContentEdge 式（852 cap
    /// 760 本不绑定、932 cap 760 绑定会把
    /// 缘距推回 97、净空破 12）；Duo 折叠/
    /// 展开与 iPad cap 定案保留（居中钳 +
    /// 档位内距逐值不变），不随横屏式扩散。
    static func effectiveCap(
        _ column: SubpageColumn,
        tier: SubpageTier
    ) -> CGFloat {
        let base = column.cap(tier)
        let duo = DuoChrome.shared
        guard duo.homeForm == .phoneLandscapeRail
        else { return base }
        let safeW = duo.winSize.width
            - duo.insets.leading
            - duo.insets.trailing
        return max(base, safeW - railTrailingExtra)
    }

    private static var lastLogged: String = ""

    /// 布局决策记行（ChromeView 出现/窗宽变化单
    /// 点调用；右栏/sheet/救援等子容器面传实际
    /// containerW+gutter+src 同走本行）：同决策
    /// 不重复记，折叠↔展开/iPad 旋转时档位与
    /// 栏宽变化可读。page= 页标题分面（去重键
    /// 含页与容器面，逐页逐面决策可读、同档同
    /// 列两页不互相吞行）。twoCol 认本面实际
    /// 槽距与容器宽（272 批：旧口径恒 group
    /// 槽距记整窗，card 槽页在两阈值之间实际
    /// 双列却记单列）；cardCol 并记 card 槽
    /// 谓词，整页两族形态一行可判。
    static func logDecision(
        column: SubpageColumn,
        page: String,
        gutter: CGFloat = SubpageTier.groupGutter,
        containerW: CGFloat? = nil,
        src: String = "subpage",
        extTier: ExtensionTier? = nil
    ) {
        let t = tier
        let win = DuoChrome.shared.winSize
        let align = headerAlign == .rail
            ? "rail" : "column"
        let container = containerW
            ?? t.usableContentWidth(column)
        let twoCol = t.twoColumn(
            containerW: container, gutter: gutter)
            ? 1 : 0
        let cardCol = t.twoColumn(
            containerW: container,
            gutter: SubpageTier.cardGutter) ? 1 : 0
        let stack = t.settingsContactStacked ? 1 : 0
        let colName: String
        switch column {
        case .standard: colName = "standard"
        case .wide: colName = "wide"
        case .terminal: colName = "terminal"
        case .recycle: colName = "recycle"
        }
        let pageTag = page.replacingOccurrences(
            of: " ", with: "_")
        let effCap = effectiveCap(column, tier: t)
        let key = "\(t.name)-\(Int(win.width))"
            + "-\(Int(effCap))-\(align)-\(twoCol)"
            + "-\(cardCol)-\(stack)-\(Int(container))"
            + "-\(Int(gutter))-\(pageTag)-\(src)"
            + "-\(extTier?.name ?? "-")"
        guard key != lastLogged else { return }
        lastLogged = key
        let edgeL = Int(LandscapeContentEdge
            .edgeDistance(leading: true,
                fallback: t.contentPadH))
        let edgeR = Int(LandscapeContentEdge
            .edgeDistance(leading: false,
                fallback: t.contentPadH))
        DiagLog.shared.log(.info,
            "SUBPAGE tier=\(t.name) win="
            + "\(Int(win.width))x\(Int(win.height))"
            + " cap=\(Int(effCap)) scale="
            + "\(t.chromeScale) align=\(align) railC="
            + "\(Int(DuoChrome.railCenterFromTrailing))"
            + " twoCol=\(twoCol) cardCol=\(cardCol)"
            + " stack=\(stack) usable="
            + "\(Int(t.usableContentWidth(column)))"
            + " containerW=\(Int(container))"
            + " gutter=\(Int(gutter))"
            + " edgeL=\(edgeL) edgeR=\(edgeR)"
            + " col=\(colName) page=\(pageTag) src=\(src)"
            + (extTier.map {
                " extTier=\($0.name)" } ?? ""))
    }
}

/// 子页内容框修饰器：横内距/顶距/底距/限宽全
/// 部读令牌，观察 DuoChrome 使折叠↔展开、旋转
/// 时即时重排（此前静态 720 钳无观察、档位无
/// 概念）。
struct SubpageContentFrame: ViewModifier {
    var column: SubpageColumn = .standard
    var topPad: Bool = true
    @ObservedObject private var duo = DuoChrome.shared

    func body(content: Content) -> some View {
        let tier = SubpageTier(
            winWidth: duo.winSize.width)
        // 回收列横内距认首页网格 24（单列 20 同
        // compact 既有），余列认档位令牌；手机
        // 横屏双侧改认缘距式（852 各 11、缘距
        // 屏 70），钳认有效钳宽不绑定。
        let padH: CGFloat = column == .recycle
            ? (tier.recycleColumns > 1 ? 24 : 20)
            : tier.contentPadH
        return content
            .padding(.leading, LandscapeContentEdge
                .leadingPad(fallback: padH))
            .padding(.trailing, LandscapeContentEdge
                .trailingPad(fallback: padH))
            .padding(.top, topPad ? tier.contentTop : 0)
            .padding(.bottom, tier.contentBottom)
            .frame(maxWidth: SubpageLayout
                .effectiveCap(column, tier: tier))
            .padding(.trailing,
                SubpageLayout.railTrailingExtra)
            .frame(maxWidth: .infinity)
    }
}

extension View {
    /// 内容框（令牌版）：自持顶距的页面（救援）
    /// 传 topPad=false，横内距/限宽/竖栏补差
    /// 仍与谓词同账，不自写内距字面。
    func subpageContentFrame(
        _ column: SubpageColumn = .standard,
        topPad: Bool = true
    ) -> some View {
        modifier(SubpageContentFrame(
            column: column, topPad: topPad))
    }

    /// 限宽居中钳（令牌版）：只入钳、内距自持
    /// 的既有消费面保留。
    func subpageClamp(
        _ column: SubpageColumn = .standard
    ) -> some View {
        modifier(SubpageClamp(column: column))
    }
}

struct SubpageClamp: ViewModifier {
    var column: SubpageColumn = .standard
    @ObservedObject private var duo = DuoChrome.shared

    func body(content: Content) -> some View {
        let tier = SubpageTier(
            winWidth: duo.winSize.width)
        return content
            .frame(maxWidth: SubpageLayout
                .effectiveCap(column, tier: tier))
            .frame(maxWidth: .infinity)
    }
}

// ── 手机横屏正文缘距单源（2026-12-28 用户
// 定案：首页/设置/所有子页与编辑页同步）──
// 正文缘距屏恒 70 = 竖栏钮心距缘 35
// （DuoChrome.phoneRailCenterFromTrailing
// 单源）+ 钮半径 23（46 径）+ 正文与钮左
// 缘净空 12；内距 = 70 − 本侧安全区、下
// 限 7（852 安全区 59 → 内距 11、缘距
// 安全区+7；844 安全区较小内距随式放大
// 保净空与双栏中线居屏心）。对称只认双
// 栏可达档（长边 ≥844，与编辑页同账）：
// 667/812 无中线约束，左距认各页回落值
// 不为对称白让可视宽，右距仍认净空式。
// Duo 折叠/展开、iPad、手机竖屏不入本式
// （cap 居中钳与档位内距定案保留），消费
// 方只传回落内距、禁散算 70/11/12。
enum LandscapeContentEdge {
    /// 正文与竖栏钮左缘净空。
    static let clearance: CGFloat = 12
    /// 竖栏钮半径（46 径，钮右缘距屏 12）。
    static let railButtonRadius: CGFloat = 23
    /// 正文缘距屏（派生单源，不写死 70）。
    static var edgeFromScreen: CGFloat {
        DuoChrome.phoneRailCenterFromTrailing
            + railButtonRadius + clearance
    }
    /// 安全区内内距下限（852 档为 11）。
    static let minPadInsideSafe: CGFloat = 7
    static var active: Bool {
        DuoChrome.shared.homeForm
            == .phoneLandscapeRail
    }
    /// 对称档：双栏可达（≥844）才左右同式。
    static var symmetric: Bool {
        let duo = DuoChrome.shared
        return active
            && duo.twoPaneVisibleNow(duo.winSize)
    }

    static func leadingPad(
        fallback: CGFloat
    ) -> CGFloat {
        guard symmetric else { return fallback }
        return max(minPadInsideSafe,
            edgeFromScreen
                - DuoChrome.shared.insets.leading)
    }
    static func trailingPad(
        fallback: CGFloat
    ) -> CGFloat {
        guard active else { return fallback }
        return max(minPadInsideSafe,
            edgeFromScreen
                - DuoChrome.shared.insets.trailing)
    }
    /// 缘距屏实测式（决策行/断言同读）：
    /// 本侧安全区 + 实际内距；钳绑定形态
    /// （Duo/iPad）另有居中余量、不入本式。
    static func edgeDistance(
        leading: Bool, fallback: CGFloat
    ) -> CGFloat {
        let duo = DuoChrome.shared
        return leading
            ? duo.insets.leading
                + leadingPad(fallback: fallback)
            : duo.insets.trailing
                + trailingPad(fallback: fallback)
    }
}

/// 真双栏共享组件（2026-12-28 横屏同步）：
/// 两栏等宽、槽距认 groupGutter 单源。双列
/// 分隔线只有编辑页需要（2026-12-28 用户
/// 定版追加）：首页/设置/子页/扩展去线，
/// 栏界靠槽距与卡面区分；编辑页持平线保
/// 留（DuoChrome divider*Inset 令牌）。卡
/// 网格页（语言/指南/插件/首页/回收站）
/// 不入本组件。
struct SubpageTwoColumn<Left: View,
                        Right: View>: View {
    var gutter: CGFloat = SubpageTier.groupGutter
    @ViewBuilder var left: () -> Left
    @ViewBuilder var right: () -> Right

    var body: some View {
        HStack(alignment: .top, spacing: gutter) {
            left()
                .frame(maxWidth: .infinity,
                       alignment: .topLeading)
            right()
                .frame(maxWidth: .infinity,
                       alignment: .topLeading)
        }
    }
}

/// 双单切换共享组件：形态谓词翻转只由旋转/
/// 窗宽变化驱动，系统旋转动画本身即过渡——
/// 不再叠 0.3s 透明度交叉淡入（2026-12-28
/// 真机：横屏半黑过渡后才出现布局；新旧两
/// 分支各半透明、底色透出呈半暗，布局须等
/// 淡入走完才落定）。分支恒 identity 同拍
/// 换栏构成，内容框/内距在组件外单点。
/// 首页网格↔列表同认本组件。
struct SubpageColumnSwitch<Two: View,
                           Single: View>: View {
    var twoColumn: Bool
    @ViewBuilder var two: () -> Two
    @ViewBuilder var single: () -> Single

    var body: some View {
        Group {
            if twoColumn {
                two().transition(.identity)
            } else {
                single().transition(.identity)
            }
        }
    }
}

// ── 子页转场单源（2026-12-26 用户裁定：指南子页
// 缺过渡动画、全仓遗漏统一补齐）──
// 层级：navigationDestination push/pop 与 sheet/
// alert/confirmationDialog 认系统原生转场（打开
// 单点 withAnimation 包路由写，见 SettingsNav.
// open 同族）；同页内容切换（指南目录↔分组、宽
// 屏右栏换子页、插件分段）与展开收起无系统转
// 场，统一认本单源，不逐页自造曲线。时长曲线与
// Web --motion-page-transition 280ms 同值。
enum SubpageTransition {
    static let animation: Animation = .timingCurve(
        0.22, 0.61, 0.36, 1, duration: 0.28)
    /// 状态写单点：同页切换/展开收起的写者全经
    /// 本点包动画事务，消费方只声明 transition。
    static func perform(_ change: @escaping () -> Void) {
        withAnimation(animation, change)
    }
    /// 前进（目录→子页）：右入左出，与原生 push
    /// 方向同向。
    static var forward: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .trailing)
                .combined(with: .opacity),
            removal: .move(edge: .leading)
                .combined(with: .opacity))
    }
    /// 后退（子页→目录）：左入右出，与原生 pop
    /// 方向同向。
    static var backward: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .leading)
                .combined(with: .opacity),
            removal: .move(edge: .trailing)
                .combined(with: .opacity))
    }
    /// 无层级方向的同级切换（分段/右栏换页）：
    /// 淡入淡出，不冒充 push 方向。
    static var fade: AnyTransition { .opacity }
}

/// 弹窗内双列共享组件（方案 A，2026-12-28
/// 用户定版；2026-12-29 扩展分档改判）：扩展
/// 族弹窗传 containerTier=true，谓词认 sheet
/// 实际容器 W/H 走 ExtensionTier 单源（禁直
/// 读整窗 tier），双列下限同特性双列 432；
/// 非扩展消费方（导出/多选）默认旧整窗谓词
/// 逐值不变。等宽两栏、槽距 groupGutter、
/// 栏内独立滚动，无分隔线；内容顶/底认子页
/// 令牌，页眉由消费方浮层同账对齐。窄档回
/// 落单列滚动，内距/顶距认消费方账。主从
/// 对比消费方（卡片样式详情）可传
/// leftWidthForContainer 按容器内容宽定左栏
/// 宽（右栏弹性），builder 认 dual 参分形态；
/// 未传者等宽逐值不变。
struct SheetDualColumn<Left: View,
                       Right: View>: View {
    var padH: CGFloat = SubpageTier.sheetPadH
    var topPad: CGFloat = 74
    var bottomPad: CGFloat = 24
    var containerTier: Bool = false
    var leftWidthForContainer:
        ((CGFloat) -> CGFloat?)? = nil
    @ViewBuilder var left: (Bool) -> Left
    @ViewBuilder var right: (Bool) -> Right
    @ObservedObject private var duo = DuoChrome.shared

    init(padH: CGFloat = SubpageTier.sheetPadH,
         topPad: CGFloat = 74,
         bottomPad: CGFloat = 24,
         containerTier: Bool = false,
         leftWidthForContainer:
            ((CGFloat) -> CGFloat?)? = nil,
         @ViewBuilder left: @escaping (Bool) -> Left,
         @ViewBuilder right: @escaping (Bool) -> Right) {
        self.padH = padH
        self.topPad = topPad
        self.bottomPad = bottomPad
        self.containerTier = containerTier
        self.leftWidthForContainer = leftWidthForContainer
        self.left = left
        self.right = right
    }

    // 无参闭包旧调用面（导出/多选）：dual 态
    // 自认静态谓词，包装转调主初始化。
    init(padH: CGFloat = SubpageTier.sheetPadH,
         topPad: CGFloat = 74,
         bottomPad: CGFloat = 24,
         @ViewBuilder left: @escaping () -> Left,
         @ViewBuilder right: @escaping () -> Right) {
        self.padH = padH
        self.topPad = topPad
        self.bottomPad = bottomPad
        self.left = { _ in left() }
        self.right = { _ in right() }
    }

    static var dual: Bool {
        SubpageLayout.tier.bridgeTwoColumn
    }

    var body: some View {
        if containerTier {
            GeometryReader { geo in
                let padL = LandscapeContentEdge
                    .leadingPad(fallback: padH)
                let padR = LandscapeContentEdge
                    .trailingPad(fallback: padH)
                let tier = ExtensionTier(
                    containerW: geo.size.width
                        - padL - padR,
                    containerH: geo.size.height)
                content(
                    dual: tier.featureTwoColumn,
                    leftWidth: leftWidthForContainer?(
                        geo.size.width
                            - padL - padR))
                    .onAppear {
                        SubpageLayout.logDecision(
                            column: .wide,
                            page: "sheet",
                            containerW: geo.size.width
                                - padL - padR,
                            src: "sheet-ext",
                            extTier: tier)
                    }
            }
        } else {
            content(dual: Self.dual)
        }
    }

    @ViewBuilder
    private func content(
        dual: Bool, leftWidth: CGFloat? = nil
    ) -> some View {
        if dual {
            HStack(alignment: .top,
                   spacing: SubpageTier.groupGutter) {
                column(width: leftWidth) {
                    left(true)
                }
                column { right(true) }
            }
            .padding(.leading,
                LandscapeContentEdge.leadingPad(
                    fallback: padH))
            .padding(.trailing,
                LandscapeContentEdge.trailingPad(
                    fallback: padH))
            // 双单翻转只由旋转驱动，不叠淡入
            // 动画（同 SubpageColumnSwitch 半
            // 黑过渡根治）。
        } else {
            ScrollView {
                VStack(alignment: .leading,
                       spacing: 14) {
                    left(false)
                    right(false)
                }
                .padding(.horizontal, padH)
                .padding(.top, topPad)
                .padding(.bottom, bottomPad)
            }
        }
    }

    @ViewBuilder
    private func column<Content: View>(
        width: CGFloat? = nil,
        @ViewBuilder _ content: () -> Content
    ) -> some View {
        ScrollView {
            VStack(alignment: .leading,
                   spacing: 14) {
                content()
            }
            .padding(.top, SubpageLayout.tier.contentTop)
            .padding(.bottom,
                     SubpageLayout.tier.contentBottom)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
        }
        .frame(width: width)
        .frame(maxWidth: width == nil
               ? .infinity : nil)
        .scrollIndicators(.hidden)
    }
}

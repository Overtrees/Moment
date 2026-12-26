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
            // 材质档（Web .page-title.compact =
            // --glass-overlay，base.css:85-111）：
            // overlay 档（overlayCard），此前误用
            // glassCard 内容档（B4 登记项；各子页
            // 经 ChromeView 共用同一组件、Web 同
            // 为 overlay，一并对齐）。
            .overlayCard(radius: Radius.panelS)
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
    /// 内容同步下移、不被标题胶囊压。
    var contentTop: CGFloat { 81 * chromeScale }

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

    /// 内容可用宽单点：安全区宽 − 竖栏尾距
    /// 补差，钳列 cap，再扣双侧内容内距。
    func usableContentWidth(
        _ column: SubpageColumn
    ) -> CGFloat {
        let duo = DuoChrome.shared
        let safeW = duo.winSize.width
            - duo.insets.leading
            - duo.insets.trailing
        return min(safeW
            - SubpageLayout.railTrailingExtra,
            column.cap(self)) - 2 * contentPadH
    }

    func twoColumn(
        _ column: SubpageColumn,
        gutter: CGFloat
    ) -> Bool {
        usableContentWidth(column)
            >= 2 * Self.minColumnWidth + gutter
    }

    /// 回收页条目列数：条目独立卡语义，内容宽
    /// 达双列阈值（槽距 20）双列网格。
    var recycleColumns: Int {
        twoColumn(.wide, gutter: 20) ? 2 : 1
    }

    /// 独立卡页（语言/手势）网格列数，同谓词
    /// （槽距取两页较大者 20 保守同源）。
    var cardColumns: Int {
        twoColumn(.wide, gutter: 20) ? 2 : 1
    }

    /// 设置首页双栏：分组彼此独立，左右两栏
    /// 分组（左外观/技巧/关于、右数据），槽
    /// 距 28；权限页两组同谓词。备份/诊断/
    /// 桥/高级四页双列谓词见下（线 AI 补齐）；
    /// 天气表单顺序单列（内容特性）。
    var settingsTwoColumn: Bool {
        twoColumn(.wide, gutter: 28)
    }

    /// 备份页双栏（线 AI，用户 2026-12-19
    /// 实报遗漏）：内容按特性分栏——左主操作
    /// （状态 hero/超期横幅/导出导入/风险注）、
    /// 右操作历史（独立记录列）；谓词与设置
    /// 首页同源同槽距。线 CT 双列常驻（用户
    /// 2026-12-21 裁定）：历史为空右栏呈空态
    /// 卡、版式不随历史有无跳变。
    var backupTwoColumn: Bool {
        twoColumn(.wide, gutter: 28)
    }

    /// 诊断页双栏（线 AI）：左设置卡+当天
    /// 终端卡+导出行（配置与当日主面），右
    /// 历史归档+库状态（记录与状态面）；列
    /// 形态认 terminal（日志行长受益于宽，
    /// 双列后右栏记录行仍完整），谓词同源。
    var diagTwoColumn: Bool {
        twoColumn(.terminal, gutter: 28)
    }

    /// MCP 桥页双栏（线 AI）：左控制面（开
    /// 关/通知/指纹/配对/密钥流），右最近调
    /// 用监控面；谓词同源。
    var bridgeTwoColumn: Bool {
        twoColumn(.wide, gutter: 28)
    }

    /// 高级页双栏（2026-12-26 天气/权限入口
    /// 迁入后补齐）：左诊断+权限、右天气，
    /// 谓词与设置族同源同槽距；compact 单列。
    var advancedTwoColumn: Bool {
        twoColumn(.wide, gutter: 28)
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

/// 子页内容列形态：standard 列表列、wide 设置
/// 双栏列、terminal 日志终端列（行长受益于宽）。
/// 页头对齐与内容限宽共用同一 cap，单点派生。
enum SubpageColumn {
    case standard
    case wide
    case terminal

    func cap(_ tier: SubpageTier) -> CGFloat {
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
    /// ≈0；应用竖栏（展开竖/手机横屏）补差
    /// = 预留 − 内容内距。inline 恒 0。
    static var railTrailingExtra: CGFloat {
        guard headerAlign == .rail else { return 0 }
        return max(0,
            DuoChrome.shared.railContentReserve
                - tier.contentPadH)
    }

    private static var lastLogged: String = ""

    /// 布局决策记行（ChromeView 出现/窗宽变化单
    /// 点调用）：同决策不重复记，折叠↔展开/iPad
    /// 旋转时档位与栏宽变化可读。page= 页标题
    /// 分面（线 AI：去重键含页，逐页决策可读、
    /// 同档同列两页不互相吞行）。
    static func logDecision(column: SubpageColumn,
                            page: String) {
        let t = tier
        let win = DuoChrome.shared.winSize
        let align = headerAlign == .rail
            ? "rail" : "column"
        // twoCol 认本页列形态谓词（线 AI：旧
        // 口径恒记 settingsTwoColumn，诊断页
        // terminal 列与设置 wide 列可用宽不同
        // 账，决策行须分面可读）；col= 列形态
        // 名随行（B3 分面）。
        let twoCol = t.twoColumn(column, gutter: 28)
            ? 1 : 0
        let stack = t.settingsContactStacked ? 1 : 0
        let colName: String
        switch column {
        case .standard: colName = "standard"
        case .wide: colName = "wide"
        case .terminal: colName = "terminal"
        }
        let pageTag = page.replacingOccurrences(
            of: " ", with: "_")
        let key = "\(t.name)-\(Int(win.width))"
            + "-\(Int(column.cap(t)))-\(align)-\(twoCol)-\(stack)-\(pageTag)"
        guard key != lastLogged else { return }
        lastLogged = key
        DiagLog.shared.log(.info,
            "SUBPAGE tier=\(t.name) win="
            + "\(Int(win.width))x\(Int(win.height))"
            + " cap=\(Int(column.cap(t))) scale="
            + "\(t.chromeScale) align=\(align) railC="
            + "\(Int(DuoChrome.railCenterFromTrailing))"
            + " twoCol=\(twoCol) stack=\(stack) usable="
            + "\(Int(t.usableContentWidth(column)))"
            + " col=\(colName) page=\(pageTag) src=subpage")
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
        return content
            .padding(.horizontal, tier.contentPadH)
            .padding(.top, topPad ? tier.contentTop : 0)
            .padding(.bottom, 40)
            .frame(maxWidth: column.cap(tier))
            .padding(.trailing,
                SubpageLayout.railTrailingExtra)
            .frame(maxWidth: .infinity)
    }
}

extension View {
    /// 限宽居中钳（令牌版）：救援页等自持顶距的
    /// 页面只入钳、顶距自持。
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
            .frame(maxWidth: column.cap(tier))
            .frame(maxWidth: .infinity)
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

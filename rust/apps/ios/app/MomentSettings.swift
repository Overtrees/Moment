// 设置族（上帝文件拆分 B11 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。设置原子（CompactTitle/
// ChromeView/SectionHeader/BackupSectionTitle/SetRow/
// BackupRow）+ SettingsView + BackupView + GesturesView
// + WeatherView + LanguageView 整段迁出。WeatherView
// 随设置族入本文件（B11 定判：设置页视图——导航/
// 文案/骨架与设置族绑定，对 WeatherService 仅消费）。
import Foundation
import SwiftUI
import UIKit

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

struct ChromeView<Content: View>: View {
    var title: String
    var onBack: () -> Void
    /// 页头左槽覆盖（默认 nil = 返回钮本形）：
    /// 需以其他钮替换返回钮的页面传入（回收页
    /// 多选模式的全选钮）——槽位与间距仍由本
    /// HStack 单点承接，页头几何不 fork。
    var leadingOverride: AnyView? = nil
    /// 页头右槽（默认 nil = 无）：与左槽镜像的
    /// 悬浮钮位（回收页编辑/确认钮），同
    /// HStack、同横距 16 / 顶距 7、与左钮同层
    /// 悬浮。其余页面不传、呈现逐值不变。
    var trailing: AnyView? = nil
    /// 内容列形态（大屏页头对齐单点）：页头钮列
    /// 与内容列共用同一 cap，返回/右槽钮贴内容
    /// 列缘而非屏缘；fullBleed 页（图片页）传
    /// nil 保持贴屏缘。须与内容 settingsContent
    /// Frame 传同值。
    var column: SubpageColumn? = .standard
    @ObservedObject private var duo = DuoChrome.shared
    private var tier: SubpageTier {
        SubpageTier(winWidth: duo.winSize.width)
    }
    // 语言观察（fix_i18n_live_refresh，[197]）：
    // 返回钮无障碍文案在 body 内经 Lang.t 现读，
    // 标题入参为数据（文件名等）时不随语言变，
    // 不能只靠入参变更带动重演算。
    @EnvironmentObject private var langStore: LangStore
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f17: CGFloat {
        FontFactory.scaledSize(17, style: .body)
    }
    @ViewBuilder var content: () -> Content

    /// 页头左槽钮（返回本形/页面覆盖）：两对齐
    /// 形态共用同一钮体，几何只由外层横距定。
    @ViewBuilder private var leadingButton: some View {
        if let leadingOverride = leadingOverride {
            leadingOverride
        } else {
            Button(action: onBack) {
                Image(systemName: Icons.chevronLeft)
                    .font(FontFactory.font(
                        size: f17
                            * tier.chromeScale,
                        weight: .bold))
                    .foregroundStyle(T.textMain)
                    .frame(
                        width: 46 * tier.chromeScale,
                        height: 46 * tier.chromeScale)
                    .glassControl(radius: Radius.pill)
            }
            // 无障碍标签（audit_full_20261129
            // G-9）：纯图标钮 VoiceOver 只读
            // 图形名——设置族通用返回钮补通用
            // 返回键（五语 common.back_aria）。
            .accessibilityLabel(
                Lang.t("common.back_aria"))
            // 自检帧锚（线 AI）：子页返回钮实测
            // 帧单点（真点景认实测帧通道发布
            // 靶心、钮心像素账同源）。
            .background(UITestAnchor(
                providesFrame: false) {
                UITestSurfaceEntry(
                    id: "chrome.back",
                    kind: "control", instance: "-")
            })
        }
    }

    /// 页头右槽钮（线 AI 自检帧锚同口径）：
    /// 两对齐形态共用同一渲染点，帧锚随钮。
    @ViewBuilder private var trailingButton: some View {
        if let trailing = trailing {
            trailing
                .background(UITestAnchor(
                    providesFrame: false) {
                    UITestSurfaceEntry(
                        id: "chrome.trailing",
                        kind: "control", instance: "-")
                })
        }
    }

    var body: some View {
        ZStack(alignment: .top) {
            content()
            if SubpageLayout.headerAlign == .rail {
                // 竖栏形态（线 AD）：页头钮入右竖
                // 栏列，与编辑页竖栏同构——返回
                // 在上、右槽钮在下、钮距
                // railSpacing、列几何同令牌，钮
                // 心恒对齐中心线；标题坞居中不
                // 变。机制单点在 SubpageLayout。
                VStack(spacing: DuoChrome.railSpacing) {
                    leadingButton
                    trailingButton
                }
                .frame(width: duo.railColumnWidth)
                .padding(.top, duo.railTopPad)
                .padding(.trailing, duo.railTrailingPad)
                .offset(x: duo.railOffsetX)
                .frame(maxWidth: .infinity,
                       alignment: .topTrailing)
            } else {
                HStack {
                    leadingButton
                    Spacer()
                    trailingButton
                }
                .padding(.horizontal, 16)
                .padding(.top, duo.chromeTopPad)
                .frame(maxWidth: column?.cap(tier)
                       ?? .infinity)
            }
            CompactTitle(text: title)
                .padding(.top, duo.chromeTopPad + 4)
        }
        .background(T.bg)
        .onAppear {
            if let column {
                SubpageLayout.logDecision(
                    column: column, page: title)
            }
        }
        .onChange(of: duo.winSize) { _ in
            if let column {
                SubpageLayout.logDecision(
                    column: column, page: title)
            }
        }
        // 设置族右滑返回重申（feat_nav_swipe_back）：
        // 本容器是设置/诊断/回收等子页共用面，探针
        // 入窗即接管系统手势裁决，子页零逐页接线。
        .background(NavSwipeBackProbe())
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct SectionHeader: View {
    var text: String
    /// 顶距覆盖（默认 24 不变）：设置页首组与诊断页
    /// 「当天日志」组按 Web 内联口径改 4（批 E）。
    var topPad: CGFloat = 24
    /// 标题色覆盖（默认次级不变）：备份页节标题按
    /// C2 级联口径走 glass-label（批 E）。
    var tint: Color = T.textSecondary
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    var body: some View {
        Text(text)
            .font(FontFactory.font(size: f14, weight: .bold))
            .foregroundStyle(tint)
            .tracking(0.3)
            // 组头大写（S8）：Web .section-header 带
            // text-transform: uppercase——中文无字形
            // 变化、en-US 等语境才生效，系统呈现承接。
            .textCase(.uppercase)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
            .padding(.top, topPad
                     * SubpageLayout.tier.chromeScale)
            .padding(.bottom, 6
                     * SubpageLayout.tier.chromeScale)
    }
}

/// 备份页专用节标题（S3，Web .backup-section-title
/// panels.css:57）：13px/正常档（原 500、两档改
/// 判归正常）、glass-label、uppercase、
/// 字距 0.5、padding 0/4、上下 margin 8——与通用
/// SectionHeader（14/粗体）是两个形态，不可代用。
struct BackupSectionTitle: View {
    var text: String
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    var body: some View {
        Text(text)
            .font(FontFactory.font(size: f13, weight: .regular))
            .foregroundStyle(T.glassLabel)
            .tracking(0.5)
            .textCase(.uppercase)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
            .padding(.top, 8)
            .padding(.bottom, 8)
    }
}

struct SetRow: View {
    var title: String
    var meta: String? = nil
    /// 警示后缀（B3/B4）：主 meta 保持 glass-label
    /// 色，仅后缀段着 warning 色、以空格续接。
    var warnSuffix: String? = nil
    var icon: String? = nil
    var chevron: Bool = true
    var action: () -> Void
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    private var f18: CGFloat {
        FontFactory.scaledSize(18, style: .body)
    }
    // 字形封顶同源度量（impl_dt_layout_resilience）。
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 11) {
                if let icon {
                    Image(systemName: icon)
                        // 字形封顶：callout 字形在大字号
                        // 档达 ≈52pt、溢出 24 槽压标题——
                        // 封顶至槽宽 24，默认档逐值不变。
                        .font(FontFactory.font(size: min(f16, 24), weight: .regular))
                        .foregroundStyle(T.accent)
                        .frame(
                            width: 24
                                * SubpageLayout.tier
                                    .chromeScale,
                            height: 24
                                * SubpageLayout.tier
                                    .chromeScale)
                }
                // 标题→meta 盒距 6（M1）：Web
                // .item-left gap 4 + .set-row
                // .item-meta margin-top 2 合成。
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(FontFactory.font(size: f16, weight: .bold))
                        .foregroundStyle(T.textMain)
                    if let meta {
                        // meta 色（C2）：Web .item-meta
                        // 经级联覆盖实际渲染 glass-label
                        // 色，两端统一走 T.glassLabel。
                        HStack(spacing: 0) {
                            Text(meta)
                                .foregroundStyle(T.glassLabel)
                            if let warnSuffix {
                                Text(" " + warnSuffix)
                                    .foregroundStyle(T.warning)
                            }
                        }
                        .font(FontFactory.font(size: f12, weight: .regular))
                    }
                }
                Spacer()
                if chevron {
                    Text("›")
                        .font(FontFactory.font(size: f18, weight: .regular))
                        .foregroundStyle(
                            T.textSecondary.opacity(0.45))
                }
            }
            .padding(.horizontal, 16
                     * SubpageLayout.tier.rowPadH)
            .padding(.vertical, 14
                     * SubpageLayout.tier.rowPadV)
            .contentShape(Rectangle())
        }
        .buttonStyle(RowPressStyle(radius: 0))
    }
}

/// 备份页专用行（S6，Web .backup-row panels.css:78）：
/// 内距 16/18、图标槽 28（Web 为专用蓝色描边 SVG，
/// 原生 SF 同色承接、槽宽对齐）、标题 16（650→600
/// 定案口径）、描述 13 且走 .backup-row-desc 的
/// glass-label 色、右箭 18 @45%。与 SetRow（设置导
/// 航行）是两个形态，不再借用。
struct BackupRow: View {
    var title: String
    var desc: String
    var icon: String
    var action: () -> Void
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    private var f18: CGFloat {
        FontFactory.scaledSize(18, style: .body)
    }
    // 字形封顶同源度量（impl_dt_layout_resilience）。
    private var f17: CGFloat {
        FontFactory.scaledSize(17, style: .body)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    // 字形封顶：body 字形在大字号档达
                    // ≈55pt、溢出 28 槽压标题——封顶至
                    // 槽宽 28，默认档逐值不变。
                    .font(FontFactory.font(size: min(f17, 28), weight: .regular))
                    .foregroundStyle(T.accent)
                    .frame(
                        width: 28
                            * SubpageLayout.tier
                                .chromeScale,
                        height: 28
                            * SubpageLayout.tier
                                .chromeScale,
                        alignment: .leading)
                // 标题→描述 6（.backup-row-title
                // margin-bottom 6）。
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(FontFactory.font(size: f16, weight: .bold))
                        .foregroundStyle(T.textMain)
                    Text(desc)
                        .font(FontFactory.font(size: f13, weight: .regular))
                        .foregroundStyle(T.glassLabel)
                }
                Spacer()
                Text("›")
                    .font(FontFactory.font(size: f18, weight: .regular))
                    .foregroundStyle(
                        T.textSecondary.opacity(0.45))
            }
            .padding(.horizontal, 18
                     * SubpageLayout.tier.rowPadH)
            .padding(.vertical, 16
                     * SubpageLayout.tier.rowPadV)
            .contentShape(Rectangle())
        }
        .buttonStyle(RowPressStyle(radius: 0))
    }
}

// ── 设置页（对齐 Web SettingsView） ─────────────────
struct SettingsView: View {
    @ObservedObject var library: Library
    @EnvironmentObject private var langStore: LangStore
    @Environment(\.dismiss) private var dismiss
    @StateObject private var nav = SettingsNav()
    @AppStorage("lastExportTs") private var lastExportTs: Double = 0
    @AppStorage("lastEditTs") private var lastEditTs: Double = 0
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f13_6: CGFloat {
        FontFactory.scaledSize(13.6, style: .footnote)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }

    final class SettingsNav: ObservableObject {
        #if MOMENT_SIM_SCREENSHOTS
        // 模拟器截图 harness（sim 构建专属旗，生产包
        // 不编入）：scene=recycle 时预置回收子页路由。
        init() {
            switch SimScene.current {
            case "recycle": route = .recycle
            case "settings-permissions": route = .permissions
            case "settings-backup", "settings-backup-export",
                 "settings-backup-export-dark": route = .backup
            case "kb-corner2-weather",
                 "kb-corner2-weather-dark",
                 "kb-corner2-weather-off": route = .weather
            case "subpage-diaglog",
                 "subpage-diaglog-backtap",
                 "subpage-advanced": route = .advanced
            case "subpage-backup": route = .backup
            case "subpage-bridge": route = .advanced
            default: break
            }
        }
        #endif
        /// 子页打开单点（fix_nav_push_animation，
        /// 与 NavState.openSettings 同因）：行点按/
        /// 自检动作全经本点包 withAnimation，
        /// 编程式 destination push 才有原生进入
        /// 过渡；绑定回写 route=nil 不经本点。
        func open(_ sub: Sub) {
            withAnimation { route = sub }
        }
        // 路由迁移打点（fix_settings_step4_
        // witness 改判）：SET route 行的产线
        // 在本 setter 单点——route 的全部写入
        // （行点按、自检锚动作、系统 dismiss
        // 经 navigationDestination 绑定回写）
        // 恒过此点，id 真变即写时落行，与视
        // 图生命周期无关。旧产线挂根面
        // .onChange 视图消费者：其触发系于根
        // 面渲染/更新周期，快速连续导航（根
        // 面持续被覆盖/转场中）下 →nil 迁移
        // 可不被采样成行——0.9.82 装机步 4
        // dismiss 真回根（根面在席直读
        // route=""）而 (root) 行缺失、真人节
        // 奏返回则成对落行，即此采样差。判据
        // （场景 return_diag_witness 逐步窗
        // 内须见该行）一字未动、只迁产线，
        // 定因全文见该报告。
        @Published var route: Sub? {
            didSet {
                let oldId = oldValue?.id ?? ""
                let newId = route?.id ?? ""
                guard oldId != newId else { return }
                DiagLog.shared.log(.trace,
                    "SET route ->"
                    + (newId.isEmpty
                        ? "(root)" : newId))
            }
        }
    }

    /// MCP 桥协调器（M1）：自检锚 bridgeLink 状态
    /// 随链路状态走（桥行本体随 P-07 迁高级页、
    /// meta 派生在该页同式承接）。
    @ObservedObject private var bridge =
        BridgeCoordinator.shared

    // Hashable 显式声明（fix_settings_bridge_
    // return_step4）：navigationDestination
    // (item:) 的 item 型约束；无关联值枚举本
    // 有自动一致性，显式写明供约束面直读。
    enum Sub: Identifiable, Hashable {
        case backup, gestures, language, advanced,
             weather, permissions, recycle
        var id: String {
            switch self {
            case .backup: return "backup"
            case .gestures: return "gestures"
            case .language: return "language"
            case .advanced: return "advanced"
            case .weather: return "weather"
            case .permissions: return "permissions"
            case .recycle: return "recycle"
            }
        }
    }

    // 主页天气行副标题 = 固定说明键
    // settings.weather_sub（数据源令牌配置），
    // 不再合成双 key 来源状态；逐源状态只在
    // WeatherView 二级页呈现（sourceWord /
    // effectiveText，键 builtin/custom/unset /
    // effective_* 仍归该页消费）。

    /// 新鲜度（Web 口径）：上次备份 {when}；≥2 天追加
    /// 「· {n} 天前」；超 7 天且期间有编辑 → 警示。
    private var backupStale: Bool {
        guard lastExportTs > 0 else { return false }
        let age = Date().timeIntervalSince1970 - lastExportTs
        return age > 7 * 86400 && lastEditTs > lastExportTs
    }

    /// 主文案（B2）：未备份 = 「尚未导出过备份」
    /// （settings.backup_never）；否则「上次备份
    /// {when}」，≥2 天以「 · 」续天数段。
    private var freshnessMain: String {
        if lastExportTs <= 0 {
            return Lang.t("settings.backup_never")
        }
        var s = Lang.tf("settings.backup_fresh",
                        ["when": Fmt.backupWhen(lastExportTs)])
        let days = Int((Date().timeIntervalSince1970
            - lastExportTs) / 86400)
        if days >= 2 {
            s += " · " + Lang.tf(
                "settings.backup_days_ago",
                ["n": "\(days)"])
        }
        return s
    }

    /// 警示后缀（B3/B4）：仅此段着 warning 色、以
    /// 空格续接主文案（Web settings.rs 口径）。
    private var freshnessWarn: String? {
        backupStale
            ? Lang.t("settings.backup_stale_warn") : nil
    }

    // 设置分组四段（大屏双栏抽取）：段本体与原
    // 单列逐字同体，只改组装方式。
    private var appearanceSection: some View {
        VStack(alignment: .leading, spacing: 0) {
                    SectionHeader(
                        text: Lang.t("settings.appearance"),
                        topPad: 4)
                    // 外观卡（fix_settings_reorg）：文字
                    // 大小 + 语言两行同卡——语言行自数据
                    // 组迁入（用户 2026-11-28 定案：语言
                    // 归外观栏），行本体/路由/meta 派生
                    // 零改动、只改归属。
                    VStack(spacing: 0) {
                        // 文字大小行（feat_text_size，
                        // 用户 2026-11-29 改判）：默认
                        // 跟随系统（Dynamic Type）仍是
                        // 底座，行改为可点击行内展开 +
                        // 可选 App 自定义档（FontHub 单
                        // 点覆盖）——行本体/展开/控件全
                        // 在 MomentTextSize.swift，本处
                        // 只留落点，行构造与喂点已迁出。
                        TextSizeRow()
                        rowDivider
                        // 语言行 meta = 当前生效语言本
                        // 名（随 store 解析/选定走，不
                        // 再写死「简体中文」，立项 I2）。
                        SetRow(title: Lang.t("settings.language"),
                               meta: LangStore.nativeName(
                                   langStore.code)) {
                            nav.open(.language)
                        }
                    }
                    .glassCard(radius: Radius.cardL)
        }
    }

    private var dataSection: some View {
        VStack(alignment: .leading, spacing: 0) {
                    // 组距账（S1）：外观卡 = Web
                    // .list-group 口径 margin-bottom
                    // 24 + page-gap 12 + 组头内联 4
                    // = 40（卡底→数据组头文字）。
                    SectionHeader(text: Lang.t("settings.data"),
                                  topPad: 40)
                    VStack(spacing: 0) {
                        SetRow(title: Lang.t("settings.backup"),
                               meta: freshnessMain,
                               warnSuffix: freshnessWarn) {
                            nav.open(.backup)
                        }
                        rowDivider
                        // 回收页行（feat_recycle_bin）：
                        // 数据区第二行——与备份行语义邻
                        // 接（数据出库 ↔ 数据删除管
                        // 理）；meta = 回收集计数，与
                        // 待删集同源单点派生（集空不
                        // 显，避免常驻零噪声）。
                        SetRow(title: Lang.t("recycle.title"),
                               meta: library.pendingDeletions
                                   .isEmpty ? nil
                                   : "\(library.pendingDeletions.count)") {
                            nav.open(.recycle)
                        }
                        rowDivider
                        // 权限中心（impl_permission_
                        // center）：声明矩阵的运行时
                        // 收口——逐项真读状态、可请求
                        // 项在页内走各自框架正道 API。
                        SetRow(title: Lang.t("perm.title"),
                               meta: Lang.t(
                                   "perm.settings_sub")) {
                            nav.open(.permissions)
                        }
                        rowDivider
                        // 天气行移入数据组末位
                        // （fix_settings_reorg）：原独立
                        // 天气组整栏退役（组头/独立卡零
                        // 残留），行本体/副标题键/路由零
                        // 改动。落点 = 末位：低频令牌配
                        // 置、权重最末，且与其原位于数
                        // 据组之后的相对序等价。
                        // P-07 再改判（2026-12-03，用
                        // 户令审计产品项并行处理）：诊
                        // 断/桥两运维面收进「高级」二
                        // 级页（AdvancedView），其入
                        // 口行置于天气行之后为数据组
                        // 新末位；天气行本体/副标题键
                        // /路由仍零改动，用户功能（备
                        // 份/回收/权限/天气）层级与顺
                        // 序不变。
                        SetRow(title: Lang.t("settings.weather"),
                               meta: Lang.t(
                                   "settings.weather_sub")) {
                            nav.open(.weather)
                        }
                        rowDivider
                        SetRow(title: Lang.t("settings.advanced")) {
                            nav.open(.advanced)
                        }
                    }
                    .glassCard(radius: Radius.panel)
        }
    }

    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
                    // 手势评估独立栏
                    // （fix_settings_reorg，用户
                    // 2026-11-28 定案单独成栏）：自数
                    // 据组迁出、栏内只此一行；行本体/
                    // 路由零改动。组距账（S1）：数据
                    // 卡 = Web .backup-card 口径
                    // margin-bottom 16 + page-gap 12
                    // + 组头内联 4 = 32。命名处置：
                    // 组头栏标签用 settings.tips
                    // （「使用技巧」，用户 2026-11-28
                    // 改判拆键）、入口行原与目标
                    // 页共用 gestures.title、本笔
                    // 再拆：行用
                    // settings.gesture_quick_view
                    // （「手势速览」，用户
                    // 2026-11-28 定）、页标题保留
                    // gestures.title，三键分工。
                    SectionHeader(
                        text: Lang.t("settings.tips"),
                        topPad: 32)
                    SetRow(title: Lang.t("settings.gesture_quick_view"),
                           meta: Lang.t(
                               "gestures.settings_sub")) {
                        nav.open(.gestures)
                    }
                    .glassCard(radius: Radius.panel)
        }
    }

    /// 联系行（线 AH，用户裁定 B）：双列时上下叠（标签
    /// 上、邮箱下、完整不截断），单列横排逐值不变；形态
    /// 只读 settingsContactStacked 令牌，纵距 6 同 M1。
    private var contactRow: some View {
        Group {
            if SubpageLayout.tier.settingsContactStacked {
                VStack(alignment: .leading, spacing: 6) {
                    contactLabel
                    contactEmail
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack {
                    contactLabel
                    Spacer()
                    contactEmail
                }
            }
        }
        .padding(.horizontal, 16 * SubpageLayout.tier.rowPadH)
        .padding(.vertical, 14 * SubpageLayout.tier.rowPadV)
        .onAppear { logContactDecision() }
        .onChange(of: SubpageLayout.tier.settingsContactStacked) {
            logContactDecision()
        }
    }

    private var contactLabel: some View {
        Text(Lang.t("settings.contact"))
            .font(FontFactory.font(size: f16, weight: .bold))
            .foregroundStyle(T.textMain)
    }

    private var contactEmail: some View {
        // 值字号（M7）：Web 关于行内联 0.85rem ≈ 13.6。
        Text("overcanopies@gmail.com")
            .font(FontFactory.font(size: f13_6, weight: .regular))
            .foregroundStyle(T.textSecondary)
            .lineLimit(1)
    }

    /// 联系行决策行（L1，线 AH）：邮箱/标签内在宽经
    /// FontFactory 单点量测，可用宽认列宽令牌派生（双列
    /// 列宽=(可用宽−28)/2、卡垫 32×rowPadH，横排再扣
    /// 标签宽+8）；trunc=1 即截断，景认 stacked+trunc=0。
    private func logContactDecision() {
        let tier = SubpageLayout.tier
        let stacked = tier.settingsContactStacked
        let usable = tier.usableContentWidth(.wide)
        let colW = tier.settingsTwoColumn
            ? (usable - 28) / 2 : usable
        let inner = colW - 32 * tier.rowPadH
        let emailW = ("overcanopies@gmail.com"
            as NSString).size(withAttributes: [
                .font: FontFactory.baseFont(
                    size: f13_6)]).width
        let labelW = (Lang.t("settings.contact")
            as NSString).size(withAttributes: [
                .font: FontFactory.baseFont(
                    size: f16, weight: .bold)]).width
        let avail = stacked
            ? inner : inner - labelW - 8
        let trunc = emailW > avail + 0.5 ? 1 : 0
        DiagLog.shared.log(.info,
            "SETTINGS contact form="
            + (stacked ? "stacked" : "inline")
            + " emailW=\(Int(emailW.rounded()))"
            + " avail=\(Int(avail.rounded()))"
            + " trunc=\(trunc)"
            + " twoCol=\(tier.settingsTwoColumn ? 1 : 0)"
            + " src=settings")
    }

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 0) {
                    // 组距账（S1）：手势卡与数据组
                    // 同型导航行卡（.backup-card 口径
                    // margin-bottom 16）+ page-gap
                    // 12 + 组头内联 4 = 32（前置卡
                    // 由天气卡改手势卡、同口径值不
                    // 变）。
                    SectionHeader(text: Lang.t("settings.about"),
                                  topPad: 32)
                    VStack(spacing: 0) {
                        HStack {
                            Text(Lang.t("settings.version"))
                                .font(FontFactory.font(size: f16, weight: .bold))
                                .foregroundStyle(T.textMain)
                            Spacer()
                            Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "")
                                .font(FontFactory.font(size: f14, weight: .regular))
                                .foregroundStyle(T.textSecondary)
                        }
                        .padding(.horizontal, 16
                                 * SubpageLayout.tier
                                     .rowPadH)
                        .padding(.vertical, 14
                                 * SubpageLayout.tier
                                     .rowPadV)
                        rowDivider
                        contactRow
                    }
                    .glassCard(radius: Radius.panel)
        }
    }

    var body: some View {
        ChromeView(title: Lang.t("settings.title"),
                   onBack: { dismiss() },
                   column: .wide) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // 大屏双栏（子页布局令牌）：分组
                    // 独立、large 档左右两栏（左外观/
                    // 技巧/关于、右数据），单列档分组
                    // 顺序与间距逐值不变。
                    if SubpageLayout.tier
                        .settingsTwoColumn {
                        HStack(alignment: .top,
                               spacing: 28) {
                            VStack(alignment: .leading,
                                   spacing: 0) {
                                appearanceSection
                                tipsSection
                                aboutSection
                            }
                            .frame(maxWidth: .infinity)
                            VStack(alignment: .leading,
                                   spacing: 0) {
                                dataSection
                            }
                            .frame(maxWidth: .infinity)
                        }
                    } else {
                        appearanceSection
                        dataSection
                        tipsSection
                        aboutSection
                    }




                    Text(Lang.t("settings.footer"))
                        .font(FontFactory.font(size: f12, weight: .regular).italic())
                        .foregroundStyle(
                            T.textSecondary.opacity(0.8))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 12)
                }
                .settingsContentFrame(.wide)
            }
        }
        // 呈现形态改判（fix_settings_bridge_
        // return_step4）：旧形 isPresented 派生
        // 绑定 + switch 现读 nav.route 构造目标
        // 页——呈现态有两份表示（布尔绑定与路
        // 由值），桥腿装机实证 closeRoute 写
        // nil 后呈现不退（桥页双次 onAppear=
        // 目标页构造身份抖动、根面 onAppear 不
        // 再触发、5s 轮询全窗桥面在席；同跑天
        // 气/诊断腿同形可回，缺陷专栖本层与桥
        // 目标的组合，定因见报告）。改 item 形
        // 态：呈现态即路由值本身（单份表示），
        // 目标页由 item 值构造（身份随 item），
        // route=nil 即退场、无派生绑定可失同步。
        // 行为等价：七页本体/系统 push-pop 转
        // 场/返回钮 dismiss（写 item=nil 同路）
        // /行点按与自检动作的 route 写入点全
        // 不变。
        // 组版构建门改判（0.9.78 组版）：构建
        // target 恒 iOS 16.0，navigationDest-
        // ination(item:) 为 iOS 17+ API、直用
        // 构建段类型面报错——改经 Settings-
        // DestinationModifier 可用性双形：iOS
        // 17+ 走 item 单份表示（本线根治形
        // 态、现行设备全覆盖），iOS 16 回退旧
        // 派生形；目标页构造收单点 Settings-
        // SubPage（两形共用、七页只此一处），
        // BR126-2 改判为旧形隔离单例锁（回退
        // 支恰一处）。target 抬 17 与否属产品
        // 裁定、不在本批。
        // 急修再改判（fix_settings_tap_dead，
        // 0.9.78 装机实报）：双形形态装机全
        // 灭——设置页几乎所有行点按无呈现
        // （Diag 实证 route 写入全落、1 秒内
        // 连写四值而无一呈现留存；文字大小
        // 行内展开同窗正常，命中面无恙）；
        // 缺陷专栖「目的地注册经 ViewModi-
        // fier 间接层 + 可用性条件分支」
        // 这一全 App 唯一形态（其余目的地皆
        // body 直挂）。用户 2026-11-30 已裁
        // target 抬 17 + 回退支退役——本笔
        // 先行：目的地回 body 直挂 item 单份
        // 表示（桥线根治原形），双形 modif-
        // ier 与 16 回退支整组删除（构建面
        // target 抬升由 chore/ios-target-17
        // 线同批承接，衔接账见报告）。行为
        // 等价：七页本体/转场/写入点不变，
        // 目标页构造仍收 SettingsSubPage
        // 单点。
        .navigationDestination(item: Binding(
            get: { nav.route },
            set: { nav.route = $0 })) { sub in
            SettingsSubPage(sub: sub,
                            library: library)
        }
        // 路由迁移打点产线已迁模型层单点
        // （SettingsNav.route 的 didSet：
        // 写时落行、不经视图生命周期消费
        // 者），见该处沿革注与报告
        // fix_settings_step4_witness.md。
        // 本处旧 .onChange 产线整组退役、
        // 不留双产线（同迁移双行会污染序
        // 列判读）。
        .onAppear {
            // 页进入行（G5，Web SET settings enter 口
            // 径；转场后缀原生系统转场改判不带）。
            DiagLog.shared.log(.trace, "SET settings enter")
        }
        // 自检驱动注册（U5）：设置根面——分组结
        // 构读 + 二级页路由动作（与各 SetRow 点按
        // 同体：直写 nav.route）；语言呈现腿经
        // LangStore 读本面 lang 状态对读。
        // closeRoute 语义注（fix_bridge_return_
        // step4_adjudicate）：开页直写与行点按
        // 同体；关页 nil 直写仅为模型层驱动——
        // 产品返回恒经目标页返回钮 dismiss（全
        // 仓产品码无直写 nil 处），断言级回根
        // 须经目标页面条目的 dismiss 动作驱动
        // （桥腿 bridgeStep 先例），不得以本动
        // 作的模型读数冒充呈现回根。
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.view", kind: "page",
                instance: "-",
                actions: [
                    "openBackup": { _ in
                        nav.open(.backup)
                    },
                    "openRecycle": { _ in
                        nav.open(.recycle)
                    },
                    "openLanguage": { _ in
                        nav.open(.language)
                    },
                    "openGestures": { _ in
                        nav.open(.gestures)
                    },
                    "openAdvanced": { _ in
                        nav.open(.advanced)
                    },
                    "openWeather": { _ in
                        nav.open(.weather)
                    },
                    "openPermissions": { _ in
                        nav.open(.permissions)
                    },
                    "closeRoute": { _ in
                        nav.route = nil
                    },
                ],
                state: [
                    "route": { nav.route?.id ?? "" },
                    "lang": { langStore.code },
                    "bridgeLink": { bridge.linkState },
                    "sections": {
                        "appearance,data,gestures,about"
                    },
                    "version": {
                        Bundle.main.object(
                            forInfoDictionaryKey:
                                "CFBundleShortVersionString")
                            as? String ?? ""
                    },
                ])
        })
    }

    private var rowDivider: some View {
        // 分隔线色（M8）：Web --border-color
        // 浅 0.05 / 深 0.10 = T.borderSoft；此前
        // glassBorder 0.16 × 0.5 ≈ 0.08 两头都偏。
        Rectangle()
            .fill(T.borderSoft)
            .frame(height: 0.5)
            .padding(.horizontal, 16)
    }
}

// 设置二级页单一构造点（0.9.78 组版构建门
// 改判立、fix_settings_tap_dead 沿用）：目
// 的地直挂形态的目标页构造收此一处，七页
// 本体与原 switch 逐项同序同体（回收页
// feat_recycle_bin 加入为第八页；P-07 诊
// 断/桥两页随高级页收纳迁出、改由
// AdvancedView 页内构造，本点以
// AdvancedView 替之，页数八→七）。
private struct SettingsSubPage: View {
    let sub: SettingsView.Sub
    let library: Library

    var body: some View {
        switch sub {
        case .backup:
            BackupView(library: library)
        case .recycle:
            RecycleBinView(library: library)
        case .gestures:
            GesturesView()
        case .language:
            LanguageView()
        case .advanced:
            AdvancedView(library: library)
        case .weather:
            WeatherView()
        case .permissions:
            PermissionsView()
        }
    }
}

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
    }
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
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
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

    var body: some View {
        ZStack(alignment: .top) {
            content()
            HStack {
                if let leadingOverride = leadingOverride {
                    leadingOverride
                } else {
                    Button(action: onBack) {
                        Image(systemName: Icons.chevronLeft)
                            .font(FontFactory.font(size: f17, weight: .bold))
                            .foregroundStyle(T.textMain)
                            .frame(width: 46, height: 46)
                            .glassControl(radius: Radius.pill)
                    }
                    // 无障碍标签（audit_full_20261129
                    // G-9）：纯图标钮 VoiceOver 只读
                    // 图形名——设置族通用返回钮补通用
                    // 返回键（五语 common.back_aria）。
                    .accessibilityLabel(
                        Lang.t("common.back_aria"))
                }
                Spacer()
                if let trailing = trailing {
                    trailing
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 7)
            CompactTitle(text: title)
                .padding(.top, 11)
        }
        .background(T.bg)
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
            .padding(.top, topPad)
            .padding(.bottom, 6)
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
                        .frame(width: 24, height: 24)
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
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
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
                    .frame(width: 28, height: 28,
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
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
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
                DiagLog.shared.log(.info,
                    "SET route ->"
                    + (newId.isEmpty
                        ? "(root)" : newId))
            }
        }
    }

    /// MCP 桥协调器（M1）：桥行 meta 随链路状态走。
    @ObservedObject private var bridge =
        BridgeCoordinator.shared

    // Hashable 显式声明（fix_settings_bridge_
    // return_step4）：navigationDestination
    // (item:) 的 item 型约束；无关联值枚举本
    // 有自动一致性，显式写明供约束面直读。
    enum Sub: Identifiable, Hashable {
        case backup, gestures, language, diag, bridge,
             weather, permissions, recycle
        var id: String {
            switch self {
            case .backup: return "backup"
            case .gestures: return "gestures"
            case .language: return "language"
            case .diag: return "diag"
            case .bridge: return "bridge"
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

    var body: some View {
        ChromeView(title: Lang.t("settings.title"),
                   onBack: { dismiss() }) {
            ScrollView {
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
                            nav.route = .language
                        }
                    }
                    .glassCard(radius: Radius.cardL)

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
                            nav.route = .backup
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
                            nav.route = .recycle
                        }
                        rowDivider
                        SetRow(title: Lang.t("settings.diag")) {
                            nav.route = .diag
                        }
                        rowDivider
                        // MCP 桥行（M1）：meta = 当前
                        // 链路状态文案（协调器状态键）。
                        SetRow(title: Lang.t("settings.bridge"),
                               meta: Lang.t(
                                   bridge.linkStateKey)) {
                            nav.route = .bridge
                        }
                        rowDivider
                        // 权限中心（impl_permission_
                        // center）：声明矩阵的运行时
                        // 收口——逐项真读状态、可请求
                        // 项在页内走各自框架正道 API。
                        SetRow(title: Lang.t("perm.title"),
                               meta: Lang.t(
                                   "perm.settings_sub")) {
                            nav.route = .permissions
                        }
                        rowDivider
                        // 天气行移入数据组末位
                        // （fix_settings_reorg）：原独立
                        // 天气组整栏退役（组头/独立卡零
                        // 残留），行本体/副标题键/路由零
                        // 改动。落点 = 末位：低频令牌配
                        // 置、权重最末，且与其原位于数
                        // 据组之后的相对序等价。
                        SetRow(title: Lang.t("settings.weather"),
                               meta: Lang.t(
                                   "settings.weather_sub")) {
                            nav.route = .weather
                        }
                    }
                    .glassCard(radius: Radius.panel)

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
                        nav.route = .gestures
                    }
                    .glassCard(radius: Radius.panel)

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
                            Text("0.9.103")
                                .font(FontFactory.font(size: f14, weight: .regular))
                                .foregroundStyle(T.textSecondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        rowDivider
                        HStack {
                            Text(Lang.t("settings.contact"))
                                .font(FontFactory.font(size: f16, weight: .bold))
                                .foregroundStyle(T.textMain)
                            Spacer()
                            Text("overcanopies@gmail.com")
                                // 值字号（M7）：Web 关于
                                // 行内联 0.85rem ≈ 13.6。
                                .font(FontFactory.font(size: f13_6, weight: .regular))
                                .foregroundStyle(T.textSecondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                    }
                    .glassCard(radius: Radius.panel)

                    Text(Lang.t("settings.footer"))
                        .font(FontFactory.font(size: f12, weight: .regular).italic())
                        .foregroundStyle(
                            T.textSecondary.opacity(0.8))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 12)
                }
                .settingsContentFrame()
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
            DiagLog.shared.log(.info, "SET settings enter")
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
                        nav.route = .backup
                    },
                    "openRecycle": { _ in
                        nav.route = .recycle
                    },
                    "openLanguage": { _ in
                        nav.route = .language
                    },
                    "openGestures": { _ in
                        nav.route = .gestures
                    },
                    "openDiag": { _ in
                        nav.route = .diag
                    },
                    "openBridge": { _ in
                        nav.route = .bridge
                    },
                    "openWeather": { _ in
                        nav.route = .weather
                    },
                    "openPermissions": { _ in
                        nav.route = .permissions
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
// 的地直挂形态的目标页构造收此一处，八页
// 本体与原 switch 逐项同序同体（回收页
// feat_recycle_bin 加入为第八页）。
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
        case .diag:
            DiagView(library: library)
        case .bridge:
            BridgeSettingsView()
        case .weather:
            WeatherView()
        case .permissions:
            PermissionsView()
        }
    }
}

// ── 备份页（Web 口径：导出先确认、导入先选文件校验
// 后确认、页内 toast、最近操作结构化、新鲜度横幅） ──
struct BackupView: View {
    @ObservedObject var library: Library
    @EnvironmentObject private var langStore: LangStore
    @Environment(\.dismiss) private var dismiss
    @StateObject private var ui = BackupUI()
    @AppStorage("lastExportTs") private var lastExportTs: Double = 0
    @AppStorage("lastEditTs") private var lastEditTs: Double = 0
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    private var f18: CGFloat {
        FontFactory.scaledSize(18, style: .body)
    }
    private var f19: CGFloat {
        FontFactory.scaledSize(19, style: .title3)
    }
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f9: CGFloat {
        FontFactory.scaledSize(9, style: .caption2)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }

    final class BackupUI: ObservableObject {
        @Published var confirmExport = false
        /// 备份重活进行中（audit_perf_data F5）：
        /// 导出/校验/导入在 Library.backupQueue
        /// 后台执行期间置位，入口行禁用防并发重
        /// 入；完成回主线程收口时落回。
        @Published var backupBusy = false
        @Published var showImporter = false
        @Published var confirmImport = false
        @Published var shareURL: URL?
        @Published var toast: Toast?
        struct Toast: Identifiable {
            let id = UUID()
            var text: String
            var isError: Bool
        }
    }

    private var stale: Bool {
        guard lastExportTs > 0 else { return false }
        let age = Date().timeIntervalSince1970 - lastExportTs
        return age > 7 * 86400 && lastEditTs > lastExportTs
    }

    private var ops: [Library.BackupOp] {
        Library.loadOps()
    }

    // hero 描述（M2 分段拼接）：五段 Text 链在
    // body 内联会触发类型检查超时，逐段落 let
    // 后逐步组合；段内容与颜色口径不变（分隔
    // 点 glassLabel.opacity(0.3)）。段色必须用
    // foregroundColor（返回 Text 本体）；用
    // foregroundStyle 段会变成 some View——
    // 不再是 Text，五段 + 拼接先超时、拆开后
    // 直接类型不成立（0.9.43 构建实证）。
    private var heroDesc: Text {
        let seg1 = Text(Lang.t("backup.last") + " "
                        + Fmt.backupWhen(lastExportTs))
            .foregroundColor(T.glassLabel)
        let sep1 = Text(" · ")
            .foregroundColor(T.glassLabel.opacity(0.3))
        let seg2 = Text("\(library.memos.count) "
                        + Lang.t("backup.memos"))
            .foregroundColor(T.glassLabel)
        let sep2 = Text(" · ")
            .foregroundColor(T.glassLabel.opacity(0.3))
        let seg3 = Text(
            "\(library.referencedAttachmentCount()) "
            + Lang.t("backup.attachments"))
            .foregroundColor(T.glassLabel)
        // 五段一次相加仍超时：两两相加、每步显式
        // 标注 Text 类型，逐段收窄类型检查。
        let left: Text = seg1 + sep1
        let mid: Text = left + seg2
        let right: Text = mid + sep2
        return right + seg3
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ChromeView(title: Lang.t("settings.backup"),
                       onBack: { dismiss() }) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        // 标题→描述间距 19（M2）：Web
                        // .backup-hero-title margin-bottom
                        // 5 + .backup-hero-top margin-bottom
                        // 14 合成。
                        VStack(alignment: .leading, spacing: 19) {
                            // hero 度量（S5，Web .backup-hero）：
                            // 标题 18/700、卡 radius 30、
                            // padding 18。
                            Text(Lang.t("backup.hero_title"))
                                .font(FontFactory.font(size: f18, weight: .bold))
                                .foregroundStyle(T.textMain)
                            // 描述（M2）：分隔点在 Web 为
                            // 独立 span opacity 0.3，分段
                            // 拼接承接（各段自带色，外层
                            // 只给字号避免覆盖段色）。
                            heroDesc
                                .font(FontFactory.font(size: f13, weight: .regular))
                        }
                        .frame(maxWidth: .infinity,
                               alignment: .leading)
                        .padding(18)
                        .glassCard(radius: Radius.panelHero)

                        // 超期横幅（C3）：独立横幅卡——
                        // radius 30、0.5px warning 边、
                        // 内距横 18 纵 12、13px/1.5
                        // warning 色，hero 后下距 18。
                        if stale {
                            Text(Lang.t("backup.stale_banner"))
                                .font(FontFactory.font(size: f13, weight: .regular))
                                .lineSpacing(6.5)
                                .foregroundStyle(T.warning)
                                .frame(maxWidth: .infinity,
                                       alignment: .leading)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 12)
                                .background(
                                    T.contentBg,
                                    in: RoundedRectangle(
                                        cornerRadius: Radius.panelHero))
                                .overlay(
                                    RoundedRectangle(
                                        cornerRadius: Radius.panelHero)
                                        .stroke(T.warning,
                                                lineWidth: 0.5))
                                .padding(.top, 18)
                        }

                        // Web 备份页无「本地备份」节标题
                        // （C4 已删）：hero/横幅后直入行卡，
                        // 间隔沿 hero 下距口径 18。
                        VStack(spacing: 0) {
                            // 导出/导入行（S6）：专用
                            // BackupRow（Web .backup-row
                            // 度量），不再借 SetRow。
                            BackupRow(
                                title: Lang.t(
                                    "backup.export_title"),
                                desc: Lang.t(
                                    "backup.export_desc"),
                                icon: Icons.squareAndArrowUp) {
                                ui.confirmExport = true
                            }
                            Rectangle()
                                .fill(T.borderSoft)
                                .frame(height: 0.5)
                                .padding(.horizontal, 18)
                            BackupRow(
                                title: Lang.t(
                                    "backup.import_title"),
                                desc: Lang.t(
                                    "backup.import_desc"),
                                icon: Icons.squareAndArrowDown) {
                                ui.showImporter = true
                            }
                        }
                        .glassCard(radius: Radius.panel)
                        .padding(.top, 18)
                        // 备份重活进行中禁再入
                        // （audit_perf_data F5）。
                        .disabled(ui.backupBusy)

                        Text(Lang.t("backup.icloud_note"))
                            .font(FontFactory.font(size: f13, weight: .regular))
                            // 行高/顶距（M5）：Web
                            // .backup-note 13px/1.55、
                            // margin-top 10。
                            .lineSpacing(7)
                            .foregroundStyle(T.glassLabel)
                            .padding(.horizontal, 4)
                            .padding(.top, 10)

                        if !ops.isEmpty {
                            // 节标题（S3）：Web 专用
                            // .backup-section-title 形态，
                            // 不再借通用 SectionHeader。
                            BackupSectionTitle(
                                text: Lang.t("backup.history"))
                            VStack(spacing: 0) {
                                ForEach(Array(ops.prefix(6)
                                    .enumerated()), id: \.offset) {
                                    idx, op in
                                    opRow(op)
                                    if idx < min(ops.count, 6) - 1 {
                                        Rectangle()
                                            .fill(T.borderSoft)
                                            .frame(height: 0.5)
                                            .padding(
                                                .horizontal, 16)
                                    }
                                }
                            }
                            .glassCard(radius: Radius.panel)
                        }
                    }
                    .settingsContentFrame()
                }
            }
            if let toast = ui.toast {
                // 全宽条（S4，Web .backup-toast）：左右
                // 16、底 = safe + 16（根 ZStack 底即
                // safe 底，与首页撤销条 C-A1 同前提）、
                // radius 28 overlay 档、padding 14/16、
                // gap 10、图标 19 描边形、文案 14/500
                // 行高 1.35；成功图标走 --color-success
                // 绿（此前误用 accent 蓝）。这是备份页
                // 的 toast，与首页撤销条同 Web 组件、
                // 各自实例，口径分开。此前居中胶囊为
                // 自创形态（前轮 C8 残余）。
                HStack(spacing: 10) {
                    Image(systemName: toast.isError
                        ? Icons.exclamationmarkCircle
                        : Icons.checkmarkCircle)
                        .font(FontFactory.font(size: f19, weight: .regular))
                        .foregroundStyle(toast.isError
                            ? T.danger : T.success)
                    Text(toast.text)
                        .font(FontFactory.font(size: f14, weight: .regular))
                        .lineSpacing(5)
                        .foregroundStyle(T.textMain)
                        .frame(maxWidth: .infinity,
                               alignment: .leading)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .overlayCard(radius: Radius.panel)
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
                .transition(.move(edge: .bottom)
                    .combined(with: .opacity))
            }
            if ui.confirmExport || ui.confirmImport {
                backupConfirmSheet
                    .transition(.opacity)
                    .animation(.spring(response: 0.25,
                                       dampingFraction: 0.86),
                               value: ui.confirmExport
                                   || ui.confirmImport)
            }
        }
        .animation(.spring(response: 0.28,
                           dampingFraction: 0.86),
                   value: ui.toast?.id.uuidString ?? "")
        .task(id: ui.toast?.id) {
            guard ui.toast != nil else { return }
            let secs = (ui.toast?.isError ?? false) ? 6.0 : 3.0
            try? await Task.sleep(
                for: .seconds(secs))
            ui.toast = nil
        }

        .fileImporter(isPresented: Binding(
            get: { ui.showImporter },
            set: { ui.showImporter = $0 }),
            allowedContentTypes: [.zip]) { result in
            if case .success(let url) = result {
                library.pickedImportName =
                    url.lastPathComponent
                // 整包校验走后台（audit_perf_data
                // F5）：旧形态 fileImporter 回调里
                // 主线程同步拷贝 + 整包解析，大包
                // 冻结数秒；成败分支与收口不变、
                // 回主线程执行。
                ui.backupBusy = true
                library.stageImportAsync(from: url) { ok in
                    ui.backupBusy = false
                    if ok {
                        ui.confirmImport = true
                    } else {
                        library.recordOp(kind: "import", ok: false,
                                         detail: "")
                        showToast(
                            Lang.t("status.import_invalid"),
                            isError: true)
                    }
                }
            } else if case .failure(let error) = result {
                // 选包失败收口（audit_full_20261129
                // C-1）：旧形态 .failure 完全静默——
                // 系统层选包失败（文件提供方错误/
                // 权限）时用户点完毫无反应、无从排
                // 障。取消静默，其余与校验失败同形
                // 收口（记账 + toast + Diag）。
                if error is CancellationError {
                    DiagLog.shared.log(.info,
                        "IMPORT pick cancelled")
                } else {
                    library.recordOp(kind: "import",
                                     ok: false, detail: "")
                    DiagLog.shared.log(.error,
                        "IMPORT pick failed: \(error)")
                    showToast(
                        Lang.t("status.import_invalid"),
                        isError: true)
                }
            }
        }
        .sheet(isPresented: Binding(
            get: { ui.shareURL != nil },
            set: { if !$0 { ui.shareURL = nil } })) {
            if let url = ui.shareURL {
                ShareSheet(url: url, onComplete: {
                    completed, error in
                    // toast 锚点后移到分享完成（BK-3）：
                    // 「文件已分享」只在分享真实完成时
                    // 弹；取消不弹、失败记 Diag 一行。
                    if completed {
                        showToast(
                            Lang.t("status.shared"),
                            isError: false)
                    } else if let error {
                        DiagLog.shared.log(.warn,
                            "BACKUP 分享未完成: \(error)")
                    }
                })
            }
        }
        .onAppear {
            // 页进入行（G5，Web BACKUP backup enter）。
            DiagLog.shared.log(.info, "BACKUP backup enter")
        }
        // 自检驱动注册（U5）：备份页状态腿——导
        // 出行在位与最近导出时刻读；导出触发本
        // 体走确认底表 + 分享面（系统面归人
        // 工），本面不代行导出。
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.backup",
                kind: "page",
                instance: "-",
                state: [
                    "lastExportTs": {
                        "\(Int(lastExportTs))"
                    },
                    "memoCount": {
                        "\(library.memos.count)"
                    },
                ])
        })
    }

    /// 备份确认底表（C6 定案形态）：透明遮罩点按取
    /// 消；卡左右 14、底距 safe+14、max-width 600、
    /// radius 28；标题 18/700 居中、消息 13/1.45 次
    /// 级居中；按钮纵列 gap 10、高 44、radius 999，
    /// 主钮 accent 0.86 底白字、取消钮内容档。进场
    /// 250ms 弹簧仅淡入无位移（定案）。
    /// padding 静态账（Web panels.css:213-224，J1 结
    /// 转项以源码定案）：scrim padding 0 14px、
    /// padding-bottom safe+14（原生外层横 14/底
    /// safe+14 已对齐）；.backup-modal padding
    /// 14px 14px calc(14px + safe)——卡内底距含
    /// safe，与外层 scrim 底距叠加（Web 同账）。
    private var backupConfirmSheet: some View {
        let isExport = ui.confirmExport
        return GeometryReader { geo in
            ZStack(alignment: .bottom) {
                Color.clear
                    .frame(maxWidth: .infinity,
                           maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        // 导入确认取消收口暂存（C-2）。
                        if ui.confirmImport {
                            library.discardStagedImport()
                        }
                        ui.confirmExport = false
                        ui.confirmImport = false
                    }
                VStack(spacing: 0) {
                    Text(isExport
                        ? Lang.t("backup.export_title")
                        : Lang.t("backup.import_title"))
                        .font(FontFactory.font(size: f18,
                                      weight: .bold))
                        .foregroundStyle(T.textMain)
                    Text(isExport
                        ? Lang.t("backup.export_msg")
                        : Lang.t("backup.import_msg"))
                        .font(FontFactory.font(size: f13, weight: .regular))
                        .lineSpacing(6)
                        .foregroundStyle(T.textSecondary)
                        .multilineTextAlignment(.center)
                        // 标题→消息 12、消息→按钮 12
                        // （M3，Web panels.css:213,214）。
                        .padding(.top, 12)
                    VStack(spacing: 10) {
                        Button {
                            ui.confirmExport = false
                            ui.confirmImport = false
                            // 整包重活走后台（audit_
                            // perf_data F5）：旧形态确
                            // 认钮里主线程同步导出/换
                            // 库，57MB 库冻结数秒；收
                            // 口分支逐字不变、回主线
                            // 程执行，busy 期间入口
                            // 行禁用防重入。
                            ui.backupBusy = true
                            if isExport {
                                library.exportZipAsync { url in
                                    ui.backupBusy = false
                                    if let url {
                                        // 生成成功只呈现分享面板；
                                        // 「文件已分享」toast 锚在
                                        // 分享完成（.sheet 的
                                        // onComplete，BK-3）。
                                        ui.shareURL = url
                                    } else {
                                        let reason = library
                                            .lastExportError
                                            ?? Lang.t(
                                                "status.unknown_error")
                                        showToast(
                                            Lang.tf(
                                                "status.export_failed",
                                                ["e": reason]),
                                            isError: true)
                                    }
                                }
                            } else {
                                library.commitStagedImportAsync { outcome in
                                    ui.backupBusy = false
                                    // 成败按 ImportOutcome 分支
                                    // （BK-1）：计数未知走无计数
                                    // 成功文案（复用记录口径键
                                    // backup.hist_restored），不
                                    // 许误报失败——数据其实已换。
                                    switch outcome {
                                    case .success(let stats):
                                        if let stats {
                                            showToast(
                                                Lang.tf(
                                                    "status.imported",
                                                    ["n": "\(stats.0)",
                                                     "m": "\(stats.1)"]),
                                                isError: false)
                                        } else {
                                            showToast(
                                                Lang.t("backup.hist_restored"),
                                                isError: false)
                                        }
                                    case .failure:
                                        showToast(
                                            Lang.t("status.import_error"),
                                            isError: true)
                                    }
                                }
                            }
                        } label: {
                            Text(isExport
                                ? Lang.t("backup.confirm_export")
                                : Lang.t("backup.confirm_import"))
                                // 按钮字（M3）：Web
                                // .backup-btn 14/650 →
                                // 14/600 定案口径。
                                .font(FontFactory.font(
                                    size: f14,
                                    weight: .bold))
                                .foregroundStyle(T.onAccent)
                                .frame(maxWidth: .infinity)
                                // 定高改最小高（布局韧性批）：
                                // f14 行高在大字号档超 44、字
                                // 形溢出钮面——底表为流式布局，
                                // 钮随行高生长、默认档恒 44。
                                .frame(minHeight: 44)
                                .background(
                                    T.accent.opacity(0.86),
                                    in: RoundedRectangle(
                                        cornerRadius: Radius.pill))
                        }
                        .buttonStyle(.plain)
                        Button {
                            // 导入确认取消收口暂存（C-2）。
                            if ui.confirmImport {
                                library.discardStagedImport()
                            }
                            ui.confirmExport = false
                            ui.confirmImport = false
                        } label: {
                            Text(Lang.t("action.cancel"))
                                .font(FontFactory.font(
                                    size: f14,
                                    weight: .bold))
                                .foregroundStyle(T.textMain)
                                .frame(maxWidth: .infinity)
                                // 定高改最小高（布局韧性批）：
                                // 同确认钮口径，默认档恒 44。
                                .frame(minHeight: 44)
                                .background(
                                    T.contentBg,
                                    in: RoundedRectangle(
                                        cornerRadius: Radius.pill))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 12)
                }
                .padding(.horizontal, 14)
                .padding(.top, 14)
                .padding(.bottom,
                         14 + geo.safeAreaInsets.bottom)
                .frame(maxWidth: 600)
                .glassCard(radius: Radius.panel)
                .padding(.horizontal, 14)
                .padding(.bottom,
                         geo.safeAreaInsets.bottom + 14)
            }
        }
    }

    private func showToast(_ text: String, isError: Bool) {
        ui.toast = BackupUI.Toast(text: text, isError: isError)
    }

    /// 操作标题（C10）：记录结构无消息字段，按
    /// kind/ok 映射 Web 的记录消息——导出成功恒走
    /// 系统分享 = 「文件已分享」（「备份已下载」是
    /// Web 下载路消息，原生不适用）、导入成功 =
    /// 「从本地文件恢复」、失败 = 导出失败/导入失败。
    private func opMessage(_ op: Library.BackupOp)
        -> String {
        switch (op.kind, op.ok) {
        case ("export", true):
            return Lang.t("status.shared")
        case ("import", true):
            return Lang.t("backup.hist_restored")
        case ("export", false):
            return Lang.t("backup.hist_export_failed")
        default:
            return Lang.t("backup.hist_import_failed")
        }
    }

    /// 操作副行（C10）：「{时间} · {文件名}」；
    /// 失败记录无文件名时只显时间。
    private func opSub(_ op: Library.BackupOp) -> String {
        let stamp = Fmt.fullStamp(op.ts)
        if op.detail.isEmpty { return stamp }
        return stamp + " · " + op.detail
    }

    private func opRow(_ op: Library.BackupOp) -> some View {
        HStack(spacing: 10) {
            Circle()
                .fill(op.ok ? Color.green : T.danger)
                .frame(width: 8, height: 8)
            VStack(alignment: .leading, spacing: 1) {
                Text(opMessage(op))
                    .font(FontFactory.font(size: f14, weight: .bold))
                    .foregroundStyle(T.textMain)
                Text(opSub(op))
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                    .lineLimit(1)
            }
            Spacer()
            // 类型徽章（C10）：9px/700/大写、内距
            // 1/6、radius 999、玻璃边。
            Text(op.kind == "export"
                ? Lang.t("backup.kind_export")
                : Lang.t("backup.kind_restore"))
                .font(FontFactory.font(size: f9, weight: .bold))
                .textCase(.uppercase)
                .foregroundStyle(T.textSecondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 1)
                // 玻璃面单点（GL80）：同 slash 最近丸，
                // 手写 tint 填充改走 glassControl 同栈。
                .glassControl(radius: Radius.pill)
        }
        // 行内距（M4）：Web 历史行 padding 12/14。
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}

// ── 手势预览页（文案走 Web 语言包 gestures.*，
// 原生 i18n I2 换键） ────────────────────────────
struct GesturesView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var langStore: LangStore
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    private var f25: CGFloat {
        FontFactory.scaledSize(25, style: .title1)
    }
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }

    private var rows: [(String, String, String)] {
        [
            (Icons.handDraw, Lang.t("gestures.swipe_name"),
             Lang.t("gestures.swipe_desc")),
            (Icons.handTap, Lang.t("gestures.longpress_name"),
             Lang.t("gestures.longpress_desc")),
            (Icons.personCropCircle,
             Lang.t("gestures.avatar_name"),
             Lang.t("gestures.avatar_desc")),
            (Icons.textCursor, Lang.t("gestures.slash_name"),
             Lang.t("gestures.slash_desc")),
            (Icons.rectangleSplit2x1,
             Lang.t("gestures.columns_name"),
             Lang.t("gestures.columns_desc")),
            (Icons.magnifyingglass,
             Lang.t("gestures.search_name"),
             Lang.t("gestures.search_desc")),
        ]
    }

    var body: some View {
        // 渲染探针（fix_i18n_live_refresh）：首行
        // 名本帧渲染串入账。
        RenderedLangProbe.record(
            "gestures.firstRowName",
            rows.first?.1 ?? "")
        return ChromeView(title: Lang.t("gestures.title"),
                   onBack: { dismiss() }) {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(Array(rows.enumerated()),
                            id: \.offset) { idx, row in
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: row.0)
                                // 字形封顶（布局韧性批）：
                                // 图示字形槽即字面 25，f25 在
                                // 大字号档达 ≈78pt 溢出槽压说
                                // 明文字——封顶至槽宽 25（图
                                // 示不随字号胀，平台行图标惯
                                // 例），默认档逐值不变。
                                .font(FontFactory.font(size: min(f25, 25), weight: .regular))
                                .foregroundStyle(T.textMain)
                                .frame(width: 25, height: 25)
                            // 名称→说明盒距 6（M1）：
                            // Web .item-left gap 4 +
                            // .gesture-desc margin-top 2
                            // 合成（批 E 只落了后者）。
                            VStack(alignment: .leading,
                                   spacing: 6) {
                                Text(row.1)
                                    .font(FontFactory.font(
                                        size: f14, weight: .bold))
                                    .lineSpacing(5.6)
                                    .foregroundStyle(T.textMain)
                                Text(row.2)
                                    .font(FontFactory.font(size: f12, weight: .regular))
                                    .lineSpacing(6.6)
                                    .foregroundStyle(T.textSecondary)
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 13)
                        if idx < rows.count - 1 {
                            Rectangle()
                                .fill(T.borderSoft)
                                .frame(height: 0.5)
                                .padding(.horizontal, 16)
                        }
                    }
                }
                .glassCard(radius: Radius.panel)
                .settingsContentFrame()
            }
        }
        .onAppear {
            // 页进入行（G5，Web SET gestures enter）。
            DiagLog.shared.log(.info, "SET gestures enter")
        }
        // 自检驱动注册（U5）：手势页结构读抽样。
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.gestures",
                kind: "page",
                instance: "-",
                state: [
                    "rows": { "\(rows.count)" },
                    // 首行名渲染回读（fix_i18n_live_
                    // refresh）：探针本帧渲染值，非
                    // rows 计算属性现读。
                    "firstRowRendered": {
                        RenderedLangProbe.read(
                            "gestures.firstRowName")
                    },
                ])
        })
    }
}

// ── 天气页（设置页天气分组重构）：双 key 各自成
// 卡、逐字段即时提交；状态与生效来源由
// WeatherService.keySource 单一派生。key 只存本机
// UserDefaults，不入备份；提交只记来源、绝不记值。
struct WeatherView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var langStore: LangStore
    @StateObject private var ui = WeatherKeyEditor()
    // 天气服务观察（audit_full_20261129 C-4）：
    // 自填 key 拒绝集变化即重渲、生效文案随之
    // 降级，不等下次进页。
    @ObservedObject private var weatherService =
        WeatherService.shared
    @FocusState private var focusedField: Field?
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    // 字形封顶同源度量（impl_dt_layout_resilience）。
    private var f15: CGFloat {
        FontFactory.scaledSize(15, style: .subheadline)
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

    enum Field: Hashable {
        case qweather
        case caiyun
    }

    final class WeatherKeyEditor: ObservableObject {
        @Published var qweather: String =
            WeatherService.customKey("qweather")
        @Published var caiyun: String =
            WeatherService.customKey("caiyun")
        @Published var qweatherRevealed = false
        @Published var caiyunRevealed = false
        @Published var savedField: String?
        private var savedGeneration = 0

        func value(for name: String) -> String {
            name == "qweather" ? qweather : caiyun
        }

        func setValue(_ value: String, for name: String) {
            if name == "qweather" {
                qweather = value
            } else {
                caiyun = value
            }
        }

        func revealed(for name: String) -> Bool {
            name == "qweather"
                ? qweatherRevealed : caiyunRevealed
        }

        func toggleRevealed(for name: String) {
            if name == "qweather" {
                qweatherRevealed.toggle()
            } else {
                caiyunRevealed.toggle()
            }
        }

        /// 提交口径：去除全部空白（治粘贴带内部
        /// 换行/空格）；与现存值比较，无变化不写盘、
        /// 不清缓存、不打点。空值落盘为删键。
        func commit(_ name: String) {
            let raw = value(for: name)
            let cleaned = raw.filter { !$0.isWhitespace }
            if cleaned != raw {
                setValue(cleaned, for: name)
            }
            let existing = WeatherService.customKey(name)
            guard cleaned != existing else { return }
            if cleaned.isEmpty {
                UserDefaults.standard.removeObject(
                    forKey: "weatherKey_" + name)
            } else {
                UserDefaults.standard.set(
                    cleaned, forKey: "weatherKey_" + name)
            }
            WeatherService.shared
                .invalidateAfterKeyChange()
            flashSaved(name)
            logSaved()
        }

        func clear(_ name: String) {
            guard !WeatherService.customKey(name).isEmpty
            else { return }
            UserDefaults.standard.removeObject(
                forKey: "weatherKey_" + name)
            setValue("", for: name)
            WeatherService.shared
                .invalidateAfterKeyChange()
            flashSaved(name)
            logSaved()
        }

        func paste(_ name: String) {
            guard let raw = UIPasteboard.general.string
            else { return }
            let cleaned = raw.filter { !$0.isWhitespace }
            guard !cleaned.isEmpty else { return }
            setValue(cleaned, for: name)
            commit(name)
        }

        private func flashSaved(_ name: String) {
            savedGeneration += 1
            let generation = savedGeneration
            savedField = name
            Task { @MainActor in
                try? await Task.sleep(
                    nanoseconds: 1_200_000_000)
                if savedGeneration == generation {
                    savedField = nil
                }
            }
        }

        private func logSaved() {
            let qwSource = WeatherService
                .keySource("qweather").rawValue
            let cySource = WeatherService
                .keySource("caiyun").rawValue
            DiagLog.shared.log(.info,
                "SET weather key saved "
                + "qweather=\(qwSource) caiyun=\(cySource)")
        }
    }

    var body: some View {
        ChromeView(title: Lang.t("settings.weather"),
                   onBack: { dismiss() }) {
            ScrollView {
                VStack(spacing: 6) {
                    weatherCard(name: "qweather",
                                titleKey:
                                    "settings.weather_qweather",
                                expectedLength: 32,
                                hintKey:
                                    "settings.weather_len_hint_qw")
                    weatherCard(name: "caiyun",
                                titleKey:
                                    "settings.weather_caiyun",
                                expectedLength: 16,
                                hintKey:
                                    "settings.weather_len_hint_cy")
                    Text(Lang.t("settings.weather_note"))
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                        .frame(maxWidth: .infinity,
                               alignment: .leading)
                        .padding(16)
                        .glassCard(radius: Radius.cardL)
                }
                .settingsContentFrame()
            }
        }
        .onAppear {
            DiagLog.shared.log(.info, "SET weather enter")
        }
        .onDisappear {
            ui.commit("qweather")
            ui.commit("caiyun")
        }
        .onChange(of: focusedField) { field in
            if field != .qweather { ui.commit("qweather") }
            if field != .caiyun { ui.commit("caiyun") }
        }
        // 自检驱动注册（U5）：天气两槽字段面
        // （instance = 字段名）——setText 与页内
        // 字段同体（setValue 后经 commit 提交口
        // 径：清洗/比对/落盘/失效刷新同路），
        // clear 与页内清除钮同体（ui.clear）；
        // 状态只回来源与有无（keySource），绝不
        // 回 key 值（与桥 settings_get 同纪律）。
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.weather",
                kind: "field",
                instance: "qweather",
                actions: [
                    "clear": { _ in ui.clear("qweather") },
                ],
                state: [
                    "source": {
                        WeatherService
                            .keySource("qweather")
                            .rawValue
                    },
                    "hasCustom": {
                        WeatherService
                            .keySource("qweather")
                            == .custom
                            ? "true" : "false"
                    },
                ],
                setText: { v in
                    ui.setValue(v, for: "qweather")
                    ui.commit("qweather")
                })
        })
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.weather",
                kind: "field",
                instance: "caiyun",
                actions: [
                    "clear": { _ in ui.clear("caiyun") },
                ],
                state: [
                    "source": {
                        WeatherService
                            .keySource("caiyun")
                            .rawValue
                    },
                    "hasCustom": {
                        WeatherService
                            .keySource("caiyun")
                            == .custom
                            ? "true" : "false"
                    },
                ],
                setText: { v in
                    ui.setValue(v, for: "caiyun")
                    ui.commit("caiyun")
                })
        })
    }

    private func field(for name: String) -> Field {
        name == "qweather" ? .qweather : .caiyun
    }

    private func binding(for name: String) -> Binding<String> {
        Binding(
            get: { ui.value(for: name) },
            set: { ui.setValue($0, for: name) })
    }

    private func sourceWord(
        _ source: WeatherService.KeySource) -> String {
        switch source {
        case .custom:
            return Lang.t("settings.weather_custom")
        case .builtin:
            return Lang.t("settings.weather_builtin")
        case .none:
            return Lang.t("settings.weather_unset")
        }
    }

    private func effectiveText(
        _ name: String,
        _ source: WeatherService.KeySource) -> String {
        // 状态诚实（C-4）：自填 key 已被服务端拒
        // 绝时降级警示，不再宣称「已生效」。
        if source == .custom,
           weatherService.customKeyRejected.contains(name) {
            return Lang.t("settings.weather_custom_rejected")
        }
        switch source {
        case .custom:
            return Lang.t("settings.weather_effective_custom")
        case .builtin:
            return Lang.t("settings.weather_effective_builtin")
        case .none:
            return Lang.t("settings.weather_unset")
        }
    }

    private func weatherCard(
        name: String, titleKey: String,
        expectedLength: Int, hintKey: String) -> some View {
        let source = WeatherService.keySource(name)
        let draft = ui.value(for: name)
        let cleanedCount = draft.filter {
            !$0.isWhitespace
        }.count
        let showSaved = ui.savedField == name
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Text(Lang.t(titleKey))
                    .font(FontFactory.font(size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                Spacer()
                Text(showSaved
                     ? Lang.t("settings.weather_saved")
                     : sourceWord(source))
                    .font(FontFactory.font(size: f12, weight: (showSaved || source == .custom) ? .bold : .regular))
                    .foregroundStyle(
                        (showSaved || source == .custom)
                            ? T.accent : T.textSecondary)
            }
            Text(effectiveText(name, source))
                .font(FontFactory.font(size: f12, weight: .regular))
                .foregroundStyle(T.glassLabel)
            HStack(spacing: 8) {
                Group {
                    if ui.revealed(for: name) {
                        TextField("",
                                  text: binding(for: name),
                                  prompt: Text(Lang.t(
                                    "settings.weather_unset")))
                    } else {
                        SecureField(
                            Lang.t("settings.weather_unset"),
                            text: binding(for: name))
                    }
                }
                .font(FontFactory.font(size: f14, weight: .regular))
                .foregroundStyle(T.textMain)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.done)
                .focused($focusedField,
                         equals: field(for: name))
                .onSubmit {
                    ui.commit(name)
                    focusedField = nil
                }
                Button {
                    ui.toggleRevealed(for: name)
                } label: {
                    Image(systemName: ui.revealed(for: name)
                          ? Icons.eyeSlash : Icons.eye)
                        // 字形封顶（布局韧性批）：subhead-
                        // line 字形在大字号档达 ≈49pt、
                        // 溢出 28 槽——封顶至槽宽 28，
                        // 默认档逐值不变。
                        .font(FontFactory.font(size: min(f15, 28), weight: .regular))
                        .foregroundStyle(T.textSecondary)
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Lang.t(
                    ui.revealed(for: name)
                        ? "settings.weather_hide"
                        : "settings.weather_show"))
            }
            if !draft.isEmpty
                && cleanedCount != expectedLength {
                // 长度只作软提示（现行注入实测和风
                // 32 位、彩云 16 位，非格式契约）：
                // 照常保存，不硬拦。
                Text(Lang.t(hintKey))
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.warning)
            }
            HStack(spacing: 16) {
                Button(Lang.t("settings.weather_paste")) {
                    ui.paste(name)
                }
                if source == .custom {
                    Rectangle()
                        .fill(T.borderSoft)
                        .frame(width: 0.5, height: 14)
                    Button(Lang.t("settings.weather_clear")) {
                        ui.clear(name)
                    }
                }
            }
            .font(FontFactory.font(size: f13, weight: .regular))
            .foregroundStyle(T.accent)
            .buttonStyle(.plain)
        }
        .padding(16)
        .glassCard(radius: Radius.cardL)
    }
}

// ── 语言页（原生 i18n I2，审计 E1–E4 按立项改判
// 关单）：每语言独立卡（E1：radius 32、卡间隔 6、
// 无分隔线）；状态纯文字 12px（E2：当前 accent/700、
// 余次级，无胶囊徽章无勾选）；五包全内置使状态坍
// 缩为「使用中/内置」（E3：Web 的下载/已下载是平
// 台妥协，原生不抄，此即终局）；点行即切换（E4：
// 写偏好 + 即时换包，LANG 打点在 LangStore.apply）。
// 首行「跟随系统」为原生三态（立项 §3 + 用户裁定
// 2026-11-26），副文案显示当前解析到的语言本名。
struct LanguageView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var langStore: LangStore
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }

    var body: some View {
        ChromeView(title: Lang.t("lang.title"),
                   onBack: { dismiss() }) {
            ScrollView {
                VStack(spacing: 6) {
                    followCard
                    ForEach(LangStore.codes,
                            id: \.self) { code in
                        langCard(code)
                    }
                }
                .settingsContentFrame()
            }
        }
        .onAppear {
            // 页进入行（G5）；切换打点随 i18n 落地
            // 于 LangStore（LANG applied /
            // follow-system ->，不在本页重复记）。
            DiagLog.shared.log(.info, "SET language enter")
        }
    }

    /// 跟随系统行：生效时状态「使用中」，未生效时
    /// 状态空；副文案恒显当前解析到的语言本名。
    private var followCard: some View {
        Button {
            langStore.applyFollowSystem()
        } label: {
            rowCard(
                name: Lang.t("lang.follow_system"),
                sub: LangStore.nativeName(langStore.code),
                status: langStore.followSystem
                    ? Lang.t("lang.active") : "",
                active: langStore.followSystem)
        }
        .buttonStyle(CardPressStyle())
    }

    private func langCard(_ code: String) -> some View {
        let active = !langStore.followSystem
            && langStore.code == code
        return Button {
            langStore.apply(code)
        } label: {
            rowCard(
                name: LangStore.nativeName(code),
                sub: LangStore.englishName(code),
                status: active
                    ? Lang.t("lang.active")
                    : Lang.t("lang.builtin"),
                active: active)
        }
        .buttonStyle(CardPressStyle())
    }

    /// 行卡形态（Web .list-item 口径）：名 16
    /// 粗体 + 英文名副文案 12 次级；状态纯文字
    /// 12px，当前 accent/700、余次级常规。
    private func rowCard(name: String, sub: String,
                         status: String,
                         active: Bool) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(FontFactory.font(size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                Text(sub)
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
            Spacer()
            if !status.isEmpty {
                Text(status)
                    .font(FontFactory.font(size: f12, weight: active ? .bold : .regular))
                    .foregroundStyle(active
                        ? T.accent : T.textSecondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .glassCard(radius: Radius.cardL)
    }
}

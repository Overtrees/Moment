// ── 文字大小行 + 行内展开调节（feat_text_size，
// 用户 2026-11-29 裁定）──────────────────────
// 呈现（用户两方案评估后定行内展开）：界面
// 视觉页「文字大小」独立卡行可点击，调节 UI
// 在卡内本行下方原地展开；再点收起。展开区：
// 说明一句 / 「跟随系统」归位行 / 滑杆（小/大
// + 刻度）/ 「无障碍设置中的更多内容…」链接
// 行。不单设预览行——设置页本身即预览（行文
// 字与全页随拖动实时变），取舍见报告。
//
// 里子单点：档位归属与有效类别全在 FontHub
// （MomentFontFactory.swift）——本文件只读
// hub 发布值、经 setTextSizeOverride 写档，
// 不自持类别状态、不落盘。
//
// 控件固定度量（有意判外，[95] 锁）：滑杆控
// 件（TextSizeSliderControl）自身字号/高度不
// 随有效类别缩放（系统同口径——系统滑杆不缩
// 放自身），防拖动中靶心漂移；段内零缩放派
// 生（无喂点/无工厂调用），高度钉 58。此豁免
// 只限控件本体，展开区其余行与设置行本体仍
// 走喂点随类别缩放（页面即预览的前提）。
//
// 方案一（底部弹窗）备选规格保留在报告
// docs/reports/feat_text_size_sheet.md 专节：
// 翻案只换本文件的呈现层，里子不动。

import SwiftUI
import UIKit

/// App 档阶梯的呈现侧映射：档位序 / 档位名键。
/// 阶梯本体在 FontHub.ladder（单点），本处只
/// 管「类别 ↔ 滑杆位置 ↔ 语言键」的换算。
enum TextSizeLadder {
    /// 滑杆位置（0…6）：标准档精确落位；无障
    /// 碍档（跟随系统时可达）钳到大端——滑杆只
    /// 辖标准阶梯，AX 档的精确大小由系统类别
    /// 本体承载（工厂 traits 直读有效类别）。
    static func index(
        of c: UIContentSizeCategory) -> Int {
        if let i = FontHub.ladder.firstIndex(of: c) {
            return i
        }
        return FontHub.ladder.count - 1
    }

    /// 位置 → 档位（钳入阶梯域）。
    static func category(at i: Int)
        -> UIContentSizeCategory {
        let clamped = min(max(i, 0),
                          FontHub.ladder.count - 1)
        return FontHub.ladder[clamped]
    }

    /// 档位名语言键（设置行值文案 / 滑杆无障碍
    /// 值共用）。
    static func nameKey(
        for c: UIContentSizeCategory) -> String {
        switch c {
        case .extraSmall:
            return "settings.font_step_xs"
        case .small:
            return "settings.font_step_s"
        case .medium:
            return "settings.font_step_m"
        case .large:
            return "settings.font_step_l"
        case .extraLarge:
            return "settings.font_step_xl"
        case .extraExtraLarge:
            return "settings.font_step_xxl"
        default:
            return "settings.font_step_xxxl"
        }
    }
}

/// 展开态持有（本工具链无 @State 宏插件，
/// 视图状态一律走 ObservableObject 既有口径）。
final class TextSizeRowModel: ObservableObject {
    @Published var expanded = false
}

/// 界面视觉页「文字大小」行（行本体 + 行
/// 内展开）：独立卡内只留一个落点，行构
/// 造/展开状态/控件全在此文件。
struct TextSizeRow: View {
    @ObservedObject private var hub = FontHub.shared
    // 语言观察（fix_i18n_live_refresh）：本行/本
    // 展开区文案全经 Lang.t 在 body 现读——无此
    // 观察时语言切换不重演本子树（父级重演算传
    // 入零变更、子树被跳过），文案冻结在上次演
    // 算的语言（0.9.95 真机实报：切回简中后整块
    // 仍韩文）。全 App 规矩：凡 body 内消费
    // Lang.t 的 View 必持本观察，锁见 verify
    // [197]。
    @EnvironmentObject private var langStore: LangStore
    @StateObject private var model =
        TextSizeRowModel()
    // 语义字体喂点（fix_dynamic_type_follow）：
    // 行本体是内容面、随有效类别缩放（宿主
    // trait 同步腿送达）。
    @ScaledMetric(relativeTo: .callout)
    private var f16: CGFloat = 16
    @ScaledMetric(relativeTo: .caption)
    private var f12: CGFloat = 12
    @ScaledMetric(relativeTo: .footnote)
    private var f13: CGFloat = 13
    @ScaledMetric(relativeTo: .body)
    private var f18: CGFloat = 18

    /// 行右值文案：跟随系统 / 当前 App 档名。
    private var valueText: String {
        if let ovr = hub.textSizeOverride {
            let key = TextSizeLadder.nameKey(for: ovr)
            return Lang.t(key)
        }
        return Lang.t("settings.follow_system")
    }

    /// 展开/收起单点（行钮与自检面动作同体）。
    private func toggleExpand() {
        let target = !model.expanded
        SubpageTransition.perform {
            model.expanded = target
        }
        DiagLog.shared.log(
            .info,
            "SET textsize "
                + (target ? "expand" : "collapse"))
    }

    var body: some View {
        // 渲染探针（fix_i18n_live_refresh）：行头
        // 两串本帧渲染值入账，自检面据此与查表
        // 现值对账（冻结旧语言即在此分叉）。
        RenderedLangProbe.record(
            "textsize.title",
            Lang.t("settings.font_size"))
        RenderedLangProbe.record(
            "textsize.value", valueText)
        RenderedLangProbe.record(
            "textsize.systemNote",
            Lang.t("settings.font_system_note"))
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                toggleExpand()
            } label: {
                HStack(spacing: IconToken.rowSpacing(
                    scale: SubpageLayout.tier
                        .chromeScale)) {
                    // 无框分类色图标（2026-12-26
                    // 补齐）：认 IconToken row 档，
                    // 与同卡语言行 globe 同槽，
                    // 标题左缘对齐；展开逻辑不变。
                    Image(systemName:
                        Icons.textformatSize)
                        .iconToken(.row,
                                   color: T.iconDiag)
                    // 标题→副文案盒距 4（与原静态
                    // 行同账，Web 外观行口径）。
                    VStack(alignment: .leading,
                           spacing: 4) {
                        Text(Lang.t("settings.font_size"))
                            .font(FontFactory.font(size: f16,
                                          weight: .bold))
                            .foregroundStyle(T.textMain)
                        Text(Lang.t(
                            "settings.font_system_note"))
                            .font(FontFactory.font(size: f12, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                    }
                    Spacer()
                    Text(valueText)
                        .font(FontFactory.font(size: f13, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                    // 展开指示：RowChevron 单源
                    // 小圆包裹，展开旋转 90°。
                    RowChevron(expanded: model.expanded)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .contentShape(Rectangle())
            }
            .buttonStyle(RowPressStyle(radius: 0))
            if model.expanded {
                TextSizeControls(hub: hub)
                    .transition(.opacity)
            }
        }
        // 自检驱动注册（fix_i18n_live_refresh）：
        // 展开动作与行钮同体（toggleExpand 单
        // 点）；状态回读渲染探针七槽 + 展开态，
        // 语言切换场景据此判渲染跟随（非查表）。
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.textsize", kind: "row",
                instance: "-",
                actions: [
                    "toggleExpand": { _ in
                        toggleExpand()
                    },
                ],
                state: [
                    "expanded": {
                        model.expanded
                            ? "true" : "false"
                    },
                    // 字体派生三读（语言切换场景
                    // 两跳前后比对）：legibility /
                    // 有效类别 / App 档归属经本行
                    // hub 直读——FontHub 引用面守
                    // [95] 单点（三读只许在本文件
                    // 与工厂），故挂本面不挂设置面。
                    "fontLegibility": {
                        hub.legibility == .bold
                            ? "bold" : "regular"
                    },
                    "fontCategory": {
                        hub.category.rawValue
                    },
                    "fontOverride": {
                        hub.textSizeOverride?
                            .rawValue ?? "system"
                    },
                    "title": {
                        RenderedLangProbe.read(
                            "textsize.title")
                    },
                    "value": {
                        RenderedLangProbe.read(
                            "textsize.value")
                    },
                    "systemNote": {
                        RenderedLangProbe.read(
                            "textsize.systemNote")
                    },
                    "appNote": {
                        RenderedLangProbe.read(
                            "textsize.appNote")
                    },
                    "follow": {
                        RenderedLangProbe.read(
                            "textsize.follow")
                    },
                    "more": {
                        RenderedLangProbe.read(
                            "textsize.more")
                    },
                    "min": {
                        RenderedLangProbe.read(
                            "textsize.min")
                    },
                    "max": {
                        RenderedLangProbe.read(
                            "textsize.max")
                    },
                ])
        })
    }
}

/// 展开区内容（自上而下）：说明 / 归位行 /
/// 滑杆 / 更多内容链接行。行字号走喂点随有效
/// 类别缩放（内容面）；唯滑杆控件固定度量
/// （TextSizeSliderControl 段内登记）。
struct TextSizeControls: View {
    @ObservedObject var hub: FontHub
    // 语言观察（fix_i18n_live_refresh，[197]）。
    @EnvironmentObject private var langStore: LangStore
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .footnote)
    private var f13: CGFloat = 13
    @ScaledMetric(relativeTo: .callout)
    private var f16: CGFloat = 16

    private var hairline: some View {
        Rectangle()
            .fill(T.borderSoft)
            .frame(height: 0.5)
    }

    var body: some View {
        // 渲染探针（fix_i18n_live_refresh）：展开
        // 区三串本帧渲染值入账。
        RenderedLangProbe.record(
            "textsize.appNote",
            Lang.t("settings.font_app_note"))
        RenderedLangProbe.record(
            "textsize.follow",
            Lang.t("settings.follow_system"))
        RenderedLangProbe.record(
            "textsize.more",
            Lang.t("settings.font_more"))
        return VStack(alignment: .leading, spacing: 0) {
            Text(Lang.t("settings.font_app_note"))
                .font(FontFactory.font(size: f13, weight: .regular))
                .lineSpacing(5)
                .foregroundStyle(T.textSecondary)
                .padding(.bottom, 4)
            // 归位行：在位（跟随系统）时显勾；点
            // 按清 App 档、即时回归系统类别。
            Button {
                hub.setTextSizeOverride(nil)
            } label: {
                HStack {
                    Text(Lang.t("settings.follow_system"))
                        .font(FontFactory.font(size: f16, weight: .regular))
                        .foregroundStyle(T.textMain)
                    Spacer()
                    if hub.textSizeOverride == nil {
                        Image(systemName: Icons.checkmark)
                            .font(FontFactory.font(size: f13,
                                              weight: .bold))
                            .foregroundStyle(T.accentFg)
                    }
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(RowPressStyle(radius: 0))
            hairline
            TextSizeSliderControl(hub: hub)
            hairline
            // 更多内容：跳系统设置（openSettings
            // URLString 只能达本 App 设置页、达不
            // 到无障碍子页——如实口径见报告；与权
            // 限页 openAppSettings 同式）。
            Button {
                if let url = URL(string: UIApplication
                        .openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            } label: {
                Text(Lang.t("settings.font_more"))
                    .font(FontFactory.font(size: f16, weight: .regular))
                    .foregroundStyle(T.accentFg)
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(RowPressStyle(radius: 0))
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 14)
    }
}

/// 滑杆控件（固定度量判外段）：字号/高度全为
/// 字面值、本段零缩放派生——拖动改档时控件本
/// 体纹丝不动（靶心恒定），只有页面其余文字
/// 实时变。跟随系统在位时整体置灰（0.55）但
/// 仍可拖：拖动即选 App 档、置灰随之解除；
/// 滑杆位置恒反映当前有效档（跟随系统时 =
/// 系统档，AX 档钳大端）。
struct TextSizeSliderControl: View {
    @ObservedObject var hub: FontHub
    // 语言观察（fix_i18n_live_refresh，[197]）。
    @EnvironmentObject private var langStore: LangStore

    private var stepBinding: Binding<Double> {
        Binding(
            get: {
                Double(TextSizeLadder.index(
                    of: hub.textSizeOverride
                        ?? hub.systemCategory))
            },
            set: { v in
                hub.setTextSizeOverride(
                    TextSizeLadder.category(
                        at: Int(v.rounded())))
            })
    }

    private var stepValueText: String {
        if let ovr = hub.textSizeOverride {
            let key = TextSizeLadder.nameKey(for: ovr)
            return Lang.t(key)
        }
        return Lang.t("settings.follow_system")
    }

    var body: some View {
        // 渲染探针（fix_i18n_live_refresh）：滑杆
        // 两端标签本帧渲染值入账。
        RenderedLangProbe.record(
            "textsize.min",
            Lang.t("settings.font_min_label"))
        RenderedLangProbe.record(
            "textsize.max",
            Lang.t("settings.font_max_label"))
        return VStack(spacing: 2) {
            HStack(spacing: 10) {
                Text(Lang.t("settings.font_min_label"))
                    .font(.system(size: 13))
                    .foregroundStyle(T.textSecondary)
                Slider(value: stepBinding,
                       in: 0...6, step: 1)
                    .tint(T.accent)
                    .accessibilityLabel(
                        Lang.t("settings.font_size"))
                    .accessibilityValue(stepValueText)
                Text(Lang.t("settings.font_max_label"))
                    .font(.system(size: 21))
                    .foregroundStyle(T.textSecondary)
            }
            .frame(height: 36)
            // 刻度点（7 档）：横向内缩对滑杆拇指
            // 行程两端（左 = 小标签宽 + 间距 + 拇
            // 指半径、右镜像），近似对齐拇指中心。
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { i in
                    Circle()
                        .fill(T.textSecondary
                            .opacity(0.35))
                        .frame(width: 4, height: 4)
                    if i < 6 { Spacer() }
                }
            }
            .padding(.leading, 37)
            .padding(.trailing, 45)
        }
        .frame(height: 58)
        .opacity(hub.textSizeOverride == nil
                     ? 0.55 : 1)
    }
}

// ── 界面视觉页（2026-12-27 设置重构）──────
// 背景色三项行内选择、文字大小各自独立卡
// （276 布局恢复，2026-12-28 用户裁定：整个
// 编辑卡组去除，双栏/灵动岛开关入口退役、
// 功能默认与存量偏好保留）。背景色偏好单源
// BackgroundModeStore，
// 根面 preferredColorScheme 消费，跟随系统
// 即不覆盖（nil），不造第二主题机制。
final class BackgroundModeStore: ObservableObject {
    static let shared = BackgroundModeStore()
    @Published var mode: String {
        didSet {
            UserDefaults.standard.set(
                mode, forKey: "backgroundMode")
        }
    }
    private init() {
        let v = UserDefaults.standard
            .string(forKey: "backgroundMode")
        mode = ["system", "light", "dark"]
            .contains(v ?? "") ? v! : "system"
    }
    var colorScheme: ColorScheme? {
        switch mode {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }
    var wordKey: String {
        switch mode {
        case "light": return "settings.theme_light"
        case "dark": return "settings.theme_dark"
        default: return "settings.theme_system"
        }
    }
    func set(_ v: String) {
        guard v != mode else { return }
        mode = v
        DiagLog.shared.log(.info,
            "SET background mode=" + v
            + " src=settings-visual")
    }
}

struct VisualView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var bg =
        BackgroundModeStore.shared
    @ObservedObject private var fontHub = FontHub.shared
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }

    private var backgroundCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: IconToken.rowSpacing(
                scale: SubpageLayout.tier
                    .chromeScale)) {
                Image(systemName: Icons.paintpalette)
                    .iconToken(.row,
                               color: T.iconCreate)
                Text(Lang.t("settings.background"))
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                Spacer()
                Text(Lang.t(bg.wordKey))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
            Picker("", selection: Binding(
                get: { bg.mode },
                set: { bg.set($0) })) {
                Text(Lang.t("settings.theme_system"))
                    .tag("system")
                Text(Lang.t("settings.theme_light"))
                    .tag("light")
                Text(Lang.t("settings.theme_dark"))
                    .tag("dark")
            }
            .pickerStyle(.segmented)
            .accessibilityLabel(
                Lang.t("settings.background"))
        }
        .padding(.horizontal, 16
                 * SubpageLayout.tier.rowPadH)
        .padding(.vertical, 14
                 * SubpageLayout.tier.rowPadV)
        .glassCard(radius: Radius.panel)
    }

    private var textCard: some View {
        TextSizeRow()
            .glassCard(radius: Radius.panel)
    }
    // 界面视觉页认 settingsRows 表迭代
    // （骨架分期四）：段序/双列归属认表，
    // 卡内控件宿主供给，未知段跳过留行。
    @ViewBuilder private func visualCard(
        _ section: SettingsSectionDecl
    ) -> some View {
        switch section.key {
        case "visualBackground": backgroundCard
        case "visualText": textCard
        default:
            let _ = SettingsSkeleton
                .noteUnknownRow(section.key,
                                page: "visual")
            EmptyView()
        }
    }
    var body: some View {
        ChromeView(title: Lang.t("settings.visual"),
                   onBack: { dismiss() },
                   column: .wide) {
            ScrollView {
                // 276 布局：双列左背景色卡、右文字
                // 大小卡独占（展开不挤左栏）；单列
                // 背景→文字。双栏/切换认共享组件
                // （0.3s 过渡，分隔线只编辑页）。
                SubpageColumnSwitch(
                    twoColumn: SubpageLayout.tier
                        .settingsTwoColumn) {
                    SubpageTwoColumn(
                        gutter: SubpageTier
                            .groupGutter) {
                        ForEach(SettingsSkeleton
                            .sections(page: .visual)
                            .filter {
                                $0.column == "left"
                            }) { visualCard($0) }
                    } right: {
                        ForEach(SettingsSkeleton
                            .sections(page: .visual)
                            .filter {
                                $0.column == "right"
                            }) { visualCard($0) }
                    }
                } single: {
                    VStack(alignment: .leading,
                           spacing: 12) {
                        ForEach(SettingsSkeleton
                            .sections(page: .visual)) {
                            visualCard($0)
                        }
                    }
                }
                .padding(.top, 12)
                .settingsContentFrame(.wide)
            }
        }
        .onAppear {
            DiagLog.shared.log(.trace,
                "SET visual enter")
        }
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.visual", kind: "page",
                instance: "-",
                state: [
                    "background": { bg.mode },
                ])
        })
    }
}

// ── 设置子页行骨架声明表 settingsRows
// （骨架分期四，skeletonVersion=1，双端同
// 键同序，Web settings.rs SETTINGS_ROWS
// 镜像，锁 [391] 对账）：设置根页及全部子
// 页（界面视觉/语言/备份/回收站；权限/诊
// 断/指南已各有声明表）的卡序、行序、行
// 型、标题/说明键、图标、分类色、状态源
// 与平台适用全认本表，渲染按表迭代、宿主
// 只供状态真值与动作分发；增行/改序只改
// 表行。未知行键跳过并留 Diag 决策行
// src=skeleton（logOnce 防 body 重演刷
// 屏）。平台差异行以 platform 标明（Web
// 无对应物不假行、原生独有不外放）。
enum SettingsSkeletonPage: String {
    case root, visual, language, backup, recycle
}

enum SettingsRowKind: String {
    case nav, status, segmented, textSize
    case choice, choiceList, action, permRows
    case version, contact, hero, history
    case autopurge, list
}

enum SettingsRowTone: String {
    case create, connect, data, diag, warn, safe
    var color: Color {
        switch self {
        case .create: return T.iconCreate
        case .connect: return T.iconConnect
        case .data: return T.iconData
        case .diag: return T.iconDiag
        case .warn: return T.iconWarn
        case .safe: return T.iconSafe
        }
    }
}

enum SettingsRowStatus: String {
    case none, background, language, bridge
    case permSummary, backupFresh, recycleMeta
    case storage, lockStatus, version
}

enum SettingsRowPlatform: String {
    case both, ios, web
}

struct SettingsRowDecl: Identifiable {
    let key: String
    let kind: SettingsRowKind
    let titleKey: String
    var metaKey: String? = nil
    var icon: String = ""
    var glyph: PermGlyph? = nil
    var tone: SettingsRowTone = .connect
    var status: SettingsRowStatus = .none
    var route: SettingsView.Sub? = nil
    var platform: SettingsRowPlatform = .both
    var id: String { key }
}

struct SettingsSectionDecl: Identifiable {
    let key: String
    let page: SettingsSkeletonPage
    /// 双列归属：left/right/single（单列恒
    /// 认表序，single 段不入双列分栏）。
    let column: String
    let rows: [SettingsRowDecl]
    var id: String { key }
    /// 本平台适用行（表序不变）。
    var visibleRows: [SettingsRowDecl] {
        rows.filter { $0.platform != .web }
    }
}

enum SettingsSkeleton {
    static let skeletonVersion = 1
    static let sections: [SettingsSectionDecl] = [
        .init(key: "visual", page: .root,
              column: "left", rows: [
            .init(key: "visual", kind: .nav,
                  titleKey: "settings.visual",
                  icon: Icons.paintpalette,
                  tone: .create,
                  status: .background,
                  route: .visual),
            .init(key: "language", kind: .nav,
                  titleKey: "settings.language",
                  icon: Icons.globe,
                  tone: .connect,
                  status: .language,
                  route: .language),
        ]),
        .init(key: "extensions", page: .root,
              column: "left", rows: [
            .init(key: "extensions", kind: .nav,
                  titleKey: "settings.bridge",
                  glyph: .hub, tone: .connect,
                  status: .bridge, route: .bridge),
            .init(key: "appPermissions",
                  kind: .nav,
                  titleKey: "perm.app_title",
                  glyph: .shield, tone: .data,
                  status: .permSummary,
                  route: .permissions,
                  platform: .ios),
            .init(key: "permRows", kind: .permRows,
                  titleKey: "perm.app_title",
                  platform: .web),
        ]),
        .init(key: "data", page: .root,
              column: "right", rows: [
            .init(key: "backup", kind: .nav,
                  titleKey: "settings.backup",
                  icon: Icons.archivebox,
                  tone: .data,
                  status: .backupFresh,
                  route: .backup),
            .init(key: "recycle", kind: .nav,
                  titleKey: "recycle.title",
                  icon: Icons.trash, tone: .diag,
                  status: .recycleMeta,
                  route: .recycle),
            .init(key: "lockManage", kind: .nav,
                  titleKey: "lock.manage_title",
                  tone: .safe, status: .lockStatus,
                  platform: .web),
            .init(key: "storage", kind: .status,
                  titleKey: "settings.storage_usage",
                  icon: Icons.docRichtext,
                  tone: .warn, status: .storage),
        ]),
        .init(key: "other", page: .root,
              column: "right", rows: [
            .init(key: "guide", kind: .nav,
                  titleKey: "guide.title",
                  icon: Icons.lightbulb,
                  tone: .create, route: .guide),
            .init(key: "version", kind: .version,
                  titleKey: "settings.version",
                  icon: Icons.infoCircle,
                  tone: .diag, status: .version),
            .init(key: "contact", kind: .contact,
                  titleKey: "settings.contact",
                  icon: Icons.envelope,
                  tone: .connect),
        ]),
        .init(key: "visualBackground",
              page: .visual, column: "left",
              rows: [
            .init(key: "background",
                  kind: .segmented,
                  titleKey: "settings.background",
                  icon: Icons.paintpalette,
                  tone: .create,
                  status: .background),
        ]),
        .init(key: "visualText", page: .visual,
              column: "right", rows: [
            .init(key: "textSize", kind: .textSize,
                  titleKey: "settings.font_size"),
        ]),
        .init(key: "languageList", page: .language,
              column: "single", rows: [
            .init(key: "followSystem",
                  kind: .choice,
                  titleKey: "lang.follow_system",
                  icon: Icons.globe,
                  tone: .connect, platform: .ios),
            .init(key: "languageChoices",
                  kind: .choiceList,
                  titleKey: "lang.title"),
        ]),
        .init(key: "backupStatus", page: .backup,
              column: "left", rows: [
            .init(key: "backupHero", kind: .hero,
                  titleKey: "settings.backup",
                  status: .backupFresh),
        ]),
        .init(key: "backupActions", page: .backup,
              column: "left", rows: [
            .init(key: "export", kind: .action,
                  titleKey: "backup.export_title",
                  metaKey: "backup.export_desc",
                  icon: Icons.squareAndArrowUp,
                  tone: .data),
            .init(key: "import", kind: .action,
                  titleKey: "backup.import_title",
                  metaKey: "backup.import_desc",
                  icon: Icons.squareAndArrowDown,
                  tone: .diag),
            .init(key: "mdImport", kind: .action,
                  titleKey: "backup.md_import_title",
                  metaKey: "backup.md_import_desc",
                  icon: Icons.docRichtext,
                  tone: .create),
        ]),
        .init(key: "backupHistory", page: .backup,
              column: "right", rows: [
            .init(key: "history", kind: .history,
                  titleKey: "backup.history"),
        ]),
        .init(key: "recycleMain", page: .recycle,
              column: "single", rows: [
            .init(key: "autopurge",
                  kind: .autopurge,
                  titleKey: "recycle.autopurge"),
            .init(key: "recycleList", kind: .list,
                  titleKey: "recycle.title"),
        ]),
    ]

    static func sections(
        page: SettingsSkeletonPage
    ) -> [SettingsSectionDecl] {
        sections.filter { $0.page == page }
    }
    static func section(
        _ key: String) -> SettingsSectionDecl? {
        sections.first { $0.key == key }
    }
    static func noteUnknownRow(
        _ key: String, page: String) {
        DiagLog.shared.logOnce(
            "skeleton-unknown-settings-\(page)-\(key)",
            .warn,
            "SKELETON unknown_section key=\(key) "
                + "surface=settings-\(page) "
                + "version=\(skeletonVersion) "
                + "src=skeleton")
    }
}

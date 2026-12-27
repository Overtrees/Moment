// 设置族共享面（扩展融合批）：原设置高级页
// 已删（诊断归其他组直达、权限归权限组、
// 天气归通用组，旧路由零残留）；本文件承
// SetRow 行原子、设置二级页单一构造点与
// 设置族共享组件。目的地注册守红线
// （fix_settings_tap_dead）：body 直挂、
// item 单份表示，不经 ViewModifier 间接层。
import Foundation
import SwiftUI

struct SetRow: View {
    var title: String
    var meta: String? = nil
    /// 警示后缀（B3/B4）：主 meta 保持 glass-label
    /// 色，仅后缀段着 warning 色、以空格续接。
    var warnSuffix: String? = nil
    /// 图标必填（272 批防漏配）：全消费方
    /// 核查仅扩展入口卡 4 行待 A 线补齐，
    /// 合入顺序 A 先 B 后；静态锁 CC334 守。
    /// 权限正式符号行传 glyph 并以 icon 占位
    /// 空串，呈现只认 glyph 单源。
    var icon: String
    var glyph: PermGlyph? = nil
    /// 图标分类色（图标令牌批）：默认 accent，
    /// 入口行按类别给 cat* 色，无框 row 档。
    var iconColor: Color = T.accent
    /// 危险行（设置族批）：标题 danger 色，
    /// meta 恒为后果一句。
    var danger: Bool = false
    var chevron: Bool = true
    /// 宽屏左主右子选中态（拓展页状态优先批）：
    /// 当前子页入口行淡染底，单列恒 false。
    var selected: Bool = false
    var action: () -> Void
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: IconToken.rowSpacing(
                scale: SubpageLayout.tier
                    .chromeScale)) {
                if let glyph {
                    PermGlyphIcon(glyph: glyph)
                        .frame(width: IconToken.row
                            .slotSize(scale:
                                SubpageLayout.tier
                                    .chromeScale),
                               height: IconToken.row
                            .slotSize(scale:
                                SubpageLayout.tier
                                    .chromeScale))
                } else {
                    Image(systemName: icon)
                        .iconToken(.row,
                                   color: iconColor)
                }
                // 标题→meta 盒距 6（M1）：Web
                // .item-left gap 4 + .set-row
                // .item-meta margin-top 2 合成。
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(FontFactory.font(size: f16, weight: .bold))
                        .foregroundStyle(danger
                            ? T.danger : T.textMain)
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
                if selected {
                    Image(systemName:
                        Icons.checkmarkCircleFill)
                        .iconToken(.glyph,
                                   color: T.accent)
                } else if chevron {
                    RowChevron()
                }
            }
            .padding(.horizontal, 16
                     * SubpageLayout.tier.rowPadH)
            .padding(.vertical, 14
                     * SubpageLayout.tier.rowPadV)
            .background(selected
                ? T.accent.opacity(
                    T.capsuleTintOpacity)
                : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(RowPressStyle(radius: 0))
        .accessibilityAddTraits(selected
            ? [.isSelected] : [])
    }
}

// 设置二级页单一构造点（阶段二桥入口提升时自
// MomentSettings.swift 迁入本文件守 1000 行限；
// 构造单点与页序不变，桥页根直达同入此 switch）。
struct SettingsSubPage: View {
    let sub: SettingsView.Sub
    let library: Library
    var onRoute: ((SettingsView.Sub) -> Void)? = nil

    var body: some View {
        switch sub {
        case .backup:
            BackupView(library: library)
        case .recycle:
            RecycleBinView(library: library)
        case .guide:
            UserGuideView(
                onOpenBridge: { onRoute?(.bridge) },
                onOpenBackup: { onRoute?(.backup) },
                onOpenWeather: { onRoute?(.weather) })
        case .language:
            LanguageView()
        case .weather:
            WeatherView()
        case .permissions:
            PermissionsView()
        case .bridge:
            BridgeSettingsView()
        case .diag:
            DiagView(library: library)
        }
    }
}

// ── 设置族共享组件（设置族一致性批）：开关行/
// 空态卡/搜索框/toast/危险确认单源，各子页
// 禁自写同形。toast 成功 3s、错误 6s。
struct ToggleRow: View {
    var title: String
    var meta: String? = nil
    var icon: String? = nil
    var glyph: PermGlyph? = nil
    var iconColor: Color = T.accent
    @Binding var isOn: Bool
    @ObservedObject private var fontHub = FontHub.shared
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    var body: some View {
        HStack(spacing: IconToken.rowSpacing(
            scale: SubpageLayout.tier.chromeScale)) {
            if let glyph {
                PermGlyphIcon(glyph: glyph)
                    .frame(width: 28, height: 28)
            } else if let icon {
                Image(systemName: icon)
                    .iconToken(.row, color: iconColor)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                if let meta {
                    Text(meta)
                        .font(FontFactory.font(
                            size: f12, weight: .regular))
                        .foregroundStyle(T.glassLabel)
                }
            }
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(T.accent)
                .accessibilityLabel(title)
        }
        .padding(.horizontal, 16
                 * SubpageLayout.tier.rowPadH)
        .padding(.vertical, 14
                 * SubpageLayout.tier.rowPadV)
    }
}

/// 空态卡单源：empty 档大图标 + 一句说明 +
/// 可选动作钮（文字钮热区 44）。
struct SettingsEmptyCard: View {
    var icon: String
    var text: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    @ObservedObject private var fontHub = FontHub.shared
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f15: CGFloat {
        FontFactory.scaledSize(15, style: .subheadline)
    }
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .iconToken(.empty,
                           color: T.textSecondary)
            Text(text)
                .font(FontFactory.font(
                    size: f14, weight: .regular))
                .foregroundStyle(T.glassLabel)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(FontFactory.font(
                        size: f15, weight: .bold))
                    .foregroundStyle(T.accent)
                    .frame(minHeight: 44)
                    .bridgeHitTarget()
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .padding(.horizontal, 16)
        .glassCard(radius: Radius.panel)
    }
}

/// 搜索框单源（设置主页与指南目录共用）：
/// 放大镜 glyph 档 + 输入 + 清除钮 44 热区。
struct SettingsSearchField: View {
    var placeholder: String
    @Binding var text: String
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var fontHub = FontHub.shared
    private var f15: CGFloat {
        FontFactory.scaledSize(15, style: .subheadline)
    }
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: Icons.magnifyingglass)
                .iconToken(.glyph,
                           color: T.panelGlyphMuted)
            TextField(placeholder, text: $text)
                .font(FontFactory.font(
                    size: f15, weight: .regular))
                .foregroundStyle(T.textMain)
                .autocorrectionDisabled()
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName:
                        Icons.xmarkCircleFill)
                        .iconToken(.glyph,
                                   color: T.panelGlyphMuted)
                }
                .buttonStyle(.plain)
                .frame(minWidth: 44, minHeight: 44)
                .accessibilityLabel(
                    Lang.t("settings.search_clear"))
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 48)
        .glassCard(radius: Radius.panel)
    }
}

/// 设置族 toast 单源：成功勾/错误叹号分色，
/// 成功 3 秒、错误 6 秒自动收（计时在修饰器）。
// 全宽 toast 条（Web .backup-toast 同口径单源）。
struct SettingsToast: Identifiable, Equatable {
    let id = UUID()
    var text: String
    var isError: Bool
}

extension View {
    func settingsToast(
        _ toast: Binding<SettingsToast?>
    ) -> some View {
        modifier(SettingsToastModifier(toast: toast))
    }
}

private struct SettingsToastModifier: ViewModifier {
    @Binding var toast: SettingsToast?
    @ObservedObject private var fontHub = FontHub.shared
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let toast {
                    HStack(spacing: 10) {
                        Image(systemName: toast.isError
                            ? Icons
                                .exclamationmarkCircleFill
                            : Icons.checkmarkCircleFill)
                            .iconToken(.glyph, color:
                                toast.isError
                                ? T.danger : T.success)
                        Text(toast.text)
                            .font(FontFactory.font(
                                size: f14,
                                weight: .regular))
                            .foregroundStyle(T.textMain)
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .glassCard(radius: Radius.panel)
                    .padding(.horizontal, 16)
                    // 根 ZStack 底即 safe 底，前提式平 16。
                    .padding(.bottom, 16)
                    .transition(.move(edge: .bottom)
                        .combined(with: .opacity))
                }
            }
            .animation(.easeOut(duration: 0.2),
                       value: toast?.id)
            .task(id: toast?.id) {
                guard let toast else { return }
                let secs = toast.isError ? 6.0 : 3.0
                try? await Task.sleep(
                    nanoseconds: UInt64(secs * 1e9))
                if self.toast?.id == toast.id {
                    self.toast = nil
                }
            }
    }
}

// ── 诊断分视图过滤（扩展融合批）：同一日志
// 引擎，应用/扩展按 src 来源面分视图，警告/
// 错误按级别；只滤呈现，导出恒全量。分类单
// 源在此，摘要卡与日志页 chips 共消费。
enum DiagViewFilter: String, CaseIterable {
    case all, app, ext, warn, error
    var title: String {
        switch self {
        case .all: return Lang.t("diag.level_all")
        case .app: return Lang.t("diag.filter_app")
        case .ext: return Lang.t("diag.filter_ext")
        case .warn: return Lang.t("diag.level_warn")
        case .error: return Lang.t("diag.level_error")
        }
    }
}

/// 来源面 src= 令牌提取（无则 nil）：认
/// 末位「 src=」（与 Web diag.rs rfind 同
/// 口径），正文内嵌 src= 字面不抢判。
func diagSrc(_ e: DiagEntry) -> String? {
    let r = e.text.range(of: " src=",
                         options: .backwards)
        ?? (e.text.hasPrefix("src=")
            ? e.text.range(of: "src=") : nil)
    guard let r else { return nil }
    let tail = e.text[r.upperBound...]
    let token = tail.prefix {
        $0.isLetter || $0.isNumber
            || $0 == "-" || $0 == "_"
    }
    return token.isEmpty ? nil : String(token)
}

/// 扩展面判据单源（双端同表，Web diag.rs
/// EXT_* 常量镜像，锁 [352] 对账）：行首族
/// BRIDGE/BRIDGEOPS/PLUGIN/OPS/QUEUE/
/// INTENT 优先（带应用 src 亦归扩展），
/// 否则 src 认 bridge/plugin/queue/intent/
/// relay 前缀或 ops/continued/liveops 精
/// 确值（ops-rescue 救援行归应用不误入）；
/// 其余（含无 src 存量行）归应用面。
let diagExtTags = ["BRIDGE", "BRIDGEOPS",
    "PLUGIN", "OPS", "QUEUE", "INTENT"]
let diagExtSrcPrefixes = ["bridge", "plugin",
    "queue", "intent", "relay"]
let diagExtSrcExact = ["ops", "continued",
    "liveops"]
func diagIsExt(_ e: DiagEntry) -> Bool {
    if diagExtTags.contains(where: {
        e.text == $0
            || e.text.hasPrefix($0 + " ")
    }) { return true }
    guard let src = diagSrc(e) else {
        return false
    }
    return diagExtSrcPrefixes.contains {
        src.hasPrefix($0)
    } || diagExtSrcExact.contains(src)
}

func diagViewFiltered(
    _ entries: [DiagEntry],
    filter: DiagViewFilter) -> [DiagEntry] {
    switch filter {
    case .all: return entries
    case .app: return entries.filter {
        !diagIsExt($0) }
    case .ext: return entries.filter(diagIsExt)
    case .warn: return entries.filter {
        $0.level == "warn" || $0.level == "error" }
    case .error: return entries.filter {
        $0.level == "error" }
    }
}

/// 今日摘要分账一句：应用/扩展/警告/错误计数。
func diagTodayBreakdown(
    _ entries: [DiagEntry]) -> String {
    let ext = entries.filter(diagIsExt).count
    let warn = entries.filter {
        $0.level == "warn" }.count
    let error = entries.filter {
        $0.level == "error" }.count
    return Lang.tf("diag.today_breakdown", [
        "app": "\(entries.count - ext)",
        "ext": "\(ext)",
        "warn": "\(warn)",
        "error": "\(error)"])
}

/// 日志呈现过滤（只影响呈现，导出全量）。
/// G1 门槛制：All/Info 全显、Warn 显
/// warn+error、Error 只显 error。
func diagFiltered(_ entries: [DiagEntry],
                  level: String) -> [DiagEntry] {
    func rank(_ l: String) -> Int {
        switch l {
        case "error": return 2
        case "warn": return 1
        case "trace": return -1
        default: return 0
        }
    }
    let minRank: Int
    switch level {
    case "warn": minRank = 1
    case "error": minRank = 2
    case "info": minRank = 0
    default: minRank = -1
    }
    return entries.filter { rank($0.level) >= minRank }
}

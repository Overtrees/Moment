// ── 设置族·天气页（上帝文件第二轮拆分，自 MomentSettings.swift 迁出）──
// WeatherView 整段。行为等价、只移不改；跨文件引用
// 成员的访问级放宽逐处登记于拆分报告。

import Foundation
import SwiftUI
import UIKit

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
        @Published var toast: SettingsToast?
        @Published var confirmClear: String?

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
            SubpageTransition.perform {
                if name == "qweather" {
                    self.qweatherRevealed.toggle()
                } else {
                    self.caiyunRevealed.toggle()
                }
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
            // 状态词闪烁退役：保存反馈走 toast
            // 单源（成功 3s）。
            toast = SettingsToast(
                text: Lang.t("settings.weather_saved"),
                isError: false)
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
                   onBack: { dismiss() },
                   column: .wide) {
            ScrollView {
                VStack(spacing: 16) {
                    // 两数据源卡独立：大屏并排，
                    // compact 上下逐值不变。
                    Group {
                        if SubpageLayout.tier
                            .cardColumns > 1 {
                            HStack(alignment: .top,
                                   spacing: 20) {
                                weatherCards
                            }
                        } else {
                            VStack(spacing: 6) {
                                weatherCards
                            }
                        }
                    }
                    weatherNote
                }
                .settingsContentFrame(.wide)
            }
        }
        .settingsToast($ui.toast)
        .confirmationDialog(
            Lang.t("settings.weather_clear_title"),
            isPresented: Binding(
                get: { ui.confirmClear != nil },
                set: { if !$0 { ui.confirmClear = nil } }),
            titleVisibility: .visible) {
            Button(Lang.t("settings.weather_clear"),
                   role: .destructive) {
                if let name = ui.confirmClear {
                    ui.clear(name)
                }
                ui.confirmClear = nil
            }
            Button(Lang.t("action.cancel"),
                   role: .cancel) {
                ui.confirmClear = nil
            }
        } message: {
            Text(Lang.t(
                "settings.weather_clear_consequence"))
        }
        .onAppear {
            DiagLog.shared.log(.trace, "SET weather enter")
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

    @ViewBuilder private var weatherCards: some View {
        weatherCard(name: "qweather",
                    titleKey:
                        "settings.weather_qweather",
                    expectedLength: 32,
                    hintKey:
                        "settings.weather_len_hint_qw")
            .frame(maxWidth: .infinity)
        weatherCard(name: "caiyun",
                    titleKey:
                        "settings.weather_caiyun",
                    expectedLength: 16,
                    hintKey:
                        "settings.weather_len_hint_cy")
            .frame(maxWidth: .infinity)
    }

    /// 说明卡全宽豁免（272 批登记）：说明
    /// 跨两数据源、置双卡下横贯，不入任一
    /// 列（入列归属任意且另一列空洞）。
    private var weatherNote: some View {
        Text(Lang.t("settings.weather_note"))
            .font(FontFactory.font(size: f12, weight: .regular))
            .foregroundStyle(T.textSecondary)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .padding(16
                     * SubpageLayout.tier.rowPadH)
            .glassCard(radius: Radius.panel)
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
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: IconToken.rowSpacing(
                scale: SubpageLayout.tier.chromeScale)) {
                // 标题前置图标（272 批）：与天气
                // 入口行同图标同分类色。
                Image(systemName: Icons.cloudSun)
                    .iconToken(.row, color: T.iconWeather)
                Text(Lang.t(titleKey))
                    .font(FontFactory.font(size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                Spacer()
                Text(sourceWord(source))
                    .font(FontFactory.font(size: f12, weight: source == .custom ? .bold : .regular))
                    .foregroundStyle(
                        source == .custom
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
                        .iconToken(.row,
                                   color: T.textSecondary)
                }
                .buttonStyle(.plain)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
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
                        ui.confirmClear = name
                    }
                    .foregroundStyle(T.danger)
                }
            }
            .font(FontFactory.font(size: f13, weight: .regular))
            .foregroundStyle(T.accent)
            .buttonStyle(.plain)
            .frame(minHeight: 44)
        }
        .padding(16)
        .glassCard(radius: Radius.panel)
    }
}

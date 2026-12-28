// ── 插件配置表单（自 MomentBridgePluginConfig.swift 迁出守单文件上限）──
import Foundation
import SwiftUI
import UIKit

// ── 配置表单（宿主原生渲染）──
// 字段按声明序；表单挂安全标记 moment.safety.config，界面操控不可驱动。secret 掩码输入，
// 已存只显「已设置」与清除入口，永不回显明文；非密 default 预填。保存认
// BridgePluginConfigStore.save 单点，值校验失败明示不静默。
struct BridgePluginConfigForm: View {
    @EnvironmentObject private var langStore: LangStore
    // 天气 key 拒绝账观察（C-4）：自填 key
    // 被服务端拒绝时表单明示，不宣称生效。
    @ObservedObject private var weatherService =
        WeatherService.shared
    let manifest: BridgePluginManifest
    var onSaved: (() -> Void)? = nil
    /// 详情启用+配置合并卡内嵌：去自带卡面。
    var embedded = false
    // 工具链无 @State 宏插件，表单态走 ObservableObject 盒（全仓纪律）。
    final class FormUI: ObservableObject {
        @Published var states:
            [BridgePluginConfigStore.FieldState] = []
        @Published var textDrafts: [String: String] = [:]
        @Published var secretDrafts: [String: String] = [:]
        @Published var secretClears: Set<String> = []
        @Published var boolDrafts: [String: Bool] = [:]
        @Published var notice: String?
        @Published var noticeOk = true
        var locationTried = false
        @Published var locating = false
    }
    @StateObject private var ui = FormUI()
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1) }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote) }
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body) }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout) }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(Lang.t("bridge.plugin_config")).font(FontFactory.font(
                    size: f16, weight: .bold)).foregroundStyle(T.textMain)
            // 配置页行式（2026-12-28 定版）：
            // 字段行间分隔呼吸、标签左值右、
            // 说明脚注、保存认浅蓝主钮。
            ForEach(Array(ui.states.enumerated()),
                    id: \.element.id) { pair in
                if pair.offset > 0 {
                    Rectangle().fill(T.borderSoft)
                        .frame(height: 0.5)
                }
                fieldRow(pair.element)
            }
            if hasCoordinateField {
                Button(Lang.t(
                    "bridge.plugin_config_use_location")) {
                    locate(overwrite: true)
                }
                .font(FontFactory.font(size: f14, weight: .bold))
                .foregroundStyle(T.accentFg)
                .disabled(ui.locating)
            }
            // 无 secret 字段不显 secret 说明。
            if ui.states.contains(where: {
                $0.field.type == .secret }) {
                Text(Lang.t("bridge.plugin_config_secret_note"))
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
            if let notice = ui.notice {
                Text(notice).font(FontFactory.font(size: f13, weight: .regular))
                    .foregroundStyle(ui.noticeOk ? T.success : T.dangerFg)
            }
            Button { save() } label: {
                Text(Lang.t("bridge.plugin_config_save"))
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.onAccent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(T.switchOn,
                                in: Capsule())
            }
            .buttonStyle(.plain)
        }.modifier(PluginDetailEmbedded(embedded: embedded))
        .accessibilityIdentifier("moment.safety.config")
        .onAppear {
            reload()
            // 进配置页自动读一次坐标预填空
            // 字段（已填不覆盖，手改优先）。
            if hasCoordinateField, !ui.locationTried {
                ui.locationTried = true
                locate(overwrite: false)
            }
        }
    }
    private var hasCoordinateField: Bool {
        manifest.config.contains { $0.isCoordinate }
    }
    /// 一次性定位预填：直用 app 系统定位
    /// 权限（公里级单次，不开常驻、不另设
    /// 插件开关/二次授权）；自动读只填空
    /// 字段，按钮显式重读才覆盖；未授权/
    /// 失败明示手填兜底。
    private func locate(overwrite: Bool) {
        guard !ui.locating else { return }
        ui.locating = true
        Task { @MainActor in
            let outcome = await WeatherService.shared
                .requestCurrentCoords()
            ui.locating = false
            switch outcome {
            case .coords(let lat, let lon):
                for (key, value) in
                    [("lat", lat), ("lon", lon)]
                where manifest.config.contains(
                    where: { $0.key == key }) {
                    if overwrite
                        || (ui.textDrafts[key] ?? "")
                            .isEmpty {
                        ui.textDrafts[key] = String(
                            format: "%.4f", value)
                    }
                }
            case .denied:
                ui.notice = Lang.t(
                    "bridge.plugin_config_location_denied")
                ui.noticeOk = false
            case .failed:
                ui.notice = Lang.t(
                    "bridge.plugin_config_location_failed")
                ui.noticeOk = false
            }
        }
    }
    /// 占位只给示例值不复述 label：schema
    /// placeholder 优先，lat/lon 给坐标例，
    /// secret 已存显已设置，余空占位。
    private func placeholderText(
        _ state: BridgePluginConfigStore.FieldState
    ) -> String {
        let field = state.field
        if let example = field.placeholder {
            return Lang.tf(
                "bridge.plugin_config_example",
                ["value": example])
        }
        switch field.key {
        case "lat":
            return Lang.tf(
                "bridge.plugin_config_example",
                ["value": "23.1291"])
        case "lon":
            return Lang.tf(
                "bridge.plugin_config_example",
                ["value": "113.2644"])
        default:
            // secret 未存亦给占位：空占位 +
            // 无框输入在 HStack 内宽度塌缩
            // 至近零，真机点不中（2026-12-28
            // 天气两密钥项点按无反应定因）。
            if field.type == .secret {
                return Lang.t(state.hasValue
                    ? "bridge.plugin_config_set"
                    : "bridge.plugin_config_unset")
            }
            return ""
        }
    }
    /// 数字键盘：范围含负数（坐标/负 min）
    /// 须带负号键，decimalPad 无负号故走
    /// numbersAndPunctuation；非负走小数盘。
    private func numericKeyboard(
        _ field: BridgePluginConfigField
    ) -> UIKeyboardType {
        if let range = field.effectiveRange,
           range.min >= 0 {
            return .decimalPad
        }
        return .numbersAndPunctuation
    }
    private func reload() {
        ui.states = BridgePluginConfigStore.fieldStates(manifest)
        ui.textDrafts = [:]; ui.secretDrafts = [:]
        ui.secretClears = []; ui.boolDrafts = [:]
        for state in ui.states {
            switch state.field.type {
            case .text, .select:
                if case .string(let v)? = state.value {
                    ui.textDrafts[state.field.key] = v
                }
            case .number:
                if case .number(let v)? = state.value {
                    ui.textDrafts[state.field.key] = v == v.rounded()
                        ? String(Int(v)) : String(v)
                }
            case .boolean:
                if case .boolean(let v)? = state.value {
                    ui.boolDrafts[state.field.key] = v
                }
            case .secret:
                break
            }
        }
    }
    @ViewBuilder private func fieldRow(_ state: BridgePluginConfigStore.FieldState
    ) -> some View {
        let field = state.field
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Text(field.label).font(FontFactory.font(size: f14, weight: .bold))
                    .foregroundStyle(T.textMain)
                if field.required {
                    Text(Lang.t("bridge.plugin_config_required")).font(FontFactory.font(
                            size: f12, weight: .regular)).foregroundStyle(state.hasValue
                            ? T.textSecondary : T.warning)
                }
                Spacer()
                // 设置标签左、值右（借 Loon）：
                // 开关/选择入标签行右端。
                if field.type == .boolean {
                    Toggle(field.label,
                           isOn: boolBinding(field.key))
                        .labelsHidden().tint(T.switchOn)
                        .accessibilityLabel(field.label)
                }
                if field.type == .select {
                    Picker(field.label,
                           selection: draftBinding(field.key)) {
                        ForEach(field.options, id: \.self) {
                            Text($0).tag($0)
                        }
                    }.pickerStyle(.menu).labelsHidden()
                        .accessibilityLabel(field.label)
                }
                if field.type == .secret {
                    Text(Lang.t(state.hasValue && !ui.secretClears.contains(field.key)
                        ? "bridge.plugin_config_set" : "bridge.plugin_config_unset"))
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
            }
            switch field.type {
            case .text:
                TextField("", text: draftBinding(field.key),
                          prompt: Text(placeholderText(state)))
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                    .keyboardType(field.isCoordinate
                        ? numericKeyboard(field) : .default)
                    .accessibilityLabel(field.label)
                    .configInputBox(f14)
            case .secret:
                HStack(spacing: 12) {
                    SecureField(placeholderText(state),
                                text: secretBinding(field.key))
                        .textInputAutocapitalization(.never).autocorrectionDisabled()
                        .accessibilityLabel(field.label)
                        .configInputBox(f14)
                    if state.hasValue {
                        Button(Lang.t("bridge.plugin_config_clear")) {
                            ui.secretClears.insert(field.key)
                            ui.secretDrafts[field.key] = ""
                        }.font(FontFactory.font(size: f13, weight: .regular))
                        .foregroundStyle(T.dangerFg)
                        .frame(minHeight: 44)
                    }
                }
                // 天气 key 被服务端拒绝明示
                // （C-4，旧独立页文案迁此）。
                if manifest.id == BridgePluginConfigStore
                        .weatherPluginId,
                   field.key == "qweatherKey"
                    || field.key == "caiyunKey" {
                    let provider = field.key == "qweatherKey"
                        ? "qweather" : "caiyun"
                    if weatherService.customKeyRejected.contains(provider) {
                        Text(Lang.t("settings.weather_custom_rejected"))
                            .font(FontFactory.font(
                                size: f12, weight: .regular))
                            .foregroundStyle(T.warning)
                    }
                }
            case .number:
                TextField("", text: draftBinding(field.key),
                          prompt: Text(placeholderText(state)))
                    .keyboardType(numericKeyboard(field))
                    .accessibilityLabel(field.label)
                    .configInputBox(f14)
            case .boolean, .select:
                EmptyView()
            }
        }
    }

    private func draftBinding(_ key: String) -> Binding<String> {
        Binding(get: { ui.textDrafts[key] ?? "" }, set: { ui.textDrafts[key] = $0 })
    }
    private func secretBinding(_ key: String) -> Binding<String> {
        Binding(get: { ui.secretDrafts[key] ?? "" }, set: {
                    ui.secretDrafts[key] = $0
                    if !$0.isEmpty {
                        ui.secretClears.remove(key)
                    }
                })
    }
    private func boolBinding(_ key: String) -> Binding<Bool> {
        Binding(get: { ui.boolDrafts[key] ?? false }, set: { ui.boolDrafts[key] = $0 })
    }

    private func reject(_ text: String) {
        ui.notice = text; ui.noticeOk = false
    }
    private func boundText(_ v: Double) -> String {
        v == v.rounded() && abs(v) < 1e15
            ? String(Int(v)) : String(v)
    }
    /// 数值解析+范围校验：回 (值, 错误文案)，
    /// 非法明示字段与范围、不报已保存。
    private func parseNumber(
        _ field: BridgePluginConfigField, _ draft: String
    ) -> (Double?, String?) {
        let normalized = draft.contains(".") ? draft
            : draft.replacingOccurrences(of: ",", with: ".")
        guard let v = Double(normalized), v.isFinite else {
            return (nil, Lang.tf(
                "bridge.plugin_config_field_number",
                ["label": field.label]))
        }
        if let range = field.effectiveRange,
           v < range.min || v > range.max {
            if range.min.isFinite && range.max.isFinite {
                return (nil, Lang.tf(
                    "bridge.plugin_config_field_range",
                    ["label": field.label,
                     "min": boundText(range.min),
                     "max": boundText(range.max)]))
            }
            return (nil, Lang.tf(range.min.isFinite
                ? "bridge.plugin_config_field_min"
                : "bridge.plugin_config_field_max",
                ["label": field.label,
                 "min": boundText(range.min),
                 "max": boundText(range.max)]))
        }
        return (v, nil)
    }
    private func requiredError(
        _ field: BridgePluginConfigField) -> String {
        Lang.tf("bridge.plugin_config_field_required",
                ["label": field.label])
    }
    private func save() {
        var values: [String: BridgePluginConfigDefault?] = [:]
        for state in ui.states {
            let field = state.field
            let draft = (ui.textDrafts[field.key] ?? "")
                .trimmingCharacters(in: .whitespaces)
            switch field.type {
            case .secret:
                let secret = ui.secretDrafts[field.key] ?? ""
                if ui.secretClears.contains(field.key) {
                    if field.required {
                        return reject(requiredError(field))
                    }
                    values[field.key] = .some(nil)
                } else if !secret.isEmpty {
                    values[field.key] = .string(secret)
                } else if field.required && !state.hasValue {
                    return reject(requiredError(field))
                }
            case .text:
                if draft.isEmpty {
                    if field.required {
                        return reject(requiredError(field))
                    }
                    values[field.key] = .some(nil)
                } else if field.isCoordinate {
                    let (_, error) = parseNumber(field, draft)
                    if let error { return reject(error) }
                    values[field.key] = .string(draft)
                } else {
                    values[field.key] =
                        .string(ui.textDrafts[field.key] ?? "")
                }
            case .select:
                if draft.isEmpty {
                    if field.required {
                        return reject(requiredError(field))
                    }
                } else if field.options.contains(draft) {
                    values[field.key] = .string(draft)
                } else {
                    return reject(Lang.t(
                        "bridge.plugin_config_invalid"))
                }
            case .number:
                if draft.isEmpty {
                    if field.required {
                        return reject(requiredError(field))
                    }
                    values[field.key] = .some(nil)
                } else {
                    let (value, error) =
                        parseNumber(field, draft)
                    if let error { return reject(error) }
                    values[field.key] = .number(value!)
                }
            case .boolean:
                values[field.key] = .boolean(ui.boolDrafts[field.key] ?? false)
            }
        }
        switch BridgePluginConfigStore.save(manifest, values: values) {
        case .success:
            ui.notice = Lang.t("bridge.plugin_config_saved")
            ui.noticeOk = true
            reload()
            onSaved?()
        case .failure:
            ui.notice = Lang.t("bridge.plugin_config_invalid")
            ui.noticeOk = false
        }
    }
}

/// 配置输入框单源：满宽 + 44 高热区 +
/// 可见框面（Web panel 输入框同口径
/// flex:1/描边/内距）。无框无帧时空
/// secret 字段在 HStack 内按占位宽塌缩、
/// 不可见且点不中（2026-12-28 真机
/// 天气两密钥项定因），文本/数字同族
/// 一并入框防同病。
private extension View {
    func configInputBox(_ size: CGFloat) -> some View {
        font(FontFactory.font(size: size, weight: .regular))
            .foregroundStyle(T.textMain)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 44,
                   alignment: .leading)
            .background(
                RoundedRectangle(
                    cornerRadius: Radius.controlS,
                    style: .continuous)
                    .fill(T.fillHoverStrong))
            .overlay(
                RoundedRectangle(
                    cornerRadius: Radius.controlS,
                    style: .continuous)
                    .strokeBorder(T.glassBorder,
                                  lineWidth: 0.5))
            .contentShape(RoundedRectangle(
                cornerRadius: Radius.controlS,
                style: .continuous))
    }
}

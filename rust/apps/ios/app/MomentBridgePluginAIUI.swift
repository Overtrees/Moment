// ── AI 详情段 UI（独立授权逐 mode 勾选/去
// 向明示/日上限/用量账）：自
// MomentBridgePluginAI.swift 拆出守单文件
// 1000 行上限；状态真源
// BridgePluginAIHost 授权账，控件安全面标
// 记 moment.safety.ai-grant，界面操控不可
// 代勾。文案 bridge.plugin_ai_* 五语。

import Foundation
import SwiftUI

// ── 详情页 AI 段（独立授权逐 mode 勾选/去
// 向明示/日上限/用量账）：状态真源
// BridgePluginAIHost 授权账，控件安全面标
// 记 moment.safety.ai-grant，界面操控不可
// 代勾。文案 bridge.plugin_ai_* 五语。
struct BridgePluginAISection: View {
    @EnvironmentObject private var langStore: LangStore
    let item: BridgePluginInstalled
    var embedded = false
    final class AISectionUI: ObservableObject {
        @Published var revision = 0
    }
    @StateObject private var ui = AISectionUI()

    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .headline)
    }

    var body: some View {
        let manifest = item.package.manifest
        if let decl = manifest.phase3.ai {
            let grant = BridgePluginAIHost
                .loadGrant(pluginId: item.id)
            let effective = BridgePluginAIHost
                .effectiveModes(
                    manifest: manifest, grant: grant)
            let usage = BridgePluginAIHost
                .loadUsage(pluginId: item.id)
            VStack(alignment: .leading,
                   spacing: 10) {
                Text(Lang.t("bridge.plugin_ai_title"))
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                // 参数行序/行型认骨架 capabilityRows
                // 声明表迭代（三期）；modeSwitch 逐
                // mode 展开，显隐/授权判定仍宿主，
                // 安全标记不变。未知行跳过留 Diag。
                ForEach(BridgePluginSkeleton
                    .capabilityRows) { row in
                    capabilityRow(
                        row.key, decl, manifest,
                        grant, effective, usage)
                }
            }
            .modifier(PluginDetailEmbedded(
                embedded: embedded))
            .accessibilityIdentifier(
                BridgePluginAIHost.grantSurface)
        }
    }

    /// 骨架参数行渲染分发（行体与现行逐字
    /// 同文案/交互；未知键宽容跳过）。
    @ViewBuilder
    private func capabilityRow(
        _ key: String,
        _ decl: BridgePluginAI,
        _ manifest: BridgePluginManifest,
        _ grant: BridgePluginAIHost.Grant,
        _ effective: [String],
        _ usage: BridgePluginAIHost.Usage
    ) -> some View {
        switch key {
        case "note":
            Text(Lang.t("bridge.plugin_ai_note"))
                .font(FontFactory.font(
                    size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
        case "target":
            if !targetLine(decl).isEmpty {
                Text(targetLine(decl))
                    .font(FontFactory.font(
                        size: f12,
                        weight: .regular))
                    .foregroundStyle(
                        T.textSecondary)
            }
        case "modeSwitch":
            ForEach(decl.modes, id: \.self) {
                mode in
                HStack {
                    Text(modeLabel(mode))
                        .font(FontFactory.font(
                            size: f14,
                            weight: .regular))
                        .foregroundStyle(T.textMain)
                    Spacer()
                    Toggle("", isOn: Binding(
                        get: {
                            effective.contains(mode)
                        },
                        set: { on in
                            var modes =
                                Set(effective)
                            if on {
                                modes.insert(mode)
                            } else {
                                modes.remove(mode)
                            }
                            BridgePluginAIHost
                                .saveGrant(
                                    manifest:
                                        manifest,
                                    ai: !modes
                                        .isEmpty,
                                    modes:
                                        Array(modes),
                                    dailyLimit:
                                        grant
                                        .dailyLimit)
                            BridgeHaptics.toggle()
                            ui.revision += 1
                        }))
                        .momentSwitch()
                        .accessibilityIdentifier(
                            BridgePluginAIHost
                                .grantSurface)
                        .accessibilityLabel(
                            modeLabel(mode))
                }
            }
        case "dailyLimit":
            HStack {
                Text(Lang.t(
                    "bridge.plugin_ai_daily_limit"))
                    .font(FontFactory.font(
                        size: f14,
                        weight: .regular))
                    .foregroundStyle(T.textMain)
                Spacer()
                Stepper(
                    "\(grant.dailyLimit)",
                    value: Binding(
                        get: { grant.dailyLimit },
                        set: { limit in
                            BridgePluginAIHost
                                .saveGrant(
                                    manifest:
                                        manifest,
                                    ai: grant.ai,
                                    modes: effective,
                                    dailyLimit: limit)
                            ui.revision += 1
                        }),
                    in: 1...BridgePluginAIHost
                        .maxDailyLimit)
                    .accessibilityIdentifier(
                        BridgePluginAIHost
                            .grantSurface)
                    .accessibilityLabel(Lang.t(
                        "bridge.plugin_ai_daily_limit"))
                    .accessibilityValue(
                        "\(grant.dailyLimit)")
            }
        case "usage":
            Text(Lang.tf(
                "bridge.plugin_ai_usage",
                ["calls": "\(usage.calls)",
                 "limit": "\(grant.dailyLimit)",
                 "input": "\(usage.inputTokens)",
                 "output":
                    "\(usage.outputTokens)"]))
                .font(FontFactory.font(
                    size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
        default:
            let _ = BridgePluginSkeleton
                .noteUnknownSection(
                    key, surface: "capability")
            EmptyView()
        }
    }

    private func modeLabel(_ mode: String)
        -> String {
        switch mode {
        case "on-device":
            return Lang.t(
                "bridge.plugin_ai_on_device")
        case "byok":
            return Lang.t("bridge.plugin_ai_byok")
        default:
            return Lang.t("bridge.plugin_ai_mcp")
        }
    }

    private func targetLine(
        _ decl: BridgePluginAI) -> String {
        var parts: [String] = []
        if !decl.host.isEmpty {
            parts.append(Lang.t(
                "bridge.plugin_ai_target")
                + " " + decl.host)
        }
        if !decl.model.isEmpty {
            parts.append(Lang.t(
                "bridge.plugin_ai_model")
                + " " + decl.model)
        }
        if !decl.credentialSlot.isEmpty {
            parts.append(Lang.t(
                "bridge.plugin_ai_slot")
                + " " + decl.credentialSlot)
        }
        return parts.joined(separator: " · ")
    }
}

// ── 触发详情段 UI（授权勾选/确认策略/defer
// 待跑点按/运行账）：自
// MomentBridgePluginTriggers.swift 拆出守单
// 文件 1000 行上限；状态真源
// BridgePluginTriggerStore，控件安全面标记
// moment.safety.config，界面操控不可代勾
// 代点。文案 bridge.plugin_trigger_* 五语。

import Foundation
import SwiftUI
import UIKit

// ── 详情页触发段（授权勾选/策略/待跑/账）──
// 触发运行账行模型（自 Triggers 迁入，SZ216 体量锁；账落盘/调度仍在 Triggers）。
struct BridgeTriggerEntry: Codable, Identifiable {
    var runId: String
    var pluginId: String
    var triggerId: String
    var kind: String
    var slot: Double?
    var policy: String
    var status: String
    var reason: String = ""
    var at: Double
    var finishedAt: Double?
    var catchUp: Bool = false
    var expiresAt: Double?
    var eventMemoId: String = ""
    var eventChangeKind: String = ""
    var id: String { runId }
}

struct BridgePluginTriggerSection: View {
    @EnvironmentObject private var langStore: LangStore
    let item: BridgePluginInstalled
    var embedded = false
    @ObservedObject private var scheduler =
        BridgePluginTriggerScheduler.shared
    final class TriggerSectionUI: ObservableObject {
        @Published var revision = 0
        /// 已点运行/忽略的待跑 id（防抖单源：
        /// 调度器无 @Published，点后行即消失，
        /// 不等异步账回写才退场、防重复点）。
        @Published var handled: Set<String> = []
        /// 最近一次点按结果行（行内反馈）。
        @Published var resultText: String?
        @Published var resultOk = true
    }
    @StateObject private var ui = TriggerSectionUI()

    var body: some View {
        let triggers = item.package.manifest
            .phase3.triggers
        if !triggers.isEmpty {
            VStack(alignment: .leading,
                   spacing: 10) {
                Text(Lang.t(
                    "bridge.plugin_trigger_title"))
                    .font(FontFactory.font(
                        size: FontFactory.scaledSize(
                            16, style: .headline),
                        weight: .bold))
                    .foregroundStyle(T.textMain)
                Text(Lang.t(
                    "bridge.plugin_trigger_note"))
                    .font(FontFactory.font(
                        size: FontFactory.scaledSize(
                            12, style: .caption1),
                        weight: .regular))
                    .foregroundStyle(T.textSecondary)
                HStack {
                    Text(Lang.t(
                        "bridge.plugin_trigger_grant"))
                        .font(FontFactory.font(
                            size: FontFactory
                                .scaledSize(
                                    14, style: .body),
                            weight: .regular))
                        .foregroundStyle(T.textMain)
                    Spacer()
                    Toggle("", isOn: Binding(
                        get: {
                            BridgePluginTriggerStore
                                .grantOf(item.id)
                                .granted
                        },
                        set: { on in
                            BridgePluginTriggerStore
                                .setGrant(
                                    item.id,
                                    granted: on,
                                    triggers:
                                        triggers,
                                    nowMs: Date()
                                        .timeIntervalSince1970
                                        * 1000)
                            BridgeHaptics.toggle()
                            ui.revision += 1
                        }))
                        .momentSwitch()
                        .accessibilityLabel(Lang.t(
                            "bridge.plugin_trigger_grant"))
                        .accessibilityIdentifier(
                            "moment.safety.config")
                }
                ForEach(triggers) { trigger in
                    HStack {
                        Text(trigger.id + "（"
                            + kindLabel(trigger)
                            + "）")
                            .font(FontFactory.font(
                                size: FontFactory
                                    .scaledSize(
                                        13,
                                        style: .footnote),
                                weight: .regular))
                            .foregroundStyle(
                                T.textSecondary)
                        Spacer()
                        if trigger.kind
                            != "shortcut" {
                            Picker("", selection:
                                Binding(
                                    get: {
                                        BridgePluginTriggerStore
                                            .policyOf(
                                                item.id,
                                                trigger:
                                                    trigger)
                                    },
                                    set: { policy in
                                        BridgePluginTriggerStore
                                            .setPolicy(
                                                item.id,
                                                triggerId:
                                                    trigger.id,
                                                policy:
                                                    policy)
                                        ui.revision += 1
                                    })) {
                                ForEach(
                                    BridgePluginTriggers
                                        .policies,
                                    id: \.self
                                ) { policy in
                                    Text(Lang.t(
                                        "bridge.plugin_trigger_policy_"
                                        + policy))
                                        .tag(policy)
                                }
                            }
                            .labelsHidden()
                            .accessibilityIdentifier(
                                "moment.safety.config")
                        }
                    }
                }
                ForEach(BridgePluginTriggerStore
                    .pending(item.id).filter {
                        !ui.handled.contains($0.runId)
                    }) { pending in
                    HStack(spacing: 12) {
                        Text(Lang.t(
                            "bridge.plugin_trigger_pending")
                            + "：" + pending.triggerId)
                            .font(FontFactory.font(
                                size: FontFactory
                                    .scaledSize(
                                        13,
                                        style: .footnote),
                                weight: .regular))
                            .foregroundStyle(T.textMain)
                        Spacer()
                        Button(Lang.t(
                            "bridge.plugin_trigger_run_now")
                        ) {
                            // 防抖：先入 handled 行
                            // 即消失，再发运行。
                            ui.handled.insert(
                                pending.runId)
                            ui.resultText = Lang.t(
                                "bridge.plugin_running")
                                + "：" + pending.triggerId
                            ui.resultOk = true
                            BridgeHaptics.success()
                            scheduler.runPending(
                                pending.runId)
                        }
                        .font(FontFactory.font(
                            size: FontFactory.scaledSize(
                                14, style: .body),
                            weight: .bold))
                        .foregroundStyle(T.accentFg)
                        .bridgeHitTarget()
                        .buttonStyle(PluginPressStyle(
                            radius: Radius.pill))
                        .accessibilityIdentifier(
                            "moment.safety.config")
                        Button(Lang.t(
                            "bridge.plugin_trigger_dismiss")
                        ) {
                            ui.handled.insert(
                                pending.runId)
                            ui.resultText = Lang.t(
                                "bridge.plugin_trigger_dismiss")
                                + "：" + pending.triggerId
                            ui.resultOk = true
                            BridgeHaptics.toggle()
                            scheduler.dismissPending(
                                pending.runId)
                            ui.revision += 1
                        }
                        .font(FontFactory.font(
                            size: FontFactory.scaledSize(
                                14, style: .body),
                            weight: .regular))
                        .foregroundStyle(T.textSecondary)
                        .bridgeHitTarget()
                        .buttonStyle(PluginPressStyle(
                            radius: Radius.pill))
                        .accessibilityIdentifier(
                            "moment.safety.config")
                    }
                }
                if let result = ui.resultText {
                    BridgeInlineStatus(
                        text: result, ok: ui.resultOk,
                        onClose: {
                            ui.resultText = nil
                        })
                }
                let ledger = BridgePluginTriggerStore
                    .ledger(item.id).suffix(5)
                    .reversed()
                if !ledger.isEmpty {
                    Text(Lang.t(
                        "bridge.plugin_trigger_ledger"))
                        .font(FontFactory.font(
                            size: FontFactory
                                .scaledSize(
                                    14, style: .body),
                            weight: .bold))
                        .foregroundStyle(T.textMain)
                    ForEach(Array(ledger)) { entry in
                        Text(entry.triggerId + " · "
                            + entry.status
                            + (entry.reason.isEmpty
                                ? ""
                                : " · " + entry.reason)
                            + (entry.catchUp
                                ? " · catch-up" : ""))
                            .font(FontFactory.font(
                                size: FontFactory
                                    .scaledSize(
                                        12,
                                        style: .caption1),
                                weight: .regular))
                            .foregroundStyle(
                                T.textSecondary)
                    }
                }
            }
            .modifier(PluginDetailEmbedded(
                embedded: embedded))
            .id(ui.revision)
        }
    }

    private func kindLabel(
        _ trigger: BridgePluginTrigger
    ) -> String {
        switch trigger.kind {
        case "schedule":
            return Lang.t(
                "bridge.plugin_trigger_schedule")
                + (trigger.dailyAt.isEmpty
                    ? " \(trigger.everyMinutes)min"
                    : " " + trigger.dailyAt)
        case "event":
            return Lang.t(
                "bridge.plugin_trigger_event")
        default:
            return Lang.t(
                "bridge.plugin_trigger_shortcut")
        }
    }
}

// 扩展 scope 原地编辑（SZ216 体量拆分自
// MomentBridgeExtUX.swift 迁出，纯搬移零行为变更）。
import SwiftUI

/// 原地补授/收回 scope（2026-12-26 裁定）：
/// 不换密钥、不重配对；有效集认配对上限交集，
/// 超上限勾选在保存后自动收敛并明示。
struct BridgeScopeEditorView: View {
    @ObservedObject var bridge: BridgeCoordinator
    @EnvironmentObject private var langStore: LangStore
    @Environment(\.dismiss) private var dismiss
    final class UI: ObservableObject {
        @Published var write = false
        @Published var ops = false
        @Published var ui = false
        @Published var notify = false
        @Published var loaded = false
    }
    @StateObject private var ui = UI()
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    /// 超配对上限判据：中继上限非空且不含该
    /// scope 即配对时未授，行禁用并明注；上限
    /// 未回带（未连接）不预判禁用。
    private func overCap(_ scope: String) -> Bool {
        !bridge.relayScopes.isEmpty
            && !bridge.relayScopes.contains(scope)
    }
    private func rowMeta(_ noteKey: String,
                         _ scope: String) -> String {
        overCap(scope)
            ? Lang.t(noteKey) + " · "
                + Lang.t("bridge.scope_over_cap")
            : Lang.t(noteKey)
    }
    @ViewBuilder
    private var titleNote: some View {
        // 说明只留一句（半屏审计补差）。
        Text(Lang.t("bridge.scope_editor_note"))
            .font(FontFactory.font(
                size: f13, weight: .regular))
            .foregroundStyle(T.textSecondary)
    }
    @ViewBuilder
    private var leftRows: some View {
        // 四行各带副标题，文案与扩展 2×2
        // 格说明同源（pair_cap_*_note）。
        ToggleRow(
            title: Lang.t("bridge.cap_view"),
            meta: Lang.t("bridge.pair_cap_view_note")
                + " · "
                + Lang.t("bridge.scope_read_locked"),
            glyph: .eye,
            isOn: .constant(true))
            .disabled(true)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .glassCard(radius: Radius.panel)
        ToggleRow(
            title: Lang.t("bridge.cap_edit"),
            meta: rowMeta(
                "bridge.pair_cap_edit_note", "write"),
            glyph: .pencil,
            isOn: $ui.write)
            .disabled(overCap("write"))
            .opacity(overCap("write") ? 0.55 : 1)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .glassCard(radius: Radius.panel)
    }
    @ViewBuilder
    private var rightRows: some View {
        ToggleRow(
            title: Lang.t("bridge.cap_maintain"),
            meta: rowMeta(
                "bridge.pair_cap_maintain_note", "ops"),
            glyph: .wrench,
            isOn: $ui.ops)
            .disabled(overCap("ops"))
            .opacity(overCap("ops") ? 0.55 : 1)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .glassCard(radius: Radius.panel)
        ToggleRow(
            title: Lang.t("bridge.cap_notify"),
            meta: rowMeta(
                "bridge.pair_cap_notify_note", "notify"),
            glyph: .bell,
            isOn: $ui.notify)
            .disabled(overCap("notify"))
            .opacity(overCap("notify") ? 0.55 : 1)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .glassCard(radius: Radius.panel)
        ToggleRow(
            title: Lang.t("bridge.cap_uidrive"),
            meta: rowMeta(
                "bridge.pair_cap_uidrive_note", "ui"),
            glyph: .cursor,
            isOn: $ui.ui)
            .disabled(overCap("ui"))
            .opacity(overCap("ui") ? 0.55 : 1)
            .frame(maxWidth: .infinity,
                   alignment: .leading)
            .glassCard(radius: Radius.panel)
    }
    @ViewBuilder
    private var actionRow: some View {
        // 底部双 pill 并排：取消灰、保存浅蓝
        // 填充认开关令牌，等宽同高。
        HStack(spacing: 12) {
            Button(Lang.t("bridge.plugin_cancel")) {
                dismiss()
            }
            .font(FontFactory.font(
                size: f16, weight: .bold))
            .foregroundStyle(T.textSecondary)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                T.textSecondary.opacity(
                    T.capsuleTintOpacity),
                in: Capsule())
            Button(Lang.t("bridge.scope_save")) {
                var desired = ["read"]
                if ui.write { desired.append("write") }
                if ui.ops { desired.append("ops") }
                if ui.ui { desired.append("ui") }
                if ui.notify { desired.append("notify") }
                bridge.updateScopes(desired)
                dismiss()
            }
            .font(FontFactory.font(
                size: f16, weight: .bold))
            .foregroundStyle(T.onAccent)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(T.switchOn, in: Capsule())
        }
        .padding(.top, 6)
    }
    var body: some View {
        // 分档归栏：权限调整不劈栏，认 sheet
        // 实际容器宽，够宽 2×2 网格、窄档单
        // 列四行，动作行粘性置底；禁直读整
        // 窗 tier。标题左排文本逐值不变。
        GeometryReader { geo in
            let tier = ExtensionTier(
                containerW: geo.size.width
                        - 2 * SubpageTier.sheetPadH,
                containerH: geo.size.height)
            ScrollView {
                VStack(alignment: .leading,
                       spacing: 14) {
                    Text(Lang.t(
                        "bridge.permission_adjust_title"))
                        .font(FontFactory.font(
                            size: f16, weight: .bold))
                        .foregroundStyle(T.textMain)
                    titleNote
                    LazyVGrid(columns: Array(
                        repeating: GridItem(
                            .flexible(), spacing: 12),
                        count: tier.featureTwoColumn
                            ? 2 : 1),
                        alignment: .leading,
                        spacing: 12) {
                        leftRows
                        rightRows
                    }
                }
                .padding(.horizontal, SubpageTier.sheetPadH)
                .padding(.top, 20)
                .padding(.bottom, 20)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
            }
            .safeAreaInset(edge: .bottom) {
                actionRow
                    .padding(.horizontal, SubpageTier.sheetPadH)
                    .padding(.top, 10)
                    .padding(.bottom, 8)
                    .background(T.bg.opacity(0.92))
            }
            .onAppear {
                SubpageLayout.logDecision(
                    column: .wide, page: "scope",
                    containerW: geo.size.width
                    - 2 * SubpageTier.sheetPadH,
                    src: "sheet-ext", extTier: tier)
            }
        }
        // 授权配置面不可驱动（一期⑦）。
        .accessibilityIdentifier(
            "moment.safety.scope-editor")
        .onAppear {
            guard !ui.loaded else { return }
            ui.loaded = true
            ui.write = bridge.scopes.contains("write")
            ui.ops = bridge.scopes.contains("ops")
            ui.ui = bridge.scopes.contains("ui")
            ui.notify = bridge.scopes.contains("notify")
        }
    }
}

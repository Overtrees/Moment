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
    var body: some View {
        // sheet 滚动：横屏 medium 不裁切（272）。
        ScrollView {
        VStack(alignment: .leading, spacing: 14) {
            Text(Lang.t("bridge.permission_adjust_title"))
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
            // 说明只留一句（半屏审计补差）。
            Text(Lang.t("bridge.scope_editor_note"))
                .font(FontFactory.font(
                    size: f13, weight: .regular))
                .foregroundStyle(T.textSecondary)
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
            ToggleRow(
                title: Lang.t("bridge.cap_edit"),
                meta: rowMeta(
                    "bridge.pair_cap_edit_note", "write"),
                glyph: .pencil,
                isOn: $ui.write)
                .disabled(overCap("write"))
                .opacity(overCap("write") ? 0.55 : 1)
            ToggleRow(
                title: Lang.t("bridge.cap_maintain"),
                meta: rowMeta(
                    "bridge.pair_cap_maintain_note", "ops"),
                glyph: .wrench,
                isOn: $ui.ops)
                .disabled(overCap("ops"))
                .opacity(overCap("ops") ? 0.55 : 1)
            ToggleRow(
                title: Lang.t("bridge.cap_uidrive"),
                meta: rowMeta(
                    "bridge.pair_cap_uidrive_note", "ui"),
                glyph: .cursor,
                isOn: $ui.ui)
                .disabled(overCap("ui"))
                .opacity(overCap("ui") ? 0.55 : 1)
            // 底部双 pill 并排：取消灰、保存蓝
            // 填充，等宽同高。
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
                    bridge.updateScopes(desired)
                    dismiss()
                }
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.onAccent)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(T.accent, in: Capsule())
            }
            .padding(.top, 6)
        }
        .padding(20)
        // 横屏 sheet 满幅时内容限宽居中
        // （2026-12-28 真机重叠错位同治：
        // 行不拉满整屏、开关不贴远缘；
        // 560 同导出面板宽限，竖屏不变）。
        .frame(maxWidth: 560, alignment: .leading)
        .frame(maxWidth: .infinity)
        // 授权配置面不可驱动（一期⑦）。
        .accessibilityIdentifier(
            "moment.safety.scope-editor")
        }
        .onAppear {
            guard !ui.loaded else { return }
            ui.loaded = true
            ui.write = bridge.scopes.contains("write")
            ui.ops = bridge.scopes.contains("ops")
            ui.ui = bridge.scopes.contains("ui")
        }
    }
}

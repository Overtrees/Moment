// ── 商店筛选卡+刷新圆钮（2026-12-28 融合
// 裁定，自 MomentBridgePluginSettings 拆分
// 守 1000 行上限）：筛选卡独立第一位、
// 日志分类同款展开、计数认 Fmt.count、
// 刷新圆钮同行右侧直径对齐筛选行高。
import SwiftUI

extension BridgePluginSectionView {
    /// 分类计数（格式认日志 Fmt.count 单源）。
    func categoryCount(_ cat: String) -> Int {
        cat == "all" ? store.indexEntries.count
            : store.indexEntries.filter {
                $0.iconTint == cat }.count
    }
    func categoryDot(_ cat: String) -> Color {
        switch cat {
        case "diag": return T.iconDiag
        case "create": return T.iconCreate
        case "connector": return T.iconConnect
        case "ops": return T.accentFg
        default: return T.textSecondary
        }
    }
    func categoryRow(_ cat: String,
        selected: Bool) -> some View {
        HStack(spacing: 10) {
            Circle().fill(categoryDot(cat))
                .frame(width: 10, height: 10)
            Text(Lang.t("bridge.plugin_cat_" + cat))
                .font(FontFactory.font(size: f14,
                    weight: selected ? .bold : .regular))
                .foregroundStyle(selected
                    ? T.textMain : T.textSecondary)
            Spacer()
            Text(Fmt.count(categoryCount(cat)))
                .font(FontFactory.font(size: f13,
                    weight: .regular))
                .foregroundStyle(T.textSecondary)
        }
    }
    /// 筛选卡：收起左当前分类右计数+chevron，
    /// 展开纵列胶囊高亮（日志分类同款）。
    var storeFilterCard: some View {
        VStack(spacing: 0) {
            Button {
                SubpageTransition.perform {
                    ui.categoryOpen.toggle() }
            } label: {
                HStack(spacing: 10) {
                    Circle().fill(
                        categoryDot(ui.category))
                        .frame(width: 10, height: 10)
                    Text(Lang.t("bridge.plugin_cat_"
                        + ui.category))
                        .font(FontFactory.font(
                            size: f16, weight: .bold))
                        .foregroundStyle(T.textMain)
                    Spacer()
                    Text(Fmt.count(
                        categoryCount(ui.category)))
                        .font(FontFactory.font(
                            size: f14, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                    RowChevron(expanded: ui.categoryOpen)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .contentShape(Rectangle())
            }
            if ui.categoryOpen {
                VStack(spacing: 4) {
                    ForEach(["all", "ops", "diag",
                        "create", "connector"],
                        id: \.self) { cat in
                        let selected = ui.category == cat
                        Button {
                            ui.category = cat
                            SubpageTransition.perform {
                                ui.categoryOpen = false }
                        } label: {
                            categoryRow(cat,
                                selected: selected)
                            .padding(.horizontal, 12)
                            .frame(height: 40)
                            .background(selected
                                ? T.fillHoverStrong
                                : Color.clear,
                                in: Capsule())
                            .contentShape(Capsule())
                        }
                        .accessibilityLabel(Lang.t(
                            "bridge.plugin_cat_" + cat))
                        .accessibilityAddTraits(selected
                            ? [.isSelected] : [])
                    }
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 10)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(radius: Radius.panel)
    }
    /// 刷新商店圆钮：筛选卡同行右侧，直径
    /// 对齐筛选行高，刷新中图标旋转。
    var storeRefreshButton: some View {
        Button { store.refreshIndex(force: true) } label: {
            Image(systemName:
                Icons.arrowTriangle2Circlepath)
                .font(FontFactory.font(
                    size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
                .rotationEffect(.degrees(
                    store.indexLoading ? 360 : 0))
                .animation(store.indexLoading
                    ? .linear(duration: 0.9)
                        .repeatForever(autoreverses: false)
                    : .default,
                    value: store.indexLoading)
                .frame(width: 50, height: 50)
                .glassControl(radius: Radius.pill)
        }
        .disabled(store.indexLoading)
        .accessibilityLabel(Lang.t(
            "bridge.plugin_index_refresh"))
    }

}

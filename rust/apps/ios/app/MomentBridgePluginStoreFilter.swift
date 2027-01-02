// ── 商店筛选卡+刷新圆钮（2026-12-28 融合
// 裁定，自 MomentBridgePluginSettings 拆分
// 守 1000 行上限）：筛选卡独立第一位、
// 日志分类同款展开、计数认 Fmt.count、
// 刷新圆钮同行右侧直径对齐筛选行高。
import SwiftUI

extension BridgePluginSectionView {
    /// 筛选行高单源（2027-01-01 真机照片：
    /// 刷新圆钮 50 硬编比胶囊矮一圈）：胶囊
    /// 头行与刷新圆钮直径同认此令牌——上下
    /// 垫 14×2 加 chevron 槽（随 chromeScale
    /// 放大），手机档 56、大屏同比例。展开
    /// 态胶囊纵长不改令牌，圆钮认收起行高。
    var storeFilterRowHeight: CGFloat {
        14 * 2 + IconToken.chevron.slotSize(
            scale: SubpageLayout.tier.chromeScale)
    }
    /// 分类计数认 meta.counts 全账（真分页，
    /// 不认已加载条目；格式认 Fmt.count 单源）。
    func categoryCount(_ cat: String) -> Int {
        store.indexMeta?.counts[cat] ?? 0
    }
    /// 近底预取：已加载末尾第 4 行浮现即拉下
    /// 一页（哨兵兜底），防重入认 store 账。
    func prefetchStoreIfNeeded(
        _ entry: BridgePluginIndexEntry,
        _ entries: [BridgePluginIndexEntry]) {
        if entries.count >= 4,
           entry.id == entries[entries.count - 4].id {
            store.loadNextPage(category: ui.category)
        }
    }
    /// 列表末哨兵：有更多页时常驻末行，浮现
    /// 触发懒加载下一页；加载中显转圈。
    @ViewBuilder
    var storeLoadMoreSentinel: some View {
        if store.isIndexCategoryFailed(
            category: ui.category),
           !store.loadedEntries(
               category: ui.category).isEmpty {
            // 页失败留重试行（哨兵 onAppear 不
            // 重触发，不靠滚动重试）。
            BridgeResultBanner(
                text: Lang.t(
                    "bridge.plugin_index_failed"),
                ok: false,
                retry: {
                    store.loadNextPage(
                        category: ui.category)
                })
                .padding(.vertical, 12)
        } else if store.hasMoreIndexPages(
            category: ui.category) {
            HStack {
                Spacer()
                ProgressView()
                Spacer()
            }
            .padding(.vertical, 12)
            .onAppear {
                store.loadNextPage(
                    category: ui.category)
            }
        }
    }
    func categoryDot(_ cat: String) -> Color {
        IconCategory.color(cat)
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
                .frame(minHeight: storeFilterRowHeight)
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
                            // 切分类未加载拉该分类
                            // 第 1 页（真分页）。
                            store.selectIndexCategory(cat)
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
    /// 对齐筛选行高，刷新中图标旋转。背景
    /// 认筛选卡同档玻璃合成面（GlassComposite
    /// Face 内容档圆面，2026-12-28 用户裁定：
    /// 实色 cardBg 纯白不透底、筛选卡玻璃
    /// 透底偏灰蓝，并排读作提亮），图标
    /// textMain 双色可读。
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
                .frame(width: storeFilterRowHeight,
                       height: storeFilterRowHeight)
                .background {
                    // 刷新圆面认内容档合成面
                    // （与筛选卡 glassCard 同源）。
                    GlassCompositeFace(shape: Circle())
                }
                .overlay {
                    Circle().strokeBorder(
                        T.glassBorder, lineWidth: 0.5)
                }
        }
        .disabled(store.indexLoading)
        .accessibilityLabel(Lang.t(
            "bridge.plugin_index_refresh"))
    }

}

extension BridgePluginPackage {
    /// 运行模式审计判据（2026-12-28 用户裁定
    /// 全面审计 41 件）：声明工具无写层、无
    /// 联网/分享/界面操控声明、脚本无确认/
    /// 分享/联网/AI 外发调用、无命令/触发/
    /// AI 声明者为只读盘点类——安装即生效
    /// （安装/启用/配置保存自动运行出结果），
    /// 详情不设运行钮；其余（建篇/删除/插入/
    /// 发布准备/联网写入）副作用须用户择时，
    /// 保留详情运行钮。判据认声明+正文外发
    /// 面，不认插件 id 名单，新插件同判。
    var needsManualRun: Bool {
        // 天气宿主常驻面（2027-01-02 用户裁定）：
        // 安装即生效、改位置/API 保存即刷新预览
        // 与首页卡，不设手动运行钮；其写日记/
        // 联网副作用由保存与启用自动运行承接。
        if manifest.id
            == BridgePluginConfigStore
                .weatherPluginId { return false }
        let writeTools: Set<String> = [
            "notes_create", "notes_soft_delete",
            "notes_restore_deleted",
            "notes_delete_permanent", "notes_batch",
            "editor_insert_block",
            "editor_update_block",
            "editor_set_block_type",
            "editor_delete_block",
            "editor_move_block", "editor_open",
            "editor_focus_block", "editor_save_now",
            "settings_set_language",
            "settings_set_toggle",
            "settings_clear_weather_key",
            "backup_restore_snapshot",
            "ops_refresh", "ops_command_issue",
            "ops_command_revoke",
            "rescue_try_normal_start",
            "rescue_arm_safe_mode",
            "rescue_clear_caches",
            "rescue_open_readonly",
        ]
        if !writeTools.isDisjoint(
            with: manifest.tools) { return true }
        if !manifest.network.isEmpty
            || !manifest.net.isEmpty
            || !manifest.share.isEmpty
            || !manifest.uiDrive.isEmpty
            || manifest.attachments { return true }
        if !manifest.phase3.commands.isEmpty
            || !manifest.phase3.triggers.isEmpty
            || manifest.phase3.ai != nil {
            return true
        }
        return [".confirm(", ".share(", ".net(",
                ".ai(", ".uiDrive("]
            .contains { body.contains($0) }
    }
}

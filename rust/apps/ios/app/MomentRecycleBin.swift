// ── 回收页（feat_recycle_bin / 多选改判
// feat_recycle_multiselect）──────────────
// 设置页数据区入口的二级页：回收集（Library
// .pendingDeletions，软删打标落盘的持久集）的
// 唯一呈现面。两态模型（用户 2026-11-30 裁
// 定）：备忘只有在库 / 在回收页两态，本页「删
// 除」才定删（走 Library.commitPendingDeletion
// 全定删唯一漏斗，附件回收在漏斗内由孤儿回收
// 线收口）、「恢复」走 Library
// .restorePendingDeletion 核心单点（与首页撤
// 销 toast、桥 notes_restore_deleted 同体）。
// 行集由待删集单点派生，不另起双源。
//
// 交互改判（用户 2026-11-30 多选规格）：行内
// 恢复/彻底删除钮与「清空回收页」整面退役——
// 页头右上编辑钮（与返回钮镜像）进多选模式：
// 左槽换全选/取消全选钮、右槽换确认钮（点确
// 认退出并清勾选），行点按勾选/取消；底部悬
// 浮胶囊钮（左恢复 / 右彻底删除，与页头悬浮
// 钮同层同法、不占列表布局流，宽高随文本 +
// 内距成形）作用于勾选集，未勾选置灰。批量
// 恢复逐条走恢复核心、批量定删逐条走定删漏
// 斗（定删保留 C6 形态二次确认、文案带已选
// 篇数）；动作完成退出多选。页头三态由
// headerState 单点派生（模式 + 全选态），页
// 头两槽与全选钮文案只读此派生、不散写条件。
// 回收集为空时保持空态、编辑钮不显示。
//
// P-11 追加（impl_recycle_autopurge，用户
// 2026-12-03 令）：列表上方恒设管理卡——容量
// 行（篇数 + 独占附件实占，Library
// .recycleFootprint 单点、口径在待删核心）与
// 自动清理开关（@AppStorage recycleAutopurge、
// 默认开；超 30 天启动清理的执行面在 Library
// .runRecycleAutopurge、经定删漏斗）。开关变
// 更记 RECYCLE autopurge_toggle 行。
//
// 改版（用户 2026-12-26 22:32/22:33/22:36/22:37
// 裁定，整替管理卡入双列网格形态）：首页式网格 +
// 按删除时间分组（今天/本周/更早），管理改全宽胶
// 囊瘦条置顶（计数·占用/描述/自动清理开关同条，
// 计数认日志 Fmt.count 单源、窄宽折行不挤不截），
// 卡面整认首页 HomeMemoCard 单源（标题/摘要封顶/
// 图片定高/内距圆角），仅 meta 前缀换删除时间、
// 多选勾选加恢复语义；列数认首页公式同源谓词
// （SubpageTier.recycleColumns），空态同形态（瘦
// 条 + 全宽空态卡）。恢复/删除/自动清理逻辑零改。
//
// 形态语言沿设置族：ChromeView 页头（左右
// 槽单点）+ settingsContentFrame 内容框 +
// glassCard 行卡；定删二次确认沿备份确认底
// 表 C6 定案形态（透明遮罩点按取消、标题居
// 中、按钮纵列、进场仅淡入无位移），破坏性
// 主钮走 danger 实色。Diag 打点：RECYCLE
// enter / select_begin / select_end /
// select_all / select_none / restore_batch /
// purge_batch（定删本体另有漏斗内的「备忘已
// 删除（定删）」结果行，链路可稽）。

import SwiftUI

struct RecycleBinView: View {
    @ObservedObject var library: Library
    @EnvironmentObject private var langStore: LangStore
    @Environment(\.dismiss) private var dismiss
    // 字体代次观察 + hub 派生喂点（设置族同宿面，
    // 与 BackupView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 顶栏令牌观察：折展/旋转即时重排页头钮径。
    @ObservedObject private var duo = DuoChrome.shared
    private var f18: CGFloat {
        FontFactory.scaledSize(18, style: .body)
    }
    private var f17: CGFloat {
        FontFactory.scaledSize(17, style: .body)
    }
    private var f20: CGFloat {
        FontFactory.scaledSize(20, style: .body)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }

    /// 页态承载：多选模式 + 勾选集 + 批量定删
    /// 确认面开关，三件同宿一处、页头/行/动作
    /// 钮/确认面共读。承载走工具链定案口径
    /// （@State 宏插件缺失、状态一律
    /// ObservableObject + @StateObject，与
    /// PillState/BackupUI 同式；旧 ConfirmState
    /// 的单篇/清空两确认态随行内钮与清空面退
    /// 役、多选批删确认收编至此）。
    final class RecycleUIState: ObservableObject {
        @Published var selecting = false
        @Published var selection: Set<String> = []
        @Published var confirmPurgeBatch = false
        /// 定删含锁定验证中（过渡优化批三）：
        /// 确认面保留态验证，取消/失败回确认
        /// 面+勾选保留可重试（Web purge_auth
        /// 取消回确认面同定档）。
        @Published var purgeLockVerifying = false
        @Published var toast: SettingsToast?
        /// 容量快照（P-11）：进页与行集变化时经
        /// Library.recycleFootprint 刷新——FFI 体
        /// 积扫描不进 body 重演路径（与 DiagView
        /// 快照模型同口径）。
        @Published var footprintBytes: Int64 = 0
    }
    @StateObject private var ui = RecycleUIState()
    /// 自动清理开关（默认开，与执行面
    /// Library.recycleAutopurgeEnabled 同键同
    /// 默认值；键名单点在待删核心）。
    @AppStorage("recycleAutopurge")
    private var autopurge = true

    /// 行集单点派生：待删集按删除时刻降序（最近
    /// 删的在前），同值 id 升序定序——与核心登记
    /// 序同定序口径，呈现不随字典迭代序漂移。
    private var entries: [(item: MemoItem, atMs: Int64)] {
        library.pendingDeletions.values.sorted { a, b in
            a.atMs != b.atMs
                ? a.atMs > b.atMs
                : a.item.id < b.item.id
        }
    }

    /// 删除时间分组单点派生（今天/本周/更早）：
    /// 本地日差 0/未来 = 今天、1–7 = 本周、≥8 =
    /// 更早（core recycle_group 同阈值、静态锁对
    /// 账）；组内保 entries 呈现序，空组不呈现。
    private var groups: [(key: String, title: String,
                          items: [(item: MemoItem,
                                   atMs: Int64)])] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        func bucket(_ atMs: Int64) -> String {
            let d = Date(timeIntervalSince1970:
                         Double(atMs) / 1000)
            let diff = cal.dateComponents(
                [.day], from: cal.startOfDay(for: d),
                to: today).day ?? 999
            if diff <= 0 { return "today" }
            if diff <= 7 { return "week" }
            return "earlier"
        }
        let titles = [
            "today": Lang.t("group.today"),
            "week": Lang.t("recycle.group_week"),
            "earlier": Lang.t("recycle.group_earlier"),
        ]
        return ["today", "week", "earlier"].compactMap {
            key in
            let items = entries.filter {
                bucket($0.atMs) == key
            }
            return items.isEmpty ? nil
                : (key: key, title: titles[key] ?? key,
                   items: items)
        }
    }

    /// 页头三态单点派生：普通（返回 + 编辑）/
    /// 多选未全选（全选 + 确认）/ 多选已全选
    /// （取消全选 + 确认）。页头两槽、全选钮文
    /// 案、底部动作钮呈现只读此派生，不散写条
    /// 件。回收集为空时恒普通态（无可编辑对
    /// 象，编辑钮由 headerTrailing 同守隐藏）。
    private enum HeaderState {
        case normal
        case selecting(allSelected: Bool)
    }
    private var headerState: HeaderState {
        guard ui.selecting, !entries.isEmpty
        else { return .normal }
        return .selecting(allSelected:
            ui.selection.count == entries.count)
    }

    /// 勾选集与行集对账：行集变化（批量动作/
    /// 外部变更）后摘除已不在集的 id，防陈旧
    /// 勾选指向已消失的篇。
    private func pruneSelection() {
        let live = Set(entries.map { $0.item.id })
        if !ui.selection.isSubset(of: live) {
            ui.selection.formIntersection(live)
        }
    }

    /// 退出多选单点：确认钮与批量动作完成共用
    /// ——勾选清空 + 模式退出 + Diag 出行。
    private func exitSelecting() {
        ui.selection.removeAll()
        ui.selecting = false
        DiagLog.shared.log(.trace, "RECYCLE select_end")
    }

    /// 勾选集按行集呈现序定序：批量动作的执行
    /// 序与列表自上而下一致，不随 Set 迭代序
    /// 漂移。
    private var selectedInOrder: [MemoItem] {
        entries.filter {
            ui.selection.contains($0.item.id)
        }.map { $0.item }
    }

    /// 勾选集锁定计数（锁定批一）：定删确认文
    /// 案带 N 与先验证判据同源。
    private var selectedLockedCount: Int {
        selectedInOrder.filter { $0.locked }.count
    }

    /// 自动清理将跳过的到期锁定计数（锁定批
    /// 一）：超 30 天且锁定者不自动定删，瘦条
    /// 计数提示、手动定删先验证。阈值认待删核
    /// 心登记值，与执行面计划同阈。
    private var dueLockedCount: Int {
        let now = Library.epochMs()
        return entries.filter {
            $0.item.locked
                && now - $0.atMs
                    > PendingDeletionCore
                        .autopurgeThresholdMs
        }.count
    }

    /// 页头左槽：多选模式换全选/取消全选文字
    /// 胶囊钮（宽随文本 + 左右内距、纵内距成
    /// 形，与右槽圆钮同处页头行内对齐）；普通
    /// 模式 nil（ChromeView 返回钮本形）。
    private var headerLeading: AnyView? {
        guard case .selecting(let all) = headerState
        else { return nil }
        return AnyView(
            Button {
                if all {
                    ui.selection.removeAll()
                    DiagLog.shared.log(.trace,
                        "RECYCLE select_none")
                } else {
                    ui.selection = Set(
                        entries.map { $0.item.id })
                    DiagLog.shared.log(.trace,
                        "RECYCLE select_all n="
                        + "\(entries.count)")
                }
            } label: {
                Text(Lang.t(all
                    ? "recycle.deselect_all"
                    : "recycle.select_all"))
                    .font(FontFactory.font(size: f14,
                                  weight: .bold))
                    .foregroundStyle(T.textMain)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .glassControl(radius: Radius.pill)
            }
            .buttonStyle(.plain))
    }

    /// 页头右槽：普通模式编辑钮（铅笔）、多选
    /// 模式确认钮（勾），与返回钮同形同距（同
    /// HStack 镜像位）；回收集为空不显示。
    private var headerTrailing: AnyView? {
        guard !entries.isEmpty else { return nil }
        switch headerState {
        case .normal:
            return AnyView(
                Button {
                    ui.selecting = true
                    DiagLog.shared.log(.trace,
                        "RECYCLE select_begin n="
                        + "\(entries.count)")
                } label: {
                    headerIcon(Icons.pencil)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    Lang.t("recycle.edit")))
        case .selecting:
            return AnyView(
                Button {
                    exitSelecting()
                } label: {
                    headerIcon(Icons.checkmark)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    Lang.t("recycle.confirm")))
        }
    }

    /// 页头图标圆钮本体：与 ChromeView 返回钮
    /// 逐值同形（f17 bold 图标 + 46 槽 +
    /// glassControl pill），编辑/确认两钮共用。
    private func headerIcon(_ name: String) -> some View {
        Image(systemName: name)
            .iconToken(.chrome, color: T.textMain)
            .glassControl(radius: Radius.pill)
    }

    /// 底栏呈现谓词单点（线 BS）：多选态且确
    /// 认弹窗未呈现。弹窗开→底栏隐藏，弹窗
    /// 关→恢复；body 呈现与 UITest 面共读此派
    /// 生，不散写条件。
    private var actionsVisible: Bool {
        if case .selecting = headerState {
            return !ui.confirmPurgeBatch
        }
        return false
    }

    /// 底部悬浮动作钮（仅多选模式）：与页头悬
    /// 浮钮同层同法——ZStack 底缘浮置、不占列
    /// 表布局流；横距 16 / 底距 7 与页头
    /// HStack 横距/顶距镜像。恢复左、定删右，
    /// 作用于勾选集；未勾选时置灰不可点。
    private var floatingActions: some View {
        HStack {
            actionCapsule(
                title: Lang.t("recycle.restore"),
                tint: T.accentFg,
                enabled: !ui.selection.isEmpty) {
                    let targets = selectedInOrder
                    DiagLog.shared.log(.info,
                        "RECYCLE restore_batch n="
                        + "\(targets.count)")
                    for item in targets {
                        library.restorePendingDeletion(id: item.id)
                    }
                    ui.toast = SettingsToast(
                        text: Lang.tf(
                            "recycle.restored_toast",
                            ["n": "\(targets.count)"]),
                        isError: false)
                    exitSelecting()
                }
            Spacer()
            actionCapsule(
                title: Lang.t("recycle.purge"),
                tint: T.dangerFg,
                enabled: !ui.selection.isEmpty) {
                    ui.confirmPurgeBatch = true
                }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 7)
    }

    /// 悬浮胶囊钮单点：宽随标签文本 + 左右内
    /// 距、高随文本 + 上下内距成形（横 18 / 纵
    /// 12、f14 bold、glassControl pill，与诊
    /// 断页归档胶囊同口径），不写死宽高；恢复
    /// /定删两钮共用。置灰 = disabled + 文案
    /// 转次级令牌色。
    private func actionCapsule(
        title: String, tint: Color, enabled: Bool,
        action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(FontFactory.font(size: f14, weight: .bold))
                .foregroundStyle(
                    enabled ? tint : T.textSecondary)
                .padding(.horizontal, 18)
                .frame(minHeight: 44)
                .glassControl(radius: Radius.pill)
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ChromeView(title: Lang.t("recycle.title"),
                       onBack: { dismiss() },
                       leadingOverride: headerLeading,
                       trailing: headerTrailing,
                       column: .recycle) {
                ScrollView {
                    VStack(alignment: .leading,
                           spacing: 14) {
                        // 段序认 settingsRows
                        // recycleMain 段（骨架分期四）。
                        ForEach(SettingsSkeleton
                            .section("recycleMain")?
                            .visibleRows ?? []) { row in
                            if row.kind == .autopurge {
                                slimBar
                            } else if row.kind == .list {
                        if entries.isEmpty {
                            emptyCard
                        } else {
                            ForEach(groups, id: \.key) {
                                group in
                                VStack(alignment: .leading,
                                       spacing: 14) {
                                    Text(group.title)
                                        .font(FontFactory.font(
                                            size: f13,
                                            weight: .bold))
                                        .foregroundStyle(
                                            T.glassLabel)
                                        .tracking(0.3)
                                        .textCase(.uppercase)
                                        .frame(
                                            maxWidth: .infinity,
                                            alignment: .leading)
                                        .padding(.top, 8)
                                        .padding(.leading, 2)
                                        .padding(.bottom, -6)
                                    if SubpageLayout.tier
                                        .recycleColumns > 1 {
                                        LazyVGrid(
                                            columns: recycleGridColumns,
                                            alignment: .leading,
                                            spacing: 14) {
                                            ForEach(group.items,
                                                    id: \.item.id) {
                                                entry in
                                                recycleCard(
                                                    entry.item,
                                                    atMs: entry.atMs,
                                                    square: true)
                                            }
                                        }
                                    } else {
                                        VStack(spacing: 14) {
                                            ForEach(group.items,
                                                    id: \.item.id) {
                                                entry in
                                                recycleCard(
                                                    entry.item,
                                                    atMs: entry.atMs,
                                                    square: false)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                            } else {
                                let _ = SettingsSkeleton
                                    .noteUnknownRow(
                                        row.key,
                                        page: "recycle")
                                EmptyView()
                            }
                        }
                    }
                    .settingsContentFrame(.recycle)
                    // 多选时内容底补悬浮动作钮的让
                    // 位：钮浮于内容之上、不占布局
                    // 流，末行滚至底时不被钮体遮
                    // 挡（仅多选态加、普通态逐值
                    // 不变）。
                    .padding(.bottom,
                             ui.selecting ? 64 : 0)
                }
            }
            // 确认弹窗呈现期间底栏自动隐藏（线 BS，
            // 真机照片：弹窗下方恢复/彻底删除两钮
            // 仍露出）：底栏与确认面同谓词互斥——
            // confirming 时底栏退场（不可见不可
            // 点），弹窗关闭（取消/完成）后随
            // selecting 态恢复。呈现谓词单点
            // actionsVisible，UITest 面同读。
            if actionsVisible {
                floatingActions
                    .transition(.opacity)
                    .animation(.spring(response: 0.25,
                                       dampingFraction: 0.86),
                               value: actionsVisible)
            }
            if ui.confirmPurgeBatch {
                confirmSheet
                    .transition(.opacity)
                    .animation(.spring(response: 0.25,
                                       dampingFraction: 0.86),
                               value: ui.confirmPurgeBatch)
            }
        }
        .settingsToast(Binding(
            get: { ui.confirmPurgeBatch
                ? nil : ui.toast },
            set: { ui.toast = $0 }))
        // 自检驱动注册（feat_diag_coverage_
        // census）：回收页判读面——此前本页只有
        // RECYCLE 记行、无面可读，页态（集量/
        // 多选/勾选/确认面）桥侧不可判读，本面
        // 补齐（形态沿 settings.backup 先例：只
        // 读状态、不代行动作）。
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.recycle",
                kind: "page",
                instance: "-",
                state: [
                    "count": {
                        "\(entries.count)"
                    },
                    "selecting": {
                        ui.selecting
                            ? "true" : "false"
                    },
                    "selected": {
                        "\(ui.selection.count)"
                    },
                    "confirming": {
                        ui.confirmPurgeBatch
                            ? "true" : "false"
                    },
                    "actions": {
                        actionsVisible
                            ? "visible" : "hidden"
                    },
                    "bytes": {
                        "\(ui.footprintBytes)"
                    },
                    "autopurge": {
                        autopurge ? "on" : "off"
                    },
                ])
        })
        .onAppear {
            DiagLog.shared.log(.trace,
                "RECYCLE enter n="
                + "\(library.pendingDeletions.count)")
            DiagLog.shared.log(.info,
                "RECYCLE layout cols="
                + "\(SubpageLayout.tier.recycleColumns)"
                + " groups="
                + groups.map { $0.key }
                    .joined(separator: ",")
                + " src=recycle")
            refreshFootprint()
            #if MOMENT_SIM_SCREENSHOTS
            // 线 BS 两态景：select 态底栏在位、
            // confirm 态底栏隐藏，同景图对照。
            if SimScene.current == "recycle-select"
                || SimScene.current
                    == "recycle-confirm" {
                ui.selecting = true
                if let first = entries.first {
                    ui.selection = [first.item.id]
                }
                if SimScene.current
                    == "recycle-confirm" {
                    ui.confirmPurgeBatch = true
                }
            }
            #endif
        }
        .onChange(of: entries.map { $0.item.id }) { _ in
            pruneSelection()
            refreshFootprint()
        }
    }

    /// 容量快照刷新单点：进页与行集变化共用。
    private func refreshFootprint() {
        ui.footprintBytes =
            library.recycleFootprint().bytes
    }

    /// 网格列定义单点：列数认首页公式同源谓词
    /// （recycleColumns），槽距 14 与首页网格同值。
    private var recycleGridColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(),
                                  spacing: 14),
              count: SubpageLayout.tier.recycleColumns)
    }

    /// 空态卡单点：瘦条下全宽（空态非空态同形
    /// 态、不入网格一格），本体逐值不变。
    private var emptyCard: some View {
        SettingsEmptyCard(icon: Icons.trash,
                          text: Lang.t("recycle.empty"))
    }

    /// 管理胶囊瘦条（P-11 改版）：全宽置顶，计数·
    /// 占用 / 描述 / 自动清理开关同条。间距认令牌
    /// 节奏：条内横距 16、纵距 12、元素间距 16、
    /// 折行行距 10（与设置行 16/14 同族、瘦条纵距
    /// 收一档）；开关与文字中心对齐。宽足一行排
    /// 开，窄宽（手机竖屏/长描述语言）自动折为两
    /// 行——首行计数+开关、次行描述全宽换行，任一
    /// 元素不挤不截断（ViewThatFits 认理想宽裁
    /// 定）。计数认日志 Fmt.count 单源（core
    /// count_label），与日志计数同值同形。
    private var slimBar: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 16) {
                capacityText
                descriptionText
                    .fixedSize(horizontal: true,
                               vertical: false)
                Spacer(minLength: 0)
                autopurgeCluster
            }
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center, spacing: 16) {
                    capacityText
                    Spacer(minLength: 0)
                    autopurgeCluster
                }
                descriptionText
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(radius: Radius.panel)
    }

    private var capacityText: some View {
        Text(Lang.tf("recycle.capacity", [
            "n": Fmt.count(entries.count),
            "size": ExportFormat.bytes(
                Int(ui.footprintBytes)),
        ]))
            .font(FontFactory.font(
                size: f14, weight: .bold))
            .foregroundStyle(T.textMain)
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
    }

    private var descriptionText: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(Lang.t("recycle.autopurge_note"))
            // 到期锁定跳过计数提示（锁定批一）：
            // 自动清理不碰锁定篇，计数明示待手动。
            if dueLockedCount > 0 {
                Text(Lang.tf(
                    "lock.autopurge_locked_note",
                    ["n": "\(dueLockedCount)"]))
                    .foregroundStyle(T.warning)
            }
        }
        .font(FontFactory.font(
            size: f13, weight: .regular))
        .lineSpacing(f13 * 0.45)
        .foregroundStyle(T.textSecondary)
    }

    private var autopurgeCluster: some View {
        HStack(alignment: .center, spacing: 10) {
            Text(Lang.t("recycle.autopurge"))
                .font(FontFactory.font(
                    size: f14, weight: .bold))
                .foregroundStyle(T.textMain)
                .lineLimit(1)
                .fixedSize(horizontal: true,
                           vertical: false)
            Toggle("", isOn: Binding(
                get: { autopurge },
                set: { autopurge = $0
                       DiagLog.shared.log(.info,
                           "RECYCLE autopurge_toggle"
                           + " -> "
                           + "\($0 ? "on" : "off")")
                }))
                .labelsHidden()
                .tint(T.switchOn)
                .accessibilityLabel(
                    Lang.t("recycle.autopurge"))
                .accessibilityHint(
                    Lang.t("recycle.autopurge_note"))
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    /// 回收卡：卡面整认首页 HomeMemoCard 单源
    /// （方卡/行卡随形态），meta 前缀换删除时间；
    /// 多选态左上勾选圈（MultiCheckCircle 首页多
    /// 选同件）+ 已选 accent 描边，整卡点按勾选
    /// （恢复语义经底部恢复钮执行、逻辑零改）。
    private func recycleCard(_ item: MemoItem,
                             atMs: Int64,
                             square: Bool) -> some View {
        let checked = ui.selection.contains(item.id)
        let isImage = item.hasImageShape(
            names: library.attachmentNames,
            types: library.attachmentTypes)
        return HomeMemoCard(
            memo: item, library: library,
            metaPrefix: Lang.tf("recycle.deleted_at", [
                "when": Fmt.backupWhen(
                    Double(atMs) / 1000),
            ]),
            square: square, isImage: isImage)
            .overlay(alignment: .topLeading) {
                if ui.selecting {
                    MultiCheckCircle(selected: checked)
                        .padding(6)
                        .glassControl(radius: Radius.pill)
                        .padding(10)
                }
            }
            .overlay {
                if ui.selecting && checked {
                    RoundedRectangle(
                        cornerRadius: square
                            ? Radius.grid : Radius.cardL,
                        style: .continuous)
                        .strokeBorder(T.accentFg,
                                      lineWidth: 2)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(
                ui.selecting ? .isButton : [])
            .accessibilityValue(ui.selecting
                ? Lang.t(checked ? "a11y.selected"
                         : "a11y.not_selected")
                : "")
            .contentShape(Rectangle())
            .onTapGesture {
                guard ui.selecting else { return }
                if checked {
                    ui.selection.remove(item.id)
                } else {
                    ui.selection.insert(item.id)
                }
            }
    }

    /// 二次确认底表（C6 定案形态，沿 BackupView
    /// backupConfirmSheet）：批量定删专用——标
    /// 题/消息走批量键（消息带已选篇数），确认
    /// 后逐条按呈现序走定删漏斗并退出多选。透
    /// 明遮罩点按取消；卡左右 14、底距 safe+14、
    /// max-width 600、radius 28；标题 18 bold
    /// 居中、消息 13 次级居中；按钮纵列 gap 10、
    /// minHeight 44、radius pill，主钮 danger tinted glass 白字（破坏性定案色，
    /// 与备份 accent 主钮分工）、取消钮中性玻璃；
    /// 面走 overlay 浮层玻璃（fix_backup_dialog_glass）。进场 250ms 弹簧
    /// 仅淡入无位移由外层 transition/animation
    /// 承接（同备份面）。
    private var confirmSheet: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                Color.clear
                    .frame(maxWidth: .infinity,
                           maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        ui.confirmPurgeBatch = false
                    }
                    // P-06：遮罩为冗余关闭路、无障碍隐藏。
                    .accessibilityHidden(true)
                VStack(spacing: 0) {
                    Text(Lang.t("recycle.purge_batch_title"))
                        .font(FontFactory.font(size: f18,
                                      weight: .bold))
                        .foregroundStyle(T.textMain)
                    Text(Lang.tf("recycle.purge_batch_msg",
                                 ["n": "\(ui.selection.count)"]))
                        .font(FontFactory.font(
                            size: f13, weight: .regular))
                        .lineSpacing(6)
                        .foregroundStyle(T.glassSubtitle)
                        .multilineTextAlignment(.center)
                        .padding(.top, 12)
                    // 定删含锁定带 N 明示（锁定批
                    // 一）：确认先设备验证、不过零
                    // 定删；软删恢复免验证不在此面。
                    if selectedLockedCount > 0 {
                        Text(Lang.tf(
                            "lock.purge_locked_msg",
                            ["n":
                                "\(selectedLockedCount)"]))
                            .font(FontFactory.font(
                                size: f13, weight: .bold))
                            .foregroundStyle(T.warning)
                            .multilineTextAlignment(
                                .center)
                            .padding(.top, 8)
                    }
                    VStack(spacing: 10) {
                        Button {
                            let targets = selectedInOrder
                            // 定删含锁定先验证（锁定
                            // 批一）：验证过才走定删漏
                            // 斗，不过零定删；取消/失
                            // 败确认面+勾选保留可重试
                            // （过渡优化批三，Web 同定
                            // 档）；无锁定直通。
                            guard !ui.purgeLockVerifying
                            else { return }
                            ui.purgeLockVerifying = true
                            Task { @MainActor in
                            let ok = await NoteLockSession
                                .shared
                                .verifyForLockedAction(
                                    memos: targets,
                                    src: "recycle-purge")
                            ui.purgeLockVerifying = false
                            guard ok else {
                                DiagLog.shared.log(.info,
                                    "LOCK purge retained"
                                    + " confirm"
                                    + " src=recycle-purge")
                                return
                            }
                            DiagLog.shared.log(.info,
                                "RECYCLE purge_batch n="
                                + "\(targets.count)"
                                + " locked="
                                + "\(targets.filter { $0.locked }.count)"
                                + " src=recycle")
                            ui.confirmPurgeBatch = false
                            for item in targets {
                                library.commitPendingDeletion(
                                    id: item.id)
                            }
                            ui.toast = SettingsToast(
                                text: Lang.tf(
                                    "recycle.purged_toast",
                                    ["n": "\(targets.count)"]),
                                isError: false)
                            exitSelecting()
                            }
                        } label: {
                            Text(ui.purgeLockVerifying
                                ? Lang.t("lock.verifying")
                                : Lang.t("recycle.purge"))
                                .font(FontFactory.font(
                                    size: f14,
                                    weight: .bold))
                                .foregroundStyle(T.onAccent)
                                .frame(maxWidth: .infinity)
                                .frame(minHeight: 44)
                                .dialogButtonGlass(tint: T.danger)
                                .opacity(ui
                                    .purgeLockVerifying
                                    ? 0.55 : 1)
                        }
                        .buttonStyle(.plain)
                        .disabled(ui.purgeLockVerifying)
                        Button {
                            ui.confirmPurgeBatch = false
                        } label: {
                            Text(Lang.t("action.cancel"))
                                .font(FontFactory.font(
                                    size: f14,
                                    weight: .bold))
                                .foregroundStyle(T.textMain)
                                .frame(maxWidth: .infinity)
                                .frame(minHeight: 44)
                                .dialogButtonGlass()
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 12)
                }
                .padding(.horizontal, 14)
                .padding(.top, 14)
                .padding(.bottom,
                         14 + geo.safeAreaInsets.bottom)
                .frame(maxWidth:
                    SubpageLayout.tier.sheetCap)
                .overlayCard(radius: Radius.panel)
                .padding(.horizontal, 14)
                .padding(.bottom,
                         geo.safeAreaInsets.bottom + 14)
            }
        }
    }
}

// ── 设置族·备份页（上帝文件第二轮拆分，自 MomentSettings.swift 迁出）──
// BackupView 整段。行为等价、只移不改；跨文件引用
// 成员的访问级放宽逐处登记于拆分报告。

import Foundation
import SwiftUI
import UIKit

// ── 备份页（Web 口径：导出先确认、导入先选文件校验
// 后确认、页内 toast、最近操作结构化、新鲜度横幅） ──
struct BackupView: View {
    @ObservedObject var library: Library
    @EnvironmentObject private var langStore: LangStore
    @Environment(\.dismiss) private var dismiss
    @StateObject private var ui = BackupUI()
    @AppStorage("lastExportTs") private var lastExportTs: Double = 0
    @AppStorage("lastEditTs") private var lastEditTs: Double = 0
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    private var f18: CGFloat {
        FontFactory.scaledSize(18, style: .body)
    }
    private var f19: CGFloat {
        FontFactory.scaledSize(19, style: .title3)
    }
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f9: CGFloat {
        FontFactory.scaledSize(9, style: .caption2)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }

    final class BackupUI: ObservableObject {
        #if MOMENT_SIM_SCREENSHOTS
        init() {
            if SimScene.current.hasPrefix("settings-backup-export") {
                confirmExport = true
            }
        }
        #endif
        @Published var confirmExport = false
        /// 备份含锁定验证中（过渡优化批三）：
        /// 确认面保留态验证、钮禁用文案转验证
        /// 中，取消/失败回确认面可重试（Web
        /// export_auth 取消回确认表同定档）。
        @Published var backupLockVerifying = false
        /// 备份重活进行中（audit_perf_data F5）：
        /// 导出/校验/导入在 Library.backupQueue
        /// 后台执行期间置位，入口行禁用防并发重
        /// 入；完成回主线程收口时落回。
        @Published var backupBusy = false
        @Published var showImporter = false
        @Published var confirmImport = false
        /// MD 资产包导入（线 AM）：picker 与确认
        /// 底表独立态，与备份暂存互斥呈现。
        @Published var showMdImporter = false
        @Published var confirmMdImport = false
        @Published var mdPlan: Library.MdImportPlanInfo?
        /// 合并差异预览（P-05）：stage 校验通过后
        /// 由 previewStagedMergeAsync 填入；非 nil
        /// 时确认底表呈合并/替换双钮，nil（预览失
        /// 败回落）呈替换单钮。底表关闭恒清零。
        @Published var mergePreview: Library.MergePreviewInfo?
        @Published var shareURL: URL?
        @Published var toast: SettingsToast?
    }

    private var stale: Bool {
        guard lastExportTs > 0 else { return false }
        let age = Date().timeIntervalSince1970 - lastExportTs
        return age > 7 * 86400 && lastEditTs > lastExportTs
    }

    private var ops: [Library.BackupOp] {
        Library.loadOps()
    }

    // hero 描述（M2 分段拼接）：五段 Text 链在
    // body 内联会触发类型检查超时，逐段落 let
    // 后逐步组合；段内容与颜色口径不变（分隔
    // 点 glassLabel.opacity(0.3)）。段色必须用
    // foregroundColor（返回 Text 本体）；用
    // foregroundStyle 段会变成 some View——
    // 不再是 Text，五段 + 拼接先超时、拆开后
    // 直接类型不成立（0.9.43 构建实证）。
    private var heroDesc: Text {
        let seg1 = Text(Lang.t("backup.last") + " "
                        + Fmt.backupWhen(lastExportTs))
            .foregroundColor(T.glassLabel)
        let sep1 = Text(" · ")
            .foregroundColor(T.glassLabel.opacity(0.3))
        let seg2 = Text("\(library.memos.count) "
                        + Lang.t("backup.memos"))
            .foregroundColor(T.glassLabel)
        let sep2 = Text(" · ")
            .foregroundColor(T.glassLabel.opacity(0.3))
        let seg3 = Text(
            "\(library.referencedAttachmentCount()) "
            + Lang.t("backup.attachments"))
            .foregroundColor(T.glassLabel)
        // 五段一次相加仍超时：两两相加、每步显式
        // 标注 Text 类型，逐段收窄类型检查。
        let left: Text = seg1 + sep1
        let mid: Text = left + seg2
        let right: Text = mid + sep2
        return right + seg3
    }

    /// 状态结论单点（272 批审计定版）：标题
    /// 认结论不认「总览」；告警副行 stale 与
    /// 从未备份统一、常态认常驻风险句。
    private var statusTitle: String {
        if lastExportTs <= 0 {
            return Lang.t("backup.status_never")
        }
        return Lang.t(stale
            ? "backup.status_stale"
            : "backup.status_ok")
    }
    private var alertText: String {
        if lastExportTs <= 0 {
            return Lang.t("backup.alert_never")
        }
        return Lang.t(stale
            ? "backup.stale_banner"
            : "backup.data_risk_note_app")
    }

    /// 主操作组：状态卡（结论标题+描述+弱警
    /// 示副行）→操作卡；双栏左列同序、历史
    /// 右栏。告警位置评估定版入状态卡副行：
    /// 状态→告警→操作→历史层级不散、告警
    /// 不另成卡与操作争夺，页底方案退役。
    private var mainGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
                        VStack(alignment: .leading,
                               spacing: 12) {
                            Text(statusTitle)
                                .font(FontFactory.font(size: f18, weight: .bold))
                                .foregroundStyle(T.textMain)
                            heroDesc
                                .font(FontFactory.font(size: f13, weight: .regular))
                            warningRow(alertText)
                        }
                        .frame(maxWidth: .infinity,
                               alignment: .leading)
                        .padding(18)
                        .glassCard(radius: Radius.panelHero)
                        VStack(spacing: 0) {
                            // busy 行内指示（272 批）：
                            // 重活进行中操作卡首行转圈
                            // +处理中，行禁用口径不变。
                            if ui.backupBusy {
                                HStack(spacing: IconToken
                                    .rowSpacing(scale:
                                        SubpageLayout.tier
                                            .chromeScale)) {
                                    ProgressView()
                                        .frame(width: 28
                                            * SubpageLayout
                                                .tier
                                                .chromeScale)
                                    Text(Lang.t(
                                        "backup.busy"))
                                        .font(FontFactory.font(
                                            size: f13,
                                            weight: .regular))
                                        .foregroundStyle(
                                            T.textSecondary)
                                    Spacer()
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                Rectangle()
                                    .fill(T.borderSoft)
                                    .frame(height: 0.5)
                                    .padding(
                                        .horizontal, 16)
                            }
                            // 三行分色分图标（272 批）：
                            // 导出 ops/导入 diag/MD
                            // create，描述压一句。
                            SetRow(title: Lang.t("backup.export_title"), meta: Lang.t("backup.export_desc"), icon: Icons.squareAndArrowUp, iconColor: T.iconData) {
                                ui.confirmExport = true
                            }
                            Rectangle()
                                .fill(T.borderSoft)
                                .frame(height: 0.5)
                                .padding(.horizontal, 16)
                            SetRow(title: Lang.t("backup.import_title"), meta: Lang.t("backup.import_desc"), icon: Icons.squareAndArrowDown, iconColor: T.iconDiag) {
                                ui.showImporter = true
                            }
                            Rectangle()
                                .fill(T.borderSoft)
                                .frame(height: 0.5)
                                .padding(.horizontal, 16)
                            SetRow(title: Lang.t("backup.md_import_title"), meta: Lang.t("backup.md_import_desc"), icon: Icons.docRichtext, iconColor: T.iconCreate) {
                                ui.showMdImporter = true
                            }
                        }
                        .glassCard(radius: Radius.panel)
                        .padding(.top, 18)
                        // 备份重活进行中禁再入
                        // （audit_perf_data F5）。
                        .disabled(ui.backupBusy)

        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 弱警示副行单点（272 批）：warning
    /// 淡染底 + 警告图标橙点缀 + 次级字左
    /// 对齐，嵌状态卡内不另成卡。
    private func warningRow(
        _ text: String) -> some View {
        HStack(alignment: .top, spacing: IconToken
            .rowSpacing(scale: SubpageLayout.tier
                .chromeScale)) {
            Image(systemName: Icons.warning)
                .iconToken(.row, color: T.warning)
            Text(text)
                .font(FontFactory.font(
                    size: f13, weight: .regular))
                .lineSpacing(6.5)
                .foregroundStyle(T.textSecondary)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            T.warning.opacity(T.capsuleTintOpacity),
            in: RoundedRectangle(
                cornerRadius: Radius.panel))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.panel)
                .stroke(T.warning.opacity(0.35),
                        lineWidth: 0.5))
    }

    /// 历史记录卡（线 CT 抽取）：记录行列本体，
    /// 单列组与双列右栏共用、逐值不变。
    private var historyRecordsCard: some View {
                            VStack(spacing: 0) {
                                ForEach(Array(ops.prefix(6)
                                    .enumerated()), id: \.offset) {
                                    idx, op in
                                    opRow(op)
                                    if idx < min(ops.count, 6) - 1 {
                                        Rectangle()
                                            .fill(T.borderSoft)
                                            .frame(height: 0.5)
                                            .padding(
                                                .horizontal, 16)
                                    }
                                }
                            }
                            .glassCard(radius: Radius.panel)
    }

    /// 历史空态卡（线 CT）：双列右栏历史为空
    /// 时的占位卡，形态同回收页空态卡单点
    /// （f14 玻璃标签色、纵距 28、panel 玻璃
    /// 卡），版式不随历史有无跳变。
    private var historyEmptyCard: some View {
        SettingsEmptyCard(
            icon: Icons.archivebox,
            text: Lang.t("backup.history_empty"))
    }

    /// 操作历史组（单列组装）：节标题恒在
    /// 位，空态入卡与双列右栏同形态（272
    /// 批竖横同口径，裸文退役）。
    private var historyGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
                        SectionHeader(
                            text: Lang.t("backup.history"))
                        if ops.isEmpty {
                            historyEmptyCard
                        } else {
                            historyRecordsCard
                        }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 双列右栏（线 CT 双列常驻）：节标题恒
    /// 在位，历史为空呈空态卡、非空呈记录
    /// 卡，右栏不随历史有无塌陷。
    private var historyColumn: some View {
        VStack(alignment: .leading, spacing: 0) {
                            // 栏顶收敛（272 批）：右栏
                            // 组头 topPad 谓词式收至 4
                            // 与左栏 hero 齐平（原默认
                            // 24 下沉，照诊断页先例）。
                            SectionHeader(
                                text: Lang.t("backup.history"),
                                topPad: SubpageLayout.tier
                                    .backupTwoColumn
                                    ? 4 : 24)
                            if ops.isEmpty {
                                historyEmptyCard
                            } else {
                                historyRecordsCard
                            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ChromeView(title: Lang.t("settings.backup"),
                       onBack: { dismiss() },
                       column: .wide) {
                ScrollView {
                    // 双栏（线 AI，用户 2026-12-19
                    // 实报遗漏）：左主操作、右操作
                    // 历史。线 CT 双列常驻（用户
                    // 2026-12-21 裁定历史为空也双
                    // 列）：谓词只认 backupTwoColumn
                    // 单源，历史为空右栏空态卡在
                    // 位、版式不跳变；窄屏单列逐
                    // 值不变（空历史不立节）。
                    SubpageColumnSwitch(
                        twoColumn: SubpageLayout.tier
                            .backupTwoColumn) {
                        SubpageTwoColumn(
                            gutter: SubpageTier
                                .groupGutter) {
                            mainGroup
                        } right: {
                            historyColumn
                        }
                    } single: {
                        VStack(alignment: .leading,
                               spacing: 0) {
                            mainGroup
                            historyGroup
                        }
                    }
                    .settingsContentFrame(.wide)
                }
            }
            if ui.confirmExport || ui.confirmImport
                || ui.confirmMdImport {
                backupConfirmSheet
                    .transition(.opacity)
                    .animation(.spring(response: 0.25,
                                       dampingFraction: 0.86),
                               value: ui.confirmExport
                                   || ui.confirmImport
                                   || ui.confirmMdImport)
            }
        }
        .settingsToast(Binding(
            get: {
                (ui.confirmExport || ui.confirmImport
                 || ui.confirmMdImport)
                    ? nil : ui.toast
            },
            set: { ui.toast = $0 }))
        .sheet(isPresented: Binding(
            get: { ui.showImporter },
            set: { ui.showImporter = $0 })) {
            DocumentPicker(types: [.zip], multi: false) {
                urls in
                ui.showImporter = false
                guard let url = urls.first else { return }
                library.pickedImportName =
                    url.lastPathComponent
                ui.backupBusy = true
                library.stageImportAsync(from: url) { ok in
                    if ok {
                        library.previewStagedMergeAsync { info in
                            ui.backupBusy = false
                            ui.mergePreview = info
                            ui.confirmImport = true
                        }
                    } else {
                        ui.backupBusy = false
                        library.recordOp(kind: "import", ok: false,
                                         detail: "")
                        showToast(
                            Lang.t("status.import_invalid"),
                            isError: true)
                    }
                }
            }
            .ignoresSafeArea()
        }
        .sheet(isPresented: Binding(
            get: { ui.showMdImporter },
            set: { ui.showMdImporter = $0 })) {
            DocumentPicker(
                types: [.zip, .folder, .item],
                multi: true) { urls in
                ui.showMdImporter = false
                guard !urls.isEmpty else { return }
                library.pickedImportName =
                    urls.first?.lastPathComponent
                ui.backupBusy = true
                library.stageMdImportAsync(from: urls) { info in
                    ui.backupBusy = false
                    if let info {
                        ui.mdPlan = info
                        ui.confirmMdImport = true
                    } else {
                        showToast(
                            Lang.t("status.md_import_invalid"),
                            isError: true)
                    }
                }
            }
            .ignoresSafeArea()
        }
        .sheet(isPresented: Binding(
            get: { ui.shareURL != nil },
            set: { if !$0 { ui.shareURL = nil } })) {
            if let url = ui.shareURL {
                ShareSheet(url: url, onComplete: {
                    completed, error in
                    // toast 锚点后移到分享完成（BK-3）：
                    // 「文件已分享」只在分享真实完成时
                    // 弹；取消不弹、失败记 Diag 一行。
                    if completed {
                        showToast(
                            Lang.t("status.shared"),
                            isError: false)
                    } else if let error {
                        DiagLog.shared.log(.warn,
                            "BACKUP 分享未完成: \(error)")
                    }
                })
            }
        }
        .onAppear {
            // 页进入行（G5，Web BACKUP backup enter）。
            DiagLog.shared.log(.trace, "BACKUP backup enter")
        }
        // 自检驱动注册（U5）：备份页状态腿——导
        // 出行在位与最近导出时刻读；导出触发本
        // 体走确认底表 + 分享面（系统面归人
        // 工），本面不代行导出。
        .background(UITestAnchor(
            providesFrame: false) {
            UITestSurfaceEntry(
                id: "settings.backup",
                kind: "page",
                instance: "-",
                state: [
                    "lastExportTs": {
                        "\(Int(lastExportTs))"
                    },
                    "memoCount": {
                        "\(library.memos.count)"
                    },
                ])
        })
    }

    /// 备份确认底表（C6 定案形态）：透明遮罩点按取
    /// 消；卡左右 14、底距 safe+14、max-width 600、
    /// radius 28；标题 18/700 居中、消息 13/1.45 次
    /// 级居中；按钮纵列 gap 10、高 44、radius 999，
    /// 主钮 accent tinted glass 白字、取消钮中性玻璃（fix_backup_dialog_glass）；面走 overlay 浮层玻璃。进场
    /// 250ms 弹簧仅淡入无位移（定案）。
    /// padding 静态账（Web panels.css:213-224，J1 结
    /// 转项以源码定案）：scrim padding 0 14px、
    /// padding-bottom safe+14（原生外层横 14/底
    /// safe+14 已对齐）；.backup-modal padding
    /// 14px 14px calc(14px + safe)——卡内底距含
    /// safe，与外层 scrim 底距叠加（Web 同账）。
    private var backupConfirmSheet: some View {
        let isExport = ui.confirmExport
        // 整库备份含锁定计数（锁定批一）：备份
        // 不含回收站，计数认在库锁定篇；确认面
        // 明示未加密、确认先设备验证。
        let lockedBackupCount = library.memos
            .filter { $0.locked }.count
        let isMd = ui.confirmMdImport
        let mp = ui.mergePreview
        let mdp = ui.mdPlan
        return GeometryReader { geo in
            ZStack(alignment: .bottom) {
                Color.clear
                    .frame(maxWidth: .infinity,
                           maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        // 导入确认取消收口暂存（C-2）；
                        // 有待决合并计划时连计划一并
                        // 弃（P-05 回滚口径：取消零变更）。
                        if ui.confirmImport {
                            if mp != nil {
                                library.cancelStagedMerge()
                            } else {
                                library.discardStagedImport()
                            }
                        }
                        if ui.confirmMdImport {
                            library.discardMdImport()
                        }
                        ui.confirmExport = false
                        ui.confirmImport = false
                        ui.confirmMdImport = false
                        ui.mergePreview = nil
                        ui.mdPlan = nil
                    }
                    // P-06：遮罩为冗余关闭路、无障碍隐藏。
                    .accessibilityHidden(true)
                VStack(spacing: 0) {
                    Text(isExport
                        ? Lang.t("backup.export_title")
                        : (isMd
                            ? Lang.t("backup.md_import_title")
                            : Lang.t("backup.import_title")))
                        .font(FontFactory.font(size: f18,
                                      weight: .bold))
                        .foregroundStyle(T.textMain)
                    Text(isExport
                        ? Lang.t("backup.export_msg")
                        : (isMd
                            ? Lang.tf("backup.md_import_msg",
                                      ["n": "\(mdp?.notes ?? 0)",
                                       "m": "\(mdp?.images ?? 0)",
                                       "k": "\(mdp?.missing ?? 0)"])
                            : (mp != nil
                            ? Lang.tf("backup.merge_summary",
                                      ["a": "\(mp!.newMemos.count)",
                                       "s": "\(mp!.identicalCount)",
                                       "c": "\(mp!.conflicts.count)"])
                            : Lang.t("backup.import_msg"))))
                        .font(FontFactory.font(size: f13, weight: .regular))
                        .lineSpacing(6)
                        .foregroundStyle(T.glassSubtitle)
                        .multilineTextAlignment(.center)
                        // 标题→消息 12、消息→按钮 12
                        // （M3，Web panels.css:213,214）。
                        .padding(.top, 12)
                    if isExport, lockedBackupCount > 0 {
                        Text(Lang.tf(
                            "lock.backup_locked_msg",
                            ["n": "\(lockedBackupCount)"]))
                            .font(FontFactory.font(
                                size: f13, weight: .bold))
                            .foregroundStyle(T.warning)
                            .multilineTextAlignment(
                                .center)
                            .padding(.top, 8)
                    }
                    // 冲突逐篇清单（P-05 差异预览）：
                    // 只列标题（无标题以 id 兜底），
                    // 超 6 篇折余数行，防底表无限长。
                    if !isExport, let mp, !mp.conflicts.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(Lang.t(
                                "backup.merge_conflicts_title"))
                                .font(FontFactory.font(
                                    size: f12, weight: .bold))
                                .foregroundStyle(T.textMain)
                            ForEach(
                                Array(mp.conflicts.prefix(6)),
                                id: \.id) { c in
                                Text("· " + (c.title ?? Lang.t("list.untitled")))
                                    .font(FontFactory.font(
                                        size: f12,
                                        weight: .regular))
                                    .foregroundStyle(
                                        T.glassSubtitle)
                                    .lineLimit(1)
                            }
                            if mp.conflicts.count > 6 {
                                Text("· +\(mp.conflicts.count - 6)")
                                    .font(FontFactory.font(
                                        size: f12,
                                        weight: .regular))
                                    .foregroundStyle(
                                        T.glassSubtitle)
                            }
                        }
                        .frame(maxWidth: .infinity,
                               alignment: .leading)
                        .padding(.top, 10)
                    }
                    if !isExport, !isMd, mp != nil {
                        Text(Lang.t(
                            "backup.replace_consequence"))
                            .font(FontFactory.font(
                                size: f12,
                                weight: .regular))
                            .foregroundStyle(T.dangerFg)
                            .multilineTextAlignment(
                                .center)
                            .padding(.top, 10)
                    }
                    VStack(spacing: 10) {
                        Button {
                            // 备份含锁定保留态（过渡优
                            // 化批三，Web 同定档）：确认
                            // 面不先关、验证中钮禁用；
                            // 取消静默/失败红条后确认
                            // 面仍在可重试，验证过才关
                            // 面组包。无锁定走下方原路。
                            if isExport,
                               lockedBackupCount > 0 {
                                guard !ui
                                    .backupLockVerifying
                                else { return }
                                ui.backupLockVerifying =
                                    true
                                Task { @MainActor in
                                    let ok =
                                        await NoteLockSession
                                        .shared
                                        .verifyForLockedAction(
                                            memos:
                                                library.memos,
                                            src:
                                                "backup-export")
                                    ui.backupLockVerifying =
                                        false
                                    guard ok else {
                                        DiagLog.shared.log(
                                            .info,
                                            "LOCK backup retained"
                                            + " confirm"
                                            + " src=backup-export")
                                        return
                                    }
                                    ui.confirmExport =
                                        false
                                    runBackupExport()
                                }
                                return
                            }
                            ui.confirmExport = false
                            ui.confirmImport = false
                            ui.confirmMdImport = false
                            ui.mergePreview = nil
                            ui.mdPlan = nil
                            // 整包重活走后台（audit_
                            // perf_data F5）：收口分支
                            // 不变、回主线程执行，busy
                            // 期间入口行禁用防重入。
                            if isMd {
                                runMdImport()
                            } else if isExport {
                                runBackupExport()
                            } else if mp != nil {
                                runMergeImport()
                            } else {
                                runReplaceImport()
                            }
                        } label: {
                            Text(ui.backupLockVerifying
                                ? Lang.t("lock.verifying")
                                : isExport
                                ? Lang.t("backup.confirm_export")
                                : (isMd
                                    ? Lang.t("backup.md_import_confirm")
                                    : (mp != nil
                                    ? Lang.t("backup.import_merge")
                                    : Lang.t("backup.confirm_import"))))
                                // 按钮字（M3）：Web
                                // .backup-btn 14/650 →
                                // 14/600 定案口径。
                                .font(FontFactory.font(
                                    size: f14,
                                    weight: .bold))
                                .foregroundStyle(T.onAccent)
                                .frame(maxWidth: .infinity)
                                // 定高改最小高（布局韧性批）：
                                // f14 行高在大字号档超 44、字
                                // 形溢出钮面——底表为流式布局，
                                // 钮随行高生长、默认档恒 44。
                                .frame(minHeight: 44)
                                .dialogButtonGlass(tint: T.accent)
                                .opacity(ui
                                    .backupLockVerifying
                                    ? 0.55 : 1)
                        }
                        .buttonStyle(.plain)
                        .disabled(ui.backupLockVerifying)
                        // 合并态副钮（P-05）：两模式在
                        // 确认面并列——主钮合并、副钮
                        // 替换（整库覆盖，走现行替换链）。
                        if !isExport, mp != nil {
                            Button {
                                ui.confirmExport = false
                                ui.confirmImport = false
                                ui.mergePreview = nil
                                runReplaceImport()
                            } label: {
                                Text(Lang.t(
                                    "backup.import_replace"))
                                    .font(FontFactory.font(
                                        size: f14,
                                        weight: .bold))
                                    .foregroundStyle(T.dangerFg)
                                    .frame(maxWidth: .infinity)
                                    .frame(minHeight: 44)
                                    .dialogButtonGlass(
                                        tint: T.danger)
                            }
                            .buttonStyle(.plain)
                        }
                        Button {
                            // 导入确认取消收口暂存（C-2）；
                            // 有待决合并计划时连计划一并
                            // 弃（取消零变更，P-05）。
                            if ui.confirmImport {
                                if mp != nil {
                                    library.cancelStagedMerge()
                                } else {
                                    library.discardStagedImport()
                                }
                            }
                            if ui.confirmMdImport {
                                library.discardMdImport()
                            }
                            ui.confirmExport = false
                            ui.confirmImport = false
                            ui.confirmMdImport = false
                            ui.mergePreview = nil
                            ui.mdPlan = nil
                        } label: {
                            Text(Lang.t("action.cancel"))
                                .font(FontFactory.font(
                                    size: f14,
                                    weight: .bold))
                                .foregroundStyle(T.textMain)
                                .frame(maxWidth: .infinity)
                                // 定高改最小高（布局韧性批）：
                                // 同确认钮口径，默认档恒 44。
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

    /// 备份组包单点（过渡优化批三抽出）：无锁
    /// 定直通与含锁定验证通过后同经本点，确认
    /// 面关闭归调用方（验证取消保留态不进
    /// 本点、零生成）。
    private func runBackupExport() {
        ui.backupBusy = true
        library.exportZipAsync { url in
            ui.backupBusy = false
            if let url {
                // 生成成功只呈现分享面板；「文件
                // 已分享」toast 锚在分享完成
                // （.sheet 的 onComplete，BK-3）。
                ui.shareURL = url
            } else {
                // 原始错误只入 Diag，用户面恒通
                // 用人话。
                DiagLog.shared.log(
                    .error,
                    "BACKUP export failed src=backup "
                    + (library.lastExportError
                        ?? "unknown"))
                showToast(
                    Lang.t(
                        "failtoast.export_failed"),
                    isError: true)
            }
        }
    }

    private func showToast(_ text: String, isError: Bool) {
        ui.toast = SettingsToast(text: text, isError: isError)
    }

    /// 替换导入执行（确认底表单钮/合并态副钮共用）：
    /// 后台换库、回主线程按 ImportOutcome 收口——
    /// 计数未知走无计数成功文案（复用记录口径键
    /// backup.hist_restored），不许误报失败（BK-1）。
    private func runReplaceImport() {
        ui.backupBusy = true
        library.commitStagedImportAsync { outcome in
            ui.backupBusy = false
            switch outcome {
            case .success(let stats):
                if let stats {
                    showToast(
                        Lang.tf(
                            "status.imported",
                            ["n": "\(stats.0)",
                             "m": "\(stats.1)"]),
                        isError: false)
                } else {
                    showToast(
                        Lang.t("backup.hist_restored"),
                        isError: false)
                }
            case .failure:
                showToast(
                    Lang.t("status.import_error"),
                    isError: true)
            }
        }
    }

    /// MD 资产包导入执行（线 AM 确认底表主钮）：
    /// 后台落库新增笔记，成功走 status.md_imported
    /// 计数文案（缺失非零走 missing 变体）。
    private func runMdImport() {
        ui.backupBusy = true
        library.commitMdImportAsync { outcome in
            ui.backupBusy = false
            switch outcome {
            case .success(let notes, let images, let missing):
                if missing > 0 {
                    showToast(
                        Lang.tf(
                            "status.md_imported_missing",
                            ["n": "\(notes)",
                             "m": "\(images)",
                             "k": "\(missing)"]),
                        isError: false)
                } else {
                    showToast(
                        Lang.tf(
                            "status.md_imported",
                            ["n": "\(notes)",
                             "m": "\(images)"]),
                        isError: false)
                }
            case .storageFull:
                showToast(
                    Lang.t("status.import_storage_full"),
                    isError: true)
            case .failure:
                showToast(
                    Lang.t("status.import_error"),
                    isError: true)
            }
        }
    }

    /// 合并导入执行（确认底表主钮，P-05）：后台
    /// 落库待决计划，成功走 status.merged 计数
    /// 文案（新增/副本/附件三数）。
    private func runMergeImport() {
        ui.backupBusy = true
        library.commitStagedMergeAsync { outcome in
            ui.backupBusy = false
            switch outcome {
            case .success(let added, let copies, let atts):
                showToast(
                    Lang.tf(
                        "status.merged",
                        ["a": "\(added)",
                         "c": "\(copies)",
                         "m": "\(atts)"]),
                    isError: false)
            case .failure:
                showToast(
                    Lang.t("status.import_error"),
                    isError: true)
            }
        }
    }

    /// 操作标题（C10）：记录结构无消息字段，按
    /// kind/ok 映射 Web 的记录消息——导出成功恒走
    /// 系统分享 = 「文件已分享」（「备份已下载」是
    /// Web 下载路消息，原生不适用）、导入成功 =
    /// 「从本地文件恢复」、失败 = 导出失败/导入失败。
    private func opMessage(_ op: Library.BackupOp)
        -> String {
        switch (op.kind, op.ok) {
        case ("export", true):
            return Lang.t("status.shared")
        case ("import", true):
            return Lang.t("backup.hist_restored")
        case ("merge", true):
            return Lang.t("backup.hist_merged")
        case ("export", false):
            return Lang.t("backup.hist_export_failed")
        default:
            return Lang.t("backup.hist_import_failed")
        }
    }

    /// 操作副行（C10）：「{时间} · {文件名}」；
    /// 失败记录无文件名时只显时间。
    private func opSub(_ op: Library.BackupOp) -> String {
        let stamp = Fmt.fullStamp(op.ts)
        if op.detail.isEmpty { return stamp }
        return stamp + " · " + op.detail
    }

    private func opRow(_ op: Library.BackupOp) -> some View {
        // 窄列纵排（272 批）：双列右栏徽章下
        // 置、副行换行不截断；单列横排逐值不变。
        Group {
            if SubpageLayout.tier.backupTwoColumn {
                HStack(alignment: .top, spacing: 10) {
                    opDot(op).padding(.top, 5)
                    VStack(alignment: .leading,
                           spacing: 4) {
                        opTexts(op, wrap: true)
                        opBadge(op)
                    }
                    Spacer(minLength: 0)
                }
            } else {
                HStack(spacing: 10) {
                    opDot(op)
                    opTexts(op, wrap: false)
                    Spacer()
                    opBadge(op)
                }
            }
        }
        // 行内距（M4）：Web 历史行 padding 12/14。
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
    private func opDot(
        _ op: Library.BackupOp) -> some View {
        Circle()
            .fill(op.ok ? T.success : T.dangerFg)
            .frame(width: 8, height: 8)
    }
    private func opTexts(
        _ op: Library.BackupOp,
        wrap: Bool) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(opMessage(op))
                .font(FontFactory.font(size: f14, weight: .bold))
                .foregroundStyle(T.textMain)
            Text(opSub(op))
                .font(FontFactory.font(size: f12, weight: .regular))
                .foregroundStyle(T.textSecondary)
                .lineLimit(wrap ? nil : 1)
                .fixedSize(horizontal: false,
                           vertical: true)
        }
    }
    private func opBadge(
        _ op: Library.BackupOp) -> some View {
        // 类型徽章（C10）：9px/700/大写、内距
        // 1/6、radius 999、玻璃边（GL80 单点）。
        Text(op.kind == "export"
            ? Lang.t("backup.kind_export")
            : (op.kind == "merge"
                ? Lang.t("backup.import_merge")
                : Lang.t("backup.kind_restore")))
            .font(FontFactory.font(size: f9, weight: .bold))
            .textCase(.uppercase)
            .foregroundStyle(T.glassSubtitle)
            .padding(.horizontal, 6)
            .padding(.vertical, 1)
            .glassControl(radius: Radius.pill)
    }
}

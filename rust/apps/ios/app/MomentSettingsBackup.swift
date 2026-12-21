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
        @Published var toast: Toast?
        struct Toast: Identifiable {
            let id = UUID()
            var text: String
            var isError: Bool
        }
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

    /// 主操作组（线 AI 双栏抽取）：hero/横幅/
    /// 导出导入/风险注本体与原单列逐字同体，
    /// 只改组装方式。
    private var mainGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
                        // 标题→描述间距 19（M2）：Web
                        // .backup-hero-title margin-bottom
                        // 5 + .backup-hero-top margin-bottom
                        // 14 合成。
                        VStack(alignment: .leading, spacing: 19) {
                            // hero 度量（S5，Web .backup-hero）：
                            // 标题 18/700、卡 radius 30、
                            // padding 18。
                            Text(Lang.t("backup.hero_title"))
                                .font(FontFactory.font(size: f18, weight: .bold))
                                .foregroundStyle(T.textMain)
                            // 描述（M2）：分隔点在 Web 为
                            // 独立 span opacity 0.3，分段
                            // 拼接承接（各段自带色，外层
                            // 只给字号避免覆盖段色）。
                            heroDesc
                                .font(FontFactory.font(size: f13, weight: .regular))
                        }
                        .frame(maxWidth: .infinity,
                               alignment: .leading)
                        .padding(18)
                        .glassCard(radius: Radius.panelHero)

                        // 超期横幅（C3）：独立横幅卡——
                        // radius 30、0.5px warning 边、
                        // 内距横 18 纵 12、13px/1.5
                        // warning 色，hero 后下距 18。
                        if stale {
                            Text(Lang.t("backup.stale_banner"))
                                .font(FontFactory.font(size: f13, weight: .regular))
                                .lineSpacing(6.5)
                                .foregroundStyle(T.warning)
                                .frame(maxWidth: .infinity,
                                       alignment: .leading)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 12)
                                .background(
                                    T.contentBg,
                                    in: RoundedRectangle(
                                        cornerRadius: Radius.panelHero))
                                .overlay(
                                    RoundedRectangle(
                                        cornerRadius: Radius.panelHero)
                                        .stroke(T.warning,
                                                lineWidth: 0.5))
                                .padding(.top, 18)
                        }

                        // Web 备份页无「本地备份」节标题
                        // （C4 已删）：hero/横幅后直入行卡，
                        // 间隔沿 hero 下距口径 18。
                        VStack(spacing: 0) {
                            // 导出/导入行（S6）：专用
                            // BackupRow（Web .backup-row
                            // 度量），不再借 SetRow。
                            BackupRow(
                                title: Lang.t(
                                    "backup.export_title"),
                                desc: Lang.t(
                                    "backup.export_desc"),
                                icon: Icons.squareAndArrowUp) {
                                ui.confirmExport = true
                            }
                            Rectangle()
                                .fill(T.borderSoft)
                                .frame(height: 0.5)
                                .padding(.horizontal, 18)
                            BackupRow(
                                title: Lang.t(
                                    "backup.import_title"),
                                desc: Lang.t(
                                    "backup.import_desc"),
                                icon: Icons.squareAndArrowDown) {
                                ui.showImporter = true
                            }
                            Rectangle()
                                .fill(T.borderSoft)
                                .frame(height: 0.5)
                                .padding(.horizontal, 18)
                            BackupRow(
                                title: Lang.t(
                                    "backup.md_import_title"),
                                desc: Lang.t(
                                    "backup.md_import_desc"),
                                icon: Icons.squareAndArrowDown) {
                                ui.showMdImporter = true
                            }
                        }
                        .glassCard(radius: Radius.panel)
                        .padding(.top, 18)
                        // 备份重活进行中禁再入
                        // （audit_perf_data F5）。
                        .disabled(ui.backupBusy)

                        // P-04 常驻数据风险提示（原生
                        // 口径：数据只在本机、删 App 即
                        // 失）：与 Web .backup-note.warn
                        // 同位同版式、警示色。
                        Text(Lang.t("backup.data_risk_note_app"))
                            .font(FontFactory.font(size: f13, weight: .regular))
                            .lineSpacing(7)
                            .foregroundStyle(T.warning)
                            .padding(.horizontal, 4)
                            .padding(.top, 10)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
        Text(Lang.t("backup.history_empty"))
            .font(FontFactory.font(
                size: f14, weight: .regular))
            .foregroundStyle(T.glassLabel)
            .frame(maxWidth: .infinity,
                   alignment: .center)
            .padding(.vertical, 28)
            .glassCard(radius: Radius.panel)
    }

    /// 操作历史组（线 AI 双栏右栏）：节标题+
    /// 记录卡本体不变；双栏时节标题顶距收敛
    /// 至栏顶口径（与权限页 permSection 同式）。
    /// 单列组装：历史为空不立节（逐值不变）。
    private var historyGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
                        if !ops.isEmpty {
                            // 节标题（S3）：Web 专用
                            // .backup-section-title 形态，
                            // 不再借通用 SectionHeader。
                            BackupSectionTitle(
                                text: Lang.t("backup.history"))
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
                            BackupSectionTitle(
                                text: Lang.t("backup.history"))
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
                    if SubpageLayout.tier.backupTwoColumn {
                        HStack(alignment: .top,
                               spacing: 28) {
                            mainGroup
                            historyColumn
                        }
                        .settingsContentFrame(.wide)
                    } else {
                        VStack(alignment: .leading,
                               spacing: 0) {
                            mainGroup
                            historyGroup
                        }
                        .settingsContentFrame(.wide)
                    }
                }
            }
            // 确认弹窗呈现期间底栏 toast 隐藏（线
            // BS 同谓词：底悬浮层与确认面互斥，
            // 弹窗关闭后 toast 随其计时恢复呈现）。
            if let toast = ui.toast,
               !(ui.confirmExport || ui.confirmImport
                 || ui.confirmMdImport) {
                // 全宽条（S4，Web .backup-toast）：左右
                // 16、底 = safe + 16（根 ZStack 底即
                // safe 底，与首页撤销条 C-A1 同前提）、
                // radius 28 overlay 档、padding 14/16、
                // gap 10、图标 19 描边形、文案 14/500
                // 行高 1.35；成功图标走 --color-success
                // 绿（此前误用 accent 蓝）。这是备份页
                // 的 toast，与首页撤销条同 Web 组件、
                // 各自实例，口径分开。此前居中胶囊为
                // 自创形态（前轮 C8 残余）。
                HStack(spacing: 10) {
                    Image(systemName: toast.isError
                        ? Icons.exclamationmarkCircle
                        : Icons.checkmarkCircle)
                        .font(FontFactory.font(size: f19, weight: .regular))
                        .foregroundStyle(toast.isError
                            ? T.danger : T.success)
                    Text(toast.text)
                        .font(FontFactory.font(size: f14, weight: .regular))
                        .lineSpacing(5)
                        .foregroundStyle(T.textMain)
                        .frame(maxWidth: .infinity,
                               alignment: .leading)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .overlayCard(radius: Radius.panel)
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
                .transition(.move(edge: .bottom)
                    .combined(with: .opacity))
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
        .animation(.spring(response: 0.28,
                           dampingFraction: 0.86),
                   value: ui.toast?.id.uuidString ?? "")
        .task(id: ui.toast?.id) {
            guard ui.toast != nil else { return }
            let secs = (ui.toast?.isError ?? false) ? 6.0 : 3.0
            try? await Task.sleep(
                for: .seconds(secs))
            ui.toast = nil
        }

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
                                Text("· " + (c.title ?? c.id))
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
                    VStack(spacing: 10) {
                        Button {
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
                                ui.backupBusy = true
                                library.exportZipAsync { url in
                                    ui.backupBusy = false
                                    if let url {
                                        // 生成成功只呈现分享面板；
                                        // 「文件已分享」toast 锚在
                                        // 分享完成（.sheet 的
                                        // onComplete，BK-3）。
                                        ui.shareURL = url
                                    } else {
                                        let reason = library
                                            .lastExportError
                                            ?? Lang.t(
                                                "status.unknown_error")
                                        showToast(
                                            Lang.tf(
                                                "status.export_failed",
                                                ["e": reason]),
                                            isError: true)
                                    }
                                }
                            } else if mp != nil {
                                runMergeImport()
                            } else {
                                runReplaceImport()
                            }
                        } label: {
                            Text(isExport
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
                        }
                        .buttonStyle(.plain)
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
                                    .foregroundStyle(T.textMain)
                                    .frame(maxWidth: .infinity)
                                    .frame(minHeight: 44)
                                    .dialogButtonGlass()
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

    private func showToast(_ text: String, isError: Bool) {
        ui.toast = BackupUI.Toast(text: text, isError: isError)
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
        HStack(spacing: 10) {
            Circle()
                .fill(op.ok ? Color.green : T.danger)
                .frame(width: 8, height: 8)
            VStack(alignment: .leading, spacing: 1) {
                Text(opMessage(op))
                    .font(FontFactory.font(size: f14, weight: .bold))
                    .foregroundStyle(T.textMain)
                Text(opSub(op))
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                    .lineLimit(1)
            }
            Spacer()
            // 类型徽章（C10）：9px/700/大写、内距
            // 1/6、radius 999、玻璃边。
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
                // 玻璃面单点（GL80）：同 slash 最近丸，
                // 手写 tint 填充改走 glassControl 同栈。
                .glassControl(radius: Radius.pill)
        }
        // 行内距（M4）：Web 历史行 padding 12/14。
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }
}

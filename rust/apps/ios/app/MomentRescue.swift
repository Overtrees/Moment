// Moment 安全模式页（自救机制 R1，0.9.45）：
// RescueView——启动连续未完成（或热更新指令强制）
// 时的安全模式页（状态呈现 + 尝试正常启动/导出
// 诊断/检查热修复/导出 ZIP）。规格见
// docs/reports/plan_native_rescue.md S3/S6；本
// 文件自 MomentApp.swift 拆出（拒绝上帝文件，
// 独立成文件）。
import SwiftUI
import Foundation

// ── 安全模式页（S3，R1 骨架）────────────────────
// 构建路径红线：只依赖 DiagLog + FileManager 元数
// 据 + OpsDirectives 缓存 + Library 的已判定状态
// （bootMode/prevLaunch*），不打开资料库、不调任
// 何 FFI 写——库或加载链坏透时本页仍起得来。本
// 页零「重置/删库」类按钮（总红线）；文案明示不
// 要删 App（删 App = 删库）。
// R2 附着点已落地：只读打开资料库（动作 3，
// S4——FFI openReadonly + 副本回退 + 门面拒写 +
// 只读横幅，门面与横幅在 Library / ListView，
// 本页只挂动作）。
// R3 附着点已落地：清除可再生缓存（动作 5，
// S7）；看门狗浮条 WatchdogBar（S8，挂载在根
// ZStack）；状态快照环（S5，状态区呈最新 +
// 上次两条）。
struct RescueView: View {
    @ObservedObject var library: Library
    // Diag 计数改快照直读（audit_full_20261129
    // G-13）：旧形态 @StateObject 直观察 DiagLog，
    // 每条日志入环（@Published 变更）都重跑本页
    // body——救援页恰在日志高频期打开。实际消费
    // 仅 today/archives 两计数，改 body 时刻直
    // 读（与 DiagView 快照读同口径），随本页自
    // 身状态变更刷新。
    @StateObject private var ops = OpsDirectives.shared
    @StateObject private var ui = RescueUI()
    @EnvironmentObject private var langStore: LangStore
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：本页为根 ZStack 分流面、同宿
    // 同链，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装，
    // impl_dynamic_type_full）。
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革：
    // relativeTo = 被替样式本身，现为派生 style；
    // 派生与 UIFontMetrics 同表）。
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var f28: CGFloat {
        FontFactory.scaledSize(28, style: .title1)
    }

    final class RescueUI: ObservableObject {
        @Published var shareURL: URL?
        @Published var lastRescue: String = ""
        @Published var dbBytes: Int = 0
        @Published var opsBusy = false
        @Published var cacheConfirm = false
        /// 快照环最新/上次两条摘要（S5 状态区）。
        @Published var snapLatest: String = ""
        @Published var snapPrev: String = ""
    }

    private var safeSource: String {
        if case .safe(_, _, let source) = library.bootMode {
            return source
        }
        return ""
    }

    /// 当前生效指令摘要（数据行口径，不本地化）：
    /// 来源 + 步数 + forceSafe 标记。
    private var opsSummary: String {
        let src = ops.lastSource.isEmpty
            ? "cache" : ops.lastSource
        return "src=\(src) "
            + "steps=\(ops.current.disableSteps.count) "
            + "forceSafe="
            + (ops.current.forceSafeMode ? "1" : "0")
    }

    /// 页头组（线 AI 双栏抽取）：标题+边界卡
    /// 全宽在上，本体逐字不变。
    private var headGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
                Text(Lang.t("rescue.title"))
                    .font(FontFactory.font(size: f28, weight: .bold))
                    .foregroundStyle(T.textMain)
                    .padding(.top, 72)
                Text(Lang.t("rescue.boundary"))
                    .font(FontFactory.font(size: f14, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                    .lineSpacing(4)
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
                    .padding(16)
                    .glassCard(radius: Radius.panelS)
                    .padding(.top, 16)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 状态组（线 AI 双栏左栏）：只读状态卡
    /// 本体不变。
    private var statusGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
                // 状态区（只读数据组：哨兵 + 文件元
                // 数据 + 指令摘要，不开库）。
                VStack(alignment: .leading, spacing: 8) {
                    statusRow(
                        Lang.t("rescue.status_prev_step"),
                        library.prevLaunchStep.isEmpty
                            ? "-" : library.prevLaunchStep)
                    statusRow(
                        Lang.t("rescue.status_streak"),
                        // 锚步附带呈现（LCH-02 根治
                        // 批，F2 销账面）：连续死亡是
                        // 否同一步在此一眼可见。
                        library.prevLaunchStreakStep.isEmpty
                            ? "\(library.prevLaunchStreak)"
                            : "\(library.prevLaunchStreak)"
                              + " · 锚步 "
                              + library.prevLaunchStreakStep)
                    statusRow("mode",
                              "safe src=\(safeSource)")
                    statusRow("DB", "\(ui.dbBytes) B")
                    statusRow("Diag",
                              "today=\(DiagLog.shared.today.count) "
                              + "archives="
                              + "\(DiagLog.shared.archives.count)")
                    statusRow("OPS", opsSummary)
                    if !ui.snapLatest.isEmpty {
                        statusRow("snap", ui.snapLatest)
                    }
                    if !ui.snapPrev.isEmpty {
                        statusRow("snapPrev", ui.snapPrev)
                    }
                    if !ui.lastRescue.isEmpty {
                        statusRow("lastRescue",
                                  ui.lastRescue)
                    }
                }
                .frame(maxWidth: .infinity,
                       alignment: .leading)
                .padding(16)
                .glassCard(radius: Radius.panelS)
                .padding(.top, 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// 动作组（线 AI 双栏右栏）：主钮+动作卡
    /// 本体不变。
    private var actionsGroup: some View {
        VStack(alignment: .leading, spacing: 0) {
                // 动作 1（主）：尝试正常启动。清本次
                // 哨兵标记由 load() 的 launchMark 接
                // 管（进入即标「开库」）；成功 streak
                // 清零（launchDone 口径），再崩下次仍
                // 回本页。
                Button(action: tryNormal) {
                    Text(Lang.t("rescue.try_normal"))
                        .font(FontFactory.font(size: f16, weight: .bold))
                        .foregroundStyle(T.onAccent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(T.accent, in: Capsule())
                }
                .buttonStyle(CardPressStyle())
                .padding(.top, 24)
                if ops.current.forceSafeMode {
                    // S13 明示：指令 forceSafeMode 在
                    // 位时，正常启动会在下次判定时被
                    // 指令带回安全模式（数据行口径）。
                    Text("OPS forceSafeMode=1 · "
                         + "next launch returns to safe mode")
                        .font(.system(size: f12,
                                      design: .monospaced))
                        .foregroundStyle(T.warning)
                        .padding(.top, 8)
                }

                VStack(spacing: 0) {
                    SetRow(title: Lang.t(
                            "rescue.export_diag"),
                           icon: Icons.docTextMagnifyingglass,
                           iconColor: T.iconDiag,
                           chevron: false) {
                        exportDiag()
                    }
                    rowDivider
                    SetRow(title: Lang.t(
                            "rescue.check_ops"),
                           icon: Icons.arrowTriangle2Circlepath,
                           iconColor: T.iconConnect,
                           chevron: false) {
                        checkOps()
                    }
                    rowDivider
                    // 动作 3（S4，R2）：只读打开资料
                    // 库。成功后切只读浏览态（ListView
                    // + 只读横幅），失败留本页（原因
                    // 在 Diag 的 RESCUE readonly 行）。
                    SetRow(title: Lang.t(
                            "rescue.open_readonly"),
                           icon: Icons.eye,
                           iconColor: T.iconSafe,
                           chevron: false) {
                        openReadonly()
                    }
                    rowDivider
                    // 动作 4（S3）：导出备份 ZIP。
                    // 库未打开时置灰 + 原因文案，不
                    // 得假成功（只读打开 R2 落地后可
                    // 用）。SetRow 无禁用态，以 meta
                    // 承载原因、动作内 guard 兜底。
                    SetRow(title: Lang.t(
                            "rescue.export_zip"),
                           meta: library.isDbOpen
                            ? nil
                            : Lang.t(
                                "rescue.export_zip_unavailable"),
                           icon: Icons.archivebox,
                           iconColor: T.iconData,
                           chevron: false) {
                        exportZipAction()
                    }
                    rowDivider
                    // 动作 5（S7，R3）：清除可再生缓
                    // 存。次级动作、带确认；定位明示
                    // 在确认文案里（只清缓存、不动数
                    // 据，见 RescueCacheCleaner）。
                    SetRow(title: Lang.t(
                            "rescue.cache_clear"),
                           icon: Icons.arrowCounterclockwiseCircle,
                           iconColor: T.iconWarn,
                           chevron: false) {
                        ui.cacheConfirm = true
                    }
                }
                .glassCard(radius: Radius.panel)
                .padding(.top, 16)
                .alert(Lang.t("rescue.cache_clear"),
                       isPresented: $ui.cacheConfirm) {
                    Button(Lang.t("rescue.cache_clear"),
                           role: .destructive) {
                        clearCaches()
                    }
                    Button(Lang.t("action.cancel"),
                           role: .cancel) {}
                } message: {
                    Text(Lang.t(
                        "rescue.cache_clear_confirm"))
                }
                if ui.opsBusy {
                    Text("OPS fetching…")
                        .font(.system(size: f12,
                                      design: .monospaced))
                        .foregroundStyle(T.textSecondary)
                        .padding(.top, 10)
                }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                headGroup
                // 双栏：左状态组、右动作组；页头
                // 组全宽在上。谓词与内容框同账
                // （272 批：框认 contentPadH/竖栏
                // 补差/cap 令牌，退役写死内距 20
                // 与谓词分叉）；单列顺序不变。
                SubpageColumnSwitch(
                    twoColumn: SubpageLayout.tier
                        .twoColumn(
                            containerW: SubpageLayout
                                .tier
                                .usableContentWidth(.wide),
                            gutter: SubpageTier.groupGutter)) {
                    SubpageTwoColumn(
                        gutter: SubpageTier.groupGutter) {
                        statusGroup
                    } right: {
                        actionsGroup
                    }
                } single: {
                    VStack(alignment: .leading,
                           spacing: 0) {
                        statusGroup
                        actionsGroup
                    }
                }
            }
            .subpageContentFrame(.wide,
                                 topPad: false)
        }
        .background(T.bg)
        .sheet(isPresented: Binding(
            get: { ui.shareURL != nil },
            set: { if !$0 { ui.shareURL = nil } })) {
            if let url = ui.shareURL {
                ShareSheet(url: url)
            }
        }
        .onAppear {
            // 哨兵步推进「场景·救援」（救援完整性
            // 批，§5.2 d）：安全模式内被强杀时步已非
            // 加载步，下次判定走前台终止口径、streak
            // 不再虚增（判定/进出不受影响，仅收口展
            // 示值与 RESCUE enter 行的失真）。
            Library.markScene(LaunchStep.sceneRescue)
            SubpageLayout.logDecision(
                column: .wide,
                page: Lang.t("rescue.title"),
                containerW: SubpageLayout.tier
                    .usableContentWidth(.wide),
                src: "rescue")
            refreshStatus()
        }
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(T.borderSoft)
            .frame(height: 0.5)
            .padding(.horizontal, 16)
    }

    private func statusRow(_ k: String, _ v: String)
        -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(k)
                .font(FontFactory.font(size: f13, weight: .bold))
                .foregroundStyle(T.textSecondary)
                .frame(width: 104, alignment: .leading)
            Text(v)
                .font(.system(size: f12,
                              design: .monospaced))
                .foregroundStyle(T.textMain)
                .textSelection(.enabled)
            Spacer(minLength: 0)
        }
    }

    private func refreshStatus() {
        DiagLog.shared.loadIfNeeded()
        let s = LaunchSentinelStore.load()
        ui.lastRescue = s.lastRescueAction
        let path = library.storeDir + "/moment.db"
        ui.dbBytes = ((try? FileManager.default
            .attributesOfItem(atPath: path))?[.size]
            as? NSNumber)?.intValue ?? 0
        // S5 消费面：快照环最新（本次启动）与上次
        // 启动两条并列（数据行口径）。
        let ring = RescueLogStore.load()
        ui.snapLatest = ring.last.map(snapSummary) ?? ""
        ui.snapPrev = ring.count >= 2
            ? snapSummary(ring[ring.count - 2]) : ""
    }

    private func snapSummary(_ s: RescueSnapshot)
        -> String {
        "mode=\(s.bootMode) db=\(s.dbBytes) memos="
            + (s.memoCount.map(String.init) ?? "-")
            + " streak=\(s.streak)"
    }

    /// 动作 1：尝试正常启动（S3/S6）。救援层自身不
    /// 新增任何写；随后走常规 load() 语义（含既有
    /// 的回收集再水化、空库写种子——那是正常加载
    /// 本身的既定行为，非救援写面）。
    private func tryNormal() {
        DiagLog.shared.log(.info,
            "RESCUE action normal-retry src=rescue")
        Library.recordRescueAction("normal-retry")
        DiagLog.shared.log(.info, "RESCUE exit to=normal")
        // 只读态回页后走此路：先复位只读句柄（关
        // 句柄/清副本/清列表），ListView 重建才触
        // 发常规 load()（S4 退出唯一路径的后半程）。
        library.prepareNormalStart()
        library.bootMode = .normal
    }

    /// 动作 3：只读打开资料库（S4）。动作记行在
    /// 前（S6 口径）；成败与模式（direct/copy）由
    /// Library.enterReadOnly 记 RESCUE readonly
    /// open 行。成功即切只读浏览态，不留本页。
    private func openReadonly() {
        DiagLog.shared.log(.info,
            "RESCUE action readonly")
        Library.recordRescueAction("readonly")
        _ = library.enterReadOnly()
    }

    /// 动作 5：清除可再生缓存（S7）。先统计字节、
    /// 记动作行（带清前字节数），再执行清理——清
    /// 单只有 URLCache / Library/Caches / tmp 残
    /// 留三处，绝不含 Application Support 与偏好。
    private func clearCaches() {
        let bytes = RescueCacheCleaner.measure()
        DiagLog.shared.log(.info,
            "RESCUE action cache-clear bytes=\(bytes)" + " src=ops-rescue")
        Library.recordRescueAction("cache-clear")
        RescueCacheCleaner.clear()
        refreshStatus()
    }

    /// 动作 2：导出诊断（S3/S6）。走 DiagView 同链
    /// 组装 + 哨兵摘要段，系统分享；只读 diag 域，
    /// 不依赖开库。
    private func exportDiag() {
        DiagLog.shared.log(.info, "RESCUE action export")
        Library.recordRescueAction("export")
        let sentinelSection = """
            ==== RESCUE sentinel ====
            prevStep=\(library.prevLaunchStep) \
            streak=\(library.prevLaunchStreak) \
            streakStep=\(library.prevLaunchStreakStep) \
            src=\(safeSource) lastRescue=\(ui.lastRescue)
            """
        if let url = DiagView.buildExportFile(
            library: library,
            extraSections: [sentinelSection]) {
            ui.shareURL = url
        }
    }

    /// S13 动作：检查热修复。双源拉取（第一个成功
    /// 为准），结果落缓存并刷新状态区摘要；下次启
    /// 动判定/guard 消费新缓存。
    private func checkOps() {
        ui.opsBusy = true
        OpsDirectives.shared.fetch {
            DispatchQueue.main.async {
                ui.opsBusy = false
                refreshStatus()
            }
        }
    }

    /// 动作 4：导出备份 ZIP（S3）。库未打开时
    /// exportZip 内部已有 nil 守卫记失败行，此处先
    /// 按置灰口径拦截、不触发假动作。
    private func exportZipAction() {
        guard library.isDbOpen else { return }
        DiagLog.shared.log(.info, "RESCUE action zip")
        Library.recordRescueAction("zip")
        if let url = library.exportZip() {
            ui.shareURL = url
        }
    }
}

// ── 可再生缓存清理（S7，R3）────────────────────
// 清单仅此三处：URLCache 全部缓存响应、
// Library/Caches 目录内容、temporaryDirectory 内
// 容（本 App 导出残留；只读副本目录除外——句柄
// 在开时跳过，见 cleaner 内 P2-4 注记）。绝不含
// Application
// Support 全域（资料库/附件/diag 日志）与
// UserDefaults（偏好与哨兵）——本段代码按构造即
// 只引用 cachesDirectory 与 temporaryDirectory。
// 定位：只对缓存损坏型问题有效，是排查项不是修
// 复（与 Web repairBoot 清 SW/缓存的疗效差异已
// 在规格 S7 明示，确认文案同口径）。
enum RescueCacheCleaner {
    private static var cachesDir: String {
        FileManager.default.urls(
            for: .cachesDirectory, in: .userDomainMask
        )[0].path
    }

    private static var tmpDir: String {
        FileManager.default.temporaryDirectory.path
    }

    /// 只读副本目录名（Library 单点常量）：副本在
    /// tmp 且经横幅回救援页时只读句柄保留打开——
    /// measure/clear 一律跳过该目录，防删正被
    /// SQLite 打开的副本三件套（救援完整性批，
    /// P2-4）。副本本体自有退出/重进清理路径
    /// （prepareNormalStart / enterReadOnly），不
    /// 依赖清缓存回收。
    private static var roCopyName: String {
        Library.readOnlyCopyDirName
    }

    private static func dirBytes(
        _ path: String, excluding topName: String? = nil
    ) -> Int64 {
        let fm = FileManager.default
        guard let en = fm.enumerator(atPath: path)
        else { return 0 }
        var total: Int64 = 0
        for case let name as String in en {
            if let topName,
               name == topName
                || name.hasPrefix(topName + "/") {
                continue
            }
            let attrs = try? fm.attributesOfItem(
                atPath: path + "/" + name)
            total += (attrs?[.size] as? NSNumber)?
                .int64Value ?? 0
        }
        return total
    }

    /// 清前统计（动作行 bytes= 的口径）。
    static func measure() -> Int64 {
        Int64(URLCache.shared.currentDiskUsage)
            + dirBytes(cachesDir)
            + dirBytes(tmpDir, excluding: roCopyName)
    }

    static func clear() {
        URLCache.shared.removeAllCachedResponses()
        clearContents(cachesDir)
        clearContents(tmpDir, excluding: roCopyName)
    }

    private static func clearContents(
        _ path: String, excluding topName: String? = nil
    ) {
        let fm = FileManager.default
        for name in (try? fm.contentsOfDirectory(
            atPath: path)) ?? [] {
            if name == topName { continue }
            try? fm.removeItem(atPath: path + "/" + name)
        }
    }
}

// ── 看门狗浮条（S8，R3）────────────────────────
// 冷启 12 秒未就绪时由根 ZStack 挂在本页之外
// （正常模式下出条，不依赖安全模式页已构建）。
// 构成对位 Web W3：底部浮卡 + 告知文案 +「进入
// 救援」钮 +「×」关闭钮；应用晚到就绪由根视图
// onChange 自动撤条（Library.dismissWatchdog）。
struct WatchdogBar: View {
    @ObservedObject var library: Library
    // 语言观察（fix_i18n_live_refresh，[197]）。
    @EnvironmentObject private var langStore: LangStore
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：根 ZStack 同宿面，与 ListView
    // 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(Lang.t("rescue.watchdog_bar"))
                .font(FontFactory.font(size: f14, weight: .bold))
                .foregroundStyle(T.textMain)
            Spacer(minLength: 0)
            Button(Lang.t("rescue.enter")) {
                library.enterRescueFromWatchdog()
            }
            .font(FontFactory.font(size: f14, weight: .bold))
            .foregroundStyle(T.accentFg)
            Button {
                library.dismissWatchdog()
            } label: {
                Image(systemName: Icons.xmark)
                    .font(FontFactory.font(size: f12, weight: .bold))
                    .foregroundStyle(T.textSecondary)
            }
            // P-06：关闭图标钮补无障碍标签。
            .accessibilityLabel(
                Lang.t("a11y.watchdog_dismiss"))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .glassCard(radius: Radius.panelS)
        // 宽屏收窄（E-2）：条宽钳 600，与底表口
        // 径齐；呈现处为全宽底对齐框、默认横居
        // 中，窄屏不生效。
        .frame(maxWidth: SubpageLayout.tier.sheetCap)
    }
}

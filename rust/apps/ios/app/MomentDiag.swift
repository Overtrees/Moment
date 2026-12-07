// 诊断管线（上帝文件拆分 B4 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。Fmt（时间格式化）+
// 诊断数据与日志（DiagLevel/DiagEntry/DiagArchive/
// ErrBadge/ErrBadgeOverlay/DiagLog/diagFiltered）
// + FlowLayout（横向流式布局原语）整段迁出。
import Foundation
import SwiftUI

// ── 时间格式化（I3：日期词走语言包、formatter 的
// locale 随 app 内语言——立项 §3 裁定，否则语言切
// 英文而日期仍按系统出中文词，自相矛盾） ──────────
enum Fmt {
    static var locale: Locale {
        Locale(identifier: LangStore.shared.code)
    }

    static func timeOfDay(_ d: Date) -> String {
        let tmpl = DateFormatter.dateFormat(
            fromTemplate: "j", options: 0,
            locale: locale) ?? ""
        let f = DateFormatter()
        f.locale = locale
        if tmpl.contains("a") {
            let h = Calendar.current.component(.hour, from: d)
            let ap = Lang.t(h < 12 ? "time.am" : "time.pm")
                .replacingOccurrences(of: "'", with: "''")
            f.dateFormat = "'\(ap)' h:mm"
        } else {
            f.dateFormat = "HH:mm"
        }
        return f.string(from: d)
    }

    /// 备份时刻文案：今天/昨天 + 时刻，或 M/D + 时刻。
    static func backupWhen(_ ts: Double) -> String {
        // 从未备份（V7，backup.never）：hero 拼出
        // 「上次备份 暂无」；设置行未备份文案走
        // freshnessMain 的独立分支，不经此处。
        if ts <= 0 { return Lang.t("backup.never") }
        let d = Date(timeIntervalSince1970: ts)
        let cal = Calendar.current
        if cal.isDateInToday(d) {
            return "\(Lang.t("group.today")) \(timeOfDay(d))"
        }
        if cal.isDateInYesterday(d) {
            return "\(Lang.t("group.yesterday")) \(timeOfDay(d))"
        }
        let f = DateFormatter()
        f.locale = locale
        f.dateFormat = "M/d"
        return "\(f.string(from: d)) \(timeOfDay(d))"
    }

    static func fullStamp(_ ts: Double) -> String {
        let f = DateFormatter()
        f.locale = locale
        f.dateFormat = "yyyy-MM-dd HH:mm"
        return f.string(from: Date(timeIntervalSince1970: ts))
    }

    /// 条数紧缩格式（feat_diag_archive_date_cards，
    /// 全端单点）：<10000 原数；≥10000 紧缩为 x.xk
    /// （一位小数恒显、含 .0；整数算术四舍五入、无
    /// 浮点）。Web 同式 diag::count_label，两端同值，
    /// verify [81]/§26 双锁 + Rust 边界值测试守。
    static func count(_ n: Int) -> String {
        if n < 10_000 { return "\(n)" }
        let t = (n * 10 + 500) / 1000
        return "\(t / 10).\(t % 10)k"
    }
}

// ── 诊断日志管线（Web 口径：2000 行环 + 落盘持久 +
// 按天冻结归档上限 60 + 等级只过滤呈现不滤导出） ────
enum DiagLevel: String {
    // trace = 流水档（波次 2 Diag 分级，审计 §4.2）：
    // 相位/呈现/开合/焦点/几何/量测类记行迁此档，
    // 开关默认关、关时零记行；决策点与 warn/error/
    // once 常开。双端同规：Web diag::trace 开关偏好
    // moment_diag_trace_v1、行格式同为 [HH:MM:SS T]。
    case trace, info, warn, error
}

struct DiagEntry: Codable {
    var ts: Double
    var level: String
    var text: String

    // 共享格式化器（fix_diag_page_perf 根治）：原
    // dayKey/line 每次访问新建 DateFormatter——整
    // 页呈现 N 行即每遍 N 次格式化器构造（ICU 级
    // 开销），且 DiagLog 为 @Published、每记一行
    // 两页 body 整遍重演，构造次数随打开时长无界
    // 累积。静态单例只构造一次；配置与原逐次新建
    // 逐项等价（仅设 dateFormat，不动 locale/
    // calendar），输出逐字不变。静态初始化由
    // Swift 运行时保证线程安全；格式化消费面以
    // 主线程为主、桥场景为只读格式化。
    private static let dayFmt: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
    private static let timeFmt: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f
    }()

    /// 行串拼装计数（进程级、只增、不落盘）：两
    /// 页自检面读数——打开页面的拼装增量应约等
    /// 于可见行数而非全量行数（性能回归基线，
    /// 0.9.67 起桥侧对账；verify [73] 锁增点恰一）。
    static var lineFormatCount = 0

    var dayKey: String {
        Self.dayFmt.string(
            from: Date(timeIntervalSince1970: ts))
    }

    var line: String {
        Self.lineFormatCount += 1
        let t = Self.timeFmt.string(
            from: Date(timeIntervalSince1970: ts))
        switch level {
        case "trace": return "[\(t) T] \(text)"
        case "warn": return "[\(t) W] \(text)"
        case "error": return "[\(t) E] \(text)"
        default: return "[\(t)] \(text)"
        }
    }
}

struct DiagArchive: Codable, Identifiable {
    var stamp: String  // 归档标 "YYYY-MM-DD HH:mm"
    var entries: [DiagEntry]
    var id: String { stamp }
    var lines: [String] { entries.map { $0.line } }
}

/// 错误徽章（Web errbadge 移植，用户 2026-11-26 裁
/// 定）：编辑页失败的常驻可见通道——内存数组上限
/// 20、不落盘、应用重启即清（Web 同口径）；每次投
/// 递以 Diag ERRBADGE 行记结果侧总量。kind: ERROR
/// 红底优先呈现，WARN 黄底。
final class ErrBadge: ObservableObject {
    static let shared = ErrBadge()
    struct Entry: Identifiable {
        let id = UUID()
        var kind: String  // "ERROR" / "WARN"
        var message: String
        // 位置字段已删（audit_diag_web_remnants_
        // 20261204）：Web loc 仅全局错误钩来源有，
        // 原生无全局错误钩、该字段自批 K F5 移植
        // 起恒空、面板条件永假——Web 形态死字段，
        // 按尾巴清零删除（K22-9 同笔改判）。
        /// 底层错误文本（Web stack 的平台等价物）：
        /// 投递点手握 error 时传入，面板以堆栈块呈
        /// 现；无则空、面板不显（批 K F5）。
        var detail: String
        var time: String
    }
    @Published var entries: [Entry] = []
    @Published var panelOpen = false
    var hasError: Bool {
        entries.contains { $0.kind == "ERROR" }
    }
    /// 条目时间（Web toLocaleString 同口径：完整
    /// locale 日期时间串、随 app 内语言；批 K F5，
    /// 此前仅 HH:mm:ss）。
    private static var stamp: String {
        let f = DateFormatter()
        f.locale = Fmt.locale
        f.dateStyle = .medium
        f.timeStyle = .medium
        return f.string(from: Date())
    }
    func addError(_ message: String,
                  detail: String? = nil) {
        add(kind: "ERROR", message: message,
            detail: detail)
    }
    func addWarn(_ message: String,
                 detail: String? = nil) {
        add(kind: "WARN", message: message,
            detail: detail)
    }
    private func add(kind: String, message: String,
                     detail: String?) {
        // 线程收口（audit_perf_data_20261130
        // F5）：entries 是 @Published、直改必须在
        // 主线程；备份导出/导入改后台执行后其失
        // 败收口经本面投递，桥线程等既有后台调用
        // 面同理——离主线程一律跳回主线程再落
        // （主队列 FIFO 保投递序；徽章呈现时机不
        // 在任何契约内）。
        guard Thread.isMainThread else {
            DispatchQueue.main.async {
                self.add(kind: kind, message: message,
                         detail: detail)
            }
            return
        }
        // detail 行数上限（Web 口径：add_warn 取
        // 前 4 行、全局 add_error 前 8 行；原生
        // ERROR 为操作失败投递、按 8 行收）。
        let cap = kind == "WARN" ? 4 : 8
        let det = (detail ?? "")
            .split(separator: "\n",
                   omittingEmptySubsequences: false)
            .prefix(cap)
            .joined(separator: "\n")
        entries.append(Entry(
            kind: kind, message: message,
            detail: det, time: Self.stamp))
        if entries.count > 20 {
            entries.removeFirst(entries.count - 20)
        }
        DiagLog.shared.log(.info,
            "ERRBADGE add \(kind) total=\(entries.count)")
    }
    func clear() {
        let n = entries.count
        entries.removeAll()
        panelOpen = false
        DiagLog.shared.log(.info, "ERRBADGE clear \(n)")
    }
}

/// 错误徽章呈现层（G8 上提）：原挂 EditorView 仅编辑
/// 页可见，现抽为独立视图挂应用根 ZStack——对位 Web
/// 徽章挂 App 根，首页/编辑页/设置族之上全可见（系
/// 统 sheet 盖其上，与 Web 模态层级口径可接受）。
/// 定位口径原样：右下 right 16、bottom = safe + 64、
/// 36×36 radius 18、ERROR 红底/仅 WARN 黄底、「!」
/// 12/700 + 计数 10/600；面板宽 min(320, 屏宽-32)、
/// 内容上限 280，头行标题 + 清除钮、条目倒序。
struct ErrBadgeOverlay: View {
    @ObservedObject private var badge = ErrBadge.shared
    @EnvironmentObject private var langStore: LangStore
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：根 ZStack 同宿面，与 ListView
    // 同式——下同各根宿主链面，不再逐处复述）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f10: CGFloat {
        FontFactory.scaledSize(10, style: .caption2)
    }
    private var f9: CGFloat {
        FontFactory.scaledSize(9, style: .caption2)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f11: CGFloat {
        FontFactory.scaledSize(11, style: .caption2)
    }
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottomTrailing) {
                VStack(alignment: .trailing, spacing: 8) {
                    if badge.panelOpen
                        && !badge.entries.isEmpty {
                        // 面板宽固定 320（Web .eb-panel
                        // 口径，J2-F28；不再随屏宽收缩）。
                        panel
                            .frame(width: 320)
                            .transition(.opacity)
                    }
                    if !badge.entries.isEmpty {
                        Button {
                            badge.panelOpen.toggle()
                            if badge.panelOpen {
                                DiagLog.shared.log(.trace,
                                    "ERRBADGE panel open "
                                    + "total=\(badge.entries.count)")
                            }
                        } label: {
                            HStack(spacing: 2) {
                                Text("!")
                                    .font(FontFactory.font(size: f12, weight: .bold))
                                Text(badge.entries.count > 99
                                    ? "99+"
                                    : "\(badge.entries.count)")
                                    .font(FontFactory.font(
                                        size: f10,
                                        weight: .bold))
                            }
                            .foregroundStyle(T.onAccent)
                            // 韧性（impl_dt_layout_resilience）：
                            // 计数文案随字号缩放，定尺寸 36 圆
                            // 在大字号下文案溢出圆面——改最小
                            // 尺寸 + 横内距的胶囊形态，默认档
                            // 逐值不变（内容宽 + 内距 ≤ 36 时
                            // 恒 36×36、Capsule 即原 18 圆角）。
                            .padding(.horizontal, 7)
                            .frame(minWidth: 36, minHeight: 36)
                            .background(
                                badge.hasError
                                    ? T.dangerBright
                                    : T.warning,
                                in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .transition(.opacity)
                    }
                }
                .padding(.trailing, 16)
                .padding(.bottom,
                         geo.safeAreaInsets.bottom + 64)
                .animation(.easeInOut(duration: 0.2),
                           value: badge.entries.count)
                .animation(.easeInOut(duration: 0.2),
                           value: badge.panelOpen)
            }
        }
        .allowsHitTesting(!badge.entries.isEmpty)
    }

    private var panel: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(badge.hasError
                     ? Lang.t("errbadge.title_error")
                     : Lang.t("errbadge.title_warn"))
                    .font(FontFactory.font(size: f13, weight: .bold))
                    // ERROR 标题色 = --color-danger-
                    // light（J2-F29）；徽章底与条目图标
                    // 仍用 dangerBright，不随此改。
                    .foregroundStyle(badge.hasError
                        ? T.dangerLight : T.warning)
                Spacer()
                Button(Lang.t("errbadge.clear")) {
                    badge.clear()
                }
                    .font(FontFactory.font(size: f11, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                    // 清除钮命中形（Web .eb-clear 口
                    // 径，J2-F30）：padding 2/6、radius
                    // 6、透明底。
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .contentShape(RoundedRectangle(
                        cornerRadius: 6))
            }
            .padding(.bottom, 10)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(
                        Array(badge.entries.reversed())
                    ) { e in
                        HStack(alignment: .top, spacing: 6) {
                            Image(systemName:
                                e.kind == "ERROR"
                                    ? Icons.xmarkOctagonFill
                                    : Icons.exclamationmarkTriangleFill)
                                .font(FontFactory.font(size: f14, weight: .regular))
                                .foregroundStyle(
                                    e.kind == "ERROR"
                                        ? T.dangerBright
                                        : T.warning)
                            VStack(alignment: .leading,
                                   spacing: 3) {
                                // 消息截 120 字（Web
                                // eb-entry-msg 同口径）。
                                Text(String(
                                    e.message.prefix(120)))
                                    .font(FontFactory.font(size: f12, weight: .bold))
                                    .foregroundStyle(
                                        T.textMain)
                                // meta 行（Web eb-
                                // entry-meta 的原生
                                // 形态）：完整时间串单
                                // 项（loc 字段已删——
                                // 见 Entry 注）。
                                Text(e.time)
                                .font(FontFactory.font(size: f10, weight: .regular))
                                .foregroundStyle(
                                    T.textSecondary)
                                // 堆栈块（Web eb-entry-
                                // stack：9 号等宽、次级
                                // 色、行高 1.4；批 K F5）。
                                if !e.detail.isEmpty {
                                    Text(e.detail)
                                        .font(.system(
                                            size: f9,
                                            design: .monospaced))
                                        .foregroundStyle(
                                            T.textSecondary)
                                        .lineSpacing(f9 * 0.4)
                                        .padding(.top, 1)
                                }
                            }
                        }
                        .padding(.vertical, 8)
                        .overlay(alignment: .bottom) {
                            Rectangle()
                                .fill(T.borderSoft)
                                .frame(height: 0.5)
                        }
                    }
                }
            }
            // 滚动区弹性占余高（J2-F28）：面板本体限
            // 高 360、整体内滚，不再写死 280。
        }
        .padding(14)
        .frame(maxHeight: 360)
        .overlayCard(radius: Radius.panelS)
    }
}

final class DiagLog: ObservableObject {
    static let shared = DiagLog()

    /// trace 档开关（默认关，偏好 diagTrace 持久）：
    /// 内存缓存 + 偏好播种，记行热路径只读缓存。
    /// Diag 页开关与桥远程开都经 setTraceEnabled。
    private(set) var traceEnabled: Bool =
        UserDefaults.standard.bool(forKey: "diagTrace")

    func setTraceEnabled(_ on: Bool) {
        traceEnabled = on
        UserDefaults.standard.set(on, forKey: "diagTrace")
        // 开关变更本身常开留痕：关档后仍能读出流水
        // 为何缺席（决策行不迁 trace）。
        log(.info, "DIAG trace \(on ? "on" : "off")")
    }

    /// 归档戳格式化（DiagLog 专用，固定 POSIX 口径）。
    /// 红线：DiagLog 必须零依赖（叶子）——不得引用
    /// Fmt/LangStore/Lang。0.9.43 真机点开闪退定因
    /// （.ips 2026-11-27）：LangStore.init 末行记
    /// Diag → loadIfNeeded 冻结旧日归档时经
    /// Fmt.fullStamp → Fmt.locale 回读尚在 init 中的
    /// LangStore.shared，dispatch_once 递归锁 SIGTRAP。
    /// 触发条件 = 诊断存量含往日条目（覆盖安装跨天）。
    /// verify [12] 断言本类体内无 Fmt./Lang. 引用。
    // 归档戳格式化器单例（fix_diag_page_perf）：
    // 原每次调用新建，冻结/加载路径按天数反复构
    // 造。配置逐项等价（POSIX locale + 固定格式），
    // 输出逐字不变；本类零依赖纪律不变（只用
    // Foundation 值类型，不回读任何单例）。
    private static let stampFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd HH:mm"
        return f
    }()

    static func diagStamp(_ ts: Double) -> String {
        stampFormatter.string(
            from: Date(timeIntervalSince1970: ts))
    }

    @Published var today: [DiagEntry] = []
    @Published var archives: [DiagArchive] = []
    private var loaded = false

    /// 存储格式版本（audit_diag_web_remnants_
    /// 20261204）：v1 = 无标记的旧格式（≤0.9.112
    /// 全部存量）——条目只有 ts/level/text、无写方
    /// 版本标，历代已退役记行（旧状态栏桥面/旧开
    /// 屏呈递/旧 PDF 生成面等）只能以存储形态留
    /// 在归档里、被现行诊断页原样展示。v2 起落盘
    /// 带标记文件；loadIfNeeded 解码存量前先验
    /// 标：无标/异标即一次性清存量（today +
    /// archives 两文件），并在新账首行记审计行
    /// （计数在行内），条目生命周期自此回归当天
    /// 环 + 按天冻结 + 60 帽的既有口径。标记与
    /// 日志同域（diag 隔离域），本类只用
    /// Foundation 文件面（叶子纪律不变）。
    static let storeFormatVersion = 2
    private var formatMarkerPath: String {
        dir + "/store-format.txt"
    }
    /// 格式门清存量的审计计数（today 条数 / 归
    /// 档份数 / 归档总条数）：清存在 loadIfNeeded
    /// 首段发生（today 环尚未就绪），计数暂存于
    /// 此、收口时落账后清。
    private var legacyPurgeAudit: (today: Int,
        archives: Int, entries: Int)?

    /// diag 隔离域目录（哨兵文件与热更新指令缓存同
    /// 域共用此真源：库坏时此域仍可读写）。纯路径计
    /// 算 + 建目录，不依赖任何其他单例（叶子纪律）。
    static func diagDirPath() -> String {
        let d = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask)[0]
            .appendingPathComponent("diag").path
        try? FileManager.default.createDirectory(
            atPath: d, withIntermediateDirectories: true)
        return d
    }

    private var dir: String { Self.diagDirPath() }
    private var todayPath: String { dir + "/today.json" }
    private var archivePath: String { dir + "/archives.json" }

    private func read<T: Decodable>(_ path: String) -> T? {
        guard let data = try? Data(
                contentsOf: URL(fileURLWithPath: path))
        else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    private func write<T: Encodable>(_ value: T, to path: String) {
        if let data = try? JSONEncoder().encode(value) {
            // 原子写（AUD-E-03）：.atomic = 同目录临
            // 时文件 + rename 替换，崩在写盘中旧文
            // 件完好（Diag 原为全家唯一非原子落盘
            // 面，哨兵/ops 缓存均已 .atomic）。
            try? data.write(to: URL(fileURLWithPath: path),
                            options: .atomic)
        }
    }

    /// 归档解码状态（audit_perf_data_20261130
    /// F6）：archives.json 全量解码旧形态在
    /// loadIfNeeded 里同步跑——本函数恒经记行
    /// 漏斗在主队列首行日志时触发，帽 60 天 ×
    /// 2000 条的整表解码压在冷启路径上。现
    /// today 仍同步解码（入环即需、≤2000 条），
    /// archives 改后台解码 + 落地合并；落地前
    /// archives 的一切变更/写出（freezeToday /
    /// applyAutodelete / persist）先经
    /// ensureArchivesLoaded 同步补完——persist
    /// 是 archives.json 唯一写出口，此纪律保
    /// 证未载入绝不写盘清档。本类全部变更本就
    /// 经主队列漏斗（log/logOnce/flushNow 跳
    /// 主队列），状态机只在主队列上推进、后台
    /// 只做纯解码，无竞态面。
    private enum ArchivesState {
        case pending, loading, ready
    }
    private var archivesState: ArchivesState = .pending
    /// 加载期由存量 today 冻结出的新归档：归档
    /// 未落地前暂存于此，落地时按新→旧合并。
    private var pendingFrozen: [DiagArchive] = []

    /// 旧格式存量一次性清理（格式门）：标记在位
    /// 且值 = 当前版本则无 op；否则先数存量（审
    /// 计行计数面，解码失败按 0 计），删 today/
    /// archives 两文件、写标记、暂存审计计数待
    /// loadIfNeeded 收口落账。删除后本次加载读
    /// 到的即空存量，后续冻结/落盘路径不变。
    private func purgeLegacyStoreIfNeeded() {
        let marker = try? String(
            contentsOfFile: formatMarkerPath,
            encoding: .utf8)
        if marker?.trimmingCharacters(
            in: .whitespacesAndNewlines)
            == "\(Self.storeFormatVersion)" { return }
        let oldToday: [DiagEntry] = read(todayPath) ?? []
        let oldArch: [DiagArchive] =
            read(archivePath) ?? []
        legacyPurgeAudit = (
            today: oldToday.count,
            archives: oldArch.count,
            entries: oldArch.reduce(0) {
                $0 + $1.entries.count })
        let fm = FileManager.default
        try? fm.removeItem(atPath: todayPath)
        try? fm.removeItem(atPath: archivePath)
        try? Data("\(Self.storeFormatVersion)".utf8)
            .write(to: URL(
                fileURLWithPath: formatMarkerPath),
                   options: .atomic)
    }

    func loadIfNeeded() {
        guard !loaded else { return }
        loaded = true
        // 格式门先于一切存量解码（见 storeFormat
        // Version 注）：旧格式存量在此一次性清毕，
        // 其后读到的存量恒为现行格式。
        purgeLegacyStoreIfNeeded()
        let stored: [DiagEntry] = read(todayPath) ?? []
        let todayKey = DiagEntry(
            ts: Date().timeIntervalSince1970, level: "info",
            text: "").dayKey
        let old = stored.filter { $0.dayKey != todayKey }
        today = stored.filter { $0.dayKey == todayKey }
        if !old.isEmpty {
            // 按天冻结（新→旧），落地后插到既有归
            // 档之前。归档戳 = 日志当天（组内最后
            // 一条的时刻），不用冻结时刻冒充（批
            // C 口径修正）。
            let days = Dictionary(grouping: old) { $0.dayKey }
            pendingFrozen = days.keys.sorted(by: >).map { day in
                let entries = (days[day] ?? [])
                    .sorted { $0.ts < $1.ts }
                return DiagArchive(
                    stamp: Self.diagStamp(
                        entries.last?.ts
                            ?? Date().timeIntervalSince1970),
                    entries: entries)
            }
        }
        startArchivesLoad()
        // 自动删除不在此处跑：其 archives 半须等
        // 落地（landArchives 内按开关补跑）；其
        // today 半对刚按天分好的今日条目恒无op
        // （条目皆当日、cutoff 在 30 天前）。
        // S9 延后：冻结/自动删除的数据结构变更在加载
        // 时完成，但合并写盘不再同步直写（冷启写放大
        // 且与开库抢 IO）——置脏标走延后 flush（2s 定
        // 时或 didLoad 后 Library 主动调用）。未及
        // flush 即崩溃时磁盘仍是旧结构，下次加载重演
        // 冻结/删除（派生自存量数据，幂等无损）。
        structuralDirty = true
        scheduleStructuralFlush()
        // 格式门审计落账：存量已清、today 环已按
        // （空）存量就绪，审计行入新账首行——清
        // 理本身在 Diag 账面留痕可审计（计数 =
        // 清理前存量实数）。入环经 log 本体漏斗
        // （loaded 已置真、appendEntry 的
        // loadIfNeeded 调用即返、不递归；与
        // landArchives 的截断记行同式），落盘随
        // 结构 flush 并行（structuralDirty 已置）。
        if let audit = legacyPurgeAudit {
            legacyPurgeAudit = nil
            DiagLog.shared.log(.warn,
                "DIAG store legacy purge today="
                + "\(audit.today) archives="
                + "\(audit.archives) entries="
                + "\(audit.entries) format=v"
                + "\(Self.storeFormatVersion)")
        }
    }

    /// 归档后台解码：只做读盘 + 解码（纯函数
    /// 面），落地合并回主队列推进。
    private func startArchivesLoad() {
        archivesState = .loading
        let path = archivePath
        DispatchQueue.global(qos: .utility).async {
            [weak self] in
            let archs: [DiagArchive] =
                self?.read(path) ?? []
            DispatchQueue.main.async { [weak self] in
                guard let self,
                      self.archivesState == .loading
                else { return }
                self.landArchives(archs)
            }
        }
    }

    /// 归档落地合并（主队列）：加载期冻结的新
    /// 归档在前（新→旧）、解码存量在后，60 天
    /// 截断留痕（G10，此处记行回入 appendEntry
    /// 时 loaded 已置 true、不递归）；自动删除
    /// 开启时在此补跑（其 ensure 已就绪、直接
    /// 走本体）。
    private func landArchives(_ decoded: [DiagArchive]) {
        archivesState = .ready
        let merged = pendingFrozen + decoded
        pendingFrozen = []
        if merged.count > 60 {
            DiagLog.shared.log(.warn,
                "DIAG archives truncated "
                + "dropped=\(merged.count - 60) keep=60")
        }
        archives = Array(merged.prefix(60))
        if UserDefaults.standard.bool(
            forKey: "diagAutodel") {
            applyAutodelete()
        }
    }

    /// 归档同步补完：变更/写出 archives 前调；
    /// 未就绪则当场同步解码并落地（跨午夜冻
    /// 结、设置页开关、结构 flush 写盘等低频
    /// 路径，短暂阻塞换正确性）。后台解码若在
    /// 途，其落地见 state 已 ready 自行丢弃。
    private func ensureArchivesLoaded() {
        guard archivesState != .ready else { return }
        let archs: [DiagArchive] = read(archivePath) ?? []
        landArchives(archs)
    }

    /// 结构性写盘延后（S9）：loadIfNeeded 的冻结合
    /// 并与 autodel 落盘统一经此出口。S13 guard 点：
    /// 指令点名 OpsStep.diagFreezePersist 时跳过本段
    /// 写盘并留痕。
    /// R3 真隔离（取代 R1 取舍）：落盘拆为分文件出
    /// 口——archives.json 只经本结构 flush 写、
    /// today.json 由记行节流写；结构脏未清期间记行
    /// 写一律并入结构 flush（双文件同写保持一致快
    /// 照，磁盘永不出现「today 已冻结、archives 未
    /// 冻结」的半态）。guard 跳过时脏标不清、两文
    /// 件都不再写：指令的停写真正生效，救援路径的
    /// Diag 写盘不可能绕过 guard 反噬启动；内存结
    /// 构不变，下次启动从磁盘存量重演冻结/删除
    /// （幂等无损）。
    private var structuralDirty = false
    private var structuralWork: DispatchWorkItem?
    private func scheduleStructuralFlush() {
        guard structuralWork == nil else { return }
        let work = DispatchWorkItem { [weak self] in
            self?.structuralWork = nil
            self?.flushStructuralPersist()
        }
        structuralWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 2, execute: work)
    }

    func flushStructuralPersist() {
        guard structuralDirty else { return }
        structuralWork?.cancel()
        structuralWork = nil
        // guard 判定在清脏之前（R3 真隔离）：被指
        // 令跳过时脏标保留，记行写继续并入本出口
        // 等待——不得像 R1 那样清脏后任由记行写把
        // 结构变更顺带写出。
        if OpsDirectives.cached().isDisabled(
            OpsStep.diagFreezePersist) {
            logOnce("ops-skip-diagfreeze", .info,
                    "OPS skip step="
                    + OpsStep.diagFreezePersist)
            return
        }
        structuralDirty = false
        persist()
    }

    /// 落盘串行队列（audit_full_20261129 G-13）：
    /// 记行写盘每节流窗在主线程全量编码 today 环
    /// （≤2000 条）+ 原子写，属周期性主线程卡顿
    /// 源。现记行出口改快照值传递 + 本队列后台串
    /// 行写；结构出口 persist() 与 flushNow 在
    /// 写/返回前先 drain 本队列——写序（先记行
    /// 后结构）与 flushNow 的同步耐久口径不变。
    private let persistQueue = DispatchQueue(
        label: "moment.diag.persist", qos: .utility)

    private func drainPersistQueue() {
        persistQueue.sync {}
    }

    /// 双文件同写（结构出口专用）：today 与
    /// archives 一起落盘，磁盘恒为一致快照。
    private func persist() {
        // 写出前归档必须已载入（F6）：本函数是
        // archives.json 唯一写出口，未落地即写
        // 会以空/半表覆写整档。
        ensureArchivesLoaded()
        drainPersistQueue()
        write(today, to: todayPath)
        write(archives, to: archivePath)
    }

    /// 记行出口：只写 today.json。archives 的唯一
    /// 写出口是结构 flush（guard 辖区）——这是 R3
    /// 真隔离的落点。
    private func persistToday() {
        let snapshot = today
        let path = todayPath
        persistQueue.async { [weak self] in
            self?.write(snapshot, to: path)
        }
    }

    /// 落盘节流（批 C，对 Web 1s 节流合并写口径）：
    /// 普通行 1s 内合并一写，error 行立即刷盘；结构
    /// 脏未清时不单独写 today（防半态落盘），并入
    /// 结构 flush：普通行催 2s 定时、error 行立即
    /// 催（guard 拦下时不写、脏标保留）。
    private var persistWork: DispatchWorkItem?
    private func schedulePersist(immediate: Bool) {
        if structuralDirty {
            if immediate {
                flushStructuralPersist()
            } else {
                scheduleStructuralFlush()
            }
            return
        }
        if immediate {
            persistWork?.cancel()
            persistWork = nil
            persistToday()
            return
        }
        guard persistWork == nil else { return }
        let work = DispatchWorkItem { [weak self] in
            self?.persistWork = nil
            self?.persistToday()
        }
        persistWork = work
        DispatchQueue.main.asyncAfter(
            deadline: .now() + 1, execute: work)
    }

    private func freezeToday() {
        guard !today.isEmpty else { return }
        // 插入归档前先补完载入（F6）：未落地时
        // archives 尚是空表，插入会被落地合并
        // 覆掉。
        ensureArchivesLoaded()
        // 戳 = 被冻结那天最后一条的时刻（日志当天）。
        let stamp = Self.diagStamp(
            today.map(\.ts).max()
                ?? Date().timeIntervalSince1970)
        archives.insert(
            DiagArchive(stamp: stamp, entries: today), at: 0)
        if archives.count > 60 {
            DiagLog.shared.log(.warn,
                "DIAG archives truncated "
                + "dropped=\(archives.count - 60) keep=60")
        }
        archives = Array(archives.prefix(60))
        today = []
        // 冻结是结构变更（R3）：置脏并催结构 flush，
        // 在它落盘前记行写并入等待（见 schedulePersist）。
        structuralDirty = true
        scheduleStructuralFlush()
    }

    /// 自动删除（Web 口径）：开启后日志超 30 天自动删除。
    func applyAutodelete() {
        guard UserDefaults.standard.bool(
            forKey: "diagAutodel") else { return }
        // 删除面含归档：未落地先补完（F6）。
        ensureArchivesLoaded()
        let cutoff = Date().timeIntervalSince1970
            - 30 * 86400
        // 删除量留痕（G10）：删了多少此前静默。
        let archBefore = archives.count
        let todayBefore = today.count
        archives.removeAll { arch in
            (arch.entries.last?.ts ?? 0) < cutoff
        }
        today.removeAll { $0.ts < cutoff }
        let da = archBefore - archives.count
        let dt = todayBefore - today.count
        if da > 0 || dt > 0 {
            DiagLog.shared.log(.info,
                "DIAG autodel removed archives=\(da) "
                + "entries=\(dt)")
            // 结构变更置脏（R3）：与加载期同口径经
            // 结构 flush 落盘（设置页开关触发亦然）。
            structuralDirty = true
            scheduleStructuralFlush()
        }
    }

    func log(_ level: DiagLevel, _ text: String) {
        if level == .trace && !traceEnabled { return }
        let entry = DiagEntry(
            ts: Date().timeIntervalSince1970,
            level: level.rawValue, text: text)
        let work = { [weak self] in
            guard let self else { return }
            self.appendEntry(entry)
        }
        if Thread.isMainThread { work() }
        else { DispatchQueue.main.async(execute: work) }
    }

    /// 立即刷盘（fix_consecutive_delete_crash）：
    /// 普通行走 1s 节流合并写——进程在节流窗内
    /// 死亡即丢行（2026-11-29 连删事故中第 4 篇
    /// 的 delete tap 行正因此缺失、删除链一度无
    /// 从稽考）。删除链的意图/落盘/定删/撤销行
    /// 记完后经本出口同步落盘；语义与
    /// schedulePersist(immediate:) 恒等（结构脏
    /// 未清时并入结构 flush、受其 guard 辖制）。
    func flushNow() {
        let work = { [weak self] in
            guard let self else { return }
            self.schedulePersist(immediate: true)
            // 同步耐久口径（G-13 改判后保持）：记
            // 行写已移后台队列，本调用点（删除链等
            // 破坏性变更前落盘）须等写实落才返回。
            self.drainPersistQueue()
        }
        if Thread.isMainThread { work() }
        else { DispatchQueue.main.async(execute: work) }
    }

    /// 入环主体（log 与 once 原语共用，防节流/冻结
    /// 逻辑两份分叉）。调用方须在主队列上。
    private func appendEntry(_ entry: DiagEntry) {
        loadIfNeeded()
        if let first = today.first,
           first.dayKey != entry.dayKey {
            freezeToday()
        }
        today.append(entry)
        // 当天环上限 2000（2026-11-28 用户裁定由 300
        // 扩容，Web diag.rs CAP 为源口径、双端同值由
        // verify [12] J12-2 与 verify_rustweb §20 双锁；
        // 定案 diag_reachback_attribution.md）。
        if today.count > 2000 {
            today.removeFirst(today.count - 2000)
        }
        schedulePersist(
            immediate: entry.level == DiagLevel.error.rawValue)
    }

    /// 去重打点原语（Web diag.rs log_once/log_err 口
    /// 径，G7）：进程级 seen 集（不落盘、随进程重启
    /// 清空），同 key 只记首行。判定与入环在同一主
    /// 队列工作闭包内，天然无竞态。key 纪律：必须是
    /// 模板串（可含有界标识如 id/查询词），禁止拼整
    /// 段用户正文。
    private var onceKeys: Set<String> = []

    func logOnce(_ key: String, _ level: DiagLevel,
                 _ text: String) {
        if level == .trace && !traceEnabled { return }
        let entry = DiagEntry(
            ts: Date().timeIntervalSince1970,
            level: level.rawValue, text: text)
        let work = { [weak self] in
            guard let self else { return }
            guard self.onceKeys.insert(key).inserted
            else { return }
            self.appendEntry(entry)
        }
        if Thread.isMainThread { work() }
        else { DispatchQueue.main.async(execute: work) }
    }

    /// 同文错误去重（Web log_err 口径）：key =
    /// "err:" + 全文，供图片加载失败等可刷屏的同文
    /// 错误改投，首行留痕、后续同文静默。
    func logErrorOnce(_ text: String) {
        logOnce("err:" + text, .error, text)
    }
}

/// 日志呈现过滤（只影响本页与视窗页，导出全量）。
/// G1 门槛制（Web 口径）：All/Info 全显、Warn 显
/// warn+error、Error 只显 error——原先精确匹配在
/// 选「警告」时藏掉全部 error 行，与排障直觉相反。
func diagFiltered(_ entries: [DiagEntry],
                  level: String) -> [DiagEntry] {
    func rank(_ l: String) -> Int {
        switch l {
        case "error": return 2
        case "warn": return 1
        case "trace": return -1
        default: return 0
        }
    }
    let minRank: Int
    switch level {
    case "warn": minRank = 1
    case "error": minRank = 2
    case "info": minRank = 0
    default: minRank = -1
    }
    return entries.filter { rank($0.level) >= minRank }
}

/// 横向流式 wrap 布局：子视图左起逐个排、超宽换
/// 行，行距/间距同 spacing。Layout 协议部署目标
/// 16.0 可用。（原 F8 历史归档胶囊的载体，胶囊流
/// 已随 feat_diag_archive_date_cards 退役；本布局
/// 暂留为通用原语 + verify 段界地标，见该报告留账。）
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize,
                      subviews: Subviews,
                      cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowH: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x + s.width > maxWidth, x > 0 {
                x = 0
                y += rowH + spacing
                rowH = 0
            }
            x += s.width + spacing
            rowH = max(rowH, s.height)
        }
        let w = maxWidth == .infinity ? x : maxWidth
        return CGSize(width: w, height: y + rowH)
    }

    func placeSubviews(in bounds: CGRect,
                       proposal: ProposedViewSize,
                       subviews: Subviews,
                       cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowH: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x + s.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += rowH + spacing
                rowH = 0
            }
            v.place(at: CGPoint(x: x, y: y),
                    proposal: ProposedViewSize(s))
            x += s.width + spacing
            rowH = max(rowH, s.height)
        }
    }
}

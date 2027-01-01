// 设置族共享面（扩展融合批）：原设置高级页
// 已删（诊断归其他组直达、权限归权限组、
// 天气归扩展插件段，旧路由零残留）；本文件承
// SetRow 行原子、设置二级页单一构造点与
// 设置族共享组件。目的地注册守红线
// （fix_settings_tap_dead）：body 直挂、
// item 单份表示，不经 ViewModifier 间接层。
import Foundation
import SwiftUI
import UIKit

struct SetRow: View {
    var title: String
    var meta: String? = nil
    /// 状态文本（2026-12-27 设置/扩展重构）：
    /// 类 iOS WiFi/蓝牙行尾状态词，右对齐于
    /// chevron 前；根页只留状态不留副标题
    /// 描述，meta 只供二级子页说明行。
    var status: String? = nil
    /// 状态胶囊（2026-12-28 插件可更新）：
    /// 红实心椭圆白字，nil 整胶囊不渲染
    /// 不占位；与 status 文本互斥使用。
    var statusBadge: String? = nil
    /// 警示后缀（B3/B4）：主 meta 保持 glass-label
    /// 色，仅后缀段着 warning 色、以空格续接。
    var warnSuffix: String? = nil
    /// 图标必填（272 批防漏配）：全消费方
    /// 核查仅扩展入口卡 4 行待 A 线补齐，
    /// 合入顺序 A 先 B 后；静态锁 CC334 守。
    /// 权限正式符号行传 glyph 并以 icon 占位
    /// 空串，呈现只认 glyph 单源。
    var icon: String
    var glyph: PermGlyph? = nil
    /// 图标分类色（图标令牌批）：默认 accent，
    /// 入口行按类别给 cat* 色，无框 row 档。
    var iconColor: Color? = nil
    /// 危险行（设置族批）：标题 danger 色，
    /// meta 恒为后果一句。
    var danger: Bool = false
    var chevron: Bool = true
    /// 宽屏左主右子选中态（拓展页状态优先批）：
    /// 当前子页入口行淡染底，单列恒 false。
    var selected: Bool = false
    var action: () -> Void
    // 字体代次观察 + hub 派生喂点（fix_home_font_
    // hub_follow：设置族同宿面，与 ListView 同式）。
    @ObservedObject private var fontHub = FontHub.shared
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    // 语义字体喂点（fix_dynamic_type_follow 沿革）。
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: IconToken.rowSpacing(
                scale: SubpageLayout.tier
                    .chromeScale)) {
                if let glyph {
                    PermGlyphIcon(glyph: glyph,
                                  colorOverride: iconColor)
                        .frame(width: IconToken.row
                            .slotSize(scale:
                                SubpageLayout.tier
                                    .chromeScale),
                               height: IconToken.row
                            .slotSize(scale:
                                SubpageLayout.tier
                                    .chromeScale))
                } else {
                    Image(systemName: icon)
                        .iconToken(.row,
                                   color: iconColor ?? T.accentFg)
                }
                // 标题→meta 盒距 6（M1）：Web
                // .item-left gap 4 + .set-row
                // .item-meta margin-top 2 合成。
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(FontFactory.font(size: f16, weight: .bold))
                        .foregroundStyle(danger
                            ? T.dangerFg : T.textMain)
                    if let meta {
                        // meta 色（C2）：Web .item-meta
                        // 经级联覆盖实际渲染 glass-label
                        // 色，两端统一走 T.glassLabel。
                        HStack(spacing: 0) {
                            Text(meta)
                                .foregroundStyle(T.glassLabel)
                            if status == nil,
                               let warnSuffix {
                                Text(" " + warnSuffix)
                                    .foregroundStyle(T.warning)
                            }
                        }
                        .font(FontFactory.font(size: f12, weight: .regular))
                    }
                }
                Spacer()
                if let status {
                    Text(status)
                        .font(FontFactory.font(
                            size: f12,
                            weight: .regular))
                        .foregroundStyle(
                            T.textSecondary)
                        .multilineTextAlignment(
                            .trailing)
                    if let warnSuffix {
                        Text(warnSuffix)
                            .font(FontFactory.font(
                                size: f12,
                                weight: .regular))
                            .foregroundStyle(
                                T.warning)
                            .multilineTextAlignment(
                                .trailing)
                    }
                }
                if let statusBadge {
                    Text(statusBadge)
                        .font(FontFactory.font(
                            size: f12,
                            weight: .bold))
                        .foregroundStyle(T.onAccent)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(T.updateBadgeBg,
                                    in: Capsule())
                        .fixedSize()
                }
                if selected {
                    Image(systemName:
                        Icons.checkmarkCircleFill)
                        .iconToken(.glyph,
                                   color: T.accentFg)
                } else if chevron {
                    RowChevron()
                }
            }
            .padding(.horizontal, 16
                     * SubpageLayout.tier.rowPadH)
            .padding(.vertical, 14
                     * SubpageLayout.tier.rowPadV)
            .background(selected
                ? T.accent.opacity(
                    T.capsuleTintOpacity)
                : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(RowPressStyle(radius: 0))
        .accessibilityAddTraits(selected
            ? [.isSelected] : [])
    }
}

// 设置二级页单一构造点（阶段二桥入口提升时自
// MomentSettings.swift 迁入本文件守 1000 行限；
// 构造单点与页序不变，桥页根直达同入此 switch）。
struct SettingsSubPage: View {
    let sub: SettingsView.Sub
    let library: Library
    var bridgeInitialStatus = false
    var onRoute: ((SettingsView.Sub) -> Void)? = nil

    var body: some View {
        switch sub {
        case .backup:
            BackupView(library: library)
        case .recycle:
            RecycleBinView(library: library)
        case .guide:
            UserGuideView(
                onOpenBridge: { onRoute?(.bridge) },
                onOpenBackup: { onRoute?(.backup) })
        case .language:
            LanguageView()
        case .visual:
            VisualView()
        case .permissions:
            PermissionsView(
                onOpenExtensions: {
                    onRoute?(.bridge) })
        case .bridge:
            BridgeSettingsView(
                initialSub: bridgeInitialStatus
                    ? .status : nil,
                onOpenPermissions: {
                    onRoute?(.permissions) })
        case .diag:
            // 设置面无诊断入口（2026-12-27）；
            // 本路由只供自检/截图场景直达应
            // 用筛选，产品入口在扩展后台任务
            // 面记录与诊断（.ext）。
            DiagView(library: library,
                     initialCategory: .app)
        }
    }
}

/// 跨面互链行单源（2026-12-28 用户裁定恢复
/// 互链）：整句认一键、链接段认目标面名键
/// 为句内子串（五语子串成立由锁守），链接段
/// accentFg+下划线+粗体可辨、整行成钮跳目标
/// 面；无 action（无路由上下文）退化纯文字
/// 同句不假链。权限页→扩展、扩展页→应用
/// 权限两消费方同认本组件。
struct CrossLinkLine: View {
    let line: String
    let link: String
    var action: (() -> Void)? = nil
    @ObservedObject private var fontHub =
        FontHub.shared
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var styled: AttributedString {
        var s = AttributedString(line)
        if let r = s.range(of: link) {
            s[r].foregroundColor = T.accentFg
            s[r].underlineStyle = .single
            s[r].font = FontFactory.font(
                size: f12, weight: .bold)
        }
        return s
    }
    var body: some View {
        if let action {
            Button {
                action()
            } label: {
                Text(styled)
                    .font(FontFactory.font(
                        size: f12, weight: .regular))
                    .foregroundStyle(T.glassLabel)
                    .multilineTextAlignment(.leading)
                    .frame(minHeight: 28,
                           alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(line)
        } else {
            Text(styled)
                .font(FontFactory.font(
                    size: f12, weight: .regular))
                .foregroundStyle(T.glassLabel)
        }
    }
}

// ── 设置族共享组件（设置族一致性批）：开关行/
// 空态卡/搜索框/toast/危险确认单源，各子页
// 禁自写同形。toast 成功 3s、错误 6s。
struct ToggleRow: View {
    var title: String
    var meta: String? = nil
    var icon: String? = nil
    var glyph: PermGlyph? = nil
    var iconColor: Color? = nil
    @Binding var isOn: Bool
    @ObservedObject private var fontHub = FontHub.shared
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    var body: some View {
        HStack(spacing: IconToken.rowSpacing(
            scale: SubpageLayout.tier.chromeScale)) {
            if let glyph {
                PermGlyphIcon(glyph: glyph,
                                  colorOverride: iconColor)
                    .frame(width: 28, height: 28)
            } else if let icon {
                Image(systemName: icon)
                    .iconToken(.row, color: iconColor ?? T.accentFg)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(FontFactory.font(
                        size: f16, weight: .bold))
                    .foregroundStyle(T.textMain)
                if let meta {
                    Text(meta)
                        .font(FontFactory.font(
                            size: f12, weight: .regular))
                        .foregroundStyle(T.glassLabel)
                }
            }
            Spacer()
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(T.switchOn)
                .accessibilityLabel(title)
        }
        .padding(.horizontal, 16
                 * SubpageLayout.tier.rowPadH)
        .padding(.vertical, 14
                 * SubpageLayout.tier.rowPadV)
    }
}

/// 空态卡单源：empty 档大图标 + 一句说明 +
/// 可选动作钮（文字钮热区 44）。
struct SettingsEmptyCard: View {
    var icon: String
    var text: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    @ObservedObject private var fontHub = FontHub.shared
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    private var f15: CGFloat {
        FontFactory.scaledSize(15, style: .subheadline)
    }
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .iconToken(.empty,
                           color: T.textSecondary)
            Text(text)
                .font(FontFactory.font(
                    size: f14, weight: .regular))
                .foregroundStyle(T.glassLabel)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(FontFactory.font(
                        size: f15, weight: .bold))
                    .foregroundStyle(T.accentFg)
                    .frame(minHeight: 44)
                    .bridgeHitTarget()
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .padding(.horizontal, 16)
        .glassCard(radius: Radius.panel)
    }
}

/// 搜索框单源（设置主页与指南目录共用）：
/// 放大镜 glyph 档 + 输入 + 清除钮 44 热区。
struct SettingsSearchField: View {
    var placeholder: String
    @Binding var text: String
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var fontHub = FontHub.shared
    private var f15: CGFloat {
        FontFactory.scaledSize(15, style: .subheadline)
    }
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: Icons.magnifyingglass)
                .iconToken(.glyph,
                           color: T.panelGlyphMuted)
            TextField(placeholder, text: $text)
                .font(FontFactory.font(
                    size: f15, weight: .regular))
                .foregroundStyle(T.textMain)
                .autocorrectionDisabled()
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName:
                        Icons.xmarkCircleFill)
                        .iconToken(.glyph,
                                   color: T.panelGlyphMuted)
                }
                .buttonStyle(.plain)
                .frame(minWidth: 44, minHeight: 44)
                .accessibilityLabel(
                    Lang.t("settings.search_clear"))
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 48)
        .glassCard(radius: Radius.panel)
    }
}

/// 设置族 toast 单源：成功勾/错误叹号分色，
/// 成功 3 秒、错误 6 秒自动收（计时在修饰器）。
// 全宽 toast 条（Web .backup-toast 同口径单源）。
struct SettingsToast: Identifiable, Equatable {
    let id = UUID()
    var text: String
    var isError: Bool
}

extension View {
    func settingsToast(
        _ toast: Binding<SettingsToast?>
    ) -> some View {
        modifier(SettingsToastModifier(toast: toast))
    }
}

private struct SettingsToastModifier: ViewModifier {
    @Binding var toast: SettingsToast?
    @ObservedObject private var fontHub = FontHub.shared
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let toast {
                    HStack(spacing: 10) {
                        Image(systemName: toast.isError
                            ? Icons
                                .exclamationmarkCircleFill
                            : Icons.checkmarkCircleFill)
                            .iconToken(.glyph, color:
                                toast.isError
                                ? T.dangerFg : T.success)
                        Text(toast.text)
                            .font(FontFactory.font(
                                size: f14,
                                weight: .regular))
                            .foregroundStyle(T.textMain)
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .glassCard(radius: Radius.panel)
                    .padding(.horizontal, 16)
                    // 根 ZStack 底即 safe 底，前提式平 16。
                    .padding(.bottom, 16)
                    .transition(.move(edge: .bottom)
                        .combined(with: .opacity))
                }
            }
            .animation(.easeOut(duration: 0.2),
                       value: toast?.id)
            .task(id: toast?.id) {
                guard let toast else { return }
                let secs = toast.isError ? 6.0 : 3.0
                try? await Task.sleep(
                    nanoseconds: UInt64(secs * 1e9))
                if self.toast?.id == toast.id {
                    self.toast = nil
                }
            }
    }
}

// ── 日志分类（2026-12-27 四条；分期二骨
// 架化）：同一日志引擎，分类改声明表单
// 源——每行 {id,titleKey,判据类型,level
// 集}，与 Web diag.rs CATEGORY_TABLE 同
// 表同序（锁 [352] 对账）；主页分类项、
// 今日摘要与日志预览全认表，新增分类只
// 加表行（+五语文案）不改渲染/筛选/摘要
// 逻辑。判据类型：all 全量、app 非扩展
// 面、ext 扩展面、levels 认 level 集
// （警告含 error、错误只认 error，与 Web
// line_in_category 同口径）；只滤呈现，
// 导出恒全量，预览页不自持筛选。
enum DiagCategoryKind: Hashable {
    case all, app, ext, levels
}

struct DiagCategoryRow: Hashable {
    let id: String
    let titleKey: String
    let kind: DiagCategoryKind
    let levels: [String]
}

let diagCategoryTable: [DiagCategoryRow] = [
    .init(id: "all", titleKey: "diag.level_all",
          kind: .all, levels: []),
    .init(id: "app", titleKey: "diag.filter_app",
          kind: .app, levels: []),
    .init(id: "ext", titleKey: "diag.filter_ext",
          kind: .ext, levels: []),
    .init(id: "warn", titleKey: "diag.level_warn",
          kind: .levels,
          levels: ["warn", "error"]),
    .init(id: "error",
          titleKey: "diag.level_error",
          kind: .levels, levels: ["error"]),
]

/// 分类值 = 表行引用：rawValue/title/判据
/// 全认行，allCases 认表序；具名值只作入
/// 口面种子（.all/.app/.ext），认 id 查表。
struct DiagLogCategory: Hashable {
    let row: DiagCategoryRow
    var rawValue: String { row.id }
    var title: String { Lang.t(row.titleKey) }
    var kind: DiagCategoryKind { row.kind }
    static var allCases: [DiagLogCategory] {
        diagCategoryTable.map {
            DiagLogCategory(row: $0) }
    }
    init(row: DiagCategoryRow) { self.row = row }
    init?(rawValue: String) {
        guard let r = diagCategoryTable
            .first(where: { $0.id == rawValue })
        else { return nil }
        row = r
    }
    private static func named(
        _ id: String) -> DiagLogCategory {
        // 表内具名行恒在（锁 [352] 对账五行）。
        DiagLogCategory(rawValue: id)!
    }
    static let all = named("all")
    static let app = named("app")
    static let ext = named("ext")
    static let warn = named("warn")
    static let error = named("error")
}

/// 来源面 src= 令牌提取（无则 nil）：认
/// 末位「 src=」（与 Web diag.rs rfind 同
/// 口径），正文内嵌 src= 字面不抢判。
func diagSrc(_ e: DiagEntry) -> String? {
    let r = e.text.range(of: " src=",
                         options: .backwards)
        ?? (e.text.hasPrefix("src=")
            ? e.text.range(of: "src=") : nil)
    guard let r else { return nil }
    let tail = e.text[r.upperBound...]
    let token = tail.prefix {
        $0.isLetter || $0.isNumber
            || $0 == "-" || $0 == "_"
    }
    return token.isEmpty ? nil : String(token)
}

/// 扩展面判据表邻单源（紧邻分类表，双端
/// 同值，Web diag.rs EXT_* 镜像，锁 [352]
/// 对账）：行首族
/// BRIDGE/BRIDGEOPS/PLUGIN/OPS/QUEUE/
/// INTENT 优先（带应用 src 亦归扩展），
/// 否则 src 认 bridge/plugin/queue/intent/
/// relay 前缀或 ops/continued/liveops 精
/// 确值（ops-rescue 救援行归应用不误入）；
/// 其余（含无 src 存量行）归应用面。
let diagExtTags = ["BRIDGE", "BRIDGEOPS",
    "PLUGIN", "OPS", "QUEUE", "INTENT"]
let diagExtSrcPrefixes = ["bridge", "plugin",
    "queue", "intent", "relay"]
let diagExtSrcExact = ["ops", "continued",
    "liveops"]
func diagIsExt(_ e: DiagEntry) -> Bool {
    if diagExtTags.contains(where: {
        e.text == $0
            || e.text.hasPrefix($0 + " ")
    }) { return true }
    guard let src = diagSrc(e) else {
        return false
    }
    return diagExtSrcPrefixes.contains {
        src.hasPrefix($0)
    } || diagExtSrcExact.contains(src)
}

/// 筛选解释器：只认表行判据类型与 level
/// 集，新分类加行即生效、不改此逻辑。
func diagCategoryFiltered(
    _ entries: [DiagEntry],
    category: DiagLogCategory) -> [DiagEntry] {
    switch category.kind {
    case .all: return entries
    case .app: return entries.filter {
        !diagIsExt($0) }
    case .ext: return entries.filter(diagIsExt)
    case .levels: return entries.filter {
        category.row.levels.contains($0.level) }
    }
}

/// 今日摘要单分类账：数量 + 最近一条，
/// 与预览行集同认 diagCategoryFiltered。
struct DiagCategorySummary {
    let category: DiagLogCategory
    let count: Int
    let latest: DiagEntry?
}

/// 摘要派生单点：选 all 判据行出其余表
/// 行分类账（表序），选单分类只出该分类
/// 账，不串其他分类。
func diagCategorySummaries(
    _ entries: [DiagEntry],
    selected: DiagLogCategory)
    -> [DiagCategorySummary] {
    let cats: [DiagLogCategory] =
        selected.kind == .all
        ? DiagLogCategory.allCases.filter {
            $0.kind != .all }
        : [selected]
    return cats.map { cat in
        let rows = diagCategoryFiltered(
            entries, category: cat)
        return DiagCategorySummary(
            category: cat, count: rows.count,
            latest: rows.last)
    }
}

/// 回收站副标题：自动清理状态常显（开关
/// 认 Library.recycleAutopurgeEnabled 单
/// 源），待删计数非空时续接。
func settingsRecycleMeta(
    _ library: Library) -> String {
    var m = Lang.t("recycle.autopurge")
        + " · " + Lang.t(
            library.recycleAutopurgeEnabled
                ? "perm.status_on"
                : "perm.status_off_word")
    if !library.pendingDeletions.isEmpty {
        m += " · \(library.pendingDeletions.count)"
    }
    return m
}

/// 存储占用：附件实占（attachmentSizesJson
/// 只读长度单源）+ 笔记载荷字节；库未开时
/// 附件面记 0、篇数照显，不造假总量。
func settingsStorageMeta(
    _ library: Library) -> String {
    var bytes = library.memos.reduce(0) {
        $0 + ((try? JSONSerialization.data(
            withJSONObject: $1.raw))?.count ?? 0)
    }
    if let json = library.attachmentSizesJson(),
       let data = json.data(using: .utf8),
       let obj = try? JSONSerialization
           .jsonObject(with: data)
           as? [String: NSNumber] {
        bytes += obj.values.reduce(0) {
            $0 + $1.intValue
        }
    }
    return Lang.tf("settings.storage_usage_sub",
        ["size": ExportFormat.bytes(bytes),
         "n": "\(library.memos.count)"])
}


/// 联系行（线 AH，用户裁定 B）：双列时上下叠（标签
/// 上、邮箱下、完整不截断），单列横排逐值不变；形态
/// 只读 settingsContactStacked 令牌，纵距 6 同 M1。
struct SettingsContactRow: View {
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var fontHub = FontHub.shared
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var f13_6: CGFloat {
        FontFactory.scaledSize(13.6, style: .footnote)
    }
    var body: some View {
    Group {
        if SubpageLayout.tier.settingsContactStacked {
            VStack(alignment: .leading, spacing: 6) {
                contactLabel
                contactEmail
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack {
                contactLabel
                Spacer()
                contactEmail
            }
        }
    }
    .padding(.horizontal, 16 * SubpageLayout.tier.rowPadH)
    .padding(.vertical, 14 * SubpageLayout.tier.rowPadV)
    .onAppear { logContactDecision() }
    .onChange(of: SubpageLayout.tier.settingsContactStacked) {
        logContactDecision()
    }
}

private var contactLabel: some View {
    HStack(spacing: IconToken.rowSpacing(
        scale: SubpageLayout.tier.chromeScale)) {
        Image(systemName: Icons.envelope)
            .iconToken(.row, color: T.iconConnect)
        Text(Lang.t("settings.contact"))
            .font(FontFactory.font(
                size: f16, weight: .bold))
            .foregroundStyle(T.textMain)
    }
}

private var contactEmail: some View {
    // 值字号（M7）：Web 关于行内联 0.85rem ≈ 13.6。
    Text("overcanopies@gmail.com")
        .font(FontFactory.font(size: f13_6, weight: .regular))
        .foregroundStyle(T.textSecondary)
        .lineLimit(1)
}

/// 联系行决策行（L1，线 AH）：邮箱/标签内在宽经
/// FontFactory 单点量测，可用宽认列宽令牌派生（双列
/// 列宽=(可用宽−28)/2、卡垫 32×rowPadH，横排再扣
/// 标签宽+8）；trunc=1 即截断，景认 stacked+trunc=0。
private func logContactDecision() {
    let tier = SubpageLayout.tier
    let stacked = tier.settingsContactStacked
    let usable = tier.usableContentWidth(.wide)
    let colW = tier.settingsTwoColumn
        ? (usable - 28) / 2 : usable
    let inner = colW - 32 * tier.rowPadH
    let emailW = ("overcanopies@gmail.com"
        as NSString).size(withAttributes: [
            .font: FontFactory.baseFont(
                size: f13_6)]).width
    let labelW = (Lang.t("settings.contact")
        as NSString).size(withAttributes: [
            .font: FontFactory.baseFont(
                size: f16, weight: .bold)]).width
    let avail = stacked
        ? inner : inner - labelW - 8
    let trunc = emailW > avail + 0.5 ? 1 : 0
    DiagLog.shared.log(.info,
        "SETTINGS contact form="
        + (stacked ? "stacked" : "inline")
        + " emailW=\(Int(emailW.rounded()))"
        + " avail=\(Int(avail.rounded()))"
        + " trunc=\(trunc)"
        + " twoCol=\(tier.settingsTwoColumn ? 1 : 0)"
        + " src=settings")
}


}

/// 版本号行（2026-12-27：「关于」改版本
/// 号项，标题版本号 + 版本值状态文本）。
struct SettingsVersionRow: View {
    @EnvironmentObject private var langStore: LangStore
    @ObservedObject private var fontHub = FontHub.shared
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var f14: CGFloat {
        FontFactory.scaledSize(14, style: .body)
    }
    var body: some View {
    HStack(spacing: IconToken
        .rowSpacing(scale:
            SubpageLayout.tier
                .chromeScale)) {
        Image(systemName:
            Icons.infoCircle)
            .iconToken(.row,
                color: T.iconDiag)
        Text(Lang.t("settings.version"))
            .font(FontFactory.font(size: f16, weight: .bold))
            .foregroundStyle(T.textMain)
        Spacer()
        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "")
            .font(FontFactory.font(size: f14, weight: .regular))
            .foregroundStyle(T.textSecondary)
    }
    .padding(.horizontal, 16
             * SubpageLayout.tier
                 .rowPadH)
    .padding(.vertical, 14
             * SubpageLayout.tier
                 .rowPadV)
}
}

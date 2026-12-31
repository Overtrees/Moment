// 卡片块视图（上帝文件拆分第二轮二次拆分自
// MomentBlockViews.swift 迁出，纯搬移零行为变更）。
// CardBlockView 整段迁出。
import Foundation
import SwiftUI
import UIKit

struct CardBlockView: View {
    @ObservedObject var block: BlockState
    @ObservedObject var editor: EditorModel
    // 语言观察（fix_i18n_live_refresh，[197]）。
    @EnvironmentObject private var langStore: LangStore
    @Environment(\.openURL) private var openURL
    // M30：减弱动态效果时骨架不脉冲（恒常态）。
    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion
    @StateObject private var pulse = PulseState()

    final class PulseState: ObservableObject {
        @Published var on = false
    }

    var library: Library { editor.library }

    // 卡数据在 node 顶层 url + meta{title,subtitle,cover,
    // source}（core 口径）；attrs 读法只对旧形兜底。
    var meta: [String: Any] {
        block.node["meta"] as? [String: Any] ?? [:]
    }
    var cardURL: String {
        (block.node["url"] as? String) ?? ""
    }
    var status: String {
        block.node["status"] as? String ?? ""
    }
    var isMusic: Bool { block.type == "musicCard" }
    var title: String { meta["title"] as? String ?? "" }
    var cover: String {
        let c = (meta["cover"] as? String)
            ?? (meta["image"] as? String) ?? ""
        if c.hasPrefix("data:") { return c }
        let raw = EditorModel.extractCardURL(c) ?? ""
        // QQ 音乐封面升分辨率（Web proxy_img 同口
        // 径、构成单点 CardCoverURL.upgradeQQ）：
        // /meta 回的 T002R300x300 直用在 2.4:1 整
        // 宽封面盒上约 3.6 倍放大而糊，尺寸段升
        // 800 与 Web 逐字节同果（fix_qq_music_
        // cover_blur）；非 QQ 形态逐字节不变。
        let u = CardCoverURL.upgradeQQ(raw)
        // mzstatic 封面归一（Web proxy_img 同口径、
        // 构成单点 CardCoverURL.normalizeMzstatic）：
        // Apple 的 og 图是 1200x630wp 垫图画布、艺
        // 术图只占中心（他平台为紧图、独 Apple 中
        // 招）；旧内联正则只认 bb 形、wp 形漏归一
        // 而居中留白（fix_music_cover_strip），现
        // wp/bb 双形同归 600x600bb 紧方图再满幅裁切。
        return CardCoverURL.normalizeMzstatic(u)
    }
    var host: String {
        guard let u = URL(string: cardURL),
              let h = u.host else { return "" }
        return h.hasPrefix("www.") ? String(h.dropFirst(4)) : h
    }

    var body: some View {
        // 面型判别收口 CardFace.derive 单点（补丁
        // 债偿还批二 A-2）：本 switch 只按面型选
        // 子视图，判别序不在此重写（旧 if 链与拾
        // 起面派生各持一份判据的形态已退役）。
        Group {
            switch block.cardFace {
            case .fileRow:
                // 带 fileId 的音乐卡 = 音频附件，走文件行。
                fileRow
            case .skeleton:
                skeleton
            case .errorCard:
                errorCard
            case .inputPill:
                // input 胶囊（Web 状态机同位：标题判
                // 定之前；批 K F7——此前无此分支，
                // input 态音乐块整块隐形）。行分发已
                // 先行把 input 态送 MusicPillView，本
                // 支为卡视图本体被直达时的同面兜底。
                inputPill
            case .readyCard:
                readyCard
            case .errCard:
                errCard
            case .urlPill:
                urlPill
            case .emptyPill:
                // 空态胶囊（Web 状态机末支；批 K
                // F7——此前落 EmptyView 整块隐形）。
                // 此支只达音乐卡（链接卡已被 errCard
                // 截走、有 URL 已被 urlPill 截走）。
                emptyPill
            case .singleImage, .plainNote:
                // 附件专属面型，音乐/链接卡派生不达。
                EmptyView()
            }
        }
    }

    // ── ready 卡（cardLayout v1 令牌驱动；默认
    // top+2.4+tail+l+regular+neutral 与旧面逐
    // 像素同构，插件声明才变体） ─────────────
    private var tokens: CardLayoutTokens {
        CardLayoutSchema.active(
            cardType: block.type, host: host)
    }
    private var cardRadius: CGFloat {
        switch tokens.radius {
        case "s": return Radius.mdImage
        case "m": return Radius.cardS
        default: return Radius.cardL
        }
    }
    private var padH: CGFloat {
        switch tokens.density {
        case "compact": return 10
        case "roomy": return 18
        default: return 14
        }
    }
    private var padB: CGFloat {
        switch tokens.density {
        case "compact": return 8
        case "roomy": return 16
        default: return 12
        }
    }

    // 接缝线只挂 top 布局图/文交界（DV90）：
    // row 封面侧置、overlay 文压图上，均无图下
    // 文区，bottomSeam 恒假；与顶角取舍解耦，
    // 不再借 topCorners 代判接缝。
    @ViewBuilder
    private func coverView(
        ratio: CGFloat, topCorners: Bool,
        bottomSeam: Bool
    ) -> some View {
        GeometryReader { geo in
            ItemImageView(fileId: nil,
                          urlString: cover,
                          library: library,
                          anchorScope: "link",
                          bottomSeam: bottomSeam)
                .frame(width: geo.size.width,
                       height: geo.size.height)
        }
        .aspectRatio(ratio, contentMode: .fill)
        .frame(maxWidth: .infinity)
        .clipShape(CornerRect(
            tl: topCorners ? cardRadius : 0,
            tr: topCorners ? cardRadius : 0))
        .background(T.contentBg)
        .overlay(alignment: .topLeading) {
            if tokens.source == "badge" {
                // row 小封面（宽 96）认紧凑档：
                // 全形胶囊（图标+圆点+文本约
                // 83–107）装不下长来源名，纯
                // 文本档不换行截断（预览 64
                // 小封面同档，2026-12-31）。
                GeometryReader { geo in
                    sourceBadge(
                        compact: tokens.layout
                            == "row",
                        maxWidth: max(
                            geo.size.width - 16, 0))
                        .padding(8)
                }
            }
        }
    }

    private func textBlock(
        onDark: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(FontFactory.font(size: f14, weight: .bold))
                .foregroundStyle(onDark ? T.onAccent : T.textMain)
                .lineSpacing(f14 * 0.4)
                .lineLimit(2)
            if !subtitleText.isEmpty {
                Text(subtitleText)
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(onDark
                        ? T.onAccent.opacity(0.8)
                        : T.textSecondary)
                    .lineSpacing(f12 * 0.3)
                    .lineLimit(2)
                    .padding(.top, 3)
            }
            if tokens.source == "tail" {
                sourceRow
                    .foregroundStyle(onDark
                        ? T.onAccent.opacity(0.8)
                        : (tokens.tone == "platform"
                           ? T.accent : T.textSecondary))
                    // 无副题间距协调：标题-来源
                    // 4→7，避免来源贴标题（有副
                    // 题时副题-来源仍 4）。
                    .padding(.top,
                        subtitleText.isEmpty ? 7 : 4)
            }
        }
    }

    private var readyCard: some View {
        Group {
            switch tokens.layout {
            case "row" where !cover.isEmpty:
                // 无副题横排文区垂直居中对封面，
                // 不顶对齐留下方大空。
                HStack(alignment: subtitleText.isEmpty
                    ? .center : .top, spacing: 12) {
                    coverView(ratio: tokens.ratioValue,
                              topCorners: false,
                              bottomSeam: false)
                        .frame(width: 96)
                        .clipShape(RoundedRectangle(
                            cornerRadius: Radius.mdImage))
                    textBlock(onDark: tokens.tone == "dark")
                        .frame(maxWidth: .infinity,
                               alignment: .leading)
                }
                .padding(padH)
            case "compact":
                textBlock(onDark: tokens.tone == "dark")
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
                    .padding(.horizontal, padH)
                    .padding(.top, 10)
                    .padding(.bottom, padB)
            case "overlay" where !cover.isEmpty:
                ZStack(alignment: .bottomLeading) {
                    coverView(ratio: tokens.ratioValue,
                              topCorners: true,
                              bottomSeam: false)
                    LinearGradient(
                        colors: [.clear,
                                 .black.opacity(0.65)],
                        startPoint: .center,
                        endPoint: .bottom)
                    textBlock(onDark: true)
                        .padding(.horizontal, padH)
                        .padding(.bottom, padB)
                }
            default: // top（默认骨架）
                VStack(alignment: .leading, spacing: 0) {
                    if !cover.isEmpty {
                        coverView(ratio: tokens.ratioValue,
                                  topCorners: true,
                                  bottomSeam: true)
                    }
                    textBlock(onDark: tokens.tone == "dark")
                        .padding(.horizontal, padH)
                        // 无副题顶图上距 6→10 与下距
                        // padB 协调（有副题保持 6）。
                        .padding(.top, cover.isEmpty
                            || subtitleText.isEmpty
                            ? 10 : 6)
                        .padding(.bottom, padB)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentCard(radius: cardRadius)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .onTapGesture { openCard() }
    }

    private var subtitleText: String {
        // 副标题只认 meta.subtitle（Web 口径，description
        // 不兜底）；哔哩哔哩链接卡不显示副标题。
        let s = meta["subtitle"] as? String ?? ""
        if !isMusic, isBilibili { return "" }
        // 副题只认作者昵称：存量卡平台名副题与来源
        // 行重复，不显（[436] 裁定；platformSubs
        // 派生自 CardPlatform 注册表 sourceNames，
        // 与来源同文去重认 displaySubtitle 单点）。
        let platformSubs = CardPlatform.platformSubtitles
        if platformSubs.contains(s) { return "" }
        return CardPlatform.displaySubtitle(
            subtitle: s, source: sourceText)
    }

    /// 哔哩哔哩判定（Web is_bilibili 全式，批 K
    /// F10）：所示来源 == 哔哩哔哩，或 type=video
    /// 且 URL 平台为 bilibili（注册表 host 后缀
    /// 判定，旧 bilibili/b23.tv 子串退役）——此前
    /// 只判来源，来源为空、host 兜底 b23.tv 的视
    /// 频卡会多显一行副标题。sourceText 与 Web
    /// shown_source 同链（source→siteName→host）。
    private var isBilibili: Bool {
        if sourceText == "哔哩哔哩" { return true }
        guard (meta["type"] as? String) == "video"
        else { return false }
        return CardPlatform.platform(forURL: cardURL)?
            .id == "bilibili"
    }

    private var sourceText: String {
        if isMusic {
            let s = meta["source"] as? String ?? ""
            return s.isEmpty ? Lang.t("media.music") : s
        }
        let s = (meta["source"] as? String)
            ?? (meta["siteName"] as? String) ?? ""
        return s.isEmpty ? host : s
    }

    private var sourceIcon: String {
        if isMusic { return Icons.musicNote }
        switch meta["type"] as? String {
        case "music": return Icons.musicNote
        case "video": return Icons.playRectangle
        default: return Icons.link
        }
    }

    /// 来源角标胶囊（2026-12-31 真机判读根治）：
    /// 宽度随来源文本自适应（旧形态复用带
    /// Spacer 的 sourceRow 撑满全宽成条）；前景
    /// 恒白不认次级色（旧形态内层 textSecondary
    /// 覆盖外层 onAccent、压亮封面不可读）；底
    /// 衬深玻璃 0.55+白描边+投影，亮/暗封面
    /// 与深浅主题下对比恒定。Web editor.css 与
    /// 导出 CSS 同值。
    private func sourceBadge(
        compact: Bool, maxWidth: CGFloat
    ) -> some View {
        // 内距令牌（三面同值）：全形定高
        // 24 = 内容行 14 + 上下各 5、左右
        // 各 10、图标定宽 14、间距 4。紧凑
        // 档（小封面）纯文本：类型图标已由
        // 封面圆徽章表达不重复，定高 22 =
        // 14 + 上下各 4、左右各 7；文本
        // 单行截断不换行，宽上限认封面宽
        // 减边距，长来源名不挤压不溢出
        // （2026-12-31 预览小封面真机图：
        // 全形胶囊在 64 封面内换行挤压并
        // 与圆徽章重叠）。
        HStack(spacing: 4) {
            if !compact {
                Image(systemName: sourceIcon)
                    .font(FontFactory.font(
                        size: f12,
                        weight: .semibold))
                    .frame(width: 14, height: 14)
                Circle()
                    .fill(.white.opacity(0.6))
                    .frame(width: 3, height: 3)
            }
            Text(sourceText)
                .font(FontFactory.font(size: f11,
                                       weight: .semibold))
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(height: 14)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, compact ? 7 : 10)
        .padding(.vertical, compact ? 4 : 5)
        .background(.black.opacity(0.55),
                    in: Capsule())
        .overlay(Capsule().strokeBorder(
            .white.opacity(0.18), lineWidth: 0.5))
        .shadow(color: .black.opacity(0.18),
                radius: 5, y: 2)
        .frame(maxWidth: maxWidth,
               alignment: .leading)
    }

    private var sourceRow: some View {
        HStack(spacing: 5) {
            Image(systemName: sourceIcon)
                .font(FontFactory.font(size: f12, weight: .regular))
            Circle()
                .fill(T.textSecondary.opacity(0.4))
                .frame(width: 3, height: 3)
            Text(sourceText)
                .font(FontFactory.font(size: f11, weight: .regular))
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .foregroundStyle(T.textSecondary)
    }

    // ── 卡重试钮单点（音乐 error 卡与链接 err 卡
    // 共用同一写者：置 loading→保存→公共解析链；
    // 旧形态只音乐面有钮、链接 error 面无入口，
    // 占位判 error 后永挂无重试，不对称根治）。
    private var retryButton: some View {
        Button {
            var n = block.node
            n["status"] = "loading"
            block.node = n
            block.nodeVersion += 1
            editor.scheduleSave()
            editor.startResolveCard(block)
        } label: {
            Text(Lang.t("media.retry"))
                .font(FontFactory.font(size: f13, weight: .bold))
                .foregroundStyle(T.accentFg)
                .padding(.horizontal, 12)
                .frame(minHeight: 44)
                .background(T.fillHoverStrong,
                            in: Capsule())
        }
        .buttonStyle(.plain)
    }

    // ── link-card 无可用标题 err 卡（Web 口径） ───
    // error 态并列重试钮（认 retryButton 单点）；
    // loading 恒走骨架面不落本面（CardFace 派
    // 生），无状态只显卡面不给钮。文区自成点按
    // 开链面、钮独立，不再整卡 combine 吞钮。
    private var errCard: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 0) {
                Text(host.isEmpty ? cardURL : host)
                    .font(FontFactory.font(size: f14, weight: .bold))
                    .foregroundStyle(T.textMain)
                    .lineLimit(2)
                HStack(spacing: 5) {
                    Image(systemName: Icons.link)
                        .font(FontFactory.font(size: f12, weight: .regular))
                    Circle()
                        .fill(T.textSecondary.opacity(0.4))
                        .frame(width: 3, height: 3)
                    Text(cardURL)
                        .font(FontFactory.font(size: f11, weight: .regular))
                        .lineLimit(1)
                    Spacer(minLength: 0)
                }
                .foregroundStyle(T.textSecondary)
                .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .onTapGesture { openCard() }
            if status == "error", !cardURL.isEmpty {
                retryButton
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentCard(radius: Radius.cardL)
    }

    // ── loading 骨架（音乐恒、链接无可用标题时；
    // 封面 + 三行，整体脉冲，面型认 CardFace） ──
    private var skeleton: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 骨架封面子面按位取角（贴顶只圆上角、
            // 交界直角，内角规矩）。封面 = 图区
            // 占位面、随卡面变量（fix_card_
            // skeleton_face_color 改判
            // T.contentBg）；下方三行为字形占位
            // （面上的线条、非面本身）保留
            // T.borderSoft——与面同色则骨架不
            // 可见，定性见该批报告。
            CornerRect(tl: Radius.cardL, tr: Radius.cardL)
                .fill(T.contentBg)
                // 宽锚定与 ready 封面同构造（fix_
                // music_cover_strip）：.fit 在有限
                // 高提案下按高收缩、骨架封面窄于
                // 卡面同病，.fill + 满宽恒满卡宽。
                .aspectRatio(2.4, contentMode: .fill)
                .frame(maxWidth: .infinity)
                // 接缝分割线（fix_card_zone_
                // divider）：骨架封面（图区占
                // 位面）与下方字形线条区同卡
                // 面无界——封面底缘（既有接
                // 缝裁切点）恒挂发丝线、供色
                // T.borderSoft 单点（与三线
                // 同令牌，SK89-5 计数随本批
                // 改判 3→4）。
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(T.borderSoft)
                        .frame(height: 0.5)
                }
            GeometryReader { geo in
                VStack(alignment: .leading, spacing: 8) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(T.borderSoft)
                        .frame(width: geo.size.width * 0.75,
                               height: 12)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(T.borderSoft)
                        .frame(width: geo.size.width * 0.50,
                               height: 12)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(T.borderSoft)
                        .frame(width: geo.size.width * 0.35,
                               height: 12)
                }
            }
            .frame(height: 52)
            .padding(.horizontal, 14)
            .padding(.top, 10)
            .padding(.bottom, 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentCard(radius: Radius.cardL)
        .opacity(pulse.on ? 0.55 : 1)
        .onAppear {
            // M22 脉冲周期对齐 Web（1.4s ease-in-out
            // alternate，此前 0.7 单程快了一倍）。M30：
            // 减弱动态效果时不启动脉冲。
            if !reduceMotion {
                withAnimation(.easeInOut(duration: 1.4)
                    .repeatForever(autoreverses: true)) {
                    pulse.on = true
                }
            }
        }
    }

    // ── 音乐 error 卡（图标 + URL + 重试钮） ───────
    private var errorCard: some View {
        HStack(spacing: 10) {
            Image(systemName: Icons.musicNote)
                .font(FontFactory.font(size: f20, weight: .regular))
                .foregroundStyle(T.textMain)
            // URL 本身可点开（Web error 卡锚口径，
            // 批 K F8）：openCard 内含 http(s) 前缀
            // 闸，与 Web safe_http_url 白名单降级
            // 等价（不过闸则点按无动作）；卡面其余
            // 部分不挂手势（Web cursor default）。
            Text(cardURL)
                .font(FontFactory.font(size: f14, weight: .regular))
                .foregroundStyle(T.textMain)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
                .contentShape(Rectangle())
                // P-06：URL 文自成按钮元素。
                .accessibilityAddTraits(.isButton)
                .onTapGesture { openCard() }
            retryButton
        }
        // 卡内距收敛 14 + 满宽帧（与 ready 卡
        // 同构造：帧在 contentCard 前、面恒满
        // 行宽，不与行尾 Spacer 分宽收缩）。
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentCard(radius: Radius.cardL)
    }

    // ── 音乐 input 胶囊（radius 999、glass-
    // control 底、14 号主色、纯文本无图标；
    // 内距收敛 14、满宽帧，旧 Web 12/18 退役）─
    private var inputPill: some View {
        Text(Lang.t("media.music_paste_hint"))
            .font(FontFactory.font(size: f14, weight: .regular))
            .foregroundStyle(T.textMain)
            .lineLimit(1)
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassControl(radius: Radius.pill)
    }

    // ── 音乐空态胶囊（图标 17 + 点击粘贴提示，
    // 内距收敛 14、满宽帧、glass-content 底；
    // Web 为纯呈现 div、无点按行为） ──────────
    private var emptyPill: some View {
        HStack(spacing: 10) {
            Image(systemName: Icons.musicNote)
                .font(FontFactory.font(size: f17, weight: .regular))
                .foregroundStyle(T.textMain)
            Text(Lang.t("media.music_click_hint"))
                .font(FontFactory.font(size: f14, weight: .regular))
                .foregroundStyle(T.textMain)
                .lineLimit(1)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentCard(radius: Radius.pill)
    }

    // ── 音乐兜底胶囊（有 URL 无标题/状态） ─────────
    // Web 同支口径（批 K F9）：URL 常显，status=
    // error 时其后并列注记（media.preview_unavail-
    // able 语言键）——此前以硬编码「预览不可用」
    // 替换 URL 文本，链接本体不可见。
    private var urlPill: some View {
        HStack(spacing: 10) {
            Image(systemName: Icons.musicNote)
                .font(FontFactory.font(size: f17, weight: .regular))
                .foregroundStyle(T.textMain)
            Text(cardURL)
                .font(FontFactory.font(size: f14, weight: .regular))
                .foregroundStyle(T.textMain)
                .lineLimit(1)
            if status == "error" {
                Text(Lang.t("media.preview_unavailable"))
                    .font(FontFactory.font(size: f11, weight: .regular))
                    .foregroundStyle(T.textSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentCard(radius: Radius.pill)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .onTapGesture { openCard() }
    }

    // ── 音频附件文件行 ───────────────────────────
    @StateObject private var shareState = ShareState()
    // 文字大小跟随系统（Dynamic Type 全量实装）。
    @ScaledMetric(relativeTo: .body)
    private var f14: CGFloat = 14
    @ScaledMetric(relativeTo: .caption)
    private var f12: CGFloat = 12
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .caption2)
    private var f11: CGFloat = 11
    @ScaledMetric(relativeTo: .footnote)
    private var f13: CGFloat = 13
    @ScaledMetric(relativeTo: .body)
    private var f17: CGFloat = 17
    @ScaledMetric(relativeTo: .title3)
    private var f20: CGFloat = 20

    private var fileRow: some View {
        let name = library.attachmentName(for: block.fileId)
            ?? (block.node["name"] as? String)
            ?? (block.node["title"] as? String)
            ?? Lang.t("media.audio")
        return AttachmentRow(icon: Icons.musicNote, name: name,
                             hint: Lang.t("media.music"),
                             wide: editor.columnsActive)
            // P-06：文件行收为单一按钮元素。
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .contentShape(Rectangle())
            .onTapGesture {
                if let fid = block.fileId {
                    shareAttachmentFile(
                        library: library, state: shareState,
                        fid: fid, name: name)
                }
            }
            .sheet(isPresented: Binding(
                get: { shareState.url != nil },
                set: { if !$0 { shareState.url = nil } })) {
                if let url = shareState.url {
                    ShareSheet(
                        url: url,
                        onComplete: shareState.shareCompletion)
                }
            }
    }

    private func openCard() {
        let s = cardURL
        guard s.hasPrefix("http://") || s.hasPrefix("https://"),
              let u = URL(string: s) else { return }
        openURL(u)
    }
}

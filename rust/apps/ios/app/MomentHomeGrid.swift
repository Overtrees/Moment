// ── 首页宽屏网格与列表行面（ListView 扩展）（上帝文件第二轮拆分 自 MomentHome.swift 迁出，
// 纯搬移零行为变更；访问级变更与只移证明见本线交付报告） ──
import Foundation
import SwiftUI
import UIKit

extension ListView {
    var newCardRow: some View {
        Button {
            createAndOpen()
        } label: {
            // 横距合成（二轮微差）：左列与天气文案的
            // 最小间距 = spacing 6 ×2（Spacer 两侧）
            // + 天气块 leading 12 = 24，与 Web
            // .list-item gap 12 + 天气 padding-left
            // 12 同值；此前 spacing 10 合成 ≈32。
            HStack(alignment: .center, spacing: 6) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(Lang.t("list.new_note"))
                        .font(FontFactory.font(size: f16, weight: .bold))
                        .foregroundStyle(T.textSecondary)
                    Text("\(Lang.t("list.now"))\u{00A0}\u{00A0}"
                         + "\(Lang.t("list.new_note_sub"))")
                        .font(FontFactory.font(size: f12, weight: .regular))
                        // 副行在 .item-meta 内，同 H4
                        // 走 glass-label 色。
                        .foregroundStyle(T.glassLabel)
                }
                Spacer(minLength: 0)
                // 天气块（Web 口径）：有数才渲染、缺数
                // 整块不出现（无占位无报错）。
                if let w = weather.now {
                    VStack(alignment: .trailing, spacing: 4) {
                        HStack(spacing: 6) {
                            // 动态天气图标与小组件/
                            // 锁屏同认 Now.symbol。
                            Image(systemName: w.symbol)
                                .font(.system(
                                    size: f16))
                                .foregroundStyle(
                                    T.iconWeather)
                                .accessibilityHidden(
                                    true)
                            Text("\(w.temp)°")
                            // 温度字重 650（Web
                            // .weather-temp 口径，
                            // 走工厂单点；同卡新建
                            // 标题 Web 本为 600、
                            // 两档改判后同归粗体）。
                            .font(FontFactory.font(
                                size: f16,
                                weight: .bold))
                            .tracking(-0.5)
                            .foregroundStyle(T.textMain)
                        }
                        Text([w.city, w.displayText]
                            .filter { !$0.isEmpty }
                            .joined(separator: " "))
                            .font(FontFactory.font(size: f12, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                    }
                    .padding(.leading, 12)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .glassCard()
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .listRowInsets(EdgeInsets(top: 3, leading: 16,
                                  bottom: 3, trailing: 16))
    }

    func groupHeader(_ title: String,
                             topInset: CGFloat) -> some View {
        Text(title)
            .font(FontFactory.font(size: groupFontSize,
                          weight: .bold))
            .foregroundStyle(T.textSecondary)
            // 字距与大写（Web .section-header：
            // letter-spacing 0.3 + text-transform
            // uppercase，editor.css:139-146；设置页
            // SectionHeader 已同口径，首页组头此前
            // 漏设——B6 登记项）。
            .tracking(0.3)
            .textCase(.uppercase)
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            // 组间合成距对齐 Web 28/6：Web = 前组
            // .list-group margin-bottom 24 + 组头
            // padding-top 4（:first-child——组头恒
            // 为组包裹首子）→ 文字上 28；文字下 =
            // padding-bottom 6。原生合成 = 前卡
            // bottom inset 3 + 本行 top 25 = 28；
            // 本行 bottom 3 + 首卡 top inset 3 =
            // 6。此前 24/6 合成 27/9（B6 登记项）。
            // top 自 AUD-A-08 起形参化：恒经
            // HomeHeaderMath.firstGroupTopInset
            // 按紧邻行 bottom 反推（卡邻居 3 →
            // 25 本账不变；首组头紧邻随横幅/
            // notice/loadFailed 变、间隔恒 28，
            // fix_home_header_gap_adaptive）。
            .listRowInsets(EdgeInsets(top: topInset, leading: 20,
                                      bottom: 3, trailing: 16))
    }

    @ViewBuilder
    func memoRow(
        _ memo: MemoItem,
        isImage: Bool,
        expandHint: (Int, () -> Void)? = nil,
        collapseHint: (() -> Void)? = nil
    ) -> some View {
        // 整卡点按走手势而非 Button 包裹：折叠提示钮在
        // meta 行内需要独立命中，Button 嵌套会吞掉它。
        // 图文分类由 sublist 的 kind 下传（与组分区同
        // 一次判定、同谓词同清单），行内不再重探
        // hasImageShape（每行省一趟块扫描/封面探针）。
        HomeMemoCard(
            memo: memo, library: library,
            metaPrefix: HomeCardDerivations.shared
                .ago(for: memo, library: library),
            square: false, isImage: isImage,
            expandHint: expandHint,
            collapseHint: collapseHint)
        // 行尾段收口 MultiListRowTail（impl_list_
        // multiselect 迁入 + 多选增量）：点按（折
        // 叠态整卡 = 展开，H2——展开提示/打开编辑
        // 器经 expandHint/onOpen 注入，语义逐项不
        // 变）/长按进多选/左滑删除置顶（动作先辞
        // 焦 AUD-A-07，经 onResignSearch 注入）/
        // 行帧通道（U5）全在修饰器内，单点维护。
        .modifier(MultiListRowTail(
            memo: memo, store: multiSelect,
            library: library, expandHint: expandHint,
            onOpen: { openMemo(memo) },
            onResignSearch: { resignSearch() },
            onLock: { swipeLockToggle(memo) },
            frameStore: rowFrameStore))
        // P-06：备忘卡收为单一按钮元素。
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        // home.row 注册已收口 syncRowRegistry
        // 对账单点（fix_home_row_registry）：
        // 条目由对账按呈现行集构造（makeRow-
        // Entry，动作与左滑菜单同体、状态现
        // 查），行视图只留上方帧通道、不再自
        // 带注册锚点。
    }

    /// 空状态三态（Web EmptyState 口径：44 图标 @55% +
    /// 标题 + 说明 + accent 胶囊动作钮）。
    @ViewBuilder
    var emptyRow: some View {
        let state: (icon: String, title: String, desc: String,
                    action: String, run: () -> Void) = {
            if library.loadFailed {
                return (Icons.exclamationmarkTriangle,
                        Lang.t("empty.load_error_title"),
                        Lang.t("empty.load_error_sub"),
                        Lang.t("empty.retry"),
                        { library.retryLoad() })
            }
            if library.searchHits != nil {
                return (Icons.magnifyingglass,
                        Lang.tf("empty.search_title",
                                ["q": nav.query]),
                        Lang.t("empty.search_sub"),
                        Lang.t("empty.clear_search"), {
                            nav.query = ""
                            library.search("")
                        })
            }
            return (Icons.noteText,
                    Lang.t("empty.library_title"),
                    Lang.t("list.empty_tip"),
                    Lang.t("empty.new_memo"), {
                        createAndOpen()
                    })
        }()
        VStack(spacing: 8) {
            Image(systemName: state.icon)
                .font(FontFactory.font(size: f44, weight: .regular))
                .foregroundStyle(T.textSecondary.opacity(0.85))
            Text(state.title)
                .font(FontFactory.font(size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
            Text(state.desc)
                .font(FontFactory.font(size: f13, weight: .regular))
                // 说明度量（Web .empty-state p：
                // 13 / line-height 1.55 / max-width
                // 280，editor.css:137；与 gridEmpty
                // 同值——B8 登记项，此前窄屏独缺）。
                .lineSpacing(7)
                .foregroundStyle(T.textSecondary)
                .frame(maxWidth: 280)
                .multilineTextAlignment(.center)
            Button(state.action) { state.run() }
                .font(FontFactory.font(size: groupFontSize,
                              weight: .bold))
                .foregroundStyle(T.onAccent)
                // 动作钮度量（Web：padding 9/22、
                // margin-top 10，editor.css:138；
                // 与 gridEmpty 同值，B8 登记项）。
                .padding(.horizontal, 22)
                .padding(.vertical, 9)
                .background(T.accent, in: Capsule())
                .padding(.top, 10)
            if !library.loadFailed
                && library.searchHits == nil {
                GuideHintRow()
            }
        }
        .frame(maxWidth: .infinity)
        // 纵内距 56（Web .empty-state padding
        // 56/24，editor.css:132；B8 登记项）。
        .padding(.vertical, 56)
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        // 显式零 insets（同 C-A3 分隔行教训：
        // 未声明即继承系统默认 insets，纵 56
        // 的账面值被静默放大——fix_home_
        // card_spacing.md，F30-13 计数锁守）。
        .listRowInsets(EdgeInsets())
    }
}

/// 折叠计数缩写门面：规则单源在 core compact_for
/// （Phase 3 A3），经 FFI compactFor 消费，语言取
/// LangStore 当前生效码；负值防御（计数无负值）留
/// 本适配层原样回串。
enum ExpandCount {
    static func format(_ n: Int) -> String {
        if n < 0 { return "\(n)" }
        return compactFor(
            n: UInt64(n), lang: LangStore.shared.code)
    }
}

extension ListView {
    func groupBucketKey(_ d: Date, now: Date,
                                cal: Calendar) -> String {
        let days = cal.dateComponents(
            [.day], from: cal.startOfDay(for: d),
            to: cal.startOfDay(for: now)).day ?? 999
        if days <= 0 { return "today" }
        if days == 1 { return "yesterday" }
        // 边界含端点（H1）：Web section_label 与
        // 归档原版两真源同为 diff ≤7 入「过去
        // 7天」、≤30 入「过去30天」；此前 <7/<30
        // 把恰 7/30 天整的备忘错分下一档。
        if days <= 7 { return "week" }
        if days <= 30 { return "month" }
        let y = cal.component(.year, from: d)
        if y == cal.component(.year, from: now) {
            return "m-\(cal.component(.month, from: d))"
        }
        return "y-\(y)"
    }

}

// ── 首页卡面单源（2026-12-26 回收页改版抽取）：方卡
// （网格）与行卡（窄屏）本体自 ListView 迁入本组件，
// 首页与回收页共用同一卡面——标题字号/行数、摘要封
// 顶（图 60/文 80、方卡文摘要 3 行）、图片位置定高
// （方卡图区填余高+文区 minHeight 78、行卡 16/9）、
// 标签、内距、圆角（Radius.grid/卡面档）全认本处，
// 消费方只注入 metaPrefix（首页 = ago、回收 = 删除
// 时间）与形态/图文判定，手势与多选尾段归消费方。
struct HomeMemoCard: View {
    let memo: MemoItem
    let library: Library
    let metaPrefix: String
    let square: Bool
    let isImage: Bool
    var expandHint: (Int, () -> Void)? = nil
    var collapseHint: (() -> Void)? = nil
    @ObservedObject private var fontHub = FontHub.shared
    // 锁定会话观察：解锁/重锁即时翻转遮蔽态
    // （派生口现判 + 本观察驱动重演算）。
    @ObservedObject private var lockSession =
        NoteLockSession.shared
    // 首页笔记卡样式缓存值（noteCardLayout）：
    // 解析只在已装集/选择变更时跑，本卡只读
    // 已解析值、滚动零解析守帧线；缺省值逐
    // 像素贴现行卡面。
    @ObservedObject private var noteStyleStore =
        NoteCardStyleStore.shared
    private var noteStyle: NoteCardStyle {
        noteStyleStore.style
    }
    /// 遮蔽态（锁定且未会话解锁）：同格同布局
    /// 只换遮蔽内容——封面区锁占位、摘要锁定
    /// 文案（派生口）、标签空集（派生口）、标
    /// 题保留 + 锁标。列数/格高公式零变更，各
    /// 形态（竖/横/Duo/iPad）同卡同路。
    private var masked: Bool {
        lockSession.isMasked(memo)
    }
    // Lang 消费面观察（IL197：卡面 Lang.t 随语言即时刷新，根注入）。
    @EnvironmentObject private var langStore: LangStore
    private var f10: CGFloat {
        FontFactory.scaledSize(10, style: .caption2)
    }
    private var f11: CGFloat {
        FontFactory.scaledSize(11, style: .caption2)
    }
    private var f12: CGFloat {
        FontFactory.scaledSize(12, style: .caption1)
    }
    private var f13: CGFloat {
        FontFactory.scaledSize(13, style: .footnote)
    }
    private var f16: CGFloat {
        FontFactory.scaledSize(16, style: .callout)
    }
    private var metaFontSize: CGFloat {
        FontFactory.scaledSize(12, style: .body)
    }
    private var titleFontScale: CGFloat {
        FontFactory.scaledSize(1.0, style: .body)
    }

    var body: some View {
        Group {
            if square {
                Group {
                    if isImage {
                        squareImageCard
                    } else {
                        squareTextCard
                    }
                }
                .aspectRatio(1, contentMode: .fit)
            } else {
                rowCard
            }
        }
        // 置顶标记 corner 位：卡右上角圆点
        // overlay（不占布局、装饰性隐藏无障碍；
        // leading/trailing/hidden 不经此面）。
        .overlay(alignment: .topTrailing) {
            if memo.pinned,
               noteStyle.pinPosition == "corner" {
                Circle()
                    .fill(T.warning)
                    .frame(width: 7, height: 7)
                    .padding(10)
                    .accessibilityHidden(true)
            }
        }
        // 方案 A 单锁语言：锁标标题前内联占
        // 布局格（各卡型 titleRow/标题行内），
        // 右上角 overlay 锁已删；遮蔽态无障碍
        // 合并单 label 预告点按解锁。
        .accessibilityElement(
            children: masked ? .ignore : .contain)
        // 已解锁态入 label（过渡优化批三，与
        // Web aria_unlocked 同键同位）：遮蔽单
        // label、已解锁标题+已解锁、未锁定空
        // label 认子元素。hint 只留遮蔽预告，
        // 已解锁不再 hint 复述。
        .accessibilityLabel(masked
            ? "\(memo.title.isEmpty ? Lang.t("list.untitled") : memo.title)，\(Lang.t("lock.masked"))"
            : memo.locked
                ? "\(memo.title.isEmpty ? Lang.t("list.untitled") : memo.title)，\(Lang.t("lock.aria_unlocked"))"
                : "")
        .accessibilityHint(masked
            ? Lang.t("lock.hint_open")
            : "")
        // 卡面遮蔽翻转 200ms crossfade（过渡
        // 批二）：封面锁面/图面、骨架/标签分
        // 支认 .opacity transition，本行以
        // masked 为值统一驱动，不瞬切。
        .animation(.easeOut(duration: 0.20),
                   value: masked)
    }

    private var rowCard: some View {
        Group {
            if isImage {
                VStack(spacing: 0) {
                    // 封面派生走有界缓存（fix_
                    // home_scroll_perf），同上；
                    // 提出面子树外 + 源键作子树
                    // 身份的定案口径同 squareImage-
                    // Card（fix_cover_register_
                    // forensics，报告 §五）。
                    let pair = HomeCardDerivations
                        .shared.cover(for: memo,
                                      library: library)
                    GeometryReader { geo in
                        if masked {
                            NoteLockCoverFace()
                                .frame(width: geo.size.width,
                                       height: geo.size.height)
                        } else {
                            ItemImageView(
                                fileId: pair.0,
                                urlString: pair.1,
                                library: library,
                                glassFace: true,
                                coverFace: true,
                                anchorScope: "cover")
                                .frame(width: geo.size.width,
                                       height: geo.size.height)
                        }
                    }
                    .id(masked ? "locked"
                        : (pair.0 ?? pair.1 ?? "-"))
                    // 身份翻转认 transition 做
                    // 200ms crossfade（过渡批二，
                    // 驱动 animation 在卡根）。
                    .transition(.opacity)
                    // 封面比例认 noteCardLayout
                    // coverRatio（缺省 16:9 现行；
                    // 方卡封面填余高不认此令牌）。
                    .aspectRatio(
                        noteStyle.coverRatioValue,
                        contentMode: .fit)
                    .clipped()
                    VStack(alignment: .leading, spacing: 3) {
                        // 图文行卡遮蔽态只留封面中央锁，
                        // 标题前内联锁不双显（单锁语言）。
                        titleRow(size: 15,
                                 showLockBadge: !masked)
                        metaRow
                    }
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
                    .padding(.horizontal,
                             noteStyle.rowImagePadH)
                    .padding(.top,
                             noteStyle.rowImagePadTop)
                    .padding(.bottom,
                             noteStyle
                                .rowImagePadBottom)
                }
                .glassCard(radius: noteStyle.rowRadius)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    // 标题字号两卡统一 15（图片卡
                    // 口径，fix_card_align_native_
                    // runtime_20261204 改判：16/15
                    // 分叉直接决定标题显示字数）。
                    titleRow(size: 15)
                    metaRow
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal,
                         noteStyle.rowTextPadH)
                .padding(.vertical,
                         noteStyle.rowTextPadV)
                .glassCard(radius: noteStyle.rowRadius)
            }
        }
    }

    private var squareTextCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 6) {
                if memo.pinned,
                   noteStyle.pinPosition == "leading" {
                    Circle()
                        .fill(T.warning)
                        .frame(width: 7, height: 7)
                        .padding(.top, 7)
                }
                if memo.locked {
                    NoteLockBadge(masked: masked)
                        .padding(.top, 3)
                }
                Text(memo.title.isEmpty
                     ? Lang.t("list.untitled") : memo.title)
                    // 标题字重 650（Web .item-title
                    // 口径，feat_home_b_tuning_
                    // coverimg 定案）：经工厂单点
                    // 字重两档改判（2026-11-29）：
                    // 原真 650 退役、标题归粗体。
                    .font(FontFactory.font(
                        size: f16,
                        weight: .bold))
                    .foregroundStyle(T.textMain)
                    .lineLimit(noteStyle
                        .titleLines(faceDefault: 3))
                    .lineSpacing(5.6)
                if memo.pinned,
                   noteStyle.pinPosition == "trailing" {
                    Circle()
                        .fill(T.warning)
                        .frame(width: 7, height: 7)
                        .padding(.top, 7)
                }
            }
            if masked {
                // 方案 A：摘要区 3 条骨架占位同高，
                // meta 只留时间（锁标已表达锁定）。
                NoteLockSkeleton(
                    bars: [0.92, 0.78, 0.54])
            } else {
                squareTags(small: false)
            }
            Spacer(minLength: 0)
            // meta 行：网格不折叠、无折叠药丸；
            // meta=hidden 整行不渲染。
            if noteStyle.metaVisible {
                Text(masked ? metaPrefix
                     : "\(metaPrefix)  \(HomeCardDerivations.shared.summary(for: memo, isImage: false, library: library))")
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.glassLabel)
                    .lineLimit(3)
                    .lineSpacing(5.4)
            }
        }
        .padding(noteStyle.squarePad)
        .frame(maxWidth: .infinity, maxHeight: .infinity,
               alignment: .topLeading)
        .glassCard(radius: noteStyle.squareRadius)
    }

    private var squareImageCard: some View {
        VStack(spacing: 0) {
            // 封面派生走有界缓存（fix_home_
            // scroll_perf）：探针本体不变、命
            // 中后 O(1)，见 HomeCardDerivations。
            // 派生提至面子树外与卡 body 同趟求
            // 值、并作子树身份（fix_cover_
            // register_forensics 定案，报告 §五）：
            // 源一变身份即变、面按重挂载收敛——
            // 原地 onChange 投递在 List 细胞 +
            // AnyView + GeometryReader 栈内实
            // 证不达（输入已更新而重载/重登记效
            // 果全程未跑、只在重挂载级事件收
            // 敛）；源不变身份恒定、无重挂载扰
            // 动，布局逐值不变。
            let pair = HomeCardDerivations.shared
                .cover(for: memo, library: library)
            GeometryReader { geo in
                if masked {
                    NoteLockCoverFace()
                        .frame(width: geo.size.width,
                               height: geo.size.height)
                } else {
                    ItemImageView(
                        fileId: pair.0,
                        urlString: pair.1,
                        library: library,
                        glassFace: true,
                        coverFace: true,
                        anchorScope: "cover")
                        .frame(width: geo.size.width,
                               height: geo.size.height)
                }
            }
            .id(masked ? "locked"
                : (pair.0 ?? pair.1 ?? "-"))
            .transition(.opacity)
            .frame(maxHeight: .infinity)
            // 图区子面按位取角（贴顶只圆上角、与文
            // 区交界直角，内角规矩）。
            .clipShape(CornerRect(
                tl: noteStyle.squareRadius,
                tr: noteStyle.squareRadius))
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    // 图文方卡遮蔽态只留封面中央锁，
                    // 内联锁仅会话已解锁（开锁形）显。
                    if memo.locked && !masked {
                        NoteLockBadge(masked: masked)
                    }
                    Text(memo.title.isEmpty
                         ? Lang.t("list.untitled") : memo.title)
                    // 标题字重 650（Web .img-text
                    // .t 口径，同 squareTextCard
                    // 注，走工厂单点）。
                        .font(FontFactory.font(
                            size: f13,
                            weight: .bold))
                        .foregroundStyle(T.textMain)
                        .lineLimit(noteStyle
                            .titleLines(
                                faceDefault: 1))
                    // 图文卡置顶圆点现行不显，
                    // trailing 位才显（leading
                    // 认现行位、corner 认卡角）。
                    if memo.pinned,
                       noteStyle.pinPosition
                           == "trailing" {
                        Circle()
                            .fill(T.warning)
                            .frame(width: 6, height: 6)
                    }
                }
                squareTags(small: true)
                // meta 行：网格不折叠、无折叠药丸；
                // meta=hidden 整行不渲染。
                if noteStyle.metaVisible {
                    Text(masked ? metaPrefix
                         : "\(metaPrefix) · \(HomeCardDerivations.shared.summary(for: memo, isImage: true, library: library))")
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.glassLabel)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal,
                     noteStyle.squareImagePadH)
            .padding(.vertical,
                     noteStyle.squareImagePadV)
            .frame(maxWidth: .infinity, alignment: .leading)
            // 文区高改内容驱动下限（DT 韧性类 B，
            // impl_dt_home_resilience R-2）：默认
            // 档内容 ≈76.5（题 17 + 标签 18 + meta
            // 15.6 + 间距 6 + 内距 20）< 78、min-
            // Height 托底恒 78 逐值不变；AX 档题/
            // 标签/meta 随字生长、文区随之长高，
            // 图区（maxHeight .infinity）相应让位
            // ——旧定高 78 在 AX5 内容 ≈175 必溢
            // 出裁字。整卡 aspect 1/1 与列表交界
            // 账（22/16）均不经此帧、不受影响。
            .frame(minHeight: 78)
        }
        .glassCard(radius: noteStyle.squareRadius)
        .clipShape(RoundedRectangle(
            cornerRadius: noteStyle.squareRadius))
    }

    /// 方卡标签行（Web 口径）：只显前 2 个 + 多余计数；
    /// 文本卡 11 号、图文卡 10 号。
    private func squareTags(small: Bool) -> some View {
        // 标签派生走有界缓存（fix_home_scroll_
        // perf）：字符扫本体不变、命中后 O(1)。
        let tags = HomeCardDerivations.shared.tags(
            for: memo, library: library)
        return HStack(spacing: small ? 4 : 6) {
            ForEach(tags.prefix(2), id: \.self) { tag in
                // chip 本体与行卡同 .glass-tag 口
                // 径（accent 蓝字 + control 底边）；
                // 高：方卡 font 11 / line-height 20、
                // 图文方卡 font 10 / line-height 18
                // （base.css:474-495、546-556）。
                // 此前灰字无边、高 ≈18.2/14（B2）。
                // 高以 minHeight 承载（DT 韧性类
                // B，impl_dt_home_resilience R-1）：
                // Web 的 20/18 是行高本体——默认
                // 档文字行高小于此值、minHeight
                // 托底恒 20/18 逐值不变；AX 档随
                // 字生长，不再被 glassTag
                // 纵向裁字（旧定高在 AX5 行高
                // ≈42/47 下必裁）。
                // 胶囊文本 = 标签值本体、无 # 前缀
                // （2026-12-04 用户裁定 impl_card_
                // tag_no_hash：# 是编辑输入语法与
                // 搜索提示的标记，卡面纯展示面不
                // 呈现；标签值由扫描派生、本就不
                // 含 #，呈现层不再补前缀——每枚
                // 多显一字、截断按无 # 文本计。
                // 编辑面字面/斜杠菜单产出/搜索值
                // 映射一律不动；行卡同口径在
                // titleRow、Web 同规在 TagList，
                // 锁 verify_ios [227] TH227）。
                Text(tag)
                    .font(FontFactory.font(size: small ? f10 : f11, weight: .regular))
                    .foregroundStyle(T.glassLabelAccent)
                    .lineLimit(1)
                    .padding(.horizontal, small ? 6 : 7)
                    .frame(minHeight: small ? 18 : 20)
                    .glassTag(radius: Radius.pill)
            }
            if tags.count > 2 {
                Text("+\(tags.count - 2)")
                    .font(FontFactory.font(size: small ? f10 : f11, weight: .regular))
                    .foregroundStyle(T.glassLabelAccent)
                    .lineLimit(1)
                    .padding(.horizontal, small ? 6 : 7)
                    .frame(minHeight: small ? 18 : 20)
                    .glassTag(radius: Radius.pill)
            }
        }
    }

    private func titleRow(size: CGFloat,
                          showLockBadge: Bool = true)
        -> some View {
        // 标题行布局沿革：C-A7 曾按 Web 60% 推
        // 导（文本卡上限 mainW×0.6、图文卡全
        // 宽）；2026-12-04 AF225 改判两卡上限
        // 统一（标题 = 标题区全宽、胶囊单枚
        // chipCap），见 align_card_face_text_
        // image_20261204.md。── 同日运行时复核
        // 改判（fix_card_align_native_runtime_
        // 20261204，用户装 0.9.110 后实报「为
        // 什么还是不一样」）：AF225 只改了上限
        // 常数，分配仍走 maxWidth 软帧 + Spacer
        // 的 SwiftUI 协商——装机实测量得标题实
        // 渲染 140.7 / 153.7pt 均未达上限
        // 164.5、欠量随内容漂移；胶囊被协商压
        // 至约 1/3 区宽（chipCap 80.25 从不生
        // 效），单枚字数随协商漂移；且两调用点
        // 字号 16（文）/ 15（图）分叉直接决定
        // 标题显示字数差。本行改判：布局决定
        // 全量收口纯核心 HomeTitleRowMath（定
        // 额帧 + 胶囊等额水位配宽 + 呈现串按
        // 实测宽预截断），本函数只按数落帧、零
        // 协商面；字号两调用点统一为图片卡的
        // 15（用户令以图片卡为准）。布局决定
        // 经 onAppear 记 Diag「HOME titlerow」
        // 行（TitleRowDiagGate 去重），装机桥
        // 验可逐卡读数对账；判据见本线报告。
        GeometryReader { geo in
            let w = geo.size.width
            // 标签派生走有界缓存（fix_home_
            // scroll_perf），同 squareTags。
            let cardTags = HomeCardDerivations.shared
                .tags(for: memo, library: library)
            // 胶囊字形度量与渲染同源：渲染字体
            // = FontFactory.font(size: f10,
            // .regular)，其本体即 baseFont(f10,
            // effectiveWeight(.regular)) 的
            // CTFont 桥——度量直取同一 UIFont
            // 实测（NSString UIKit 度量），与
            // 核心注入契约同值同源。
            let chipUIFont = FontFactory.baseFont(
                size: f10,
                weight: FontFactory.effectiveWeight(
                    .regular, style: .body))
            // noteCardLayout：标题行数声明才
            // 多行（缺省 1 现行），置顶圆点认
            // leading/trailing 位（corner 认卡
            // 角 overlay、hidden 不显）；布局
            // 核心只为 leading 位预留点宽。
            let lines = noteStyle
                .titleLines(faceDefault: 1)
            let pinLeading = memo.pinned
                && noteStyle.pinPosition == "leading"
            let layout = HomeTitleRowMath.layout(
                rowWidth: w, pinned: pinLeading,
                locked: memo.locked && showLockBadge,
                tags: cardTags,
                measure: { text in
                    (text as NSString).size(
                        withAttributes: [.font: chipUIFont]
                    ).width
                })
            HStack(
                alignment: lines > 1 ? .top : .center,
                spacing: HomeTitleRowMath.rowSpacing) {
                if pinLeading {
                    Circle()
                        .fill(T.warning)
                        .frame(width: 6, height: 6)
                        .padding(.top,
                                 lines > 1 ? 7 : 0)
                }
                if memo.locked && showLockBadge {
                    NoteLockBadge(masked: masked)
                        .padding(.top,
                                 lines > 1 ? 3 : 0)
                }
                Text(memo.title.isEmpty
                     ? Lang.t("list.untitled") : memo.title)
                    // 标题字重 650（Web .item-
                    // title / .img-text .t 口径，
                    // 窄屏两卡共用本行；走工厂单
                    // 点，feat_home_b_tuning_
                    // coverimg 定案）。
                    .font(FontFactory.font(
                        size: size * titleFontScale,
                        weight: .bold))
                    .foregroundStyle(T.textMain)
                    .lineLimit(lines)
                    .frame(width: layout.titleWidth,
                           alignment: .topLeading)
                if layout.tagAreaWidth > 0 {
                    // 标签区：定宽、右对齐；chip
                    // 本体（Web .glass-tag + 行卡
                    // 内联度量：accent 蓝字、
                    // control 底 + 边、font 10 /
                    // line-height 18 / padding
                    // 0/5，base.css:354-358、
                    // list.rs:1164-1172）。高以
                    // minHeight 18 承载（DT 韧性
                    // 类 B，impl_dt_home_resi-
                    // lience R-1）：18 是 Web 行
                    // 高本体、默认档托底逐值不
                    // 变，AX 档随字生长不裁；行
                    // 盒 20×titleFontScale 同步
                    // 缩放、恒容得下。胶囊宽与呈
                    // 现串由布局核心定额（chip.
                    // width 含双侧 padding、串
                    // 已预截断），本处只落帧。
                    HStack(spacing: HomeTitleRowMath.chipSpacing) {
                        ForEach(Array(layout.chips.enumerated()),
                                id: \.offset) { _, chip in
                            Text(chip.text)
                                .font(FontFactory.font(size: f10, weight: .regular))
                                .foregroundStyle(
                                    T.glassLabelAccent)
                                .lineLimit(1)
                                .padding(.horizontal,
                                          HomeTitleRowMath.chipPaddingH)
                                .frame(minHeight: 18)
                                .glassTag(radius: Radius.pill)
                                .frame(width: chip.width)
                        }
                    }
                    .frame(width: layout.tagAreaWidth,
                           alignment: .trailing)
                    .clipped()
                }
                if memo.pinned,
                   noteStyle.pinPosition
                       == "trailing" {
                    Circle()
                        .fill(T.warning)
                        .frame(width: 6, height: 6)
                        .padding(.top,
                                 lines > 1 ? 7 : 0)
                }
            }
            // 行高随标题缩放同步（二轮微差）：标题字
            // 号经 titleFontScale 随 Dynamic Type 放
            // 大，行盒同步 20×scale×行数（缺省
            // 1 行逐值不变），防大字号档挤压。
            .frame(height: 20 * titleFontScale
                   * CGFloat(lines))
            .onAppear {
                TitleRowDiagGate.record(
                    memoId: memo.id, rowWidth: w,
                    layout: layout, tags: cardTags)
            }
        }
        .frame(height: 20 * titleFontScale
               * CGFloat(noteStyle
                   .titleLines(faceDefault: 1)))
    }

    /// meta 行（Web 口径）：文本卡「{ago}␣␣{摘要}」双空
    /// 格同段截断；图文卡「{ago} · {摘要}」；折叠提示附尾。
    private var metaRow: some View {
        HStack(spacing: 6) {
            // meta=hidden：时间/摘要/骨架整行
            // 不渲染，展开/收起钮为功能面恒留。
            if !noteStyle.metaVisible {
                if expandHint != nil
                    || collapseHint != nil {
                    Spacer(minLength: 8)
                }
            } else if masked {
                // 方案 A 行卡：1 条骨架宽 46% +
                // 右侧时间，与普通行卡摘要行同高。
                NoteLockSkeleton(bars: [0.46])
                Spacer(minLength: 8)
                Text(metaPrefix).lineLimit(1)
            } else {
            Text(isImage
                 ? "\(metaPrefix) · \(HomeCardDerivations.shared.summary(for: memo, isImage: true, library: library))"
                 : "\(metaPrefix)  \(HomeCardDerivations.shared.summary(for: memo, isImage: false, library: library))")
                .lineLimit(1)
            if expandHint != nil || collapseHint != nil {
                Spacer(minLength: 8)
            }
            }
            // 展开/收起钮（C-A6，Web .expand-btn）：恒
            // 居 meta 行右端、glass-control 药丸（11 号、
            // padding 4/10、radius 14、glass-label 色）。
            if let hint = expandHint {
                Button(Lang.tf("list.expand_n",
                               ["n": ExpandCount.format(hint.0)])) {
                    hint.1()
                }
                    .font(FontFactory.font(size: f11, weight: .regular))
                    .foregroundStyle(T.glassLabel)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .glassControl(radius: Radius.controlS)
                    .buttonStyle(.plain)
            }
            if let collapse = collapseHint {
                Button(Lang.t("list.collapse")) { collapse() }
                    .font(FontFactory.font(size: f11, weight: .regular))
                    .foregroundStyle(T.glassLabel)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .glassControl(radius: Radius.controlS)
                    .buttonStyle(.plain)
            }
        }
        .font(FontFactory.font(size: metaFontSize, weight: .regular))
        // meta 色（H4）：Web .item-meta 由 base.css
        // 后部组规则定为 --glass-label-color（覆盖
        // 同文件先行的 --text-secondary 声明，归档
        // 同构）——此前误用 T.textSecondary，深色下
        // 差最显（#98989D vs #D1D1D6）。
        .foregroundStyle(T.glassLabel)
    }

}

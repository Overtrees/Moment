// ── 首页宽屏网格与列表行面（ListView 扩展）（上帝文件第二轮拆分 自 MomentHome.swift 迁出，
// 纯搬移零行为变更；访问级变更与只移证明见本线交付报告） ──
import Foundation
import SwiftUI
import UIKit
extension ListView {
    // ── 首页宽屏网格（Web 口径）──────────────────
    /// 网格形态：ScrollView + 组块纵排（3/4 列、gap
    /// 14、容器上限 1240 居中、左右 24；框序 = 内距
    /// 先于框——1240 含内距、内容宽 1192，与 Web
    /// border-box 同账，框缘与页眉收轴同为
    /// (W−1240)/2，审计 L-1）；方卡 aspect 1/1、
    /// radius 26；折叠组首卡叠卡呈现。左滑不可用，
    /// 长按菜单补删除/置顶。
    ///
    /// 结构定案（fix_home_grid_landscape）：全跨
    /// 元素（横幅/公告/组标题/空状态）一律在
    /// LazyVGrid **之外**的纵排里、组内卡片各自
    /// 成网格连续流排。缘由：Web .section-header
    /// 以 grid-column: 1 / -1 全跨（base.css:
    /// 390-401），而 SwiftUI 的跨列修饰 gridCell-
    /// Columns 是 eager Grid 的 API、LazyVGrid
    /// 无列跨越语义、修饰被静默忽略——旧结构把
    /// 标题放进网格并挂该修饰，0.9.58 真机上标
    /// 题退化为普通单元格：折叠组每组恰出「标
    /// 题+图+文」三件凑满一行、标题逐组对齐成
    /// 第一列、卡恒不满 3 列（1180 三列同病、
    /// 1366 四列更散）。纵排与 Web display:
    /// contents 的单网格流在组边界处等价（组头
    /// 在 Web 同样强制换行、卡不在组间混排）；
    /// 纵向间隙按单网格行距 14 逐段合成（组头
    /// 底 −6 与段距 14 合成距首卡 8、组头顶距
    /// = 段距 14 + 头内顶距 8 = 22，与 Web 行
    /// 距 + padding-top 同账）。
    var gridHome: some View {
        // 空态揭示（iPad 横屏交叉验证定因）：空
        // 态块在纵排尾部、键盘在位时整块落键盘
        // 下方不可见。空态边沿滚动揭示到视口中
        // 部（占位公式不动），决策行记账。
        ScrollViewReader { proxy in
        ScrollView {
            VStack(spacing: 0) {
                // 顶占位不变量：首卡顶 = 头像底 79
                // + Web 间距 56 = 135（窄屏行
                // inset 3 故占位 132，网格无 inset
                // 故 135；fix_home_search_layout）。
                // 手机横屏右侧竖栏：内容用全高、
                // 顶占位 20，右预留见容器内距。
                Color.clear.frame(height:
                    duo.homeForm == .phoneLandscapeRail
                    ? 20 : 135)
                VStack(spacing: 14) {
                    if library.isReadOnly {
                        readonlyBannerContent
                    }
                    if !library.notice.isEmpty {
                        Text(library.notice)
                            .font(FontFactory.font(size: f12, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                            .frame(maxWidth: .infinity,
                                   alignment: .leading)
                    }
                    if !library.loadFailed && !library.isReadOnly {
                        LazyVGrid(columns: gridColumns,
                                  spacing: 14) {
                            newCardSquare
                        }
                    }
                    ForEach(groups) { group in
                        VStack(spacing: 14) {
                            // 网格组头（Web .container
                            // .section-header：13/600、
                            // 色 --glass-label-color、
                            // letter-spacing .02em、
                            // padding 8/2/0、margin-
                            // bottom −6 → 与段距 14 合
                            // 成距首卡 8，base.css:
                            // 390-401）。此前色用 text-
                            // Secondary、无负底距 →
                            // 合成 14（B9 登记项）。
                            Text(group.title)
                                .font(FontFactory.font(size: f13, weight: .bold))
                                .foregroundStyle(T.glassLabel)
                                .tracking(0.3)
                                // 大写呈现对齐 Web 网格
                                // 组头 text-transform
                                // （AUD-A-05；与窄屏
                                // groupHeader 同口径）。
                                .textCase(.uppercase)
                                .frame(maxWidth: .infinity,
                                       alignment: .leading)
                                .padding(.top, 8)
                                .padding(.leading, 2)
                                .padding(.bottom, -6)
                            LazyVGrid(columns: gridColumns,
                                      spacing: 14) {
                                gridSublist(group: group,
                                            kind: "img",
                                            memos: group.images)
                                gridSublist(group: group,
                                            kind: "txt",
                                            memos: group.texts)
                            }
                        }
                    }
                    if visibleMemos.isEmpty
                        && library.didLoad {
                        gridEmpty
                            .id("gridEmpty")
                    }
                }
                .padding(.leading, 24)
                .padding(.trailing, duo.homeForm
                    == .phoneLandscapeRail
                    ? DuoChrome.landscapeRailReserve
                    : 24)
                .frame(maxWidth: 1240)
                // 空态时内容高 < 视口高、ScrollView
                // 不可滚、scrollTo 空转（首修实证）：
                // 空态加底垫使内容可滚，揭示锚点
                // 才生效。
                .padding(.bottom, visibleMemos.isEmpty
                    && library.didLoad ? 520 : 20)
            }
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .onChange(of: visibleMemos.isEmpty
                  && library.didLoad) { empty in
            guard empty else { return }
            DiagLog.shared.log(.info,
                "HOME grid empty reveal"
                + " form=\(duo.homeForm.rawValue)")
            // 锚点取视口上三分位：键盘占下半，
            // 空态块整块落在键盘顶之上。
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.15) {
                withAnimation {
                    proxy.scrollTo(
                        "gridEmpty",
                        anchor: UnitPoint(
                            x: 0.5, y: 0.3))
                }
            }
        }
        }
    }

    private var gridColumns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 14),
              count: nav.homeCols)
    }

    @ViewBuilder
    private func gridSublist(group: MemoGroup, kind: String,
                             memos: [MemoItem]) -> some View {
        let key = "\(group.id)-\(kind)"
        let (shown, folded) = shownInSublist(
            group: group, kind: kind, memos: memos)
        ForEach(shown) { memo in
            squareCard(
                memo,
                isImage: kind == "img",
                stacked: folded,
                total: memos.count,
                expand: folded
                    ? { expandSublist(key: key) }
                    : nil,
                collapse: (!folded && memos.count > 2
                    && memo.id == shown.last?.id)
                    ? { collapseSublist(key: key) }
                    : nil)
        }
    }

    private var gridEmpty: some View {
        // 三态（H3）：与窄屏 emptyRow 同构成——加载
        // 失败 / 搜索零结果 / 空库。此前只有两态：
        // 宽屏搜索无结果（visibleMemos 空）时误显
        // 空库态、动作还是「新建备忘」；搜索态标题
        // 含 query、动作应为「清除搜索」。度量沿批
        // A 已核的网格口径（钮 22/9 + top 10、纵
        // 56），只补状态不改度量。
        let state: (icon: String, title: String,
                    desc: String, action: String,
                    run: () -> Void) = {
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
        return VStack(spacing: 8) {
            Image(systemName: state.icon)
                .font(FontFactory.font(size: f44, weight: .regular))
                .foregroundStyle(
                    T.textSecondary.opacity(0.55))
            Text(state.title)
                .font(FontFactory.font(size: f16, weight: .bold))
                .foregroundStyle(T.textMain)
            Text(state.desc)
                .font(FontFactory.font(size: f13, weight: .regular))
                .lineSpacing(7)
                .foregroundStyle(T.textSecondary)
                .frame(maxWidth: 280)
                .multilineTextAlignment(.center)
            Button {
                state.run()
            } label: {
                Text(state.action)
                    .font(FontFactory.font(size: groupFontSize,
                                  weight: .bold))
                    .foregroundStyle(T.onAccent)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 9)
                    .background(T.accent, in: Capsule())
            }
            .buttonStyle(.plain)
            .padding(.top, 10)
        }
        .padding(.vertical, 56)
    }

    private var newCardSquare: some View {
        Button {
            createAndOpen()
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                Text(Lang.t("list.new_note"))
                    .font(FontFactory.font(size: f16, weight: .bold))
                    .foregroundStyle(T.textSecondary)
                Text("\(Lang.t("list.now"))\u{00A0}\u{00A0}"
                     + "\(Lang.t("list.new_note_sub"))")
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.glassLabel)
                Spacer(minLength: 0)
                if let w = weather.now {
                    // 天气底部整行（C-A5，Web 宽屏规则）：
                    // 温度左、城况右、同行两端分布；原
                    // 右下两行堆叠为自创形态。
                    HStack {
                        Text("\(w.temp)°")
                            .font(FontFactory.font(size: f16, weight: .bold))
                            .foregroundStyle(T.textMain)
                        Spacer()
                        Text([w.city, w.displayText]
                            .filter { !$0.isEmpty }
                            .joined(separator: " "))
                            .font(FontFactory.font(size: f12, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity,
                   maxHeight: .infinity,
                   alignment: .topLeading)
            .glassCard(radius: Radius.grid)
            .aspectRatio(1, contentMode: .fit)
        }
        .buttonStyle(CardPressStyle())
    }
    /// 方卡（Web 宽屏口径）：aspect 1/1、radius 26、
    /// 内边距 14；折叠组首卡带两层幽灵叠卡、整卡点按
    /// 展开；长按菜单补网格无左滑的删除/置顶。
    private func squareCard(
        _ memo: MemoItem, isImage: Bool,
        stacked: Bool, total: Int,
        expand: (() -> Void)?, collapse: (() -> Void)?
    ) -> some View {
        ZStack {
            if stacked {
                RoundedRectangle(cornerRadius: Radius.grid)
                    .fill(T.contentBg)
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.grid)
                            .stroke(T.borderSoft,
                                    lineWidth: 0.5)
                    }
                    .scaleEffect(0.94)
                    .offset(y: 7)
                    .opacity(0.68)
                RoundedRectangle(cornerRadius: Radius.grid)
                    .fill(T.contentBg)
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.grid)
                            .stroke(T.borderSoft,
                                    lineWidth: 0.5)
                    }
                    .scaleEffect(0.97)
                    .offset(y: 4)
                    .opacity(0.86)
            }
            Group {
                // 图文分类由 gridSublist 的 kind 下传
                // （组分区同一次判定），卡内不再重探。
                if isImage {
                    squareImageCard(memo, expand: expand,
                                    collapse: collapse,
                                    total: total)
                } else {
                    squareTextCard(memo, total: total,
                                   expand: expand,
                                   collapse: collapse)
                }
            }
            .aspectRatio(1, contentMode: .fit)
            // 卡面手势收口 MultiGridCardTail
            // （impl_list_multiselect 迁入 + 多选
            // 增量）：点按（展开/打开）/长按进多选/
            // contextMenu（打开/置顶/删除，置顶与
            // 删除先辞焦 AUD-A-07 经闭包注入；菜单
            // 仅非多选态挂载，仲裁见修饰器头注）。
            .modifier(MultiGridCardTail(
                memo: memo, store: multiSelect,
                expand: expand,
                onOpen: { openMemo(memo) },
                onPin: {
                    resignSearch()
                    library.togglePin(memo)
                },
                onDelete: {
                    resignSearch()
                    library.softRemove(memo)
                }))
            // P-06：备忘卡收为单一按钮元素。
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
        }
        // 行帧通道（U5）：只报帧；home.row 注
        // 册已收口 syncRowRegistry 对账单点
        // （fix_home_row_registry），行视图不
        // 再自带注册锚点。
        .background(GeometryReader { geo in
            Color.clear
                .onAppear {
                    rowFrameStore.frames[memo.id] =
                        geo.frame(in: .global)
                }
                .onChange(of: geo.frame(
                    in: .global)) { f in
                    rowFrameStore.frames[memo.id] = f
                }
        })
    }

    private func squareTextCard(
        _ memo: MemoItem, total: Int,
        expand: (() -> Void)?, collapse: (() -> Void)?
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 6) {
                if memo.pinned {
                    Circle()
                        .fill(T.warning)
                        .frame(width: 7, height: 7)
                        .padding(.top, 7)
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
                    .lineLimit(3)
                    .lineSpacing(5.6)
            }
            squareTags(memo, small: false)
            Spacer(minLength: 0)
            // meta 行：文案 + 折叠/收起药丸同行（钮
            // 在行右端，与窄屏 metaRow 同构）。
            HStack(alignment: .bottom, spacing: 6) {
                Text("\(HomeCardDerivations.shared.ago(for: memo, library: library))  \(HomeCardDerivations.shared.summary(for: memo, isImage: false, library: library))")
                    .font(FontFactory.font(size: f12, weight: .regular))
                    .foregroundStyle(T.glassLabel)
                    .lineLimit(3)
                    .lineSpacing(5.4)
                if expand != nil || collapse != nil {
                    Spacer(minLength: 8)
                    squareFoldPill(expand: expand,
                                   collapse: collapse,
                                   total: total)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity,
               alignment: .topLeading)
        .glassCard(radius: Radius.grid)
    }

    private func squareImageCard(
        _ memo: MemoItem, expand: (() -> Void)?,
        collapse: (() -> Void)?, total: Int
    ) -> some View {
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
            .id(pair.0 ?? pair.1 ?? "-")
            .frame(maxHeight: .infinity)
            // 图区子面按位取角（贴顶只圆上角、与文
            // 区交界直角，内角规矩）。
            .clipShape(CornerRect(tl: Radius.grid,
                                  tr: Radius.grid))
            VStack(alignment: .leading, spacing: 3) {
                Text(memo.title.isEmpty
                     ? Lang.t("list.untitled") : memo.title)
                    // 标题字重 650（Web .img-text
                    // .t 口径，同 squareTextCard
                    // 注，走工厂单点）。
                    .font(FontFactory.font(
                        size: f13,
                        weight: .bold))
                    .foregroundStyle(T.textMain)
                    .lineLimit(1)
                squareTags(memo, small: true)
                // meta 行：文案 + 折叠药丸同行（小差
                // 9，此前收起钮是 meta 行外的独立行
                // 纯文字、纵位差一行）。药丸与文本
                // 方卡同走 squareFoldPill 单点（AUD-
                // A-06：此前图文卡只有收起支、内联
                // 自绘同视觉一份，折叠态缺展开药丸
                // 「展开 · 共 N 条」——Web 两卡渲染
                // 同一 MemoRow、药丸无分类差）。
                HStack(spacing: 6) {
                    Text("\(HomeCardDerivations.shared.ago(for: memo, library: library)) · \(HomeCardDerivations.shared.summary(for: memo, isImage: true, library: library))")
                        .font(FontFactory.font(size: f12, weight: .regular))
                        .foregroundStyle(T.glassLabel)
                        .lineLimit(1)
                    if expand != nil || collapse != nil {
                        Spacer(minLength: 8)
                        squareFoldPill(expand: expand,
                                       collapse: collapse,
                                       total: total)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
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
        .glassCard(radius: Radius.grid)
        .clipShape(RoundedRectangle(cornerRadius: Radius.grid))
    }

    /// 方卡标签行（Web 口径）：只显前 2 个 + 多余计数；
    /// 文本卡 11 号、图文卡 10 号。
    private func squareTags(_ memo: MemoItem,
                            small: Bool) -> some View {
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

    /// 方卡折叠/收起钮（小差 9）：与窄屏同为 meta
    /// 行内 .expand-btn 玻璃药丸（11 号、padding
    /// 4/10、radius 14、glass-label 色）——Web 网
    /// 格与窄屏渲染同一 MemoRow 组件、同一钮；
    /// 此前原生为独立行 12 号 accent 纯文字（C-A6
    /// 当时以「网格无同名对应物」排除，经查排除
    /// 前提不成立）。
    @ViewBuilder
    private func squareFoldPill(
        expand: (() -> Void)?, collapse: (() -> Void)?,
        total: Int
    ) -> some View {
        if let expand {
            Button(Lang.tf("list.expand_n",
                           ["n": ExpandCount.format(total)])) { expand() }
                .font(FontFactory.font(size: f11, weight: .regular))
                .foregroundStyle(T.glassLabel)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .glassControl(radius: Radius.controlS)
                .buttonStyle(.plain)
        } else if let collapse {
            Button(Lang.t("list.collapse")) { collapse() }
                .font(FontFactory.font(size: f11, weight: .regular))
                .foregroundStyle(T.glassLabel)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .glassControl(radius: Radius.controlS)
                .buttonStyle(.plain)
        }
    }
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
                    .id(pair.0 ?? pair.1 ?? "-")
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .clipped()
                    VStack(alignment: .leading, spacing: 3) {
                        titleRow(memo, size: 15)
                        metaRow(memo, isImage: true,
                                expandHint: expandHint,
                                collapseHint: collapseHint)
                    }
                    .frame(maxWidth: .infinity,
                           alignment: .leading)
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 12)
                }
                .glassCard()
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    // 标题字号两卡统一 15（图片卡
                    // 口径，fix_card_align_native_
                    // runtime_20261204 改判：16/15
                    // 分叉直接决定标题显示字数）。
                    titleRow(memo, size: 15)
                    metaRow(memo, isImage: false,
                            expandHint: expandHint,
                            collapseHint: collapseHint)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .glassCard()
            }
        }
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

    private func titleRow(_ memo: MemoItem,
                          size: CGFloat) -> some View {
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
            let layout = HomeTitleRowMath.layout(
                rowWidth: w, pinned: memo.pinned,
                tags: cardTags,
                measure: { text in
                    (text as NSString).size(
                        withAttributes: [.font: chipUIFont]
                    ).width
                })
            HStack(spacing: HomeTitleRowMath.rowSpacing) {
                if memo.pinned {
                    Circle()
                        .fill(T.warning)
                        .frame(width: 6, height: 6)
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
                    .lineLimit(1)
                    .frame(width: layout.titleWidth,
                           alignment: .leading)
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
            }
            // 行高随标题缩放同步（二轮微差）：标题字
            // 号经 titleFontScale 随 Dynamic Type 放
            // 大，行盒同步 20×scale，防大字号档挤压。
            .frame(height: 20 * titleFontScale)
            .onAppear {
                TitleRowDiagGate.record(
                    memoId: memo.id, rowWidth: w,
                    layout: layout, tags: cardTags)
            }
        }
        .frame(height: 20 * titleFontScale)
    }

    /// meta 行（Web 口径）：文本卡「{ago}␣␣{摘要}」双空
    /// 格同段截断；图文卡「{ago} · {摘要}」；折叠提示附尾。
    private func metaRow(
        _ memo: MemoItem, isImage: Bool,
        expandHint: (Int, () -> Void)?,
        collapseHint: (() -> Void)?
    ) -> some View {
        HStack(spacing: 6) {
            Text(isImage
                 ? "\(HomeCardDerivations.shared.ago(for: memo, library: library)) · \(HomeCardDerivations.shared.summary(for: memo, isImage: true, library: library))"
                 : "\(HomeCardDerivations.shared.ago(for: memo, library: library))  \(HomeCardDerivations.shared.summary(for: memo, isImage: false, library: library))")
                .lineLimit(1)
            if expandHint != nil || collapseHint != nil {
                Spacer(minLength: 8)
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
                .foregroundStyle(T.textSecondary.opacity(0.55))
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

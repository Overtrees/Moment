// 首页宽屏网格（SZ216 体量拆分自 MomentHomeGrid.swift
// 迁出，纯搬移零行为变更）：gridHome/子列/方卡。
import Foundation
import SwiftUI
import UIKit

extension ListView {
    // ── 首页宽屏网格（Web 口径）──────────────────
    /// 网格形态：ScrollView + 组块纵排（3/4/5 列、
    /// gap 14、容器上限 DuoChrome.gridContainer
    /// Cap 居中、左右 24；框序 = 内距先于框——
    /// 封顶含内距（三列 856 内容 808 卡宽上限
    /// 260、四/五列 1240 内容 1192），与 Web
    /// border-box 同账，框缘与页眉收轴同消费
    /// cap 令牌 (W−cap)/2）；方卡 aspect 1/1、
    /// radius 26；网格不折叠、组内卡全显流排
    /// （2026-12-22 裁定对齐 Web，折叠只属列
    /// 表形态）。左滑揭示
    /// 删除/置顶、长按进多选（与 List 同口径，
    /// MultiGridCardTail 自研揭示）。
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
                // 竖栏形态（手机横屏/Duo 页眉入
                // 栏）：页眉不在顶部占位、内容用
                // 全高，顶占位 20，右预留见容器
                // 内距（Duo 展开竖入栏同口径）。
                Color.clear.frame(height:
                    duo.homeForm != .inline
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
                    if gridEmptyReady {
                        gridEmpty
                            .id("gridEmpty")
                    }
                }
                // 横内距：手机横屏认缘距单源
                // （852 双侧内距 11、缘距屏 70、
                // 与钮净空 12）；Duo 竖栏右预留
                // 认 railContentReserve、inline
                // 双侧 24，逐形态回落不变。
                .padding(.leading, LandscapeContentEdge
                    .leadingPad(fallback: 24))
                .padding(.trailing, LandscapeContentEdge
                    .trailingPad(fallback: duo.homeForm
                        != .inline
                        ? duo.railContentReserve
                        : 24))
                .frame(maxWidth: duo.gridContainerCap)
                .animation(.spring(
                    response: 0.42,
                    dampingFraction: 0.86),
                    value: duo.gridContainerCap)
                .padding(.bottom, 20)
            }
            .frame(maxWidth: .infinity)
        }
        // 首页指示条隐藏与窄屏 List 同口径
        // （只藏样式、滚动不变、长按拖动随
        // 指示条失去，见 MomentHome 注）。
        .scrollIndicators(.hidden, axes: .vertical)
        .scrollDismissesKeyboard(.interactively)
        .onChange(of: gridEmptyReady) { empty in
            guard empty else { return }
            DiagLog.shared.log(.info,
                "HOME grid empty reveal"
                + " form=\(duo.homeForm.rawValue) src=home")
            withAnimation {
                proxy.scrollTo("gridEmpty",
                               anchor: .center)
            }
        }
        }
    }

    /// 空态就绪门单点（SB-9 普查口径）：空态呈现
    /// 与揭示触发共用同一判据，勿再散写。
    /// 网格子列全显（2026-12-22 裁定）：不经
    /// 折叠派生，组内图/文子列逐卡入格流排，
    /// 与注册对账 cardRows(folding: false) 同
    /// 集同序。
    @ViewBuilder
    private func gridSublist(group: MemoGroup, kind: String,
                             memos: [MemoItem]) -> some View {
        ForEach(memos) { memo in
            squareCard(memo, isImage: kind == "img")
        }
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
                    HStack(spacing: 6) {
                        // 动态天气图标与小组件/锁屏
                        // 同认 Now.symbol 单源。
                        Image(systemName: w.symbol)
                            .font(.system(size: f16))
                            .foregroundStyle(
                                T.iconWeather)
                            .accessibilityHidden(true)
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
    /// 内边距 14；网格不折叠（2026-12-22 裁定），
    /// 无叠卡层、点按打开；左滑揭示删除/置顶、
    /// 长按进多选。
    private func squareCard(
        _ memo: MemoItem, isImage: Bool
    ) -> some View {
        ZStack {
            // 图文分类由 gridSublist 的 kind 下传
            // （组分区同一次判定），卡内不再重探。
            HomeMemoCard(
                memo: memo, library: library,
                metaPrefix: HomeCardDerivations.shared
                    .ago(for: memo, library: library),
                square: true, isImage: isImage)
            .aspectRatio(1, contentMode: .fit)
            // P-06：备忘卡收为单一按钮元素（组合
            // 点在卡面本体、修饰器之前——左滑钮须
            // 保持独立无障碍元素，不入组合）。
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            // 卡面手势收口 MultiGridCardTail
            // （impl_list_multiselect 迁入 + 多选
            // 增量）：点按打开/长按进多选/左滑揭示
            // 置顶/删除（置顶与删除先辞焦 AUD-A-07
            // 经闭包注入；揭示/仲裁见修饰器头注）。
            .modifier(MultiGridCardTail(
                memo: memo, store: multiSelect,
                onOpen: { openMemo(memo) },
                onPin: {
                    resignSearch()
                    library.togglePin(memo)
                },
                onDelete: {
                    resignSearch()
                    library.softRemove(memo)
                },
                onLock: {
                    resignSearch()
                    swipeLockToggle(memo)
                }))
        }
        // 行帧通道（U5）：只报帧；home.row 注
        // 册已收口 syncRowRegistry 对账单点
        // （fix_home_row_registry），行视图不
        // 再自带注册锚点。
        .background(FrameReporter(
            store: rowFrameStore, id: memo.id))
    }
}

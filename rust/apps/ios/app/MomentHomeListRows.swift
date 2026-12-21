// ── 首页列表行派生/行注册对账/撤销 toast（ListView 扩展）（上帝文件第二轮拆分 自 MomentHome.swift 迁出，
// 纯搬移零行为变更；访问级变更与只移证明见本线交付报告） ──
import Foundation
import SwiftUI
import UIKit
extension ListView {
    /// 首页滚动送达（HomeScrollProbe 出口单点）：
    /// 距顶量喂页眉紧凑派生；同点送状态栏引擎重
    /// 估——带下内容随滚动变（卡片穿行带区），答
    /// 案须跟带下实景（fix_statusbar_band_
    /// content）。
    func noteHomeScrolled(_ d: CGFloat) {
        // 帧量测起臂/续命（fix_home_scroll_perf）：
        // 真手指与程序化驱动同经此点，量测会话来源
        // 由场景强制会话覆盖标 drive、平时恒 finger。
        ScrollFrameMeter.shared.noteActivity(
            source: "finger")
        // publish 桶：距顶量发布本身的主线程占用
        // （@Published 发射 + 页眉子树重演的同步段）。
        ScrollPerfBuckets.measure("publish") {
            nav.scroll.offset = d
        }
        StatusBarEngine.shared.inputChanged()
        // 网格左滑揭示随滚动收起（原生同行为）。
        if multiSelect.gridRevealId != nil { multiSelect.gridRevealId = nil }
    }
    func syncHomeSize(_ s: CGSize) {
        // homeW 保留量测宽供页眉居中布局，不作判定源。
        if s.width != nav.homeW { nav.homeW = s.width }
        // 判定源单点：wide/cols 读 DuoChrome.winSize
        // 窗宽（量测宽判宽会令横屏误列、Duo 网格消失）。
        let win = DuoChrome.shared.winSize
        let w = win.width > 0 ? win : s
        // 手机横屏谓词（与 homeForm 同界）：横屏保底入网格。
        let land = w.width > w.height && w.height <= 560
        // 宽谓词 600 与 chromeScale 1.18 同界（网格入口，Web 同值）。
        let wide = w.width >= 600 || land
        let prevWide = nav.homeWide
        let prevCols = nav.homeCols
        if wide != nav.homeWide {
            nav.homeWide = wide
            // 形态切换承载整体替换：距顶量归零重读真值。
            nav.scroll.offset = 0
        }
        // 列数单点 gridCols；未首报时通用公式兜底。
        let cols = win.width > 0
            ? DuoChrome.shared.gridCols
            : (w.width >= 1600 ? 5
                : (w.width >= 1130 ? 4 : 3))
        if cols != nav.homeCols {
            withAnimation(.spring(
                response: 0.42,
                dampingFraction: 0.86)) {
                nav.homeCols = cols
            }
        }
        // 形态/列数真变记一行（winW/geoW 双口径）。
        if wide != prevWide || cols != prevCols {
            DiagLog.shared.log(.info,
                "HOME grid wide=\(wide ? 1 : 0) "
                + "cols=\(cols) "
                + "land=\(land ? 1 : 0) "
                + "winW=\(Int(w.width)) "
                + "geoW=\(Int(s.width)) "
                + "cap=\(Int(DuoChrome.shared.gridContainerCap)) "
                + "f4=\(DuoChrome.shared.gridForcedFour ? 1 : 0) "
                + "h=\(Int(w.height))")
        }
    }
    /// 离开首页前的搜索辞焦（Web input 失焦即收
    /// 起胶囊的同构点）：打开/新建备忘、进设置都经
    /// 此收敛——辞焦后胶囊由焦点派生自动回缩、查
    /// 询词保留（与 Web 一致）。来源记账供 Diag
    /// 归因（见 body 的 onChange 打点）。src 区分
    /// 调用面：手指路径（新建/打开/头像/紧凑标题）
    /// 用缺省 nav；在席边界（EditorSeatRegistry
    /// onSeatChange 钩子，覆盖桥直调宿主 push 等不
    /// 经手指路径的呈现）用 seat——两面共用同一收
    /// 敛本体，不另立第二套辞焦（fix_home_regres-
    /// sions_0957）。
    func resignSearch(src: String = "nav") {
        SearchFocusGate.shared.cancel()
        if searchFocused {
            nav.searchCloseSrc = src
            searchFocused = false
        }
    }
    /// 搜索展开具名入口：tap 行带 form 与 open/
    /// close 行构成定位链（无 tap=命中未达；有
    /// tap 无 verdict=ok 见 SearchFocusGate）。
    /// 全链 info 常开（原 trace 默认关吞决策行）。
    func activateSearch() {
        DiagLog.shared.log(.info,
            "APP search capsule tap form="
            + DuoChrome.shared.homeForm.rawValue)
        searchFocused = true
        SearchFocusGate.shared.arm {
            searchFocused = $0
        }
    }
    /// 新建入口收敛（0.9.50）：四处新建（窄屏空态/新
    /// 建行/宽屏新建卡/宽屏空态）原为同形态五步散写，
    /// 收敛于此——建篇 → 模型 → 落焦意图 → 宿主呈现。
    /// 整个回合包在 disablesAnimations 事务里：新篇入
    /// 列的 List 差分插入不带任何动画，杜绝行插入动
    /// 画与编辑器转场同窗共演（呈现重构定案项）；呈
    /// 现本体经宿主 UIKit push（pushEditor 内记
    /// CREATE dest 戳，时点与旧置位点同回合）。
    func createAndOpen() {
        // 只读入口守卫（救援完整性批，P2-5）：新建
        // 四路收敛于此，只读态一律拦截 + 提示。
        guard !library.readonlyEntryBlocked("create")
        else { return }
        resignSearch()
        var tx = Transaction(animation: nil)
        tx.disablesAnimations = true
        withTransaction(tx) {
            let item = library.create()
            let ed = EditorModel(item: item, library: library)
            ed.armEmptyNewNote() // 新建空笔记武装
            ed.wantsInitialFocus = true
            nav.editorHost.pushEditor(ed, kind: "create") {
                item in openLinkedMemo(item)
            }
        }
    }
    /// 打开既有篇（行/卡点按与右键菜单同路）。
    func openMemo(_ memo: MemoItem) {
        // 只读入口守卫（救援完整性批，P2-5）：列表
        // 卡/网格卡/搜索结果点按与菜单「打开」全经
        // 此漏斗，只读态一律拦截 + 提示，不进编辑页。
        guard !library.readonlyEntryBlocked("open")
        else { return }
        resignSearch()
        // 活动捐赠（线 CN）：用户打开笔记即捐赠
        // 搜索活动（官方配方触发面），与索引条目
        // 同物去重；新建空篇不捐赠（无内容可搜，
        // 保存后经索引漏斗入经典面）。
        SpotlightIndexer.shared
            .donateViewNoteActivity(memo: memo)
        nav.editorHost.pushEditor(
            EditorModel(item: memo, library: library),
            kind: "open") { item in
            openLinkedMemo(item)
        }
    }
    /// 编辑器内关联打开（反链/wiki）：宿主以无动画替
    /// 换栈顶承载（旧同层换 dest 的等价形态）。
    func openLinkedMemo(_ item: MemoItem) {
        SpotlightIndexer.shared
            .donateViewNoteActivity(memo: item)
        nav.editorHost.replaceTopEditor(
            EditorModel(item: item, library: library)) {
            next in openLinkedMemo(next)
        }
    }
    /// 列表首行占位（悬浮页眉的高度补偿）：纯占
    /// 位行——旧版兼作滚动探针本体（几何首读定基
    /// 线）的职责已随基线制退役移交 HomeScroll-
    /// Probe（fix_home_regressions_0957），本行不
    /// 再带任何量测。
    /// 占位账（2026-11-27 复核，fix_home_search_
    /// layout 线 B）：首卡顶目标 = 头像底（顶距 7
    /// + 头像 72 = 79）+ Web 头像下间距 56（.page-
    /// title 底 padding 10 + .container 顶 padding
    /// 46，base.css:76-88/108）= safe+135；本行
    /// 132 + 首行 top inset 3 = 135。旧值 88 只补
    /// 页眉框 82 + 6，头像下间距被吃掉 44 —— 新建
    /// 卡几乎贴着页眉（用户实报「快顶到顶」）；悬
    /// 浮结构本身是 0.9.23 定案、保留，吃掉的纯间
    /// 距段在此补回。网格态占位行同账、值 135
    /// （网格无首行 inset，见 gridHome 注记）。
    /// 首组头紧邻行 bottom inset（AUD-A-08 动态
    /// 规则的唯一输入）：按 body 行序自组头向上
    /// 穷尽——新建卡在位（条件与 body 字面同
    /// 源）时紧邻恒为新建卡（bottom 3）；否则
    /// notice 行在横幅行之下、紧邻组头（6）；
    /// 再否则横幅行（6）；皆无 = loadFailed
    /// 态占位行紧邻（0）。行 bottom 值与各行
    /// 定义单点同源，verify [57] 由定义处提
    /// 取实测值喂量测断言、不另抄数。
    private var firstGroupAboveBottomInset: CGFloat {
        if !library.loadFailed && !library.isReadOnly {
            return 3
        }
        if !library.notice.isEmpty { return 6 }
        if library.isReadOnly { return 6 }
        return 0
    }
    private var spacerRow: some View {
        Color.clear
            .frame(height: 132)
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets())
    }
    private var noticeRow: some View {
        Text(library.notice)
            .font(FontFactory.font(size: f12, weight: .regular))
            .foregroundStyle(T.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 0, leading: 20,
                                      bottom: 6, trailing: 20))
    }
    /// 只读横幅内容（S4，列表/宽屏共用）：常驻告知
    /// + 回安全模式页出口。退出只读的唯一路径 =
    /// 回页后点「尝试正常启动」（prepareNormalStart
    /// 复位），横幅本身不提供切可写钮（防误触）。
    var readonlyBannerContent: some View {
        HStack(spacing: 8) {
            Image(systemName: Icons.lockFill)
                .font(FontFactory.font(size: f11, weight: .regular))
                .foregroundStyle(T.warning)
            Text(Lang.t("rescue.readonly_banner"))
                .font(FontFactory.font(size: f12, weight: .bold))
                .foregroundStyle(T.textMain)
            Spacer(minLength: 0)
            Button(Lang.t("rescue.enter")) {
                library.exitReadOnlyToRescue()
            }
            .font(FontFactory.font(size: f12, weight: .bold))
            .foregroundStyle(T.accent)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    private var readonlyBannerRow: some View {
        readonlyBannerContent
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets(top: 0, leading: 20,
                                      bottom: 6, trailing: 20))
    }
    // 页眉已抽为独立子视图 HomeFloatingHeader
    // （MomentHomeHeader.swift，fix_home_scroll_
    // perf）：只观察 HomeScrollOffset，滚动帧不再
    // 重演本视图 body。紧凑进度纯函数单源仍为
    // HomeHeaderMath。
    /// 组内子列（先图后文）：>2 折叠——首卡 meta 带
    /// 「▼ 展开 N 条」、展开后末卡带「▲ 收起」（Web 口径）。
    /// 子列折叠派生（fix_home_row_registry 立、
    /// fix_single_delete_crash 收口）：shown/
    /// folded 的出处——折叠规则本体在派生核心
    /// HomeRows.fold，本形（网格子列消费）与行
    /// 集派生（HomeRows.cardRows → shownRows/
    /// listRows）同规则同消费，杜绝「渲染一套、
    /// 注册一套」的分叉（旧制注册随行视图走、
    /// 与折叠派生无关，是行面与模型脱钩的一半
    /// 根源）。
    func shownInSublist(
        group: MemoGroup, kind: String,
        memos: [MemoItem]
    ) -> (shown: [MemoItem], folded: Bool) {
        let key = "\(group.id)-\(kind)"
        // 折叠规则单点在派生核心（MomentHome
        // Rows.fold，fix_single_delete_crash）：
        // 本形（网格子列消费）与行集派生同规则，
        // 不许再分叉出第二份 >2/首卡口径。
        let (shownCount, folded) = HomeRows.fold(
            total: memos.count,
            expanded: nav.expandedKeys.contains(key))
        return (Array(memos.prefix(shownCount)), folded)
    }
    /// 组形（行集派生输入）：组装分区在
    /// MemoGroup 单点算清，本形只搬 id 序。
    private var groupShapes: [HomeGroupShape] {
        groups.map {
            HomeGroupShape(
                id: $0.id,
                imageIds: $0.images.map { $0.id },
                textIds: $0.texts.map { $0.id })
        }
    }
    /// 可见备忘 id → 本体（行渲染回查：行阵
    /// 只带 id，渲染按 id 取现行项）。
    private var memosById: [String: MemoItem] {
        Dictionary(uniqueKeysWithValues:
            visibleMemos.map { ($0.id, $0) })
    }
    /// 呈现行集：派生核心 cardRows 单点（组
    /// 序 → 组内图子列 → 文子列，折叠经
    /// HomeRows.fold 同点收窄）；注册对账的唯
    /// 一真值源，与 List 行阵同源（listRows 的
    /// 卡行段即本集，SD141 锁）。
    private var shownRows: [(memo: MemoItem,
                             isImage: Bool,
                             form: String)] {
        let form = nav.homeWide ? "grid" : "list"
        let byId = memosById
        return HomeRows.cardRows(
            groups: groupShapes,
            expandedKeys: nav.expandedKeys)
            .compactMap { row in
                guard let mid = row.memoId,
                      let memo = byId[mid]
                else { return nil }
                return (memo, row.isImageCard, form)
            }
    }
    /// 窄屏 List 行阵（派生核心单点）：结构
    /// 行开关与旧 body 条件逐项同义（横幅 =
    /// isReadOnly、notice = 非空、新建卡 =
    /// !loadFailed && !isReadOnly、底部留白
    /// = 可见非空、空态 = 可见为空 &&
    /// didLoad——空态就绪门 fix_splash_flash_
    /// sequence 口径不变）。本形为 rows 桶计时
    /// 包装（fix_home_scroll_perf），派生本体在
    /// listRowsDerived、逐字不变。
    var listRows: [HomeListRow] {
        ScrollPerfBuckets.measure("rows") {
            listRowsDerived
        }
    }
    private var listRowsDerived: [HomeListRow] {
        // 转场冻结（fix_create_transition_
        // flicker）：在飞期间恒回上次行阵快照
        // ——行阵是 List 的唯一渲染输入，冻结
        // 它即冻结差分面（与 groups 冻结同口
        // 径；快照未立时照常首算）。落定后首
        // 趟派生即按现行库呈现，在飞期的全部
        // 变更一趟收齐。
        if nav.editorFlight,
           !presentMarkStore.lastRows.isEmpty {
            if !presentMarkStore.frozeLogged {
                presentMarkStore.frozeLogged = true
                DiagLog.shared.log(.trace,
                    "HOME derive frozen src=flight")
            }
            return presentMarkStore.lastRows
        }
        let rows = HomeRows.listRows(
            groups: groupShapes,
            expandedKeys: nav.expandedKeys,
            flags: HomeListFlags(
                isReadOnly: library.isReadOnly,
                hasNotice: !library.notice.isEmpty,
                showNewCard: !library.loadFailed
                    && !library.isReadOnly,
                hasVisible: !visibleMemos.isEmpty,
                showEmpty: visibleMemos.isEmpty
                    && library.didLoad))
        presentMarkStore.lastRows = rows
        presentMarkStore.frozeLogged = false
        // 呈现段分段打点 P1（fix_delete_crash_
        // 0981）：行阵签名真变的第一趟派生记耐
        // 久行——本行在盘即证「派生已完成、List
        // diff 未始」，与对账行 P2（rows sync）
        // 之间隔的正是 List 内部差分段；普通行
        // 走 1s 节流、进程在呈现段死亡即丢行，
        // 故走 flushNow 耐久口径。签名只随行集
        // 变（删除/展开/置顶/搜索等低频动作），
        // 常态滚动不触发，同步落盘的代价只在
        // 变更趟发生。
        let sig = rows.map(\.id)
            .joined(separator: ",")
        if presentMarkStore.lastDerivedSig != sig {
            presentMarkStore.lastDerivedSig = sig
            DiagLog.shared.log(.trace,
                "APP home rows derived n=\(rows.count)")
            DiagLog.shared.flushNow()
        }
        return rows
    }
    /// 行阵渲染单点：行视图本体逐项复用既有
    /// 构造件（spacerRow/groupHeader/memoRow
    /// 等一字未动），本点只做行种分发 + 卡行
    /// 按 id 回查本体 + 折叠提示闭包按组键重
    /// 建（与旧 sublist 内提示逐项同体：展开
    /// 插入组键 + 记行、收起移除组键 + 记行）。
    @ViewBuilder
    func listRowView(_ row: HomeListRow)
        -> some View {
        switch row {
        case .topSpacer:
            spacerRow
        case .readonlyBanner:
            readonlyBannerRow
        case .notice:
            noticeRow
        case .newCard:
            newCardRow
        case .groupHeader(let gid, let isFirst):
            // 首组头顶距走动态规则（紧邻行随
            // 横幅/notice/loadFailed 变，AUD-
            // A-08）；后续组头紧邻恒为前组末卡
            // （bottom 3）、同式算得 25（见
            // groupHeader）。
            groupHeader(
                groups.first { $0.id == gid }?.title
                    ?? "",
                topInset: HomeHeaderMath
                    .firstGroupTopInset(
                        aboveBottomInset: isFirst
                            ? firstGroupAboveBottomInset
                            : 3))
        case .card(let mid, let gid, let isImage,
                   let hint):
            // 卡行内容经观察型行视图承载（fix_
            // cover_fid_follow R2）：行内容构造
            // 闭包在行结构变更时由本点注入（构
            // 造本体仍为 memoRow 逐字），行视图
            // 自观察 Library、内容变更即以现查
            // 活值重演构造——与 List 细胞重配置
            // （行身份 diff、不含内容戳）解耦。
            HomeCardRowView(
                library: library,
                memoId: mid,
                liveMemo: { liveMemo($0) },
                content: { memo in
                    let key = "\(gid)-"
                        + (isImage ? "img" : "txt")
                    return AnyView(memoRow(
                        memo, isImage: isImage,
                        expandHint: hintExpand(
                            hint, key: key),
                        collapseHint: hintCollapse(
                            hint, key: key)))
                })
        case .sublistDivider:
            sublistDividerRow
        case .bottomSpacer:
            bottomSpacerRow
        case .emptyState:
            emptyRow
        }
    }
    /// 子列展开单点（fix_scenario_row_lookup）：
    /// 手指路径（列表提示/网格钮）与桥
    /// home.sublist 展开动作同体——机制只此
    /// 一份、Diag 记行同点。
    /// 仅 .expand 携带（计数、组键）；闭包体走
    /// expandSublist 单点。
    private func hintExpand(
        _ hint: HomeRowHint, key: String
    ) -> (Int, () -> Void)? {
        guard case .expand(let count) = hint
        else { return nil }
        return (count, {
            expandSublist(key: key)
        })
    }
    /// 收起提示重建：仅 .collapse 携带组键；
    /// 闭包体走 collapseSublist 单点。
    private func hintCollapse(
        _ hint: HomeRowHint, key: String
    ) -> (() -> Void)? {
        guard case .collapse = hint else { return nil }
        return {
            collapseSublist(key: key)
        }
    }
    /// 折叠子列集（fix_scenario_row_lookup）：
    /// 与 cardRows 同派生同规则（HomeRows.fold
    /// 单点）——折叠中子列的键 + 被折去的 id
    /// 序。注册对账据此挂 home.sublist 面，场
    /// 景行查找经它走真实展开路径补齐折叠盲
    /// 区；本集不入呈现行集，渲染真值不变。
    private var foldedSublists:
        [(key: String, hidden: [String])] {
        var out: [(key: String,
                    hidden: [String])] = []
        for g in groupShapes {
            for (isImage, ids) in
                [(true, g.imageIds),
                 (false, g.textIds)] {
                let key = "\(g.id)-"
                    + (isImage ? "img" : "txt")
                let (shown, folded) =
                    HomeRows.fold(
                        total: ids.count,
                        expanded: nav.expandedKeys
                            .contains(key))
                if folded {
                    out.append((key: key,
                        hidden: Array(
                            ids.dropFirst(shown))))
                }
            }
        }
        return out
    }
    /// 图/文子列间隔行（C-A3，账面 2026-11-27
    /// 二次核正，fix_home_regressions_0957）：
    /// Web 交界逐项 = .img-card margin-bottom
    /// 0（其在 .swipe-wrapper 内恒为末子、
    /// :last-child 归零）+ .swipe-wrapper
    /// margin-bottom 6 + .gap-16 高 16 = 卡缘
    /// 到卡缘 22（base.css:118/191-192/205，
    /// main.rs gap-16 插入点）。旧账「margin
    /// 24 + gap 16 = 40」误把 .list-group 的
    /// 组间 margin-bottom 24 记到子列交界上、
    /// 本行据此定高 34——0.9.57 的 insets 归
    /// 零只治了默认继承段，账面本身多记 18，
    /// 用户装机仍报偏大。原生合成 = 上卡
    /// inset 3 + 本行 16 + 下卡 inset 3 = 22：
    /// insets 3+3 顶 Web 的 wrapper margin 6
    /// （与子列内卡间距同值同源），本行只补
    /// gap-16 本体（高度见下改判）。本行须显
    /// 式零 insets：0.9.36 落码时漏写，系统默
    /// 认 insets 被静默继承（纵向合计 32），
    /// 实测合成 72——用户 0.9.56 实报（定案
    /// fix_home_card_spacing.md）。本 List 全
    /// 行显式声明 insets、零默认依赖，由
    /// verify F30-13 计数锁守；合成值由
    /// F30-14 锚。改判（用户 2026-11-27 真机
    /// 观感裁定，fix_home_grid_landscape）：
    /// 卡缘到卡缘 22 → 12，覆盖 Web parity
    /// 的 22（上账留痕不删）；本行高按新账反
    /// 推 = 12 − 3 − 3 = 6。同子列内卡间距
    /// （insets 3+3 = 6）与网格 gap 14 不在
    /// 此裁定面、未动。自 List 内联块抽为构
    /// 造件（fix_single_delete_crash 行阵渲
    /// 染单点消费），度量逐字不变。
    private var sublistDividerRow: some View {
        Color.clear
            .frame(height: 6)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }
    /// 列表底部留白行（C-A8）：末卡 inset 3 +
    /// 本行 17 = 20（Web .container padding-
    /// bottom）。自 List 内联块抽为构造件，
    /// 度量逐字不变。
    private var bottomSpacerRow: some View {
        Color.clear
            .frame(height: 17)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }

    /// 对账签名：呈现行集的 id/形态/判图/封
    /// 面源串 + 折叠子列集串（fix_scenario_
    /// row_lookup 扩面）——集变、形态切换
    /// （宽窄）、判图迁移（图↔文子列）、图行
    /// 封面源变更、折叠隐藏集变更任一发生即
    /// 变；标题/置顶变化不入签名（状态闭包
    /// 现查模型，不靠重注册保鲜）。
    /// 封面源分量（fix_cover_fid_follow 改判）：
    /// 旧注把封面变化一并排除，其立论只对
    /// home.row 条目成立（闭包现查）；对账同
    /// 点兼任的封面驻留呈报吃调用时刻快照集
    /// （updateHomeCoverPins 无 live 读法），
    /// 封面源不变签名即不重呈报——0.9.99 装机
    /// 第 6 步实证：备忘首图换 fid 后 pin 集恒
    /// 旧、新封面永不入驻留。故图行签名附封面
    /// 源键（与呈报本体同一派生出处），封面
    /// 源一变对账即重跑、呈报收新集（呈报内
    /// 部集比对自守、未变空转如旧）。
    var rowSyncSignature: String {
        // rows 桶（fix_home_scroll_perf）：签名派
        // 生（shownRows 全行 join）逐次入桶。
        ScrollPerfBuckets.measure("rows") {
            rowSyncSignatureDerived
        }
    }

    private var rowSyncSignatureDerived: String {
        let cards = shownRows.map { row in
            var s = "\(row.memo.id)|\(row.form)|"
                + "\(row.isImage ? 1 : 0)"
            if row.isImage {
                let pair = HomeCardDerivations.shared
                    .cover(for: row.memo, library: library)
                s += "|\(pair.0 ?? pair.1 ?? "-")"
            }
            return s
        }.joined(separator: ",")
        // 折叠集分量（fix_scenario_row_lookup）：
        // 对账管辖面已扩至折叠子列面，触发签名
        // 须同面覆盖——隐藏集一变即触发对账，
        // 子列面 hidden 集不吃陈旧值。
        let folded = foldedSublists.map {
            "\($0.key):"
                + $0.hidden.joined(separator: ",")
        }.joined(separator: ";")
        return cards + "##" + folded
    }

    /// 行面状态/动作的模型现查（注册条目闭包
    /// 恒经此读活值，不吃注册时刻的备忘快照）。
    /// 索引化（fix_home_scroll_perf）：旧形为
    /// library.memos.first 线性扫——每行每次物
    /// 化 O(N)、滚动中构成「行数 × 全库」乘积
    /// 项；改随 memosVersion 懒重建的字典 O(1)
    /// 查（id 唯一，字典值即线性扫首命中，逐项
    /// 等价；重建口径与 memosById 同构造）。
    private func liveMemo(_ id: String)
        -> MemoItem? {
        if memoIndexStore.version
            != library.memosVersion {
            memoIndexStore.version =
                library.memosVersion
            memoIndexStore.byId = Dictionary(
                uniqueKeysWithValues:
                    library.memos.map { ($0.id, $0) })
        }
        return memoIndexStore.byId[id]
    }

    /// home.row 条目构造单点（fix_home_row_
    /// registry）：动作与左滑菜单/网格菜单同
    /// 体（resignSearch + 模型单点、open 经
    /// openMemo 漏斗），与旧锚点条目逐项等
    /// 价，唯状态/动作改经 liveMemo 现查、
    /// frameInWindow 仍读行帧通道。
    private func makeRowEntry(
        _ row: (memo: MemoItem, isImage: Bool,
                form: String)
    ) -> UITestSurfaceEntry {
        let id = row.memo.id
        var state: [String: () -> String] = [
            "form": { row.form },
            "isImage": {
                liveMemo(id).map {
                    $0.hasImageShape(
                        names: library.attachmentNames,
                        types: library.attachmentTypes)
                        ? "true" : "false"
                } ?? ""
            },
            "pinned": {
                liveMemo(id).map {
                    $0.pinned ? "true" : "false"
                } ?? ""
            },
            "title": { liveMemo(id)?.title ?? "" },
            // 卡面标签集回读（fix_hashtag_list_
            // surface 检测路）：派生缓存同源。
            "tags": { liveMemo(id).map {
                HomeCardDerivations.shared.tagsJoined(
                    for: $0, library: library)
            } ?? "" },
            // 多选态回读（impl_list_multiselect
            // 交互态核对面）：本行勾选与模式在位。
            "multiSelected": {
                multiSelect.selection.contains(id)
                    ? "true" : "false"
            },
            "multiActive": {
                multiSelect.active ? "true" : "false"
            },
            "coverFileId": {
                liveMemo(id).map {
                    // 落盘态口径（fix_persist_
                    // premutation_leak）：与 row-
                    // sync 呈报同源取账本封面对。
                    (library.persistedCoverPair($0)
                        ?? $0.coverPair(
                            names: library.attachmentNames,
                            types: library.attachmentTypes)).0
                        ?? ""
                } ?? ""
            },
        ]
        if row.form == "list" {
            // 行卡圆角派生回读（HOM-17）：与旧
            // 列表行条目同键同值（Radius.cardL）。
            state["radius"] = { "\(Radius.cardL)" }
        }
        return UITestSurfaceEntry(
            id: "home.row", kind: "row",
            instance: id,
            frameInWindow: {
                rowFrameStore.frames[id]
            },
            actions: [
                "pin": { _ in
                    guard let m = liveMemo(id)
                    else { return }
                    resignSearch()
                    library.togglePin(m)
                },
                "delete": { _ in
                    guard let m = liveMemo(id)
                    else { return }
                    resignSearch()
                    library.softRemove(m)
                },
                "open": { _ in
                    guard let m = liveMemo(id)
                    else { return }
                    openMemo(m)
                },
                // 多选进入/切换（impl_list_multi-
                // select 场景驱动面）：未在多选态 =
                // 长按进入的等价动作；在多选态 =
                // 点按切换勾选。与行手势同出
                // MultiSelectStore 单点。
                "multiSelect": { _ in
                    if multiSelect.active {
                        toggleMultiSelect(id: id)
                    } else {
                        enterMultiSelect(id: id)
                    }
                },
            ],
            state: state)
    }

    /// 单行注销（注册与帧同点收口）：条目摘除
    /// 的同一笔把行帧清掉——帧不再有独立于注
    /// 册面的寿命（旧制帧永不清是幽灵行带帧
    /// 污染 home_geometry 量测的直接通道）。
    private func unregisterRow(_ id: String) {
        if let owner =
            rowRegistryStore.owners[id] {
            UITestRegistry.shared.unregister(
                owner: owner)
            rowRegistryStore.owners[id] = nil
        }
        rowFrameStore.frames[id] = nil
        rowFrameStore.liveTokens[id] = nil
    }

    /// home.sublist 条目构造（fix_scenario_
    /// row_lookup）：折叠子列的桥面——展开动
    /// 作同出 expandSublist 单点；状态回读隐
    /// 藏集（场景据此定位被折行所属子列）与
    /// 展开态。只在折叠成立时存在，对账摘除。
    private func makeSublistEntry(
        key: String, hidden: [String]
    ) -> UITestSurfaceEntry {
        UITestSurfaceEntry(
            id: "home.sublist", kind: "sublist",
            instance: key,
            actions: [
                "expand": { _ in
                    expandSublist(key: key)
                },
            ],
            state: [
                "hiddenIds": {
                    hidden.joined(separator: ",")
                },
                "expanded": {
                    nav.expandedKeys.contains(key)
                        ? "true" : "false"
                },
            ])
    }

    /// 折叠子列面注销（与行面同点收口）。
    private func unregisterSublist(
        _ key: String) {
        if let owner = rowRegistryStore
            .sublistOwners[key] {
            UITestRegistry.shared.unregister(
                owner: owner)
            rowRegistryStore
                .sublistOwners[key] = nil
        }
    }

    /// 注册对账（fix_home_row_registry 单点）：
    /// 管辖集与呈现行集对齐——集外注销（连
    /// 帧）、集内以稳定 owner 重注册（条目闭
    /// 包保鲜）；增减非空记一行结果侧 Diag。
    /// 同点兼作呈现封面驻留更新（fix_create_
    /// transition_flicker）：呈现集是封面驻留
    /// 兴趣的唯一真值源，对账即集落定点——呈
    /// 现图卡的封面源键集（fid 与 URL 同列，
    /// feat_media_scheduling）随对账呈
    /// MediaDecode 更新（集未变在其内空
    /// 转），封面面此后任何重挂载恒同步直
    /// 达、不押解码池的尽力驻留。
    func syncRowRegistry() {
        let shown = shownRows
        let coverSources: [ImageSourceKey] =
            shown.filter { $0.isImage }
                .compactMap { row in
                    // 呈报口径（fix_persist_
                    // premutation_leak）：封面源
                    // 集取落盘态账本——编辑防抖窗
                    // 内的未落盘换图不先行呈报、
                    // 落盘后随对账收敛（S10）；无
                    // 账回退现行项口径。
                    let pair = library
                        .persistedCoverPair(row.memo)
                        ?? row.memo.coverPair(
                            names: library.attachmentNames,
                            types: library.attachmentTypes)
                    guard pair.0 != nil
                            || pair.1 != nil
                    else { return nil }
                    return ImageSourceKey(
                        fileId: pair.0,
                        urlString: pair.1)
                }
        MediaDecode.updateHomeCoverPins(
            sources: coverSources,
            library: library)
        // 对账调用记行（fix_cover_register_
        // forensics 取证面）：旧形态仅行集增减
        // 非空才记行，封面源集的每次呈报内容无
        // 账——第 6 步三版同红时无从判「签名未
        // 变（未调用）」与「调用了但集仍旧」。
        // 每次调用记一行呈报源键集（调用点 =
        // 在位 + 签名变化两处，低频）。记行置
        // 呈报调用之后：呈报的正是此集、语义
        // 不变，且不挤占 CF202 homepin_drive
        // 的段窗口（span=900）。
        DiagLog.shared.log(.trace,
            "APP home rowsync covers="
            + coverSources.map {
                $0.fileId ?? $0.urlString ?? "-"
            }.joined(separator: ",")
            + " n=\(shown.count)")
        let want = Set(shown.map { $0.memo.id })
        var added = 0
        var removed = 0
        for id in Array(rowRegistryStore
            .owners.keys) where !want.contains(id) {
            unregisterRow(id)
            removed += 1
        }
        for row in shown {
            if rowRegistryStore
                .owners[row.memo.id] == nil {
                rowRegistryStore
                    .owners[row.memo.id] = UUID()
                added += 1
            }
            UITestRegistry.shared.register(
                makeRowEntry(row),
                owner: rowRegistryStore
                    .owners[row.memo.id]!)
        }
        if added > 0 || removed > 0 {
            DiagLog.shared.log(.trace,
                "APP home rows sync "
                + "+\(added) -\(removed) "
                + "n=\(shown.count)")
            // 呈现段分段打点 P2（fix_delete_
            // crash_0981）：对账行升耐久口径——
            // 本行在盘即证呈现对账已跑完；旧形
            // 态走 1s 节流时，进程死于对账后、
            // 刷盘前与「未跑到对账」在盘上不可
            // 分（0.9.81 事故定界的证据缺口），
            // 本行起同点刷盘收口。
            DiagLog.shared.flushNow()
        }
        // 折叠子列面对账（fix_scenario_row_
        // lookup）：与行面同一对账点——集外注
        // 销、集内以稳定 owner 重注册（条目随
        // 每趟对账以现行 hidden 集重铸）。
        let foldedNow = foldedSublists
        let wantKeys = Set(foldedNow.map {
            $0.key
        })
        for key in Array(rowRegistryStore
            .sublistOwners.keys)
        where !wantKeys.contains(key) {
            unregisterSublist(key)
        }
        for f in foldedNow {
            if rowRegistryStore
                .sublistOwners[f.key] == nil {
                rowRegistryStore
                    .sublistOwners[f.key] = UUID()
            }
            UITestRegistry.shared.register(
                makeSublistEntry(
                    key: f.key, hidden: f.hidden),
                owner: rowRegistryStore
                    .sublistOwners[f.key]!)
        }
    }

    /// 离场全注销（ListView 退出层级时行面不
    /// 留跨场残影）。
    func clearRowRegistry() {
        for id in Array(rowRegistryStore
            .owners.keys) {
            unregisterRow(id)
        }
        for key in Array(rowRegistryStore
            .sublistOwners.keys) {
            unregisterSublist(key)
        }
    }

    var undoToast: some View {
        // 全宽条（C-A1，Web .backup-toast）：左右 16、
        // 底 = safe + 16（根 ZStack 底即 safe 底）、
        // radius 28 overlay 档、padding 14/16、gap 10、
        // 删除图标 19、文字 14/500、撤销钮 14/600 带
        // padding 6/10。此前居中胶囊无图标为自创形态。
        HStack(spacing: 10) {
            Image(systemName: Icons.trash)
                .font(FontFactory.font(size: f19, weight: .regular))
                .foregroundStyle(T.textMain)
            Text(library.undoToastGroup.count > 1
                 ? Lang.tf("list.deleted_toast_n",
                     ["n": String(
                        library.undoToastGroup.count)])
                 : Lang.t("list.deleted_toast"))
                .font(FontFactory.font(size: groupFontSize, weight: .regular))
                .foregroundStyle(T.textMain)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
            Button(Lang.t("action.undo")) {
                // 撤销 = 恢复 toast 呈现的本篇，走
                // 回收页恢复同一核心操作（feat_
                // recycle_bin）；toast 已退场时此钮
                // 不可达，无「过期触发迁移」一说。
                // 批量软删（多选删除）时撤销组非空：
                // 整组恢复走 restoreUndoToastGroup
                // 同一核心逐篇恢复（impl_list_
                // multiselect）。
                if library.undoToastGroup.count > 1 {
                    library.restoreUndoToastGroup()
                } else if let id = library.undoToastId {
                    library.restorePendingDeletion(id: id)
                }
            }
                .font(FontFactory.font(size: groupFontSize,
                              weight: .bold))
                .foregroundStyle(T.accent)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .buttonStyle(CardPressStyle())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .overlayCard(radius: Radius.panel)
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        // 进场（Web 口径）：220ms 弹簧上滑 + 淡入。
        .transition(.move(edge: .bottom)
            .combined(with: .opacity))
    }

}

/// 首页列表卡行的观察型承载（fix_cover_fid_
/// follow R2，内容变更收敛单点）：List 细胞的
/// 重配置由行身份（HomeListRow：id/组/判图/
/// 提示，不含内容戳）的 Equatable diff 决定，
/// 内容变更在行集/序不变时不达行内容——行内
/// ItemImageView 的 onChange(of: fileId) 机制
/// 完好却永不被喂新值（0.9.99 装机第 6 步实
/// 证：首图换 fid 后封面恒旧、标题/摘要同
/// 冻）。本视图以 memoId 为身份自观察 Library
/// （memos 为 @Published、persist 回写即发
/// 布），body 经 ListView 注入的 liveMemo 现
/// 查活值、再以注入的内容构造闭包（本体 =
/// ListView.memoRow 逐字）成行：内容变更事
/// 件 → 行重演 → 封面/文面收新输入，既有
/// onChange 链（重载 + 重登记）自然跟随。
/// 行身份与 List diff 面零变化（不以内容戳
/// 入身份——避行移除 diff 死亡窗类）；构造
/// 闭包捕获的 ListView 依赖（library/nav/
/// rowFrameStore）全为引用、恒指现行对象。
/// 行封面源跟踪盒（fix_cover_register_
/// forensics 取证面）：HomeCardRowView 上次
/// body 求值见到的封面源键——普通 var 不发
/// 布，写入不触发重演（属主盒同式，见
/// FaceOwnerBox）。
final class HomeRowCoverTrack: ObservableObject {
    var lastKey: String?
}

struct HomeCardRowView: View {
    @ObservedObject var library: Library
    let memoId: String
    let liveMemo: (String) -> MemoItem?
    let content: (MemoItem) -> AnyView
    @StateObject private var coverTrack =
        HomeRowCoverTrack()

    var body: some View {
        Group {
            if let memo = liveMemo(memoId) {
                let _ = trackCover(memo)
                content(memo)
            }
        }
    }

    /// 封面源变更记行（取证面）：行 body 以新
    /// 封面源求值的那一趟记一行——R2 观察通
    /// 道是否把新值送达行内容，在 Diag 的唯
    /// 一落点（派生与 memoRow 同出处缓存、恒
    /// 同值；仅变更时记行，常态静默）。
    private func trackCover(_ memo: MemoItem) {
        let pair = HomeCardDerivations.shared
            .cover(for: memo, library: library)
        let key = pair.0 ?? pair.1 ?? "-"
        if let old = coverTrack.lastKey, old != key {
            DiagLog.shared.log(.trace,
                "APP home rowcover "
                + "memo=\(memoId) \(old)->\(key)")
        }
        coverTrack.lastKey = key
    }
}

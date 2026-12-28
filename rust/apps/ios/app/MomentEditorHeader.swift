// 编辑器页眉（上帝文件第二轮拆分自 MomentEditorView.swift
// 迁出，纯搬移零行为变更）。EditorHeaderView 整段迁出：
// 原为 EditorView 嵌套类型，迁出后作顶层类型（段内自洽、
// 消费点 EditorView body 的无限定名引用不变）。
import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

    // 页眉结构（根治）：单行 HStack = 返回钮 / 坞 / 更多
    // 钮，两侧等宽 Spacer 使坞居中、三者同顶线。旧
    // ZStack 叠层形态在真机上两钮不呈现（用户截图实
    // 证），弃用叠层、改流式同行布局，构造上不可能丢钮。
/// 编辑页页眉（独立视图结构体）：滚动偏移的观察隔离
/// 在此——scrollY 每帧变化只重演算页眉子树，不再连带
/// 整个块列表（长笔记滚动卡死/掉帧的根治；审计外
/// 用户实报「有些笔记滚动不了」）。
struct EditorHeaderView: View {
    @ObservedObject var editor: EditorModel
    @ObservedObject var ui: EditorView.EditorUI
    @ObservedObject var scroll: EditorScrollState
    // 语言观察（fix_i18n_live_refresh，[197]）：
    // 本头重演算同时驱动 TitleTextField 的
    // updateUIView（占位「无标题」经 applyFont
    // 刷新），缺观察时标题占位亦冻结旧语言。
    @EnvironmentObject private var langStore: LangStore
    /// 返回出口（0.9.50）：EditorView.onClose 下传，
    /// 由转场宿主 pop；在位时优先于环境 dismiss
    /// （呈现已改 UIKit push，dismiss 口径不作数）。
    var onBack: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    /// 标题焦点状态位（B-4 路径 B）：单一真相在
    /// TitleFieldControl（普通 Bool 状态）；字段
    /// 执行器（TitleTextField）据此 become/
    /// resign，真实第一响应者经委托回调收敛回
    /// 写。@FocusState 管不了 representable 字
    /// 段故退场；段内读点经 titleFocused 别名保
    /// 持不变（坞锁存/宽度/截断派生同源）。
    // 线E F3：控制面归 EditorUI 单源持有，
    // 本段只留别名（内容顶/mdBar 同读焦点）。
    private var titleControl: TitleFieldControl {
        ui.titleControl
    }
    private var titleFocused: Bool {
        titleControl.focused
    }
    /// 输入带单谓词（线E F3，模型单派生）：
    /// 坞让位与内容顶回收、mdBar 同认本值，
    /// 横屏门认 DuoChrome 令牌，动画同拍。
    private var inputBandActive: Bool {
        duo.editorDockLandscapeCompact
            && editor.inputBandActive(
                kbVisible: ui.kbVisible,
                titleFocused: titleFocused)
    }

    /// 页眉量测通道（0.9.48，治 S2）：页眉可用宽只
    /// 被本视图的标题胶囊（capsuleWidth）消费，独立
    /// 观察对象自消费——旧实现经 EditorUI.headerW
    /// （@Published）回写，首帧量得即整页 body 多一
    /// 轮（T4）。与 scrollState 的隔离口径同理：量
    /// 测发布只失效消费它的子树。
    final class HeaderMeasure: ObservableObject {
        @Published var headerW: CGFloat = 0
    }
    @StateObject private var measure = HeaderMeasure()

    // 文字大小跟随系统（Dynamic Type 全量实装，
    // impl_dynamic_type_full）：页眉内无语义样式
    // 等值的字号走 ScaledMetric——f14 与标题字
    // 段字体（Marks.dynFont(size: 14, weight:
    // .bold)，.body 样式）同缩放比、f10 与
    // meta 量测字体（dynFont(size: 10, style:
    // .caption2)）同缩放比，渲染与量测恒同源。
    @ScaledMetric(relativeTo: .body)
    private var f14: CGFloat = 14
    @ScaledMetric(relativeTo: .caption2)
    private var f10: CGFloat = 10
    @ScaledMetric(relativeTo: .title2)
    var f22: CGFloat = 22
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .caption)
    private var f12: CGFloat = 12
    @ScaledMetric(relativeTo: .caption2)
    private var f11: CGFloat = 11
    @ScaledMetric(relativeTo: .footnote)
    private var f13: CGFloat = 13
    @ScaledMetric(relativeTo: .subheadline)
    private var f15: CGFloat = 15
    @ScaledMetric(relativeTo: .title3)
    private var f20: CGFloat = 20
    // 字体代次观察（fix_dynamic_type_follow）：类
    // 别变更时页眉重演算——TitleTextField 的
    // updateUIView 随之刷新字体三面、胶囊宽量测
    // 以新档 dynFont 重算。
    @ObservedObject private var fontHub = FontHub.shared
    // Duo 竖栏在位（fix_duo_folded_immersive）：
    // 返回/更多迁竖栏，标题坞恢复原布局。
    @ObservedObject var duo = DuoChrome.shared

    /// 坞态实时派生：认滚动状态布尔边沿（阈值
    /// 字面在 EditorScrollState 单点，T24-3 锁）。
    private var liveDockCompact: Bool {
        scroll.dockCompact
    }

    /// 会话锁存（横排点按卡死根治，定案 fix_title_
    /// compact_freeze.md）：标题会话开始那一刻的坞
    /// 态，整场保持不变。非会话期由 onAppear、滚
    /// 动变化、失焦三点同步为实时值；会话期内无
    /// 任何写者。这是 Web S7 的结构等价——Web 驱
    /// 动坞布局的是 ed_scroll 信号，编辑期滚动处
    /// 理只记抑制行、根本不写该信号，布局值冻结
    /// 在会话起点，失焦后由后续滚动按当刻值归
    /// 位。旧实现是活公式（紧凑 = 滚动过阈值 且
    /// 非编辑中）：紧凑态点按置焦的同一更新内公
    /// 式由真翻假，headerOverlay 在横/竖两分支间
    /// 换结构，焦点事务中的 TextField 随之销毁
    /// 重建——.focused 的目标视图其结构身份是焦
    /// 点值本身的函数（自指涉），横排点按必
    /// 卡死。锁存与计数由 ObservableObject 承载。
    final class DockSession: ObservableObject {
        @Published var latchedCompact = false
        /// 坞分支翻转计数（面包屑）：分支每次真
        /// 翻转 +1 并随翻转行入 Diag；若再现风
        /// 暴，任意一行上的计数即量级证据（与
        /// Web dockflip 逐翻转记行同口径）。
        @Published var flipCount = 0
    }
    @StateObject private var dockSession = DockSession()

    /// 坞分支（单点）：会话中读锁存、非会话读实
    /// 时。headerOverlay、capsuleWidth 与动画值
    /// 共用此派生，防口径漂移。
    private var dockCompact: Bool {
        titleFocused ? dockSession.latchedCompact : liveDockCompact
    }

    var body: some View {
        ZStack {
            headerOverlay
            // Esc 收口的键盘入口（隐形钮，仅硬件键盘）。
            Button("") { handleEscape() }
                .keyboardShortcut(.escape, modifiers: [])
                .opacity(0)
                .frame(width: 0, height: 0)
        }
        // 自检驱动注册（U1）：editor.view 面锚点
        // 挂页眉（编辑器在位期间页眉恒在层级，
        // 注册点即整篇编辑器的在位事实）——
        // frame 读 EditorUI 的 viewW/viewH 量
        // 测，close 走 closeEditor 具名入口，状
        // 态读直取编辑器模型与在席分叉判定。
        .background(UITestAnchor(providesFrame: true) {
            UITestSurfaceEntry(
                id: "editor.view", kind: "editor",
                instance: "-",
                frameInWindow: {
                    ui.viewW > 0
                        ? CGRect(x: 0, y: 0,
                                 width: ui.viewW,
                                 height: ui.viewH)
                        : nil
                },
                actions: [
                    "close": { _ in closeEditor() },
                ],
                state: [
                    "memoId": { editor.item.id },
                    "title": { editor.title },
                    "dirty": {
                        BridgeEditorSeat.isDiverged(
                            editor: editor,
                            library: editor.library)
                            ? "true" : "false"
                    },
                    "focusBlockId": {
                        editor.focusBlockId ?? ""
                    },
                    "draggingId": {
                        editor.draggingId ?? ""
                    },
                    // 卡编辑态在席回读（fix_card_
                    // edit_chrome_lifecycle 场景断
                    // 言源：状态机单点直读）。
                    "cardEditBlockId": {
                        editor.cardEditBlockId ?? ""
                    },
                    // U4a 注册面扩展：坞态与滚动量
                    // （EDT-06 紧凑变体断言源——坞态
                    // 是页眉派生、滚动量在独立滚动
                    // 状态对象，均只此处可读）。
                    "dockCompact": {
                        dockCompact ? "true" : "false"
                    },
                    "scrollY": { "\(scroll.scrollY)" },
                ])
        })
        // 紧凑态切换 0.25s 缓动（Web 口径）。
        .animation(.easeInOut(duration: 0.25),
                   value: dockCompact)
        // 形态切换坞插值只认同尺寸手动开/关；
        // 旋转翻转（wide/homeForm）不叠动画，
        // 认系统旋转过渡（半黑过渡根治）。
        .animation(ui.wideSwitchAnimated
            ? .easeInOut(duration: 0.3) : nil,
                   value: ui.wide)
        // —— 会话锁存的同步点与翻转面包屑（写者纪
        // 律见 DockSession 注释：同步写仅此三处，
        // F28-3 锁写者封闭）——
        .onAppear { dockSession.latchedCompact = liveDockCompact }
        .onChange(of: scroll.dockCompact) { _ in
            // 非会话期锁存跟随实时；会话期不写（冻
            // 结即 S7 抑制的落点）。值未变不写，免
            // 滚动帧频下无谓失效。
            if !titleFocused
                && dockSession.latchedCompact != liveDockCompact {
                dockSession.latchedCompact = liveDockCompact
            }
        }
        .onChange(of: titleControl.focused) { f in
            // 失焦归位：锁存同步回当刻实时值，分支
            // 随当刻滚动位置重定（Web 失焦后由后续
            // 滚动归位的即时等价）。
            if !f { dockSession.latchedCompact = liveDockCompact }
        }
        .onChange(of: dockCompact) { c in
            dockSession.flipCount += 1
            DiagLog.shared.log(.trace,
                "EDIT dockflip compact=\(c ? 1 : 0) "
                + "src=\(titleFocused ? "session" : "scroll") "
                + "n=\(dockSession.flipCount)")
        }
    }

private var backButton: some View {
    Button {
        closeEditor()
    } label: {
        Image(systemName: Icons.chevronLeft)
            .font(FontFactory.font(
                size: f22 * duo.chromeScale,
                weight: .bold))
            .foregroundStyle(T.textMain)
            .frame(width: 46 * duo.chromeScale,
                   height: 46 * duo.chromeScale)
            .glassControl(radius: Radius.pill)
    }
    // 无障碍标签（audit_full_20261129 G-9）：
    // 包内既有 editor.back_aria 键此前零消费。
    .accessibilityLabel(Lang.t("editor.back_aria"))
    // 返回钮帧量测（线 S）：自检采样认实测帧，
    // 非 @Published 回写与 moreBtnFrame 同纪律。
    .modifier(FrameMeasure { ui.backBtnFrame = $0 })
}

/// 标题坞：非紧凑竖排、紧凑/横屏横排。
@ViewBuilder
private var titleDock: some View {
    // 手机横屏恒横排坞，meta 不渲染。
    if dockCompact
        || duo.editorDockLandscapeCompact {
        HStack(spacing: 8) {
            avatarButton
            titleCapsule(compact: true)
        }
        .transition(.identity)
    } else {
        VStack(spacing: 6) {
            avatarButton
            titleCapsule(compact: false)
        }
        .transition(.identity)
    }
}

/// Duo 竖栏形态：标题坞恢复原布局居中于内容区，
/// 返回/更多竖排进侧边竖栏系统簇下方，玻璃圆钮
/// 同径同距与顶栏一致；背景延展保持。
private var railHeaderOverlay: some View {
    ZStack(alignment: .topTrailing) {
        HStack(alignment: .top, spacing: 0) {
            Spacer(minLength: 0)
            titleDock
            Spacer(minLength: 0)
        }
        // 横屏输入态坞让位（2026-12-28 真机
        // 双栏打字可见带只剩约三行）：正文键
        // 盘在位时标题坞淡出不占带，内容顶
        // 同谓词回收（EditorView.landscape-
        // KbInputBand 同账，标题编辑不入本支
        // ——标题焦点在位时坞恒显）；右竖栏
        // 返回/更多/完成钮不动，收键盘坞回。
        .opacity(inputBandActive ? 0 : 1)
        .allowsHitTesting(!inputBandActive)
        .animation(.easeInOut(duration: 0.25),
                   value: inputBandActive)
        .padding(.top, duo.chromeTopPad)
        // 无障碍顺序显式排序（方案 A）：竖栏
        // ZStack 子序为坞→钮列，与 inline 的
        // 返回→坞→更多分叉；sortPriority 高者
        // 先读，恒返回(3)→坞(2)→更多(1)。
        .accessibilitySortPriority(2)
        VStack(spacing: DuoChrome.railSpacing) {
            backButton
                .accessibilitySortPriority(3)
            moreCapsule
                .accessibilitySortPriority(1)
        }
        .frame(width: duo.railColumnWidth)
        .padding(.top, duo.railTopPad)
        .padding(.trailing, duo.railTrailingPad)
        .offset(x: duo.railOffsetX)
    }
    .frame(maxWidth: .infinity, alignment: .topTrailing)
    .background {
        GeometryReader { geo in
            Color.clear
                .onAppear { measure.headerW = geo.size.width }
                .onChange(of: geo.size.width) { w in
                    measure.headerW = w
                }
        }
    }
}

@ViewBuilder
private var headerOverlay: some View {
  // 形态单点（方案 A，2026-12-26 裁定）：与
  // 首页/子页同判 homeForm != .inline——手机
  // 横屏返回/更多入右竖栏（顶距/钮距/钮心认
  // DuoChrome 竖栏令牌单点），坞居中不变；
  // 竖屏 inline 逐值不变。hasRail 单判会把
  // 手机横屏灵动岛侧安全区误认 Duo 竖栏，故
  // 恒经 homeForm 派生（DuoChrome 注同账）。
  if duo.homeForm != .inline {
    railHeaderOverlay
  } else {
    HStack(alignment: .top, spacing: 0) {
        backButton
        // 与坞紧贴（Spacer 0）：Web 坞 left/right 62
        // 恰与钮外缘紧贴（62 对 62）；留 8 间隔会使
        // 胶囊宽上限比横排实际可用多 16，长标题顶限
        // 时溢出、胶囊被挤出横排（用户实报定因）。
        Spacer(minLength: 0)
        // 紧凑态（Web .editor-title-dock.scrolled
        // 真值）：同一坞转横排——头像 72 不变、胶囊
        // 66 不变、gap 8、仅 meta 行 display:none。
        // 旧自创小胶囊（头像 32 + 高 46）与 Web 两
        // 模两样，整套弃用、两态共用同一坞组件。
        titleDock
        Spacer(minLength: 0)
        moreCapsule
    }
    .padding(.horizontal, 16)
    .padding(.top, duo.chromeTopPad)
    .background {
        GeometryReader { geo in
            Color.clear
                .onAppear { measure.headerW = geo.size.width }
                .onChange(of: geo.size.width) { w in
                    measure.headerW = w
                }
        }
    }
  }
}

/// 标题提交（Web 口径）：仅失焦/回车提交，编辑中不落
/// 盘；非编辑态超 10 字截断显示。
/// Esc 收口（E5，Web 口径）：硬件键盘 Esc 按浮层
/// 优先级关闭——链接表单 > 斜杠面板 > 卡菜单 >
/// 卡编辑态 > 背景色底表 > 菜单/导出面板 > 标题
/// 编辑（还原草稿并失焦，标题 Esc 还原为 Web
/// 标题控制器口径）。卡两支为 fix_card_edit_
/// chrome_lifecycle 补入（Web overlay.rs 同序，
/// 旧链缺失、Esc 对卡编辑态无出口）。
private func handleEscape() {
    if editor.linkFormBlockId != nil {
        // linkFieldFocused 复位归 linkFormPanel
        // onDisappear（本面不在 EditorView 作用域）。
        editor.closePanel(restore: .snapshot,
                          via: "link-esc")
        return
    }
    if editor.slashBlockId != nil {
        editor.invalidateSlashSession(
            reason: "escape")
        return
    }
    // 卡菜单/卡编辑态（fix_card_edit_chrome_
    // lifecycle，Web overlay.rs Esc 链同序）：
    // 先关菜单、其次退出编辑态——旧链无此两支，
    // 硬件键盘 Esc 对卡编辑态恒无出口。
    if editor.cardMenuBlockId != nil {
        editor.cardMenuBlockId = nil
        return
    }
    if editor.cardEditBlockId != nil {
        editor.exitCardEdit(via: "esc")
        return
    }
    if ui.showBgSheet {
        ui.beginBgClose(apply: false, color: nil)
        return
    }
    if ui.showMenu || ui.showExport {
        ui.showMenu = false
        ui.showExport = false
        return
    }
    if titleFocused {
        // 组字守卫（m-01，Web title_controller 口
        // 径：composing 时 Esc 全忽略、不还原不
        // blur）——硬件键盘组字中 Esc 归输入法，
        // 不得直接还原草稿并辞焦。
        if titleControl.composing { return }
        ui.titleDraft = ui.titleBase
        titleControl.focused = false
    }
}

private func commitTitle() {
    // Web 口径：提交时 trim、空回退「无标题」（落盘
    // 值即回退值，与 Web 数据口径一致；审计 B-1）。
    // 落盘口径：会话结束即提交点——标题真变更时
    // 同步冲刷（saveNow），不走 scheduleSave 的
    // 0.6s 防抖：防抖是为正文键入流设的，标题提交
    // 是离散提交事件，若提交后库镜像（列表/桥回
    // 读）仍滞后一个防抖窗，提交点语义即不成立
    // （S1 步 3 两遍确定性回读旧标题定案，
    // fix_title_commit_propagation.md）。载荷与防
    // 抖路同一 preparedItem，只提前到提交点。
    let trimmed = ui.titleDraft.trimmingCharacters(
        in: .whitespacesAndNewlines)
    let final = trimmed.isEmpty ? Lang.t("editor.untitled") : trimmed
    editor.noteTitleCommit(trimmed: trimmed, final: final)
    if final != editor.title {
        editor.pushHistory()
        editor.title = final
        editor.saveNow()
        ui.backlinks = editor.library.backlinks(
            forTitle: editor.title,
            excludeId: editor.item.id)
    }
    if ui.titleDraft != final {
        ui.titleDraft = final
    }
}

/// ••• 菜单开关（U1 具名入口抽取）：页眉钮与
/// 驱动注册的 menuPanel 面 open/close 共用
/// ui.showMenu 一个状态位、同一呈现链，无第
/// 二入口（open/close 是其显式两向版）。
func toggleEditorMenu() {
    ui.showMenu.toggle()
}

/// 编辑器关闭（U1 具名入口抽取）：返回钮动作
/// 体——commitTitle + saveNow + 返回出口（在
/// 位走宿主 pop、否则环境 dismiss）；驱动
/// editor.view 的 close 动作同路。
private func closeEditor() {
    commitTitle()
    editor.closeSession(via: "back")
    if let onBack { onBack() } else { dismiss() }
}

/// 胶囊点按置焦（U1 具名入口 + B-4 落点映
/// 射，签名冻结 activateTitleFromCapsule
/// (atX:)）：截断覆盖层手势与驱动注册动作共
/// 用同一入口（单一来源）。落点映射在置焦之
/// 前以呈现态几何定格（方案 P5）：聚焦后胶
/// 囊宽动画展开、呈现态几何随即失效，故记号
/// 先算完存入 pendingCaret，落定后由字段
/// Coordinator 只施加不重算。无 atX（驱动程
/// 序化置焦）或非截断态不记号、不干预原生落
/// 点（与 Web 无记号口径一致）。
private func activateTitleFromCapsule(
    atX: CGFloat?) {
    DiagLog.shared.log(.trace,
        "EDIT title focus via=capsule")
    if let atX, !titleFocused,
       ui.titleDraft.unicodeScalars.count > duo.titleLimit {
        let full = ui.titleDraft
        let disp = scalarPrefix(full, duo.titleLimit) + "…"
        // 标题落点标量口径双端保留（线 X 项3 登
        // 记待裁定）：截断与落点皆标量计数、Web
        // 同口径；落点吸附最近簇界未做——单端吸
        // 附破双端一致，待双端同裁再动。
        let caret = TitleTapCaret
            .caretScalarIndex(
                fullScalarCount:
                    full.unicodeScalars.count,
                prefixWidths:
                    titlePrefixWidths(disp),
                tapX: Double(atX),
                rowW: Double(capsuleWidth - 40))
        titleControl.pendingCaret = (
            scalar: caret,
            utf16: TitleTapCaret.utf16Offset(
                ofScalarIndex: caret,
                in: Array(full.unicodeScalars)))
    }
    titleControl.focused = true
}

/// 显示串逐前缀宽量测：属性集与 capsuleWidth
/// 现行量测同源（14 粗体 + kern −0.2，
/// 方案 P2）。耦合钉子已随 Dynamic Type 全量
/// 实装拔除：标题字体三方（字段本体/胶囊量
/// 测/本量测）同走 TitleTextField.fieldFont()
/// 的 dynFont 缩放字体，字号随系统变、量测
/// 与呈现恒一致（impl_dynamic_type_full）。
private func titlePrefixWidths(
    _ disp: String) -> [Double] {
    let attrs: [NSAttributedString.Key: Any] = [
        .font: TitleTextField.fieldFont(
            scale: duo.chromeScale),
        .kern: -0.2,
    ]
    var out: [Double] = []
    var prefix = ""
    for s in disp.unicodeScalars {
        prefix.unicodeScalars.append(s)
        out.append(Double(prefix.size(
            withAttributes: attrs).width))
    }
    return out
}

/// 标题坞头像钮（两态共用，Web .editor-avatar-button
/// 形态）：72 圆、本篇头像。换图走加图门禁（用户
/// 2026-11-30 裁定 D-7，与图片类卡块同规）：常态
/// 点按不开选图器；长按（0.48s，与 DragPressEngine
/// 拾起时长同值、最大位移 10 同口径）经
/// enterAvatarEdit 进编辑态（蓝环同卡 EditStroke），
/// 编辑态内点按才换图——有自定义头像时先出选择、
/// 无则直接选图。头像面不设引导文案（与卡块空态
/// 文案口径有意分叉，裁定单点登记于此）。长按承
/// 载沿革：[139] 初版 SwiftUI .onLongPressGesture
/// 真机从未触发（0.9.80 实报），fix_avatar_
/// longpress_dead 收编 UIKit 单识别器形态
/// （AvatarPressAnchor，见 MomentAvatarPress.swift）。
private var avatarButton: some View {
    Button {
        avatarTapAction()
    } label: {
        AvatarView(size: duo.editorDockHeight,
                   memoId: editor.item.id,
                   library: editor.library)
    }
    .buttonStyle(.plain)
    // P-06：头像钮补无障碍标签（键此前零消费）。
    .accessibilityLabel(Lang.t("editor.avatar_aria"))
    // 长按进入面：识别器由锚点装到祖先链顶端
    // 视图、命中走头像帧过滤（MomentAvatarPress
    // .swift）；进入投递与自检驱动面 longPress
    // 动作同体 avatarLongPressFired。
    .background(AvatarPressAnchor {
        avatarLongPressFired()
    })
    .overlay {
        if editor.isCardEditing(
            EditorModel.avatarEditId) {
            EditStroke(faceRadius: duo.editorDockHeight / 2)
        }
    }
    // 自检驱动注册（fix_avatar_longpress_dead）：
    // 头像面锚点——longPress/tap 与手指同体两
    // 单点，状态回读门禁谓词/蓝环/换图面旗/收
    // 尾窗；dismiss = 系统选图面关闭时绑定回写
    // false 的等价写（与菜单面 open/close 直写
    // 呈现旗同例）。
    .background(UITestAnchor {
        UITestSurfaceEntry(
            id: "editor.avatar", kind: "avatar",
            instance: "-",
            actions: [
                "longPress": { _ in
                    avatarLongPressFired()
                },
                "tap": { _ in avatarTapAction() },
                "dismiss": { _ in
                    ui.showAvatarPicker = false
                    ui.showAvatarChoice = false
                },
            ],
            state: [
                "editing": {
                    editor.isCardEditing(
                        EditorModel.avatarEditId)
                        ? "on" : "off"
                },
                "stroke": {
                    editor.isCardEditing(
                        EditorModel.avatarEditId)
                        ? "on" : "off"
                },
                "picker": {
                    ui.showAvatarPicker ? "on" : "off"
                },
                "choice": {
                    ui.showAvatarChoice ? "on" : "off"
                },
                "tail": {
                    editor.avatarTapIsEnterTail()
                        ? "on" : "off"
                },
            ])
    })
    // 一次性手势提示触发点（impl_image_gesture_
    // hint，审计 P-09）：头像面不设常驻引导词的
    // 定案不变（见 avatarButton 头注），改以一
    // 次性浮层点明长按手势——非头像编辑态时报
    // 到，呈现/只出一次的裁决在 GestureHint-
    // Center 单点。
    .gestureHintTrigger(
        .avatar,
        enabled: !editor.isCardEditing(
            EditorModel.avatarEditId))
}

/// 头像长按进入投递（单点）：UIKit 识别器
/// .began 与自检驱动面 longPress 动作同体调
/// 用本点；进入语义（状态机写 + Diag）在
/// EditorModel.enterAvatarEdit 单点。
private func avatarLongPressFired() {
    // 触发确认触感（tune_longpress_feel）：与多选
    // 进入同为离散长按触发点，本面无拾起语义、
    // 只进编辑态，故 .light 一记（多选/拾起为
    // .medium）；调用与体感的边界同多选点注。
    UIImpactFeedbackGenerator(style: .light)
        .impactOccurred()
    editor.enterAvatarEdit()
}

/// 头像点按分流（单点）：钮本体 action 与自
/// 检驱动面 tap 动作同体调用本点。门禁分流
/// （与卡块同一谓词）：非编辑态点按只记行不
/// 开任何换图面，防误触；进入长按的收尾抬手
/// 不算一次点按（模型时戳单点判定，不押手势
/// 仲裁次序）；编辑态内才走换图链——有自定
/// 义头像先出选择、无则直接选图。
private func avatarTapAction() {
    guard editor.isCardEditing(
        EditorModel.avatarEditId) else {
        DiagLog.shared.log(.info,
            "EDIT avatar tap gated \(editor.item.id) src=editor-header")
        return
    }
    if editor.avatarTapIsEnterTail() {
        DiagLog.shared.log(.trace,
            "EDIT avatar tap enter-tail "
            + "\(editor.item.id)")
        return
    }
    if editor.library.avatarDataURL(
        for: editor.item.id) != nil {
        ui.showAvatarChoice = true
    } else {
        ui.showAvatarPicker = true
    }
}

private func titleCapsule(compact: Bool) -> some View {
    // 截断呈现态（未聚焦且标题超 10 标量）：旧实现
    // 以普通 Text 替换 TextField、点按时再程序化置
    // 焦——字段与置焦请求同事务入层级，且聚焦瞬间
    // onChange 写 titleBase（@Published）触发整树重
    // 演算，焦点请求被吞、FocusState 回滚到 false，
    // 呈现为「点击没反应、不能二次编辑」（用户
    // 0.9.53 实报；标题 ≤10 时字段常驻、点按走原生
    // 落焦，故首编独独可用）。根治：字段恒常驻层
    // 级（单一身份），截断形态改由覆盖层呈现（字
    // 段 opacity 0 仍在层级），点按覆盖层置焦时字
    // 段早已在层级——与音乐胶囊 focusMusicId 置焦
    // 同构的确定性路径，不再有插入/置焦竞态。
    let truncated = !titleFocused
        && ui.titleDraft.unicodeScalars.count > duo.titleLimit
    return VStack(spacing: 3) {
        ZStack {
            // 字段恒常驻（[24] 不变量的 B-4 结构
            // 版）：UITextField representable 只
            // 建一次、身份由 UIView 实例承载，
            // 常驻比 SwiftUI 字段更硬；截断态仍
            // 以 opacity 0 在层级、覆盖层呈现。
            // 会话开始/结束语义经字段委托回到下
            // 两闭包单点处理（快照/提交/Diag 与
            // 旧 onChange 两支路逐项等价；Enter
            // 收口在 Coordinator 的 shouldReturn
            // 辞焦后由结束支路提交，等价合流）。
            TitleTextField(
                control: titleControl,
                text: Binding(
                    get: { ui.titleDraft },
                    set: { ui.titleDraft = $0 }),
                onBeginEditing: {
                    // 聚焦快照：Esc 还原以会话起
                    // 点为准（审计 B-3）。
                    ui.titleBase = editor.title
                    DiagLog.shared.log(.trace,
                        "EDIT title session begin "
                        + "len=\(ui.titleDraft.unicodeScalars.count)")
                },
                onEndEditing: {
                    DiagLog.shared.log(.trace,
                        "EDIT title session end")
                    commitTitle()
                },
                chromeScale: duo.chromeScale,
                onUndoKey: { isRedo in
                    // E2/F-12：标题字段 Cmd+Z 与正文
                    // 同走模型撤销漏斗。
                    if isRedo { editor.redo() }
                    else { editor.undo() }
                })
                .opacity(truncated ? 0 : 1)
                .accessibilityHidden(truncated)
                // 字段帧宽定值钉死（fix_title_
                // center_short_text 四修）：帧
                // 宽 = 胶囊定宽值 − 左右内距，
                // 与落点映射的 rowW 同源同式
                // （T24-12 跨点锁）。沿革：二修
                // （fix_title_capsule_center2）
                // 以弹性帧 (maxWidth: .infinity)
                // 占满行宽——其提议经父级提议
                // 透传，representable 的决定性
                // 量测仍落内容宽一档（与初版按
                // sizeThatFits 契约意图断言同
                // 型），0.9.65 真机复报真实短
                // 标题仍不居中、弹性帧证伪。
                // 定宽帧不经协商：帧布局恒以
                // 定值向子视图提议，sizeThat-
                // Fits 必走 definite 分支回告
                // 行宽、平台帧随之 = 行宽（帧
                // 随回告值的桥行为由 0.9.63 内
                // 容宽帧实况反证）；textAlign-
                // ment .center 与占位段落样式
                // （三修）就此在全行宽帧内生
                // 效。ZStack 宽 = 行宽、覆盖层
                // 几何与手势坐标系（行左缘原
                // 点）零改动，落点映射守恒。
                // 实效由设备探针 title_
                // geometry 量测（T24-12 锁链）。
                .frame(width: capsuleWidth - 40)
            if truncated {
                // 预览态居中（fix_title_capsule_
                // center）：覆盖层须自带字形居中
                // 指令。Text 帧经 maxWidth 占满行
                // 宽后，居中只能由 multiline 指令
                // 给到字形排布——此前缺此指令、
                // 字形按缺省 .leading 贴左内距。
                // 当时定性为「偏心唯一层位」；后
                // 0.9.63 真机复报短标题（字段形
                // 态）仍偏心，二次定性（fix_
                // title_capsule_center2）：预览
                // 态两呈现者各须自带显式居中构
                // 造——覆盖层 = 本指令 + 满宽帧，
                // 字段 = textAlignment .center
                // + 显式满宽帧（见字段侧注记）。
                // frame 与其后手势修饰序不动：
                // 手势坐标系（行左缘原点）不变，
                // 落点映射守恒。
                Text(scalarPrefix(ui.titleDraft, duo.titleLimit) + "…")
                    .font(FontFactory.font(
                        size: f14 * duo.chromeScale,
                        weight: .bold))
                    .tracking(-0.2)
                    .foregroundStyle(T.textMain)
                    .lineLimit(1)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                    .gesture(SpatialTapGesture()
                        .onEnded { v in
                            activateTitleFromCapsule(
                                atX: v.location.x)
                        })
            }
        }
        // meta 行：紧凑态整行不渲染（Web .scrolled 下
        // display:none 的等价），不留占位、不外漏。
        if !compact {
            Text(metaLine)
                .font(FontFactory.font(
                        size: f10 * duo.chromeScale,
                        weight: .regular))
                .foregroundStyle(T.glassSubtitle)
                .lineLimit(1)
        }
    }
    .padding(.horizontal, 20)
    .frame(width: capsuleWidth, height: capsuleHeight)
    .glassControl(radius: Radius.titleCapsule)
    .animation(.easeInOut(duration: 0.2),
               value: capsuleWidth)
    // 自检驱动注册（U1）：胶囊面锚点——frame
    // 由锚点宿主视图几何填充（providesFrame
    // false，锚点即胶囊本体背景、几何同源）；
    // tap 走 activateTitleFromCapsule 具名入
    // 口（与手指同一闭包，驱动传 atX 为 nil 或
    // 指定值）、resign 为 Enter 收口同路、
    // escape 为 handleEscape 标题支同体。
    .background(UITestAnchor(providesFrame: false) {
        UITestSurfaceEntry(
            id: "editor.titleCapsule",
            kind: "capsule", instance: "-",
            actions: [
                "tap": { x in
                    activateTitleFromCapsule(
                        atX: x.map { CGFloat($0) })
                },
                "resign": { _ in
                    commitTitle()
                    titleControl.focused = false
                },
                "escape": { _ in
                    if titleControl.focused {
                        ui.titleDraft = ui.titleBase
                        titleControl.focused = false
                    }
                },
            ],
            state: [
                "focused": {
                    titleControl.focused
                        ? "true" : "false"
                },
                "truncated": {
                    (!titleControl.focused
                        && ui.titleDraft
                            .unicodeScalars.count
                            > 10)
                        ? "true" : "false"
                },
                "draftLen": {
                    "\(ui.titleDraft.unicodeScalars.count)"
                },
                "caretUTF16": {
                    "\(titleControl.caretUTF16)"
                },
                // 设备几何读数（探针 title_
                // geometry 的读源，fix_title_
                // center_short_text）：字段帧/
                // 字形块两缘的窗口坐标单串，
                // 读法与口径在 TitleField-
                // Control.titleGeometryString。
                "titleGeometry": {
                    titleControl
                        .titleGeometryString()
                },
            ],
            setText: { ui.titleDraft = $0 })
    })
}

/// 胶囊高（布局账，Dynamic Type 全量实装）：
/// 前提——默认档帧高 66 = 标题行行高（14
/// 粗体字体）+ 间距 3 + meta 行行高
/// （10 字体）+ 纵向留白（约 34），内容在帧
/// 内纵向居中。字号随系统放大后两行行高增
/// 长，定高 66 会先裁 meta 行；故帧高 = 66
/// + 两行行高相对默认档的增量（紧凑态 meta
/// 不渲染、只计标题行增量），默认档恒 66、
/// 与旧定高逐值一致。
private var capsuleHeight: CGFloat {
    let t = TitleTextField.fieldFont(
        scale: duo.chromeScale).lineHeight
    let t0 = UIFont.systemFont(
        ofSize: 14 * duo.chromeScale,
        weight: .bold).lineHeight
    var delta = t - t0
    if !dockCompact
        && !duo.editorDockLandscapeCompact {
        let m = Marks.dynFont(
            size: 10 * duo.chromeScale,
            style: .caption2).lineHeight
        let m0 = UIFont.systemFont(
            ofSize: 10 * duo.chromeScale)
            .lineHeight
        delta += m - m0
    }
    return duo.editorTitleCapsuleBaseH + max(0, delta)
}

private var capsuleWidth: CGFloat {
    let font = TitleTextField.fieldFont(
        scale: duo.chromeScale)
    // 量测串口径 = Web display_title_of（title.
    // rs）：空 →「无标题」；非编辑态超 10 标量 →
    // 前 10 标量 +「…」；编辑态恒全文（AUD-B-02，
    // 用户 2026-11-28 裁定对齐 Web 现行码；旧
    // 「恒显全文」口径作废）。
    let shown = ui.titleDraft.isEmpty
        ? Lang.t("editor.untitled")
        : (ui.titleDraft.unicodeScalars.count > duo.titleLimit && !titleFocused
            ? scalarPrefix(ui.titleDraft, duo.titleLimit) + "…"
            : ui.titleDraft)
    // 量测须与呈现同字距（Web .editor-title-input
    // letter-spacing:-0.2px，J2-F01）：缺 kern 会按
    // 无字距宽定胶囊、长标题溢出/误截。
    let titleW = shown.size(
        withAttributes: [.font: font,
                          .kern: -0.2]).width
    // 胶囊宽须同时容下 meta 行（旧版只量标题，meta
    // 被截断成「2026年1...」，真机截图实证）；紧凑
    // 态 meta 不渲染、不计宽（Web display:none）。
    let compact = dockCompact
        || duo.editorDockLandscapeCompact
    let metaFont = Marks.dynFont(
        size: 10 * duo.chromeScale,
        style: .caption2)
    let metaW = compact ? 0 : metaLine.size(
        withAttributes: [.font: metaFont]).width
    // 最大宽按 Web 坞口径（线 2 #6）：坞左右各内缩
    // 62（= 页眉钮 46 + 外距 16，与 Web left/right
    // 62 同值），列态上限 = 坞宽 W−124；紧凑横排态
    // 再扣头像 72 + gap 8 → W−204。此前按 46+46+16
    // 算比 Web 宽 16，长标题胶囊会压到两侧钮。
    let chrome: CGFloat = compact
        ? duo.editorDockHeight + 8 : 0
    // 胶囊可用宽按形态扣减（方案 A）：inline
    // 两侧钮各扣 62×缩放（上账）；竖栏态左侧
    // 无钮、只扣左内距 16 与右竖栏预留
    // railContentReserve（手机横屏 24、系统
    // 竖栏 24），旧恒扣 124×缩放令竖栏胶囊
    // 上限被无谓压窄。
    let sideDeduct: CGFloat =
        duo.homeForm != .inline
        ? 16 + duo.railContentReserve
        : 124 * duo.chromeScale
    let avail = measure.headerW > 0
        ? measure.headerW - sideDeduct
            - chrome : 240
    // 定宽公式 = Web sync_width（title_contro-
    // ller.rs）：max(标题宽, meta 宽) + 内距 40
    // + 边框 1，钳 [66, avail]。Web 边框走
    // border-box 计入总宽；原生玻璃边框是
    // overlay 内描边、不占布局，边框 1 由公式
    // 侧补足，总宽与 Web 逐值一致（AUD-B-02
    // 对齐；旧 +40 漏计边框项）。算式单点在
    // 纯核心 TitleCapsuleLayout（与居中量测
    // 同源，fix_title_capsule_center），本处
    // 只备量测入参后委托，数值逐值不变。
    return CGFloat(TitleCapsuleLayout.capsuleWidth(
        titleW: Double(titleW), metaW: Double(metaW),
        avail: Double(avail)))
}

/// meta（Web 口径）：相对更新时间 · 正文字数。
private var metaLine: String {
    Lang.tf("editor.meta_line",
            ["ago": editor.liveAgo,
             "n": String(editor.wordCount)])
        + " · " + Lang.t(
            editor.editingBlockId != nil
            ? "editor.saving" : "editor.saved")
}

}

extension EditorModel {
    /// 「完成」单点：页眉胶囊勾、桥面 editor.
    /// doneCapsule 的 done 动作两路同体——记行
    /// → 撤销待投递聚焦请求 → 系统辞焦 → 退出
    /// 卡编辑态。与旧页眉 finishEditing 逐项等
    /// 价：本入口不另做提交与保存（标题字段 →
    /// onEndEditing → commitTitle、块文本视图
    /// → textViewDidEndEditing 的提交/保存，
    /// 各失焦链自理）。完成记行名沿用旧行（桥
    /// 景 doneStep 的三行序断言 done ≤ kb0 ≤
    /// collapse 的首行、名随史）。沿革：0.9.123
    /// 曾随附件条迁出、0.9.125 附件条退役后
    /// 迁回本文件。
    /// 无文本输入面打开前收键盘单点
    /// （fix_ios_editor_popup_kb，用户
    /// 2026-12-15 真机图）：更多菜单/背景色/
    /// 导出/附件/头像/分享等无文本面在输入态
    /// 打开时键盘不收，弹窗被键盘安全区挤压
    /// （viewH 收缩误判横屏、底距含键盘高）。
    /// 判据：无文本输入面打开即辞焦收键盘；
    /// 文本 adjunct（斜杠/原子/链接/标题/音乐
    /// URL）不经此点、保留键盘。保会话：不退
    /// 卡编辑态、不清选区账，失焦链自理提交；
    /// 撤销待投递聚焦请求防辞焦后被拉回弹键盘，
    /// 关闭后不自动弹回，用户点正文恢复。
    func dismissKeyboardForSurface(
        reason: String) {
        DiagLog.shared.log(.info,
            "EDIT kb dismiss surface=\(reason)")
        revokePendingFocusRequest(
            via: "surface-\(reason)")
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil, from: nil, for: nil)
    }

    func finishEditingSession() {
        DiagLog.shared.log(.trace,
            "EDIT donecapsule done")
        // 聚焦请求收口（fix_focus_request_
        // revoke）：「完成」= 编辑会话收口——先
        // 经撤销单点清待投递聚焦请求，再发辞
        // 焦；否则请求投递/清账窗口内的 done 会
        // 被残留请求在辞焦后拉回编辑（键盘重
        // 现、branch 恒 editing，0.9.92 判读
        // §1.3）。无条件形：done 时刻任何待投
        // 递请求皆与收口相悖。
        revokePendingFocusRequest(via: "done")
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil, from: nil, for: nil)
        // 「完成」语义收全（fix_card_edit_
        // chrome_lifecycle）：卡编辑态与键盘编
        // 辑同为本页编辑态，完成一并退出（经状
        // 态机单点，非在席时 exitCardEdit 自守
        // 卫 no-op、行为不变）。
        exitCardEdit(via: "done")
    }
}

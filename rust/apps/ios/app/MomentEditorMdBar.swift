// 编辑页 MD 悬浮条承载面（SZ216 体量拆分自
// MomentEditorMenus.swift 迁出，纯搬移零行
// 为变更）：mdBarLayer 胶囊悬浮层、停靠认
// 键盘帧 kbHeight+kbCapsuleGap、遮挡占位认
// mdBarInsetSpacer（287 W11 整替，extension
// EditorView）。
import Foundation
import SwiftUI
import UIKit

extension EditorView {

    /// MD 悬浮条（恢复 122 mdBarLayer 形态、
    /// 用户 2026-12-06 裁定）：胶囊控件本身悬
    /// 浮于系统键盘上方、无条形底衬——有非零
    /// 选区 = 套用项胶囊横滑条（项集 = 基础组，
    /// 普查 F6；点项 applySlashFromSelection
    /// 套用不丢选区）；仅光标 = 样式钮胶囊开
    /// 浏览面板（openSlashBrowse、入口③）。呈
    /// 现条件与 122 同：编辑会话在位 ∧ 斜杠面
    /// 板未开 ∧ 原子面板未开（两面板在位时条
    /// 均让位，2026-12-28 双栏审计：原子面板
    /// 期胶囊与面板重叠）。
    /// 呈现谓词单源（287 W11）：悬浮层与遮挡
    /// 占位同认本谓词，两账恒同进同退；谓词
    /// 无栏别项——双栏左右焦点切换同账，胶囊
    /// 恒整页一份不入单栏。底位单占（线E
    /// F1/F3）：面板会话（含链接表单）/查找
    /// 栏在位时让位，标题期认输入带单谓词不
    /// 呈现；正文焦点为斜杠功能面自有要求。
    /// 悬浮承载呈现谓词：accessory 开关开时
    /// 胶囊改由系统 accessory 承载、本谓词恒
    /// 假——悬浮层/占位/reveal capsuleBand 三
    /// 账同退（accessory 高已入键盘帧，三账再
    /// 计即双计），关态逐字不变。
    var mdBarPresented: Bool {
        !EditorAccessoryGate.on
            && mdBarEligible(kbVisible: ui.kbVisible)
    }
    /// 呈现资格单点（G 线 accessory 化）：
    /// 悬浮承载认键盘事实 kbVisible、accessory
    /// 承载由系统随键盘呈现故恒真喂入，两承载
    /// 共认本式、谓词不分叉（面板/查找/标题
    /// 让位、双栏左右焦点同账无栏别项不变）。
    func mdBarEligible(kbVisible: Bool) -> Bool {
        kbVisible
            && !editor.panelSessionActive
            && !ui.showFind
            && editor.inputBandActive(
                kbVisible: kbVisible,
                titleFocused:
                    ui.titleControl.focused)
            && (editor.editingBlockId != nil
                || editor.focusBlockId != nil)
    }

    /// 遮挡占位（287 W11）：contentArea 的
    /// safeAreaInset(edge:.bottom) 内容只占带
    /// 不渲染——胶囊高+间距入系统底账，滚动
    /// adjustedContentInset 与 reveal 带界口
    /// 径同 286 不变；呈现谓词不满足时高 0
    /// 不占带。禁命中防挡胶囊点按（占位带与
    /// 悬浮胶囊同位）。
    var mdBarInsetSpacer: some View {
        // accessory 承载（G 线）：胶囊高入系统
        // 键盘帧、键盘安全区已含 accessory 带，
        // 占位归零防双计；关态逐值不变。
        Color.clear
            .frame(height: mdBarPresented
                       ? duoChrome.mdBarCapsuleH
                           + duoChrome.kbCapsuleGap
                       : 0)
            .frame(maxWidth: .infinity)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// 停靠（287 W11 整替，286 真机横屏双栏
    /// 胶囊被键盘覆盖仅露淡影定因）：286 把胶
    /// 囊本体作 safeAreaInset 内容，横屏紧凑
    /// 高下键盘安全区不收缩、inset 内容落键
    /// 盘后——同形态 2026-12-11 首页搜索胶囊
    /// 已模拟器实证并改认键盘帧（HomeHeader
    /// 注），286 回潮该已证伪停靠。整替分账：
    /// 渲染停靠认键盘帧事实（kbHeight = 键盘
    /// 与窗重叠高、KeyboardFrameFact 单点，
    /// 含主屏指示条区）+ kbCapsuleGap，层自
    /// 身忽略底安全区防容器 inset 双计（同
    /// 286 前与首页胶囊口径）；遮挡占位仍认
    /// safeAreaInset（mdBarInsetSpacer）。胶
    /// 囊底边恒距键盘顶 kbCapsuleGap（≤1），
    /// 单列/双栏/左右焦点同账。
    var mdBarLayer: some View {
        // accessory 装卸同步（G 线）：本层编
        // 辑页恒挂载、每轮 body 同步开关装卸
        // 单点，无变化零动作（见 Accessory）。
        let _ = EditorAccessoryHost.sync(
            editor: editor, ui: ui)
        return Group {
            if mdBarPresented {
                VStack(spacing: 0) {
                    Spacer()
                    mdBarContent
                }
                .frame(maxWidth: .infinity,
                       maxHeight: .infinity)
                .padding(.bottom,
                         ui.kbHeight
                             + duoChrome.kbCapsuleGap)
            }
        }
        // 底安全区双免疫（287 W11）：kbHeight
        // 已含主屏指示条区，宿主 ZStack 再计容
        // 器/键盘 bottom inset 即双计或沉键盘
        // 后；只忽略底边，横向安全区保留（斜
        // 杠钮右置 offset 认 trailing 安全区）。
        .ignoresSafeArea(.all, edges: .bottom)
        // 升降同拍（287 W11）：kbHeight 在
        // WillShow/ChangeFrame 瞬时置终值，按
        // 通知自带时长动画底距与键盘同拍落
        // 定，升降过程间距恒 kbCapsuleGap。
        .animation(.easeOut(
            duration: ui.kbAnimDuration),
            value: ui.kbHeight)
        // 输入带同拍（线E F3）：标题/面板/
        // 查找底位切换与坞/内容顶同 0.25。
        .animation(.easeInOut(duration: 0.25),
                   value: editor.panelSessionActive
                       || ui.showFind
                       || ui.titleControl.focused)
        // 停靠决策行（287 W11，L1 编辑面）：
        // 呈现翻转/帧高变记呈现位、键盘重叠
        // 高、胶囊底距键盘顶间距与双栏位，一
        // 行分清谓词未呈现/帧事实缺失/停靠算
        // 错三候选（src=editor-mdbar）。
        .onChange(of: mdBarPresented) { shown in
            DiagLog.shared.logOnce(
                "mdbar-dock-\(shown ? 1 : 0)"
                    + "-\(Int(ui.kbHeight))"
                    + "-\(ui.wide ? 1 : 0)",
                .info,
                "EDIT mdbar dock shown="
                + "\(shown ? 1 : 0) "
                + "kbH=\(Int(ui.kbHeight)) "
                + "gap=\(Int(duoChrome.kbCapsuleGap)) "
                + "wide=\(ui.wide ? 1 : 0) "
                + "src=editor-mdbar")
        }
    }

    /// 胶囊内容单源（G 线 accessory 化）：
    /// 选中套用条/样式钮样式与交互逐字复用，
    /// 悬浮承载（mdBarLayer）与 accessory 承
    /// 载（本文件下段）共认本面，
    /// 只换承载不换观感交互。
    var mdBarContent: some View {
        Group {
            if editor.liveSelHasRange {
                // 选中态工具栏整体居中、固
                // 定显示 4 个控件、其余横滑
                // 同样固定 4 个（用户
                // 2026-12-08 裁定）：单控件
                // 定宽 = 可用宽四等分（封顶
                // 96），容器宽恒 4 控件 +
                // 3 间距并居中，第五个起横
                // 向滚动进入同一 4 槽位。
                let slotW = min(
                    96 * duoChrome.chromeScale,
                    max(64 * duoChrome.chromeScale,
                        (ui.viewW - 20 - 18)
                            / 4))
                ScrollView(.horizontal,
                           showsIndicators:
                            false) {
                    HStack(spacing: 6) {
                        ForEach(
                            SlashCmds.all
                                .filter {
                                    $0.group == 0
                                },
                            id: \.act) {
                            cmd in
                            Button {
                                editor
                                    .applySlashFromSelection(
                                        cmd.act)
                            } label: {
                                HStack(
                                    spacing: 4) {
                                    // 标题三项图标
                                    // 乘 iconScale
                                    // 字号梯度（与
                                    // 斜杠行同单源，
                                    // 2026-12-11
                                    // 裁定4：此前三
                                    // 项同呈 AA 同
                                    // 号无别）；其余
                                    // 项 iconScale
                                    // 恒1不变。
                                    Image(
                                        systemName:
                                            cmd.icon)
                                        .font(FontFactory
                                            .font(
                                                size: f13 * duoChrome.chromeScale * cmd.iconScale,
                                                weight: .regular))
                                    Text(cmd
                                        .title)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.8)
                                }
                                .font(FontFactory
                                    .font(
                                        size: f13 * duoChrome.chromeScale,
                                        weight: .regular))
                                .foregroundStyle(
                                    T.textMain)
                                .padding(
                                    .horizontal,
                                    10)
                                .padding(
                                    .vertical,
                                    6 * duoChrome.chromeScale)
                                .frame(width: slotW)
                                .glassControl(
                                    radius:
                                        Radius.pill)
                            }
                            .buttonStyle(
                                .plain)
                        }
                    }
                    .padding(.horizontal,
                             0)
                }
                .frame(width: slotW * 4 + 18)
                .frame(maxWidth: .infinity)
            } else {
                // 胶囊钮停靠（2026-12-08
                // 居中定版；2026-12-28 横
                // 屏改判）：竖栏形态右置
                // 对齐右栏钮中心线、键盘
                // 上方右侧就近打字手，
                // inline 居中不变。停靠
                // 谓词与 offset 认 DuoChrome
                // mdBarSlash* 单源。
                HStack(spacing: 0) {
                    Spacer()
                    Button {
                        editor
                            .openSlashBrowse()
                    } label: {
                        // / 菜单入口字形
                        // （斜杠+双块，
                        // SlashMenuGlyph
                        // 单源；胶囊尺寸/
                        // 贴键盘间距不动）。
                        SlashMenuGlyph()
                            .stroke(
                                T.textMain,
                                style: StrokeStyle(
                                    lineWidth: 1.6 * duoChrome.chromeScale,
                                    lineCap: .round,
                                    lineJoin: .round))
                            .frame(width: 22 * duoChrome.chromeScale,
                                   height: 22 * duoChrome.chromeScale)
                            .frame(width: 40 * duoChrome.chromeScale,
                                   height: duoChrome.mdBarCapsuleH)
                            .glassControl(
                                radius:
                                    Radius.pill)
                    }
                    // P-06：纯图标钮补标签
                    // （三入口③样式钮）。
                    .accessibilityLabel(
                        Lang.t(
                            "a11y.md_styles"))
                    .buttonStyle(.plain)
                    .offset(x: duoChrome
                        .mdBarSlashOffsetX)
                    if !duoChrome
                        .mdBarSlashRightAligned {
                        Spacer()
                    }
                }
                .padding(.horizontal, 10)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// 编辑页 accessory 承载（系统行为整替 G
// 线，用户 2026-12-29 裁定 mdBar/斜杠
// accessory 化、2026-12-30 并行推进）：
// mdBar 胶囊与斜杠面板只换承载机制为系统
// inputAccessoryView，样式与交互逐字复用
// 现有内容面（mdBarContent / slashPanel），
// 命令集/触发/执行/选区套用全不动。开关
// 隔离默认关=现行悬浮承载逐字不变，开则
// 悬浮层/占位/reveal capsuleBand 同退
// （accessory 高入系统键盘帧，三账再计即
// 双计）；原子/链接面板、查找栏、标题不
// 入 accessory（scope 外，形态不变）。
// 沿革：0.9.125 用户裁定附件条退役、MD 条
// 回悬浮胶囊（F29-3/KB256-1 锁 input-
// AccessoryView 零残留）；2026-12-29 整替
// 裁定以行为等价复用样式交互为条件恢复
// accessory 承载，两锁同批改判注血统。

/// accessory 承载开关（G 线）：单键默认
/// 关=悬浮承载现行逐字不变；开=mdBar/斜
/// 杠面板入 inputAccessoryView。桥 toggle
/// 白名单同批入册置键（MomentBridge-
/// SettingsTools），EditorView 侧经
/// mdBarLayer 每轮 body sync 同步装卸，
/// 翻转后下一发布拍生效、可回退。
enum EditorAccessoryGate {
    static let key = "moment.editorAccessoryProto"
    static var on: Bool {
        UserDefaults.standard.bool(forKey: key)
    }
    static func set(_ v: Bool) {
        UserDefaults.standard.set(v, forKey: key)
        DiagLog.shared.log(.info,
            "EDIT accessory toggle on=\(v ? 1 : 0) "
            + "src=bridge-settings")
    }
}

/// accessory 呈现模式单判据：开关关恒
/// none（旧承载）；开时斜杠会话优先
/// （panelKind 单派生，原子/链接不入），
/// 余认 mdBar 资格（mdBarEligible 单点，
/// 面板/查找/标题让位同账）。纯函数供
/// 锁 [432] 行为模型负对照。
enum EditorAccessoryMode: String {
    case none
    case mdBar
    case slash
    static func decide(gateOn: Bool,
                       panelKind: String,
                       mdBarEligible: Bool)
        -> EditorAccessoryMode {
        guard gateOn else { return .none }
        if panelKind == "slash" { return .slash }
        return mdBarEligible ? .mdBar : .none
    }
    /// accessory 带高单式：mdBar = 胶囊高+
    /// 贴键盘间距（与悬浮停靠底距同账）；
    /// slash = 面板内容高钳 cap + 底距 12
    /// （旧放置面板底距可见底界下限同值）；
    /// none = 0 不占带。
    static func height(mode: EditorAccessoryMode,
                       capsuleH: CGFloat,
                       gap: CGFloat,
                       panelContentH: CGFloat,
                       panelMaxH: CGFloat) -> CGFloat {
        switch mode {
        case .none: return 0
        case .mdBar: return capsuleH + gap
        case .slash:
            return min(panelContentH, panelMaxH) + 12
        }
    }
    /// 斜杠 accessory 高 cap：旧锚定放置
    /// cap 320 与锚位可用空间取小；accessory
    /// 承载无锚位账，cap 认 320 与窗高半数
    /// 取小（横屏矮高保输入行可视、面板内
    /// 滚同旧），下限 160 同旧翻转阈值。
    static func slashMaxH(winH: CGFloat) -> CGFloat {
        min(320, max(160, winH * 0.5))
    }
}

extension EditorView {
    /// accessory 门面构造：共享 editor/ui
    /// 真源（slashPanelH 实测回写、呈现谓词
    /// 同账），字号度量由 accessory 根视图
    /// ScaledMetric 喂入（门面不在视图层级、
    /// 自身 ScaledMetric 不更新，喂入值即根
    /// 视图已缩放值，动态字号同账）。
    init(accessoryEditor editor: EditorModel,
         ui sharedUI: EditorUI,
         metrics: [CGFloat]?) {
        self.init(editor: editor)
        _ui = StateObject(wrappedValue: sharedUI)
        if let m = metrics, m.count == 7 {
            _f10 = ScaledMetric(wrappedValue: m[0],
                                relativeTo: .caption2)
            _f11 = ScaledMetric(wrappedValue: m[1],
                                relativeTo: .caption2)
            _f12 = ScaledMetric(wrappedValue: m[2],
                                relativeTo: .caption)
            _f13 = ScaledMetric(wrappedValue: m[3],
                                relativeTo: .footnote)
            _f14 = ScaledMetric(wrappedValue: m[4],
                                relativeTo: .body)
            _f20 = ScaledMetric(wrappedValue: m[5],
                                relativeTo: .title3)
            _f28 = ScaledMetric(wrappedValue: m[6],
                                relativeTo: .title)
        }
    }
}

/// accessory 容器：透明底（胶囊/面板自身
/// 玻璃面呈现、无条形底衬同悬浮形态），
/// 高认内容带高单式，系统据 intrinsic 高
/// 定键盘上方带高。
final class EditorAccessoryContainerView: UIView {
    var contentHeight: CGFloat = 0 {
        didSet {
            if abs(contentHeight - oldValue) > 0.5 {
                invalidateIntrinsicContentSize()
            }
        }
    }
    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric,
               height: contentHeight)
    }
}

/// accessory 宿主：每 EditorModel 一份
/// （注册表强持、editor 弱判失效），
/// 持容器+SwiftUI 根托管，装卸认开关与
/// tv 注册表全集（游程/块面两宿主同账，
/// 双栏左右栏焦点切换同容器随第一响应
/// 者走、整页一份同悬浮形态）。
final class EditorAccessoryHost {
    private weak var editor: EditorModel?
    private weak var ui: EditorView.EditorUI?
    let container = EditorAccessoryContainerView()
    private var hosting:
        UIHostingController<AnyView>?
    private var appliedGate: Bool?
    private var syncPending = false
    private var lastMode: EditorAccessoryMode = .none

    /// 注册表强持宿主（容器被 tv 持有不反
    /// 持宿主，弱注册宿主即释放）；editor
    /// 弱引用判失效，根视图对 editor/ui 亦
    /// 弱引用（见 RootView），无保留环，编
    /// 辑页退场后下次 sync 清失效项。
    private final class Box {
        weak var editor: EditorModel?
        var host: EditorAccessoryHost?
    }
    private static var registry:
        [ObjectIdentifier: Box] = [:]

    private init(editor: EditorModel,
                 ui: EditorView.EditorUI) {
        self.editor = editor
        self.ui = ui
        container.backgroundColor = .clear
        container.autoresizingMask = [.flexibleWidth]
    }

    private static func host(
        for editor: EditorModel,
        ui: EditorView.EditorUI?)
        -> EditorAccessoryHost? {
        registry = registry.filter {
            $0.value.editor != nil
        }
        let id = ObjectIdentifier(editor)
        if let h = registry[id]?.host {
            if let ui, h.ui !== ui {
                h.ui = ui
                h.hosting?.view.removeFromSuperview()
                h.hosting = nil
                h.appliedGate = nil
            }
            return h
        }
        guard let ui else { return nil }
        let h = EditorAccessoryHost(
            editor: editor, ui: ui)
        let box = Box()
        box.editor = editor
        box.host = h
        registry[id] = box
        return h
    }

    /// 装卸同步单点：mdBarLayer 每轮 body
    /// 调用（编辑页恒挂载该层），开关/宿主
    /// 无变化零动作；变化延下一主轮转执行
    /// （body 期不做 UIKit 装卸），装卸后
    /// 通知模型重演算使悬浮层同拍退/回。
    static func sync(editor: EditorModel,
                     ui: EditorView.EditorUI) {
        let gate = EditorAccessoryGate.on
        guard gate
                || registry[ObjectIdentifier(editor)]?
                    .host != nil
        else { return }
        guard let h = host(for: editor, ui: ui),
              h.appliedGate != gate,
              !h.syncPending
        else { return }
        h.syncPending = true
        DispatchQueue.main.async { [weak h] in
            guard let h else { return }
            h.syncPending = false
            h.apply(gate: EditorAccessoryGate.on)
        }
    }

    /// 文本宿主创建/更新时认领容器：开关
    /// 开且宿主在位才挂，关恒摘（回退零残
    /// 留）；同容器重复赋值零动作。游程/
    /// 块面 make/update 两面同呼本点。
    static func attach(_ tv: UITextView,
                       editor: EditorModel?) {
        guard let editor else { return }
        let want: UIView? = EditorAccessoryGate.on
            ? host(for: editor, ui: nil)?.container
            : nil
        if tv.inputAccessoryView !== want {
            tv.inputAccessoryView = want
        }
    }

    static func detach(_ tv: UITextView) {
        if tv.inputAccessoryView != nil {
            tv.inputAccessoryView = nil
        }
    }

    private func apply(gate: Bool) {
        guard let editor, let ui else { return }
        appliedGate = gate
        if gate, hosting == nil {
            let root = EditorAccessoryRootView(
                editor: editor, ui: ui,
                onHeight: { [weak self] h, mode in
                    self?.applyHeight(h, mode: mode)
                })
            let hc = UIHostingController(
                rootView: AnyView(
                    root.environmentObject(
                        LangStore.shared)))
            hc.view.backgroundColor = .clear
            hc.view.translatesAutoresizingMaskIntoConstraints
                = false
            container.addSubview(hc.view)
            NSLayoutConstraint.activate([
                hc.view.leadingAnchor.constraint(
                    equalTo: container.leadingAnchor),
                hc.view.trailingAnchor.constraint(
                    equalTo: container.trailingAnchor),
                hc.view.topAnchor.constraint(
                    equalTo: container.topAnchor),
                hc.view.bottomAnchor.constraint(
                    equalTo: container.bottomAnchor),
            ])
            hosting = hc
        }
        for box in editor.tvRegistry.values {
            guard let tv = box.tv else { continue }
            let want: UIView? = gate
                ? container : nil
            if tv.inputAccessoryView !== want {
                tv.inputAccessoryView = want
            }
        }
        refreshHeight()
        reloadFirstResponder()
        editor.objectWillChange.send()
    }

    /// 带高预刷新：根视图首帧前按模式单式
    /// 算高（首显不经 0 高闪帧），根视图
    /// 实测高变化经 onHeight 同点收口。
    private func refreshHeight() {
        guard let editor, let ui else { return }
        let facade = EditorView(
            accessoryEditor: editor, ui: ui,
            metrics: nil)
        let mode = EditorAccessoryMode.decide(
            gateOn: EditorAccessoryGate.on,
            panelKind: editor.panelKind,
            mdBarEligible: facade.mdBarEligible(
                kbVisible: true))
        let duo = DuoChrome.shared
        let h = EditorAccessoryMode.height(
            mode: mode,
            capsuleH: duo.mdBarCapsuleH,
            gap: duo.kbCapsuleGap,
            panelContentH: ui.slashPanelH > 0
                ? ui.slashPanelH
                : facade.slashEstimateH(),
            panelMaxH: EditorAccessoryMode
                .slashMaxH(winH: duo.winSize.height))
        applyHeight(h, mode: mode)
    }

    private func applyHeight(
        _ h: CGFloat, mode: EditorAccessoryMode) {
        let changed =
            abs(container.contentHeight - h) > 0.5
        container.contentHeight = h
        // 决策行只认模式跃迁分叉点一行定责
        // （带高随行、src 来源面），高度微调
        // 不记行（诊断不过度，复验对账用）。
        if lastMode != mode {
            lastMode = mode
            DiagLog.shared.log(.info,
                "EDIT accessory dock "
                + "mode=\(mode.rawValue) "
                + "h=\(Int(h)) "
                + "wide=\(ui?.wide == true ? 1 : 0) "
                + "src=editor-accessory")
        }
        if changed {
            reloadFirstResponder()
        }
    }

    private func reloadFirstResponder() {
        guard let editor else { return }
        for box in editor.tvRegistry.values {
            if let tv = box.tv, tv.isFirstResponder {
                tv.reloadInputViews()
                return
            }
        }
    }
}

/// accessory 根视图：模式判据+内容分派，
/// 内容逐字复用 mdBarContent/slashPanel，
/// 横向认安全区内距（与悬浮层同系：内容
/// 宽=ui.viewW、斜杠钮右置 offset/面板栏
/// 钳左位逐值同旧），纵向底贴键盘顶。
/// editor/ui 弱引用+发布订阅驱动重演算：
/// 宿主注册表强持宿主、根视图强持模型即
/// 成保留环（编辑页退场模型永不释放），
/// 弱引用断环、失效恒呈空带。
struct EditorAccessoryRootView: View {
    final class WeakRef<T: AnyObject> {
        weak var value: T?
        init(_ v: T?) { value = v }
    }
    let editorRef: WeakRef<EditorModel>
    let uiRef: WeakRef<EditorView.EditorUI>
    var editor: EditorModel? { editorRef.value }
    var ui: EditorView.EditorUI? { uiRef.value }
    init(editor: EditorModel,
         ui: EditorView.EditorUI,
         onHeight: @escaping (CGFloat,
             EditorAccessoryMode) -> Void) {
        editorRef = WeakRef(editor)
        uiRef = WeakRef(ui)
        self.onHeight = onHeight
    }
    @ObservedObject private var duoChrome =
        DuoChrome.shared
    @EnvironmentObject private var langStore:
        LangStore
    @AppStorage(EditorAccessoryGate.key)
    private var gateOn = false
    final class TickBox: ObservableObject {
        @Published var n = 0
    }
    @StateObject private var tick = TickBox()
    var onHeight: (CGFloat, EditorAccessoryMode)
        -> Void
    @ScaledMetric(relativeTo: .caption2)
    private var f10: CGFloat = 10
    @ScaledMetric(relativeTo: .caption2)
    private var f11: CGFloat = 11
    @ScaledMetric(relativeTo: .caption)
    private var f12: CGFloat = 12
    @ScaledMetric(relativeTo: .footnote)
    private var f13: CGFloat = 13
    @ScaledMetric(relativeTo: .body)
    private var f14: CGFloat = 14
    @ScaledMetric(relativeTo: .title3)
    private var f20: CGFloat = 20
    @ScaledMetric(relativeTo: .title)
    private var f28: CGFloat = 28

    private func facade(
        _ editor: EditorModel,
        _ ui: EditorView.EditorUI) -> EditorView {
        EditorView(accessoryEditor: editor, ui: ui,
                   metrics: [f10, f11, f12, f13,
                             f14, f20, f28])
    }
    private var panelMaxH: CGFloat {
        EditorAccessoryMode.slashMaxH(
            winH: duoChrome.winSize.height)
    }

    var body: some View {
        let _ = tick.n
        return Group {
            if let editor, let ui {
                content(editor, ui)
            } else {
                Color.clear.frame(height: 0)
            }
        }
        .onReceive(editor?.objectWillChange
            ?? ObservableObjectPublisher()) { _ in
            tick.n &+= 1
        }
        .onReceive(ui?.objectWillChange
            ?? ObservableObjectPublisher()) { _ in
            tick.n &+= 1
        }
    }

    private func content(
        _ editor: EditorModel,
        _ ui: EditorView.EditorUI) -> some View {
        let facade = facade(editor, ui)
        let mode = EditorAccessoryMode.decide(
            gateOn: gateOn,
            panelKind: editor.panelKind,
            mdBarEligible: facade.mdBarEligible(
                kbVisible: true))
        let panelContentH = ui.slashPanelH > 0
            ? ui.slashPanelH
            : facade.slashEstimateH()
        let bandHeight = EditorAccessoryMode.height(
            mode: mode,
            capsuleH: duoChrome.mdBarCapsuleH,
            gap: duoChrome.kbCapsuleGap,
            panelContentH: panelContentH,
            panelMaxH: panelMaxH)
        return Group {
            switch mode {
            case .none:
                Color.clear.frame(height: 0)
            case .mdBar:
                facade.mdBarContent
                    .frame(height:
                        duoChrome.mdBarCapsuleH,
                        alignment: .bottom)
                    .padding(.bottom,
                             duoChrome.kbCapsuleGap)
            case .slash:
                slashContent(editor, ui, facade,
                             bandHeight)
            }
        }
        .frame(maxWidth: .infinity,
               maxHeight: .infinity,
               alignment: .bottom)
        .padding(.leading,
                 duoChrome.insets.leading)
        .padding(.trailing,
                 duoChrome.insets.trailing)
        .ignoresSafeArea()
        .onAppear { onHeight(bandHeight, mode) }
        .onChange(of: "\(mode.rawValue)"
            + "|\(Int(bandHeight))") { _ in
            onHeight(bandHeight, mode)
        }
    }

    /// 斜杠面板 accessory 呈现：宽/左位认
    /// 旧栏钳放置单式（panelPlacement+栏界，
    /// 双栏面板不溢邻栏同旧），底距 12 贴
    /// 键盘上方；锚位纵向账退役（承载由系
    /// 统定，输入行经 reveal 带界保可视）。
    private func slashContent(
        _ editor: EditorModel,
        _ ui: EditorView.EditorUI,
        _ facade: EditorView,
        _ bandHeight: CGFloat) -> some View {
        let bounds = facade.panelColumnBounds(
            anchorBlockId: editor.slashBlockId,
            viewW: ui.viewW)
        let anchorRect =
            editor.panelAnchorWindowRect()
        let blk = editor.slashBlockId.flatMap {
            editor.blockById($0)
        }
        let place = EditorView.panelPlacement(
            desiredW: facade.slashPanelWidth(
                viewW: ui.viewW),
            anchorX: (anchorRect?.minX
                ?? blk?.winMinX ?? 0)
                - duoChrome.insets.leading,
            bounds: bounds)
        return HStack(spacing: 0) {
            facade.slashPanel(maxH: panelMaxH)
                .frame(width: place.width)
                .clipped()
            Spacer(minLength: 0)
        }
        .padding(.leading, place.left)
        .padding(.bottom, 12)
        .frame(height: bandHeight,
               alignment: .bottom)
    }
}

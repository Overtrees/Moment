// 编辑器视图族（上帝文件拆分 B13 自 MomentApp.swift 迁出，
// 纯搬移零行为变更；拆分总图见 docs/reports/
// plan_godfile_split.md）。CardEditSheets + BlockRow +
// EditorView + EditorHeaderView（编辑页主视图面：块行/
// 页眉标题胶囊/落焦与拖拽呈现）整段迁出。
import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// 卡编辑态的选图/输链接面打包（图库加图多选、图库
/// 换图单选、音乐卡 URL 编辑）：独立 modifier 承载，
/// 避免 EditorView body 修饰链类型检查超时。

struct EditorView: View {
    @ObservedObject var editor: EditorModel
    var onOpenMemo: ((MemoItem) -> Void)? = nil
    /// 返回出口（0.9.50 呈现重构）：由转场宿主注入
    /// （pop 当前承载控制器）；页眉返回钮经
    /// EditorHeaderView.onBack 消费。旧形态靠环境
    /// dismiss 在 NavigationStack 内 pop，呈现改
    /// UIKit push 后改走此确定性出口。
    var onClose: (() -> Void)? = nil
    @StateObject var ui = EditorUI()
    // 字体代次观察（fix_dynamic_type_follow）：系
    // 统类别变更时整树重演算，驱动 BlockTextView
    // 的 epoch 重刷与各 dynFont 量测重算——编辑器
    // 经 UIHostingController 承载，trait 转发不作
    // 唯一依赖，变更自 hub 的 UIKit 通知直达。
    @ObservedObject private var fontHub = FontHub.shared
    // 语言观察（AUD-C-04）：编辑器整树（含斜杠面板）
    // 随 LangStore 变更重演算，与其余页面同口径。
    @EnvironmentObject private var langStore: LangStore
    @Environment(\.dismiss) private var dismiss
    // M30：减弱动态效果时浮层进出场降级瞬时。
    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion
    @FocusState var linkFieldFocused: Bool
    @FocusState var atomDraftFocused: Bool
    // 字号走 ScaledMetric 相对缩放（基准与既有定值逐值一致）。
    @ScaledMetric(relativeTo: .caption2)
    var f10: CGFloat = 10
    @ScaledMetric(relativeTo: .caption)
    var f12: CGFloat = 12
    @ScaledMetric(relativeTo: .body)
    var f14: CGFloat = 14
    @ScaledMetric(relativeTo: .title)
    var f28: CGFloat = 28
    @ScaledMetric(relativeTo: .title2)
    var f22: CGFloat = 22
    @ScaledMetric(relativeTo: .title3)
    var f19: CGFloat = 19
    // 字形封顶同源度量（impl_dt_layout_resilience）：
    // f20 供斜杠行/菜单行图标封顶（槽 24）、f17 供
    // 双栏行图标封顶（槽 24）、f34 为导出徽章盒
    // （随徽章字 caption2 同源缩放，默认档恒 34）；
    // 均默认档逐值不变。注：菜单/导出面板/双栏行
    // 实属 EditorView 作用域（DT 批 §6 归属口径）。
    @ScaledMetric(relativeTo: .title3)
    var f20: CGFloat = 20
    @ScaledMetric(relativeTo: .body)
    var f17: CGFloat = 17
    @ScaledMetric(relativeTo: .caption2)
    var f34: CGFloat = 34
    @ScaledMetric(relativeTo: .body)
    var f18: CGFloat = 18
    @ScaledMetric(relativeTo: .caption2)
    var f11: CGFloat = 11
    @ScaledMetric(relativeTo: .caption2)
    var f9: CGFloat = 9
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .footnote)
    var f13: CGFloat = 13
    // bgSheet/导出面板/菜单行的 subheadline 语
    // 义点喂点（fix_dynamic_type_follow 补声明）。
    @ScaledMetric(relativeTo: .subheadline)
    var f15: CGFloat = 15
    // 大屏铬面缩放观察（DuoChrome 单点令牌）。
    @ObservedObject var duoChrome = DuoChrome.shared

    init(editor: EditorModel,
         onOpenMemo: ((MemoItem) -> Void)? = nil,
         onClose: (() -> Void)? = nil) {
        _editor = ObservedObject(wrappedValue: editor)
        self.onOpenMemo = onOpenMemo
        self.onClose = onClose
        // 首帧发布收敛（0.9.48，治 S2）：标题草稿与
        // 反向链接初值在 UI 状态对象诞生时种子化——
        // 旧实现等 EditorView.onAppear 后逐个回写
        // @Published，首帧平白多一轮全量 body。种子
        // 值与旧 onAppear 回写值同源同口径（标题直
        // 取、反链按标题查库），行为等价。
        let ui = EditorUI()
        ui.titleDraft = editor.title
        ui.backlinks = editor.library.backlinks(
            forTitle: editor.title,
            excludeId: editor.item.id)
        _ui = StateObject(wrappedValue: ui)
    }

    final class EditorUI: ObservableObject {
        #if MOMENT_SIM_SCREENSHOTS
        // 模拟器景直读通道（Bridge 注册表在 sim 包为
        // 生产桩，景不得读注册表）：最近创建的
        // EditorUI 弱引用，景读 showMenu/showBgSheet/
        // menuPanelFrame/bgSheetColumns/bgSheetH。
        static weak var simCurrent: EditorUI?
        #endif
        @Published var showPhotoPicker = false
        @Published var showFilePicker = false
        @Published var showMenu = false
        @Published var showExport = false
        @Published var showBgSheet = false
        /// 背景图选图器呈现（feat_bg_image_option）：
        /// 底表内选/换图直达（门禁豁免面），回程经
        /// storeAttachment 入店后走 EditorModel.
        /// setBgImage 单点生效。
        @Published var showBgImagePicker = false
        /// 背景底表出场态（Web .sheet-wrap.is-closing）：
        /// 关闭先播 220ms 出场（opacity→0 + 下移 20），
        /// 卸载时点才应用待生效颜色（原版 closeWithAnim
        /// 口径）；gen 防快速重入时旧回调误卸载新开的表。
        @Published var bgClosing = false
        var bgGen = 0
        var bgPendingApply = false
        var bgPendingColor: String? = nil
        /// 底安全区（body 的 GeometryReader 喂入，背景
        /// 底表悬浮间距与卡内底距按 Web 口径含 safe）。
        var safeBottom: CGFloat = 0
        /// 键盘可见边沿（编辑页完成胶囊的触发源）：
        /// 单点喂入 = UIKit 键盘通知（keyboardWill
        /// Show/Hide，本类 init 注册、deinit 注销，
        /// 写点收敛于 setKbVisible 一处）。旧喂入
        /// （safeBottom 边沿 sb > 0）已废弃并实证
        /// 为 0.9.56 真机回归根因：safeBottom 是含
        /// 设备安全区的量、静息值 = 主屏指示条高
        /// （Face ID 机型 34）而非 0——键盘升起边
        /// 沿能跨过阈值（展开正常），落下边沿只回
        /// 落到 34、永不跨回 0，本位自首次升起即
        /// 闩锁为真、胶囊永不回缩（点完成/滑动收
        /// 起/失焦各路同病，完成钮只是验出点）。
        /// 量测类消费（safeBottom/kbPad/CREATE 计
        /// 时）不共此病：其数值本身即语义、静息
        /// 34 正是口径。键盘可见性是事实、不是量
        /// 测——只许由平台通知喂入，不许再从任何
        /// 几何量派生（防回潮，F29-2 锁）。
        @Published var kbVisible = false
        /// 键盘真高（同一通知单点喂入：keyboard-
        /// FrameEnd 的 height、隐藏归 0）——悬浮
        /// MD 条的停靠单源（0.9.125 根治：122 的
        /// kbPad 安全区派生在真机令浮条落点失
        /// 准，本量只认平台给的键盘帧、不从任
        /// 何几何量派生；kbPad 仍供内容底距的
        /// 量测类消费、与本量分工不混）。
        @Published var kbHeight: CGFloat = 0
        /// 键盘顶窗位（同一通知帧 minY 单点喂入）：
        /// 滚动跟随目标行底以此为真值——viewH 是
        /// 编辑区高（键盘收缩后量），viewH−kbHeight
        /// 双扣键盘、锚位高悬（模拟器量测目标行底
        /// 383 vs 胶囊顶 605）。
        var kbTopWinY: CGFloat = 0
        /// 键盘动画时长（通知自带、非 Published）：
        /// MD 胶囊停靠底距按此动画，与键盘同拍
        /// 落定（体检线3 A1，Menus mdBarLayer
        /// 消费）。缺省 0.25 = 系统键盘常用档。
        var kbAnimDuration: Double = 0.25
        /// 滚动视口窗帧（各滚动面几何回写、非
        /// Published）：scrollTo 分数锚的换算分母
        /// 与原点，不以 viewH 代替。键 = 滚动面
        /// 名（single/flow/col0/col1，体检线3
        /// A3②双栏跟随与单列共用单点换算）。
        var scrollWinByKey: [String: CGRect] = [:]
        /// 滚动跟随 1pt 底标记窗位（按滚动面
        /// 名，标记 onGeometryChange 回写、非
        /// Published 防滚动期重构）。
        var caretMarkerWinYByKey: [String: CGFloat] = [:]
        /// 各滚动面 UIScrollView 弱注册（内容探针
        /// 沿 superview 链认领回写、非 Published）：
        /// 光标跟随按 delta 直调 contentOffset 的
        /// 执行面（fix_ios_kb_caret_visibility，
        /// 替 1pt 标记分数锚钳位——光标下方内容
        /// 高时锚钳 0.95 过滚整页）。
        final class WeakScrollBox {
            weak var sv: UIScrollView?
        }
        var scrollViewByKey: [String: WeakScrollBox] = [:]
        /// 用户手动滚动裁决账：最近手动滚动时刻
        /// 与当时键盘是否在位；跟随动画窗内几何
        /// 变化不记手动（followScrollUntil）。
        var userScrollAt: TimeInterval = 0
        var kbVisibleAtUserScroll = false
        var followScrollUntil: TimeInterval = 0
        /// reveal 几何就绪重试账（fix_ios_kb_
        /// avoid_tail 场景二）：新建行落焦时光标
        /// 几何（段帧/矩形）可能未就绪，跟随以有
        /// 界重试等就绪再裁决，单飞取消旧账。
        var followRetryWork: DispatchWorkItem?
        var followRetryLeft: Int = 0
        /// reveal 链账（线 W）：一次推滚+复检链的
        /// 序号与终局事实——logOnce 键带链序号，
        /// 同键二次收敛/钳位终局不被去重吞（真机
        /// 日志复检收敛与否不可判读的根因）；终局
        /// 值供 exhausted 行对账。
        var followChainSeq: Int = 0
        var followChainRevealed = false
        var followChainSettleChecked = false
        var followSettleWork: DispatchWorkItem?
        var followLastClampShort: CGFloat = 0
        var followLastCaretBottom: CGFloat = 0
        var followLastKbTop: CGFloat = 0
        var followLastTarget: CGFloat = 0
        private var kbTokens: [NSObjectProtocol] = []

        init() {
            #if MOMENT_SIM_SCREENSHOTS
            EditorUI.simCurrent = self
            #endif
            let nc = NotificationCenter.default
            // 三通知同点喂入（体检线3 A1）：旧形态
            // 只听 WillShow/Hide，可见期切输入法/
            // 表情/听写条/旋转致帧高变化而 WillShow
            // 不重发时 kbHeight/kbTopWinY 陈旧、胶
            // 囊间距 ≠1。WillChangeFrame 补齐帧变
            // 化面（首页搜索胶囊同口径）；hide 时
            // ChangeFrame 的 end 帧整帧滑出屏底
            // （minY ≥ 窗高、帧高不归零），须甄别
            // 为不可见，见 noteKbFrame。
            for (name, src) in [
                (UIResponder
                    .keyboardWillShowNotification,
                 "show"),
                (UIResponder
                    .keyboardWillChangeFrameNotification,
                 "change"),
                (UIResponder
                    .keyboardWillHideNotification,
                 "hide"),
            ] {
                kbTokens.append(nc.addObserver(
                    forName: name,
                    object: nil, queue: .main) {
                    [weak self] n in
                    self?.noteKbFrame(n, src: src)
                })
            }
        }

        /// 键盘通知单点收口：帧事实 → 可见位/真
        /// 高/顶窗位/动画时长。可见判定认 end 帧
        /// 与窗口的交叠（minY < 窗高）：hide 的
        /// ChangeFrame end 帧在屏外、判不可见；
        /// WillHide 无帧亦不可见。窗高认 key
        /// window bounds（旋转后即新朝向高，
        /// UIScreen bounds 横屏恒竖屏高不可用，
        /// 首页搜索胶囊同证）。
        private func noteKbFrame(
            _ n: Notification, src: String) {
            let frame = n.userInfo?[
                UIResponder
                    .keyboardFrameEndUserInfoKey]
                as? CGRect
            if let d = n.userInfo?[
                UIResponder
                    .keyboardAnimationDurationUserInfoKey]
                as? NSNumber, d.doubleValue > 0 {
                kbAnimDuration = d.doubleValue
            }
            let winH = UIApplication.shared
                .connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap(\.windows)
                .first(where: \.isKeyWindow)?
                .bounds.height ?? 0
            let visible = src != "hide"
                && frame != nil
                && (winH <= 0
                    || (frame?.minY ?? 0) < winH - 1)
                && (frame?.height ?? 0) > 0
            kbTopWinY = visible
                ? (frame?.minY ?? 0) : 0
            setKbVisible(
                visible,
                height: visible
                    ? (frame?.height ?? 0) : 0,
                src: src)
        }

        deinit {
            for t in kbTokens {
                NotificationCenter.default
                    .removeObserver(t)
            }
        }

        /// 键盘可见唯一写点：翻转才写并记行——桥
        /// 侧据此行与 donecapsule expand/collapse
        /// 行对读，可判「键盘事实 → 状态位 → 派
        /// 生 → 呈现」断在哪段。
        private func setKbVisible(_ visible: Bool,
                                  height: CGFloat,
                                  src: String) {
            // 真高随写（可见期换输入法等帧高变化
            // 经 ChangeFrame 同步更新、停靠随之移
            // 位）；帧决策恒记行（src/h/top/visible
            // 一行可判胶囊间距断在哪段），可见位
            // 翻转另记既有行（桥侧对读口径不变）。
            kbHeight = visible ? height : 0
            DiagLog.shared.log(.trace,
                "EDIT kb frame src=\(src) "
                + "visible=\(visible ? 1 : 0) "
                + "h=\(Int(kbHeight)) "
                + "top=\(Int(kbTopWinY))")
            guard kbVisible != visible else { return }
            kbVisible = visible
            DiagLog.shared.log(.trace,
                "EDIT kb visible=\(visible ? 1 : 0) "
                + "src=notify h=\(Int(height))")
        }

        /// 发起背景底表关闭：只置出场态，实际卸载与
        /// 颜色生效由 EditorView 的 onChange 编排。
        func beginBgClose(apply: Bool, color: String?) {
            if bgClosing { return }
            bgGen += 1
            bgPendingApply = apply
            bgPendingColor = color
            bgClosing = true
        }
        @Published var showAttachChoice = false
        /// 音乐卡「编辑」即时动作（Web 口径：输 URL 重
        /// 解析，无持续编辑态）：EditorView 层 alert 承载。
        @Published var musicEditBlockId: String?
        @Published var musicURLDraft = ""
        @Published var titleDraft = ""
        @Published var linkError = false
        var viewW: CGFloat = 0
        var viewH: CGFloat = 0
        /// 满屏高（键盘收缩前）：viewH 是键盘
        /// 收缩后编辑区高，弹窗限高/横屏判定认
        /// 本量，防输入态 viewH<500 误判横屏
        /// （fix_ios_editor_popup_kb）。
        var fullViewH: CGFloat {
            viewH + (kbVisible ? kbHeight : 0)
        }
        /// 标题编辑会话起点快照（Esc 还原源）。
        @Published var titleBase = ""
        @Published var shareURL: URL?
        /// HTML 分享自备预览（任务25）：与 shareURL
        /// 同批置位、分享面关闭清零。
        var sharePreviewTitle: String?
        var sharePreviewImage: UIImage?
        @Published var linkDraft = ""
        @Published var backlinks: [MemoItem] = []
        @Published var showAvatarChoice = false
        @Published var showAvatarPicker = false
        /// 宽屏判定（Web 媒体查询口径）：(宽≥768 且 高≥600)
        /// 或 宽≥1100。由 EditorView 的 GeometryReader 喂入。
        @Published var wide = false
        /// 菜单面板整树已建（0.9.48 惰性构建）：隐藏
        /// 态不再每轮 body 重构整树（S2），转场落定
        /// 后预建或首次打开时即时建（见 EditorView）。
        @Published var menuBuilt = false
        /// 键盘落定底距（0.9.48，治 S3）：编辑区内容
        /// 对键盘安全区免疫、框高恒定，键盘遮挡量改
        /// 由内容底 padding 在落定时一次应用（去抖
        /// 80ms，动画期不逐帧重排）；落定值与旧口径
        /// （安全区逐帧收缩框高）的稳态避让量一致。
        @Published var kbPad: CGFloat = 0
        var kbPadWork: DispatchWorkItem?
        /// 斜杠/链接面板内容实测高（面板内 VStack
        /// onGeometryChange 回写，任务22 改内容高口
        /// 径与 menuPanelH 同机制）：帧高 = min(内
        /// 容高， cap)，纵向锚按帧高定顶边；0 = 尚
        /// 未量得，首帧走构成估高。
        @Published var slashPanelH: CGFloat = 0
        /// 原子/链接面板内容实测高（线H 2026-12-15
        /// 按钮溢出根治）：三面板高度账分离——旧
        /// 形态共用 slashPanelH，前一面板（斜杠列
        /// 表/标记面板）陈旧值定新面板帧高，内容
        /// 高于帧高时按钮行溢出底缘。各面板只回
        /// 写自有账，0 = 未量得走构成估高。
        @Published var atomPanelH: CGFloat = 0
        @Published var linkPanelH: CGFloat = 0
        /// 斜杠面板限高（cap）回写（U2 P3 扩展）：
        /// slashLayer 以与渲染同一 maxH 公式在既有
        /// onGeometryChange 量测点同点回写，供
        /// slash_panel 探针三值对读（contentH/
        /// renderedH = slashPanelH 实测回写、cap =
        /// 本值）；探针侧不重算公式，防双轨漂移。
        @Published var slashPanelMaxH: CGFloat = 0
        /// ••• 菜单内容实测高（面板内 VStack 的
        /// onGeometryChange 回写）：面板高 = 内容高
        /// （上限沿旧 cap）——旧实现 ScrollView 在
        /// ZStack 里被同级 Color.clear 撑到 cap、
        /// 内容悬空（截图四，fix_lift_spacing.md）；
        /// 0 = 尚未量得，首帧走构成估高。
        @Published var menuPanelH: CGFloat = 0
        /// 背景底表实测内容高（与 menuPanelH 同机制，
        /// impl_dt_layout_resilience）：0 = 未量得，
        /// 首帧走构成估高；帧高 = min(实测， 视口 − 28），
        /// 超出内滚——矮高 × 大字号组合下底表不再顶出屏外。
        @Published var bgSheetH: CGFloat = 0
        /// 背景底表呈报分支量测通道（fix_bg_sheet_
        /// remove_stale_r2）：BgSheetView 落定点回写
        /// 所呈分支（image/add），非 Published 同
        /// 纪律；自检面据此判派生是否同拍呈现。
        var bgSheetPresentedBranch: String = ""
        var bgSheetColumns: Int = 0
        /// 底表色点/移除钮窗帧量测通道（bg-color-
        /// hold 景真点落点，非 Published 同纪律）。
        var bgDotFrames: [CGRect] = []
        var bgRemoveFrame: CGRect? = nil
        var deviceSafeBottom: CGFloat = 0
        /// 导出面板实测内容高（同 bgSheetH 机制）：
        /// 帧高 = min(实测, 视口 − 67)，超高内滚。
        @Published var exportPanelH: CGFloat = 0
        /// 单文件 MD 体积引导（线 AO）：面板呈现时经 core 估算单源判定。
        @Published var exportMdRecommendBundle = false
        /// 导出子面板（线 AS，系统 sheet）：0 无、
        /// 1 Markdown、2 HTML；形态默认随引导
        /// （超阈值资产包），用户改选记 formUser。
        @Published var exportSheetKind = 0
        @Published var exportMdFormBundle = false
        @Published var exportMdFormUser = false
        /// 选项面重绘戳（偏好为 UserDefaults 单
        /// 源，sheet 内切换后自增触发重绘）。
        @Published var exportOptsStamp = 0
        /// ••• 菜单面板帧（window 坐标，GeometryReader 回写量测通道）：自检 menuPanel 面 frame 来源（U1）。
        var menuPanelFrame: CGRect? = nil
        /// ••• 钮帧（window 坐标，钮面 Geometry-
        /// Reader 回写，非 @Published 量测通道）：
        /// 自检驱动 editor.moreBtn 面的 frame
        /// 来源——真点坐标认实测帧，不认安全区
        /// 估式（Duo 双屏窗 safeAreaInsets 与
        /// 布局安全区脱钩，估式落空实证 CI
        /// 50030099753）。
        var moreBtnFrame: CGRect? = nil
        /// 菜单背景行/导出返回钮帧（window 坐标，
        /// GeometryReader 回写量测通道）：自检真
        /// 点认实测帧不认面板推算（动画期陈旧
        /// 落错行实证 CI 50037584257/50043618063）。
        var bgRowFrame: CGRect? = nil
        var exportBackFrame: CGRect? = nil
        /// 返回钮帧量测通道（线 S）：采样认实测帧不认布局常数。
        var backBtnFrame: CGRect? = nil
    }

    // 编辑页口径（Web .detail/.editor-fab/.editor-title-dock）：
    // 悬浮玻璃圆钮（左返回/右更多，46px，top=安全区+7）+
    // 居中标题坞（72 头像圆 + 66 高标题胶囊，标题 14/600
    // 居中、副行 10px 日期·字数）；正文上距 155 口径。
    var body: some View {
        // CREATE 量测：body 轮数（S2），仅新建回合在位
        // 时计数，普通打开零开销（guard 即返回）。
        editor.noteBodyPass()
        return ZStack(alignment: .top) {
            // 内容层对键盘安全区免疫（0.9.48，治 S3）：
            // 滚动框高不随键盘动画逐帧变，遮挡量改由
            // 内容底 padding 落定后一次应用（ui.kbPad）。
            contentArea
                .ignoresSafeArea(.keyboard, edges: .bottom)
                .onTapGesture {
                    // 卡编辑态点外退出（惰性区域路）：
                    // 本容器级 tap 只达行间空白/热区
                    // 等无自有手势的区域；行上点按由
                    // BlockRow 的 simultaneousGesture
                    // 汇聚 noteRowTap（fix_card_edit_
                    // chrome_lifecycle——旧形态只有
                    // 本路，子面手势/按钮/文本视图截
                    // 断后父级收不到、点其他块恒退出
                    // 不能）。两路同归 exitCardEdit
                    // 单点。
                    if editor.cardEditBlockId != nil {
                        editor.exitCardEdit(via: "tap")
                    }
                }
            EditorHeaderView(editor: editor, ui: ui,
                             scroll: editor.scrollState,
                             onBack: onClose)
            if editor.slashBlockId != nil
                || editor.atomEdit != nil {
                slashLayer
            }
            // MD 悬浮条（恢复 122 挂载形态、用户
            // 2026-12-06 裁定）：键盘在位时挂载，
            // 条内按选区态分流（套用条/样式钮），
            // 见 Menus mdBarLayer；停靠认 kbHeight
            // 键盘真高（0.9.125 根治）。
            if ui.kbVisible {
                mdBarLayer
            }
            // 拾起浮层菜单（形态 U 全块型单层，拾
            // 起骑乘呈现，锚块面）。
            if editor.cardMenuBlockId != nil {
                cardMenuLayer
                    .transition(.scale(
                        scale: 0.92, anchor: .top)
                        .combined(with: .opacity))
            }
            // ••• 菜单进出场（M13）：右上锚点 scale 0.92 +
            // 上移 10 + 淡入，220ms 弹簧；常驻挂载、隐藏
            // 时禁命中（Web 关闭播满再卸载的等价处理）。
            // 0.9.48 惰性构建（治 S2）：整树（ScrollView +
            // 菜单项）在 ui.menuBuilt 前不构建——旧实现隐
            // 藏态仍每轮 body 全量重构。预建时点 = 转场
            // 落定事件（settleTick，偿还批一 A-7 改挂，
            // 见 onAppear/onChange），窗内抢先打开由
            // showMenu 的 onChange 兜底即时建（首开无进
            // 场动画、其后与旧口径一致）。
            if ui.menuBuilt {
                menuPanel
                    .opacity(ui.showMenu ? 1 : 0)
                    .scaleEffect(ui.showMenu ? 1 : 0.92,
                                 anchor: .topTrailing)
                    .offset(y: ui.showMenu ? 0 : -10)
                    .allowsHitTesting(ui.showMenu)
                    .animation(.spring(response: 0.22,
                                       dampingFraction: 0.82),
                               value: ui.showMenu)
            }
            // 背景色浮动底表（Web .sheet-wrap + .bg-sheet
            // 全形态）：悬浮卡（左右 14、底 = 安全区+14、
            // 全角 radius 28、上限 600 居中）+ 进出场
            // （opacity 200ms / 下移 20px + 250ms 弹簧
            // timingCurve(0.34,1.56,0.64,1)，出场 220ms
            // 后卸载且颜色在卸载时才生效）。不用系统
            // sheet（detent 几何两度翻车）、不用贴底全
            // 宽（那是上版自创形态、且丢了动画）。
            if ui.showBgSheet {
                GeometryReader { geo in
                    ZStack(alignment: .bottom) {
                        Color.clear
                            .frame(maxWidth: .infinity,
                                   maxHeight: .infinity)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                ui.beginBgClose(
                                    apply: false, color: nil)
                            }
                            // P-06：遮罩冗余关闭路隐藏。
                            .accessibilityHidden(true)
                        bgSheet
                            .frame(maxWidth: 600)
                            .padding(.horizontal, 14)
                            .padding(.bottom,
                                     geo.safeAreaInsets.bottom
                                        + 14)
                            .offset(y: ui.bgClosing ? 20 : 0)
                            .opacity(ui.bgClosing ? 0 : 1)
                            .animation(reduceMotion
                                           ? nil
                                           : .timingCurve(
                                               0.34, 1.56, 0.64, 1,
                                               duration: 0.25),
                                       value: ui.bgClosing)
                    }
                }
                .onAppear { ui.bgClosing = false }
            }
            // 一次性手势提示浮层（impl_image_
            // gesture_hint，审计 P-09）：ZStack
            // 尾子级、底部浮出不占位；呈现与只出
            // 一次的裁决在 GestureHintCenter 单
            // 点，本行只挂呈现面。
            GestureHintOverlay()
        }
        // 自检驱动注册（U1）：••• 菜单面锚点挂编
        // 辑器根（编辑器在位期间恒在层级）——
        // open/close 与页眉钮 toggle 同写
        // ui.showMenu 一个状态位（显式两向版），
        // frame 读 menuPanelFrame 量测通道。
        .background(UITestAnchor(providesFrame: true) {
            UITestSurfaceEntry(
                id: "editor.menuPanel", kind: "panel",
                instance: "-",
                frameInWindow: { ui.menuPanelFrame },
                actions: [
                    "open": { _ in
                        ui.showMenu = true
                    },
                    "close": { _ in
                        ui.showMenu = false
                    },
                ],
                state: [
                    "open": {
                        ui.showMenu ? "true" : "false"
                    },
                    "renderedH": {
                        ui.menuPanelFrame.map {
                            "\($0.height)"
                        } ?? ""
                    },
                    "contentH": { "\(ui.menuPanelH)" },
                    "capped": {
                        ui.menuPanelH
                            > max(200, ui.fullViewH - 67)
                            ? "true" : "false"
                    },
                ])
        })
        // 自检驱动注册（fix_bg_sheet_remove_stale_
        // r2）：背景底表面挂编辑器根（恒在层级）——
        // open 与菜单背景行同两写（bgClosing 先置、
        // showBgSheet 后置），removeImage 与底表
        // 移除钮同调模型单点 setBgImage(nil)，close
        // 走 beginBgClose 不生效路；状态 presented-
        // Branch 读 BgSheetView 呈报通道（派生完成
        // 更新才推进），与 modelFid（模型现值）对
        // 读即分判「派生未达 / 呈现未随」。
        .background(UITestAnchor {
            UITestSurfaceEntry(
                id: "editor.bgSheet", kind: "panel",
                instance: "-",
                actions: [
                    "open": { _ in
                        ui.bgClosing = true
                        ui.showBgSheet = true
                    },
                    "close": { _ in
                        ui.beginBgClose(
                            apply: false, color: nil)
                    },
                    "removeImage": { _ in
                        editor.setBgImage(nil)
                    },
                ],
                state: [
                    "open": {
                        ui.showBgSheet ? "true" : "false"
                    },
                    "presentedBranch": {
                        ui.bgSheetPresentedBranch
                    },
                    "modelFid": {
                        editor.bgImageFileId ?? "-"
                    },
                    "columns": { "\(ui.bgSheetColumns)" },
                    "sheetH": { "\(ui.bgSheetH)" },
                    "viewH": { "\(ui.viewH)" },
                ])
        })
        // 自检驱动注册（U4a）：斜杠面板面挂编辑器
        // 根（恒在层级，面板未开时 open=false 可
        // 读）——状态直读 EditorModel 斜杠三位
        // （slashBlockId/slashQuery/slashSel），选
        // 中命令由 SlashCmds.rowCommands 单源派
        // 生；动作走 slashMoveSel/slashApply-
        // Selected 具名入口（与键盘导航/回车执行
        // 同体），close 为模型 close() 同写（直
        // 置 slashBlockId=nil）。
        .background(UITestAnchor(providesFrame: true) {
            UITestSurfaceEntry(
                id: "editor.slashPanel", kind: "panel",
                instance: "-",
                actions: [
                    "applySelected": { _ in
                        editor.slashApplySelected()
                    },
                    "moveSel": { d in
                        editor.slashMoveSel(
                            Int(d ?? 1))
                    },
                    "close": { _ in
                        editor.invalidateSlashSession(
                            reason: "driverClose")
                    },
                ],
                state: [
                    "open": {
                        editor.slashBlockId != nil
                            ? "true" : "false"
                    },
                    "query": { editor.slashQuery },
                    "sel": { "\(editor.slashSel)" },
                    "count": {
                        "\(SlashCmds.rowCommands(editor.slashQuery).count)"
                    },
                    "selAct": {
                        let cmds = SlashCmds
                            .rowCommands(editor.slashQuery)
                        guard !cmds.isEmpty else {
                            return ""
                        }
                        let i = min(max(editor.slashSel, 0),
                                    cmds.count - 1)
                        return cmds[i].act
                    },
                    // U2 P3 扩展三值（EDT-36）：
                    // panelH = 内容高实测回写（任务
                    // 22 口径见探针注）、panelMaxH
                    // = cap 同点回写。
                    "panelH": { "\(ui.slashPanelH)" },
                    "panelMaxH": {
                        "\(ui.slashPanelMaxH)"
                    },
                ])
        })
        // 自检驱动注册（impl_image_gesture_hint）：
        // 一次性手势提示面——两持久旗与在位类直
        // 读 GestureHintCenter 单点；reset 为自
        // 检专用复位（清两旗 + 收在位 + 清节流
        // 账），供桥场景复跑「只出一次」全程判
        // 读。编辑器在位期间恒在层级（与菜单面
        // 同纪律），未出提示时三值恒可读。
        .background(UITestAnchor {
            UITestSurfaceEntry(
                id: "editor.gestureHint", kind: "hint",
                instance: "-",
                actions: [
                    "reset": { _ in
                        GestureHintCenter.shared
                            .resetForProbe()
                    },
                ],
                state: [
                    "imageShown": {
                        GestureHintCenter.hasShown(
                            .imageCard)
                            ? "true" : "false"
                    },
                    "avatarShown": {
                        GestureHintCenter.hasShown(
                            .avatar)
                            ? "true" : "false"
                    },
                    "active": {
                        GestureHintCenter.shared
                            .active?.rawValue ?? "none"
                    },
                ])
        })
        .onChange(of: ui.showMenu) { open in
            // 菜单惰性构建的抢先兜底：预建时点（转场
            // 落定）未到就打开，立即建整树。
            if open && !ui.menuBuilt { ui.menuBuilt = true }
        }
        .modifier(SurfaceKbDismiss(
            editor: editor, ui: ui))
        .onChange(of: editor.settleTick) { _ in
            // 菜单预建的落定触发面（A-7）：转场落定
            // 拍建整树，此后稳态打开带进出场动画；
            // 落定前打开由上方 showMenu 兜底即时建。
            if !ui.menuBuilt { ui.menuBuilt = true }
        }
        // 底表关闭编排（线 N 暂存落盘+离场收口）：
        // 修饰器单点，见 MomentEditorBg。
        .modifier(BgCloseOrchestration(
            editor: editor, ui: ui))
        .background(GeometryReader { geo in
            Color.clear
                .onAppear {
                    syncWide(geo.size)
                    ui.safeBottom =
                        geo.safeAreaInsets.bottom
                    if !ui.kbVisible {
                        ui.deviceSafeBottom =
                            ui.safeBottom
                    }
                }
                .onChange(of: geo.size) { newSize in
                    syncWide(newSize)
                }
                .onChange(of: geo.safeAreaInsets.bottom) {
                    sb in
                    // CREATE kb 打点：首次由 0 变非零
                    // ≈ 键盘开始呈现（落定近似）。
                    if ui.safeBottom == 0 && sb > 0 {
                        editor.noteCreateKb()
                    }
                    ui.safeBottom = sb
                    if !ui.kbVisible {
                        ui.deviceSafeBottom = sb
                    }
                    // 键盘可见边沿（完成胶囊触发源）
                    // 不在此发布：safeBottom 静息 = 设
                    // 备安全区（非 0），sb > 0 派生会
                    // 在首次升起后闩锁为真、胶囊永不
                    // 回缩（0.9.56 真机回归，定案
                    // fix_donecapsule_retract.md）；
                    // kbVisible 已移交 EditorUI 的键
                    // 盘通知单点喂入，本段只管量测类
                    // 三件（safeBottom/CREATE/kbPad）。
                    // 底距落定应用（0.9.48）：动画期逐
                    // 帧值只记 safeBottom，kbPad 去抖后
                    // 一次生效、不逐帧重排内容。
                    ui.settleKbPad(sb)
                }
        })
        .onAppear {
            Library.markScene(LaunchStep.sceneEditor)
            // 打开留痕单点收敛（G4）：行点按/网格/右
            // 键菜单/wiki/反向链接全部入口都经本页出
            // 现，一处记行即全覆盖（Web row open 口径）。
            DiagLog.shared.log(.info,
                "APP row open \(editor.item.id)")
            DiagLog.shared.log(.trace,
                "SCROLL open blocks=\(editor.blocks.count) "
                + "types=\(editor.blocks.map { $0.type }.joined(separator: ","))")
            // 标题草稿/反链初值已在 init 种子化
            // （0.9.48），此处不再回写 @Published 触
            // 发二次全量 body（治 S2）。
            // 菜单整树惰性预建：改挂转场落定事件
            // （editor.settleTick，宿主在转场落定单
            // 点发布）——已落定呈现（关联替换等）
            // settleTick 已 >0、本轮即建；普通 push
            // 由下方 onChange 在落定拍建。旧
            // onAppear + 0.6s 经验常数定时预建已删
            // （补丁债偿还批一 A-7），稳态打开的进
            // 出场动画口径不变。
            if editor.settleTick > 0, !ui.menuBuilt {
                ui.menuBuilt = true
            }
            // 新建篇初始落焦：由首个文本块视图认领
            // （BlockTextView.updateUIView），但须等
            // 转场宿主在 push 落定后开门（0.9.50 呈现
            // 重构：认领不再落在转场中段、键盘不与转
            // 场抢帧）。此处只记 CREATE 计时的出现点。
            editor.markCreateAppear()
        }
        .toolbar(.hidden, for: .navigationBar)
        // 图片页呈现已移交转场宿主（0.9.50）：旧形态
        // 经本视图的 navigationDestination 挂在首页
        // NavigationStack 上；编辑器改由 UIKit push
        // 承载后无栈祖先可挂，改由宿主订阅
        // editor.imageTarget 直接 push 图片页承载控
        // 制器（置位 push/清空 pop/关闭反向清空，语
        // 义逐项等价，见 MomentEditorTransition）。
        .onChange(of: editor.linkFormBlockId) { id in
            if id != nil {
                ui.linkDraft = "https://"
                ui.linkError = false
            }
        }
        .onDisappear {
            let estH = editor.blocks.reduce(0) {
                $0 + $1.height
            } + CGFloat(max(0, editor.blocks.count - 1)) * 6
                + 155 + 220 + 40
            DiagLog.shared.log(.trace,
                "SCROLL close maxY=\(Int(editor.scrollState.maxScrollY)) "
                + "estContentH=\(Int(estH)) "
                + "viewH=\(Int(ui.viewH)) "
                + "heights=\(editor.blocks.map { Int($0.height) })")
            editor.saveNow()
        }
        .animation(.easeOut(duration: 0.18),
                   value: editor.slashBlockId ?? "")
        .confirmationDialog(Lang.t("editor.avatar_title"),
            isPresented: Binding(
                get: { ui.showAvatarChoice },
                set: { ui.showAvatarChoice = $0 }),
            titleVisibility: .visible) {
            Button(Lang.t("editor.avatar_change")) { ui.showAvatarPicker = true }
            Button(Lang.t("editor.avatar_reset"), role: .destructive) {
                editor.library.setAvatar(
                    for: editor.item.id, dataURL: nil)
            }
            Button(Lang.t("action.cancel"), role: .cancel) {}
        }
        .sheet(isPresented: Binding(
            get: { ui.showAvatarPicker },
            set: { ui.showAvatarPicker = $0 })) {
            PhotoPicker { data, _ in
                // 统一转 JPEG data URL 存 avatars 通道
                // （与 Web 文件直读形同为 data URL）。
                if let img = UIImage(data: data),
                   let jpg = img.jpegData(
                    compressionQuality: 0.85) {
                    editor.library.setAvatar(
                        for: editor.item.id,
                        dataURL: "data:image/jpeg;base64,"
                            + jpg.base64EncodedString())
                }
            }
        }
        .sheet(isPresented: Binding(
            get: { ui.showBgImagePicker },
            set: { ui.showBgImagePicker = $0 })) {
            PhotoPicker { data, pname in
                guard let fid = editor.library
                    .storeAttachment(
                        data, name: pname)
                else {
                    DiagLog.shared.log(.error,
                        "背景图未生效（附件入店失败）")
                    return
                }
                editor.setBgImage(fid)
            }
            .ignoresSafeArea()
        }
        .sheet(isPresented: Binding(
            get: { ui.showPhotoPicker },
            set: { ui.showPhotoPicker = $0 })) {
            PhotoPicker(
                onPick: { data, pname in
                    guard let fid = editor.library
                        .storeAttachment(
                            data, name: pname)
                    else {
                        DiagLog.shared.log(.error,
                            "选图未成块（附件入店失败）")
                        return
                    }
                    editor.addImageBlock(fileId: fid)
                },
                allowVideo: true,
                onPickVideo: { url, _ in
                    // 选片路视频：占位先行+异步入店，
                    // 不再主线程整读冻结页面。
                    editor.startAttachImport(urls: [url])
                })
            .ignoresSafeArea()
        }
        .sheet(isPresented: Binding(
            get: { editor.showReplacePicker },
            set: { editor.showReplacePicker = $0 })) {
            PhotoPicker { data, pname in
                guard let fid = editor.library
                    .storeAttachment(
                        data, name: pname)
                else {
                    DiagLog.shared.log(.error,
                        "换图未生效（附件入店失败）")
                    return
                }
                editor.replaceImage(fileId: fid)
            }
            .ignoresSafeArea()
        }
        // B-06（m-05）：系统 sheet 唤起前清斜杠会
        // 话——Web openSlashImage/openSlashGallery
        // 在 input.click 前 closeMenu；原生 sheet
        // 关闭后焦点回文本视图重跑 updateSlash，
        // 陈旧会话令面板在选图返回后复现（幽灵面
        // 板）。三 sheet 呈现真值任一转真即清面板
        // 态；token 文本不动（closeMenu 只关菜单
        // 同界），linkForm 会话独立、不在此列。
        .onChange(of: ui.showPhotoPicker) { v in
            if v {
                editor.invalidateSlashSession(
                    reason: "sheet")
            }
        }
        .onChange(of: ui.showFilePicker) { v in
            if v {
                editor.invalidateSlashSession(
                    reason: "sheet")
            }
        }
        .onChange(of: editor.showReplacePicker) { v in
            if v {
                editor.invalidateSlashSession(
                    reason: "sheet")
            }
        }
        .modifier(CardEditSheets(editor: editor, ui: ui))
        .sheet(isPresented: Binding(
            get: { ui.shareURL != nil },
            set: { if !$0 {
                ui.shareURL = nil
                ui.sharePreviewTitle = nil
                ui.sharePreviewImage = nil
            } })) {
            if let url = ui.shareURL {
                ShareSheet(
                    url: url,
                    previewTitle: ui.sharePreviewTitle,
                    previewImage: ui.sharePreviewImage)
            }
        }
        .confirmationDialog(Lang.t("menu.attach"),
            isPresented: Binding(
                get: { ui.showAttachChoice },
                set: { ui.showAttachChoice = $0 }),
            titleVisibility: .visible) {
            Button(Lang.t("attach.pick_media")) { ui.showPhotoPicker = true }
            Button(Lang.t("attach.pick_file")) {
                // dialog 退场完成后再呈现，杜绝竞态吞点按。
                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 0.4) {
                    ui.showFilePicker = true
                }
            }
            Button(Lang.t("action.cancel"), role: .cancel) {}
        }
        .sheet(isPresented: Binding(
            get: { ui.showFilePicker },
            set: { ui.showFilePicker = $0 })) {
            DocumentPicker(types: [.item], multi: true) {
                urls in
                ui.showFilePicker = false
                editor.startAttachImport(urls: urls)
            }
            .ignoresSafeArea()
        }
    }

    // 斜杠面板（Web 口径）：空查询 = 最近使用 + 基础块 +
    // 媒体块分组；有查询 = 拼音/关键词/中文过滤平铺；
    // 无匹配出提示行。点选即执行（Editor 作用域）。
    /// 卡片浮层菜单呈现层（Web CardMenuLayer 口径）：
    /// 贴卡下 8px、放不下上翻、宽 216、高按项数（有
    /// 编辑 114 / 无 64）；点遮罩关闭（并退出可能残
    /// 留的卡编辑态，Web 口径）。独立成段避免 EditorView
    /// body 类型检查超时。

}

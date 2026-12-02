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
    // 文字大小跟随系统（Dynamic Type 全量实装，
    // impl_dynamic_type_full）：无语义样式等值
    // 的字号走 ScaledMetric 相对缩放（基准值与
    // 既有定值逐值一致、默认档不变）。
    @ScaledMetric(relativeTo: .caption2)
    var f10: CGFloat = 10
    @ScaledMetric(relativeTo: .caption)
    var f12: CGFloat = 12
    @ScaledMetric(relativeTo: .body)
    var f14: CGFloat = 14
    @ScaledMetric(relativeTo: .title)
    var f28: CGFloat = 28
    @ScaledMetric(relativeTo: .title2)
    private var f22: CGFloat = 22
    @ScaledMetric(relativeTo: .title3)
    private var f19: CGFloat = 19
    // 字形封顶同源度量（impl_dt_layout_resilience）：
    // f20 供斜杠行/菜单行图标封顶（槽 24）、f17 供
    // 双栏行图标封顶（槽 24）、f34 为导出徽章盒
    // （随徽章字 caption2 同源缩放，默认档恒 34）；
    // 均默认档逐值不变。注：菜单/导出面板/双栏行
    // 实属 EditorView 作用域（DT 批 §6 归属口径）。
    @ScaledMetric(relativeTo: .title3)
    var f20: CGFloat = 20
    @ScaledMetric(relativeTo: .body)
    private var f17: CGFloat = 17
    @ScaledMetric(relativeTo: .caption2)
    private var f34: CGFloat = 34
    @ScaledMetric(relativeTo: .body)
    private var f18: CGFloat = 18
    @ScaledMetric(relativeTo: .caption2)
    var f11: CGFloat = 11
    @ScaledMetric(relativeTo: .caption2)
    private var f9: CGFloat = 9
    // 语义字体喂点（fix_dynamic_type_follow）。
    @ScaledMetric(relativeTo: .footnote)
    var f13: CGFloat = 13
    // bgSheet/导出面板/菜单行的 subheadline 语
    // 义点喂点（fix_dynamic_type_follow 补声明）。
    @ScaledMetric(relativeTo: .subheadline)
    private var f15: CGFloat = 15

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
        @Published var showPhotoPicker = false
        @Published var showFilePicker = false
        @Published var showMenu = false
        @Published var showExport = false
        @Published var showBgSheet = false
        /// 背景图选图器呈现（feat_bg_image_option）：
        /// 底表内选/换图直达（门禁豁免面），回程经
        /// putAttachment 落盘后走 EditorModel.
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
        private var kbTokens: [NSObjectProtocol] = []

        init() {
            let nc = NotificationCenter.default
            kbTokens.append(nc.addObserver(
                forName: UIResponder
                    .keyboardWillShowNotification,
                object: nil, queue: .main) { [weak self] n in
                let h = (n.userInfo?[
                    UIResponder
                        .keyboardFrameEndUserInfoKey]
                    as? CGRect)?.height ?? 0
                self?.setKbVisible(true, height: h)
            })
            kbTokens.append(nc.addObserver(
                forName: UIResponder
                    .keyboardWillHideNotification,
                object: nil, queue: .main) { [weak self] _ in
                self?.setKbVisible(false, height: 0)
            })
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
                                  height: CGFloat) {
            guard kbVisible != visible else { return }
            kbVisible = visible
            DiagLog.shared.log(.info,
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
        /// 标题编辑会话起点快照（Esc 还原源）。
        @Published var titleBase = ""
        @Published var shareURL: URL?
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
        private var kbPadWork: DispatchWorkItem?
        func settleKbPad(_ sb: CGFloat) {
            kbPadWork?.cancel()
            let work = DispatchWorkItem { [weak self] in
                guard let self, self.kbPad != sb else {
                    return
                }
                self.kbPad = sb
            }
            kbPadWork = work
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.08, execute: work)
        }
        /// 斜杠/链接面板实测高（呈现处 onGeometryChange
        /// 回写）：纵向锚按实测高定顶边，不用估高定中
        /// 心（线 2 #52）；0 = 尚未量得，首帧走构成估高。
        @Published var slashPanelH: CGFloat = 0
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
        /// 导出面板实测内容高（同 bgSheetH 机制）：
        /// 帧高 = min(实测, 视口 − 67)，超高内滚；
        /// 默认档内容恒低于上限、呈现逐值不变。
        @Published var exportPanelH: CGFloat = 0
        /// ••• 菜单面板帧（window 坐标，面板呈现
        /// 处 GeometryReader 回写，非 @Published
        /// 量测通道，与 viewW/viewH 同纪律）：自
        /// 检驱动 menuPanel 面的 frame/renderedH
        /// 来源（U1）。
        var menuPanelFrame: CGRect? = nil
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
            if editor.slashBlockId != nil {
                slashLayer
            }
            if editor.cardMenuBlockId != nil {
                cardMenuLayer
                    .transition(.opacity)
            }
            if editor.blockMenuBlockId != nil {
                blockMenuLayer
                    .transition(.opacity)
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
                            > max(200, ui.viewH - 67)
                            ? "true" : "false"
                    },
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
                        editor.slashBlockId = nil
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
                    // panelH = 实测回写（内容/实高
                    // 同值口径见探针注）、panelMaxH
                    // = cap 同点回写。
                    "panelH": { "\(ui.slashPanelH)" },
                    "panelMaxH": {
                        "\(ui.slashPanelMaxH)"
                    },
                ])
        })
        .onChange(of: ui.showMenu) { open in
            // 菜单惰性构建的抢先兜底：预建时点（转场
            // 落定）未到就打开，立即建整树。
            if open && !ui.menuBuilt { ui.menuBuilt = true }
        }
        .onChange(of: editor.settleTick) { _ in
            // 菜单预建的落定触发面（A-7）：转场落定
            // 拍建整树，此后稳态打开带进出场动画；
            // 落定前打开由上方 showMenu 兜底即时建。
            if !ui.menuBuilt { ui.menuBuilt = true }
        }
        .onChange(of: ui.bgClosing) { closing in
            // 出场编排：220ms 后（gen 仍有效且仍在出场
            // 态）才应用待生效颜色并卸载底表。
            guard closing else { return }
            let gen = ui.bgGen
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 0.22) {
                guard ui.bgGen == gen, ui.bgClosing else {
                    return
                }
                if ui.bgPendingApply {
                    editor.applyBgSheetColor(ui.bgPendingColor)
                }
                ui.showBgSheet = false
                ui.bgClosing = false
            }
        }
        .background(GeometryReader { geo in
            Color.clear
                .onAppear {
                    syncWide(geo.size)
                    ui.safeBottom =
                        geo.safeAreaInsets.bottom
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
            DiagLog.shared.log(.info,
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
            DiagLog.shared.log(.info,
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
                let fid = "att-" + UUID().uuidString
                    .prefix(12).lowercased()
                guard editor.library.putAttachment(
                    fid, data, name: pname) else {
                    DiagLog.shared.log(.error,
                        "背景图未生效（附件写入失败）fid=\(fid)")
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
                    let fid = "att-" + UUID().uuidString
                        .prefix(12).lowercased()
                    guard editor.library.putAttachment(
                        fid, data, name: pname) else {
                        DiagLog.shared.log(.error,
                            "选图未成块（附件写入失败）fid=\(fid)")
                        return
                    }
                    editor.addImageBlock(fileId: fid)
                },
                allowVideo: true,
                onPickVideo: { data, pname in
                    // 选片路视频分流（F-15）：成 video
                    // 块而非图片/附件块。
                    let fid = "att-" + UUID().uuidString
                        .prefix(12).lowercased()
                    guard editor.library.putAttachment(
                        fid, data, name: pname) else {
                        DiagLog.shared.log(.error,
                            "选视频未成块（附件写入失败）fid=\(fid)")
                        return
                    }
                    editor.addVideoBlock(fileId: fid)
                })
            .ignoresSafeArea()
        }
        .sheet(isPresented: Binding(
            get: { editor.showReplacePicker },
            set: { editor.showReplacePicker = $0 })) {
            PhotoPicker { data, pname in
                let fid = "att-" + UUID().uuidString
                    .prefix(12).lowercased()
                guard editor.library.putAttachment(
                    fid, data, name: pname) else {
                    DiagLog.shared.log(.error,
                        "换图未生效（附件写入失败）fid=\(fid)")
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
            if v { editor.slashBlockId = nil }
        }
        .onChange(of: ui.showFilePicker) { v in
            if v { editor.slashBlockId = nil }
        }
        .onChange(of: editor.showReplacePicker) { v in
            if v { editor.slashBlockId = nil }
        }
        .modifier(CardEditSheets(editor: editor, ui: ui))
        .sheet(isPresented: Binding(
            get: { ui.shareURL != nil },
            set: { if !$0 { ui.shareURL = nil } })) {
            if let url = ui.shareURL {
                ShareSheet(url: url)
            }
        }
        .confirmationDialog(Lang.t("menu.attach"),
            isPresented: Binding(
                get: { ui.showAttachChoice },
                set: { ui.showAttachChoice = $0 }),
            titleVisibility: .visible) {
            Button(Lang.t("attach.pick_media")) { ui.showPhotoPicker = true }
            Button(Lang.t("attach.pick_file")) { ui.showFilePicker = true }
            Button(Lang.t("action.cancel"), role: .cancel) {}
        }
        .fileImporter(isPresented: Binding(
            get: { ui.showFilePicker },
            set: { ui.showFilePicker = $0 }),
            allowedContentTypes: [.item]) { result in
            if case .success(let url) = result {
                let scoped = url.startAccessingSecurityScopedResource()
                defer {
                    if scoped {
                        url.stopAccessingSecurityScopedResource()
                    }
                }
                if let data = try? Data(contentsOf: url) {
                    let fid = "att-" + UUID().uuidString
                        .prefix(12).lowercased()
                    guard editor.library.putAttachment(
                        fid, data,
                        name: url.lastPathComponent) else {
                        DiagLog.shared.log(.error,
                            "附件未成块（写入失败）fid=\(fid)")
                        return
                    }
                    // 视频分流（F-15）：系统内容类型
                    // （资源值优先、扩展名兜底）合
                    // .movie 者成 video 块，不再降为
                    // 附件文件行；余皆维持附件块。
                    let ftype = (try? url.resourceValues(
                        forKeys: [.contentTypeKey]))?
                        .contentType
                        ?? UTType(filenameExtension:
                            url.pathExtension)
                    if ftype?.conforms(to: .movie) == true {
                        editor.addVideoBlock(fileId: fid)
                    } else {
                        editor.addAttachmentBlock(
                            fileId: fid,
                            name: url.lastPathComponent,
                            size: data.count)
                    }
                }
            }
        }
    }

    // 斜杠面板（Web 口径）：空查询 = 最近使用 + 基础块 +
    // 媒体块分组；有查询 = 拼音/关键词/中文过滤平铺；
    // 无匹配出提示行。点选即执行（Editor 作用域）。
    /// 卡片浮层菜单呈现层（Web CardMenuLayer 口径）：
    /// 错误徽章层（Web .eb-badge/.eb-panel 口径）：
    /// 贴卡下 8px、放不下上翻、宽 216、高按项数（有
    /// 编辑 114 / 无 64）；点遮罩关闭（并退出可能残
    /// 留的卡编辑态，Web 口径）。独立成段避免 EditorView
    /// body 类型检查超时。

    /// 背景色底表（Web BgSheet 口径）：8 色点 + 移除行。
    /// 图片区为原生先行面（feat_bg_image_option 方案
    /// A：Web 呈现后置、数据面已共享），形态沿本表行
    /// 口径扩展，不改 Web 既有色面度量。
    private var bgSheet: some View {
        // Web .bg-sheet 全度量：padding 20（底 = 20 +
        // 安全区）、head 居中（标题 20/700 tracking
        // -0.3、副 13 主色 70%、间距 4、head 下 16）、
        // 网格 gap 12、色点 44（选中 = 2px accent 边
        // + 20 号对勾）、移除区顶发丝线 + 居中两行
        // （图标 20 与 15/650 同行、注 11 次级色居其
        // 下）。容器形态（悬浮卡 + 进出场动画）在呈现
        // 段，见 body 的 bgSheet 呈现处。
        // 限高内滚（布局韧性批）：帧高 = min(实测内容
        // 高， 视口高 − 28），与 ••• 菜单 menuPanelH
        // 同机制（实测回写 + 首帧构成估高）；常态内
        // 容恒小于上限、形态逐值不变，矮高（横屏）×
        // 大字号组合下内容超限改内滚，不再顶出屏外
        // 裁掉表头。
        ScrollView(.vertical, showsIndicators: false) {
        VStack(alignment: .leading, spacing: 0) {
            VStack(spacing: 4) {
                Text(Lang.t("bg.title"))
                    .font(FontFactory.font(size: f20, weight: .bold))
                    .tracking(-0.3)
                    .foregroundStyle(T.textMain)
                Text(Lang.t("bg.sub"))
                    .font(FontFactory.font(size: f13, weight: .regular))
                    .foregroundStyle(
                        T.textMain.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom, 16)
            // 矮高（横屏 viewH < 500）改 8 列 1 行，
            // 省一行高约 56（审计 L-6）；横屏底表宽
            // 600、列宽 (560 − 7×12)/8 ≈ 59 ≥ 色点
            // 44，成立。
            LazyVGrid(columns: Array(
                repeating: GridItem(.flexible()),
                count: ui.viewH < 500 ? 8 : 4),
                      spacing: 12) {
                ForEach(Self.bgColors, id: \.self) { hex in
                    Button {
                        ui.beginBgClose(
                            apply: true, color: hex)
                    } label: {
                        // 选中态 = 生效态（feat_bg_image_
                        // option）：图在位时图优先、色点
                        // 不显对勾（存储色仍作回落面）。
                        let selected = editor.bgColor == hex
                            && editor.bgImageFileId == nil
                        ZStack {
                            Circle()
                                .fill(T.colorOf(hex))
                                .frame(width: 44, height: 44)
                                .overlay(Circle().strokeBorder(
                                    selected
                                        ? T.accent
                                        : T.dotBorder,
                                    lineWidth:
                                        selected
                                            ? 2 : 0.5))
                            if selected {
                                Image(systemName: Icons.checkmark)
                                    .font(FontFactory.font(size: f20, weight: .bold))
                                    .foregroundStyle(T.accent)
                            }
                        }
                    }
                    .buttonStyle(CardPressStyle())
                }
            }
            .padding(.bottom, 16)
            // 图片区（feat_bg_image_option 方案 A）：
            // 与色点同级的图像可选项。选图直达
            // PHPicker——长按加图门禁豁免（用户
            // 2026-11-30 裁定：底表是两级显式导航
            // 到达的页面级设置、与选色同级、无误触
            // 面；卡面加图门禁不变）。有图时预览条
            // + 换/移除两钮：换图重选覆盖引用，移
            // 除回落存储色/默认。
            Rectangle()
                .fill(T.borderSoft)
                .frame(height: 0.5)
                .padding(.top, 4)
            if let bgFid = editor.bgImageFileId {
                MemoBgImageLayer(
                    fileId: bgFid, library: editor.library)
                    .id(bgFid)
                    .frame(height: 64)
                    .clipShape(RoundedRectangle(
                        cornerRadius: 12))
                    .padding(.top, 10)
                HStack(spacing: 12) {
                    Button {
                        ui.showBgImagePicker = true
                    } label: {
                        Text(Lang.t("bg.image_change"))
                            .font(FontFactory.font(size: f15, weight: .bold))
                            .tracking(-0.1)
                            .foregroundStyle(T.accent)
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(RowPressStyle(radius: 16))
                    Button(role: .destructive) {
                        editor.setBgImage(nil)
                    } label: {
                        Text(Lang.t("bg.image_remove"))
                            .font(FontFactory.font(size: f15, weight: .bold))
                            .tracking(-0.1)
                            .foregroundStyle(T.dangerBright)
                            .frame(maxWidth: .infinity)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(RowPressStyle(radius: 16))
                }
                .padding(.top, 10)
            } else {
                Button {
                    ui.showBgImagePicker = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: Icons.photo)
                            .font(FontFactory.font(size: f20, weight: .regular))
                        Text(Lang.t("bg.image_add"))
                            .font(FontFactory.font(size: f15, weight: .bold))
                            .tracking(-0.1)
                    }
                    .foregroundStyle(T.accent)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 44)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(RowPressStyle(radius: 16))
                .padding(.top, 10)
            }
            if editor.bgColor != nil
                || editor.bgImageFileId != nil {
                // 移除区（Web .bg-remove-wrap 口径，
                // J2-F15）：边线前 margin-top 4、线后
                // padding-top 10（在 Button 上）。
                Rectangle()
                    .fill(T.borderSoft)
                    .frame(height: 0.5)
                    .padding(.top, 4)
                Button(role: .destructive) {
                    ui.beginBgClose(
                        apply: true, color: nil)
                } label: {
                    VStack(spacing: 2) {
                        HStack(spacing: 6) {
                            Image(systemName: Icons.trash)
                                .font(FontFactory.font(size: f20, weight: .regular))
                            Text(Lang.t("bg.remove"))
                                .font(FontFactory.font(size: f15, weight: .bold))
                                .tracking(-0.1)
                        }
                        Text(Lang.t("bg.note"))
                            .font(FontFactory.font(size: f11, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                    }
                    .foregroundStyle(T.dangerBright)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 44)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(RowPressStyle(radius: 16))
                .padding(.top, 10)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 20 + ui.safeBottom)
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(
            for: CGFloat.self
        ) { proxy in
            proxy.size.height
        } action: { newH in
            if abs(newH - ui.bgSheetH) > 0.5 {
                ui.bgSheetH = newH
            }
        }
        }
        .frame(height: min(
            ui.bgSheetH > 0
                ? ui.bgSheetH
                : (ui.viewH < 500 ? 240 : 300),
            max(0, ui.viewH - 28)))
        .overlayCard(radius: Radius.panel)
    }

    static let bgColors = ["#eaeef2", "#e8e0d4", "#d4e8d0",
                           "#d0e0e8", "#e8d0d4", "#fff3e0",
                           "#e8e0f0", "#f0e8d0"]

    // ••• 面板（Web .editor-menu-panel 度量：宽 246、radius
    // 22、浮层 overlay 档、行高 50、图标 accent）。条目 =
    // Web 六项口径、无分隔线（双栏开关仅宽屏显示，
    // iPhone 竖屏同 Web 的 display:none 不呈现；删除
    // 备忘项与分隔线已按用户 2026-11-26 裁定移除）。
    private var menuPanel: some View {
        ZStack(alignment: .topTrailing) {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    ui.showMenu = false
                    ui.showExport = false
                }
            if ui.showExport {
                exportPanel
                    .transition(.opacity)
            } else {
                // 面板限高（Web editor.css:1230：max-
                // height = 100dvh − safe − 64、超出滚
                // 动）：此前无上限，矮屏/横屏可溢出
                // （线 2 #25）。占位账：顶距 59 现行不
                // 变，可用高 = viewH − 59 − 8（底边距
                // 近似 Web −64 含 safe 的合成，横屏
                // 误差 ≤8，登记）；下限兜底 200。
                ScrollView(.vertical,
                           showsIndicators: false) {
                VStack(spacing: 0) {
                    if ui.wide {
                        twoPaneRow
                    }
                    menuItem(icon: Icons.arrowUturnBackward,
                             title: Lang.t("menu.undo"),
                             sub: Lang.t("menu.undo_sub"),
                             dimmed: !editor.canUndo) {
                        editor.undo()
                        ui.showMenu = false
                    }
                    menuItem(icon: Icons.arrowUturnForward,
                             title: Lang.t("menu.redo"),
                             sub: Lang.t("menu.redo_sub"),
                             dimmed: !editor.canRedo) {
                        editor.redo()
                        ui.showMenu = false
                    }
                    // 附件行上距 4（Web layers.rs 内联
                    // margin-top:4px，J2-F06）。
                    menuItem(icon: Icons.paperclip,
                             title: Lang.t("menu.attach"),
                             sub: Lang.t("menu.attach_sub"),
                             chevron: true) {
                        ui.showMenu = false
                        ui.showAttachChoice = true
                    }
                    .padding(.top, 4)
                    menuItem(icon: Icons.squareAndArrowUp,
                             title: Lang.t("menu.export"),
                             sub: Lang.t("menu.export_sub"),
                             chevron: true) {
                        ui.showExport = true
                    }
                    // 背景行上距 4 + 图标紫（Web
                    // layers.rs 内联 margin-top:4px、
                    // palette stroke --color-purple，
                    // J2-F07/F08）。
                    menuItem(icon: Icons.paintpalette,
                             title: Lang.t("menu.bg"),
                             sub: Lang.t("menu.bg_sub"),
                             chevron: true,
                             iconColor: T.purple) {
                        ui.showMenu = false
                        // 进场从出场态起播（Web sheet-wrap
                        // 首帧 is-closing 的等价处理）。
                        ui.bgClosing = true
                        ui.showBgSheet = true
                    }
                    .padding(.top, 4)
                }
                .padding(7)
                .frame(width: 246)
                .onGeometryChange(
                    for: CGFloat.self
                ) { proxy in
                    proxy.size.height
                } action: { newH in
                    if abs(newH - ui.menuPanelH) > 0.5 {
                        ui.menuPanelH = newH
                    }
                }
                }
                .frame(width: 246)
                // 面板高随内容（实测回写，与 slashPanelH
                // 同机制）：内容高与上限取小——旧
                // maxHeight 只是上限，ScrollView 在
                // ZStack 里被同级 Color.clear 撑满到上
                // 限，5 项内容悬空在近全屏面板上半
                // （截图四实证，fix_lift_spacing.md）。
                // 首帧估高 = 内距 14 + 项数 × 50 + 项
                // 间距 8（宽屏多一项双栏行）。
                .frame(height: min(
                    ui.menuPanelH > 0
                        ? ui.menuPanelH
                        : (ui.wide ? 322 : 272),
                    max(200, ui.viewH - 67)))
                .overlayCard()
                // 面板帧量测（U1 驱动 menuPanel
                // 面的 frame/renderedH 通道）：非
                // @Published 回写，不触发重演算。
                .background {
                    GeometryReader { geo in
                        Color.clear
                            .onAppear {
                                ui.menuPanelFrame =
                                    geo.frame(
                                        in: .global)
                            }
                            .onChange(
                                of: geo.frame(
                                    in: .global)
                            ) { f in
                                ui.menuPanelFrame = f
                            }
                    }
                }
                .padding(.top, 59)
                .padding(.trailing, 16)
                .transition(.opacity)
            }
        }
        // 菜单 ↔ 导出面板切换（M14）：同浮层淡入切换。
        .animation(.easeInOut(duration: 0.18),
                   value: ui.showExport)
    }

    /// 导出面板（Web 口径）：返回钮 + 三格式行 + 尾注。
    private var exportPanel: some View {
        // 限高内滚（impl_dt_layout_resilience）：帧
        // 高 = min(实测内容高, 视口 − 67)，与 bgSheet
        // 同机制——矮高 × 大字号下自然高约 720 超出
        // 可视区且无从滚动；默认档恒低于上限、呈现
        // 逐值不变。定位内距（top 59 / trailing 16）
        // 仍在帧外、与呈现锚位无关。
        ScrollView(.vertical, showsIndicators: false) {
        VStack(spacing: 0) {
            // 头（Web .export-head 口径）：min-height 46、
            // 返回钮 46×46 圆形玻璃钮、标题 15/650 居中
            // （右侧等宽占位补偿）、下边线 0.5。
            HStack(spacing: 0) {
                Button {
                    ui.showExport = false
                } label: {
                    Image(systemName: Icons.chevronLeft)
                        .font(FontFactory.font(size: f22,
                                      weight: .bold))
                        .foregroundStyle(T.textMain)
                        .frame(width: 46, height: 46)
                        .glassControl(radius: Radius.pill)
                }
                Text(Lang.t("export.title"))
                    .font(FontFactory.font(size: f15, weight: .bold))
                    .foregroundStyle(T.textMain)
                    .frame(maxWidth: .infinity)
                Color.clear.frame(width: 46, height: 46)
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 5)
            .frame(minHeight: 46)
            .overlay(alignment: .bottom) {
                Rectangle().fill(T.glassBorder)
                    .frame(height: 0.5)
            }
            // 选项列（Web .export-choices 口径，J2-F10）：
            // 行间 gap 3、列首顶距 6。
            VStack(spacing: 3) {
                exportChoice(badge: "MD", label: "Markdown",
                             detail: Lang.t("export.md_detail")) {
                    shareExported(editor.exportFile(
                        format: "md"))
                }
                exportChoice(badge: "<>", label: "HTML",
                             detail: Lang.t("export.html_detail")) {
                    shareExported(editor.exportFile(
                        format: "html"))
                }
                exportChoice(badge: "PDF", label: "PDF",
                             detail: Lang.t("export.pdf_detail")) {
                    ui.showMenu = false
                    ui.showExport = false
                    editor.exportPDF { url in
                        if let url { ui.shareURL = url }
                    }
                }
            }
            .padding(.top, 6)
            // 尾注（Web .export-note 口径，J2-F14）：
            // 10px/行高 1.45、外层 margin 5/4/2、内层
            // padding 9/5/2、顶线挂内层顶缘；文案为
            // iOS 口径改写（Web 原文是浏览器打印口径、
            // 不适用，已登记改判）。
            Text(Lang.t("export.pdf_file_note"))
                .font(FontFactory.font(size: f10, weight: .regular))
                .lineSpacing(f10 * 0.45)
                .foregroundStyle(T.textSecondary)
                .frame(maxWidth: .infinity,
                       alignment: .leading)
                .padding(.horizontal, 5)
                .padding(.top, 9)
                .padding(.bottom, 2)
                .overlay(alignment: .top) {
                    Rectangle().fill(T.glassBorder)
                        .frame(height: 0.5)
                }
                .padding(.horizontal, 4)
                .padding(.top, 5)
                .padding(.bottom, 2)
        }
        .padding(7)
        .onGeometryChange(
            for: CGFloat.self
        ) { proxy in
            proxy.size.height
        } action: { newH in
            if abs(newH - ui.exportPanelH) > 0.5 {
                ui.exportPanelH = newH
            }
        }
        }
        .frame(width: 246, height: min(
            ui.exportPanelH > 0 ? ui.exportPanelH : 300,
            max(160, ui.viewH - 67)))
        .overlayCard()
        .padding(.top, 59)
        .padding(.trailing, 16)
    }

    private func shareExported(_ url: URL?) {
        ui.showMenu = false
        ui.showExport = false
        if let url { ui.shareURL = url }
    }

    private func exportChoice(badge: String, label: String,
                              detail: String,
                              action: @escaping () -> Void)
        -> some View {
        Button(action: action) {
            // 行度量（Web panels.css 最终级联口径）：
            // min-height 54、padding 6/9、radius 14；徽
            // 章 34×34 透明无底、字体族 inherit（非
            // mono，panels.css:239-240 覆盖）、11（PDF
            // 小徽章 9）、tracking -0.2；label 14/650、
            // detail 11 且上距 2；chevron 19 强占位色
            // + 左距 4（J2-F11/F12/F13）。
            HStack(spacing: 11) {
                Text(badge)
                    .font(FontFactory.font(size: badge == "PDF"
                        ? f9 : f11, weight: .bold))
                    .tracking(-0.2)
                    .foregroundStyle(T.accent)
                    // 徽章盒随徽章字同源缩放
                    // （impl_dt_layout_resilience）：定
                    // 尺寸 34 在大字号下「PDF」字宽溢出
                    // 盒外压标签——盒改 f34（caption2
                    // 同源、默认档恒 34）。
                    .frame(width: f34, height: f34)
                VStack(alignment: .leading, spacing: 2) {
                    Text(label)
                        .font(FontFactory.font(size: f14,
                                      weight: .bold))
                        .foregroundStyle(T.textMain)
                    Text(detail)
                        .font(FontFactory.font(size: f11, weight: .regular))
                        .foregroundStyle(T.textSecondary)
                }
                Spacer()
                Text("›")
                    .font(FontFactory.font(size: f19, weight: .regular))
                    .foregroundStyle(T.placeholderStrong)
                    .padding(.leading, 4)
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .frame(minHeight: 54)
            .contentShape(Rectangle())
        }
        .buttonStyle(RowPressStyle(radius: 14))
    }

    func menuItem(icon: String, title: String,
                          sub: String? = nil,
                          chevron: Bool = false,
                          dimmed: Bool = false,
                          danger: Bool = false,
                          iconColor: Color? = nil,
                          action: @escaping () -> Void)
        -> some View {
        Button(action: action) {
            HStack(spacing: 11) {
                // 度量（Web .menu-item 口径，J2-F03/F04/
                // F05）：高亮圆角 17、图标槽 24 内字形
                // 20、标题 tracking -0.1、副距 2。
                Image(systemName: icon)
                    // 字形封顶（impl_dt_layout_resilience）：
                    // title3 字形在大字号档达 ≈63pt、溢出
                    // 24 槽压住标题文字——封顶至槽宽 24，
                    // 槽与行几何不动、默认档逐值不变。
                    .font(FontFactory.font(size: min(f20, 24), weight: .regular))
                    .foregroundStyle(danger ? T.danger
                                     : (iconColor ?? T.accent))
                    .frame(width: 24, height: 24)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(FontFactory.font(size: f15, weight: .bold))
                        .tracking(-0.1)
                        .foregroundStyle(danger ? T.danger
                                         : T.textMain)
                    if let sub {
                        Text(sub)
                            .font(FontFactory.font(size: f11, weight: .regular))
                            .foregroundStyle(T.textSecondary)
                    }
                }
                Spacer()
                if chevron {
                    Text("›")
                        .font(FontFactory.font(size: f18, weight: .regular))
                        .foregroundStyle(
                            T.textSecondary.opacity(0.45))
                }
            }
            .padding(.horizontal, 10)
            .frame(minHeight: 50)
            .contentShape(Rectangle())
            .opacity(dimmed ? 0.3 : 1)
        }
        .buttonStyle(RowPressStyle(radius: 17))
        // 置灰项仍可点（Web .dis 口径：点按关菜单、
        // 动作自身 no-op）——原先 .disabled 连关菜单
        // 都吞掉（线 2 #17）。
    }

    /// 正文区（单列/双栏分流；从 body 拆出以免
    /// 编译器类型检查超时）。
    @ViewBuilder
    private var contentArea: some View {
        Group {
        if ui.wide {
            wideColumns
        } else {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                scrollProbe
                ForEach(editor.blocks) { block in
                    BlockRow(editor: editor, block: block)
                }
                focusHotZone(slice: editor.blocks)
                backlinksSection
            }
            // 自检驱动注册（U4a）：滚动面锚点挂单
            // 列内容——宿主视图沿 superview 链即达
            // 编辑器 UIScrollView，驱动据此程序化
            // 滚动（EDT-06 紧凑坞变体）；scrollY
            // 读滚动状态对象（探针派生单源）。
            .background(UITestScrollAnchor {
                UITestSurfaceEntry(
                    id: "editor.scroll",
                    kind: "scroll", instance: "-",
                    state: [
                        "scrollY": {
                            "\(editor.scrollState.scrollY)"
                        },
                    ])
            })
            // 整页落焦占位账（单列）：上 padding 155 +
            // 下 40，内容高至少视口 − 195，热区弹性吸
            // 收余高至页底。0.9.48 起下距再加 ui.kbPad
            // （键盘落定遮挡量，内容对键盘安全区免疫
            // 后的等价补偿；无键盘时恒 0、账面不变）。
            .frame(minHeight: max(0, ui.viewH - 195),
                   alignment: .top)
            .padding(.horizontal, 16)
            .padding(.top, 155)
            .padding(.bottom, 40 + ui.kbPad)
        }
        .coordinateSpace(name: "editorScroll")
        .scrollDismissesKeyboard(.interactively)
        }
        }
        // 背景不在本树（fix_bg_bottom_edge 承载重
        // 构立、fix_bg_bottom_band_5 收官）：合成
        // 面（图 > 色 > 默认三级派生）是承载宿主
        // EditorHostingController 的 UIKit 背景
        // 层（MemoBackgroundLayerView、帧 = 承载
        // bounds、值由宿主命令式同步），本树透明
        // 叠其上。旧形态经 .background 挂本 Group
        // 与 Form B 托管根专层两代，合成面均活在
        // 托管 SwiftUI 根内、底部带区两度装机复
        // 现（量测逐值同为照片止于 825.7pt），整
        // 层下沉 UIKit 后退役，见 docs/reports/
        // fix_bg_bottom_band_5.md。
    }

    // ── 编辑页共享段（单列/双栏共用） ──────────────
    /// 滚动偏移回报：基线 = 当前形态下首个有效探针
    /// 值（捕获制）。守卫一：形态（单列/flow/
    /// independent）切换即作废重捕，防跨形态污染；
    /// 守卫二：单列/flow 下探针真实静止值远大于 0，
    /// 首帧的偏好默认值 0 不作数、防竞态锁错基线。
    /// 写入独立 scrollState，发布只失效页眉子树。
    private func updateScrollY(_ y: CGFloat) {
        let s = editor.scrollState
        let mode = ui.wide
            ? (editor.twoPaneIndependent ? 2 : 1) : 0
        if s.baseMode != mode {
            s.baseMode = mode
            s.baseY = nil
        }
        if s.baseY == nil {
            if mode != 2 && y == 0 { return }
            s.baseY = y
            DiagLog.shared.log(.info,
                "SCROLL base mode=\(mode) y=\(Int(y))")
        }
        let v = max(0, (s.baseY ?? y) - y)
        // SCROLL 轨迹（诊断）：探针原始值变化 ≥24pt
        // 且距上行 ≥0.3s 才记一行——一次滚动尝试的完
        // 整轨迹（起点/行程/是否回弹）据此定案。
        if s.traceY.isNaN
            || (abs(y - s.traceY) >= 24
                && Date().timeIntervalSince(s.traceAt) >= 0.3) {
            s.traceY = y
            s.traceAt = Date()
            DiagLog.shared.log(.info,
                "SCROLL y=\(Int(y)) base=\(Int(s.baseY ?? -1)) "
                + "v=\(Int(v))")
        }
        if v > s.maxScrollY { s.maxScrollY = v }
        if abs(v - s.scrollY) > 0.5 {
            s.scrollY = v
            // 状态栏带下内容随滚动变（单列/flow
            // 探针覆盖形态）：同点送引擎重估，答
            // 案跟带下实景（fix_statusbar_band_
            // content）。
            StatusBarEngine.shared.inputChanged()
        }
    }

    /// 滚动偏移探针（页眉紧凑态口径）：1pt 哨兵 +
    /// onGeometryChange 直读坐标。旧路（0 高视图挂
    /// 背景 GeometryReader 发 preference）在真机恒
    /// 报 0——0.9.9/0.9.13 两版日志合证：base 永不
    /// 捕获、轨迹全灭、maxY 恒定——观测链整体换代。
    private var scrollProbe: some View {
        Color.clear
            .frame(height: 1)
            .onGeometryChange(for: CGFloat.self) { geo in
                geo.frame(in: .named("editorScroll")).minY
            } action: { y in
                updateScrollY(y)
            }
    }

    /// 带区触发探针（双栏 independent 右栏专用）：
    /// 右栏无 scrollProbe 喂点（其滚动不入共享
    /// scrollY 基线账），带下内容随其滚动变、答
    /// 案须跟——本探针只送状态栏引擎重估（栏内
    /// 容全局帧纵移即滚动），不写 scrollState
    /// （fix_statusbar_band_content）。左栏与单
    /// 列/flow 已由 scrollProbe 的 updateScrollY
    /// 同点送达，不在此重复挂。
    private var bandTriggerProbe: some View {
        Color.clear
            .frame(height: 1)
            .onGeometryChange(for: CGFloat.self) { geo in
                geo.frame(in: .global).minY
            } action: { _ in
                StatusBarEngine.shared.inputChanged()
            }
    }

    /// 正文下方空白点按落焦（Web canvasFocusRoute +
    /// 用户 2026-11-23 定规：页眉/标题胶囊区以下整
    /// 页落焦、落点 = 点位所在栏的末可编辑文本块末
    /// 尾）。整页化口径：各形态内容 VStack 挂 frame
    /// (minHeight: 视口高 − 上下 padding 账) 撑满视
    /// 口，热区 minHeight 220 + 弹性吸收余高至页
    /// 底；点按即时落焦（原生手势无 Web 的位移门/
    /// 触摸回声问题，手势内同步兑现、等价更优）。
    /// slice = 本栏块切片；栏内无文本块回退全文末
    /// 文本块。
    private func focusHotZone(slice: [BlockState])
        -> some View {
        Color.clear
            .frame(minHeight: 220, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                let target = slice.last(where: { $0.isText })
                    ?? editor.blocks.last(where: {
                        $0.isText
                    })
                if let target {
                    editor.focusBlockId = target.id
                    editor.focusCaretEnd = true
                    DiagLog.shared.log(
                        .info,
                        "EDIT canvas focus -> \(target.id)")
                }
            }
    }

    /// 反向链接区（Web .wiki-backlinks 口径）：宽
    /// min(100%, 720)、上距 24、顶分隔线 1px + 内
    /// 距 14、标题 12/650 次级、列表 gap 2；行扁平
    /// ——min-height 44、padding 6/8、radius 10 命
    /// 中形、透明底、「↗」次级前缀、标题 link 色。
    @ViewBuilder
    private var backlinksSection: some View {
        if !ui.backlinks.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Rectangle()
                    .fill(T.borderSoft)
                    .frame(height: 1)
                Text(Lang.t("editor.backlinks"))
                    .font(FontFactory.font(size: f12, weight: .bold))
                    .foregroundStyle(T.textSecondary)
                    .padding(.top, 14)
                    .padding(.bottom, 6)
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(ui.backlinks) { memo in
                        Button {
                            DiagLog.shared.log(.info,
                                "WIKI backlink -> '\(memo.title)'")
                            onOpenMemo?(memo)
                        } label: {
                            HStack(spacing: 8) {
                                Text("↗")
                                    .font(FontFactory.font(size: f14, weight: .regular))
                                    .foregroundStyle(
                                        T.textSecondary)
                                Text(memo.title.isEmpty
                                     ? Lang.t("editor.untitled") : memo.title)
                                    .font(FontFactory.font(size: f14, weight: .regular))
                                    .foregroundStyle(T.linkBlue)
                                    .lineLimit(1)
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 6)
                            .frame(minHeight: 44)
                            .contentShape(RoundedRectangle(
                                cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.top, 24)
            .frame(maxWidth: 720, alignment: .leading)
        }
    }

    /// 一栏块列（双栏渲染单元）：栏尾恒挂本栏落焦热
    /// 区（解析本栏末文本块）；反向链接只挂文档末栏
    /// （showBacklinks）。minH > 0 时栏内容撑满栏高
    /// （independent 栏内独立滚动的整页落焦账）。
    @ViewBuilder
    private func blockColumn(_ range: Range<Int>,
                             minH: CGFloat = 0,
                             showBacklinks: Bool = false)
        -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(editor.blocks[range])) { block in
                // 宽屏行宽（Web 口径）：文本类块（段落/
                // 标题/引用/待办，含 MD 预览的段落底块）
                // 72ch ≈ 640 居中，媒体/卡满栏。
                let textual = block.isText
                    || block.type == "quote"
                BlockRow(editor: editor, block: block)
                    .frame(maxWidth: (ui.wide && textual)
                           ? 640 : .infinity)
                    .frame(maxWidth: .infinity,
                           alignment: .center)
            }
            focusHotZone(slice: Array(editor.blocks[range]))
            if showBacklinks {
                backlinksSection
            }
        }
        .frame(minHeight: minH, alignment: .top)
        .environment(\.wikiTap) { target in
            // MD 预览内 wiki 点按跳篇（与反向链接同通道）。
            // 跳转留痕（G12）：命中记行、未命中走 once
            // 防反复点按刷屏。
            if let m = editor.library.memo(
                forWikiTarget: target) {
                DiagLog.shared.log(.info,
                    "WIKI nav '\(target)' "
                    + "from \(editor.item.id) -> \(m.id)")
                onOpenMemo?(m)
            } else {
                DiagLog.shared.logOnce(
                    "wiki-miss:\(target)", .info,
                    "WIKI nav '\(target)' miss")
            }
        }
    }

    /// 宽屏判定同步（Web 媒体查询口径）：进入宽屏且为
    /// 独立模式时触发一次性落锚。
    private func syncWide(_ size: CGSize) {
        ui.viewW = size.width
        ui.viewH = size.height
        let w = (size.width >= 768 && size.height >= 600)
            || size.width >= 1100
        editor.columnsActive = w
        Marks.spreadWidth = w ? size.width : 0
        if w != ui.wide {
            ui.wide = w
            if w { editor.captureAnchorIfNeeded() }
        }
    }

    /// 双栏呈现（Web 口径）：恒两物理栏；flow 整页滚动
    /// + 规范分界，independent 锚分界 + 栏内独立滚动
    /// （栏高 = 视口余高，不照抄 Web 的 187px 页头数）。
    @ViewBuilder
    private var wideColumns: some View {
        let b = min(editor.columnBoundaryIndex,
                    editor.blocks.count)
        let n = editor.blocks.count
        // 栏距（Web editor.css 口径）：clamp(28, 3.2vw,
        // 52)，两模式同值。分隔线色走 --border-color
        // 档。线位分模式：flow 居中（两侧各 (gap-1)/2）；
        // independent 按 Web 栏内距（editor.css:
        // 1006-1011）——左栏 padding-right 16 + 左栏
        // 右缘 1px 线 + 栏间 gap + 右栏 padding-left
        // 16，内容净距 = gap + 32、线贴左栏右缘。
        let gap = min(52, max(28, ui.viewW * 0.032))
        let half = (gap - 1) / 2
        if editor.twoPaneIndependent {
            // 整页落焦占位账（independent）：外层上
            // padding 155 + 下 8 → 栏滚动视口高 =
            // viewH − 163；栏内容再扣自身底 padding
            // 24 → 栏 VStack minHeight = viewH − 187，
            // 两栏热区各自吸收本栏余高。
            let colMinH = max(0, ui.viewH - 187)
            HStack(alignment: .top, spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        scrollProbe
                        // 左栏外层多探针 1 + 间距 6，
                        // minH 相应扣 7 保账平。
                        blockColumn(0..<b,
                                    minH: max(0, colMinH - 7),
                                    showBacklinks: b >= n)
                    }
                    .padding(.trailing, 16)
                    .padding(.bottom, 24 + ui.kbPad)
                }
                .coordinateSpace(name: "editorScroll")
                .scrollDismissesKeyboard(.interactively)
                .frame(maxHeight: .infinity)
                Rectangle()
                    .fill(T.borderSoft)
                    .frame(width: 1)
                ScrollView {
                    blockColumn(b..<n, minH: colMinH,
                                showBacklinks: b < n)
                        .padding(.leading, gap + 15)
                        .padding(.bottom, 24 + ui.kbPad)
                        .background(bandTriggerProbe)
                }
                .scrollDismissesKeyboard(.interactively)
                .frame(maxHeight: .infinity)
            }
            .frame(maxHeight: .infinity)
            .padding(.horizontal, 16)
            .padding(.top, 155)
            .padding(.bottom, 8)
            .frame(maxWidth: 1440)
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    scrollProbe
                    HStack(alignment: .top, spacing: 0) {
                        blockColumn(0..<b)
                            .frame(maxWidth: .infinity,
                                   alignment: .leading)
                        Rectangle()
                            .fill(T.borderSoft)
                            .frame(width: 1)
                            .padding(.horizontal, half)
                        blockColumn(b..<n)
                            .frame(maxWidth: .infinity,
                                   alignment: .leading)
                    }
                    // 栏下共享热区按栏几何分两半（与上
                    // 方栏列同构：等宽 + 1px 分隔 + half
                    // 横距），左右各解本栏末文本块；栏内
                    // 热区另覆盖高栏旁侧的矮栏空白。
                    HStack(alignment: .top, spacing: 0) {
                        focusHotZone(
                            slice: Array(editor.blocks[0..<b]))
                            .frame(maxWidth: .infinity)
                        Rectangle()
                            .fill(T.borderSoft)
                            .frame(width: 1)
                            .padding(.horizontal, half)
                        focusHotZone(
                            slice: Array(editor.blocks[b..<n]))
                            .frame(maxWidth: .infinity)
                    }
                    backlinksSection
                }
                // 整页落焦占位账（flow）：上 padding
                // 155 + 下 24 → 内容高至少 viewH − 179。
                // 下距同单列加 ui.kbPad（0.9.48）。
                .frame(minHeight: max(0, ui.viewH - 179),
                       alignment: .top)
                .padding(.horizontal, 16)
                .padding(.top, 155)
                .padding(.bottom, 24 + ui.kbPad)
                .frame(maxWidth: 1440)
            }
            .coordinateSpace(name: "editorScroll")
            .scrollDismissesKeyboard(.interactively)
        }
    }

    /// 双栏开关行（Web 菜单首行口径）：仅宽屏呈现。
    private var twoPaneRow: some View {
        HStack(spacing: 11) {
            Image(systemName: Icons.rectangleSplit2x1)
                // 字形封顶（impl_dt_layout_resilience）：
                // 同 menuItem 口径，封顶至槽宽 24。
                .font(FontFactory.font(size: min(f17, 24), weight: .regular))
                .foregroundStyle(T.accent)
                .frame(width: 24, height: 24)
            VStack(alignment: .leading, spacing: 1) {
                Text(Lang.t("menu.twopane"))
                    .font(FontFactory.font(size: f14, weight: .bold))
                    .foregroundStyle(T.textMain)
                Text(Lang.t("menu.twopane_sub"))
                    .font(FontFactory.font(size: f11, weight: .regular))
                    .foregroundStyle(T.textSecondary)
            }
            Spacer()
            Toggle("", isOn: Binding(
                get: { editor.twoPaneIndependent },
                set: { _ in editor.toggleTwoPane() }))
                .labelsHidden()
                .tint(T.accent)
        }
        .padding(.horizontal, 10)
        // 双栏行自有度量（Web editor.css:896-935）：
        // min-height 56 / 标题 14，与普通菜单项的
        // 50/15 是两套——此前随 menuItem 取值偏小
        // （线 2 #22/#23）。
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }

}

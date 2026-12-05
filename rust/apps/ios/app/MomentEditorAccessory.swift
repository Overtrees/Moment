// ── 编辑工具栏·键盘附件条（fix_native_123_
// verdicts_20261205 件 1，用户 2026-12-05
// 21:35 + 21:47/21:50 三裁）──
// 改判沿革：工具栏原为 SwiftUI 浮条（Menus.
// mdBarLayer）——挂载靠 ui.kbVisible、停靠靠
// kbPad 派生几何（背景 safeAreaInsets + 80ms
// 去抖的手工账），外裹一条横贯长胶囊（regular-
// Material 圆角 16 容器）；完成 ✓ 在另一面
// （页眉 moreCapsule 竖向展开胶囊、2026-11-27
// 规格）。0.9.122 装机判读：浮条真机落到屏幕
// 顶部压住页眉、键盘上方无条——派生几何停靠
// 与双面双机制一并退役，用户改判：
//   · 停靠 = 系统 inputAccessoryView 正路（备
//     忘录式键盘上方素条）：键盘升起条贴键盘
//     顶、收起随键盘隐藏，停靠由系统承担、零
//     派生几何；
//   · 去外层长胶囊包裹：条面 = accessory 系统
//     面 + 一层直角 material 素面，控件直接落
//     条面；各控件自身的小胶囊（样式钮/套用项
//     的 glassControl pill）按终裁保留不动；
//   · 完成 ✓ 迁入条内尾端（裸勾、46 宽命中
//     域），页眉胶囊展开机制退役、••• 回归纯
//     圆钮（桥面 editor.doneCapsule 与 expand/
//     collapse 记行保留、语义改判见 Header）。
// 内容普查（迁位不丢功能）：有选区 = Slash-
// Cmds.all 套用项（applySlashFromSelection）；
// 仅光标 = 样式钮（openSlashBrowse，入口③）；
// 完成 = finishEditingSession 单点。呈现条件
// 变化：旧浮条在标题字段编辑时亦可见（kbVis-
// ible 驱动），附件条只随正文文本视图（游程/
// 单块两面）的键盘出现——标题字段会话的完成
// 出口 = 点正文移焦（标题随失焦提交的既有链）
// 与桥面 done 动作（不变），差异记报告待用户
// 一词（标题字段同挂附件需 done-only 变体、
// 本批未做）。

import SwiftUI
import UIKit

/// 附件条内容（SwiftUI）：与旧 mdBarLayer 内
/// 容逐项同体（项集/执行体/字号/各自小胶囊全
/// 保留），只换承载——无外层容器、无 kbPad 停
/// 靠；斜杠面板在位时内容让位（只余完成勾，
/// 与旧条「面板在位时整条让位」的差异 = 完成
/// 出口恒达、面板自上方盖入不冲突）。
struct MdAccessoryBar: View {
    @ObservedObject var editor: EditorModel
    // IL197 规矩：body 内消费 Lang.t 必持观察；
    // 注入点 = AccessoryHostView（宿主显式挂
    // LangStore.shared，与 App 根同一单例）。
    @EnvironmentObject private var langStore: LangStore
    // 字体代次观察（与旧浮条宿主 EditorView 同
    // 规：hub 档位变更时条身随之重演算）。
    @ObservedObject private var fontHub = FontHub.shared
    // 字号喂点与旧浮条宿主 EditorView 同式同值
    // （迁位前 f13/f15 借宿主声明、独立成文后
    // 自带——Dynamic Type 跟随不变）。
    @ScaledMetric(relativeTo: .footnote)
    private var f13: CGFloat = 13
    @ScaledMetric(relativeTo: .subheadline)
    private var f15: CGFloat = 15

    var body: some View {
        HStack(spacing: 0) {
            if editor.slashBlockId == nil {
                if editor.liveSelHasRange {
                    ScrollView(.horizontal,
                               showsIndicators: false) {
                        HStack(spacing: 6) {
                            // 项集 = 基础组（MD 语法 + 行内，
                            // audit_md_menu_census_20261205
                            // F6）：媒体卡片项（group 1）无
                            // 套用语义——带选区点之会整块换
                            // 节点吞掉选中文本，与套用条的
                            // 立约相悖；卡片创建仍由打 / 面
                            // 板与浏览面板全集承接。本过滤
                            // 原落在 MomentEditorMenus 选区
                            // 浮条，123 线整替附件条时该块
                            // 迁居本文件、合流时在此补齐。
                            ForEach(SlashCmds.all
                                        .filter {
                                            $0.group == 0
                                        },
                                    id: \.act) { cmd in
                                Button {
                                    editor
                                        .applySlashFromSelection(
                                            cmd.act)
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName:
                                                cmd.icon)
                                        Text(cmd.title)
                                    }
                                    .font(FontFactory.font(
                                        size: f13,
                                        weight: .regular))
                                    .foregroundStyle(
                                        T.textMain)
                                    .padding(.horizontal,
                                             10)
                                    .padding(.vertical,
                                             6)
                                    .glassControl(
                                        radius: Radius.pill)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                } else {
                    Button {
                        editor.openSlashBrowse()
                    } label: {
                        Image(systemName:
                                Icons.textformatSize)
                            .font(FontFactory.font(
                                size: f15,
                                weight: .regular))
                            .foregroundStyle(T.textMain)
                            .frame(width: 40, height: 32)
                            .glassControl(
                                radius: Radius.pill)
                    }
                    // P-06：纯图标钮补标签（三入口
                    // ③样式钮；0.9.122 合流门 AX218
                    // 定罪补齐，随迁位保留）。
                    .accessibilityLabel(
                        Lang.t("a11y.md_styles"))
                    .buttonStyle(.plain)
                }
            }
            Spacer()
            // 完成（迁入）：裸勾 + 46 宽命中域、
            // 与页眉旧胶囊勾同字形（Checkmark-
            // Glyph 同参描边）。
            Button {
                editor.finishEditingSession()
            } label: {
                CheckmarkGlyph()
                    .stroke(T.textMain, style: StrokeStyle(lineWidth: 2.8, lineCap: .round, lineJoin: .round))
                    .frame(width: 22, height: 22)
                    .frame(width: 46, height: 46)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(
                Lang.t("editor.done_aria"))
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 10)
        // 纵距 3：完成命中方改 46 高后条总高与
        // 迁位前同值（46 + 3×2 = 52）。
        .padding(.vertical, 3)
        // 条面（素条）：直角 material 满宽——非
        // 旧长胶囊的圆角容器，控件落面即此面。
        .background(.regularMaterial)
    }
}

/// 附件条宿主（UIKit）：UIHostingController
/// 承载 SwiftUI 条内容、固有高随内容（intrin-
/// sicContentSize 通道）——inputAccessoryView
/// 的系统停靠只认宿主帧高、由系统贴键盘顶呈
/// 现/随键盘收起，App 侧零几何账。
final class AccessoryHostView: UIView {
    private let hosting: UIHostingController<AnyView>

    init(editor: EditorModel) {
        // LangStore 显式注入（IL197）：本宿主不在
        // App 的 SwiftUI 环境链内、须自带——与根
        // 注入同一 .shared 单例、观察语义等价。
        hosting = UIHostingController(
            rootView: AnyView(
                MdAccessoryBar(editor: editor)
                    .environmentObject(
                        LangStore.shared)))
        hosting.sizingOptions =
            [.intrinsicContentSize]
        super.init(frame: .zero)
        hosting.view.backgroundColor = .clear
        hosting.view.translatesAutoresizingMaskIntoConstraints
            = false
        addSubview(hosting.view)
        NSLayoutConstraint.activate([
            hosting.view.leadingAnchor.constraint(
                equalTo: leadingAnchor),
            hosting.view.trailingAnchor.constraint(
                equalTo: trailingAnchor),
            hosting.view.topAnchor.constraint(
                equalTo: topAnchor),
            hosting.view.bottomAnchor.constraint(
                equalTo: bottomAnchor),
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("AccessoryHostView is code-only")
    }

    override var intrinsicContentSize: CGSize {
        hosting.view.intrinsicContentSize
    }
}

/// 附件条安装单点：正文文本视图两面（游程
/// RunTextView / 单块 BlockTextView）的 make-
/// UIView 同位调用——已装不重装；已持焦时补
/// reloadInputViews 令附件即时生效（视图复用
/// 跨页时编辑器实例随装载绑定、每视图一宿主）。
enum EditorAccessory {
    static func install(into tv: UITextView,
                        editor: EditorModel) {
        if tv.inputAccessoryView
            is AccessoryHostView {
            return
        }
        tv.inputAccessoryView = AccessoryHostView(
            editor: editor)
        DiagLog.shared.logOnce(
            "edit-accessory-install", .info,
            "EDIT accessory install")
        if tv.isFirstResponder {
            tv.reloadInputViews()
        }
    }
}

extension EditorModel {
    /// 「完成」单点（件 1 整替）：附件条勾、桥
    /// 面 editor.doneCapsule 的 done 动作两路同
    /// 体——记行 → 撤销待投递聚焦请求 → 系统辞
    /// 焦 → 退出卡编辑态。与旧页眉 finishEditing
    /// 逐项等价（原体自 Header 迁入）：本入口不
    /// 另做提交与保存（标题字段 → onEndEditing
    /// → commitTitle、块文本视图 → textViewDid-
    /// EndEditing 的提交/保存，各失焦链自理）。
    /// 完成记行名沿用旧行（桥景
    /// doneStep 的三行序断言 done ≤ kb0 ≤
    /// collapse 的首行、名随史）。
    func finishEditingSession() {
        DiagLog.shared.log(.info,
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

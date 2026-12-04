// 编辑器视图面板族（上帝文件拆分第二轮二次拆分自
// MomentEditorView.swift 迁出，纯搬移零行为变更）。
// EditorView 的菜单面板/导出面板整段迁出（extension
// EditorView）+ 背景底表本体 BgSheetView（自持订阅
// 的独立视图，fix_bg_sheet_remove_stale 抽出）。
import Foundation
import SwiftUI
import UIKit
import UniformTypeIdentifiers

extension EditorView {
    /// 背景底表呈现工位：本体 = BgSheetView（自持订
    /// 阅的独立视图，见本文件下段）——底表内全部状态
    /// 派生（色点选中/图片分支/移除区可见性）的订阅
    /// 归属必须在消费视图本体（fix_bg_sheet_remove_
    /// stale 根治点）：旧形派生跑在本宿主 body 的
    /// GeometryReader 闭包子面内、只靠宿主对象级失效
    /// 传递，真机实证移除图片后模型已落值、编辑页
    /// （宿主命令式同步链）已收敛而底表按钮布局冻结
    /// 不收敛；同面 MemoBgImageLayer 自持 @StateObject
    /// 恒活为同树对照。呈递形态与度量全在本体一处。
    var bgSheet: some View {
        BgSheetView(editor: editor, ui: ui)
    }
}

/// 背景底表本体（Web BgSheet 口径）：8 色点 + 移除
/// 行。图片区为原生先行面（feat_bg_image_option 方
/// 案 A：Web 呈现后置、数据面已共享），形态沿本表
/// 行口径扩展，不改 Web 既有色面度量。自持订阅三
/// 件：editor（背景两值 + 落值动作）、ui（呈现/选
/// 图器/实测高）、LangStore（Lang 消费面观察全覆
/// 盖口径，与 EditorHeaderView 同形）。字号度量与
/// EditorView 同基（f20 title3 / f13 footnote /
/// f15 subheadline / f11 caption2，逐值同源）。
struct BgSheetView: View {
    @ObservedObject var editor: EditorModel
    @ObservedObject var ui: EditorView.EditorUI
    @EnvironmentObject private var langStore: LangStore
    @ScaledMetric(relativeTo: .title3)
    private var f20: CGFloat = 20
    @ScaledMetric(relativeTo: .footnote)
    private var f13: CGFloat = 13
    @ScaledMetric(relativeTo: .subheadline)
    private var f15: CGFloat = 15
    @ScaledMetric(relativeTo: .caption2)
    private var f11: CGFloat = 11

    static let bgColors = ["#eaeef2", "#e8e0d4", "#d4e8d0",
                           "#d0e0e8", "#e8d0d4", "#fff3e0",
                           "#e8e0f0", "#f0e8d0"]

    var body: some View {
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
                    // P-06：纯色点补无障碍标签（色名
                    // 走 bg.color_N 语言包）+ 选中态。
                    .accessibilityLabel(Lang.tf(
                        "a11y.bg_color",
                        ["name": Lang.t(
                            "bg.color_\(Self.bgColors.firstIndex(of: hex) ?? 0)")]))
                    .accessibilityAddTraits(
                        (editor.bgColor == hex
                            && editor.bgImageFileId == nil)
                        ? [.isButton, .isSelected]
                        : .isButton)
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
        .onAppear { logDerive() }
        .onChange(of: editor.bgImageFileId) { _ in
            logDerive()
        }
        .onChange(of: editor.bgColor) { _ in
            logDerive()
        }
    }

    /// 底表派生决策记行（fix_bg_sheet_remove_stale
    /// 补覆盖）：表开/背景两值变更各一行——派生选了
    /// 哪支（image = 预览 + 换/移除钮、add = 选择图
    /// 片钮）与移除区可见性随行可读；模型落值行
    /// （EDIT bg image *）之后无本行 = 派生没跑（断
    /// 点在订阅段）、有本行而呈现不符 = 渲染段，两
    /// 段自此可分判（旧形零记行、非事件不可直读）。
    private func logDerive() {
        DiagLog.shared.log(.info,
            "EDIT bgsheet derive fid="
            + (editor.bgImageFileId ?? "-")
            + " color=" + (editor.bgColor ?? "-")
            + " branch="
            + (editor.bgImageFileId != nil
                ? "image" : "add")
            + " removeAll="
            + ((editor.bgColor != nil
                || editor.bgImageFileId != nil)
                ? "1" : "0"))
    }
}

extension EditorView {

    // ••• 面板（Web .editor-menu-panel 度量：宽 246、radius
    // 22、浮层 overlay 档、行高 50、图标 accent）。条目 =
    // Web 六项口径、无分隔线（双栏开关仅宽屏显示，
    // iPhone 竖屏同 Web 的 display:none 不呈现；删除
    // 备忘项与分隔线已按用户 2026-11-26 裁定移除）。
    var menuPanel: some View {
        ZStack(alignment: .topTrailing) {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    ui.showMenu = false
                    ui.showExport = false
                }
                // P-06：遮罩为冗余关闭路、无障碍隐藏。
                .accessibilityHidden(true)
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
    var exportPanel: some View {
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
                // P-06：图标返回钮补无障碍标签。
                .accessibilityLabel(
                    Lang.t("export.back_aria"))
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

    func shareExported(_ url: URL?) {
        ui.showMenu = false
        ui.showExport = false
        if let url { ui.shareURL = url }
    }

    func exportChoice(badge: String, label: String,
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

}
